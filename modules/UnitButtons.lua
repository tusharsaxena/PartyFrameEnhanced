local _, NS = ...

-- modules/UnitButtons.lua — the clickable elements the target and pet frames are made of: a
-- SecureUnitButtonTemplate button per tracked unit, its visibility state driver, its click
-- attributes, and the health/name painting both features share (design spec §6.3–§6.5).
--
-- SECURE RULES (events-frames-taint-§2, design spec §6.4):
--   * buttons are created in OnEnable — at PLAYER_LOGIN, out of combat — and never later;
--   * every attribute, state driver, mouse or geometry write goes through NS.RunSecure, which runs
--     now out of combat and queues (latest write per key) for PLAYER_REGEN_ENABLED in combat;
--   * show/hide is the STATE DRIVER's, not Lua's: `[@party1target,exists] show; hide`, with the
--     General visibility mode folded in as `[combat]` / `[nocombat]`, so combat transitions change
--     nothing Lua has to write. Lua only re-issues a driver when a setting, preview or frame
--     presence changes.
--   * the skip-if-unchanged memos compare against the REQUESTED value (`__driverWant`,
--     `__clicksWant`, set before NS.RunSecure), never the applied one (`__driver`, `__clicks`, set
--     inside the deferred write), so a setting changed and changed back in combat queues the last
--     request instead of being dropped behind a stale queued write.
--
-- Painting the regions inside a secure button is not a protected action, so content updates freely
-- in combat.

local Compat  = NS.Compat
local Element = NS.Element

local UnitButtons = {}
NS.UnitButtons = UnitButtons

--- Create one feature's button for `unit`, acting on `token` (partyNtarget, partypetN, …).
function UnitButtons.Create(feature, unit, token)
    -- Parented to the unit's fade frame for this feature ("Target" -> "target"), which dims it when
    -- the member is out of range (modules/RangeFade.lua). A secure button's parent is set here, at
    -- creation, and never changes.
    local btn = CreateFrame("Button", "PartyFrameEnhanced" .. feature .. "_" .. unit,
        NS.RangeFade.Parent(unit, feature:lower()), "SecureUnitButtonTemplate")
    btn:SetAttribute("unit", token)
    btn:RegisterForClicks("AnyUp")
    Element.Build(btn, { marker = true })
    btn:Hide()
    btn.unit, btn.token, btn.__key = unit, token, feature .. ":" .. unit
    return btn
end

--- The visibility driver for a button: "hide" unless the Lua-side rungs pass (`allowed`), "show"
--- in preview, otherwise the token's existence gated by General visibility.
function UnitButtons.Driver(token, allowed, preview)
    if not allowed then return "hide" end
    if preview then return "show" end
    local mode = NS.GetSetting("visibility")
    if mode == "never" then return "hide" end
    local exists = "[@" .. token .. ",exists] show; hide"
    if mode == "inCombat" then return "[nocombat] hide; " .. exists end
    if mode == "outOfCombat" then return "[combat] hide; " .. exists end
    return exists
end

--- Install `driver` unless it is already the requested one. `__driverWant` is the last request
--- (set now), `__driver` the installed driver (set when the write runs).
function UnitButtons.ApplyDriver(btn, driver)
    if btn.__driverWant == driver then return end
    btn.__driverWant = driver
    NS.RunSecure("driver:" .. btn.__key, function()
        btn.__driver = driver
        RegisterStateDriver(btn, "visibility", driver)
        NS.Debug("Secure", "%s driver: %s", btn.__key, driver)
    end)
end

--- The stand-down's half of ApplyDriver: unregister the visibility driver outright rather than
--- installing "hide" (slash-commands-§7 — a stood-down addon leaves nothing for the secure
--- state-driver manager to evaluate). Same RunSecure key as ApplyDriver, so a release requested in
--- combat replaces a queued install, and a stand-up in the same combat replaces the release. The
--- request memo clears NOW, so the stand-up's ApplyDriver always re-installs.
function UnitButtons.Release(btn)
    btn.__driverWant = nil
    NS.RunSecure("driver:" .. btn.__key, function()
        UnregisterStateDriver(btn, "visibility")
        btn:Hide()
        btn.__driver = nil
        NS.Debug("Secure", "%s driver released", btn.__key)
    end)
