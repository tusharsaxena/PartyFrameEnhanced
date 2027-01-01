local _, NS = ...

-- settings/CastBars.lua — the Cast Bars page:
--
--     [ General ][ Size and position ][ Bar ][ Text ][ Icon ]
--
--     General            [Enable cast bars] (solo) / [Interrupt hold duration (seconds)] (solo)
--                        [Fade out when a cast ends] [Cast fade duration (seconds)] (dims while it is off)
--     Size and position  settings/ElementRows.lua's Size and position rows
--     Bar   -- Fill --              the canonical bar block (Normal cast color), then Show spark and
--                                   Show empower stages (Retail)
--           -- Cast state colors -- Channel · Empowered (Retail) / Can't be interrupted · Interrupted
--           -- Background --        the background swatch, its class-color and skin companions
--           -- Border --            the canonical border block
--     Text  -- Shown text --        Show spell name · Show cast target · Show time left
--           -- Font --              the canonical font block
--     Icon  Show spell icon · Icon side (dims while Show spell icon is off) / Show shield
--
-- Show spark rides the fill's edge and Show empower stages marks the fill's stages (PFE#4), so they
-- are the bar block's extras (options-ui-§16), appended after the composed rows.
-- The cast-state colors are a PALETTE — one color per cast state — so they carry no class-color
-- companion (options-ui-§17's one exemption).

local L = NS.L
local ElementRows = NS.ElementRows
local D = NS.defaults.profile.castbar

local PAGE, P = "castbar", "castbar."

local function row(t)
    t.page = PAGE
    t.path = P .. t.path
    return t
end

-- Icon side has nothing to place while the icon is off, so the row dims (the Marker-row pattern of
-- settings/TargetFrames.lua). Show shield stays live: the shield does not depend on the icon.
local function iconOff() return ElementRows.PanelGet(P .. "showIcon") ~= true end

-- Nothing reads the fade's length while the fade is off.
local function fadeOff() return NS.GetSetting(P .. "fadeOut") ~= true end

local rows = {
    NS.WithDefault(row{ path = "enabled", group = L["General"], order = 10, type = "bool", solo = true,
         label = L["Enable cast bars"],
         desc = L["Turn cast bars on: one for each party member, and for you when your own row is included. While it is off, none are shown and no casts are followed."],
         default = D.enabled }),
    NS.WithDefault(row{ path = "holdDuration", group = L["General"], order = 15, type = "number", solo = true,
         label = L["Interrupt hold duration (seconds)"],
         desc = L["How long an interrupted or failed cast stays on its bar. 0 hides or fades it at once."],
         default = D.holdDuration, min = 0, max = 3, step = 0.1 }),
    NS.WithDefault(row{ path = "fadeOut", group = L["General"], order = 20, type = "bool",
         label = L["Fade out when a cast ends"],
         desc = L["Fade the bar out when a cast ends, including after an interrupted cast's hold, instead of hiding it at once."],
         default = D.fadeOut }),
    NS.WithDefault(row{ path = "fadeDuration", group = L["General"], order = 25, type = "number",
         label = L["Cast fade duration (seconds)"],
         desc = L["How long a cast bar takes to fade out when a cast ends."],
         tail = L["Needs Fade out when a cast ends."],
         default = D.fadeDuration, min = 0.1, max = 2, step = 0.1, disabledIf = fadeOff }),
}

-- The two empower settings are Retail's: no spell is empowered on WoW Forever (forever-quirks-§2). The
-- library leaves a declared row out of the page, its Defaults and every slash verb on the other client
-- (clients-§4). The rows stay in NS.Schema, and a stored value stays in the profile.
local EMPOWER_CLIENTS = { "retail" }

ElementRows.Append(rows, ElementRows.Position(PAGE, P, D, {
    width = L["Width of each cast bar, in pixels. Not read while Match party frame width stretches it."],
    height = L["Height of each cast bar, in pixels."],
    match = L["Stretch each cast bar across its party frame, edge to edge. Width (px) is not read while this does."],
    point = L["The point of each cast bar pinned to its party frame."],
    growth = L["Which way new cast bars are added to the stack."],
    spacing = L["Gap between the cast bars in the stack, in pixels."],
}))

ElementRows.Append(rows, ElementRows.Bar(PAGE, P, D, { barColor = L["Normal cast color"] }, {
    NS.WithDefault{ path = P .. "showSpark", type = "bool", label = L["Show spark"],
      desc = L["Show a bright edge where the fill ends."], default = D.showSpark },
    NS.WithDefault{ path = P .. "showEmpowerStages", type = "bool", label = L["Show empower stages"],
      desc = L["Show a thin mark at the end of each stage of an empowered spell (Evoker)."],
      default = D.showEmpowerStages, clients = EMPOWER_CLIENTS },
}, L["Draw the fill in the skin's color. Normal cast color is not read while this is on, and Use class color comes first."]))
-- Orders 75 to 90: after the bar block's extras (Show empower stages is 70) and before Background's 110.
-- table.sort is not stable, so an order shared across two sections can split a heading in two.
for i, spec in ipairs({
    { "channelColor", L["Channel color"], L["The color the bar is drawn in while channeling."] },
    { "empowerColor", L["Empowered color"], L["The color the bar is drawn in while charging an empowered spell."],
      EMPOWER_CLIENTS },
    { "uninterruptibleColor", L["Can't be interrupted color"],
      L["The color the bar is drawn in for a cast that cannot be interrupted."] },
    { "failedColor", L["Interrupted color"],
      L["The color the bar is drawn in while an interrupted or failed cast is held."] },
}) do
    rows[#rows + 1] = row{ path = spec[1], group = L["Bar"], subgroup = L["Cast state colors"],
                           order = 70 + i * 5, type = "color", hasAlpha = true,
                           label = spec[2], desc = spec[3], default = D[spec[1]], clients = spec[4] }
end
ElementRows.Append(rows, ElementRows.Background(PAGE, P, D, 110))

ElementRows.Append(rows, ElementRows.Border(PAGE, P, D))

rows[#rows + 1] = NS.WithDefault(row{ path = "showName", group = L["Text"], subgroup = L["Shown text"], order = 10,
                       type = "bool", label = L["Show spell name"],
                       desc = L["Show the spell's name on the bar."], default = D.showName })
-- The cast's target (PFE#6) stays live while Show spell name is off: the target then draws alone.
rows[#rows + 1] = NS.WithDefault(row{ path = "showTarget", group = L["Text"], subgroup = L["Shown text"], order = 15,
                       type = "bool", label = L["Show cast target"],
                       desc = L["Show who the spell is aimed at, after its name (Flash Heal \194\187 Tank), in their class color when the game says. Nothing shows for a spell with no target."],
                       default = D.showTarget })
