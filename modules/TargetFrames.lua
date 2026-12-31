local _, NS = ...

-- modules/TargetFrames.lua — what each party member is targeting (design spec §6.3). One secure button per
-- tracked unit acting on its target token (`target` for the player, `partyNtarget` otherwise);
-- clicking it targets that unit.
--
-- UPDATES: UNIT_TARGET per owner (RegisterUnitEvent on the button's own frame — not a deviation;
-- see Event Subscriptions in docs/ARCHITECTURE.md) repaints name, color, marker and health, PLUS
-- PLAYER_TARGET_CHANGED on the module's own target -- UNIT_TARGET does not fire for the player's
-- own target change -- which repaints the player's button alone; RAID_TARGET_UPDATE repaints
-- markers. A compound token gets no UNIT_HEALTH, so health comes from ONE repeating timer
-- that runs only while at least one button is SHOWN, and repaints only the shown ones. "Shown" is
-- the state driver's `[@partyNtarget,exists]`, which the client resolves securely; Lua's own
-- UnitExists on a compound token can come back secret in combat, and reading that as "exists"
-- repainted every hidden button five times a second (docs/perf-analysis/20260915-161824). The
-- buttons' OnShow/OnHide post-hooks start and stop the timer; they make no protected call.
-- With "Update health" off the bar is drawn full and the ticker runs only for the case below.
--
-- THE UNIT THAT HAS NOT RESOLVED. A button can be painted while its unit exists but the client has
-- not streamed it yet -- routine when someone joins the party, since the layout repaint lands
-- before the new member's target is known: a nil name, and an unknown reaction that reads as
-- hostile, so a blank red frame (owner-reported). No event follows -- UNIT_TARGET waits for the
-- owner to change target, and unit events such as UNIT_NAME_UPDATE are not dispatched for compound
-- tokens -- so such a button is marked pending and the ticker repaints it whole until it resolves.
--
-- THE TARGET OF TARGET (PFE#7): modules/TargetOfTarget.lua. Its token gets no event of its own, so
-- while the line is on the ticker below runs for it too and repaints it on every shown button; every
-- whole repaint paints it as well. (PFE-7's harmful auras were removed by the owner's ruling,
-- 2026-12-14, PFE-7b.)
--
-- COLOR: a player target in its class color when "Use class color" is on; an NPC by its reaction
-- when "Color NPCs by reaction" is on; the bar color as it draws otherwise (Element.FillColor). The
-- target's class, player-ness and reaction can each be secret: an unknown class falls through to that
-- bar color, an unknown reaction reads as hostile.

local Perf        = NS.Perf
local Compat      = NS.Compat
local Units       = NS.Units
local Element     = NS.Element
local UnitButtons = NS.UnitButtons
local TargetOfTarget = NS.TargetOfTarget
local L           = NS.L

local TargetFrames = NS.RegisterModule({ name = "TargetFrames" })
NS.TargetFrames = TargetFrames

local buttons = {}
TargetFrames.__buttons = buttons
local cfg, gen        -- the target section, and the general one; re-bound by rebind() (below)
local suspended = false

-- The two sections the upvalues hold, re-bound to the LIVE profile at every bulk entry (refreshAll,
-- reskinAll, syncEvents, the OnLooksChanged receiver), as CastBars' rebind() does (R6-PF1). AceDB's
-- SetProfile strips the OUTGOING profile of every value equal to its default, in place, and
-- adoptProfile's skin step (OnLooksChanged) and enable latch run before PROFILE is published, so a
-- reskin there read the profile left behind (PFE-4). Nil until OnEnable, which every guard relies on.
local function rebind()
    if cfg then cfg, gen = NS.db.profile.target, NS.db.profile.general end
    return cfg
end
local ticker, tickerInterval

-- The style one button draws with (PFE#5, core/UnitStyle.lua): the section itself, or its unit's
-- read-through view when the unit has a style of its own. Every style key a button paints is read
-- through this; the switches and the layout (enabled, clickToTarget, anchorMode) stay on `cfg`.
local function style(btn)
    return NS.UnitStyle.For("target", btn.unit)
end

local PREVIEW_MARKER = 8   -- skull
local FILL_TOKEN = "pf.targetFill"   -- core/SkinSetup.lua

-- ── color ─────────────────────────────────────────────────────────────────────────────────────

local function reactionColor(st, reaction)
    if reaction and reaction >= 5 then return st.friendlyColor end
    if reaction == 4 then return st.neutralColor end
    return st.hostileColor
end

local function paintColors(btn, token)
    local classToken = Compat.ClassToken(token)
    local isPlayer = Compat.IsPlayer(token)
    local resolve = Element.ClassResolver(isPlayer and classToken or nil)
    local st = style(btn)
    local r, g, b, a
    if isPlayer == false and st.colorReaction then
        r, g, b, a = Element.Stored(reactionColor(st, Compat.Reaction(token)))
    elseif isPlayer == nil and st.colorReaction then
        -- Player-ness itself unknown: reaction if it is plain, else the hostile swatch.
        r, g, b, a = Element.Stored(reactionColor(st, Compat.Reaction(token)))
    else
        r, g, b, a = Element.FillColor(st, resolve, FILL_TOKEN)
    end
    btn.bar:SetStatusBarColor(r, g, b, (a or 1) * (st.barAlpha or 1))
    Element.ApplyColors(btn, st, resolve)
end

-- ── painting ──────────────────────────────────────────────────────────────────────────────────

local function paintAll(btn)
    local token = btn.token
    -- Unresolved: the unit exists but the client has not streamed it yet -- a plain nil name, and
    -- with it an unknown reaction that reads as hostile. The ticker repaints until it resolves. A
    -- secret name IS resolved (the secret test comes first: a secret is never compared).
    local name = UnitName(token)
    btn.__pending = not Compat.IsSecret(name) and name == nil
    local st = style(btn)
    UnitButtons.Invalidate(btn)
    UnitButtons.RenderName(btn, token, st.showName)
    if gen.updateHealth then
        UnitButtons.RenderHealth(btn, token, st.showPercent)
    else
        UnitButtons.RenderFull(btn)
    end
    paintColors(btn, token)
    if st.showMarker then Compat.RaidMarker(btn.marker, token) else btn.marker:Hide() end
    TargetOfTarget.Paint(btn, st)
end

-- The preview's targets, one per unit, so every reaction swatch shows while unlocked (TS-2 of
-- docs/test-sim/2026-12-09/): an NPC at UnitReaction's scale (2 hostile, 4 neutral, 5 friendly), and on
-- party4 a player target. party1 stays hostile: it is the target the stand-in shows solo.
local PREVIEW_REACTION = { party1 = 2, party2 = 4, party3 = 5, player = 2 }

-- party3's NPC has a long name, so the cut before the percent shows on both clients (TS-2 of
-- docs/test-sim/2026-12-30/): longer than the bar at the default width and font size.
local PREVIEW_LABEL = { party3 = L["Preview target with a long name"] }

