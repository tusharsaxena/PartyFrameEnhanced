-- tests/test_rangefade.lua — modules/RangeFade.lua: every element under its unit's fade frame; the
-- fade copied from EllesmereUI's and Blizzard raid-style's own alpha calls, secret flags included;
-- Blizzard classic's own UnitInRange check; Own range check's spells, per-feature opacities, secret
-- answers and ticker (PFE#13); full alpha whenever the fade does not apply; and the unlock preview's
-- out-of-range party4 under Own range check (TS-1, docs/test-sim/2026-12-14/).

local T = _G.PFE_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse
local NS, mocks = T.NS, T.mocks
local Providers, RangeFade = NS.Providers, NS.RangeFade

local function fade(unit) return RangeFade.Parent(unit) end
local function ffade(unit, feature) return RangeFade.Parent(unit, feature) end
local CLASS_TOKEN = mocks.__context.classToken

-- A post-hook that behaves like the client's: the original runs, then the hook with the same
-- arguments. The kit's hooksecurefunc is a no-op, so without this no hook would ever fire.
local function realHooks()
  mocks.hooksecurefunc = function(obj, method, fn)
    local orig = obj[method]
    rawset(obj, method, function(self, ...)
      local r = orig(self, ...)
      fn(self, ...)
      return r
    end)
  end
end

local function member(unit, field)
  local f = mocks.CreateFrame("Button")
  rawset(f, field or "unit", unit)
  f:Show()
  return f
end

local function installRaidStyle(units)
  local container = mocks.CreateFrame("Frame", "CompactPartyFrame")
  container:Show()
  container.memberUnitFrames = {}
  local byUnit = {}
  for i, unit in ipairs(units) do
    container.memberUnitFrames[i] = member(unit)
    byUnit[unit] = container.memberUnitFrames[i]
  end
  mocks.CompactPartyFrame = container
  mocks.EditModeManagerFrame = { UseRaidStylePartyFrames = function() return true end }
  return byUnit
end

local function installEllesmere(units)
  local header = mocks.CreateFrame("Frame", "ERFPartyHeader")
  header:Show()
  local byUnit = {}
  for i, unit in ipairs(units) do
    header[i] = member(unit)
    rawset(header[i], "GetAttribute", function(_, k) return k == "unit" and unit or nil end)
    byUnit[unit] = header[i]
  end
  mocks.ERFPartyHeader = header
  mocks.C_AddOns = { IsAddOnLoaded = function(name) return name == "EllesmereUIRaidFrames" end }
  return byUnit
end

local function installClassic(units)
  local pf = mocks.CreateFrame("Frame", "PartyFrame")
  pf:Show()
  local byUnit = {}
  for i, unit in ipairs(units) do
    local f = member(unit, "unitToken")
    pf["MemberFrame" .. i] = f
    byUnit[unit] = f
  end
  mocks.PartyFrame = pf
  return byUnit
end

local function reset()
  if NS.State.preview then
    NS.State.preview = false
    NS.PublishVisibility()
  end
  mocks.hooksecurefunc = function() end
  mocks.issecretvalue = nil
  mocks.ERFPartyHeader, mocks.ERFPartySelfButton = nil, nil
  mocks.CompactPartyFrame, mocks.PartyFrame, mocks.EditModeManagerFrame = nil, nil, nil
  mocks.C_AddOns = nil
  mocks.C_Spell, mocks.C_SpellBook = nil, nil
  mocks.__context.classToken = CLASS_TOKEN
  for _, unit in ipairs(NS.Units.LIST) do mocks.__units[unit] = nil end
  local g = NS.db.profile.general
  g.provider, g.rangeFadeMode, g.strata = "auto", "copy", "auto"
  g.rangeAlphaCast, g.rangeAlphaTarget, g.rangeAlphaPet = 0.5, 0.5, 0.5
  RangeFade.ResolveSpells()
  Providers.Resolve()
end

-- Each case below runs between two resets, the second one whether or not the case passed: a case
-- that fails half-way must not leave its frame system, a hook or preview behind for later suites.
local function case(name, fn)
  test(name, function()
    reset()
    local ok, err = pcall(fn)
    reset()
    if not ok then error(err, 0) end
  end)
end

test("rangefade: every cast bar, target frame and pet frame sits under its unit's feature fade frame", function()
  -- red under: one fade frame per unit, which cannot fade a cast bar and a pet frame to two
  -- different opacities (PFE#13).
  for _, unit in ipairs(NS.Units.LIST) do
    local f = fade(unit)
    assertTrue(NS.CastBars.__bars[unit].__parent == ffade(unit, "castbar"), unit .. "'s cast bar")
    assertTrue(NS.TargetFrames.__buttons[unit].__parent == ffade(unit, "target"), unit .. "'s target frame")
    assertTrue(NS.PetFrames.__buttons[unit].__parent == ffade(unit, "pet"), unit .. "'s pet frame")
    for _, feature in ipairs({ "castbar", "target", "pet" }) do
      assertTrue(ffade(unit, feature).__parent == f, unit .. "'s " .. feature .. " fade frame rides the unit's")
    end
  end
  assertTrue(fade("party1") ~= fade("party2"), "one fade frame per unit")
  assertTrue(ffade("party1", "castbar") ~= ffade("party1", "pet"), "and one per feature under it")
end)

case("rangefade: Blizzard raid-style — the member frame's SetAlpha is copied to its unit", function()
  realHooks()
  local frames = installRaidStyle({ "player", "party1", "party2" })
  Providers.Resolve()
  assertEqual(Providers.ActiveId(), "blizzard-raid")
  frames.party2:SetAlpha(0.5)
  assertEqual(fade("party2").__alphaSet, 0.5, "party2 went out of range; so do its elements")
  assertEqual(fade("party1").__alphaSet, 1, "and nobody else's")
  frames.party2:SetAlpha(1)
  assertEqual(fade("party2").__alphaSet, 1, "back in range")
end)

case("rangefade: EllesmereUI — a secret range flag is replayed through SetAlphaFromBoolean", function()
  -- red under: comparing or branching on the flag, which the client raises on in combat.
  realHooks()
  local SECRET = setmetatable({}, { __eq = function() error("a secret was compared") end })
  mocks.issecretvalue = function(v) return v == SECRET end
  local frames = installEllesmere({ "player", "party1" })
  Providers.Resolve()
  assertEqual(Providers.ActiveId(), "ellesmere")
  frames.party1:SetAlphaFromBoolean(SECRET, 1, 0.4)
  local call = fade("party1").__alphaFromBool
  assertTrue(call ~= nil and rawequal(call[1], SECRET), "the secret flag went to the C method untouched")
  assertEqual(call[2], 1)
  assertEqual(call[3], 0.4, "EllesmereUI's own out-of-range alpha, not ours")
  mocks.issecretvalue = nil
end)

case("rangefade: a secret alpha the client refuses falls back to the frame's own outOfRange", function()
  realHooks()
  local SECRET = {}
  mocks.issecretvalue = function(v) return v == SECRET end
  local frames = installRaidStyle({ "party1" })
  Providers.Resolve()
  local f = fade("party1")
  local orig = f.SetAlpha
  rawset(f, "SetAlpha", function(self, a)
    if a == SECRET then error("secret refused") end
    return orig(self, a)
  end)
  rawset(frames.party1, "outOfRange", true)
  frames.party1:SetAlpha(SECRET)
  assertEqual(f.__alphaSet, 0.5, "outOfRange true reads as the raid-style frames' 0.5")
  rawset(f, "SetAlpha", orig)
  mocks.issecretvalue = nil
end)

case("rangefade: Blizzard classic has no fade to copy — UnitInRange drives it instead", function()
  installClassic({ "party1", "party2" })
  mocks.__units.party2 = { inRange = false }
  Providers.Resolve()
  assertEqual(Providers.ActiveId(), "blizzard-party")
  assertTrue(RangeFade.Listening(), "UNIT_IN_RANGE_UPDATE is registered on the classic frames")
  assertEqual(fade("party2").__alphaSet, 0.5, "out of range at the resolve")
  assertEqual(fade("party1").__alphaSet, 1)
  mocks.__units.party2 = { inRange = true }
  mocks.__fireEvent("UNIT_IN_RANGE_UPDATE", "party2")
  assertEqual(fade("party2").__alphaSet, 1, "the range event brought it back")
  reset()
  assertFalse(RangeFade.Listening(), "and off the classic frames the event is not registered")
end)

case("rangefade: off, in preview, or with no party frame, every fade is full alpha", function()
  realHooks()
  local frames = installRaidStyle({ "party1" })
  Providers.Resolve()
  frames.party1:SetAlpha(0.5)
  assertEqual(fade("party1").__alphaSet, 0.5)

  NS.SetByPath("general.rangeFadeMode", "off")
  assertEqual(fade("party1").__alphaSet, 1, "the setting off restores full alpha")
  frames.party1:SetAlpha(0.5)
  assertEqual(fade("party1").__alphaSet, 1, "and the hook no longer copies")
  NS.SetByPath("general.rangeFadeMode", "copy")
  assertEqual(fade("party1").__alphaSet, 0.5, "back on, it re-reads the frame's alpha")

  NS.State.preview = true
  NS.PublishVisibility()
  assertEqual(fade("party1").__alphaSet, 1, "preview draws at full alpha")
  NS.State.preview = false
  NS.PublishVisibility()

  assertEqual(fade("party3").__alphaSet, 1, "a unit with no party frame is never faded")
end)

case("rangefade: status names which way the fade is running", function()
  -- Re-pinned at AD-79-PFE: the report is read from the debug console, where it is written now
  -- (debug-logging-§15); chat carries only its pointer.
  local function status()
    local lines = T.console(function() NS.Slash:OnSlash("status") end)
    NS.DebugLog:Hide()
    return table.concat(lines, "\n")
  end
  assertEqual(RangeFade.Mode(), "idle", "no frame system on screen")
  assertTrue(status():find("Range fade: waiting for party frames", 1, true) ~= nil)
  installRaidStyle({ "party1" })
  Providers.Resolve()
  assertEqual(RangeFade.Mode(), "copy")
  assertTrue(status():find("Range fade: copied from Blizzard (raid-style)", 1, true) ~= nil)
  mocks.CompactPartyFrame, mocks.EditModeManagerFrame = nil, nil
  installClassic({ "party1" })
  Providers.Resolve()
  assertEqual(RangeFade.Mode(), "range")
  assertTrue(status():find("Range fade: own range check (classic frames)", 1, true) ~= nil)
  NS.SetByPath("general.rangeFadeMode", "own")
  assertEqual(RangeFade.Mode(), "own")
  assertTrue(status():find("Range fade: own range check (your spells)", 1, true) ~= nil)
  NS.SetByPath("general.rangeFadeMode", "off")
  assertEqual(RangeFade.Mode(), "off")
  assertTrue(status():find("Range fade: off", 1, true) ~= nil)
end)

-- ── Own range check (PFE#13) ─────────────────────────────────────────────────────────────────

-- A spellbook: `known` is the set of ids the player knows; GetSpellInfo answers by id and, by name,
-- the highest known rank (`ranks` maps a name to it); IsSpellInRange reads `range[unit]`.
local function spellbook(t)
  t.range = t.range or {}
  t.asked = {}
  mocks.C_SpellBook = { IsSpellKnown = function(id) return t.known[id] == true end }
  mocks.C_Spell = {
    GetSpellInfo = function(idOrName)
      if type(idOrName) == "string" then
        local best = t.ranks and t.ranks[idOrName]
        return best and { name = idOrName, spellID = best } or nil
      end
      local name = t.names and t.names[idOrName]
      return { name = name or ("spell" .. idOrName), spellID = idOrName }
    end,
    IsSpellInRange = function(spell, unit)
      t.asked[#t.asked + 1] = spell .. "@" .. unit
      return t.range[unit]
    end,
  }
  return t
end

local function ownOn(classToken, book)
  mocks.__context.classToken = classToken
  local t = spellbook(book)
  RangeFade.ResolveSpells()
  NS.SetByPath("general.rangeFadeMode", "own")
  return t
end

case("rangefade: Own range check fades each feature to its own opacity, the party frame ignored", function()
  -- red under: the per-feature sliders not read (every element at one alpha), or the copy hook still
  -- writing the unit's fade frame on Own range check.
  realHooks()
  local frames = installRaidStyle({ "player", "party1", "party2" })
  Providers.Resolve()
  NS.SetByPath("general.rangeAlphaCast", 0.3)
  NS.SetByPath("general.rangeAlphaTarget", 0.6)
  NS.SetByPath("general.rangeAlphaPet", 0.2)
  mocks.__units.party1, mocks.__units.party2 = {}, {}
  ownOn("PRIEST", { known = { [2061] = true }, range = { party1 = false, party2 = true } })
  assertEqual(select(1, RangeFade.Spells()), 2061, "Flash Heal, the Priest's friendly spell")
  assertEqual(ffade("party1", "castbar").__alphaSet, 0.3, "party1's cast bar at the cast bar opacity")
  assertEqual(ffade("party1", "target").__alphaSet, 0.6, "its target frame at the target frame opacity")
  assertEqual(ffade("party1", "pet").__alphaSet, 0.2, "its pet frame at the pet frame opacity")
  assertEqual(ffade("party2", "castbar").__alphaSet, 1, "party2 is in range")
  assertEqual(ffade("player", "castbar").__alphaSet, 1, "the player is never out of their own range")
  frames.party2:SetAlpha(0.4)
  assertEqual(fade("party2").__alphaSet, 1, "the party frame's own fade is not copied")
  NS.SetByPath("general.rangeFadeMode", "copy")
  assertEqual(ffade("party1", "castbar").__alphaSet, 1, "back on Copy party frame the features are full")
end)

case("rangefade: Own range check resolves the highest rank known, skips unknown spells, re-resolves on SPELLS_CHANGED", function()
  -- red under: a seed id used as is on WoW Forever, where every rank has its own id and a
  -- superseded rank may stop answering; or spells resolved once and never again.
  installClassic({ "party1" })
  Providers.Resolve()
  local book = ownOn("PRIEST", {
    known = { [2050] = true, [10917] = true },
    names = { [2061] = "Flash Heal", [2050] = "Lesser Heal" },
    ranks = { ["Lesser Heal"] = 2053 },
    range = { party1 = true },
  })
  assertEqual(select(1, RangeFade.Spells()), 2050,
    "Flash Heal unknown; Lesser Heal's best rank (2053) is not known either, so the seed id")
  book.known[2053] = true
  mocks.__fireEvent("SPELLS_CHANGED")
  assertEqual(select(1, RangeFade.Spells()), 2053, "a newly learned rank is picked up")
  book.known[2061] = true
  book.ranks["Flash Heal"] = 10917
  mocks.__fireEvent("SPELLS_CHANGED")
  assertEqual(select(1, RangeFade.Spells()), 10917, "and the better spell, at its highest rank")
  assertEqual(select(2, RangeFade.Spells()), nil, "Resurrection is not known")
end)

case("rangefade: Own range check measures a dead member by the resurrect, and falls back to UnitInRange", function()
  installClassic({ "party1", "party2", "party3" })
  Providers.Resolve()
  mocks.__units.party1 = { dead = true, inRange = true }
  mocks.__units.party2 = { inRange = false }
  local book = ownOn("PRIEST", { known = { [2061] = true, [2006] = true }, range = { party1 = false } })
  assertTrue(book.asked[1] ~= nil, "the spells were asked")
  local askedRez = false
  for _, a in ipairs(book.asked) do if a == "2006@party1" then askedRez = true end end
  assertTrue(askedRez, "the dead member was measured by Resurrection")
  assertEqual(ffade("party1", "castbar").__alphaSet, 0.5, "out of resurrect range")
  -- party2: IsSpellInRange answers nil (the client cannot say), so UnitInRange decides.
  assertEqual(ffade("party2", "castbar").__alphaSet, 0.5, "UnitInRange says out of range")
  assertEqual(ffade("party3", "castbar").__alphaSet, 1, "and in range by default")
  -- A class with no spell at all: UnitInRange alone, and no ticker.
  NS.SetByPath("general.rangeFadeMode", "copy")
  ownOn("WARRIOR", { known = {} })
  assertEqual(RangeFade.Spells(), nil, "no friendly spell")
  assertFalse(RangeFade.Ticking(), "nothing to poll: UNIT_IN_RANGE_UPDATE alone")
  assertTrue(RangeFade.Listening(), "which is registered")
  assertEqual(ffade("party2", "pet").__alphaSet, 0.5)
  mocks.__units.party2 = { inRange = true }
  mocks.__fireEvent("UNIT_IN_RANGE_UPDATE", "party2")
  assertEqual(ffade("party2", "pet").__alphaSet, 1, "the range event brought it back")
end)

case("rangefade: Own range check hands a secret answer to SetAlphaFromBoolean, never compares it", function()
  -- red under: branching on, comparing or doing arithmetic on the flag before SetAlphaFromBoolean
  -- (a raise in combat), or caching a secret as a plain answer. On the kit's simulator (TS-5 of
  -- docs/test-sim/2026-12-14/), which traps indexing, calling, arithmetic, concatenation and a
  -- comparison between secrets; a truth test cannot be trapped in Lua 5.1, so the rawequal below
  -- is what proves the flag reached the C method untouched.
  local SECRET = T.secret(false)
  local restore = T.installSecretValue(mocks)   -- kit 73: on the mock env too; restores both
  local ok, err = pcall(function()
    installClassic({ "party1" })
    Providers.Resolve()
    NS.SetByPath("general.rangeAlphaTarget", 0.25)
    mocks.__units.party1 = {}
    ownOn("PRIEST", { known = { [2061] = true }, range = { party1 = SECRET } })
    local ff = ffade("party1", "target")
    local call = ff.__alphaFromBool
    assertTrue(call ~= nil and rawequal(call[1], SECRET), "the secret flag went to the C method untouched")
    assertEqual(call[2], 1)
    assertEqual(call[3], 0.25, "the target frame's own opacity")
    rawset(ff, "__alphaFromBool", nil)
    RangeFade.__tick()
    call = ff.__alphaFromBool
    assertTrue(call ~= nil and rawequal(call[1], SECRET), "a secret is never cached as an unchanged answer")
  end)
  restore()
  if not ok then error(err, 0) end
end)

case("rangefade: under Own range check the preview draws party4 out of range at each feature's opacity", function()
  -- red under: active() answering false in preview, so party4 draws at full alpha (TS-1 of
  -- docs/test-sim/2026-12-14/). preview-mode's *Exception* lets a placeholder carry its own state:
  -- party4 is the member out of range, every other unit and every other fade mode full alpha, and no
  -- range is read and no ticker runs while previewing.
  local uirCalls, realUIR = 0, mocks.UnitInRange
  mocks.UnitInRange = function(...)
    uirCalls = uirCalls + 1
    if realUIR then return realUIR(...) end
    return true, false
  end
  local ok, err = pcall(function()
    NS.SetByPath("general.rangeAlphaCast", 0.3)
    NS.SetByPath("general.rangeAlphaTarget", 0.6)
    NS.SetByPath("general.rangeAlphaPet", 0.2)
    NS.State.preview = true
    NS.PublishVisibility()
    local book = ownOn("PRIEST", { known = { [2061] = true } })
    assertEqual(ffade("party4", "castbar").__alphaSet, 0.3, "party4's cast bar at the cast bar opacity")
    assertEqual(ffade("party4", "target").__alphaSet, 0.6, "its target frame at the target frame opacity")
    assertEqual(ffade("party4", "pet").__alphaSet, 0.2, "its pet frame at the pet frame opacity")
    assertEqual(fade("party4").__alphaSet, 1, "the unit fade frame stays full: Own range check writes features only")
    for _, unit in ipairs({ "player", "party1", "party2", "party3" }) do
      for _, feature in ipairs({ "castbar", "target", "pet" }) do
        assertEqual(ffade(unit, feature).__alphaSet, 1, unit .. "'s " .. feature .. " is in range")
      end
    end
    assertEqual(#book.asked, 0, "no spell range asked while previewing")
    assertEqual(uirCalls, 0, "and no UnitInRange")
    assertFalse(RangeFade.Ticking(), "no ticker while previewing")
    NS.SetByPath("general.rangeAlphaCast", 0.8)
    assertEqual(ffade("party4", "castbar").__alphaSet, 0.8, "a slider moves party4 at once")
    for _, mode in ipairs({ "copy", "off" }) do
      NS.SetByPath("general.rangeFadeMode", mode)
      for _, feature in ipairs({ "castbar", "target", "pet" }) do
        assertEqual(ffade("party4", feature).__alphaSet, 1, mode .. ": party4's " .. feature .. " is full")
      end
    end
    NS.SetByPath("general.rangeFadeMode", "own")
    assertEqual(ffade("party4", "pet").__alphaSet, 0.2, "back on Own range check, dimmed again")
    NS.State.preview = false
    NS.PublishVisibility()
    assertEqual(ffade("party4", "pet").__alphaSet, 1, "locked, the live path: no party4, in range")
  end)
  mocks.UnitInRange = realUIR
  if not ok then error(err, 0) end
end)

case("rangefade: Own range check ticks only in a party with a spell to ask, and a suspend stops it", function()
  -- red under: polling on Copy party frame, or a ticker a perf run's suspend leaves running.
  installClassic({ "party1" })
  Providers.Resolve()
  assertFalse(RangeFade.Ticking(), "Copy party frame never polls")
  mocks.__units.party1 = {}
  local book = ownOn("EVOKER", { known = { [361469] = true }, range = { party1 = true } })
  assertTrue(RangeFade.Ticking(), "Living Flame has no event: poll it")
  assertEqual(ffade("party1", "castbar").__alphaSet, 1)
  book.range.party1 = false
  local before = #book.asked
  RangeFade.__tick()
  assertTrue(#book.asked > before, "the tick asks again")
  assertEqual(ffade("party1", "castbar").__alphaSet, 0.5, "and the member left Living Flame's range")
  local writes = 0
  local ff = ffade("party1", "castbar")
  local orig = ff.SetAlpha
  rawset(ff, "SetAlpha", function(self, a) writes = writes + 1; return orig(self, a) end)
  RangeFade.__tick()
  rawset(ff, "SetAlpha", orig)
  assertEqual(writes, 0, "an unchanged answer writes nothing")
  NS.lifecycle:Hold("perf")
  local ticking = RangeFade.Ticking()
  NS.lifecycle:Release("perf")
  assertFalse(ticking, "suspended, the ticker stops")
  assertTrue(RangeFade.Ticking(), "and resumes with the addon")
  NS.SetByPath("general.rangeFadeMode", "off")
  assertFalse(RangeFade.Ticking(), "Off stops it")
  assertEqual(ffade("party1", "castbar").__alphaSet, 1, "and every feature is full again")
end)

case("rangefade: a perf run's suspend drops the range event and restores full alpha", function()
  installClassic({ "party1" })
  mocks.__units.party1 = { inRange = false }
  Providers.Resolve()
  assertEqual(fade("party1").__alphaSet, 0.5)
  NS.lifecycle:Hold("perf")
  -- Checked before the release, which always runs: a hold left behind would stand the addon down
  -- for every suite after this one.
  local listening, alpha = RangeFade.Listening(), fade("party1").__alphaSet
  NS.lifecycle:Release("perf")
  assertFalse(listening, "suspended, the range event is dropped")
  assertEqual(alpha, 1, "and every fade is full alpha")
  assertTrue(RangeFade.Listening(), "resumed from current settings")
  assertEqual(fade("party1").__alphaSet, 0.5)
end)

case("rangefade: UnitMap and HookedCount report the frame map and the hooks, read-only", function()
  -- red under: handing out the live map (a reader could unmap a frame), or a count that ignores
  -- the hooks this resolve added.
  realHooks()
  -- The hook set is weak-keyed, so member frames earlier suites dropped leave it whenever the
  -- collector runs. Collected first, so a cycle that lands mid-case cannot shrink the count under
  -- the assertion (it went red at random once tests/test_securefollow.lua added garbage before it).
  collectgarbage("collect")
  local hookedBefore = RangeFade.HookedCount()
  local frames = installRaidStyle({ "player", "party1" })
  Providers.Resolve()
  local map = RangeFade.UnitMap()
  assertTrue(map.party1 == frames.party1, "party1's frame")
  assertTrue(map.player == frames.player, "the player's frame")
  assertTrue(map.party2 == nil, "a unit with no frame is absent")
  assertEqual(RangeFade.HookedCount(), hookedBefore + 2, "both member frames were hooked")
  map.party1 = nil
  assertTrue(RangeFade.UnitMap().party1 == frames.party1, "mutating the copy changes nothing")
  frames.party1:SetAlpha(0.5)
  assertEqual(fade("party1").__alphaSet, 0.5, "and the copy still reaches party1's fade")
end)

-- Strata: the fade frames stack with the party frames, one level over the highest frame in them.
local function recordStrata(unit)
  local f = fade(unit)
  rawset(f, "SetFrameStrata", function(self, s) self.__strata = s end)
  return f
end

local function dress(frame, strata, level, childLevel)
  rawset(frame, "GetFrameStrata", function() return strata end)
  frame:SetFrameLevel(level)
  local child = mocks.CreateFrame("Frame")
  child:SetFrameLevel(childLevel)
  rawset(child, "GetChildren", function() end)
  rawset(frame, "GetChildren", function() return child end)
end

case("rangefade: Match party frames copies the party frame's strata, a level over its children", function()
  -- red under: the elements left on UIParent's MEDIUM over a LOW party frame (they covered other
  -- addons' LOW windows), or a level from the party frame alone, which its own health bar outranks.
  local frames = installRaidStyle({ "player", "party1" })
  dress(frames.party1, "LOW", 5, 12)
  dress(frames.player, "LOW", 3, 4)
  local f1, fp, f2 = recordStrata("party1"), recordStrata("player"), recordStrata("party2")
  Providers.Resolve()
  NS.bus:SendMessage(NS.MSG.LAYOUT)
  assertEqual(f1.__strata, "LOW", "party1's elements share its party frame's strata")
  assertEqual(f1:GetFrameLevel(), 13, "one above the party frame's highest child")
  assertEqual(fp.__strata, "LOW", "the player's too")
  assertEqual(fp:GetFrameLevel(), 5, "each unit over its own frame")
  local s2 = RangeFade.StackFor("party2")
  assertEqual(s2, "LOW", "a unit with no frame stacks with the party it would join")
  assertTrue(f2.__strata == "LOW", "and its fade frame is written")
end)

case("rangefade: a forbidden child of the party frame is skipped, never read", function()
  -- red under: the level walk calling GetFrameLevel on Blizzard's forbidden aura buttons, which
  -- raised "Attempt to access forbidden object" on every LAYOUT and VISIBILITY.
  local frames = installRaidStyle({ "player", "party1" })
  dress(frames.party1, "LOW", 5, 8)
  local forbidden = mocks.CreateFrame("Button")
  rawset(forbidden, "IsForbidden", function() return true end)
  rawset(forbidden, "GetFrameLevel", function() error("Attempt to access forbidden object") end)
  rawset(forbidden, "GetChildren", function() error("Attempt to access forbidden object") end)
  local child = select(1, frames.party1:GetChildren())
  rawset(frames.party1, "GetChildren", function() return child, forbidden end)
  local refused = mocks.CreateFrame("Frame")
  rawset(refused, "GetFrameLevel", function() error("refused") end)
  rawset(refused, "GetChildren", function() end)
  rawset(child, "GetChildren", function() return refused end)
  local f1 = recordStrata("party1")
  Providers.Resolve()
  local ok, err = pcall(NS.bus.SendMessage, NS.bus, NS.MSG.LAYOUT)
  assertTrue(ok, tostring(err))
  assertEqual(f1.__strata, "LOW")
  assertEqual(f1:GetFrameLevel(), 9, "one over the readable frames")
end)

case("rangefade: a child that refuses its reads but is not flagged forbidden ends the walk there", function()
  -- red under: in an M+ instance Blizzard's aura buttons answer IsForbidden() false, refuse
  -- GetFrameLevel, and the walk went on to call GetChildren, raising "Attempt to access forbidden
  -- object ... self:GetChildren()" out of the restack.
  local frames = installRaidStyle({ "player", "party1" })
  dress(frames.party1, "LOW", 5, 8)
  local aura = mocks.CreateFrame("Button")
  rawset(aura, "IsForbidden", function() return false end)
  rawset(aura, "GetFrameLevel", function() error("Attempt to access forbidden object") end)
  rawset(aura, "GetChildren", function() error("Attempt to access forbidden object") end)
  local child = select(1, frames.party1:GetChildren())
  rawset(child, "GetChildren", function() return aura end)
  local f1 = recordStrata("party1")
  Providers.Resolve()
  local ok, err = pcall(NS.bus.SendMessage, NS.bus, NS.MSG.LAYOUT)
  assertTrue(ok, tostring(err))
  assertEqual(f1.__strata, "LOW")
  assertEqual(f1:GetFrameLevel(), 9, "one over the readable frames")
end)

case("rangefade: a party frame that cannot be read falls back to LOW at a fixed level", function()
  -- red under: a forbidden party frame, or a strata read the client refuses, raising out of the
  -- restack instead of landing the elements where Blizzard's unit frames live.
  local frames = installRaidStyle({ "player", "party1", "party2" })
  rawset(frames.party1, "IsForbidden", function() return true end)
  rawset(frames.party1, "GetFrameLevel", function() error("Attempt to access forbidden object") end)
  rawset(frames.party1, "GetFrameStrata", function() error("Attempt to access forbidden object") end)
  dress(frames.party2, "MEDIUM", 5, 6)
  rawset(frames.party2, "GetFrameStrata", function() error("refused") end)
  local f1, f2 = recordStrata("party1"), recordStrata("party2")
  Providers.Resolve()
  NS.bus:SendMessage(NS.MSG.LAYOUT)
  assertEqual(f1.__strata, "LOW", "an unreadable frame: Blizzard's unit frames' strata")
  assertEqual(f1:GetFrameLevel(), 50, "at the fixed level")
  assertEqual(f2.__strata, "LOW", "a refused strata read: the same strata")
  assertEqual(f2:GetFrameLevel(), 7, "its level still read from the frame")
  NS.SetByPath("general.strata", "high")
  assertEqual(f1.__strata, "HIGH", "a fixed choice still applies to an unreadable frame")
end)

case("rangefade: a secret strata falls back to LOW and never indexes the rank table", function()
  -- red under: the strata read's answer used as a table key unchecked. A secret strata is a string
  -- (WoW Forever, or Retail under secrets), so the type test passes it, and indexing with a secret
  -- raises. Here the rank table raises the same way the client would.
  local SECRET = "SECRET_STRATA"
  local frames = installRaidStyle({ "player", "party1" })
  dress(frames.party1, SECRET, 5, 6)
  Providers.Resolve()
  mocks.issecretvalue = function(v) return v == SECRET end
  local rank = NS.Constants.LAYERS.STRATA_RANK
  setmetatable(rank, { __index = function(_, k)
    if k == SECRET then error("a secret was used as a table key") end
  end })
  local ok, s = pcall(RangeFade.StackFor, "party1")
  setmetatable(rank, nil)
  assertTrue(ok, tostring(s))
  assertEqual(s, "LOW", "the fallback strata, Blizzard's unit frames' own")
end)

case("rangefade: a fixed strata overrides the party frame's, and nothing to copy lands on LOW", function()
  local frames = installRaidStyle({ "player", "party1" })
  dress(frames.party1, "LOW", 5, 6)
  local f1 = recordStrata("party1")
  Providers.Resolve()
  NS.SetByPath("general.strata", "high")
  assertEqual(f1.__strata, "HIGH", "the chosen strata, as the client spells it")
  assertEqual(f1:GetFrameLevel(), 7, "still above the party frame")
  NS.SetByPath("general.strata", "auto")
  assertEqual(f1.__strata, "LOW", "back to the party frame's")
  mocks.CompactPartyFrame, mocks.EditModeManagerFrame = nil, nil
  Providers.Resolve()
  assertEqual(RangeFade.StackFor("party1"), "LOW", "no frame system on screen: LOW")
end)

-- The free-placement holders (frame-layering-§2, drag backplate): the strata of their stack's lowest
-- fade frame, at that fade frame's level, so the plate draws under every element.
local function recordHolders()
  local holders = {}
  for _, key in ipairs(NS.Anchor.__order) do
    local h = NS.Anchor.__features[key].holder
    rawset(h, "SetFrameStrata", function(self, s) self.__strata = s end)
    holders[key] = h
  end
  return holders
end

local function lowestStack()
  local lowStrata, lowLevel
  local rank = NS.Constants.LAYERS.STRATA_RANK
  for _, unit in ipairs(NS.Units.LIST) do
    if NS.Units.IsIncluded(unit) then
      local s, l = RangeFade.StackFor(unit)
      if not lowStrata or rank[s] < rank[lowStrata] or (s == lowStrata and l < lowLevel) then
        lowStrata, lowLevel = s, l
      end
    end
  end
  return lowStrata, lowLevel
end

case("rangefade: a free-placement holder stacks on its elements' strata, under every one of them", function()
  -- red under: the holders left on UIParent's MEDIUM over elements on a LOW party frame's strata,
  -- where the plate drew over the bars and the holder swallowed a target frame's click while unlocked.
  local frames = installRaidStyle({ "player", "party1", "party2" })
  dress(frames.party1, "LOW", 5, 12)
  dress(frames.party2, "LOW", 2, 3)
  dress(frames.player, "LOW", 8, 9)
  local holders = recordHolders()
  for _, unit in ipairs(NS.Units.LIST) do recordStrata(unit) end
  Providers.Resolve()
  NS.SetByPath("general.strata", "medium")
  NS.SetByPath("general.strata", "auto")
  local strata, level = lowestStack()
  assertEqual(strata, "LOW")
  for key, h in pairs(holders) do
    assertEqual(h.__strata, "LOW", key .. ": the elements' strata, not UIParent's MEDIUM")
    assertEqual(h:GetFrameLevel(), level + NS.Constants.LAYERS.LEVEL.BACKPLATE, key .. ": the lowest fade level")
    for _, unit in ipairs(NS.Units.LIST) do
      if NS.Units.IsIncluded(unit) then
        assertTrue(h:GetFrameLevel() < fade(unit):GetFrameLevel() + 1, key .. " under " .. unit .. "'s elements")
      end
    end
  end
  NS.SetByPath("general.strata", "high")
  for key, h in pairs(holders) do
    assertEqual(h.__strata, "HIGH", key .. " follows a fixed strata with its elements")
  end
  for _, h in pairs(holders) do rawset(h, "SetFrameStrata", nil) end
end)

case("rangefade: a strata change in combat waits for the secure queue", function()
  local frames = installRaidStyle({ "player", "party1" })
  dress(frames.party1, "LOW", 5, 6)
  local f1 = recordStrata("party1")
  Providers.Resolve()
  NS.bus:SendMessage(NS.MSG.LAYOUT)
  mocks.InCombatLockdown = function() return true end
  local ok, err = pcall(function()
    NS.SetByPath("general.strata", "dialog")
    assertEqual(f1.__strata, "LOW", "a fade frame parents secure buttons: not written in combat")
  end)
  mocks.InCombatLockdown = function() return false end
  mocks.__fireEvent("PLAYER_REGEN_ENABLED")
  if not ok then error(err, 0) end
  assertEqual(f1.__strata, "DIALOG", "written once combat ends")
end)
