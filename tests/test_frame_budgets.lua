-- tests/test_frame_budgets.lua — performance-§13 in the settings pages and the preview (PL-R, the
-- 2026-12-19 perf run, docs/performance.md -> Frame budgets): the console's open timer on every page
-- draw, tab click, banner switch and preview start, and its section in the diagnostics report.
-- tests/perf.lua holds the widget, byte and API ceilings; these cases hold the behavior.

local T = _G.PFE_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local NS, mocks = T.NS, T.mocks

local function settle() while mocks.__fireTimers() > 0 do end end
local function show(panel) panel:Show(); panel:__fire("OnShow") end
local function hide(panel) panel:Hide(); panel:__fire("OnHide") end

local function pageCtx(pageKey)
  for _, c in ipairs(NS.Helpers.__panels()) do
    if c.pageKey == pageKey and c.scroll then return c end
  end
end

-- The strip's buttons in tab order; a click is the strip's own OnClick.
local function tabButtons(ctx)
  local out = {}
  for _, f in ipairs(ctx and ctx.__tabKids or {}) do
    if f.__frameType == "Button" then out[#out + 1] = f end
  end
  return out
end

--- Run `fn` and answer every timer it opened, `{ label, kind }` in order.
local function timers(fn)
  local D = NS.DebugLog
  local real, seen = D.OpenTimer, {}
  D.OpenTimer = function(self, label, kind)
    seen[#seen + 1] = { label = label, kind = kind }
    return real(self, label, kind)
  end
  local ok, err = pcall(fn)
  D.OpenTimer = real
  if not ok then error(err, 0) end
  return seen
end

local function only(seen, label, kind, what)
  assertEqual(#seen, 1, what .. ": one timer")
  assertEqual(seen[1].label, label, what .. ": its label")
  assertEqual(seen[1].kind, kind, what .. ": its budget")
end

-- Every case leaves the world as it found it: logging off, locked, the pages hidden.
local function case(name, fn)
  test(name, function()
    local ok, err = pcall(fn)
    NS.State.debug = false
    if NS.GetSetting("locked") ~= true then NS.SetByPath("locked", true) end
    for _, title in ipairs({ "General", "Cast Bars", "Target Frames", "Pet Frames" }) do
      local p = mocks.__subcategories[title]
      if p and p:IsShown() then hide(p) end
    end
    settle()
    if not ok then error(err, 0) end
  end)
end

-- ── the open timer ──────────────────────────────────────────────────────────────────────────

case("timing: a page's first draw is an open, a later draw a transition", function()
  local panel = mocks.__subcategories["Pet Frames"]
  show(panel)
  local ctx = pageCtx("pet")
  hide(panel)
  -- The page is drawn again on its next show once a refresh marked it dirty.
  ctx.__timedOnce = nil
  NS.RefreshOptionsPanel()
  only(timers(function() show(panel) end), "settings Pet Frames", "open", "first draw")
  hide(panel)
  NS.RefreshOptionsPanel()
  only(timers(function() show(panel) end), "settings Pet Frames", "transition", "a later draw")
  assertEqual(#timers(function() hide(panel); show(panel) end), 0, "a clean re-show draws nothing")
end)

case("timing: a tab click is a transition named for the tab", function()
  local panel = mocks.__subcategories["Cast Bars"]
  show(panel)
  local ctx = pageCtx("castbar")
  tabButtons(ctx)[1]:__fire("OnClick")
  only(timers(function() tabButtons(ctx)[3]:__fire("OnClick") end),
    "settings Cast Bars tab Bar", "transition", "Cast Bars > Bar")
  local general = mocks.__subcategories["General"]
  show(general)
  local g = pageCtx("general")
  tabButtons(g)[1]:__fire("OnClick")
  only(timers(function() tabButtons(g)[2]:__fire("OnClick") end),
    "settings General tab All elements", "transition", "General > All elements")
  tabButtons(g)[1]:__fire("OnClick")
end)

case("timing: the Style for banner's switch is a transition of the page", function()
  local panel = mocks.__subcategories["Target Frames"]
  show(panel)
  local ctx = pageCtx("target")
  -- The banner is drawn again by each switch, so its dropdown is read afresh every time.
  local function pick(key)
    local dd = ctx.__bannerDropdown
    dd.callbacks.OnValueChanged(dd, "OnValueChanged", key)
  end
  local seen = timers(function() pick("party2") end)
  pick("all")
  only(seen, "settings Target Frames", "transition", "banner to party2")
end)

case("timing: unlock and lock are transitions, split into their three parts", function()
  NS.State.debug = true
  local seen
  local lines = T.console(function()
    seen = timers(function() NS.SetByPath("locked", false) end)
  end)
  only(seen, "unlock", "transition", "unlock")
  local line
  for _, l in ipairs(lines) do
    if l:find("unlock", 1, true) and l:find(" ms ", 1, true) then line = l end
  end
  assertTrue(line ~= nil, "the console has the unlock's TIMING line")
  for _, part in ipairs({ "stand-in", "visibility", "panel" }) do
    assertTrue(line:find(part, 1, true) ~= nil, "the line names the " .. part .. " part: " .. line)
  end
  only(timers(function() NS.SetByPath("locked", true) end), "lock", "transition", "lock")
end)

case("timing: the diagnostics report lists the timed work, after events", function()
  NS.SetByPath("locked", false)
  NS.SetByPath("locked", true)
  local r = NS.DebugLog:BuildDiagnostics()
  local events, timing
  for i, line in ipairs(r.lines) do
    if not events and line[2]:find("events: rejected", 1, true) then events = i end
    if line[1] == "TIMING" and line[2]:find("^unlock: %d+x") then timing = i end
  end
  assertTrue(events ~= nil, "the report has its events section")
  assertTrue(timing ~= nil and timing > events, "a timing line for the unlock follows the events")
end)

-- ── the preview's panel refresh is in place (audit row 6) ───────────────────────────────────

--- The newest AceGUI CheckBox labeled `label`: a page shown again keeps the widgets it drew.
local function checkbox(label)
  local found
  for _, w in ipairs(mocks.LibStub("AceGUI-3.0").__created) do
    if w.type == "CheckBox" and w.labelText == label then found = w end
  end
  return found
end

case("preview: unlocking with General on screen re-reads values, it does not rebuild the page", function()
  local general = mocks.__subcategories["General"]
  show(general)
  local g = pageCtx("general")
  tabButtons(g)[1]:__fire("OnClick")
  local ace = mocks.LibStub("AceGUI-3.0")
  local before = #ace.__created
  local seen = timers(function() NS.SetByPath("locked", false) end)
  assertEqual(#ace.__created, before, "no widget is made by the unlock")
  only(seen, "unlock", "transition", "the unlock alone, no page draw")
  local box = checkbox("Lock frame")
  assertTrue(box ~= nil, "Master controls draws Lock frame")
  assertEqual(box.value, false, "the box the player is looking at reads unlocked")
  NS.SetByPath("locked", true)
  assertEqual(#ace.__created, before, "nor by the lock")
  assertEqual(box.value, true, "and reads locked again")
end)

case("preview: a refused unlock puts the box back without rebuilding the page", function()
  local general = mocks.__subcategories["General"]
  show(general)
  local g = pageCtx("general")
  tabButtons(g)[1]:__fire("OnClick")
  local box = checkbox("Lock frame")
  local ace = mocks.LibStub("AceGUI-3.0")
  local before = #ace.__created
  local saved = mocks.InCombatLockdown
  mocks.InCombatLockdown = function() return true end
  local ok, err = pcall(function()
    box:__fire("OnValueChanged", false)
  end)
  mocks.InCombatLockdown = saved
  if not ok then error(err, 0) end
  assertEqual(NS.GetSetting("locked"), true, "the unlock was refused")
  assertEqual(#ace.__created, before, "no widget is made by the refusal")
  assertEqual(box.value, true, "the box reads locked again")
end)

case("preview: /pfe unlock and /pfe lock with General on screen make no widget", function()
  local general = mocks.__subcategories["General"]
  show(general)
  local g = pageCtx("general")
  tabButtons(g)[1]:__fire("OnClick")
  local ace = mocks.LibStub("AceGUI-3.0")
  local box = checkbox("Lock frame")
  local before = #ace.__created
  NS.Slash:OnSlash("unlock")
  assertEqual(#ace.__created, before, "no widget is made by /pfe unlock")
  assertEqual(box.value, false, "the box reads unlocked")
  NS.Slash:OnSlash("lock")
  assertEqual(#ace.__created, before, "nor by /pfe lock")
  assertEqual(box.value, true, "the box reads locked")
end)

case("preview: the skin picker's eye unlocks and locks with General on screen and makes no widget", function()
  -- red under: core/SkinSetup.lua's setLocked calling the structural NS.RefreshOptionsPanel, which
  -- re-renders the page on screen and lets its kept tabs go on every eye press.
  local general = mocks.__subcategories["General"]
  show(general)
  local g = pageCtx("general")
  tabButtons(g)[1]:__fire("OnClick")
  local box = checkbox("Lock frame")
  local preview = NS.SkinPickerSpec().preview
  local ace = mocks.LibStub("AceGUI-3.0")
  local before = #ace.__created
  preview.enter("eye")
  assertEqual(NS.GetSetting("locked"), false, "the eye unlocked")
  assertEqual(#ace.__created, before, "no widget is made by the eye's unlock")
  assertEqual(box.value, false, "the box reads unlocked")
  preview.exit("eye")
  assertEqual(NS.GetSetting("locked"), true, "the eye locked again")
  assertEqual(#ace.__created, before, "nor by the eye's lock")
  assertEqual(box.value, true, "the box reads locked")
end)

-- ── kept tabs (audit rows 1-3, LibKa0s OptionsTabbed 4's `keep`) ────────────────────────────

--- The newest AceGUI widget of `wtype` labeled `label`.
local function widget(wtype, label)
  local found
  for _, w in ipairs(mocks.LibStub("AceGUI-3.0").__created) do
    if w.type == wtype and w.labelText == label then found = w end
  end
  return found
end

case("kept tabs: a click back onto a visited tab makes no widget and re-reads its values", function()
  local panel = mocks.__subcategories["Cast Bars"]
  show(panel)
  local ctx = pageCtx("castbar")
  local tabs = tabButtons(ctx)
  tabs[1]:__fire("OnClick")
  tabs[2]:__fire("OnClick")   -- Size and position, built
  local height = widget("Slider", NS.L["Height (px)"])
  assertTrue(height ~= nil, "Size and position draws Height")
  tabs[1]:__fire("OnClick")
  local saved = NS.GetSetting("castbar.height")
  local ace = mocks.LibStub("AceGUI-3.0")
  local before = #ace.__created
  local ok, err = pcall(function()
    NS.SetByPath("castbar.height", saved + 4)   -- a write no panel refresh followed
    tabButtons(ctx)[2]:__fire("OnClick")
    assertEqual(#ace.__created, before, "the kept Size and position tab is shown again, not built")
    assertEqual(height.value, saved + 4, "its Height reads the value written while it was away")
  end)
  NS.SetByPath("castbar.height", saved)
  tabButtons(ctx)[1]:__fire("OnClick")
  if not ok then error(err, 0) end
end)

case("kept tabs: General's Skin tab is kept too, and a unit's first switch draws that unit's page", function()
  local general = mocks.__subcategories["General"]
  show(general)
  local g = pageCtx("general")
  tabButtons(g)[4]:__fire("OnClick")
  tabButtons(g)[1]:__fire("OnClick")
  local ace = mocks.LibStub("AceGUI-3.0")
  local before = #ace.__created
  tabButtons(g)[4]:__fire("OnClick")
  assertEqual(#ace.__created, before, "the kept Skin tab is shown again, not built")
  tabButtons(g)[1]:__fire("OnClick")
  hide(general)

  local panel = mocks.__subcategories["Pet Frames"]
  show(panel)
  local ctx = pageCtx("pet")
  local function pick(key)
    local dd = ctx.__bannerDropdown
    dd.callbacks.OnValueChanged(dd, "OnValueChanged", key)
  end
  before = #ace.__created
  pick("party3")
  assertTrue(#ace.__created > before, "a unit switch draws the page for that unit")
  pick("all")
end)

-- ── kept bodies across every switch (LibKa0s#160, OptionsTabbed 5) ─────────────────────────

case("kept tabs: a profile change with the page on screen re-shows its tab, re-reading the new profile", function()
  -- red under: NS.OnProfileChanged's refresh outside O.ViewSwitch, which lets every kept body go
  -- and builds the tab on screen anew (LibKa0s#160, "To adopt": OnProfileChanged under ViewSwitch).
  local panel = mocks.__subcategories["Cast Bars"]
  show(panel)
  local ctx = pageCtx("castbar")
  tabButtons(ctx)[2]:__fire("OnClick")   -- Size and position
  local height = widget("Slider", NS.L["Height (px)"])
  assertTrue(height ~= nil, "Size and position draws Height")
  local db, start = NS.db, NS.db:GetCurrentProfile()
  local FREE = "PFE kept-body probe"
  local ace = mocks.LibStub("AceGUI-3.0")
  local before = #ace.__created
  local ok, err = pcall(function()
    db:SetProfile(FREE)
    db.profile.castbar.height = (db.profile.castbar.height or 16) + 7
    local want = db.profile.castbar.height
    db:SetProfile(start)
    db:SetProfile(FREE)
    assertTrue(widget("Slider", NS.L["Height (px)"]) == height, "the same Height slider, not a new one")
    assertEqual(height.value, want, "it reads the profile switched to")
    assertTrue(#ace.__created - before < 20, "the tab body was not built again, made "
      .. (#ace.__created - before))
  end)
  db:SetProfile(start)
  db:DeleteProfile(FREE, true)
  tabButtons(ctx)[1]:__fire("OnClick")
  if not ok then error(err, 0) end
end)

case("kept tabs: a unit switch on the banner and back re-shows the All units tab", function()
  -- red under: the banner's onSelect refreshing outside O.ViewSwitch (LibKa0s#160, "To adopt"),
  -- which builds the All units tab anew on the way back.
  local panel = mocks.__subcategories["Pet Frames"]
  show(panel)
  local ctx = pageCtx("pet")
  local function pick(key)
    local dd = ctx.__bannerDropdown
    dd.callbacks.OnValueChanged(dd, "OnValueChanged", key)
  end
  settle()   -- a first visit's rest is stepped (OptionsTabbed 5); a body still stepping is never kept
  local active = ctx.activeTab
  local ace = mocks.LibStub("AceGUI-3.0")
  local top = ctx.scroll.children[#ctx.scroll.children]
  local before = #ace.__created
  pick("party3")
  settle()
  local unitBuild = #ace.__created - before
  before = #ace.__created
  pick("all")
  local back = #ace.__created - before
  assertEqual(ctx.activeTab, active, "back on the same tab")
  assertTrue(back * 4 < unitBuild, ("the All units body is shown again, not built: %d widgets made, "
    .. "where the party3 draw made %d"):format(back, unitBuild))
  assertTrue(ctx.scroll.children[#ctx.scroll.children] == top, "the same last row is on the scroll")
  assertTrue(top.frame:IsShown(), "and shown")
end)

-- ── idle-time warm-ups (audit row 4, X-7 and X-8) ───────────────────────────────────────────

test("idle: the font preload and the skin picker's warm are queued for idle time, not a settings frame", function()
  -- red under: a descriptor without `fontPreload = "idle"` / `skinPickerWarm = "idle"`, which
  -- leaves both to the first settings page's or the first picker's own frame.
  local Stepper = mocks.LibStub("LibKa0s-Stepper-1.0")
  for _, key in ipairs({ "LibKa0s-Options.fonts", "LibKa0s-Options.skinPicker" }) do
    local state = Stepper.IdleState(key)
    assertTrue(state == "queued" or state == "done", key .. " is on the idle queue, saw " .. tostring(state))
  end
end)
