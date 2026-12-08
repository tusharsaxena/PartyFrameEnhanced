-- tests/test_petframes.lua — modules/PetFrames.lua: the secure pet buttons, their events on owner and
-- pet tokens, painting, the owner's class color, and suspend.

local T = _G.PFE_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse
local NS, mocks = T.NS, T.mocks
local buttons = NS.PetFrames.__buttons

-- Free placement, feature and addon on — written straight into the profile (an earlier suite's
-- profile reset may have undone them), then republished so every button re-decides.
local function prep()
  local cfg = NS.db.profile.pet
  cfg.anchorMode, cfg.enabled = "free", true
  NS.db.profile.enabled, NS.db.profile.visibility = true, "always"
  NS.PublishVisibility()
end

test("petframes: each button acts on its owner's pet token", function()
  prep()
  assertEqual(buttons.player:GetAttribute("unit"), "pet")
  assertEqual(buttons.party3:GetAttribute("unit"), "partypet3")
  assertEqual(buttons.party3.__drivers.visibility, "[@partypet3,exists] show; hide")
end)

test("petframes: click to target unticked and re-ticked in combat stays on after combat", function()
  -- red under: compare against btn.__clicks
  prep()
  mocks.InCombatLockdown = function() return true end
  NS.SetByPath("pet.clickToTarget", false)
  NS.SetByPath("pet.clickToTarget", true)
  mocks.InCombatLockdown = function() return false end
  NS.addon:OnLeaveCombat()
  assertEqual(buttons.party1:GetAttribute("*type1"), "target")
  assertEqual(buttons.party1.__clicks, true)
end)

test("petframes: UNIT_PET listens on the owner, the health events on the pet token", function()
  local ev = buttons.party2.__unitEvents
  assertEqual(ev.UNIT_PET[1], "party2")
  assertEqual(ev.UNIT_HEALTH[1], "partypet2")
  assertEqual(ev.UNIT_MAXHEALTH[1], "partypet2")
  assertEqual(ev.UNIT_NAME_UPDATE[1], "partypet2")
end)

test("petframes: a new pet paints fully; a health event repaints health only", function()
  prep()
  mocks.__units.partypet1 = { name = "Wolf", health = 40, healthMax = 80 }
  local btn = buttons.party1
  btn:__fire("OnEvent", "UNIT_PET", "party1")
  assertEqual(btn.text.__text, "Wolf")
  assertEqual(btn.bar.__value, 40)
  mocks.__units.partypet1.health = 10
  mocks.__units.partypet1.name = "Renamed"
  btn:__fire("OnEvent", "UNIT_HEALTH", "partypet1")
  assertEqual(btn.bar.__value, 10)
  assertEqual(btn.text.__text, "Wolf", "a health event does not repaint the name")
  btn:__fire("OnEvent", "UNIT_NAME_UPDATE", "partypet1")
  assertEqual(btn.text.__text, "Renamed")
  mocks.__units.partypet1 = nil
end)

test("petframes: Use class color takes the OWNER's class", function()
  prep()
  mocks.__classByUnit.party1 = "WARRIOR"
  NS.SetByPath("pet.useClassColorBar", true)
  mocks.__units.partypet1 = { name = "Wolf", class = "MAGE" }
  buttons.party1:__fire("OnEvent", "UNIT_PET", "party1")
  assertEqual(buttons.party1.bar.__color[1], mocks.RAID_CLASS_COLORS.WARRIOR.r,
    "the owner's class, not the pet's")
  NS.SetByPath("pet.useClassColorBar", false)
  mocks.__classByUnit.party1 = nil
  mocks.__units.partypet1 = nil
end)

test("petframes: Update health off drops the health events and draws the bar full", function()
  prep()
  local btn = buttons.party2
  NS.SetByPath("general.updateHealth", false)
  assertTrue(btn.__unitEvents.UNIT_HEALTH == nil, "no UNIT_HEALTH")
  assertTrue(btn.__unitEvents.UNIT_MAXHEALTH == nil, "no UNIT_MAXHEALTH")
  assertEqual(btn.__unitEvents.UNIT_PET[1], "party2", "the owner event stays")
  assertEqual(btn.__unitEvents.UNIT_NAME_UPDATE[1], "partypet2", "and the name event")
  mocks.__units.partypet2 = { name = "Cat", health = 10, healthMax = 80 }
  btn:__fire("OnEvent", "UNIT_PET", "party2")
  assertEqual(btn.bar.__max, 1)
  assertEqual(btn.bar.__value, 1, "a full bar")
  NS.SetByPath("general.updateHealth", true)
  assertEqual(btn.__unitEvents.UNIT_HEALTH[1], "partypet2", "back on, re-registered")
  assertEqual(btn.bar.__value, 10, "and the real health is painted")
  mocks.__units.partypet2 = nil
end)

