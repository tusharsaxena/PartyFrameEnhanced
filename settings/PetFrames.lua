local _, NS = ...

-- settings/PetFrames.lua — the Pet Frames page:
--
--     [ General ][ Size and position ][ Bar ][ Text ][ Marker ]
--
--     General          [Enable pet frames] (solo)   [Click to target]
--                      (health updates are shared with target frames: the General page > All elements)
--     Size and position  settings/ElementRows.lua's Size and position rows
--     Bar              -- Fill --        the canonical bar block (Use class color = the OWNER's class)
--                      -- Background --  the background swatch, its class-color and skin companions
--                      -- Border --      the canonical border block
--     Text             -- Shown text --  Show name · Show health percent
--                      -- Font --        the canonical font block
--     Marker           Show raid marker (solo) / Bar anchor point · Marker size / X offset · Y offset

local L = NS.L
local ElementRows = NS.ElementRows
local D = NS.defaults.profile.pet

local PAGE, P = "pet", "pet."

local function row(t)
    t.page = PAGE
    t.path = P .. t.path
    return t
end

local function healthOff() return NS.GetSetting("general.updateHealth") ~= true end

local rows = {
    NS.WithDefault(row{ path = "enabled", group = L["General"], order = 10, type = "bool", solo = true,
         label = L["Enable pet frames"],
         desc = L["Turn pet frames on: one for each party member's pet, and for yours when your own row is included. While it is off, none are shown and no pets are followed."],
         default = D.enabled }),
    NS.WithDefault(row{ path = "clickToTarget", group = L["General"], order = 20, type = "bool",
         label = L["Click to target"],
         desc = L["Left-click a pet frame to target that pet. Applied out of combat."],
         default = D.clickToTarget }),
}

ElementRows.Append(rows, ElementRows.Position(PAGE, P, D, {
    width = L["Width of each pet frame, in pixels. Not read while Match party frame width stretches it."],
    height = L["Height of each pet frame, in pixels."],
    match = L["Stretch each pet frame across its party frame, edge to edge. Width (px) is not read while this does."],
    point = L["The point of each pet frame pinned to its party frame."],
    growth = L["Which way new pet frames are added to the stack."],
    spacing = L["Gap between the pet frames in the stack, in pixels."],
}))
ElementRows.Append(rows, ElementRows.Bar(PAGE, P, D))
ElementRows.Append(rows, ElementRows.Background(PAGE, P, D, 60))
ElementRows.Append(rows, ElementRows.Border(PAGE, P, D))
rows[#rows + 1] = NS.WithDefault(row{ path = "showName", group = L["Text"], subgroup = L["Shown text"], order = 10,
                       type = "bool", label = L["Show name"], desc = L["Show the pet's name on the bar."],
                       default = D.showName })
rows[#rows + 1] = NS.WithDefault(row{ path = "showPercent", group = L["Text"], subgroup = L["Shown text"], order = 20,
                       type = "bool", label = L["Show health percent"],
                       desc = L["Show the pet's health as a percentage, at the bar's right end."],
                       tail = L["Needs Update health (the General page > All elements)."],
                       default = D.showPercent, disabledIf = healthOff })
ElementRows.Append(rows, ElementRows.Font(PAGE, P, D))

ElementRows.Append(rows, ElementRows.Marker(PAGE, P, D, L["Show the pet's raid marker, when it has one."]))

NS.RegisterSchemaRows(ElementRows.Finish(PAGE, rows))

if NS.RegisterOptionsPage then
    NS.RegisterOptionsPage(PAGE, "Pet Frames", ElementRows.BuildPage(PAGE,
        "PartyFrameEnhancedPetFramesPanel", "Pet Frames",
        L["Restore every Pet Frames setting on this profile to its default: every tab, and each unit's own style."]))
end
