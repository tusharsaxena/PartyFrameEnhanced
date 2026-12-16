# Test and sim mode re-look, 2026-12-16: coverage

The matrix for what the release adds since `docs/test-sim/2026-12-14/02_COVERAGE.md` (the window fade, W1 to
W11 in `01_INVENTORY.md` §1.1), then the totals for the whole addon, then the standards check. The 2026-12-14
matrix's 46 rows are carried by reference, with the cells its Phase 2b moved (its `04_PLAN.md` *Finish*).

Marks: `U` the unlock preview draws it; `P` a one-shot preview; `K:<file>:<line>` only a headless case; `M:<ID>` a
smoke row; `—` not covered; `n/a` cannot apply. There is no test mode of its own (`T`) and no simulator (`S`).
"Instant" means the case runs under the kit's instant fades (kit revision 76), so it sees end states only.

## The window fade

| # | Row | Unlock preview R / F | Suite | Smoke R / F | Kind R / F |
|---|---|---|---|---|---|
| W1 | General > Window: three rows, dim, Defaults | n/a (a panel row, not drawn by the preview) | `K:test_fade:42,52,68` | `M:WIN-1` / `M:FOREVER-26` | n/a / n/a |
| W2 | the stand-in fades in on unlock | `U` / `U` | `K:test_fade:93` (direct `StandIn.Show`) | `M:WIN-2` / `M:FOREVER-26` | U / U |
| W3 | the stand-in fades out on lock, logically hidden at once | `U` / `U` | `K:test_fade:109` (direct `StandIn.Hide`) | `M:WIN-3` / `M:FOREVER-26` | U / U |
| W4 | a second toggle inside the fade reverses it | `U` / `U` | `K:test_fade:124` (direct calls, **not the lock verbs**) | `M:WIN-4` / `M:FOREVER-26` | U / U |
| W5 | off, and 0 s | `U` / `U` | `K:test_fade:141` | `M:WIN-5,6` / `M:FOREVER-26` | U / U |
| W6 | the library's windows (debug console, copy, perf panel) | n/a (live windows, open at any time; not preview data) | library suites | `M:WIN-7` / `M:FOREVER-26` | n/a / n/a |
| W7 | per profile, no reload | `U` / `U` | `K:test_fade:52` | `M:WIN-8` / — (FOREVER-26 runs WIN-1 to -7) | U / U |
| W8 | roster churn while the stand-in is up or fading (a raid) | `U` (in a raid) / `U` | **—** | **—** / **—** | U / U |
| W9 | join or leave while unlocked: the stand-in fades out or in, the map moves at once | `U` (with a party) / `U` | `K:test_preview_standin:133` **instant only** | `M:PREV-9` **signed before the fade** / — | U / U |
| W10 | combat while unlocked: re-lock, map cleared, the stand-in fades out in combat and is gone | n/a (combat ends the preview) | `K:test_preview:114` **instant only** | `M:COMBAT-3` **signed before the fade** / — | **—** / **—** |
| W11 | the placeholders appear at once while the stand-in fades (C8) | `U` / `U` | **—** | `M:WIN-2` / `M:FOREVER-26` | U / U |

W10 is marked `—`, not `K`: the only cases that reach it run with instant fades, so they cannot see a fade
that outlives the lock or a stand-in still mapped while it fades. That is 1.5's rule for a combat path
reached only by a case that cannot fail on it (testing-§12).

## Event-driven features with no scenario step

