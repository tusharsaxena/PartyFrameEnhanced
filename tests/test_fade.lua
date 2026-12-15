-- tests/test_fade.lua — the window fade (LibKa0s#98, FF-2 of Ka0sAddonsCommonTasks
-- docs/2026-12-15-FADE_AND_FOLDED_MARKER): the three General > Window settings, the config the
-- library reads for this addon's owner name, and the one display this addon builds and routes through
-- the fader, preview's stand-in party frame (modules/StandIn.lua).
--
-- The kit runs every fade instant (LIBKA0S_FADE_MODE, kit revision 76). The ramp cases switch the
-- library to "live", step it with W.FadeStep and put the mode back with W.FadeMode(nil), so no other
-- suite sees a live fade.
--
-- Not routed, and so not here (call C8): the cast bars (shown and hidden per cast event, with their
-- own cast-end fade, Cast Bars > Fade out), the target and pet frames (secure buttons the client's
-- state driver shows and hides), and the per-unit fade frames and free-placement holders (containers
-- whose alpha is the out-of-range fade's, possibly secret, and which parent secure buttons).

local T = _G.PFE_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse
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
