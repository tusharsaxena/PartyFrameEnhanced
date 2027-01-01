-- tests/perf.lua — the offline performance runner (performance-§9).
--
--   lua tests/perf.lua [--out <path>] [--label <text>]
--
-- DELIBERATELY OUTSIDE THE GREEN GATE: `lua tests/run.lua` never runs it, and no commit depends on
-- it. It asserts only deterministic quantities — API calls on the addon's own elements and bytes
-- allocated per iteration, each isolated by a full collect either side — and prints timings for
-- orientation only (compare scenarios within a run, never across machines).
-- The frame-budget checks at the end (performance-§13) are the exception: they hold wall clock to
-- the owner's budgets times the kit's machine factor, through tests/_kit/perf_budget.lua.
--
-- The reference point is SimplePartyTargets' measured history: ~7 full passes/s over 11 blocks and
-- 46 SetPoint calls per block per pass before per-owner updates, an anchor memo and event filtering.
-- The scenarios below pin the equivalent properties here: one resolve per burst, zero SetPoint on an
-- unchanged pass, per-unit events, a gated ticker that skips unchanged health.
--
-- Output with --out is the shared record schema, encoded by the same NS.Perf.EncodeJSON the in-game
-- probe uses.

local Loader     = dofile("tests/_kit/loader.lua")
local buildMocks = dofile("tests/wow_mock.lua")
Loader.addonName = "PartyFrameEnhanced"

local opts = { out = nil, label = "offline" }
do
  local i = 1
  while arg and arg[i] do
    local a = arg[i]
    if a == "--out" then opts.out = arg[i + 1]; i = i + 2
    elseif a == "--label" then opts.label = arg[i + 1] or opts.label; i = i + 2
    else
      io.stderr:write("unknown argument: " .. tostring(a) .. "\n")
      io.stderr:write("usage: lua tests/perf.lua [--out <path>] [--label <text>]\n")
      os.exit(2)
    end
  end
end

-- ── environment ─────────────────────────────────────────────────────────────────────────────

local mocks = buildMocks()
local NS = {}

-- A party: the addon is party-only, and the scenarios below measure it active.
mocks.__context.inGroup, mocks.__context.inRaid = true, false

-- Both halves derived, never copied (tests/test_loadorder.lua checks).
Loader.loadAll(Loader.xmlFiles("libs/LibKa0s/LibKa0s.xml"), NS, mocks)
Loader.loadAll(Loader.tocFiles("PartyFrameEnhanced.toc"), NS, mocks)
NS:InitDB()
NS.addon:OnEnable()
while mocks.__fireTimers() > 0 do end

-- The worst realistic case: all five units in a party, every feature on, attached to Blizzard's
-- raid-style frames (which include the player), elements locked (not previewing).
local p = NS.db.profile
p.locked, p.enabled, p.visibility = true, true, "always"
local container = mocks.CreateFrame("Frame")
container:Show()
container.memberUnitFrames = {}
for i, unit in ipairs(NS.Units.LIST) do
  local f = mocks.CreateFrame("Frame")
  rawset(f, "unit", unit)
  f:Show()
  container.memberUnitFrames[i] = f
end
mocks.CompactPartyFrame = container
mocks.EditModeManagerFrame = { UseRaidStylePartyFrames = function() return true end }
NS.Providers.Resolve()
NS.PublishVisibility()
while mocks.__fireTimers() > 0 do end

-- ── the API counting layer ──────────────────────────────────────────────────────────────────
--
-- Counted on the addon's OWN elements and their regions — the calls this addon makes into the
-- client per pass. Installed here rather than in tests/wow_mock.lua so the gated suite keeps
-- measuring the addon, not a counting shim.

local apiCalls = 0
local COUNTED = {
  "SetPoint", "ClearAllPoints", "SetValue", "SetMinMaxValues", "SetText", "SetFormattedText",
  "SetStatusBarColor", "SetAlpha", "Show", "Hide", "SetTexture", "SetTimerDuration",
  "SetVertexColor", "SetTextColor", "SetAttribute",
}
local setPoints = 0

local function count(obj)
  if type(obj) ~= "table" or obj.__counted then return end
  obj.__counted = true
  for _, m in ipairs(COUNTED) do
    local orig = obj[m]
    if type(orig) == "function" then
      local isSetPoint = m == "SetPoint"
      rawset(obj, m, function(self, ...)
        apiCalls = apiCalls + 1
        if isSetPoint then setPoints = setPoints + 1 end
        return orig(self, ...)
      end)
    end
  end
end

local function countElement(el)
  count(el)
  for _, key in ipairs({ "bar", "bg", "text", "text2", "icon", "spark", "shield", "marker", "border" }) do
    count(el[key])
  end
end

for _, unit in ipairs(NS.Units.LIST) do
  countElement(NS.CastBars.__bars[unit])
  countElement(NS.TargetFrames.__buttons[unit])
  countElement(NS.PetFrames.__buttons[unit])
end

-- ── measurement ─────────────────────────────────────────────────────────────────────────────

local results, failures = {}, {}

