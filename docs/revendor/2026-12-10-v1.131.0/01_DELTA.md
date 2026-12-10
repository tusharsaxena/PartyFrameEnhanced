Delta: LibKa0s v1.130.1 -> v1.131.0

Written before the copy, on `feat/2026-12-10-perf-findings` (item PF-RV-PFE of Ka0sAddonsCommonTasks `docs/2026-12-10-PERF_FINDINGS_REMEDIATION/`; `/dev-copilot:wow-revendor-libka0s` Steps 0-8, non-interactive, with the run's brief deciding on the owner's behalf). The payload comes from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.131.0 LibKa0s testkit tools` (tag object 503b26c7, commit 1eb4f011). The tag is **local only**: `git -C ../LibKa0s ls-remote --tags origin v1.131.0` prints nothing. It is pushed at the run's finalize, with the owner's go-ahead, so this is a first re-vendor of the tag and not a refresh.

## Step 0 pre-flight (this addon)

- The newest single-tag bundle, `2026-12-10-v1.130.1`, states base v1.130.0 (`head -1 docs/revendor/2026-12-10-v1.130.1/01_DELTA.md`). The provenance line before its re-vendor commit `40610e1` named v1.130.0 (`git show 40610e1^:CLAUDE.md`). Verdict: ok. No correction is owed.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` -> `42:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.130.1 (MIT).`
- `git log -1 --format=%h -- libs/LibKa0s tests/_kit` -> `40610e1`, and `git show 40610e1:CLAUDE.md` names v1.130.1. The two agree. `git log 40610e1..HEAD -- CLAUDE.md` prints nothing.
- Today's payload matches the library at v1.130.1: `diff -rq --strip-trailing-cr` of `git -C ../LibKa0s archive v1.130.1 LibKa0s testkit` against `libs/LibKa0s` shows only the `Only in` lines for pruned `media/icons` and `media/sounds` entries, and against `tests/_kit` it is empty.
- Range: `git -C ../LibKa0s log --oneline v1.130.1..v1.131.0` gives 8 commits: `86dfe54f` (the v1.130.1 merge), `247cee3e` (PF-LK-01), `075790de` and `7b1687f1` (PF-LK-02 and its review fix), `75db4188` and `889da520` (PF-LK-04 and its review fix), `034cfdcb` (v1.131.0) and `1eb4f011` (the release record). `git -C ../LibKa0s diff --stat v1.130.1 v1.131.0 -- LibKa0s testkit tools` lists 4 files, 113 insertions and 38 deletions: `LibKa0s/OptionsSkinPicker.lua`, `LibKa0s/OptionsSkinPickerQueue.lua`, `LibKa0s/Perf.lua` and `LibKa0s/TooltipBlock.lua`. Nothing under `testkit/`, `tools/` or `LibKa0s/media/` changed.

## 3b Actual version

`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+' libs/LibKa0s/*.lua` matches the v1.130.1 minors file for file, because the payload diff above is clean. The line and the bytes agree.

## 3c Per-file minors

The Step 3c loop over `git -C ../LibKa0s show v1.131.0:LibKa0s/LibKa0s.xml` (113 files), printing only rows where old and new differ:

| File | Old | New |
|---|---|---|
| `TooltipBlock.lua` | `LibKa0s-TooltipBlock-1.0`, 2 | 3 |
| `OptionsSkinPicker.lua` | `PICKER_MINOR` 12 | 13 |
| `OptionsSkinPickerQueue.lua` | `QUEUE_MINOR` 2 | 3 |
| `Perf.lua` | `LibKa0s-Perf-1.0`, 17 | 18 |

No file is new and none was removed. The consumer is behind on these four only, and the whole-folder copy closes all four, so there is no cross-major skew. The tag's CHANGELOG block agrees (`CHANGELOG.md`, `## v1.131.0`: *No payload file is added, no major is new, and no `NEEDS_*` floor rises*).

## 3d Both diffs (before the copy, against v1.131.0)

