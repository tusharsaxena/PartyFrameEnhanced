-- tests/test_compat.lua — core/Compat.lua: the secret guards and the version-variant shims.

local T = _G.PFE_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local NS, mocks = T.NS, T.mocks
local Compat = NS.Compat

-- Sample characters (preview-mode's convention, LibKa0s#87, AD-87-PFE): every made-up person in these
-- cases is a row of Sim.Sample(client), never a real-looking name or a real realm.
local Sample = mocks.LibStub("LibKa0s-Sim-1.0").Sample

-- A stand-in for a client secret: issecretvalue answers true for it and nothing else. It is a
-- table, so a comparison against a string answers false rather than raising — the cases below
-- therefore assert the guard's RESULT, which is what a secret would change.
local SECRET = setmetatable({}, { __tostring = function() return "<secret>" end })

local function withSecrets(fn)
  mocks.issecretvalue = function(v) return v == SECRET end
  local ok, err = pcall(fn)
  mocks.issecretvalue = nil
  if not ok then error(err, 0) end
end

local function frame(fields)
  local f = mocks.CreateFrame("Frame")
  for k, v in pairs(fields or {}) do rawset(f, k, v) end
  return f
end

test("compat: IsSecret answers false without the client's issecretvalue", function()
  assertFalse(Compat.IsSecret("x"))
end)

test("compat: FrameUnit prefers displayedUnit, then unit, then unitToken, then the attribute", function()
  assertEqual(Compat.FrameUnit(frame({ displayedUnit = "vehicle", unit = "party1" })), "vehicle")
  assertEqual(Compat.FrameUnit(frame({ unit = "party2" })), "party2")
  assertEqual(Compat.FrameUnit(frame({ unitToken = "party3" })), "party3")
  local f = frame()
  f.GetAttribute = function(_, k) return k == "unit" and "party4" or nil end
  assertEqual(Compat.FrameUnit(f), "party4")
end)

test("compat: FrameUnit rejects a secret, an empty string and a non-string, and moves on", function()
  withSecrets(function()
    assertEqual(Compat.FrameUnit(frame({ displayedUnit = SECRET, unit = "party1" })), "party1")
    assertEqual(Compat.FrameUnit(frame({ unit = "" , unitToken = "party2" })), "party2")
    local f = frame()
    f.GetAttribute = function() return SECRET end
    assertNil(Compat.FrameUnit(f), "a secret attribute is no unit at all")
  end)
  -- The bare stub answers its own frame for GetAttribute; that is not a unit either.
  assertNil(Compat.FrameUnit(frame()))
end)

test("compat: FrameVisible fails open on a secret and closed on nil or an error", function()
  local f = frame()
  f:Show()
  assertTrue(Compat.FrameVisible(f))
  f:Hide()
  assertFalse(Compat.FrameVisible(f))
  withSecrets(function()
    f.IsVisible = function() return SECRET end
    assertTrue(Compat.FrameVisible(f), "a secret visibility reads as shown")
  end)
  f.IsVisible = function() error("boom") end
  assertFalse(Compat.FrameVisible(f))
  assertFalse(Compat.FrameVisible(nil))
end)

test("compat: UseRaidStyleParty reads Edit Mode first and the CVar second", function()
  mocks.EditModeManagerFrame = { UseRaidStylePartyFrames = function() return true end }
  assertTrue(Compat.UseRaidStyleParty())
  mocks.EditModeManagerFrame = nil
  mocks.GetCVarBool = function(name) return name == "useCompactPartyFrames" end
  assertTrue(Compat.UseRaidStyleParty())
  mocks.GetCVarBool = nil
  assertFalse(Compat.UseRaidStyleParty())
end)

test("compat: IsAddOnLoaded goes through C_AddOns and answers false without it", function()
  assertFalse(Compat.IsAddOnLoaded("EllesmereUIRaidFrames"))
  mocks.C_AddOns = { IsAddOnLoaded = function(name) return name == "EllesmereUIRaidFrames" end }
  assertTrue(Compat.IsAddOnLoaded("EllesmereUIRaidFrames"))
  assertFalse(Compat.IsAddOnLoaded("Other"))
  mocks.C_AddOns = nil
end)

-- ── the secret guard (LibKa0s-Compat-1.0's IsSecret) ─────────────────────────────────────────

-- Every answer as a list, so a changed arity or a truthy non-boolean shows as a difference.
local function answers(...) return { n = select("#", ...), ... } end

test("compat: IsSecret answers exactly one boolean, true only for what the client marks secret", function()
  withSecrets(function()
    local cases = { { SECRET, true }, { "party1", false }, { 0, false }, { false, false }, { {}, false } }
    for _, c in ipairs(cases) do
      local got = answers(Compat.IsSecret(c[1]))
      assertEqual(got.n, 1, "one value for " .. tostring(c[1]))
      assertEqual(got[1], c[2], tostring(c[1]))
    end
    local got = answers(Compat.IsSecret(nil))
    assertEqual(got.n, 1, "one value for nil")
    assertEqual(got[1], false, "nil is not secret")
  end)
  local got = answers(Compat.IsSecret(SECRET))
  assertEqual(got.n, 1)
  assertEqual(got[1], false, "without issecretvalue nothing is secret")
end)

local loadDegraded = dofile("tests/degraded_env.lua")

-- Every member of LibKa0s-Compat-1.0 this addon deliberately does not wire onto NS.Compat: the two
-- other guards and the six readers have no caller in this tree. A member the major gains later is in
-- neither list, so parity fails until this addon decides.
local NOT_WIRED = {
  "CanAccess", "IsSafeKey",
  "GetSpellInfo", "GetSpellName", "GetSpellTexture", "GetSpellCooldown",
  "GetSpecialization", "GetSpecializationInfo",
  -- LibKa0s v1.92.0 (Compat minor 2) added these four client helpers. ClientKey is wired (the cast
  -- bars' per-client preview row, TS-1 of docs/test-sim/2026-12-09/); these three have no caller.
  "IsForever", "IsRetail", "ForClient",
  -- LibKa0s v1.94.0 (Compat minor 4): the character-identity readers. UnitCharacterName is wired (the
  -- name labels); these three have no caller here, because AceDB keys the profiles itself.
  "RegionalNames", "CharacterKey", "RealmKey",
  -- LibKa0s v1.110.0 (Compat minor 6): the bank and container readers (LibKa0s#101). No bank here.
  "BankerKind", "CONTAINER_PATTERNS_BY_CLIENT", "CanViewCharacterBank", "ContainerGroups",
  "NumPurchasedBankTabs", "UnreadyBankContainers",
}

test("compat: UnitCharacterName is the library's member on the live load", function()
  assertTrue(Compat.UnitCharacterName == mocks.LibStub("LibKa0s-Compat-1.0").UnitCharacterName)
end)

test("compat: without the library UnitCharacterName answers UnitName's name alone and joins nothing", function()
  -- The degraded path never concatenates: on WoW Forever that is the first name alone, a lesser label
  -- but never a raise, and never the realm on Retail.
  local NS2, mocks2 = loadDegraded()
  local hunter = Sample("forever")[1]
  mocks2.UnitName = function() return hunter.name, hunter.surname end
  local got = answers(NS2.Compat.UnitCharacterName("party1"))
  assertEqual(got.n, 2)
  assertEqual(got[1], hunter.name)
  assertNil(got[2])
  assertNil((NS2.Compat.UnitCharacterName(nil)))
end)

test("compat: ClientKey is the library's member on the live load, and nil without the library", function()
  -- red under: a host copy of the client test, or a library-absent stub that guesses a client
  -- (clients-§3: the stub answers nil, and every per-client table falls back to its both-clients row).
  assertTrue(Compat.ClientKey == mocks.LibStub("LibKa0s-Compat-1.0").ClientKey)
  assertEqual(Compat.ClientKey(), dofile("tests/_kit/mock_client.lua").current())
  local NS2 = loadDegraded()
  assertNil(NS2.Compat.ClientKey())
end)

test("compat: IsSecret is the library's member on the live load", function()
  assertTrue(Compat.IsSecret == mocks.LibStub("LibKa0s-Compat-1.0").IsSecret)
end)

test("compat: without the library the guard stub answers what the library answers, fixture for fixture", function()
  local NS2, mocks2 = loadDegraded()
  local stub = NS2.Compat.IsSecret
  assertTrue(stub ~= Compat.IsSecret, "the degraded load took the stub")
  local values = { SECRET, "party1", 0, false, {}, n = 6 }
  local function compare(label)
    for i = 1, values.n do
      local live, degraded = answers(Compat.IsSecret(values[i])), answers(stub(values[i]))
      assertEqual(degraded.n, live.n, label .. ": arity for " .. tostring(values[i]))
      assertEqual(degraded[1], live[1], label .. ": " .. tostring(values[i]))
    end
  end
  compare("no issecretvalue")
  local fixture = function(v) return v == SECRET end
  mocks.issecretvalue, mocks2.issecretvalue = fixture, fixture
  local ok, err = pcall(compare, "issecretvalue present")
  mocks.issecretvalue, mocks2.issecretvalue = nil, nil
  if not ok then error(err, 0) end
end)

test("compat: NS.Compat carries every LibKa0s-Compat-1.0 member it wires", function()
  T.assertSurfaceParity(Compat, "LibKa0s-Compat-1.0", NOT_WIRED)
  T.assertSurfaceParity(loadDegraded().Compat, "LibKa0s-Compat-1.0", NOT_WIRED)
end)

-- ── possibly secret returns are compared with nil, never truth-tested (PFE-3) ────────────────
-- The vendored catalog (docs/midnight-quirks.md §2) calls a truth test on a non-boolean secret
-- contested and says to compare with nil until it is probed. A mock cannot trap a truth test (a
-- sentinel table is truthy either way), so the sentinel cases pin the branches and the source scan
-- pins the shape. The closing proof is the owner's in-dungeon pass of CAST-5 and UNIT-2.

--- `fn()` with the named globals replaced, put back whatever `fn` raised.
local function withGlobals(map, fn)
  local saved = {}
  for k, v in pairs(map) do saved[k] = mocks[k]; mocks[k] = v end
  local ok, err = pcall(fn)
  for k in pairs(map) do mocks[k] = saved[k] end
  if not ok then error(err, 0) end
end

local function none() return nil end

test("compat: CastInfo takes a sentinel cast name as a cast and a sentinel channel name as a channel", function()
  withGlobals({
    UnitCastingInfo = function() return SECRET, nil, SECRET, nil, nil, nil, nil, SECRET end,
    UnitChannelInfo = none,
  }, function()
    local kind, name, texture, ni = Compat.CastInfo("party1")
    assertEqual(kind, "cast")
    assertTrue(name == SECRET and texture == SECRET and ni == SECRET, "the returns are handed on untouched")
  end)
  withGlobals({
    UnitCastingInfo = none,
    UnitChannelInfo = function() return SECRET, nil, SECRET, nil, nil, nil, SECRET, nil, false end,
  }, function()
    local kind, name = Compat.CastInfo("party1")
    assertEqual(kind, "channel")
    assertTrue(name == SECRET, "the channel name is handed on untouched")
  end)
  withGlobals({ UnitCastingInfo = none, UnitChannelInfo = none }, function()
    assertNil((Compat.CastInfo("party1")), "nil names: casting nothing")
  end)
end)

test("compat: RaidMarker shows a sentinel index and hides on nil", function()
  local tex = frame()
  local set
  withGlobals({
    GetRaidTargetIndex = function() return SECRET end,
    SetRaidTargetIconTexture = function(_, index) set = index end,
  }, function()
    assertTrue(Compat.RaidMarker(tex, "party1target"), "a present index shows")
    assertTrue(set == SECRET, "handed to the client's setter untouched")
  end)
  withGlobals({ GetRaidTargetIndex = none, SetRaidTargetIconTexture = function() end }, function()
    assertFalse(Compat.RaidMarker(tex, "party1target"), "a nil index hides")
  end)
end)

--- `path`'s source with every `--` comment stripped, so prose never trips the scan.
local function code(path)
  local fh = assert(io.open(path, "r"))
  local out = {}
  for line in fh:lines() do out[#out + 1] = (line:gsub("%-%-.*$", "")) end
  fh:close()
  return table.concat(out, "\n")
end

test("compat: no truth test on a possibly secret cast, name, health or marker value", function()
  -- red under: any of the shapes below put back. Each was a truth test on a value the catalog says
  -- to compare with nil (review F-001).
  local banned = {
    ["core/Compat.lua"] = { "if name then", "if not cname then", "ok and index and" },
    ["modules/CastBars.lua"] = { "showName and name or", "texture or FALLBACK_ICON",
      "not UnitCastingInfo(", "not UnitChannelInfo(" },
    ["modules/UnitButtons.lua"] = { "if pct then", "SetText(name or" },
    -- The pet's debug label (TS-7 of docs/test-sim/2026-12-09/, found writing the pet's secret case).
    ["modules/PetFrames.lua"] = { "UnitCharacterName(btn.token) or" },
  }
  for path, shapes in pairs(banned) do
    local src = code(path)
    for _, shape in ipairs(shapes) do
      assertTrue(src:find(shape, 1, true) == nil, path .. " still truth-tests: " .. shape)
    end
  end
end)

-- ── a guard, then a type test: the kit's type shadow (kit revision 73) ──────────────────────────
--
-- The stand-in SECRET above is a table, so `type(v) ~= "string"` alone already rejects it, and
-- deleting the IsSecret guard in front of that test left every case above green. In the client a
-- secret string's type() is "string". T.installSecretType(mocks) answers a kit wrapper's underlying
-- type to the chunks the loader runs over `mocks`, so here only the guard stands between a secret
-- and the code after it.

local function withTypedSecrets(fn)
  local restoreIsv = T.installSecretValue(mocks)
  local restoreType = T.installSecretType(mocks)
  local ok, err = pcall(fn)
  restoreType()
  restoreIsv()
  if not ok then error(err, 0) end
end

test("compat: FrameUnit's guard rejects a secret string the type test would let through", function()
  -- red under: plainUnit's `Compat.IsSecret(u) or` deleted (the secret comes back as the unit).
  withTypedSecrets(function()
    local unit = T.secret("party1")
    assertEqual(Compat.FrameUnit(frame({ displayedUnit = unit, unit = "party2" })), "party2",
                "a secret displayedUnit is skipped for the next field")
    local f = frame()
    f.GetAttribute = function() return unit end
    assertNil(Compat.FrameUnit(f), "a secret attribute is no unit")
  end)
end)

test("compat: ClassToken's guard rejects a secret class token the type test would let through", function()
  -- red under: ClassToken's `Compat.IsSecret(classToken) or` deleted.
  local saved = mocks.UnitClass
  mocks.UnitClass = function() return T.secret("Hunter"), T.secret("HUNTER") end
  local ok, err = pcall(withTypedSecrets, function()
    assertNil(Compat.ClassToken("party1"), "a secret class token reads as no class")
  end)
  mocks.UnitClass = saved
  if not ok then error(err, 0) end
end)

test("compat: Reaction's guard rejects a secret reaction the type test would let through", function()
  -- red under: Reaction's `Compat.IsSecret(v) or` deleted.
  local saved = mocks.UnitReaction
  mocks.UnitReaction = function() return T.secret(2) end
  local ok, err = pcall(withTypedSecrets, function()
    assertNil(Compat.Reaction("party1target"), "a secret reaction reads as unknown")
  end)
  mocks.UnitReaction = saved
  if not ok then error(err, 0) end
end)

-- PFE#13, Own range check: the spell to ask is the highest known rank (WoW Forever gives every rank
-- its own id), and the range answer reaches the caller untouched, nil for anything the client
-- cannot say. red under: a seed id used as is, or a raise out of a refused read.
test("compat: KnownSpell resolves the highest rank by name and skips a spell the player does not know", function()
  local known = { [10917] = true, [2050] = true }
  mocks.C_SpellBook = { IsSpellKnown = function(id) return known[id] == true end }
  mocks.C_Spell = {
    GetSpellInfo = function(v)
      if v == "Flash Heal" then return { name = v, spellID = 10917 } end
      if v == 2061 then return { name = "Flash Heal", spellID = 2061 } end
      if v == 2050 then return { name = "Lesser Heal", spellID = 2050 } end
      return nil
    end,
  }
  local ok, err = pcall(function()
    assertEqual(Compat.KnownSpell(2061), 10917, "the highest known rank, by name")
    assertEqual(Compat.KnownSpell(2050), 2050, "a name that does not resolve: the id itself, known")
    assertNil(Compat.KnownSpell(9999), "an unknown spell")
    mocks.C_Spell.GetSpellInfo = function() error("refused") end
    assertEqual(Compat.KnownSpell(2050), 2050, "a refused read costs only the rank lookup")
    mocks.C_SpellBook = nil
    assertEqual(Compat.KnownSpell(9999), 9999, "no spellbook API: every id counts as known")
  end)
  mocks.C_Spell, mocks.C_SpellBook = nil, nil
  if not ok then error(err, 0) end
end)

test("compat: SpellInRange answers the client's flag, a secret untouched, nil when it cannot say", function()
  withSecrets(function()
    local answer
    mocks.C_Spell = { IsSpellInRange = function() return answer end }
    answer = false
    assertEqual(Compat.SpellInRange(2061, "party1"), false)
    answer = SECRET
    assertTrue(rawequal(Compat.SpellInRange(2061, "party1"), SECRET), "a secret is handed back as is")
    answer = nil
    assertNil(Compat.SpellInRange(2061, "party1"))
    assertNil(Compat.SpellInRange(nil, "party1"), "no spell")
    mocks.C_Spell = { IsSpellInRange = function() error("refused") end }
    assertNil(Compat.SpellInRange(2061, "party1"), "a raise")
    mocks.C_Spell = nil
    assertNil(Compat.SpellInRange(2061, "party1"), "no API")
  end)
end)