end

--- Left-click targets the unit, or the button ignores the mouse entirely.
function UnitButtons.ApplyClicks(btn, on)
    on = on and true or false
    if btn.__clicksWant == on then return end
    btn.__clicksWant = on
    NS.RunSecure("clicks:" .. btn.__key, function()
        btn.__clicks = on
        btn:SetAttribute("*type1", on and "target" or nil)
        btn:EnableMouse(on)
    end)
end

--- Health bar and percent. Secret values go straight to the C setters; a plain value equal to the
--- last one painted is skipped (the ticker calls this five times a pass). Returns true when it
--- painted.
function UnitButtons.RenderHealth(btn, token, showPercent)
    local h, hm = UnitHealth(token), UnitHealthMax(token)
    local plain = not Compat.IsSecret(h) and not Compat.IsSecret(hm)
    if plain and btn.__h == h and btn.__hm == hm and btn.__pctShown == showPercent then
        return false
    end
    btn.bar:SetMinMaxValues(0, hm)
    btn.bar:SetValue(h)
    if plain then
        btn.__h, btn.__hm = h, hm
    else
        btn.__h, btn.__hm = nil, nil
    end
    btn.__pctShown = showPercent
    -- Compared with nil, never truth-tested: the percent may be secret (docs/midnight-quirks.md §2).
    local pct
    if showPercent then pct = Compat.HealthPercent(token) end
    if pct ~= nil then
        btn.text2:SetFormattedText("%d%%", pct)
    else
        btn.text2:SetText("")
    end
    return true
end

--- Health updates off: the bar drawn full with no percent. Painted once per repaint and never
--- refreshed, so nothing reads the unit's health at all.
function UnitButtons.RenderFull(btn)
    btn.bar:SetMinMaxValues(0, 1)
    btn.bar:SetValue(1)
    btn.text2:SetText("")
    UnitButtons.Invalidate(btn)
end

--- The unit's name (possibly secret — SetText takes it as is), or nothing. A player's name is the
--- character name, first name and surname on WoW Forever (Compat.UnitCharacterName); the label is
--- anchored between the bar's left edge and the percent with word wrap off (modules/Element.lua), so a
--- name too long for the bar is cut with an ellipsis, never drawn past it.
function UnitButtons.RenderName(btn, token, showName)
    if showName then
        local name = Compat.UnitCharacterName(token)
        btn.text:SetText(name == nil and "" or name)
    else
        btn.text:SetText("")
    end
end

--- Forget what was painted, so the next render paints everything (a new unit behind the token).
function UnitButtons.Invalidate(btn)
    btn.__h, btn.__hm, btn.__pctShown = nil, nil, nil
end

--- The placeholder content preview mode shows (preview-mode), through the same regions.
function UnitButtons.RenderPreview(btn, name, pct, showName, showPercent)
    btn.bar:SetMinMaxValues(0, 100)
    btn.bar:SetValue(pct)
    btn.text:SetText(showName and name or "")
    if showPercent then btn.text2:SetFormattedText("%d%%", pct) else btn.text2:SetText("") end
    UnitButtons.Invalidate(btn)
end

--- The feature-independent rungs of the show decision (design spec §6.7, rungs 0–2 and 5–6), plus the
--- party-only rung (NS.Units.InParty), which preview and test mode skip.
function UnitButtons.Allowed(cfg, unit)
    if not Element.MasterShows() or not cfg.enabled then return false end
    if not NS.State.preview and not NS.Units.InParty() then return false end
    if not NS.Units.IsIncluded(unit) then return false end
    if cfg.anchorMode ~= "free" and not NS.Providers.FrameFor(unit) then return false end
    return true
end
