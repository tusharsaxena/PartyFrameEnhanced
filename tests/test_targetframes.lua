-- tests/test_targetframes.lua — modules/TargetFrames.lua and modules/UnitButtons.lua: the secure
-- buttons, their state drivers and click attributes, combat deferral, painting (name, health, color,
-- marker) under plain and secret values, and the health ticker's lifecycle.

local T = _G.PFE_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse
local NS, mocks = T.NS, T.mocks
local TargetFrames = NS.TargetFrames
local buttons = TargetFrames.__buttons

-- Sample characters (preview-mode's convention, LibKa0s#87, AD-87-PFE): every made-up person in these
-- cases is a row of Sim.Sample(client), never a real-looking name or a real realm.
local Sample = mocks.LibStub("LibKa0s-Sim-1.0").Sample
local HUNTER, MAGE = Sample("forever")[1], Sample("retail")[3]

-- Ka0s Default by name, for a case that pins its values: under the forever kit profile the client's
-- default skin is WoW Forever (LibKa0s v1.94.0, Skin minor 18), so the boot wears that.
local function testOnKa0s(name, fn)
  test(name, function()
    local Skin = mocks.LibStub("LibKa0s-Skin-1.0")
    local source, skin = Skin:GetChoice("PartyFrameEnhanced")
    Skin:SetChoice("PartyFrameEnhanced", "ka0s", "ka0s")
    local ok, err = pcall(fn)
    Skin:SetChoice("PartyFrameEnhanced", source, skin)
    if not ok then error(err, 0) end
  end)
end

-- Free placement, feature and addon on — written straight into the profile (an earlier suite's
-- profile reset may have undone them), then republished so every button re-decides.
local function prep()
  local cfg = NS.db.profile.target
  cfg.anchorMode, cfg.enabled = "free", true
  NS.db.profile.enabled, NS.db.profile.visibility = true, "always"
  NS.PublishVisibility()
end

local function drain()
  -- Hide what no longer exists, then cancel the ticker (it re-queues itself) so the drain ends.
  mocks.__runStateDrivers()
  NS.db.profile.target.enabled = false
  TargetFrames.UpdateTicker()
  NS.db.profile.target.enabled = true
  while mocks.__fireTimers() > 0 do end
end

-- A member changes target: the client fires UNIT_TARGET and its state-driver manager re-resolves
-- `[@partyNtarget,exists]`, showing or hiding the button.
local function target(owner, data)
  mocks.__units[NS.Units.TARGET[owner]] = data
  buttons[owner]:__fire("OnEvent", "UNIT_TARGET", owner)
  mocks.__runStateDrivers()
end

test("targetframes: every button is a secure unit button acting on its owner's target", function()
  for _, unit in ipairs(NS.Units.LIST) do
    local btn = buttons[unit]
    assertEqual(btn.__template, "SecureUnitButtonTemplate")
    assertEqual(btn:GetAttribute("unit"), NS.Units.TARGET[unit])
  end
  assertEqual(buttons.party2:GetAttribute("unit"), "party2target")
  assertEqual(buttons.player:GetAttribute("unit"), "target")
end)

test("targetframes: the state driver folds General visibility in, and hides what is not allowed", function()
  prep()
  NS.SetByPath("visibility", "always")
  assertEqual(buttons.party1.__drivers.visibility, "[@party1target,exists] show; hide")
  NS.SetByPath("visibility", "inCombat")
  assertEqual(buttons.party1.__drivers.visibility, "[nocombat] hide; [@party1target,exists] show; hide")
  NS.SetByPath("visibility", "outOfCombat")
  assertEqual(buttons.party1.__drivers.visibility, "[combat] hide; [@party1target,exists] show; hide")
  NS.SetByPath("visibility", "never")
  assertEqual(buttons.party1.__drivers.visibility, "hide")
  NS.SetByPath("visibility", "always")
  NS.SetByPath("target.enabled", false)
  assertEqual(buttons.party1.__drivers.visibility, "hide", "feature off")
  NS.SetByPath("target.enabled", true)
end)

test("targetframes: attached with no party frame on screen, the driver is hide", function()
  prep()
  NS.SetByPath("target.anchorMode", "attached")
  assertEqual(buttons.party3.__drivers.visibility, "hide")
  NS.SetByPath("target.anchorMode", "free")
  assertEqual(buttons.party3.__drivers.visibility, "[@party3target,exists] show; hide")
end)

test("targetframes: in combat a driver change is queued, never written, and lands at regen", function()
  -- red under: RegisterStateDriver in lockdown, which the client blocks and blames on the addon.
  prep()
  mocks.InCombatLockdown = function() return true end
  NS.SetByPath("visibility", "never")
  assertEqual(buttons.party1.__drivers.visibility, "[@party1target,exists] show; hide",
    "the installed driver did not change in combat")
  mocks.InCombatLockdown = function() return false end
  NS.addon:OnLeaveCombat()
  assertEqual(buttons.party1.__drivers.visibility, "hide")
  NS.SetByPath("visibility", "always")
end)

test("targetframes: a driver changed and changed back in combat ends on the last request", function()
  -- red under: compare against btn.__driver
  prep()
  mocks.InCombatLockdown = function() return true end
  NS.SetByPath("visibility", "never")
  NS.SetByPath("visibility", "always")
  -- OnLeaveCombat re-publishes visibility after the flush, which would mask a stale queued "hide"
  -- as a one-frame flicker; record every driver the flush and the republish install.
  local installed, real = {}, mocks.RegisterStateDriver
  mocks.RegisterStateDriver = function(frame, state, driver)
    if frame == buttons.party1 then installed[#installed + 1] = driver end
    return real(frame, state, driver)
  end
  mocks.InCombatLockdown = function() return false end
  NS.addon:OnLeaveCombat()
  mocks.RegisterStateDriver = real
  assertEqual(buttons.party1.__drivers.visibility, "[@party1target,exists] show; hide")
  assertEqual(table.concat(installed, " | "), "[@party1target,exists] show; hide",
    "the queued write is the last request; the stale \"hide\" is never installed")
end)

test("targetframes: click to target unticked and re-ticked in combat stays on after combat", function()
  -- red under: compare against btn.__clicks
  prep()
  mocks.InCombatLockdown = function() return true end
  NS.SetByPath("target.clickToTarget", false)
  NS.SetByPath("target.clickToTarget", true)
  mocks.InCombatLockdown = function() return false end
  NS.addon:OnLeaveCombat()
  assertEqual(buttons.party1:GetAttribute("*type1"), "target")
  assertEqual(buttons.party1.__clicks, true)
  assertEqual(buttons.party1.__mouse, true)
end)

test("targetframes: click to target sets the attribute and the mouse, both ways", function()
  prep()
  assertEqual(buttons.party1:GetAttribute("*type1"), "target")
  assertEqual(buttons.party1.__mouse, true)
  NS.SetByPath("target.clickToTarget", false)
  assertEqual(buttons.party1:GetAttribute("*type1"), nil)
  assertEqual(buttons.party1.__mouse, false)
  NS.SetByPath("target.clickToTarget", true)
end)

test("targetframes: UNIT_TARGET paints the name, health, percent and marker", function()
  prep()
  target("party1", { name = "Hogger", health = 30, healthMax = 120, pct = 25, reaction = 2, marker = 7 })
  local btn = buttons.party1
  assertEqual(btn.text.__text, "Hogger")
  assertEqual(btn.bar.__max, 120)
  assertEqual(btn.bar.__value, 30)
  assertEqual(btn.text2.__text, "25%")
  assertEqual(btn.marker.__marker, 7)
  mocks.__units.party1target = nil
  drain()
end)

-- WoW Forever's names (forever-quirks-§4): names are unique per region, and UnitName answers the first
-- name and then the SURNAME, where Retail answers the name and then the realm.
local function withNames(regional, second, fn)
  local base = mocks.UnitName
  mocks.UnitName = function(u)
    if u == "party1target" then return HUNTER.name, second end
    return base(u)
  end
  mocks.RegionalUniqueNamesEnabled = regional and function() return true end or nil
  local ok, err = pcall(fn)
  mocks.UnitName, mocks.RegionalUniqueNamesEnabled = base, nil
  mocks.__units.party1target = nil
  drain()
  if not ok then error(err, 0) end
end

test("targetframes: on WoW Forever a player target's label is its first name and surname", function()
  -- red under: a one-value UnitName read, which shows the first name alone on Forever.
  prep()
  withNames(true, HUNTER.surname, function()
    target("party1", { name = HUNTER.name, isPlayer = true, class = HUNTER.classFile })
    assertEqual(buttons.party1.text.__text, HUNTER.fullName)
  end)
end)

test("targetframes: on Retail the label is the name alone, never the realm", function()
  prep()
  withNames(false, Sample("retail")[1].realm, function()
    target("party1", { name = HUNTER.name, isPlayer = true, class = HUNTER.classFile })
    assertEqual(buttons.party1.text.__text, HUNTER.name)
  end)
end)

test("targetframes: the name label is one line held between the bar's left edge and the percent", function()
  -- red under: a label free to run past the bar, where a two-word name would overflow the frame.
  -- Anchored at both ends with word wrap off, the client cuts a long name with an ellipsis.
  prep()
  local text = buttons.party1.text
  assertEqual(text.__wordWrap, false, "one line")
  assertEqual(text.__nPoints, 2, "anchored at both ends")
  assertEqual(text.__lastPoint, "RIGHT")
  assertTrue(text.__lastRel == buttons.party1.text2, "its right edge stops at the percent")
end)

testOnKa0s("targetframes: NPCs color by reaction, players by class when asked, the swatch otherwise", function()
  prep()
  local cfg = NS.db.profile.target
  target("party1", { name = "Wolf", reaction = 2 })
  assertEqual(buttons.party1.bar.__color[1], cfg.hostileColor.r, "hostile NPC")
  target("party1", { name = "Guard", reaction = 5 })
  assertEqual(buttons.party1.bar.__color[1], cfg.friendlyColor.r, "friendly NPC")
  NS.SetByPath("target.useClassColorBar", true)
  target("party1", { name = MAGE.name, isPlayer = true, class = MAGE.classFile })
  assertEqual(buttons.party1.bar.__color[1], mocks.RAID_CLASS_COLORS.MAGE.r, "player in class color")
  NS.SetByPath("target.useClassColorBar", false)
  target("party1", { name = MAGE.name, isPlayer = true, class = MAGE.classFile })
  assertEqual(buttons.party1.bar.__color[1], cfg.barColor.r, "companion off: the stored swatch")
  mocks.__units.party1target = nil
  drain()
end)

test("targetframes: a secret class and a secret reaction never reach a table lookup", function()
  -- red under: RAID_CLASS_COLORS[secret] or reactionColor(secret) — the client raises on both.
  -- On the kit's simulator (TS-7): indexing, calling, arithmetic, concatenation and a comparison
  -- with another secret all raise, where the old local sentinel trapped indexing alone.
  prep()
  local SECRET = T.secret("party2's target")
  local restore = T.installSecretValue(mocks)   -- kit 73: on the mock env too; restores both
  mocks.UnitIsPlayer = function() return SECRET end
  NS.SetByPath("target.useClassColorBar", true)
  target("party2", { name = SECRET, class = SECRET, reaction = SECRET, health = SECRET, healthMax = SECRET })
  local cfg = NS.db.profile.target
  assertEqual(buttons.party2.bar.__color[1], cfg.hostileColor.r, "unknown reaction reads as hostile")
  assertTrue(rawequal(buttons.party2.text.__text, SECRET), "a secret name goes to SetText untouched")
  assertTrue(rawequal(buttons.party2.bar.__value, SECRET), "a secret health goes to SetValue untouched")
  NS.SetByPath("target.useClassColorBar", false)
  restore()
  mocks.UnitIsPlayer = function(u) local d = mocks.__units[u]; return d and d.isPlayer or false end
  mocks.__units.party2target = nil
  drain()
end)

test("targetframes: the ticker runs only while someone has a target, and repaints health", function()
  prep()
  drain()
  assertFalse(TargetFrames.TickerRunning(), "no targets, no ticker")
  target("party3", { name = "Boar", health = 50, healthMax = 100, reaction = 2 })
  assertTrue(TargetFrames.TickerRunning())
  mocks.__units.party3target.health = 20
  mocks.__fireTimers()
  assertEqual(buttons.party3.bar.__value, 20, "the tick repainted health")
  mocks.__units.party3target = nil
  mocks.__runStateDrivers()
  assertFalse(TargetFrames.TickerRunning(), "the last button hidden, the ticker stops")
end)

test("targetframes: a secret UnitExists never makes the tick repaint a hidden button", function()
  -- red under: the tick asking Compat.UnitExists, which reads a secret as "exists" — in combat
  -- every hidden button was repainted five times a second (docs/perf-analysis/20260915-161824).
  prep()
  drain()
  target("party1", { name = "Boar", health = 50, healthMax = 100, reaction = 2 })
  assertTrue(buttons.party1:IsVisible(), "the driver showed the one real target")
  assertFalse(buttons.party2:IsVisible(), "and nothing else")
  local SECRET = {}
  local origExists, origSecret = mocks.UnitExists, mocks.issecretvalue
  mocks.issecretvalue = function(v) return v == SECRET end
  mocks.UnitExists = function() return SECRET end
  local writes, origs = 0, {}
  for _, unit in ipairs({ "party2", "party3", "party4" }) do
    local bar = buttons[unit].bar
    origs[unit] = bar.SetValue
    rawset(bar, "SetValue", function(self, v) writes = writes + 1; origs[unit](self, v) end)
  end
  TargetFrames.__tick()
  assertEqual(writes, 0, "no hidden button was repainted")
  assertTrue(TargetFrames.TickerRunning(), "the visible one keeps the ticker alive")
  for unit, fn in pairs(origs) do rawset(buttons[unit].bar, "SetValue", fn) end
  mocks.UnitExists, mocks.issecretvalue = origExists, origSecret
  mocks.__units.party1target = nil
  mocks.__runStateDrivers()
  assertFalse(TargetFrames.TickerRunning(), "its button hidden, the ticker stops")
  drain()
end)

test("targetframes: an unchanged plain health is not repainted by the tick", function()
  prep()
  target("party4", { name = "Rat", health = 5, healthMax = 10, reaction = 2 })
  local btn = buttons.party4
  local writes = 0
  local orig = btn.bar.SetValue
  rawset(btn.bar, "SetValue", function(self, v) writes = writes + 1; orig(self, v) end)
  mocks.__fireTimers()
  mocks.__fireTimers()
  assertEqual(writes, 0, "same health, no SetValue")
  rawset(btn.bar, "SetValue", orig)
  mocks.__units.party4target = nil
  drain()
end)

test("targetframes: Update health off draws the bar full with no percent, and the ticker never runs", function()
  prep()
  drain()
  NS.SetByPath("general.updateHealth", false)
  target("party3", { name = "Boar", health = 50, healthMax = 100, pct = 50, reaction = 2 })
  local btn = buttons.party3
  assertEqual(btn.bar.__max, 1)
  assertEqual(btn.bar.__value, 1, "a full bar")
  assertEqual(btn.text2.__text, "", "no percent")
  assertFalse(TargetFrames.TickerRunning(), "nothing to refresh, so no ticker")
  NS.SetByPath("general.updateHealth", true)
  assertTrue(TargetFrames.TickerRunning(), "back on, the ticker resumes")
  assertEqual(btn.bar.__value, 50, "and the real health is painted again")
  assertEqual(btn.text2.__text, "50%")
  mocks.__units.party3target = nil
  drain()
end)

test("targetframes: a new Health refresh pace restarts a running ticker at it", function()
  prep()
  drain()
  target("party3", { name = "Boar", health = 50, healthMax = 100, reaction = 2 })
  assertEqual(TargetFrames.TickerInterval(), 0.2)
  NS.SetByPath("general.tickInterval", 0.5)
  assertTrue(TargetFrames.TickerRunning(), "still running")
  assertEqual(TargetFrames.TickerInterval(), 0.5, "at the new pace, without waiting for a restart")
  NS.SetByPath("general.tickInterval", 0.2)
  mocks.__units.party3target = nil
  drain()
end)

test("targetframes: the marker sits on its configured point of the bar, nudged by its offsets", function()
  prep()
  local btn = buttons.party1
  local orig, got = btn.marker.SetPoint, nil
  rawset(btn.marker, "SetPoint", function(_, ...) got = { ... } end)
  NS.SetByPath("target.markerPoint", "TOPRIGHT")
  NS.SetByPath("target.markerOffsetX", 5)
  NS.SetByPath("target.markerOffsetY", -3)
  assertEqual(got[1], "CENTER")
  assertTrue(got[2] == btn.bar, "relative to the bar")
  assertEqual(got[3], "TOPRIGHT")
  assertEqual(got[4], 5 * (NS.GetSetting("scale") or 1))
  assertEqual(got[5], -3 * (NS.GetSetting("scale") or 1))
  rawset(btn.marker, "SetPoint", orig)
  for _, key in ipairs({ "markerPoint", "markerOffsetX", "markerOffsetY" }) do
    NS.SetByPath("target." .. key, NS.defaults.profile.target[key])
  end
end)

test("targetframes: preview shows every allowed button with placeholder content", function()
  prep()
  NS.State.preview = true
  NS.PublishVisibility()
  assertEqual(buttons.party1.__drivers.visibility, "show")
  assertEqual(buttons.party1.text.__text, "Preview target")
  assertEqual(buttons.party1.text2.__text, "65%")
  NS.State.preview = false
  NS.PublishVisibility()
  assertEqual(buttons.party1.__drivers.visibility, "[@party1target,exists] show; hide")
end)

-- The unlock preview draws one reaction per unit (TS-2 of docs/test-sim/2026-12-09/), so Neutral color,
-- Friendly color and a player target's class color show while unlocked. party1 stays hostile (the
-- stand-in's target, unchanged), and party4 is a player target: the library's sample hunter.
local function previewFill(unit)
  local c = buttons[unit].bar.__color
  return ("%s,%s,%s"):format(c[1], c[2], c[3])
end
local function rgbOf(c) return ("%s,%s,%s"):format(c.r, c.g, c.b) end

test("targetframes: preview draws hostile, neutral, friendly and a player's class with reaction on", function()
  -- red under: previewColors returning hostileColor for every unit.
  prep()
  local cfg = NS.db.profile.target
  NS.SetByPath("target.colorReaction", true)
  NS.SetByPath("target.useClassColorBar", true)
  NS.State.preview = true
  NS.PublishVisibility()
  local ok, err = pcall(function()
    assertEqual(previewFill("party1"), rgbOf(cfg.hostileColor), "party1: hostile")
    assertEqual(previewFill("party2"), rgbOf(cfg.neutralColor), "party2: neutral")
    assertEqual(previewFill("party3"), rgbOf(cfg.friendlyColor), "party3: friendly")
    assertEqual(previewFill("party4"), rgbOf(mocks.RAID_CLASS_COLORS[HUNTER.classFile]),
      "party4: a player target in its class color")
    assertEqual(previewFill("player"), rgbOf(cfg.hostileColor), "player: hostile")
    -- Each swatch repaints its bar live.
    NS.SetByPath("target.neutralColor", { r = 0.1, g = 0.2, b = 0.3, a = 1 })
    assertEqual(previewFill("party2"), "0.1,0.2,0.3", "the new neutral color, live")
    -- Reaction off: every NPC placeholder takes the fill with the player's class, and party4 its own.
    NS.SetByPath("target.colorReaction", false)
    local _, playerClass = mocks.UnitClass("player")
    assertEqual(previewFill("party2"), rgbOf(mocks.RAID_CLASS_COLORS[playerClass]), "party2, reaction off")
    assertEqual(previewFill("party4"), rgbOf(mocks.RAID_CLASS_COLORS[HUNTER.classFile]), "party4, reaction off")
  end)
  for _, key in ipairs({ "colorReaction", "useClassColorBar", "neutralColor" }) do
    NS.SetByPath("target." .. key, NS.defaults.profile.target[key])
  end
  NS.State.preview = false
  NS.PublishVisibility()
  if not ok then error(err, 0) end
end)

test("targetframes: party4's placeholder is the library's sample hunter in the client's name shape", function()
  -- red under: a literal label, or the realm left on (TS-3 of docs/test-sim/2026-12-09/). Retail
  -- draws the name alone, as a live player target does; WoW Forever the first name and surname
  -- (forever-quirks-§4). Without LibKa0s-Sim-1.0 the label falls back to "Preview target".
  prep()
  local client = dofile("tests/_kit/mock_client.lua").current()
  local hunter = Sample(client)[1]
  NS.State.preview = true
  NS.PublishVisibility()
  local realLibStub = mocks.LibStub
  local ok, err = pcall(function()
    local want = client == "forever" and (hunter.name .. " " .. hunter.surname) or hunter.name
    assertEqual(buttons.party4.text.__text, want, "the sample hunter, " .. client .. "'s shape")
    assertEqual(buttons.party1.text.__text, "Preview target", "the NPC placeholders keep their label")
    mocks.LibStub = setmetatable({}, {
      __index = realLibStub,
      __call = function(_, name, silent)
        if name == "LibKa0s-Sim-1.0" then return nil end
        return realLibStub(name, silent)
      end,
    })
    NS.PublishVisibility()
    assertEqual(buttons.party4.text.__text, "Preview target", "no library: the unnamed placeholder")
  end)
  mocks.LibStub = realLibStub
  NS.State.preview = false
  NS.PublishVisibility()
  if not ok then error(err, 0) end
end)

test("targetframes: the preview's party3 target has a long name beside its percent, on both clients", function()
  -- red under: party3 on the short "Preview target" label (TS-2, docs/test-sim/2026-12-30/). Retail's
  -- one-word sample hunter on party4 never reaches the percent, so no placeholder showed the cut there.
  prep()
  NS.State.preview = true
  NS.PublishVisibility()
  local ok, err = pcall(function()
    assertEqual(buttons.party3.text.__text, "Preview target with a long name")
    assertEqual(buttons.party3.text2.__text, buttons.party1.text2.__text, "the percent, as on party1")
    assertTrue(buttons.party3.text2.__text ~= "", "a percent for the name to stop at")
    assertEqual(buttons.party1.text.__text, "Preview target", "party1, the solo frame, keeps the short label")
  end)
  NS.State.preview = false
  NS.PublishVisibility()
  if not ok then error(err, 0) end
end)

test("preview: the target placeholders carry the skull, and none with Show raid marker off", function()
  -- red under: dropping SetRaidTargetIconTexture from the target's paintPreview
  -- (TS-5 of docs/test-sim/2026-12-09/)
  prep()
  NS.State.preview = true
  NS.PublishVisibility()
  for _, unit in ipairs(NS.Units.LIST) do
    assertEqual(buttons[unit].marker.__marker, 8, unit .. ": the skull")
    assertTrue(buttons[unit].marker:IsShown(), unit .. ": shown")
  end
  NS.SetByPath("target.showMarker", false)
  for _, unit in ipairs(NS.Units.LIST) do
    assertFalse(buttons[unit].marker:IsShown(), unit .. ": hidden with Show raid marker off")
  end
  NS.SetByPath("target.showMarker", true)
  NS.State.preview = false
  NS.PublishVisibility()
end)

-- ── the player's own target (UNIT_TARGET does not fire for it) ────────────────────
--
-- THE BUG THESE PIN. `UNIT_TARGET` fires when a PARTY member's target changes; it does not fire
-- when the PLAYER's own target changes -- that is `PLAYER_TARGET_CHANGED`, which carries no unit
-- argument. Registering only UNIT_TARGET therefore left the player's own target button frozen on
-- whatever it last painted, while every other member's updated correctly. Reported from a live
-- party: four frames showed the right target and the player's showed a red bar with no name,
-- because an unknown reaction reads as hostile (see the color note at the top of
-- modules/TargetFrames.lua) and the stale button had never been repainted.

test("targetframes: PLAYER_TARGET_CHANGED is registered ONCE, on the module, not per button",
  function()
  prep()
  -- red under: registering it per button. An unfiltered event has no unit to filter by, so every
  -- button holding it would repaint on every target change -- four of the five for a change that
  -- is none of their business. One registration on the module's own target repaints the one button
  -- whose owner moved.
  assertTrue(TargetFrames.__ev.__events.PLAYER_TARGET_CHANGED ~= nil,
    "the module must hear the one event that reports the player changing target")
  for _, unit in ipairs(NS.Units.LIST) do
    local btn = buttons[unit]
    assertTrue(not (btn.__events and btn.__events.PLAYER_TARGET_CHANGED),
      unit .. "'s button must not carry the unfiltered event")
    assertTrue(btn.__unitEvents.UNIT_TARGET == nil
      or btn.__unitEvents.UNIT_TARGET[1] == unit,
      unit .. "'s per-owner UNIT_TARGET registration is unchanged")
  end
  drain()
end)

test("targetframes: PLAYER_TARGET_CHANGED repaints the player's target button", function()
  prep()
  -- Put back the value found, not false: Include yourself defaults ON, and a false left behind
  -- stood the player's pet button down for whichever suite ran next in the same shard (--jobs).
  local includeBefore = NS.db.profile.general.includePlayer
  NS.db.profile.general.includePlayer = true
  NS.PublishVisibility()
  -- The whole point: the paint has to happen on THIS event, because no UNIT_TARGET is coming.
  --
  -- Driven through the mock's DISPATCHER, not by firing the button's OnEvent directly. `__fire`
  -- calls the handler whatever the frame is registered for, so a case written that way passes
  -- without the registration it exists to prove -- which is exactly what this one did before it
  -- was rewritten.
  mocks.__units.target = { name = "Boar", reaction = 2, health = 50, healthMax = 100, pct = 50 }
  mocks.__fireEvent("PLAYER_TARGET_CHANGED")
  mocks.__runStateDrivers()
  assertEqual(buttons.player.text.__text, "Boar",
    "the player's target frame must show what the player is targeting")
  mocks.__units.target = nil
  NS.db.profile.general.includePlayer = includeBefore
  NS.PublishVisibility()
  drain()
end)

test("targetframes: suspended, no events, no ticker, every driver unregistered", function()
  prep()
  target("party1", { name = "Boar", reaction = 2 })
  NS.lifecycle:Hold("perf")
  assertTrue(next(buttons.party1.__unitEvents) == nil)
  assertFalse(TargetFrames.TickerRunning())
  -- Unregistered, not replaced with "hide" (slash-commands-§7); the release re-installs it.
  assertEqual(buttons.party1.__drivers.visibility, nil)
  NS.lifecycle:Release("perf")
  assertEqual(buttons.party1.__unitEvents.UNIT_TARGET[1], "party1")
  assertEqual(buttons.party1.__drivers.visibility, "[@party1target,exists] show; hide")
  mocks.__units.party1target = nil
  drain()
end)

-- THE BLANK RED FRAME (owner-reported, 2026-09-18). Someone joins the party already targeting a
-- friendly NPC: the layout repaint lands before the client has streamed that target, so the name is
-- nil and the unknown reaction reads as hostile. No UNIT_TARGET follows (the owner never changed
-- target), and unit events are not dispatched for a compound token -- so without a retry the frame
-- stayed blank and red for good.
test("targetframes: a target that had not resolved at paint time is repainted by the ticker", function()
  prep()
  drain()
  local cfg = NS.db.profile.target
  local btn = buttons.party2
  mocks.__units.party2target = { exists = true, health = 50, healthMax = 100 }   -- not streamed yet
  NS.bus:SendMessage(NS.MSG.LAYOUT)   -- the new member's frame arrives
  mocks.__runStateDrivers()
  assertEqual(btn.text.__text, "", "nothing to paint yet")
  assertEqual(btn.bar.__color[1], cfg.hostileColor.r, "and the unknown reaction reads as hostile")
  assertTrue(TargetFrames.TickerRunning())

  mocks.__units.party2target.name, mocks.__units.party2target.reaction = "Ceera", 5
  mocks.__fireTimers()
  assertEqual(btn.text.__text, "Ceera", "the tick painted the name once it resolved")
  assertEqual(btn.bar.__color[1], cfg.friendlyColor.r, "and the friendly color")
  mocks.__units.party2target = nil
  drain()
end)

test("targetframes: with Update health off, the ticker runs only until a pending target resolves",
  function()
  prep()
  drain()
  NS.SetByPath("general.updateHealth", false)
  mocks.__units.party2target = { exists = true }
  buttons.party2:__fire("OnEvent", "UNIT_TARGET", "party2")
  mocks.__runStateDrivers()
  assertTrue(TargetFrames.TickerRunning(), "a pending button keeps the ticker alive")
  mocks.__units.party2target.name = "Ceera"
  mocks.__fireTimers()
  assertEqual(buttons.party2.text.__text, "Ceera")
  assertFalse(TargetFrames.TickerRunning(), "resolved, and nothing else to refresh: the ticker stops")
  NS.SetByPath("general.updateHealth", true)
  mocks.__units.party2target = nil
  drain()
end)

-- The marker was a region of the bar, and every child frame of the bar -- the border included --
-- draws above the bar's own regions, so the border's edge cut across the marker (owner-reported).
test("targetframes: the marker draws above the border", function()
  local btn = buttons.party1
  assertTrue(btn.overlay.__parent == btn.border, "the overlay frame rides the border")
  assertTrue(btn.overlay:GetFrameLevel() > btn.border:GetFrameLevel(),
    "the marker's overlay must stack above the border frame")
end)

-- SESSION-LONG REGISTRATIONS (review F-017). The two module-level events are the feature's, so they
-- follow the feature's own syncEvents answer -- on and in a party -- exactly as the per-owner
-- UNIT_TARGET registrations do. Read from the live registration set, not from a handler's early
-- return: an early return is a draw gate, and it still pays the dispatch on every event.
local MODULE_EVENTS = { "PLAYER_TARGET_CHANGED", "RAID_TARGET_UPDATE" }

local function moduleHolds(event)
  for _, r in ipairs(mocks.__registrations()) do
    if r.target == TargetFrames.__ev and r.kind == "event" and r.event == event then return true end
  end
  return false
end

local function party(on)
  mocks.__context.inGroup = on
  NS.addon:OnRosterUpdate()
end

test("targetframes: the module's own events are held only while the feature is on and in a party",
  function()
  -- red under: register them at file load
  prep()
  party(true)
  for _, e in ipairs(MODULE_EVENTS) do assertTrue(moduleHolds(e), e .. " held in a party, feature on") end
  NS.SetByPath("target.enabled", false)
  for _, e in ipairs(MODULE_EVENTS) do assertFalse(moduleHolds(e), e .. " dropped with the feature off") end
  NS.SetByPath("target.enabled", true)
  party(false)
  for _, e in ipairs(MODULE_EVENTS) do assertFalse(moduleHolds(e), e .. " dropped solo") end
  party(true)
  for _, e in ipairs(MODULE_EVENTS) do assertTrue(moduleHolds(e), e .. " back in a party") end
  drain()
end)

test("targetframes: the debug line's UnitName is not evaluated with debug off", function()
  -- red under: build the NS.Debug argument unconditionally
  prep()
  party(true)
  local base, calls = mocks.UnitName, 0
  mocks.UnitName = function(u) calls = calls + 1; return base(u) end
  local was = NS.State.debug
  local function count(debugOn)
    NS.State.debug = debugOn
    calls = 0
    target("party1", { name = "Boar", reaction = 2 })
    return calls
  end
  local off, on = count(false), count(true)
  NS.State.debug = was
  mocks.UnitName = base
  assertEqual(off, on - 1, "debug off skips exactly the debug argument's UnitName")
  mocks.__units.party1target = nil
  drain()
end)

-- ── PFE#7: the target of target (modules/TargetOfTarget.lua) ──────────────────────────────────────
--
-- PFE-7 also drew harmful auras beside the bar; the owner removed them (ruling 2026-12-14, PFE-7b):
-- "i dont want auras to show at all". The target of target stays.

local TOT_LEAD = "\194\187 "

-- Runs `body` and puts the target of target's settings and units back after it.
local function withToT(body)
  local ok, err = pcall(body)
  for _, key in ipairs({ "showToT", "totPoint" }) do
    NS.SetByPath("target." .. key, NS.defaults.profile.target[key])
  end
  mocks.__units.party1target, mocks.__units.party1targettarget = nil, nil
  drain()
  if not ok then error(err, 0) end
end

test("targetframes: no auras at all (PFE-7b): no setting, no icon, no aura read", function()
  -- red under: PFE-7's aura row still built, its defaults, rows or Compat readers still there, or a
  -- stored Show harmful auras still reading the client's auras.
  local D = NS.defaults.profile.target
  for _, key in ipairs({ "showAuras", "auraDispellable", "auraCount", "auraSize", "auraPoint" }) do
    assertEqual(D[key], nil, key .. " has no default")
    assertEqual(NS.FindSchemaRow("target." .. key), nil, key .. " has no settings row")
  end
  assertEqual(NS.TargetAuras, nil, "no aura module")
  assertEqual(NS.Compat.AurasSecret, nil, "no aura secrecy probe")
  assertEqual(NS.Compat.AuraAt, nil, "no aura reader")
  for _, unit in ipairs(NS.Units.LIST) do
    assertEqual(buttons[unit].auras, nil, unit .. " carries no aura icons")
    assertEqual(buttons[unit].auraHolder, nil, unit .. " carries no aura holder")
  end
  prep()
  local reads = 0
  mocks.C_UnitAuras = { GetAuraDataByIndex = function() reads = reads + 1 return { icon = "a" } end }
  mocks.C_Secrets = { ShouldAurasBeSecret = function() reads = reads + 1 return false end }
  rawset(NS.db.profile.target, "showAuras", true)   -- a key a branch build stored
  local ok, err = pcall(function()
    target("party1", { name = "Boar", reaction = 2 })
    mocks.__fireTimers()
  end)
  rawset(NS.db.profile.target, "showAuras", nil)
  mocks.C_UnitAuras, mocks.C_Secrets = nil, nil
  mocks.__units.party1target = nil
  drain()
  if not ok then error(err, 0) end
  assertEqual(reads, 0, "nothing asks the client for auras")
end)

test("targetframes: the target of target is off by default", function()
  assertEqual(NS.defaults.profile.target.showToT, false)
  assertEqual(NS.defaults.profile.target.totPoint, "BOTTOM")
  prep()
  withToT(function()
    mocks.__units.party1targettarget = { name = "Tank", isPlayer = true, class = "HUNTER" }
    target("party1", { name = "Boar", reaction = 2 })
    assertEqual(buttons.party1.text3.__text, "")
  end)
end)

test("targetframes: the ticker runs for the target of target on the compound token", function()
  -- red under: tickerWanted ignoring it with Update health off (no name event for partyNtargettarget).
  prep()
  drain()
  NS.SetByPath("general.updateHealth", false)
  local ok, err = pcall(withToT, function()
    target("party1", { name = "Boar", reaction = 2 })
    assertFalse(TargetFrames.TickerRunning(), "nothing to refresh")
    NS.SetByPath("target.showToT", true)
    assertTrue(TargetFrames.TickerRunning(), "the target of target keeps it running")
    mocks.__units.party1targettarget = { name = "Boar" }
    mocks.__fireTimers()
    assertEqual(buttons.party1.text3.__text, TOT_LEAD .. "Boar", "picked up by the tick")
  end)
  NS.SetByPath("general.updateHealth", true)
  if not ok then error(err, 0) end
end)

test("targetframes: the target of target is a line of its own, in its class color when plain", function()
  prep()
  withToT(function()
    NS.SetByPath("target.showToT", true)
    mocks.__units.party1targettarget = { name = "Tank", isPlayer = true, class = "HUNTER" }
    target("party1", { name = "Boar", reaction = 2 })
    assertEqual(buttons.party1.totToken, "party1targettarget")
    assertEqual(buttons.player.totToken, "targettarget")
    assertEqual(buttons.party1.text3.__text, TOT_LEAD .. "|cffabd473Tank|r")
    mocks.__units.party1targettarget = { name = "Boar" }
    mocks.__fireTimers()
    assertEqual(buttons.party1.text3.__text, TOT_LEAD .. "Boar", "an NPC: uncolored, and refreshed by the tick")
    mocks.__units.party1targettarget = { exists = false }
    mocks.__fireTimers()
    assertEqual(buttons.party1.text3.__text, "", "no one")
    NS.SetByPath("target.showToT", false)
    assertEqual(buttons.party1.text3.__text, "")
  end)
end)

test("targetframes: a secret target-of-target name goes straight to SetFormattedText", function()
  -- red under: concatenating or comparing the name in Lua (the kit's secret traps both).
  prep()
  local restore = T.installSecretValue(mocks)
  local SECRET = T.secret("Tank")
  local line = buttons.party1.text3
  local got
  local real = rawget(line, "SetFormattedText")
  rawset(line, "SetFormattedText", function(_, fmt, ...) got = { fmt, ... } end)
  local ok, err = pcall(withToT, function()
    NS.SetByPath("target.showToT", true)
    mocks.__units.party1targettarget = { name = SECRET }
    target("party1", { name = "Boar", reaction = 2 })
    assertEqual(got[1], "%s%s")
    assertTrue(rawequal(got[3], SECRET), "untouched")
  end)
  rawset(line, "SetFormattedText", real)
  restore()
  if not ok then error(err, 0) end
end)

test("targetframes: the target of target is laid out from the settings", function()
  prep()
  local btn = buttons.party1
  withToT(function()
    NS.SetByPath("target.totPoint", "TOP")
    assertEqual(btn.text3.__lastPoint, "BOTTOMRIGHT", "above the bar")
    NS.SetByPath("target.totPoint", "BOTTOM")
    assertEqual(btn.text3.__lastPoint, "TOPRIGHT", "below the bar")
  end)
end)

test("targetframes: preview draws a sample target of target", function()
  prep()
  local Sim = mocks.LibStub("LibKa0s-Sim-1.0")
  local person = Sim.Sample()[2]
  local who = person.surname ~= nil and person.fullName or person.name
  local ok, err = pcall(withToT, function()
    NS.SetByPath("target.showToT", true)
    NS.State.preview = true
    NS.PublishVisibility()
    assertTrue(buttons.party1.text3.__text:find(who, 1, true) ~= nil, "the sample's name")
  end)
  NS.State.preview = false
  NS.PublishVisibility()
  if not ok then error(err, 0) end
end)

test("targetframes: the preview's target of target is in the sample's class color, goes with the setting off, and reads Preview target of target without the library", function()
  -- red under: a literal person in the fallback, or the class hex dropped from PaintPreview (TS-4,
  -- docs/test-sim/2026-12-14/). The sample is the library's second protagonist, in the client's
  -- name shape (the first name and surname on WoW Forever, forever-quirks-§4).
  prep()
  local LEAD = "\194\187 "
  local person = mocks.LibStub("LibKa0s-Sim-1.0").Sample()[2]
  local who = person.surname ~= nil and person.fullName or person.name
  local hex = NS.Element.ClassHex(person.classFile)
  assertTrue(hex ~= nil, "the mock colors the second protagonist's class")
  local realLibStub = mocks.LibStub
  local ok, err = pcall(withToT, function()
    NS.SetByPath("target.showToT", true)
    NS.State.preview = true
    NS.PublishVisibility()
    assertEqual(buttons.party1.text3.__text, LEAD .. "|c" .. hex .. who .. "|r", "the sample, in its class color")
    NS.SetByPath("target.showToT", false)
    assertEqual(buttons.party1.text3.__text, "", "Show target of target off: no line")
    NS.SetByPath("target.showToT", true)
    mocks.LibStub = setmetatable({}, {
      __index = realLibStub,
      __call = function(_, name, silent)
        if name == "LibKa0s-Sim-1.0" then return nil end
        return realLibStub(name, silent)
      end,
    })
    NS.PublishVisibility()
    assertEqual(buttons.party1.text3.__text, LEAD .. "Preview target of target",
      "no library: the unnamed label, uncolored")
  end)
  mocks.LibStub = realLibStub
  NS.State.preview = false
  NS.PublishVisibility()
  if not ok then error(err, 0) end
end)
