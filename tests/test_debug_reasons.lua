-- tests/test_debug_reasons.lua — the lines that say why (debug-logging-§8): the refusals, the dead
-- ends and the login facts of docs/debug-coverage/2026-12-30/ (DC-1 to DC-17) and 2026-12-31-2/, one case per row,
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

--- An error object that counts how often it is made into text.
local function countingError(text)
  local seen = { n = 0 }
  return setmetatable({}, { __tostring = function() seen.n = seen.n + 1; return text end }), seen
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

case("reasons: an empowered cast with no stage marks says that the client refused them or gave none", function()
  -- red under: the client's error dropped, and an unusable answer read as nothing at all, so the
  -- log said that the bar shows and never why it has no marks (debug-coverage/2026-12-31-2/, DC-1).
  local bar = NS.CastBars.__bars.party1
  local answer
  local function empower()
    mocks.__casts.party1 = { kind = "empower", name = "Fire Breath", remaining = 1, total = 2 }
    bar:__fire("OnEvent", "UNIT_SPELLCAST_EMPOWER_START", "party1")
    mocks.__casts.party1 = nil
    bar:__fire("OnEvent", "UNIT_SPELLCAST_EMPOWER_STOP", "party1")
  end
  local function hundred() for _ = 1, 100 do empower() end end
  local REFUSED = "Cast empower stages refused (party1): coverage: no stages"
  local NOT_GIVEN = "Cast empower stages not given (party1): no stage marks"
  mocks.UnitEmpoweredStagePercentages = function() return answer() end
  local ok, err = pcall(function()
    answer = function() error("coverage: no stages", 0) end
    local lines = trace(hundred)
    said(lines, REFUSED, 1, "one line for 100 casts")
    said(lines, NOT_GIVEN, 0)
    local given = { nil, {}, 0.5, { 0.5, "0.5" } }
    for i = 1, 4 do
      answer = function() return given[i] end
      lines = trace(hundred)
      said(lines, NOT_GIVEN, 1, "one line for 100 casts")
      said(lines, REFUSED, 0)
    end
    answer = function() return { 0.5, 0.5 } end
    said(trace(empower), "Cast empower stages", 0, "marks drawn, nothing to say")
    local refusal, seen = countingError("coverage: counted")
    answer = function() error(refusal, 0) end
    assertEqual(silent(hundred), 0)
    assertEqual(seen.n, 0, "nothing is made into text with logging off")
  end)
  mocks.UnitEmpoweredStagePercentages = nil
  if not ok then error(err, 0) end
end)

-- ── login, the party frames and refusals of the client (DC-2, DC-3, DC-4, DC-7, DC-11) ────────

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

