# Execution plan

One commit, RV-PF.

1. The payload whole, the provenance line, the prunes by `tools/prune-icons.lua`.
2. Tests first, red without the row: `tests/test_fade.lua` (the fourth row, its default, a write through the addon's seam,
   `W.ToolScale`, an open console resized at once, and a composed row's default said once), and the counts in
   `tests/test_settings_layout.lua` and `tests/test_optionssetup.lua`.
3. `toolScale = true` in `settings/General.lua`, beside the no-op `onChange` the row keeps, and `toolScale = 1` in
   `defaults/Profile.lua`. An added key, so no schema step.
4. Four byte ceilings in `tests/perf.lua`, docs, and smoke rows WIN-11 and WIN-12 (this addon's FADE rows are its
   out-of-range fade).
