# Settings panel

The panel is `LibKa0s-Options-1.0`'s, built from `settings/OptionsSetup.lua`'s descriptor: a Blizzard
canvas landing page plus one canvas subcategory per page, every page tabbed (options-ui-§13), a lazily
built body and Defaults button, a panel-open that refuses in combat (options-ui-§2), and a gray cover over any page on screen in
combat that refuses every write until combat ends (LibKa0s v1.46). A tab, once visited, is kept: a
click back onto it shows the same widgets with their values re-read rather than building them again
(LibKa0s v1.137.0, `keep = true` on General and the feature pages). A banner unit switch, a skin
change and a profile change are view switches (LibKa0s v1.138.0, LibKa0s#160): the visited tabs are
kept and re-read their values, and only a unit's first switch draws that unit's page. `/pfe set` and a
`shownWhen` write still draw the page anew. With `/pfe debug on`, every page draw and tab
click writes a `[TIMING]` line ([performance.md](performance.md)).

Derived from the schema — `group` declares each tab, in first-registration order. The landing page,
**Ka0s Party Frame Enhanced**, is the parent category rather than a subcategory page: the logo, the TOC
Notes line and the slash command list, with no tabs. Under it are five pages:

| Page | Covers |
|---|---|
| General | **Master controls**: enable, general visibility, master scale / opacity, lock, debug console, minimap button, reset position, reset all<br>**All elements**, what the three features share: *Party frames* (which frame system elements attach to; whether your own row is included; the frame strata), *Out-of-range fade* (Off, Copy party frame or Own range check, and an opacity per feature), then *Health updates* (one *Update health* switch and the *Target health update interval*, shared by target and pet frames)<br>**Window**: the window fade (LibKa0s#98), *Fade windows and displays*, *Fade-in duration (s)*, *Fade-out duration (s)*, and *Tool window scale* (LibKa0s#167)<br>**Skin** (the library's tab, last): the skin source, the nine skins, the Font and texture overrides, the Scope, *Copy to every Ka0s addon…* |
| Cast Bars | **General**: enable, how long an interrupted cast stays up, fade out when a cast ends and how long that takes<br>**Size and position**: size (width, height), then anchor mode, match width, the attached pin (points, offsets), the free stack (growth, spacing); only the block the anchor mode uses is drawn (`shownWhen`, LibKa0s v1.45.0)<br>**Bar**: the fill block, the spark and the empowered cast's stage marks, the cast-state palette, the background, the border block with *Show border*<br>**Text**: the shown text (spell name, cast target, time left), then the font block<br>**Icon**: spell icon and its side, the shield |
| Target Frames | **General**: enable, click to target<br>**Size and position**: as Cast Bars<br>**Bar**: the fill block, NPC reaction colors, the background, the border block<br>**Text**: the shown text (name, health percent, target of target and its position), then the font block<br>**Marker**: the target's raid marker, its point on the bar, its size, X/Y offsets |
| Pet Frames | **General**: enable, click to target<br>**Size and position**: as Cast Bars<br>**Bar**: the fill block (*Use class color* = the owner's class), the background, the border block<br>**Text**: the shown text (name, health percent), then the font block<br>**Marker**: the pet's raid marker, its point on the bar, its size, X/Y offsets |
| Profiles | AceDBOptions: create, switch, copy, reset, delete profiles |

A tooltip says what the setting changes, then its default, then what it needs and what multiplies it
(options-ui-§32). The library puts the default in at the hover, from the row's own: `NS.WithDefault`
(`settings/Schema.lua`) stamps the rows this addon writes, and the composers stamp theirs. A color has
no default sentence, since its swatch shows it.

## General

### Master controls

Composed by the library's `MasterControls` (options-ui-§15), not typed out. Not frameless: the
free-placement stacks are movable, so every row applies.

| Control | Schema path | Behavior |
|---|---|---|
| Enable Party Frame Enhanced | `enabled` | addon-wide switch; publishes VISIBILITY |
| General visibility | `visibility` | Always / Only in combat / Only out of combat / Never; publishes VISIBILITY |
| Master scale | `scale` | multiplies every element's size (CONFIG "master") |
| Master opacity | `alpha` | multiplies every element's alpha (CONFIG "master") |
| Lock frame | `locked` | **The addon's one preview switch**, and its tooltip says so: the composer's `lockIsPreview` sentence (LibKa0s compose minor 9), then the host's `notes.locked`, *Unlocking is refused in combat, and combat locks it again.* (options-ui-§15, which is why there is no Test mode row). Off = unlocked = preview mode, grabbable free-placement stacks, placeholders on the real party frames in a party and `modules/StandIn.lua`'s stand-in raised in party1's place out of one (`NS.OnLockChanged` → `modules/Preview.lua`). Unlocking is refused in combat, with the addon disabled, or during a perf-run suspend, and the box snaps back; locking is never refused, and entering combat forces it |
| Debug console | `state.debugConsole` | session-only; shows or hides the console window |
| Minimap button | `global.minimap.shown` | shows or hides the launcher's minimap button (launcher-§3). **The row and its path say SHOWN and the stored key (LibDBIcon's `global.minimap.hide`) says HIDDEN**, so its get/set invert at the single write seam (`settings/General.lua` stamps them onto the composed row) and call `NS.Launcher:SetShown`, so the button follows the checkbox immediately. Stored in the **global** store, not the profile: a profile switch must not move the player's buttons. It also **survives both resets** — *Reset all settings* and this page's own *Defaults* button — because the choice is a per-installation display preference, like the button's position; see *Resets* below. LibDBIcon owns the same table and writes `hide` from its own menu and `minimapPos` when the button is dragged. **The button's tooltip** (launcher-§1) is drawn by `LibKa0s-Launcher-1.0` on every hover, the addon disabled or not: the label and `v<version>`, `Enabled: Yes\|No` (this page's *Enable* row), `Locked: Yes\|No` (the *Lock frame* row), `Left-click: Open settings` and `Right-click: Options menu`. There is no `Test mode` line, because the addon has no Test mode row. **The button's clicks** (launcher-§2): left-click opens this panel in either state; right-click opens the options menu, *Enabled* (this page's *Enable* row, through the `/pfe enable\|disable` handler) and *Locked* (the *Lock frame* row, through `NS.ToggleLock`), with *Locked* grayed while the addon is disabled, then the *Open settings* action (never grayed) and *Open skin selector* (the `/pfe skin` picker, grayed while disabled) |
| Reset position | — (button) | `NS.Anchor.ResetPositions()` — the free-placement stacks back to defaults |
| Reset all settings | — (button) | confirms, then resets the active profile (options-ui-§12) |

#### Resets

The two reset rows above, and each page's **Defaults** header button.

- **Defaults** (header button, per page): that page's rows only, one `[Set] reset <page>: N rows` line.
  Each tooltip says what it resets. General's reads *Restore every General setting on this profile to its default: Master
  controls, All elements, Window and the Skin tab. Minimap button is not changed.* (options-ui-§13);
  each feature page's reads *Restore every <page> setting on this profile to its default: every tab, and each unit's own style.*
- **Reset all settings** / `/pfe resetall`: a **profile reset** of the active profile — the same act as
  Profiles → Reset Profile. The popup text is the collection's one wording, verbatim. The button's press and
  the popup's **Yes** each refuse in combat through the library's `O.RefuseInCombat("defaults", "all")`
  (options-ui-§2, LibKa0s Options 41). The popup sits above the page's combat cover, so a confirmation opened
  before a pull could otherwise be accepted in it. `/pfe resetall` is not the options surface, and this rule does
  not reach it (options-ui-§2).
- **One row is exempt from both** (launcher-§3): **Minimap button**, `global.minimap.shown`. Whether
  the button is on the minimap is a per-installation display preference, in the same class as the
  position the player dragged it to, so no reset may move it in either direction.
  `settings/Schema.lua`'s `NS.IsGlobalSetting` names that once. Its set is the schema instance's
  `resetExempt`, which `ApplyDefault` honors inside the bulk bracket that *Reset all settings* and
  **Defaults** both open, and Reset All's `skipRestoreAll` vetoes the row as well. It matters most
  for **Defaults**: `O.RestoreDefaults` vetoes nothing on its own, so without the exemption the
  composed row's `default = true` put a hidden button back on the minimap.
  `/pfe reset global.minimap.shown` still works — the exemption is for sweeps.

### All elements

Three subsections on one tab, all on the General page, so General's **Defaults** resets them.

#### Party frames

| Control | Schema path | Behavior |
|---|---|---|
| Frame system | `general.provider` | Automatic / Blizzard / EllesmereUI; Providers re-resolves (CONFIG "general") |
| Include my own row | `general.includePlayer` | the player's elements, wherever the frame system shows the player (on Blizzard classic, which shows no player among its members, beside `PlayerFrame`, #8) and always in free placement |
| Frame strata | `general.strata` | the layer every element draws on, set on each unit's fade frame. *Match party frames* (default) copies the unit's party frame's strata and sits one level above the highest frame in it, so an attached cast bar draws over the party frame and windows that cover the party frames cover the elements too; with no party frame, any member frame of the active system, else LOW; a party frame that cannot be read (forbidden, or a refused read) lands on LOW, 50 levels over UIParent. Forbidden children (Blizzard's aura buttons), and any child whose level read is refused, are skipped in the level walk with everything under them. Background / Low / Medium / High / Dialog fix the strata. The free-placement holders follow, at their stack's lowest fade level. Written through `NS.RunSecure("fade:strata")`: the fade frames parent secure buttons. The tooltip goes on with the library's strata tooltip (`O.StrataTooltip`), which says what Dialog covers, and ends with the default |

#### Out-of-range fade

PFE#13. The mode, then one opacity per feature, which only Own range check reads, so the three dim
on the other two modes (`modules/RangeFade.lua`).

| Control | Schema path | Behavior |
|---|---|---|
| Out-of-range fade (solo) | `general.rangeFadeMode` | **Copy party frame** (default): each unit's cast bar, target frame and pet frame take its party frame's own out-of-range alpha, copied from EllesmereUI's and Blizzard raid-style's own fade, or on Blizzard classic (which does not fade) a ~40-yard `UnitInRange` check at 0.5. **Own range check**: the addon measures the range itself with the class's friendly spell (a heal; Living Flame, Shadowstep) or, for a dead member, its resurrect, through `C_Spell.IsSpellInRange`, falling back to `UnitInRange`, and fades each feature to its opacity below. **Off**: every fade frame at full alpha. v7 moved the old *Fade with party frames* off here as Off |
| Cast bar opacity | `general.rangeAlphaCast` | 0% to 100% in 5% steps, default 50% (stored 0 to 1): a cast bar's opacity while its member is out of range, multiplied by Master opacity. Dims off Own range check |
| Target frame opacity | `general.rangeAlphaTarget` | the same for target frames; the range is to the party member, not to their target (the owner's ruling) |
| Pet frame opacity | `general.rangeAlphaPet` | the same for pet frames |

#### Health updates

One switch and one pace for both unit-button features, so target and pet frames cannot disagree.

| Control | Schema path | Behavior |
|---|---|---|
| Update health | `general.updateHealth` | off: target and pet bars are drawn full with no percent; the target ticker runs only to repaint a target that had not resolved yet, and no pet health event is registered. *Show health percent* on both Text tabs dims with it |
| Target health update interval (seconds) | `general.tickInterval` | the target health ticker's pace (0.1–1.0), which repaints *Show target of target* too; a new pace restarts a running ticker. Pets update from the game's own health events, so it does not apply to them. Dimmed while *Update health* is off and no unit shows the target of target; its tooltip ends *Needs Update health or Show target of target (Target Frames > Text).* |

### Window

The window fade (LibKa0s#98, standard v2.133.0 options-ui): the library's three rows, and Tool window scale
(LibKa0s#167), `H.FadeRows{ base = "general", toolScale = TOOL_SCALE }` (`O.FadeRows`, OptionsWindowTab minor 2), after All elements and before Skin, so
General's **Defaults** resets them. Profile-scoped. `core/FadeSetup.lua` registers the getter, and the library reads
the values at every show and hide, so a write needs no repaint (each row's `onChange` is a declared no-op). A new
Tool window scale resizes the open windows at once, each around its own center.

| Control | Schema path | Behavior |
|---|---|---|
| Fade windows and displays | `general.fade` | on (default): the stand-in party frame (`modules/StandIn.lua`) and the library's windows this addon opens (debug console, copy window, performance panel and skin picker) fade in on show and out on hide (the skin picker fades in only); a show during a fade-out turns it round from where it is. Off: both at once. The cast bars, target frames and pet frames never fade this way (a cast bar has its own Cast Bars → *Fade out*; target and pet frames are secure buttons the game shows) |
| Fade-in duration (s) | `general.fadeIn` | 0 to 1 in 0.05 steps, default 0.2; 0 is no fade. Dimmed while the fade is off |
| Fade-out duration (s) | `general.fadeOut` | 0 to 1 in 0.05 steps, default 0.2; 0 is no fade. Dimmed while the fade is off |
| Tool window scale | `general.toolScale` | 0.5 to 2, step 0.05, default 1. Scales the debug console, copy, performance and skin picker windows; separate from Master scale. Never dimmed. Its tooltip is the library's, composed from the windows `settings/General.lua`'s `TOOL_SCALE` names (LibKa0s#179): "Scales this addon's debug console, copy, performance and skin picker windows. Separate from Master scale." |

### Skin

The library's tab (`O.AppearanceTab`, LibKa0s OptionsAppearance; skinning-§3), keyed `Appearance` and
labeled **Skin**, handed to `RenderTabbedSchema` as a host tab with this addon's read and write seams
(`NS.SkinChoice`, `NS.WriteSkinChoice`). It is the page's **last** tab, since General has no
Keybindings tab. The library draws every control; the rows below are schema rows with `skipRender`,
so General's **Defaults**, *Reset all settings* and `/pfe set` all reach them.

| Control | Schema path | Behavior |
|---|---|---|
| Skin source | `skin.source` | Ka0s skins / EllesmereUI. EllesmereUI is disabled while the library's gate is closed (skinning-§5), with each condition and its fix listed. Ka0s to EllesmereUI applies live; back offers one reload |
| Skin (under a **Look** heading) | `skin.skin` | the nine skins, each with its swatches, name and one line; a pick repaints this addon live: the HUD's bar texture, border style and font where a *Use the skin's …* companion is on, the free-placement holders, the settings pages (unless *Ignore settings panel*), the debug console and the perf panel |
| Font · Texture (*Font and texture*) | `skin.font` · `skin.texture` | an override of the skin's face (`font.body`, `font.title`, `hud.font`) and bar texture (`bar.texture`); *Skin's default* is `""`. The HUD takes them wherever its companions are on |
| Font outline (under the reset buttons) | `skin.outline` | All text / HUD text only (default) / Off: where the skin outlines this addon's text. Every HUD Font flags row on *From skin* follows it (OUTLINE under All and HUD, none under Off); a picked flag wins. Ignore fonts grays it out |
| Ignore settings panel · Ignore fonts (the Scope) | `skin.ignorePanel` · `skin.ignoreFonts` | keep this addon's settings panel in the client's look (on in a new profile; the tool windows, the picker, the holders and the HUD keep the skin); keep every font as the client draws it, the HUD keeping each section's own *Font* |
| Copy to every Ka0s addon… | — (button) | the library's: confirms, naming the loaded Ka0s addons that use skins, then writes this choice into each through its own write seam; disabled, with a hint, while no other loaded addon has adopted |

`skin.pickerSeen`, the first-run skin picker's memory, is a row in the same group that nothing draws
([schema.md](schema.md)). The picker's gear opens this tab, and since LibKa0s v1.83.0 the picker
carries this tab's Font, Texture, Font outline and Scope rows too. The Font and Texture rows here and
there are the library's `Ka0sMedia_*` pickers: each entry draws in its own face or beside its swatch.

## Per-unit style (the feature pages' banner, PFE#5)

Cast Bars, Target Frames and Pet Frames each draw a banner above their tab strip (options-ui-§14):
**Style for**, a picker of *All units*, *Player* and *Party 1* to *Party 4*. A unit with a style of its
own is listed with *(own style)* after its name.

- **All units** (the default): every tab, as below; the Bar, Text, Icon and Marker rows set the
  style every unit draws.
- **One unit**: only the style tabs (Bar, Text, Icon, Marker) are drawn, and every row on them
  reads and writes that unit's own value, stored sparsely under `<section>.units.<unit>`
  ([schema.md](schema.md#per-unit-style-overrides-pfe5)). A row the unit never changed shows the
  shared value and keeps following it. General and Size and position are not drawn: they always apply
  to every unit.
- **Same as others** (beside the picker while one unit is picked): drops the unit's own style, so it
  draws with All units' again. Refused in combat by the library, as every banner act is.
- The page's **Defaults** drops every unit's own style along with the rows.
- The picked unit is session state, per page; it is not stored and a reload returns to All units.
- To see one unit's own style unlocked while solo, use free placement: solo in attached mode the
  preview draws only Party 1's placeholders on the stand-in (and your own row on the classic look, with
  *Include my own row* on), so a style picked for Party 2 to Party 4 has nothing to show there.

## Cast Bars

Every path is under `castbar.`. The Size and position tab is shared by all three feature pages
(`settings/ElementRows.lua`); the Border, Text-font and Bar-fill blocks come from the library's
composers, and every companion there resolves to the **tracked unit's** class
(`classColorSource = "unit"`).

### General

| Subgroup | Controls → path |
|---|---|
| — | Enable cast bars → `enabled` · Interrupt hold duration (seconds) → `holdDuration` (0 to 3 in 0.1 steps, default 0.5: how long an interrupted or failed cast stays up; 0 fades or hides it at once) · Fade out when a cast ends → `fadeOut` (every ended cast, an interrupted one after its hold) · Cast fade duration (seconds) → `fadeDuration` (0.1 to 2 in 0.1 steps, default 0.3; dimmed while the fade is off) |

### Size and position

| Subgroup | Controls → path |
|---|---|
| Size | Width (px) → `width` (dimmed while attached with *Match party frame width* on; its tooltip says it is not read then) · Height (px) → `height` |
| Position | Anchor mode → `anchorMode` · Match party frame width → `matchWidth` (dimmed in free placement; its tooltip ends *Needs Anchor mode set to Attach to party frames.*) |
| Attached to party frames | Anchor point → `point` · Party frame point → `relativePoint` · X offset (px) / Y offset (px) → `offsetX`/`offsetY` (drawn only while attached) |
| Free placement | Growth direction → `growth` · Spacing (px) → `spacing` (drawn only in free placement) |

Only the block the current anchor mode uses is drawn (the library's `shownWhen`): switching the anchor
mode redraws the tab once, on the next frame. The hidden block's rows stay in the schema, keep their
stored values, and `/pfe set` still writes them. *Width* and *Match party frame width* are dimmed
instead (`disabledIf`), as their tooltips say. Every pixel row's label carries "(px)"
(options-ui-§21). The tooltips that name the display (*Width of each cast bar, …*) are the page's own words,
handed to the shared row set.

While unlocked in free placement, the settings mark beside a stack's name opens that feature's page, and so does a
right-click on the name or the plate (`modules/Anchor.lua`, through `NS.OpenOptionsPanel(page)`, which the library
refuses in combat).

### Bar

| Subgroup | Controls → path |
|---|---|
| Fill | Bar texture · Bar opacity · Normal cast color (`barColor`) · Use class color · Use the skin's texture → `barTextureFromSkin` · Use the skin's color → `barColorFromSkin` · Show spark → `showSpark` · Show empower stages → `showEmpowerStages` (the bar block's `extra` rows: the spark rides the fill, the stage marks divide it, and the row is on Retail alone) |
| Cast state colors | Channel · Empowered (Retail alone) · Can't be interrupted · Interrupted (palette: no companion) |
| Background | Background color → `bgColor` · Use class color → `useClassColorBg` · Use the skin's color → `bgColorFromSkin` |
| Border | Show border (off by default; a skin's real style draws regardless) · Border style · Border thickness (px) · Border color · Use class color · Use the skin's border → `borderStyleFromSkin` · Use the skin's color → `borderColorFromSkin` (order 140, after Background) |

### Text

| Subgroup | Controls → path |
|---|---|
| Shown text | Show spell name → `showName` · Show cast target → `showTarget` (off by default; draws *Spell » Target*, the target in its class color when the game answers the class plainly, and the target alone while Show spell name is off) · Show time left → `showTime` |
| Font | Font · Font size · Font color · Use class color · Font flags (leads with *From skin*, the default) · Font shadow · Use the skin's font → `fontFromSkin` · Use the skin's color → `fontColorFromSkin` · Use the skin's shadow → `fontShadowFromSkin` |

The three media *Use the skin's …* companions (skinning-§6) are on by default; while one is on, the
picker it governs is dimmed and shows the skin's value, and the element draws the skin's bar texture,
border style and thickness, or HUD font. The color and shadow companions are on by default too, but
their swatch is never dimmed (options-ui-§17): it stays live, is not read while the companion is on,
and comes back when it goes off. Font shadow, a toggle rather than a swatch, is dimmed while *Use the
skin's shadow* is on and reads ticked where the skin draws a shadow (OptionsCompose minor 20, LibKa0s
v1.108.0). A class color and the cast-state colors come first. While the font follows it, the drawn
size scales with the skin's HUD size and the stored size is kept; Font flags on *From skin* follow the
Skin tab's Font outline, and a picked flag wins.

### Icon

| Subgroup | Controls → path |
|---|---|
| — | Show spell icon → `showIcon` · Icon side → `iconSide` (dimmed while Show spell icon is off, `disabledIf`; its tooltip ends *Needs Show spell icon.*) · Show shield → `showShield` |

## Target Frames

Paths under `target.`. Size and position, Border and Text-font as on Cast Bars.

With the shared *Update health* (General → All elements → Health updates) off, the bar is drawn full with no percent
and the ticker runs only while a shown target is still unresolved (no name yet).

*Click to target* and every size or position change are secure writes: made in combat, they apply
when combat ends.

### General

| Subgroup | Controls → path |
|---|---|
| — | Enable target frames → `enabled` · Click to target → `clickToTarget` |

### Size and position

As on Cast Bars.

### Bar

| Subgroup | Controls → path |
|---|---|
| Fill | Bar texture · Bar opacity · Bar color · Use class color (a **player** target's class) · Use the skin's texture · Use the skin's color |
| Reaction colors | Color NPCs by reaction → `colorReaction` · Hostile · Neutral · Friendly (palette: no companion; the three dim while Color NPCs by reaction is off, and each tooltip ends *Needs Color NPCs by reaction.*) |
| Background | Background color · Use class color · Use the skin's color |
| Border | the border block, as on Cast Bars |

### Text

| Subgroup | Controls → path |
|---|---|
| Shown text | Show name → `showName` · Show health percent → `showPercent` (dimmed while Update health is off; its tooltip ends *Needs Update health (the General page > All elements).*) · Show target of target → `showToT` (off by default; a line of its own, *» Name*, in the class color when the game answers the class plainly) · Target of target position → `totPoint` (*Below the bar*, the default, or *Above the bar*; dimmed while the line is off). The line refreshes on the target health ticker (*Target health update interval*), which runs while it is on, in combat too |
| Font | the font block |

### Marker

| Subgroup | Controls → path |
|---|---|
| — | Show raid marker → `showMarker` · Bar anchor point → `markerPoint` · Marker size (px, 0 = bar height) → `markerSize` (0 to 64, default 0: as tall as the bar; a size of its own is multiplied by Master scale) · X offset (px) / Y offset (px) → `markerOffsetX`/`markerOffsetY` (the last four dimmed while the marker is off; each tooltip says *Needs Show raid marker.*) |

The marker's center sits on *Bar anchor point* of the bar; the default, *Top*, is half over the bar's top edge, centered.

## Pet Frames

Paths under `pet.`. Size and position, Border and Text-font as on Cast Bars.

With the shared *Update health* (General → All elements → Health updates) off, the bar is drawn full with no percent
and the pet's health events are unregistered.

### General

| Subgroup | Controls → path |
|---|---|
| — | Enable pet frames → `enabled` · Click to target → `clickToTarget` |

### Size and position

As on Cast Bars.

### Bar

| Subgroup | Controls → path |
|---|---|
| Fill | Bar texture · Bar opacity · Bar color · Use class color (the **owner's** class) · Use the skin's texture · Use the skin's color |
| Background | Background color · Use class color · Use the skin's color |
| Border | the border block, as on Cast Bars |

### Text

| Subgroup | Controls → path |
|---|---|
| Shown text | as on Target Frames: Show name → `showName` · Show health percent → `showPercent` |
| Font | the font block |

### Marker

| Subgroup | Controls → path |
|---|---|
| — | as on Target Frames: Show raid marker → `showMarker` · Bar anchor point → `markerPoint` · Marker size (px, 0 = bar height) → `markerSize` · X offset (px) / Y offset (px) → `markerOffsetX`/`markerOffsetY` |

## Profiles

AceDBOptions' table, rendered by AceConfigDialog (`settings/Profiles.lua`): create, switch,
copy, reset, delete profiles. It registers no schema rows. The tree AceConfigDialog draws is painted
for this addon's skin after every Open (`NS.SkinPaintAceTree`), and left stock while *Ignore settings
panel* is on. A switch wears the new profile's skin; a new or reset profile starts on the client's default skin
(Ka0s Default on Retail, WoW Forever on Forever) with the picker unseen, and a copy carries the source's. See [profiles.md](profiles.md).

## Fixed by design

What a player can see, or the addon decides, that stays fixed on purpose (options-ui-§27). The owner approved
every row on 2026-12-31, from the settings review of 2026-12-30 (`docs/settings/2026-12-30/`).

| Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|
| Typing the place of a free-placement stack as numbers | `modules/Anchor.lua` `SavePosition` | set by dragging, or *Reset position* | A drag saves the nearest screen anchor along with the two numbers, so the numbers alone do not say where the stack is. | A player asks to line stacks up exactly or to copy a place by hand. | 2026-12-31, settings/2026-12-30 |
| How time left and health percent are written | `modules/CastBars.lua` `TICK`, `tickCasting`; `modules/UnitButtons.lua` | tenths of a second, rewritten every 0.1 seconds; a whole percent | Both numbers can be secret in combat, so only the client may format them, and tenths need no faster pace. | A player asks for another form, or for the cast's full length beside it. | 2026-12-31, settings/2026-12-30 |
| Where text sits | `modules/Element.lua` `applyFonts`; `modules/TargetOfTarget.lua` `Layout` | name on the left, number on the right, 3 px in; target of target 1 px off the bar | The name is cut where the number starts, so the two share one line and cannot be moved apart safely. | A player asks for centered text or text outside the bar. | 2026-12-31, settings/2026-12-30 |
| Spell icon size | `modules/Element.lua` `applyIcon` | a square as tall as the bar | The bar starts where the icon ends, so the two always fit the width that was set. | A player asks for an icon bigger than the bar, or one off to the side. | 2026-12-31, settings/2026-12-30 |
| Size and place of the shield, the spark and the empower stage marks | `modules/Element.lua` `applyMarks`; `modules/CastBars.lua` `PIP_WIDTH` | shield 1.6 times the bar height over the left end; spark 0.6 by 2; marks 2 px wide | They follow the bar's height, and the art only lines up with the bar at these proportions. Each can be turned off. | The shield covers something a player needs to read. | 2026-12-31, settings/2026-12-30 |
| Art of the spark, the shield and the raid marker | `modules/Element.lua` `SPARK_TEXTURE`, `SHIELD_TEXTURE`, `MARKER_TEXTURE` | the game's own files | They mean something players already know from the default cast bars and raid icons, whatever the skin. | The client drops or replaces one of the files. | 2026-12-31, settings/2026-12-30 |
| Out-of-range fade on Blizzard's classic party frames under *Copy party frame* | `modules/RangeFade.lua` `CLASSIC_OUT_OF_RANGE` | 50% past about 40 yards | Those frames do not fade, so there is nothing to copy. 50% is what Blizzard's raid-style frames use, and *Own range check* offers any other value. | Blizzard's classic frames gain a fade of their own. | 2026-12-31, settings/2026-12-30 |
| Spells and pace of *Own range check* | `modules/RangeFade.lua` `FRIENDLY_SPELLS`, `OWN_TICK` | one list per class; every 0.5 seconds | The spells have to be ones the class can cast on a friend. A faster pace costs more and shows nothing new at running speed. | A class gains a better spell, or a player names one that measures wrong. | 2026-12-31, settings/2026-12-30 |
| Shown in a party of two to five only | `core/Units.lua` `InParty` | nothing solo or in a raid | The displays belong to party frames, which a raid does not show. | Arena frames (#11) are taken up. | 2026-12-31, settings/2026-12-30 |
| Mouse buttons other than the left one on target and pet frames | `modules/UnitButtons.lua` `ApplyClicks` | do nothing | A unit menu or click-casting is a feature these frames do not have, not a choice between two behaviors. | A player asks for the right-click menu or for click-casting. | 2026-12-31, settings/2026-12-30 |
| Order in a free-placement stack | `core/Units.lua` `LIST` | you, then party 1 to 4 | Target and pet frames cannot be moved in combat, so a stack that sorts itself would go wrong in a pull. | A player asks for their own row last, or for a stack sorted by role. | 2026-12-31, settings/2026-12-30 |
| The unlocked view: stand-in frame, sample casts, targets and pets | `modules/StandIn.lua`; `modules/CastBars.lua` `PREVIEW` | copied from the party frames in use, with sample data | It only shows while unlocked, and the samples are chosen so that every color setting is on screen. | A setting is added that the unlocked view cannot show. | 2026-12-31, settings/2026-12-30 |
| When the first-run skin picker opens | `core/SkinSetup.lua` `PICKER_DELAY` | once per profile, 2 seconds after login | It waits for the login screen to settle. `/pfe skin` opens it at any time. | A player reports that it opens too early or is in the way. | 2026-12-31, settings/2026-12-30 |
