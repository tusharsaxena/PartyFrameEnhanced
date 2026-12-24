Delta: LibKa0s v1.141.0 -> v1.142.0

Item PRR2-LK of the 2026-12-25 pre-release remediation round 2 (branch
`feat/2026-12-25-pre-release-remediation-2`): a re-vendor only, payload only. The release adds
settings to the call-out, waypoint arrow, toast and feed, none of which this addon consumes. A
non-interactive run: no interview, no adoption, no issue filed.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-24-v1.141.0/01_DELTA.md` line 1 states `v1.140.1 -> v1.141.0`, matching the
provenance line before the v1.141.0 roll (`git show e495303^:CLAUDE.md` names v1.140.1). Result:
`ok`. No base correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 43:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.141.0 (MIT).
    git log -1 --format=%h -- libs/LibKa0s tests/_kit   -> 984f96b (its line: v1.140.1)

The disagreement is a provenance-only roll: v1.141.0 changed only Forever-only files, which this
addon prunes, so `e495303` (PRR-LK) rolled the line without touching either payload. Before the
copy, `diff -rq` of both payloads against `git -C ../LibKa0s archive v1.141.0 LibKa0s testkit`
showed only extract-side files the declarations prune (the 8 Forever files, undeclared icons, the
sounds); kit identical. `payload-matches`. Base: **v1.141.0**.

    git -C ../LibKa0s log --oneline v1.141.0..v1.142.0
    -> 19 commits, PIL-COV-LK and PIL-BLD-LK (settings coverage) plus release records, tip 5c3c73b7
    git -C ../LibKa0s diff --stat v1.141.0 v1.142.0 -- LibKa0s testkit tools
    -> Callout.lua, CalloutSettings.lua, Feed.lua, FeedInput.lua, FeedModel.lua, Toast.lua,
       WaypointArrow.lua, WaypointArrowSettings.lua (8 files, +177 -26). testkit and tools unchanged.

The tag is pushed (`git -C ../LibKa0s ls-remote --tags origin v1.142.0` -> `fbbd6953`, commit
`5c3c73b7`).

## 3b. Actual version

The vendored minors before the copy were v1.141.0's (Callout 8, Toast 5, Feed 5, WaypointArrow 5).
Line and bytes agreed.

## 3c. Per-file minor delta

The loop over the tag's `LibKa0s.xml`, printing moved files only:

| File | old | new |
|---|---|---|
| `Toast.lua` | `MINOR = 5` | `MINOR = 6` |
| `Feed.lua` | `MINOR = 5` | `MINOR = 6` |
| `FeedModel.lua` | `MODEL_MINOR = 9` | `MODEL_MINOR = 10` |
| `FeedInput.lua` | `INPUT_MINOR = 3` | `INPUT_MINOR = 4` |
| `Callout.lua` | `MINOR = 8` | `MINOR = 9` |
| `CalloutSettings.lua` | `SETTINGS_MINOR = 7` | `SETTINGS_MINOR = 8` |
| `WaypointArrow.lua` | `MINOR = 5` | `MINOR = 6` |
| `WaypointArrowSettings.lua` | `SETTINGS_MINOR = 3` | `SETTINGS_MINOR = 4` |

No new file. No cross-major skew.

## 3d. Diffs

After the whole copy, before the prune: `diff -rq --strip-trailing-cr` and `diff -rq` both empty for
both payloads in both directions. After the prune, only the declared-prune lines remain (undeclared
icons, the sounds, and the Forever files under 3k).

## 3e. Consumption map

    grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v /libs/ | grep -v /tests/

Unchanged from v1.141.0: Bus, Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf,
Schema, Sim, Skin, Slash, Widgets. No lookup of Callout, Toast, Feed or WaypointArrow anywhere in
the addon (`grep -rlE 'Callout|Toast|WaypointArrow|LibKa0s-Feed'` outside `libs/` and `tests/_kit/`
prints nothing).

## 3f. Kit revision

`Kit.VERSION = 81` on both sides (unchanged). The pairing rule holds by construction.

## 3g. Contract delta

The four majors that moved (Callout, WaypointArrow, Toast, Feed) are not consumed here. Every new
field defaults to the old literal (CHANGELOG v1.142.0, each *What a consumer owes*). No `__Attach*`
site in this addon reaches them. Blockers: none.

## 3h. Unrecorded vendored tags

The span listing printed nothing (v1.140.0, v1.140.1 and v1.141.0 each have a bundle). No span
bundle.

## 3i. Icon declaration

Kept: `LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move, reset, settings, volume-high.`
No provenance split needed. The prune: 14 declared, kept 16 files, removed 5826.

## 3j. Whole-folder icon tests

`tests/test_optionssetup.lua:298` asserts `info.tga`, a declared name. No blocker.

## 3k. Forever declaration

`forever: no` (kept). The tag's `LibKa0sForever.xml` lists ForeverDB.lua, ForeverDBCreatures.lua,
ForeverDBLoad.lua, ForeverDBSpots.lua, Recipes.lua, RecipesForever.lua, GatherNodes.lua; the tag's
`tools/prune-icons.lua` reads the line and removed those 7 plus `LibKa0sForever.xml`. No addon code
reads a Forever-only member (only the nil-guarded lookup in `tests/test_disabled.lua:92`). The TOC
names no `LibKa0sForever.xml` line; none added.
