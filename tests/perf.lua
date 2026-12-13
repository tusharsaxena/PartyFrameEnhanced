-- tests/perf.lua — the offline performance runner (performance-§9).
--
--   lua tests/perf.lua [--out <path>] [--label <text>]
--
-- DELIBERATELY OUTSIDE THE GREEN GATE: `lua tests/run.lua` never runs it, and no commit depends on
-- it. It asserts only deterministic quantities — API calls on the addon's own elements and bytes
-- allocated per iteration, each isolated by a full collect either side — and prints timings for
-- orientation only (compare scenarios within a run, never across machines).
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

os.exit(#failures == 0 and 0 or 1)
