-- Headless test runner for Ka0s Party Frame Enhanced.  Run from the repo root:  lua tests/run.lua
--
-- The registry, the assertions, the loader and the universal WoW-API mock are the shared kit under
-- tests/_kit/ (vendored from LibKa0s/testkit). What stays here is this addon's load list, the
-- lifecycle kick and the suite list — and nothing else (testing-§9).

local Kit        = dofile("tests/_kit/framework.lua")
local Loader     = dofile("tests/_kit/loader.lua")
local buildMocks = dofile("tests/wow_mock.lua")

local mocks = buildMocks()
local NS = {}

-- The test world is a party. The addon is party-only (docs/superpowers/specs/2026-09-15-test-mode-design.md
-- §1), and the kit's mock starts solo, which would hide every element every feature suite asserts on.
-- Suites that need solo or a raid set these two fields and put them back.
mocks.__context.inGroup, mocks.__context.inRaid = true, false

Loader.addonName = "PartyFrameEnhanced"

-- The vendored library files come from the XML the TOC loads them through (Loader.tocFiles cannot
-- see inside it); the addon's own files come from the TOC itself, so neither list can drift from
-- what the client loads. tests/test_loadorder.lua pins both derivations.
local LIB_FILES   = Loader.xmlFiles("libs/LibKa0s/LibKa0s.xml")
local ADDON_FILES = Loader.tocFiles("PartyFrameEnhanced.toc")

Loader.loadAll(LIB_FILES, NS, mocks)
Loader.loadAll(ADDON_FILES, NS, mocks)

-- Mirror the in-game lifecycle: OnInitialize opens the DB; OnEnable enables every module (the
-- features build their elements) and registers the settings panel.
NS:InitDB()
NS.addon:OnEnable()
while mocks.__fireTimers() > 0 do end

-- The live halves of the degradation-stub parity checks. The Options, DebugLog and Slash stubs
-- mirror INSTANCES (what lib:New returned), not the library tables LibStub answers, so they are
-- registered explicitly — before Kit.expose, which only auto-wires a source when none is set.
Kit.setSurfaceSource{
  ["LibKa0s-Options-1.0"]  = NS.Helpers,
  ["LibKa0s-DebugLog-1.0"] = NS.DebugLog,
  ["LibKa0s-Slash-1.0"]    = NS.Slash and NS.Slash.__cli,
  ["LibKa0s-Bus-1.0"]      = mocks.LibStub("LibKa0s-Bus-1.0", true),
  ["LibKa0s-Compat-1.0"]   = mocks.LibStub("LibKa0s-Compat-1.0", true),
  ["LibKa0s-Schema-1.0"]   = mocks.LibStub("LibKa0s-Schema-1.0", true),
}

_G.PFE_TEST = Kit.expose{
  NS = NS, mocks = mocks,
  -- The secret-value simulator (T.secret, T.reveal, T.installSecretValue, T.installSecretType;
  -- tests/_kit/secrets.lua) arrives through Kit.expose itself from kit revision 73.
  -- What the loader was actually fed, so tests/test_loadorder.lua compares it against a fresh read.
  loadedAddonFiles = ADDON_FILES,
  loadedLibFiles   = LIB_FILES,
  -- The debug-console lines `fn` wrote (the plain buffer) and the chat lines it printed. A report
  -- verb (`/pfe status`, debug-logging-§15) writes its body to the console and one pointer line to
  -- chat, so a suite asserting on the report reads the first list and one asserting on the pointer
  -- the second. The buffer is cleared first when it nears its cap, so a compaction cannot land
  -- mid-capture and shift the index this reads from.
  console = function(fn)
    local D = NS.DebugLog
    if #D.buffer > 2000 then D:Clear() end
    local before, chatBefore = #D.buffer, #mocks.__chat
    fn()
    local lines, chat = {}, {}
    for i = before + 1, #D.buffer do lines[#lines + 1] = D.buffer[i] end
    for i = chatBefore + 1, #mocks.__chat do chat[#chat + 1] = mocks.__chat[i] end
    return lines, chat
  end,
}

-- The consumer facts for the kit's shared diagnostics contract (debug-logging-§14), run against
-- this addon's own dispatcher: both forms, while disabled, append, ungated, the markers, and
-- `diag` not running the report. tests/test_diagnostics.lua adds the DX-PF sections.
Kit.diagnostics = {
  brand       = "Ka0s Party Frame Enhanced",
  dispatch    = function(line) NS.Slash:OnSlash(line) end,
  console     = function() return NS.DebugLog end,
  -- The flag directly, with no chat line: the case is about the report, not the ack.
  setDebug    = function(on) NS.State.debug = on and true or false end,
  -- Through the write seam, the same path `/pfe disable` takes, so the latch really stands down.
  setDisabled = function(off)
    NS.SetByPath("enabled", not off)
    while mocks.__fireTimers() > 0 do end
  end,
}

-- The typed-value gate and the skin-switch test (kit revision 50, skinning-§1): the rows and the
-- painted surfaces are tests/skin_facts.lua's.
Kit.skinValues, Kit.skinSwitch = dofile("tests/skin_facts.lua")(NS, mocks)

Kit.run{
  dir = "tests/",
  suites = {
    "test_loadorder",
    "test_schema",
    "test_database",
    "test_coresetup",
    "test_envsetup",
    "test_mediasetup",
    "test_debuglog",
    "test_perfsetup",
    "test_lifecycle",
    "test_bus",
    "test_compat",
    "test_providers",
    "test_anchor",
    "test_profile_switch",
    "test_castbars",
    "test_targetframes",
    "test_petframes",
    -- Per-unit style overrides (PFE#5).
    "test_unitstyle",
    "test_securefollow",
    "test_rangefade",
    "test_layers",
    "test_party",
    "test_preview",
    "test_standin",
    "test_preview_standin",
    -- The window fade (LibKa0s#98, FF-2): General > Window and the stand-in through the fader.
    "test_fade",
    -- "Use class color" in the preview (the player stand-in) and after a roster change (FB-PFE-01).
    "test_class_color_preview",
    -- No sample person typed outside tests/; the library is the one source (FB2-PFE-01, LibKa0s#104).
    "test_sample_names",
    "test_debug_coverage",
    "test_debug_reasons",
    "test_library_lines",
    "test_perf_buckets",
    { name = "test_prose", dir = "tests/_kit/" },
    "test_slash",
    "test_disabled",
    "test_diagnostics",
    "test_launcher",
    "test_launcher_skin_entry",
    "test_optionssetup",
    "test_settings_layout",
    "test_skinsetup",
    "test_skin_holders",
    "test_skin_hud",
    "test_skin_flip",
    "test_skin_fonts",
    { name = "test_skin_values", dir = "tests/_kit/" },
    { name = "test_skin_switch", dir = "tests/_kit/" },
    { name = "test_client_globals", dir = "tests/_kit/" },
    "test_skin_picker",
    "test_skin_outline",
    "test_skin_verb",
    "test_frame_budgets",
    "test_surface_parity",
    { name = "test_diagnostics_contract", dir = "tests/_kit/" },
    "test_vendor_sync",
    { name = "test_eol", dir = "tests/_kit/" },
    -- Kit revision 68: every TOC comment path resolves (LibKa0s#112).
    { name = "test_toc_paths", dir = "tests/_kit/" },
    { name = "test_layout_cap", dir = "tests/_kit/" },
    { name = "test_lizard_sighted", dir = "tests/_kit/" },
    -- Kit revision 77: no own ForeverDB load outside the library scheduler (performance-§14).
    { name = "test_foreverdb_loads", dir = "tests/_kit/" },
  },
}
