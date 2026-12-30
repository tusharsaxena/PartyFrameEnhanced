# Settings review 2026-12-30: inventory

- **Addon:** Ka0s Party Frame Enhanced 2.2.0 (`PartyFrameEnhanced.toc`), branch `feat/2026-12-30-pre-release`, read at
  `4612b22`.
- **Vendored LibKa0s:** v1.150.0 (the root `CLAUDE.md` provenance line).
- **Standard:** v2.153.1
- **Standard's source:** fetched from `master`; the sibling checkout is at the same commit, `2a41941`.
- **Clients:** `retail+forever` (`scripts/roster_clients.py`).
- **Follows:** `docs/settings-rework/2026-12-09/` (layout, finished). No coverage or words pass was ever run here, so
  everything was read. `docs/settings-panel.md` has no `## Fixed by design` section yet (audit finding PFE-41).
- **How it was read:** the row table comes from the live schema of a headless load through `tests/run.lua`'s own loader,
  once per client. Tooltips are what the hover draws, the library's default sentence included. Elements come from the
  code and the visual and timing greps. No screenshots.
- **Requests:** three open issues, all `state:triaged` as *not now*: #2 (more frame systems), #9 (translations) and #11
  (arena frames). Each is a new feature, not a control for something drawn today. The one CurseForge comment from a
  player, about WoW Forever support, is answered.

## The renderer's rules, as read in v1.150.0

- Tabs are partitioned by `group`, in declaration order across the rows registered for the page
  (`libs/LibKa0s/OptionsTabbed.lua`). `NS.SchemaForPage` sorts each group by the row's `order` first.
- A section heading is drawn whenever `subgroup` changes inside a group (`libs/LibKa0s/OptionsFlow.lua`), so a split
  subgroup would draw its heading twice. A row with no `subgroup` draws none.
- `afterGroup` fires once after a group's last row, `skipRender` rows included. The *Master controls* button pair hangs on
  it. This addon passes no `afterSubgroup`.
- The one host tab is *Skin*, keyed `Appearance`. It takes that group's place, last. The group's own rows are all
  `skipRender`: they exist for the slash commands, the defaults and the resets.
- While *Style for* names one unit, only the `perUnit` rows are handed over, so Bar, Text, Icon and Marker are the only
  tabs.
- A composed row carries `defaultAfter`, and the hover adds *Default: <value>.* there
  (`libs/LibKa0s/OptionsDefaultLine.lua`). A row this addon writes itself gets no such sentence.

## Baseline

| Check | Retail | WoW Forever |
|---|---|---|
| `lua tests/run.lua` | 812 passed, 0 failed, 1 skipped | 812 passed, 0 failed, 1 skipped |
| the same with `--jobs auto` | 812 passed, 0 failed, 1 skipped | 812 passed, 0 failed, 1 skipped |
| `ka0s-bounded luacheck .` | 0 warnings, 0 errors in 101 files | the same run |
| `lua tests/perf.lua` | 55 budget checks, 0 over | not run by this step |

## Density (options-ui-§34) and the two-line floor (options-ui-§13)

Counted in the state that shows the most rows. Buttons are not rows. The ceilings are 12 rows a section and 6 sections a
tab.

| Page > tab | Sections (rows) | Sections | Result |
|---|---|---|---|
| General > Master controls | one, unheaded (7) | 1 | within |
| General > All elements | Party frames (3), Out-of-range fade (4), Health updates (2) | 3 | within |
| General > Window | one, unheaded (4) | 1 | within |
| General > Skin | the library's tab (7 settings) | the library's | within |
| Cast Bars, Target Frames, Pet Frames > General | one, unheaded (2) | 1 | within, two lines: the first row is alone on its line |
| the same three > Size and position | Size (2), Position (2), then Attached to party frames (4) or Free placement (2) | 3 | within |
| Cast Bars > Bar | Fill (8), Cast state colors (4), Background (3), Border (7) | 4 | within |
| Target Frames > Bar | Fill (6), Reaction colors (4), Background (3), Border (7) | 4 | within |
| Pet Frames > Bar | Fill (6), Background (3), Border (7) | 3 | within |
| Cast Bars > Text | Shown text (3), Font (9) | 2 | within |
| Target Frames > Text | Shown text (4), Font (9) | 2 | within |
| Pet Frames > Text | Shown text (2), Font (9) | 2 | within |
| Cast Bars > Icon | one, unheaded (3) | 1 | within |
| Target Frames, Pet Frames > Marker | one, unheaded (4) | 1 | within |
| Profiles | AceDBOptions' own page | n/a | exempt |

161 rows are drawn: 71 in the library's words, 90 in this addon's. No label is over 40 characters. The longest is *Target
health refresh (seconds)*, 31.

## Elements and knobs

Every row holds on both clients unless it says otherwise. Marks: `R` a settings row, `T` a skin token, `L` a library row
or spec, `K` a row of the skin gate's allow-list, `—` no control, `n/a` does not apply. `F-n` and `SC-n` point to
`03_PROPOSAL.md` and `02_FINDINGS.md`. *Hot* means read on every frame or tick.

