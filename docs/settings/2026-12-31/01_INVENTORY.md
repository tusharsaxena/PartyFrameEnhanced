# Settings review 2026-12-31: inventory

- **Addon:** Ka0s Party Frame Enhanced 2.2.0 (`PartyFrameEnhanced.toc`), branch `feat/2026-12-30-pre-release`, read at
  `0e3f57c`.
- **Vendored LibKa0s:** v1.151.1 (the root `CLAUDE.md` provenance line).
- **Standard:** v2.153.1
- **Standard's source:** fetched from `master`.
- **Clients:** `retail+forever`.
- **Follows:** `docs/settings/2026-12-30/` (coverage, layout and words; closed, every decision built). This review starts
  from that inventory. It reads again what has changed since: the LibKa0s re-vendor to v1.151.1, the audit's fixes, and
  the answers themselves.
- **How it was read:** the row table comes from the live schema of a headless load through `tests/run.lua`'s own loader,
  once per client. Tooltips are what the hover draws. The element table is the earlier one with each `file:line` followed
  to today's code, and every changed line read again. No screenshots.
- **Requests:** the same three open issues as the earlier review (#2, #9, #11), read again today. None asks for a control
  over something drawn now.

## What changed since the last inventory

| Change | What it touches here |
|---|---|
| LibKa0s v1.151.1 | A text setting saves on Enter or its button. This addon draws no text setting, so nothing on the panel moves. No library row changed its words, default or range. |
| PFE-39 | A settings mark beside each free stack's name, and a right-click on the name and plate. New element 51. |
| PFE-41 | `docs/settings-panel.md` ends in `## Fixed by design`, 13 rows. The marks F below point to it. |
| Test data | Two longer sample names in the unlocked view. No setting reads them. |
| The answers of 2026-12-31 | Four new rows, two rows that are Retail's alone, one new label, four rows that gray better, and 90 tooltips. |

## The renderer's rules

As the earlier inventory records them, read again in v1.151.1 with two additions. A row whose `clients` does not name the
running client is left out of the page, its resets and the slash commands (`libs/LibKa0s/OptionsRegistry.lua`). A row
this addon writes itself carries the library's `defaultAfter` too, through `NS.WithDefault` (`settings/Schema.lua`), so
its default sentence is worked out at the hover as a composed row's is.

## Baseline

| Check | Retail | WoW Forever |
|---|---|---|
| `lua tests/run.lua --jobs 1` | 833 passed, 0 failed, 1 skipped | 833 passed, 0 failed, 1 skipped |
| the same with `--jobs 4` | 833 passed, 0 failed, 1 skipped | 833 passed, 0 failed, 1 skipped |
| `ka0s-bounded luacheck .` | 0 warnings, 0 errors in 101 files | the same run |
| `lua tests/perf.lua` | 55 budget checks, 0 over | 55 budget checks, 0 over |

## Density (options-ui-§34) and the two-line floor (options-ui-§13)

Counted in the state that shows the most rows. Buttons are not rows. The ceilings are 12 rows a section and 6 sections a
tab. Only three lines differ from the earlier table:

| Page > tab | Sections (rows) | Sections | Result |
|---|---|---|---|
| Cast Bars > General | one, unheaded (4) | 1 | within |
| Target Frames, Pet Frames > Marker | one, unheaded (5) | 1 | within |
| Cast Bars > Bar, on WoW Forever | Fill (7), Cast state colors (3), Background (3), Border (7) | 4 | within |

165 rows are drawn on Retail, 71 in the library's words and 94 in this addon's, and 163 on WoW Forever. No label is over
40 characters. The longest is *Target health update interval (seconds)*, 39.

## Elements and knobs

Every row holds on both clients unless it says otherwise. Marks: `R` a settings row, `T` a skin token, `L` a library row
or spec, `K` a row of the skin gate's allow-list, `—` no control, `n/a` does not apply. `F` a row of the register,
`## Fixed by design` in `docs/settings-panel.md`. *Hot* means read on every frame or tick.

| # | Element or knob | Where | Value today | Kind | Mark |
|---|---|---|---|---|---|
| 1 | Cast bar, target frame and pet frame: width and height | `modules/Element.lua:308` | per display | size | R:`<page>.width`, `.height`, `.matchWidth` |
| 2 | Their place: anchor, offsets, stack growth and spacing | `modules/Anchor.lua:64`, `:171` | per display | position | R:`<page>.anchorMode` and its two blocks |
| 3 | Where a free-placement stack stands | `modules/Anchor.lua:93`, `:475` | a drag, stored as `<page>.position` | position | F (drag and *Reset position* only) |
| 4 | Overall scale and opacity | `modules/Element.lua:289`, `:300` | 1, 100% | size | R:`scale`, `alpha` |
| 5 | Layer the displays draw on | `modules/RangeFade.lua` | match party frames | position | R:`general.strata` |
| 6 | Bar fill: texture, opacity, color, class color | `modules/Element.lua:171`, `:343` | the skin's | look | R + T:`bar.texture`, `pf.castFill`, `pf.targetFill`, `pf.petFill` |
| 7 | Background color | `modules/Element.lua:356` | the skin's | look | R + T:`pf.barBg` |
| 8 | Border style, thickness, color | `modules/Element.lua:213` | the skin's | look | R + T:`bar.borderStyle`, `bar.borderSize`, `bar.border` |
| 9 | Text face, size, flags, color, shadow | `modules/Element.lua:245` | the skin's; 11, 10, 9 points | look, size | R + T:`hud.font`, `hud.text`, `hud.shadow`, `hud.outline` |
| 10 | Cast state colors, four | `modules/CastBars.lua:159` | per state | look | R:`castbar.*Color` |
| 11 | NPC reaction colors, three | `modules/TargetFrames.lua:75` | per reaction | look | R:`target.*Color`, `target.colorReaction` |
| 12 | Which text is shown | `modules/CastBars.lua:294`, `modules/UnitButtons.lua:136`, `modules/TargetOfTarget.lua:67` | per display | what shows | R:`show*`, `target.totPoint` |
| 13 | How time left and health percent are written | `modules/CastBars.lua:436`, `modules/UnitButtons.lua:117` | `1.2`; whole percent | what shows | F |
| 14 | Where the text sits inside the bar | `modules/Element.lua:253` | name left, number right, 3 px in | position | F |
| 15 | Gap between the bar and the target of target line | `modules/TargetOfTarget.lua:46` | 1 px, 2 px in | position | F |
| 16 | Spell icon: shown, side | `modules/Element.lua:111` | on, left | what shows | R:`castbar.showIcon`, `.iconSide` |
| 17 | Spell icon: size | `modules/Element.lua:118` | a square as tall as the bar | size | F |
| 18 | Spell icon: edge and crop | `modules/Element.lua:34` | the skin's, the library's crop | look | T:`icon.border` |
| 19 | Shield: shown | `modules/CastBars.lua:176` | on | what shows | R:`castbar.showShield` |
| 20 | Shield: size and place | `modules/Element.lua:197` | 1.6 times the bar height, over the left end | size | F |
| 21 | Spark: shown | `modules/CastBars.lua:368` | on | what shows | R:`castbar.showSpark` |
| 22 | Spark: size | `modules/Element.lua:192` | 0.6 by 2 times the bar height | size | F |
| 23 | Empower stage marks: shown, color | `modules/CastBars.lua:242` | on, the skin's (Retail only) | what shows, look | R:`castbar.showEmpowerStages` + T:`pf.stagePip` |
| 24 | Empower stage marks: width | `modules/CastBars.lua:75` | 2 px (Retail only) | size | F |
| 25 | Raid marker: shown, place | `modules/Element.lua:205` | on, top | what shows, position | R:`<page>.showMarker`, `.markerPoint`, `.markerOffset*` |
| 26 | Raid marker: size | `modules/Element.lua:203` | 0, as tall as the bar | size | R:`<page>.markerSize` |
| 27 | Blizzard art for the spark, shield and raid marker | `modules/Element.lua:16` | the client's own files | look | F |
| 28 | Style per party member | `core/UnitStyle.lua` | none | look | R:the *Style for* band |
| 29 | How long an interrupted cast stays up | `modules/CastBars.lua:102` | 0.5 seconds | timing, hot | R:`castbar.holdDuration` |
| 30 | How long a cast bar takes to fade out | `modules/CastBars.lua:102` | 0.3 seconds | timing, hot | R:`castbar.fadeDuration` |
| 31 | Whether it fades out | `modules/CastBars.lua:413` | on | behavior | R:`castbar.fadeOut` |
| 32 | How often the time left is rewritten | `modules/CastBars.lua:47` | 0.1 seconds | timing, hot | F |
| 33 | Out-of-range fade: how and how far | `modules/RangeFade.lua:318` | copy the party frame | behavior | R:`general.rangeFadeMode`, `general.rangeAlpha*` |
| 34 | Out-of-range fade on Blizzard's classic party frames | `modules/RangeFade.lua:84` | 50%, past about 40 yards | look | F |
| 35 | Own range check: spells and pace | `modules/RangeFade.lua:85`, `:97` | a list per class, every 0.5 seconds | behavior | F |
| 36 | Health updates: on, and the pace | `modules/TargetFrames.lua:254` | on, 0.2 seconds | timing, hot | R:`general.updateHealth`, `general.tickInterval` |
| 37 | When the displays show | `modules/Element.lua:450` | always, in a party | behavior | R:`visibility`, `<page>.enabled`, `general.includePlayer` |
| 38 | Party of two to five only | `core/Units.lua:51` | no solo, no raid | behavior | F |
| 39 | Which party frames to attach to | `modules/Providers.lua` | automatic | behavior | R:`general.provider` |
| 40 | Left click on a target or pet frame | `modules/UnitButtons.lua:91` | targets the unit | behavior | R:`<page>.clickToTarget` |
| 41 | Other mouse buttons on them | `modules/UnitButtons.lua:91` | nothing | behavior | F |
| 42 | Order of the members in a free stack | `core/Units.lua:11` | you, then party 1 to 4 | position | F |
| 43 | Drag plate and caption | `modules/Anchor.lua:264`, `:351` | the skin's; caption 2 px above | look | T:`pf.mover`, `accent` |
| 44 | Stand-in party frame: its look | `modules/StandIn.lua:114` | the frame it imitates | look | K:the `SD-RULE` rows of `tests/skin_facts.lua` |
| 45 | Stand-in party frame: size, place, sample data | `modules/StandIn.lua:59` | copied, with a fallback size | what shows | F |
| 46 | Stand-in and tool window fades and size | `core/FadeSetup.lua` | on, 0.2 and 0.2 seconds, 1 | timing | L:`O.FadeRows` |
| 47 | First-run skin picker | `core/SkinSetup.lua:243` | once per profile, 2 seconds after login | timing | F |
| 48 | Minimap button, its tooltip and menu | `core/LauncherSetup.lua` | shown | what shows | R:`global.minimap.shown` + L:Launcher |
| 49 | Settings panel, console and report look | library | the skin's | look | T:the skin, with *Ignore settings panel* |
| 50 | Sounds and chat announcements | none | none sent | what shows | n/a (the addon plays and announces nothing) |
| 51 | Settings mark beside a free stack's name: art, size, tint, and the right-click on the name and plate | `modules/Anchor.lua:293` | the library strip's mark, 14 px around 8 px art | look, size | T:`icon.tint`, `text.link`; size n/a (it copies the library's own strip, options-ui-§25 internal geometry) |

## Settings rows

The table is Retail's. WoW Forever differs in the default skin and has no *Show empower stages* and no *Empowered color*. *Per unit* rows can be set for one party member through *Style for*.
*Words by* says who wrote the label and tooltip. Three stored things have no row on purpose: `skin.fullSkinReset` (a
migration stamp), `<page>.position` (written by a drag) and `<page>.units` (written through the per-unit rows).

Widgets that are not rows: the *Style for* band with *Same as others* on the three feature pages
(`settings/ElementRows.lua:267`), *Reset position* and *Reset all settings* on Master controls, the *Skin* tab, and the
Profiles page. No control is drawn on two pages. The location texts in use are *the General page > Skin*
(library), *the General page > Master controls* (sizes, offsets and opacities), *the General page > All elements* (*Show
health percent*) and *Target Frames > Text* (*Target health update interval (seconds)*). All four exist.

### General

| Tab | Section | Path | Type | Label | Chars | Tooltip | Default | Range | Flags | Words by | Read by | Surface |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Master controls | none | `enabled` | bool | Enable Party Frame Enhanced | 27 | Turn the addon off without unloading it. Default: on. | true |  |  | library | CastBars.lua, Diagnostics.lua, Element.lua, LauncherSetup.lua, LifecycleSetup.lua, PartyFrameEnhanced.lua, Preview.lua, Providers.lua, RangeFade.lua, SecureFollow.lua | the whole addon |
| Master controls | none | `visibility` | string | General visibility | 18 | When this addon's display is shown at all. Default: Always. | always | always=Always, inCombat=Only in combat, outOfCombat=Only out of combat, never=Never |  | library | Diagnostics.lua, Element.lua, Preview.lua, UnitButtons.lua | the whole addon |
| Master controls | none | `scale` | number | Master scale | 12 | Scales the whole addon's display. Default: 1. | 1 | 0.5 to 2, step 0.05 |  | library | CastBars.lua, Element.lua, PetFrames.lua, TargetFrames.lua | the whole addon |
| Master controls | none | `alpha` | number | Master opacity | 14 | Opacity of the whole addon's display. Default: 100%. | 1 | 0 to 1, step 0.05 | percent | library | Element.lua | the whole addon |
| Master controls | none | `locked` | bool | Lock frame | 10 | Stop the frame being dragged. While it is unlocked the display shows placeholder content, or your own content, so it can be seen and placed; this is the addon's test mode. Unlocking is refused in combat, and combat locks it again. Default: on. | true |  |  | library | Diagnostics.lua, LauncherSetup.lua, Preview.lua, SkinSetup.lua | the whole addon |
| Master controls | none | `state.debugConsole` | bool | Debug console | 13 | Show this session's developer log window. Default: off. | session |  |  | library | the console window itself (DebugLogSetup.lua) | the whole addon |
| Master controls | none | `global.minimap.shown` | bool | Minimap button | 14 | Show this addon's button on the minimap. Default: on. | true |  |  | library | LauncherSetup.lua | the whole addon |
| All elements | Party frames | `general.provider` | string | Frame system | 12 | Which party frames the elements attach to. Automatic uses EllesmereUI's party frames when they are shown and Blizzard's otherwise. Default: Automatic. | auto | auto=Automatic, blizzard=Blizzard, ellesmere=EllesmereUI |  | host | Diagnostics.lua, Providers.lua | all three displays |
| All elements | Party frames | `general.includePlayer` | bool | Include my own row | 18 | Show a cast bar, target frame and pet frame for yourself too, wherever your party frames show you (and always in free placement). Default: on. | true |  |  | host | Diagnostics.lua, Providers.lua, Units.lua | all three displays |
| All elements | Party frames | `general.strata` | string | Frame strata | 12 | Which layer the cast bars, target frames and pet frames draw on. Match party frames puts them on your party frames' layer, just above them, so windows that cover your party frames cover these too. Pick a higher layer if something hides them. Default: Match party frames. The layer this frame draws in. Background and Low draw under most of the interface, Medium is the default for displays, and High draws over other windows, in the same layer as the game's Settings window. Dialog and above also cover confirmation dialogs, this addon's debug console and the Settings window, so a frame placed there can hide them. | auto | auto=Match party frames, background=Background, low=Low, medium=Medium, high=High, dialog=Dialog |  | host | Constants.lua, RangeFade.lua | all three displays |
| All elements | Out-of-range fade | `general.rangeFadeMode` | string | Out-of-range fade | 17 | How each party member's cast bar, target frame and pet frame fade when the member is out of range. Copy party frame draws them as faded as their party frame; Blizzard's classic party frames don't fade, so there they fade to half opacity past about 40 yards. Own range check measures the range with one of your own spells (a heal, or a resurrect for a dead member) and fades each kind of element to its own opacity. Off never fades them. Default: Copy party frame. | copy | off=Off, copy=Copy party frame, own=Own range check | solo | host | RangeFade.lua | all three displays |
| All elements | Out-of-range fade | `general.rangeAlphaCast` | number | Cast bar opacity | 16 | Opacity of a party member's cast bar while they are out of your range. Default: 50%. Needs Out-of-range fade set to Own range check. Multiplied by Master opacity on the General page > Master controls. | 0.5 | 0 to 1, step 0.05 | disabledIf, percent | host | RangeFade.lua | all three displays |
| All elements | Out-of-range fade | `general.rangeAlphaTarget` | number | Target frame opacity | 20 | Opacity of a party member's target frame while the member is out of your range. The range is to the member, not to their target. Default: 50%. Needs Out-of-range fade set to Own range check. Multiplied by Master opacity on the General page > Master controls. | 0.5 | 0 to 1, step 0.05 | disabledIf, percent | host | RangeFade.lua | all three displays |
| All elements | Out-of-range fade | `general.rangeAlphaPet` | number | Pet frame opacity | 17 | Opacity of a party member's pet frame while the member is out of your range. Default: 50%. Needs Out-of-range fade set to Own range check. Multiplied by Master opacity on the General page > Master controls. | 0.5 | 0 to 1, step 0.05 | disabledIf, percent | host | RangeFade.lua | all three displays |
| All elements | Health updates | `general.updateHealth` | bool | Update health | 13 | Track health on target and pet frames. Off: their bars stay full with no percent, and no health updates run. Default: on. | true |  |  | host | PetFrames.lua, TargetFrames.lua | all three displays |
| All elements | Health updates | `general.tickInterval` | number | Target health update interval (seconds) | 39 | How often a shown target frame's health is updated. Also the pace of Show target of target. A lower value is smoother and costs more. Pet frames follow the game's own health events. Default: 0.2 seconds. Needs Update health or Show target of target (Target Frames > Text). | 0.2 | 0.1 to 1, step 0.05 | disabledIf | host | TargetFrames.lua | all three displays |
| Window | none | `general.fade` | bool | Fade windows and displays | 25 | Fade this addon's windows and displays in when they open and out when they close, instead of showing and hiding them at once. Default: on. | true |  |  | library | the library, through FadeSetup.lua | stand-in and tool windows |
| Window | none | `general.fadeIn` | number | Fade-in duration (s) | 20 | How long a window or display takes to fade in, in seconds. 0 shows it at once. Default: 0.2 seconds. | 0.2 | 0 to 1, step 0.05 | disabledIf | library | the library, through FadeSetup.lua | stand-in and tool windows |
| Window | none | `general.fadeOut` | number | Fade-out duration (s) | 21 | How long a window or display takes to fade out, in seconds. 0 hides it at once. Default: 0.2 seconds. | 0.2 | 0 to 1, step 0.05 | disabledIf | library | the library, through FadeSetup.lua | stand-in and tool windows |
| Window | none | `general.toolScale` | number | Tool window scale | 17 | Scales this addon's debug console, copy, performance and skin picker windows. Separate from Master scale. Default: 1. | 1 | 0.5 to 2, step 0.05 |  | library | the library, through FadeSetup.lua | stand-in and tool windows |
| Skin | none | `skin.font` | string | Font | 4 | The font this addon's text uses, over the skin's own. Empty keeps the skin's. | (empty) |  | skipRender | library tab | SkinSetup.lua | the skin |
| Skin | none | `skin.texture` | string | Texture | 7 | The texture this addon's bars use, over the skin's own. Empty keeps the skin's. | (empty) |  | skipRender | library tab | SkinSetup.lua | the skin |
| Skin | none | `skin.ignoreFonts` | bool | Ignore fonts | 12 | Keep every font in this addon as the game draws it; the HUD keeps each section's own Font. The skin still colors the text. | false |  | skipRender | library tab | SkinSetup.lua | the skin |
| Skin | none | `skin.source` | string | Skin source | 11 | Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI. | ka0s | ka0s=Ka0s skins, eui=EllesmereUI | skipRender | library tab | SkinSetup.lua | the skin |
| Skin | none | `skin.skin` | string | Skin | 4 | The Ka0s skin this addon wears. Changes its bars, text and settings right away. | ka0s (Forever client: forever) | the nine skins | skipRender | library tab | SkinSetup.lua | the skin |
| Skin | none | `skin.ignorePanel` | bool | Ignore settings panel | 21 | Keep this addon's settings panel in the game's own look. Its bars and text still wear the skin. | true |  | skipRender | library tab | SkinSetup.lua | the skin |
| Skin | none | `skin.outline` | string | Font outline | 12 | Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere. | hud | all=All text, hud=HUD text only, off=Off | skipRender | library tab | SkinSetup.lua | the skin |
| Skin | none | `skin.pickerSeen` | bool | Skin picker seen | 16 | Whether the first-run skin picker was closed on this profile. | false |  | skipRender | library tab | SkinSetup.lua | the skin |

### Cast Bars

| Tab | Section | Path | Type | Label | Chars | Tooltip | Default | Range | Flags | Words by | Read by | Surface |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| General | none | `castbar.enabled` | bool | Enable cast bars | 16 | Turn cast bars on: one for each party member, and for you when your own row is included. While it is off, none are shown and no casts are followed. Default: on. | true |  | solo | host | CastBars.lua, SecureFollow.lua | the display |
| General | none | `castbar.holdDuration` | number | Interrupt hold duration (seconds) | 33 | How long an interrupted or failed cast stays on its bar. 0 hides or fades it at once. Default: 0.5 seconds. | 0.5 | 0 to 3, step 0.1 | solo | host | CastBars.lua | the display |
| General | none | `castbar.fadeOut` | bool | Fade out when a cast ends | 25 | Fade the bar out when a cast ends, including after an interrupted cast's hold, instead of hiding it at once. Default: on. | true |  |  | host | CastBars.lua | the display |
| General | none | `castbar.fadeDuration` | number | Cast fade duration (seconds) | 28 | How long a cast bar takes to fade out when a cast ends. Default: 0.3 seconds. Needs Fade out when a cast ends. | 0.3 | 0.1 to 2, step 0.1 | disabledIf | host | CastBars.lua | the display |
| Size and position | Size | `castbar.width` | number | Width (px) | 10 | Width of each cast bar, in pixels. Not read while Match party frame width stretches it. Default: 140 px. Multiplied by Master scale on the General page > Master controls. | 140 | 40 to 400, step 1 | disabledIf | host | CastBars.lua, Element.lua | the display's place and size |
| Size and position | Size | `castbar.height` | number | Height (px) | 11 | Height of each cast bar, in pixels. Default: 16 px. Multiplied by Master scale on the General page > Master controls. | 16 | 8 to 60, step 1 |  | host | CastBars.lua, Element.lua | the display's place and size |
| Size and position | Position | `castbar.anchorMode` | string | Anchor mode | 11 | Attach each element to its party member's frame, or keep all five in one stack you place yourself. Default: Attach to party frames. | attached | attached=Attach to party frames, free=Free placement |  | host | Anchor.lua, CastBars.lua, Element.lua, SecureFollow.lua | the display's place and size |
| Size and position | Position | `castbar.matchWidth` | bool | Match party frame width | 23 | Stretch each cast bar across its party frame, edge to edge. Width (px) is not read while this does. Default: on. Needs Anchor mode set to Attach to party frames. | true |  | disabledIf | host | Anchor.lua, Element.lua | the display's place and size |
| Size and position | Attached to party frames | `castbar.point` | string | Anchor point | 12 | The point of each cast bar pinned to its party frame. Default: Top. | TOP | the nine points | shown when castbar.anchorMode=attached | host | Anchor.lua, SecureFollow.lua | the display's place and size |
| Size and position | Attached to party frames | `castbar.relativePoint` | string | Party frame point | 17 | The point on the party frame it is pinned to. Default: Top. | TOP | the nine points | shown when castbar.anchorMode=attached | host | Anchor.lua | the display's place and size |
| Size and position | Attached to party frames | `castbar.offsetX` | number | X offset (px) | 13 | Horizontal offset from the anchor, in pixels. Default: 0 px. | 0 | -200 to 200, step 1 | shown when castbar.anchorMode=attached | host | Anchor.lua | the display's place and size |
| Size and position | Attached to party frames | `castbar.offsetY` | number | Y offset (px) | 13 | Vertical offset from the anchor, in pixels. Default: 0 px. | 0 | -200 to 200, step 1 | shown when castbar.anchorMode=attached | host | Anchor.lua | the display's place and size |
| Size and position | Free placement | `castbar.growth` | string | Growth direction | 16 | Which way new cast bars are added to the stack. Default: Down. | DOWN | DOWN=Down, UP=Up, RIGHT=Right, LEFT=Left | shown when castbar.anchorMode=free | host | Anchor.lua | the display's place and size |
| Size and position | Free placement | `castbar.spacing` | number | Spacing (px) | 12 | Gap between the cast bars in the stack, in pixels. Default: 4 px. | 4 | 0 to 40, step 1 | shown when castbar.anchorMode=free | host | Anchor.lua | the display's place and size |
| Bar | Fill | `castbar.barTexture` | string | Bar texture | 11 | The bar's fill texture. Default: the skin's texture. | Ka0s Default |  | disabledIf, per unit | library | Element.lua | the bar |
| Bar | Fill | `castbar.barAlpha` | number | Bar opacity | 11 | How opaque the bar's fill is. Default: 100%. | 1 | 0 to 1, step 0.05 | percent, per unit | library | CastBars.lua | the bar |
| Bar | Fill | `castbar.barColor` | color | Normal cast color | 17 | The color the bar's fill is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Default: the skin's color. | 1.00/0.70/0.00/1.00 |  | per unit | library | Element.lua | the bar |
| Bar | Fill | `castbar.useClassColorBar` | bool | Use class color | 15 | Draw this bar in the class color instead of the swatch beside it. Default: off. | false |  | per unit | library | Element.lua | the bar |
| Bar | Fill | `castbar.barTextureFromSkin` | bool | Use the skin's texture | 22 | Draw this bar in the skin's texture. The texture picker is not read while this is on. The skin and its texture are set on the General page > Skin. Default: on. | true |  | per unit | library | Element.lua | the bar |
| Bar | Fill | `castbar.barColorFromSkin` | bool | Use the skin's color | 20 | Draw the fill in the skin's color. Normal cast color is not read while this is on, and Use class color comes first. Default: on. | true |  | per unit | host | Element.lua | the bar |
| Bar | Fill | `castbar.showSpark` | bool | Show spark | 10 | Show a bright edge where the fill ends. Default: on. | true |  | per unit | host | CastBars.lua | the bar |
| Bar | Fill | `castbar.showEmpowerStages` | bool | Show empower stages | 19 | Show a thin mark at the end of each stage of an empowered spell (Evoker). Default: on. | true |  | per unit, clients retail | host | CastBars.lua | the bar |
| Bar | Cast state colors | `castbar.channelColor` | color | Channel color | 13 | The color the bar is drawn in while channeling. | 0.30/0.70/1.00/1.00 |  | per unit | host | CastBars.lua | the bar |
| Bar | Cast state colors | `castbar.empowerColor` | color | Empowered color | 15 | The color the bar is drawn in while charging an empowered spell. | 0.80/0.50/1.00/1.00 |  | per unit, clients retail | host | CastBars.lua | the bar |
| Bar | Cast state colors | `castbar.uninterruptibleColor` | color | Can't be interrupted color | 26 | The color the bar is drawn in for a cast that cannot be interrupted. | 0.60/0.60/0.60/1.00 |  | per unit | host | CastBars.lua | the bar |
| Bar | Cast state colors | `castbar.failedColor` | color | Interrupted color | 17 | The color the bar is drawn in while an interrupted or failed cast is held. | 0.90/0.20/0.20/1.00 |  | per unit | host | CastBars.lua | the bar |
| Bar | Background | `castbar.bgColor` | color | Background color | 16 | The background color. Not read while Use class color is on, except for its opacity, which always applies. Default: the skin's color. | 0.00/0.00/0.00/0.60 |  | per unit | library | Element.lua | the bar |
| Bar | Background | `castbar.useClassColorBg` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. Default: off. | false |  | per unit | library | Element.lua | the bar |
| Bar | Background | `castbar.bgColorFromSkin` | bool | Use the skin's color | 20 | Draw the background in the skin's color. Background color is not read while this is on, and Use class color comes first. Default: on. | true |  | per unit | host | Element.lua | the bar |
| Bar | Border | `castbar.borderShow` | bool | Show border | 11 | Draw a border around this element. Default: off. | false |  | disabledIf, per unit | library | Element.lua | the bar |
| Bar | Border | `castbar.borderStyle` | string | Border style | 12 | The border texture. Default: the skin's border. | Blizzard Tooltip |  | disabledIf, per unit | library | Element.lua | the bar |
| Bar | Border | `castbar.borderSize` | number | Border thickness (px) | 21 | Border edge width, in pixels. Default: 8 px. | 8 | 0 to 16, step 1 | disabledIf, per unit | library | Element.lua | the bar |
| Bar | Border | `castbar.borderColor` | color | Border color | 12 | The color the border is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Default: the skin's color. | 0.00/0.00/0.00/1.00 |  | per unit | library | Element.lua | the bar |
| Bar | Border | `castbar.useClassColorBorder` | bool | Use class color | 15 | Draw this border in the class color instead of the swatch beside it. Default: off. | false |  | per unit | library | Element.lua | the bar |
| Bar | Border | `castbar.borderStyleFromSkin` | bool | Use the skin's border | 21 | Draw this border in the skin's border style and thickness. A skin with no border style of its own leaves them to the pickers and Show border. Default: on. | true |  | per unit | library | Element.lua | the bar |
| Bar | Border | `castbar.borderColorFromSkin` | bool | Use the skin's color | 20 | Draw the border in the skin's color. Border color is not read while this is on, and Use class color comes first. Default: on. | true |  | per unit | host | Element.lua | the bar |
| Text | Shown text | `castbar.showName` | bool | Show spell name | 15 | Show the spell's name on the bar. Default: on. | true |  | per unit | host | CastBars.lua | the text |
| Text | Shown text | `castbar.showTarget` | bool | Show cast target | 16 | Show who the spell is aimed at, after its name (Flash Heal » Tank), in their class color when the game says. Nothing shows for a spell with no target. Default: off. | false |  | per unit | host | CastBars.lua | the text |
| Text | Shown text | `castbar.showTime` | bool | Show time left | 14 | Show the seconds left on the cast, at the bar's right end. Default: on. | true |  | per unit | host | CastBars.lua | the text |
| Text | Font | `castbar.font` | string | Font | 4 | The face this text is drawn in. Default: the skin's font. | Ka0s Prototype |  | disabledIf, per unit | library | Element.lua | the text |
| Text | Font | `castbar.fontSize` | number | Font size | 9 | Height of the text, in points. Default: 11. | 11 | 6 to 32, step 1 | per unit | library | Element.lua | the text |
| Text | Font | `castbar.fontColor` | color | Font color | 10 | The color the text is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Default: the skin's color. | 1.00/1.00/1.00/1.00 |  | per unit | library | Element.lua | the text |
| Text | Font | `castbar.useClassColorFont` | bool | Use class color | 15 | Draw this text in the class color instead of the swatch beside it. Default: off. | false |  | per unit | library | Element.lua | the text |
| Text | Font | `castbar.fontFlags` | string | Font flags | 10 | Outline and monochrome rendering. From skin follows Font outline on the General page > Skin; any other choice is drawn as picked. Default: From skin. | @skin | From skin, None, Outline, Thick outline, Monochrome, Monochrome outline | per unit | library | Element.lua | the text |
| Text | Font | `castbar.fontShadow` | bool | Font shadow | 11 | Draw a soft shadow behind the text, for legibility over bright art. Default: off. | false |  | disabledIf, per unit | library | Element.lua | the text |
| Text | Font | `castbar.fontFromSkin` | bool | Use the skin's font | 19 | Draw this text in the skin's font. The font picker is not read while this is on. The skin and its font are set on the General page > Skin. Default: on. | true |  | per unit | library | Element.lua | the text |
| Text | Font | `castbar.fontColorFromSkin` | bool | Use the skin's color | 20 | Draw the text in the skin's color. Font color is not read while this is on, and Use class color comes first. Default: on. | true |  | per unit | host | Element.lua | the text |
| Text | Font | `castbar.fontShadowFromSkin` | bool | Use the skin's shadow | 21 | Draw the skin's text shadow. Font shadow is not read while this is on. Default: on. | true |  | per unit | host | Element.lua | the text |
| Icon | none | `castbar.showIcon` | bool | Show spell icon | 15 | Show the spell's icon at one end of the bar. Default: on. | true |  | per unit | host | Element.lua | icon and shield |
| Icon | none | `castbar.iconSide` | string | Icon side | 9 | Which end of the bar the icon sits at. Default: Left. Needs Show spell icon. | LEFT | LEFT=Left, RIGHT=Right | disabledIf, per unit | host | Element.lua | icon and shield |
| Icon | none | `castbar.showShield` | bool | Show shield | 11 | Show a small shield on a cast that cannot be interrupted. Default: on. | true |  | per unit | host | CastBars.lua | icon and shield |

### Target Frames

| Tab | Section | Path | Type | Label | Chars | Tooltip | Default | Range | Flags | Words by | Read by | Surface |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| General | none | `target.enabled` | bool | Enable target frames | 20 | Turn target frames on: one for each party member's target, and for yours when your own row is included. While it is off, none are shown and no targets are followed. Default: on. | true |  | solo | host | SecureFollow.lua, TargetFrames.lua, UnitButtons.lua | the display |
| General | none | `target.clickToTarget` | bool | Click to target | 15 | Left-click a target frame to target that unit yourself. Applied out of combat. Default: on. | true |  |  | host | TargetFrames.lua | the display |
| Size and position | Size | `target.width` | number | Width (px) | 10 | Width of each target frame, in pixels. Not read while Match party frame width stretches it. Default: 110 px. Multiplied by Master scale on the General page > Master controls. | 110 | 40 to 400, step 1 | disabledIf | host | Element.lua, TargetFrames.lua | the display's place and size |
| Size and position | Size | `target.height` | number | Height (px) | 11 | Height of each target frame, in pixels. Default: 20 px. Multiplied by Master scale on the General page > Master controls. | 20 | 8 to 60, step 1 |  | host | Element.lua, TargetFrames.lua | the display's place and size |
| Size and position | Position | `target.anchorMode` | string | Anchor mode | 11 | Attach each element to its party member's frame, or keep all five in one stack you place yourself. Default: Attach to party frames. | attached | attached=Attach to party frames, free=Free placement |  | host | Anchor.lua, Element.lua, SecureFollow.lua, UnitButtons.lua | the display's place and size |
| Size and position | Position | `target.matchWidth` | bool | Match party frame width | 23 | Stretch each target frame across its party frame, edge to edge. Width (px) is not read while this does. Default: off. Needs Anchor mode set to Attach to party frames. | false |  | disabledIf | host | Anchor.lua, Element.lua | the display's place and size |
| Size and position | Attached to party frames | `target.point` | string | Anchor point | 12 | The point of each target frame pinned to its party frame. Default: Top left. | TOPLEFT | the nine points | shown when target.anchorMode=attached | host | Anchor.lua, SecureFollow.lua | the display's place and size |
| Size and position | Attached to party frames | `target.relativePoint` | string | Party frame point | 17 | The point on the party frame it is pinned to. Default: Top right. | TOPRIGHT | the nine points | shown when target.anchorMode=attached | host | Anchor.lua | the display's place and size |
| Size and position | Attached to party frames | `target.offsetX` | number | X offset (px) | 13 | Horizontal offset from the anchor, in pixels. Default: 4 px. | 4 | -200 to 200, step 1 | shown when target.anchorMode=attached | host | Anchor.lua | the display's place and size |
| Size and position | Attached to party frames | `target.offsetY` | number | Y offset (px) | 13 | Vertical offset from the anchor, in pixels. Default: 0 px. | 0 | -200 to 200, step 1 | shown when target.anchorMode=attached | host | Anchor.lua | the display's place and size |
| Size and position | Free placement | `target.growth` | string | Growth direction | 16 | Which way new target frames are added to the stack. Default: Down. | DOWN | DOWN=Down, UP=Up, RIGHT=Right, LEFT=Left | shown when target.anchorMode=free | host | Anchor.lua | the display's place and size |
| Size and position | Free placement | `target.spacing` | number | Spacing (px) | 12 | Gap between the target frames in the stack, in pixels. Default: 4 px. | 4 | 0 to 40, step 1 | shown when target.anchorMode=free | host | Anchor.lua | the display's place and size |
| Bar | Fill | `target.barTexture` | string | Bar texture | 11 | The bar's fill texture. Default: the skin's texture. | Ka0s Default |  | disabledIf, per unit | library | Element.lua | the bar |
| Bar | Fill | `target.barAlpha` | number | Bar opacity | 11 | How opaque the bar's fill is. Default: 100%. | 1 | 0 to 1, step 0.05 | percent, per unit | library | TargetFrames.lua | the bar |
| Bar | Fill | `target.barColor` | color | Bar color | 9 | The color the bar's fill is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Default: the skin's color. | 0.25/0.75/0.25/1.00 |  | per unit | library | Element.lua | the bar |
| Bar | Fill | `target.useClassColorBar` | bool | Use class color | 15 | Draw this bar in the class color instead of the swatch beside it. Default: off. | false |  | per unit | library | Element.lua | the bar |
| Bar | Fill | `target.barTextureFromSkin` | bool | Use the skin's texture | 22 | Draw this bar in the skin's texture. The texture picker is not read while this is on. The skin and its texture are set on the General page > Skin. Default: on. | true |  | per unit | library | Element.lua | the bar |
| Bar | Fill | `target.barColorFromSkin` | bool | Use the skin's color | 20 | Draw the fill in the skin's color. Bar color is not read while this is on, and Use class color comes first. Default: on. | true |  | per unit | host | Element.lua | the bar |
| Bar | Reaction colors | `target.colorReaction` | bool | Color NPCs by reaction | 22 | Color a non-player target by how it feels about you. When the game hides that, the hostile color is used. Default: on. | true |  | per unit | host | TargetFrames.lua | the bar |
| Bar | Reaction colors | `target.hostileColor` | color | Hostile color | 13 | The color the bar is drawn in for a hostile NPC. Needs Color NPCs by reaction. | 0.85/0.20/0.20/1.00 |  | disabledIf, per unit | host | TargetFrames.lua | the bar |
| Bar | Reaction colors | `target.neutralColor` | color | Neutral color | 13 | The color the bar is drawn in for a neutral NPC. Needs Color NPCs by reaction. | 0.90/0.80/0.20/1.00 |  | disabledIf, per unit | host | TargetFrames.lua | the bar |
| Bar | Reaction colors | `target.friendlyColor` | color | Friendly color | 14 | The color the bar is drawn in for a friendly NPC. Needs Color NPCs by reaction. | 0.25/0.75/0.25/1.00 |  | disabledIf, per unit | host | TargetFrames.lua | the bar |
| Bar | Background | `target.bgColor` | color | Background color | 16 | The background color. Not read while Use class color is on, except for its opacity, which always applies. Default: the skin's color. | 0.00/0.00/0.00/0.60 |  | per unit | library | Element.lua | the bar |
| Bar | Background | `target.useClassColorBg` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. Default: off. | false |  | per unit | library | Element.lua | the bar |
| Bar | Background | `target.bgColorFromSkin` | bool | Use the skin's color | 20 | Draw the background in the skin's color. Background color is not read while this is on, and Use class color comes first. Default: on. | true |  | per unit | host | Element.lua | the bar |
| Bar | Border | `target.borderShow` | bool | Show border | 11 | Draw a border around this element. Default: off. | false |  | disabledIf, per unit | library | Element.lua | the bar |
| Bar | Border | `target.borderStyle` | string | Border style | 12 | The border texture. Default: the skin's border. | Blizzard Tooltip |  | disabledIf, per unit | library | Element.lua | the bar |
| Bar | Border | `target.borderSize` | number | Border thickness (px) | 21 | Border edge width, in pixels. Default: 8 px. | 8 | 0 to 16, step 1 | disabledIf, per unit | library | Element.lua | the bar |
| Bar | Border | `target.borderColor` | color | Border color | 12 | The color the border is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Default: the skin's color. | 0.00/0.00/0.00/1.00 |  | per unit | library | Element.lua | the bar |
| Bar | Border | `target.useClassColorBorder` | bool | Use class color | 15 | Draw this border in the class color instead of the swatch beside it. Default: off. | false |  | per unit | library | Element.lua | the bar |
| Bar | Border | `target.borderStyleFromSkin` | bool | Use the skin's border | 21 | Draw this border in the skin's border style and thickness. A skin with no border style of its own leaves them to the pickers and Show border. Default: on. | true |  | per unit | library | Element.lua | the bar |
| Bar | Border | `target.borderColorFromSkin` | bool | Use the skin's color | 20 | Draw the border in the skin's color. Border color is not read while this is on, and Use class color comes first. Default: on. | true |  | per unit | host | Element.lua | the bar |
| Text | Shown text | `target.showName` | bool | Show name | 9 | Show the target's name on the bar. Default: on. | true |  | per unit | host | TargetFrames.lua | the text |
| Text | Shown text | `target.showPercent` | bool | Show health percent | 19 | Show the target's health as a percentage, at the bar's right end. Default: on. Needs Update health (the General page > All elements). | true |  | disabledIf, per unit | host | TargetFrames.lua | the text |
| Text | Shown text | `target.showToT` | bool | Show target of target | 21 | Show who the target is targeting, on a line of its own, in their class color when the game says. Default: off. | false |  | per unit | host | TargetOfTarget.lua | the text |
| Text | Shown text | `target.totPoint` | string | Target of target position | 25 | Whether the line sits below or above the bar. Default: Below the bar. Needs Show target of target. | BOTTOM | BOTTOM=Below the bar, TOP=Above the bar | disabledIf, per unit | host | TargetOfTarget.lua | the text |
| Text | Font | `target.font` | string | Font | 4 | The face this text is drawn in. Default: the skin's font. | Ka0s Prototype |  | disabledIf, per unit | library | Element.lua | the text |
| Text | Font | `target.fontSize` | number | Font size | 9 | Height of the text, in points. Default: 10. | 10 | 6 to 32, step 1 | per unit | library | Element.lua | the text |
| Text | Font | `target.fontColor` | color | Font color | 10 | The color the text is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Default: the skin's color. | 1.00/1.00/1.00/1.00 |  | per unit | library | Element.lua | the text |
| Text | Font | `target.useClassColorFont` | bool | Use class color | 15 | Draw this text in the class color instead of the swatch beside it. Default: off. | false |  | per unit | library | Element.lua | the text |
| Text | Font | `target.fontFlags` | string | Font flags | 10 | Outline and monochrome rendering. From skin follows Font outline on the General page > Skin; any other choice is drawn as picked. Default: From skin. | @skin | From skin, None, Outline, Thick outline, Monochrome, Monochrome outline | per unit | library | Element.lua | the text |
| Text | Font | `target.fontShadow` | bool | Font shadow | 11 | Draw a soft shadow behind the text, for legibility over bright art. Default: off. | false |  | disabledIf, per unit | library | Element.lua | the text |
| Text | Font | `target.fontFromSkin` | bool | Use the skin's font | 19 | Draw this text in the skin's font. The font picker is not read while this is on. The skin and its font are set on the General page > Skin. Default: on. | true |  | per unit | library | Element.lua | the text |
| Text | Font | `target.fontColorFromSkin` | bool | Use the skin's color | 20 | Draw the text in the skin's color. Font color is not read while this is on, and Use class color comes first. Default: on. | true |  | per unit | host | Element.lua | the text |
| Text | Font | `target.fontShadowFromSkin` | bool | Use the skin's shadow | 21 | Draw the skin's text shadow. Font shadow is not read while this is on. Default: on. | true |  | per unit | host | Element.lua | the text |
| Marker | none | `target.showMarker` | bool | Show raid marker | 16 | Show the target's raid marker, when it has one. Default: on. | true |  | solo, per unit | host | TargetFrames.lua | raid marker |
| Marker | none | `target.markerPoint` | string | Bar anchor point | 16 | The point on the bar the marker's center sits on. Default: Top. Needs Show raid marker. | TOP | the nine points | disabledIf, per unit | host | Element.lua | raid marker |
| Marker | none | `target.markerSize` | number | Marker size (px, 0 = bar height) | 32 | Width and height of the raid marker, in pixels. 0 keeps it as tall as the bar. Default: 0, the bar's height. Needs Show raid marker. Multiplied by Master scale on the General page > Master controls. | 0 | 0 to 64, step 1 | disabledIf, per unit | host | Element.lua | the marker |
| Marker | none | `target.markerOffsetX` | number | X offset (px) | 13 | Horizontal offset from the anchor, in pixels. Default: 0 px. Needs Show raid marker. Multiplied by Master scale on the General page > Master controls. | 0 | -100 to 100, step 1 | disabledIf, per unit | host | Element.lua | raid marker |
| Marker | none | `target.markerOffsetY` | number | Y offset (px) | 13 | Vertical offset from the anchor, in pixels. Default: 0 px. Needs Show raid marker. Multiplied by Master scale on the General page > Master controls. | 0 | -100 to 100, step 1 | disabledIf, per unit | host | Element.lua | raid marker |

### Pet Frames

| Tab | Section | Path | Type | Label | Chars | Tooltip | Default | Range | Flags | Words by | Read by | Surface |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| General | none | `pet.enabled` | bool | Enable pet frames | 17 | Turn pet frames on: one for each party member's pet, and for yours when your own row is included. While it is off, none are shown and no pets are followed. Default: on. | true |  | solo | host | PetFrames.lua, SecureFollow.lua, UnitButtons.lua | the display |
| General | none | `pet.clickToTarget` | bool | Click to target | 15 | Left-click a pet frame to target that pet. Applied out of combat. Default: on. | true |  |  | host | PetFrames.lua | the display |
| Size and position | Size | `pet.width` | number | Width (px) | 10 | Width of each pet frame, in pixels. Not read while Match party frame width stretches it. Default: 80 px. Multiplied by Master scale on the General page > Master controls. | 80 | 40 to 400, step 1 | disabledIf | host | Element.lua, PetFrames.lua | the display's place and size |
| Size and position | Size | `pet.height` | number | Height (px) | 11 | Height of each pet frame, in pixels. Default: 14 px. Multiplied by Master scale on the General page > Master controls. | 14 | 8 to 60, step 1 |  | host | Element.lua, PetFrames.lua | the display's place and size |
| Size and position | Position | `pet.anchorMode` | string | Anchor mode | 11 | Attach each element to its party member's frame, or keep all five in one stack you place yourself. Default: Attach to party frames. | attached | attached=Attach to party frames, free=Free placement |  | host | Anchor.lua, Element.lua, SecureFollow.lua, UnitButtons.lua | the display's place and size |
| Size and position | Position | `pet.matchWidth` | bool | Match party frame width | 23 | Stretch each pet frame across its party frame, edge to edge. Width (px) is not read while this does. Default: off. Needs Anchor mode set to Attach to party frames. | false |  | disabledIf | host | Anchor.lua, Element.lua | the display's place and size |
| Size and position | Attached to party frames | `pet.point` | string | Anchor point | 12 | The point of each pet frame pinned to its party frame. Default: Top left. | TOPLEFT | the nine points | shown when pet.anchorMode=attached | host | Anchor.lua, SecureFollow.lua | the display's place and size |
| Size and position | Attached to party frames | `pet.relativePoint` | string | Party frame point | 17 | The point on the party frame it is pinned to. Default: Top right. | TOPRIGHT | the nine points | shown when pet.anchorMode=attached | host | Anchor.lua | the display's place and size |
| Size and position | Attached to party frames | `pet.offsetX` | number | X offset (px) | 13 | Horizontal offset from the anchor, in pixels. Default: 4 px. | 4 | -200 to 200, step 1 | shown when pet.anchorMode=attached | host | Anchor.lua | the display's place and size |
| Size and position | Attached to party frames | `pet.offsetY` | number | Y offset (px) | 13 | Vertical offset from the anchor, in pixels. Default: -20 px. | -20 | -200 to 200, step 1 | shown when pet.anchorMode=attached | host | Anchor.lua | the display's place and size |
| Size and position | Free placement | `pet.growth` | string | Growth direction | 16 | Which way new pet frames are added to the stack. Default: Down. | DOWN | DOWN=Down, UP=Up, RIGHT=Right, LEFT=Left | shown when pet.anchorMode=free | host | Anchor.lua | the display's place and size |
| Size and position | Free placement | `pet.spacing` | number | Spacing (px) | 12 | Gap between the pet frames in the stack, in pixels. Default: 4 px. | 4 | 0 to 40, step 1 | shown when pet.anchorMode=free | host | Anchor.lua | the display's place and size |
| Bar | Fill | `pet.barTexture` | string | Bar texture | 11 | The bar's fill texture. Default: the skin's texture. | Ka0s Default |  | disabledIf, per unit | library | Element.lua | the bar |
| Bar | Fill | `pet.barAlpha` | number | Bar opacity | 11 | How opaque the bar's fill is. Default: 100%. | 1 | 0 to 1, step 0.05 | percent, per unit | library | PetFrames.lua | the bar |
| Bar | Fill | `pet.barColor` | color | Bar color | 9 | The color the bar's fill is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Default: the skin's color. | 0.35/0.70/0.35/1.00 |  | per unit | library | Element.lua | the bar |
| Bar | Fill | `pet.useClassColorBar` | bool | Use class color | 15 | Draw this bar in the class color instead of the swatch beside it. Default: off. | false |  | per unit | library | Element.lua | the bar |
| Bar | Fill | `pet.barTextureFromSkin` | bool | Use the skin's texture | 22 | Draw this bar in the skin's texture. The texture picker is not read while this is on. The skin and its texture are set on the General page > Skin. Default: on. | true |  | per unit | library | Element.lua | the bar |
| Bar | Fill | `pet.barColorFromSkin` | bool | Use the skin's color | 20 | Draw the fill in the skin's color. Bar color is not read while this is on, and Use class color comes first. Default: on. | true |  | per unit | host | Element.lua | the bar |
| Bar | Background | `pet.bgColor` | color | Background color | 16 | The background color. Not read while Use class color is on, except for its opacity, which always applies. Default: the skin's color. | 0.00/0.00/0.00/0.60 |  | per unit | library | Element.lua | the bar |
| Bar | Background | `pet.useClassColorBg` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. Default: off. | false |  | per unit | library | Element.lua | the bar |
| Bar | Background | `pet.bgColorFromSkin` | bool | Use the skin's color | 20 | Draw the background in the skin's color. Background color is not read while this is on, and Use class color comes first. Default: on. | true |  | per unit | host | Element.lua | the bar |
| Bar | Border | `pet.borderShow` | bool | Show border | 11 | Draw a border around this element. Default: off. | false |  | disabledIf, per unit | library | Element.lua | the bar |
| Bar | Border | `pet.borderStyle` | string | Border style | 12 | The border texture. Default: the skin's border. | Blizzard Tooltip |  | disabledIf, per unit | library | Element.lua | the bar |
| Bar | Border | `pet.borderSize` | number | Border thickness (px) | 21 | Border edge width, in pixels. Default: 8 px. | 8 | 0 to 16, step 1 | disabledIf, per unit | library | Element.lua | the bar |
| Bar | Border | `pet.borderColor` | color | Border color | 12 | The color the border is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Default: the skin's color. | 0.00/0.00/0.00/1.00 |  | per unit | library | Element.lua | the bar |
| Bar | Border | `pet.useClassColorBorder` | bool | Use class color | 15 | Draw this border in the class color instead of the swatch beside it. Default: off. | false |  | per unit | library | Element.lua | the bar |
| Bar | Border | `pet.borderStyleFromSkin` | bool | Use the skin's border | 21 | Draw this border in the skin's border style and thickness. A skin with no border style of its own leaves them to the pickers and Show border. Default: on. | true |  | per unit | library | Element.lua | the bar |
| Bar | Border | `pet.borderColorFromSkin` | bool | Use the skin's color | 20 | Draw the border in the skin's color. Border color is not read while this is on, and Use class color comes first. Default: on. | true |  | per unit | host | Element.lua | the bar |
| Text | Shown text | `pet.showName` | bool | Show name | 9 | Show the pet's name on the bar. Default: on. | true |  | per unit | host | PetFrames.lua | the text |
| Text | Shown text | `pet.showPercent` | bool | Show health percent | 19 | Show the pet's health as a percentage, at the bar's right end. Default: off. Needs Update health (the General page > All elements). | false |  | disabledIf, per unit | host | PetFrames.lua | the text |
| Text | Font | `pet.font` | string | Font | 4 | The face this text is drawn in. Default: the skin's font. | Ka0s Prototype |  | disabledIf, per unit | library | Element.lua | the text |
| Text | Font | `pet.fontSize` | number | Font size | 9 | Height of the text, in points. Default: 9. | 9 | 6 to 32, step 1 | per unit | library | Element.lua | the text |
| Text | Font | `pet.fontColor` | color | Font color | 10 | The color the text is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Default: the skin's color. | 1.00/1.00/1.00/1.00 |  | per unit | library | Element.lua | the text |
| Text | Font | `pet.useClassColorFont` | bool | Use class color | 15 | Draw this text in the class color instead of the swatch beside it. Default: off. | false |  | per unit | library | Element.lua | the text |
| Text | Font | `pet.fontFlags` | string | Font flags | 10 | Outline and monochrome rendering. From skin follows Font outline on the General page > Skin; any other choice is drawn as picked. Default: From skin. | @skin | From skin, None, Outline, Thick outline, Monochrome, Monochrome outline | per unit | library | Element.lua | the text |
| Text | Font | `pet.fontShadow` | bool | Font shadow | 11 | Draw a soft shadow behind the text, for legibility over bright art. Default: off. | false |  | disabledIf, per unit | library | Element.lua | the text |
| Text | Font | `pet.fontFromSkin` | bool | Use the skin's font | 19 | Draw this text in the skin's font. The font picker is not read while this is on. The skin and its font are set on the General page > Skin. Default: on. | true |  | per unit | library | Element.lua | the text |
| Text | Font | `pet.fontColorFromSkin` | bool | Use the skin's color | 20 | Draw the text in the skin's color. Font color is not read while this is on, and Use class color comes first. Default: on. | true |  | per unit | host | Element.lua | the text |
| Text | Font | `pet.fontShadowFromSkin` | bool | Use the skin's shadow | 21 | Draw the skin's text shadow. Font shadow is not read while this is on. Default: on. | true |  | per unit | host | Element.lua | the text |
| Marker | none | `pet.showMarker` | bool | Show raid marker | 16 | Show the pet's raid marker, when it has one. Default: on. | true |  | solo, per unit | host | PetFrames.lua | raid marker |
| Marker | none | `pet.markerPoint` | string | Bar anchor point | 16 | The point on the bar the marker's center sits on. Default: Top. Needs Show raid marker. | TOP | the nine points | disabledIf, per unit | host | Element.lua | raid marker |
| Marker | none | `pet.markerSize` | number | Marker size (px, 0 = bar height) | 32 | Width and height of the raid marker, in pixels. 0 keeps it as tall as the bar. Default: 0, the bar's height. Needs Show raid marker. Multiplied by Master scale on the General page > Master controls. | 0 | 0 to 64, step 1 | disabledIf, per unit | host | Element.lua | the marker |
| Marker | none | `pet.markerOffsetX` | number | X offset (px) | 13 | Horizontal offset from the anchor, in pixels. Default: 0 px. Needs Show raid marker. Multiplied by Master scale on the General page > Master controls. | 0 | -100 to 100, step 1 | disabledIf, per unit | host | Element.lua | raid marker |
| Marker | none | `pet.markerOffsetY` | number | Y offset (px) | 13 | Vertical offset from the anchor, in pixels. Default: 0 px. Needs Show raid marker. Multiplied by Master scale on the General page > Master controls. | 0 | -100 to 100, step 1 | disabledIf, per unit | host | Element.lua | raid marker |
