# Analysis — 20261210-233859

- **Addon:** PartyFrameEnhanced 1.2.0 → 2.0.0 (release run)
- **Verdict:** green
- **Commit:** edb0b11 (feat/2026-12-10-release-2.0.0)
- **Previous run:** 20261209-183515

## Headline

This is the release run for 2.0.0 (`release` is `2.0.0` in [`manifest.json`](manifest.json)), and all six
release gates passed on a clean tree: lint 0/0 over 94 files, 721 of 722 cases passed with 1 skip and 0
failures, 11 perf scenarios, no function above CCN 15, `blindFiles` 0 and `crashedFiles` 0. The addon is
`Retail · Forever`, so the headless suite also ran under `KA0S_KIT_CLIENT=forever`: 721 passed, 0 failed,
1 skipped, 722 total. That run wrote no bundle, so the figure comes from its console output, not from a
file here. Since the previous run the suite grew by one case and the complexity averages held. Nothing
here needs action.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261209-183515 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 94 files | [`lint.txt`](lint.txt) | unchanged |
| tests | pass | 721 passed, 1 skipped, 0 failed, 722 total (Retail); Forever profile 721 passed, 1 skipped, 0 failed, 722 total (console, no bundle) | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | total 721 → 722 (+1); skip count unchanged at 1 |
| perf | pass | 11 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | scenario set unchanged; api/iter and bytes/iter unchanged |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | NLOC +17, functions +1; averages unchanged |

**Complexity is reported in full**, because a single figure cannot be compared across a change in
size. Every value comes from [`manifest.json`](manifest.json)'s `suites.complexity` and the footer of
[`complexity.txt`](complexity.txt):

| Metric | Value |
|---|---|
| Total NLOC | 17034 |
| Functions | 2410 |
| Avg NLOC / function | 6.5 |
| Avg CCN | 2.1 |
| Max CCN | 14 |
| Avg tokens / function | 51.6 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 0 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Complexity is sighted (`blindFiles` 0) and fully measured (`crashedFiles` 0).

The single `tests` skip is not a pass, and it is not a failure. It is
`diagnostics contract: an addon that opts out lands the report and leaves logging off`
([`tests.txt`](tests.txt), line 691). The kit skips it because this addon keeps the default
(`Kit.diagnostics.enablesLogging` is not false), and the case before it holds that contract. The same
skip appeared in the previous run, so it is a pre-existing condition, not a regression.

## What moved

- **lint**: 94 files, 0 warnings / 0 errors, the same as the previous run.
- **tests**: 721 → 722 total and 720 → 721 passed. Skipped stayed at 1 and failed stayed at 0. The new
  case is in `tests/test_skin_picker.lua`, added with the LibKa0s v1.131.0 re-vendor in the range
  13551ac..edb0b11 (14 commits). [`test-cases.md`](test-cases.md) is the authority on which cases exist.
- **perf**: the same 11 scenarios. Every scenario kept its api/iter and bytes/iter figures
  ([`perf.txt`](perf.txt)). The ms/iter timings rose across the board (for example `castStartStop`
  0.06560 → 0.10075); this run queued behind other bounded runs on a busy machine, and `perf.txt` says
  timings are for orientation only, so they are not read as a regression.
- **complexity**: NLOC 17017 → 17034 and functions 2409 → 2410. Avg NLOC (6.5), avg CCN (2.1), avg
  tokens (51.6) and max CCN (14) did not move. Warnings, band files, over-cap files, blind files and
  crashed files all stayed at 0.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|

None.

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-10, by `/dev-copilot:bump-version` (owner answer given in conversation)
- **Files reviewed:**
  - Test-mode data: `modules/Preview.lua`, `core/SkinSetup.lua`, `modules/CastBars.lua`,
    `modules/PetFrames.lua`, `modules/TargetFrames.lua`
  - Simulator (`LibStub("LibKa0s-Sim-1.0"` consumers): `modules/TargetFrames.lua`, `tests/test_compat.lua`,
    `tests/test_sample_names.lua`, `tests/test_skin_flip.lua`, `tests/test_standin.lua`,
    `tests/test_targetframes.lua`
  - Suites: `tests/test_class_color_preview.lua`, `tests/test_preview.lua`,
    `tests/test_preview_standin.lua`, `tests/test_sample_names.lua`
- **Commits since the previous release touching them:** 52 since `1.2.0-release` (against 70 that
  touched `core/`, `modules/` or `settings/`).
- **Note:** refreshed by the 2026-12-09 test-sim pass, `docs/test-sim/2026-12-09/`. Its fix commits that
  touched the files above: `daf3e7c` (TS-1, each cast state on its own preview bar), `f76cdc5` (TS-2, each
  target reaction on its own preview frame), `4d13449` (TS-3, the sample hunter on party4's target
  placeholder), `d1c3b5c` (TS-5, the pet placeholder and preview skulls pinned) and `6057b1f` (TS-7, the
  combat paths driven on the kit's secret simulator). TS-6 and TS-8 (`7c8e9bb`) touched only docs. TS-4
  (party2 to party4 stand-ins) was deferred by that pass.

## Actions

None.
