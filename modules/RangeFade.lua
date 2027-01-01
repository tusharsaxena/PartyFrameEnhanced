local _, NS = ...

-- modules/RangeFade.lua — every element fades when its party member is out of range (General >
-- All elements > Out-of-range fade > "Out-of-range fade"): Off, Copy party frame (the default: the
-- alpha the member's party frame is drawn at) or Own range check (this module's spell check, at a
-- per-feature opacity; PFE#13).
--
-- TWO FADE FRAMES DEEP. Each unit has one plain fade frame of this module's, and under it one plain
-- FEATURE fade frame per feature (castbar, target, pet); each element is parented to its unit's
-- feature fade frame. Copy party frame writes only the unit's fade frame, Own range check only the
-- feature fade frames, so the two never fight. The client multiplies a parent's alpha into its
-- children's, so the elements keep every alpha of their own -- the Master alpha, the mid-combat
-- reshuffle fade (modules/Anchor.lua), the cast bar's fade-out -- untouched. That split is not a
-- nicety: the alpha copied below can be SECRET, and a secret cannot be multiplied in Lua.
-- The fade frames are plain and never moved; the unit fade frames are shown whenever the addon is up
-- and hidden on stand-down, the feature fade frames with them. The secure target
-- and pet buttons are parented to the feature fade frames at creation (OnEnable, out of combat), so
-- the hide and the show go through the secure queue; alpha is not a protected property.
--
-- OWN RANGE CHECK (Own range check). A friendly spell per class, best first, and a resurrect for a
-- dead member, asked through C_Spell.IsSpellInRange; UnitInRange (~40 yards) where the class has no
-- such spell or the spell cannot answer (nil). EllesmereUI's UpdateButtonRange is the model. A
-- secret answer only ever reaches a frame through SetAlphaFromBoolean (Compat.AlphaFromBool) and is
-- never compared. Every spell is resolved at OnEnable and on SPELLS_CHANGED to the highest rank the
-- player knows (WoW Forever gives every rank its own spell id, docs/forever-quirks.md). Spell range
-- has no event, so while a spell is in use a 0.5 s ticker re-asks; UNIT_IN_RANGE_UPDATE covers the
-- UnitInRange path. Target frames use the range to the party member, not to the member's target
-- (the owner's ruling, 2026-12-13).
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
-- alpha for the frame's next call. GetAlpha is read back from a fade frame for the diagnostics
-- report alone (RangeFade.AlphaNow), and nothing here acts on it.
--
-- Full alpha whenever the fade does not apply: the setting off, the addon or a perf run suspending
-- it, preview mode, or a unit with no party frame. One exception in preview mode: under Own range
-- check, party4's placeholder is the member out of range, each of its feature fade frames at that
-- feature's opacity (preview-mode's *Exception*: a placeholder may carry its own state), so the three
-- opacities can be judged while unlocked. No range is read and no ticker runs while previewing.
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
local OWN_TICK = 0.5               -- seconds between spell-range checks (EllesmereUI's refiner pace)

-- The features, each with its feature fade frame and its Own range check opacity row.
local FEATURES = { "castbar", "target", "pet" }
local ALPHA_PATH = {
    castbar = "general.rangeAlphaCast", target = "general.rangeAlphaTarget", pet = "general.rangeAlphaPet",
}

-- Own range check's spells per class, best first. Every id is checked against the spellbook, so one
-- list serves both clients: an id the player does not know is skipped. Retail ids from EllesmereUI's
-- tables (FRIENDLY_SPELL_BY_CLASS, RANGE_HEAL, REZ_SPELL_BY_CLASS), Forever's from its
-- FOREVER_HEAL_SPELLS; each resolves to the highest rank known (resolve below).
local FRIENDLY_SPELLS = {
    PRIEST  = { 2061, 2050 },     -- Flash Heal, Lesser Heal
    PALADIN = { 19750, 635 },     -- Flash of Light, Holy Light
    SHAMAN  = { 8004, 331 },      -- Healing Surge (Forever: Lesser Healing Wave), Healing Wave
    DRUID   = { 8936, 5185 },     -- Regrowth, Healing Touch
    MONK    = { 116670 },         -- Vivify
    EVOKER  = { 361469 },         -- Living Flame (~25 yards, 30 talented)
    ROGUE   = { 36554 },          -- Shadowstep (25 yards)
}
local REZ_SPELLS = {
    PRIEST      = { 2006 },            -- Resurrection
    PALADIN     = { 461622, 7328 },    -- Intercession (Retail), Redemption (Forever)
    SHAMAN      = { 2008 },            -- Ancestral Spirit
    DRUID       = { 20484 },           -- Rebirth
    MONK        = { 115178 },          -- Resuscitate
    DEATHKNIGHT = { 61999 },           -- Raise Ally
    WARLOCK     = { 20707 },           -- Soulstone
    EVOKER      = { 361227 },          -- Return
}
-- No party frame to copy: Blizzard's unit frames' strata.
local FALLBACK_STRATA = LAYERS.STRATA.HOST_FALLBACK
-- general.strata's choices, lowercase for the CLI, as the client spells them.
local STRATA = LAYERS.PLAYER_STRATA

local fades = {}                                         -- unit → fade frame
local featureFades = {}                                  -- unit → feature → feature fade frame
local unitOf = {}                                        -- party frame → the unit it shows now
local hooked = setmetatable({}, { __mode = "k" })        -- party frames already post-hooked
local suspended = false
local listening = false
local ready = false                                      -- OnEnable has run (the DB exists)
local stacked = {}                                       -- unit → "STRATA:level" last applied
local holderStacked = setmetatable({}, { __mode = "k" }) -- holder → "STRATA:level" last applied
local friendlySpell, rezSpell                            -- Own range check's resolved spell ids
local ownLast = {}                                       -- unit → the plain flag last applied (own)
local alphas = {}                                        -- feature → its Own range check opacity
local ticking = false                                    -- the Own range check ticker's handle
local spellsListening = false

local function unitFade(unit)
    local f = fades[unit]
    if not f then
        f = CreateFrame("Frame", "PartyFrameEnhanced_Fade_" .. unit, UIParent)
        fades[unit] = f
    end
    return f
end

--- The frame `unit`'s `feature` element ("castbar", "target", "pet") is parented to: that feature's
--- fade frame, a child of the unit's fade frame. With no feature, the unit's fade frame itself (the
--- stacking root). Created on first ask, by this module's and the features' OnEnable.
function RangeFade.Parent(unit, feature)
    local f = unitFade(unit)
    if not feature then return f end
    local byFeature = featureFades[unit]
    if not byFeature then
        byFeature = {}
        featureFades[unit] = byFeature
    end
    local ff = byFeature[feature]
    if not ff then
        ff = CreateFrame("Frame", "PartyFrameEnhanced_Fade_" .. unit .. "_" .. feature, f)
        byFeature[feature] = ff
    end
    return ff
end

--- The stored fade mode: "off", "copy" (Copy party frame) or "own" (Own range check). Anything
--- else reads as the default, "copy".
function RangeFade.Setting()
    local m = NS.GetSetting("general.rangeFadeMode")
    if m == "off" or m == "own" then return m end
    return "copy"
end

local function active()
    return not suspended and RangeFade.Setting() ~= "off"
        and NS.GetSetting("enabled") == true and not NS.State.preview
end

local function own()
    return RangeFade.Setting() == "own"
end

-- The preview's out-of-range placeholder under Own range check (TS-1, docs/test-sim/2026-12-14/):
-- party4, already the preview's odd one out (the interrupted cast, the player target).
local PREVIEW_OUT = "party4"

local function previewOwn()
    return NS.State.preview and not suspended and own() and NS.GetSetting("enabled") == true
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
        NS.DebugOnce("Fade:refused:flag", "Fade", "copied opacity refused: using the frame's own flag")
    else
        fade:SetAlpha(1)
        NS.DebugOnce("Fade:refused:full", "Fade", "copied opacity refused: full opacity until the frame's next change")
    end
end

-- The unit whose fade a hooked frame's call should move, or nil when it moves none.
local function hookTarget(frame)
    local unit = unitOf[frame]
    if not unit or not active() or own() or classic() then return nil end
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

-- ── Own range check ───────────────────────────────────────────────────────────────────────────

local function pick(list)
    if not list then return nil end
    for _, id in ipairs(list) do
        local spell = Compat.KnownSpell(id)
        if spell then return spell end
    end
    return nil
end

--- Resolve Own range check's two spells for the player's class: the friendly spell and the
--- resurrect, each the highest rank known, or nil. Runs at OnEnable and on SPELLS_CHANGED.
function RangeFade.ResolveSpells()
    local _, class = UnitClass("player")
    friendlySpell, rezSpell = pick(FRIENDLY_SPELLS[class]), pick(REZ_SPELLS[class])
    for k in pairs(ownLast) do ownLast[k] = nil end
    return friendlySpell, rezSpell
end

--- The resolved spells (friendly, resurrect), each an id or nil: the diagnostics report.
function RangeFade.Spells()
    return friendlySpell, rezSpell
end

--- Whether `unit` is in the player's range by Own range check: true, false, or a SECRET boolean
--- (never compared; it goes to SetAlphaFromBoolean). The player and a unit that does not exist are
--- in range. A dead member is measured by the resurrect, a living one by the friendly spell, and
--- either falls back to UnitInRange where the spell is missing or answers nil.
function RangeFade.InRange(unit)
    if unit == "player" or not UnitExists(unit) then return true end
    local dead = UnitIsDeadOrGhost(unit)
    local r
    if not Compat.IsSecret(dead) and dead then
        r = rezSpell and Compat.SpellInRange(rezSpell, unit)
    else
        r = friendlySpell and Compat.SpellInRange(friendlySpell, unit)
    end
    -- The secret test comes first, so the nil test never touches a secret.
    if Compat.IsSecret(r) then return r end
    if r == true or r == false then return r end
    local inRange, checked = UnitInRange(unit)
    if Compat.IsSecret(inRange) then return inRange end
    if Compat.IsSecret(checked) then return true end
    return not (checked and not inRange)
end

--- The alpha `unit`'s fade frame, or its `feature`'s, is drawn at now, for the diagnostics report: a
--- number to two decimals, a SECRET one as the client gave it, or "unreadable". Nothing acts on it.
function RangeFade.AlphaNow(unit, feature)
    local f = fades[unit]
    if f and feature then f = featureFades[unit] and featureFades[unit][feature] end
    if not f then return "-" end
    local ok, a = pcall(f.GetAlpha, f)
    if not ok then return "unreadable" end
    if Compat.IsSecret(a) or type(a) ~= "number" then return a end
    return math.floor(a * 100 + 0.5) / 100
end

--- The features with a fade frame of their own, in the order the report prints them.
RangeFade.FEATURES = FEATURES

local SECRET_MARK = {}   -- ownLast's value after a secret flag: never equal to a plain one

local function featuresFull(unit)
    ownLast[unit] = nil
    local byFeature = featureFades[unit]
    if not byFeature then return end
    for _, ff in pairs(byFeature) do ff:SetAlpha(1) end
end

-- One unit's feature fade frames by Own range check. A plain flag that has not changed since the
-- last write writes nothing, so a steady party costs one range read per unit per tick.
local function ownAlpha(unit)
    local byFeature = featureFades[unit]
    if not byFeature then return end
    local flag = RangeFade.InRange(unit)
    local secret = Compat.IsSecret(flag)
    if not secret and ownLast[unit] == flag then return end
    ownLast[unit] = secret and SECRET_MARK or flag
    for feature, ff in pairs(byFeature) do
        Compat.AlphaFromBool(ff, flag, 1, alphas[feature] or CLASSIC_OUT_OF_RANGE)
    end
end

-- The three opacities, read once per update rather than on every tick.
local function readAlphas()
    for _, feature in ipairs(FEATURES) do
        local a = NS.GetSetting(ALPHA_PATH[feature])
        alphas[feature] = (type(a) == "number" and a >= 0 and a <= 1) and a or CLASSIC_OUT_OF_RANGE
    end
end

-- One unit's feature fade frames in the preview under Own range check: PREVIEW_OUT at each feature's
-- opacity, every other unit full, through the same write a live plain flag takes. No range is read.
local function previewAlpha(unit)
    ownLast[unit] = nil
    local byFeature = featureFades[unit]
    if not byFeature then return end
    local inRange = unit ~= PREVIEW_OUT
    for feature, ff in pairs(byFeature) do
        Compat.AlphaFromBool(ff, inRange, 1, alphas[feature] or CLASSIC_OUT_OF_RANGE)
    end
end

-- ── applying ──────────────────────────────────────────────────────────────────────────────────

local function apply(unit)
    local fade = fades[unit]
    if not fade then return end
    if previewOwn() then
        fade:SetAlpha(1)
        previewAlpha(unit)
        return
    end
    local frame = Providers.FrameFor(unit)
    if active() and own() then
        -- Own range check asks the game, not the party frame: a member with no frame on screen is
        -- still measured.
        fade:SetAlpha(1)
        ownAlpha(unit)
        return
    end
    featuresFull(unit)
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
            if active() and not own() and not classic() then hookFrame(frame) end
        end
        apply(unit)
    end
end

local ev = NS.NewBusTarget()
RangeFade.__ev = ev

local function onRange(_, unit)
    if not (fades[unit] and Units.INDEX[unit] and active()) then return end
    if own() then
        ownAlpha(unit)
    elseif classic() and Providers.FrameFor(unit) then
        classicAlpha(fades[unit], unit)
    end
end

-- The Own range check ticker: spell range has no event.
local function tickOwn()
    if not (active() and own()) then return end
    for _, unit in ipairs(Units.LIST) do ownAlpha(unit) end
end

RangeFade.__tick = tickOwn   -- test seam only (tests/test_rangefade.lua drives the ticker by hand)

local function stopTicker()
    if ticking then
        NS.addon:CancelTimer(ticking)
        ticking = false
    end
end

local syncEvents, logMode

local function onSpellsChanged()
    RangeFade.ResolveSpells()
    syncEvents()
    logMode()
    if active() and own() then
        for _, unit in ipairs(Units.LIST) do ownAlpha(unit) end
    end
end

-- UNIT_IN_RANGE_UPDATE only while it can matter: the fade on, in a party, on the classic frames or
-- on Own range check. Own range check adds SPELLS_CHANGED (a new rank or spec re-resolves its
-- spells) and, while it has a spell to ask, the ticker.
syncEvents = function()
    local ownOn = active() and own()
    local want = active() and Units.InParty() and (own() or classic())
    if want ~= listening then
        listening = want
        if want then
            NS.SafeRegisterEvent(ev, "UNIT_IN_RANGE_UPDATE", onRange, NS.RejectedEvents)
        else
            ev:UnregisterEvent("UNIT_IN_RANGE_UPDATE")
        end
    end
    if ownOn ~= spellsListening then
        spellsListening = ownOn
        if ownOn then
            NS.SafeRegisterEvent(ev, "SPELLS_CHANGED", onSpellsChanged, NS.RejectedEvents)
        else
            ev:UnregisterEvent("SPELLS_CHANGED")
        end
    end
    local tick = want and own() and (friendlySpell ~= nil or rezSpell ~= nil)
    if tick and not ticking then
        ticking = NS.addon:ScheduleRepeatingTimer(tickOwn, OWN_TICK)
    elseif not tick then
        stopTicker()
    end
end

-- What Own range check measures with. No spell is the UnitInRange path: a class that has none, or a
-- player who knows none of them yet.
local function spellsText()
    if friendlySpell or rezSpell then
        return (", spells: heal %s, resurrect %s"):format(friendlySpell or "none", rezSpell or "none")
    end
    local _, class = UnitClass("player")
    if FRIENDLY_SPELLS[class] or REZ_SPELLS[class] then return ", spells: none known" end
    return ", spells: none for this class"
end

-- What the fade is doing, CHANGE-GATED (debug-logging-§9, quiet steady state) through the console's
-- gate: update runs on every LAYOUT, VISIBILITY, PROFILE and general CONFIG, and nearly all of them
-- leave the mode alone.
logMode = function()
    if not NS.State.debug then return end
    local mode = RangeFade.Mode()
    NS.DebugChanged("Fade:mode", "Fade", "%s", ("%s, listening %s, %d frame(s) hooked%s"):format(
        mode, listening and "yes" or "no", RangeFade.HookedCount(), mode == "own" and spellsText() or ""))
end

local function update()
    if not ready then return end
    readAlphas()
    -- A new opacity or mode re-writes every feature fade frame, not only the changed ones.
    for k in pairs(ownLast) do ownLast[k] = nil end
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
    for _, unit in ipairs(Units.LIST) do
        for _, feature in ipairs(FEATURES) do RangeFade.Parent(unit, feature) end
    end
    RangeFade.ResolveSpells()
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
        for _, byFeature in pairs(featureFades) do
            for _, f in pairs(byFeature) do
                if on then f:Show() else f:Hide() end
            end
        end
    end)
end

function RangeFade:Suspend()
    suspended = true
    ev:UnregisterEvent("UNIT_IN_RANGE_UPDATE")
    ev:UnregisterEvent("SPELLS_CHANGED")
    listening, spellsListening = false, false
    stopTicker()
    refresh()
    showFades(false)
    logMode()
end

function RangeFade:Resume()
    suspended = false
    showFades(true)
    update()
end

--- Whether the range event is registered (the classic frames, or Own range check).
function RangeFade.Listening()
    return listening
end

--- Whether Own range check's spell-range ticker is running.
function RangeFade.Ticking()
    return ticking ~= false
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

--- What the fade is doing, for `/pfe status`: "off" (the setting, a suspend or preview), "own" (Own
--- range check), "idle" (no frame system on screen), "range" (Copy party frame on the classic
--- frames, which do not fade: this module's own UnitInRange check) or "copy" (copied from the party
--- frames).
function RangeFade.Mode()
    if not ready or not active() then return "off" end
    if own() then return "own" end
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
