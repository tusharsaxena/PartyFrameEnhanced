local _, NS = ...

-- modules/Providers.lua — which party frame shows which party member (design spec §5).
--
-- Three providers, one per frame system: EllesmereUI's party header, Blizzard's raid-style
-- CompactPartyFrame, and Blizzard's classic PartyFrame. A resolve picks one (Automatic: the highest
-- priority that is on screen; or the one the General page pins), reads each visible member frame's
-- unit, and keeps a unit → frame map. When the map changes it sends LAYOUT — the only sender.
--
-- READ-ONLY by construction (library-stack-§6, events-frames-taint-§3): nothing here hides, moves,
-- reparents or calls into another addon's or Blizzard's frame. Change detection is hooksecurefunc and
-- HookScript only, and every hook just REQUESTS a resolve; the resolve itself runs on the next frame,
-- coalesced, so a burst of forty attribute changes during a re-sort costs one pass. The in-combat
-- follow's secure wrap on the member frames lives in modules/SecureFollow.lua, not here: this file
-- only marks which providers re-sort (`resorts`) and hands the active one's frames out
-- (Providers.ForEachActiveFrame).

local L      = NS.L
local Perf   = NS.Perf
local Compat = NS.Compat
local Units  = NS.Units

local Providers = NS.RegisterModule({ name = "Providers" })
NS.Providers = Providers

local UNITS = Units.LIST

-- Precomputed so a resolve concatenates nothing.
local ERF_CHILD, CPF_MEMBER, PF_MEMBER = {}, {}, {}
for i = 1, 5 do
    ERF_CHILD[i]  = "ERFPartyHeaderUnitButton" .. i
    CPF_MEMBER[i] = "CompactPartyFrameMember" .. i
    PF_MEMBER[i]  = "MemberFrame" .. i
end

-- ── state ─────────────────────────────────────────────────────────────────────────────────────

local map, scratch = {}, {}   -- unit → frame: the published map, and the one a resolve fills
local active                  -- the provider the last resolve used, or nil
local suspended = false
local scheduled = false       -- a next-frame resolve is already queued
local burstGen = 0            -- invalidates follow-ups from an older burst
-- The three one-shots' C_Timer.NewTimer handles, so Suspend can cancel them (slash-commands-§7: a
-- stand-down leaves nothing armed). A C_Timer.After returns no handle and fired on a stood-down addon.
local resolveTimer            -- the queued next-frame resolve, while `scheduled`
local followTimers = {}       -- the current burst's 0.1 s and 0.5 s follow-ups

local function cancelTimer(t)
    if t and type(t.Cancel) == "function" then t:Cancel() end
end
local standIn                 -- test mode's stand-in party frame (modules/StandIn.lua), or nil
local unreadable = 0          -- frames on screen the last resolve could read no unit from (the trace)
local stale = false           -- the map was edited while suspended; the next resolve re-sends LAYOUT

local hookedFrames = setmetatable({}, { __mode = "k" })
local hookedFns = {}

-- ── requests ──────────────────────────────────────────────────────────────────────────────────

local function runScheduled()
    scheduled, resolveTimer = false, nil
    Providers.Resolve()
end

--- Ask for a resolve on the next frame. Any number of requests before it runs cost one pass.
function Providers.Request()
    if suspended or scheduled then return end
    scheduled = true
    resolveTimer = C_Timer.NewTimer(0, runScheduled)
end

local function cancelFollowUps()
    cancelTimer(followTimers[1])
    cancelTimer(followTimers[2])
    followTimers[1], followTimers[2] = nil, nil
end

-- A structural change (roster, Edit Mode, an addon loading): resolve now, and again once frames that
-- settle a frame or two late have settled. A newer burst supersedes an older one's follow-ups.
-- Suspended, it arms nothing: the stand-down drops every trigger, and this holds even if one survives.
local function burst()
    if suspended then return end
    Providers.Request()
    burstGen = burstGen + 1
    local gen = burstGen
    cancelFollowUps()
    followTimers[1] = C_Timer.NewTimer(0.1, function() if gen == burstGen then Providers.Request() end end)
    followTimers[2] = C_Timer.NewTimer(0.5, function() if gen == burstGen then Providers.Request() end end)
end

local function onAttributeChanged(_, name)
    if name == "unit" then Providers.Request() end
end