--- party4's player target: the library's first sample protagonist, the hunter (preview-mode, *Sample
--- characters*), or nil without LibKa0s-Sim-1.0. Sample() asks the client itself.
local function previewPlayerTarget()
    local Sim = LibStub and LibStub("LibKa0s-Sim-1.0", true)
    if not (Sim and Sim.Sample) then return nil end
    return Sim.Sample()[1]
end

--- A sample person's label in the shape a live player target draws (UnitButtons.RenderName): the
--- name alone on Retail, no realm; the first name and surname where names carry one (WoW Forever,
--- forever-quirks-§4). The label is cut with an ellipsis inside the bar, as a live name is (TS-3).
local function previewName(person)
    return person.surname ~= nil and person.fullName or person.name
end

-- The placeholder's name: the sample person's, or the unit's NPC label.
local function previewLabel(unit, person)
    if person then return previewName(person) end
    return PREVIEW_LABEL[unit] or L["Preview target"]
end

--- The preview's colors, through the live ladder: a reaction color first for an NPC placeholder; a
--- player target, or any placeholder with reaction off, takes the fill with "Use class color" showing
--- the class of the stand-in it describes (options-ui-§17, FB-PFE-01): the player's own for an NPC
--- placeholder, party4's player target its own. The player's own class is never secret.
local function previewColors(btn, reaction, classToken)
    if classToken == nil then
        local _, playerClass = UnitClass("player")
        classToken = type(playerClass) == "string" and playerClass or nil
    end
    local resolve = Element.ClassResolver(classToken)
    local st = style(btn)
    local r, g, b, a
    if reaction ~= nil and st.colorReaction then
        r, g, b, a = Element.Stored(reactionColor(st, reaction))
    else
        r, g, b, a = Element.FillColor(st, resolve, FILL_TOKEN)
    end
    btn.bar:SetStatusBarColor(r, g, b, (a or 1) * (st.barAlpha or 1))
    Element.ApplyColors(btn, st, resolve)
end