rows[#rows + 1] = NS.WithDefault(row{ path = "showTime", group = L["Text"], subgroup = L["Shown text"], order = 20,
                       type = "bool", label = L["Show time left"],
                       desc = L["Show the seconds left on the cast, at the bar's right end."], default = D.showTime })
ElementRows.Append(rows, ElementRows.Font(PAGE, P, D))

for i, spec in ipairs({
    { "showIcon", "bool", L["Show spell icon"], L["Show the spell's icon at one end of the bar."] },
    { "iconSide", "string", L["Icon side"], L["Which end of the bar the icon sits at."],
      { LEFT = L["Left"], RIGHT = L["Right"] }, { "LEFT", "RIGHT" }, iconOff, L["Needs Show spell icon."] },
    { "showShield", "bool", L["Show shield"], L["Show a small shield on a cast that cannot be interrupted."] },
}) do
    rows[#rows + 1] = NS.WithDefault(row{ path = spec[1], group = L["Icon"], order = i * 10, type = spec[2],
                           label = spec[3], desc = spec[4], tail = spec[8], default = D[spec[1]],
                           values = spec[5], sorting = spec[6], disabledIf = spec[7] })
end

NS.RegisterSchemaRows(ElementRows.Finish(PAGE, rows))

if NS.RegisterOptionsPage then
    NS.RegisterOptionsPage(PAGE, "Cast Bars", ElementRows.BuildPage(PAGE,
        "PartyFrameEnhancedCastBarsPanel", "Cast Bars",
        L["Restore every Cast Bars setting on this profile to its default: every tab, and each unit's own style."]))
end
