-- tests/test_unitstyle.lua — per-unit style overrides (PFE#5): the resolver (core/UnitStyle.lua), the
-- panel's per-unit reads and writes (settings/OptionsSetup.lua's descriptor, settings/Schema.lua's
-- resolveRoot), the feature pages' banner, "Same as others" and Defaults (settings/ElementRows.lua),
-- and every feature painting each unit through its own style.

local T = _G.PFE_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse
local NS = T.NS
local US = NS.UnitStyle
local ElementRows = NS.ElementRows

-- Every case leaves the profile and the panel's subject as it found them: no override stored, every
-- page on All units.
local function clean()
  for section in pairs(US.SECTIONS) do
    US.ClearAll(section)
    US.SetEditing(section, nil)
    NS.AnnounceSection(section)
  end
end

local function guarded(fn)
  local ok, err = pcall(fn)
  clean()
  if not ok then error(err, 0) end
end

-- A write as the panel makes it: through the descriptor's routing, the edited unit as the id.
local function panelSet(path, value)
  NS.SetByPath(path, value, US.EditingFor(path))
end

test("unitstyle: a unit with no style of its own draws the section itself", function()
  guarded(function()
    for section in pairs(US.SECTIONS) do
      for _, unit in ipairs(NS.Units.LIST) do
        assertTrue(US.For(section, unit) == NS.db.profile[section], section .. " " .. unit)
      end
    end
  end)
end)

test("unitstyle: a unit's override wins, every other key reads through to the base", function()
  guarded(function()
    US.SetEditing("castbar", "party2")
    panelSet("castbar.fontSize", 17)
    local base = NS.db.profile.castbar
    assertEqual(base.units.party2.fontSize, 17, "stored sparsely under the unit")
    assertTrue(base.fontSize ~= 17, "the base is untouched")
    local view = US.For("castbar", "party2")
    assertEqual(view.fontSize, 17)
    assertEqual(view.showName, base.showName, "a key the unit does not override is the base's")
    assertTrue(US.For("castbar", "party1") == base, "another unit draws the base")
    assertTrue(US.For("castbar", "party2") == view, "the view is kept, not rebuilt")
    assertFalse(pcall(function() view.fontSize = 3 end), "the view is read-only")
    -- A later change to the base still reaches the unit for the keys it does not override.
    US.SetEditing("castbar", nil)
    panelSet("castbar.showName", not base.showName)
    assertEqual(view.showName, base.showName)
    panelSet("castbar.showName", NS.defaults.profile.castbar.showName)
  end)
end)

test("unitstyle: the panel reads the edited unit's value, the CLI path reads the base", function()
  guarded(function()
    US.SetEditing("target", "party3")
    panelSet("target.showName", false)
    assertEqual(NS.GetSetting("target.showName", US.EditingFor("target.showName")), false)
    assertEqual(NS.GetSetting("target.showName"), true, "no id: the base")
    assertEqual(ElementRows.PanelGet("target.showName"), false, "a page's disabledIf reads the unit")
  end)
end)

test("unitstyle: only style rows are per-unit; the General and Size and position rows edit the base", function()
  guarded(function()
    for _, path in ipairs({ "castbar.enabled", "castbar.fadeOut", "castbar.width", "castbar.anchorMode",
                            "target.clickToTarget", "pet.offsetX" }) do
      local row = NS.FindSchemaRow(path)
      assertTrue(row ~= nil and not row.perUnit, path .. " is one setting per feature")
    end
    for _, path in ipairs({ "castbar.barColor", "castbar.showIcon", "castbar.fontSize", "castbar.borderShow",
                            "castbar.channelColor", "target.showMarker", "target.totPoint",
                            "target.hostileColor", "pet.bgColor", "pet.fontColorFromSkin" }) do
      local row = NS.FindSchemaRow(path)
      assertTrue(row ~= nil and row.perUnit == true, path .. " is per-unit")
    end
    US.SetEditing("castbar", "party1")
    assertEqual(US.EditingFor("castbar.width"), nil, "a layout row is never routed to a unit")
    panelSet("castbar.width", 150)
    assertEqual(NS.db.profile.castbar.width, 150, "it lands on the base")
    assertFalse(US.HasOverrides("castbar", "party1"))
    NS.SetByPath("castbar.width", NS.defaults.profile.castbar.width)
  end)
end)

