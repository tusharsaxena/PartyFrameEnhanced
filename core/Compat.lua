local _, NS = ...

-- core/Compat.lua — every version-variant or optional client API this addon calls (compat), and the
-- secret-value guards around them (design spec §7). Retail and WoW Forever from one codebase: these shim
-- cross-patch differences and probe for features; the one client question is ClientKey (below), read
-- only to pick a row of a per-client table (clients-§3).
-- Feature modules call NS.Compat.X and never the raw API, so a patch that renames or removes one is a
-- one-file fix. Every global is read at CALL time: 12.0 and 12.1 differ in which
-- members exist, and a headless run has none of them.
NS.Compat = NS.Compat or {}
local Compat = NS.Compat

-- LibKa0s-Compat-1.0 carries the collection's shared secret seam. Three members are wired from it,
-- IsSecret, UnitCharacterName (minor 4) and ClientKey (minor 2); every other member here is this addon's
-- own (the library's other readers have no caller in this tree).
local CompatLib = LibStub and LibStub("LibKa0s-Compat-1.0", true)

--- The client's key, "retail" or "forever", or nil (an unknown client) (clients-§3). Read only to pick
--- a row of a per-client table: the cast bars' preview draws the empowered cast on Retail alone
--- (modules/CastBars.lua). Without the library it answers nil, clients-§3's library-absent stub, and
--- every per-client table falls back to its both-clients row.
Compat.ClientKey = CompatLib and CompatLib.ClientKey or function() return nil end

--- True only for a value the client marks secret. `issecretvalue` is a 12.0 global; an older build
--- or a headless run lacks it and answers false. The library's member, or (library absent) the
--- same one-rung body. That copy is a DELIBERATE, DOCUMENTED DUPLICATION: a stub answering false
--- would send a secret into a comparison on a 12.x client, on exactly the degraded path it exists to
--- survive. See LibKa0s docs/api/Compat/version-1-docs.md, "Degradation".
Compat.IsSecret = CompatLib and CompatLib.IsSecret or function(v)
    local f = issecretvalue
    return f ~= nil and f(v) and true or false
end

--- A unit's character name and realm (forever-quirks-§4; LibKa0s-Compat-1.0 minor 4). Where names are
--- unique per region (WoW Forever), UnitName answers the first name and then the SURNAME, so a
--- one-value read shows the first name alone; this answers "First Surname" there, and UnitName's own
--- name and realm elsewhere. A unit with no surname (a pet, an NPC) answers its name. A secret name
--- comes back untouched and is never concatenated. Without the library: UnitName's first return and
--- no realm, the first name alone on Forever, and nothing joined.
Compat.UnitCharacterName = CompatLib and CompatLib.UnitCharacterName or function(unit)
    if not unit or not UnitName then return nil, nil end
    local name = UnitName(unit)
    return name, nil
end

--- Whether an addon is loaded. The presence guard every optional integration goes through
--- (library-stack-§6); C_AddOns first, the deprecated global second.
function Compat.IsAddOnLoaded(name)
    local api = C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded
    if not api then return false end
    local ok, loaded = pcall(api, name)
    return ok and loaded and true or false
end

--- Whether another addon's (or Blizzard's) frame is on screen. A secret answer counts as VISIBLE —
--- failing open, as both reference addons do, because hiding every element over an unreadable flag
--- is the worse error. A nil frame or a raising call is not visible.
function Compat.FrameVisible(frame)
    if type(frame) ~= "table" or type(frame.IsVisible) ~= "function" then return false end
    local ok, v = pcall(frame.IsVisible, frame)
    if not ok then return false end
    if Compat.IsSecret(v) then return true end
    return v and true or false
end

-- The fields a party member frame keeps its unit in, in the order they are trusted:
-- CompactUnitFrame's displayedUnit (differs from `unit` in a vehicle), the generic `unit`, and
-- Blizzard's classic PartyMemberFrame `unitToken`. Then the secure attribute, which is where a
-- SecureGroupHeader child (EllesmereUI) keeps it.
local UNIT_FIELDS = { "displayedUnit", "unit", "unitToken" }

local function plainUnit(u)
    -- The secret test comes FIRST: comparing a secret string with "" raises.
    if Compat.IsSecret(u) or type(u) ~= "string" then return nil end
    if u == "" then return nil end
    return u
