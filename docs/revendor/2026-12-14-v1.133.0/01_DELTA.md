Delta: LibKa0s v1.132.0 -> v1.133.0

Written on `feat/2026-12-13-issue-batch` (item RV133-PFE of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md`; `/dev-copilot:wow-revendor-libka0s`, non-interactive, no owner interview). The payload comes from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.133.0 LibKa0s testkit tools` (tag object 3607ab4c, commit 07813e50). The tag is **local only** (`git -C ../LibKa0s ls-remote --tags origin v1.133.0` prints nothing); it is pushed at the run's finalize, with the owner's go-ahead.

## Step 0 pre-flight

- The newest single-tag bundle, `2026-12-13-v1.132.0`, states base v1.131.1, and the provenance line before its commit `c64823b` named v1.131.1. Verdict: ok.

## 3a Base

- `CLAUDE.md:42` named v1.132.0; `git log -1 --format=%h -- libs/LibKa0s tests/_kit` -> `c64823b` (RV-PFE, v1.132.0). They agree.
- Before the copy, `diff -rq --strip-trailing-cr` of the archived v1.133.0 `LibKa0s` against `libs/LibKa0s` listed only `DebugLogWindow.lua` (beside the pruned `media/icons` and `media/sounds` entries), and `testkit` against `tests/_kit` was empty.
- Range: `git -C ../LibKa0s log --oneline v1.132.0..v1.133.0` gives 4 commits, all LK-139: `183b1cdf` (characterization), `cd765532` (the fold), `39231f1e` (v1.133.0), `07813e50` (the release record). `git diff --stat v1.132.0 v1.133.0 -- LibKa0s testkit tools`: one file, `LibKa0s/DebugLogWindow.lua`, 93 insertions and 10 deletions.

## 3c Per-file minors

| File | Old | New |
|---|---|---|
| `DebugLogWindow.lua` | `WINDOW_MINOR` 5 | 6 |

No file added or removed, no major new, no `NEEDS_*` floor rises (the tag's CHANGELOG block `## v1.133.0 — 2026-12-14`). `LibKa0s-DebugLog-1.0` key 24.17.2.6.

## 3e Consumption

This addon looks up `LibKa0s-DebugLog-1.0` (`core/DebugLogSetup.lua:12`) and opens the library's console (`/pfe debug`), so the change reaches it with no host call.

## 3f Kit revision

75 in the tag and here; `tests/_kit` is byte-identical. No host suite pins `KIT_VERSION`.

## 3g Contract delta

- **DebugLogWindow 6 (LK-139, LibKa0s#139)**: the console's title bar passes `HeaderButtons` the stock `spec.minimize`; order is now Copy, Clear, minimize, settings, close, and one `W.Fold` folds it to its title bar for the session (no saved state). The copy window and the sim/perf step panel take no mark (rulings D7, D9).
- Known consumer re-pins (Clear -54 -> -78, Copy -78 -> -102; `MODULES.DebugLogWindow` 5 -> 6): this repo pins none of them (`grep -rn 'titleBarOffsets\|minWidth\|MODULES' tests --include='*.lua' | grep -v _kit` prints nothing). Class A.

## Blockers

None.

## 3h Unrecorded tags

None: v1.132.0 has its bundle.

## 3i Icon declaration

The mark draws the library's `minimise` art while expanded and `expand` while folded (`libs/LibKa0s/WidgetsHeader.lua`, `SetMinimized`), on a console this addon opens. Both names were missing from the declaration, so the prune would have left a glyph fallback. `CLAUDE.md:43` now reads `chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move, reset, settings, volume-high.` (14 names). Both are Open Iconic marks (the tag's `media/icons/CREDITS.txt` lists only `dash.tga` as non-Open-Iconic), so the README credit sentence names the console's minimize and expand marks.

The catalog name is British-spelled, so the kit's prose gate (localization-§5) reddened on `CLAUDE.md:43`. A new `tests/prose_waivers.lua` waives `minimis` in `CLAUDE.md` only, the same waiver DropWatcher and MultiMeters carry; every other mention of the mark in this repo's prose says minimize.

## After the copy (Step 4)

- `cp -r` of both payloads, then `diff -rq --strip-trailing-cr` and `diff -rq` are empty for `tests/_kit`, and for `libs/LibKa0s` list only the 214 `Only in <scratch>/LibKa0s/media/icons|sounds` lines after the prune.
- Provenance line 42 rolled to v1.133.0 (CRLF kept).
- `lua <scratch>/tools/prune-icons.lua .`: `14 icon(s) declared; kept 16 file(s)` (the 14 marks, `CREDITS.txt`, `LICENSE-open-iconic.txt`) and the 362 sound files removed (no `LibKa0s sounds:` line). A second run removes 0 of each.
