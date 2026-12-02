# 05 Summary

- Tag moved v1.113.0 -> v1.124.0 (d77d4858, pushed). Kit revision 60 -> 68.
- Blockers, fixed in the re-vendor commit (01_DELTA.md, *Blockers*): the five Options 39 icon-chooser members join the Options parity ignore list in `tests/test_surface_parity.lua` (no caller here); `tests/run.lua` gains the kit suite `test_toc_paths`.
- Span bundle: `../2026-12-01-v1.109.0-v1.109.0/` back-fills v1.109.0.
- Icons: `LibKa0s icons:` line kept as written; the prune cut the undeclared icons and every sound pack (no `LibKa0s sounds:` line).
- Gate after the copy: retail 687 passed, 0 failed, 1 skipped; forever 687 passed, 0 failed, 1 skipped; luacheck 0/0 in 94 files; no authored Lua file over 1500 lines (largest `tests/test_skin_flip.lua`, 909).
- Steps 5-7 (candidates, decisions, adoptions) are the run's milestone M2: it adds `02_CANDIDATES.md`, `03_DECISIONS.md` and `04_EXECUTION_PLAN.md` to this folder. The owner's rulings of 2026-12-01 decline `W.DropRecord` for PFE; the DragHandle place spec is not applicable (PFE's unlock is hand-built).
- M2 (`RV124-PFE: Record the v1.124.0 candidates and decisions`): docs only. `02_CANDIDATES.md` lists both discovery candidates with re-verified evidence; `03_DECISIONS.md` records `dropRecord` as declined (owner ruling) and `draghandle-place` as not applicable (hand-built unlock); `04_EXECUTION_PLAN.md` has no M2 items. No code change, no smoke checks, no issues filed.