| # | Element or knob | Where | Value today | Kind | Mark |
|---|---|---|---|---|---|
| 1 | Cast bar, target frame and pet frame: width and height | `modules/Element.lua:305` | per display | size | R:`<page>.width`, `.height`, `.matchWidth` |
| 2 | Their place: anchor, offsets, stack growth and spacing | `modules/Anchor.lua:63`, `:170` | per display | position | R:`<page>.anchorMode` and its two blocks |
| 3 | Where a free-placement stack stands | `modules/Anchor.lua:92`, `:423` | a drag, stored as `<page>.position` | position | — (drag and *Reset position* only) F-1 |
| 4 | Overall scale and opacity | `modules/Element.lua:286`, `:297` | 1, 100% | size | R:`scale`, `alpha` |
| 5 | Layer the displays draw on | `modules/RangeFade.lua` | match party frames | position | R:`general.strata` |
| 6 | Bar fill: texture, opacity, color, class color | `modules/Element.lua:171`, `:340` | the skin's | look | R + T:`bar.texture`, `pf.castFill`, `pf.targetFill`, `pf.petFill` |
| 7 | Background color | `modules/Element.lua:353` | the skin's | look | R + T:`pf.barBg` |
| 8 | Border style, thickness, color | `modules/Element.lua:211` | the skin's | look | R + T:`bar.borderStyle`, `bar.borderSize`, `bar.border` |
| 9 | Text face, size, flags, color, shadow | `modules/Element.lua:243` | the skin's; 11, 10, 9 points | look, size | R + T:`hud.font`, `hud.text`, `hud.shadow`, `hud.outline` |
| 10 | Cast state colors, four | `modules/CastBars.lua:154` | per state | look | R:`castbar.*Color` |
| 11 | NPC reaction colors, three | `modules/TargetFrames.lua:75` | per reaction | look | R:`target.*Color`, `target.colorReaction` |
| 12 | Which text is shown | `modules/CastBars.lua:289`, `modules/UnitButtons.lua:136`, `modules/TargetOfTarget.lua:67` | per display | what shows | R:`show*`, `target.totPoint` |
| 13 | How time left and health percent are written | `modules/CastBars.lua:425`, `modules/UnitButtons.lua:117` | `1.2`; whole percent | what shows | — F-2 |
| 14 | Where the text sits inside the bar | `modules/Element.lua:251` | name left, number right, 3 px in | position | — F-3 |
| 15 | Gap between the bar and the target of target line | `modules/TargetOfTarget.lua:46` | 1 px, 2 px in | position | — F-3 |
| 16 | Spell icon: shown, side | `modules/Element.lua:111` | on, left | what shows | R:`castbar.showIcon`, `.iconSide` |
| 17 | Spell icon: size | `modules/Element.lua:118` | a square as tall as the bar | size | — F-4 |
| 18 | Spell icon: edge and crop | `modules/Element.lua:34` | the skin's, the library's crop | look | T:`icon.border` |
| 19 | Shield: shown | `modules/CastBars.lua:171` | on | what shows | R:`castbar.showShield` |
| 20 | Shield: size and place | `modules/Element.lua:197` | 1.6 times the bar height, over the left end | size | — F-5 |
| 21 | Spark: shown | `modules/CastBars.lua:363` | on | what shows | R:`castbar.showSpark` |
| 22 | Spark: size | `modules/Element.lua:192` | 0.6 by 2 times the bar height | size | — F-5 |
| 23 | Empower stage marks: shown, color | `modules/CastBars.lua:237` | on, the skin's (Retail only) | what shows, look | R:`castbar.showEmpowerStages` + T:`pf.stagePip` |
| 24 | Empower stage marks: width | `modules/CastBars.lua:76` | 2 px (Retail only) | size | — F-5 |
| 25 | Raid marker: shown, place | `modules/Element.lua:203` | on, top | what shows, position | R:`<page>.showMarker`, `.markerPoint`, `.markerOffset*` |
| 26 | Raid marker: size | `modules/Element.lua:202` | as tall as the bar | size | — **SC-2** |
| 27 | Blizzard art for the spark, shield and raid marker | `modules/Element.lua:16` | the client's own files | look | — F-6 |
| 28 | Style per party member | `core/UnitStyle.lua` | none | look | R:the *Style for* band |
| 29 | How long an interrupted cast stays up | `modules/CastBars.lua:48` | 0.5 seconds | timing | — **SC-1** |
| 30 | How long a cast bar takes to fade out | `modules/CastBars.lua:49` | 0.3 seconds | timing, hot | — **SC-1** |
| 31 | Whether it fades out | `modules/CastBars.lua:402` | on | behavior | R:`castbar.fadeOut` |
| 32 | How often the time left is rewritten | `modules/CastBars.lua:47` | 0.1 seconds | timing, hot | — F-2 |
| 33 | Out-of-range fade: how and how far | `modules/RangeFade.lua:318` | copy the party frame | behavior | R:`general.rangeFadeMode`, `general.rangeAlpha*` |
| 34 | Out-of-range fade on Blizzard's classic party frames | `modules/RangeFade.lua:84` | 50%, past about 40 yards | look | — F-7 |
| 35 | Own range check: spells and pace | `modules/RangeFade.lua:85`, `:97` | a list per class, every 0.5 seconds | behavior | — F-8 |
| 36 | Health updates: on, and the pace | `modules/TargetFrames.lua:244` | on, 0.2 seconds | timing, hot | R:`general.updateHealth`, `general.tickInterval` |
| 37 | When the displays show | `modules/Element.lua:447` | always, in a party | behavior | R:`visibility`, `<page>.enabled`, `general.includePlayer` |
| 38 | Party of two to five only | `core/Units.lua:51` | no solo, no raid | behavior | — F-9 |
| 39 | Which party frames to attach to | `modules/Providers.lua` | automatic | behavior | R:`general.provider` |
| 40 | Left click on a target or pet frame | `modules/UnitButtons.lua:91` | targets the unit | behavior | R:`<page>.clickToTarget` |
| 41 | Other mouse buttons on them | `modules/UnitButtons.lua:91` | nothing | behavior | — F-10 |
| 42 | Order of the members in a free stack | `core/Units.lua:11` | you, then party 1 to 4 | position | — F-11 |
| 43 | Drag plate and caption | `modules/Anchor.lua:263`, `:300` | the skin's; caption 2 px above | look | T:`pf.mover`, `accent` |
| 44 | Stand-in party frame: its look | `modules/StandIn.lua:114` | the frame it imitates | look | K:the `SD-RULE` rows of `tests/skin_facts.lua` |
| 45 | Stand-in party frame: size, place, sample data | `modules/StandIn.lua:59` | copied, with a fallback size | what shows | — F-12 |
| 46 | Stand-in and tool window fades and size | `core/FadeSetup.lua` | on, 0.2 and 0.2 seconds, 1 | timing | L:`O.FadeRows` |
| 47 | First-run skin picker | `core/SkinSetup.lua:243` | once per profile, 2 seconds after login | timing | — F-13 |
| 48 | Minimap button, its tooltip and menu | `core/LauncherSetup.lua` | shown | what shows | R:`global.minimap.shown` + L:Launcher |
| 49 | Settings panel, console and report look | library | the skin's | look | T:the skin, with *Ignore settings panel* |
| 50 | Sounds and chat announcements | none | none sent | what shows | n/a (the addon plays and announces nothing) |

