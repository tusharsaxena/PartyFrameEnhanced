local addonName, NS = ...

-- core/PartyFrameEnhanced.lua — AceAddon registration, the lifecycle, the combat flag, the deferred
-- secure-write queue, the module registry, and the sender of VISIBILITY and PROFILE.

-- AceAddon promotion (architecture-§2): NS itself becomes the addon object.
local AceAddon = LibStub("AceAddon-3.0")
local addon = AceAddon:NewAddon(NS, addonName, "AceEvent-3.0", "AceTimer-3.0", "AceConsole-3.0")
NS.addon = addon

-- Reclaim NS.Print. NewAddon embeds AceConsole onto NS, and its :Print overwrites the tagged,
-- secret-safe printer core/CoreSetup.lua built. NS.Util.print is that same function object, so
-- restoring from it restores what every settings file already captured (architecture-§2).
if NS.Util and NS.Util.print then NS.Print = NS.Util.print end

-- ── the module registry ───────────────────────────────────────────────────────────────────────
--
-- Feature modules register themselves at file load. The lifecycle below calls each one's hooks in
-- registration (= TOC) order, so suspend/resume and enable stay one loop rather than a hand-kept
-- list that drifts from the modules that exist.
--   m:OnEnable()   build frames (secure ones included, out of combat) and register events
--   m:Suspend()    unregister every event frame, cancel every timer (performance-§6)
--   m:Resume()     re-register from CURRENT settings
NS.Modules = NS.Modules or {}

