# Test and sim mode re-look, 2026-12-26: inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.37.0, the installed plugin), run on branch
`feat/2026-12-26-release` at `b6a2890`, read-only on addon code. The owner asked on 2026-12-26 to
"regenerate test/sim mode data for all addons in the roster" ahead of a release of every addon.

**Scope.** What changed since the last deep re-look (`docs/test-sim/2026-12-16/`, executed 2026-12-17 as
TS2-1 to TS2-4) and the 2.1.0 release answer (`docs/automated-tests/20261217-224021/ANALYSIS.md`,
**Refreshed**): every commit from `14f2917` (2026-12-17) to `HEAD` touching `core/`, `modules/`,
`settings/`, `defaults/` or `locales/`, plus anything earlier bundles left open. The whole-addon
inventory and the standards check are re-checked for fidelity and carried by reference from the
2026-12-09, 2026-12-14 and 2026-12-16 bundles.

## Inputs

| Input | Value |
|---|---|
| Standard | **v2.142.0** (2026-12-26). The sibling `../WowAddonStandards` checkout is clean and its HEAD (`10ff37b`) equals `git ls-remote origin master`, so it stood in for the fetch. Section files found through the Sections list. Read whole: preview-mode. `preview-mode.md` has changed since v2.134.0 only by the Search Master rename (`b72fee3`), so no rule this addon is graded on moved. |
| Vendored LibKa0s | **v1.142.0** (root `CLAUDE.md` provenance line). `libs/LibKa0s/Sim.lua` minor 9 (unchanged since 2026-12-17); Sim document at the tag: `docs/api/Sim/version-9.3.13.8-docs.md`. Parts used: *Sample characters*. H1 to H10 bind nothing: no simulator. |
| Clients | `retail+forever` (`scripts/roster_clients.py PartyFrameEnhanced`). TOC `## Interface: 120107, 16001`, unchanged since `1ed390d` (2026-12-10), so the same patch the 2026-12-16 re-look graded. |
| Documented deviations | Unchanged in substance since 2026-12-16 (the `docs/ARCHITECTURE.md` diff since then adds module-map and timing prose, no deviation row). None allows a gap below. |
| Last release answer | `docs/automated-tests/20261217-224021/ANALYSIS.md`: **Refreshed** (2.1.0, 2026-12-17). |
| Last deep re-look | `docs/test-sim/2026-12-16/`: TS-1 to TS-4 landed (`565837e`, `9b6a87d`, `3b5ab78`, `0084ad6`); smoke WIN-9, WIN-10 and FOREVER-27 since owner-marked passed (2026-12-17). **TS-5 Deferred** (Y3: solo in attached mode the preview shows party1 only), carried below. |

## What changed since 2026-12-17

