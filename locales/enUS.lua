local _, NS = ...

-- locales/enUS.lua — the canonical locale (localization-§1).
--
-- A metatable fallback returns the key itself, so an unlisted English string still renders and a
-- missing key never errors. Keys are the English source strings; the right-hand side is identical
-- until a translation file (deDE.lua, …) copies this one, gates on GetLocale() and changes it.
--
-- Every label and tooltip this addon authors has its key here. Labels the library's composers emit
-- (Master controls, font/border/bar groups) are the library's own strings and are not listed.

local L = setmetatable(NS.L or {}, { __index = function(_, k) return k end })
NS.L = L

-- The skin companions of the HUD's colors and shadow (settings/ElementRows.lua)
for _, s in ipairs({
    "Use the skin's color", "Use the skin's shadow",
    "Draw the fill in the skin's color. Bar color is not read while this is on, and Use class color comes first.",
    "Draw the background in the skin's color. Background color is not read while this is on, and Use class color comes first.",
    "Draw the border in the skin's color. Border color is not read while this is on, and Use class color comes first.",
    "Draw the text in the skin's color. Font color is not read while this is on, and Use class color comes first.",
    "Draw the skin's text shadow. Font shadow is not read while this is on.",
}) do L[s] = s end

-- General page
L["All elements"] = "All elements"
L["Party frames"] = "Party frames"
L["Frame system"] = "Frame system"
L["Which party frames the elements attach to. Automatic uses EllesmereUI's party frames when they are shown and Blizzard's otherwise."] =
    "Which party frames the elements attach to. Automatic uses EllesmereUI's party frames when they are shown and Blizzard's otherwise."
L["Automatic"] = "Automatic"
L["Blizzard"] = "Blizzard"
L["EllesmereUI"] = "EllesmereUI"
L["Include my own row"] = "Include my own row"
L["Show a cast bar, target frame and pet frame for yourself too, wherever your party frames show you (and always in free placement)."] =
    "Show a cast bar, target frame and pet frame for yourself too, wherever your party frames show you (and always in free placement)."
L["Frame strata"] = "Frame strata"
L["Which layer the cast bars, target frames and pet frames draw on. Match party frames puts them on your party frames' layer, just above them, so windows that cover your party frames cover these too. Pick a higher layer if something hides them."] =
    "Which layer the cast bars, target frames and pet frames draw on. Match party frames puts them on your party frames' layer, just above them, so windows that cover your party frames cover these too. Pick a higher layer if something hides them."
L["Match party frames"] = "Match party frames"
L["Low"] = "Low"
L["Medium"] = "Medium"
L["High"] = "High"
L["Dialog"] = "Dialog"

-- The Out-of-range fade subsection (settings/General.lua, PFE#13)
for _, str in ipairs({
    "Out-of-range fade", "Off", "Copy party frame", "Own range check",
    "Cast bar opacity", "Target frame opacity", "Pet frame opacity",
    "How each party member's cast bar, target frame and pet frame fade when the member is out of range. Copy party frame draws them as faded as their party frame; Blizzard's classic party frames don't fade, so there they fade to half opacity past about 40 yards. Own range check measures the range with one of your own spells (a heal, or a resurrect for a dead member) and fades each kind of element to its own opacity. Off never fades them.",
    "Opacity of a party member's cast bar while they are out of your range.",
    "Opacity of a party member's target frame while the member is out of your range. The range is to the member, not to their target.",
    "Opacity of a party member's pet frame while the member is out of your range.",
    "Needs Out-of-range fade set to Own range check.",
    "Multiplied by Master opacity on the General page > Master controls.",
}) do L[str] = str end

-- The Skin tab's rows (settings/General.lua) and the skin seam (core/SkinSetup.lua). The tab's own
-- words are the library's (LibKa0s OptionsAppearance's APPEARANCE_STRINGS).
L["Skin source"] = "Skin source"
L["Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI."] =
    "Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI."
L["Skin"] = "Skin"
L["The Ka0s skin this addon wears. Changes its bars, text and settings right away."] =
    "The Ka0s skin this addon wears. Changes its bars, text and settings right away."
L["Ignore settings panel"] = "Ignore settings panel"
L["Keep this addon's settings panel in the game's own look. Its bars and text still wear the skin."] =
    "Keep this addon's settings panel in the game's own look. Its bars and text still wear the skin."
L["Ignore fonts"] = "Ignore fonts"
L["Keep every font in this addon as the game draws it; the HUD keeps each section's own Font. The skin still colors the text."] =
    "Keep every font in this addon as the game draws it; the HUD keeps each section's own Font. The skin still colors the text."
