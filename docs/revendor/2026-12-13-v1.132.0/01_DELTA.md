Delta: LibKa0s v1.131.1 -> v1.132.0

Written before the copy, on `feat/2026-12-13-issue-batch` (item RV-PFE of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`; `/dev-copilot:wow-revendor-libka0s` Steps 0-8, non-interactive, with the run's brief deciding adoption on the owner's behalf). The payload comes from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.132.0 LibKa0s testkit tools` (tag object 438b3a2b, commit 0c70eaf4). The tag is **local only**: `git -C ../LibKa0s ls-remote --tags origin v1.132.0` prints nothing. It is pushed at the run's finalize, with the owner's go-ahead, so this is a first re-vendor of the tag and not a refresh. The tag's commit carries the independent review's fixes (`af5e44a2`, LK-REV) as an ancestor.

## Step 0 pre-flight (this addon)

- The newest single-tag bundle, `2026-12-10-v1.131.0`, states base v1.130.1 (`head -1 docs/revendor/2026-12-10-v1.131.0/01_DELTA.md`). The provenance line before its re-vendor commit `602f857` named v1.130.1 (`git show 602f857^:CLAUDE.md`). Verdict: ok. No correction is owed.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` -> `42:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.131.1 (MIT).`
- `git log -1 --format=%h -- libs/LibKa0s tests/_kit` -> `051ca04` (RV-1311), and `git show 051ca04:CLAUDE.md` names v1.131.1. The two agree. `git log 051ca04..HEAD -- CLAUDE.md` prints nothing.
- Today's payload matches the library at v1.131.1: `diff -rq --strip-trailing-cr` of `git -C ../LibKa0s archive v1.131.1 LibKa0s testkit` against `libs/LibKa0s` shows only the `Only in` lines for pruned `media/icons` and `media/sounds` entries, and against `tests/_kit` it is empty.
- Range: `git -C ../LibKa0s log --oneline v1.131.1..v1.132.0` gives 10 commits: `173ca1e1` (LK-138), `a5e713a3` (LK-137), `b517dfd6` (LK-136), `3f6c5604` (LK-135), `8a432870` (LK-FP), `534096c5` (LK-TABS), `05ef2fc2` (LK-EUI), `af5e44a2` (LK-REV), `9371f3da` (v1.132.0) and `0c70eaf4` (the release record). `git -C ../LibKa0s diff --stat v1.131.1 v1.132.0 -- LibKa0s testkit tools` lists 11 files, 1047 insertions and 29 deletions: `LibKa0s.xml`, `OptionsComposeMaster.lua`, `OptionsTabs.lua`, `Perf.lua`, `Sim.lua`, `SkinEUI.lua`, `WidgetsFramePick.lua` (new), `WidgetsHeader.lua`, `testkit/README.md`, `testkit/framework.lua` and `testkit/real_name.lua` (new). Nothing under `tools/` or `LibKa0s/media/` changed.

## 3b Actual version

`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+' libs/LibKa0s/*.lua` matches the v1.131.1 minors file for file, because the payload diff above is clean. The line and the bytes agree.

## 3c Per-file minors

The Step 3c loop over `git -C ../LibKa0s show v1.132.0:LibKa0s/LibKa0s.xml` (114 files), printing only rows where old and new differ:

| File | Old | New |
|---|---|---|
| `SkinEUI.lua` | `EUI_MINOR` 4 | 5 |
| `WidgetsHeader.lua` | `HEADER_MINOR` 4 | 5 |
| `WidgetsFramePick.lua` | (new) | `FRAMEPICK_MINOR` 1 |
| `OptionsTabs.lua` | `TABS_MINOR` 18 | 19 |
| `OptionsComposeMaster.lua` | `MASTER_MINOR` 2 | 3 |
| `Perf.lua` | `LibKa0s-Perf-1.0`, 18 | 19 |
| `Sim.lua` | `LibKa0s-Sim-1.0`, 8 | 9 |

One file is new (`WidgetsFramePick.lua`, after `WidgetsDragPlace.lua` in the XML) and none was removed. The whole-folder copy closes every row, so there is no cross-major skew. The tag's CHANGELOG block agrees (`## v1.132.0 — 2026-12-13`: *One payload file is added ... no major is new, and no `NEEDS_*` floor rises*).

## 3d Both diffs (before the copy, against v1.132.0)

- `diff -rq --strip-trailing-cr <scratch>/LibKa0s libs/LibKa0s` and `diff -rq` (bytes), with the 216 pruned `media/icons` and `media/sounds` lines aside, list the same 8 entries: the 7 changed files above and `Only in <scratch>/LibKa0s: WidgetsFramePick.lua`. There is no `Only in libs/LibKa0s` line.
- `diff -rq <scratch>/testkit tests/_kit`: `README.md` and `framework.lua` differ, `real_name.lua` only in the tag.
- Content and bytes agree, so this is a real payload gap and not line-ending drift.

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v /libs/ | grep -v /tests/` gives the same lookup set as the v1.131.0 bundle: Bus (`core/Bus.lua`, `modules/Diagnostics.lua`), Compat, Core, Skin (`core/Database.lua`, `core/SkinSetup.lua`), DebugLog, Env, Launcher, Lifecycle, Media, Perf (`core/PerfSetup.lua`), Sim (`modules/TargetFrames.lua`), Options (`settings/OptionsSetup.lua`), Schema and Slash. Of the majors that moved, this addon consumes **Options** (OptionsTabs, OptionsComposeMaster), **Perf**, **Sim** and **Skin** (SkinEUI). It never looks up **Widgets** itself; WidgetsHeader and WidgetsFramePick reach it only through library windows.

## 3f Kit revision

`grep -n 'Kit.VERSION' <scratch>/testkit/framework.lua tests/_kit/framework.lua`: 75 in the tag, 74 here. Both payloads are copied whole in one commit, so the pairing rule holds by construction. No host suite pins `KIT_VERSION` (`grep -rn 'KIT_VERSION' tests --include='*.lua' | grep -v _kit` prints nothing).

## 3g Contract delta

Majors read: Options, Perf, Sim and Skin (moved, and consumed).

- **OptionsComposeMaster 3** (`docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.3.13.7.5.8.8.13.3.1.2.5.2-docs.md`, CHANGELOG `### The Lock frame preview sentence names the player's own content`): the `lockIsPreview` tooltip now reads "... the display shows placeholder content, or your own content, so it can be seen and placed; this is the addon's test mode." This addon passes `lockIsPreview = true` (`settings/General.lua:117`). Its suite pins only the tail (`tests/test_settings_layout.lua:293` finds `this is the addon's test mode`), which is unchanged, and smoke PANEL-2 paraphrases the sentence rather than quoting it. Not a blocker.
- **OptionsTabs 19**: `muted` on a tab spec is opt-in; no tab here passes it. Delivered as nothing.
- **Perf 19** (`docs/api/Perf/version-19.1.1.14-docs.md`): a capture's `context` gains `client`, and its report and start ack lead with a `client:` line; on Forever with regional names the `who:` line reads `First Surname (Ruleset)`. No host suite counts the context lines or matches `who:` (`grep -rn 'who:\|client:\|ContextLines' tests --include='*.lua' | grep -v _kit` prints only a prose comment, `tests/test_disabled.lua:361` ("in the client: `/pfe disable`"); `tests/test_perfsetup.lua:41` asserts only that lines exist). Class A.
- **Sim 9** (`docs/api/Sim/version-9.3.13.7-docs.md:23-43`): `SAMPLE_YOU`, `SampleYou`, `SampleYouAs` are additive; `SAMPLE` keeps its five rows in order, so `modules/TargetFrames.lua`'s `Sim.Sample()[1]` is unchanged. No host stub of the Sim table exists here. Candidate (B), see 02.
- **SkinEUI 5**: `S.Checkbox` now forwards `borderInset` and `hover` under the `eui` source. This addon calls no `S.Checkbox` (`grep -rn 'Checkbox' core modules settings --include='*.lua'` finds no `S.Checkbox` call; `core/SkinSetup.lua:459` names `Checkbox` only in a list of facade member names). Nothing changes here.
- **WidgetsHeader 5 / WidgetsFramePick 1**: opt-in members; no host call. A host that stubs the Widgets table by name would add the members: no such stub here.
- `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit` finds no host attach site.
- Test loading: `tests/run.lua:24` reads library files from `libs/LibKa0s/LibKa0s.xml` (`Loader.xmlFiles`), so `WidgetsFramePick.lua` loads in its XML place with no host edit.

## Blockers

None.

## 3h Unrecorded tags

The Step 3h listing (horizon 2026-09-23) prints `v1.131.1`: the 2026-12-12 hotfix sweep (`051ca04`, RV-1311) vendored it without a bundle. One consolidated span bundle is written beside this one: `../2026-12-13-v1.131.1-v1.131.1/`.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` -> line 43, the next non-blank line under the provenance line: `chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high.` Kept as written. The range adds library-drawn art only to surfaces this addon does not build (the minimize mark's `minimise` / `expand`, which a host opts into with `spec.minimize`), so no new name is owed. There is no `LibKa0s sounds:` line, so no sound pack ships. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`), and the owner's in-client smoke INSTALL-4 is the backstop.