| Commit(s) | Change | Touches a preview surface? | Covered by |
|---|---|---|---|
| `b574d4d` X-1, `69d9170` LibKa0s#160 | kept tabs on General and the three feature pages; kept bodies survive a profile change and the banner's unit switch | no (settings canvas) | PANEL-17, PANEL-19, PANEL-20, FOREVER-28/29 |
| `9f8707b` GC, `c467c51` X-8 | the lock (`setPreview`, `runLock`, `AcceptLock`, the skin picker's `setLocked`) re-reads an open panel's values in place (`NS.RefreshOptionsValues`) instead of rebuilding it; picker warm and font preload in idle time | **yes, the unlock route** (`modules/Preview.lua:104-124`, `settings/Slash.lua:128-133`, `core/SkinSetup.lua:253-258`) | `tests/test_skin_picker.lua:465`, `tests/test_frame_budgets.lua:351`, PANEL-18, SKIN-46 |
| `ef8cd6f` MEASURE | `setPreview` opens a `[TIMING]` transition timer (`unlock`/`lock`), marks stand-in, visibility, panel | debug output only | `tests/test_frame_budgets.lua:32`, DIAG-20 |
| `947ec30` | the cast bar's spell icon cropped 0.08 a side through `NS.CropIcon` (`modules/Element.lua:54-58`), which the preview's cast-bar placeholder uses too (same builder, `PREVIEW_ICON` 135907) | **yes, the placeholder's icon** | `tests/test_coresetup.lua:55-85`, SKIN-47, FOREVER-29 |
| `c206366` REL-FIX | `Compat.KnownSpell` split (`highestRank`), no behavior change | the *Own range check* preview reads it | the Own range check cases (TS-5 of 2026-12-14) unchanged and green |
| `PartyFrameEnhanced.lua` stand-down | the debug console's long-frame watch off while stood down | no | DebugLog suites |
| re-vendors v1.137.0 to v1.142.0 | library windows (titles, fold, steps) | no addon preview surface | revendor bundles |
| SD-FIN-10, README Usage, REL | docs only | no | — |

## 1.1 What the addon draws

Unchanged surface list: `docs/test-sim/2026-12-09/01_INVENTORY.md` §1.1, the 2026-12-14 batch rows and
the 2026-12-16 fade rows W1 to W11. New player-visible rows since:

| # | Feature or state | What the player sees | Source |
|---|---|---|---|
| N1 | Unlock or lock with a settings page open | the *Lock frame* box re-ticks in place; the page is not rebuilt, kept tabs stay kept | `modules/Preview.lua:117-121` |
| N2 | The placeholder cast icon's crop | the preview cast bar's question-mark icon cropped 0.08 a side, with the skin's HUD icon edge | `modules/Element.lua:54-58`, `modules/CastBars.lua:57` |
| N3 | `[TIMING] unlock` / `lock` lines | in `/pfe debug`, one line a preview toggle | `modules/Preview.lua:107-123` |

**Event-driven features (new):** none. N1 rides the existing lock routes (verb, box, launcher, picker,
combat re-lock); N3 is a debug line.

**Fidelity re-check.** Every data set of the earlier bundles still feeds a renderer that reads it:
`PREVIEW_STAGES` and `PREVIEW_ICON` (`modules/CastBars.lua`), `previewTarget`
(`modules/TargetFrames.lua:130-131`), `TargetOfTarget.PaintPreview` (`modules/TargetOfTarget.lua:91`),
`RangeFade`'s `previewAlpha`, `Providers`' `fillStandIn`, the stand-in's name
(`modules/StandIn.lua:47-50`, `Sim.SampleYouAs`). No option a data set sets was removed (no schema
path left `defaults/` since 2026-12-17). No control a step drives (there are no steps).

## 1.2 Inventory of test and sim data

Both discovery commands from the spec were run over tracked files outside `libs/`, `tests/_kit/` and
`docs/`. Name and code hits are those of 2026-12-16; nothing new (no `TestStrip`, `NewSeam`, `RunVerb`,
`SampleCrowd`).

- **A. Test mode.** None, by preview-mode's *Exception*: unlocking is the preview, *Lock frame* its
  switch, no held state words (MUST NOT, anti-pattern #80).
- **B. The unlock preview.** The data sets of 2026-12-14 §B and the 2026-12-16 fade row, unchanged in
  content. The only change is what the lock does to an open panel (N1) and the icon crop (N2).
- **C. The simulator.** None (a MAY, settled not adopted, LibKa0s#54).
- **D. One-shot previews.** The skin picker's preview unlocks (`core/SkinSetup.lua`); its `setLocked`
  now re-reads values in place (N1).
- **E. Sample people.** Unchanged: `Sim.Sample()[1]` (cast target and target frame), `Sim.Sample()[2]`
  (target of target), `Sim.SampleYouAs` (the stand-in). Library data only; no person literal in shipped
  code (`tests/test_sample_names.lua` holds it); no real realm.
- **F. Suites (new or touched since 2026-12-17).** `tests/test_skin_picker.lua:465` (the picker's lock
  calls `RefreshOptionsValues`, never the structural refresh; red if it rebuilt);
  `tests/test_coresetup.lua:55-85` (the crop, and the spell icon through `NS.CropIcon`; red under a
  hand constant); `tests/test_frame_budgets.lua:32,351` (timers and idle warm). The 2026-12-16
  `tests/test_fade.lua` live-route cases unchanged.
- **G. Smoke rows.** PANEL-17 to PANEL-20, SKIN-46, SKIN-47, DIAG-20, DIAG-21, FOREVER-28, FOREVER-29:
  owner reported pass (2026-12-25). WIN-9, WIN-10, FOREVER-27 (2026-12-16 bundle): pass (owner-marked
  2026-12-17).
- **H. Docs.** `docs/scope.md` *Unlocked* paragraph (fade sentence from TS-4), `docs/testing.md`,
  `docs/smoke-tests.md` index (PANEL 1-20, SKIN 1-47, FOREVER 1-29). Current.

## 1.4 The client split

| Item | Retail | Forever |
|---|---|---|
| N1, the lock with a page open | PANEL-18 | FOREVER-28 |
| N2, the icon crop | SKIN-47 | FOREVER-29 |
| N3, the timer line | DIAG-20 | FOREVER-28 |
| Earlier rows | as 2026-12-16 | as 2026-12-16 |

**Currency.** No new id in preview data. `PREVIEW_ICON` 135907 is a FileDataID (the question mark),
present on both clients. The *Own range check* spell lists are unchanged since 2026-12-14, and the
Interface numbers are unchanged since the 2026-12-16 re-look. No season content in the preview.

## 1.5 Secret values and combat

Unchanged since 2026-12-16. The unlock preview ends at combat start (W10 now pinned live by TS-2 of
2026-12-16) and there is no simulator. N1 to N3 add no combat read: `RefreshOptionsValues` runs inside
`setPreview`, which `onCombat` reaches at `PLAYER_REGEN_DISABLED`; the settings canvas is insecure.
`highestRank` keeps its `Compat.IsSecret` guards on name and id.

## 1.7 The baseline

Run once on `b6a2890`, output to the session scratchpad:

| Gate | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 101 files |
| `ka0s-bounded lua tests/run.lua` (Retail) | 807 passed, 0 failed, 1 skipped (808) |
| `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` | 807 passed, 0 failed, 1 skipped (808) |

The skip is the kit's diagnostics-contract opt-out case, as before. Green.
