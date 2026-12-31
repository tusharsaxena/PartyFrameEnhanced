local addonName, NS = ...

-- settings/General.lua — the General page (options-ui-§13/§15):
--
--     [ Master controls ][ All elements ][ Window ][ Skin ]
--
--     Master controls  [Enable Party Frame Enhanced]  [General visibility]
--                      [Master scale]                 [Master opacity]
--                      [Lock frame]                   [Debug console]
--                      [Minimap button]                                      <- stored in db.global
--                      [Reset position]               [Reset all settings]   <- afterGroup pair
--     All elements     -- Party frames --      [Frame system]            [Include my own row]
--                                              [Frame strata]
--                      -- Out-of-range fade -- [Out-of-range fade] (solo)
--                                              [Cast bar opacity]        [Target frame opacity]
--                                              [Pet frame opacity]       (the three dim off Own range check)
--                      -- Health updates --    [Update health]           [Target health update interval (seconds)]
--     Window           [Fade windows and displays]
--                      [Fade-in duration (s)]   [Fade-out duration (s)]    (the two dim while it is off)
--                      [Tool window scale]
--
--     Skin             the library's tab (O.AppearanceTab, skinning-§3): the skin source, the
--                      nine skins, the font and texture overrides, the scope, the copy
--
-- All elements holds what the cast bars, target frames and pet frames share, so both subsections
-- sit on the General page and its Defaults resets them.
-- Master controls is COMPOSED from one declaration (options-ui-§15, anti-pattern #73). Not
-- frameless: the free-placement stacks are movable, so scale, alpha, lock and reset position apply.

local L = NS.L
local print = NS.Print
local H = NS.Helpers
local D = NS.defaults.profile

local PAGE = "general"
local SHARED_GROUP = L["All elements"]
local PARTY_SUB = L["Party frames"]

-- Frame strata's values. Its tooltip is the library's strata tooltip (frame-layering-§1, a MUST for
-- a player strata row), handed the client names the row offers so it adds what Dialog covers: Dialog
-- shipped before the BACKGROUND-to-HIGH rule and keeps its stored value. It joins `desc`, not `tail`:
-- the default goes after everything that says what the row changes (options-ui-§32).
local STRATA_VALUES = {
    auto = L["Match party frames"], background = L["Background"], low = L["Low"],
    medium = L["Medium"], high = L["High"], dialog = L["Dialog"],
}
local function strataTooltip()
    local offered = {}
    for key in pairs(STRATA_VALUES) do
        local strata = NS.Constants.LAYERS.PLAYER_STRATA[key]
        if strata then offered[#offered + 1] = strata end
    end
    return H.StrataTooltip(offered) or ""
end

-- The console toggle is session state bound to the console window itself (options-ui-§15); both arms
-- of core/DebugLogSetup.lua answer ConsoleCheckbox, so a library-less build still gets an honest row.
-- Its get/set are stamped onto the composed row below, so the seam reads and writes the window.
local DEBUG_CONSOLE_PATH = "state.debugConsole"

-- THE MINIMAP BUTTON'S ONE ROW (launcher-§3). The path is the composer's verbatim and unprefixed,
-- because LibDBIcon's own table lives in the GLOBAL store, outside the block's profile prefix. It
-- reads in the row's own sense, `global.minimap.shown` (settings/Schema.lua), and is a CLI name
-- only: nothing is ever stored under `shown`.
--
-- THE INVERSION IS THE ADDON'S, NOT THE LIBRARY'S, and it happens exactly once -- here, on the one
-- write seam every other row goes through (options-ui-§1, architecture-§5). The row's boolean says
-- SHOWN; LibDBIcon's `hide` says hidden. Storing the library's own key is what keeps ONE record of
-- one state: LibDBIcon writes `hide` itself when the player uses the button's right-click menu, and
-- a `show` key beside it would be a second copy free to disagree (anti-pattern #81).
--
-- THE ROW SURVIVES BOTH RESETS (launcher-§3): *Reset all settings* and the page-scoped *Defaults*
-- button. It is not stated here -- settings/Schema.lua's `resetExempt` and NS.IsGlobalSetting are
-- the one place -- but it is why the `default = true` the composer puts on this row never lands on
-- a player who hid the button on purpose.
--
-- The set calls the launcher's SetShown after storing, so the button follows the checkbox
-- immediately rather than at the next reload. SetShown writes `hide` a second time with the same
-- value, which the library documents and intends: a writer that is not this seam (a future verb, a
-- migration) gets the store updated without having to remember the inversion again.
local MINIMAP_PATH = NS.MINIMAP_PATH

-- Where the two composed rows whose value is NOT in the profile keep it: stamped onto the rows by
-- path as their own get/set, which LibKa0s-Schema-1.0's Get and Set honor ahead of the profile.
-- The console is the window's own visibility; the minimap button is LibDBIcon's `hide`, inverted.
local ownStorage = {
    [MINIMAP_PATH] = {
        get = function()
            local m = NS.db and NS.db.global and NS.db.global.minimap
            return not (m and m.hide)
        end,
        set = function(shown)
            local m = NS.db and NS.db.global and NS.db.global.minimap
            if m then m.hide = not shown end
            if NS.Launcher then NS.Launcher:SetShown(shown and true or false) end
        end,
    },
}
-- Both arms of core/DebugLogSetup.lua answer ConsoleCheckbox, so a library-less build still gets
-- an honest binding (its composer is hollow, so there is no row to stamp it on there anyway).
if NS.DebugLog and NS.DebugLog.ConsoleCheckbox then
    local console = NS.DebugLog:ConsoleCheckbox()
    ownStorage[DEBUG_CONSOLE_PATH] = { get = console.get, set = console.set }
end

-- The global reset's two combat checks (options-ui-§2, anti-pattern #132). Its StaticPopup sits at
-- DIALOG above the page's combat cover, so a confirmation opened before a pull can still be
-- accepted in it, past the library's write seam. The press asks before it opens the popup, and the
-- popup's OnAccept asks again, both through the library's own refusal (LibKa0s Options 41): the gray
-- notice once per combat and one Cfg line, never a sentence of this addon's. Feature-detected, so an
-- older Options copy winning LibStub answers "not refused" rather than raising.
local function resetAllRefused()
    return type(H.RefuseInCombat) == "function" and H.RefuseInCombat("defaults", "all") or false
end

local masterRows, masterTail = H.MasterControls({
    prefix           = "",
    page             = PAGE,
    addonName        = "Party Frame Enhanced",
    frameless        = false,
    -- Unlocking IS the preview (options-ui-§15's exemption), so Lock frame takes the library's one
    -- sentence for that, and the note adds what modules/Preview.lua does about combat: NS.AcceptLock
    -- refuses an unlock under InCombatLockdown, and PLAYER_REGEN_DISABLED locks again.
    lockIsPreview    = true,
    notes            = { locked = L["Unlocking is refused in combat, and combat locks it again."] },
    debugConsolePath = DEBUG_CONSOLE_PATH,
    minimapPath      = MINIMAP_PATH,
    defaults         = {
        enabled    = D.enabled,
        visibility = D.visibility,
        scale      = D.scale,
        alpha      = D.alpha,
        locked     = D.locked,
    },
    -- Resolved at click time: modules/Anchor.lua owns the free-placement positions.
    onResetPosition  = function()
        if NS.Anchor and NS.Anchor.ResetPositions then NS.Anchor.ResetPositions() end
    end,
    onResetAll       = function()
        if resetAllRefused() then return end
        StaticPopup_Show("PARTYFRAMEENHANCED_RESET_ALL")
    end,
})

-- The composer emits data; the host's onChange is attached by PATH, so an upstream reorder cannot
-- move a handler onto the wrong row. Scale and alpha need nothing extra: the seam publishes CONFIG
-- ("master") and every element restyles from it.
local masterOnChange = {
    -- THE ONE WRITE SEAM'S ONE EFFECT (slash-commands-§7). The checkbox, `/pfe enable`,
    -- `/pfe disable` and `/pfe set enabled …` all arrive here, and all they do is take or release
    -- the `disabled` hold on the addon's single latch. The stand-down and the stand-up publish
    -- VISIBILITY themselves, so there is nothing else for this row to do — and nothing here holds a
    -- second copy of the state the checkbox and the verbs would then be free to disagree about.
    enabled    = function(v) NS.ApplyEnabled(v) end,
    visibility = function() NS.PublishVisibility() end,
    -- Unlocking IS preview mode (preview-mode), and the only switch for it: options-ui-§15 exempts
    -- this addon from a Test mode row because unlocking already raises the stand-in and paints the
    -- placeholders. modules/Preview.lua owns what that means.
    locked     = function(v) if NS.OnLockChanged then NS.OnLockChanged(v) end end,
    -- Declared empty on purpose: the console's own set() is the whole act.
    [DEBUG_CONSOLE_PATH] = function() end,
    -- Likewise: the stamped set() stores `hide` and moves the button, and nothing this addon
    -- draws reads the minimap table.
    [MINIMAP_PATH] = function() end,
}

for _, row in ipairs(masterRows) do
    local fn = masterOnChange[row.path]
    if fn then row.onChange = fn end
    local own = ownStorage[row.path]
    if own then row.get, row.set = own.get, own.set end
    if not row.sessionOnly then row.section = "master" end
    -- An unlock is refused at the seam, before it is stored — in combat, with the addon disabled,
    -- or during a perf-run suspend (modules/Preview.lua). Those three refusals came off the removed
    -- Test mode row, which would not start under any of them.
    if row.path == "locked" then
        row.validate = function(v) return not NS.AcceptLock or NS.AcceptLock(v) end
    end
end
NS.RegisterSchemaRows(masterRows)

NS.RegisterSchemaRows({
    NS.WithDefault{
        path    = "general.provider",
        page    = PAGE,
        group   = SHARED_GROUP,
        subgroup = PARTY_SUB,
        order   = 10,
        type    = "string",
        label   = L["Frame system"],
        desc    = L["Which party frames the elements attach to. Automatic uses EllesmereUI's party frames when they are shown and Blizzard's otherwise."],
        default = D.general.provider,
        values  = { auto = L["Automatic"], blizzard = L["Blizzard"], ellesmere = L["EllesmereUI"] },
        sorting = { "auto", "blizzard", "ellesmere" },
    },
    NS.WithDefault{
        path    = "general.includePlayer",
        page    = PAGE,
        group   = SHARED_GROUP,
        subgroup = PARTY_SUB,
        order   = 20,
        type    = "bool",
        label   = L["Include my own row"],
        desc    = L["Show a cast bar, target frame and pet frame for yourself too, wherever your party frames show you (and always in free placement)."],
        default = D.general.includePlayer,
    },
    NS.WithDefault{
        path    = "general.strata",
        page    = PAGE,
        group   = SHARED_GROUP,
        subgroup = PARTY_SUB,
        order   = 40,
        type    = "string",
        label   = L["Frame strata"],
        desc    = L["Which layer the cast bars, target frames and pet frames draw on. Match party frames puts them on your party frames' layer, just above them, so windows that cover your party frames cover these too. Pick a higher layer if something hides them."]
            .. " " .. strataTooltip(),
        default = D.general.strata,
        values  = STRATA_VALUES,
        sorting = { "auto", "background", "low", "medium", "high", "dialog" },
    },
})

-- The Out-of-range fade subsection (PFE#13): the mode, then one opacity per feature, read only by Own
-- range check, so the three dim on the other two modes (modules/RangeFade.lua).
local FADE_SUB = L["Out-of-range fade"]
local function notOwn() return NS.RangeFade == nil or NS.RangeFade.Setting() ~= "own" end

local OPACITY_TAIL = L["Needs Out-of-range fade set to Own range check."] .. " "
    .. L["Multiplied by Master opacity on the General page > Master controls."]

local function opacityRow(path, order, label, desc)
    return NS.WithDefault{
        path       = path,
        page       = PAGE,
        group      = SHARED_GROUP,
        subgroup   = FADE_SUB,
        order      = order,
        type       = "number",
        label      = label,
        desc       = desc,
        tail       = OPACITY_TAIL,
        default    = D.general[path:match("[^.]+$")],
        isPercent  = true,
        min        = 0,
        max        = 1,
        step       = 0.05,
        disabledIf = notOwn,
    }
end

NS.RegisterSchemaRows({
    NS.WithDefault{
        path    = "general.rangeFadeMode",
        page    = PAGE,
        group   = SHARED_GROUP,
        subgroup = FADE_SUB,
        order   = 42,
        type    = "string",
        solo    = true,
        label   = L["Out-of-range fade"],
        desc    = L["How each party member's cast bar, target frame and pet frame fade when the member is out of range. Copy party frame draws them as faded as their party frame; Blizzard's classic party frames don't fade, so there they fade to half opacity past about 40 yards. Own range check measures the range with one of your own spells (a heal, or a resurrect for a dead member) and fades each kind of element to its own opacity. Off never fades them."],
        default = D.general.rangeFadeMode,
        values  = { off = L["Off"], copy = L["Copy party frame"], own = L["Own range check"] },
        sorting = { "off", "copy", "own" },
    },
    opacityRow("general.rangeAlphaCast", 44, L["Cast bar opacity"],
        L["Opacity of a party member's cast bar while they are out of your range."]),
    opacityRow("general.rangeAlphaTarget", 46, L["Target frame opacity"],
        L["Opacity of a party member's target frame while the member is out of your range. The range is to the member, not to their target."]),
    opacityRow("general.rangeAlphaPet", 48, L["Pet frame opacity"],
        L["Opacity of a party member's pet frame while the member is out of your range."]),
})

-- The Health updates subsection: one switch and one pace for both unit-button features, so target and pet
-- frames can never disagree. Pet frames follow the switch only; their health comes from the game's
-- own events, so the pace is the target ticker's.
local HEALTH_SUB = L["Health updates"]

-- The target ticker's pace has a second reader: Show target of target, repainted by the same timer
-- while Update health is off (modules/TargetFrames.lua, tickerWanted). It is a style row, so any one
-- unit's own style can have it on. Nothing reads the pace only when neither wants the timer.
local function paceUnread()
    if NS.GetSetting("general.updateHealth") == true then return false end
    for _, unit in ipairs(NS.Units.LIST) do
        if NS.UnitStyle.For("target", unit).showToT then return false end
    end
    return true
end

NS.RegisterSchemaRows({
    NS.WithDefault{
        path    = "general.updateHealth",
        page    = PAGE,
        group   = SHARED_GROUP,
        subgroup = HEALTH_SUB,
        order   = 50,
        type    = "bool",
        label   = L["Update health"],
        desc    = L["Track health on target and pet frames. Off: their bars stay full with no percent, and no health updates run."],
        default = D.general.updateHealth,
    },
    NS.WithDefault{
        path       = "general.tickInterval",
        page       = PAGE,
        group      = SHARED_GROUP,
        subgroup   = HEALTH_SUB,
        order      = 60,
        type       = "number",
        label      = L["Target health update interval (seconds)"],
        desc       = L["How often a shown target frame's health is updated. Also the pace of Show target of target. A lower value is smoother and costs more. Pet frames follow the game's own health events."],
        tail       = L["Needs Update health or Show target of target (Target Frames > Text)."],
        default    = D.general.tickInterval,
        min        = 0.1,
        max        = 1.0,
        step       = 0.05,
        disabledIf = paceUnread,
    },
})

-- ── General > Window (LibKa0s#98, FF-2) ───────────────────────────────────────────────────────
--
-- The window fade: the library's three rows, O.FadeRows, under `general` (the profile block
-- defaults/Profile.lua seeds): Fade windows and displays, Fade-in duration (s) and Fade-out duration
-- (s), the two sliders dimmed while the fade is off. Then Tool window scale (LibKa0s#167), the size of
-- the library's own windows, which no switch dims. Registered after All elements and before the Skin
-- rows, so the strip reads Master controls, All elements, Window, then Skin (standard v2.133.0
-- options-ui: Window after the schema-drawn General tabs, before Skin and Keybindings). Each row's
-- onChange is a declared no-op: the library reads the values at every show and hide
-- (core/FadeSetup.lua registers the getter), so a write needs no repaint, and the scale row's own
-- onChange resizes the open windows before it calls this one. The `order`s are stamped
-- here because NS.SchemaForPage sorts a group by order and the library's rows carry none. Without the
-- library the stub's FadeRows answers no rows (settings/OptionsSetup.lua).
--
-- The scale row's tooltip names what TOOL_SCALE lists (LibKa0s#179): the library windows this addon opens
-- and no others, so one added here one day joins the list. The Sim major is read for sample names alone,
-- so no simulator. masterScale because Master controls hold a Master scale row.
do
    local TOOL_SCALE = {
        windows = { "debugConsole", "copy", "performance", "skinPicker" },
        masterScale = true,
    }
    local windowRows = H.FadeRows({ base = "general", toolScale = TOOL_SCALE, onChange = function() end })
    for i, row in ipairs(windowRows) do row.order = i * 10 end
    NS.RegisterSchemaRows(windowRows)
end

-- ── the Skin tab's rows (skinning-§2, §3) ─────────────────────────────────────────────────────
--
-- The skin this addon wears, per profile. The tab is the library's O.AppearanceTab, keyed
-- "Appearance" and labeled "Skin", which draws every one of these rows itself (its choice grids,
-- dropdowns and check boxes), so all of them carry `skipRender`; they stay schema rows so the
-- defaults resolve, every reset reaches them, and `/pfe get|set skin.skin` validates against
-- `values`. Their group is the tab's key, so RenderTabbedSchema hands the tab its group's place:
-- after All elements, and last, since this page has no Keybindings tab.
--
-- Each onChange applies ONLY its own half (core/SkinSetup.lua says why): the tab and another
-- addon's "Copy to every Ka0s addon" call the library first, so the write is a no-op, and a bare
-- `/pfe set` still repaints. A write publishes CONFIG("skin"), the path's first segment.
local APPEARANCE = "Appearance"

NS.RegisterSchemaRows({
    {
        path       = "skin.source",
        page       = PAGE,
        group      = APPEARANCE,
        skipRender = true,
        type       = "string",
        label      = L["Skin source"],
        desc       = L["Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI."],
        default    = D.skin.source,
        values     = NS.SKIN_SOURCE_VALUES,
        sorting    = NS.SKIN_SOURCE_SORTING,
        onChange   = function(v) NS.ApplySkinChoice(v, nil) end,
    },
    {
        path       = "skin.skin",
        page       = PAGE,
        group      = APPEARANCE,
        skipRender = true,
        type       = "string",
        label      = L["Skin"],
        desc       = L["The Ka0s skin this addon wears. Changes its bars, text and settings right away."],
        default    = D.skin.skin,
        values     = NS.SKIN_VALUES,
        sorting    = NS.SKIN_SORTING,
        onChange   = function(v) NS.ApplySkinChoice(nil, v) end,
    },
    -- The Scope's two exceptions (LibKa0s-Skin-1.0 minor 5).
    {
        path       = "skin.ignorePanel",
        page       = PAGE,
        group      = APPEARANCE,
        skipRender = true,
        type       = "bool",
        label      = L["Ignore settings panel"],
        desc       = L["Keep this addon's settings panel in the game's own look. Its bars and text still wear the skin."],
        default    = D.skin.ignorePanel,
        onChange   = function(v) NS.ApplySkinIgnore(v, nil) end,
    },
    {
        path       = "skin.ignoreFonts",
        page       = PAGE,
        group      = APPEARANCE,
        skipRender = true,
        type       = "bool",
        label      = L["Ignore fonts"],
        desc       = L["Keep every font in this addon as the game draws it; the HUD keeps each section's own Font. The skin still colors the text."],
        default    = D.skin.ignoreFonts,
        onChange   = function(v) NS.ApplySkinIgnore(nil, v) end,
    },
    -- The Font and texture overrides (LibKa0s-Skin-1.0 minor 6): an LSM key each, "" for the
    -- skin's own. Free text, not a list: a media pack may register its keys after this file loads.
    {
        path       = "skin.font",
        page       = PAGE,
        group      = APPEARANCE,
        skipRender = true,
        type       = "string",
        label      = L["Font"],
        desc       = L["The font this addon's text uses, over the skin's own. Empty keeps the skin's."],
        default    = D.skin.font,
        onChange   = function(v) NS.ApplySkinOverride(v, nil) end,
    },
    {
        path       = "skin.texture",
        page       = PAGE,
        group      = APPEARANCE,
        skipRender = true,
        type       = "string",
        label      = L["Texture"],
        desc       = L["The texture this addon's bars use, over the skin's own. Empty keeps the skin's."],
        default    = D.skin.texture,
        onChange   = function(v) NS.ApplySkinOverride(nil, v) end,
    },
    -- The Font outline (LibKa0s-Skin-1.0 minor 9, ruling D-06), the Skin tab's "Font outline"
    -- dropdown: where the skin outlines this addon's text. The library's three modes, in its order.
    {
        path       = "skin.outline",
        page       = PAGE,
        group      = APPEARANCE,
        skipRender = true,
        type       = "string",
        label      = L["Font outline"],
        desc       = L["Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere."],
        default    = D.skin.outline,
        values     = NS.SKIN_OUTLINE_VALUES,
        sorting    = NS.SKIN_OUTLINE_SORTING,
        onChange   = function(v) NS.ApplySkinOutline(v) end,
    },
    -- The first-run skin picker's memory: set when the picker closes, so it shows once per
    -- profile. Drawn by nothing; a reset puts it back to false.
    {
        path       = "skin.pickerSeen",
        page       = PAGE,
        group      = APPEARANCE,
        skipRender = true,
        type       = "bool",
        label      = L["Skin picker seen"],
        desc       = L["Whether the first-run skin picker was closed on this profile."],
        default    = D.skin.pickerSeen,
    },
})

-- The global reset's confirmation (options-ui-§12): the collection's one wording, verbatim.
StaticPopupDialogs["PARTYFRAMEENHANCED_RESET_ALL"] = {
    text         = L["Reset this profile to the addon's defaults? Everything you have configured or added in it is discarded \226\128\148 your other profiles are not affected."],
    button1      = L["Yes"],
    button2      = L["No"],
    timeout      = 0,
    whileDead    = true,
    hideOnEscape = true,
    OnAccept     = function()
        if resetAllRefused() then return end
        if NS.Helpers and NS.Helpers.RestoreAllDefaults then
            NS.Helpers.RestoreAllDefaults()
            print(L["All settings reset to defaults"])
        else
            print(L["Cannot reset settings \226\128\148 the settings helpers failed to load"])
        end
    end,
}

local function build(mainCategory)
    if not (Settings and Settings.RegisterCanvasLayoutSubcategory) then return nil end

    local ctx = H.CreatePanel("PartyFrameEnhancedGeneralPanel", "General", {
        pageKey         = PAGE,
        defaultsButton  = true,
        defaultsTooltip = L["Restore every General setting on this profile to its default: Master controls, All elements, Window and the Skin tab. Minimap button is not changed."],
    })
    -- Parked: the Defaults button is built on first OnShow (options-ui-§5).
    ctx.panel.defaultsOnClick = function() H.RestoreDefaults(PAGE, ctx) end

    -- The Skin tab (skinning-§3): the library's entry, for the owner core/SkinSetup.lua registered,
    -- with that file's read and write seams, so a pick lands through NS.SetByPath like every other
    -- setting. Its key is the skin rows' group, above.
    local skinTab = H.AppearanceTab({ owner = addonName, get = NS.SkinChoice, set = NS.WriteSkinChoice })

    -- Through SetRenderer, which builds the Defaults button, refuses in combat and draws on first
    -- show (and again when a refresh marked the page dirty) — so the body starts from a clear scroll.
    -- Every draw and every tab click is timed (settings/OptionsSetup.lua, performance-§13). Each
    -- tab is KEPT (LibKa0s OptionsTabbed 4, 01_AUDIT X-1): a click back onto a visited tab shows its
    -- widgets again, values re-read, instead of building them. Every tab redraws faithfully: the
    -- Master controls tail is two stateless buttons and every row has a refresher. That matters:
    -- a profile change (NS.RefreshOptionsView) and a skin change (the library's own) are view
    -- switches (LibKa0s#160), so the kept bodies survive them and only their refreshers re-run.
    -- A row that shows profile state with no refresher would read the old profile. Only a shownWhen
    -- write and /pfe set are structural refreshes, which let the kept tabs go.
    local tails = { [H.MASTER_GROUP] = masterTail }
    local opts = { tabs = { skinTab }, keep = true }
    local function draw(c)
        H.ClearScroll(c)
        H.RenderTabbedSchema(c, PAGE, tails, nil, opts)
    end
    opts.rerender = NS.TimedTabRerender("General", draw)
    H.SetRenderer(ctx, NS.TimedRender("General", draw))

    return Settings.RegisterCanvasLayoutSubcategory(mainCategory, ctx.panel, "General")
end

if NS.RegisterOptionsPage then
    NS.RegisterOptionsPage(PAGE, "General", build)
end
