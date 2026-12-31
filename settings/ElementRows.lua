local _, NS = ...

-- settings/ElementRows.lua — the row sets the feature pages share: the Size and position tab, the
-- Marker tab of Target Frames and Pet Frames, and thin wrappers over the library's bar, border and
-- font composers so every page declares them the same way. The Bar tab holds Fill, the page's palette (Cast Bars and Target Frames), Background, then Border.
-- The three composers take `fromSkin = true` (skinning-§6): each adds its "Use the skin's texture /
-- border / font" companion after its rows, defaulting to the profile's true (X3), and disables the
-- picker it governs while it is on. modules/Element.lua draws through S.Resolve. The fill, background,
-- border and text colors and the Font shadow each carry their own "Use the skin's color" or "Use the
-- skin's shadow" as an extra (LibKa0s Options doc, Moving to, section 3), written before the
-- composers emitted them; from OptionsCompose minor 20 (LibKa0s v1.108.0) a composer finds a
-- companion an extra declares and governs with it, emitting no second one. No swatch beside one is
-- dimmed (options-ui-§17); Font shadow, a toggle, is, while its companion is on (minor 20).
-- Loads after settings/OptionsSetup.lua (the composers live on NS.Helpers) and before the pages.

local L = NS.L
local H = NS.Helpers
local C = NS.Constants

local ElementRows = {}
NS.ElementRows = ElementRows

local POINT_LABELS = {
    TOPLEFT = L["Top left"], TOP = L["Top"], TOPRIGHT = L["Top right"],
    LEFT = L["Left"], CENTER = L["Center"], RIGHT = L["Right"],
    BOTTOMLEFT = L["Bottom left"], BOTTOM = L["Bottom"], BOTTOMRIGHT = L["Bottom right"],
}

local ANCHOR_MODES = { attached = L["Attach to party frames"], free = L["Free placement"] }
local GROWTH = { DOWN = L["Down"], UP = L["Up"], RIGHT = L["Right"], LEFT = L["Left"] }

-- The last sentence of a size's or an offset's tooltip (options-ui-§32).
local SCALED = L["Multiplied by Master scale on the General page > Master controls."]

-- The composed blocks describe one unit's element each, so every class-color companion resolves to
-- the TRACKED unit's class (options-ui-§17).
local UNIT_CLASS = { source = "unit" }
ElementRows.UNIT_CLASS = UNIT_CLASS

ElementRows.POINT_LABELS = POINT_LABELS

--- The Size and position tab: the size first, then the anchor mode, the attached pin and the free
--- stack. Only the placement block the current anchor mode uses is DRAWN (`shownWhen`, LibKa0s
--- v1.45.0): the other block's rows stay in the schema, stored, and `/pfe set` still reaches them.
--- The library watches Anchor mode and redraws the tab once, on the next frame, when it changes.
--- Match party frame width sits in the selector's own Position block, so it is dimmed rather than
--- hidden in free placement, and Width is dimmed while Match party frame width sets it.
--- `words` holds the tooltips that name the page's own display: width, height, match, point, growth
--- and spacing, each a whole sentence from the locale, so a translation never has to fit a name in.
function ElementRows.Position(page, prefix, D, words)
    local group = L["Size and position"]
    local modePath, matchPath = prefix .. "anchorMode", prefix .. "matchWidth"
    local ATTACHED_ONLY = { path = modePath, equals = "attached" }
    local FREE_ONLY = { path = modePath, equals = "free" }
    local function free() return NS.GetSetting(modePath) == "free" end
    local function attached() return not free() end
    local function widthFromFrame() return attached() and NS.GetSetting(matchPath) == true end
    local function row(t)
        t.page, t.group = page, group
        t.path = prefix .. t.path
        return NS.WithDefault(t)
    end
    return {
        row{ path = "width", subgroup = L["Size"], order = 10, type = "number",
             label = L["Width (px)"],
             desc = words.width, tail = SCALED,
             default = D.width, min = 40, max = 400, step = 1, disabledIf = widthFromFrame },
        row{ path = "height", subgroup = L["Size"], order = 20, type = "number",
             label = L["Height (px)"], desc = words.height, tail = SCALED,
             default = D.height, min = 8, max = 60, step = 1 },
        row{ path = "anchorMode", subgroup = L["Position"], order = 30, type = "string",
             label = L["Anchor mode"],
             desc = L["Attach each element to its party member's frame, or keep all five in one stack you place yourself."],
             default = D.anchorMode, values = ANCHOR_MODES, sorting = { "attached", "free" } },
        row{ path = "matchWidth", subgroup = L["Position"], order = 40, type = "bool",
             label = L["Match party frame width"],
             desc = words.match, tail = L["Needs Anchor mode set to Attach to party frames."],
             default = D.matchWidth, disabledIf = free },
        row{ path = "point", subgroup = L["Attached to party frames"], order = 50, type = "string",
             label = L["Anchor point"], desc = words.point,
             default = D.point, values = POINT_LABELS, sorting = C.POINTS, shownWhen = ATTACHED_ONLY },
        row{ path = "relativePoint", subgroup = L["Attached to party frames"], order = 60, type = "string",
             label = L["Party frame point"], desc = L["The point on the party frame it is pinned to."],
             default = D.relativePoint, values = POINT_LABELS, sorting = C.POINTS, shownWhen = ATTACHED_ONLY },
        row{ path = "offsetX", subgroup = L["Attached to party frames"], order = 70, type = "number",
             label = L["X offset (px)"], desc = L["Horizontal offset from the anchor, in pixels."],
             default = D.offsetX, min = -200, max = 200, step = 1, shownWhen = ATTACHED_ONLY },
        row{ path = "offsetY", subgroup = L["Attached to party frames"], order = 80, type = "number",
             label = L["Y offset (px)"], desc = L["Vertical offset from the anchor, in pixels."],
             default = D.offsetY, min = -200, max = 200, step = 1, shownWhen = ATTACHED_ONLY },
        row{ path = "growth", subgroup = L["Free placement"], order = 90, type = "string",
             label = L["Growth direction"], desc = words.growth,
             default = D.growth, values = GROWTH, sorting = { "DOWN", "UP", "RIGHT", "LEFT" },
             shownWhen = FREE_ONLY },
        row{ path = "spacing", subgroup = L["Free placement"], order = 100, type = "number",
             label = L["Spacing (px)"], desc = words.spacing,
             default = D.spacing, min = 0, max = 40, step = 1, shownWhen = FREE_ONLY },
    }
