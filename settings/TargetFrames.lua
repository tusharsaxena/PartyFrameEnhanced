local _, NS = ...

-- settings/TargetFrames.lua — the Target Frames page:
--
--     [ General ][ Size and position ][ Bar ][ Text ][ Marker ]
--
--     General          [Enable target frames] (solo)   [Click to target]
--                      (health updates are shared with pet frames: the General page > All elements)
--     Size and position  settings/ElementRows.lua's Size and position rows
--     Bar              -- Fill --             the canonical bar block
--                      -- Reaction colors --  Color NPCs by reaction · Hostile / Neutral · Friendly
--                      -- Background --       the background swatch, its class-color and skin companions
--                      -- Border --           the canonical border block
--     Text             -- Shown text --  Show name · Show health percent
--                                        Show target of target · Target of target position (PFE#7)
--                      -- Font --        the canonical font block
--     Marker           Show raid marker (solo) / Bar anchor point · Marker size / X offset · Y offset
--
-- The reaction colors are a palette (one color per reaction), so they carry no class-color companion
-- (options-ui-§17's exemption).

local L = NS.L
local ElementRows = NS.ElementRows
local D = NS.defaults.profile.target

local PAGE, P = "target", "target."

local function row(t)
    t.page = PAGE
    t.path = P .. t.path
    return t
end

local function healthOff() return NS.GetSetting("general.updateHealth") ~= true end
-- The three reaction colors are read by nothing while the coloring is off, so they dim: a palette swatch,
-- not one a skin or a class color stands in for (options-ui-§17).
local function reactionOff() return ElementRows.PanelGet(P .. "colorReaction") ~= true end
local function totOff() return ElementRows.PanelGet(P .. "showToT") ~= true end

local TOT_SIDES = { BOTTOM = L["Below the bar"], TOP = L["Above the bar"] }

local rows = {
    NS.WithDefault(row{ path = "enabled", group = L["General"], order = 10, type = "bool", solo = true,
         label = L["Enable target frames"],
         desc = L["Turn target frames on: one for each party member's target, and for yours when your own row is included. While it is off, none are shown and no targets are followed."],
         default = D.enabled }),
    NS.WithDefault(row{ path = "clickToTarget", group = L["General"], order = 20, type = "bool",
         label = L["Click to target"],
         desc = L["Left-click a target frame to target that unit yourself. Applied out of combat."],
         default = D.clickToTarget }),
}

ElementRows.Append(rows, ElementRows.Position(PAGE, P, D, {
    width = L["Width of each target frame, in pixels. Not read while Match party frame width stretches it."],
    height = L["Height of each target frame, in pixels."],
    match = L["Stretch each target frame across its party frame, edge to edge. Width (px) is not read while this does."],
    point = L["The point of each target frame pinned to its party frame."],
    growth = L["Which way new target frames are added to the stack."],
    spacing = L["Gap between the target frames in the stack, in pixels."],
}))

ElementRows.Append(rows, ElementRows.Bar(PAGE, P, D))
rows[#rows + 1] = NS.WithDefault(row{ path = "colorReaction", group = L["Bar"], subgroup = L["Reaction colors"],
                       order = 60, type = "bool", label = L["Color NPCs by reaction"],
                       desc = L["Color a non-player target by how it feels about you. When the game hides that, the hostile color is used."],
                       default = D.colorReaction })
for i, spec in ipairs({
    { "hostileColor", L["Hostile color"], L["The color the bar is drawn in for a hostile NPC. Needs Color NPCs by reaction."] },
    { "neutralColor", L["Neutral color"], L["The color the bar is drawn in for a neutral NPC. Needs Color NPCs by reaction."] },
    { "friendlyColor", L["Friendly color"], L["The color the bar is drawn in for a friendly NPC. Needs Color NPCs by reaction."] },
}) do
    rows[#rows + 1] = row{ path = spec[1], group = L["Bar"], subgroup = L["Reaction colors"],
                           order = 60 + i * 10, type = "color", hasAlpha = true,
                           label = spec[2], desc = spec[3], default = D[spec[1]],
                           disabledIf = reactionOff }
end
ElementRows.Append(rows, ElementRows.Background(PAGE, P, D, 110))

ElementRows.Append(rows, ElementRows.Border(PAGE, P, D))

rows[#rows + 1] = NS.WithDefault(row{ path = "showName", group = L["Text"], subgroup = L["Shown text"], order = 10,
                       type = "bool", label = L["Show name"], desc = L["Show the target's name on the bar."],
                       default = D.showName })
rows[#rows + 1] = NS.WithDefault(row{ path = "showPercent", group = L["Text"], subgroup = L["Shown text"], order = 20,
                       type = "bool", label = L["Show health percent"],
                       desc = L["Show the target's health as a percentage, at the bar's right end."],
                       tail = L["Needs Update health (the General page > All elements)."],
                       default = D.showPercent, disabledIf = healthOff })
rows[#rows + 1] = NS.WithDefault(row{ path = "showToT", group = L["Text"], subgroup = L["Shown text"], order = 24,
                       type = "bool", label = L["Show target of target"],
                       desc = L["Show who the target is targeting, on a line of its own, in their class color when the game says."],
                       default = D.showToT })
rows[#rows + 1] = NS.WithDefault(row{ path = "totPoint", group = L["Text"], subgroup = L["Shown text"], order = 26,
                       type = "string", label = L["Target of target position"],
                       desc = L["Whether the line sits below or above the bar."],
                       tail = L["Needs Show target of target."],
                       default = D.totPoint, values = TOT_SIDES, sorting = { "BOTTOM", "TOP" },
                       disabledIf = totOff })
ElementRows.Append(rows, ElementRows.Font(PAGE, P, D))

ElementRows.Append(rows, ElementRows.Marker(PAGE, P, D, L["Show the target's raid marker, when it has one."]))

NS.RegisterSchemaRows(ElementRows.Finish(PAGE, rows))

if NS.RegisterOptionsPage then
    NS.RegisterOptionsPage(PAGE, "Target Frames", ElementRows.BuildPage(PAGE,
        "PartyFrameEnhancedTargetFramesPanel", "Target Frames",
        L["Restore every Target Frames setting on this profile to its default: every tab, and each unit's own style."]))
end
