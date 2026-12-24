Delta: LibKa0s v1.140.1 -> v1.141.0

Item PRR-LK of the 2026-12-24 pre-release remediation run (branch `feat/2026-12-24-pre-release-remediation`):
a re-vendor only. Every change in the range is in a Forever-only file, which this addon prunes
(`LibKa0s forever: no.`), so after the prune the shipped payload is byte-identical to v1.140.1's. A
non-interactive run: no interview, no issue filed.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-23-v1.140.1/01_DELTA.md` line 1 states `v1.140.0 -> v1.140.1`, matching the
provenance line before the v1.140.1 re-vendor (`984f96b`^ names v1.140.0). Result: `ok`. No base
correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 43:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.140.1 (MIT).
    git log -1 --format=%H -- libs/LibKa0s tests/_kit   -> 984f96b (its line: v1.140.1)

Before the copy, `diff -rq --strip-trailing-cr` of both payloads against
`git -C ../LibKa0s archive v1.140.1 LibKa0s testkit` showed only extract-side files the addon's
declarations prune (kit: identical). Base: **v1.140.1**.

    git -C ../LibKa0s log --oneline v1.140.1..v1.141.0
    -> 93ce128f LK-TOY-REC, e26471e9 LK-TOY-REL, efb3c099 LK-TOY-1, df4c0da9 (merge of v1.140.x)
    git -C ../LibKa0s diff --stat v1.140.1 v1.141.0 -- LibKa0s testkit
    -> LibKa0s/ForeverDB.lua | LibKa0s/ForeverDBSpots.lua (new) | LibKa0s/LibKa0sForever.xml

The tag is pushed (`v1.141.0`, commit `93ce128f`).

## 3b. Actual version

The vendored minors before the copy were v1.140.1's. Line and bytes agreed.

## 3c. Per-file minor delta

The loop over the tag's `LibKa0s.xml` prints no moved minor. The two moved files load only through
`LibKa0sForever.xml`:

| File | old | new |
|---|---|---|
| `ForeverDB.lua` | `MINOR = 10` | `MINOR = 11` (`IsToy`) |
| `ForeverDBSpots.lua` | (new) | `SPOTS_MINOR = 1` |

Neither ships in this addon (pruned). No cross-major skew.

## 3d. Diffs

After the whole copy, before the prune: content and bytes clean for both payloads in both
directions. After the prune, only the declared-prune lines remain (undeclared icons, the sounds, and
the Forever files below).

## 3e. Consumption map

Unchanged from v1.140.1. ForeverDB is looked up only in `tests/test_disabled.lua:92`, nil-guarded
(the library absent under `forever: no`).

## 3f. Kit revision

`Kit.VERSION = 81` on both sides (unchanged). The pairing rule holds by construction.

## 3g. Contract delta

No consumed major moved a minor. Blockers: none.

## 3h. Unrecorded vendored tags

The span listing printed nothing. No span bundle.

## 3i. Icon declaration

Kept: `LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move, reset, settings, volume-high.`
No provenance split needed.

## 3j. Whole-folder icon tests

`tests/test_optionssetup.lua:298` asserts `info.tga`, a declared name. No blocker.

## 3k. Forever declaration

`forever: no` (kept). The tag's `LibKa0sForever.xml` lists ForeverDB.lua, ForeverDBCreatures.lua,
ForeverDBLoad.lua, ForeverDBSpots.lua, Recipes.lua, RecipesForever.lua, GatherNodes.lua. No addon
code reads a Forever-only member (the only hits are comments in `tests/run.lua:158` and the guarded
lookup in `tests/test_disabled.lua`). The TOC names no `LibKa0sForever.xml` line; none added.