end

--- The unit token a member frame currently shows, or nil when it shows none or only a secret.
function Compat.FrameUnit(frame)
    if type(frame) ~= "table" then return nil end
    for i = 1, #UNIT_FIELDS do
        local u = plainUnit(rawget(frame, UNIT_FIELDS[i]))
        if u then return u end
    end
    if type(frame.GetAttribute) == "function" then
        local ok, u = pcall(frame.GetAttribute, frame, "unit")
        if ok then return plainUnit(u) end
    end
    return nil
end

-- ── casts (design spec §6.2) ─────────────────────────────────────────────────────────────────────────
--
-- A party member's cast info is secret whenever the client restricts it: the name, the texture,
-- `notInterruptible` and every time. Nothing below compares, formats or does arithmetic on any of
-- them. Nil-ness is never secret, so a comparison of the name with nil is safe, and it is all a kind
-- needs; a truth test on it (`if name then`) is not, until probed (docs/midnight-quirks.md §2).

--- What `unit` is casting now: kind ("cast" | "channel" | "empower"), name, texture and
--- notInterruptible (all three possibly secret), or nil when it is casting nothing. `hint` is the
--- kind the triggering event implies; it decides empower-vs-channel when the client's own
--- isEmpowered flag comes back secret.
function Compat.CastInfo(unit, hint)
    local name, _, texture, _, _, _, _, notInterruptible = UnitCastingInfo(unit)
    if name ~= nil then return "cast", name, texture, notInterruptible end
    local cname, _, ctexture, _, _, _, cnotInterruptible, _, isEmpowered = UnitChannelInfo(unit)
    if cname == nil then return nil end
    local kind = "channel"
    if hint == "empower" then
        kind = "empower"
    elseif not Compat.IsSecret(isEmpowered) and isEmpowered then
        kind = "empower"
    end
    return kind, cname, ctexture, cnotInterruptible
end

--- The client's duration object for the cast `unit` is running, or nil. Opaque: its getters are
--- secret in combat, so it is only ever passed to C methods.
function Compat.CastDuration(unit, kind)
    local fn
    if kind == "cast" then
        fn = UnitCastingDuration
    elseif kind == "empower" then
        fn = UnitEmpoweredChannelDuration or UnitChannelDuration
    else
        fn = UnitChannelDuration
    end
    if not fn then return nil end
    local ok, d = pcall(fn, unit)
    if ok then return d end
    return nil
end

--- Who `unit`'s current cast is aimed at (PFE#6): the target's name, possibly secret, for SetText /
--- SetFormattedText only, and its class token when the client answers it PLAIN, else nil. Nil, nil
--- when the client has no such API, the call raises, or the cast has no target (a nil name, or a
--- plain empty one). The name is compared with nil before anything else, and with "" only once it is
--- known plain; a secret class is dropped before it can index a color table. Whether these answer
--- for a party member, and whether the answer is secret in combat, is unmeasured: smoke check
--- CAST-13 records what the client does (docs/midnight-quirks.md, Cast target).
function Compat.SpellTarget(unit)
    local fn = UnitSpellTargetName
    if type(fn) ~= "function" then return nil, nil end
    local ok, name = pcall(fn, unit)
    if not ok or name == nil then return nil, nil end
    if not Compat.IsSecret(name) and (type(name) ~= "string" or name == "") then return nil, nil end
    local classToken
    local cfn = UnitSpellTargetClass
    if type(cfn) == "function" then
        local okC, c = pcall(cfn, unit)
        if okC and not Compat.IsSecret(c) and type(c) == "string" then classToken = c end
    end
    return name, classToken
end

-- The spellbook's say on `id`: true, false, or true with no spellbook API to ask.
local function spellKnown(id)
    local sb = C_SpellBook
    if not (sb and sb.IsSpellKnown) then return true end
    local ok, known = pcall(sb.IsSpellKnown, id)
    return ok and known == true
end