## Settings rows

The two clients differ in one cell: the default skin. *Per unit* rows can be set for one party member through *Style for*.
*Words by* says who wrote the label and tooltip. Three stored things have no row on purpose: `skin.fullSkinReset` (a
migration stamp), `<page>.position` (written by a drag) and `<page>.units` (written through the per-unit rows).

Widgets that are not rows: the *Style for* band with *Same as others* on the three feature pages
(`settings/ElementRows.lua:231`), *Reset position* and *Reset all settings* on Master controls, the *Skin* tab, and the
Profiles page. No control is drawn on two pages. The location texts in use are *the General page > Skin* (library) and *the
General page > All elements* (*Show health percent*), and both exist.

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
| All elements | Party frames | `general.provider` | string | Frame system | 12 | Which party frames the elements attach to. Automatic uses EllesmereUI's party frames when they are shown and Blizzard's otherwise. | auto | auto=Automatic, blizzard=Blizzard, ellesmere=EllesmereUI |  | host | Diagnostics.lua, Providers.lua | all three displays |
| All elements | Party frames | `general.includePlayer` | bool | Include my own row | 18 | Show a cast bar, target frame and pet frame for yourself too, wherever your party frames show you (and always in free placement). | true |  |  | host | Diagnostics.lua, Providers.lua, Units.lua | all three displays |
| All elements | Party frames | `general.strata` | string | Frame strata | 12 | Which layer the cast bars, target frames and pet frames draw on. Match party frames puts them on your party frames' layer, just above them, so windows that cover your party frames cover these too. Pick a higher layer if something hides them. The layer this frame draws in. Background and Low draw under most of the interface, Medium is the default for displays, and High draws over other windows, in the same layer as the game's Settings window. Dialog and above also cover confirmation dialogs, this addon's debug console and the Settings window, so a frame placed there can hide them. | auto | auto=Match party frames, background=Background, low=Low, medium=Medium, high=High, dialog=Dialog |  | host | Constants.lua, RangeFade.lua | all three displays |
| All elements | Out-of-range fade | `general.rangeFadeMode` | string | Out-of-range fade | 17 | How each party member's cast bar, target frame and pet frame fade when the member is out of range. Copy party frame draws them as faded as their party frame; Blizzard's classic party frames don't fade, so there they fade to half opacity past about 40 yards. Own range check measures the range with one of your own spells (a heal, or a resurrect for a dead member) and fades each kind of element to its own opacity. Off never fades them. | copy | off=Off, copy=Copy party frame, own=Own range check | solo | host | RangeFade.lua | all three displays |
| All elements | Out-of-range fade | `general.rangeAlphaCast` | number | Cast bar opacity | 16 | How opaque a party member's cast bar is while they are out of your range. Needs Out-of-range fade set to Own range check. | 0.5 | 0 to 1, step 0.05 | disabledIf | host | RangeFade.lua | all three displays |
| All elements | Out-of-range fade | `general.rangeAlphaTarget` | number | Target frame opacity | 20 | How opaque a party member's target frame is while the party member is out of your range (the range to the member, not to their target). Needs Out-of-range fade set to Own range check. | 0.5 | 0 to 1, step 0.05 | disabledIf | host | RangeFade.lua | all three displays |
| All elements | Out-of-range fade | `general.rangeAlphaPet` | number | Pet frame opacity | 17 | How opaque a party member's pet frame is while the party member is out of your range. Needs Out-of-range fade set to Own range check. | 0.5 | 0 to 1, step 0.05 | disabledIf | host | RangeFade.lua | all three displays |
| All elements | Health updates | `general.updateHealth` | bool | Update health | 13 | Track health on target and pet frames. Off: their bars stay full with no percent, and no health updates run. | true |  |  | host | PetFrames.lua, TargetFrames.lua | all three displays |
| All elements | Health updates | `general.tickInterval` | number | Target health refresh (seconds) | 31 | How often a shown target frame's health updates. Lower is smoother and costs more. Pet frames update on the game's own health events. Needs Update health. | 0.2 | 0.1 to 1, step 0.05 | disabledIf | host | TargetFrames.lua | all three displays |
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
| General | none | `castbar.enabled` | bool | Enable cast bars | 16 | Show a cast bar for each party member (and for you, when your own row is included). | true |  | solo | host | CastBars.lua, SecureFollow.lua | the display |
| General | none | `castbar.fadeOut` | bool | Fade out when a cast ends | 25 | Fade the bar out when a cast ends, including after an interrupted cast's hold, instead of hiding it at once. | true |  |  | host | CastBars.lua | the display |
| Size and position | Size | `castbar.width` | number | Width (px) | 10 | Element width in pixels, before Master scale. Dimmed while attached with Match party frame width on. | 140 | 40 to 400, step 1 | disabledIf | host | CastBars.lua, Element.lua | the display's place and size |
| Size and position | Size | `castbar.height` | number | Height (px) | 11 | Element height in pixels, before Master scale. | 16 | 8 to 60, step 1 |  | host | CastBars.lua, Element.lua | the display's place and size |
| Size and position | Position | `castbar.anchorMode` | string | Anchor mode | 11 | Attach each element to its party member's frame, or keep all five in one stack you place yourself. | attached | attached=Attach to party frames, free=Free placement |  | host | Anchor.lua, CastBars.lua, Element.lua, SecureFollow.lua | the display's place and size |
| Size and position | Position | `castbar.matchWidth` | bool | Match party frame width | 23 | Attached only (dimmed in free placement): stretch each element across its party frame, edge to edge. Width is then ignored. | true |  | disabledIf | host | Anchor.lua, Element.lua | the display's place and size |
| Size and position | Attached to party frames | `castbar.point` | string | Anchor point | 12 | The point on the element that is pinned. | TOP | the nine points | shown when castbar.anchorMode=attached | host | Anchor.lua, SecureFollow.lua | the display's place and size |
| Size and position | Attached to party frames | `castbar.relativePoint` | string | Party frame point | 17 | The point on the party frame it is pinned to. | TOP | the nine points | shown when castbar.anchorMode=attached | host | Anchor.lua | the display's place and size |
| Size and position | Attached to party frames | `castbar.offsetX` | number | X offset (px) | 13 | Horizontal nudge from the pin, in pixels. | 0 | -200 to 200, step 1 | shown when castbar.anchorMode=attached | host | Anchor.lua | the display's place and size |
| Size and position | Attached to party frames | `castbar.offsetY` | number | Y offset (px) | 13 | Vertical nudge from the pin, in pixels. | 0 | -200 to 200, step 1 | shown when castbar.anchorMode=attached | host | Anchor.lua | the display's place and size |
| Size and position | Free placement | `castbar.growth` | string | Growth direction | 16 | Which way the stack grows from its first element. | DOWN | DOWN=Down, UP=Up, RIGHT=Right, LEFT=Left | shown when castbar.anchorMode=free | host | Anchor.lua | the display's place and size |
| Size and position | Free placement | `castbar.spacing` | number | Spacing (px) | 12 | Gap between elements in the stack, in pixels. | 4 | 0 to 40, step 1 | shown when castbar.anchorMode=free | host | Anchor.lua | the display's place and size |
| Bar | Fill | `castbar.barTexture` | string | Bar texture | 11 | The bar's fill texture. Default: the skin's texture. | Ka0s Default |  | disabledIf, per unit | library | Element.lua | the bar |
| Bar | Fill | `castbar.barAlpha` | number | Bar opacity | 11 | How opaque the bar's fill is. Default: 100%. | 1 | 0 to 1, step 0.05 | percent, per unit | library | CastBars.lua | the bar |
| Bar | Fill | `castbar.barColor` | color | Normal cast color | 17 | The color the bar's fill is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Default: the skin's color. | 1.00/0.70/0.00/1.00 |  | per unit | library | Element.lua | the bar |
| Bar | Fill | `castbar.useClassColorBar` | bool | Use class color | 15 | Draw this bar in the class color instead of the swatch beside it. Default: off. | false |  | per unit | library | Element.lua | the bar |
| Bar | Fill | `castbar.barTextureFromSkin` | bool | Use the skin's texture | 22 | Draw this bar in the skin's texture. The texture picker is not read while this is on. The skin and its texture are set on the General page > Skin. Default: on. | true |  | per unit | library | Element.lua | the bar |
| Bar | Fill | `castbar.barColorFromSkin` | bool | Use the skin's color | 20 | Draw the fill in the skin's color. The bar color is not read while this is on. | true |  | per unit | host | Element.lua | the bar |
| Bar | Fill | `castbar.showSpark` | bool | Show spark | 10 | A bright edge riding the fill. | true |  | per unit | host | CastBars.lua | the bar |
| Bar | Fill | `castbar.showEmpowerStages` | bool | Show empower stages | 19 | A thin mark at the end of each stage of an empowered spell (Evoker), so you can see which stage it has reached. Retail only. | true |  | per unit | host | CastBars.lua | the bar |
| Bar | Cast state colors | `castbar.channelColor` | color | Channel color | 13 | Fill color while channeling. | 0.30/0.70/1.00/1.00 |  | per unit | host | CastBars.lua | the bar |
| Bar | Cast state colors | `castbar.empowerColor` | color | Empowered color | 15 | Fill color while charging an empowered spell. | 0.80/0.50/1.00/1.00 |  | per unit | host | CastBars.lua | the bar |
| Bar | Cast state colors | `castbar.uninterruptibleColor` | color | Can't be interrupted color | 26 | Fill color for a cast that cannot be interrupted. | 0.60/0.60/0.60/1.00 |  | per unit | host | CastBars.lua | the bar |
| Bar | Cast state colors | `castbar.failedColor` | color | Interrupted color | 17 | Fill color while an interrupted or failed cast is held. | 0.90/0.20/0.20/1.00 |  | per unit | host | CastBars.lua | the bar |
| Bar | Background | `castbar.bgColor` | color | Background color | 16 | The background color. Not read while Use class color is on, except for its opacity, which always applies. Default: the skin's color. | 0.00/0.00/0.00/0.60 |  | per unit | library | Element.lua | the bar |
| Bar | Background | `castbar.useClassColorBg` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. Default: off. | false |  | per unit | library | Element.lua | the bar |
| Bar | Background | `castbar.bgColorFromSkin` | bool | Use the skin's color | 20 | Draw the background in the skin's color. Background color is not read while this is on. | true |  | per unit | host | Element.lua | the bar |
| Bar | Border | `castbar.borderShow` | bool | Show border | 11 | Draw a border around this element. Default: off. | false |  | disabledIf, per unit | library | Element.lua | the bar |
| Bar | Border | `castbar.borderStyle` | string | Border style | 12 | The border texture. Default: the skin's border. | Blizzard Tooltip |  | disabledIf, per unit | library | Element.lua | the bar |
| Bar | Border | `castbar.borderSize` | number | Border thickness (px) | 21 | Border edge width, in pixels. Default: 8 px. | 8 | 0 to 16, step 1 | disabledIf, per unit | library | Element.lua | the bar |
| Bar | Border | `castbar.borderColor` | color | Border color | 12 | The color the border is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Default: the skin's color. | 0.00/0.00/0.00/1.00 |  | per unit | library | Element.lua | the bar |
| Bar | Border | `castbar.useClassColorBorder` | bool | Use class color | 15 | Draw this border in the class color instead of the swatch beside it. Default: off. | false |  | per unit | library | Element.lua | the bar |
| Bar | Border | `castbar.borderStyleFromSkin` | bool | Use the skin's border | 21 | Draw this border in the skin's border style and thickness. A skin with no border style of its own leaves them to the pickers and Show border. Default: on. | true |  | per unit | library | Element.lua | the bar |
| Bar | Border | `castbar.borderColorFromSkin` | bool | Use the skin's color | 20 | Draw the border in the skin's color. Border color is not read while this is on. | true |  | per unit | host | Element.lua | the bar |
| Text | Shown text | `castbar.showName` | bool | Show spell name | 15 | The spell's name on the bar. | true |  | per unit | host | CastBars.lua | the text |
| Text | Shown text | `castbar.showTarget` | bool | Show cast target | 16 | Who the spell is aimed at, after its name (Flash Heal » Tank), in their class color when the game says. Nothing shows for a spell with no target. | false |  | per unit | host | CastBars.lua | the text |
| Text | Shown text | `castbar.showTime` | bool | Show time left | 14 | Seconds left on the cast, at the bar's right end. | true |  | per unit | host | CastBars.lua | the text |
| Text | Font | `castbar.font` | string | Font | 4 | The face this text is drawn in. Default: the skin's font. | Ka0s Prototype |  | disabledIf, per unit | library | Element.lua | the text |
| Text | Font | `castbar.fontSize` | number | Font size | 9 | Height of the text, in points. Default: 11. | 11 | 6 to 32, step 1 | per unit | library | Element.lua | the text |
| Text | Font | `castbar.fontColor` | color | Font color | 10 | The color the text is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Default: the skin's color. | 1.00/1.00/1.00/1.00 |  | per unit | library | Element.lua | the text |
| Text | Font | `castbar.useClassColorFont` | bool | Use class color | 15 | Draw this text in the class color instead of the swatch beside it. Default: off. | false |  | per unit | library | Element.lua | the text |
| Text | Font | `castbar.fontFlags` | string | Font flags | 10 | Outline and monochrome rendering. From skin follows Font outline on the General page > Skin; any other choice is drawn as picked. Default: From skin. | @skin | From skin, None, Outline, Thick outline, Monochrome, Monochrome outline | per unit | library | Element.lua | the text |
| Text | Font | `castbar.fontShadow` | bool | Font shadow | 11 | Draw a soft shadow behind the text, for legibility over bright art. Default: off. | false |  | disabledIf, per unit | library | Element.lua | the text |
| Text | Font | `castbar.fontFromSkin` | bool | Use the skin's font | 19 | Draw this text in the skin's font. The font picker is not read while this is on. The skin and its font are set on the General page > Skin. Default: on. | true |  | per unit | library | Element.lua | the text |
| Text | Font | `castbar.fontColorFromSkin` | bool | Use the skin's color | 20 | Draw the text in the skin's color. Font color is not read while this is on. | true |  | per unit | host | Element.lua | the text |
| Text | Font | `castbar.fontShadowFromSkin` | bool | Use the skin's shadow | 21 | Draw the skin's text shadow. Font shadow is not read while this is on. | true |  | per unit | host | Element.lua | the text |
| Icon | none | `castbar.showIcon` | bool | Show spell icon | 15 | The spell's icon at one end of the bar. | true |  | per unit | host | Element.lua | icon and shield |
| Icon | none | `castbar.iconSide` | string | Icon side | 9 | Which end of the bar the icon sits at. Needs Show spell icon. | LEFT | LEFT=Left, RIGHT=Right | disabledIf, per unit | host | Element.lua | icon and shield |
| Icon | none | `castbar.showShield` | bool | Show shield | 11 | A small shield on a cast that cannot be interrupted. | true |  | per unit | host | CastBars.lua | icon and shield |

