# Settings review 2026-12-30: proposal

## The target panel

Pages, tabs, sections and their order stay as they are. Three settings are new, two disappear on WoW Forever, and
`docs/settings-panel.md` gains its fixed-by-design register. The rest is wording.

| Page > tab | Change |
|---|---|
| General > Master controls, Window, Skin | none |
| General > All elements | one new label, better graying, nine tooltips (D-5) |
| Cast Bars > General | two new rows (D-2); tooltips (D-6) |
| Target Frames, Pet Frames > General | tooltips (D-6) |
| the three feature pages > Size and position | ten tooltips each (D-7) |
| the three feature pages > Bar | tooltips, and three colors that gray (D-8); two rows gone on WoW Forever (D-4) |
| the three feature pages > Text | tooltips (D-9) |
| Cast Bars > Icon | three tooltips (D-10) |
| Target Frames, Pet Frames > Marker | one new row (D-3); four tooltips (D-11) |
| Profiles | none |

No stored path moves in any decision, so no migration is needed.

## Decisions

### D-1: adopt the fixed-by-design register (SC-3)

- **Question id:** `SETTINGS:gap:docs/settings-panel.md:fixed-by-design`
- **Now:** nothing written says which looks and behaviors are fixed on purpose.
- **Proposed:** `docs/settings-panel.md` gains `## Fixed by design` with the 13 rows drafted below.
- **Consequences:** documentation only. It is also the whole of the audit's PFE-41, so a yes there needs no second section.
- **Recommendation:** adopt all 13.

### D-2: how long a cast bar lingers (SC-1)

- **Question id:** `SETTINGS:gap:modules/CastBars.lua:cast end timing`
- **Now:** 0.5 seconds for an interrupted cast, then a 0.3 second fade. Both are fixed.
- **Proposed:** two sliders on Cast Bars > General.
- **Consequences:** the tab grows from two rows to four. The page's first-open widget ceiling in `tests/perf.lua` moves by
  the two sliders.
- **Recommendation:** build.

| Field | Interrupted cast | Fade |
|---|---|---|
| Element | how long an interrupted or failed cast stays up, `modules/CastBars.lua:48` | how long a bar takes to fade out, `modules/CastBars.lua:49` |
| Kind | row (behavior) | row (behavior) |
| Control | slider | slider |
| Label | *Interrupt hold duration (seconds)* | *Cast fade duration (seconds)* |
| Tooltip | "How long an interrupted or failed cast stays on its bar. 0 hides or fades it at once. Default: 0.5 seconds." | "How long a cast bar takes to fade out when a cast ends. Default: 0.3 seconds. Needs Fade out when a cast ends." |
| Default | 0.5 | 0.3 |
| Range | 0 to 3, step 0.1 | 0.1 to 2, step 0.1 |
| Scope | profile, one value for all units | the same |
| Placement | Cast Bars > General, after *Enable cast bars* | the same, beside *Fade out when a cast ends*, grayed while that is off |
| Hot path | hot: both are read while a bar ticks. The values are taken once per restyle into locals, which every route already refreshes | the same |
| Apply | live, from the next cast that ends | the same |
| Stored key | new, `castbar.holdDuration` | new, `castbar.fadeDuration` |
| Test | an untouched profile holds 0.5 seconds and fades over 0.3; a changed value moves both; bounds hold on `/pfe set`; a profile switch is followed | the same case |
| Smoke | set 2 seconds and interrupt a party member's cast | set 1 second and let a cast finish |
| Clients | both | both |
| Follow-ups | none: the preview's held bar never counts down | none |

### D-3: size of the raid marker (SC-2)

- **Question id:** `SETTINGS:gap:modules/Element.lua:raid marker size`
- **Now:** the marker is always as tall as the bar.
- **Proposed:** one slider on the Marker tab of Target Frames and Pet Frames.
- **Consequences:** it is a style setting, so one member can have a size of their own through *Style for*. The tab grows from
  four rows to five, and one widget ceiling per page moves with it.
- **Recommendation:** build.

| Field | Value |
|---|---|
| Element | the raid marker on target and pet frames, `modules/Element.lua:202` |
| Kind | row (size) |
| Control | slider |
| Label | *Marker size (px, 0 = bar height)* |
| Tooltip | "Width and height of the raid marker, in pixels. 0 keeps it as tall as the bar. Default: 0, the bar's height. Needs Show raid marker. Multiplied by Master scale on the General page > Master controls." |
| Default | 0, which draws today's size at any bar height |
| Range and units | 0 to 64, step 1 |
| Scope | profile, per unit like the rest of the tab |
| Placement | Marker, beside *Bar anchor point*, which stops standing alone on its line |
| Hot path | no: read at restyle, and added to the structure signature |
| Apply | live |
| Stored key | new, `target.markerSize` and `pet.markerSize` |
| Test | 0 draws the bar's height at two heights and two master scales; 32 draws 32; one unit's own size leaves the others alone |
| Smoke | set 32 while unlocked, then 0, then one unit's own size |
| Clients | both |
| Follow-ups | none: the unlocked preview already draws a marker on every target and pet frame |

