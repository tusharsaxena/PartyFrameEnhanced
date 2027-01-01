# Test and sim mode re-look, 2026-12-30: coverage

Marks: `U` the unlock preview draws it; `K` only a headless case; `M:<ID>` a smoke row; `—` not covered; `n/a` cannot
apply. There is no `T` (no test mode of its own) and no `S` (no simulator). Rows not listed here are as the earlier
bundles' matrices and plans left them.

## Rows new or asked again

| # | Row | Preview R / F | Suite | Smoke | Verdict |
|---|---|---|---|---|---|
| N4 | *Tool window scale* | n/a (live library windows, open at any time) | `K:test_fade.lua` | `M:WIN-11` to `M:WIN-13` | n/a |
| C9 (2026-12-09) | a long spell name cut before the time text | not drawn / not drawn | none | `M:LOC-3` | **gap, TS-1** |
| T8 (2026-12-09) | a long target name cut before the percent | not drawn / `U` (party4's two names) | `K:test_targetframes.lua` | `M:FOREVER-8` | **gap on Retail, TS-2** |
| P1 (2026-12-09) | a long pet name | the same text layout as T8 | — | — | not a row of its own: TS-2 shows the cut |
| C19, Y3 | solo and attached, only party1's placeholders show | `—` / `—` | `K` in free placement | `M:PREV-2`, `M:PANEL-15` | **gap, TS-3, later** |
| C2, C7, P5 | a moving fill, a fade after a stop, a pet coming and going | n/a (a transition) | `K` | `M` | stays |
| T13, P6, W10 | secret values; combat while unlocked | n/a (combat) | `K` with the kit's secrets or a live fade | `M` | stays |
| X4, A4, A5, A6 | an uncolored target; a vehicle; raid-style's own player frame; an Edit Mode move | n/a (the live world decides) | `K` | `M` | stays |
| E4 | four stage marks | the sample has three, drawn the same way | `K` | `M:CAST-11` | stays |
| X8 | what Forever answers for a cast's target | a sample either way | `K` | `M:FOREVER-20` | side finding 1 |

## Event-driven features with no scenario step

None new. No simulator, for the reason in the 2026-12-09 bundle: the target and pet frames are secure buttons on real
units, which a seam cannot make exist.

## Totals

The 2026-12-09 matrix (58 rows) and the later ones (60 rows) added together, plus N4, before this run's fixes. C19 and
Y3 are two rows on one gap.

| | Retail | Forever |
|---|---|---|
| Rows | 119 | 119 |
| `U` or `P` | 77 | 74 |
| `K` or `M` only | 22 | 17 |
| `—` | 2 | 2 |
| `n/a` | 18 | 26 |

## Standards check, v2.153.1

| Rule | Verdict |
|---|---|
| preview-mode, test-mode bullet, *Exception* (no Test mode row or verb; the lock verbs take no state) | compliant |
| preview-mode, *Placement outranks a visibility rule out of combat* | compliant |
| preview-mode, *A display fades in and out* | compliant |
| preview-mode, marker and strip bullets | not applicable under the exception |
| preview-mode, *MUST NOT hand an invented game-content id to the client* | compliant |
| preview-mode, *Sample characters*, rules 1 to 6 | compliant |
| preview-mode, *Kept current*: Coverage | the release adds nothing the preview draws; TS-1 and TS-2 are older gaps |
| preview-mode, *Kept current*: Currency | compliant: no new id, same Interface numbers |
| preview-mode, *Kept current*: Fidelity | compliant: every field is read, and every option read is in the schema |
| preview-mode, *The in-game simulator* (MAY) | not applicable |
| clients-§6 | compliant: each preview check names its client |
| localization | compliant: labels go through `L`, names do not |
