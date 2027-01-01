local _, NS = ...

-- defaults/Profile.lua — every profile default, and the only place one is written (savedvariables-§2).
-- NS.defaults.profile holds the master controls and every feature section (general, castbar, target,
-- pet); NS.defaults.global below holds the account-wide rows.

NS.defaults = NS.defaults or {}

NS.defaults.profile = {
    -- Master controls (options-ui-§15). The debug console row is session state and stores nothing.
    -- Locked by default: unlocking turns on preview mode, which a first login must not start in.
    enabled    = true,
    visibility = "always",
    scale      = 1.0,
    alpha      = 1.0,
    locked     = true,

    -- The skin this addon wears (skinning-§2: per addon, per profile), drawn by the library's Skin
    -- tab on the General page (core/SkinSetup.lua). Ka0s Default, the look before skins. The Scope:
    -- the settings panel left the client's, the fonts skinned (the owner's call for LootHistory,
    -- 2026-10-27). The Font and texture overrides: an LSM key each, "" for the skin's own.
    -- `outline`, the Font outline (LibKa0s v1.82.0, ruling D-06): "all" text, "hud" text only (the
    -- default since v1.83.0, D-10), "off".
    -- `pickerSeen`: the first-run skin picker was closed on this profile, so every profile, old or
    -- new, shows it once (ruling O3 of the 2026-10-29 rollout).
    skin = {
        -- The client's default skin: WoW Forever on the Forever client, Ka0s Default on Retail (skinning-§2).
        source = "ka0s", skin = NS.DEFAULT_SKIN or "ka0s", ignorePanel = true, ignoreFonts = false,
        font = "", texture = "", outline = "hud", pickerSeen = false,
        -- This profile has been through the one step onto the skin (core/Database.lua,
        -- NS.ResetProfileToSkin). False until it has; the step sets it. No schema row, so no Defaults
        -- button can put it back and run the step again over a companion the player turned off.
        fullSkinReset = false,
    },

    general = {
        provider      = "auto",   -- "auto" | "blizzard" | "ellesmere"
        includePlayer = true,
        -- The out-of-range fade (modules/RangeFade.lua, PFE#13): "off" | "copy" (Copy party frame:
        -- each unit's elements take its party frame's alpha) | "own" (Own range check: this addon's
        -- spell check, each feature at its own opacity below). v7 (core/Database.lua) moved the old
        -- `rangeFade = false` here as "off".
        rangeFadeMode    = "copy",
        rangeAlphaCast   = 0.5,
        rangeAlphaTarget = 0.5,
        rangeAlphaPet    = 0.5,
        -- Where the elements stack (modules/RangeFade.lua). "auto" copies each unit's party frame's
        -- strata and sits just above it; otherwise "background" | "low" | "medium" | "high" | "dialog".
        strata        = "auto",
        -- Health updates, shared by target and pet frames. Off: their bars are drawn full with no
        -- percent, the target ticker never runs and no pet health event is registered.
        -- tickInterval paces the target ticker only: compound tokens (partyNtarget) get no
        -- UNIT_HEALTH (design spec §6.3); pets update from their own events.
        updateHealth  = true,
        tickInterval  = 0.2,
        -- The window fade (LibKa0s#98; General > Window): preview's stand-in and the library's own
        -- windows (debug console, copy window, performance panel; the skin picker fades in only) fade in on
        -- show and out on hide. The library's defaults (W.FADE_DEFAULTS): on, 0.2 s in, 0.2 s out; 0 s is no fade.
        -- Profile-scoped and additive, so no schema step: AceDB fills them in.
        fade          = true,
        fadeIn        = 0.2,
        fadeOut       = 0.2,
        toolScale     = 1,     -- the scale of the library's own windows (Tool window scale, LibKa0s#167)
    },

    castbar = {
        enabled = true,

        -- Position (settings/ElementRows.lua). Attached: TOP to TOP at no offset, so the bar lies
        -- OVER the party frame rather than under it, spanning its width (matchWidth). Under the
        -- frame it competed for space with whatever the player has below their party; over it, the
        -- cast is read in the same glance as the health it belongs to.
        -- `position` is the free-placement holder's anchor, owned by modules/Anchor.lua; nil means
        -- the default spot.
        anchorMode = "attached", point = "TOP", relativePoint = "TOP",
        offsetX = 0, offsetY = 0, matchWidth = true,
        width = 140, height = 16, growth = "DOWN", spacing = 4,
        position = nil,

        -- The three `*FromSkin` companions (barTexture, borderStyle, font) are the composer's "Use the
        -- skin's ..." rows (skinning-§6): true, so a new or reset profile draws the skin's bar
        -- texture, border style and HUD face, as an adopted one does after the v2 reset (X3 of the
        -- 2026-10-29 rollout). The picks beside them stay stored, and come back when one is turned off.
        -- The colors and the shadow have companions too (FS-PF-FLIP, the owner's ruling of 2026-11-01,
        -- causes D2, D3, D4 and D6): fill `pf.castFill` and its kin, background `pf.barBg`, border
        -- `bar.border`, text `hud.text`, shadow `hud.shadow`. Each swatch beside one is kept the same
        -- way. A class color comes first, and a cast-state or reaction color has no companion.
        -- Bar: the canonical block (the fill is the plain-cast color), then the cast-state palette.
        barTexture = "Ka0s Default", barTextureFromSkin = true, barAlpha = 1.0,
        barColor = { r = 1.0, g = 0.7, b = 0.0, a = 1.0 }, useClassColorBar = false, barColorFromSkin = true,
        channelColor         = { r = 0.3, g = 0.7, b = 1.0, a = 1.0 },
        empowerColor         = { r = 0.8, g = 0.5, b = 1.0, a = 1.0 },
        uninterruptibleColor = { r = 0.6, g = 0.6, b = 0.6, a = 1.0 },
        failedColor          = { r = 0.9, g = 0.2, b = 0.2, a = 1.0 },
        bgColor = { r = 0.0, g = 0.0, b = 0.0, a = 0.6 }, useClassColorBg = false, bgColorFromSkin = true,

        -- Border: off, as AuraMaster's, because a skin's None defers to Show border and the stored
        -- style and thickness (S.BarBorder), so true would draw them on every untouched profile and
        -- move Ka0s Default's look. A skin with a real style draws it whatever this says.
        borderShow = false, borderStyle = "Blizzard Tooltip", borderStyleFromSkin = true, borderSize = 8,
        borderColor = { r = 0.0, g = 0.0, b = 0.0, a = 1.0 }, useClassColorBorder = false, borderColorFromSkin = true,

        -- Text
        font = "Ka0s Prototype", fontFromSkin = true, fontSize = 11,
        fontColor = { r = 1.0, g = 1.0, b = 1.0, a = 1.0 }, useClassColorFont = false, fontColorFromSkin = true,
        -- Font flags: "@skin", From skin (LibKa0s v1.82.0, ruling D-07): the Skin tab's Font
        -- outline decides; a picked flag wins. v3 (core/Database.lua) moved a stored OUTLINE here.
        fontFlags = "@skin", fontShadow = false, fontShadowFromSkin = true,
        showName = true, showTime = true,
        -- The cast's target after the spell's name (PFE#6): off by default.
        showTarget = false,

        -- Icon and marks
        showIcon = true, iconSide = "LEFT", showShield = true, showSpark = true,
        -- Empowered casts' stage marks (PFE#4): Retail only, inert on Forever.
        showEmpowerStages = true,

        -- Behavior, in seconds: how long an interrupted or failed cast stays up, and how long a bar
        -- takes to fade out while fadeOut is on (modules/CastBars.lua).
        fadeOut = true, holdDuration = 0.5, fadeDuration = 0.3,
    },

    target = {
        enabled = true, clickToTarget = true,

        -- Attached: to the right of the party frame, its top edge level with the frame's.
        anchorMode = "attached", point = "TOPLEFT", relativePoint = "TOPRIGHT",
        offsetX = 4, offsetY = 0, matchWidth = false,
        width = 110, height = 20, growth = "DOWN", spacing = 4,
        position = nil,

        barTexture = "Ka0s Default", barTextureFromSkin = true, barAlpha = 1.0,
        barColor = { r = 0.25, g = 0.75, b = 0.25, a = 1.0 }, useClassColorBar = false, barColorFromSkin = true,
        -- NPCs by their reaction to you; a secret reaction reads as hostile.
        colorReaction = true,
        hostileColor  = { r = 0.85, g = 0.20, b = 0.20, a = 1.0 },
        neutralColor  = { r = 0.90, g = 0.80, b = 0.20, a = 1.0 },
        friendlyColor = { r = 0.25, g = 0.75, b = 0.25, a = 1.0 },
        bgColor = { r = 0.0, g = 0.0, b = 0.0, a = 0.6 }, useClassColorBg = false, bgColorFromSkin = true,

        borderShow = false, borderStyle = "Blizzard Tooltip", borderStyleFromSkin = true, borderSize = 8,
        borderColor = { r = 0.0, g = 0.0, b = 0.0, a = 1.0 }, useClassColorBorder = false, borderColorFromSkin = true,

        font = "Ka0s Prototype", fontFromSkin = true, fontSize = 10,
        fontColor = { r = 1.0, g = 1.0, b = 1.0, a = 1.0 }, useClassColorFont = false, fontColorFromSkin = true,
        fontFlags = "@skin", fontShadow = false, fontShadowFromSkin = true,
        showName = true, showPercent = true,

        -- The marker's center sits on this point of the bar, nudged by the offsets (before Master
        -- scale). TOP, 0, 0 puts it half over the bar's top edge, centered, clear of the name. Its
        -- size is in pixels, and 0 is the bar's own height.
        showMarker = true, markerPoint = "TOP", markerOffsetX = 0, markerOffsetY = 0, markerSize = 0,

        -- PFE#7, off by default: the target's own target as a text line below or above the bar. (PFE-7's
        -- harmful auras were removed, PFE-7b; the v8 migration step deletes their stored keys.)
        showToT = false, totPoint = "BOTTOM",
    },

    pet = {
        enabled = true, clickToTarget = true,

        -- Attached: OUT TO THE RIGHT of the party frame, under the target frame that sits there.
        -- TOPLEFT to TOPRIGHT puts the column beside the frame instead of below it, and the -20
        -- drop clears the target frame's own row; the +4 is the gutter between the two columns.
        anchorMode = "attached", point = "TOPLEFT", relativePoint = "TOPRIGHT",
        offsetX = 4, offsetY = -20, matchWidth = false,
        width = 80, height = 14, growth = "DOWN", spacing = 4,
        position = nil,

        barTexture = "Ka0s Default", barTextureFromSkin = true, barAlpha = 1.0,
        barColor = { r = 0.35, g = 0.70, b = 0.35, a = 1.0 }, useClassColorBar = false, barColorFromSkin = true,
        bgColor = { r = 0.0, g = 0.0, b = 0.0, a = 0.6 }, useClassColorBg = false, bgColorFromSkin = true,

        borderShow = false, borderStyle = "Blizzard Tooltip", borderStyleFromSkin = true, borderSize = 8,
        borderColor = { r = 0.0, g = 0.0, b = 0.0, a = 1.0 }, useClassColorBorder = false, borderColorFromSkin = true,

        font = "Ka0s Prototype", fontFromSkin = true, fontSize = 9,
        fontColor = { r = 1.0, g = 1.0, b = 1.0, a = 1.0 }, useClassColorFont = false, fontColorFromSkin = true,
        fontFlags = "@skin", fontShadow = false, fontShadowFromSkin = true,
        showName = true, showPercent = false,

        -- As the target frame's: the marker's center on this point of the bar, nudged by the offsets.
        showMarker = true, markerPoint = "TOP", markerOffsetX = 0, markerOffsetY = 0, markerSize = 0,
    },
}