end

--- A companion of a color or of the shadow, for a block's `extra`. Its tooltip is `desc`, which names
--- the row it governs and says that row is not read while this is on. The composer places it.
local function fromSkinRow(path, label, desc)
    return NS.WithDefault{ path = path, type = "bool", label = label, desc = desc, default = true }
end

--- The canonical border block (options-ui-§16), with its Show border toggle: the last subsection of
--- the Bar tab, at order 140, after Background (110 to 130 on Cast Bars and Target Frames, 60 to 80
--- on Pet). `fromSkin = "bar"` puts the thickness on the skin with the style.
function ElementRows.Border(page, prefix, D)
    return H.BorderGroup({
        prefix = prefix, page = page, group = L["Bar"], subgroup = L["Border"], order = 140, show = true,
        classColor = UNIT_CLASS, fromSkin = "bar",
        extra = { fromSkinRow(prefix .. "borderColorFromSkin", L["Use the skin's color"],
            L["Draw the border in the skin's color. Border color is not read while this is on, and Use class color comes first."]) },
        defaults = {
            borderShow = D.borderShow, borderStyle = D.borderStyle, borderStyleFromSkin = D.borderStyleFromSkin,
            borderSize = D.borderSize,
            borderColor = D.borderColor, useClassColorBorder = D.useClassColorBorder,
        },
    })
end

