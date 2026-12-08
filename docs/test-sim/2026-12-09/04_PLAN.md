# Test and sim mode re-look, 2026-12-09: Phase 2b plan

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`, executing [03_FIX_LIST.md](03_FIX_LIST.md). Files 01 to 03
are frozen from this approval on; only the ledger below moves.

## Approval

**Decision: approved, with the fix list's recommendations.** The run lead made this call on the owner's
behalf, under the owner's ruling in Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/00_PLAN.md` that
this run executes each addon's test-and-sim fix list with the run lead approving. Recorded 2026-12-09,
before any addon code changed.

The six open decisions of 03_FIX_LIST.md, answered:

| # | Question | Answer |
|---|---|---|
| 1 | TS-1, the cast states per unit, now? | Yes, with the fix list's unit table. |
| 2 | TS-2, the reaction colors per unit, now? | Yes. |
| 3 | TS-3: one library sample person on party4's target, or a long placeholder label? | The library's sample hunter, through `Sim.Sample`, in the client's name shape. |
| 4 | TS-4: defer, or build the party2 to party4 stand-ins now? | Deferred. Free placement is the solo route. The GitHub issue is owed: this run makes no GitHub writes, so it is listed under *Upstream and follow-up items* for the owner to file. |
| 5 | TS-5, TS-6, TS-7, TS-8? | Take all four. |
| 6 | The two new labels? | `Preview channel` and `Preview empower`. |

## Claude's calls

- **The Forever arm of the player's bar is a per-client table, not a branch.** clients-§3 asks feature code
  not to branch on the client where a per-client table does the job. `modules/CastBars.lua` keys the
  player's placeholder kind by `NS.Compat.ClientKey()` (`retail` = empowered, anything else = a plain
  cast). `ClientKey` is wired onto `NS.Compat` from LibKa0s-Compat-1.0. With the library absent, the stub
  answers nil, which clients-§3's library-absent exception allows, and nil draws the plain cast. The empowered
  cast is data in the preview, not a feature, so clients-§4's per-client feature table gains no row.
- **The interrupted placeholder shares the hold paint, not `stop()`.** `stop(el, reason)` also counts
  `NS.CombatStats.castsInterrupted` and writes a debug line. A preview must write nothing beyond its own
  `locked` row (preview-mode), so the fill-and-word paint moves into one helper that both call. The
  placeholder is held: no countdown and no fade (state `holding`, ticking off).
- **party4's target is a player target in both reaction modes.** With *Color NPCs by reaction* off, it
  still resolves its own class (the sample hunter's) rather than the player's, so the class color and the
  name agree. options-ui-§17 allows a preview stand-in other than the player ("the player unless the
  host's stand-in names another"). With the library absent, party4 falls back to *Preview target* and the
  player's class, which is today's look.
- **TS-7 runs on `Kit.secret` through the runner.** The kit's surface is not on `PFE_TEST`, so
  `tests/run.lua` exposes the kit table as `T.Kit`. `Kit.installSecretValue()` sets the global
  `issecretvalue`, which the loader's environment reaches only while `mocks.issecretvalue` is nil. The
  moved cases clear it first, and their teardown restores both.
- **Commits.** One per fix, in the order TS-5, TS-7, TS-1, TS-2, TS-3, then TS-6 with TS-8. Every commit
  updates this ledger.

## Rows left for later

| ID | Why |
|---|---|
| TS-4 | Deferred, as recommended. Every frame system would need its own layout imitation, each one judged by eye in game, for a view that a follower dungeon or free placement already gives. The GitHub issue is owed (see above). |

## Ledger

| ID | Fix | Status | Commit |
|---|---|---|---|
| TS-5 | Pet placeholder and skull asserts | done: three cases, each verified red by its mutation (65 for the pet, no `SetRaidTargetIconTexture` in either `paintPreview`) | d1c3b5c |
| TS-7 | Combat paths on the kit's secret simulator, plus a pet secret case | done: `T.Kit` exposed by the runner; the castbars and targetframes secret cases moved to `Kit.secret` (setup and `rawequal` only, assertions kept); the new pet case drives `paintAll` and `logPet`, verified red by a concatenation in `logPet`. Writing it found `logPet` truth-testing the possibly secret pet name (`UnitCharacterName(btn.token) or "none"`), the shape the 2026-12-08 sweep's PFE-3 removed elsewhere. It now compares with nil, and `test_compat`'s banned-shape gate lists it (seen red first) | 6057b1f |
| TS-1 | Cast states per unit in the preview | done: `castbars: preview draws each cast state on its own unit` written first and seen red under both profiles; the per-unit table and `paintHeld` (shared with `stop()`) landed; `NS.Compat.ClientKey` wired with a nil stub and its own case; two locale keys; PREV-10 added, Result blank | daf3e7c |
| TS-2 | Reaction and player-class colors per unit in the target preview | done: the case written first and seen red (party2 drew hostile); `PREVIEW_REACTION` per unit and party4 a player target in the sample hunter's class through the live ladder; `tests/wow_mock.lua` gains `RAID_CLASS_COLORS.HUNTER`; PREV-11 added, Result blank | f76cdc5 |
| TS-3 | The sample hunter on party4's target placeholder, in the client's name shape | done: the case written first and seen red under both profiles; `previewName` draws the name alone on Retail and the first name and surname on Forever, and *Preview target* without LibKa0s-Sim-1.0 (driven by hiding the library from `LibStub`); `test_sample_names`' header now says the addon draws one sample person; PREV-11 extended, Result blank | this commit |
| TS-6 | FOREVER-17 smoke row | pending | |
| TS-8 | Docs: store registration, scope, README, testing | pending | |