NS.defaults.global = {
    -- The account-wide schema stamp NS:RunMigrations walks from (savedvariables-§1). 0, never the
    -- current version: AceDB strips a value equal to its default at logout, so a current-version
    -- default never persists, and AceDB backfills a declared default onto a store with no stamp,
    -- which would mark it as already migrated (WS-03). The runner owns the stamp and writes
    -- NS.SCHEMA_VERSION (core/Database.lua) after the walk.
    schemaVersion = 0,

    -- LibDBIcon's OWN table, and the only record of whether the minimap button is shown
    -- (launcher-§3). `hide` is the library's key and its sense is HIDDEN, while the Master controls
    -- row says SHOWN -- the inversion happens once, at the write seam settings/General.lua registers.
    -- A second `show` key beside it would be one state recorded twice, free to disagree the first
    -- time either was used (anti-pattern #81).
    --
    -- GLOBAL rather than profile, and that is the decision rather than an accident. The ring of
    -- buttons around the minimap is furniture the player arranged once: a profile switch must not
    -- move it, and options-ui-§12's *Reset all settings* -- a profile reset by definition -- must not
    -- un-hide a button they deliberately hid. Declaring the default here is what materializes the
    -- table; LibDBIcon writes `minimapPos` into the same table when the player drags the button, and
    -- architecture-§5 governs both writes.
    minimap = { hide = false },
}
