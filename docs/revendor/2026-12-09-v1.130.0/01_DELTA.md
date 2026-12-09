Delta: LibKa0s v1.129.0 -> v1.130.0

Written before the copy, under Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/` (the P4 follow-up re-vendor; `/dev-copilot:wow-revendor-libka0s` Steps 0-4, non-interactive, with the run lead deciding the candidates). The payload comes from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.130.0 LibKa0s testkit tools` (tag object aef8b29e, commit b59690cd, pushed: `git -C ../LibKa0s ls-remote --tags origin v1.130.0` prints the tag).

## Step 0 pre-flight (this addon)

- The newest single-tag bundle, `2026-12-08-v1.129.0`, states base v1.124.1 (`head -1 docs/revendor/2026-12-08-v1.129.0/01_DELTA.md`). The provenance line before its re-vendor commit `6770da2` named v1.124.1 (Step 0's `tag_at` walk over `libs/LibKa0s tests/_kit CLAUDE.md`). Verdict: ok. No correction is owed.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` -> `42:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.129.0 (MIT).`
- `git log -1 --format=%h -- libs/LibKa0s tests/_kit` -> `6770da2`, and `git show 6770da2:CLAUDE.md` names v1.129.0. The two agree. `git log 6770da2..HEAD -- CLAUDE.md` shows no roll since then.
- Today's payload matches the library at v1.129.0. `diff -rq --strip-trailing-cr` of `git -C ../LibKa0s archive v1.129.0 LibKa0s testkit` against `libs/LibKa0s` shows only the 216 `Only in` lines for pruned `media/icons` and `media/sounds` entries, and against `tests/_kit` it is empty.
- Range: `git -C ../LibKa0s log --oneline v1.129.0..v1.130.0` (26 commits; one tag, v1.130.0). `git -C ../LibKa0s diff --stat v1.129.0 v1.130.0 -- LibKa0s testkit tools`: 18 files, 506 insertions and 82 deletions.

## 3b Actual version

`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+' libs/LibKa0s/*.lua` matches the v1.129.0 minors file for file, because the payload diff above is clean. The line and the bytes agree.

## 3c Per-file minors that moved (old = this addon, new = v1.130.0)

Command: the Step 3c loop over `git -C ../LibKa0s show v1.130.0:LibKa0s/LibKa0s.xml` (113 files). Only the moved files are listed:

```
Callout.lua               7 -> 8
WaypointArrow.lua         3 -> 4
Options.lua               40 -> 41
OptionsWidgets.lua        47 -> 48
OptionsFlow.lua           3 -> 4
OptionsHeader.lua         1 -> 2
OptionsCompose.lua        21 -> 22
OptionsComposeMaster.lua  1 -> 2
Sim.lua                   7 -> 8
SimPanel.lua              12 -> 13
SimPanelRender.lua        5 -> 6
```

`Schema.lua` and `SimTimeline.lua` changed in comments only, and their minors stay put. No file is new and none was removed. There is no cross-major skew: the addon is behind on each moved file, never ahead, and the whole-folder copy closes the gap.

## 3d Both diffs (before the copy, against v1.130.0)

- `diff -rq --strip-trailing-cr <scratch>/LibKa0s libs/LibKa0s`, with the `media/icons` and `media/sounds` lines aside, lists 13 files: the eleven moved files above, plus `Schema.lua` and `SimTimeline.lua`. `diff -rq` (bytes) gives the same 13. There is no `Only in libs/LibKa0s` line.
- `diff -rq --strip-trailing-cr <scratch>/testkit tests/_kit` and `diff -rq` (bytes) list the same 5 files: `README.md`, `framework.lua`, `prose_lists.lua`, `prose_selftests.lua` and `secrets.lua`.
- Content and bytes agree, so this is a real version gap and not line-ending drift.

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v /libs/ | grep -v /tests/` finds these lookups:

- Media, Env, Skin (two sites, `core/Database.lua:117` and `core/SkinSetup.lua:73`), Core, Compat, Launcher, DebugLog, Lifecycle, Bus (two sites, `core/Bus.lua:40` and `modules/Diagnostics.lua:219`), Perf, Schema, Slash (two sites, `settings/Schema.lua:358` and `settings/Slash.lua:17`) and Options.
- **Sim at `modules/TargetFrames.lua:113`**. It is new since the v1.129.0 bundle, which recorded Sim as looked up only by `tests/`. TS-3 (`7c8e9bb`/`4d13449`) reads `Sim.Sample()[1]` for party4's preview target.

Majors that moved and that this addon looks up: **Options** (six files) and **Sim** (three files). Callout and WaypointArrow moved, but nothing here looks them up.

## 3f Kit revision

`grep -n 'Kit.VERSION =' <scratch>/testkit/framework.lua tests/_kit/framework.lua`: 73 at the tag, 72 here. Revision 73 brings LG-12 (the secret installers reach the mock env, and `Kit.expose` carries the simulator) and LG-13 (the prose gate skips `docs/seed-research/`, `docs/test-sim/` and `docs/settings-rework/`). Both payloads are copied whole, so the pairing rule holds by construction. `grep -rn 'KIT_VERSION\|MODULES\|_MINOR\|Kit.VERSION' tests --include='*.lua' | grep -v _kit` finds no suite that pins a kit revision or a moved minor, so nothing needs re-pinning.

## 3g Contract delta

I read the Options and Sim entries in the tag's CHANGELOG block v1.130.0 (`git -C ../LibKa0s show v1.130.0:CHANGELOG.md`, lines 13-114), then the new Options page `docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md` against the v1.129.0 page.

- **OptionsFlow 4 (LG-09, CHANGELOG `:68-72`): a contract that tightened under an unchanged signature.** A drawn row with no `subgroup` that follows a subsection in the same group now raises through `geterrorhandler` when its page opens. I checked every page this addon renders before the copy. A scratch suite under the real harness walked `NS.Schema` (17 page-and-group sets, the `skipRender` rows left out) in both declaration order and `order` order. It found **0** such rows, so this addon is not hit. After the copy, the gate's stderr is checked for the report too.
- **Options 41 (LG-07, `:56-60`): a new instance member, `O.RefuseInCombat`, under an existing surface.** `tests/test_surface_parity.lua` pins the Options stub against the live instance (`NS.Helpers`, wired as the `LibKa0s-Options-1.0` surface source in `tests/run.lua`). The new member therefore reaches the by-name check and turns it red until the stub carries it or the ignore list names it. Expected blocker, fixed in Step 4's commit.
- OptionsComposeMaster 2 (LG-03): touches only a host that passes `testModePath`. This addon passes `lockIsPreview = true` (`settings/General.lua:107`) and no `testModePath`, so nothing moves here.
- OptionsCompose 22 (LG-04, LG-05): `needs` is opt-in. The skin tooltips' wording changes (*the General page > Skin*). `grep -rn "outline setting on this addon\|this addon's Skin tab"` over the addon's own `.lua` and `.md` (frozen stores excluded) finds no smoke row or test quoting the old words.
- OptionsHeader 2, OptionsWidgets 48: opt-in (`layout`, `opts.parent`). With them absent, the code paths are unchanged.
- Sim 8 / SimPanel 13 / SimPanelRender 6 (LG-02): only `panel.close = "session"` is new. This addon builds no Sim instance and calls only `Sim.Sample()`, which did not move (`git -C ../LibKa0s diff v1.129.0 v1.130.0 -- LibKa0s/Sim.lua` touches only the `close` check).
- `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit` finds no host attach site.

## Blockers

- **B-1 (Options 41's `RefuseInCombat` against the Options stub parity check).** Old contract: the v1.129.0 page's instance table has no `RefuseInCombat` row (v1.129.0 `docs/api/Options/version-40...-docs.md`). New contract: v1.130.0 page line 2752, `RefuseInCombat(kind, subject[, subject2])` → boolean, **O41**. The resolution is in Step 4's commit. `tests/test_surface_parity.lua`'s Options ignore list names it, with the reason that the library-absent build never reaches a caller: the only callers are the settings page's confirmation, and a library-absent load draws no settings panel. That is the same treatment v1.129.0's `SkinNoticeArm` got.

Anything else the gate turns up after the copy is fixed in the re-vendor commit and named in `05_SUMMARY.md`.

## 3h Unrecorded tags

The Step 3h listing (horizon 2026-09-23) prints nothing. v1.129.0, the last tag vendored, has its bundle `2026-12-08-v1.129.0`. No span bundle is owed.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` -> line 43, the next non-blank line under the provenance line: `chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high.` I kept it as written, and every name exists at the tag. The tag's `docs/releasing.md` table *Library-drawn icons are the host's to declare* is identical to v1.129.0's (the two tables extracted and compared with `diff`), so this range adds no library-drawn icon this addon owes. There is no `LibKa0s sounds:` line, so no sound pack ships (the prune's default). Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`), and the owner's in-client smoke INSTALL-4 is the backstop.

## 3j Whole-folder icon tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_optionssetup.lua:295` opens `info.tga`, which is declared. No blocker.

