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
