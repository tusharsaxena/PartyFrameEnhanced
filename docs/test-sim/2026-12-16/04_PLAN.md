# Test and sim mode re-look, 2026-12-16: Phase 2b plan

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`, executing [03_FIX_LIST.md](03_FIX_LIST.md) on
`feat/2026-12-16-pre-release` (the run's branch, which takes precedence over a `feat/<date>-test-sim`
branch). Files 01 to 03 are frozen from the approval on (a48eacb); only the ledger below moves.

## Approval

The owner's instruction (2026-12-16), relayed by the run lead and recorded in 03_FIX_LIST.md's *Owner
approval*: *"update test/sim mode data (we'll be releasing changes soon) for all addons that support it"*.
Under it, **TS-1 to TS-4 are approved**: each closes a gap on the window fade (FF-1, FF-2), the one feature
since `2.0.0-release` the 2026-12-14 bundle did not already re-look. **TS-5** (an older feature) stays
Deferred. There is no P1 and no P2.

PartyFrameEnhanced has no simulator (no `LibKa0s-Sim-1.0` session, a MAY settled not adopted, LibKa0s#54),
and its test mode is the unlock preview (preview-mode's *Exception*). So the approved fixes are suite cases
through the preview's real routes, smoke rows and docs. No held state word, no scenario, no new locale key,
no new sample person.

Baseline before any change (2026-12-16, at a48eacb): `lua tests/run.lua` 781 passed, 0 failed, 1 skipped
under both kit profiles (`retail+forever`); `ka0s-bounded luacheck .` 0 warnings / 0 errors in 100 files.

## Claude's calls

The fix list's own calls stand (no re-opened sign-off on COMBAT-3 or PREV-9; smoke IDs WIN-9, WIN-10,
FOREVER-27; commit order TS-1, TS-2, TS-3, TS-4). Calls made during execution:

- **Every case pins existing behavior**, so each is seen red by a mutation in a scratch copy of the repo,
  never in the working tree (testing's characterization section): the routes already work, and the cases
  exist so that a regression in them cannot stay green.
- **One shared `routed` helper** in `tests/test_fade.lua` sets the world solo and locked with every element
  on and attached, switches the fade live, and puts back the fade mode, the lock, the world, the combat
  answer and every setting it touched, so the suite stands alone under `--jobs auto`.
- **The C8 case reads the kit's recorded parent** (`__parent`, as `tests/test_rangefade.lua` does) rather
  than `GetParent`, which the kit's base frame does not model for every frame.
- **Commits.** One per row, in the fix list's order; each updates this ledger, and a row's commit is filled
  in by the next commit (the last by a ledger-only follow-up). The inventory and the badge are regenerated
  in each commit that moves the count.

## Rows left for later

| ID | Why |
|---|---|
| TS-5 | Deferred under the release rule (an older feature: stand-ins for party2 to party4 solo, attached; a design by eye the owner has deferred twice). Free placement stays the documented solo route. The GitHub issue owed since 2026-12-09 is still unfiled (no GitHub writes in this run). |

## Ledger

| ID | Fix | Status | Commit |
|---|---|---|---|
| TS-1 | Live-fade cases through the preview's real routes | done: four cases in `tests/test_fade.lua` over a shared `routed` helper: `/pfe lock` then `/pfe unlock` inside the fade-out (red with `raiseStandIn` calling a bare `Show`, and with `StandIn.Show` re-showing from hidden); a roster update mid-fade-in and at rest (red with the re-show); a join mid-fade-in and the leave (red with `StandIn.IsShown` reading the raw `IsShown`); the placeholders at full alpha on a stand-in at 0 (red with party1's cast bar parented to the stand-in). Gate: 785 passed, 0 failed, 1 skipped under both profiles, also under `--jobs auto`; luacheck 0/0 | 565837e |
| TS-2 | Combat while unlocked with a live fade; smoke WIN-9, FOREVER-27 | done: `fade: combat re-locks an unlocked preview; the stand-in leaves the map at once and is gone at the fade's end`, run at rest and half way through the fade-in (fade-out 0.5 s): preview off and locked, party1 unmapped and `StandIn.IsShown()` false at once, the frame hidden with no fade running after 0.6 s. Red with `lowerStandIn` dropping its `SetStandIn(nil)`, and with `StandIn.Hide` skipped in combat. Smoke WIN-9 (Retail) and FOREVER-27 (Forever) added with blank Results; the index's WIN and FOREVER ranges and themes follow; COMBAT-3 keeps its sign-off (steps and expectation unchanged). Gate: 787 passed, 0 failed, 1 skipped under both profiles, also under `--jobs auto`; luacheck 0/0 | 9b6a87d |
| TS-3 | Smoke WIN-10: a join or a leave while the stand-in fades | done: WIN-10 (Retail) added with blank Results; FOREVER-27 (still unrun, so no sign-off lost) now runs WIN-9 and WIN-10; the index's WIN range and both themes follow; PREV-9 keeps its sign-off (steps and expectation unchanged). The headless half is TS-1's join case. Gate: 787 passed, 0 failed, 1 skipped under both profiles; luacheck 0/0 | 3b5ab78 |
| TS-4 | Docs for the fade in the preview | done: `docs/scope.md`'s *Unlocked* paragraph says the stand-in fades by General > Window while the placeholders on it appear and leave at once (and move at once on a join, a leave or a combat start); `docs/testing.md`'s `tests/test_fade.lua` entry names the live-route cases (TS-1, TS-2); `docs/smoke-tests.md`'s *Pending sign-off* gains a paragraph naming WIN-9, WIN-10 and FOREVER-27 as new and owed and COMBAT-3 and PREV-9 as keeping their sign-offs. `docs/test-cases.md` and the README badge were regenerated in TS2-1 and TS2-2 (787); TS-4 moves no count. `docs/ARCHITECTURE.md`'s Documentation map already registers `test-sim/<date>/`; the README's Window-tab lines need no change. Gate: 787 passed, 0 failed, 1 skipped under both profiles; luacheck 0/0 | 0084ad6 |