## 3j Whole-folder icon tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_optionssetup.lua:296` opens `info.tga`, which is declared. No blocker.

## After the copy (Step 4)

- `cp -r <scratch>/LibKa0s/. libs/LibKa0s/` and `cp -r <scratch>/testkit/. tests/_kit/`, then the diffs from 3d: before the prune, `diff -rq --strip-trailing-cr` and `diff -rq` are empty for both payloads.
- Provenance line 42 rolled to v1.132.0 (CRLF kept). The declaration on line 43 is unchanged.
- `lua <scratch>/tools/prune-icons.lua .` removed the 362 files under `media/sounds/` (no sounds line) and the undeclared icon files the copy brought back, keeping 14 files under `media/icons` (the 12 declared marks, `CREDITS.txt` and `LICENSE-open-iconic.txt`). A second run prints `12 icon(s) declared; kept 14 file(s), removed 0` and `kept 0 file(s), removed 0`. After the prune, `diff -rq <scratch>/LibKa0s libs/LibKa0s` lists only the 216 `Only in <scratch>/.../media/icons|sounds` lines. Only Open Iconic ships, as before, so the README's `## Credits` is unchanged.
- No `Only in libs/LibKa0s` line appeared, so nothing removed upstream survives here. `grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds nothing. There is no README provenance line to remove.
