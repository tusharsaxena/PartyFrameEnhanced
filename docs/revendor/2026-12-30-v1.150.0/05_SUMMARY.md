# Summary: LibKa0s v1.149.0 -> v1.150.0

- **Base:** v1.149.0, from the provenance line. Per-file minors are in `01_DELTA.md`.
- **Payload:** `libs/LibKa0s/` is unchanged after the prunes. `tests/_kit/` goes from revision 83 to 84.
- **For free:** nothing the player sees.
- **Blockers:** none. **Span bundle:** none owed. **Base correction:** none.
- **Declarations:** the icons and forever lines were kept. The tag's `tools/prune-icons.lua` cut the copy back to the 14
  declared icons and removed the undeclared sound pack and these Forever files: `ForeverDB.lua`, `ForeverDBCreatures.lua`,
  `ForeverDBLoad.lua`, `ForeverDBSources.lua`, `ForeverDBSpots.lua`, `ForeverDBStore.lua`, `GatherNodes.lua`,
  `LibKa0sForever.xml`, `Recipes.lua` and `RecipesForever.lua`. No TOC line changed.
- **README credits:** unchanged. Open Iconic is the one icon set that ships. **Dead stub mirrors:** none.
- **Adopted:** nothing. **Declined:** nothing. **Skipped:** `04_EXECUTION_PLAN.md`, because there was nothing to plan.
- **Owed in game:** nothing new.
- **Gate:** `lua tests/run.lua` 812 passed, 0 failed, 1 skipped on Retail and on WoW Forever, serial and with
  `--jobs auto`. `luacheck` 0/0 in 101 files.
