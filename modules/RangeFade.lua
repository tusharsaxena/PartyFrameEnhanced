local _, NS = ...

-- modules/RangeFade.lua — every element fades with its party member's frame when that member is out
-- of range (General > All elements > "Fade with party frames").
--
-- ONE FADE FRAME PER UNIT. Each unit's cast bar, target frame and pet frame are parented to a plain
-- frame of this module's, and only that frame's alpha changes here. The client multiplies a parent's
-- alpha into its children's, so the elements keep every alpha of their own -- the Master alpha, the
-- mid-combat reshuffle fade (modules/Anchor.lua), the cast bar's fade-out -- untouched. That split is
-- not a nicety: the alpha copied below can be SECRET, and a secret cannot be multiplied in Lua.
-- The fade frames are plain and never moved; they are shown whenever the addon is up and hidden on
-- stand-down. The secure target and pet buttons are parented to them at creation (OnEnable, out of
-- combat), so the hide and the show go through the secure queue; alpha is not a protected property.
--
-- HOW EACH FRAME SYSTEM FADES, and so what this copies (Blizzard 12.1.0 source, EllesmereUI as
-- installed):
--   * EllesmereUI sets its unit button's alpha itself on UNIT_IN_RANGE_UPDATE, through
--     SetAlphaFromBoolean(UnitInRange(unit), 1, oorAlpha) -- the flag is secret in combat -- or a
--     plain SetAlpha for offline, phased and its spell-range classes.
--   * Blizzard's raid-style CompactUnitFrame sets frame:SetAlpha(outOfRange and 0.5 or 1).
--   * Blizzard's classic PartyMemberFrame does NOT fade for range at all (only 0.6 for a phased
--     member or one in another group), so there is nothing to copy. There this module asks
--     UnitInRange itself, on UNIT_IN_RANGE_UPDATE, and fades to the raid-style frames' 0.5.
-- The first two are copied by post-hooking the party frame's own SetAlpha and SetAlphaFromBoolean
-- (hooksecurefunc: read-only, the frame is never called into) and replaying the same call on the
-- unit's fade frame, so the copy is exact -- EllesmereUI's own out-of-range alpha included.
--
-- A SECRET ALPHA. SetAlphaFromBoolean takes a secret flag by design. A secret NUMBER handed to
-- SetAlpha is tried under pcall; if the client refuses it, a raid-style frame's own `outOfRange`
-- flag (possibly secret) goes through SetAlphaFromBoolean instead, and anything else waits at full
-- alpha for the frame's next call. GetAlpha is never read back from a fade frame.
--
-- Full alpha whenever the fade does not apply: the setting off, the addon or a perf run suspending
-- it, preview mode, or a unit with no party frame.
--
-- STRATA. The fade frames also set where the elements stack (General > All elements > "Frame
-- strata"). Automatic copies the unit's party frame's strata and sits one level above the highest
-- frame in it, so an attached cast bar draws over the party frame and nothing else on screen is
-- covered that would not cover the party frame too. Left on UIParent's MEDIUM, the elements drew
-- over every LOW window -- other addons' panels included. A unit with no party frame borrows any
-- member frame of the active system, and with none at all lands on LOW, where Blizzard's own unit
-- frames live. A party frame that cannot be read (forbidden, or a read the client refuses) also
-- lands on LOW, at a fixed level clear of a party frame's children. A fixed choice sets that strata
-- and the same level. The children follow the fade frame's strata and level, and a fade frame parents
-- secure buttons, so the write goes through the secure queue.
--
-- THE HOLDERS follow too (frame-layering-§2, drag backplate). Each free-placement holder
-- (modules/Anchor.lua) takes the strata of the lowest fade frame in its stack, at that fade frame's
-- level: the fade frame draws nothing, so the plate sits under every element and over the party
-- frame's own top level. Left on UIParent's MEDIUM, a holder drew its plate over elements on a LOW
-- party frame's strata and swallowed a target frame's click while unlocked. Secure elements anchor
-- to the holders, so their writes ride the same secure key. Every strata and level here comes from
-- core/Constants.lua's LAYERS.

local Compat    = NS.Compat
local Units     = NS.Units
local Providers = NS.Providers

local RangeFade = NS.RegisterModule({ name = "RangeFade" })
NS.RangeFade = RangeFade

local LAYERS = NS.Constants.LAYERS
local LEVEL = LAYERS.LEVEL
local RANK = LAYERS.STRATA_RANK

local CLASSIC_OUT_OF_RANGE = 0.5   -- what Blizzard's raid-style frames fade to
-- No party frame to copy: Blizzard's unit frames' strata.
local FALLBACK_STRATA = LAYERS.STRATA.HOST_FALLBACK
-- general.strata's choices, lowercase for the CLI, as the client spells them.
local STRATA = LAYERS.PLAYER_STRATA

local fades = {}                                         -- unit → fade frame
local unitOf = {}                                        -- party frame → the unit it shows now
local hooked = setmetatable({}, { __mode = "k" })        -- party frames already post-hooked
local suspended = false
local listening = false
local ready = false                                      -- OnEnable has run (the DB exists)
local stacked = {}                                       -- unit → "STRATA:level" last applied
local holderStacked = setmetatable({}, { __mode = "k" }) -- holder → "STRATA:level" last applied

--- The frame `unit`'s elements are parented to. Created on first ask, by the features' OnEnable.
function RangeFade.Parent(unit)
    local f = fades[unit]
    if not f then
        f = CreateFrame("Frame", "PartyFrameEnhanced_Fade_" .. unit, UIParent)
        fades[unit] = f
    end
    return f
end

local function active()
    return not suspended and NS.GetSetting("general.rangeFade") == true
        and NS.GetSetting("enabled") == true and not NS.State.preview
end

local function classic()
    return Providers.ActiveId() == "blizzard-party"
end

-- ── the copy ──────────────────────────────────────────────────────────────────────────────────

local function copyAlpha(fade, frame, a)
    if not Compat.IsSecret(a) then
        fade:SetAlpha(type(a) == "number" and a or 1)
        return
    end
    if pcall(fade.SetAlpha, fade, a) then return end
    local out = frame.outOfRange   -- Blizzard CompactUnitFrame's own flag
    if Compat.IsSecret(out) or type(out) == "boolean" then
        Compat.AlphaFromBool(fade, out, CLASSIC_OUT_OF_RANGE, 1)
    else
        fade:SetAlpha(1)
    end
end

-- The unit whose fade a hooked frame's call should move, or nil when it moves none.
local function hookTarget(frame)
    local unit = unitOf[frame]
    if not unit or not active() or classic() then return nil end
    return fades[unit]
end

local function onSetAlpha(frame, a)
    local fade = hookTarget(frame)
    if fade then copyAlpha(fade, frame, a) end
end

local function onSetAlphaFromBoolean(frame, flag, ifTrue, ifFalse)
    local fade = hookTarget(frame)
    if fade then Compat.AlphaFromBool(fade, flag, ifTrue, ifFalse) end
end

local function hookFrame(frame)
    if hooked[frame] or type(frame.SetAlpha) ~= "function" then return end
    hooked[frame] = true
    hooksecurefunc(frame, "SetAlpha", onSetAlpha)
    if type(frame.SetAlphaFromBoolean) == "function" then
        hooksecurefunc(frame, "SetAlphaFromBoolean", onSetAlphaFromBoolean)
    end
end

-- ── Blizzard classic: our own range check ─────────────────────────────────────────────────────

local function classicAlpha(fade, unit)
    if unit == "player" then fade:SetAlpha(1); return end
    local inRange, checked = UnitInRange(unit)
    if Compat.IsSecret(inRange) or Compat.IsSecret(checked) then
        Compat.AlphaFromBool(fade, inRange, 1, CLASSIC_OUT_OF_RANGE)
    else
        fade:SetAlpha((checked and not inRange) and CLASSIC_OUT_OF_RANGE or 1)
    end
end

-- ── applying ──────────────────────────────────────────────────────────────────────────────────

local function apply(unit)
    local fade = fades[unit]
    if not fade then return end
    local frame = Providers.FrameFor(unit)
    if not active() or not frame then
        fade:SetAlpha(1)
    elseif classic() then
        classicAlpha(fade, unit)
    else
        -- Seed from the frame's current alpha; its next SetAlpha call keeps the copy current.
        copyAlpha(fade, frame, frame:GetAlpha())
    end
end

-- Re-read the unit → frame map: hook what is new, then bring every fade into line.
local function refresh()
    for frame in pairs(unitOf) do unitOf[frame] = nil end
    for _, unit in ipairs(Units.LIST) do
        local frame = Providers.FrameFor(unit)
        if frame then
            unitOf[frame] = unit
            if active() and not classic() then hookFrame(frame) end
        end
        apply(unit)
    end
end

local ev = NS.NewBusTarget()
RangeFade.__ev = ev

local function onRange(_, unit)
    if fades[unit] and Units.INDEX[unit] and active() and classic() and Providers.FrameFor(unit) then
        classicAlpha(fades[unit], unit)
    end
end

-- UNIT_IN_RANGE_UPDATE only while it can matter: the fade on, in a party, on the classic frames.
local function syncEvents()
    local want = active() and Units.InParty() and classic()
    if want == listening then return end
    listening = want
    if want then
        NS.SafeRegisterEvent(ev, "UNIT_IN_RANGE_UPDATE", onRange, NS.RejectedEvents)
    else
        ev:UnregisterEvent("UNIT_IN_RANGE_UPDATE")
    end
end

-- What the fade is doing, CHANGE-GATED (debug-logging-§9, quiet steady state) through the console's
-- gate: update runs on every LAYOUT, VISIBILITY, PROFILE and general CONFIG, and nearly all of them
-- leave the mode alone.
local function logMode()
    if not NS.State.debug then return end
    NS.DebugChanged("Fade:mode", "Fade", "%s", ("%s, listening %s, %d frame(s) hooked"):format(
        RangeFade.Mode(), listening and "yes" or "no", RangeFade.HookedCount()))
end

local function update()
    if not ready then return end
    syncEvents()
    refresh()
    logMode()
end

-- ── strata ────────────────────────────────────────────────────────────────────────────────────

-- The highest frame level in `frame` and everything under it. A party frame's health bar, texts
-- and overlays are children above its own level; the cast bar has to clear all of them.
-- A FORBIDDEN frame is skipped with everything under it: Blizzard's raid-style frames carry
-- forbidden aura buttons, and any method but IsForbidden on one raises "Attempt to access
-- forbidden object". The level read is pcall'd too, so a frame the client refuses costs only itself.
local function readable(frame)
    return type(frame) == "table" and type(frame.GetFrameLevel) == "function"
        and not (type(frame.IsForbidden) == "function" and frame:IsForbidden() == true)
end

-- The walk allocates nothing per frame: the children come back from pcall as varargs, read with
-- select rather than packed into a table, and the visited set is one weak-keyed table emptied at the
-- start of every walk rather than built per call. restack walks all five units' subtrees on every
-- LAYOUT, VISIBILITY, PROFILE and general/master CONFIG; packing children took ~4.6 KB a restack
-- (tests/perf.lua's restackUnchanged, docs/performance.md).
local seen = setmetatable({}, { __mode = "k" })

local walk

-- `top` raised to the highest level among the children handed back by a pcall'd GetChildren.
local function overKids(top, ok, ...)
    if not ok then return top end
    for i = 1, select("#", ...) do
        local child = select(i, ...)
        if not seen[child] and readable(child) then
            local lvl = walk(child)
            if lvl > top then top = lvl end
        end
    end
    return top
end

walk = function(frame)
    seen[frame] = true
    local ok, top = pcall(frame.GetFrameLevel, frame)
    -- A refused read ends the branch: in an instance the aura buttons answer IsForbidden() false
    -- and still refuse every read, GetChildren included.
    if not ok or type(top) ~= "number" then return 0 end
    if type(frame.GetChildren) ~= "function" then return top end
    return overKids(top, pcall(frame.GetChildren, frame))
end

local function topLevel(frame)
    for k in pairs(seen) do seen[k] = nil end
    return walk(frame)
end

-- Any member frame of the active system: a unit with none of its own stacks with its party.
local function anyFrame()
    local found
    Providers.ForEachActiveFrame(function(f) found = found or f end)
    return found
end

-- UIParent's level: the base of a fade frame's level when there is no party frame to measure.
local function uiBase()
    local ok, l = pcall(UIParent.GetFrameLevel, UIParent)
    return (ok and type(l) == "number") and l or 0
end

--- Where `unit`'s elements stack: the strata name and the frame level. Every level is relative:
--- over the party frame's highest readable descendant, else over UIParent (frame-layering-§3).
function RangeFade.StackFor(unit)
    local frame = Providers.FrameFor(unit) or anyFrame()
    local fixed = STRATA[NS.GetSetting("general.strata")]
    if not frame then return fixed or FALLBACK_STRATA, uiBase() + LEVEL.NO_HOST end
    -- A party frame that cannot be read (forbidden, or a read the client refuses): its level is
    -- unknown, so the elements take one clear of a party frame's own children on that strata.
    if not readable(frame) then return fixed or FALLBACK_STRATA, uiBase() + LEVEL.UNREADABLE end
    local strata = fixed
    if not strata then
        -- The secret test comes before the index: a secret strata is a string, and indexing a
        -- table with a secret raises (modules/StandIn.lua's strataOf holds the same line).
        local ok, s = pcall(frame.GetFrameStrata, frame)
        strata = (ok and type(s) == "string" and not Compat.IsSecret(s) and RANK[s]) and s or FALLBACK_STRATA
    end
    return strata, math.min(topLevel(frame) + LEVEL.HOST_STEP, LEVEL.CEILING)
end

-- Whether stack (s, l) is under stack (s2, l2): strata first, then level.
local function lower(s, l, s2, l2)
    return not s2 or RANK[s] < RANK[s2] or (s == s2 and l < l2)
end

-- Every holder onto the lowest included unit's stack (strata, level), read by restack's own pass so
-- the level walk runs once per unit.
-- The pass's target, read by the one hoisted visitor below so a restack builds no closure.
local holderStrata, holderLevel, holderKey

local function stackHolder(holder, feature)
    if holderStacked[holder] ~= holderKey then
        holder:SetFrameStrata(holderStrata)
        holder:SetFrameLevel(holderLevel)
        holderStacked[holder] = holderKey
        if NS.State.debug then
            NS.DebugChanged("Fade:holder:" .. feature, "Fade", "%s holder at %s %d", feature, holderStrata, holderLevel)
        end
    end
end

local function restackHolders(strata, level)
    local anchor = NS.Anchor
    if not (strata and anchor and anchor.ForEachHolder) then return end
    level = level + LEVEL.BACKPLATE
    holderStrata, holderLevel, holderKey = strata, level, strata .. ":" .. level
    anchor.ForEachHolder(stackHolder)
end

local function restack()
    local lowStrata, lowLevel
    for _, unit in ipairs(Units.LIST) do
        local fade = fades[unit]
        if fade then
            local strata, level = RangeFade.StackFor(unit)
            if Units.IsIncluded(unit) and lower(strata, level, lowStrata, lowLevel) then
                lowStrata, lowLevel = strata, level
            end
            local key = strata .. ":" .. level
            if stacked[unit] ~= key then
                fade:SetFrameStrata(strata)
                fade:SetFrameLevel(level)
                stacked[unit] = key
                if NS.State.debug then
                    NS.DebugChanged("Fade:stack:" .. unit, "Fade", "%s stacks at %s %d", unit, strata, level)
                end
            end
        end
    end
    restackHolders(lowStrata, lowLevel)
end

-- Read at run time, so a write held through combat lands on what the frames are by then.
local function syncStrata()
    if ready then NS.RunSecure("fade:strata", restack) end
end

--- Re-stack now (through the secure queue). modules/Anchor.lua calls it when a holder is built, which
--- can be after this module's own OnEnable stacked the fade frames.
RangeFade.SyncStrata = syncStrata

-- ── lifecycle ─────────────────────────────────────────────────────────────────────────────────

function RangeFade:OnEnable()
    for _, unit in ipairs(Units.LIST) do RangeFade.Parent(unit) end
    ready = true
    update()
    syncStrata()
end

-- Shown or hidden as one: secure buttons are parented to the fade frames, so under lockdown the
-- change waits for PLAYER_REGEN_ENABLED, and a later call under the same key replaces it.
local function showFades(on)
    NS.RunSecure("fade:shown", function()
        for _, f in pairs(fades) do
            if on then f:Show() else f:Hide() end
        end
    end)
end

function RangeFade:Suspend()
    suspended = true
    ev:UnregisterEvent("UNIT_IN_RANGE_UPDATE")
    listening = false
    refresh()
    showFades(false)
    logMode()
end

function RangeFade:Resume()
    suspended = false
    showFades(true)
    update()
end

--- Whether the classic frames' range event is registered.
function RangeFade.Listening()
    return listening
end

--- The unit -> party frame map the hooks read, as a copy keyed by unit (the diagnostics report).
function RangeFade.UnitMap()
    local map = {}
    for frame, unit in pairs(unitOf) do map[unit] = frame end
    return map
end

--- How many party frames carry this module's post-hooks. Hooks are never removed, so the count
--- only grows within a session.
function RangeFade.HookedCount()
    local n = 0
    for _ in pairs(hooked) do n = n + 1 end
    return n
end

--- What the fade is doing, for `/pfe status`: "off" (the setting, a suspend or preview), "idle" (no
--- frame system on screen), "range" (classic frames: this module's own UnitInRange check) or
--- "copy" (copied from the party frames).
function RangeFade.Mode()
    if not ready or not active() then return "off" end
    local id = Providers.ActiveId()
    if not id then return "idle" end
    return id == "blizzard-party" and "range" or "copy"
end

local function onChange()
    update()
    syncStrata()
end

ev:RegisterMessage(NS.MSG.LAYOUT, onChange)
ev:RegisterMessage(NS.MSG.VISIBILITY, onChange)
ev:RegisterMessage(NS.MSG.PROFILE, onChange)
ev:RegisterMessage(NS.MSG.CONFIG, function(_, section)
    if section == "general" or section == "master" then onChange() end
end)