local function hookFrame(frame)
    if type(frame) ~= "table" or hookedFrames[frame] or type(frame.HookScript) ~= "function" then
        return
    end
    hookedFrames[frame] = true
    frame:HookScript("OnShow", Providers.Request)
    frame:HookScript("OnHide", Providers.Request)
    frame:HookScript("OnAttributeChanged", onAttributeChanged)
end

local function hookMethod(key, owner, method)
    if hookedFns[key] or type(owner) ~= "table" or type(owner[method]) ~= "function" then return end
    hookedFns[key] = true
    hooksecurefunc(owner, method, Providers.Request)
end

-- ── the providers ─────────────────────────────────────────────────────────────────────────────

local function erfChild(header, i)
    return (header and header[i]) or _G[ERF_CHILD[i]]
end

local ELLESMERE = {
    id = "ellesmere", family = "ellesmere", label = L["EllesmereUI"], priority = 100, resorts = true,
    IsAvailable = function()
        return ERFPartyHeader ~= nil and Compat.IsAddOnLoaded("EllesmereUIRaidFrames")
    end,
    IsActive = function()
        return Compat.FrameVisible(ERFPartyHeader) or Compat.FrameVisible(ERFPartySelfButton)
    end,
    -- Five SecureGroupHeader children the header re-assigns units to as the roster sorts, plus the
    -- separate self button EllesmereUI uses for "show self first".
    ForEachFrame = function(cb)
        local header = ERFPartyHeader
        for i = 1, 5 do
            local f = erfChild(header, i)
            if f then cb(f) end
        end
        if ERFPartySelfButton then cb(ERFPartySelfButton) end
    end,
    InstallHooks = function()
        hookFrame(ERFPartyHeader)
    end,
}

local BLIZZARD_RAID = {
    id = "blizzard-raid", family = "blizzard", label = L["Blizzard (raid-style)"], priority = 50,
    resorts = true,
    IsAvailable = function() return CompactPartyFrame ~= nil end,
    IsActive = function()
        return Compat.UseRaidStyleParty() and Compat.FrameVisible(CompactPartyFrame)
    end,
    -- Includes the player, and re-sorts with flowSortFunc — in combat too.
    ForEachFrame = function(cb)
        local list = CompactPartyFrame and CompactPartyFrame.memberUnitFrames
        for i = 1, 5 do
            local f = (type(list) == "table" and list[i]) or _G[CPF_MEMBER[i]]
            if f then cb(f) end
        end
    end,
    InstallHooks = function()
        hookMethod("CompactPartyFrame.RefreshMembers", CompactPartyFrame, "RefreshMembers")
    end,
}

local BLIZZARD_PARTY = {
    id = "blizzard-party", family = "blizzard", label = L["Blizzard (classic)"], priority = 40,
    IsAvailable = function() return PartyFrame ~= nil end,
    IsActive = function()
        return not Compat.UseRaidStyleParty() and Compat.FrameVisible(PartyFrame)
    end,
    -- Four frames, fixed to party1..party4 by index; never the player, never re-sorted.
    ForEachFrame = function(cb)
        if not PartyFrame then return end
        for i = 1, 4 do
            local f = PartyFrame[PF_MEMBER[i]]
            if f then cb(f) end
        end
    end,
    -- The layout never shows the player among its members, so the player's row pins to the
    -- player's own unit frame, PlayerFrame, while the General page's "Include my own row" is on
    -- (#8). Mapped by name rather than by the frame's unit field, which reads "vehicle" in a
    -- vehicle. Kept out of ForEachFrame: PlayerFrame is not a party member frame, so the active
    -- system's member walk (SecureFollow, RangeFade's any-frame fallback) never sees it.
    SelfFrame = function()
        if NS.GetSetting("general.includePlayer") ~= true then return nil end
        return PlayerFrame
    end,
    InstallHooks = function()
        hookMethod("PartyFrame.UpdatePartyFrames", PartyFrame, "UpdatePartyFrames")
    end,
}

-- Highest priority first: Automatic takes the first one that is available and on screen.
local PROVIDERS = { ELLESMERE, BLIZZARD_RAID, BLIZZARD_PARTY }
Providers.__list = PROVIDERS

-- ── resolving ─────────────────────────────────────────────────────────────────────────────────

local function collect(frame)
    hookFrame(frame)
    if not Compat.FrameVisible(frame) then return end
    -- Only the five tracked tokens map. A raidN token means a raid-shaped group, which the
    -- party-only rule excludes.
    local unit = Compat.FrameUnit(frame)
    if unit == nil then unreadable = unreadable + 1 end
    if unit and Units.INDEX[unit] and scratch[unit] == nil then scratch[unit] = frame end
