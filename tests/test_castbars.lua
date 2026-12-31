-- tests/test_castbars.lua — modules/CastBars.lua: per-unit event registration, the cast lifecycle
-- (start, channel, stop, interrupt, stale), the secret-safe fill, the show decision, and suspend.

local T = _G.PFE_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse
local NS, mocks = T.NS, T.mocks
local CastBars = NS.CastBars
local bars = CastBars.__bars

-- Free placement and no fade, set per case: the show decision then does not depend on party frames
-- (tests/test_anchor.lua and tests/test_providers.lua cover those), and a stop lands on idle at once.
-- Per case rather than at file load, because every suite file loads before any case runs and an
-- earlier suite's profile reset would undo a file-level write. One case below switches back.
local function prep()
  local cfg = NS.db.profile.castbar
  cfg.anchorMode, cfg.fadeOut = "free", false
end

local function fire(unit, event)
  prep()
  bars[unit]:__fire("OnEvent", event, unit)
end

local function tick(unit, seconds)
  local fn = bars[unit]:GetScript("OnUpdate")
  if fn then fn(bars[unit], seconds) end
end

local function cast(unit, c)
  mocks.__casts[unit] = c
end

local function clear(unit)
  mocks.__casts[unit] = nil
  fire(unit, "UNIT_SPELLCAST_STOP")
end

