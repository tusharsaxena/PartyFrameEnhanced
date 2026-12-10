Delta: LibKa0s v1.130.0 -> v1.130.1

Written before the copy, on `feat/2026-12-10-side-findings` (`/dev-copilot:wow-revendor-libka0s` Steps 0-8, non-interactive, with the run lead deciding on the owner's behalf). The payload comes from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.130.1 LibKa0s testkit tools` (tag object 871239e8, commit 0fb3ee3e). The tag is pushed: `git -C ../LibKa0s ls-remote --tags origin v1.130.1` prints `871239e8... refs/tags/v1.130.1`.

## Step 0 pre-flight (this addon)

- The newest single-tag bundle, `2026-12-09-v1.130.0`, states base v1.129.0 (`head -1 docs/revendor/2026-12-09-v1.130.0/01_DELTA.md`). The provenance line before its re-vendor commit `f30f3b0` named v1.129.0 (Step 0's `tag_at` walk over `libs/LibKa0s tests/_kit CLAUDE.md`). Verdict: ok. No correction is owed.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` -> `42:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.130.0 (MIT).`
- `git log -1 --format=%h -- libs/LibKa0s tests/_kit` -> `f30f3b0`, and `git show f30f3b0:CLAUDE.md` names v1.130.0. The two agree. `git log f30f3b0..HEAD -- CLAUDE.md` shows one commit, `dfa03d9` (a docs sync), which leaves the provenance line alone.
- Today's payload matches the library at v1.130.0. `diff -rq --strip-trailing-cr` of `git -C ../LibKa0s archive v1.130.0 LibKa0s testkit` against `libs/LibKa0s` shows only the 216 `Only in` lines for pruned `media/icons` and `media/sounds` entries. Against `tests/_kit` it is empty.
- Range: `git -C ../LibKa0s log --oneline v1.130.0..v1.130.1` gives 4 commits: `97540632` (the v1.130.0 merge), `67f4cb8f` (kit revision 74), `8fbfb952` (v1.130.1) and `0fb3ee3e` (the release record). `git -C ../LibKa0s diff --stat v1.130.0 v1.130.1 -- LibKa0s testkit tools` lists 3 files, 36 insertions and 14 deletions: `testkit/README.md`, `testkit/framework.lua` and `testkit/run-automated-tests.sh`. Nothing under `LibKa0s/` or `tools/` changed.

## 3b Actual version

`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+' libs/LibKa0s/*.lua` matches the v1.130.0 minors file for file, because the payload diff above is clean. The line and the bytes agree.

## 3c Per-file minors

Command: the Step 3c loop over `git -C ../LibKa0s show v1.130.1:LibKa0s/LibKa0s.xml` (113 files), printing only the rows where old and new differ. It printed **nothing**: no LibStub minor moved, no file is new and none was removed. There is no cross-major skew. The tag's CHANGELOG block says the same (`CHANGELOG.md:17`, *every file at its v1.130.0 minor ... No payload file changes, no major is new, and no `NEEDS_*` floor rises*).

## 3d Both diffs (before the copy, against v1.130.1)

- `diff -rq --strip-trailing-cr <scratch>/LibKa0s libs/LibKa0s` and `diff -rq` (bytes), with the 216 pruned `media/icons` and `media/sounds` lines aside: both empty. There is no `Only in libs/LibKa0s` line.
- `diff -rq --strip-trailing-cr <scratch>/testkit tests/_kit` and `diff -rq` (bytes) list the same 3 files: `README.md`, `framework.lua` and `run-automated-tests.sh`.
- Content and bytes agree, so this is a real kit gap and not line-ending drift.

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v /libs/ | grep -v /tests/` gives the same lookup set as the v1.130.0 bundle. No major moved a minor in this range, so the intersection that 3g reads is empty.

## 3f Kit revision

`grep -n 'Kit.VERSION' <scratch>/testkit/framework.lua tests/_kit/framework.lua`: 74 at the tag, 73 here. Revision 74 changes only `run-automated-tests.sh`'s perf suite (KC-AT-1): a scenario row counts and is tabled when it has five fields with an integer second field, as before, or more than five with every field from the third on a number. Both payloads are copied whole, so the pairing rule holds by construction. `grep -rn 'KIT_VERSION\|Kit.VERSION' tests --include='*.lua' | grep -v _kit` finds no suite that pins a kit revision, so nothing needs re-pinning (the tag's *What a consumer owes*, `CHANGELOG.md:23`).

## 3g Contract delta

- No LibStub minor moved, so no library contract can have moved under an unchanged signature.
- The kit's one change sits in the runner, and its API page says no public member moves (`docs/api/testkit/version-74-docs.md:19-21`, at the tag). The behavior that changed is the perf-row predicate. This addon's `tests/perf.lua:371` prints a five-column header (`scenario iters ms/iter api/iter bytes/iter`), and its last bundle's `RESULTS.md` Perf section records 11 scenarios. A five-field row is read as it was through revision 73, and a five-column table renders byte for byte as before (`version-74-docs.md`, the predicate table). Nothing changes for this addon's perf record.
- `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit` finds no host attach site.

## Blockers

None.

## 3h Unrecorded tags

The Step 3h listing (horizon 2026-09-23) prints nothing. v1.130.0, the last tag vendored, has its bundle `2026-12-09-v1.130.0`. No span bundle is owed.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` -> line 43, the next non-blank line under the provenance line: `chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high.` Kept as written. Nothing under `LibKa0s/` changed in this range, and the tag's `docs/releasing.md` section *Library-drawn icons are the host's to declare* is identical to v1.130.0's (both extracted and compared with `diff`), so the range adds no library-drawn icon this addon owes. There is no `LibKa0s sounds:` line, so no sound pack ships. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`), and the owner's in-client smoke INSTALL-4 is the backstop.

## 3j Whole-folder icon tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_optionssetup.lua:296` opens `info.tga`, which is declared (`:262` is a comment). No blocker.

## After the copy (Step 4)

- I ran `cp -r <scratch>/LibKa0s/. libs/LibKa0s/` and `cp -r <scratch>/testkit/. tests/_kit/`, then all four diffs from 3d. Before the prune, `diff -rq --strip-trailing-cr` and `diff -rq` are empty for both payloads.
- I rolled provenance line 42 to v1.130.1. The file is CRLF per `git check-attr eol`, and the CRLF was kept. The declaration on line 43 is unchanged.
- `lua <scratch>/tools/prune-icons.lua .` kept the 14 files under `media/icons` (the 12 declared marks, `CREDITS.txt` and `LICENSE-open-iconic.txt`) and removed the other 5828 icon files the copy brought back, plus all 362 files under `media/sounds/`, because there is no sounds line. A second run prints `kept 14 file(s), removed 0` and `kept 0 file(s), removed 0`. After the prune, `diff -rq <scratch>/LibKa0s libs/LibKa0s` lists only the 216 `Only in <scratch>/.../media/icons|sounds` lines, and `git status` shows no change under `libs/`. Only Open Iconic ships, as before, so the README's `## Credits` is unchanged.
- No `Only in libs/LibKa0s` line appeared, so nothing removed upstream survives here. `grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds nothing. There is no README provenance line to remove.
