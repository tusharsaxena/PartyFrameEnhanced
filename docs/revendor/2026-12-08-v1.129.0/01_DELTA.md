Delta: LibKa0s v1.124.1 -> v1.129.0

Written before the copy, under Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/` (milestone M6, item RV-PartyFrameEnhanced; Steps 0-4 of `/dev-copilot:wow-revendor-libka0s`, non-interactive, the run lead deciding the candidates). Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.129.0 LibKa0s testkit tools` (tag object a47890cf, commit 1e8cca11, pushed: `git -C ../LibKa0s ls-remote --tags origin v1.129.0`).

## Step 0 pre-flight (this addon)

- Newest single-tag bundle `2026-12-02-v1.124.1` states base v1.124.0 (`head -1 docs/revendor/2026-12-02-v1.124.1/01_DELTA.md`); the provenance line before its re-vendor commit `3e4dca5` named v1.124.0. Verdict: ok.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` -> `42:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).`
- `git log -1 --format=%h -- libs/LibKa0s tests/_kit` -> `3e4dca5`; `git show 3e4dca5:CLAUDE.md` names v1.124.1. The two agree, and `git log 3e4dca5..HEAD -- CLAUDE.md` shows no roll since.
- The payload today matches the library at v1.124.1: `diff -rq --strip-trailing-cr` of `git -C ../LibKa0s archive v1.124.1 LibKa0s testkit` against `libs/LibKa0s` and `tests/_kit` shows only the pruned icons and the undeclared `media/sounds/callout` packs.
- Range: `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0` (69 commits; tags v1.125.0, v1.126.0, v1.127.0, v1.128.0, v1.129.0). `git -C ../LibKa0s diff --stat v1.124.1 v1.129.0 -- LibKa0s testkit tools`: 58 files, 4882 insertions and 610 deletions.

## 3b Actual version

`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+' libs/LibKa0s/*.lua` matches the v1.124.1 minors file for file. Line and bytes agree.

## 3c Per-file minors that moved (old = this addon, new = v1.129.0)

Command: the Step 3c loop over `git -C ../LibKa0s show v1.129.0:LibKa0s/LibKa0s.xml`.

```
Core.lua                   20 -> 21
CorePixel.lua              2 -> 3
TooltipBlock.lua           1 -> 2
Lifecycle.lua              3 -> 4
Bus.lua                    2 -> 3
Schema.lua                 3 -> 4
ForeverDB.lua              4 -> 6
Recipes.lua                (new) -> 2
RecipesForever.lua         (new) -> 1
GatherNodes.lua            (new) -> 1
Verdict.lua                3 -> 4
VerdictSettings.lua        2 -> 3
Toast.lua                  4 -> 5
Feed.lua                   4 -> 5
FeedModel.lua              6 -> 8
FeedRow.lua                5 -> 8
FeedRowFit.lua             2 -> 3
FeedPreview.lua            2 -> 3
CalloutSettings.lua        6 -> 7
Charts.lua                 3 -> 4
Skin.lua                   18 -> 19
SkinAce.lua                9 -> 10
Widgets.lua                31 -> 32
WidgetsDragHandle.lua      18 -> 19
WidgetsCopyWindow.lua      7 -> 8
WidgetsHeader.lua          3 -> 4
WidgetsDragPlace.lua       2 -> 3
Export.lua                 (new) -> 1
ExportWindow.lua           (new) -> 1
DebugLog.lua               23 -> 24
DebugLogDiagnostics.lua    15 -> 17
DebugLogGates.lua          1 -> 2
Slash.lua                  23 -> 24
Launcher.lua               11 -> 12
Options.lua                39 -> 40
OptionsWidgets.lua         46 -> 47
OptionsAppearance.lua      7 -> 8
OptionsSkinPickerQueue.lua 1 -> 2
OptionsMedia.lua           4 -> 5
OptionsIconChooser.lua     1 -> 2
IconBrowser.lua            3 -> 4
IconBrowserLease.lua       (new) -> 1
Perf.lua                   16 -> 17
Sim.lua                    6 -> 7
SimPanel.lua               11 -> 12
SimPanelRender.lua         4 -> 5
```

