# Analysis — 20261226-134101

- **Addon:** PartyFrameEnhanced 2.1.1 → 2.2.0 (release run)
- **Verdict:** green
- **Commit:** 52f26f5 (master)
- **Previous run:** 20261226-111059 (the 2.1.1 release run, earlier today)

## Headline

This is the release run for 2.2.0 (`release` is `2.2.0` in [`manifest.json`](manifest.json)). It
re-versions today's 2.1.1 release to 2.2.0 on the owner's ruling (2026-12-26) that every addon ships as
2.2.0; nothing was tagged at 2.1.1. All six release gates passed on a clean tree: lint 0/0 over 101 files,
807 of 808 cases passed with 1 skip and 0 failures, 13 perf scenarios plus 55 of 55 frame-budget checks
within budget, no function above CCN 15, `blindFiles` 0 and `crashedFiles` 0. The addon is
`Retail · Forever`, so the headless suite also ran under `KA0S_KIT_CLIENT=forever` and passed: 807 passed,
0 failed, 1 skipped, 808 total. That run wrote no bundle, so the figure comes from its console output.

The two commits since the previous run (36393cc Release 2.1.1, 52f26f5 the pre-release record) change
version strings, tests that quote the version, docs and record files only. No code path moved.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261226-111059 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 101 files | [`lint.txt`](lint.txt) | unchanged |
| tests | pass | 807 passed, 1 skipped, 0 failed, 808 total (Retail); Forever profile 807 passed, 1 skipped, 0 failed, 808 total (console, no bundle) | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | unchanged |
| perf | pass | 13 scenarios; frame budgets 55 of 55 within | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | every scenario's api/iter and bytes/iter unchanged; ms/iter timings moved by small amounts (orientation only) |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | unchanged |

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

The range is `5689d42..52f26f5`.

- **lint**: 101 files, 0 warnings / 0 errors, unchanged.
- **tests**: 808 total, 807 passed, unchanged. 36393cc moved the version the slash and env-setup tests
  quote from 2.1.0 to 2.1.1; the case count did not change.
- **perf**: the thirteen scenarios kept their api/iter and bytes/iter figures, `settingsDrag` included
  (1885.8). The ms/iter timings ran a little slower across the board on this run (for example
  `castStartStop` 0.062 → 0.096); they are for orientation only, and the 55 frame-budget checks all stayed
  within budget.
- **complexity**: identical to the previous run on every figure.

## Complexity watch list

### Functions `lizard` warned on

None.

### Files by `layout-§1` band

None.

## Preview and simulation data

- **Answer:** Current (carried from the 2.1.1 release run earlier today; nothing has changed since)
- **Asked:** 2026-12-26, by `/dev-copilot:bump-version` for 2.1.1 (the owner delegated the answer to the
  lead, who recorded Current from the re-look bundle); this 2.2.0 re-version reuses it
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
  timers, no data change); none since the 2.1.1 run.
- **Note:** the 2026-12-26 re-look (`docs/test-sim/2026-12-26/`, committed in 8e0427a) found no P1, P2 or
  P3 row and supports Current.

## Showcase

Showcase: captured at 04e8296 (2026-12-13), 28 UI commits since (no UI commit since the 2.1.1 run)

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

None for the release. `syncEvents` (`modules/RangeFade.lua`) still sits at CCN 15, so any branch added to
it will refuse the next release.
