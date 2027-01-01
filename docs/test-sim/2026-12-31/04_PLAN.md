# Test and sim mode re-look, 2026-12-31: plan

Phase 2 of [03_FIX_LIST.md](03_FIX_LIST.md), on `feat/2026-12-30-pre-release`. `release` is the approval (the owner's
ruling of 2026-12-28).

## Claude's calls

| Decision | Call | Why |
|---|---|---|
| New sample data | none | the preview already draws both new things a player sees (N5, N8) |
| New tests | none | the two rows change a comment and a doc page |
| Commits | one | two lines of text and this bundle |

## Left for later

| ID | Why |
|---|---|
| TS-3 (`SIM:2026-12-09:TS-4`) | changes what the addon draws; the owner ruled `leave` for this release |

## Ledger

| ID | Status | Commit |
|---|---|---|
| TS-1 | done | the commit that adds this file |
| TS-2 | done | the commit that adds this file |

## Finish

- **Gate:** luacheck 0 / 0 in 102 files; 854 passed, 0 failed, 1 skipped on Retail and on WoW Forever, serial and
  with `--jobs 4`. The same as the baseline.
- **Matrix:** unchanged by these fixes. Retail 81 of 123 rows drawn by the preview, 20 by a case or a smoke row only,
  2 uncovered; WoW Forever 77, 16 and 2.
- **Smoke owed:** nothing new. PREV-10, PREV-11, PREV-14, CAST-14, CAST-15 and UNIT-19 on Retail, and PREV-14,
  FOREVER-17, FOREVER-25 and FOREVER-30 on WoW Forever, were owed before this run.
- **For the release's `## Preview and simulation data`:** Current, citing this bundle.