L["Texture"] = "Texture"
L["The font this addon's text uses, over the skin's own. Empty keeps the skin's."] =
    "The font this addon's text uses, over the skin's own. Empty keeps the skin's."
L["The texture this addon's bars use, over the skin's own. Empty keeps the skin's."] =
    "The texture this addon's bars use, over the skin's own. Empty keeps the skin's."
-- The reserved `skin` verb's help: LibKa0s's SKIN_PICKER_STRINGS.VERB_HELP, one wording for every host.
L["Choose a skin: open the skin picker"] = "Choose a skin: open the skin picker"
L["Font outline"] = "Font outline"
L["Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere."] =
    "Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere."
L["Skin picker seen"] = "Skin picker seen"
L["Whether the first-run skin picker was closed on this profile."] =
    "Whether the first-run skin picker was closed on this profile."
L["Reload your interface (/reload) to finish changing the skin."] =
    "Reload your interface (/reload) to finish changing the skin."

-- Shared element rows (settings/ElementRows.lua)
for _, key in ipairs({
    "General", "Position", "Attached to party frames", "Free placement", "Size",
    "Border", "Text", "Font", "Bar", "Fill", "Background", "Background color", "Icon",
    "Top left", "Top", "Top right", "Left", "Center", "Right", "Bottom left", "Bottom", "Bottom right",
    "Attach to party frames", "Down", "Up",
    "Anchor mode", "Attach each element to its party member's frame, or keep all five in one stack you place yourself.",
    "Match party frame width", "Needs Anchor mode set to Attach to party frames.",
    "Anchor point",
    "Party frame point", "The point on the party frame it is pinned to.",
    "X offset (px)", "Horizontal offset from the anchor, in pixels.",
    "Y offset (px)", "Vertical offset from the anchor, in pixels.",
    "Growth direction", "Spacing (px)", "Width (px)", "Height (px)",
    "Width of each cast bar, in pixels. Not read while Match party frame width stretches it.",
    "Height of each cast bar, in pixels.",
    "Stretch each cast bar across its party frame, edge to edge. Width (px) is not read while this does.",
    "The point of each cast bar pinned to its party frame.",
    "Which way new cast bars are added to the stack.",
    "Gap between the cast bars in the stack, in pixels.",
    "Width of each target frame, in pixels. Not read while Match party frame width stretches it.",
    "Height of each target frame, in pixels.",
    "Stretch each target frame across its party frame, edge to edge. Width (px) is not read while this does.",
    "The point of each target frame pinned to its party frame.",
    "Which way new target frames are added to the stack.",
    "Gap between the target frames in the stack, in pixels.",
    "Width of each pet frame, in pixels. Not read while Match party frame width stretches it.",
    "Height of each pet frame, in pixels.",
    "Stretch each pet frame across its party frame, edge to edge. Width (px) is not read while this does.",
    "The point of each pet frame pinned to its party frame.",
    "Which way new pet frames are added to the stack.",
    "Gap between the pet frames in the stack, in pixels.",
}) do L[key] = key end

-- Cast bars (settings/CastBars.lua, modules/CastBars.lua)
for _, key in ipairs({
    "Enable cast bars", "Turn cast bars on: one for each party member, and for you when your own row is included. While it is off, none are shown and no casts are followed.",
    "Fade out when a cast ends",
    "Fade the bar out when a cast ends, including after an interrupted cast's hold, instead of hiding it at once.",
    "Interrupt hold duration (seconds)",
    "How long an interrupted or failed cast stays on its bar. 0 hides or fades it at once.",
    "Cast fade duration (seconds)", "How long a cast bar takes to fade out when a cast ends.",
    "Needs Fade out when a cast ends.",
    "Normal cast color", "Cast state colors",
    "Channel color", "The color the bar is drawn in while channeling.",
    "Empowered color", "The color the bar is drawn in while charging an empowered spell.",
    "Can't be interrupted color", "The color the bar is drawn in for a cast that cannot be interrupted.",
    "Interrupted color", "The color the bar is drawn in while an interrupted or failed cast is held.",
    "Shown text", "Show spell name", "Show the spell's name on the bar.",
    "Show cast target",
    "Show who the spell is aimed at, after its name (Flash Heal \194\187 Tank), in their class color when the game says. Nothing shows for a spell with no target.",
    "Show time left", "Show the seconds left on the cast, at the bar's right end.",
    "Show spell icon", "Show the spell's icon at one end of the bar.",
    "Icon side", "Which end of the bar the icon sits at.", "Needs Show spell icon.",
    "Show shield", "Show a small shield on a cast that cannot be interrupted.",
    "Show spark", "Show a bright edge where the fill ends.",
    "Show empower stages",
    "Show a thin mark at the end of each stage of an empowered spell (Evoker).",
    "Draw the fill in the skin's color. Normal cast color is not read while this is on, and Use class color comes first.",
    "Restore every Cast Bars setting on this profile to its default: every tab, and each unit's own style.",
    -- Fallbacks for the client's own localized INTERRUPTED / FAILED globals.
    "Interrupted", "Failed",
    "Preview cast", "Preview cast with a long spell name", "Preview channel", "Preview empower",
}) do L[key] = key end