### Target Frames

| Tab | Section | Path | Type | Label | Chars | Tooltip | Default | Range | Flags | Words by | Read by | Surface |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| General | none | `target.enabled` | bool | Enable target frames | 20 | Show what each party member is targeting, beside their party frame. | true |  | solo | host | SecureFollow.lua, TargetFrames.lua, UnitButtons.lua | the display |
| General | none | `target.clickToTarget` | bool | Click to target | 15 | Left-click a target frame to target that unit yourself. Applied out of combat. | true |  |  | host | TargetFrames.lua | the display |
| Size and position | Size | `target.width` | number | Width (px) | 10 | Element width in pixels, before Master scale. Dimmed while attached with Match party frame width on. | 110 | 40 to 400, step 1 | disabledIf | host | Element.lua, TargetFrames.lua | the display's place and size |
| Size and position | Size | `target.height` | number | Height (px) | 11 | Element height in pixels, before Master scale. | 20 | 8 to 60, step 1 |  | host | Element.lua, TargetFrames.lua | the display's place and size |
| Size and position | Position | `target.anchorMode` | string | Anchor mode | 11 | Attach each element to its party member's frame, or keep all five in one stack you place yourself. | attached | attached=Attach to party frames, free=Free placement |  | host | Anchor.lua, Element.lua, SecureFollow.lua, UnitButtons.lua | the display's place and size |
| Size and position | Position | `target.matchWidth` | bool | Match party frame width | 23 | Attached only (dimmed in free placement): stretch each element across its party frame, edge to edge. Width is then ignored. | false |  | disabledIf | host | Anchor.lua, Element.lua | the display's place and size |
| Size and position | Attached to party frames | `target.point` | string | Anchor point | 12 | The point on the element that is pinned. | TOPLEFT | the nine points | shown when target.anchorMode=attached | host | Anchor.lua, SecureFollow.lua | the display's place and size |
| Size and position | Attached to party frames | `target.relativePoint` | string | Party frame point | 17 | The point on the party frame it is pinned to. | TOPRIGHT | the nine points | shown when target.anchorMode=attached | host | Anchor.lua | the display's place and size |
| Size and position | Attached to party frames | `target.offsetX` | number | X offset (px) | 13 | Horizontal nudge from the pin, in pixels. | 4 | -200 to 200, step 1 | shown when target.anchorMode=attached | host | Anchor.lua | the display's place and size |
| Size and position | Attached to party frames | `target.offsetY` | number | Y offset (px) | 13 | Vertical nudge from the pin, in pixels. | 0 | -200 to 200, step 1 | shown when target.anchorMode=attached | host | Anchor.lua | the display's place and size |
| Size and position | Free placement | `target.growth` | string | Growth direction | 16 | Which way the stack grows from its first element. | DOWN | DOWN=Down, UP=Up, RIGHT=Right, LEFT=Left | shown when target.anchorMode=free | host | Anchor.lua | the display's place and size |
| Size and position | Free placement | `target.spacing` | number | Spacing (px) | 12 | Gap between elements in the stack, in pixels. | 4 | 0 to 40, step 1 | shown when target.anchorMode=free | host | Anchor.lua | the display's place and size |
| Bar | Fill | `target.barTexture` | string | Bar texture | 11 | The bar's fill texture. Default: the skin's texture. | Ka0s Default |  | disabledIf, per unit | library | Element.lua | the bar |
| Bar | Fill | `target.barAlpha` | number | Bar opacity | 11 | How opaque the bar's fill is. Default: 100%. | 1 | 0 to 1, step 0.05 | percent, per unit | library | TargetFrames.lua | the bar |
| Bar | Fill | `target.barColor` | color | Bar color | 9 | The color the bar's fill is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Default: the skin's color. | 0.25/0.75/0.25/1.00 |  | per unit | library | Element.lua | the bar |
| Bar | Fill | `target.useClassColorBar` | bool | Use class color | 15 | Draw this bar in the class color instead of the swatch beside it. Default: off. | false |  | per unit | library | Element.lua | the bar |
| Bar | Fill | `target.barTextureFromSkin` | bool | Use the skin's texture | 22 | Draw this bar in the skin's texture. The texture picker is not read while this is on. The skin and its texture are set on the General page > Skin. Default: on. | true |  | per unit | library | Element.lua | the bar |
| Bar | Fill | `target.barColorFromSkin` | bool | Use the skin's color | 20 | Draw the fill in the skin's color. The bar color is not read while this is on. | true |  | per unit | host | Element.lua | the bar |
| Bar | Reaction colors | `target.colorReaction` | bool | Color NPCs by reaction | 22 | Color a non-player target by how it feels about you. When the game hides that, the hostile color is used. | true |  | per unit | host | TargetFrames.lua | the bar |
| Bar | Reaction colors | `target.hostileColor` | color | Hostile color | 13 | Bar color for a hostile NPC. Needs Color NPCs by reaction. | 0.85/0.20/0.20/1.00 |  | per unit | host | TargetFrames.lua | the bar |
| Bar | Reaction colors | `target.neutralColor` | color | Neutral color | 13 | Bar color for a neutral NPC. Needs Color NPCs by reaction. | 0.90/0.80/0.20/1.00 |  | per unit | host | TargetFrames.lua | the bar |
| Bar | Reaction colors | `target.friendlyColor` | color | Friendly color | 14 | Bar color for a friendly NPC. Needs Color NPCs by reaction. | 0.25/0.75/0.25/1.00 |  | per unit | host | TargetFrames.lua | the bar |
| Bar | Background | `target.bgColor` | color | Background color | 16 | The background color. Not read while Use class color is on, except for its opacity, which always applies. Default: the skin's color. | 0.00/0.00/0.00/0.60 |  | per unit | library | Element.lua | the bar |
| Bar | Background | `target.useClassColorBg` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. Default: off. | false |  | per unit | library | Element.lua | the bar |
| Bar | Background | `target.bgColorFromSkin` | bool | Use the skin's color | 20 | Draw the background in the skin's color. Background color is not read while this is on. | true |  | per unit | host | Element.lua | the bar |
| Bar | Border | `target.borderShow` | bool | Show border | 11 | Draw a border around this element. Default: off. | false |  | disabledIf, per unit | library | Element.lua | the bar |
| Bar | Border | `target.borderStyle` | string | Border style | 12 | The border texture. Default: the skin's border. | Blizzard Tooltip |  | disabledIf, per unit | library | Element.lua | the bar |
| Bar | Border | `target.borderSize` | number | Border thickness (px) | 21 | Border edge width, in pixels. Default: 8 px. | 8 | 0 to 16, step 1 | disabledIf, per unit | library | Element.lua | the bar |
| Bar | Border | `target.borderColor` | color | Border color | 12 | The color the border is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Default: the skin's color. | 0.00/0.00/0.00/1.00 |  | per unit | library | Element.lua | the bar |
| Bar | Border | `target.useClassColorBorder` | bool | Use class color | 15 | Draw this border in the class color instead of the swatch beside it. Default: off. | false |  | per unit | library | Element.lua | the bar |
| Bar | Border | `target.borderStyleFromSkin` | bool | Use the skin's border | 21 | Draw this border in the skin's border style and thickness. A skin with no border style of its own leaves them to the pickers and Show border. Default: on. | true |  | per unit | library | Element.lua | the bar |
| Bar | Border | `target.borderColorFromSkin` | bool | Use the skin's color | 20 | Draw the border in the skin's color. Border color is not read while this is on. | true |  | per unit | host | Element.lua | the bar |
| Text | Shown text | `target.showName` | bool | Show name | 9 | The unit's name. | true |  | per unit | host | TargetFrames.lua | the text |
| Text | Shown text | `target.showPercent` | bool | Show health percent | 19 | The unit's health as a percentage, at the right end. Needs Update health (the General page > All elements). | true |  | disabledIf, per unit | host | TargetFrames.lua | the text |
| Text | Shown text | `target.showToT` | bool | Show target of target | 21 | Who the target is targeting, on a line of its own, in their class color when the game says. | false |  | per unit | host | TargetOfTarget.lua | the text |
| Text | Shown text | `target.totPoint` | string | Target of target position | 25 | Whether the line sits below or above the bar. Needs Show target of target. | BOTTOM | BOTTOM=Below the bar, TOP=Above the bar | disabledIf, per unit | host | TargetOfTarget.lua | the text |
| Text | Font | `target.font` | string | Font | 4 | The face this text is drawn in. Default: the skin's font. | Ka0s Prototype |  | disabledIf, per unit | library | Element.lua | the text |
| Text | Font | `target.fontSize` | number | Font size | 9 | Height of the text, in points. Default: 10. | 10 | 6 to 32, step 1 | per unit | library | Element.lua | the text |
| Text | Font | `target.fontColor` | color | Font color | 10 | The color the text is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Default: the skin's color. | 1.00/1.00/1.00/1.00 |  | per unit | library | Element.lua | the text |
| Text | Font | `target.useClassColorFont` | bool | Use class color | 15 | Draw this text in the class color instead of the swatch beside it. Default: off. | false |  | per unit | library | Element.lua | the text |
| Text | Font | `target.fontFlags` | string | Font flags | 10 | Outline and monochrome rendering. From skin follows Font outline on the General page > Skin; any other choice is drawn as picked. Default: From skin. | @skin | From skin, None, Outline, Thick outline, Monochrome, Monochrome outline | per unit | library | Element.lua | the text |
| Text | Font | `target.fontShadow` | bool | Font shadow | 11 | Draw a soft shadow behind the text, for legibility over bright art. Default: off. | false |  | disabledIf, per unit | library | Element.lua | the text |
| Text | Font | `target.fontFromSkin` | bool | Use the skin's font | 19 | Draw this text in the skin's font. The font picker is not read while this is on. The skin and its font are set on the General page > Skin. Default: on. | true |  | per unit | library | Element.lua | the text |
| Text | Font | `target.fontColorFromSkin` | bool | Use the skin's color | 20 | Draw the text in the skin's color. Font color is not read while this is on. | true |  | per unit | host | Element.lua | the text |
| Text | Font | `target.fontShadowFromSkin` | bool | Use the skin's shadow | 21 | Draw the skin's text shadow. Font shadow is not read while this is on. | true |  | per unit | host | Element.lua | the text |
| Marker | none | `target.showMarker` | bool | Show raid marker | 16 | The target's raid marker, when it has one. | true |  | solo, per unit | host | TargetFrames.lua | raid marker |
| Marker | none | `target.markerPoint` | string | Bar anchor point | 16 | The point on the bar the marker's center sits on. Needs Show raid marker. | TOP | the nine points | solo, disabledIf, per unit | host | Element.lua | raid marker |
| Marker | none | `target.markerOffsetX` | number | X offset (px) | 13 | Horizontal nudge of the marker, in pixels. Needs Show raid marker. | 0 | -100 to 100, step 1 | disabledIf, per unit | host | Element.lua | raid marker |
| Marker | none | `target.markerOffsetY` | number | Y offset (px) | 13 | Vertical nudge of the marker, in pixels. Needs Show raid marker. | 0 | -100 to 100, step 1 | disabledIf, per unit | host | Element.lua | raid marker |

