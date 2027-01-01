Status: closed
Lenses: coverage, layout, words

# Settings review 2026-12-30: plan

## Rulings

The owner answered all eleven through the pre-release attempt file, `docs/pre-release-checklist/attempt.json`.

| Decision | Findings | Question id | Ruling | Date |
|---|---|---|---|---|
| D-1 | SC-3 | `SETTINGS:gap:docs/settings-panel.md:fixed-by-design` | yes, as recommended | 2026-12-31 |
| D-2 | SC-1 | `SETTINGS:gap:modules/CastBars.lua:cast end timing` | yes, as recommended | 2026-12-31 |
| D-3 | SC-2 | `SETTINGS:gap:modules/Element.lua:raid marker size` | yes, as recommended | 2026-12-31 |
| D-4 | SC-4 | `SETTINGS:gap:settings/CastBars.lua:empower rows on Forever` | yes, as recommended | 2026-12-31 |
| D-5 | SR-1 to SR-5 | `SETTINGS:words:General/All elements` | yes, as recommended | 2026-12-31 |
| D-6 | SR-6 to SR-8 | `SETTINGS:words:Feature pages/General` | yes, as recommended | 2026-12-31 |
| D-7 | SR-9 to SR-12 | `SETTINGS:words:Feature pages/Size and position` | yes, as recommended | 2026-12-31 |
| D-8 | SR-13 to SR-16 | `SETTINGS:words:Feature pages/Bar` | yes, as recommended | 2026-12-31 |
| D-9 | SR-17, SR-18 | `SETTINGS:words:Feature pages/Text` | yes, as recommended | 2026-12-31 |
| D-10 | SR-19 | `SETTINGS:words:Cast Bars/Icon` | yes, as recommended | 2026-12-31 |
| D-11 | SR-20 | `SETTINGS:words:Feature pages/Marker` | yes, as recommended | 2026-12-31 |

## Final layout

Pages, tabs, sections and their order stay. Rows drawn per tab, before and after:

| Page > tab | Before | After | What moves |
|---|---|---|---|
| Cast Bars > General | 2 | 4 | *Enable cast bars*, alone; *Interrupt hold duration (seconds)*, alone; *Fade out when a cast ends* and *Cast fade duration (seconds)*, side by side |
| Target Frames > Marker | 4 | 5 | *Show raid marker*, alone; *Bar anchor point* and *Marker size (px, 0 = bar height)*; *X offset (px)* and *Y offset (px)* |
| Pet Frames > Marker | 4 | 5 | the same |
| Cast Bars > Bar, on WoW Forever | 21 | 19 | *Show empower stages* and *Empowered color* are gone; *Cast state colors* has three swatches |
| every other tab | | | the same rows, with the wording and graying of D-5 to D-11 |

No heading is added or dropped, and every tab stays inside options-ui-§34's density.

## Claude's calls

| Call | Why |
|---|---|
| *Interrupt hold duration* stands alone on its line | The fade switch and the slider it grays then share a line, as the mockup draws them |
| The default sentence of a hand-written row comes from the library (`defaultAfter`, `NS.WithDefault`) | The library works the value out of the row's own default, so the words can never disagree with it. The drawn sentence is the ruled one |
| The two empower rows stay in the schema and declare `clients = { "retail" }` | It is the declaration clients-§4 asks for. The library leaves a declared row out of the page, the resets and every slash verb on the other client, and the stored values stay |

## Ledger

Ids are stable. One commit carries each group, and the *Commit* column gives the start of its subject.

| Id | Decision | What | Status | Commit |
|---|---|---|---|---|
| ST-01 | D-1 | the fixed-by-design register | done by the fixes step before this one | see `docs/settings-panel.md` |
| ST-02 | D-2 | the two cast-end times | built | `SETTINGS ST-02` |
| ST-03 | D-3 | the raid marker's size | built | `SETTINGS ST-03` |
| ST-04 | D-4 | the empower rows, Retail only | built | `SETTINGS ST-04` |
| ST-05 | D-5 | General > All elements | built | `SETTINGS ST-05` |
| ST-06 | D-6 | the feature pages' General tabs | built | `SETTINGS ST-06` |
| ST-07 | D-7 | Size and position | built | `SETTINGS ST-07` |
| ST-08 | D-8 | Bar | built | `SETTINGS ST-08` |
| ST-09 | D-9 | Text | built | `SETTINGS ST-09` |
| ST-10 | D-10 | Cast Bars > Icon | built | `SETTINGS ST-10` |
| ST-11 | D-11 | Marker | built | `SETTINGS ST-11` |
| ST-12 | all | the sweep: a case that every row says its default, the README's settings lines, the module map, the WoW Forever byte ceilings and their deviation row | built | `SETTINGS ST-12` |

Coverage after: no gap is left open. The three `—` marks of SC-1 and SC-2 are settings now, and the rest are rows of
`## Fixed by design`. Six offline ceilings moved with the new rows; `docs/ARCHITECTURE.md`, *Documented deviations*, holds
the figures. The time budgets did not move.
