# Analysis — 20261217-224021

- **Addon:** PartyFrameEnhanced 2.0.0 → 2.1.0 (release run)
- **Verdict:** green
- **Commit:** c206366 (feat/2026-12-17-release-2.1.0)
- **Previous run:** 20261210-233859 (the 2.0.0 release run)

## Headline

This is the release run for 2.1.0 (`release` is `2.1.0` in [`manifest.json`](manifest.json)), and all six
release gates passed on a clean tree: lint 0/0 over 100 files, 787 of 788 cases passed with 1 skip and 0
failures, 13 perf scenarios with every ceiling held, no function above CCN 15, `blindFiles` 0 and
`crashedFiles` 0. The addon is `Retail · Forever`, so the headless suite also ran under
`KA0S_KIT_CLIENT=forever` and passed: 787 passed, 0 failed, 1 skipped, 788 total. That run wrote no bundle,
so the figure comes from its console output, not from a file here.

It is the second gate run for this release. The first, on 2026-12-17 (run `20261217-214717` at
`4a514a8`), was refused on complexity: `Compat.KnownSpell` in `core/Compat.lua` measured CCN 16. The record
of that run is in Ka0sAddonsCommonTasks `docs/2026-12-17-RELEASE_2_1_0/inputs/gate-run-1-refused/PartyFrameEnhanced/`.
One commit cleared it: `c206366` (REL-FIX, the highest-rank lookup moved into a local `highestRank(id)`,
CCN 13, leaving `Compat.KnownSpell` at CCN 4; the result is unchanged). This bundle is the run on that
commit.

Since the 2.0.0 release run the addon grew by 2166 NLOC, 66 test cases and two perf scenarios, from the
2026-12-13 issue batch (stage marks, cast target, Own range check, per-unit style, target of target, the
player row on PlayerFrame), the window fade and two test/sim passes. One figure is worth a look:
`settingsDrag` bytes/iter doubled (below). It carries no ceiling, so it gates nothing.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261210-233859 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 100 files | [`lint.txt`](lint.txt) | files 94 → 100 |
| tests | pass | 787 passed, 1 skipped, 0 failed, 788 total (Retail); Forever profile 787 passed, 1 skipped, 0 failed, 788 total (console, no bundle) | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | total 722 → 788 (+66); skip count unchanged at 1 |
| perf | pass | 13 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | +2 scenarios; `settingsDrag` bytes/iter 925.8 → 1885.8; every other api/iter and bytes/iter unchanged |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | NLOC +2166, functions +274; max CCN 14 → 15 |

**Complexity is reported in full**, because a single figure cannot be compared across a change in
size. Every value comes from [`manifest.json`](manifest.json)'s `suites.complexity` and the footer of
[`complexity.txt`](complexity.txt):

| Metric | Value |
|---|---|
| Total NLOC | 19200 |
| Functions | 2684 |
| Avg NLOC / function | 6.6 |
| Avg CCN | 2.1 |
| Max CCN | 15 |
| Avg tokens / function | 52.6 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 0 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Complexity is sighted (`blindFiles` 0) and fully measured (`crashedFiles` 0).

The single `tests` skip is not a pass, and it is not a failure. It is
`diagnostics contract: an addon that opts out lands the report and leaves logging off`
([`tests.txt`](tests.txt), line 757). The kit skips it because this addon keeps the default
(`Kit.diagnostics.enablesLogging` is not false), and the case before it holds that contract. The same
skip appeared in the previous run, so it is a pre-existing condition, not a regression.

## What moved

The range is `edb0b11..c206366`: 52 commits, 67 with merges.

- **lint**: 94 → 100 files, 0 warnings / 0 errors as before. The new files include
  `core/UnitStyle.lua`, `core/FadeSetup.lua`, `modules/TargetOfTarget.lua` (renamed from
  `TargetAuras.lua`) and new suites such as `tests/test_fade.lua` and `tests/test_unitstyle.lua`.