case("reasons: a follow the client will not take off names the client, not another addon", function()
  -- red under: the unwrap's error dropped and the frame counted under "another wrap is outermost"
  -- (debug-coverage/2026-12-31-2/, DC-2).
  local header = mocks.CreateFrame("Frame", "ERFPartyHeader")
  header:Show()
  for i, unit in ipairs({ "party1", "party2" }) do
    local frame = mocks.CreateFrame("Button")
    rawset(frame, "unit", unit)
    rawset(frame, "IsProtected", function() return true end)
    frame:Show()
    header[i] = frame
  end
  local realUnwrap, savedAddOns = mocks.SecureHandlerUnwrapScript, mocks.C_AddOns
  local function power(on) NS.SetByPath("enabled", on); settle() end
  local function standDown() power(false) end
  local REFUSED, OUTER = "the client refused (coverage: unwrap)", "another wrap is outermost"
  local function kept(lines, why)
    for _, line in ipairs(lines) do
      local n = line:match("^Follow (%d+) wrap%(s%) left attached and gated off: ")
      if n and line:find(why, 1, true) then return tonumber(n) end
    end
    return 0
  end
  local ok, err = pcall(function()
    -- Frames an earlier suite left wrapped are let go first, so the counts are this case's own.
    standDown()
    local wrapped = NS.SecureFollow.__wrapped
    for frame in pairs(wrapped) do wrapped[frame] = nil end
    mocks.ERFPartyHeader = header
    mocks.C_AddOns = { IsAddOnLoaded = function(name) return name == "EllesmereUIRaidFrames" end }
    power(true)
    mocks.SecureHandlerUnwrapScript = function() error("coverage: unwrap", 0) end
    local lines = trace(standDown)
    assertEqual(kept(lines, REFUSED), 2, table.concat(lines, " | "))
    assertEqual(kept(lines, OUTER), 0, "no other addon is blamed")
    power(true)
    -- One of each cause: a line for each.
    local other = mocks.CreateFrame("Frame", nil, mocks.UIParent, "SecureHandlerBaseTemplate")
    mocks.SecureHandlerWrapScript(header[2], "OnAttributeChanged", other, "-- theirs")
    mocks.SecureHandlerUnwrapScript = function(frame, script)
      if frame == header[1] then error("coverage: unwrap", 0) end
      return realUnwrap(frame, script)
    end
    lines = trace(standDown)
    assertEqual(kept(lines, REFUSED), 1, table.concat(lines, " | "))
    assertEqual(kept(lines, OUTER), 1, table.concat(lines, " | "))
    power(true)
    local refusal, seen = countingError("coverage: counted")
    mocks.SecureHandlerUnwrapScript = function() error(refusal, 0) end
    assertEqual(silent(standDown), 0)
    assertEqual(seen.n, 0, "nothing is made into text with logging off")
    power(true)
    -- Only the other addon's wrap in the way: the line it always had, and no refusal.
    mocks.SecureHandlerUnwrapScript = realUnwrap
    lines = trace(standDown)
    assertEqual(kept(lines, OUTER), 1, table.concat(lines, " | "))
    assertEqual(kept(lines, "the client refused"), 0)
  end)
  mocks.SecureHandlerUnwrapScript, mocks.C_AddOns, mocks.ERFPartyHeader = realUnwrap, savedAddOns, nil
  power(true)
  NS.Providers.Resolve()
  settle()
  if not ok then error(err, 0) end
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

-- ── what a player did, and did not get (DC-8, DC-9, DC-10, DC-15) ─────────────────────────────

case("reasons: a page's Defaults says how many units lost a style of their own", function()
  -- red under: the units' styles dropped with no line, where Same as others writes one.
  local ctx = NS.Helpers.__panelFor("castbar")
  local function defaults() NS.ElementRows.RestoreDefaults("castbar", ctx); settle() end
  NS.SetByPath("castbar.barAlpha", 0.5, "party1")
  NS.SetByPath("castbar.fontSize", 14, "party2")
  local lines = trace(defaults)
  said(lines, "Set castbar: 2 units back to the shared style", 1)
  said(trace(defaults), "Set castbar: ", 0, "nothing was dropped")
  NS.SetByPath("castbar.barAlpha", 0.5, "party1")
  said(trace(defaults), "Set castbar: 1 unit back to the shared style", 1)
  NS.SetByPath("castbar.barAlpha", 0.5, "party1")
  assertEqual(silent(defaults), 0)
  world()   -- the page's rows are at their defaults now, the placement included
end)

case("reasons: a refused profile command names its guard on the console", function()
  -- red under: chat only, so a copied log shows a command that did nothing.
  local current = NS.db:GetCurrentProfile()
  local function slash(line) return function() NS.Slash:OnSlash(line) end end
  for _, row in ipairs({
    { "profile new", "new: usage" }, { "profile new " .. current, "new: already exists" },
    { "profile copy", "copy: usage" }, { "profile copy " .. current, "copy: current profile" },
    { "profile copy Nope", "copy: not found" }, { "profile delete", "delete: usage" },
    { "profile delete " .. current, "delete: current profile" }, { "profile delete Nope", "delete: not found" },
    { "profile use", "use: usage" },
  }) do
    said(trace(slash(row[1])), "Cmd refused profile " .. row[2], 1)
    assertEqual(silent(slash(row[1])), 0)
  end
end)

case("reasons: a drop whose position the client does not give says that it was not saved", function()
  -- red under: SavePosition returning without a word, and the stack jumping back at the next pass.
  local holder = NS.Anchor.__features.castbar.holder
  rawset(holder, "GetPoint", function() return nil end)
  local ok, lines = pcall(trace, function() NS.Anchor.SavePosition("castbar") end)
  local off = silent(function() NS.Anchor.SavePosition("castbar") end)
  rawset(holder, "GetPoint", nil)
  assertTrue(ok, tostring(lines))
  assertEqual(table.concat(lines, " | "), "Anchor castbar drop not saved: no position to read")
  assertEqual(off, 0)
end)

case("reasons: a skin picker or notice held for combat says so, once per hold", function()
  -- red under: the picker simply not there after a profile change in combat.
  local O, g = NS.Helpers, NS.db.global
  local seen, noticed = NS.GetSetting("skin.pickerSeen"), g.skinNotice
  local savedArm = O.SkinNotice
  NS.HideSkinPicker()
  NS.db.profile.skin.pickerSeen = false
  O.SkinNotice = function() return nil, "combat" end
  mocks.InCombatLockdown = function() return true end
  local ok, lines = pcall(trace, function()
    for _ = 1, 3 do NS.MaybeShowSkinPicker() end
  end)
  local off = silent(function() NS.HideSkinPicker(); NS.MaybeShowSkinPicker() end)
  NS.HideSkinPicker()
  O.SkinNotice = savedArm
  mocks.InCombatLockdown = function() return false end
  NS.db.profile.skin.pickerSeen, g.skinNotice = seen, noticed
  assertTrue(ok, tostring(lines))
  assertEqual(table.concat(lines, " | "), "Skin notice held: in combat | Skin picker held: in combat")
  assertEqual(off, 0)
end)

-- ── the range fade and the units' own styles (DC-12, DC-13, DC-14) ────────────────────────────

--- Runs `fn` as a player of `class` who knows the spells in `known`, on Own range check.
local function asClass(class, known, fn)
  local savedClass, savedBook, savedSpell = mocks.__context.classToken, mocks.C_SpellBook, mocks.C_Spell
  mocks.__context.classToken = class
  mocks.C_SpellBook = { IsSpellKnown = function(id) return known[id] == true end }
  mocks.C_Spell = {
    GetSpellInfo = function(id) return { name = "spell" .. id, spellID = tonumber(id) } end,
    IsSpellInRange = function(_, unit) return unit ~= "party1" end,
  }
  NS.RangeFade.ResolveSpells()
  local ok, err = pcall(fn, known)
  mocks.__context.classToken, mocks.C_SpellBook, mocks.C_Spell = savedClass, savedBook, savedSpell
  NS.SetByPath("general.rangeFadeMode", "copy")
  NS.RangeFade.ResolveSpells()
  if not ok then error(err, 0) end
end

local function ownMode() NS.SetByPath("general.rangeFadeMode", "own") end

case("reasons: Own range check names the spells it uses, or that it has none", function()
  -- red under: `own, listening yes`, the same line whether it measures with a spell or with none.
  asClass("PRIEST", { [2061] = true, [2006] = true }, function(known)
    local lines = trace(ownMode)
    said(lines, "Fade own, listening yes, 0 frame(s) hooked", 0)
    assertTrue(table.concat(lines, "\n"):find("spells: heal 2061, resurrect 2006", 1, true) ~= nil,
      table.concat(lines, " | "))
    lines = trace(function()
      for _ = 1, 20 do mocks.__fireEvent("SPELLS_CHANGED") end
      known[2006] = nil
      for _ = 1, 20 do mocks.__fireEvent("SPELLS_CHANGED") end
    end)
    said(lines, "Fade own", 2, "one line, and one more when a spell went")
    known[2061] = nil
    assertTrue(table.concat(trace(function() mocks.__fireEvent("SPELLS_CHANGED") end), "\n")
      :find("spells: none known", 1, true) ~= nil)
  end)
  asClass("WARRIOR", {}, function()
    assertTrue(table.concat(trace(ownMode), "\n"):find("spells: none for this class", 1, true) ~= nil)
  end)
end)

case("reasons: a copied opacity the client refuses is said once", function()
  -- red under: the flag, or full opacity, taking over with nothing to say that it did.
  local SECRET = T.secret(0.4)
  local restore = T.installSecretValue(mocks)
  local frame = mocks.CreateFrame("Button")
  rawset(frame, "unit", "party1")
  rawset(frame, "GetAlpha", function() return SECRET end)
  rawset(frame, "outOfRange", true)
  frame:Show()
  local cpf = mocks.CreateFrame("Frame", "CompactPartyFrame")
  cpf:Show()
  cpf.memberUnitFrames = { frame }
  mocks.CompactPartyFrame = cpf
  mocks.EditModeManagerFrame = { UseRaidStylePartyFrames = function() return true end }
  local fade = NS.RangeFade.Parent("party1")
  local savedSet = rawget(fade, "SetAlpha")
  local plainSet = fade.SetAlpha
  rawset(fade, "SetAlpha", function(self, a)
    if rawequal(a, SECRET) then error("secret refused", 0) end
    return plainSet(self, a)
  end)
  local ok, lines = pcall(trace, function()
    NS.Providers.Resolve()
    for _ = 1, 10 do NS.PublishVisibility() end
  end)
  local waits
  if ok then
    rawset(frame, "outOfRange", nil)
    ok, waits = pcall(trace, NS.PublishVisibility)
  end
  rawset(fade, "SetAlpha", savedSet)
  mocks.CompactPartyFrame, mocks.EditModeManagerFrame = nil, nil
  restore()
  NS.Providers.Resolve()
  assertTrue(ok, tostring(waits or lines))
  said(lines, "Fade copied opacity refused: using the frame's own flag", 1)
  said(waits, "Fade copied opacity refused: full opacity until the frame's next change", 1)
end)

case("reasons: the report lists the styles a unit has of its own", function()
  -- red under: only the settings off their defaults, so one bar that looks different has no cause.
  assertTrue(table.concat(report(), "\n"):find("Set units: none", 1, true) ~= nil)
  NS.SetByPath("castbar.barAlpha", 0.5, "party2")
  NS.SetByPath("castbar.fontSize", 14, "party2")
  NS.SetByPath("pet.fontSize", 9, "party1")
  local text = table.concat(report(), "\n")
  assertTrue(text:find("Set units: castbar party2 barAlpha=0.5, fontSize=14", 1, true) ~= nil, text)
  assertTrue(text:find("Set units: pet party1 fontSize=9", 1, true) ~= nil, text)
  assertTrue(not text:find("units: none", 1, true))
end)

case("reasons: the report gives each unit's fade now, a secret one as the sentinel", function()
  -- red under: how the fade works and nothing of who is faded.
  local text = table.concat(report(), "\n")
  assertTrue(text:find("Fade fade now: player=1, party1=1, party2=1, party3=1, party4=1", 1, true) ~= nil, text)
  local SECRET = T.secret(0.4)
  local restore = T.installSecretValue(mocks)
  local fades = { NS.RangeFade.Parent("party1"), NS.RangeFade.Parent("party2"), NS.RangeFade.Parent("party3") }
  rawset(fades[1], "GetAlpha", function() return 0.40000000596 end)
  rawset(fades[2], "GetAlpha", function() return SECRET end)
  rawset(fades[3], "GetAlpha", function() error("refused") end)
  local ok, lines = pcall(report)
  for _, f in ipairs(fades) do rawset(f, "GetAlpha", nil) end
  restore()
  assertTrue(ok, tostring(lines))
  text = table.concat(lines, "\n")
  assertTrue(text:find("party1=0.4, party2=<secret>, party3=unreadable", 1, true) ~= nil, text)
  asClass("PRIEST", { [2061] = true }, function()
    mocks.__units.party1 = {}
    NS.SetByPath("general.rangeAlphaPet", 0.2)
    ownMode()
    local own = table.concat(report(), "\n")
    NS.SetByPath("general.rangeAlphaPet", NS.defaults.profile.general.rangeAlphaPet)
    mocks.__units.party1 = nil
    assertTrue(own:find("Fade fade now, castbar/target/pet: player=1/1/1, party1=0.5/0.5/0.2", 1, true) ~= nil, own)
  end)
end)
