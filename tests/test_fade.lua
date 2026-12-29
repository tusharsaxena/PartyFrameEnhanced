-- tests/test_fade.lua — the window fade (LibKa0s#98, FF-2 of Ka0sAddonsCommonTasks
-- docs/2026-12-15-FADE_AND_FOLDED_MARKER): the General > Window settings (the three fade rows and Tool
-- window scale, LibKa0s#167), the config the
-- library reads for this addon's owner name, and the one display this addon builds and routes through
-- the fader, preview's stand-in party frame (modules/StandIn.lua).
--
-- The kit runs every fade instant (LIBKA0S_FADE_MODE, kit revision 76). The ramp cases switch the
-- library to "live", step it with W.FadeStep and put the mode back with W.FadeMode(nil), so no other
-- suite sees a live fade.
--
-- The last cases run the stand-in's fade through the preview's real routes (TS-1 and TS-2 of
-- docs/test-sim/2026-12-16/): `/pfe lock` and `/pfe unlock` pressed inside a fade-out, a roster update
-- mid-fade, a join and a leave while unlocked, and a combat start re-locking.
--
-- Not routed, and so not here (call C8): the cast bars (shown and hidden per cast event, with their
-- own cast-end fade, Cast Bars > Fade out), the target and pet frames (secure buttons the client's
-- state driver shows and hides), and the per-unit fade frames and free-placement holders (containers
-- whose alpha is the out-of-range fade's, possibly secret, and which parent secure buttons).

local T = _G.PFE_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local NS, mocks = T.NS, T.mocks
local StandIn = NS.StandIn

local W = mocks.LibStub("LibKa0s-Widgets-1.0", true)
local OWNER = "PartyFrameEnhanced"

local function near(a, b, what)
  assertTrue(type(a) == "number" and math.abs(a - b) < 1e-6, (what or "alpha") .. ": " .. tostring(a) .. " ~= " .. tostring(b))
end

--- Run `fn` with the library's fade live, the three settings at `on`, `fin`, `fout`, and every
--- setting, the mode and the stand-in put back afterwards.
local function live(on, fin, fout, fn)
  local g = NS.db.profile.general
  local was = { g.fade, g.fadeIn, g.fadeOut }
  g.fade, g.fadeIn, g.fadeOut = on, fin, fout
  W.FadeMode("live")
  local ok, err = pcall(fn, StandIn.Frame())
  W.FadeFinish()
  W.FadeMode(nil)
  StandIn.Hide()
  g.fade, g.fadeIn, g.fadeOut = was[1], was[2], was[3]
  if not ok then error(err, 0) end
end

test("fade: the three Window settings default to on, 0.2 s in and 0.2 s out, profile-scoped", function()
  -- red under: no `general.fade`, `general.fadeIn` or `general.fadeOut` in defaults/Profile.lua.
  local D = NS.defaults.profile.general
  assertEqual(D.fade, true)
  assertEqual(D.fadeIn, 0.2)
  assertEqual(D.fadeOut, 0.2)
  assertEqual(NS.GetSetting("general.fade"), true)
  assertEqual(NS.GetSetting("general.fadeIn"), 0.2)
end)

test("fade: the library reads this addon's settings for its owner name, at every show and hide", function()
  -- red under: no W.RegisterFade(addonName, ...): the library answers its own defaults whatever is stored.
  local g = NS.db.profile.general
  local was = { g.fade, g.fadeIn, g.fadeOut }
  NS.SetByPath("general.fadeIn", 0.5)
  NS.SetByPath("general.fadeOut", 0.75)
  NS.SetByPath("general.fade", false)
  local on, fin, fout = W.FadeConfig(OWNER)
  assertFalse(on, "the switch")
  near(fin, 0.5, "fade-in")
  near(fout, 0.75, "fade-out")
  g.fade, g.fadeIn, g.fadeOut = was[1], was[2], was[3]
  on = W.FadeConfig(OWNER)
  assertTrue(on, "a write needs nothing else: the getter is read each time")
end)

test("fade: General has a Window tab with the library's three rows, after All elements and before Skin", function()
  -- red under: no O.FadeRows rows registered on the General page.
  local L = NS.L
  local order, seen, rows = {}, {}, {}
  for _, row in ipairs(NS.SchemaForPage("general")) do
    if row.group and not seen[row.group] then
      seen[row.group] = true
      order[#order + 1] = row.group
    end
    if row.path then rows[row.path] = row end
  end
  assertEqual(table.concat(order, ","),
    NS.Helpers.MASTER_GROUP .. "," .. L["All elements"] .. ",Window,Appearance")
  assertEqual(rows["general.fade"].type, "bool")
  assertEqual(rows["general.fade"].label, "Fade windows and displays")
  assertEqual(rows["general.fadeIn"].label, "Fade-in duration (s)")
  assertEqual(rows["general.fadeOut"].label, "Fade-out duration (s)")
  for _, path in ipairs({ "general.fadeIn", "general.fadeOut" }) do
    assertEqual(rows[path].min, 0)
    assertEqual(rows[path].max, 1)
    assertEqual(rows[path].step, 0.05)
    assertEqual(rows[path].default, 0.2)
  end
end)

-- LibKa0s#167 (v1.148.0): FadeRows' opt-in fourth row.
test("window tab: Tool window scale is the fourth row, 0.5 to 2, default 1", function()
  -- red under: FadeRows without `toolScale` (three rows), or no `general.toolScale` in the defaults.
  local rows = {}
  for _, row in ipairs(NS.SchemaForPage("general")) do
    if row.group == "Window" then rows[#rows + 1] = row end
  end
  assertEqual(#rows, 4)
  local row = rows[4]
  assertEqual(row.path, "general.toolScale")
  assertEqual(row.type, "number")
  assertEqual(row.label, "Tool window scale")
  assertEqual(row.default, 1)
  assertEqual(row.min, 0.5)
  assertEqual(row.max, 2)
  assertEqual(row.step, 0.05)
  assertNil(row.disabledIf, "the fade switch does not dim it")
  assertEqual(NS.defaults.profile.general.toolScale, 1, "the profile default")
  assertEqual(NS.GetSetting("general.toolScale"), 1)
  assertEqual(W.ToolScale(OWNER), 1)
  NS.SetByPath("general.toolScale", 1.5)
  local got = W.ToolScale(OWNER)
  NS.SetByPath("general.toolScale", 1)
  near(got, 1.5, "the fade getter answers it")
end)

test("window tab: a new Tool window scale reaches the open debug console at once", function()
  -- red under: this row's onChange put over the library's (the console keeps its size until reopened).
  NS.DebugLog:Show()
  local f = NS.DebugLog._frameForTest
  assertTrue(f ~= nil and f:IsShown(), "the console is open")
  local setScale, getScale, got = rawget(f, "SetScale"), rawget(f, "GetScale"), {}
  f.SetScale = function(_, s) got[#got + 1] = s end
  f.GetScale = function() return got[#got] or 1 end
  NS.SetByPath("general.toolScale", 1.5)
  NS.SetByPath("general.toolScale", 1)
  f.SetScale, f.GetScale = setScale, getScale
  NS.DebugLog:Hide()
  assertEqual(#got, 2, "resized on each write, while open")
  near(got[1], 1.5, "the new scale")
  near(got[2], 1, "and back")
end)

-- R2-PF (LibKa0s#179, v1.149.0): the tooltip is composed from the windows settings/General.lua names. This
-- addon opens four of the library's seven, and its Master controls hold a Master scale row.
test("window tab: Tool window scale's tooltip names this addon's own tool windows and Master scale", function()
  -- red under: `toolScale = true` (no window named), a window this addon cannot open named, one it
  -- opens left out, or masterScale left out.
  local byPath = {}
  for _, row in ipairs(NS.SchemaForPage("general")) do byPath[row.path] = row end
  local tip = byPath["general.toolScale"].desc
  for word, here in pairs({ ["debug console"] = true, copy = true, performance = true, ["skin picker"] = true,
      export = false, simulator = false, icon = false }) do
    assertEqual(tip:find(word, 1, true) ~= nil, here, word .. ": " .. tip)
  end
  assertEqual(byPath["scale"].label, "Master scale", "the row the last sentence speaks of")
  assertEqual(tip, "Scales this addon's debug console, copy, performance and skin picker windows. " ..
    "Separate from Master scale.")
end)

-- LibKa0s#168 (v1.148.0): the library adds "Default: <value>." to a composed row's tooltip at the hover.
test("window tab: a composed row's tooltip says its default once", function()
  -- red under: a registration that drops the library's stamp from the row, or words that already say it.
  local H, rows = NS.Helpers, {}
  for _, row in ipairs(NS.SchemaForPage("general")) do rows[row.path or ""] = row end
  local ctx, tip = H.__panelFor("general"), mocks.GameTooltip
  for path, want in pairs({ ["scale"] = "Default: 1.", ["general.fadeIn"] = "Default: 0.2 seconds.",
    ["general.toolScale"] = "Default: 1." }) do
    local widget, body = H.RenderField(ctx, rows[path], H.EnsureScroll(ctx)), ""
    local saved = rawget(tip, "AddLine")
    tip.AddLine = function(_, text) body = body .. tostring(text) end
    widget:__fire("OnEnter")
    tip.AddLine = saved
    local _, n = body:gsub("Default: ", "")
    assertEqual(n, 1, path .. ": " .. body)
    assertTrue(body:find(want, 1, true) ~= nil, path .. ": " .. body)
  end
end)

test("fade: the stand-in fades in on show and ends at full alpha", function()
  -- red under: StandIn.Show as a plain frame:Show() (shown at once, no fade running).
  live(true, 0.2, 0.2, function(f)
    StandIn.Show()
    assertTrue(f:IsShown(), "shown at once")
    assertEqual(W.FadeIsFading(f), "in", "a fade-in runs")
    near(f:GetAlpha(), 0, "it starts transparent")
    W.FadeStep(0.1)
    near(f:GetAlpha(), 0.5, "half way")
    W.FadeStep(0.2)
    assertEqual(W.FadeIsFading(f), nil)
    near(f:GetAlpha(), 1, "at its resting alpha")
    assertTrue(StandIn.IsShown())
  end)
end)

test("fade: the stand-in fades out before the real Hide, and counts as hidden from the start", function()
  -- red under: StandIn.Hide as a plain frame:Hide(), or StandIn.IsShown reading the raw IsShown.
  live(true, 0.2, 0.2, function(f)
    StandIn.Show()
    W.FadeFinish()
    StandIn.Hide()
    assertTrue(f:IsShown(), "still on screen while it fades")
    assertFalse(StandIn.IsShown(), "logically hidden from the start of the fade-out")
    assertEqual(W.FadeIsFading(f), "out")
    W.FadeStep(0.3)
    assertFalse(f:IsShown(), "the real Hide at the end")
    near(f:GetAlpha(), 1, "the resting alpha is put back for the next show")
  end)
end)

test("fade: a show during the stand-in's fade-out reverses it from where it is", function()
  -- red under: a show that re-shows from 0, or one the fade-out then hides anyway.
  live(true, 0.2, 0.2, function(f)
    StandIn.Show()
    W.FadeFinish()
    StandIn.Hide()
    W.FadeStep(0.1)
    near(f:GetAlpha(), 0.5, "half way out")
    StandIn.Show()
    assertEqual(W.FadeIsFading(f), "in", "reversed")
    assertTrue(StandIn.IsShown())
    W.FadeStep(0.2)
    assertTrue(f:IsShown(), "never hidden")
    near(f:GetAlpha(), 1)
  end)
end)

test("fade: with the fade off or at 0 s the stand-in shows and hides at once", function()
  -- red under: a stand-in routed through a fader that ignores this addon's settings.
  live(false, 0.2, 0.2, function(f)
    StandIn.Show()
    assertEqual(W.FadeIsFading(f), nil, "off: no fade-in")
    near(f:GetAlpha(), 1)
    StandIn.Hide()
    assertFalse(f:IsShown(), "off: hidden at once")
  end)
  live(true, 0, 0, function(f)
    StandIn.Show()
    assertEqual(W.FadeIsFading(f), nil, "0 s: no fade-in")
    StandIn.Hide()
    assertFalse(f:IsShown(), "0 s: hidden at once")
  end)
end)

-- ── the preview's real routes, with the fade live (TS-1, TS-2 of docs/test-sim/2026-12-16/) ────
--
-- The cases above call StandIn.Show and StandIn.Hide directly. These go through the routes a player
-- uses: `/pfe lock` and `/pfe unlock` (the `locked` row the Lock frame box and the launcher write
-- too), GROUP_ROSTER_UPDATE re-running modules/Preview.lua's applyStandIn, a join or a leave while
-- unlocked, and a combat start re-locking (standalone-windows, *Fading in and out*, *Testing*: a
-- routed toggle pressed twice inside a fade-out). tests/test_preview_standin.lua keeps the same
-- routes' instant end states.

local Providers = NS.Providers

local function slash(msg) NS.Slash:OnSlash(msg) end

-- The roster changes: GROUP_ROSTER_UPDATE to every listener, timers drained (bounded, because a
-- running health ticker re-queues itself). Timers never step the fade: only W.FadeStep does.
local function world(inGroup, inRaid)
  mocks.__context.inGroup, mocks.__context.inRaid = inGroup, inRaid
  mocks.__fireEvent("GROUP_ROSTER_UPDATE")
  for _ = 1, 10 do if mocks.__fireTimers() == 0 then break end end
end

--- Run `fn(frame)` solo and locked with every element on and attached, the fade live at `fin` in and
--- `fout` out. Afterwards the fade is finished and back to instant, the elements locked, the world, the
--- combat answer and every setting it touched what they were: no other suite sees any of it.
local function routed(fin, fout, fn)
  local p = NS.db.profile
  local g = p.general
  local was = { g.fade, g.fadeIn, g.fadeOut }
  local ctx = { mocks.__context.inGroup, mocks.__context.inRaid }
  local combat = mocks.InCombatLockdown
  local top = { p.enabled, p.visibility }
  local els = {}
  p.enabled, p.visibility, p.locked = true, "always", true
  for _, key in ipairs({ "castbar", "target", "pet" }) do
    els[key] = { p[key].enabled, p[key].anchorMode }
    p[key].enabled, p[key].anchorMode = true, "attached"
  end
  NS.bus:SendMessage(NS.MSG.PROFILE)
  g.fade, g.fadeIn, g.fadeOut = true, fin, fout
  world(false, false)
  W.FadeMode("live")
  local ok, err = pcall(fn, StandIn.Frame())
  mocks.InCombatLockdown = combat
  mocks.__fireEvent("PLAYER_REGEN_ENABLED")
  W.FadeFinish()
  W.FadeMode(nil)
  NS.SetByPath("locked", true)
  StandIn.Hide()
  g.fade, g.fadeIn, g.fadeOut = was[1], was[2], was[3]
  p.enabled, p.visibility = top[1], top[2]
  for key, v in pairs(els) do p[key].enabled, p[key].anchorMode = v[1], v[2] end
  NS.bus:SendMessage(NS.MSG.PROFILE)
  world(ctx[1], ctx[2])
  if not ok then error(err, 0) end
end

test("fade: /pfe lock then /pfe unlock inside the fade-out turns the stand-in round, and it stays party1's frame",
    function()
  -- red under: raiseStandIn showing the frame with a bare Show (the fade-out's end hides it), or a
  -- re-show that starts again from 0.
  routed(0.2, 0.2, function(f)
    slash("unlock")
    W.FadeFinish()
    slash("lock")
    assertEqual(W.FadeIsFading(f), "out", "locking fades the stand-in out")
    W.FadeStep(0.1)
    near(f:GetAlpha(), 0.5, "half way out")
    slash("unlock")
    assertEqual(W.FadeIsFading(f), "in", "unlocking inside the fade-out reverses it")
    near(f:GetAlpha(), 0.5, "from where it was, not from 0")
    assertTrue(StandIn.IsShown(), "logically shown again at once")
    W.FadeStep(0.3)
    assertTrue(f:IsShown(), "the fade-out's Hide never ran")
    near(f:GetAlpha(), 1, "at full alpha")
    assertEqual(W.FadeIsFading(f), nil)
    assertEqual(Providers.FrameFor("party1"), f, "still party1's frame")
  end)
end)

test("fade: a roster update while the stand-in fades in or rests does not restart its fade", function()
  -- red under: StandIn.Show hiding and re-showing, or setting alpha 0, when the frame is already shown
  -- (applyStandIn re-raises on every GROUP_ROSTER_UPDATE, and a raid's roster fires many a minute).
  routed(0.2, 0.2, function(f)
    slash("unlock")
    W.FadeStep(0.1)
    near(f:GetAlpha(), 0.5, "half way in")
    world(false, false)
    near(f:GetAlpha(), 0.5, "a roster update leaves the alpha where it was")
    assertEqual(W.FadeIsFading(f), "in", "and the fade-in running")
    W.FadeFinish()
    world(false, false)
    near(f:GetAlpha(), 1, "at rest, a roster update keeps full alpha")
    assertEqual(W.FadeIsFading(f), nil, "and starts no fade")
    assertEqual(Providers.FrameFor("party1"), f)
  end)
end)

test("fade: joining a party while the stand-in fades in hands party1 to the real frame at once and fades the stand-in out",
    function()
  -- red under: StandIn.IsShown reading the raw IsShown (true for the whole fade-out), or the join
  -- leaving the stand-in in the provider map until its fade ends.
  routed(0.2, 0.2, function(f)
    slash("unlock")
    W.FadeStep(0.1)
    world(true, false)
    assertTrue(Providers.FrameFor("party1") ~= f, "party1 is the real frame's at once")
    assertFalse(StandIn.IsShown(), "logically hidden at once")
    assertEqual(W.FadeIsFading(f), "out", "the stand-in fades away")
    assertTrue(NS.State.preview, "the placeholders stay on; only their target moved")
    W.FadeStep(0.3)
    assertFalse(f:IsShown(), "gone at the fade's end")
    world(false, false)
    assertTrue(StandIn.IsShown(), "leaving raises it again")
    assertEqual(W.FadeIsFading(f), "in", "with a fade-in")
    assertEqual(Providers.FrameFor("party1"), f, "and party1 is the stand-in again")
  end)
end)

-- Whether `frame`'s parent chain reaches `ancestor`, over the parent the kit's CreateFrame recorded
-- (tests/test_rangefade.lua reads the same field).
local function descends(frame, ancestor)
  local p = frame and rawget(frame, "__parent")
  for _ = 1, 20 do
    if p == nil then return false end
    if p == ancestor then return true end
    p = type(p) == "table" and rawget(p, "__parent") or nil
  end
  return false
end

test("fade: the placeholders on the stand-in show at full alpha while it fades in (C8)", function()
  -- red under: an element parented to the stand-in, or routed through the fader with it (C8 of
  -- Ka0sAddonsCommonTasks docs/2026-12-15-FADE_AND_FOLDED_MARKER: only the stand-in fades).
  routed(0.2, 0.2, function(f)
    slash("unlock")
    near(f:GetAlpha(), 0, "the stand-in starts transparent")
    local bar = NS.CastBars.__bars.party1
    assertEqual(bar.__aTarget, f, "party1's cast bar is pinned to the stand-in")
    assertTrue(bar:IsShown(), "its placeholder shows at once")
    assertFalse(descends(bar, f), "the bar is not a child of the stand-in")
    near(bar:GetAlpha(), 1, "the bar at full alpha")
    local holder = rawget(bar, "__parent")
    near(holder and holder:GetAlpha() or 1, 1, "its container at full alpha")
    assertEqual(W.FadeIsFading(bar), nil, "the bar runs no fade")
  end)
end)

-- Combat starts with the elements unlocked (W10 of docs/test-sim/2026-12-16/02_COVERAGE.md): the
-- preview re-locks at PLAYER_REGEN_DISABLED, the stand-in leaves the provider map at once, so party1's
-- secure target button is never left anchored to a frame that is going away into the fight, and the
-- stand-in's fade-out ends with the real Hide. The stand-in is an insecure plain Frame, so it may fade
-- in combat; the library completes any fade-out it sees running at combat start, so the end state is
-- asserted, not the ramp.
for _, at in ipairs({ "at rest", "half way through its fade-in" }) do
  test(("fade: combat re-locks an unlocked preview; the stand-in leaves the map at once and is gone at the fade's end (%s)")
      :format(at), function()
    -- red under: onCombat or lowerStandIn hiding the stand-in before SetStandIn(nil) and leaving it
    -- mapped, or a fade-out left running after the frame should be gone.
    routed(0.2, 0.5, function(f)
      slash("unlock")
      if at == "at rest" then W.FadeFinish() else W.FadeStep(0.1) end
      assertEqual(Providers.FrameFor("party1"), f, "unlocked solo: party1 is the stand-in")
      mocks.InCombatLockdown = function() return true end
      mocks.__fireEvent("PLAYER_REGEN_DISABLED")
      assertFalse(NS.State.preview, "combat ends the preview")
      assertTrue(NS.GetSetting("locked"), "by locking")
      assertTrue(Providers.FrameFor("party1") ~= f, "the stand-in leaves the map at once")
      assertFalse(StandIn.IsShown(), "and is logically hidden at once")
      W.FadeStep(0.6)
      assertFalse(f:IsShown(), "gone at the fade's end")
      assertEqual(W.FadeIsFading(f), nil, "no fade left running")
      assertTrue(Providers.FrameFor("party1") ~= f, "and still unmapped")
    end)
  end)
end