end

-- A provider's own frame for the player (Blizzard classic's PlayerFrame), hooked like a member frame
-- so a show or hide re-resolves. A member frame that already shows the player wins.
local function collectSelf(frame)
    if frame == nil then return end
    hookFrame(frame)
    if scratch.player == nil and Compat.FrameVisible(frame) then scratch.player = frame end
end

local function pick()
    local choice = NS.GetSetting("general.provider")
    for _, p in ipairs(PROVIDERS) do
        if (choice == "auto" or choice == p.family) and p.IsAvailable() and p.IsActive() then
            return p
        end
    end
    return nil
end

-- Asleep out of a party (solo, or in a raid: the party-only rule, NS.Units.InParty) and while the
-- addon is switched off: the map empties and every attached element loses its frame.
local function asleep()
    return not Units.InParty() or NS.GetSetting("enabled") ~= true
end

-- Why a resolve found no frame system, in words.
local function whyNone()
    if NS.GetSetting("enabled") ~= true then return "addon disabled" end
    if not Units.InParty() then return "not in a party" end
    if NS.GetSetting("general.provider") == ELLESMERE.family and not ELLESMERE.IsAvailable() then
        return "ellesmere is chosen but not loaded"
    end
    return "no party frames on screen"
end

local function foundUnits()
    local found = {}
    for _, unit in ipairs(UNITS) do
        if map[unit] then found[#found + 1] = unit end
    end
    return #found > 0 and table.concat(found, ", ") or nil
end

-- What a resolve found, called on every one of them while logging is on. A frame system is said when
-- the resolve changed something. None, with its cause, and the frames whose unit cannot be read go
-- through the console's change gate, because either can change with the map staying as it was.
local function logResolve(p, changed)
    if p == nil then
        NS.DebugChanged("Provider:none", "Provider", "none: %s", foundUnits() or whyNone())
    elseif changed then
        NS.DebugForget("Provider:none")
        NS.Debug("Provider", "%s: %s", p.label, foundUnits() or "no party frames on screen")
    end
    if unreadable > 0 then
        NS.DebugChanged("Provider:unreadable", "Provider", "%d frame%s on screen without a readable unit",
            unreadable, unreadable == 1 and "" or "s")
    else
        NS.DebugForget("Provider:unreadable")
    end
end

--- Did this resolve turn up anything a consumer would see differently — a different provider, or a
--- different frame under any tracked unit? The `stale` flag counts as changed and is consumed here:
--- SetStandIn raises it when it edits the map behind a suspended resolve, and that edit has to be
--- published by the next live resolve even though nothing else moved. Must be asked BEFORE `active`
--- is reassigned, since the provider comparison is against the previous one. Lifted out of
--- Providers.Resolve rather than inlined, to keep that sequence under the complexity gate: the scan
--- is a run of comparisons the gate reads as branching, and what remains in Resolve is the
--- gather-then-publish shape it is actually about.
local function resolveChanged(p)
    if stale then stale = false; return true end
    if p ~= active then return true end
    for _, unit in ipairs(UNITS) do
        if scratch[unit] ~= map[unit] then return true end
    end
    return false
end

-- Test mode's stand-in fills party1 when no real frame does, asleep or not: a real frame wins.
-- With no provider (solo, asleep) the stand-in dressed as the classic layout also pins the player's
-- row to PlayerFrame, through that provider's own SelfFrame (the same Include my own row gate,
-- visibility check and hook), so PFE-8's placement can be seen and arranged solo (TS-2,
-- docs/test-sim/2026-12-14/). The raid-style and EllesmereUI looks draw no player frame solo. Lifted
-- out of Providers.Resolve to keep it under the complexity gate, like resolveChanged.
local function fillStandIn(p)
    if not standIn then return end
    if scratch.party1 == nil then scratch.party1 = standIn end
    if p == nil and Providers.StandInSource() == BLIZZARD_PARTY.id then
        collectSelf(BLIZZARD_PARTY.SelfFrame())
    end
end

