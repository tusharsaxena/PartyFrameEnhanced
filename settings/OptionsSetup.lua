local addonName, NS = ...

-- settings/OptionsSetup.lua — the LibKa0s-Options-1.0 seam (options-ui-§1). The canvas shell, the
-- widget makers, the flow engine, the header and the scrollbar patch are the library's; this file
-- says where a value lives, which rows belong to which page, how a color is stored, and what a
-- global reset must not touch.
--
-- LOAD-BEARING POSITION: after settings/Slash.lua, before every settings/<page>.lua, because page
-- files call NS.Helpers (composers, LSMValues) at file load.

local print = NS.Print

-- THE ONE ROW NO RESET THIS ADDON SHIPS MAY REWRITE (launcher-§3). Whether the minimap button is
-- shown is a PER-INSTALLATION DISPLAY PREFERENCE, in the same class as the POSITION the player
-- dragged it to — which LibDBIcon keeps in the very same `db.global.minimap` table and which
-- nothing here touches. Nobody has ever wanted *reset my settings* to mean *and put the button back
-- on my minimap, at the default angle*. That is a property of the setting, so it is stated here
-- rather than derived from where the value happens to live.
--
-- A GLOBAL ROW IS THE TEST, and it is this repo's own word for exactly that class: a stored row
-- outside the profile, named by NS.IsGlobalSetting (settings/Schema.lua). Today there is one,
-- `global.minimap.shown` (stored as LibDBIcon's `hide`). The same set is the schema instance's
-- `resetExempt`, which is what vetoes the row from the page-scoped Defaults sweep; this function is
-- the Reset All veto's half.
local function exemptFromReset(row)
    return type(row.path) == "string" and NS.IsGlobalSetting(row.path)
end

-- The one rule about what a global reset leaves alone, named once and enforced twice — by the
-- library through skipRestoreAll, and by the degraded stub's own loop. The global reset IS a profile
-- reset (options-ui-§12), so every profile-backed row is vetoed as well as the Profiles page; what
-- the walk keeps is the sessionOnly rows, which a profile reset cannot reach.
local function vetoedFromResetAll(row)
    if row.page == "profiles" or exemptFromReset(row) then return true end
    return not row.sessionOnly
end

local lib = LibStub and LibStub("LibKa0s-Options-1.0", true)

local descriptor = {
    parentTitle   = "Ka0s Party Frame Enhanced",
    mainPanelName = "PartyFrameEnhancedMainPanel",
    -- The FOLDER name (vararg 1), read by OptionsIdList for its help-mark art via Media.Icon
    -- (LibKa0s#42). Not the title: a wrong name falls back to the client glyph plus a Cfg debug line.
    addonName     = addonName,

    print = function(line) print(line) end,
    debug = function(tag, fmt, ...) NS.Debug(tag, fmt, ...) end,

    -- The single write seam, so a panel change takes exactly the path `/pfe set` takes. A feature
    -- page editing one unit (its banner, PFE#5) hands that unit as the instance id for a per-unit
    -- row, so the read shows the unit's style and the write stores its override (core/UnitStyle.lua).
    get          = function(path) return NS.GetSetting(path, NS.UnitStyle.EditingFor(path)) end,
    -- The seam's answer goes back, true for stored and false for refused: a save box shows whether its
    -- text was stored from it (LibKa0s v1.151.0). This addon has no text row today.
    set          = function(path, value) return NS.SetByPath(path, value, NS.UnitStyle.EditingFor(path)) end,
    -- Forwarded at call time (tests/test_optionssetup.lua observes the Reset All veto through
    -- NS.ApplyDefault). THE MINIMAP EXEMPTION BITES INSIDE IT: `skipRestoreAll` is read by ONE
    -- reset, while the page-scoped *Defaults* button vetoes nothing and hands every row on the page
    -- to this seam — and the composed Minimap button row declares `default = true`. Both panel
    -- resets run inside the bulk bracket, and the schema instance's `resetExempt` refuses the row
    -- there (settings/Schema.lua). Outside a bracket it does not: `/pfe reset global.minimap.shown`
    -- is a player naming one row on purpose rather than a sweep that happened to reach it.
    -- Its false, for a row it left alone, goes back too (LibKa0s v1.151.1).
    applyDefault = function(row) return NS.ApplyDefault(row) end,
    allRows      = function() return NS.Schema end,
    -- `filter` is the page's ctx.unit: the unit a feature page's banner is editing (PFE#5).
    rowsForPage  = function(pageKey, filter) return NS.SchemaForPage(pageKey, filter) end,

    skipRestoreAll = vetoedFromResetAll,

    -- RESET ALL SETTINGS IS A PROFILE RESET (options-ui-§12). AceDB empties the ACTIVE profile only,
    -- the defaults merge back, and OnProfileReset rebuilds every element off one PROFILE message.
    -- Free-placement positions live in the profile, so they come back with it.
    resetProfile = function()
        local db = NS.db
        if db and db.ResetProfile then NS.ResetProfileCounted(db) end
    end,
    -- settings/Profiles.lua ships the AceDBOptions page, so Reset all settings' tooltip names the
    -- equivalence with Profiles → Reset Profile.
    profilesPage = true,

    -- The bulk bracket (debug-logging-§10), always as a pair.
    bulkBegin = function(act, scope) NS.Bulk.Begin(act, scope) end,
    bulkEnd   = function(act, scope, count, err, info) NS.Bulk.End(act, scope, count, err, info) end,

    scheduleTimer = function(fn, delay) return NS.addon:ScheduleTimer(fn, delay) end,
    getLSM        = function() return NS.GetLSM() end,
    -- Idle-time warm-ups (LibKa0s Options 42, performance-§13): every LibSharedMedia face, and
    -- the first-run skin picker's faces, load a few seconds after the loading screen, out of combat,
    -- about 5 ms a frame, once a session for every Ka0s addon, instead of in the first settings
    -- page's or the picker's own frame (01_AUDIT X-7, X-8 and PartyFrameEnhanced row 4).
    fontPreload    = "idle",
    skinPickerWarm = "idle",
    validate      = function() NS.ValidateSchema() end,
    onAceGUI      = function(AceGUI) NS.AceGUI = AceGUI end,

    -- The landing page's body; settings/About.lua decorates BuildMainContent onto the instance.
    buildMain = function(ctx)
        if NS.Helpers and NS.Helpers.BuildMainContent then NS.Helpers.BuildMainContent(ctx) end
    end,

    -- Colors are stored as { r, g, b, a } named keys, the library's default shape — written out
    -- because the stored shape is a contract with the render code.
    colorDecode = function(c)
        if type(c) ~= "table" then c = {} end
        return c.r or 1, c.g or 1, c.b or 1, c.a or 1
    end,
    colorEncode = function(r, g, b, a) return { r = r, g = g, b = b, a = a or 1 } end,
}

-- ── the degradation stub — LOAD-COMPLETING, not member-answering (options-ui-§1) ─────────────
--
-- Page files call into NS.Helpers INSIDE schema-row literals at file load (LSMValues, the five
-- composers). With any of those nil the page file raises, its rows never register, and the CLI and
-- the defaults lose a third of the schema without a word. So this stub publishes every member a
-- page touches at load — measured by deleting one and re-running the library-absent load — keeps the
-- global reset real (the player whose panel will not open is the one who needs it), and makes the
-- rest no-ops. The composers are HOLLOW (options-ui-§1: the no-copy MUST wins over the load-completing
-- one): they answer an empty row list, and tests/test_optionssetup.lua pins the resulting row delta.
-- No widget maker, flow engine, header or LAYOUT constant is copied here.
if not lib then
    local MISSING = NS.LIBKA0S_MISSING .. ", so the settings panel is unavailable."
    local Helpers = {}
    NS.Helpers = Helpers

    Helpers.LSMValues = function() return function() return {} end end

    Helpers.MASTER_GROUP = "Master controls"
    Helpers.ColorPair   = function() return {} end
    Helpers.FontGroup   = function() return {} end
    Helpers.BorderGroup = function() return {} end
    Helpers.BarGroup    = function() return {} end
    Helpers.MasterControls = function() return {}, function() end end
    -- The General > Window tab's three fade rows (LibKa0s v1.134.0, OptionsAppearance minor 9's
    -- O.FadeRows) and Tool window scale: hollow like the composers, so the tab carries no rows without the library and
    -- tests/test_optionssetup.lua's row delta names them.
    Helpers.FadeRows = function() return {} end

    Helpers.RestoreAllDefaults = function()
        NS.Bulk.Run("reset", "all", function(info)
            for _, row in ipairs(NS.Schema or {}) do
                if not vetoedFromResetAll(row) then NS.ApplyDefault(row) end
            end
            local db = NS.db
            if db and db.ResetProfile then
                NS.ResetProfileCounted(db)
                info.profileReset = true
            end
        end)
    end

    -- Reached only from a builder, a render or a user action: a no-op is the honest answer.
    for _, name in ipairs({
        "CreatePanel", "EnsureDefaultsButton", "EnsureScroll", "ClearScroll", "Section",
        "AddSpacer", "AttachTooltip", "InlineButtonPair", "RenderField", "RenderGrid", "RenderRows",
        "RenderSchema", "SessionCheckbox", "RefreshAllPanels", "RestoreDefaults",
        "PatchAlwaysShowScrollbar", "SetRenderer",
        "SetChromeHeight", "TabStrip", "PageHeader", "RenderTabbedSchema",
        "SelectTab", "ChoiceGrid", "IdInput", "IdList", "NavRail",
        "StrataTooltip", "KeybindingsTab", "KeybindRows",
        -- The Skin tab (LibKa0s v1.78.0) and the first-run skin picker (v1.79.0): AppearanceTab is
        -- called at render in the live arm only, and the picker needs the panel, so nil is honest.
        "AppearanceTab", "AppearanceRows", "SkinPicker", "HideSkinPicker",
        -- The one-tab side strip (LibKa0s v1.100.0, OptionsNav minor 7): it draws on a panel, and
        -- there is none without the library.
        "SideTabs",
    }) do
        Helpers[name] = function() end
    end
    -- Kept tabs (LibKa0s v1.137.0, OptionsTabbed minor 4): no body is kept without the library,
    -- so a view switch is just the switch and there is nothing to forget.
    Helpers.ViewSwitch = function(ctx, fn) if type(fn) == "function" then fn(ctx) end end
    Helpers.ForgetTabs = function() end
    -- A kept body's probe (LibKa0s v1.138.0, OptionsTabbed minor 5): no body is kept, so nothing
    -- is probed.
    Helpers.KeepProbe = function() end
    -- A kept body's own objects and later fill (LibKa0s v1.139.0, OptionsTabbed minor 6): with no
    -- body recorded, KeepOwn records nothing and KeepDefer's part just runs the fill.
    Helpers.KeepOwn = function() return false end
    Helpers.KeepDefer = function()
        return function(fn) if type(fn) == "function" then fn() end return true end,
            function() end, false
    end
    -- Unsaved text in a settings box (LibKa0s v1.151.0, OptionsSaveBox minor 1): no box, nothing to forget.
    -- Every profile change calls it (core/PartyFrameEnhanced.lua).
    Helpers.DropSaveDrafts = function() end
    Helpers.ResolveId         = function() return nil end
    Helpers.UnnamedCandidates = function() return nil end
    Helpers.ID_NAME_HINT      = {}
    -- A defaults-tooltip suffix (LibKa0s v1.77.0); no panel draws here, so it is empty.
    Helpers.KEYBINDS_UNCHANGED = ""
    -- The Reset all tooltip (LibKa0s v1.77.0, compose minor 11); inert, so an empty string.
    Helpers.ResetAllTooltip    = function() return "" end
    -- The reserved `skin` verb's act (LibKa0s v1.82.0, OptionsSkinPicker minor 3's O.SkinVerb):
    -- no picker without the library, so it answers why and NS.RunSkinVerb prints the absent line.
    Helpers.SkinVerb = function() return nil, "absent" end
    Helpers.SkinNotice = function() return nil, "unavailable" end
    -- A label's font (LibKa0s v1.85.0, OptionsWidgets minor 43), owed by every Options stub. No
    -- library, no widget to set it on.
    Helpers.LabelFont = function() end
    Helpers.__panels   = function() return {} end
    Helpers.__panelFor = function() return nil end

    NS.RegisterOptionsPage = function() end
    NS.RefreshOptionsPanel = function() end
    NS.RefreshOptionsView = function() end
    NS.RefreshOptionsValues = function() end
    NS.CreateOptionsPanel  = function() print(MISSING) end
    NS.OpenOptionsPanel    = function() print(MISSING) end
    return
end

-- ── the live wiring ───────────────────────────────────────────────────────────────────────────

-- NS.Helpers IS the library instance, decorated in place, never a copy-across (options-ui-§1).
NS.Helpers = lib:New(descriptor)
local Helpers = NS.Helpers

NS.RegisterOptionsPage = function(key, name, builder) Helpers.RegisterOptionsPage(key, name, builder) end
NS.CreateOptionsPanel  = function() Helpers.CreateOptionsPanel() end
-- With a page key, that page (a holder's settings mark, modules/Anchor.lua); with none, the landing page.
NS.OpenOptionsPanel    = function(pageKey) Helpers.OpenOptionsPanel(pageKey) end
NS.RefreshOptionsPanel = function() Helpers.RefreshAllPanels() end
-- The same refresh run as a view switch for every page (LibKa0s#160, OptionsTabbed minor 5): a
-- profile change and the banner's unit switch move nothing structural, so a kept tab body survives
-- them and is re-shown with its values re-read, where a plain RefreshAllPanels lets it go.
NS.RefreshOptionsView = function() Helpers.ViewSwitch(nil, Helpers.RefreshAllPanels) end
-- The in-place tier (RefreshScalars): widgets re-read their values and nothing is rebuilt. What a
-- write that changes no page's shape needs, the lock among them (modules/Preview.lua).
NS.RefreshOptionsValues = function() Helpers.RefreshScalars() end

-- ── the open timer on the settings pages (performance-§13, LibKa0s DebugLog minor 26) ─────────
--
-- Each page draw and each tab click goes through the console's open timer, so `/pfe debug` prints a
-- [TIMING] line with the real ms in game, which the offline mocks cannot give (tests/perf.lua holds the
-- widget counts). A page's first draw is an "open" (50 ms budget). A later draw (a banner switch, a
-- structural refresh) and a tab click are each a "transition" (16 ms). The console is resolved at
-- call time; the stub's timer measures nothing.

local function settingsTimer(label, kind)
    return NS.DebugLog:OpenTimer("settings " .. label, kind)
end

--- `fn(ctx)`, a page's render, wrapped in the timer. The ctx remembers that it was drawn once.
function NS.TimedRender(title, fn)
    return function(c)
        local kind = c.__timedOnce and "transition" or "open"
        c.__timedOnce = true
        local t = settingsTimer(title, kind)
        fn(c)
        t:Done()
    end
end

--- A tabbed page's `rerender` (OptionsTabbed minor 8): `draw(ctx)`, the clear and the tabbed
--- render the library would run itself, inside a timer named for the tab clicked. The library runs
--- it as a view switch, as it runs its own.
function NS.TimedTabRerender(title, draw)
    return function(c)
        local t = settingsTimer(title .. " tab " .. tostring(c.activeTab), "transition")
        draw(c)
        t:Done()
    end
end
