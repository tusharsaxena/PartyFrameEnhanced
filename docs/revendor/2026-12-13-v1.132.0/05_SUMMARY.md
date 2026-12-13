# 05 Summary

- **Tag:** LibKa0s v1.131.1 -> v1.132.0 (tag 438b3a2b, commit 0c70eaf4, local only until the run's finalize). The base comes from the CLAUDE.md provenance line (3a) and agrees with the last payload commit, `051ca04`. Minors moved: SkinEUI 4 -> 5, WidgetsHeader 4 -> 5, WidgetsFramePick (new) 1, OptionsTabs 18 -> 19, OptionsComposeMaster 2 -> 3, Perf 18 -> 19, Sim 8 -> 9. One file added, none removed, no `NEEDS_*` floor rises. Kit revision 74 -> 75.
- **Span bundle:** `../2026-12-13-v1.131.1-v1.131.1/` (one tag, v1.131.1, carried by the 2026-12-12 hotfix sweep). No base correction (Step 0: ok).
- **Delivered for free (class A):** Perf 19's `client:` line and Forever identity (LK-136); the Lock frame preview sentence (LK-135, OptionsComposeMaster 3).
- **Contract blockers:** none.
- **Icons:** the `LibKa0s icons:` line is kept as written. The prune kept 14 files under `media/icons` (12 declared Open Iconic marks, `CREDITS.txt`, `LICENSE-open-iconic.txt`) and removed every undeclared icon and all 362 sound files the copy brought back. No README credit change, no provenance split and no dead stub mirror.
- **Adopted:** LK-138 (LibKa0s#138): the preview stand-in's name line draws `Sim.SampleYouAs(nil, <real classFile>, nil)` in place of the player's character name; class color and portrait stay the player's. Pinned by `tests/test_standin.lua` under `T.assertNoRealName`. In the RV-PFE commit.
- **Declined (no issue filed, the run's rule):** LK-TABS, LK-137, LK-EUI (never: not applicable); LK-FP (not now: tied to the deferred PFE#2). Would-be labels are in 03.
- **LibKa0s#135:** PFE S-3 already done (`README.md:148`); S-1 and S-2 are in the issue's *Reviewed, not needed* list.
- **Unreached:** nothing.
- **Smoke:** PREV-12 and FOREVER-18 added with empty Results; INSTALL-4 reopened at v1.132.0.
- **Gate (combined tree):** `ka0s-bounded luacheck .` 0 warnings / 0 errors in 94 files. `lua tests/run.lua`: 723 passed, 0 failed, 1 skipped. `KA0S_KIT_CLIENT=forever lua tests/run.lua`: 723 passed, 0 failed, 1 skipped.