- `diff -rq --strip-trailing-cr <scratch>/LibKa0s libs/LibKa0s` and `diff -rq` (bytes), with the 216 pruned `media/icons` and `media/sounds` lines aside, list the same 4 files: `OptionsSkinPicker.lua`, `OptionsSkinPickerQueue.lua`, `Perf.lua` and `TooltipBlock.lua`. There is no `Only in libs/LibKa0s` line.
- `diff -rq <scratch>/testkit tests/_kit`: empty.
- Content and bytes agree, so this is a real payload gap and not line-ending drift.

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v /libs/ | grep -v /tests/` gives the same lookup set as the v1.130.1 bundle: Media, Env, Compat, DebugLog, Core, Skin (`core/Database.lua`, `core/SkinSetup.lua`), Bus, Launcher, Lifecycle, Perf (`core/PerfSetup.lua`), Sim, Options (`settings/OptionsSetup.lua`), Schema and Slash. Of the three majors that moved, this addon consumes **Perf** and **Options**. It never looks up **TooltipBlock** (`grep -rn 'TooltipBlock\|NewBlock' --include='*.lua' . | grep -v '/libs/\|/_kit/'` prints nothing), so TooltipBlock 3 ships in the payload and is never called here.

## 3f Kit revision

`grep -n 'Kit.VERSION' <scratch>/testkit/framework.lua tests/_kit/framework.lua`: 74 on both sides. The kit did not move. Both payloads are copied whole anyway, so the pairing rule holds by construction.

## 3g Contract delta

Majors read: Perf and Options (moved, and consumed).

- **Perf 18** (`docs/api/Perf/version-18.1.1.14-docs.md:25` and `:332`, at the tag): `FormatReport` prints `(no bucket fired)` under the bucket header when a record's `buckets` table is empty. No member, argument or record field moves. A host suite that counts an empty capture's report lines would count one more; `grep -rn 'no bucket fired\|MODULES\.Perf' tests --include='*.lua' | grep -v _kit` prints nothing, and the suite stays green after the copy, so no host suite pins it.
- **OptionsSkinPicker 13 / OptionsSkinPickerQueue 3** (`docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.13.3.1.2.5.2-docs.md:24-31`): after the put-back and before `spec.onClose`, every player close settles a store whose `spec.get` answers **no** skin on `Skin:DefaultSkin()`, through `spec.set`. A stored skin is never touched, and `O.HideSkinPicker()` settles nothing. What this addon hands over: `NS.SkinPickerSpec()` (`core/SkinSetup.lua:290`) passes `get = NS.SkinChoice`, which answers `stored(SKIN_PATH) or NS.DEFAULT_SKIN` (`core/SkinSetup.lua:146-147`), and the profile default is `skin = NS.DEFAULT_SKIN` (`defaults/Profile.lua:28`), itself `Skin:DefaultSkin()` (`core/SkinSetup.lua:82`). So `get` always answers a skin, the settle never writes for this addon, and the close leaves the client's default worn, as it already did (`version-...-docs.md:31`: *A host whose `get` already answers `DefaultSkin()` for an empty store sees no change*). No host test asserted that a close writes nothing for an empty store, and none pins `MODULES.OptionsSkinPicker` or `OptionsSkinPickerQueue` (same grep, `PICKER_MINOR\|QUEUE_MINOR\|MODULES\.OptionsSkinPicker`).
- `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit` finds no host attach site.

## Blockers

None.

## 3h Unrecorded tags

The Step 3h listing (horizon 2026-09-23) prints nothing. v1.130.1, the last tag vendored, has its bundle `2026-12-10-v1.130.1`. No span bundle is owed.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` -> line 43, the next non-blank line under the provenance line: `chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high.` Kept as written. The tag's `docs/releasing.md` section *Library-drawn icons are the host's to declare* is unchanged in this range (`git -C ../LibKa0s diff v1.130.1 v1.131.0 -- docs/releasing.md` touches only the semver row, the release note and the provenance example), so the range adds no library-drawn icon this addon owes. There is no `LibKa0s sounds:` line, so no sound pack ships. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`), and the owner's in-client smoke INSTALL-4 is the backstop.

## 3j Whole-folder icon tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_optionssetup.lua:296` opens `info.tga`, which is declared (`:262` is a comment). No blocker.

## After the copy (Step 4)

- I ran `cp -r <scratch>/LibKa0s/. libs/LibKa0s/` and `cp -r <scratch>/testkit/. tests/_kit/`, then the diffs from 3d. Before the prune, `diff -rq --strip-trailing-cr` and `diff -rq` are empty for both payloads.
- I rolled provenance line 42 to v1.131.0. The file is CRLF and the CRLF was kept. The declaration on line 43 is unchanged.
- `lua <scratch>/tools/prune-icons.lua .` removed the 362 files under `media/sounds/` (no sounds line) and the undeclared icon files the copy brought back, keeping 14 files under `media/icons` (the 12 declared marks, `CREDITS.txt` and `LICENSE-open-iconic.txt`). A second run prints `12 icon(s) declared; kept 14 file(s), removed 0` and `kept 0 file(s), removed 0`. After the prune, `diff -rq <scratch>/LibKa0s libs/LibKa0s` lists only the 216 `Only in <scratch>/.../media/icons|sounds` lines, and `git status` shows only the four changed library files under `libs/`. Only Open Iconic ships, as before, so the README's `## Credits` is unchanged.
- No `Only in libs/LibKa0s` line appeared, so nothing removed upstream survives here. `grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds nothing. There is no README provenance line to remove.
