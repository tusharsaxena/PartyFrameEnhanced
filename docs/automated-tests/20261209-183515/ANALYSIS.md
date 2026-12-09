# Analysis — 20261209-183515

- **Addon:** PartyFrameEnhanced 1.2.0
- **Verdict:** green
- **Commit:** 13551ac (feat/2026-12-09-addon-polish)
- **Previous run:** 20261104-042115

## Headline

All four suites passed on a clean tree ([`manifest.json`](manifest.json)): lint 0/0 over 94 files,
720 of 721 cases passed with 1 skip and 0 failures, 11 perf scenarios, and no function above CCN 15.
The addon is `Retail · Forever`, so the headless suite also ran under `KA0S_KIT_CLIENT=forever`. That run
also reported 720 passed, 0 failed, 1 skipped, 721 total. It wrote no bundle, so the figure comes from its
console output, not from a file here. Since the previous run the suite grew by 73 cases and perf gained
one scenario (`restackUnchanged`). The complexity averages held. Nothing here needs action.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261104-042115 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 94 files | [`lint.txt`](lint.txt) | files 92 → 94; still 0/0 |
| tests | pass | 720 passed, 1 skipped, 0 failed, 721 total (Retail); Forever profile 720 passed, 1 skipped, 0 failed, 721 total (console, no bundle) | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | total 648 → 721 (+73); skip count unchanged at 1 |
| perf | pass | 11 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | 10 → 11 (`restackUnchanged` added) |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | NLOC and function count grew; averages unchanged |

**Complexity is reported in full**, because a single figure cannot be compared across a change in
size. Every value comes from [`manifest.json`](manifest.json)'s `suites.complexity` and the footer of
[`complexity.txt`](complexity.txt):

| Metric | Value |
|---|---|
| Total NLOC | 17017 |
| Functions | 2409 |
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
([`tests.txt`](tests.txt), line 690). The kit skips it because this addon keeps the default
(`Kit.diagnostics.enablesLogging` is not false), and the case before it holds that contract. The
same skip appeared in the previous run, so it is a pre-existing condition, not a regression.

## What moved

- **lint**: 92 → 94 files checked, still 0 warnings / 0 errors. The two new files are suites
  added in the range (`tests/test_class_color_preview.lua`, `tests/test_sample_names.lua`).
- **tests**: 648 → 721 total and 647 → 720 passed. Skipped stayed at 1 and failed stayed at 0. The
  range a9b2e43..13551ac is 113 commits, covering the test-sim (TS), revendor (RV), settings-rework (SR)
  and log (LG) work, so the suite grew along with the addon. [`test-cases.md`](test-cases.md) is the
  authority on which cases exist.
- **perf**: 10 → 11 scenarios. `restackUnchanged` is new
  ([`perf.txt`](perf.txt)): 0.0 api/iter, 0.0 SetPoint calls/iter, 0.1 bytes/iter. The ten older
  scenarios kept the same api/iter and SetPoint figures as the previous run. The timings moved, and
  `perf.txt` itself says those are for orientation only, so they are not read as a regression.
- **complexity**: NLOC 15614 → 17017 and functions 2188 → 2409. Avg NLOC (6.5), avg CCN (2.1), avg
  tokens (51.6) and max CCN (14) did not move. The addon grew without getting denser.
  Warnings, band files, over-cap files, blind files and crashed files all stayed at 0.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|

None.

## Actions

None. This is not a release run (`release` is null in [`manifest.json`](manifest.json)), so it
omits the `## Preview and simulation data` section (automated-tests-§5, preview-mode, *Kept current
at every release*). The preview and simulator re-look is due at the next version bump, when
`/dev-copilot:bump-version` asks for it.