--- Rebuild the unit → frame map now. Sends LAYOUT only when the provider or any unit's frame
--- changed, so a resolve that finds what it already had costs its consumers nothing.
function Providers.Resolve()
    if suspended then return end
    local t0 = Perf.on and debugprofilestop()
    for unit in pairs(scratch) do scratch[unit] = nil end
    unreadable = 0
    local p = nil
    if not asleep() then
        p = pick()
        if p then
            p.InstallHooks()
            p.ForEachFrame(collect)
            if p.SelfFrame then collectSelf(p.SelfFrame()) end
        end
    end
    fillStandIn(p)
    local changed = resolveChanged(p)
    active = p
    if changed then map, scratch = scratch, map end
    -- Noted BEFORE the send, so the consumers' anchor work is not billed to this bucket.
    if t0 then Perf.Note("resolve", debugprofilestop() - t0) end
    if NS.State.debug then logResolve(p, changed) end
    if changed then NS.bus:SendMessage(NS.MSG.LAYOUT) end
end

-- ── what consumers read ───────────────────────────────────────────────────────────────────────

--- The party frame currently showing `unit`, or nil.
function Providers.FrameFor(unit)
    return map[unit]
end

--- The active frame system's label, or nil when none is on screen.
function Providers.ActiveLabel()
    return active and active.label or nil
end

function Providers.ActiveId()
    return active and active.id or nil
end

--- Call `cb(frame)` for each member frame of the provider the last resolve used (none: no call).
--- Read-only, like everything here: modules/SecureFollow.lua wraps what it is handed.
function Providers.ForEachActiveFrame(cb)
    if active then active.ForEachFrame(cb) end
end

--- The resolve's own flags, as a fresh table (the diagnostics report): suspended by a stand-down,
--- a next-frame resolve already queued, and a map edited while suspended that the next live resolve
--- has to publish.
function Providers.ResolveState()
    return { suspended = suspended, scheduled = scheduled, stale = stale }
end

-- ── test mode's stand-in (docs/superpowers/specs/2026-09-15-test-mode-design.md §3) ─────────────

--- Put test mode's stand-in in party1's place (a real frame still wins), or remove it with nil.
--- Resolves NOW rather than next frame: a stop at PLAYER_REGEN_DISABLED must land its anchor writes
--- before lockdown begins.
function Providers.SetStandIn(frame)
    local old = standIn
    standIn = frame
    if suspended then
        -- A resolve while suspended does nothing, yet a removed stand-in must leave the map now.
        if frame == nil and old ~= nil and map.party1 == old then
            map.party1, stale = nil, true
        end
        return
    end
    Providers.Resolve()
end

-- The first member frame of a frame system, which exists (hidden) out of a party.
local function firstMember(id)
    if id == "ellesmere" then
        return (ERFPartyHeader and ERFPartyHeader[1]) or _G[ERF_CHILD[1]] or ERFPartySelfButton
    elseif id == "blizzard-raid" then
        local list = CompactPartyFrame and CompactPartyFrame.memberUnitFrames
        return (type(list) == "table" and list[1]) or _G[CPF_MEMBER[1]]
    end
    return PartyFrame and PartyFrame[PF_MEMBER[1]]
end

-- EllesmereUI's configured party frame size, from its saved settings. Its five party buttons exist
-- solo, but it styles them at the RAID frame size (_StyleButtonSecure) and gives them the party size
-- only in ReloadPartyFrames, so a hidden button measures the wrong frame (seen in game: a stand-in
-- the shape of 100 × 50 raid frames against 200 × 80 party frames). The size EllesmereUI applies is
-- partyFrameWidth × partyFrameHeight, or its own defaults of 125 × 60. Read-only; every step is
-- nil-guarded, and the keys are EllesmereUI's own. The header rides along for its effective scale.
-- Reading a suite's SavedVariables is a library-stack-§6 deviation, recorded in docs/ARCHITECTURE.md
-- -> ## Documented deviations with its re-check trigger.
local function ellesmereConfiguredSize()
    local db = EllesmereUIDB
    local profiles = type(db) == "table" and db.profiles
    local profile = type(profiles) == "table" and profiles[db.activeProfile]
    local addons = type(profile) == "table" and profile.addons
    local rf = type(addons) == "table" and addons.EllesmereUIRaidFrames
    if type(rf) ~= "table" then return nil end
    local w, h = rf.partyFrameWidth or 125, rf.partyFrameHeight or 60
    if type(w) ~= "number" or type(h) ~= "number" or w <= 0 or h <= 0 then return nil end
    return { w = w, h = h, scaleFrame = ERFPartyHeader }
end