### D-4: leave the empower settings out on WoW Forever (SC-4)

- **Question id:** `SETTINGS:gap:settings/CastBars.lua:empower rows on Forever`
- **Now:** *Show empower stages* and *Empowered color* are drawn on WoW Forever, where no spell is empowered.
- **Proposed:** both rows are registered on Retail only. "Retail only." leaves the first one's tooltip.
- **Consequences:** on WoW Forever the two are gone from the page and from `/pfe list`, `get` and `set`. *Cast state colors*
  has three swatches there. Stored values stay in the profile, unread. The *Per-client features* part of
  `docs/ARCHITECTURE.md` says today that all features serve both clients, and it gains the exception.
- **Recommendation:** build.

### D-5: General > All elements, wording and graying (SR-1 to SR-5)

- **Question id:** `SETTINGS:words:General/All elements`
- **Proposed:** *Target health refresh (seconds)* becomes *Target health update interval (seconds)* and stays live while *Show
  target of target* uses it. The three opacities read as percentages. Nine tooltips and the page's Defaults tooltip change.
- **Consequences:** the slash path stays `general.tickInterval`. The documents that name the row follow the new
  label.
- **Recommendation:** fix.

### D-6: feature pages > General wording (SR-6 to SR-8)

- **Question id:** `SETTINGS:words:Feature pages/General`
- **Recommendation:** fix.

### D-7: feature pages > Size and position wording (SR-9 to SR-12)

- **Question id:** `SETTINGS:words:Feature pages/Size and position`
- **Consequences:** the shared function takes the display's name from each page, so the locale file gains one string per page
  for the rows that name it.
- **Recommendation:** fix.

### D-8: feature pages > Bar, wording and graying (SR-13 to SR-16)

- **Question id:** `SETTINGS:words:Feature pages/Bar`
- **Consequences:** the three reaction colors gray while *Color NPCs by reaction* is off. If D-4 is kept, *Show empower
  stages* keeps "Retail only."
- **Recommendation:** fix.

### D-9: feature pages > Text wording (SR-17, SR-18)

- **Question id:** `SETTINGS:words:Feature pages/Text`
- **Recommendation:** fix.

### D-10: Cast Bars > Icon wording (SR-19)

- **Question id:** `SETTINGS:words:Cast Bars/Icon`
- **Recommendation:** fix.

### D-11: Marker wording (SR-20)

- **Question id:** `SETTINGS:words:Feature pages/Marker`
- **Recommendation:** fix.

Only D-4 and D-8 touch each other, as D-8 says. Every new row is worded to the rules whatever the wording answers are.

## The standards check

