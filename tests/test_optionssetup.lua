-- tests/test_optionssetup.lua — settings/OptionsSetup.lua as a FILE: the global reset's veto on both
-- builds, and the degraded stub's load-completing member set with its measured schema counts.

local T = _G.PFE_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse
local NS = T.NS

local loadDegraded = dofile("tests/degraded_env.lua")

-- Which rows a build's Reset All leaves untouched, as sorted paths. Probe rows make the case
-- non-vacuous: no shipping row is on the profiles page, and only the console row is session-only.
local function vetoedByResetAll(ns, restoreAll)
  local n = #ns.Schema
  table.insert(ns.Schema, { page = "profiles", path = "__probe.onProfilesPage", type = "bool" })
  table.insert(ns.Schema, { page = "general", path = "__probe.onGeneralPage", type = "bool" })
  table.insert(ns.Schema, { page = "general", path = "__probe.sessionOnly", type = "bool",
                            sessionOnly = true })
  local touched = {}
  local orig = ns.ApplyDefault
  ns.ApplyDefault = function(row) touched[row.path] = true end
  local ok, err = pcall(restoreAll)
  ns.ApplyDefault = orig
  local vetoed = {}
  for _, row in ipairs(ns.Schema) do
    if row.path:find("^__probe") and not touched[row.path] then vetoed[#vetoed + 1] = row.path end
  end
  for i = #ns.Schema, n + 1, -1 do ns.Schema[i] = nil end
  if not ok then error(err, 0) end
  table.sort(vetoed)
  return table.concat(vetoed, ",")
end

test("optionssetup: the live and degraded builds veto the same rows from Reset All", function()
  -- red under: a veto that spares only the profiles page, or one that vetoes the session rows too.
  local NS2 = loadDegraded()
  local live = vetoedByResetAll(NS, NS.Helpers.RestoreAllDefaults)
  local degraded = vetoedByResetAll(NS2, NS2.Helpers.RestoreAllDefaults)
  assertEqual(live, "__probe.onGeneralPage,__probe.onProfilesPage",
    "profile-backed rows are vetoed (the profile reset covers them); the session row is swept")
  assertEqual(degraded, live)
  T.mocks.__fireTimers()
end)

-- The degraded load's schema, measured. The composers are HOLLOW in the stub (options-ui-§1: the
-- no-copy MUST wins), so the gap between the two counts is exactly the composed rows, attributed here
-- composer by composer. A page file that raised at load would show up as a larger gap.
local COMPOSED = {
  MasterControls = 7,   -- settings/General.lua: the seven canonical rows -- six, plus the Minimap
                        -- button row the compose-minor-7 `minimapPath` seam emits (launcher-§3).
                        -- NOT eight: options-ui-§15 exempts this addon from Test mode, its unlocked
                        -- view being its preview.
  -- Each media group counts its `fromSkin` companion (skinning-§6; PF-03 of the 2026-10-29 rollout),
  -- and each block its color and shadow companions as extras (FS-PF-FLIP).
  CastBarsBar    = 7,   -- settings/CastBars.lua: BarGroup (Fill) 6, plus Show spark as its other extra
  CastBarsBg     = 3,   --   ColorPair (Background)
  CastBarsBorder = 7,   --   BorderGroup, with Show border
  CastBarsFont   = 9,   --   FontGroup
  TargetFrames   = 25,  -- settings/TargetFrames.lua: BarGroup 6, ColorPair 3, BorderGroup 7, FontGroup 9
  PetFrames      = 25,  -- settings/PetFrames.lua: the same four blocks
}