--- Which frame system the stand-in imitates, that system's first member frame (or nil), and — for
--- EllesmereUI — its configured party frame size { w, h, scaleFrame } (or nil). The resolve can't
--- answer this out of a party, where no system is on screen: pinned to EllesmereUI it is EllesmereUI;
--- pinned to Blizzard, or Automatic without EllesmereUI's raid frames loaded, it is raid-style when
--- Edit Mode uses it and classic otherwise. Read-only, like everything here.
function Providers.StandInSource()
    local choice = NS.GetSetting("general.provider")
    local id
    if choice == "ellesmere" or (choice == "auto" and Compat.IsAddOnLoaded("EllesmereUIRaidFrames")) then
        id = "ellesmere"
    elseif Compat.UseRaidStyleParty() then
        id = "blizzard-raid"
    else
        id = "blizzard-party"
    end
    return id, firstMember(id), id == "ellesmere" and ellesmereConfiguredSize() or nil
end

-- ── lifecycle ─────────────────────────────────────────────────────────────────────────────────

local ev = NS.NewBusTarget()
Providers.__ev = ev

local ELLESMERE_ADDONS = { EllesmereUI = true, EllesmereUIRaidFrames = true }

-- Each one refused costs only itself (events-frames-taint-§1): a bare block of RegisterEvent lines
-- loses every line after the one that raised.
local BURST_EVENTS = { "PLAYER_ENTERING_WORLD", "EDIT_MODE_LAYOUTS_UPDATED" }

-- A roster change bursts only in a party, or while the map still holds a frame: the flip out of a
-- party, whose resolve empties it (or test mode's stand-in, which a resolve keeps). Solo or in a
-- steady raid the map is empty and a resolve would only find itself asleep, so a raid's stream of
-- roster updates arms nothing (PFE-11).
local function onRoster()
    if Units.InParty() or next(map) ~= nil then burst() end
end

-- A dependency that loads AFTER this addon (debug-logging-§8, Diagnosis): the one line says the
-- resolve is re-run for it. ADDON_LOADED fires once per addon, so this is once per session.
local function onAddonLoaded(_, name)
    if not ELLESMERE_ADDONS[name] then return end
    NS.Debug("Provider", "%s loaded after us: re-resolving", name)
    burst()
end

local function registerEvents()
    local rejected = NS.RejectedEvents
    NS.SafeRegisterEvents(ev, BURST_EVENTS, burst, rejected)
    NS.SafeRegisterEvent(ev, "GROUP_ROSTER_UPDATE", onRoster, rejected)
    NS.SafeRegisterEvent(ev, "PLAYER_REGEN_ENABLED", Providers.Request, rejected)
    NS.SafeRegisterEvent(ev, "ADDON_LOADED", onAddonLoaded, rejected)
end

-- Edit Mode's exit is a callback rather than an event; guarded, since it is Blizzard-private. It is
-- a registration like any other, so the stand-down drops it and the stand-up takes it back
-- (slash-commands-§7): one callback per owner, so a second registration replaces the first.
-- A refusal is caught and logged once per distinct message (debug-logging-§8, Diagnosis), through the
-- console's gate: without the callback an Edit Mode exit re-resolves nothing, and a stand-up retries
-- it every time. With logging off, as at every login, the line is held until logging is turned on.

local function editModeCallback(on)
    if not (EventRegistry and type(EventRegistry.RegisterCallback) == "function") then return end
    local ok, err
    if on then
        ok, err = pcall(EventRegistry.RegisterCallback, EventRegistry, "EditMode.Exit", burst, Providers)
    else
        ok, err = pcall(EventRegistry.UnregisterCallback, EventRegistry, "EditMode.Exit", Providers)
    end
    if ok then return end
    local what = on and "register" or "unregister"
    if not NS.State.debug then
        NS.DebugAtEnable("Provider", "EditMode.Exit %s failed: %s", what, err)
        return
    end
    local msg = tostring(err)
    NS.DebugOnce("Provider:editmode:" .. msg, "Provider", "EditMode.Exit %s failed: %s", what, msg)
end

function Providers:OnEnable()
    registerEvents()
    editModeCallback(true)
    burst()
end

function Providers:Suspend()
    suspended = true
    scheduled = false
    cancelTimer(resolveTimer)
    resolveTimer = nil
    cancelFollowUps()
    burstGen = burstGen + 1
    ev:UnregisterAllEvents()
    editModeCallback(false)
end

function Providers:Resume()
    suspended = false
    registerEvents()
    editModeCallback(true)
    burst()
end

-- A frame-system choice, the master switch or a new profile can change the answer.
ev:RegisterMessage(NS.MSG.CONFIG, function(_, section)
    if section == "general" or section == "master" then Providers.Request() end
end)
ev:RegisterMessage(NS.MSG.PROFILE, function() burst() end)