-- Target and pet frames (settings/TargetFrames.lua, settings/PetFrames.lua, the modules)
for _, key in ipairs({
    "Enable target frames", "Turn target frames on: one for each party member's target, and for yours when your own row is included. While it is off, none are shown and no targets are followed.",
    "Click to target", "Left-click a target frame to target that unit yourself. Applied out of combat.",
    "Target health update interval (seconds)",
    "Reaction colors", "Color NPCs by reaction",
    "Color a non-player target by how it feels about you. When the game hides that, the hostile color is used.",
    "Hostile color", "The color the bar is drawn in for a hostile NPC. Needs Color NPCs by reaction.",
    "Neutral color", "The color the bar is drawn in for a neutral NPC. Needs Color NPCs by reaction.",
    "Friendly color", "The color the bar is drawn in for a friendly NPC. Needs Color NPCs by reaction.",
    "Show name", "Show the target's name on the bar.", "Show the pet's name on the bar.",
    "Show health percent",
    "Show the target's health as a percentage, at the bar's right end.",
    "Show the pet's health as a percentage, at the bar's right end.",
    "Needs Update health (the General page > All elements).",
    "Marker", "Show raid marker", "The target's raid marker, when it has one.",
    "Restore every Target Frames setting on this profile to its default: every tab, and each unit's own style.",
    "Enable pet frames", "Turn pet frames on: one for each party member's pet, and for yours when your own row is included. While it is off, none are shown and no pets are followed.",
    "Left-click a pet frame to target that pet. Applied out of combat.",
    "The pet's raid marker, when it has one.",
    "Restore every Pet Frames setting on this profile to its default: every tab, and each unit's own style.",
    "Preview target", "Preview target with a long name", "Preview pet",
    -- PFE#7: the target of target line.
    "Above the bar", "Below the bar",
    "Show target of target", "Show who the target is targeting, on a line of its own, in their class color when the game says.",
    "Target of target position", "Whether the line sits below or above the bar.", "Needs Show target of target.",
    "Preview target of target",
}) do L[key] = key end

-- Preview mode and the holders' labels (modules/Preview.lua, modules/Anchor.lua)
for _, key in ipairs({
    "cannot unlock during combat \226\128\148 the clickable frames cannot move until it ends",
    "Unlocking is refused in combat, and combat locks it again.",
    "Cast bars", "Target frames", "Pet frames",
    "Open settings",
}) do L[key] = key end

-- Preview and its stand-in party frame (modules/Preview.lua, modules/StandIn.lua). The lock is the
-- only switch (options-ui-§15), so every string here is worded around locking and unlocking.
for _, key in ipairs({
    "(test)",
    "Locked \226\128\148 combat started",
    "Locked \226\128\148 the addon was disabled",
    "Locked \226\128\148 a perf run suspended the addon",
    "unlocked (stand-in)", "unlocked (your party frames)",
}) do L[key] = key end

-- Size and position tab, health updates and marker placement (settings/ElementRows.lua, the Target and
-- Pet pages)
for _, key in ipairs({
    "Size and position", "Update health", "Health updates", "Bar anchor point",
    "Track health on target and pet frames. Off: their bars stay full with no percent, and no health updates run.",
    "How often a shown target frame's health is updated. Also the pace of Show target of target. A lower value is smoother and costs more. Pet frames follow the game's own health events.",
    "Needs Update health or Show target of target (Target Frames > Text).",
    "The point on the bar the marker's center sits on. Needs Show raid marker.",
    "Marker size (px, 0 = bar height)",
    "Width and height of the raid marker, in pixels. 0 keeps it as tall as the bar.",
    "0, the bar's height", "Needs Show raid marker.",
    "Multiplied by Master scale on the General page > Master controls.",
    "Horizontal nudge of the marker, in pixels. Needs Show raid marker.",
    "Vertical nudge of the marker, in pixels. Needs Show raid marker.",
}) do L[key] = key end