test("optionssetup: the degraded load registers every host-declared row; the gap is the composers'", function()
  local NS2 = loadDegraded()
  local composed = 0
  for _, n in pairs(COMPOSED) do composed = composed + n end
  assertEqual(#NS.Schema, 158, "the fully loaded schema")
  assertEqual(#NS2.Schema, 75, "the library-absent schema")
  assertEqual(#NS.Schema - #NS2.Schema, composed, "the gap is exactly the hollow composers' rows")
end)

-- A row's dimming as the library evaluates it: `disabledIf(row)`, absent meaning never dimmed.
local function rowsByPath(page)
  local out = {}
  for _, row in ipairs(NS.SchemaForPage(page)) do
    if row.path then out[row.path] = row end
  end
  return out
end

local function dimmed(rows, path)
  local cond = rows[path].disabledIf
  return cond ~= nil and cond(rows[path]) == true
end

test("optionssetup: every feature page has a Size and position tab that opens with Size", function()
  local L = NS.L
  for _, page in ipairs({ "castbar", "target", "pet" }) do
    local tab = {}
    for _, row in ipairs(NS.SchemaForPage(page)) do
      assertTrue(row.group ~= L["Position"], page .. ": no tab is still called Position")
      assertTrue(row.group ~= L["Size & Position"], page .. ": no tab is still called Size & Position")
      if row.group == L["Size and position"] then tab[#tab + 1] = row end
    end
    assertEqual(tab[1].path, page .. ".width", page .. ": Width opens the tab")
    assertEqual(tab[1].subgroup, L["Size"])
    assertEqual(tab[2].path, page .. ".height")
    assertEqual(tab[3].subgroup, L["Position"], page .. ": Position follows the size")
  end
end)

--- The labels a render of `page`'s Size and position tab draws, in order, with `page`'s anchor mode
--- set to `mode` first. Rendered through the library into a throwaway panel, the kit's AceGUI
--- recording every widget made.
local panelSeq = 0
local function positionLabels(page, mode)
  NS.SetByPath(page .. ".anchorMode", mode)
  T.mocks.__fireTimers()
  local rows = {}
  for _, row in ipairs(NS.SchemaForPage(page)) do
    if row.group == NS.L["Size and position"] then rows[#rows + 1] = row end
  end
  panelSeq = panelSeq + 1
  local ctx = NS.Helpers.CreatePanel("PFESwitchedProbe" .. panelSeq, "Probe", {})
  local ace = T.mocks.LibStub("AceGUI-3.0")
  local mark = #ace.__created
  NS.Helpers.RenderRows(ctx, rows)
  local out = {}
  for i = mark + 1, #ace.__created do
    local w = ace.__created[i]
    local label = w.labelText or (w.type == "Heading" and w.text) or nil
    if label then out[#out + 1] = label end
  end
  return table.concat(out, ","), ctx
end

test("optionssetup: Size and position draws only the placement block the anchor mode uses (shownWhen)", function()
  local L = NS.L
  for _, page in ipairs({ "castbar", "target", "pet" }) do
    local attachedDrawn = positionLabels(page, "attached")
    -- red under: the rows still gated by disabledIf (both blocks drawn, one dimmed), or a hidden
    -- block's heading drawn over nothing
    assertEqual(attachedDrawn, table.concat({ L["Size and position"], L["Size"], L["Width (px)"], L["Height (px)"], L["Position"],
      L["Anchor mode"], L["Match party frame width"], L["Attached to party frames"], L["Anchor point"],
      L["Party frame point"], L["X offset (px)"], L["Y offset (px)"] }, ","), page .. ": attached")
    local freeDrawn = positionLabels(page, "free")
    assertEqual(freeDrawn, table.concat({ L["Size and position"], L["Size"], L["Width (px)"], L["Height (px)"], L["Position"],
      L["Anchor mode"], L["Match party frame width"], L["Free placement"], L["Growth direction"],
      L["Spacing (px)"] }, ","), page .. ": free")
    NS.ApplyDefault(NS.FindSchemaRow(page .. ".anchorMode"))
    T.mocks.__fireTimers()
  end
end)

test("optionssetup: the hidden block stays in the schema and /pfe set still reaches it", function()
  NS.SetByPath("castbar.anchorMode", "attached")
  for _, path in ipairs({ "castbar.growth", "castbar.spacing", "castbar.point", "castbar.offsetX" }) do
    -- red under: a row removed from the schema rather than skipped by the flow engine (options-ui-§6)
    assertTrue(NS.FindSchemaRow(path) ~= nil, path .. " is still a schema row")
  end
  NS.SetByPath("castbar.spacing", 7)
  assertEqual(NS.GetSetting("castbar.spacing"), 7, "a hidden row is written as before")
  NS.ApplyDefault(NS.FindSchemaRow("castbar.spacing"))
  T.mocks.__fireTimers()
end)

test("optionssetup: Match party frame width dims in free placement, and Width with Match width", function()
  local rows = rowsByPath("castbar")
  NS.SetByPath("castbar.anchorMode", "attached")
  NS.SetByPath("castbar.matchWidth", false)
  for _, path in ipairs({ "castbar.matchWidth", "castbar.width", "castbar.height" }) do
    T.assertFalse(dimmed(rows, path), "attached: " .. path .. " is live")
  end
  NS.SetByPath("castbar.matchWidth", true)
  T.assertTrue(dimmed(rows, "castbar.width"), "the party frame sets the width, so Width is dimmed")
  NS.SetByPath("castbar.anchorMode", "free")
  -- Match width is in the selector's own Position block, so it is dimmed, never hidden (D-4).
  T.assertTrue(dimmed(rows, "castbar.matchWidth"), "free: Match party frame width is dimmed")
  T.assertFalse(dimmed(rows, "castbar.width"), "free placement always uses Width")
  for _, path in ipairs({ "castbar.point", "castbar.relativePoint", "castbar.offsetX", "castbar.offsetY",
                          "castbar.growth", "castbar.spacing" }) do
    -- red under: a switched row keeping its disabledIf as well (it would dim a row that is not drawn)
    assertEqual(rows[path].disabledIf, nil, path .. " carries shownWhen, not disabledIf")
  end
  NS.ApplyDefault(rows["castbar.anchorMode"])
  NS.ApplyDefault(rows["castbar.matchWidth"])
  T.mocks.__fireTimers()
end)

test("optionssetup: one Health updates subsection drives both features; health rows dim with it, marker rows with the marker", function()
  local L = NS.L
  local general, target, pet = rowsByPath("general"), rowsByPath("target"), rowsByPath("pet")
  T.assertEqual(general["general.updateHealth"].group, L["All elements"], "on the General page's All elements tab")
  T.assertEqual(general["general.updateHealth"].subgroup, L["Health updates"], "under its own heading")
  T.assertEqual(general["general.tickInterval"].group, L["All elements"])
  T.assertEqual(general["general.tickInterval"].subgroup, L["Health updates"])
  for _, path in ipairs({ "target.updateHealth", "target.tickInterval", "pet.updateHealth" }) do
    T.assertTrue(NS.FindSchemaRow(path) == nil, path .. " is gone: one shared setting, not one per page")
  end
  NS.SetByPath("general.updateHealth", false)
  T.assertTrue(dimmed(general, "general.tickInterval"))
  T.assertTrue(dimmed(target, "target.showPercent"))
  T.assertTrue(dimmed(pet, "pet.showPercent"))
  NS.SetByPath("general.updateHealth", true)
  T.assertFalse(dimmed(general, "general.tickInterval"))
  T.assertFalse(dimmed(pet, "pet.showPercent"))

  NS.SetByPath("target.showMarker", false)
  for _, path in ipairs({ "target.markerPoint", "target.markerOffsetX", "target.markerOffsetY" }) do
    T.assertTrue(dimmed(target, path), path .. " dims with the marker off")
  end
  NS.SetByPath("target.showMarker", true)
  T.assertFalse(dimmed(target, "target.markerPoint"))
  T.mocks.__fireTimers()
end)

test("optionssetup: the stub publishes every member a page file touches at load", function()
  local NS2 = loadDegraded()
  for _, name in ipairs({ "LSMValues", "ColorPair", "FontGroup", "BorderGroup", "BarGroup",
                          "MasterControls", "RestoreAllDefaults" }) do
    assertTrue(type(NS2.Helpers[name]) == "function", "stub member missing: " .. name)
  end
  assertEqual(NS2.Helpers.MASTER_GROUP, "Master controls")
  assertTrue(type(NS2.Helpers.LSMValues("statusbar")) == "function",
    "LSMValues answers a function, never a table frozen at load")
end)

test("optionssetup: Reset All resets the active profile only — the list and the active profile stay", function()
  -- options-ui-§12 Testing: prove the blast radius, not the mechanism.
  local db = NS.db
  local current = db:GetCurrentProfile()
  db:SetProfile("SecondProfile")
  db:SetProfile(current)
  local function profileList()
    local list = {}
    for _, name in ipairs(db:GetProfiles()) do list[#list + 1] = name end
    table.sort(list)
    return table.concat(list, ",")
  end
  local listBefore = profileList()
  NS.SetByPath("general.provider", "blizzard")
  NS.SetByPath("castbar.height", 30)
  NS.SetByPath("state.debugConsole", true)
  local profiles = 0
  local target = NS.NewBusTarget()
  target:RegisterMessage(NS.MSG.PROFILE, function() profiles = profiles + 1 end)

  NS.Helpers.RestoreAllDefaults()

  target:UnregisterMessage(NS.MSG.PROFILE)
  assertEqual(NS.GetSetting("general.provider"), "auto", "profile rows are back at their defaults")
  assertEqual(NS.GetSetting("castbar.height"), 16)
  -- The console row carries no default (a session window, not a setting), so the walk leaves it.
  assertTrue(NS.GetSetting("state.debugConsole"), "an open console stays open")
  NS.SetByPath("state.debugConsole", false)
  assertEqual(db:GetCurrentProfile(), current, "still on the same profile")
  assertEqual(profileList(), listBefore, "the profile list is unchanged")
  assertTrue(profiles >= 1, "every element rebuilds off the PROFILE message")
  T.mocks.__fireTimers()
end)

test("optionssetup: without the library, opening the panel prints one honest line", function()
  local NS2, mocks2 = loadDegraded()
  NS2.OpenOptionsPanel()
  assertTrue(mocks2.__chat[#mocks2.__chat]:find("settings panel is unavailable", 1, true) ~= nil)
  assertFalse(pcall(error, "sentinel"), "sanity")
end)

test("optionssetup: the Options descriptor names the addon folder, and an IdList's help-mark art is declared when one is drawn", function()
  -- LibKa0s#42: OptionsIdList draws an IdList help mark from Media.Icon(d.addonName, "info"). The
  -- descriptor must carry the folder name (vararg 1), not a title or a frame name. Since LibKa0s
  -- v1.75.0 libs/LibKa0s/media/icons/ ships only what CLAUDE.md's `LibKa0s icons:` line declares (LibKa0s#57),
  -- so `info` is owed only while a settings file draws an IdList; the kit's own parser reads the
  -- line, and tests/test_vendor_sync.lua gates declared == shipped. red under: `local _, NS = ...`,
  -- a dropped `addonName = addonName,` row, or an IdList added without declaring `info`.
  local f = assert(io.open("settings/OptionsSetup.lua", "rb"), "tests run from the repo root")
  local src = f:read("*a")
  f:close()
  assertTrue(src:find("^local addonName, NS = %.%.%.") ~= nil, "vararg 1 is kept as addonName")
  local body = src:match("local descriptor = (%b{})")
  assertTrue(body ~= nil, "the Options descriptor literal is found")
  assertTrue(body:find("\n%s*addonName%s*=%s*addonName%s*,") ~= nil,
             "the descriptor passes addonName = addonName")

  local VendorSync = dofile("tests/_kit/vendor_sync.lua")
  local drawer
  for _, name in ipairs(VendorSync.localNames("settings")) do
    if name:match("%.lua$") then
      local fh = assert(io.open("settings/" .. name, "rb"))
      for line in fh:lines() do
        -- A live call, not a comment or the degraded stub's no-op name list ("IdList",).
        if line:gsub("%-%-.*$", ""):find("IdList%s*%(") then drawer = drawer or ("settings/" .. name) end
      end
      fh:close()
    end
  end
  if not drawer then return end -- today: no IdList, so no help mark, and `info` is not owed

  local doc = assert(io.open("CLAUDE.md", "rb"))
  local decl, why = VendorSync.iconDeclaration(doc:read("*a"))
  doc:close()
  assertTrue(decl ~= nil, why or "CLAUDE.md carries a `LibKa0s icons:` line")
  local declared = decl.mode == "all"
  for _, n in ipairs(decl.names or {}) do declared = declared or n == "info" end
  assertTrue(declared, drawer .. " draws an IdList, so the `LibKa0s icons:` line declares `info`")
  local art = io.open("libs/LibKa0s/media/icons/info.tga", "rb")
  assertTrue(art ~= nil, "libs/LibKa0s/media/icons/info.tga is vendored")
  if art then art:close() end
end)