test("unitstyle: a page editing one unit draws its per-unit rows alone; a reset reaches every row", function()
  guarded(function()
    local all, unitRows = NS.SchemaForPage("castbar"), NS.SchemaForPage("castbar", "party1")
    assertTrue(#unitRows > 0 and #unitRows < #all)
    for _, row in ipairs(unitRows) do assertTrue(row.perUnit, row.path) end
    local groups = {}
    for _, row in ipairs(unitRows) do groups[row.group] = true end
    assertFalse(groups[NS.L["General"]] or false, "no General tab while one unit is edited")
    assertFalse(groups[NS.L["Size and position"]] or false, "no Size and position tab either")
  end)
end)

test("unitstyle: Same as others drops the unit's style and repaints its bar", function()
  guarded(function()
    local bars = NS.CastBars.__bars
    NS.db.profile.castbar.anchorMode = "free"
    NS.State.preview = true
    NS.PublishVisibility()
    local ok, err = pcall(function()
      US.SetEditing("castbar", "party1")
      panelSet("castbar.showTime", false)
      assertEqual(bars.party1.text2.__text, "", "party1's own style: no time")
      assertEqual(bars.party3.text2.__text, "1.2", "party3 keeps the shared style")
      ElementRows.SameAsOthers("castbar", "party1")
      assertFalse(US.HasOverrides("castbar", "party1"))
      assertEqual(NS.db.profile.castbar.units, nil, "no empty table left behind")
      assertEqual(bars.party1.text2.__text, "1.2", "back on the shared style, repainted")
    end)
    NS.State.preview = false
    NS.PublishVisibility()
    if not ok then error(err, 0) end
  end)
end)

test("unitstyle: a target frame and a pet frame paint each unit with its own style", function()
  guarded(function()
    local targets, pets = NS.TargetFrames.__buttons, NS.PetFrames.__buttons
    NS.db.profile.target.anchorMode, NS.db.profile.pet.anchorMode = "free", "free"
    NS.State.preview = true
    NS.PublishVisibility()
    local ok, err = pcall(function()
      US.SetEditing("target", "party2")
      panelSet("target.showName", false)
      US.SetEditing("pet", "party1")
      panelSet("pet.showName", false)
      assertEqual(targets.party2.text.__text, "", "party2's target: its own style hides the name")
      assertTrue(targets.party1.text.__text ~= "", "party1's target keeps the name")
      assertEqual(pets.party1.text.__text, "", "party1's pet: its own style")
      assertTrue(pets.party2.text.__text ~= "", "party2's pet keeps the name")
    end)
    NS.State.preview = false
    NS.PublishVisibility()
    if not ok then error(err, 0) end
  end)
end)

-- D-3 of docs/settings/2026-12-30/: the marker was always as tall as the bar.
test("unitstyle: the raid marker is the bar's height at 0, its own size otherwise, one unit's size its own", function()
  guarded(function()
    local d = NS.defaults.profile
    local spied = {}
    local ok, err = pcall(function()
      for section, buttons in pairs({ target = NS.TargetFrames.__buttons, pet = NS.PetFrames.__buttons }) do
        local got = {}
        for _, unit in ipairs({ "party1", "party2" }) do
          local marker = buttons[unit].marker
          spied[marker] = marker.SetSize
          rawset(marker, "SetSize", function(_, w, h) got[unit] = { w, h } end)
        end
        local function size(unit) return got[unit][1] end
        -- red under: a default or a 0 that draws anything but the size drawn before the setting.
        for _, h in ipairs({ 30, d[section].height }) do
          for _, scale in ipairs({ 1.5, 1 }) do
            NS.SetByPath(section .. ".height", h)
            NS.SetByPath("scale", scale)
            assertEqual(size("party1"), h * scale, ("%s: height %s at scale %s"):format(section, h, scale))
            assertEqual(got.party1[2], h * scale, section .. ": square")
          end
        end
        -- red under: markerSize left out of structureSignature (a write that moves nothing), or unscaled.
        NS.SetByPath(section .. ".markerSize", 32)
        assertEqual(size("party1"), 32, section)
        NS.SetByPath("scale", 1.5)
        assertEqual(size("party1"), 48, section .. ": 32 at Master scale 1.5")
        NS.SetByPath("scale", 1)
        US.SetEditing(section, "party2")
        panelSet(section .. ".markerSize", 50)
        assertEqual(size("party2"), 50, section .. ": party2's own size")
        assertEqual(size("party1"), 32, section .. ": party1 keeps the shared one")
        US.SetEditing(section, nil)
        NS.SetByPath(section .. ".markerSize", 0)
        assertEqual(size("party1"), d[section].height, section .. ": back to the bar's height")
      end
    end)
    for marker, orig in pairs(spied) do rawset(marker, "SetSize", orig) end
    NS.SetByPath("scale", d.scale)
    for _, section in ipairs({ "target", "pet" }) do
      NS.SetByPath(section .. ".height", d[section].height)
      NS.SetByPath(section .. ".markerSize", d[section].markerSize)
    end
    if not ok then error(err, 0) end
  end)
end)

test("unitstyle: the page's Defaults drops every unit's own style with the base rows", function()
  guarded(function()
    US.SetEditing("pet", "party1")
    panelSet("pet.fontSize", 15)
    US.SetEditing("pet", "player")
    panelSet("pet.fontSize", 16)
    ElementRows.RestoreDefaults("pet", nil)
    assertFalse(US.HasOverrides("pet", "party1"))
    assertFalse(US.HasOverrides("pet", "player"))
    assertEqual(NS.db.profile.pet.units, nil)
  end)
end)

test("unitstyle: the banner lists All units and each unit, marking a unit with its own style", function()
  guarded(function()
    local H = NS.Helpers
    local real, seen = H.PageBanner, nil
    H.PageBanner = function(_, spec) seen = spec end
    local ok, err = pcall(function()
      ElementRows.Banner({}, "target")
      assertEqual(seen.value, "all")
      assertEqual(seen.order[1], "all")
      assertEqual(#seen.order, 1 + #NS.Units.LIST)
      assertEqual(seen.acts, nil, "no Same as others on All units")
      US.SetEditing("target", "party4")
      panelSet("target.barAlpha", 0.5)
      ElementRows.Banner({}, "target")
      assertEqual(seen.value, "party4")
      assertEqual(seen.list.party4, NS.Units.LABEL.party4 .. " " .. NS.L["(own style)"])
      assertEqual(seen.list.party3, NS.Units.LABEL.party3)
      assertEqual(seen.acts[1].text, NS.L["Same as others"])
      seen.acts[1].onClick()
      assertFalse(US.HasOverrides("target", "party4"))
      seen.onSelect("all")
      assertEqual(US.Editing("target"), nil)
    end)
    H.PageBanner = real
    if not ok then error(err, 0) end
  end)
end)

test("unitstyle: a profile reset drops every unit's own style", function()
  guarded(function()
    US.SetEditing("castbar", "party1")
    panelSet("castbar.fontSize", 13)
    NS.ResetProfileCounted(NS.db)
    assertFalse(US.HasOverrides("castbar", "party1"))
  end)
end)