## After the copy (Step 4)

- I ran `cp -r <scratch>/LibKa0s/. libs/LibKa0s/` and `cp -r <scratch>/testkit/. tests/_kit/`, then all four diffs from 3d. Before the prune, `diff -r --strip-trailing-cr` and `diff -r` are empty for both payloads.
- I rolled provenance line 42 to v1.130.0. The file is CRLF per `git check-attr eol`, and the CRLF was kept. The declaration on line 43 is unchanged.
- `lua <scratch>/tools/prune-icons.lua .` kept the 14 files under `media/icons`: the 12 declared marks, `CREDITS.txt` and `LICENSE-open-iconic.txt`. It removed every other icon file the copy brought back, plus all 362 files under `media/sounds/`, because there is no sounds line. A second run prints `kept 14 file(s), removed 0` and `kept 0 file(s), removed 0`. After the prune, `diff -rq <scratch>/LibKa0s libs/LibKa0s` lists only `Only in <scratch>/.../media/icons|sounds` lines. Only Open Iconic ships, as before, so the README's `## Credits` is unchanged.
- No `Only in libs/LibKa0s` line appears, so nothing removed upstream survives here. `grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds nothing. There is no README provenance line to remove.
- The gate after the copy found exactly the predicted blocker B-1: `parity: the Options stub carries every helper the degraded build can reach` failed (712 passed, 1 failed). The fix is `RefuseInCombat` on that case's ignore list, with its reason (`tests/test_surface_parity.lua`), and it lands in the re-vendor commit. The OptionsFlow report (LG-09) printed nothing on stderr under either kit profile.
- The case count moved from 712 to 713. That is kit revision 73's new prose self-test, *the seed-research, test-sim and settings-rework bundles are skipped, docs/testing.md is not*. `docs/test-cases.md` was regenerated and the README badge reads 713/713.