local function assert_(cond, msg)
  if not cond then failures[#failures + 1] = msg end
  return cond
end

local function measure(name, iterations, fn)
  collectgarbage("collect")
  collectgarbage("collect")
  apiCalls, setPoints = 0, 0
  local kbBefore = collectgarbage("count")
  local t0 = os.clock()
  for i = 1, iterations do fn(i) end
  local elapsed = os.clock() - t0
  local kbAfter = collectgarbage("count")
  local r = {
    name = name, iterations = iterations,
    totalMs = elapsed * 1000, msPerIter = (elapsed * 1000) / iterations,
    apiCalls = apiCalls, apiPerIter = apiCalls / iterations,
    setPointsPerIter = setPoints / iterations,
    bytesPerIter = ((kbAfter - kbBefore) * 1024) / iterations,
  }
  results[#results + 1] = r
  return r
end

local N = 1000

-- 1. Resolve coalescing: a burst of layout triggers in one frame costs ONE resolve. Forty is a
--    SecureGroupHeader re-sort firing OnAttributeChanged on every child several times.
local coalesced
do
  while mocks.__fireTimers() > 0 do end
  local before = #mocks.__timers
  for _ = 1, 40 do NS.Providers.Request() end
  coalesced = #mocks.__timers - before
  while mocks.__fireTimers() > 0 do end
  assert_(coalesced == 1, ("resolve coalescing: 40 requests armed %d resolves, expected 1"):format(coalesced))
end

-- 2. A resolve that finds the frames it already had.
local resolveSame = measure("resolveUnchanged", N, function() NS.Providers.Resolve() end)
assert_(resolveSame.apiPerIter == 0, "an unchanged resolve touched an element")

-- 3. The anchor memo: a full pass over all three features with nothing changed makes no SetPoint.
local anchorSame = measure("anchorUnchanged", N, function() NS.Anchor.ApplyAll() end)
assert_(anchorSame.setPointsPerIter == 0,
  ("an unchanged anchor pass made %.1f SetPoint calls, expected 0"):format(anchorSame.setPointsPerIter))

-- 3b. The secure-follow sync (modules/SecureFollow.lua, #3) with nothing changed: every LAYOUT,
--     CONFIG, PROFILE and VISIBILITY runs it, so it must write no attribute and build nothing.
local followHeader = NS.SecureFollow.__header()
assert_(followHeader ~= nil, "the secure-follow header was not built")
local followWrites = followHeader.__attrWrites
measure("followSyncUnchanged", N, NS.SecureFollow.Sync)
assert_(followHeader.__attrWrites == followWrites,
  ("an unchanged follow sync wrote %d attribute(s), expected 0"):format(followHeader.__attrWrites - followWrites))

-- 4. A cast lifecycle per unit: start then stop, all five units — the busiest event path. The cast
--    records are built once, outside the measured loop: they are the client's data, not the addon's.
local bars = NS.CastBars.__bars
local CASTS = {}
for _, unit in ipairs(NS.Units.LIST) do
  CASTS[unit] = { kind = "cast", name = "Heal", remaining = 1, total = 2 }
end
-- One cycle, shared by the warm-up and the measured body so the two cannot drift. A plain function
-- closing over CASTS and bars: it allocates nothing per call.
local function castCycle()
  for _, unit in ipairs(NS.Units.LIST) do
    mocks.__casts[unit] = CASTS[unit]
    bars[unit]:__fire("OnEvent", "UNIT_SPELLCAST_START", unit)
    mocks.__casts[unit] = nil
    bars[unit]:__fire("OnEvent", "UNIT_SPELLCAST_STOP", unit)
  end
end
-- The warm-up, untimed. The first cast on each bar adds fields the element and the mock never held
-- before: on the element, tick, __ticking, __manualFill and fade (modules/CastBars.lua's setTicking,
-- start and stop); in the mock's recorders, __scripts.OnUpdate, bar.__color / __min / __max,
-- text.__text, text2.__text, icon.__texture and shield.__alpha. Each new key can force a one-time
-- rehash of its table's hash part, about 696 bytes per bar (776 for the first), 3560 bytes for the
-- five. Spread over 1000 iterations that was the whole 3.6 bytes/iter, and the earlier 16.6: a
-- GC-stopped sweep allocates 3560 bytes for the first cycle and 0 for every later one
-- (docs/performance.md). The 1000 measured iterations below still run and are still asserted at
-- 24, so a real per-cycle allocation is not hidden by this.
castCycle()
local castBurst = measure("castStartStop", N, castCycle)

-- 5. The cast tick: five bars mid-cast, one frame each at the 0.1 s text refresh.
for _, unit in ipairs(NS.Units.LIST) do
  mocks.__casts[unit] = CASTS[unit]
  bars[unit]:__fire("OnEvent", "UNIT_SPELLCAST_START", unit)
end
local castTick = measure("castTick", N, function()
  for _, unit in ipairs(NS.Units.LIST) do
    local el = bars[unit]
    el:GetScript("OnUpdate")(el, 0.11)
  end
end)
for _, unit in ipairs(NS.Units.LIST) do
  mocks.__casts[unit] = nil
  bars[unit]:__fire("OnEvent", "UNIT_SPELLCAST_STOP", unit)
end

-- 6. The target-health ticker: five members all targeting something, health unchanged (the common
--    case between hits) and then changing every pass.
local tbuttons = NS.TargetFrames.__buttons
for _, unit in ipairs(NS.Units.LIST) do
  mocks.__units[NS.Units.TARGET[unit]] = { name = "Boar", health = 50, healthMax = 100, pct = 50, reaction = 2 }
  tbuttons[unit]:__fire("OnEvent", "UNIT_TARGET", unit)
end
-- The client's state-driver manager shows the five buttons; the tick paints only shown ones.
mocks.__runStateDrivers()
-- The ticker's own pass, called directly: through the kit's AceTimer every repeat also queues a
-- fresh timer entry, which is the harness's garbage, not the addon's.
local runTicker = NS.TargetFrames.__tick
local tickSame = measure("targetTickUnchanged", N, runTicker)
assert_(tickSame.apiPerIter == 0,
  ("an unchanged ticker pass made %.1f calls; unchanged plain health must be skipped"):format(tickSame.apiPerIter))
local tickMoving = measure("targetTickMoving", N, function(i)
  for _, unit in ipairs(NS.Units.LIST) do mocks.__units[NS.Units.TARGET[unit]].health = i % 100 end
  runTicker()
end)
for _, unit in ipairs(NS.Units.LIST) do mocks.__units[NS.Units.TARGET[unit]] = nil end
mocks.__runStateDrivers()
runTicker()
while mocks.__fireTimers() > 0 do end

-- 7. A settings drag: a color picker commits every 50 ms, each a full restyle of one feature.
local drag = measure("settingsDrag", 200, function(i)
  NS.SetByPath("castbar.barColor", { r = (i % 10) / 10, g = 0.5, b = 0, a = 1 })
end)

-- 8. Zero overhead: the busiest event path with capture off, pinned against the instrumentation
--    being absent (performance-§2, §9). The bracket `local t0 = Perf.on and debugprofilestop()`
--    cannot be compiled out, so "absent" is stood in for by counting the bracket's only two entry
--    points — the clock read and Perf.Note — and requiring zero of either per iteration while
--    Perf.on is false. A dormant bracket that reaches neither does exactly what an absent one does
--    apart from one table read and one branch. Comparing capture-off with capture-on instead would
--    pass a dormant bracket that allocated as much as an armed one. Modules resolve
--    `debugprofilestop` through the mock environment and read `Perf.Note` off the shared instance
--    at call time, so both wrappers see every bracket. No wall-clock assertion: timings here are
--    orientation only.
local function castOnce()
  mocks.__casts.party1 = CASTS.party1
  bars.party1:__fire("OnEvent", "UNIT_SPELLCAST_START", "party1")
  mocks.__casts.party1 = nil
  bars.party1:__fire("OnEvent", "UNIT_SPELLCAST_STOP", "party1")
end
local bracketCalls = 0
local origClock, origNote = mocks.debugprofilestop, NS.Perf.Note
mocks.debugprofilestop = function(...) bracketCalls = bracketCalls + 1; return origClock(...) end
NS.Perf.Note = function(...) bracketCalls = bracketCalls + 1; return origNote(...) end
local probeOff = measure("probeOverheadOff", N, castOnce)
local bracketOffPerIter = bracketCalls / N
bracketCalls = 0
NS.Perf.on = true
local probeOn = measure("probeOverheadOn", N, castOnce)
NS.Perf.on = false
local bracketOnPerIter = bracketCalls / N
mocks.debugprofilestop, NS.Perf.Note = origClock, origNote
assert_(bracketOffPerIter == 0,
  ("a dormant bracket made %.1f clock/Perf.Note calls per pass; capture off must reach neither"):format(
    bracketOffPerIter))
-- The counters are live: the same path, armed, does reach them — otherwise the zero above is vacuous.
assert_(bracketOnPerIter > 0, "the bracket counters saw no calls with capture on; the zero-overhead check is blind")
assert_(probeOff.apiPerIter == probeOn.apiPerIter, "the probe changed how many API calls a pass makes")

-- 9. The range-fade restack with nothing changed (modules/RangeFade.lua's restack, through
--    RangeFade.SyncStrata). LAYOUT, VISIBILITY, PROFILE and a general/master CONFIG each run it, and
--    for every unit it walks the whole party-frame subtree for the highest frame level. The subtree
--    is a stand-in of a raid-style member frame's realistic shape: twelve children (health and power
--    bars, texts, the role/ready/selection overlays, aura containers), three of them aura containers
--    holding four buttons each, so 24 descendants three levels deep. The stubs hand their children
--    back through unpack over a table built here, once, so the walk's garbage is the addon's alone.
local function stubFrame(level, kids)
  local f = { __level = level, __kids = kids or {} }
  function f:GetFrameLevel() return self.__level end
  function f:GetChildren() return unpack(self.__kids) end
  f.IsForbidden = function() return false end
  return f
end
for i = 1, #NS.Units.LIST do
  local kids = {}
  for k = 1, 12 do
    local buttons
    if k <= 3 then
      buttons = {}
      for b = 1, 4 do buttons[b] = stubFrame(20 + i + b) end
    end
    kids[k] = stubFrame(10 + k, buttons)
  end
  local member = container.memberUnitFrames[i]
  rawset(member, "__restackKids", kids)
  rawset(member, "GetChildren", function(self) return unpack(rawget(self, "__restackKids")) end)
  -- The kit mock answers IsForbidden through its catch-all __index (a fresh no-op closure per
  -- read, 96 bytes) and builds 48 bytes per GetFrameStrata: 720 bytes a restack that are the
  -- harness's, not the addon's. The member frame is the client's, so it answers both directly.
  rawset(member, "IsForbidden", function() return false end)
  rawset(member, "GetFrameStrata", function() return "MEDIUM" end)
end
NS.RangeFade.SyncStrata()   -- the first pass after the subtree arrived restacks; the measured ones find it unchanged
local stackedStrata, stackedLevel = NS.RangeFade.StackFor("party4")
local restack = measure("restackUnchanged", N, NS.RangeFade.SyncStrata)
-- The walk is live: the level answered is over the deepest aura button, not the member frame itself.
assert_(type(stackedLevel) == "number" and stackedLevel > 24,
  ("restack measured %s at level %s; the subtree walk did not reach the aura buttons"):format(
    tostring(stackedStrata), tostring(stackedLevel)))

-- 10. Own range check's ticker (modules/RangeFade.lua, PFE#13): every 0.5 s while it is on, in a
--     party, with a spell to ask, one IsSpellInRange per member. Unchanged: every answer as last
--     time, so nothing is written. Moving: every member crosses the range each tick, so all twelve
--     feature fade frames (four members, three features) are written. The mock spellbook answers from fields set here, once.
local ownRange = { party1 = true, party2 = true, party3 = true, party4 = true }
mocks.__context.classToken = "PRIEST"
mocks.C_SpellBook = { IsSpellKnown = function(id) return id == 2061 end }
mocks.C_Spell = {
  GetSpellInfo = function() return nil end,
  IsSpellInRange = function(_, unit) return ownRange[unit] end,
}
for _, unit in ipairs({ "party1", "party2", "party3", "party4" }) do mocks.__units[unit] = mocks.__units[unit] or {} end
NS.RangeFade.ResolveSpells()
NS.SetByPath("general.rangeFadeMode", "own")
assert_(NS.RangeFade.Ticking(), "Own range check's ticker is not running; the tick scenarios measure nothing")
NS.RangeFade.__tick()
local ownTickUnchanged = measure("ownTickUnchanged", N, NS.RangeFade.__tick)
local ownTickMoving = measure("ownTickMoving", N, function(i)
  local v = i % 2 == 0
  ownRange.party1, ownRange.party2, ownRange.party3, ownRange.party4 = v, v, v, v
  NS.RangeFade.__tick()
end)
NS.SetByPath("general.rangeFadeMode", "copy")

-- ── ceilings ────────────────────────────────────────────────────────────────────────────────
--
-- Set on 2026-09-15, after the perf pass (docs/performance.md records the before/after), and
-- re-derived on 2026-10-01 (PartyFrameEnhanced#12): every hot path measures 0 bytes/iter.
-- castStartStop read 16.6 on 2026-09-15 and 3.6 (or 5.4) from 2026-09-24, and the whole of it was
-- the first-cast warm-up above, one-time table growth on each bar, spread over 1000 iterations;
-- whether a new key crossed a power-of-two boundary in a hash part depended on how many keys the
-- element and the mock already held, which is why it moved at commits that touched no cast path.
-- With the untimed warm-up cycle it read 0 (0.6 on 2026-12-08: a fixed ~600 bytes per run that falls
-- as 1/N, not a per-cycle cost; docs/performance.md), and its ceiling is 0 + 24 like every other hot
-- path's. Each ceiling is its figure plus 24: SMALLER than the cheapest regression
-- it exists to catch — one extra table per iteration costs 64 bytes under this interpreter — so the
-- smallest allocation anyone can add to one of these paths trips it. Raise one only by re-measuring
-- and saying why; a rise IS the finding.
--
-- settingsDrag is reported and deliberately unasserted: it runs only while a player drags a control,
-- a guessed ceiling would gate on nothing, and 288 of its 925.9 bytes are the kit mock's own garbage
-- (six no-op closures its catch-all __index builds for RegisterForDrag and EnableMouse, which it
-- does not define). docs/performance.md attributes each move by commit.
local CEILINGS = {
  resolveUnchanged     = 24,
  anchorUnchanged      = 24,
  followSyncUnchanged  = 24,
  castStartStop        = 24,   -- 0 + 24 after the warm-up cycle (2026-10-01); was 41, from 16.6 + 24
  castTick             = 24,
  targetTickUnchanged  = 24,
  targetTickMoving     = 24,
  probeOverheadOff     = 24,
  restackUnchanged     = 24,   -- 0.1 + 24 (2026-12-08); read 4588.5 before the walk stopped packing children
  ownTickUnchanged     = 24,   -- set 2026-12-14 (PFE#13)
  ownTickMoving        = 24,   -- set 2026-12-14 (PFE#13)
}
for _, r in ipairs(results) do
  local ceiling = CEILINGS[r.name]
  if ceiling then
    assert_(r.bytesPerIter <= ceiling,
      ("%s allocated %.1f bytes/iter, over its %d-byte ceiling"):format(r.name, r.bytesPerIter, ceiling))
  end
end

-- ── report ──────────────────────────────────────────────────────────────────────────────────

print(("Ka0s Party Frame Enhanced \226\128\148 offline perf  (v%s, label '%s')"):format(NS.version, opts.label))
print(("40 layout requests coalesced into %d resolve%s"):format(coalesced, coalesced == 1 and "" or "s"))
print()
-- Five columns, exactly: tests/_kit/run-automated-tests.sh counts scenarios structurally as the
-- five-field rows under this header, so a sixth column makes every row invisible to it (the first
-- release-candidate run recorded "0 scenarios" for that reason). SetPoint counts get their own line.
print(("%-20s %8s %11s %9s %11s"):format("scenario", "iters", "ms/iter", "api/iter", "bytes/iter"))
for _, r in ipairs(results) do
  print(("%-20s %8d %11.5f %9.1f %11.1f"):format(
    r.name, r.iterations, r.msPerIter, r.apiPerIter, r.bytesPerIter))
end
print()
local sp = {}
for _, r in ipairs(results) do sp[#sp + 1] = ("%s %.1f"):format(r.name, r.setPointsPerIter) end
print("SetPoint calls/iter: " .. table.concat(sp, ", "))
print(("probeOverheadOff %g bracket calls/iter (capture on: %g)"):format(bracketOffPerIter, bracketOnPerIter))
print()
print("timings are for orientation only \226\128\148 compare scenarios within a run, never across machines")
if #failures > 0 then
  print()
  print(("%d assertion%s FAILED:"):format(#failures, #failures == 1 and "" or "s"))
  for _, f in ipairs(failures) do print("  - " .. f) end
end

-- ── frame budgets (performance-§13, LibKa0s#149) ────────────────────────────────────────────
--
-- Every check below goes through the kit's tests/_kit/perf_budget.lua and prints one `budget:` line.
-- Wall clock (`ms`, the largest iteration) is held to the owner's budgets times the kit's machine
-- factor: first open 50 ms, a transition or repaint 16 ms, any other frame 16 ms. The deterministic
-- figures are held strictly to BUDGET_CEIL: bytes allocated (gross, the collector stopped), client
-- API calls, AceGUI widgets acquired, frames created, and per report the lines it wrote. The AceGUI
-- is the kit's MOCK, so the ms is the Lua logic alone; the widget counts carry the in-client cost
-- (the audit's 10-30x estimates rest on them), and a count that grows is the regression this
-- section exists to catch.
--
-- WHAT IS COVERED. The addon opens no standalone window of its own: its HUD is the elements above,
-- built at OnEnable. The windows it configures are the library's, opened through its own seams: the
-- debug console, the perf panel and the first-run skin picker (first open and re-open each). Its
-- settings pages are its own building: the main About page, General (first draw, re-show, each
-- tab) and the three feature pages, Cast Bars, Target Frames and Pet Frames (first draw, re-show,
-- each tab, and the "Style for" banner from All units to one unit and back). The report verbs that
-- walk SavedVariables, the schema or the party: `/pfe diagnostics`, `/pfe list`, `/pfe status` and
-- `/pfe profile list`. The one mode start: `/pfe unlock` (the preview, preview-mode's unlock), in a
-- party, out of one (the stand-in party frame raised, its first build apart), and with the General
-- page open (the audit's row 6: the unlock re-reads the page on screen in place). Its stop, `/pfe
-- lock`, in the same three places (performance-§13: turning test mode off is a transition too).
-- The first tab of a tabbed page is measured from the second; it was drawn with the page, so with
-- kept tabs that click is a re-show (no widget), and its ceiling is pinned at 0 widgets. Not here: the Profiles page
-- (AceDBOptions' rows, not mocked) and a sim mode (the addon has none). Nothing in the addon is
-- stepped, so there is no B:stepped check.
--
-- THE CEILINGS: measured 2026-12-20 on both kit profiles, the larger of the two, plus about 2%,
-- rounded up (a byte ceiling never below 200, so a 0-byte re-show is not a hair trigger). A count
-- that has to grow moves its row in the same commit, and the commit says why. Re-measured
-- 2026-12-22 for LibKa0s v1.138.0 (OptionsTabbed 5 / OptionsScroll 15, the kept-body probes and the
-- stepped first visit, LibKa0s#160): every tab transition allocates 2.4-4.2 KB more, and the eight
-- rows that crossed their ceiling (generalTabWindow, castBarsPageFirstOpen, castBarsTabBar,
-- castBarsTabIcon, targetFramesTabMarker, petFramesTabSizeandposition, petFramesTabText,
-- petFramesTabMarker) moved by the same rule. No count moved. The same day, for the host half of
-- LibKa0s#160 (IR-R-PartyFrameEnhanced): the banner's unit switch is a view switch, so each
-- BannerAll (party1 back to All units) re-shows the kept All units body, 1 widget and about 43 KB
-- where it built 45-61 widgets and 440-720 KB; its rows are pinned down to the new figures. The
-- party1 bodies it keeps hold their widgets, so AceGUI's pool hands later first draws fewer to
-- reuse: targetFramesTabBar, targetFramesTabText and petFramesPageFirstOpen allocate 1.3-5% more
-- bytes (no count moved) and were re-pinned by the same rule. Re-measured 2026-12-28 for LibKa0s
-- v1.148.0 (RV-PF): generalTabWindow draws its fourth row, Tool window scale (91097 -> 101937 bytes,
-- 7 -> 8 widgets), and the library applies that scale on each show of the console, 144 bytes, which
-- debugConsoleReopen and reportStatus (it opens the console) both carry. petFramesTabBar's composed
-- rows carry the default sentence's stamp (429426 -> 432546). The four are re-pinned by the same rule.
-- Re-measured 2026-12-31 for the settings review of 2026-12-30, each row with the change that moved it:
-- castBarsPageFirstOpen draws two more sliders (364325 -> 401941 bytes, 9 -> 13 widgets).
-- The two Marker tabs draw Marker size (126282 -> 136722 and 126014 -> 136454 bytes, 10 -> 11 widgets), and
-- reportList prints the four new rows (174 -> 178 lines). On WoW Forever the library copies Cast Bars' row
-- list without the two Retail rows at every draw (clients-§4), about 1.2 KB: castBarsTabGeneral
-- (26986 bytes) and castBarsTabBarRevisit (30678) moved for it.
-- The seven preview rows were measured with logging on until 2026-12-31, by accident: the diagnostics
-- row before them turns it on for the session. They run with it off now, as the client does unless a
-- player asks, so a trace line no longer costs a transition's budget, and their ceilings came down to
-- the new figures by the same rule (previewStart, for one, 38500 -> 16600 bytes).
-- reportDiagnostics' line ceiling moved with them, 99 -> 101: the report gained two lines, the units'
-- own styles and what each unit is faded to now (it prints 100; its bytes and calls stayed under).
local BUDGET_CEIL = {
  debugConsoleFirstOpen          = { bytes = 292200, api = 60, widgets = 0, frames = 18 },
  debugConsoleReopen             = { bytes = 250, api = 0, widgets = 0, frames = 0 },
  perfPanelFirstOpen             = { bytes = 301800, api = 67, widgets = 0, frames = 14 },
  perfPanelReopen                = { bytes = 6900, api = 0, widgets = 0, frames = 0 },
  skinPickerFirstOpen            = { bytes = 590900, api = 507, widgets = 5, frames = 20 },
  skinPickerReopen               = { bytes = 90100, api = 461, widgets = 6, frames = 0 },
  aboutPageFirstOpen             = { bytes = 263100, api = 4, widgets = 25, frames = 0 },
  generalPageFirstOpen           = { bytes = 455100, api = 12, widgets = 22, frames = 7 },
  generalPageReshow              = { bytes = 200, api = 2, widgets = 0, frames = 0 },
  generalTabAllelements          = { bytes = 365500, api = 5, widgets = 31, frames = 0 },
  generalTabWindow               = { bytes = 104000, api = 5, widgets = 9, frames = 0 },
  generalTabSkin                 = { bytes = 528800, api = 5, widgets = 49, frames = 0 },
  generalTabMastercontrols       = { bytes = 22600, api = 5, widgets = 0, frames = 0 },
  generalTabSkinRevisit          = { bytes = 23300, api = 4, widgets = 0, frames = 0 },
  castBarsPageFirstOpen          = { bytes = 410000, api = 12, widgets = 14, frames = 7 },
  castBarsPageReshow             = { bytes = 200, api = 2, widgets = 0, frames = 0 },
  castBarsTabSizeandposition     = { bytes = 349300, api = 5, widgets = 26, frames = 0 },
  castBarsTabBar                 = { bytes = 592000, api = 21, widgets = 60, frames = 0 },
  castBarsTabBarRevisit          = { bytes = 31300, api = 18, widgets = 0, frames = 0 },
  castBarsTabText                = { bytes = 371300, api = 9, widgets = 33, frames = 0 },
  castBarsTabIcon                = { bytes = 108900, api = 5, widgets = 8, frames = 0 },
  castBarsTabGeneral             = { bytes = 27600, api = 5, widgets = 0, frames = 0 },
  castBarsBannerUnit             = { bytes = 755600, api = 22, widgets = 62, frames = 0 },
  castBarsBannerAll              = { bytes = 44500, api = 20, widgets = 1, frames = 0 },
  targetFramesPageFirstOpen      = { bytes = 363900, api = 12, widgets = 10, frames = 7 },
  targetFramesPageReshow         = { bytes = 200, api = 2, widgets = 0, frames = 0 },
  targetFramesTabSizeandposition = { bytes = 349300, api = 5, widgets = 26, frames = 0 },
  targetFramesTabBar             = { bytes = 553000, api = 21, widgets = 56, frames = 0 },
  targetFramesTabBarRevisit      = { bytes = 30100, api = 18, widgets = 0, frames = 0 },
  targetFramesTabText            = { bytes = 351800, api = 9, widgets = 34, frames = 0 },
  targetFramesTabMarker          = { bytes = 139500, api = 5, widgets = 11, frames = 0 },
  targetFramesTabGeneral         = { bytes = 26300, api = 5, widgets = 0, frames = 0 },
  targetFramesBannerUnit         = { bytes = 884500, api = 22, widgets = 58, frames = 0 },
  targetFramesBannerAll          = { bytes = 44300, api = 20, widgets = 1, frames = 0 },
  petFramesPageFirstOpen         = { bytes = 390500, api = 12, widgets = 10, frames = 7 },
  petFramesPageReshow            = { bytes = 200, api = 2, widgets = 0, frames = 0 },
  petFramesTabSizeandposition    = { bytes = 272100, api = 5, widgets = 26, frames = 0 },
  petFramesTabBar                = { bytes = 441200, api = 21, widgets = 44, frames = 0 },
  petFramesTabBarRevisit         = { bytes = 28400, api = 18, widgets = 0, frames = 0 },
  petFramesTabText               = { bytes = 307700, api = 9, widgets = 30, frames = 0 },
  petFramesTabMarker             = { bytes = 139200, api = 5, widgets = 11, frames = 0 },
  petFramesTabGeneral            = { bytes = 26100, api = 5, widgets = 0, frames = 0 },
  petFramesBannerUnit            = { bytes = 612300, api = 22, widgets = 46, frames = 0 },
  petFramesBannerAll             = { bytes = 42000, api = 20, widgets = 1, frames = 0 },
  reportDiagnostics              = { bytes = 220200, api = 116, widgets = 0, frames = 1, lines = 101 },
  reportList                     = { bytes = 124900, api = 0, widgets = 0, frames = 0, lines = 179 },
  reportStatus                   = { bytes = 7100, api = 10, widgets = 0, frames = 0, lines = 8 },
  reportProfileList              = { bytes = 1900, api = 0, widgets = 0, frames = 0, lines = 4 },
  previewStart                   = { bytes = 16600, api = 446, widgets = 0, frames = 0 },
  previewStartStandInFirst       = { bytes = 58700, api = 363, widgets = 0, frames = 3 },
  previewStartStandIn            = { bytes = 13800, api = 342, widgets = 0, frames = 0 },
  previewStartPanelOpen          = { bytes = 19000, api = 446, widgets = 0, frames = 0 },
  previewStop                    = { bytes = 11200, api = 598, widgets = 0, frames = 0 },
  previewStopStandIn             = { bytes = 10600, api = 329, widgets = 0, frames = 0 },
  previewStopPanelOpen           = { bytes = 13600, api = 598, widgets = 0, frames = 0 },
}

local PB = dofile("tests/_kit/perf_budget.lua")
local budgetOver
do
  local AceGUI = mocks.LibStub("AceGUI-3.0", true)
  local H = NS.Helpers

  -- Frames made, counted at the client's CreateFrame (modules and the library resolve it through
  -- the mock environment at call time).
  local framesMade = 0
  local realCreate = mocks.CreateFrame
  mocks.CreateFrame = function(...) framesMade = framesMade + 1; return realCreate(...) end

  -- Report lines: every line a `D:Report` body writes (`/pfe profile list`), counted on the way.
  local reportLines = 0
  do
    local D = NS.DebugLog
    local real = D.Report
    D.Report = function(self, cat, title, fn, ...)
      return real(self, cat, title, function(out, ...)
        return fn(function(line, ...) reportLines = reportLines + 1; return out(line, ...) end, ...)
      end, ...)
    end
  end
  local function chatLines() return #mocks.__chat end

  local api = PB.countCalls(mocks)
  local B = PB.new{ counters = {
    api     = api.count,
    widgets = function() return #AceGUI.__created end,
    frames  = function() return framesMade end,
  } }
  local function spec(name, t)
    t = t or {}
    t.ceilings = BUDGET_CEIL[name]
    return t
  end
  local function slash(line) NS.Slash:OnSlash(line) end
  local function settle() while mocks.__fireTimers() > 0 do end end

  -- ── the library windows this addon configures ──
  B:open("debugConsoleFirstOpen", function() NS.DebugLog:Show() end, spec("debugConsoleFirstOpen"))
  NS.DebugLog:Hide()
  B:frame("debugConsoleReopen", function() NS.DebugLog:Show() end,
    spec("debugConsoleReopen", { iters = 10, setup = function() NS.DebugLog:Hide() end }))
  NS.DebugLog:Hide()

  B:open("perfPanelFirstOpen", function() NS.Perf.ShowPanel() end, spec("perfPanelFirstOpen"))
  NS.Perf.HidePanel()
  B:frame("perfPanelReopen", function() NS.Perf.ShowPanel() end,
    spec("perfPanelReopen", { iters = 10, setup = function() NS.Perf.HidePanel() end }))
  NS.Perf.HidePanel()

  -- The first-run picker shows only while `skin.pickerSeen` is false; put back after each show.
  local function showPicker()
    local seen = NS.db.profile.skin.pickerSeen
    NS.db.profile.skin.pickerSeen = false
    NS.MaybeShowSkinPicker()
    NS.db.profile.skin.pickerSeen = seen
  end
  B:open("skinPickerFirstOpen", showPicker, spec("skinPickerFirstOpen"))
  NS.HideSkinPicker()
  B:frame("skinPickerReopen", showPicker,
    spec("skinPickerReopen", { iters = 10, setup = function() NS.HideSkinPicker() end }))
  NS.HideSkinPicker()
  settle()

  -- ── the settings pages ──
  -- Shown the way the client shows one: on screen first, then OnShow (the mock's Show fires none).
  local function show(panel) panel:Show(); panel:__fire("OnShow") end
  local function hide(panel) panel:Hide(); panel:__fire("OnHide") end
  local function pageCtx(pageKey)
    for _, c in ipairs(H.__panels()) do
      if c.pageKey == pageKey and c.scroll then return c end
    end
  end
  -- The strip's buttons in tab order (ctx.__tabKids also holds the content Frame). A click is the
  -- strip's own OnClick, the library's selectTab.
  local function tabButtons(ctx)
    local out = {}
    for _, f in ipairs(ctx and ctx.__tabKids or {}) do
      if f.__frameType == "Button" then out[#out + 1] = f end
    end
    return out
  end
  -- Click tab `i` (named `labels[i]` in the record), from tab `from`.
  local function tabCheck(prefix, ctx, labels, i, from)
    local name = prefix .. labels[i]:gsub("%W", "")
    B:transition(name, function()
      tabButtons(ctx)[i]:__fire("OnClick")
    end, spec(name, { iters = 10, setup = function()
      tabButtons(ctx)[from]:__fire("OnClick")
    end }))
  end
  -- Every tab of a tabbed page, each from the first, and the first from the second.
  local function allTabs(prefix, ctx, labels)
    local n = #tabButtons(ctx)
    if n ~= #labels then
      failures[#failures + 1] = ("%s: the page drew %d tabs, the record names %d"):format(prefix, n, #labels)
      return
    end
    for i = 2, n do tabCheck(prefix, ctx, labels, i, 1) end
    tabCheck(prefix, ctx, labels, 1, 2)
    tabButtons(ctx)[1]:__fire("OnClick")
  end

  -- A click back onto a tab already visited (audit rows 1-3): with kept tabs it is shown again, not
  -- built, so it makes no widget.
  local function revisit(prefix, ctx, labels, i)
    local name = prefix .. labels[i]:gsub("%W", "") .. "Revisit"
    tabButtons(ctx)[i]:__fire("OnClick")
    tabButtons(ctx)[1]:__fire("OnClick")
    B:transition(name, function()
      tabButtons(ctx)[i]:__fire("OnClick")
    end, spec(name, { iters = 10, setup = function()
      tabButtons(ctx)[1]:__fire("OnClick")
    end }))
    tabButtons(ctx)[1]:__fire("OnClick")
  end

  local mainPanel = mocks.__mainPanel
  B:open("aboutPageFirstOpen", function() show(mainPanel) end, spec("aboutPageFirstOpen"))
  hide(mainPanel)

  local general = mocks.__subcategories["General"]
  B:open("generalPageFirstOpen", function() show(general) end, spec("generalPageFirstOpen"))
  hide(general)
  B:repaint("generalPageReshow", function() show(general) end,
    spec("generalPageReshow", { iters = 10, setup = function() hide(general) end }))
  allTabs("generalTab", pageCtx("general"), { "Master controls", "All elements", "Window", "Skin" })
  revisit("generalTab", pageCtx("general"), { "Master controls", "All elements", "Window", "Skin" }, 4)
  hide(general)

  -- The three feature pages (settings/ElementRows.lua's BuildPage): the same shape each.
  local FEATURES = {
    { key = "castbar", title = "Cast Bars", prefix = "castBars",
      tabs = { "General", "Size and position", "Bar", "Text", "Icon" } },
    { key = "target", title = "Target Frames", prefix = "targetFrames",
      tabs = { "General", "Size and position", "Bar", "Text", "Marker" } },
    { key = "pet", title = "Pet Frames", prefix = "petFrames",
      tabs = { "General", "Size and position", "Bar", "Text", "Marker" } },
  }
  for _, f in ipairs(FEATURES) do
    local panel = mocks.__subcategories[f.title]
    B:open(f.prefix .. "PageFirstOpen", function() show(panel) end, spec(f.prefix .. "PageFirstOpen"))
    hide(panel)
    B:repaint(f.prefix .. "PageReshow", function() show(panel) end,
      spec(f.prefix .. "PageReshow", { iters = 10, setup = function() hide(panel) end }))
    local ctx = pageCtx(f.key)
    allTabs(f.prefix .. "Tab", ctx, f.tabs)
    revisit(f.prefix .. "Tab", ctx, f.tabs, 3)
    -- The "Style for" banner (options-ui-§14): All units to party1 re-renders the page on screen with
    -- the style tabs alone; party1 back to All units restores the whole strip.
    local function pick(key)
      local dd = ctx.__bannerDropdown
      dd.callbacks.OnValueChanged(dd, "OnValueChanged", key)
    end
    B:transition(f.prefix .. "BannerUnit", function() pick("party1") end,
      spec(f.prefix .. "BannerUnit", { iters = 10, setup = function() pick("all") end }))
    B:transition(f.prefix .. "BannerAll", function() pick("all") end,
      spec(f.prefix .. "BannerAll", { iters = 10, setup = function() pick("party1") end }))
    pick("all")
    hide(panel)
  end

  -- ── report verbs ──
  -- Each into an emptied console, so every iteration is the same report. `lines` is what it wrote.
  -- Logging goes on first, so what login held for the console lands here and not in the first of them.
  NS.DebugLog:SetEnabled(true)
  local diagLines = 0
  B:frame("reportDiagnostics", function()
    diagLines = diagLines + (NS.DebugLog:RunDiagnostics() or 0)
  end, spec("reportDiagnostics", { iters = 10, setup = function() NS.DebugLog:Clear() end,
    counters = { lines = function() return diagLines end } }))
  NS.DebugLog:Hide()
  -- The slash reports print to chat, the console or both: `lines` counts the two.
  local function lines() return reportLines + chatLines() end
  local function emptied() NS.DebugLog:Clear() end
  for _, verb in ipairs({ { "reportList", "list" }, { "reportStatus", "status" },
                          { "reportProfileList", "profile list" } }) do
    B:frame(verb[1], function() slash(verb[2]) end, spec(verb[1], { iters = 10, setup = emptied,
      counters = { lines = lines } }))
  end
  NS.DebugLog:Hide()

  -- ── mode starts (performance-§13: a test mode start is a transition) ──
  -- The preview: `/pfe unlock` from locked paints every enabled element's placeholder.
  -- With logging off, as at every login: the diagnostics report above turned it on.
  NS.State.debug = false
  local function lock() slash("lock"); settle() end
  B:transition("previewStart", function() slash("unlock") end, spec("previewStart", {
    iters = 10, setup = lock }))
  lock()
  -- Turning the preview off is a transition too (performance-§13): `/pfe lock` from unlocked, in a
  -- party, out of one (the stand-in lowered) and with the General page on screen (the lock re-reads
  -- the page's values in place, 01_AUDIT row 6).
  local function unlock() slash("unlock"); settle() end
  B:transition("previewStop", function() slash("lock") end, spec("previewStop", {
    iters = 10, setup = unlock }))
  lock()
  -- Out of a party the stand-in party frame carries the placeholders: its first raise builds it.
  mocks.__context.inGroup = false
  B:transition("previewStartStandInFirst", function() slash("unlock") end,
    spec("previewStartStandInFirst"))
  lock()
  B:transition("previewStartStandIn", function() slash("unlock") end, spec("previewStartStandIn", {
    iters = 10, setup = lock }))
  lock()
  B:transition("previewStopStandIn", function() slash("lock") end, spec("previewStopStandIn", {
    iters = 10, setup = unlock }))
  lock()
  mocks.__context.inGroup = true
  -- With the General page on screen: the unlock re-reads the panel the player is looking at.
  show(general)
  B:transition("previewStartPanelOpen", function() slash("unlock") end, spec("previewStartPanelOpen", {
    iters = 10, setup = lock }))
  lock()
  B:transition("previewStopPanelOpen", function() slash("lock") end, spec("previewStopPanelOpen", {
    iters = 10, setup = unlock }))
  lock()
  hide(general)

  mocks.CreateFrame = realCreate
  api.restore()
  budgetOver = B:finish(true)
end

-- Keep the unused locals honest: these are reported, not asserted beyond the table above.
local _ = castBurst and castTick and tickMoving and drag and restack and ownTickUnchanged and ownTickMoving

if opts.out then
  local buckets = {}
  for _, r in ipairs(results) do
    buckets[r.name] = { calls = r.iterations, totalMs = r.totalMs, maxMs = r.msPerIter,
                        apiPerIter = r.apiPerIter, bytesPerIter = r.bytesPerIter }
  end
  local fh, err = io.open(opts.out, "w")
  if not fh then
    io.stderr:write("cannot write " .. opts.out .. ": " .. tostring(err) .. "\n")
    os.exit(2)
  end
  fh:write(NS.Perf.EncodeJSON({
    schema = NS.Perf.SCHEMA, addon = "PartyFrameEnhanced", source = "offline",
    version = NS.version, interface = 0, timestamp = os.time(), label = opts.label,
    buckets = buckets, coalescing = { requests = 40, resolves = coalesced }, failures = failures,
    fps = { active = { seconds = 0, frames = 0, avgFps = 0, msPerFrame = 0 },
            suspended = { seconds = 0, frames = 0, avgFps = 0, msPerFrame = 0 },
            deltaMsPerFrame = 0 },
  }), "\n")
  fh:close()
  print("wrote " .. opts.out)
end

os.exit((#failures == 0 and (budgetOver or 0) == 0) and 0 or 1)
