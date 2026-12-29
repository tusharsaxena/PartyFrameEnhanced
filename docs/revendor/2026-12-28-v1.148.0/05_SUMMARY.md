# Summary: LibKa0s v1.145.0 -> v1.148.0

- **Base:** v1.145.0, from the provenance line. Per-file minors are in `01_DELTA.md`. Test kit 82 -> 83.
- **For free:** composed rows say their default at the hover.
- **Blockers:** none.
- **Declarations:** icons and forever lines kept. The prune left out the undeclared icons, the 362 sound files and the ten Forever files. No TOC
  line and no README credit changed.
- **Adopted:** Tool window scale (`general.toolScale`), in the re-vendor's own commit. An added key, so no schema step.
- **Later items:** none for this addon. Nothing declined, so no issue was filed.
- **Owed in game:** WIN-11 and WIN-12, not run yet.
- **Gate:** `lua tests/run.lua` 811 passed, 0 failed, 1 skipped on each client profile, the same with `--jobs`. `luacheck` 0/0.
  Complexity: 0 over CCN 15 (max 15).
- **Offline perf** (recorded, not a commit gate): 55 checks on each profile, 0 over, after four byte ceilings moved with this change (their reasons
  are above `BUDGET_CEIL` in `tests/perf.lua`).
