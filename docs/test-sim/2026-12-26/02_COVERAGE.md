# Test and sim mode re-look, 2026-12-26: coverage

The matrix for what changed since `docs/test-sim/2026-12-16/` (N1 to N3 in `01_INVENTORY.md` §1.1), then
the whole-addon totals, then the standards check. The 57 rows per client of 2026-12-16 are carried by
reference with the cells its Phase 2b moved (its `04_PLAN.md` *Finish*).

Marks: `U` the unlock preview draws it; `P` a one-shot preview; `K:<file>:<line>` only a headless case;
`M:<ID>` a smoke row; `—` not covered; `n/a` cannot apply. No `T` (no test mode of its own) and no `S`
(no simulator).

## New rows

| # | Row | Unlock preview R / F | Suite | Smoke R / F |
|---|---|---|---|---|
| N1 | unlock or lock with a page open re-reads values in place | `U` / `U` (the unlock itself) | `K:test_skin_picker:465` (picker route) | `M:PANEL-18` / `M:FOREVER-28` |
| N2 | the placeholder cast icon cropped 0.08 | `U` / `U` (the cast-bar placeholder) | `K:test_coresetup:55,65,74` | `M:SKIN-47` / `M:FOREVER-29` |
| N3 | `[TIMING] unlock` / `lock` | n/a (a debug line, not a display) | `K:test_frame_budgets:32` | `M:DIAG-20` / `M:FOREVER-28` |

## Event-driven features with no scenario step

None new. No simulator (LibKa0s#54); N1 rides the existing lock routes, all drawn by the unlock itself.

## Totals

| | Retail, 2026-12-16 after | new | **Retail now** | Forever, 2026-12-16 after | new | **Forever now** |
|---|---|---|---|---|---|---|
| Rows | 57 | 3 | **60** | 57 | 3 | **60** |
| `U` (seen before met) | 33 | 2 | **35** | 30 | 2 | **32** |
| `K` or `M` only | 14 | 0 | **14** | 10 | 0 | **10** |
| `—` (nothing) | 1 (Y3) | 0 | **1 (Y3)** | 1 (Y3) | 0 | **1 (Y3)** |
| `n/a` | 9 | 1 | **10** | 16 | 1 | **17** |

The one `—` is Y3, the 2026-12-09 / 2026-12-14 / 2026-12-16 Deferred carry-over (stand-ins for party2 to
party4 solo in attached mode).

## Standards check

Against the fetched v2.142.0. Every rule is compliant unless stated.

| Rule | Where | Verdict |
|---|---|---|
| preview-mode, test-mode bullet, *Exception* (no Test mode row or verb, lock verbs take no state; anti-pattern #80) | `modules/Preview.lua`, `settings/Slash.lua` | compliant, unchanged |
| preview-mode, *Placement outranks a visibility rule out of combat* | as 2026-12-14 | compliant, unchanged |
| preview-mode, *A display fades in and out*; anti-pattern #134 | the stand-in through `NS.Fade`; live-route cases from 2026-12-16 TS-1/TS-2 | compliant |
| preview-mode, *MUST NOT hand an invented game-content id to the client* | `PREVIEW_ICON` is a real FileDataID; preview spells are real per-client ids | compliant |
| preview-mode, *Sample characters* rules 1 to 6 (anti-pattern #128) | library rows only | compliant |
| preview-mode, *Kept current at every release*: Coverage | N1, N2 drawn by the unlock; N3 is not a display | compliant (Y3 Deferred) |
| preview-mode, *Kept current*: Currency | Interface unchanged since the last re-look; no new id | compliant |
| preview-mode, *Kept current*: Fidelity | every data set still read; no removed option | compliant |
| *The in-game simulator* (MAY), H1 to H10 | none | not applicable |
| testing-§5 (inventory and badge) | README badge reads 807/807, matching the baseline's 807 passed | current |
| clients-§6 (each check names its client) | PANEL-18 / FOREVER-28, SKIN-47 / FOREVER-29 | compliant |
