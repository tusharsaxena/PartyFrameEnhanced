# Settings rework 2026-12-09: inventory and diagnosis

`/dev-copilot:wow-settings-rework`, Phase 1 (research). Read-only on addon code.

- **Standard:** Ka0s WoW Addon Standard **v2.128.0** (2026-12-08), read from the sibling
  `../WowAddonStandards` checkout at `913f5eb`. The checkout was clean and its HEAD equaled
  `git ls-remote origin master`. Sections read: `options-ui`, `skinning`, `preview-mode`, `launcher`,
  `savedvariables`, `localization`, `testing`, `documentation` and `anti-patterns`.
- **Library:** LibKa0s v1.129.0, vendored (`CLAUDE.md:42`).
- **Earlier settings-rework bundles:** none. This is the first.
- **Fresh audit:** `docs/audits/2026-12-08/` has no settings-layout finding. PFE-30 (the
  `Page | Covers` table) is closed. `## Documented deviations` holds three rows (`slash-commands-§7`,
  `library-stack-§6`, `architecture-§5`), and none of them touches the panel layout.
- **Scope:** the whole panel. No focus page was passed.

## 1.1 Row inventory

The inventory comes from the code (`settings/*.lua`), not from `docs/settings-panel.md`.
Within a page, rows render in group first-seen order, then by `order` (`settings/Schema.lua:338-353`
`NS.SchemaForPage`). So `order` is what Phase 2 means by "declaration order".

### Landing page (parent category)

The body comes from `settings/About.lua:257-259`, the library's `BuildLandingPage`: the logo, the
TOC Notes and *Slash Commands*. It has no rows. It is not reorganized (options-ui-§5).

### General (`page = "general"`, `settings/General.lua`)

Tab strip: **Master controls**, **All elements**, **Skin** (`tests/test_settings_layout.lua:275-284`).

