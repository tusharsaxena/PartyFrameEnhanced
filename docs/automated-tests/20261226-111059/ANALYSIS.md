# Analysis — 20261226-111059

- **Addon:** PartyFrameEnhanced 2.1.0 → 2.1.1 (release run)
- **Verdict:** green
- **Commit:** 5689d42 (master)
- **Previous run:** 20261217-224021 (the 2.1.0 release run)

## Headline

This is the release run for 2.1.1 (`release` is `2.1.1` in [`manifest.json`](manifest.json)), and all six
release gates passed on a clean tree: lint 0/0 over 101 files, 807 of 808 cases passed with 1 skip and 0
failures, 13 perf scenarios plus 55 of 55 frame-budget checks within budget, no function above CCN 15,
`blindFiles` 0 and `crashedFiles` 0. The addon is `Retail · Forever`, so the headless suite also ran under
`KA0S_KIT_CLIENT=forever` and passed: 807 passed, 0 failed, 1 skipped, 808 total. That run wrote no bundle,
so the figure comes from its console output, not from a file here.

The range since 2.1.0 is a performance and library pass: kept settings tabs, in-place refresh on lock, the
skin picker's warm-up in idle time, open timers, the icon crop through the library and six LibKa0s
re-vendors (v1.137.0 to v1.142.0). Nothing in it is a hot-path change (the pre-release record's B11).

## Suites

| Suite | Status | Result | Artifact | Moved since 20261217-224021 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 101 files | [`lint.txt`](lint.txt) | files 100 → 101 |
| tests | pass | 807 passed, 1 skipped, 0 failed, 808 total (Retail); Forever profile 807 passed, 1 skipped, 0 failed, 808 total (console, no bundle) | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | total 788 → 808 (+20); skip count unchanged at 1 |
| perf | pass | 13 scenarios; frame budgets 55 of 55 within | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | frame budgets new to the bundle (`tests/test_frame_budgets.lua`, 5c79f33); every scenario's api/iter and bytes/iter unchanged |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | NLOC +655, functions +133; max CCN unchanged at 15 |

| Metric | Value |
|---|---|
| Total NLOC | 19855 |
| Functions | 2817 |
| Avg NLOC / function | 6.5 |
| Avg CCN | 2.1 |
| Max CCN | 15 |
| Avg tokens / function | 51.6 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt`) | 0.00 |
| Files in the 1000–1500 band | 0 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Complexity is sighted (`blindFiles` 0) and fully measured (`crashedFiles` 0).

The single `tests` skip is the same diagnostics-contract case as in the previous run (the addon keeps the
default `Kit.diagnostics.enablesLogging`), a pre-existing condition, not a regression.

## What moved

The range is `c206366..5689d42`.

- **lint**: 100 → 101 files, 0 warnings / 0 errors as before.
- **tests**: 788 → 808 total, 787 → 807 passed. The new cases came with the frame-budget suite (5c79f33,
  dbb3d86), kept tabs (b574d4d), the in-place lock refresh (9f8707b), the idle warm-up (c467c51), the icon
  crop seam (947ec30) and the kept-tab refresh on a profile change (69d9170).
- **perf**: the thirteen scenarios kept their api/iter and bytes/iter figures, `settingsDrag` included
  (1885.8). The ms/iter timings moved both ways by small amounts; `perf.txt` says they are for orientation
  only. The 55 frame-budget checks are new in this bundle and all within budget.
- **complexity**: NLOC 19200 → 19855 and functions 2684 → 2817. Avg NLOC 6.6 → 6.5, avg tokens 52.6 →
  51.6, avg CCN unchanged at 2.1, max CCN unchanged at 15. Warnings, band files, over-cap files, blind
  files and crashed files all stayed at 0.

## Complexity watch list

### Functions `lizard` warned on

None.

### Files by `layout-§1` band

None.

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2026-12-26, by `/dev-copilot:bump-version` (the owner delegated the answer to the lead, who
  recorded Current from the re-look bundle)
- **Files reviewed:**
  - Test-mode data: `core/SkinSetup.lua`, `modules/CastBars.lua`, `modules/PetFrames.lua`,
    `modules/Preview.lua`, `modules/RangeFade.lua`, `modules/TargetFrames.lua`
  - Simulator (`LibStub("LibKa0s-Sim-1.0"` consumers): `modules/CastBars.lua`, `modules/StandIn.lua`,
    `modules/TargetFrames.lua`, `modules/TargetOfTarget.lua`, `tests/test_castbars.lua`,
    `tests/test_compat.lua`, `tests/test_sample_names.lua`, `tests/test_skin_flip.lua`,
    `tests/test_standin.lua`, `tests/test_targetframes.lua`
  - Suites: `tests/test_class_color_preview.lua`, `tests/test_preview.lua`,
    `tests/test_preview_standin.lua`, `tests/test_sample_names.lua`
  - Dropped from the name match: `media/screenshots/showcase/social-preview.png` (an image, not data).
- **Commits since `2.1.0-release` touching them:** 3 (dbb3d86, 9f8707b, ef8cd6f: refresh tiers and open
  timers, no data change), against 11 that touched `core/`, `modules/` or `settings/`.
- **Note:** the 2026-12-26 re-look (`docs/test-sim/2026-12-26/`, committed in 8e0427a) found no P1, P2 or
  P3 row and supports Current.

## Showcase

Showcase: captured at 04e8296 (2026-12-13), 28 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

None for the release. `syncEvents` (`modules/RangeFade.lua`) still sits at CCN 15, so any branch added to
it will refuse the next release.
