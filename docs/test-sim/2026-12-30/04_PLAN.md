# Test and sim mode re-look, 2026-12-30: plan

Phase 2 of [03_FIX_LIST.md](03_FIX_LIST.md), on `feat/2026-12-30-pre-release`. `release` is the approval (the owner's
ruling of 2026-12-28).

## Claude's calls

| Decision | Call | Why |
|---|---|---|
| Which unit has the long names | party3 on both features | party1 is the solo stand-in's unit, party2 keeps a short channel, and party4 is held interrupted or carries the sample person |
| A long pet name as well | no | the same text layout as the target frame, which now shows it |
| New smoke rows or the old ones | the old ones, amended, with their Results cleared | the same steps reach the new data, so no check is run twice |
| Commits | one | both fixes are small and share the locale, smoke and docs files |

## Left for later

| ID | Why |
|---|---|
| TS-3 (`SIM:2026-12-09:TS-4`) | changes what the addon draws; saved as a question for the owner |

## Ledger

| ID | Status | Commit |
|---|---|---|
| TS-1 | done: the case was red first (`expected Preview cast with a long spell name, got Preview cast`) | the commit that adds this file |
| TS-2 | done: the case was red first (`expected Preview target with a long name, got Preview target`) | the commit that adds this file |

## Finish

- **Gate:** luacheck 0 / 0 in 101 files; 814 passed, 0 failed, 1 skipped on Retail and on WoW Forever, serial and with
  `--jobs auto` (812 before).
- **Matrix:** C9 moves to `U` on both clients and T8 to `U` on Retail.

  | | Retail before | Retail after | Forever before | Forever after |
  |---|---|---|---|---|
  | `U` or `P` | 77 | 79 | 74 | 75 |
  | `K` or `M` only | 22 | 20 | 17 | 16 |
  | `—` | 2 | 2 | 2 | 2 |
  | `n/a` | 18 | 18 | 26 | 26 |

- **Smoke owed:** PREV-10, PREV-11 and CAST-14 on Retail; FOREVER-17 and FOREVER-25 on WoW Forever.
- **For the release's `## Preview and simulation data`:** Refreshed, citing this bundle.
