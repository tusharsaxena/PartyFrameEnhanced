Delta: LibKa0s v1.135.0 -> v1.137.0

Recorded before the commit. The payload comes from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.137.0 LibKa0s testkit tools` (tag object 19be9735, commit 3a37d229). The tag is **local only** (`git -C ../LibKa0s ls-remote --tags origin v1.137.0` prints nothing); it is pushed at the run's finalize, with the owner's go-ahead. Run under Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/` (M4, item PL-RV-PartyFrameEnhanced, branch `feat/2026-12-19-perf-loads-windows`), following `/dev-copilot:wow-revendor-libka0s` 2.31.2 non-interactively: the run's bundle decides adoption (steps 2-3, `PL-R-PartyFrameEnhanced`), with no owner interview and no GitHub writes.

## Step 0 pre-flight (this addon's row)

```
PartyFrameEnhanced  2026-12-16-v1.135.0  base v1.134.0  vendored-before v1.134.0@dca9004  ok
```

(`git show dca9004^:CLAUDE.md` names v1.134.0; the bundle's line 1 names v1.134.0.) Base correction: none.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` -> `43:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.135.0 (MIT).`; `git log -1 --format=%h -- libs/LibKa0s tests/_kit` -> `dca9004` (R8B-RV1, v1.135.0), whose CLAUDE.md names v1.135.0. They agree. Payload check against the claimed tag: `diff -rq <v1.135.0 extract>/testkit tests/_kit` clean; the library differs only by the undeclared icons and the undeclared `media/sounds/callout` packs (both carve-outs). Base **v1.135.0**.
- v1.136.0 lies inside the range and was never vendored here, so it needs no record of its own.
- Range: `git -C ../LibKa0s log --oneline v1.135.0..v1.137.0` gives 41 commits. `git diff --stat v1.135.0 v1.137.0 -- LibKa0s testkit tools`: 33 files, 5520 insertions, 417 deletions.

## 3b/3c Per-file minors

Loop over the tag's `LibKa0s/LibKa0s.xml` (the spec's 3c command). Only files that moved:

| File | Old | New |
|---|---|---|
| `Stepper.lua` | (new) | `LibKa0s-Stepper-1.0` 1 |
| `ForeverDB.lua` | 6 | 8 |
| `ForeverDBCreatures.lua` | (new) | `CREATURES_MINOR` 2 |
| `ForeverDBLoad.lua` | (new) | `LOAD_MINOR` 1 |
| `VerdictScore.lua` | 1 | 3 |
| `VerdictGear.lua` | 2 | 4 |
| `FeedPreview.lua` | 3 | 4 |
| `Skin.lua` | 19 | 20 |
| `Widgets.lua` | 33 | 34 |
| `WidgetsSearchBox.lua` | (new) | `SEARCH_MINOR` 1 |
| `WidgetsLoading.lua` | (new) | `LOADING_MINOR` 1 |
| `WidgetsVirtualList.lua` | (new) | `VLIST_MINOR` 1 |
| `DebugLog.lua` | 25 | 26 |
| `DebugLogDiagnostics.lua` | 17 | 18 |
| `DebugLogTiming.lua` | (new) | `TIMING_MINOR` 1 |
| `Options.lua` | 41 | 42 |
| `OptionsTabbed.lua` | 3 | 4 |
| `OptionsScroll.lua` | 13 | 14 |
| `OptionsSkinPicker.lua` | 14 | 15 |
| `OptionsSkinPickerQueue.lua` | 3 | 4 |
| `OptionsMedia.lua` | 5 | 6 |
| `IconBrowserSources.lua` | `LibKa0s-IconBrowser-1.0` 1 | 2 |
| `IconBrowser.lua` | 5 | 6 |

One new major (`LibKa0s-Stepper-1.0`). No consumer file behind the tag after the copy: no cross-major skew.

## 3d Diffs

After the copy, before the prune: `diff -r --strip-trailing-cr` of both payloads against the extract is empty, and `diff -rq` (bytes) prints 0 lines for each. No file removed upstream (no `Only in libs/LibKa0s` line). After the prune the only differences are the undeclared icons and the sound packs (sounds: no line means none).

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)'` outside `libs/` and `tests/`: Bus, Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf, Schema, Sim, Skin, Slash, Widgets. Moved and consumed: DebugLog, Options, Skin, Widgets. Not consumed: ForeverDB, Stepper, Verdict, Feed, IconBrowser.

## 3f Kit revision

`Kit.VERSION` 76 -> 78. Both payloads move together in one commit (the pairing rule, kit revision 11 onward).

## 3g Contract delta

`grep -rn 'SearchBox\|Repaint\|PaintPending\|__Attach\|Stepper\|VirtualList\|ForeverDB' --include='*.lua' --exclude-dir=libs --exclude-dir=_kit .` prints nothing.

- `lib.SearchBox` debounces `onChange` by default (CHANGELOG v1.137.0, *The search box's typing debounce*): this addon builds no search box. Not applicable.
- `Skin:Repaint` paints only shown frames (CHANGELOG v1.137.0, *A skin change paints what is shown*): this addon calls no `Repaint` and measures no hidden frame in an `OnLooksChanged` pass; its skin suites (`test_skin_flip`, `test_disabled`) stay green unchanged. Not applicable.
- `ForeverDB` `vendorInfo` `limited` (minor 8): not consumed.

### Blockers (fixed in the re-vendor commit)

1. **Suite inventory:** `tests/_kit/test_foreverdb_loads.lua` arrived with kit revision 77 and the inventory goes red until it is declared (CHANGELOG v1.137.0, *Frame-budget helpers and the ForeverDB load gate in the kit*, "What a consumer owes"). Fix: `{ name = "test_foreverdb_loads", dir = "tests/_kit/" }` in `tests/run.lua`.
2. **Stub parity, DebugLog:** the console stub in `core/DebugLogSetup.lua` lacked `CancelReport` (DebugLogDiagnostics 18) and `OpenTimer`, `TimingNote`, `Timings`, `TimingSection`, `WatchLongFrames` (DebugLogTiming 1). Fix: inert members (a timer whose `Done` answers nil, `CancelReport` answering 0).
3. **Stub parity, Options:** the degraded Options stub in `settings/OptionsSetup.lua` lacked `ViewSwitch` and `ForgetTabs` (OptionsTabbed 4). Fix: `ViewSwitch` runs the switch, `ForgetTabs` is a no-op.
4. **Stand-down baseline:** `ForeverDBLoad.lua` makes one library frame at file load that hears `PLAYER_ENTERING_WORLD` until it first fires. `tests/test_disabled.lua` counted it as an addon registration that survived the stand-down (3 cases red). Fix: the suite's login settle (`settleSkinRetry`) also delivers `PLAYER_ENTERING_WORLD` to `ForeverDB.__loadFrame`, as the client does before the player can reach the switch. The addon never asks ForeverDB for a load, so the event arms nothing.

## 3h Unrecorded vendored tags

The spec's listing prints nothing. No span bundle.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` -> line 44, directly under the provenance line: `chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move, reset, settings, volume-high.` Kept unchanged (14 names, all Open Iconic). No `LibKa0s sounds:` line (none).

## 3j Whole-folder icon tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_optionssetup.lua:298` asserts the declared `info.tga` only; `tests/prose_waivers.lua:11` is a comment. No blocker.