There is no simulator (a MAY, settled not adopted, LibKa0s#54), so no event-driven feature has a step. For
the new rows:

| Feature | Covered by | Why not a scenario |
|---|---|---|
| unlock and lock fade the stand-in (W2 to W5) | the unlock preview itself | no simulator; the preview is the feature |
| roster churn mid-fade (W8) | nothing yet: TS-1 adds the case | no simulator; a case is cheap and the look is "nothing happens" |
| join or leave mid-fade (W9) | the preview with a real party; TS-1 adds the live case, TS-3 the smoke row | no simulator |
| combat mid-preview with a live fade (W10) | TS-2 adds the live case and the smoke rows | no simulator, and a simulator refuses combat anyway |

## Totals

Rows are per client. "Seen before met" is `U` or `P`.

| | Retail, 2026-12-14 after | Retail, new rows | **Retail now** | Forever, 2026-12-14 after | Forever, new rows | **Forever now** |
|---|---|---|---|---|---|---|
| Rows | 46 | 11 | **57** | 46 | 11 | **57** |
| `U` (seen before met) | 25 | 8 | **33** | 22 | 8 | **30** |
| `K` or `M` only | 13 | 0 | **13** | 9 | 0 | **9** |
| `—` (nothing) | 1 (Y3) | 1 (W10) | **2** | 1 (Y3) | 1 (W10) | **2** |
| `n/a` | 7 | 2 | **9** | 14 | 2 | **16** |

Depth gaps inside `U` rows (no case or no current smoke row): W4's verb route, W8, W9, W11.

## Standards check

Cited against the fetched v2.134.0. Each rule compliant unless stated.

| Rule | Where | Verdict |
|---|---|---|
| preview-mode, test-mode bullet, *Exception* (unlocking is the preview, no Test mode row, no `test` verb, lock verbs take no state; anti-pattern #80) | `modules/Preview.lua`, `settings/Slash.lua`, `tests/test_preview.lua:68`, `tests/test_preview_standin.lua:304` | compliant, unchanged |
| preview-mode, *Placement outranks a visibility rule out of combat* | as on 2026-12-14 | compliant, unchanged |
| preview-mode, *A display fades in and out* (MUST from the re-vendor of v1.134.0); standalone-windows, *Fading in and out*: what fades, what does not (C8), through the library's fader, every show through it, a toggle reads the logical state | the stand-in routed (`modules/StandIn.lua:294-302`); the per-cast bars, the state-driven secure buttons and the containers left out under the standard's own "frames toggled per update tick" and secure-frame bullets, recorded in `docs/ARCHITECTURE.md` -> `## Window fade`; `Preview.lua:195`'s re-dress reads `StandIn.IsShown` (logical) | compliant |
| standalone-windows, *Fading in and out*, *A display with an opacity setting states its resting alpha* | the stand-in has no opacity setting of its own (*Master opacity* scales the elements, not the stand-in) | not applicable |
| standalone-windows, *Fading in and out*, *Testing* (SHOULD: each routed toggle carries one live case that presses it twice inside a fade-out) | `tests/test_fade.lua:124` presses `StandIn.Show`/`Hide`, not the toggle (`/pfe lock`, *Lock frame*, the launcher's *Locked*) | **partial: the toggle itself has no live case. TS-1** |
| options-ui-§24 (the Window tab: composed rows, after All elements and before Skin, the library's words) | `settings/General.lua:302-317`, `tests/test_fade.lua:68` | compliant |
| options-ui-§24, *Registered with the fader* ("calls `W.RegisterFade(addonName, source)` in `OnInitialize`") | `core/FadeSetup.lua:36-39` registers at **file load**, a function source read at every show and hide | **a timing difference, not in `## Documented deviations`.** Behaviorally equivalent (the getter answers nil before `NS:InitDB` and the library falls back to defaults that are this addon's). Not a preview or sim surface: reported as side finding 1 in `03_FIX_LIST.md` |
| anti-pattern #134 | no hand-rolled fade, no bare Show of the routed stand-in (every show goes through `StandIn.Show`), no secure frame faded out | compliant |
| preview-mode, *Sample characters* (rules 1 to 6, anti-pattern #128) | unchanged since 2026-12-14; library rows only | compliant |
| preview-mode, *Kept current at every release*: Coverage | the fade is drawn by the unlock itself; W10 not reached live and not asserted (TS-2) | **gap: W10** |
| preview-mode, *Kept current*: Currency | no new id in preview data | compliant |
| preview-mode, *Kept current*: Fidelity | every 2026-12-14 data set still read (01 §1.1, fidelity re-check); no removed option | compliant |
| clients-§6 (every check names its client; dual-client suites) | WIN-1 to -8 Retail, FOREVER-26 Forever; suites run under both profiles | compliant; the new rows TS-2 and TS-3 owe name both clients |
| testing-§5 (inventory and badge) | `docs/test-cases.md` and the README badge at 781 | current; moves with TS-1 and TS-2 |
| testing-§12 (a test that cannot fail) | the instant-fade preview cases cannot see a fade outliving the lock | the reason W9 and W10 are depth gaps; TS-1 and TS-2 add live cases |
| documentation (where the preview is described) | `docs/scope.md` *Unlocked* paragraph silent on the fade | **gap: TS-4** |
| *The in-game simulator* (MAY) and the host contract H1 to H10 | none | not applicable (LibKa0s#54) |
