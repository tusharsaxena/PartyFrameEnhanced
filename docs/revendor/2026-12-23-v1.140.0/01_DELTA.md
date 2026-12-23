Delta: LibKa0s v1.139.1 -> v1.140.0

Item LN-RV-PartyFrameEnhanced of Ka0sAddonsCommonTasks `docs/2026-12-23-LOAD_NOTICES/`: the re-vendor of LibKa0s
v1.140.0 (local tag, commit `2aebed8f`, not pushed). A non-interactive run: no adoption interview, no
issue filed. The announcer is adopted by four named addons only; this addon is not one of them.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-22-v1.139.1/01_DELTA.md` line 1 states `v1.139.0 -> v1.139.1`, the tag the
provenance line named before the v1.139.1 re-vendor. Result: `ok`. No base correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.139.1 (MIT).

The last payload commit's CLAUDE.md names v1.139.1 too. Before the copy, `diff -rq --strip-trailing-cr`
of `git archive v1.139.1 LibKa0s testkit` against both payloads showed only the paths the declarations
prune (the undeclared icons, the Forever data files and `media/sounds/callout`). Base: **v1.139.1**.

    git -C ../LibKa0s log --oneline v1.139.1..v1.140.0
    -> 2aebed8f LN-LK-REC: v1.140.0's release record (...)
       afe69995 LN-LK-REL: v1.140.0
       2025ef26 LN-LK-01: the load-time announcer (Stepper 2, ForeverDBLoad 3, ForeverDBCreatures 4, Recipes 4)
       72fe34e7 Merge branch 'feat/2026-12-22-ir-followups': ...
       d82d0b14 SD-FU: sync docs with the IR follow-ups (...)
    git -C ../LibKa0s diff --stat v1.139.1 v1.140.0 -- LibKa0s testkit
    -> LibKa0s/ForeverDBCreatures.lua |  41 +++-
       LibKa0s/ForeverDBLoad.lua      |  47 +++-
       LibKa0s/Recipes.lua            |  40 +++-
       LibKa0s/Stepper.lua            | 524 ++++++++++++++++++++++++++++++++++++++++-
       4 files changed, 639 insertions(+), 13 deletions(-)

## 3b. Actual version

The vendored minors before the copy were v1.139.1's (Stepper 1). Line and bytes agreed.

## 3c. Per-file minor delta

| File | old | new |
|---|---|---|
| `Stepper.lua` | `MINOR = 1` | `MINOR = 2` |
| `ForeverDBCreatures.lua` | 3 (pruned here) | `CREATURES_MINOR = 4` (pruned here) |
| `ForeverDBLoad.lua` | 2 (pruned here) | `LOAD_MINOR = 3` (pruned here) |
| `Recipes.lua` | 3 (pruned here) | `MINOR = 4` (pruned here) |

Every other file is byte-identical. No cross-major skew.

## 3d. Diffs

After the copy, `diff -rq --strip-trailing-cr` of both payloads against the extract: empty. After the
prune the only differences are the pruned paths (the prune kept the 14 declared icons (16 files) and removed 5826 undeclared icon files, 362 sound files (no `LibKa0s sounds:` line, so none) and the 7 Forever paths, all of them paths the whole copy had just brought back).

## 3e. Consumption

Party Frame Enhanced looks up no `LibKa0s-Stepper-1.0` in its own code (`grep -rn LibKa0s-Stepper-1.0 --include=*.lua .` outside `libs/` and `tests/`: nothing). Stepper reaches it through the library's own steppers and idle queue (the Options font preload and skin-picker warm, `OptionsTabbed.lua`, `IconBrowser.lua`, `WidgetsReorderPool.lua`), none of which sets `announce`. Two suites read the idle queue's `IdleState` (`tests/test_frame_budgets.lua:354`, `tests/test_disabled.lua:100`); neither pins a minor. The Forever data modules are pruned (`LibKa0s forever: no.`).

## 3f. Kit revision

81 at both tags; the payloads move together (kit revision 11 pairing rule satisfied by construction).

## 3g. Contract delta

`docs/api/Stepper/version-2-docs.md`: Stepper 2 adds `Stepper.Announce` and the `announce` / `host`
descriptor fields, and `st:Stats()` gains `paused`. With no `Announce:Host` registered every call returns
at once and allocates nothing, and a stepper without `announce` runs as before, so no existing call site
changes behaviour. The library's "what a consumer owes" (re-pin suites pinning Stepper 1, ForeverDBCreatures
3, ForeverDBLoad 2, Recipes 3; a Stepper stub checked by `Kit.assertSurfaceParity` adds `Announce`,
`ANNOUNCE_LINGER`, `ANNOUNCE_JOBS`, `ANNOUNCE_STRINGS`): no suite here pins those minors and no Stepper stub
is checked for parity (`grep -rn Stepper tests --include='*.lua' | grep -v _kit`). **Blockers: none.**

## 3h. Unrecorded tags

None: every tag the addon vendored has a bundle.

## 3i / 3j. Declarations and whole-folder tests

`LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move, reset, settings, volume-high.` and `LibKa0s forever: no.` kept. No suite assumes the whole icon folder.