--- The spell id to range-check `id` with: the highest rank of it the player knows, or nil when the
--- player knows none (PFE#13, Own range check). WoW Forever gives every rank its own spell id
--- (docs/forever-quirks.md), so the name goes back through C_Spell.GetSpellInfo, which answers the
--- spellbook's highest rank; on Retail that is the id itself. Known is C_SpellBook.IsSpellKnown; with
--- no spellbook API every id counts as known, and an unknown spell answers SpellInRange nil.
function Compat.KnownSpell(id)
    local cs = C_Spell
    local rank = id
    if cs and type(cs.GetSpellInfo) == "function" then
        local ok, info = pcall(cs.GetSpellInfo, id)
        local name = ok and type(info) == "table" and info.name or nil
        if type(name) == "string" and not Compat.IsSecret(name) then
            local okB, best = pcall(cs.GetSpellInfo, name)
            local bestId = okB and type(best) == "table" and best.spellID or nil
            if type(bestId) == "number" and not Compat.IsSecret(bestId) then rank = bestId end
        end
    end
    if spellKnown(rank) then return rank end
    if rank ~= id and spellKnown(id) then return id end
    return nil
end

--- Whether `unit` is in range of `spell`: true, false, a SECRET boolean (handed only to
--- SetAlphaFromBoolean), or nil when the client cannot say (no API, a raise, a unit it cannot
--- measure). C_Spell.IsSpellInRange answers plain booleans for a friendly unit-targeted spell, but a
--- secret is still allowed for.
function Compat.SpellInRange(spell, unit)
    local cs = C_Spell
    if not (spell and cs and type(cs.IsSpellInRange) == "function") then return nil end
    local ok, r = pcall(cs.IsSpellInRange, spell, unit)
    if not ok then return nil end
    return r
end

--- Hand `duration` to the status bar's engine-side timer: casts and empowers fill, channels drain.
--- Returns true when the engine animates the bar; false means the caller drives it by hand (a build
--- without SetTimerDuration), from the same object's getters passed straight to SetValue.
function Compat.ApplyTimer(bar, duration, kind)
    local dirs = Enum and Enum.StatusBarTimerDirection
    if not duration or not dirs or type(bar.SetTimerDuration) ~= "function" then return false end
    local interp = Enum.StatusBarInterpolation and Enum.StatusBarInterpolation.Immediate
    local dir = (kind == "channel") and dirs.RemainingTime or dirs.ElapsedTime
    bar:SetTimerDuration(duration, interp, dir)
    return true
end

--- `ifTrue` or `ifFalse` by a boolean that may be secret. A plain flag is simply tested; a secret
--- one goes through C_CurveUtil.EvaluateColorValueFromBoolean, whose result may itself be secret
--- and is only ever handed to a C method. Without the curve API a secret flag reads as false.
function Compat.BoolValue(flag, ifTrue, ifFalse)
    if not Compat.IsSecret(flag) then
        if flag then return ifTrue end
        return ifFalse
    end
    local cu = C_CurveUtil
    if cu and cu.EvaluateColorValueFromBoolean then
        return cu.EvaluateColorValueFromBoolean(flag, ifTrue, ifFalse)
    end
    return ifFalse
end

--- Set `region`'s alpha by a boolean that may be secret: SetAlphaFromBoolean is the one C method
--- that takes the secret form. A region's GetAlpha is secret afterwards, so callers keep their own
--- record of what they asked for.
function Compat.AlphaFromBool(region, flag, ifTrue, ifFalse)
    if Compat.IsSecret(flag) and type(region.SetAlphaFromBoolean) == "function" then
        region:SetAlphaFromBoolean(flag, ifTrue, ifFalse)
        return
    end
    region:SetAlpha(Compat.BoolValue(flag, ifTrue, ifFalse))
end

-- ── units a party member targets (design spec §6.3) ──────────────────────────────────────────────────
--
-- `partyNtarget` is a compound token: its identity is secret whenever any link in the chain fails
-- the client's identity test, so its class, player-ness and reaction can come back secret. Each shim
-- below answers a PLAIN value or nil (unknown); nothing downstream ever indexes a table with a value
-- it has not checked.

--- The unit's health as 0-100 (possibly secret), for SetFormattedText only, or nil. The curve makes
--- the client scale it, so no Lua arithmetic touches it.
function Compat.HealthPercent(token)
    if not UnitHealthPercent then return nil end
    local curve = CurveConstants and CurveConstants.ScaleTo100
    local ok, pct = pcall(UnitHealthPercent, token, true, curve)
    if ok then return pct end
    return nil
end

--- The unit's class TOKEN ("MAGE"), or nil when it is secret, absent or not a string. The localized
--- name (the first return) is never used: class colors key on the token (localization-§4).
function Compat.ClassToken(token)
    local ok, _, classToken = pcall(UnitClass, token)
    if not ok or Compat.IsSecret(classToken) or type(classToken) ~= "string" then return nil end
    return classToken
end

--- true / false for a player-controlled unit, or nil when the answer is secret.
function Compat.IsPlayer(token)
    if not UnitIsPlayer then return nil end
    local ok, v = pcall(UnitIsPlayer, token)
    if not ok or Compat.IsSecret(v) then return nil end
    return v and true or false
end

--- The unit's reaction to the player (1-8), or nil when it is secret or unknown.
function Compat.Reaction(token)
    if not UnitReaction then return nil end
    local ok, v = pcall(UnitReaction, token, "player")
    if not ok or Compat.IsSecret(v) or type(v) ~= "number" then return nil end
    return v
end

--- Show the unit's raid marker on `texture`, or hide it. The index may be secret; it is handed to
--- the client's own setter untouched, and only its presence is tested, against nil.
function Compat.RaidMarker(texture, token)
    local ok, index = pcall(GetRaidTargetIndex, token)
    if ok and index ~= nil and SetRaidTargetIconTexture then
        SetRaidTargetIconTexture(texture, index)
        texture:Show()
        return true
    end
    texture:Hide()
    return false
end

-- ── a target's auras (PFE#7) ──────────────────────────────────────────────────────────────────────
--
-- While auras are secret (every combat context, both clients) the aura readers RAISE rather than answer
-- (client-quirks-§2; forever-quirks-§3), so a guard on the return never runs. Ask first, pcall the read,
-- and treat a raise as "secret now".

--- Whether aura data is secret right now. A secret or raising answer counts as secret; a client with no
--- secrets system answers false.
function Compat.AurasSecret()
    local api = C_Secrets
    if not (api and type(api.ShouldAurasBeSecret) == "function") then return false end
    local ok, v = pcall(api.ShouldAurasBeSecret)
    if not ok or Compat.IsSecret(v) then return true end
    return v and true or false
end

--- The `index`th aura on `token` under `filter`: ok, icon, count. ok false means the read raised or came
--- back secret (auras are secret now); ok true with a nil icon means no aura there. The icon is handed
--- to SetTexture only; the count is plain or nil. C_UnitAuras.GetAuraDataByIndex first, the old
--- UnitAura second, nothing third.
function Compat.AuraAt(token, index, filter)
    local api = C_UnitAuras
    if api and type(api.GetAuraDataByIndex) == "function" then
        local ok, data = pcall(api.GetAuraDataByIndex, token, index, filter)
        if not ok or Compat.IsSecret(data) then return false end
        if type(data) ~= "table" then return true, nil end
        local count = data.applications
        if Compat.IsSecret(count) or type(count) ~= "number" then count = nil end
        return true, data.icon, count
    end
    local legacy = UnitAura
    if type(legacy) ~= "function" then return true, nil end
    local ok, name, icon, count = pcall(legacy, token, index, filter)
    if not ok then return false end
    if name == nil then return true, nil end
    if Compat.IsSecret(count) or type(count) ~= "number" then count = nil end
    return true, icon, count
end

-- No UnitExists shim, on purpose. Lua's answer for a compound token can be secret in combat, and
-- reading that as "exists" repainted every hidden target button five times a second
-- (docs/perf-analysis/20260915-161824). Whether a target frame's unit exists is its state driver's
-- `[@token,exists]`, resolved securely; Lua asks the button whether it is shown.

--- Whether Blizzard's party frames are in the raid-style layout. 12.x stores this per Edit Mode
--- layout; the old `useCompactPartyFrames` CVar is the fallback for a build without the method.
function Compat.UseRaidStyleParty()
    local em = EditModeManagerFrame
    if em and type(em.UseRaidStylePartyFrames) == "function" then
        local ok, v = pcall(em.UseRaidStylePartyFrames, em)
        if ok and not Compat.IsSecret(v) then return v and true or false end
    end
    if GetCVarBool then
        local ok, v = pcall(GetCVarBool, "useCompactPartyFrames")
        if ok and not Compat.IsSecret(v) then return v and true or false end
    end
    return false
end