| Rule | Result |
|---|---|
| options-ui-§25, §27 (coverage, the register) | SC-1 to SC-3 |
| clients-§4 (one client's features) | SC-4 |
| options-ui-§3, §5, §14 (Profiles, landing page, band) | met |
| options-ui-§7, §13, §34 (headings, tabs, density) | met before and after: Cast Bars > General 4 rows, Marker 5 |
| options-ui-§15 (*Master controls*) | met; *Lock frame* is the preview, so there is no *Test mode* row |
| options-ui-§16, §17 (composed blocks, class color) | met |
| options-ui-§18, §20 (reorder lists, *Keybindings*) | do not apply |
| options-ui-§21, §32, §33 (words) | SR-1 to SR-20 |
| options-ui-§22 (hidden and dimmed rows) | SR-2, SR-13 |
| options-ui-§24 (*Window*) | met |
| options-ui-§26, §28, §29 (new settings) | D-2 and D-3 are written to them |
| options-ui-§31, §35 (names, label length) | met |
| skinning-§3 (*Skin*), preview-mode, savedvariables | met |

Nothing here needs a deviation row.

## Trade-offs

- **Rows stay live while their page's feature is off.** With *Enable cast bars* unticked, the other tabs can still be set up.
  Graying a whole page would stop a player from arranging a display before turning it on.
- **Marker size as a pixel size with a 0.** A percentage of the bar's height would follow the bar, but a player who wants a
  big marker on a thin pet bar thinks in pixels, and 0 still follows the bar.
- **The spell icon and the shield stay tied to the bar's height.** The icon's square decides where the fill starts, so a free
  icon size would need a layout of its own. They are F-4 and F-5.
- **Longer tooltips.** The default adds a few words to 83 rows, which is what the library's rows already do.

## Mockups

Cast Bars > General (D-2, new rows marked `+`):

```text
 [x] Enable cast bars
 + Interrupt hold duration (seconds) [-o--------] 0.5
 [x] Fade out when a cast ends       + Cast fade duration (seconds) [o---------] 0.3
```

Target Frames > Marker (D-3):

```text
 [x] Show raid marker
 Bar anchor point [ Top v ]          + Marker size (px, 0 = bar height) [o---------] 0
 X offset (px) [----o----]           Y offset (px) [----o----]
```

The marker on a 20 px target frame:

```text
 0 (default): 20 px, half over the top edge    1: a dot    64: three bars tall
```

Cast Bars > Bar > Cast state colors on WoW Forever (D-4):

```text
 Channel color                       Can't be interrupted color
 Interrupted color
```

## Fixed-by-design draft

Every row waits for the owner (D-1).

| # | Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|---|
| F-1 | Typing the place of a free-placement stack as numbers | `modules/Anchor.lua:423` | set by dragging, or *Reset position* | A drag saves the nearest screen anchor along with the two numbers, so the numbers alone do not say where the stack is. | A player asks to line stacks up exactly or to copy a place by hand. | pending |
| F-2 | How time left and health percent are written | `modules/CastBars.lua:425`, `modules/UnitButtons.lua:117` | tenths of a second, rewritten every 0.1 seconds; a whole percent | Both numbers can be secret in combat, so only the client may format them, and tenths need no faster pace. | A player asks for another form, or for the cast's full length beside it. | pending |
| F-3 | Where text sits | `modules/Element.lua:243`, `modules/TargetOfTarget.lua:42` | name on the left, number on the right, 3 px in; target of target 1 px off the bar | The name is cut where the number starts, so the two share one line and cannot be moved apart safely. | A player asks for centered text or text outside the bar. | pending |
| F-4 | Spell icon size | `modules/Element.lua:118` | a square as tall as the bar | The bar starts where the icon ends, so the two always fit the width that was set. | A player asks for an icon bigger than the bar, or one off to the side. | pending |
| F-5 | Size and place of the shield, the spark and the empower stage marks | `modules/Element.lua:188`, `modules/CastBars.lua:76` | shield 1.6 times the bar height over the left end; spark 0.6 by 2; marks 2 px wide | They follow the bar's height, and the art only lines up with the bar at these proportions. Each can be turned off. | The shield covers something a player needs to read. | pending |
| F-6 | Art of the spark, the shield and the raid marker | `modules/Element.lua:16` | the game's own files | They mean something players already know from the default cast bars and raid icons, whatever the skin. | The client drops or replaces one of the files. | pending |
| F-7 | Out-of-range fade on Blizzard's classic party frames under *Copy party frame* | `modules/RangeFade.lua:84` | 50% past about 40 yards | Those frames do not fade, so there is nothing to copy. 50% is what Blizzard's raid-style frames use, and *Own range check* offers any other value. | Blizzard's classic frames gain a fade of their own. | pending |
| F-8 | Spells and pace of *Own range check* | `modules/RangeFade.lua:85`, `:97` | one list per class; every 0.5 seconds | The spells have to be ones the class can cast on a friend. A faster pace costs more and shows nothing new at running speed. | A class gains a better spell, or a player names one that measures wrong. | pending |
| F-9 | Shown in a party of two to five only | `core/Units.lua:51` | nothing solo or in a raid | The displays belong to party frames, which a raid does not show. | Arena frames (#11) are taken up. | pending |
| F-10 | Mouse buttons other than the left one on target and pet frames | `modules/UnitButtons.lua:91` | do nothing | A unit menu or click-casting is a feature these frames do not have, not a choice between two behaviors. | A player asks for the right-click menu or for click-casting. | pending |
| F-11 | Order in a free-placement stack | `core/Units.lua:11` | you, then party 1 to 4 | Target and pet frames cannot be moved in combat, so a stack that sorts itself would go wrong in a pull. | A player asks for their own row last, or for a stack sorted by role. | pending |
| F-12 | The unlocked view: stand-in frame, sample casts, targets and pets | `modules/StandIn.lua:59`, `modules/CastBars.lua:57` | copied from the party frames in use, with sample data | It only shows while unlocked, and the samples are chosen so that every color setting is on screen. | A setting is added that the unlocked view cannot show. | pending |
| F-13 | When the first-run skin picker opens | `core/SkinSetup.lua:243` | once per profile, 2 seconds after login | It waits for the login screen to settle. `/pfe skin` opens it at any time. | A player reports that it opens too early or is in the way. | pending |
