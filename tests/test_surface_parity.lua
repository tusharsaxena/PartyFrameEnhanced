-- tests/test_surface_parity.lua — every degradation stub carries the whole live surface it stands in
-- for (testing-§8). The degraded arm comes from a real library-absent load (tests/degraded_env.lua),
-- never from a hand-written stub; a member that is live-only on purpose is named with its reason.

local T = _G.PFE_TEST
local test, assertTrue = T.test, T.assertTrue
local NS = T.NS

local loadDegraded = dofile("tests/degraded_env.lua")

test("parity: the Core stub publishes everything core/CoreSetup.lua publishes live", function()
  -- Derived from the source, so a new publication joins this case in the commit that adds it.
  local f = io.open("core/CoreSetup.lua", "r")
  local src = f:read("*a")
  f:close()
  local live, n = {}, 0
  for name in src:gmatch("\nNS%.([A-Za-z_]+)%s*=") do
    if NS[name] ~= nil then live[name] = NS[name]; n = n + 1 end
  end
  assertTrue(n >= 5, "the derivation found only " .. n .. " publications")
  T.assertSurfaceParity(live, loadDegraded(), "Core stub")
end)

test("parity: the Core stub's SafeRegister* pcall a raising target, answer false and append once", function()
  -- red under: a stub body that calls the target bare (the raise escapes) or appends on every call.
  local NS2 = loadDegraded()
  assertTrue(NS2.SafeRegisterEvent ~= NS.SafeRegisterEvent, "the degraded load took the stub")
  local target = {
    RegisterEvent = function(_, event) if event == "BAD_EVENT" then error("unknown event") end end,
    RegisterUnitEvent = function(_, event) if event == "BAD_EVENT" then error("unknown event") end end,
  }
  local rejected = {}
  assertTrue(NS2.SafeRegisterEvent(target, "BAD_EVENT", nil, rejected) == false, "a raise answers false")
  assertTrue(NS2.SafeRegisterEvent(target, "BAD_EVENT", nil, rejected) == false, "and again")
  assertTrue(NS2.SafeRegisterUnitEvent(target, "BAD_EVENT", rejected, "party1") == false, "unit form too")
  assertTrue(#rejected == 1 and rejected[1] == "BAD_EVENT", "appended exactly once")
  assertTrue(NS2.SafeRegisterEvent(target, "GOOD_EVENT", nil, rejected) == true, "a known name answers true")
  assertTrue(NS2.SafeRegisterEvents(target, { "GOOD_EVENT", "BAD_EVENT", "OTHER" }, nil, rejected) == 2,
    "the array form counts what registered")
  assertTrue(#rejected == 1, "still once")
end)

test("parity: the DebugLog stub carries the whole live surface", function()
  local NS2 = loadDegraded()
  T.assertSurfaceParity(NS2.DebugLog, "LibKa0s-DebugLog-1.0", {
    -- The formatters and text accessors: nothing outside the library calls them, and a stub copy is
    -- the line-format drift the extraction ended.
    "FormatPlain", "FormatColored", "CopyText", "Text",
    -- Test seams the library stamps when it BUILDS the console window.
    "_frameForTest", "_toggleClickForTest",
  })
end)

test("parity: the DebugLog stub's RunDiagnostics prints the library-absent line and writes nothing", function()
  -- red under: a stub RunDiagnostics that is a silent no-op (a player gets no answer), or one that
  -- appends to the stub buffer (debug-logging-§14, LibKa0s DebugLog 14.1's stub contract).
  local NS2, mocks2 = loadDegraded()
  local D = NS2.DebugLog
  NS2.Print("spend") -- the once-per-session missing-library notice rides the first printed line
  local before = #mocks2.__chat
  local n = D:RunDiagnostics()
  local want = NS2.L["%s is unavailable: the LibKa0s library did not load."]:format("/pfe diagnostics")
  assertTrue(n == 0, "counts 0 lines, got " .. tostring(n))
  assertTrue(#mocks2.__chat == before + 1, "exactly one chat line")
  assertTrue(mocks2.__chat[#mocks2.__chat]:sub(-#want) == want, "the library-absent line")
  assertTrue(#D.buffer == 0, "nothing written to the buffer")
  assertTrue(#D:BuildDiagnostics().lines == 0, "BuildDiagnostics is an empty report")

  before = #mocks2.__chat
  assertTrue(D:DebugVerb("DIAGNOSTICS") == true, "DebugVerb routes diagnostics in any case")
  assertTrue(#mocks2.__chat == before + 1, "to the same one line")
  assertTrue(D:DebugVerb("status") == false, "anything else stays the host's")
end)

test("parity: the Bus stub carries the whole LibKa0s-Bus-1.0 surface", function()
  local NS2 = loadDegraded()
  assertTrue(NS2.__busLib ~= nil and NS2.__busLib ~= NS.__busLib, "the degraded load took the stub")
  T.assertSurfaceParity(NS2.__busLib, "LibKa0s-Bus-1.0")
end)

test("parity: the Schema stub instance carries every member of the live instance", function()
  -- The instance surface is not in the library's member manifest, so the two-table form pins it
  -- (LibKa0s docs/api/Schema/version-2-docs.md, "Pinning it").
  local NS2 = loadDegraded()
  assertTrue(NS2.__schema ~= nil and NS2.__schemaLib ~= NS.__schemaLib, "the degraded load took the stub")
  T.assertSurfaceParity(NS.__schema, NS2.__schema, "schema instance vs host stub")
end)

test("parity: the Schema stub library carries the lib-level primitives", function()
  local NS2 = loadDegraded()
  T.assertSurfaceParity(NS2.__schemaLib, "LibKa0s-Schema-1.0", {
    -- The stub's refusals are the host's own words, not a copy of the library's constants.
    "STRINGS",
  })
end)

test("parity: the Options stub carries every helper the degraded build can reach", function()
  local NS2 = loadDegraded()
  T.assertSurfaceParity(NS2.Helpers, "LibKa0s-Options-1.0", {
    -- lib.LAYOUT's numbers: a host copy of a library constant is the copy that goes stale, and
    -- every reader sits behind an AceGUI a library-less build never gets.
    "ROW_VSPACER", "SECTION_HEADING_H", "BUTTON_PAIR_REL", "PADDING_X",
    "CHROME_GAP", "TAB_H", "BANNER_H",
    -- The panel machinery: the stub answers these on NS (one honest line), not on Helpers.
    "CreateOptionsPanel", "OpenOptionsPanel", "RegisterOptionsPage",
    "BuildLandingPage", "RefreshScalars", "TextRow",
    -- The AceGUI handle only a live panel stashes.
    "AceGUI",
    -- No caller in this addon; a stub member with no caller is a copy waiting to go stale.
    "RefreshPanel", "PageBanner", "SubTabStrip", "Drawer", "PositionBlock",
    -- Options 39 (LibKa0s v1.123.0): the icon chooser row and its lease. PFE has no icon setting.
    "IconChooser", "IconChooserLease", "IconChooserStandDown", "IconChooserStandUp",
    "IconChooserIsStoodDown",
    -- Options 40 (LibKa0s v1.129.0): the skin notice's armed combat retry. Its one caller,
    -- NS.MaybeShowSkinNotice, asks the live library for it and answers "unavailable" without one.
    "SkinNoticeArm",
    -- Options 41 (LibKa0s v1.130.0): the combat refusal for a host's own confirmation. Its callers,
    -- the Reset all settings press and its popup's OnAccept (settings/General.lua), feature-detect it,
    -- and a library-absent build draws no settings page to reach them from.
    "RefuseInCombat",
    -- OptionsSaveBox 1 (LibKa0s v1.151.0): a save box on a widget the host made, and its state. PFE has
    -- no text box of its own; DropSaveDrafts, which every profile change calls, is in the stub.
    "SaveBox", "SaveBoxState",
    -- Constants the composers stamp onto their rows; nothing here reads the tables themselves.
    "CLASS_COLOR_NOTE", "FONT_FLAGS", "FONT_FLAGS_SORT", "VISIBILITY_SORT", "VISIBILITY_VALUES",
  })
end)

test("parity: the Slash stub carries every dispatcher member the addon calls", function()
  local NS2 = loadDegraded()
  assertTrue(type(NS.Slash.__cli) == "table" and type(NS2.Slash.__cli) == "table")
  T.assertSurfaceParity(NS2.Slash.__cli, "LibKa0s-Slash-1.0", {
    -- Live-only, no call site here. The stub renders plain `cmd  desc` rows, never a copy of the
    -- library's row formatter, header or list builder (LibKa0s docs/api/Slash/version-17-docs.md,
    -- "The degradation stub"): a degraded help index is allowed to look degraded.
    "HelpHeader", "HelpRows", "BuildListLines", "CliVersion", "Text",
    -- Slash 24 (LibKa0s v1.129.0): the perf-hold refusal line. Its one reader, NS.PerfHeldLine
    -- (settings/Slash.lua), type-checks cli.PerfHeldLine and answers nil from the library-absent
    -- stub, which has no perf harness.
    "PerfHeldLine",
  })
end)

test("parity: the Slash stub's refusal format is the library's DISABLED_LINE_FORMAT, byte for byte", function()
  -- red under: a stub that re-spells the refusal line, or does not publish the copy it carries.
  -- The runner maps "LibKa0s-Slash-1.0" to the Slash INSTANCE; assertLibraryConstant falls back to
  -- the mock's LibStub for this lib-level member (test kit revision 26).
  local NS2 = loadDegraded()
  assertTrue(NS.Slash.__disabledLineFormat == nil, "the live load publishes no copy")
  T.assertLibraryConstant(NS2.Slash.__disabledLineFormat, "LibKa0s-Slash-1.0", "DISABLED_LINE_FORMAT")
end)

test("parity: the Slash stub prints plain rows and the one library-absent line", function()
  -- red under: keep the FormatRow copy (its em-dash separator), or the old `missing` concatenation.
  local NS2, mocks2 = loadDegraded()
  local cli = NS2.Slash.__cli
  local function dispatch(msg)
    local before = #mocks2.__chat
    cli:OnSlash(msg)
    local out = {}
    for i = before + 1, #mocks2.__chat do out[#out + 1] = mocks2.__chat[i] end
    return out
  end
  dispatch("version") -- spend the once-per-session missing-library notice

  local out = dispatch("help")
  assertTrue(#out == 1 + #NS2.COMMANDS, "the header and one row per verb")
  for i = 2, #out do
    assertTrue(out[i]:find("/pfe ", 1, true) ~= nil, "a command row: " .. out[i])
    assertTrue(out[i]:find("/pfe %S+  ") ~= nil, "two spaces after the verb: " .. out[i])
    assertTrue(out[i]:find("/pfe %S+ \226\128\148 ") == nil, "no em-dash row separator: " .. out[i])
  end
  for _, row in ipairs(cli:LandingRows()) do
    assertTrue(row:find("^/pfe %S+ \226\128\148 ") == nil, "landing row is plain: " .. row)
  end

  out = dispatch("list")
  local want = NS2.L["%s is unavailable: the LibKa0s library did not load."]:format("/pfe list")
  assertTrue(#out == 1, "exactly one line, got " .. #out)
  assertTrue(out[1]:sub(-#want) == want, "the library-absent line: " .. tostring(out[1]))

  -- No AceDB behind the degraded load: the stub's CliProfile answers on one line, no raise.
  want = NS2.L["%s is unavailable: the LibKa0s library did not load."]:format("/pfe profile")
  out = dispatch("profile")
  assertTrue(#out == 1 and out[1]:sub(-#want) == want, "profile with no store answers on one line")
  -- With a profile store, bare `profile` is the list (the stub's one library-absent line, since the
  -- list is the library's) and then the sub-verb help in the stub's plain row shape: 1 + 1 + 7.
  NS2.db = {
    SetProfile = function() end,
    GetCurrentProfile = function() return "Default" end,
    GetProfiles = function(_, t) t = t or {}; t[1] = "Default"; return t, 1 end,
  }
  out = dispatch("profile")
  assertTrue(#out == 9, "the list line, the help header and seven sub-verb rows, got " .. #out)
  assertTrue(out[1]:sub(-#want) == want, "the list is the library-absent line: " .. tostring(out[1]))
  for i = 3, #out do
    assertTrue(out[i]:find("/pfe profile %S+.-  %S") ~= nil, "plain profile row: " .. out[i])
    assertTrue(out[i]:find("\226\128\148", 1, true) == nil, "no em dash: " .. out[i])
  end
end)

test("parity: the Slash stub's CliProfile and ProfileSwitch print the library-absent line and switch nothing", function()
  -- red under: a stub without the two Slash minor 17 members (the by-name parity case above goes red
  -- on the re-vendor alone), or one that calls SetProfile with no library behind it. LibKa0s
  -- docs/api/Slash/version-17-docs.md, "The degradation stub": both take route (b).
  local NS2, mocks2 = loadDegraded()
  local cli = NS2.Slash.__cli
  local sets = 0
  NS2.db = {
    SetProfile = function() sets = sets + 1 end,
    GetCurrentProfile = function() return "Default" end,
    GetProfiles = function(_, t) t = t or {}; t[1], t[2] = "Default", "Healer"; return t, 2 end,
  }
  NS2.Print("spend") -- the once-per-session missing-library notice rides the first printed line
  local want = NS2.L["%s is unavailable: the LibKa0s library did not load."]:format("/pfe profile")
  -- Hoisted out of the `for ... in` header: lizard does not list a function literal there, and the
  -- kit's sighted complexity suite reports the file as blind until it is a local.
  local calls = {
    function() return cli:CliProfile("Healer") end,
    function() return cli:ProfileSwitch("Healer") end,
  }
  for _, call in ipairs(calls) do
    local before = #mocks2.__chat
    local answered = call()
    assertTrue(#mocks2.__chat == before + 1, "exactly one chat line")
    assertTrue(mocks2.__chat[#mocks2.__chat]:sub(-#want) == want, "the library-absent line")
    assertTrue(not answered, "answers no switch")
  end
  assertTrue(sets == 0, "nothing switched")
end)

test("parity: a bare /pfe runs `config` in the library-absent build too", function()
  local NS2 = loadDegraded()
  local opens = 0
  NS2.OpenOptionsPanel = function() opens = opens + 1 end
  NS2.Slash.__cli:OnSlash("  ")
  assertTrue(opens == 1, "the stub dispatcher sent bare input to `config`")
end)

test("parity: the Slash stub dispatches verbs, aliases, typos and the disabled gate as the library does", function()
  local NS2, mocks2 = loadDegraded()
  local cli = NS2.Slash.__cli
  local function dispatch(msg)
    local before = #mocks2.__chat
    cli:OnSlash(msg)
    local out = {}
    for i = before + 1, #mocks2.__chat do out[#out + 1] = mocks2.__chat[i] end
    return out
  end
  local opens = 0
  NS2.OpenOptionsPanel = function() opens = opens + 1 end
  -- The first print of a library-less build carries the once-per-session missing-library notice;
  -- spend it here so the line counts below are the dispatcher's alone.
  dispatch("version")

  -- Running: the verb is lowercased, an alias resolves, a typo gets `unknown command` then help.
  local out = dispatch("  VERSION  ")
  assertTrue(#out == 1 and out[1]:find("v" .. NS2.Version(), 1, true) ~= nil, "`VERSION` ran the version verb")
  dispatch("options")
  assertTrue(opens == 1, "the `options` alias reached `config`")
  out = dispatch("wibble")
  assertTrue(#out > 1 and out[1]:find("unknown command 'wibble'", 1, true) ~= nil,
    "a typo got unknown command and then the help index")

  -- Disabled: a feature verb refuses on one line; a live verb and the bare form still answer; a typo
  -- is still a typo, not a refusal.
  -- This environment never runs InitDB, so there is no stored tree to write. The dispatcher asks the
  -- getter at dispatch time (settings/Slash.lua `isEnabled`), which is the seam to answer through.
  local getSetting = NS2.GetSetting
  NS2.GetSetting = function(path)
    if path == "enabled" then return false end
    return getSetting(path)
  end
  local line = cli:DisabledLine()
  out = dispatch("unlock")
  assertTrue(#out == 1 and out[1]:find(line, 1, true) ~= nil, "`unlock` refused on one line")
  out = dispatch("version")
  assertTrue(#out == 1 and out[1]:find(line, 1, true) == nil, "`version` answered while disabled")
  dispatch("")
  assertTrue(opens == 2, "the bare form opened the panel while disabled")
  out = dispatch("wibble")
  assertTrue(out[1]:find("unknown command 'wibble'", 1, true) ~= nil, "a typo while disabled is unknown")
end)

-- ── Skin (the owner's facade, and the seam's NS members; core/SkinSetup.lua) ─────────────────────

local skinDegraded -- one library-absent load for the three Skin cases
local function skinNS()
  if not skinDegraded then skinDegraded = loadDegraded() end
  return skinDegraded
end

test("parity: the degraded Skin facade answers every name the live facade carries", function()
  -- Live, NS.Skin is LibKa0s-Skin-1.0's `Skin:For("PartyFrameEnhanced")`; without the library it is
  -- the host's table, whose painting names are no-ops and whose Token / Color / Text answer the host
  -- copy NS.SKIN_FALLBACK and the owner tokens' defaults. A facade is per owner, so this is the
  -- two-table form, key for key, with nothing ignored: a vocabulary name the library adds fails
  -- here until the stub answers it.
  T.assertSurfaceParity(NS.Skin, skinNS().Skin, "Skin facade vs host stub", {})
end)

test("parity: the Skin seam publishes the same NS members on both paths", function()
  -- Members from: grep -nE '^\s*function NS\.[A-Za-z_]+|^\s*NS\.[A-Za-z_]+\s*=' core/SkinSetup.lua
  local f = io.open("core/SkinSetup.lua", "r")
  local src = f:read("*a")
  f:close()
  local found, n = {}, 0
  for line in src:gmatch("[^\r\n]+") do
    local key = line:match("^%s*function NS%.([A-Za-z_][A-Za-z0-9_]*)")
      or line:match("^%s*NS%.([A-Za-z_][A-Za-z0-9_]*)%s*[=,]")
    if key and not found[key] then found[key] = true; n = n + 1 end
  end
  assertTrue(found.ApplySkinChoice and n >= 8, "the derivation found only " .. n .. " members")
  local live, degraded = {}, {}
  for key in pairs(found) do live[key], degraded[key] = NS[key], skinNS()[key] end
  T.assertSurfaceParity(live, degraded, "Skin seam (NS members)")
end)

test("parity: each host-copy skin token is the live library's Ka0s Default value", function()
  -- The degraded facade answers Ka0s Default from NS.SKIN_FALLBACK, a copy of the library's own
  -- values limited to the tokens this addon reads; the owner tokens answer their own default. A
  -- copy is the thing that drifts, so each is held to LibKa0s-Skin-1.0's live answer here.
  -- red under: a token added to the copy with a value of its own, or the library moving a value.
  local live = T.mocks.LibStub("LibKa0s-Skin-1.0"):ResolveSkin("ka0s")
  local S2 = skinNS().Skin
  local n = 0
  local function same(label, c, want)
    for i = 1, 4 do
      local a, b = c[i] or 1, want[i] or 1
      assertTrue(math.abs(a - b) < 1e-6, ("%s[%d]: host copy %s, library %s"):format(label, i, a, b))
    end
  end
  for name, c in pairs(skinNS().SKIN_FALLBACK) do
    n = n + 1
    assertTrue(type(live[name]) == "table", name .. " is not a Ka0s Default color token in the library")
    same(name, c, live[name])
    same(name .. " (degraded Token)", S2.Token(name), live[name])
  end
  for name, def in pairs(skinNS().SKIN_TOKENS) do
    n = n + 1
    same(name .. " (degraded Token)", S2.Token(name), def.default)
  end
  assertTrue(n > 0, "the host copy is empty, so this case asserts nothing")
end)

test("parity: the degraded Skin facade's Escape writes the library's bytes for each host-copy token", function()
  -- Skin minor 19 (LibKa0s v1.129.0) put Escape on the facade. The stub's copy is held to the
  -- library's lib.Escape at Ka0s Default, and a token the copy does not carry answers the text alone.
  -- red under: a stub Escape that keeps the alpha, truncates instead of rounding, or returns nil.
  -- lib.Escape formats what lib:Color answers; Color is pinned to Ka0s Default for the call, since
  -- the client profile's default skin need not be Ka0s (Forever's is not).
  local lib = T.mocks.LibStub("LibKa0s-Skin-1.0")
  local ka0s = lib:ResolveSkin("ka0s")
  local S2 = skinNS().Skin
  local n = 0
  local savedColor = lib.Color
  lib.Color = function(_, _, name)
    local c = ka0s[name]
    if type(c) == "table" then return c[1], c[2], c[3], c[4] or 1 end
  end
  local ok, err = pcall(function()
    for name in pairs(skinNS().SKIN_FALLBACK) do
      n = n + 1
      T.assertEqual(S2.Escape(name, "Ab 1"), lib.Escape(name, "Ab 1"), name)
    end
  end)
  lib.Color = savedColor
  assertTrue(ok, tostring(err))
  assertTrue(n > 0, "the host copy is empty, so this case asserts nothing")
  T.assertEqual(S2.Escape("no.such.token", 42), "42")
end)

test("parity: the degraded Skin facade's FontFlags and HudFontSize never answer nil", function()
  -- Without the library a restyle still runs Element.FontStyle, which hands SetFont the flags and
  -- multiplies the size by Master scale; a nil from either raises on every restyle.
  -- red under: either override removed, so the generic no-op answers nil.
  local NS2 = skinNS()
  local S2 = NS2.Skin
  local function eq(label, got, want)
    assertTrue(got == want, ("%s: got %s, want %s"):format(label, tostring(got), tostring(want)))
  end
  eq("FontFlags(\"@skin\")", S2.FontFlags("@skin"), "OUTLINE")
  eq("FontFlags(nil)", S2.FontFlags(nil), "OUTLINE")
  eq("FontFlags(\"\")", S2.FontFlags(""), "")
  eq("FontFlags(\"THICKOUTLINE\")", S2.FontFlags("THICKOUTLINE"), "THICKOUTLINE")
  eq("HudFontSize(10)", S2.HudFontSize(10), 10)
  eq("HudFontSize(nil)", S2.HudFontSize(nil), 12)
  eq("HudFontSize(0)", S2.HudFontSize(0), 12)
  -- End to end through the library-absent load's own Element: what a restyle would draw.
  local flags, size = NS2.Element.FontStyle({ fontFlags = "@skin", fontSize = 14, fontFromSkin = true })
  eq("degraded Element.FontStyle flags", flags, "OUTLINE")
  eq("degraded Element.FontStyle size", size, 14)
  flags, size = NS2.Element.FontStyle({ fontFlags = "NONE" })
  eq("degraded Element.FontStyle NONE flags", flags, "")
  eq("degraded Element.FontStyle default size", size, 11)
end)