test("petframes: suspended, events come off and every driver is unregistered", function()
  prep()
  NS.lifecycle:Hold("perf")
  assertTrue(next(buttons.party1.__unitEvents) == nil)
  -- Unregistered, not replaced with "hide" (slash-commands-§7); the release re-installs it.
  assertEqual(buttons.party1.__drivers.visibility, nil)
  NS.lifecycle:Release("perf")
  assertEqual(buttons.party1.__unitEvents.UNIT_PET[1], "party1")
  assertEqual(buttons.party1.__drivers.visibility, "[@partypet1,exists] show; hide")
end)

test("petframes: a new pet paints its raid marker; RAID_TARGET_UPDATE repaints it", function()
  prep()
  mocks.__units.partypet1 = { name = "Wolf", health = 40, healthMax = 80, marker = 3 }
  local btn = buttons.party1
  btn:__fire("OnEvent", "UNIT_PET", "party1")
  assertEqual(btn.marker.__marker, 3)
  assertTrue(btn.marker:IsShown())
  -- Driven through the dispatcher: the proof is the module's registration, not the handler.
  mocks.__units.partypet1.marker = 8
  mocks.__fireEvent("RAID_TARGET_UPDATE")
  assertEqual(btn.marker.__marker, 8, "a marker change repaints without a UNIT_PET")
  mocks.__units.partypet1.marker = nil
  mocks.__fireEvent("RAID_TARGET_UPDATE")
  assertFalse(btn.marker:IsShown(), "a cleared marker hides")
  NS.SetByPath("pet.showMarker", false)
  mocks.__units.partypet1.marker = 3
  btn:__fire("OnEvent", "UNIT_PET", "party1")
  assertFalse(btn.marker:IsShown(), "Show raid marker off hides it")
  NS.SetByPath("pet.showMarker", true)
  mocks.__units.partypet1 = nil
end)

test("petframes: the marker sits on its configured point of the bar, nudged by its offsets", function()
  prep()
  local btn = buttons.party1
  local orig, got = btn.marker.SetPoint, nil
  rawset(btn.marker, "SetPoint", function(_, ...) got = { ... } end)
  NS.SetByPath("pet.markerPoint", "RIGHT")
  NS.SetByPath("pet.markerOffsetX", -4)
  NS.SetByPath("pet.markerOffsetY", 2)
  assertEqual(got[1], "CENTER")
  assertTrue(got[2] == btn.bar, "relative to the bar")
  assertEqual(got[3], "RIGHT")
  assertEqual(got[4], -4 * (NS.GetSetting("scale") or 1))
  assertEqual(got[5], 2 * (NS.GetSetting("scale") or 1))
  rawset(btn.marker, "SetPoint", orig)
  for _, key in ipairs({ "markerPoint", "markerOffsetX", "markerOffsetY" }) do
    NS.SetByPath("pet." .. key, NS.defaults.profile.pet[key])
  end
end)

-- The marker was a region of the bar, and every child frame of the bar -- the border included --
-- draws above the bar's own regions, so the border's edge cut across the marker (owner-reported).
test("petframes: the marker draws above the border", function()
  local btn = buttons.party1
  assertTrue(btn.overlay.__parent == btn.border, "the overlay frame rides the border")
  assertTrue(btn.overlay:GetFrameLevel() > btn.border:GetFrameLevel(),
    "the marker's overlay must stack above the border frame")
end)

-- SESSION-LONG REGISTRATIONS (review F-017): RAID_TARGET_UPDATE follows the feature's syncEvents
-- answer -- on and in a party -- like the per-button events, read from the live registration set.
local function moduleHolds(event)
  for _, r in ipairs(mocks.__registrations()) do
    if r.target == NS.PetFrames.__ev and r.kind == "event" and r.event == event then return true end
  end
  return false
end

local function party(on)
  mocks.__context.inGroup = on
  NS.addon:OnRosterUpdate()
end

test("petframes: RAID_TARGET_UPDATE is held only while the feature is on and in a party", function()
  -- red under: register it at file load
  prep()
  party(true)
  assertTrue(moduleHolds("RAID_TARGET_UPDATE"), "held in a party, feature on")
  NS.SetByPath("pet.enabled", false)
  assertFalse(moduleHolds("RAID_TARGET_UPDATE"), "dropped with the feature off")
  NS.SetByPath("pet.enabled", true)
  party(false)
  assertFalse(moduleHolds("RAID_TARGET_UPDATE"), "dropped solo")
  party(true)
  assertTrue(moduleHolds("RAID_TARGET_UPDATE"), "back in a party")
end)

