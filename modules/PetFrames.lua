local _, NS = ...

-- modules/PetFrames.lua — each party member's pet (design spec §6.5). One secure button per tracked unit
-- acting on its pet token (`pet` for the player, `partypetN` otherwise); clicking it targets the pet.
--
-- UPDATES are all events, no ticker: UNIT_PET on the owner (a pet summoned, dismissed or swapped)
-- repaints everything; UNIT_HEALTH / UNIT_MAXHEALTH / UNIT_NAME_UPDATE on the pet token repaint what
-- they name. Both are RegisterUnitEvent on the button's own frame (not a deviation; see Event
-- Subscriptions in docs/ARCHITECTURE.md). RAID_TARGET_UPDATE repaints the markers, one pass on the
-- module's own target.
--
-- COLOR: the stored bar color, or the OWNER's class color with "Use class color" on — the pet frame
-- describes a party member's pet, and the owner's class is what identifies whose it is. An owner is
-- a party member, whose class is never secret.

local Perf        = NS.Perf
local Compat      = NS.Compat
local Units       = NS.Units
local Element     = NS.Element
local UnitButtons = NS.UnitButtons
local L           = NS.L

local PetFrames = NS.RegisterModule({ name = "PetFrames" })
NS.PetFrames = PetFrames

local buttons = {}
PetFrames.__buttons = buttons
local cfg, gen        -- the pet section, and the general one; re-bound by rebind() (below)
local suspended = false

-- The two sections the upvalues hold, re-bound to the LIVE profile at every bulk entry (refreshAll,
-- reskinAll, syncEvents, the OnLooksChanged receiver), as CastBars' rebind() does (R6-PF1). AceDB's
-- SetProfile strips the OUTGOING profile of every value equal to its default, in place, and
-- adoptProfile's skin step (OnLooksChanged) and enable latch run before PROFILE is published, so a
-- reskin there read the profile left behind (PFE-4). Nil until OnEnable, which every guard relies on.
local function rebind()
    if cfg then cfg, gen = NS.db.profile.pet, NS.db.profile.general end
    return cfg
end

