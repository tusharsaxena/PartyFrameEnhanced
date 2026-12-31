# Test and sim mode re-look, 2026-12-31: coverage

Marks: `U` the unlock preview draws it; `K` only a headless case; `M:<ID>` a smoke row; `—` not covered; `n/a` cannot
apply. There is no `T` (no test mode of its own) and no `S` (no simulator). Rows not listed here are as the earlier
bundles left them.

## Rows new or asked again

| # | Row | Preview R / F | Suite | Smoke R / F | Verdict |
|---|---|---|---|---|---|
| N5 | *Marker size*, 0 and a size of its own, shared and one unit's | `U` / `U` (the skull on every target and pet placeholder) | `K:test_unitstyle.lua` | `M:UNIT-19` / `M:FOREVER-30` | covered |
| N6 | *Interrupt hold duration* | n/a (a transition; party4's held bar shows what is held) | `K:test_castbars.lua` | `M:CAST-15` / `M:FOREVER-30` | n/a |
| N7 | *Cast fade duration* | n/a (a transition) | `K:test_castbars.lua` | `M:CAST-15` / `M:FOREVER-30` | n/a |
| N8 | the stack's settings mark and right-click | `U` / `U` (unlocked, free placement) | `K:test_anchor.lua` | `M:PREV-14` (both clients) | covered; not in `docs/scope.md`, TS-2 |
| C4 | the empowered cast and its stage marks | `U` / n/a (a plain cast) | `K:test_castbars.lua` | `M:PREV-10` / `M:FOREVER-17` | unchanged; Forever's settings now match |
| C19, Y3 | solo and attached, only party1's placeholders show | `—` / `—` | `K` in free placement | `M:PREV-2`, `M:PANEL-15` | gap, TS-3, `leave` |

## Event-driven features with no scenario step

None new. No simulator, for the reason in the 2026-12-09 bundle: the target and pet frames are secure buttons on real
units, which a seam cannot make exist.

## Totals

The 119 rows of 2026-12-30 after its fixes, plus N5 to N8.

| | Retail | Forever |
|---|---|---|
| Rows | 123 | 123 |
| `U` or `P` | 81 | 77 |
| `K` or `M` only | 20 | 16 |
| `—` | 2 | 2 |
| `n/a` | 20 | 28 |

C19 and Y3, the two `—` rows, are one gap.

## Standards check, v2.153.1

| Rule | Verdict |
|---|---|
| preview-mode, test-mode bullet, *Exception* (no Test mode row or verb; the lock verbs take no state) | compliant |
| preview-mode, *Placement outranks a visibility rule out of combat* | compliant |
| preview-mode, *A display fades in and out* | compliant |
| preview-mode, marker and strip bullets | not applicable under the exception |
| preview-mode, *MUST NOT hand an invented game-content id to the client* | compliant |
| preview-mode, *Sample characters*, rules 1 to 6 | compliant |
| preview-mode, *Kept current*: Coverage | compliant: what this release adds to the display, the preview draws |
| preview-mode, *Kept current*: Currency | compliant: no new id, same Interface numbers |
| preview-mode, *Kept current*: Fidelity | compliant: every sample field is read, and every setting a sample reads is in the schema on its client |
| preview-mode, *The in-game simulator* (MAY) | not applicable |
| clients-§6 | compliant: each new check names its client or runs on both |
| localization | compliant: labels go through `L`, names do not |