-- ── the unlock preview's placeholder (TS-5 of docs/test-sim/2026-12-09/) ─────────────────────

local function previewOn(on)
  NS.State.preview = on
  NS.PublishVisibility()
end

test("petframes: preview shows every allowed button with placeholder content", function()
  -- red under: paintPreview passing 65 for the pet, or a label other than "Preview pet"
  prep()
  previewOn(true)
  local btn = buttons.party1
  assertEqual(btn.__drivers.visibility, "show")
  assertEqual(btn.text.__text, "Preview pet")
  assertEqual(btn.bar.__value, 80, "the pet placeholder sits at 80%")
  assertEqual(btn.text2.__text, "", "Show health percent is off by default")
  NS.SetByPath("pet.showPercent", true)
  assertEqual(btn.text2.__text, "80%")
  NS.SetByPath("pet.showPercent", NS.defaults.profile.pet.showPercent)
  assertEqual(btn.text2.__text, "", "off again, the percent clears")
  NS.SetByPath("pet.showPercent", true)
  NS.SetByPath("general.updateHealth", false)
  assertEqual(btn.bar.__value, 100, "Update health off draws the placeholder full")
  assertEqual(btn.text2.__text, "", "and with no percent")
  NS.SetByPath("general.updateHealth", true)
  NS.SetByPath("pet.showPercent", NS.defaults.profile.pet.showPercent)
  previewOn(false)
  assertEqual(btn.__drivers.visibility, "[@partypet1,exists] show; hide")
end)

test("preview: the pet placeholders carry the skull, and none with Show raid marker off", function()
  -- red under: dropping SetRaidTargetIconTexture from the pet's paintPreview
  prep()
  previewOn(true)
  assertTrue(buttons.party1.__allowed, "party1 previews")
  for _, unit in ipairs(NS.Units.LIST) do
    if buttons[unit].__allowed then
      assertEqual(buttons[unit].marker.__marker, 8, unit .. ": the skull")
      assertTrue(buttons[unit].marker:IsShown(), unit .. ": shown")
    end
  end
  NS.SetByPath("pet.showMarker", false)
  for _, unit in ipairs(NS.Units.LIST) do
    assertFalse(buttons[unit].marker:IsShown(), unit .. ": hidden with Show raid marker off")
  end
  NS.SetByPath("pet.showMarker", true)
  previewOn(false)
end)

-- ── the combat path on the kit's secret simulator (TS-7 of docs/test-sim/2026-12-09/) ────────

test("petframes: a secret pet name and health go to the widgets untouched", function()
  -- red under: a truth test or a concatenation of the pet name in paintAll or logPet. The
  -- simulator raises on concatenation, indexing, calling, arithmetic and a secret-to-secret
  -- comparison; a truth test it cannot trap, so the console line is asserted to carry the
  -- stringified form, which only NS.SafeToString produces.
  prep()
  local Kit = T.Kit
  local name, health, healthMax = Kit.secret("Wolf"), Kit.secret(40), Kit.secret(80)
  local savedMock = mocks.issecretvalue
  mocks.issecretvalue = nil   -- the loader's environment reaches the global only through a nil mock
  local restore = Kit.installSecretValue()
  local wasDebug = NS.State.debug
  NS.State.debug = true
  NS.DebugForget("Pet:party1")
  mocks.__units.partypet1 = { name = name, health = health, healthMax = healthMax }
  local btn = buttons.party1
  local ok, err = pcall(function()
    local lines = T.console(function() btn:__fire("OnEvent", "UNIT_PET", "party1") end)
    assertTrue(rawequal(btn.text.__text, name), "the secret name goes to SetText untouched")
    assertTrue(rawequal(btn.bar.__value, health), "the secret health goes to SetValue untouched")
    assertTrue(rawequal(btn.bar.__max, healthMax), "and the secret maximum to SetMinMaxValues")
    local found = false
    for _, line in ipairs(lines) do
      if tostring(line):find("party1 pet: <secret>", 1, true) then found = true end
    end
    assertTrue(found, "logPet writes the stringified form, never the name")
  end)
  NS.State.debug = wasDebug
  restore()
  mocks.issecretvalue = savedMock
  mocks.__units.partypet1 = nil
  if not ok then error(err, 0) end
end)