-- The style one button draws with (PFE#5, core/UnitStyle.lua): the section itself, or its unit's
-- read-through view when the unit has a style of its own. Every style key a button paints is read
-- through this; the switches and the layout (enabled, clickToTarget, anchorMode) stay on `cfg`.
local function style(btn)
    return NS.UnitStyle.For("pet", btn.unit)
end

local HEALTH_EVENTS = { UNIT_HEALTH = true, UNIT_MAXHEALTH = true }
local PREVIEW_MARKER = 8   -- skull

local function paintColors(btn)
    local resolve = Element.UnitResolver(btn, btn.unit)
    local st = style(btn)
    local r, g, b, a = Element.FillColor(st, resolve, "pf.petFill")
    btn.bar:SetStatusBarColor(r, g, b, (a or 1) * (st.barAlpha or 1))
    Element.ApplyColors(btn, st, resolve)
end

local function paintAll(btn)
    local st = style(btn)
    UnitButtons.Invalidate(btn)
    UnitButtons.RenderName(btn, btn.token, st.showName)
    if gen.updateHealth then
        UnitButtons.RenderHealth(btn, btn.token, st.showPercent)
    else
        UnitButtons.RenderFull(btn)
    end
    paintColors(btn)
    if st.showMarker then Compat.RaidMarker(btn.marker, btn.token) else btn.marker:Hide() end
end

local function paintPreview(btn)
    local health = gen.updateHealth
    local st = style(btn)
    UnitButtons.RenderPreview(btn, L["Preview pet"], health and 80 or 100, st.showName,
        health and st.showPercent)
    paintColors(btn)
    if st.showMarker and SetRaidTargetIconTexture then
        SetRaidTargetIconTexture(btn.marker, PREVIEW_MARKER)
        btn.marker:Show()
    else
        btn.marker:Hide()
    end
end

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
    UnitButtons.LogPass("Pet", cfg, buttons)
end

-- The owner's pet, CHANGE-GATED per button (debug-logging-§9, quiet steady state): the client can send
-- UNIT_PET with the same pet still behind the token, and an ungated line repeats with it.
-- Stringified FIRST, so a secret name is compared as <secret> and never raw. The console's gate holds
-- the repeat, per button. The name is compared with nil, never truth-tested: it may be secret
-- (docs/midnight-quirks.md §2), and an `x or "none"` would truth-test it.
local function logPet(btn)
    if not NS.State.debug then return end
    local name = Compat.UnitCharacterName(btn.token)
    local label = name ~= nil and NS.SafeToString(name) or "none"
    NS.DebugChanged("Pet:" .. btn.unit, "Pet", "%s pet: %s", btn.unit, label)
end

local function onEvent(btn, event)
    if not btn.__allowed or NS.State.preview then return end
    local t0 = Perf.on and debugprofilestop()
    if HEALTH_EVENTS[event] then
        UnitButtons.RenderHealth(btn, btn.token, style(btn).showPercent)
    elseif event == "UNIT_NAME_UPDATE" then
        UnitButtons.RenderName(btn, btn.token, style(btn).showName)
    else
        paintAll(btn)   -- UNIT_PET: a different pet (or none) behind the token
        logPet(btn)
    end
    if t0 then Perf.Note("petEvent", debugprofilestop() - t0) end
end

-- What a button listens for: nothing (false), its owner and name ("name"), or those plus the pet's
-- health ("health"). Re-registered only when that answer changes.
local function wantedEvents(on, unit)
    if not (on and Units.IsIncluded(unit)) then return false end
    return gen.updateHealth and "health" or "name"
end

-- The module's own bus target. Hoisted above syncEvents, which holds RAID_TARGET_UPDATE on it
-- while the feature is on and in a party; the message receivers are registered at the bottom.
local ev = NS.NewBusTarget()
PetFrames.__ev = ev
local moduleListening = false
local onRaidTarget   -- RAID_TARGET_UPDATE's handler, defined at the bottom of the file

-- RAID_TARGET_UPDATE follows the same answer as the per-button registrations, so solo and
-- feature-off pay no dispatch for it (review F-017). Re-registered only when that answer flips.
local function syncModuleEvents(on)
    on = on and true or false
    if on == moduleListening then return end
    if on then NS.SafeRegisterEvent(ev, "RAID_TARGET_UPDATE", onRaidTarget, NS.RejectedEvents)
    else ev:UnregisterEvent("RAID_TARGET_UPDATE") end
    moduleListening = on
end

local function syncEvents()
    rebind()
    local on = not suspended and cfg.enabled and Element.MasterShows() and Units.InParty()
    syncModuleEvents(on)
    for _, unit in ipairs(Units.LIST) do
        local btn = buttons[unit]
        local want = wantedEvents(on, unit)
        if (btn.__registered or false) ~= want then
            btn:UnregisterAllEvents()
            if want then
                local rejected = NS.RejectedEvents
                NS.SafeRegisterUnitEvent(btn, "UNIT_PET", rejected, unit)
                NS.SafeRegisterUnitEvent(btn, "UNIT_NAME_UPDATE", rejected, btn.token)
                if want == "health" then
                    NS.SafeRegisterUnitEvent(btn, "UNIT_HEALTH", rejected, btn.token)
                    NS.SafeRegisterUnitEvent(btn, "UNIT_MAXHEALTH", rejected, btn.token)
                end
            end
            btn.__registered = want
        end
    end
end

-- One allowed button's colors, as they draw now.
local function recolor(btn)
    if btn.__allowed then paintColors(btn) end
end

local function reskinAll()
    rebind()
    NS.RunSecure("pet:reskin", function()
        local t0 = Perf.on and debugprofilestop()
        for _, unit in ipairs(Units.LIST) do
            -- S.HudFont puts a font object on the text, so its color goes back on after.
            local btn = buttons[unit]
            if Element.Reskin(btn, style(btn), nil) then recolor(btn) end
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

function PetFrames:OnEnable()
    cfg, gen = NS.db.profile.pet, NS.db.profile.general
    for _, unit in ipairs(Units.LIST) do
        local btn = UnitButtons.Create("Pet", unit, Units.PET[unit])
        btn:SetScript("OnEvent", onEvent)
        buttons[unit] = btn
    end
    NS.Anchor.Register({
        key = "pet", label = L["Pet frames"], secure = true, elements = buttons,
        -- LIVE reads, never the `cfg` upvalue: this feature's PROFILE handler may run after
        -- Anchor's (modules/Anchor.lua, placementOf).
        config = function() return NS.db.profile.pet end,
        slotSize = function()
            local scale = NS.GetSetting("scale") or 1
            local c = NS.db.profile.pet
            return (c.width or 80) * scale, (c.height or 14) * scale
        end,
        defaultPosition = { "CENTER", -220, -180 },
    })
    reconfigure()
    NS.Anchor.Apply("pet")
end

function PetFrames:Suspend()
    suspended = true
    syncEvents()
    refreshAll()
end

function PetFrames:Resume()
    suspended = false
    syncEvents()
    refreshAll()
end

local function whenReady(fn)
    return function(...) if cfg then fn(...) end end
end

ev:RegisterMessage(NS.MSG.CONFIG, whenReady(function(_, section)
    if section == "pet" or section == "master" then
        reconfigure()
    elseif section == "general" then
        syncEvents()
        refreshAll()
    end
end))
ev:RegisterMessage(NS.MSG.PROFILE, whenReady(function()
    cfg, gen = NS.db.profile.pet, NS.db.profile.general
    reconfigure()
end))
-- VISIBILITY also carries the party flip (core/PartyFrameEnhanced.lua), so events follow it.
ev:RegisterMessage(NS.MSG.VISIBILITY, whenReady(function()
    syncEvents()
    refreshAll()
end))
ev:RegisterMessage(NS.MSG.LAYOUT, whenReady(refreshAll))

-- A skin switch, a font or texture override, or EllesmereUI's looks moving restyles every pet frame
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

-- Markers change for every unit at once; one repaint pass over the allowed buttons. Held by
-- syncModuleEvents above, only while the feature is on and in a party.
onRaidTarget = whenReady(function()
    if NS.State.preview then return end
    for _, unit in ipairs(Units.LIST) do
        local btn = buttons[unit]
        if btn.__allowed and style(btn).showMarker then Compat.RaidMarker(btn.marker, btn.token) end
    end
end)