### Pet Frames

| Tab | Section | Path | Type | Label | Chars | Tooltip | Default | Range | Flags | Words by | Read by | Surface |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| General | none | `pet.enabled` | bool | Enable pet frames | 17 | Show each party member's pet, beside their party frame. | true |  | solo | host | PetFrames.lua, SecureFollow.lua, UnitButtons.lua | the display |
| General | none | `pet.clickToTarget` | bool | Click to target | 15 | Left-click a pet frame to target that pet. Applied out of combat. | true |  |  | host | PetFrames.lua | the display |
| Size and position | Size | `pet.width` | number | Width (px) | 10 | Element width in pixels, before Master scale. Dimmed while attached with Match party frame width on. | 80 | 40 to 400, step 1 | disabledIf | host | Element.lua, PetFrames.lua | the display's place and size |
| Size and position | Size | `pet.height` | number | Height (px) | 11 | Element height in pixels, before Master scale. | 14 | 8 to 60, step 1 |  | host | Element.lua, PetFrames.lua | the display's place and size |
| Size and position | Position | `pet.anchorMode` | string | Anchor mode | 11 | Attach each element to its party member's frame, or keep all five in one stack you place yourself. | attached | attached=Attach to party frames, free=Free placement |  | host | Anchor.lua, Element.lua, SecureFollow.lua, UnitButtons.lua | the display's place and size |
| Size and position | Position | `pet.matchWidth` | bool | Match party frame width | 23 | Attached only (dimmed in free placement): stretch each element across its party frame, edge to edge. Width is then ignored. | false |  | disabledIf | host | Anchor.lua, Element.lua | the display's place and size |
| Size and position | Attached to party frames | `pet.point` | string | Anchor point | 12 | The point on the element that is pinned. | TOPLEFT | the nine points | shown when pet.anchorMode=attached | host | Anchor.lua, SecureFollow.lua | the display's place and size |
| Size and position | Attached to party frames | `pet.relativePoint` | string | Party frame point | 17 | The point on the party frame it is pinned to. | TOPRIGHT | the nine points | shown when pet.anchorMode=attached | host | Anchor.lua | the display's place and size |
| Size and position | Attached to party frames | `pet.offsetX` | number | X offset (px) | 13 | Horizontal nudge from the pin, in pixels. | 4 | -200 to 200, step 1 | shown when pet.anchorMode=attached | host | Anchor.lua | the display's place and size |
| Size and position | Attached to party frames | `pet.offsetY` | number | Y offset (px) | 13 | Vertical nudge from the pin, in pixels. | -20 | -200 to 200, step 1 | shown when pet.anchorMode=attached | host | Anchor.lua | the display's place and size |
| Size and position | Free placement | `pet.growth` | string | Growth direction | 16 | Which way the stack grows from its first element. | DOWN | DOWN=Down, UP=Up, RIGHT=Right, LEFT=Left | shown when pet.anchorMode=free | host | Anchor.lua | the display's place and size |
| Size and position | Free placement | `pet.spacing` | number | Spacing (px) | 12 | Gap between elements in the stack, in pixels. | 4 | 0 to 40, step 1 | shown when pet.anchorMode=free | host | Anchor.lua | the display's place and size |
| Bar | Fill | `pet.barTexture` | string | Bar texture | 11 | The bar's fill texture. Default: the skin's texture. | Ka0s Default |  | disabledIf, per unit | library | Element.lua | the bar |
| Bar | Fill | `pet.barAlpha` | number | Bar opacity | 11 | How opaque the bar's fill is. Default: 100%. | 1 | 0 to 1, step 0.05 | percent, per unit | library | PetFrames.lua | the bar |
| Bar | Fill | `pet.barColor` | color | Bar color | 9 | The color the bar's fill is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Default: the skin's color. | 0.35/0.70/0.35/1.00 |  | per unit | library | Element.lua | the bar |
| Bar | Fill | `pet.useClassColorBar` | bool | Use class color | 15 | Draw this bar in the class color instead of the swatch beside it. Default: off. | false |  | per unit | library | Element.lua | the bar |
| Bar | Fill | `pet.barTextureFromSkin` | bool | Use the skin's texture | 22 | Draw this bar in the skin's texture. The texture picker is not read while this is on. The skin and its texture are set on the General page > Skin. Default: on. | true |  | per unit | library | Element.lua | the bar |
| Bar | Fill | `pet.barColorFromSkin` | bool | Use the skin's color | 20 | Draw the fill in the skin's color. The bar color is not read while this is on. | true |  | per unit | host | Element.lua | the bar |
| Bar | Background | `pet.bgColor` | color | Background color | 16 | The background color. Not read while Use class color is on, except for its opacity, which always applies. Default: the skin's color. | 0.00/0.00/0.00/0.60 |  | per unit | library | Element.lua | the bar |
| Bar | Background | `pet.useClassColorBg` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. Default: off. | false |  | per unit | library | Element.lua | the bar |
| Bar | Background | `pet.bgColorFromSkin` | bool | Use the skin's color | 20 | Draw the background in the skin's color. Background color is not read while this is on. | true |  | per unit | host | Element.lua | the bar |
| Bar | Border | `pet.borderShow` | bool | Show border | 11 | Draw a border around this element. Default: off. | false |  | disabledIf, per unit | library | Element.lua | the bar |
| Bar | Border | `pet.borderStyle` | string | Border style | 12 | The border texture. Default: the skin's border. | Blizzard Tooltip |  | disabledIf, per unit | library | Element.lua | the bar |
| Bar | Border | `pet.borderSize` | number | Border thickness (px) | 21 | Border edge width, in pixels. Default: 8 px. | 8 | 0 to 16, step 1 | disabledIf, per unit | library | Element.lua | the bar |
| Bar | Border | `pet.borderColor` | color | Border color | 12 | The color the border is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Default: the skin's color. | 0.00/0.00/0.00/1.00 |  | per unit | library | Element.lua | the bar |
| Bar | Border | `pet.useClassColorBorder` | bool | Use class color | 15 | Draw this border in the class color instead of the swatch beside it. Default: off. | false |  | per unit | library | Element.lua | the bar |
| Bar | Border | `pet.borderStyleFromSkin` | bool | Use the skin's border | 21 | Draw this border in the skin's border style and thickness. A skin with no border style of its own leaves them to the pickers and Show border. Default: on. | true |  | per unit | library | Element.lua | the bar |
| Bar | Border | `pet.borderColorFromSkin` | bool | Use the skin's color | 20 | Draw the border in the skin's color. Border color is not read while this is on. | true |  | per unit | host | Element.lua | the bar |
| Text | Shown text | `pet.showName` | bool | Show name | 9 | The unit's name. | true |  | per unit | host | PetFrames.lua | the text |
| Text | Shown text | `pet.showPercent` | bool | Show health percent | 19 | The unit's health as a percentage, at the right end. Needs Update health (the General page > All elements). | false |  | disabledIf, per unit | host | PetFrames.lua | the text |
| Text | Font | `pet.font` | string | Font | 4 | The face this text is drawn in. Default: the skin's font. | Ka0s Prototype |  | disabledIf, per unit | library | Element.lua | the text |
| Text | Font | `pet.fontSize` | number | Font size | 9 | Height of the text, in points. Default: 9. | 9 | 6 to 32, step 1 | per unit | library | Element.lua | the text |
| Text | Font | `pet.fontColor` | color | Font color | 10 | The color the text is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Default: the skin's color. | 1.00/1.00/1.00/1.00 |  | per unit | library | Element.lua | the text |
| Text | Font | `pet.useClassColorFont` | bool | Use class color | 15 | Draw this text in the class color instead of the swatch beside it. Default: off. | false |  | per unit | library | Element.lua | the text |
| Text | Font | `pet.fontFlags` | string | Font flags | 10 | Outline and monochrome rendering. From skin follows Font outline on the General page > Skin; any other choice is drawn as picked. Default: From skin. | @skin | From skin, None, Outline, Thick outline, Monochrome, Monochrome outline | per unit | library | Element.lua | the text |
| Text | Font | `pet.fontShadow` | bool | Font shadow | 11 | Draw a soft shadow behind the text, for legibility over bright art. Default: off. | false |  | disabledIf, per unit | library | Element.lua | the text |
| Text | Font | `pet.fontFromSkin` | bool | Use the skin's font | 19 | Draw this text in the skin's font. The font picker is not read while this is on. The skin and its font are set on the General page > Skin. Default: on. | true |  | per unit | library | Element.lua | the text |
| Text | Font | `pet.fontColorFromSkin` | bool | Use the skin's color | 20 | Draw the text in the skin's color. Font color is not read while this is on. | true |  | per unit | host | Element.lua | the text |
| Text | Font | `pet.fontShadowFromSkin` | bool | Use the skin's shadow | 21 | Draw the skin's text shadow. Font shadow is not read while this is on. | true |  | per unit | host | Element.lua | the text |
| Marker | none | `pet.showMarker` | bool | Show raid marker | 16 | The pet's raid marker, when it has one. | true |  | solo, per unit | host | PetFrames.lua | raid marker |
| Marker | none | `pet.markerPoint` | string | Bar anchor point | 16 | The point on the bar the marker's center sits on. Needs Show raid marker. | TOP | the nine points | solo, disabledIf, per unit | host | Element.lua | raid marker |
| Marker | none | `pet.markerOffsetX` | number | X offset (px) | 13 | Horizontal nudge of the marker, in pixels. Needs Show raid marker. | 0 | -100 to 100, step 1 | disabledIf, per unit | host | Element.lua | raid marker |
| Marker | none | `pet.markerOffsetY` | number | Y offset (px) | 13 | Vertical nudge of the marker, in pixels. Needs Show raid marker. | 0 | -100 to 100, step 1 | disabledIf, per unit | host | Element.lua | raid marker |
