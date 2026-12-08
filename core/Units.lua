local _, NS = ...

-- core/Units.lua — the five tracked units and the tokens derived from them.
--
-- Every element is bound to a UNIT, never to a party-frame slot (design spec §6.4): `party2target` is
-- party2's target whichever frame happens to show party2, so a unit-bound element always shows the
-- right member's data even when a frame system re-sorts in combat.
NS.Units = NS.Units or {}
local U = NS.Units

U.LIST = { "player", "party1", "party2", "party3", "party4" }

U.INDEX = { player = 1, party1 = 2, party2 = 3, party3 = 4, party4 = 5 }

-- What each unit is targeting.
U.TARGET = {
    player = "target",
    party1 = "party1target", party2 = "party2target",
    party3 = "party3target", party4 = "party4target",
}

-- Each unit's pet.
U.PET = {
    player = "pet",
    party1 = "partypet1", party2 = "partypet2",
    party3 = "partypet3", party4 = "partypet4",
}

local L = NS.L
U.LABEL = {
    player = L["Player"],
    party1 = L["Party 1"], party2 = L["Party 2"], party3 = L["Party 3"], party4 = L["Party 4"],
}

--- Whether `unit`'s row is wanted at all. The player's row follows the General page's "Include my
--- own row"; the four party slots always are. Whether a frame system SHOWS the player is a separate
--- question the anchor engine answers (an attached element with no frame is simply not placed).
function U.IsIncluded(unit)
    if unit == "player" then
        return NS.GetSetting("general.includePlayer") == true
    end
    return U.INDEX[unit] ~= nil
end

--- The party-only rule (docs/superpowers/specs/2026-09-15-test-mode-design.md §1): active only in a
--- party of 2–5. Solo or in a raid of any size the addon shows nothing and registers no unit event;
--- what stays registered is the roster, world and config wiring that notices a party forming (core's
--- GROUP_ROSTER_UPDATE flip test, Providers' and the cast bars' roster handlers, which return early
--- out of a party), plus the launcher and the settings panel. Read live
--- — two C calls, no allocation — so no caller sees a stale answer. The one place the rule is written.
function U.InParty()
    return (IsInGroup() and not IsInRaid()) and true or false
end
