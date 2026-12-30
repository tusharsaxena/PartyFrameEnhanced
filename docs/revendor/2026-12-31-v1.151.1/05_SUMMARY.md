# Summary: LibKa0s v1.150.0 -> v1.151.1

- **Base:** v1.150.0, from the provenance line. Per-file minors are in `01_DELTA.md`.
- **Payload:** `libs/LibKa0s/` gains `WidgetsSaveBox.lua` and `OptionsSaveBox.lua`; `Options.lua`, `OptionsWidgets.lua` and
  `LibKa0s.xml` move. `tests/_kit/` stays at revision 84, unchanged.
- **For free:** nothing the player sees, because no settings row here takes typed text.
- **What a consumer owes, done in the same commit:**
  - `adoptProfile` (`core/PartyFrameEnhanced.lua`) calls `O.DropSaveDrafts()` before the page is drawn again, so a profile
    switch, copy or reset forgets unsaved text.
  - The Options descriptor's `set` and `applyDefault` (`settings/OptionsSetup.lua`) pass on the schema's `true` or `false`.
  - The degraded stub has `DropSaveDrafts`. `SaveBox` and `SaveBoxState` have no caller, so
    `tests/test_surface_parity.lua` lists them as live-only.
  - No smoke row: the library asks for one for an addon's text rows, and there are none.
- **Tests first:** one new case in `tests/test_profile_switch.lua` and one in `tests/test_optionssetup.lua`, both red before
  the change, with the Options parity case.
- **Blockers:** none. **Span bundle:** none owed. **Base correction:** none.
- **Declarations:** the icons and forever lines were kept. The tag's `tools/prune-icons.lua` cut the copy back to the 14
  declared icons and removed the undeclared sound pack and these Forever files: `ForeverDB.lua`, `ForeverDBCreatures.lua`,
  `ForeverDBLoad.lua`, `ForeverDBSources.lua`, `ForeverDBSpots.lua`, `ForeverDBStore.lua`, `GatherNodes.lua`,
  `LibKa0sForever.xml`, `Recipes.lua` and `RecipesForever.lua`. No TOC line changed.
- **README credits:** unchanged. **Dead stub mirrors:** none.
- **Adopted:** nothing. **Declined:** nothing. **Skipped:** `04_EXECUTION_PLAN.md`, because there was nothing to plan.
- **Gate:** `lua tests/run.lua` 816 passed, 0 failed, 1 skipped on Retail and on WoW Forever, serial and with `--jobs 4`
  (four in place of `auto`, because other suites shared the machine). `luacheck` 0/0 in 101 files. `lua tests/perf.lua`: 55
  budget checks, 0 over.