- **tests**: 722 → 788 total and 721 → 787 passed. Skipped stayed at 1 and failed stayed at 0. The cases
  came with PFE-4, PFE-5, PFE-6, PFE-7/7b, PFE-8, PFE-13, PFE-16, the window fade (FF-2) and the two
  test/sim passes (TS-1 to TS-7, then TS2-1 to TS2-4). [`test-cases.md`](test-cases.md) is the authority
  on which cases exist.
- **perf**: two new scenarios, `ownTickUnchanged` and `ownTickMoving`, from PFE-13's Own range check
  ticker; both at 0.0 bytes/iter, under their ceiling of 24. The other eleven kept their api/iter
  figures and, apart from `settingsDrag`, their bytes/iter. `settingsDrag` went from 925.8 to 1885.8
  bytes/iter. `tests/perf.lua` reports that scenario without a ceiling on purpose, since it only runs
  while a player drags a control. The settings read and write path changed in this range (PFE-5 routes
  every descriptor get and set through `UnitStyle.EditingFor`, and FF-2 added the Window tab), but the
  rise was not bisected to a commit. The ms/iter timings fell for most scenarios (`castStartStop`
  0.10075 → 0.05972); the previous run queued behind other bounded runs, and `perf.txt` says timings are
  for orientation only.
- **complexity**: NLOC 17034 → 19200 and functions 2410 → 2684. Avg NLOC 6.5 → 6.6, avg tokens 51.6 →
  52.6, avg CCN unchanged at 2.1. Max CCN rose from 14 to 15: `syncEvents` in `modules/RangeFade.lua`
  (PFE-13) sits at the limit, which passes. Warnings, band files, over-cap files, blind files and crashed
  files all stayed at 0.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|

None.

`syncEvents` (CCN 15, `modules/RangeFade.lua:419`) is not on the list because it does not exceed the
limit, but any branch added to it will refuse the next release.

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-17, by `/dev-copilot:bump-version` (owner answer given in conversation, for all 21
  addons)
- **Files reviewed:**
  - Test-mode data: `modules/Preview.lua`, `core/SkinSetup.lua`, `modules/CastBars.lua`,
    `modules/PetFrames.lua`, `modules/RangeFade.lua`, `modules/TargetFrames.lua`
  - Simulator (`LibStub("LibKa0s-Sim-1.0"` consumers): `modules/CastBars.lua`, `modules/StandIn.lua`,
    `modules/TargetFrames.lua`, `modules/TargetOfTarget.lua`, `tests/test_castbars.lua`,
    `tests/test_compat.lua`, `tests/test_sample_names.lua`, `tests/test_skin_flip.lua`,
    `tests/test_standin.lua`, `tests/test_targetframes.lua`
  - Suites: `tests/test_class_color_preview.lua`, `tests/test_preview.lua`,
    `tests/test_preview_standin.lua`, `tests/test_sample_names.lua`
  - Dropped from the name match: `media/screenshots/showcase/social-preview.png` (an image, not data).
- **Commits since `2.0.0-release` touching them:** 14 (against 16 that touched `core/`, `modules/` or
  `settings/`), no merges counted.
- **Note:** refreshed by two test/sim passes. The 2026-12-14 pass (`docs/test-sim/2026-12-14/`, TS-1 to
  TS-7) put the 2026-12-13 batch into the preview: party4 out of range under Own range check (`97ba242`),
  your row on PlayerFrame solo on the classic look (`e737b4d`), the stage marks and the preview fallbacks
  (`4518ffa`). The TS2 pass of the 2026-12-16 pre-release run (`docs/test-sim/2026-12-16/`) re-looked the
  window fade: `a48eacb` (TS2-0, the re-look), `565837e` (TS2-1, live-fade cases through the preview's
  routes), `9b6a87d` (TS2-2, combat while unlocked with a live fade), `3b5ab78` (TS2-3, smoke WIN-10),
  `0084ad6` and `67abaeb` (TS2-4, docs and ledger). The TS2 commits touched `tests/test_fade.lua` and docs,
  not the files above. TS-5 of that pass (stand-ins for party2 to party4) stays deferred.

## Showcase

Showcase: captured at 04e8296 (2026-12-13), 16 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

None for the release. Two things to watch: `syncEvents` at CCN 15, and the `settingsDrag` allocation
rise if a ceiling is ever set for it.