test("castbars: each included unit's bar registers exactly the cast events, for its own unit", function()
  -- red under: a missing event (a stuck bar) or a global registration (every unit's casts in Lua).
  for _, unit in ipairs(NS.Units.LIST) do
    local registered = bars[unit].__unitEvents
    for _, event in ipairs(CastBars.EVENTS) do
      assertTrue(registered[event] ~= nil and registered[event][1] == unit, unit .. " " .. event)
    end
  end
end)

test("castbars: nothing in the addon registers a UNIT_SPELLCAST event globally", function()
  local f = io.open("modules/CastBars.lua", "r")
  local src = f:read("*a")
  f:close()
  assertFalse(src:find(':RegisterEvent%("UNIT_SPELLCAST') ~= nil)
end)

test("castbars: turning the feature off unregisters every unit; on registers them again", function()
  NS.SetByPath("castbar.enabled", false)
  assertTrue(next(bars.party1.__unitEvents) == nil)
  NS.SetByPath("castbar.enabled", true)
  assertTrue(bars.party1.__unitEvents.UNIT_SPELLCAST_START ~= nil)
end)

test("castbars: a refused UNIT_SPELLCAST name leaves the bar's other cast events registered", function()
  -- red under: a bare RegisterUnitEvent loop (the raise drops every event after the refused one)
  mocks.__badEvents = { UNIT_SPELLCAST_DELAYED = true }
  local ok, err = pcall(function()
    NS.SetByPath("castbar.enabled", false)
    NS.SetByPath("castbar.enabled", true)
  end)
  mocks.__badEvents = {}
  local registered = bars.party1.__unitEvents
  local missing = {}
  for _, event in ipairs(CastBars.EVENTS) do
    if event ~= "UNIT_SPELLCAST_DELAYED" and registered[event] == nil then missing[#missing + 1] = event end
  end
  local refused = false
  for _, v in ipairs(NS.RejectedEvents or {}) do refused = refused or v == "UNIT_SPELLCAST_DELAYED" end
  local rejected = NS.RejectedEvents
  if type(rejected) == "table" then for i = #rejected, 1, -1 do rejected[i] = nil end end
  -- Put the bars back as every other case expects them: all thirteen events.
  NS.SetByPath("castbar.enabled", false)
  NS.SetByPath("castbar.enabled", true)
  assertTrue(ok, "the sync survived the refused name: " .. tostring(err))
  assertEqual(#missing, 0, "still registered: " .. table.concat(missing, ", "))
  assertTrue(refused, "the refused name is in NS.RejectedEvents")
end)

test("castbars: a cast start shows the bar with the name, icon and an engine-driven fill timer", function()
  mocks.Enum = { StatusBarTimerDirection = { ElapsedTime = 0, RemainingTime = 1 },
                 StatusBarInterpolation = { Immediate = 0 } }
  cast("party1", { kind = "cast", name = "Flash Heal", texture = 135907, notInterruptible = false })
  fire("party1", "UNIT_SPELLCAST_START")
  local el = bars.party1
  assertTrue(el:IsShown())
  assertEqual(el.state, "casting")
  assertEqual(el.text.__text, "Flash Heal")
  assertEqual(el.icon.__texture, 135907)
  assertEqual(el.bar.__timer.direction, 0, "a cast fills (ElapsedTime)")
  clear("party1")
  assertFalse(el:IsShown())
  mocks.Enum = nil
end)

test("castbars: a channel drains, and without the engine timer the bar is driven from the same object", function()
  mocks.Enum = { StatusBarTimerDirection = { ElapsedTime = 0, RemainingTime = 1 } }
  cast("party2", { kind = "channel", name = "Penance", remaining = 1.25, total = 2 })
  fire("party2", "UNIT_SPELLCAST_CHANNEL_START")
  assertEqual(bars.party2.bar.__timer.direction, 1, "a channel drains (RemainingTime)")
  clear("party2")
  mocks.Enum = nil
  -- No Enum: the manual path sets the range from the object and the value on every frame.
  cast("party2", { kind = "channel", name = "Penance", remaining = 1.25, total = 2 })
  fire("party2", "UNIT_SPELLCAST_CHANNEL_START")
  assertEqual(bars.party2.bar.__max, 2)
  tick("party2", 0.01)
  assertEqual(bars.party2.bar.__value, 1.25, "a channel's manual fill is the time remaining")
  clear("party2")
end)

test("castbars: the time text shows seconds left, refreshed at most ten times a second", function()
  cast("party3", { kind = "cast", name = "Smite", remaining = 1.5, total = 2 })
  fire("party3", "UNIT_SPELLCAST_START")
  tick("party3", 0.05)
  assertEqual(bars.party3.text2.__text, "", "not before the first tick")
  tick("party3", 0.06)
  assertEqual(bars.party3.text2.__text, "1.5")
  clear("party3")
end)

test("castbars: an interrupt holds the bar in the failed color with the client's word, then hides", function()
  cast("party1", { kind = "cast", name = "Greater Heal" })
  fire("party1", "UNIT_SPELLCAST_START")
  mocks.__casts.party1 = nil
  fire("party1", "UNIT_SPELLCAST_INTERRUPTED")
  local el = bars.party1
  assertEqual(el.state, "holding")
  assertEqual(el.text.__text, "Interrupted")
  assertEqual(el.bar.__value, 1, "the fill is frozen full")
  local c = NS.db.profile.castbar.failedColor
  assertEqual(el.bar.__color[1], c.r)
  tick("party1", 0.6)
  assertEqual(el.state, "idle")
  assertFalse(el:IsShown())
end)

-- Settings review 2026-12-30, D-2: the two times were literals in modules/CastBars.lua.
local function interrupted(unit)
  cast(unit, { kind = "cast", name = "Greater Heal" })
  bars[unit]:__fire("OnEvent", "UNIT_SPELLCAST_START", unit)
  mocks.__casts[unit] = nil
  bars[unit]:__fire("OnEvent", "UNIT_SPELLCAST_INTERRUPTED", unit)
  return bars[unit]
end

local function timings(hold, fade, body)
  local cfg = NS.db.profile.castbar
  local mode, fadeOut = cfg.anchorMode, cfg.fadeOut
  cfg.anchorMode = "free"
  NS.SetByPath("castbar.fadeOut", true)
  if hold then NS.SetByPath("castbar.holdDuration", hold) end
  if fade then NS.SetByPath("castbar.fadeDuration", fade) end
  local ok, err = pcall(body)
  for _, key in ipairs({ "holdDuration", "fadeDuration" }) do
    NS.SetByPath("castbar." .. key, NS.defaults.profile.castbar[key])
  end
  NS.SetByPath("castbar.fadeOut", fadeOut)
  cfg.anchorMode = mode
  if not ok then error(err, 0) end
end

test("castbars: an untouched profile holds an interrupt 0.5 seconds and fades over 0.3", function()
  -- red under: a default other than the literal each setting replaced (options-ui-§26).
  timings(nil, nil, function()
    local el = interrupted("party1")
    tick("party1", 0.49)
    assertEqual(el.state, "holding", "still held at 0.49")
    tick("party1", 0.02)
    assertEqual(el.state, "fading", "the hold ends at 0.5")
    tick("party1", 0.15)
    assertTrue(math.abs(el:GetAlpha() - 0.5) < 0.001, "half faded at 0.15: " .. tostring(el:GetAlpha()))
    tick("party1", 0.16)
    assertEqual(el.state, "idle", "gone at 0.3")
  end)
end)

test("castbars: Interrupt hold duration and Cast fade duration reach the next cast that ends", function()
  -- red under: either time read from a literal, or cached where a write does not refresh it.
  timings(2, 1, function()
    local el = interrupted("party1")
    tick("party1", 1.9)
    assertEqual(el.state, "holding", "held for the picked 2 seconds")
    tick("party1", 0.2)
    assertEqual(el.state, "fading")
    tick("party1", 0.5)
    assertTrue(math.abs(el:GetAlpha() - 0.5) < 0.001, "half faded at half of 1 second")
    NS.SetByPath("castbar.fadeDuration", 0.1)
    tick("party1", 0.1)
    assertTrue(el:GetAlpha() < 0.5, "a length moved mid-fade never brightens the bar")
    tick("party1", 5)
    assertEqual(el.state, "idle")
  end)
  timings(0, nil, function()
    local el = interrupted("party1")
    tick("party1", 0.01)
    assertEqual(el.state, "fading", "0 holds nothing")
    tick("party1", 5)
  end)
end)

test("castbars: the two times keep their bounds on /pfe set", function()
  timings(nil, nil, function()
    for _, c in ipairs({ { "holdDuration", "9" }, { "holdDuration", "-1" }, { "fadeDuration", "0" },
                         { "fadeDuration", "5" } }) do
      NS.Slash:OnSlash("set castbar." .. c[1] .. " " .. c[2])
      local row, v = NS.FindSchemaRow("castbar." .. c[1]), NS.GetSetting("castbar." .. c[1])
      assertTrue(v >= row.min and v <= row.max, c[1] .. " set to " .. c[2] .. " stored " .. tostring(v))
    end
    NS.Slash:OnSlash("set castbar.holdDuration 1.5")
    assertEqual(NS.GetSetting("castbar.holdDuration"), 1.5)
  end)
end)

test("castbars: a stop that arrives after the next cast began keeps the bar on the new cast", function()
  -- Re-derive on stop instead of matching cast ids, which can be secret.
  cast("party4", { kind = "cast", name = "First" })
  fire("party4", "UNIT_SPELLCAST_START")
  cast("party4", { kind = "cast", name = "Second" })
  fire("party4", "UNIT_SPELLCAST_STOP")
  assertEqual(bars.party4.state, "casting")
  assertEqual(bars.party4.text.__text, "Second")
  clear("party4")
end)

test("castbars: a stop the client never sent is caught by the tick", function()
  cast("party1", { kind = "cast", name = "Mind Blast" })
  fire("party1", "UNIT_SPELLCAST_START")
  mocks.__casts.party1 = nil
  tick("party1", 0.2)
  assertEqual(bars.party1.state, "idle")
end)

test("castbars: a secret notInterruptible picks the fill and the shield on the C side", function()
  -- red under: an `if notInterruptible` anywhere on the paint path, which raises in the client.
  -- On the kit's simulator (TS-7): indexing, calling, arithmetic, concatenation and a comparison
  -- with another secret all raise. A truth test cannot be trapped in Lua 5.1, so the curve and
  -- alpha counts below are what prove the flag never met an `if`.
  local SECRET = T.secret(true)
  local restore = T.installSecretValue(mocks)   -- kit 73: on the mock env too; restores both
  local evaluated, alphaFromBool = 0, 0
  mocks.C_CurveUtil = { EvaluateColorValueFromBoolean = function(flag, _, b)
    assertTrue(rawequal(flag, SECRET), "the secret flag reaches the curve evaluator untouched")
    evaluated = evaluated + 1
    return b
  end }
  local el = bars.party2
  rawset(el.shield, "SetAlphaFromBoolean", function() alphaFromBool = alphaFromBool + 1 end)
  cast("party2", { kind = "cast", name = "Holy Fire", notInterruptible = SECRET })
  fire("party2", "UNIT_SPELLCAST_START")
  assertEqual(evaluated, 4, "all four fill channels chosen by the curve")
  assertEqual(alphaFromBool, 1, "the shield's alpha set from the secret flag")
  -- The interruptibility events replace it with a plain flag derived from the event's name.
  fire("party2", "UNIT_SPELLCAST_NOT_INTERRUPTIBLE")
  assertEqual(el.notInterruptible, true)
  assertEqual(el.shield.__alpha, 1)
  fire("party2", "UNIT_SPELLCAST_INTERRUPTIBLE")
  assertEqual(el.shield.__alpha, 0)
  restore()
  mocks.C_CurveUtil = nil
  rawset(el.shield, "SetAlphaFromBoolean", nil)
  clear("party2")
end)

test("castbars: the show decision hides a casting bar for master off, Never, and a missing frame", function()
  cast("party1", { kind = "cast", name = "Heal" })
  fire("party1", "UNIT_SPELLCAST_START")
  local el = bars.party1
  assertTrue(el:IsShown())
  NS.SetByPath("enabled", false)
  assertFalse(el:IsShown(), "master switch")
  NS.SetByPath("enabled", true)
  NS.SetByPath("visibility", "never")
  assertFalse(el:IsShown(), "General visibility: Never")
  NS.SetByPath("visibility", "always")
  assertTrue(el:IsShown())
  NS.SetByPath("castbar.anchorMode", "attached")
  assertFalse(el:IsShown(), "attached with no party frame on screen")
  NS.SetByPath("castbar.anchorMode", "free")
  clear("party1")
end)

test("castbars: preview shows every included bar with placeholder content, and clears on exit", function()
  prep()
  NS.State.preview = true
  NS.PublishVisibility()
  for _, unit in ipairs(NS.Units.LIST) do
    assertTrue(bars[unit]:IsShown(), unit .. " previews")
  end
  assertEqual(bars.party1.text.__text, "Preview cast")
  NS.State.preview = false
  NS.PublishVisibility()
  assertFalse(bars.party3:IsShown(), "back to live data: nothing is casting")
end)

-- The unlock preview draws one cast state per unit (TS-1 of docs/test-sim/2026-12-09/), so every state
-- color on the Cast Bars page shows while unlocked. party1 keeps the plain cast the stand-in shows solo
-- (tests/test_preview_standin.lua). The player's empowered cast is Retail's alone: the Forever profile
-- draws a plain cast there.
local CLIENT = dofile("tests/_kit/mock_client.lua").current()

local function fillIs(unit, c, label)
  local got = bars[unit].bar.__color
  assertEqual(("%s,%s,%s"):format(got[1], got[2], got[3]), ("%s,%s,%s"):format(c.r, c.g, c.b), label)
end

test("castbars: preview draws each cast state on its own unit", function()
  -- red under: renderPreview painting the plain cast on every unit.
  prep()
  local cfg = NS.db.profile.castbar
  NS.State.preview = true
  NS.PublishVisibility()
  local ok, err = pcall(function()
    assertEqual(bars.party1.kind, "cast", "party1: the plain cast")
    assertEqual(bars.party1.text.__text, "Preview cast")
    assertEqual(bars.party1.text2.__text, "1.2")
    assertEqual(bars.party1.shield.__alpha, 0, "party1 can be interrupted")
    fillIs("party2", cfg.channelColor, "party2: the channel color")
    assertEqual(bars.party2.text.__text, "Preview channel")
    fillIs("party3", cfg.uninterruptibleColor, "party3: the can't-be-interrupted color")
    assertEqual(bars.party3.shield.__alpha, 1, "party3: the shield, with Show shield on")
    fillIs("party4", cfg.failedColor, "party4: the interrupted color")
    assertEqual(bars.party4.text.__text, "Interrupted", "party4: the client's interrupted word")
    assertEqual(bars.party4.text2.__text, "", "a held bar shows no time")
    assertEqual(bars.party4.state, "holding")
    assertTrue(bars.party4:GetScript("OnUpdate") == nil, "held: no countdown, no fade")
    if CLIENT == "forever" then
      assertEqual(bars.player.kind, "cast", "player on Forever: a plain cast, no empower")
      assertEqual(bars.player.text.__text, "Preview cast")
    else
      fillIs("player", cfg.empowerColor, "player on Retail: the empowered color")
      assertEqual(bars.player.text.__text, "Preview empower")
    end
    NS.SetByPath("castbar.showShield", false)
    assertEqual(bars.party3.shield.__alpha, 0, "Show shield off hides party3's shield")
    NS.SetByPath("castbar.showShield", true)
    -- A changed swatch repaints its bar live.
    NS.SetByPath("castbar.channelColor", { r = 0.1, g = 0.2, b = 0.3, a = 1 })
    fillIs("party2", { r = 0.1, g = 0.2, b = 0.3 }, "the new channel color, live")
    NS.SetByPath("castbar.failedColor", { r = 0.4, g = 0.5, b = 0.6, a = 1 })
    fillIs("party4", { r = 0.4, g = 0.5, b = 0.6 }, "the new interrupted color, live")
  end)
  for _, key in ipairs({ "showShield", "channelColor", "failedColor" }) do
    NS.SetByPath("castbar." .. key, NS.defaults.profile.castbar[key])
  end
  NS.State.preview = false
  NS.PublishVisibility()
  if not ok then error(err, 0) end
  for _, unit in ipairs(NS.Units.LIST) do
    assertFalse(bars[unit]:IsShown(), unit .. ": back to live data, nothing is casting")
  end
end)

-- ── empowered stage marks (PFE#4) ──────────────────────────────────────────────────────────

-- Each mark's x offset from the bar's left edge, recorded by a spy on its SetPoint (the mock's
-- region keeps the point name only). Shown marks only, in order.
local function spyPips(el)
  for _, pip in ipairs(el.pips) do
    rawset(pip, "SetPoint", function(self, point, rel, relPoint, x)
      self.__lastPoint, self.__lastRel, self.__relPoint, self.__x = point, rel, relPoint, x
    end)
  end
end
local function unspyPips(el)
  for _, pip in ipairs(el.pips) do rawset(pip, "SetPoint", nil) end
end
local function shownMarks(el)
  local xs = {}
  for _, pip in ipairs(el.pips) do
    if pip:IsShown() then xs[#xs + 1] = ("%.1f"):format(pip.__x or -1) end
  end
  return table.concat(xs, ",")
end

-- One empowered cast on `unit` with the client answering `shares`, through `body(el)`; cleaned up
-- whatever `body` raised.
local function withEmpower(unit, shares, body)
  local el = bars[unit]
  el.bar:__setGeom(200, 16)
  spyPips(el)
  mocks.UnitEmpoweredStagePercentages = function(u)
    assertEqual(u, unit, "the stages are read for the casting unit")
    return shares
  end
  local ok, err = pcall(function()
    cast(unit, { kind = "empower", name = "Fire Breath" })
    fire(unit, "UNIT_SPELLCAST_EMPOWER_START")
    body(el)
  end)
  mocks.UnitEmpoweredStagePercentages = nil
  clear(unit)
  unspyPips(el)
  el.bar.__geomLive = nil
  if not ok then error(err, 0) end
end

test("castbars: an empowered cast draws a mark at the end of each stage, the hold's end excluded", function()
  -- red under: no marks, or marks at the raw shares instead of their running sum.
  withEmpower("party1", { 0.25, 0.25, 0.25, 0.25 }, function(el)
    assertEqual(el.state, "casting")
    assertEqual(el.kind, "empower")
    assertEqual(shownMarks(el), "50.0,100.0,150.0", "three marks at 25, 50 and 75 percent of 200 px")
    assertEqual(el.pips[1].__lastPoint, "CENTER")
    assertTrue(el.pips[1].__lastRel == el.bar, "placed on the bar, not the fill texture")
    assertEqual(el.pips[1].__relPoint, "LEFT")
  end)
  for _, pip in ipairs(bars.party1.pips) do assertFalse(pip:IsShown(), "the cast's end clears the marks") end
end)

test("castbars: the marks follow the bar's width when it changes", function()
  withEmpower("party2", { 0.4, 0.3, 0.3 }, function(el)
    assertEqual(shownMarks(el), "80.0,140.0")
    el.bar:__setGeom(100, 16)
    el.bar:__fire("OnSizeChanged", 100, 16)
    assertEqual(shownMarks(el), "40.0,70.0", "re-placed on OnSizeChanged")
  end)
end)

test("castbars: a five-share empower draws four marks, and shares past MAX_PIPS draw none", function()
  -- red under: MAX_PIPS lowered to 3, or the setStages loop unbounded (TS-3, 2026-12-14). Font of
  -- Magic's four stages and its hold are five shares: four marks, the hold's end excluded. A longer
  -- table still stops at MAX_PIPS (four), in the drawn marks and in the count setStages keeps.
  withEmpower("party1", { 0.2, 0.2, 0.2, 0.2, 0.2 }, function(el)
    assertEqual(shownMarks(el), "40.0,80.0,120.0,160.0", "four marks at 20, 40, 60 and 80 percent of 200 px")
    assertEqual(el.__stageCount, 4)
  end)
  withEmpower("party1", { 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.4 }, function(el)
    assertEqual(shownMarks(el), "20.0,40.0,60.0,80.0", "seven shares: still four marks")
    assertEqual(el.__stageCount, 4, "the marks past MAX_PIPS are never counted")
  end)
end)

test("castbars: a plain cast or channel draws no stage marks", function()
  mocks.UnitEmpoweredStagePercentages = function() return { 0.5, 0.5 } end
  cast("party3", { kind = "channel", name = "Penance" })
  fire("party3", "UNIT_SPELLCAST_CHANNEL_START")
  for _, pip in ipairs(bars.party3.pips) do assertFalse(pip:IsShown(), "a channel has no stages") end
  clear("party3")
  mocks.UnitEmpoweredStagePercentages = nil
end)

test("castbars: a secret stage share draws no marks and does no arithmetic on it (fail closed)", function()
  -- red under: summing or comparing the shares before checking them: the kit's secret raises on
  -- arithmetic and comparison, which fails the cast start itself.
  local restore = T.installSecretValue(mocks)
  local ok, err = pcall(function()
    withEmpower("party4", { 0.3, T.secret(0.3), 0.4 }, function(el)
      assertEqual(el.state, "casting", "the cast still shows")
      assertEqual(shownMarks(el), "", "no marks at all, not the plain ones before the secret")
    end)
    withEmpower("party4", T.secret({ 0.5, 0.5 }), function(el)
      assertEqual(shownMarks(el), "", "a secret table: no marks")
    end)
  end)
  restore()
  if not ok then error(err, 0) end
end)

test("castbars: a bar whose width reads secret draws no marks and does no arithmetic on it", function()
  -- red under: placing the marks at share * GetWidth(). A bar handed a secret (the cast colors and
  -- the shield take one in combat) has secret geometry (docs/midnight-quirks.md), and the kit's
  -- secret raises on the multiplication, which fails the cast start itself.
  local restore = T.installSecretValue(mocks)
  local bar = bars.party2.bar
  local realWidth = rawget(bar, "GetWidth")
  local ok, err = pcall(function()
    withEmpower("party2", { 0.5, 0.5 }, function(el)
      assertEqual(shownMarks(el), "100.0", "plain geometry: the mark")
      rawset(bar, "GetWidth", function() return T.secret(200) end)
      bar:__fire("OnSizeChanged", 200, 16)
      assertEqual(el.state, "casting", "the cast still shows")
      assertEqual(shownMarks(el), "", "secret width: no marks")
      rawset(bar, "GetWidth", realWidth)
      bar:__fire("OnSizeChanged", 200, 16)
      assertEqual(shownMarks(el), "100.0", "plain again: the mark is back")
    end)
  end)
  rawset(bar, "GetWidth", realWidth)
  restore()
  if not ok then error(err, 0) end
end)

test("castbars: no stage API (WoW Forever) or no answer draws no marks", function()
  withEmpower("party1", nil, function(el)
    assertEqual(shownMarks(el), "")
  end)
end)

test("castbars: Show empower stages off hides the marks, live, and on draws them again", function()
  local ok, err = pcall(function()
    withEmpower("party1", { 0.5, 0.5 }, function(el)
      assertEqual(shownMarks(el), "100.0")
      NS.SetByPath("castbar.showEmpowerStages", false)
      assertEqual(shownMarks(el), "", "off: hidden mid-cast")
      NS.SetByPath("castbar.showEmpowerStages", true)
      assertEqual(shownMarks(el), "100.0", "on: back mid-cast")
    end)
  end)
  NS.SetByPath("castbar.showEmpowerStages", true)
  if not ok then error(err, 0) end
end)

test("castbars: the marks paint from the owner token pf.stagePip on every restyle", function()
  -- red under: a literal color, which a skin switch could never move.
  local pip = bars.party1.pips[1]
  local got
  rawset(pip, "SetColorTexture", function(_, r, g, b, a) got = { r, g, b, a } end)
  NS.SetByPath("castbar.showSpark", false)
  NS.SetByPath("castbar.showSpark", true)
  rawset(pip, "SetColorTexture", nil)
  local r, g, b, a = NS.Skin.Color("pf.stagePip")
  assertTrue(got ~= nil, "the restyle painted the mark")
  assertEqual(("%s,%s,%s,%s"):format(got[1], got[2], got[3], got[4]), ("%s,%s,%s,%s"):format(r, g, b, a))
end)

test("castbars: the preview's Retail player row draws sample stage marks; Forever draws none", function()
  prep()
  local el = bars.player
  el.bar:__setGeom(200, 16)
  spyPips(el)
  NS.State.preview = true
  NS.PublishVisibility()
  local ok, err = pcall(function()
    if CLIENT == "forever" then
      assertEqual(shownMarks(el), "", "Forever: a plain cast, no marks")
    else
      assertEqual(shownMarks(el), "60.0,110.0,160.0", "Retail: the three-stage sample")
      NS.SetByPath("castbar.showEmpowerStages", false)
      assertEqual(shownMarks(el), "", "the preview follows Show empower stages")
      NS.SetByPath("castbar.showEmpowerStages", true)
    end
    for _, unit in ipairs({ "party1", "party2", "party3", "party4" }) do
      for _, pip in ipairs(bars[unit].pips) do assertFalse(pip:IsShown(), unit .. ": not an empower") end
    end
  end)
  NS.SetByPath("castbar.showEmpowerStages", true)
  NS.State.preview = false
  NS.PublishVisibility()
  unspyPips(el)
  el.bar.__geomLive = nil
  if not ok then error(err, 0) end
  for _, pip in ipairs(el.pips) do assertFalse(pip:IsShown(), "preview off: the marks go") end
end)

-- ── the cast's target (PFE#6) ─────────────────────────────────────────────────────────────────

local SEP = " \194\187 "       -- " » " between the spell and its target
local HUNTER_HEX = "ffabd473"  -- the mock's HUNTER color through classHex's r/g/b fallback

-- One cast on `unit` with the client answering `target` / `class` for UnitSpellTargetName /
-- UnitSpellTargetClass, Show cast target set to `on`, through `body(el, calls)`; `calls` counts the
-- name reads. Cleaned up whatever `body` raised.
local function withTarget(unit, on, target, class, body)
  local calls = { n = 0 }
  mocks.UnitSpellTargetName = function(u)
    assertEqual(u, unit, "the target is read for the casting unit")
    calls.n = calls.n + 1
    return target
  end
  mocks.UnitSpellTargetClass = function() return class end
  NS.SetByPath("castbar.showTarget", on)
  local ok, err = pcall(function()
    cast(unit, { kind = "cast", name = "Flash Heal" })
    fire(unit, "UNIT_SPELLCAST_START")
    body(bars[unit], calls)
  end)
  mocks.UnitSpellTargetName, mocks.UnitSpellTargetClass = nil, nil
  NS.SetByPath("castbar.showTarget", false)
  NS.SetByPath("castbar.showName", true)
  clear(unit)
  if not ok then error(err, 0) end
end

test("castbars: Show cast target is off by default, and off the target is never read", function()
  assertEqual(NS.db.profile.castbar.showTarget, false)
  withTarget("party1", false, "Tank", "WARRIOR", function(el, calls)
    assertEqual(el.text.__text, "Flash Heal")
    assertEqual(calls.n, 0, "no target read while the row is off")
  end)
end)

test("castbars: on, the bar reads 'Spell » Target', the target in its class color", function()
  -- red under: no target drawn, or the class color dropped when the class is plain.
  withTarget("party1", true, "Tank", "HUNTER", function(el, calls)
    assertEqual(el.text.__text, "Flash Heal" .. SEP .. "|c" .. HUNTER_HEX .. "Tank|r")
    assertEqual(calls.n, 1, "read once, at the cast's start")
    -- A new start (a cast pushed back, or the next cast) reads the target again.
    fire("party1", "UNIT_SPELLCAST_DELAYED")
    assertEqual(calls.n, 2, "re-read on the next start")
  end)
  withTarget("party2", true, "Tank", "NOT_A_CLASS", function(el)
    assertEqual(el.text.__text, "Flash Heal" .. SEP .. "Tank", "an unknown class: uncolored")
  end)
  withTarget("party2", true, "Tank", nil, function(el)
    assertEqual(el.text.__text, "Flash Heal" .. SEP .. "Tank", "no class answer: uncolored")
  end)
end)

test("castbars: a cast with no target, or no API, draws the spell's name alone", function()
  withTarget("party3", true, nil, nil, function(el)
    assertEqual(el.text.__text, "Flash Heal", "nil: no separator, no target")
  end)
  withTarget("party3", true, "", "PRIEST", function(el)
    assertEqual(el.text.__text, "Flash Heal", "a plain empty name is no target")
  end)
  -- No UnitSpellTargetName at all (a client without it): the shim answers nil.
  NS.SetByPath("castbar.showTarget", true)
  cast("party3", { kind = "cast", name = "Smite" })
  fire("party3", "UNIT_SPELLCAST_START")
  assertEqual(bars.party3.text.__text, "Smite")
  NS.SetByPath("castbar.showTarget", false)
  clear("party3")
  -- A raising API is caught.
  mocks.UnitSpellTargetName = function() error("not for this unit") end
  NS.SetByPath("castbar.showTarget", true)
  cast("party3", { kind = "cast", name = "Smite" })
  fire("party3", "UNIT_SPELLCAST_START")
  mocks.UnitSpellTargetName = nil
  NS.SetByPath("castbar.showTarget", false)
  assertEqual(bars.party3.state, "casting", "the cast still shows")
  assertEqual(bars.party3.text.__text, "Smite")
  clear("party3")
end)

test("castbars: with Show spell name off the target draws alone", function()
  withTarget("party4", true, "Tank", "HUNTER", function(el)
    NS.SetByPath("castbar.showName", false)
    fire("party4", "UNIT_SPELLCAST_START")
    assertEqual(el.text.__text, "\194\187 |c" .. HUNTER_HEX .. "Tank|r")
  end)
end)

test("castbars: a secret target name goes straight to SetFormattedText; a secret class colors nothing", function()
  -- red under: comparing, concatenating or truth-testing the target in Lua (the kit's secret traps
  -- the first two, and an index of the color table by a secret class), or a dropped secret.
  local restore = T.installSecretValue(mocks)
  local SECRET_NAME, SECRET_CLASS = T.secret("Tank"), T.secret("HUNTER")
  local el = bars.party1
  local got
  local real = rawget(el.text, "SetFormattedText")
  rawset(el.text, "SetFormattedText", function(_, fmt, ...) got = { fmt, ... } end)
  local ok, err = pcall(function()
    withTarget("party1", true, SECRET_NAME, SECRET_CLASS, function()
      assertEqual(el.state, "casting")
      assertTrue(got ~= nil, "drawn through SetFormattedText")
      assertEqual(got[1], "%s%s%s", "no class color from a secret class")
      assertEqual(got[2], "Flash Heal")
      assertEqual(got[3], SEP)
      assertTrue(rawequal(got[4], SECRET_NAME), "the secret target reaches the widget untouched")
    end)
    got = nil
    withTarget("party1", true, SECRET_NAME, "HUNTER", function()
      assertEqual(got[1], "%s%s|c%s%s|r", "a plain class still colors a secret name")
      assertEqual(got[4], HUNTER_HEX)
      assertTrue(rawequal(got[5], SECRET_NAME))
    end)
  end)
  rawset(el.text, "SetFormattedText", real)
  restore()
  if not ok then error(err, 0) end
end)

test("castbars: the preview's casts show the sample target while Show cast target is on", function()
  prep()
  local Sim = mocks.LibStub("LibKa0s-Sim-1.0")
  local person = Sim.Sample()[1]
  local who = person.surname ~= nil and person.fullName or person.name
  NS.State.preview = true
  NS.PublishVisibility()
  local ok, err = pcall(function()
    assertEqual(bars.party1.text.__text, "Preview cast", "off: the label alone")
    NS.SetByPath("castbar.showTarget", true)
    assertEqual(person.classFile, "HUNTER", "the mock colors the first protagonist's class")
    assertEqual(bars.party1.text.__text, "Preview cast" .. SEP .. "|c" .. HUNTER_HEX .. who .. "|r")
    assertEqual(bars.party2.text.__text, "Preview channel" .. SEP .. "|c" .. HUNTER_HEX .. who .. "|r")
    assertEqual(bars.party4.text.__text, "Interrupted", "a held bar shows no target")
  end)
  NS.SetByPath("castbar.showTarget", false)
  NS.State.preview = false
  NS.PublishVisibility()
  if not ok then error(err, 0) end
end)

test("castbars: the preview's party3 cast has a long spell name, beside its time and off with Show spell name", function()
  -- red under: party3 on the short "Preview cast" label (TS-1, docs/test-sim/2026-12-30/), so no
  -- placeholder shows where a long name is cut. The cut itself is the client's: smoke PREV-10.
  prep()
  NS.State.preview = true
  NS.PublishVisibility()
  local ok, err = pcall(function()
    assertEqual(bars.party3.text.__text, "Preview cast with a long spell name")
    assertEqual(bars.party3.text2.__text, "1.2", "the time it must not run under")
    assertEqual(bars.party1.text.__text, "Preview cast", "party1, the solo bar, keeps the short label")
    NS.SetByPath("castbar.showName", false)
    assertEqual(bars.party3.text.__text, "", "Show spell name off")
  end)
  NS.SetByPath("castbar.showName", true)
  NS.State.preview = false
  NS.PublishVisibility()
  if not ok then error(err, 0) end
end)

test("castbars: without LibKa0s-Sim-1.0 the preview's cast target reads Preview target, uncolored", function()
  -- red under: a literal person in the fallback, or a class color on it (TS-4, docs/test-sim/2026-12-14/).
  -- preview-mode, *Sample characters*: a load with the library absent draws no named person of the
  -- addon's own. The library is hidden from LibStub the way targetframes' party4 case does it.
  prep()
  local realLibStub = mocks.LibStub
  mocks.LibStub = setmetatable({}, {
    __index = realLibStub,
    __call = function(_, name, silent)
      if name == "LibKa0s-Sim-1.0" then return nil end
      return realLibStub(name, silent)
    end,
  })
  NS.State.preview = true
  NS.PublishVisibility()
  local ok, err = pcall(function()
    NS.SetByPath("castbar.showTarget", true)
    assertEqual(bars.party1.text.__text, "Preview cast" .. SEP .. "Preview target", "the unnamed label, uncolored")
    assertEqual(bars.party2.text.__text, "Preview channel" .. SEP .. "Preview target")
  end)
  mocks.LibStub = realLibStub
  NS.SetByPath("castbar.showTarget", false)
  NS.State.preview = false
  NS.PublishVisibility()
  if not ok then error(err, 0) end
end)

test("castbars: suspended, every bar unregisters and hides; resumed, they come back", function()
  cast("party1", { kind = "cast", name = "Heal" })
  fire("party1", "UNIT_SPELLCAST_START")
  NS.lifecycle:Hold("perf")
  assertTrue(next(bars.party1.__unitEvents) == nil)
  assertFalse(bars.party1:IsShown())
  NS.lifecycle:Release("perf")
  assertTrue(bars.party1.__unitEvents.UNIT_SPELLCAST_START ~= nil)
  assertTrue(bars.party1:IsShown(), "a cast still running is picked up again from current state")
  clear("party1")
end)