local function paintPreview(btn)
    local health = gen.updateHealth
    local st = style(btn)
    local reaction = PREVIEW_REACTION[btn.unit]
    local person = reaction == nil and previewPlayerTarget() or nil
    UnitButtons.RenderPreview(btn, previewLabel(btn.unit, person),
        health and 65 or 100, st.showName, health and st.showPercent)
    -- Without the library party4 has no person, and draws an NPC placeholder in the hostile color.
    previewColors(btn, person == nil and (reaction or 2) or nil, person and person.classFile)
    if st.showMarker and SetRaidTargetIconTexture then
        SetRaidTargetIconTexture(btn.marker, PREVIEW_MARKER)
        btn.marker:Show()
    else
        btn.marker:Hide()
    end
    TargetOfTarget.PaintPreview(btn, st)
end

-- ── the health ticker ─────────────────────────────────────────────────────────────────────────

local function featureOn()
    return not suspended and cfg.enabled and Element.MasterShows()
end

-- One shown button's share of a tick: a pending one repainted whole, otherwise its health and the
-- target of target when it is on. Answers whether it is still pending.
local function tickButton(btn)
    local t1 = Perf.on and debugprofilestop()
    if btn.__pending then
        paintAll(btn)
    else
        local st = style(btn)
        if gen.updateHealth then UnitButtons.RenderHealth(btn, btn.token, st.showPercent) end
        if TargetOfTarget.Wanted(st) then TargetOfTarget.Paint(btn, st) end
    end
    if t1 then Perf.Note("targetRender", debugprofilestop() - t1, "targetTick") end
    return btn.__pending
end

-- Whether any button's style wants the target of target: each unit may have its own.
local function totWanted()
    for _, unit in ipairs(Units.LIST) do
        if TargetOfTarget.Wanted(style(buttons[unit])) then return true end
    end
    return false
end

local function tick()
    local t0 = Perf.on and debugprofilestop()
    local any, pending = false, false
    for _, unit in ipairs(Units.LIST) do
        local btn = buttons[unit]
        if btn.__allowed and btn:IsVisible() then
            any = true
            if tickButton(btn) then pending = true end
        end
    end
    NS.CombatStats.targetTicks = (NS.CombatStats.targetTicks or 0) + 1
    if t0 then Perf.Note("targetTick", debugprofilestop() - t0) end
    if not any or (not pending and not gen.updateHealth and not totWanted()) then
        TargetFrames.UpdateTicker()
    end
end

-- Whether the ticker has something to do: the feature on, not previewing, and at least one allowed
-- button shown by its state driver that needs it -- for its health, for the target of target, or
-- because its unit had not resolved when it was painted (see paintAll).
local function tickerWanted()
    if not (featureOn() and not NS.State.preview) then return false end
    local always = gen.updateHealth
    for _, unit in ipairs(Units.LIST) do
        local btn = buttons[unit]
        if btn.__allowed and btn:IsVisible()
            and (always or btn.__pending or TargetOfTarget.Wanted(style(btn))) then
            return true
        end
    end
    return false
end

--- Run the ticker exactly while it has something to do, at the shared Target health update interval. A new
--- pace restarts a running ticker at it; before, it only took effect on the next start.
function TargetFrames.UpdateTicker()
    local want = tickerWanted()
    local interval = gen.tickInterval or 0.2
    if ticker and (not want or tickerInterval ~= interval) then
        NS.addon:CancelTimer(ticker)
        ticker, tickerInterval = nil, nil
        if not want then NS.Debug("Target", "health ticker stopped") end
    end
    if want and not ticker then
        ticker, tickerInterval = NS.addon:ScheduleRepeatingTimer(tick, interval), interval
        NS.Debug("Target", "health ticker started (every %ss)", interval)
    end
end

--- Whether the health ticker is running. No production caller; published for the headless suite.
function TargetFrames.TickerRunning()
    return ticker ~= nil
end

--- The running ticker's pace in seconds, or nil when it is not running. No production caller;
--- published for the headless suite.
function TargetFrames.TickerInterval()
    return tickerInterval
end

-- One pass of the ticker, for tests/perf.lua to measure without the timer library around it.
TargetFrames.__tick = tick

-- ── show decision, content, events ────────────────────────────────────────────────────────────

local function refresh(btn)
    -- Stood down, the driver is unregistered, not replaced with "hide" (slash-commands-§7); a
    -- feature that is merely off keeps its "hide" driver. Resume's refreshAll re-installs it.
    if suspended then
        btn.__allowed = false
        UnitButtons.Release(btn)
        return
    end
    local allowed = UnitButtons.Allowed(cfg, btn.unit)
    btn.__allowed = allowed
    UnitButtons.ApplyDriver(btn, UnitButtons.Driver(btn.token, allowed, NS.State.preview))
    if not allowed then return end
    if NS.State.preview then paintPreview(btn) else paintAll(btn) end
