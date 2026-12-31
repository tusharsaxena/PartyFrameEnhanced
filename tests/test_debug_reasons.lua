-- tests/test_debug_reasons.lua — the lines that say why (debug-logging-§8): the refusals, the dead
-- ends and the login facts of docs/debug-coverage/2026-12-30/, one case per row (DC-1 to DC-17),
-- each with its quiet half (§9) and what the path builds with logging off (§4).
-- tests/test_debug_coverage.lua carries the main flows.

local T = _G.PFE_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local NS, mocks = T.NS, T.mocks

--- The `Tag message` lines `fn` wrote with logging on. Both of the addon's ways in are seen: the
--- bare NS.Debug and the console's gates, which reach the console's Add. The gates are re-armed
--- first, so a line an earlier case wrote cannot hold this one's back. Put back after, raising or not.
local function trace(fn)
  local lines = {}
  local console = NS.DebugLog
  local savedDebug, savedAdd, savedFlag = NS.Debug, console.Add, NS.State.debug
  console:Clear()
  NS.State.debug = true
  NS.Debug = function(tag, fmt, ...) lines[#lines + 1] = tag .. " " .. fmt:format(...) end
  console.Add = function(_, tag, msg) lines[#lines + 1] = tag .. " " .. tostring(msg) end
  local ok, err = pcall(fn, lines)
  NS.Debug, console.Add, NS.State.debug = savedDebug, savedAdd, savedFlag
  if not ok then error(err, 0) end
  return lines
end

local function count(lines, prefix)
  local n = 0
  for _, line in ipairs(lines) do
    if line:sub(1, #prefix) == prefix then n = n + 1 end
  end
  return n
end

local function said(lines, prefix, n, why)
  assertEqual(count(lines, prefix), n, (why or prefix) .. " in: " .. table.concat(lines, " | "))
end

--- Runs `fn` with logging off and answers how many lines reached the console (none, always).
local function silent(fn)
  local saved = NS.State.debug
  NS.State.debug = false
  local before = #NS.DebugLog.buffer
  local ok, err = pcall(fn)
  NS.State.debug = saved
  if not ok then error(err, 0) end
  return #NS.DebugLog.buffer - before
end

local function settle()
  for _ = 1, 10 do if mocks.__fireTimers() == 0 then break end end
  mocks.__runStateDrivers()
end

local function party(inGroup, inRaid)
  mocks.__context.inGroup, mocks.__context.inRaid = inGroup, inRaid or false
  mocks.__fireEvent("GROUP_ROSTER_UPDATE")
  settle()
end

--- In a party, every feature on and freely placed, no style of a unit's own, the player's row left
--- out; `done` puts the row's default back.
local function world(done)
  local p = NS.db.profile
  p.enabled, p.visibility, p.locked = true, "always", true
  p.general.provider, p.general.includePlayer = "auto", done or false
  p.general.rangeFadeMode = NS.defaults.profile.general.rangeFadeMode
  for _, key in ipairs({ "castbar", "target", "pet" }) do
    p[key].enabled, p[key].anchorMode, p[key].units = true, "free", nil
  end
  mocks.InCombatLockdown = function() return false end
  mocks.__context.inGroup, mocks.__context.inRaid = true, false
  NS.State.inParty, NS.State.inCombat = true, false
  NS.bus:SendMessage(NS.MSG.PROFILE)
  settle()
end

local function case(name, fn)
  test(name, function()
    world()
    local ok, err = pcall(fn)
    world(NS.defaults.profile.general.includePlayer)
    if not ok then error(err, 0) end
  end)
end

local function readFile(path)
  local f = assert(io.open(path, "rb"))
  local src = f:read("*a")
  f:close()
  return src
end

--- The `[Tag] text` lines of a report, built and not written.
local function report()
  local out = {}
  for i, line in ipairs(NS.DebugLog:BuildDiagnostics().lines) do out[i] = line[1] .. " " .. line[2] end
  return out
end

-- ── the target and pet frames (DC-1, DC-6, DC-16) ─────────────────────────────────────────────

case("reasons: the target line names a plain, a secret and a missing target, and tests no name bare", function()
  -- red under: `UnitCharacterName(token) or "nothing"`, which truth-tests a name that may be secret.
  -- The kit's stand-in for a secret is a table and passes such a test, so the source is read too.
  local btn = NS.TargetFrames.__buttons.party1
  local SECRET = T.secret("Boar")
  local restore = T.installSecretValue(mocks)
  local names = { "Boar", SECRET, nil }
  local savedName = NS.Compat.UnitCharacterName
  local at = 1
  NS.Compat.UnitCharacterName = function() return names[at] end
  local ok, lines = pcall(trace, function()
    for i = 1, 3 do at = i; btn:__fire("OnEvent", "UNIT_TARGET", "party1") end
  end)
  NS.Compat.UnitCharacterName = savedName
  restore()
  assertTrue(ok, tostring(lines))
  said(lines, "Target party1 targets Boar", 1)
  said(lines, "Target party1 targets <secret>", 1)
  said(lines, "Target party1 targets nothing", 1)
  for _, path in ipairs({ "modules/TargetFrames.lua", "modules/PetFrames.lua" }) do
    local src = readFile(path):gsub("%-%-[^\n]*", "")
    assertTrue(not src:find("UnitCharacterName%b()%s+or%s"), path .. " tests a name bare")
    assertTrue(not src:find("UnitCharacterName%b()%s+and%s"), path .. " tests a name bare")
  end
end)

case("reasons: a target or pet frame that is not allowed to show says why, once per feature", function()
  -- red under: only `driver: hide`, which says that a frame is gone and never why.
  local lines = trace(function()
    for _ = 1, 100 do NS.PublishVisibility() end
  end)
  said(lines, "Target player not shown: unit not included", 1, "one line for 100 passes")
  said(lines, "Pet player not shown: unit not included", 1)
  lines = trace(function() party(false) end)
  said(lines, "Target all not shown: not in a party", 1)
  said(lines, "Pet all not shown: not in a party", 1)
  party(true)
  lines = trace(function() NS.SetByPath("target.anchorMode", "attached"); settle() end)
  said(lines, "Target player not shown: unit not included; party1, party2, party3, party4 not shown: "
    .. "no party frame for the unit", 1)
  lines = trace(function() NS.SetByPath("target.enabled", false); settle() end)
  said(lines, "Target all not shown: target frames off", 1)
  lines = trace(function() NS.SetByPath("pet.enabled", false); settle() end)
  said(lines, "Pet all not shown: pet frames off", 1)
  NS.SetByPath("pet.enabled", true)
  lines = trace(function() NS.SetByPath("visibility", "never"); settle() end)
  said(lines, "Pet player not shown: unit not included", 0, "one reason a pass")
  said(lines, "Pet all not shown: General visibility", 1)
  assertEqual(silent(function() NS.SetByPath("visibility", "always"); settle() end), 0)
end)

case("reasons: the report's button lines give the same reason", function()
  -- red under: `allowed=false`, with the reason left to be worked out from other lines.
  party(false)
  local text = table.concat(report(), "\n")
  assertTrue(text:find("elem target party1:[^\n]*allowed=false[^\n]*why=not in a party") ~= nil, text)
  party(true)
  text = table.concat(report(), "\n")
  assertTrue(text:find("elem target party1:[^\n]*allowed=true") ~= nil)
  assertTrue(not text:find("elem target party1:[^\n]*why="), "a frame that may show gives no reason")
end)

case("reasons: a pass over five buttons writes one driver line per feature, held or not", function()
  -- red under: one line per button, ten whenever a party forms (178 of a session's 349 lines).
  party(false)
  local lines = trace(function() party(true) end)
  said(lines, "Secure Target: 4 driver(s) set, [@party1target,exists] show; hide", 1)
  said(lines, "Secure Pet: 4 driver(s) set, [@partypet1,exists] show; hide", 1)
  said(lines, "Secure Target", 1, "nothing per button")
  -- The unlock shows all five, the player's included.
  lines = trace(function() NS.SetByPath("locked", false); settle() end)
  said(lines, "Secure Target: ", 1)
  NS.SetByPath("locked", true)
  settle()
  -- Held in combat: one line when the queue is flushed.
  local locked = true
  mocks.InCombatLockdown = function() return locked end
  lines = trace(function() NS.SetByPath("visibility", "inCombat") end)
  said(lines, "Secure Target: ", 0, "nothing is set yet")
  locked = false
  lines = trace(function() NS.addon:OnLeaveCombat() end)
  said(lines, "Secure Target: 4 driver(s) set, [nocombat] hide; [@party1target,exists] show; hide", 1)
  NS.SetByPath("visibility", "always")
  lines = trace(function() NS.SetByPath("enabled", false); settle() end)
  said(lines, "Secure Target: 5 driver(s) released", 1)
  said(lines, "Target all not shown", 0, "the Lifecycle line already says it")
  assertEqual(silent(function() NS.SetByPath("enabled", true); settle() end), 0)
end)

-- ── the cast bars (DC-5, DC-17) ───────────────────────────────────────────────────────────────

--- One cast by `unit`, from its start to a plain stop and the end of the fade.
local function castOnce(unit, kind)
  local bar = NS.CastBars.__bars[unit]
  mocks.__casts[unit] = { kind = kind or "cast", name = "Heal", remaining = 1, total = 2 }
  bar:__fire("OnEvent", kind == "channel" and "UNIT_SPELLCAST_CHANNEL_START" or "UNIT_SPELLCAST_START", unit)
  mocks.__casts[unit] = nil
  bar:__fire("OnEvent", "UNIT_SPELLCAST_STOP", unit)
  local up = bar:GetScript("OnUpdate")
  for _ = 1, 4 do if up then up(bar, 1) end end
end

case("reasons: a cast bar that shows says so once per unit, and again after it was hidden", function()
  -- red under: a shown bar leaving no line, so one that never shows has nothing to be compared with.
  local lines = trace(function()
    for _ = 1, 100 do castOnce("party1") end
    castOnce("party1", "channel")
  end)
  said(lines, "Cast ", 1, "one line for 101 casts")
  said(lines, "Cast party1 bar shows (cast)", 1)
  lines = trace(function()
    castOnce("party2")
    NS.db.profile.visibility = "never"
    castOnce("party2")
    NS.db.profile.visibility = "always"
    castOnce("party2")
  end)
  said(lines, "Cast party2 bar shows (cast)", 2)
  said(lines, "Cast party2 is casting but hidden: General visibility", 1)
  assertEqual(silent(function() castOnce("party1") end), 0)
end)

case("reasons: a cast event with no cast to read says so, once until one is read", function()
  -- red under: the bar going idle without a word, which reads like an event that never came.
  local bar = NS.CastBars.__bars.party1
  local function unread() bar:__fire("OnEvent", "UNIT_SPELLCAST_START", "party1") end
  local lines = trace(function() for _ = 1, 100 do unread() end end)
  said(lines, "Cast party1 cast event, but the client gives no cast", 1)
  lines = trace(function() unread(); castOnce("party1"); unread() end)
  said(lines, "Cast party1 cast event, but the client gives no cast", 2, "a cast that was read re-arms it")
end)

case("reasons: a hidden cast bar gives each reason once, however many casts it hides", function()
  -- red under: the end of each cast forgetting the reason, so 100 hidden casts gave 100 lines.
  NS.db.profile.visibility = "never"
  local lines = trace(function() for _ = 1, 100 do castOnce("party1") end end)
  said(lines, "Cast party1 is casting but hidden: General visibility", 1)
  lines = trace(function()
    castOnce("party1")
    NS.db.profile.visibility = "always"
    castOnce("party1")
    NS.db.profile.visibility = "never"
    castOnce("party1")
  end)
  said(lines, "Cast party1 is casting but hidden: General visibility", 2, "a shown bar brings the line back")
end)

-- ── login, the party frames and refusals of the client (DC-2, DC-3, DC-4, DC-7, DC-11) ────────

--- An error object that counts how often it is made into text.
local function countingError(text)
  local seen = { n = 0 }
  return setmetatable({}, { __tostring = function() seen.n = seen.n + 1; return text end }), seen
end

--- What turning logging on writes now: the console's held lines and their bracket.
local function atEnable()
  local saved = NS.State.debug
  NS.State.debug = false
  local before = #NS.DebugLog.buffer
  NS.DebugLog:SetEnabled(true)
  local out = {}
  for i = before + 1, #NS.DebugLog.buffer do out[#out + 1] = NS.DebugLog.buffer[i] end
  NS.State.debug = saved
  return table.concat(out, "\n")
end

local function occurrences(text, needle)
  local n, at = 0, 1
  while true do
    local i, j = text:find(needle, at, true)
    if not i then return n end
    n, at = n + 1, j + 1
  end
end

--- EllesmereUI's header with one protected child whose wrap the client refuses with `err`.
local function refusedWrap(err)
  local frame = mocks.CreateFrame("Button")
  rawset(frame, "unit", "party1")
  rawset(frame, "IsProtected", function() return true end)
  frame:Show()
  local header = mocks.CreateFrame("Frame", "ERFPartyHeader")
  header:Show()
  header[1] = frame
  local savedWrap, savedAddOns = mocks.SecureHandlerWrapScript, mocks.C_AddOns
  mocks.ERFPartyHeader = header
  mocks.C_AddOns = { IsAddOnLoaded = function(name) return name == "EllesmereUIRaidFrames" end }
  mocks.SecureHandlerWrapScript = function() error(err, 0) end
  local ok, raised = pcall(function() NS.Providers.Resolve(); settle() end)
  mocks.ERFPartyHeader, mocks.SecureHandlerWrapScript, mocks.C_AddOns = nil, savedWrap, savedAddOns
  NS.Providers.Resolve()
  settle()
  if not ok then error(raised, 0) end
end

case("reasons: a refused follow builds no text with logging off, and the report keeps the first reason", function()
  -- red under: tostring(err) and the gate's key built before the gate, and the reason then lost.
  local savedN, savedWhy = NS.State.followRefused, NS.State.followRefusedWhy
  NS.State.followRefused, NS.State.followRefusedWhy = 0, nil
  local err, seen = countingError("coverage: counted")
  local ok, raised = pcall(function()
    assertEqual(silent(function() refusedWrap(err) end), 0)
    assertEqual(NS.State.followRefused, 1, "the refusal is counted")
    assertEqual(seen.n, 0, "nothing is made into text with logging off")
    NS.State.followRefusedWhy = nil
    refusedWrap("coverage: protected call")
    refusedWrap("coverage: a later reason")
    local text = table.concat(report(), "\n")
    assertTrue(text:find("refused=3 (coverage: protected call)", 1, true) ~= nil, text)
    local lines = trace(function() refusedWrap("coverage: said") end)
    said(lines, "Follow wrap refused, that frame keeps the fade: coverage: said", 1)
  end)
  NS.State.followRefused, NS.State.followRefusedWhy = savedN, savedWhy
  if not ok then error(raised, 0) end
  assertTrue(not table.concat(report(), "\n"):find("refused=0 (", 1, true), "no refusal, no reason")
end)

case("reasons: a refused event at the stand-up is joined into a line only with logging on", function()
  -- red under: table.concat over the refused names, logging on or off.
  local rejected = { "event:COVERAGE_EVENT", "event:COVERAGE_OTHER" }
  local savedUp, savedConcat, savedList = NS.busRecord.StandUp, table.concat, NS.RejectedEvents
  local joined = 0
  NS.RejectedEvents = {}
  NS.busRecord.StandUp = function() return 0, rejected end
  rawset(table, "concat", function(t, ...)
    if t == rejected then joined = joined + 1 end
    return savedConcat(t, ...)
  end)
  local ok, lines = pcall(function()
    silent(NS.BusStandUp)
    assertEqual(joined, 0, "joins with logging off")
    assertEqual(#NS.RejectedEvents, 2, "the report still names them")
    return trace(NS.BusStandUp)
  end)
  NS.busRecord.StandUp, NS.RejectedEvents = savedUp, savedList
  rawset(table, "concat", savedConcat)
  if not ok then error(lines, 0) end
  said(lines, "Bus rejected on stand-up: event:COVERAGE_EVENT, event:COVERAGE_OTHER", 1)
end)

case("reasons: a settings upgrade at login is held and written when logging goes on, once", function()
  -- red under: the success line through the gated sink at login, when logging is always off.
  local g, p = NS.db.global, NS.db.profile
  local stamp = g.schemaVersion
  atEnable()
  g.schemaVersion = 6
  silent(function() NS:RunMigrations() end)
  local first, second = atEnable(), atEnable()
  assertEqual(occurrences(first, "[Migrate] v6 \226\134\146 v7 ("), 1, first)
  assertEqual(occurrences(first, "[Migrate] v7 \226\134\146 v8 ("), 1, first)
  assertEqual(occurrences(second, "[Migrate]"), 0, "and not again")
  -- A profile that never met the ladder is moved by the check after it.
  g.schemaVersion = stamp
  p.skin.fullSkinReset = nil
  silent(function() NS:RunMigrations() end)
  assertEqual(occurrences(atEnable(), "[Migrate] profile 'Default' moved onto the skin"), 1)
  silent(function() NS:RunMigrations() end)
  assertEqual(occurrences(atEnable(), "[Migrate]"), 0, "a current store holds nothing")
end)

case("reasons: two login facts wait for logging to be turned on", function()
  -- red under: Edit Mode's refusal and the missing secure wrap going to the gated sink at login.
  atEnable()
  local registry, savedWrap = mocks.EventRegistry, mocks.SecureHandlerWrapScript
  local savedRegister = registry.RegisterCallback
  registry.RegisterCallback = function() error("coverage: refused at login", 0) end
  mocks.SecureHandlerWrapScript = nil
  silent(function()
    NS.Providers:Suspend()
    NS.Providers:Resume()
    NS.SecureFollow:OnEnable()
  end)
  registry.RegisterCallback, mocks.SecureHandlerWrapScript = savedRegister, savedWrap
  NS.Providers:Suspend()
  NS.Providers:Resume()
  settle()
  local text = atEnable()
  assertEqual(occurrences(text, "[Provider] EditMode.Exit register failed: coverage: refused at login"), 1, text)
  assertEqual(occurrences(text, "[Follow] no SecureHandlerWrapScript: in-combat follow off, the fade stays"), 1, text)
end)

case("reasons: a resolve that finds no party frames names the cause, once", function()
  -- red under: `none: no party frames`, whatever the cause.
  local function resolves(n) for _ = 1, n do NS.Providers.Resolve() end; settle() end
  local lines = trace(function() resolves(100) end)
  said(lines, "Provider none: no party frames on screen", 1)
  lines = trace(function() party(false); resolves(3) end)
  said(lines, "Provider none: not in a party", 1)
  party(true)
  lines = trace(function() NS.SetByPath("general.provider", "ellesmere"); resolves(3) end)
  said(lines, "Provider none: ellesmere is chosen but not loaded", 1)
  NS.db.profile.enabled = false
  lines = trace(function() resolves(3) end)
  NS.db.profile.enabled = true
  said(lines, "Provider none: addon disabled", 1)
end)

case("reasons: a party frame on screen whose unit cannot be read is counted, once", function()
  -- red under: the frame skipped without a word, which reads like a frame that is not there.
  local pf = mocks.CreateFrame("Frame", "PartyFrame")
  pf:Show()
  local good, bad = mocks.CreateFrame("Button"), mocks.CreateFrame("Button")
  rawset(good, "unit", "party1")
  rawset(bad, "GetAttribute", function() return nil end)
  good:Show()
  bad:Show()
  pf.MemberFrame1, pf.MemberFrame2 = good, bad
  mocks.PartyFrame = pf
  local ok, lines = pcall(trace, function() for _ = 1, 10 do NS.Providers.Resolve() end end)
  mocks.PartyFrame = nil
  NS.Providers.Resolve()
  assertTrue(ok, tostring(lines))
  said(lines, "Provider 1 frame on screen without a readable unit", 1)
  said(lines, "Provider Blizzard (classic): party1", 1)
end)
