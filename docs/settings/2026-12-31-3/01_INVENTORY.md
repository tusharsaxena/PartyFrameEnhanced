# Settings review 2026-12-31, third pass: inventory

- **Addon:** Ka0s Party Frame Enhanced 2.2.0 (`PartyFrameEnhanced.toc`), branch `feat/2026-12-30-pre-release`, read at
  `b968d43`.
- **Vendored LibKa0s:** v1.152.0 (the root `CLAUDE.md` provenance line).
- **Standard:** v2.154.0
- **Standard's source:** the sibling checkout, clean and at `git ls-remote origin master`. Unchanged since the second pass.
- **Clients:** `retail+forever`.
- **Follows:** `docs/settings/2026-12-31-2/` (coverage, layout and words; closed, its one decision built). This review
  starts from that inventory and reads again only what the changed files can affect.
- **How it was read:** the live schema of a headless load, once per client, at the earlier inventory's review commit
  (`2de023d`) and at `b968d43`. Each dump holds 173 rows. The only difference, the same on both clients, is the tooltip
  of *Frame strata*. No screenshots.
- **Requests:** the same three open issues (#2, #9, #11). None asks for a control over something drawn now.

## What changed since the last inventory

| Change | What it touches here |
|---|---|
| `SETTINGS SR-1` (`settings/General.lua`) | *Frame strata* says its default last. This step's own work. |
| `DEAD:settings/Schema.lua:NS.ResolvePath`, `NS.SetPath` | Two exports nothing called are gone. Every row, value, default and slash verb is the same. |
| `modules/Providers.lua`, `modules/UnitButtons.lua` | Comments only. |

## Rows, elements, density and the renderer's rules

As `docs/settings/2026-12-31-2/01_INVENTORY.md` gives them, apart from the tooltip above. The library is the same version, no row
was added or moved, and no look, size, timing or limit changed.

## Baseline

| Check | Retail | WoW Forever |
|---|---|---|
| `lua tests/run.lua --jobs 1` | 851 passed, 0 failed, 1 skipped | 851 passed, 0 failed, 1 skipped |
| the same with `--jobs 4` | 851 passed, 0 failed, 1 skipped | 851 passed, 0 failed, 1 skipped |
| `ka0s-bounded luacheck .` | 0 warnings, 0 errors in 102 files | the same run |
| `lua tests/perf.lua` | 55 budget checks, 0 over | not run |