end

local function refreshAll()
    rebind()
    for _, unit in ipairs(Units.LIST) do refresh(buttons[unit]) end
    UnitButtons.LogPass("Target", cfg, buttons)
    TargetFrames.UpdateTicker()
end

-- Who the owner targets, CHANGE-GATED per button (debug-logging-§9, quiet steady state): the client
-- re-sends UNIT_TARGET with the target unchanged, and PLAYER_TARGET_CHANGED lands here too, so an
-- ungated line repeated through a whole pull. The name may be secret: it is stringified FIRST
-- (<secret>), so the comparison never touches a secret value, and two secret targets in a row read
-- as one; the [Combat] rollup's targetEvents counts every event whatever the log shows. The console's
-- gate holds the repeat, per button. Guarded so nothing is built with debug off: UnitName is a call
-- per UNIT_TARGET otherwise.
local function logTarget(btn)
    if not NS.State.debug then return end
    -- Compared with nil, never truth-tested: the name may be secret (docs/midnight-quirks.md §2).
    local name = Compat.UnitCharacterName(btn.token)
    local label = name ~= nil and NS.SafeToString(name) or "nothing"
    NS.DebugChanged("Target:" .. btn.unit, "Target", "%s targets %s", btn.unit, label)
end

local function onEvent(btn)
    if not btn.__allowed or NS.State.preview then return end
    local t0 = Perf.on and debugprofilestop()
    paintAll(btn)
    TargetFrames.UpdateTicker()
    NS.CombatStats.targetEvents = (NS.CombatStats.targetEvents or 0) + 1
    if t0 then Perf.Note("targetEvent", debugprofilestop() - t0) end
    logTarget(btn)
end

-- The module's own bus target. Hoisted above syncEvents, which holds the two unfiltered events on
-- it while the feature is on and in a party; the message receivers are registered at the bottom.
local ev = NS.NewBusTarget()
TargetFrames.__ev = ev
local moduleListening = false
local moduleEvents   -- event -> handler, filled in at the bottom of the file

-- PLAYER_TARGET_CHANGED and RAID_TARGET_UPDATE follow the same answer as the per-owner UNIT_TARGET
-- registrations, so solo and feature-off pay no dispatch for them (review F-017). Re-registered
-- only when that answer flips.
local function syncModuleEvents(on)
    on = on and true or false
    if on == moduleListening then return end
    for event, handler in pairs(moduleEvents) do
        if on then
            NS.SafeRegisterEvent(ev, event, handler, NS.RejectedEvents)
        else
            ev:UnregisterEvent(event)
        end
    end
    moduleListening = on
end

local function syncEvents()
    rebind()
    local on = featureOn() and Units.InParty()
    syncModuleEvents(on)
    for _, unit in ipairs(Units.LIST) do
        local btn = buttons[unit]
        if on and Units.IsIncluded(unit) then
            if not btn.__registered then
                NS.SafeRegisterUnitEvent(btn, "UNIT_TARGET", NS.RejectedEvents, unit)
                btn.__registered = true
            end
        elseif btn.__registered then
            btn:UnregisterAllEvents()
            btn.__registered = false
        end
    end
end

-- One allowed button's colors, as they draw now.
local function recolor(btn)
    if not btn.__allowed then return end
    if NS.State.preview then previewColors(btn) else paintColors(btn, btn.token) end
end

local function reskinAll()
    rebind()
    -- Size and anchors on a secure button are protected: the whole restyle is one secure write.
    NS.RunSecure("target:reskin", function()
        local t0 = Perf.on and debugprofilestop()
        for _, unit in ipairs(Units.LIST) do
            local btn = buttons[unit]
            local st = style(btn)
            -- S.HudFont puts a font object on the text, so its color goes back on after.
            if Element.Reskin(btn, st, nil) then recolor(btn) end
            TargetOfTarget.Layout(btn, st)
        end
        if t0 then Perf.Note("reskin", debugprofilestop() - t0) end
    end)
    for _, unit in ipairs(Units.LIST) do UnitButtons.ApplyClicks(buttons[unit], cfg.clickToTarget) end
end

local function reconfigure()
    reskinAll()
    syncEvents()
    refreshAll()
end

-- ── lifecycle ─────────────────────────────────────────────────────────────────────────────────

