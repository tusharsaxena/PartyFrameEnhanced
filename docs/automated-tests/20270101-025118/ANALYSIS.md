# Analysis — 20270101-025118

- **Addon:** PartyFrameEnhanced 2.2.0 → 2.3.0 (release run)
- **Verdict:** green
- **Commit:** eaad03e (feat/2026-12-30-pre-release)
- **Previous run:** 20261226-134101 (the 2.2.0 release run)

## Headline

This is the release run for 2.3.0 (`release` is `2.3.0` in [`manifest.json`](manifest.json)), made before the
bump on a clean tree, so the manifest still names 2.2.0 as the addon's version. The release gate passed on
every row. The addon is `Retail · Forever`, so the headless suite also ran under `KA0S_KIT_CLIENT=forever`:
853 passed, 0 failed, 1 skipped, 854 total. That run wrote no bundle, so its figure comes from its console
output.

RELEASE GATE PASSED — 2.3.0

| Gate | Result | Detail |
|---|---|---|
| Lint | PASS | 0 warnings / 0 errors in 102 files |
| Tests | PASS | 0 failed of 854 (853 passed, 1 skipped) |
| Perf | PASS | 13 scenarios, budgets 55/55 |
| Complexity | PASS | ran; lizard 1.24.0 |
| CCN <= 15 | PASS | 0 functions over 15, max CCN 15 |
| Sighted | PASS | blindFiles 0, crashedFiles 0 |
| Forever tests | PASS | 0 failed of 854 (853 passed, 1 skipped) |

A trial of the same four suites and the Forever pass, on the same commit just before, was green too.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261226-134101 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 102 files | [`lint.txt`](lint.txt) | 101 → 102 files |
| tests | pass | 853 passed, 1 skipped, 0 failed, 854 total (Retail); the same on Forever (console, no bundle) | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 808 → 854 cases |
| perf | pass | 13 scenarios, budgets 55/55 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | same scenarios and checks; ceilings re-pinned, see below |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | grew with the addon, density flat |

| Metric | Value |
|---|---|
| Total NLOC | 21349 |
| Functions | 3032 |
| Avg NLOC / function | 6.5 |
| Avg CCN | 2.1 |
| Max CCN | 15 |
| Avg tokens / function | 52.1 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 0 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The one skipped case is the kit's diagnostics opt-out contract: this addon keeps the default
(`Kit.diagnostics.enablesLogging` is not false), so its report turns logging on and the case has nothing to
test. It skipped in the previous run for the same reason.

## What moved

The range is `52f26f5..eaad03e`: 72 commits without the merges.

- **lint**: one more file in scope, still 0/0.
- **tests**: 46 more cases, net. `test_debug_reasons.lua` is new with 23. The rest cover the free-placement
  stacks' settings mark, the two cast end times, *Marker size*, *Tool window scale*, the longer sample names,
  the reworded tooltips and the two settings that exist on Retail alone. One case went with the unused
  `NS.ResolvePath` and `NS.SetPath`.
- **perf**: `api/iter` and `bytes/iter` are the same in all 13 scenarios. Every `ms/iter` is lower than last
  time, which reads as a quieter machine and not as a gain. No budget check went over. The slowest check is
  `skinPickerFirstOpen`, at 2.938 ms of 100; the slowest against the 32 ms budget is `reportDiagnostics`, at
  2.143 ms.
  - Ceilings in `tests/perf.lua` were raised for rows that draw more, each with its reason in that file:
    `castBarsPageFirstOpen` (9 → 13 widgets, two more sliders), `generalTabWindow` (7 → 8 widgets, *Tool window
    scale*), the two Marker tabs (10 → 11 widgets, *Marker size*), and small byte or line raises on
    `debugConsoleReopen`, `castBarsTabGeneral`, `castBarsTabBarRevisit`, `petFramesTabBar`, `reportStatus`,
    `reportDiagnostics` and `reportList`.
  - The seven preview checks came down (`previewStart` 36193 → 15758 bytes). They used to be measured with
    logging left on by an earlier check, and now run with it off, as in the client. That is a corrected
    measurement, not a faster preview.
- **complexity**: 1494 more NLOC and 215 more functions. Avg NLOC (6.5), avg CCN (2.1) and max CCN (15) did
  not move, and avg tokens went from 51.6 to 52.1: the addon grew without getting denser.

Each budget check also holds deterministic counts (widgets, frames, API calls, bytes). The ms figures come from
headless mocks, which understate what a frame costs in the client.

## Complexity watch list

### Functions `lizard` warned on

None.

### Files by `layout-§1` band

None.

## Preview and simulation data

- **Answer:** Deferred
- **Asked:** 2027-01-01, by `/dev-copilot:wow-pre-release`. Read from `docs/test-sim/2026-12-31-3/`, the last of
  four looks made for this release (`2026-12-30`, `2026-12-31`, `2026-12-31-2`, `2026-12-31-3`).
- **Files reviewed:**
  - Preview data and drawing: `modules/CastBars.lua`, `modules/TargetFrames.lua`, `modules/TargetOfTarget.lua`,
    `modules/PetFrames.lua`, `modules/RangeFade.lua`, `modules/StandIn.lua`, `modules/Preview.lua`,
    `modules/Anchor.lua`, `modules/Element.lua`, `core/SkinSetup.lua`
  - Simulator scenarios: none; the addon ships no simulator
  - Suites: `tests/test_anchor.lua`, `tests/test_unitstyle.lua`, `tests/test_castbars.lua`,
    `tests/test_targetframes.lua`, `tests/test_petframes.lua`, `tests/test_rangefade.lua`,
    `tests/test_skin_picker.lua`, `tests/test_fade.lua`, `tests/test_preview.lua`,
    `tests/test_preview_standin.lua`, `tests/test_standin.lua`, `tests/test_sample_names.lua`,
    `tests/test_class_color_preview.lua`
- **Commits since `2.2.0-release` touching them:** 12
- **Note:** one P2 row was left for later, `SIM:2026-12-09:TS-4`: solo and attached, the preview shows party1
  only. The fix changes what the addon draws, and the owner answered `leave` on 2026-12-31, not in this release.
  *Free placement* shows all five solo. The row has no GitHub issue yet. No P1 is open. The last look's fix list
  suggests *Current* because that look changed nothing; the open P2 makes the answer *Deferred*. The rest was
  brought up to date in this release: longer sample names on party3 (24d5108), and the preview read again against
  the new settings (a976642).

## Actions

None for the release. `syncEvents` (`modules/RangeFade.lua:438`) is still the one function at CCN 15, so a branch
added to it would fail the next release gate.