--- The canonical font block (options-ui-§16) on the Text tab, after the page's Shown text toggles
--- (orders 10 and 20): what text is drawn comes before how it looks.
function ElementRows.Font(page, prefix, D)
    return H.FontGroup({
        prefix = prefix, page = page, group = L["Text"], subgroup = L["Font"], order = 30,
        -- flagsFromSkin (OptionsCompose minor 14, ruling D-07): Font flags lead with From skin,
        -- the default, drawn through S.FontFlags (modules/Element.lua's Element.FontStyle).
        classColor = UNIT_CLASS, fromSkin = true, flagsFromSkin = true,
        extra = {
            fromSkinRow(prefix .. "fontColorFromSkin", L["Use the skin's color"],
                L["Draw the text in the skin's color. Font color is not read while this is on, and Use class color comes first."]),
            fromSkinRow(prefix .. "fontShadowFromSkin", L["Use the skin's shadow"],
                L["Draw the skin's text shadow. Font shadow is not read while this is on."]),
        },
        defaults = {
            fontFromSkin = D.fontFromSkin, fontSize = D.fontSize, fontColor = D.fontColor,
            useClassColorFont = D.useClassColorFont, fontFlags = D.fontFlags,
            fontShadow = D.fontShadow,
        },
    })
end

--- The canonical bar block (options-ui-§16) under a Fill subgroup of the Bar tab. `extra` (optional)
--- is the page's own fill rows, appended after the block by the composer (Cast Bars' Show spark).
--- From order 0: with its two skin companions the block is six rows (0-50), so Show spark (60) still
--- closes it before the page's own rows from 60/70.
--- `labels.barColor` (optional) renames the fill's swatch, and `skinDesc` then names it so too.
function ElementRows.Bar(page, prefix, D, labels, extra, skinDesc)
    local rows = { fromSkinRow(prefix .. "barColorFromSkin", L["Use the skin's color"], skinDesc
        or L["Draw the fill in the skin's color. Bar color is not read while this is on, and Use class color comes first."]) }
    for _, row in ipairs(extra or {}) do rows[#rows + 1] = row end
    return H.BarGroup({
        prefix = prefix, page = page, group = L["Bar"], subgroup = L["Fill"], order = 0,
        classColor = UNIT_CLASS, labels = labels, extra = rows, fromSkin = true,
        defaults = {
            barTextureFromSkin = D.barTextureFromSkin, barAlpha = D.barAlpha, barColor = D.barColor,
            useClassColorBar = D.useClassColorBar,
        },
    })
end

--- The background swatch and its class-color companion — a background is not a bar group.
function ElementRows.Background(page, prefix, D, order)
    return H.ColorPair({
        prefix = prefix, page = page, group = L["Bar"], subgroup = L["Background"], order = order,
        key = "bgColor", companionKey = "useClassColorBg", label = L["Background color"],
        classColor = UNIT_CLASS,
        extra = { fromSkinRow(prefix .. "bgColorFromSkin", L["Use the skin's color"],
            L["Draw the background in the skin's color. Background color is not read while this is on, and Use class color comes first."]) },
        defaults = { bgColor = D.bgColor, useClassColorBg = D.useClassColorBg },
    })
end

--- The Marker tab of Target Frames and Pet Frames: the switch alone, then the three placements it
--- dims. `showDesc` is the switch's tooltip, which names whose marker it is.
function ElementRows.Marker(page, prefix, D, showDesc)
    local needs = L["Needs Show raid marker."]
    local function markerOff() return ElementRows.PanelGet(prefix .. "showMarker") ~= true end
    local function row(t)
        t.page, t.group = page, L["Marker"]
        t.path = prefix .. t.path
        return NS.WithDefault(t)
    end
    return {
        row{ path = "showMarker", order = 10, type = "bool", solo = true, label = L["Show raid marker"],
             desc = showDesc, default = D.showMarker },
        row{ path = "markerPoint", order = 20, type = "string", label = L["Bar anchor point"],
             desc = L["The point on the bar the marker's center sits on."], tail = needs,
             default = D.markerPoint, values = POINT_LABELS, sorting = C.POINTS, disabledIf = markerOff },
        row{ path = "markerSize", order = 25, type = "number",
             label = L["Marker size (px, 0 = bar height)"],
             desc = L["Width and height of the raid marker, in pixels. 0 keeps it as tall as the bar."],
             defaultText = L["0, the bar's height"], tail = needs .. " " .. SCALED,
             default = D.markerSize, min = 0, max = 64, step = 1, disabledIf = markerOff },
        row{ path = "markerOffsetX", order = 30, type = "number", label = L["X offset (px)"],
             desc = L["Horizontal offset from the anchor, in pixels."], tail = needs .. " " .. SCALED,
             default = D.markerOffsetX, min = -100, max = 100, step = 1, disabledIf = markerOff },
        row{ path = "markerOffsetY", order = 40, type = "number", label = L["Y offset (px)"],
             desc = L["Vertical offset from the anchor, in pixels."], tail = needs .. " " .. SCALED,
             default = D.markerOffsetY, min = -100, max = 100, step = 1, disabledIf = markerOff },
    }
end

--- Append every row of `block` to `rows`.
function ElementRows.Append(rows, block)
    for _, r in ipairs(block) do rows[#rows + 1] = r end
    return rows
end

-- ── per-unit style overrides (PFE#5, core/UnitStyle.lua) ─────────────────────────────────────

-- The tabs whose rows a unit may override: every style row. The General tab's switches and the Size
-- and position tab stay one setting per feature (the free stack is one layout).
local PER_UNIT_GROUPS = {
    [L["Bar"]] = true, [L["Text"]] = true, [L["Icon"]] = true, [L["Marker"]] = true,
}
ElementRows.PER_UNIT_GROUPS = PER_UNIT_GROUPS

--- Read `path` as the panel shows it: the edited unit's style while the page edits one unit. A
--- page's own `disabledIf` reads through this, so a dimmed row follows the unit on screen.
function ElementRows.PanelGet(path)
    return NS.GetSetting(path, NS.UnitStyle.EditingFor(path))
end

--- Stamp a feature page's rows before they register: every style row is `perUnit`. While the page
--- edits one unit it draws those rows alone (NS.SchemaForPage's filter, the page's `ctx.unit`), so
--- the General and Size and position tabs, which always apply to every unit, are not on screen.
function ElementRows.Finish(_, rows)
    for _, r in ipairs(rows) do
        if PER_UNIT_GROUPS[r.group] then r.perUnit = true end
    end
    return rows
end

--- Tell every element of `section` its style moved, as a row's write does. A clear writes no row,
--- so it announces through the schema's own CONFIG sender (settings/Schema.lua).
local function announce(section)
    NS.AnnounceSection(section)
end

--- "Same as others": drop the unit's overrides, so it draws the base style again.
function ElementRows.SameAsOthers(page, unit)
    if NS.UnitStyle.Clear(page, unit) then
        NS.Debug("Set", "%s: %s back to the shared style", page, unit)
        announce(page)
    end
    H.RefreshAllPanels()
end

--- The banner's list: All units, then each unit, marked when it has a style of its own.
local function bannerList(page)
    local list, order = { all = L["All units"] }, { "all" }
    for _, unit in ipairs(NS.Units.LIST) do
        local label = NS.Units.LABEL[unit]
        if NS.UnitStyle.HasOverrides(page, unit) then label = label .. " " .. L["(own style)"] end
        list[unit] = label
        order[#order + 1] = unit
    end
    return list, order
end

--- The page banner: which unit's style the page edits (options-ui-§14), and, while one unit is
--- picked, "Same as others" beside it.
function ElementRows.Banner(ctx, page)
    if not H.PageBanner then return end
    local unit = NS.UnitStyle.Editing(page)
    local list, order = bannerList(page)
    local acts
    if unit then
        acts = { {
            text = L["Same as others"],
            tooltip = L["Drop this unit's own style, so it draws with the style All units sets again."],
            onClick = function() ElementRows.SameAsOthers(page, unit) end,
        } }
    end
    H.PageBanner(ctx, {
        label = L["Style for"],
        tooltip = L["Which unit the Bar, Text and other style tabs edit. All units sets the style every unit draws; pick one unit to give it a style of its own. While one unit is picked only the style tabs show: General and Size and position always apply to every unit."],
        list = list, order = order, value = unit or "all", acts = acts,
        onSelect = function(key)
            NS.UnitStyle.SetEditing(page, key)
            -- A view switch (LibKa0s#160): each unit's kept tab bodies survive it.
            NS.RefreshOptionsView()
        end,
    })
end

--- The page's Defaults: every row back to its default, and every unit's own style dropped.
function ElementRows.RestoreDefaults(page, ctx)
    -- The library refuses its own reset in combat; asked first, so no own style is dropped either.
    if H.RefuseInCombat and H.RefuseInCombat("defaults", page) then return end
    local units = NS.UnitStyle.ClearAll(page)
    local cleared = units > 0
    if cleared then
        NS.Debug("Set", "%s: %d unit%s back to the shared style", page, units, units == 1 and "" or "s")
    end
    if cleared then announce(page) end
    H.RestoreDefaults(page, ctx)
    -- The banner marks the units with a style of their own: redraw it once they have none.
    if cleared then H.RefreshAllPanels() end
end

--- A feature page's builder: a tabbed page over `page`'s rows, with a page-scoped Defaults button and
--- the per-unit style banner above the strip.
function ElementRows.BuildPage(page, frameName, title, defaultsTooltip)
    return function(mainCategory)
        if not (Settings and Settings.RegisterCanvasLayoutSubcategory) then return nil end
        local ctx = H.CreatePanel(frameName, title, {
            pageKey = page, defaultsButton = true, defaultsTooltip = defaultsTooltip,
        })
        ctx.panel.defaultsOnClick = function() ElementRows.RestoreDefaults(page, ctx) end
        -- Every draw and every tab click is timed (settings/OptionsSetup.lua, performance-§13). A
        -- tab click redraws below the banner only, as the library's own click does. Each tab is KEPT
        -- (as on General, settings/General.lua): a click back shows it again. A unit switch on the
        -- banner and a profile change redraw the page as a view switch (NS.RefreshOptionsView,
        -- LibKa0s#160), so the kept tabs survive them; a kept body is only ever re-shown for the
        -- same unit (the library keys it on ctx.unit). A first visit draws the rows above the fold
        -- in the click's frame and steps the rest (OptionsTabbed minor 5).
        local opts = { keep = true }
        opts.rerender = NS.TimedTabRerender(title, function(c)
            H.ClearScroll(c)
            H.RenderTabbedSchema(c, page, nil, nil, opts)
        end)
        H.SetRenderer(ctx, NS.TimedRender(title, function(c)
            H.ClearScroll(c)
            -- The page filter the library hands NS.SchemaForPage: the unit being edited, or nil.
            c.unit = NS.UnitStyle.Editing(page)
            ElementRows.Banner(c, page)
            H.RenderTabbedSchema(c, page, nil, nil, opts)
        end))
        return Settings.RegisterCanvasLayoutSubcategory(mainCategory, ctx.panel, title)
    end
end