-- A button the state driver shows or hides may start or stop the ticker. Resolved at call time.
local function onVisibility()
    if cfg then TargetFrames.UpdateTicker() end
end

function TargetFrames:OnEnable()
    cfg, gen = NS.db.profile.target, NS.db.profile.general
    for _, unit in ipairs(Units.LIST) do
        local btn = UnitButtons.Create("Target", unit, Units.TARGET[unit])
        TargetOfTarget.Build(btn, Units.TARGET[unit] .. "target")
        btn:SetScript("OnEvent", onEvent)
        btn:HookScript("OnShow", onVisibility)
        btn:HookScript("OnHide", onVisibility)
        buttons[unit] = btn
    end
    NS.Anchor.Register({
        key = "target", label = L["Target frames"], secure = true, elements = buttons,
        -- LIVE reads, never the `cfg` upvalue: this feature's PROFILE handler may run after
        -- Anchor's (modules/Anchor.lua, placementOf).
        config = function() return NS.db.profile.target end,
        slotSize = function()
            local scale = NS.GetSetting("scale") or 1
            local c = NS.db.profile.target
            return (c.width or 110) * scale, (c.height or 20) * scale
        end,
        defaultPosition = { "CENTER", 220, -180 },
    })
    reconfigure()
    NS.Anchor.Apply("target")
end

function TargetFrames:Suspend()
    suspended = true
    syncEvents()
    refreshAll()
end

function TargetFrames:Resume()
    suspended = false
    syncEvents()
    refreshAll()
end

local function whenReady(fn)
    return function(...) if cfg then fn(...) end end
end

ev:RegisterMessage(NS.MSG.CONFIG, whenReady(function(_, section)
    if section == "target" or section == "master" then
        reconfigure()
    elseif section == "general" then
        syncEvents()
        refreshAll()
    end
end))
ev:RegisterMessage(NS.MSG.PROFILE, whenReady(function()
    cfg, gen = NS.db.profile.target, NS.db.profile.general
    reconfigure()
end))
-- VISIBILITY also carries the party flip (core/PartyFrameEnhanced.lua), so events follow it.
ev:RegisterMessage(NS.MSG.VISIBILITY, whenReady(function()
    syncEvents()
    refreshAll()
end))
ev:RegisterMessage(NS.MSG.LAYOUT, whenReady(refreshAll))

-- A skin switch, a font or texture override, or EllesmereUI's looks moving restyles every target frame
-- (skinning-§6): the media keys a companion follows resolve anew. Through reskinAll, so the restyle
-- of these secure buttons stays one RunSecure write, deferred to combat's end under lockdown
-- (Risks R1). Not a bus message: the library owns the notification, and a hidden, stood-down
-- element restyled here is drawn right when it comes back. The colors are no secure write and move
-- at once, whether or not a media key did.
NS.Skin.OnLooksChanged(function()
    if not rebind() then return end
    reskinAll()
    for _, unit in ipairs(Units.LIST) do recolor(buttons[unit]) end
end)

-- THE PLAYER'S OWN TARGET. `UNIT_TARGET` fires when a PARTY member's target changes and NOT when
-- the player's does -- that is `PLAYER_TARGET_CHANGED`, which carries no unit argument. The
-- per-owner registration above therefore covered four of the five tracked units, and the player's
-- own button sat on whatever it last painted: every other frame tracked correctly while the
-- player's showed a stale name, or a red bar with no name at all, since an unknown reaction reads
-- as hostile (the color note at the top of this file). Reported from a live party.
--
-- ON THE MODULE'S OWN TARGET, not on the button, and that is the difference between this and the
-- per-owner registrations. An unfiltered event has no unit to filter by, so `RegisterUnitEvent`
-- cannot carry it; putting a bare `RegisterEvent` on all five buttons would repaint all five on
-- every target change, four of them for a change that is none of their business. One registration
-- on `ev` repaints exactly the one button whose owner moved -- the same shape RAID_TARGET_UPDATE
-- uses for an event that genuinely concerns everyone. Both are held by syncModuleEvents above.
moduleEvents = {
    PLAYER_TARGET_CHANGED = whenReady(function()
        local btn = buttons.player
        if btn then onEvent(btn) end
    end),
    -- Markers change for every unit at once; one repaint pass over the shown frames.
    RAID_TARGET_UPDATE = whenReady(function()
        if NS.State.preview then return end
        for _, unit in ipairs(Units.LIST) do
            local btn = buttons[unit]
            if btn.__allowed and style(btn).showMarker then Compat.RaidMarker(btn.marker, btn.token) end
        end
    end),
}