function NS.RegisterModule(m)
    NS.Modules[#NS.Modules + 1] = m
    return m
end

local function each(method)
    for _, m in ipairs(NS.Modules) do
        local fn = m[method]
        if fn then fn(m) end
    end
end

-- ── the two messages this file sends ──────────────────────────────────────────────────────────

--- The one sender of VISIBILITY. Anything that changes what a show-decision ladder reads calls
--- this rather than sending the message itself (architecture-§4: one sender per message).
function NS.PublishVisibility()
    NS.bus:SendMessage(NS.MSG.VISIBILITY)
end

local function publishProfile()
    NS.bus:SendMessage(NS.MSG.PROFILE)
end

-- ── the deferred secure-write queue (events-frames-taint-§2) ─────────────────────────────────
--
-- Secure writes (SetAttribute, a state driver, SetPoint on a secure button) are refused under
-- combat lockdown. Callers hand the write here under a KEY: out of combat it runs now; in combat it
-- is queued, and a later write under the same key replaces the earlier one, so a slider dragged
-- through combat flushes one write rather than forty. PLAYER_REGEN_ENABLED flushes in queue order.
local pending, pendingOrder = {}, {}

-- Forward: a write queued while the addon is already stood down still has to be completed, and the
-- listener that completes it is the one registration slash-commands-§7 permits a disabled addon.
local armPendingRegen, disarmPendingRegen

function NS.RunSecure(key, fn)
    if InCombatLockdown() then
        -- One line per key HELD, not per write: a later write under a queued key only replaces it,
        -- and a re-sort in combat re-queues the same anchor pass many times a fight (debug-logging-§9).
        if not pending[key] then
            pendingOrder[#pendingOrder + 1] = key
            NS.Debug("Secure", "queued %s (combat lockdown, %d held)", key, #pendingOrder)
        end
        pending[key] = fn
        if NS.IsStoodDown and NS.IsStoodDown() then armPendingRegen() end
        return false
    end
    fn()
    return true
end

function NS.PendingSecureCount()
    return #pendingOrder
end

--- The queued keys in first-queued order, as a copy: a reader (the diagnostics report) can never
--- reorder or drain the live queue.
function NS.PendingSecureKeys()
    local keys = {}
    for i, key in ipairs(pendingOrder) do keys[i] = key end
    return keys
end

-- The whole queue is taken, and both tables replaced, BEFORE anything runs: a write that raises can
-- then strand nothing. Each write runs isolated through xpcall with the client's error handler, so
-- the raise still reaches BugSack (or the default handler) and the writes after it still land; the
-- raising key is free to queue again, because RunSecure's `if not pending[key]` guard sees it gone.
local function flushSecure()
    if #pendingOrder == 0 then return end
    local order, writes = pendingOrder, pending
    pending, pendingOrder = {}, {}
    local handler = geterrorhandler()
    local n, raised = 0, 0
    for _, key in ipairs(order) do
        local fn = writes[key]
        if fn then
            if xpcall(fn, handler) then n = n + 1 else raised = raised + 1 end
        end
    end
    -- The button drivers among them, one line per feature (modules/UnitButtons.lua).
    if NS.UnitButtons then NS.UnitButtons.LogDrivers() end
    NS.Debug("Secure", "flushed %d deferred write(s), %d raised", n, raised)
end

-- ── the pending-secure listener, and it is the ONLY thing a stood-down addon watches ─────────
--
-- Secure work — SetAttribute, a state driver, SetPoint on a secure button — is refused under combat
-- lockdown, so a stand-down that lands in combat cannot finish. It holds the write pending and
-- completes it on PLAYER_REGEN_ENABLED, which slash-commands-§7 names as the one event registration
-- a disabled addon is permitted to keep — and MUSTs that it is released the moment it fires.
--
-- On its OWN AceEvent target rather than on the addon object, because the addon object's
-- PLAYER_REGEN_ENABLED is OnLeaveCombat and AceEvent keys a callback by (event, target): registering
-- the same event on the same target for a second reason silently replaces the first. Not a private
-- CreateFrame either: an addon that embeds AceEvent MUST NOT make one (events-frames-taint-§1). And
-- not a bus target, because the bus stands its targets down with the addon and this is the one
-- registration that has to outlive the stand-down. Made once, at load. Armed only when there is
-- something queued, so a stood-down addon with an empty queue watches nothing at all.
local regenWatch = {}
LibStub("AceEvent-3.0"):Embed(regenWatch)
local regenArmed = false

local function onRegenEnabled()
    regenWatch:UnregisterEvent("PLAYER_REGEN_ENABLED")
    regenArmed = false
    flushSecure()
end

function armPendingRegen()
    if #pendingOrder == 0 or regenArmed then return end
    if NS.SafeRegisterEvent(regenWatch, "PLAYER_REGEN_ENABLED", onRegenEnabled, NS.RejectedEvents) then
        regenArmed = true
    end
end

function disarmPendingRegen()
    if not regenArmed then return end
    regenWatch:UnregisterEvent("PLAYER_REGEN_ENABLED")
    regenArmed = false
end

--- Whether the pending-secure listener is live right now (the diagnostics report).
function NS.PendingRegenArmed()
    return regenArmed
end

-- ── the stand-down, reached from the latch in core/LifecycleSetup.lua ────────────────────────
--
-- ONE TEARDOWN, TWO REASONS TO REACH IT (slash-commands-§7). `perf` and `disabled` are two named
-- holds on one latch, and both land here. There is deliberately no second, disable-only path: two
-- mechanisms that both mean "be inert" diverge on the first module added after the second was
-- written, which is anti-pattern #85.

local LIFECYCLE_EVENTS = {
    PLAYER_ENTERING_WORLD = "OnEnterWorld",
    PLAYER_REGEN_DISABLED = "OnEnterCombat",
    PLAYER_REGEN_ENABLED  = "OnLeaveCombat",
    GROUP_ROSTER_UPDATE   = "OnRosterUpdate",
    ADDON_ACTION_BLOCKED  = "OnActionBlocked",
    ADDON_ACTION_FORBIDDEN = "OnActionBlocked",
}

function addon:RegisterLifecycleEvents()
    for event, method in pairs(LIFECYCLE_EVENTS) do
        NS.SafeRegisterEvent(self, event, method, NS.RejectedEvents)
    end
end

-- The edge itself is the library's line (Lifecycle minor 3): `Lifecycle stood down: added <key>
-- (holds: <set>)`, written before this callback runs. What only this addon knows is the secure
-- work the edge leaves queued for PLAYER_REGEN_ENABLED, so that is the one line it adds, and only
-- when there is some (debug-logging-§8, Deferred work). Counted AFTER the modules' Suspend hooks:
-- their driver releases queue in combat too.
local function logHeldSecure(edge)
    if #pendingOrder == 0 then return end
    NS.Debug("Secure", "%d write(s) held at the %s", #pendingOrder, edge)
end

--- Every registration this addon owns, actually unregistered; every timer canceled; every element
--- refused at the source. Not a draw gate: an early-returning handler is still a handler the client
--- pays to dispatch, and what a player switching the addon off is trying to stop paying for is
--- exactly that dispatch.
---
--- ORDER IS LOAD-BEARING. The modules stand their own event frames and tickers down first and the
--- VISIBILITY publish gets the elements hidden — both of which need the bus — and only then does the
--- bus itself come down. Reversed, the publish would reach nobody and the frames would stay up.
function NS.StandDown()
    for event in pairs(LIFECYCLE_EVENTS) do addon:UnregisterEvent(event) end
    -- The first-run skin picker is a frame this addon shows: down unmarked, so it comes back on the
    -- next login the addon stands up for (core/SkinSetup.lua).
    if NS.HideSkinPicker then NS.HideSkinPicker() end
    each("Suspend")
    NS.PublishVisibility()
    NS.BusStandDown()
    -- THE ONE REGISTRATION A STOOD-DOWN ADDON KEEPS (slash-commands-§7). A secure write refused
    -- under combat lockdown cannot be completed now and must not be abandoned, so the queue holds
    -- it and PLAYER_REGEN_ENABLED finishes it — and that listener is released the moment it fires.
    armPendingRegen()
    logHeldSecure("stand-down")
    -- The console stays (a diagnostic window), but its long-frame watch is per-frame work: none on
    -- a stood-down addon. Back with the stand-up (core/DebugLogSetup.lua arms it at load).
    NS.DebugLog:WatchLongFrames(false)
end

--- Back up, and rebuilt from CURRENT state rather than from a snapshot taken on the way down: a
--- setting changed while the addon was off comes back correctly (performance-§6).
function NS.StandUp()
    logHeldSecure("stand-up")
    NS.DebugLog:WatchLongFrames(true)
    disarmPendingRegen()
    NS.BusStandUp()
    addon:RegisterLifecycleEvents()
    -- The combat state may have moved while the regen events were unregistered.
    NS.State.inCombat = UnitAffectingCombat("player") and true or false
    NS.State.inParty = NS.Units.InParty()
    if not InCombatLockdown() then flushSecure() end
    each("Resume")
    NS.PublishVisibility()
end

-- ── lifecycle ─────────────────────────────────────────────────────────────────────────────────

function addon:OnInitialize()
    NS:InitDB()
    if NS.Slash and NS.Slash.Register then NS.Slash:Register() end
end

function addon:OnEnable()
    NS.ClearLSMCache()
    NS.State.inParty = NS.Units.InParty()
    NS.State.inCombat = UnitAffectingCombat("player") and true or false
    self:RegisterLifecycleEvents()
    -- Modules build their frames here, at PLAYER_LOGIN, which is out of combat on every login and
    -- every /reload — the only safe moment to create secure buttons (design spec §6.4).
    each("OnEnable")
    -- EAGER settings-category registration (options-ui-§1); the page bodies stay lazy.
    if NS.CreateOptionsPanel then NS.CreateOptionsPanel() end
    -- The launcher registers HERE rather than in its own setup file (launcher-§1): the library
    -- resolves `db.global.minimap` at Register time, and the table it must hand LibDBIcon is the one
    -- AceDB built in OnInitialize, not the one that did not exist at file load. Idempotent by the
    -- library's own design, so a second call from a later login handler builds no second button.
    if NS.Launcher then NS.Launcher:Register() end
    -- THE `disabled` HOLD, RE-TAKEN FROM THE STORED PATH (slash-commands-§7). Last, because
    -- everything above it is SETUP — the frames, the settings category, the launcher — and setup
    -- comes up in either state; what the hold stands down is the FEATURES. A profile saved disabled
    -- therefore builds its secure buttons at PLAYER_LOGIN, out of combat, and then stands down,
    -- rather than having no buttons to build when the player switches it back on in combat.
    NS.ApplyEnabled(NS.GetSetting("enabled"))
end

function addon:OnEnterWorld(_, isInitialLogin, isReloadingUi)
    NS.State.inParty = NS.Units.InParty()
    NS.Debug("State", "entered world: %s", NS.State.inParty and "in a party" or "not in a party")
    NS.PublishVisibility()
    -- The first-run skin picker (core/SkinSetup.lua), once per session: the login or reload entry,
    -- never a zone change. The stored skin was applied in NS:InitDB; in combat it holds.
    if (isInitialLogin or isReloadingUi) and NS.ScheduleSkinPicker then NS.ScheduleSkinPicker() end
end

-- The party-only rule (NS.Units.InParty) can flip on a roster change: republish, so every element
-- re-decides and every feature re-syncs its unit events. The same answer sends nothing.
function addon:OnRosterUpdate()
    local now = NS.Units.InParty()
    if now == NS.State.inParty then return end
    NS.State.inParty = now
    NS.Debug("Party", "%s", now and "in a party \226\128\148 active" or "not in a party \226\128\148 nothing shows")
    NS.PublishVisibility()
end

-- Combat bookkeeping for the [Combat] rollup (debug-logging-§9): counters any module may bump,
-- reset at combat start and flushed as one line at combat end. Two assignments when debug is off.
NS.CombatStats = NS.CombatStats or {}

function addon:OnEnterCombat()
    NS.State.inCombat = true
    NS.Debug("Combat", "entered: secure writes queue until it ends")
    for k in pairs(NS.CombatStats) do NS.CombatStats[k] = 0 end
    NS.PublishVisibility()
end

function addon:OnLeaveCombat()
    NS.State.inCombat = false
    flushSecure()
    NS.PublishVisibility()
    if NS.State.debug then
        local parts = {}
        for k, v in pairs(NS.CombatStats) do parts[#parts + 1] = k .. "=" .. v end
        table.sort(parts)
        NS.Debug("Combat", "left: %s", #parts > 0 and table.concat(parts, " ") or "no activity")
    end
end

-- A blocked or forbidden action is always a bug in this addon's secure handling. The client names
-- the addon it blames; only ours is logged, and ungated, because it must be seen to be fixed.
-- The session count of those, for the diagnostics report; reset only by a reload.
local blockedActions = 0

function NS.BlockedActionCount()
    return blockedActions
end

function addon:OnActionBlocked(event, blamed, func)
    if blamed ~= addonName then return end
    blockedActions = blockedActions + 1
    if NS.DebugLog and NS.DebugLog.Add then
        NS.DebugLog:Add("Secure", ("%s: %s"):format(event, NS.SafeToString(func)))
    end
end

-- ── profile callbacks (registered in core/Database.lua) ──────────────────────────────────────
--
-- AceDB replacing the profile whole is logged once, here, worded by the event (debug-logging-§10),
-- then every module rebuilds from the new profile off the one PROFILE message.

local function currentProfile()
    return (NS.db and NS.db.GetCurrentProfile and NS.db:GetCurrentProfile()) or "?"
end

local function adoptProfile(tag, fmt, ...)
    -- The one step onto the skin, before anything reads the profile: its own per-profile record
    -- gates it, and a profile that never met the ladder arrives here (core/Database.lua).
    if NS.ResetProfileToSkin and NS.db then NS.ResetProfileToSkin(NS.db.profile) end
    NS.Debug(tag, fmt, ...)
    -- FIRST of all, the first-run skin picker down, quietly (core/SkinSetup.lua): a showing belongs
    -- to the profile it opened on, and taking it down puts back a pending preview, so that lands
    -- before the new profile's skin below.
    if NS.HideSkinPicker then NS.HideSkinPicker() end
    -- The new profile's skin FIRST (skinning-§2): Skin:SetChoice repaints every frame recorded for
    -- this owner and fires OnLooksChanged, so every handler of the messages below already reads the
    -- new profile's skin. Idempotent: a profile on the same skin repaints nothing.
    if NS.ApplySkinChoice then NS.ApplySkinChoice() end
    -- A profile switch can flip `enabled` with no verb and no checkbox touched, so the latch is
    -- re-evaluated BEFORE anything is published: a profile that enables the addon has to be back up
    -- to hear the messages below, and one that disables it has nothing that should hear them.
    NS.ReevaluateEnabled()
    publishProfile()
    NS.PublishVisibility()
    -- Text typed in a settings box and not saved belongs to the profile that was left (LibKa0s v1.151.0's
    -- save box), so it is forgotten before the page is drawn from the new one.
    if NS.Helpers and NS.Helpers.DropSaveDrafts then NS.Helpers.DropSaveDrafts() end
    -- A view switch (LibKa0s#160): the page on screen and every kept tab body survive the change
    -- and re-read the new profile's values.
    if NS.RefreshOptionsView then NS.RefreshOptionsView() end
    -- The first-run skin picker again: a new or reset profile starts from `skin.pickerSeen` false,
    -- so it shows over the new profile's skin; one that has seen it stays down. After the latch, so
    -- a profile with the addon switched off shows nothing.
    if NS.MaybeShowSkinPicker then NS.MaybeShowSkinPicker() end
end

function NS.OnProfileChanged()
    adoptProfile("Profile", "changed \226\134\146 %s", currentProfile())
end

function NS.OnProfileReset()
    local n = NS.ConsumeResetCount and NS.ConsumeResetCount()
    if n then
        adoptProfile("Set", "reset profile '%s' to defaults (%d rows)", currentProfile(), n)
    else
        adoptProfile("Set", "reset profile '%s' to defaults", currentProfile())
    end
end

-- A delete replaces nothing, so it publishes nothing: the one line is the whole reaction. AceDB
-- hands the callback the deleted profile's name as its third argument.
function NS.OnProfileDeleted(_, _, name)
    NS.Debug("Profile", "deleted '%s'", tostring(name or "?"))
end

-- AceDB hands a copy's callback the SOURCE profile's name as its third argument.
function NS.OnProfileCopied(_, _, source)
    adoptProfile("Set", "copied profile '%s' \226\134\146 '%s'", tostring(source or "?"),
        currentProfile())
end
