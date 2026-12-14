# Test and sim mode re-look, 2026-12-14: Phase 2b plan

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`, executing [03_FIX_LIST.md](03_FIX_LIST.md) on
`feat/2026-12-14-test-sim`. Files 01 to 03 are frozen from the approval on; only the ledger below moves.

## Approval

The owner's instruction (2026-12-14), recorded in 03_FIX_LIST.md's *Owner approval*: *"add test mode/sim
mode data for all the new features you added"*. Under it, **TS-1 to TS-7 are approved** and TS-8 (an older
feature) is Deferred. PartyFrameEnhanced has no simulator (a MAY, LibKa0s#54) and its test mode is the
unlock preview (preview-mode's *Exception*), so the approved fixes are unlock-preview data, cases, smoke
rows and docs. There are no held state words (the lock verbs take no state) and no scenarios.

Baseline before any change (2026-12-14, at 471f748): `lua tests/run.lua` 769 passed, 0 failed, 1 skipped
under both kit profiles (`retail+forever`); `ka0s-bounded luacheck .` 0 warnings / 0 errors.

## Claude's calls

The fix list's own calls stand (party4 as the out-of-range sample, Own range check only, no held state
words, no scenarios, no new locale keys, `/pfe status` unchanged while previewing, smoke IDs FADE-11,
PREV-13, FOREVER-25). Calls made during execution:

- **TS-3 and TS-4 land in one commit.** Both are suite-only, both touch `tests/test_castbars.lua`, and the
  inventory and badge regenerate once for the pair.
- **TS-4: the mock colors the second protagonist's class.** `tests/wow_mock.lua`'s `RAID_CLASS_COLORS`
  carried no PALADIN, so the target of target's sample drew uncolored in the suite while it is colored in
  game. PALADIN joins the mock's table (tests only); no addon code changed.
- **TS-5's mutation is an index on the flag.** The old `__eq` sentinel already raised on arithmetic and
  concatenation (a plain table does), so the mutation that shows what the kit adds is indexing the flag
  in `ownAlpha`: green on the sentinel, red on `T.secret`. The moved case also re-ticks and checks the
  secret is written again, never cached as an unchanged plain answer.
- **Commits.** TS-3 + TS-4, TS-5, TS-1, TS-2, then TS-6 with TS-7, per the fix list's order. Each commit
  updates this ledger; a row's commit is filled in by the next commit.

## Rows left for later

| ID | Why |
|---|---|
| TS-8 | Deferred by the owner's approval (an older feature: stand-ins for party2 to party4 and the player, solo attached). Free placement stays the solo route; TS-7 documents it. The GitHub issue owed since 2026-12-09 is still unfiled (no GitHub writes in this run). |

## Ledger

| ID | Fix | Status | Commit |
|---|---|---|---|
| TS-3 | Four stage marks and the MAX_PIPS cap | done: `castbars: a five-share empower draws four marks, and shares past MAX_PIPS draw none` pins existing behavior; verified red with `MAX_PIPS = 3` | 4518ffa |
| TS-4 | The preview's library-absent fallbacks and the target of target's preview look | done: two cases; red under a literal person in `previewTarget`'s fallback (`Preview cast » Tank`) and under the class hex dropped from `TargetOfTarget.PaintPreview`; the mock's PALADIN color added | 4518ffa |
| TS-5 | Own range check's secret case on the kit's simulator | done: moved to `T.secret(false)` with `T.installSecretValue(mocks)` and its restore; assertions kept, plus a re-tick that must write the secret again; verified red by indexing the flag in `ownAlpha`, which the old sentinel let through | e94202f |
| TS-1 | party4 out of range at each feature's opacity in the preview | done: `rangefade: under Own range check the preview draws party4 out of range at each feature's opacity` written first and seen red (party4's cast bar at 1, not 0.3); `apply` now takes `previewAlpha` while previewing under Own range check (party4's feature fade frames through `Compat.AlphaFromBool` with a plain false, every other unit full, no range read, no ticker); the header's preview sentence updated. Gate: 773 passed, 0 failed under both profiles; luacheck 0/0 | 97ba242 |
| TS-2 | Your row on PlayerFrame solo on the classic look | done: `preview: solo on the classic look with Include my own row, your row's placeholders pin to PlayerFrame` written first and seen red (`FrameFor("player")` nil); `Providers.Resolve`'s stand-in fill lifted into `fillStandIn`, which with no provider and the stand-in dressed as `blizzard-party` maps the player through that provider's `SelfFrame` and `collectSelf`; off with *Include my own row* off, on the raid-style look and after `/pfe lock`. No churn: `tests/test_standin.lua:305` installs no PlayerFrame, so its nil still holds unchanged. Gate: 774 passed, 0 failed under both profiles; luacheck 0/0 | e737b4d |
| TS-6 | Smoke rows FADE-11, PREV-13, FOREVER-25; CAST-14 and UNIT-17 name Retail | done: the three rows added with blank Results; CAST-14 and UNIT-17 say Retail (steps unchanged, both already owed, so no sign-off lost); the index's PREV, FADE and FOREVER ranges and themes follow; a *Pending sign-off* paragraph names the new rows. Gate: 774 passed, 0 failed under both profiles | 7598377 |
| TS-7 | Docs for the batch's preview data | done: `docs/scope.md`'s unlocked paragraph and the README's unlock paragraph name the batch's preview data (stage marks, the sample cast target and target of target, party4 dimmed under Own range check, your row on PlayerFrame solo on the classic look); `docs/settings-panel.md`'s per-unit style section says free placement is the solo route for another unit's style (until TS-8); `docs/testing.md` names the new cases and Own range check's move to the kit's simulator; the touched suites' headers follow. `modules/RangeFade.lua`'s header sentence landed with TS-1 (97ba242). The inventory and badge were regenerated with each case-adding commit (774); `docs/ARCHITECTURE.md`'s Documentation map already registers `test-sim/<date>/`. Gate: 774 passed, 0 failed under both profiles; luacheck 0/0 | (this commit) |

## Finish

- **Gate, last run (TS-7):** `lua tests/run.lua` 774 passed, 0 failed, 1 skipped under both kit profiles
  (Retail and `KA0S_KIT_CLIENT=forever`); `ka0s-bounded luacheck .` 0 warnings / 0 errors in 98 files. Five
  new cases (769 to 774), and one case moved to the kit's secret simulator.
- **Matrix, before and after** (02_COVERAGE.md's 46 rows; that file stays frozen):

  | | Retail before | Retail after | Forever before | Forever after |
  |---|---|---|---|---|
  | `U` (seen before met) | 22 | 25 | 19 | 22 |
  | `K` or `M` only | 11 | 13 | 7 | 9 |
  | `—` (nothing) | 6 | 1 | 6 | 1 |
  | `n/a` | 7 | 7 | 14 | 14 |

  F1 and A2 move from `—` to `U` on both clients (TS-1, TS-2). X7 and O7 move from `—` to `K` (TS-4: the
  library-absent fallback is a load the player does not choose; the cases pin it). F2 (the sliders at 0
  and 1) moves to `U`/`M:FADE-11`, drawn by the same party4 write. E4 gains its case (TS-3) and stays
  `K or M only`; Y3 stays `—` (TS-8, Deferred).
- **Left for later:** TS-8 (Deferred; its GitHub issue is still unfiled). The fix list's side findings are
  untouched: X8 (whether WoW Forever answers a party member's cast target, FOREVER-20), the empower events
  registered on Forever, and `modules/StandIn.lua`'s header naming a test mode.
- **Upstream items:** none.
- **Smoke rows owed (Results blank):** FADE-11 (Retail), PREV-13 (Retail), FOREVER-25 (Forever). CAST-14 and
  UNIT-17 now name Retail and stay owed.
- The next `/dev-copilot:bump-version` asks Step 1b's preview and simulation question; this bundle and the
  TS-1 to TS-7 commits are the evidence for a *Refreshed* answer.