## Finish

- **Gate, last run (TS-4):** `lua tests/run.lua` 787 passed, 0 failed, 1 skipped under both kit profiles (Retail
  and `KA0S_KIT_CLIENT=forever`), and the same under `--jobs auto`; `ka0s-bounded luacheck .` 0 warnings / 0
  errors in 100 files. Six new cases (781 to 787 passing), all in `tests/test_fade.lua`.
- **Matrix, before and after** (02_COVERAGE.md's 57 rows per client; that file stays frozen): W10 moves from `—`
  to `K` and `M` (`K:test_fade` combat case, `M:WIN-9` / `M:FOREVER-27`, owed). The depth gaps inside `U` rows
  close: W4's verb route, W8 and W11 gain a live case (`K:test_fade`), W9 a live case and `M:WIN-10` /
  `M:FOREVER-27`.

  | | Retail before | Retail after | Forever before | Forever after |
  |---|---|---|---|---|
  | Rows | 57 | 57 | 57 | 57 |
  | `U` (seen before met) | 33 | 33 | 30 | 30 |
  | `K` or `M` only | 13 | 14 | 9 | 10 |
  | `—` (nothing) | 2 (Y3, W10) | 1 (Y3) | 2 (Y3, W10) | 1 (Y3) |
  | `n/a` | 9 | 9 | 16 | 16 |

- **Left for later:** TS-5 (Deferred; Y3 stays `—`).
- **Side findings, left alone:** 03_FIX_LIST.md's four (the fader's config registered at file load with no
  deviation row; FOREVER-20 and FOREVER-23's results unrecorded in `docs/forever-quirks.md`; the empower events
  registered on Forever; `modules/StandIn.lua`'s header sentence on the secure buttons, which TS-2's case now
  pins in behavior).
- **Upstream issues to file:** none.
- **Smoke owed (Results blank):** WIN-9 and WIN-10 (Retail), FOREVER-27 (WoW Forever).
- The next `/dev-copilot:bump-version` asks Step 1b's preview and simulation question; this bundle and its
  TS2-1 to TS2-4 commits are the evidence for a *Refreshed* answer.