New files in the range (empty old column): `Recipes.lua`, `RecipesForever.lua`, `GatherNodes.lua` (v1.127.0, `LibKa0s-Recipes-1.0`), `Export.lua`, `ExportWindow.lua` (v1.129.0, `LibKa0s-Export-1.0`) and `IconBrowserLease.lua` (v1.129.0, the #128 peel of `IconBrowser.lua`). No file removed. No cross-major skew: the addon is behind on each moved file, never ahead, and the whole-folder copy closes it. This also settles PFE-15 (review F-008): LootHistory and TradeCraft's newer minors (DebugLogDiagnostics 16, Feed 5, ForeverDB 5, Recipes 1) no longer override this copy at runtime, because this copy is now the newest.

## 3d Both diffs (before the copy, against v1.129.0)

`diff -rq --strip-trailing-cr <scratch>/LibKa0s libs/LibKa0s`, `media/icons` lines aside: 49 lines, the moved files above plus the six new files as `Only in <tag>`; no `Only in libs/LibKa0s` line. `diff -rq --strip-trailing-cr <scratch>/testkit tests/_kit`: `README.md`, `framework.lua`, `mock_base.lua`, `mock_foreverdb.lua`, `mock_paint.lua` and `mock_record.lua` differ; `flush_notes.lua` and `mock_recipes.lua` are new.

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0"' core modules settings`: Bus (2 sites), Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf, Schema, Skin (2), Slash (2). Unchanged from v1.124.1. Majors in the payload with no lookup: Callout, Charts, Export, Feed, ForeverDB, Glow, IconBrowser, Item, Pool, Recipes, Role, Sim (looked up only by `tests/`, for the sample people), Toast, Tooltip, TooltipBlock, Verdict, WaypointArrow, Widgets. These feed Step 5 as class C.

## 3f Kit revision

`grep -n 'Kit.VERSION' <scratch>/testkit/framework.lua tests/_kit/framework.lua`: 72 at the tag, 68 here. Revisions 69 to 72 arrive together (71: `Kit.run{ afterSuite }`; 72: no top-level lint ignore, the cheaper `M.__fire`, `M.__hooks()` / `M.__fireHooks()`, `T.flushNotes`). Both payloads are copied whole, so the pairing rule holds by construction. `grep -rn 'KIT_VERSION\|MODULES\|MINOR' tests --include='*.lua' | grep -v _kit` finds no suite pinning a kit revision or a moved minor, so nothing re-pins.

## 3g Contract delta

Majors that moved and that this addon looks up: Core, Lifecycle, Bus, Schema, Skin, DebugLog, Slash, Launcher, Options, Perf. Read against the tag's CHANGELOG blocks v1.125.0 to v1.129.0 (`git -C ../LibKa0s show v1.129.0:CHANGELOG.md`): every entry under these majors says "What a consumer owes: nothing unless it opts in" (the pixel stop, place width, `gapBelow`, function tooltips, the public media picker, `O.SkinNoticeArm`, the perf-hold refusal, `unchangedSuffix`, `Skin.Escape`), and the P1 hygiene entries (LKA-7 to LKA-13) moved minors with no member, signature or floor change. One new instance member, `Sl:PerfHeldLine`, reaches a by-name Slash stub checked with `Kit.assertSurfaceParity`; that is checked by this addon's `tests/test_surface_parity.lua` at the gate. `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds no host attach site.

## Blockers

None found before the copy. Anything the gate turns up after the copy is fixed in the re-vendor commit and named in `05_SUMMARY.md`.

## 3h Unrecorded tags

The Step 3h listing (horizon 2026-09-23) prints nothing: v1.124.1, the last tag vendored, has its bundle `2026-12-02-v1.124.1`. No span bundle is owed.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` -> line 43, the next non-blank line under the provenance line: `chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high.` Kept as written; every name exists at the tag. The tag's `docs/releasing.md` table *Library-drawn icons are the host's to declare* is unchanged from v1.124.1, so no release in this range adds a library-drawn icon this addon owes. No `LibKa0s sounds:` line, so no sound pack ships (the prune's default). Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke INSTALL-4 is the backstop.

## 3j Whole-folder icon tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_optionssetup.lua:295` opens `info.tga`, which is declared. No blocker.

## After the copy (Step 4)

- `cp -r <scratch>/LibKa0s/. libs/LibKa0s/` and `cp -r <scratch>/testkit/. tests/_kit/`, then all four diffs of 3d: `diff -r --strip-trailing-cr` and `diff -r` are empty for both payloads, before the prune.
- Provenance line 42 rolled to v1.129.0; the declaration on line 43 kept. `lua <scratch>/tools/prune-icons.lua .` kept the 14 files under `media/icons` (the 12 declared marks, `CREDITS.txt`, `LICENSE-open-iconic.txt`) and removed every other icon file the tag ships (213 Open Iconic marks, the `phosphor/` and `game-icons/` folders) and all 362 files under `media/sounds/` (no sounds line). A second run removes nothing. Only Open Iconic ships, as before, so the README's `## Credits` is unchanged.
- No `Only in libs/LibKa0s` line, so nothing upstream removed survives here. `grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: nothing.
- The gate after the copy found three blockers of 3g's class in `tests/test_surface_parity.lua`, each a library member that arrived under a by-name stub check: `LibKa0s-Options-1.0`'s `SkinNoticeArm` and `LibKa0s-Slash-1.0`'s `Sl:PerfHeldLine` (both added to that suite's ignore lists with their reasons: no caller in the library-absent build), and the Skin facade's `Escape` (the two-table check ignores nothing, so the degraded facade in `core/SkinSetup.lua` gains `S.Escape`, held byte for byte to `lib.Escape` at Ka0s Default by a new case). Fixed in the re-vendor commit.