-- Slash surface, chat replies and unit labels (settings/Slash.lua, settings/About.lua, core/Units.lua)
for _, key in ipairs({
    "List available commands", "Open the settings panel", "List every setting and its current value",
    "Turn the addon on", "Turn the addon off without unloading it",
    "Print a setting's current value \226\128\148 `/pfe get <path>`",
    "Set a setting \226\128\148 `/pfe set <path> <value>` (try /pfe list)",
    "Reset one setting to its default \226\128\148 `/pfe reset <path>`",
    "Reset every setting to defaults",
    "Move every free-placement stack back to its default position",
    "Lock the elements in place and leave preview mode",
    "Unlock the elements to drag them, with placeholder content",
    "Show which party frames were found and what each feature is doing",
    "Toggle the debug console \226\128\148 `on`/`off` enable/disable logging",
    "Write the diagnostics report to the debug console",
    "Measure performance \226\128\148 try `/pfe perf` for the workflow",
    "Print the addon version",
    "Profile management \226\128\148 try `/pfe profile` for the list",
    "Positions reset",
    "All settings reset to defaults",
    "Cannot reset settings \226\128\148 the settings helpers failed to load",
    "Elements locked", "Elements unlocked \226\128\148 drag them into place",
    "off", "on, free placement", "on, attached", "addon disabled", "visibility %s", "unlocked",
    "suspended by a perf run", "Frame system: %s",
    "Range fade: %s", "copied from %s", "own range check (classic frames)", "waiting for party frames",
    "own range check (your spells)",
    "not in a party \226\128\148 nothing shows until you join one (try /pfe unlock)", "none found", "frame", "Note: %s",
    "Events the client refused: %s",
    "List all profiles", "Show current profile name", "Switch to profile",
    "Create new profile with defaults", "Copy settings from another profile", "Delete a profile",
    "Reset current profile to defaults", "Profile commands", "Usage: /pfe profile %s <name>",
    "Current profile: %s",
    "Created and switched to new profile '%s'", "Copied settings from profile '%s'",
    "Cannot delete the current profile", "Deleted profile '%s'", "Profile reset to defaults",
    "Profile '%s' already exists \226\128\148 use /pfe profile use or /pfe profile reset",
    "No profile named '%s' \226\128\148 /pfe profile list shows them",
    "Cannot copy the current profile onto itself",
    "%s is unavailable: the LibKa0s library did not load.", "v%s \226\128\148 slash commands", "unknown command '%s'",
    "Slash Commands",
    "Player", "Party 1", "Party 2", "Party 3", "Party 4",
}) do L[key] = key end

-- Per-unit style overrides: the feature pages' banner (settings/ElementRows.lua, PFE#5)
for _, s in ipairs({
    "Style for", "All units", "(own style)", "Same as others",
    "Drop this unit's own style, so it draws with the style All units sets again.",
    "Which unit the Bar, Text and other style tabs edit. All units sets the style every unit draws; pick one unit to give it a style of its own. While one unit is picked only the style tabs show: General and Size and position always apply to every unit.",
}) do L[s] = s end

-- Reset confirmation (options-ui-§12, verbatim)
L["Reset this profile to the addon's defaults? Everything you have configured or added in it is discarded \226\128\148 your other profiles are not affected."] =
    "Reset this profile to the addon's defaults? Everything you have configured or added in it is discarded \226\128\148 your other profiles are not affected."
L["Yes"] = "Yes"
L["No"] = "No"
L["Restore every General setting on this profile to its default: Master controls, All elements, Window and the Skin tab. Minimap button is not changed."] =
    "Restore every General setting on this profile to its default: Master controls, All elements, Window and the Skin tab. Minimap button is not changed."

-- Frame-system labels (modules/Providers.lua; "EllesmereUI" is listed with the General page above)
L["Blizzard (raid-style)"] = "Blizzard (raid-style)"
L["Blizzard (classic)"] = "Blizzard (classic)"

-- The debug seam's degraded stub (core/DebugLogSetup.lua)
L["debug logging %s"] = "debug logging %s"
L["Debug console"] = "Debug console"

-- The diagnostics report's one chat line (core/DebugLogSetup.lua; debug-logging-§14)
L["Diagnostic report written to the debug console: %d lines. Use Copy to share it."] =
    "Diagnostic report written to the debug console: %d lines. Use Copy to share it."

-- A report verb's one chat pointer (core/DebugLogSetup.lua's REPORT_WRITTEN; debug-logging-§15)
L["%s: %d lines written to the debug console. Use Copy to share it."] =
    "%s: %d lines written to the debug console. Use Copy to share it."

-- Migration runner (core/Database.lua)
L["Settings migration to v%d failed; your settings were left as they were"] =
    "Settings migration to v%d failed; your settings were left as they were"