| Path | Page | Tab | Subsection | Type | flags | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|
| `enabled` | general | Master controls | — | bool | composed | `NS.ApplyEnabled` (`settings/General.lua:134`) | addon-wide latch (every surface) |
| `visibility` | general | Master controls | — | string | composed | `NS.PublishVisibility` | every element's visibility |
| `scale` | general | Master controls | — | number | composed | CONFIG "master" → modules/Element.lua | every element's size |
| `alpha` (*Master opacity*) | general | Master controls | — | number | composed | CONFIG "master" | every element's opacity |
| `locked` | general | Master controls | — | bool | composed, `lockIsPreview`, `validate` (`:156-158`) | `NS.OnLockChanged` → modules/Preview.lua | preview / stand-in / drag |
| `state.debugConsole` | general | Master controls | — | bool | session, own get/set (`:94-97`) | the console window | a window |
| `global.minimap.shown` | general | Master controls | — | bool | own get/set, `resetExempt` | LibDBIcon `hide` | the minimap button |
| *Reset position* / *Reset all settings* | general | Master controls | — | buttons | composer tail (`masterTail`) | `NS.Anchor.ResetPositions`, the reset popup | free stacks / the profile |
| `general.provider` | general | All elements | Party frames | string | — | modules/Providers.lua, Diagnostics | a data source (which frames every element attaches to) |
| `general.includePlayer` | general | All elements | Party frames | bool | — | core/Units.lua | a filter (the player's row, all three features) |
| `general.rangeFade` | general | All elements | Party frames | bool | — | modules/RangeFade.lua | every element's look (fade) |
| `general.strata` | general | All elements | Party frames | string | — | modules/RangeFade.lua, core/Constants.lua | every element's layer |
| `general.updateHealth` | general | All elements | Health updates | bool | — | modules/TargetFrames.lua, modules/PetFrames.lua | a data source (target and pet health) |
| `general.tickInterval` | general | All elements | Health updates | number | `disabledIf` healthOff | modules/TargetFrames.lua **only** | target-frame health pace |
| `skin.source` `skin.skin` `skin.ignorePanel` `skin.ignoreFonts` `skin.font` `skin.texture` `skin.outline` | general | Appearance (*Skin*) | — | various | `skipRender` | core/SkinSetup.lua | the addon's look (HUD, settings, windows) |
| `skin.pickerSeen` | general | Appearance | — | bool | `skipRender`, drawn by nothing | the first-run picker | — |

### Cast Bars / Target Frames / Pet Frames (`settings/CastBars.lua`, `TargetFrames.lua`, `PetFrames.lua`)

Each page has five tabs. Cast Bars: **General**, **Size and position**, **Bar**, **Text**, **Icon**.
Target Frames and Pet Frames: **General**, **Size and position**, **Bar**, **Text**, **Marker**.
The rows are under `castbar.` / `target.` / `pet.`. Every row is read through `NS.GetSetting` by
its feature module and by `modules/Element.lua` (look) or `modules/Anchor.lua` (place).

| Path (under the page prefix) | Pages | Tab | Subsection | Type | flags | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|
| `enabled` | all 3 | General | — | bool | `solo`; the leading master switch, unheaded (options-ui-§7) | the feature module | the feature on/off |
| `fadeOut` | Cast | General | — | bool | — | modules/CastBars.lua | the cast bar's end-of-cast fade |
| `clickToTarget` | Target, Pet | General | — | bool | — | modules/TargetFrames.lua, PetFrames.lua | click behavior (secure) |
| `width` `height` | all 3 | Size and position | Size | number | `width`: `disabledIf` widthFromFrame | modules/Element.lua | the element's size |
| `anchorMode` | all 3 | Size and position | **Placement** | string | the selector `shownWhen` watches | modules/Anchor.lua, … | place (attached or free) |
| `matchWidth` | all 3 | Size and position | **Placement** | bool | `disabledIf` free (ruling D-4, `tests/test_optionssetup.lua:166`) | modules/Anchor.lua, Element.lua | the element's **width** |
| `point` `relativePoint` `offsetX` `offsetY` | all 3 | Size and position | Attached to party frames | string / number | `shownWhen` attached | modules/Anchor.lua | the attached pin |
| `growth` `spacing` | all 3 | Size and position | Free placement | string / number | `shownWhen` free | modules/Anchor.lua | the free stack |
| bar block: `barTexture`, `barTextureFromSkin`, `barAlpha`, `barColor`, `useClassColorBar`, `barColorFromSkin` | all 3 | Bar | Fill | composed (`O.BarGroup`, `settings/ElementRows.lua:145-157`) | `classColorSource = "unit"` | modules/Element.lua | the fill |
| `showSpark` | Cast | Bar | Fill | bool | the bar block's `extra` | modules/CastBars.lua | the fill edge |
| `channelColor` `empowerColor` `uninterruptibleColor` `failedColor` | Cast | Bar | Cast state colors | color | palette, no companion (options-ui-§17) | modules/CastBars.lua:118-132 | the fill, per cast state |
| `colorReaction`, `hostileColor` `neutralColor` `friendlyColor` | Target | Bar | Reaction colors | bool / color | palette | modules/TargetFrames.lua | the fill, per reaction |
| `bgColor`, `useClassColorBg`, `bgColorFromSkin` | all 3 | Bar | Background | composed (`O.ColorPair`) | — | modules/Element.lua | the background |
| border block: `borderShow`, `borderStyle`, `borderStyleFromSkin`, `borderSize`, `borderColor`, `useClassColorBorder`, `borderColorFromSkin` | all 3 | Bar | Border | composed (`O.BorderGroup`) | — | modules/Element.lua | the border |
| `showName`, `showTime` (Cast) / `showPercent` (Target, Pet) | all 3 | Text | Shown text | bool | `showPercent`: `disabledIf` healthOff, tooltip tail to *the General page > All elements* | the feature module | which text is drawn |
| font block: `font`, `fontFromSkin`, `fontSize`, `fontColor`, `useClassColorFont`, `fontFlags`, `fontShadow`, `fontColorFromSkin`, `fontShadowFromSkin` | all 3 | Text | Font | composed (`O.FontGroup`, `flagsFromSkin`) | — | modules/Element.lua | the text's look |
| `showIcon` `iconSide` `showShield` | Cast | Icon | — | bool / string | none | `showIcon`/`iconSide`: modules/Element.lua:103-118; `showShield`: modules/CastBars.lua:133-137 | the spell icon; **the shield sits on the bar's left end** (modules/Element.lua:187-190), whatever *Show spell icon* says |
| `showMarker` `markerPoint` `markerOffsetX` `markerOffsetY` | Target, Pet | Marker | — | bool / string / number | `showMarker` and `markerPoint` `solo`; the other three `disabledIf` markerOff | modules/Element.lua:195, the feature modules | the raid marker |

### Profiles (`settings/Profiles.lua`)

AceDBOptions, drawn by AceConfigDialog. It has no Defaults button and no strip (options-ui-§3,
§13's exemption).

### Library drop-ins

- **Master controls.** `H.MasterControls` (`settings/General.lua:99-123`). The page is the host's
  `PAGE`, the group is the library's `MASTER_GROUP` and the words are the composer's. The host adds
  only `notes.locked`.
- **Skin tab.** `H.AppearanceTab` (`settings/General.lua:398`) is a host tab keyed `Appearance` and
  labeled *Skin*. It takes the Appearance group's place, which is last on a page with no Keybindings
  tab. The library owns its words. Its rows are this page's `skipRender` rows, so General's
  **Defaults** reaches them.
- **The composed groups.** Bar, Border, Font and ColorPair come from `settings/ElementRows.lua`. Each
  takes the host's `page`, `group` and `subgroup`, and the library's labels.

### Host tabs and hooks

- General: `opts.tabs = { skinTab }`, and an `afterGroup` on `MASTER_GROUP` draws the reset pair
  (`settings/General.lua:404`). There is no `afterSubgroup` and no `beforeClear`.
- Feature pages: no host tabs and no hooks (`settings/ElementRows.lua:178-191`).
- Defaults tooltips: General says "Restore every General setting on this profile to its addon
  default." (`locales/enUS.lua:213`). Each feature page says the same with its own name
  (`:113`, `:133`, `:137`).
- No page builder skips registration when an optional library is missing, except Profiles, which
  returns nil without AceDBOptions or AceConfigDialog. That page holds no host rows.

### Duplicates

None. There is no second Keybindings tab, because the addon ships no `Bindings.xml` and so owes no
Keybindings tab (options-ui-§20). No control is drawn on two pages.

### Location strings

`grep ' > ' locales/` finds one: "…Needs Update health (the General page > All elements)."
(`locales/enUS.lua:131`). Target and Pet *Show health percent* share it. It follows
options-ui-§21: "the General page" because the feature pages carry a General tab, and the tail is
there because the parent is on another page. The *Reaction colors* rows say "Needs Color NPCs by
reaction." with no tail, because the parent is on the same tab.

## 1.2 The renderer's rules (LibKa0s v1.129.0, vendored)

- **Tab order.** `partition` (`libs/LibKa0s/OptionsTabbed.lua:45-56`) creates one tab per `group`, in
  the order the page's rows first name each group. This addon's `SchemaForPage` sorts by group
  first-seen and then by `order`, so the first row registered in each group fixes the tab order. On
  General, the composed Master rows register first (`settings/General.lua:160`).
- **Host tabs.** A host tab keyed by a group takes that group's place. Any other host tab goes ahead
  of its `before`, or last (`OptionsTabbed.lua:83-115`).
- **Subsection headings.** `startSubgroup` (`libs/LibKa0s/OptionsFlow.lua:107-112`) draws a heading
  whenever `row.subgroup ~= ctx.lastSubgroup`. That makes it per contiguous run: a subgroup that
  returns after another draws its heading twice. `startGroup` resets the tracker at a group
  boundary (`:91`).
- **Rows with no `subgroup`.** No heading is drawn, and the tracker is left as it was. That is how a
  feature page's *Enable* leads its General tab unheaded.
- **`shownWhen`.** Hidden rows are dropped before the loop (`switchedRows`, `OptionsFlow.lua:350`). A
  subgroup whose rows are all hidden draws no heading.
- **`skipRender`.** Such a row still runs `startGroup`, `startSubgroup`, `endSubgroup` and `endGroup`
  (`OptionsFlow.lua:368-386`). A `skipRender` row that carries a subgroup draws its heading, and a
  `skipRender` last row still fires the hooks.
- **Hooks.** `afterSubgroup` fires on a subgroup's last row, before `afterGroup` for the same row.
  `afterGroup` fires once per render after the group's last row, with the pending line flushed first.

## 1.3 Diagnosis

The panel is in good shape. The 2026-10 feature-page rework already did the heavy lifting:
everything the three features share sits in one *All elements* tab, and each feature page has the
same five-tab skeleton, with the Bar, Text and Font blocks in options-ui-§16's order. A player
looking for a setting mostly finds it. What follows is what remains, from most to least likely to
lose a player.

1. **General's Defaults does not say what it resets.** Its tooltip is "Restore every General
   setting on this profile to its addon default." (`locales/enUS.lua:213`, `settings/General.lua:390`).
   It actually resets three tabs: Master controls, All elements, and the **Skin** tab (its rows are
   this page's `skipRender` rows, `settings/General.lua:263-364`, and `docs/settings-panel.md` says
   General's Defaults reaches them). It leaves *Minimap button* alone (`resetExempt`,
   `docs/settings-panel.md` *Resets*). A player who presses Defaults to undo a master-scale
   experiment also loses their skin choice, and nothing tells them first. options-ui-§13's last
   bullet requires the tooltip to say what the button resets.
2. **Size and position's middle subsection is named *Placement*.** options-ui-§16 (XC-18, SHOULD)
   names a size-and-position tab's subsections *Size*, *Position*, then *Layer*. Here the heading
   between *Size* and the two switched blocks is *Placement* (`settings/ElementRows.lua:66-73`, on all
   three pages). The words are close, and the collection has both: a `"Position"` key appears in
   CombatTrail, KickCD, PanelMaster and QuickComms settings, and a `"Placement"` key in AuraMaster,
   ConsumableMaster, KickCD, LootHistory and MultiMeters (a grep of `../*/settings/`, so the uses are
   not all subsection headings). *Free placement* is also both an *Anchor mode* value and the free
   block's heading, so *Placement* is the third "placement" on one tab.
3. **The width has inputs in two subsections.** *Width* (Size) is dimmed by *Match party frame width*
   (Placement), which sits one heading below it. *Width*'s tooltip says so ("Dimmed while attached
   with Match party frame width on."), and both are on one tab and one scroll. This is mild, and a
   recorded ruling keeps *Match party frame width* in the selector's block (D-4, ea6f8ff). See the
   proposal's trade-offs.
4. **One shared-tab row reaches one feature.** *Target health refresh (seconds)*
   (`general.tickInterval`, `settings/General.lua:232-246`) is on General → All elements → Health
   updates, but only `modules/TargetFrames.lua` reads it. A player tuning target frames on the Target
   Frames page will not find it there. Its parent, *Update health*, really is shared by target and
   pet frames, and *Show health percent* on both feature pages already points to it.
5. **A cast-state indicator sits on the Icon tab.** *Show shield* (Cast Bars → Icon) draws Blizzard's
   shield on the **bar's** left end (`modules/Element.lua:187-190`), whether or not the spell icon is
   shown. Its fellow input, *Can't be interrupted color*, is on Bar → Cast state colors. The shield
   is an icon, so the tab name is defensible, but the two inputs of "how does an uninterruptible
   cast look" are on two tabs.
6. **A lone strata row on a shared subsection.** *Frame strata* (`general.strata`) sits under *Party
   frames*, beside *Fade with party frames*. options-ui-§16's strata bullet puts the row "under the
   *Layer* subsection". That bullet was written for a surface's Size and position tab. A *Layer*
   heading over this one row would be a one-row subsection, which options-ui-§7 says SHOULD merge.
   The standard does not say which rule wins (filed as a gap). It is not confusing in practice.

Things checked and found sound:

- Tab counts: 3 and 5, under the eight-tab budget of options-ui-§13.
- Every tab of two or more lines.
- No duplicate controls.
- No subgroup split by another subgroup.
- No subgroup restating its tab's name.
- The feature pages' first tab is *General* (options-ui-§13, U-07).
- Master controls is composed and first.
- The Skin tab is last on a page with no Keybindings tab (skinning-§3).
- Every shared row's tooltip names the three features it reaches, except *Frame system*, which says
  "the elements", the addon's own word for them (README.md:49 and the slash surface use it too).
