Delta: LibKa0s v1.124.0 -> v1.124.1

Written before the copy, under Ka0sAddonsCommonTasks `docs/2026-12-02-LIBKA0S_V1_124_1_HOTFIX/`, item RV1241-PFE (Steps 0-4 and 8 of `/dev-copilot:wow-revendor-libka0s`, non-interactive). Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.124.1 LibKa0s testkit tools` (tag commit 2189d2e0, pushed).

## Step 0 pre-flight (this addon)

- Newest single-tag bundle `2026-12-01-v1.124.0` states base v1.113.0; the provenance line before the re-vendor commit `23babb4` (`git show 23babb4^:CLAUDE.md`) named v1.113.0. Verdict: ok.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` -> `42:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.0 (MIT).`
- `git log -1 --format=%h -- libs/LibKa0s tests/_kit` -> `23babb4` (RV124-PFE); its CLAUDE.md names v1.124.0. The two agree, and `git log 23babb4..HEAD -- CLAUDE.md` shows no roll since.
- The payload today matches the library at v1.124.0: `diff -rq` of `git -C ../LibKa0s archive v1.124.0 LibKa0s testkit` against `libs/LibKa0s` and `tests/_kit` shows only the pruned icons and sound packs.
- Range: `git -C ../LibKa0s log --oneline v1.124.0..v1.124.1` (6 commits: 19b18d98, e9592d61, b295f4e9 and the merge 2189d2e0, after the SD124-LK docs pair). `git -C ../LibKa0s diff --stat v1.124.0 v1.124.1 -- LibKa0s testkit tools`: 8 files, all under `LibKa0s/`, 63 insertions and 18 deletions. The rest of the 29-file range is the library's tests, API docs and manifests.

## 3b Actual version

`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+' libs/LibKa0s/*.lua` matches the v1.124.0 minors file for file. Line and bytes agree.

## 3c Per-file minors that moved (old = this addon, new = v1.124.1)

Command: the Step 3c loop over `git -C ../LibKa0s show v1.124.1:LibKa0s/LibKa0s.xml`.

```
WidgetsDragPlace.lua  PLACE_MINOR 1 -> 2     (Widgets key 31.4.7.18.3.8.8.7.3.2.2)
Feed.lua              Feed 3 -> 4
FeedModel.lua         MODEL_MINOR 5 -> 6
FeedRow.lua           ROW_MINOR 4 -> 5
FeedRowFit.lua        FIT_MINOR 1 -> 2
FeedInput.lua         INPUT_MINOR 2 -> 3
FeedPreview.lua       PREVIEW_MINOR 1 -> 2   (Feed key 4.6.5.2.3.2)
Callout.lua           Callout 6 -> 7         (Callout key 7.1.1.6)
```

No file added or removed. No cross-major skew: the addon is behind on each moved file by exactly one minor, and the whole-folder copy closes it.

## 3d Both diffs (before the copy, against v1.124.1)

`diff -rq --strip-trailing-cr <scratch>/LibKa0s libs/LibKa0s`: the eight files above differ in content, plus the `Only in <scratch>/LibKa0s/media/icons` and `media/sounds` lines for what this addon does not declare. `diff -rq <scratch>/testkit tests/_kit`: clean.

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'`: Bus, Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Perf, Skin, Options, Schema, Slash. This addon looks up none of Feed, Callout or Widgets directly; the moved files reach it only as loaded payload.

## 3f Kit revision

`grep -n 'Kit.VERSION' <scratch>/testkit/framework.lua tests/_kit/framework.lua`: 68 on both sides. The kit does not move in this range; both payloads are still copied whole, so the pairing rule holds by construction.

## 3g Contract delta

Each moved file's private `finite` number reader now asks `issecretvalue` before it compares (`v ~= v`, `v == math.huge`), so a secret number reads as not finite instead of raising. No public member, argument or call site moved. The moved majors are not ones this addon looks up (3e), and `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds no host attach site.

## Blockers

None.

## 3h Unrecorded tags

v1.124.0, the last tag vendored, has its bundle `2026-12-01-v1.124.0`. Nothing to back-fill.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` -> line 43, the next non-blank line under the provenance line: `chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high.` Kept as written. No release in this range adds a library-drawn icon.

## 3j Whole-folder icon tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_optionssetup.lua:295` opens `info.tga`, which is declared. No blocker.
