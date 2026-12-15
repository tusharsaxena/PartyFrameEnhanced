# Test and sim mode re-look, 2026-12-14: coverage

The matrix for the focus area (the 2026-12-13 batch's features), rows from `01_INVENTORY.md` §1.1. There
is no simulator, so there is no `S` column; the addon's test mode is the unlock preview, so its marks are
`U` (the 2026-12-09 bundle's `P` rows were the same thing).

| Mark | Meaning |
|---|---|
| `U` | the unlock preview draws it (data set named) |
| `K:<file>:<line>` | only a headless case covers it: the player cannot see it before meeting it live |
| `M:<ID>` | a smoke row checks it in game |
| `—` | **not covered**: a gap |
| `n/a` | cannot apply (the note says why) |

`R` and `F` are Retail and WoW Forever (`retail+forever`). The suite runs under both kit profiles, so a
`K` applies to both unless noted.

## Cast bars: empowered stage marks (PFE-4)

| # | Row | Preview R | Preview F | Suites | Smoke |
|---|---|---|---|---|---|
| E1 | Three marks on a three-stage empower, none at the bar's end | `U` player row (`PREVIEW_STAGES`) | n/a (no empower) | `K:test_castbars:329,434` | `M:CAST-11`, `M:CAST-12`; F `M:FOREVER-19` (inert) |
| E2 | *Show empower stages* off: no marks | `U` | n/a | `K:test_castbars:407,434` | `M:CAST-12` |
| E3 | Marks follow the bar's width | `U` (OnSizeChanged redraws the sample) | n/a | `K:test_castbars:342` | `M:CAST-11` |
| E4 | **Four marks** (five shares, Font of Magic) and the `MAX_PIPS` cap | `—` (the sample has three) | n/a | **`—`** (no case past three marks) | `M:CAST-11` (live only) |
| E5 | Marks in the skin's `pf.stagePip` color | `U` (skin picker over the preview) | n/a | `K:test_castbars:421` | `M:CAST-11` |
| E6 | Secret shares or a secret width: no marks, no arithmetic | n/a (combat) | n/a | `K:test_castbars:360,377` (kit) | `M:CAST-11` (record) |
| E7 | No marks on a cast, channel or interrupt | `U` (party1 to party4) | n/a | `K:test_castbars:351,434` | `M:CAST-12` |

## Cast bars: the cast's target (PFE-6)

| # | Row | Preview R | Preview F | Suites | Smoke |
|---|---|---|---|---|---|
| X1 | `Spell » Target`, target in its class color | `U` (sample hunter, name alone) | `U` (first name and surname) | `K:test_castbars:500,581` | `M:CAST-13`, `M:CAST-14` (client not named); F `M:FOREVER-20` (live record only) |
| X2 | *Show spell name* off: `» Target` alone | `U` (through `paintLabel`) | `U` | `K:test_castbars:543` (live) | `M:CAST-13` |
| X3 | A cast with no target: the name alone | `U` (same look as *Show cast target* off) | `U` | `K:test_castbars:517` | `M:CAST-13` |
| X4 | Target uncolored (class unknown or secret) | `K`/`M` only | `K`/`M` only | `K:test_castbars:551` | `M:CAST-13`, `M:FOREVER-20` |
| X5 | A held (interrupted) bar shows no target | `U` (party4) | `U` | `K:test_castbars:581` | `M:CAST-14` |
| X6 | A secret target name reaches the widget untouched | n/a (combat) | n/a (no secrets) | `K:test_castbars:551` (kit) | `M:CAST-13` (record) |
| X7 | Library absent: `Preview target`, uncolored | **`—`** | **`—`** | **`—`** | — |
| X8 | Forever's live answer for a party member's cast target | n/a | `U` draws a sample; **live unmeasured** | `K:test_castbars:517` (no API) | `M:FOREVER-20` (record) |

## Target frames: target of target (PFE-7; auras removed, PFE-7b)

| # | Row | Preview R | Preview F | Suites | Smoke |
|---|---|---|---|---|---|
| O1 | The `» Name` line, sample name | `U` (`Sim.Sample()[2]`) | `U` (first name and surname) | `K:test_targetframes:754` | `M:UNIT-17` (client not named); F `M:FOREVER-23` (live only) |
| O2 | *Target of target position*: above or below | `U` (`Layout`) | `U` | `K:test_targetframes:743` | `M:UNIT-16` |
| O3 | The line in the class color of a player | `U` | `U` | `K:test_targetframes:702` (live; **the preview's color not asserted**) | `M:UNIT-16` |
| O4 | *Show target of target* off: no line | `U` | `U` | **not asserted in the preview** | `M:UNIT-17` |
| O5 | No one targeted: no line | `U` (same look as off) | `U` | `K:test_targetframes:684` | `M:UNIT-16` |
| O6 | A secret target-of-target name | n/a (combat) | n/a | `K:test_targetframes:722` (kit) | `M:UNIT-16` |
| O7 | Library absent: `Preview target of target` | **`—`** | **`—`** | **`—`** | — |
| O8 | The line under an attached pet frame | `U` (both drawn) | `U` | — | `M:UNIT-16` (record) |
| O9 | No aura on a target frame | n/a (removed; no preview aura data remains: fidelity holds) | n/a | `K:test_targetframes:641` | `M:UNIT-18` |

## Per-unit style overrides (PFE-5)

| # | Row | Preview R | Preview F | Suites | Smoke |
|---|---|---|---|---|---|
| Y1 | One unit's own cast bar style | `U` (every placeholder reads `UnitStyle.For`) | `U` | `K:test_unitstyle:108` | `M:PANEL-15` |
| Y2 | One unit's own target and pet style | `U` | `U` | `K:test_unitstyle:130` | `M:PANEL-15` |
| Y3 | An own style on Party 2 to 4 or Player, **solo in attached mode** | **`—`** (the stand-in is party1 only; free placement is the route) | **`—`** | `K:test_unitstyle:108,130` (free placement) | `M:PANEL-15` (says free placement) |
| Y4 | *Same as others*, *Defaults*, a profile reset repaint | `U` | `U` | `K:test_unitstyle:108,152,193` | `M:PANEL-16` |
| Y5 | The *Style for* banner | n/a (the settings canvas is not a display, preview-mode) | n/a | `K:test_unitstyle:165` | `M:PANEL-14` |
| Y6 | Per-unit style on Forever | n/a | `U` | profile run | `M:FOREVER-24` |

## Out-of-range fade, Own range check (PFE-13)

| # | Row | Preview R | Preview F | Suites | Smoke |
|---|---|---|---|---|---|
| F1 | **A member out of range, each feature at its own opacity** | **`—`** (`RangeFade.active()` false in preview: full alpha) | **`—`** | `K:test_rangefade:268` | `M:FADE-7`, `M:FOREVER-22` |
| F2 | The opacity sliders at 0 and 1 | **`—`** | **`—`** | `—` | — |
| F3 | A dead member measured by the resurrect | n/a (draws the same dim as F1) | n/a | `K:test_rangefade:314` | `M:FADE-9` |
| F4 | A secret range answer in combat | n/a (combat) | n/a | `K:test_rangefade:340` (local `__eq` sentinel) | `M:FADE-9` (record) |
| F5 | A class with no range spell (UnitInRange) | n/a (same dim as F1) | n/a | `K:test_rangefade:268` family | `M:FADE-10` |
| F6 | *Off*: full alpha | `U` (the preview's full alpha is this look) | `U` | `K:test_rangefade:185` | `M:FADE-4` |
| F7 | *Copy party frame* while previewing: full alpha | `U` | `U` | `K:test_rangefade:185` | `M:FADE-4` |
| F8 | Forever ranks: the highest rank known | n/a | n/a (a live read) | `K:test_rangefade:291` | `M:FOREVER-22` |
| F9 | The opacity rows dim off *Own range check* | n/a (settings canvas) | n/a | `K:test_settings_layout` | `M:FADE-6` |

## Your row on PlayerFrame (PFE-8)

| # | Row | Preview R | Preview F | Suites | Smoke |
|---|---|---|---|---|---|
| A1 | In a party, classic layout, attached: your placeholders beside PlayerFrame | `U` | `U` | `K:test_providers:105` | `M:UNIT-12`, `M:FOREVER-21` |
| A2 | **Solo, classic look, attached, unlocked**: your row beside PlayerFrame | **`—`** (the provider is asleep solo; only the stand-in fills party1) | **`—`** | **`—`** | — |
| A3 | *Include my own row* off: your row goes | `U` | `U` | `K:test_providers:118` | `M:UNIT-12` |
| A4 | In a vehicle, or PlayerFrame hidden | `K`/`M` only | `K`/`M` only | `K:test_providers:130` | `M:UNIT-12` |
| A5 | Raid-style keeps its own player frame | `K` only | `K` only | `K:test_providers:147` | — |
| A6 | An Edit Mode move of PlayerFrame | `M` only | `M` only | — | `M:UNIT-12`, `M:FOREVER-21` |

## Cast Bars > Icon side (PFE-16)

| # | Row | Preview R | Preview F | Suites | Smoke |
|---|---|---|---|---|---|
| I1 | *Icon side* dims while *Show spell icon* is off | n/a (settings canvas; the icon's side itself is drawn by the preview's cast icon since 2026-10) | n/a | `K:test_settings_layout` | `M:PANEL-13` |

## Totals

46 rows. "Seen before met" is a `U`; "K or M only" is a row the player meets first live.

| | Retail | Forever |
|---|---|---|
| `U` (the player can see it before meeting it) | 22 | 19 |
| `K` or `M` only | 11 | 7 |
| `—` (nothing) | 6 | 6 |
| `n/a` | 7 | 14 |

Counting notes. The `—` rows are X7, O7, Y3, F1, F2 and A2 on both clients. E4 has a live smoke row, so it
counts as `K or M only` on Retail, and its missing case is a P3 row. A row whose preview cell is `n/a`
(combat) but has a case or a smoke row counts as `K or M only`. On Forever the seven empower rows are `n/a`,
and so are the secret rows, because Forever answers none of these values secret.

## Event-driven features with no scenario step

There is no simulator, so no event-driven feature has a step. For each, why not, or what stands in:

| Feature | Stand-in coverage | Why no step |
|---|---|---|
| A member charges an empower and the marks appear | `U` (static sample), `K`, CAST-11 | No simulator (a MAY, settled not adopted, LibKa0s#54). A static sample shows the marks' look; the charge's motion is engine-side (`SetTimerDuration`) |
| A cast names its target | `U` (sample), `K`, CAST-13 | as above |
| A target's target changes and the line follows | `U` (sample), `K`, UNIT-16 | as above |
| A member walks out of range and dims per feature | **none in the preview** (F1) | as above; a static sample can show the dimmed look (fix list TS-1) |
| A member dies and is measured by the resurrect | `K`, FADE-9 | as above; no look of its own beyond F1 |
| A vehicle or an Edit Mode move carries your row | `K`, UNIT-12 | as above; needs the real PlayerFrame |

## Standards check

Against standard v2.132.0. Compliant unless marked.

| Rule | Where | Verdict |
|---|---|---|
| preview-mode, test-mode bullet, *Exception* (unlocking is the preview, *Lock frame* the switch, no `test` verb, no Master-controls *Test mode* row) | `modules/Preview.lua:7-15`, `docs/slash-dispatch.md` | compliant (unchanged) |
| preview-mode, same bullet: the placeholder **MAY** give each instance its own state, or draw the state whose settings are in view | `PREVIEW`, `PREVIEW_REACTION`, the empowered player row | compliant; this is the means TS-1 below uses for the range fade |
| preview-mode, same bullet: **the lock verbs take no state argument (MUST NOT)**, anti-pattern #80 | no `/pfe unlock <state>` | compliant; the reason this addon has no held state words, and why none is proposed |
| preview-mode, *Placement outranks a visibility rule out of combat* | `Element.VisibilityAllows` is skipped while previewing (`CastBars.lua:113`, `UnitButtons.Allowed`) | compliant (unchanged) |
| preview-mode, marker bullet and *Where the strip sits* | the exception is outside the marker rule | n/a (unchanged) |
| preview-mode, *SHOULD feed the preview through the same render path* | stage marks through `setStages`/`layoutPips`; the cast target through `paintLabel`; the target of target through `setLine`; per-unit styles through `UnitStyle.For` | compliant |
| preview-mode, *MUST NOT hand an invented game-content id to the client* | the batch's preview data names no id | compliant |
| preview-mode, *Sample characters*, rules 1 to 5 and rule 6 | the cast target (`Sim.Sample()[1]`) and the target of target (`Sim.Sample()[2]`) come from the library, in the client's identity shape (forever-quirks-§4); with the library absent both fall back to unnamed labels | compliant; the fallback is untested (X7, O7) |
| preview-mode, *Kept current at every release*, **Coverage**: "A configurable look for a display state ... that neither the placeholder nor any scenario draws counts as uncovered" | the three Own range check opacities (`general.rangeAlpha*`) are a configurable look for the out-of-range state, and the preview forces full alpha (`RangeFade.lua:169-172`) | **finding (TS-1)** |
| preview-mode, *Kept current*, **Coverage**: every element the release adds that the preview draws appears in the placeholder data | stage marks, the cast target, the target of target and per-unit styles appear; your row on PlayerFrame appears only in a party | **gap (TS-2)**: solo the classic look's PlayerFrame is on screen and the preview cannot pin to it |
| preview-mode, *Kept current*, **Currency** | no new ids | compliant |
| preview-mode, *Kept current*, **Fidelity** | every new field is read by its renderer; the removed auras left no preview data, setting or locale key behind (`test_targetframes.lua:641`, `core/Database.lua:176-206` deletes the stored keys) | compliant. One open question: the Forever preview draws a sample cast target that the live client may never draw (X8, FOREVER-20 unmeasured): a side finding, decided on evidence |
| preview-mode, *The in-game simulator* (MAY) | none | n/a |
| options-ui-§15, launcher-§2, skinning-§10 | the *Lock frame* row, the launcher's *Locked*, the picker's eye | compliant (unchanged) |
| options-ui-§17 (a preview's class stand-in) | the sample hunter's and second protagonist's class colors on the cast target and target-of-target lines | compliant |
| clients-§4 (per-client features gated at registration) | stage marks inert on Forever by an absent API (`readStages`), the preview's player row a plain cast there by `Compat.ClientKey()` | compliant for the preview data; the 2026-12-09 side finding on the empower events' registration on Forever stands (carried) |
| clients-§6 (every smoke check names its client) | CAST-14 and UNIT-17 name none; no Forever row reads the batch's preview data | **finding (TS-6)** |
| client-quirks-§2 (secret values) with testing-§12 | stage marks, cast target and target of target are driven with the kit's secret simulator; Own range check's case uses a local sentinel that traps `==` only | **depth (TS-5)** |
| testing-§5 (inventory and badge), documentation (Documentation map) | `docs/test-sim/<date>/` is already registered (2026-12-09 TS-8) | compliant; the case count moves with Phase 2b, so `docs/test-cases.md` and the badge regenerate then |
| slash-commands, events-frames-taint, savedvariables, localization | the preview sends nothing, writes nothing but `locked`, names pass through no `L`, new labels do | compliant |
