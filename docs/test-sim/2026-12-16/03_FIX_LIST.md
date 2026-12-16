# Test and sim mode re-look, 2026-12-16: fix list

Phase 2a. Rows are ranked by priority; IDs are stable. Approval is recorded below (*Owner approval*), so Phase
2b may run from this file; files 01 to 03 are frozen from that approval on.

**No P1.** Nothing on a preview surface is wrong or unsafe. No refusal is missing, nothing is sent, nothing is
written beyond the `locked` row, the stand-in goes through the fader on every show and hide, and no data set
names a new id. Every 2026-12-14 data set still reaches a renderer that reads it.

**No P2.** The window fade is drawn by the unlock itself, on both clients, so a player sees every fade look
before meeting it live. What is missing is depth: the preview's real routes (the lock verbs, a roster change, a
join, a combat start) are never run with a live fade, and the two smoke rows that cover a join and a combat
start were signed before the fade existed.

## Owner approval

The owner's instruction (2026-12-16), relayed by the run lead: *"update test/sim mode data (we'll be
releasing changes soon) for all addons that support it"*. The release carries everything on master since the
tag `2.0.0-release`. Under it:

- **APPROVED:** every P1 row (there are none), and every P2 or P3 row that closes a gap on a feature changed
  since `2.0.0-release` (test-mode data, a held state word, a scenario or step, a characterization case, a
  smoke row, a doc line). That is **TS-1 to TS-4**, all on the window fade (FF-1, FF-2).
- **DEFERRED** for the owner: rows only about older, unchanged features. That is **TS-5** (the 2026-12-09
  carry-over, stand-ins for party2 to party4 solo; see its row for why it stays deferred although PFE-5 is
  newer).

PartyFrameEnhanced has no sim mode (no `LibKa0s-Sim-1.0` session; a MAY, settled not adopted, LibKa0s#54), and
its test mode is the unlock preview (preview-mode's *Exception*). So "test / sim mode data" here means
**unlock-preview data**, plus the cases, smoke rows and docs that pin it. No row proposes a simulator, a
scenario or a held state word.

## P3: depth

### TS-1. Live-fade cases through the preview's real routes (APPROVED)

- **Closes:** W4's verb route, W8, W9's suite cell, W11 (`02_COVERAGE.md`), both clients; standalone-windows,
  *Fading in and out*, *Testing* (SHOULD: each routed toggle carries one live case pressed twice inside a
  fade-out).
- **Gap.** `tests/test_fade.lua` drives `StandIn.Show` and `StandIn.Hide` directly. The routes a player uses,
  `/pfe lock` and `/pfe unlock` (the same `locked` row the *Lock frame* box and the launcher's *Locked* write),
  `GROUP_ROSTER_UPDATE` re-running `raiseStandIn` (`modules/Preview.lua:79-81,94`) and a join while unlocked,
  run only under the kit's instant fades (`tests/test_preview_standin.lua:59,133`). A regression in
  `raiseStandIn` (a bare `frame:Show()`, or a re-dress that restarts the fade on every roster event in a raid)
  would stay green.
- **Fix kind:** suite-only (cases under `W.FadeMode("live")`, stepped with `W.FadeStep`, restored with
  `W.FadeMode(nil)`, as `tests/test_fade.lua`'s `live` helper does).
- **Characterization tests** (in `tests/test_fade.lua`, each pinning existing behavior, so each is verified red
  by its mutation, testing-§12):
  1. `fade: /pfe lock then /pfe unlock inside the fade-out turns the stand-in round, and it stays party1's
     frame`. Solo, unlocked, `W.FadeFinish()`; `/pfe lock`, `W.FadeStep(0.1)`, `/pfe unlock`: the stand-in is
     fading `in`, never hidden, ends at alpha 1, `StandIn.IsShown()` true and `Providers.FrameFor("party1") ==
     StandIn.Frame()`. `-- red under: raiseStandIn showing the frame with a bare Show (the fade-out's end
     hides it).`
  2. `fade: a roster update while the stand-in fades in or rests does not restart its fade`. Unlocked solo,
     half way in: fire `GROUP_ROSTER_UPDATE` (still solo): alpha unchanged and still fading `in`; at rest, fire
     it again: alpha 1 and no fade running. `-- red under: StandIn.Show hiding and re-showing, or setting
     alpha 0, when already shown.`
  3. `fade: joining a party while the stand-in fades in hands party1 to the real frame at once and fades the
     stand-in out`. Unlocked solo, half way in; join: `FrameFor("party1")` is not the stand-in at once,
     `StandIn.IsShown()` false at once, the frame hidden after `W.FadeStep(0.3)`; leave: it fades back in.
     `-- red under: lowerStandIn hiding before SetStandIn(nil), or StandIn.IsShown reading the raw IsShown.`
  4. `fade: the placeholders on the stand-in show at full alpha while it fades in (C8)`. Unlocked solo with a
     live fade-in at 0: party1's cast bar placeholder is shown and its frame's alpha is not the stand-in's
     ramp. `-- red under: an element parented to, or routed through the fader with, the stand-in.`
- **Test churn:** none; `tests/test_preview_standin.lua` keeps its instant end-state cases.
- **Files:** `tests/test_fade.lua` (its header names the routes), `docs/test-cases.md`, `README.md` (badge).
- **Smoke row owed:** none for 1, 2 and 4 (WIN-2 and WIN-4 read them in game); 3 owes TS-3's rows.
- **Clients:** both (the suite runs under both profiles).

### TS-2. Combat while unlocked, with a live fade (APPROVED)

- **Closes:** W10, both clients (`—` to `K` and `M`).
- **Gap.** A combat start re-locks the preview at `PLAYER_REGEN_DISABLED` (`modules/Preview.lua:186-188`).
  With the fade, `lowerStandIn` clears the map at once and then starts the stand-in's fade-out, which runs on
  in combat (an insecure frame, so this is allowed; the library's "fade-outs under way finish at combat start"
  does not reach a fade that starts in the same event). Nothing asserts the order or the end state:
  `tests/test_preview.lua:114` runs with instant fades, and COMBAT-3 was signed on 2026-10-10, before the fade.
  A stand-in left mapped while it fades would leave party1's secure target button anchored to a frame that is
  going away, into the fight.
- **Fix kind:** a suite case and smoke rows.
- **Characterization test:** `fade: combat re-locks an unlocked preview; the stand-in leaves the map at once
  and is gone at the fade's end`. Live fade, fade-out 0.5 s; unlocked solo at rest; `InCombatLockdown` true and
  `PLAYER_REGEN_DISABLED` fired: `NS.State.preview` false, `FrameFor("party1")` not the stand-in,
  `StandIn.IsShown()` false at once; after `W.FadeStep(0.6)` the frame is hidden and no fade runs; the same with
  the combat start arriving half way through a fade-in. `-- red under: onCombat or lowerStandIn hiding the
  stand-in before SetStandIn(nil), or a fade-out left running after the frame should be gone.`
- **Smoke rows owed (Results blank):** **WIN-9** (Retail): solo, *Fade-out duration (s)* 1, `/pfe unlock`, pull a
  dummy: *Locked — combat started*, the stand-in fades away within about a second and is gone, no placeholder
  stays on screen, no `ADDON_ACTION_BLOCKED`; repeat with the pull half way through the fade-in. **FOREVER-27**
  (Forever): WIN-9 and WIN-10 (TS-3) on a live WoW Forever client. COMBAT-3 is left as it is: its steps and
  expectation still hold, so its sign-off stands.
- **Files:** `tests/test_fade.lua`, `docs/smoke-tests.md` (the WIN theme's index range, FOREVER's range).
- **Clients:** both.

### TS-3. A join or a leave while the stand-in fades (APPROVED)

- **Closes:** W9's smoke cell, both clients.
- **Gap.** PREV-9 (live switch: join and leave with the stand-in up) was signed on 2026-10-10, before the fade,
  and says nothing about it. No row checks that the real frames take the placeholders at once while the
  stand-in fades away, or that leaving fades it back in.
- **Fix kind:** smoke.
- **Rows (Results blank):** **WIN-10** (Retail): both durations 1, unlocked solo; have someone invite you:
  the placeholders jump to the real party frames at once while the stand-in fades away; leave the party: the
  stand-in fades back in and party1's placeholders move to it; no flicker, no Lua error. FOREVER-27 (TS-2)
  runs it on Forever. PREV-9 is left as it is (its steps still hold).
- **Files:** `docs/smoke-tests.md`.
- **Clients:** both.

### TS-4. Docs for the fade in the preview (APPROVED)

- **Closes:** H (`docs/scope.md`), and the documentation of TS-1 to TS-3.
- **What.** `docs/scope.md`'s *Unlocked* paragraph gains one sentence: solo, the stand-in fades in on unlock
  and out on lock by General > Window, while the placeholders on it appear and leave at once. `docs/testing.md`
  names the live-route cases (TS-1, TS-2). `docs/test-cases.md` and the README's Tests badge are regenerated
  when the count moves (testing-§5). `docs/smoke-tests.md`'s pending sign-off paragraph names WIN-9, WIN-10
  and FOREVER-27.
- **Files:** `docs/scope.md`, `docs/testing.md`, `docs/test-cases.md`, `README.md`, `docs/smoke-tests.md`.
- **Clients:** both.

## Deferred (older features)

### TS-5. Solo in attached mode the preview shows party1 only (DEFERRED, carried from 2026-12-14 TS-8 and 2026-12-09 TS-4)

- **Closes:** Y3 (per-unit style on Party 2 to 4 solo, attached) and the 2026-12-09 C19.
- **Why still deferred.** The gap is the stand-in, which predates `2.0.0-release`; PFE-5 (per-unit style) only
  made it more visible. The fix is a stand-in per member imitating each frame system's member layout, judged
  by eye, which the owner has deferred twice. Free placement is the documented solo route
  (`docs/settings-panel.md`, the 2026-12-14 TS-7), and the window fade did not touch it. Claude's call: keep it
  with the owner rather than read the release rule as approving a design-by-eye build.
- **Status:** Deferred. **The GitHub issue owed since 2026-12-09 is still unfiled** (no GitHub writes in this
  run). The owner files it, or rules it out.

## Side findings (reported, left alone)

1. **`W.RegisterFade` at file load, not in `OnInitialize`** (options-ui-§24, *Registered with the fader*;
   standalone-windows, *Fading in and out*). `core/FadeSetup.lua:36-39` registers a function source at file
   load. It is behaviorally the same (the getter answers nil before `NS:InitDB`, and the library's defaults are
   this addon's), but it is not the written shape and has no row in `## Documented deviations`. Either a
   deviation row or a move into `OnInitialize`; the owner's call, outside test/sim.
2. **FOREVER-20 and FOREVER-23 are marked passed but their results are not recorded.** Both rows ask for what
   the client answered to be written to `docs/forever-quirks.md`, which still reads "Open" for both
   (`:326-332`). So the 2026-12-14 side finding X8 (whether the Forever preview should stop drawing a sample
   cast target) still has no evidence to decide on.
3. **The empower events are registered on Forever** (`modules/CastBars.lua:34`, clients-§4; carried from
   2026-12-09 and 2026-12-14). FOREVER-19 passed: the marks are inert there.
4. **`modules/StandIn.lua:17-18`'s header** still says the secure buttons pin to the stand-in "out of combat,
   the only time test mode runs" (carried, comment-only). TS-2's case pins what the sentence means.

## Upstream items

None. The fader's behavior the cases rely on (a show on a shown frame returns at once, reversal, the logical
state, `W.FadeMode` / `W.FadeStep` / `W.FadeFinish`) is in the vendored WidgetsFade minor 1, and the kit's
instant mode is revision 76.

## Deferred carry-overs

| From | Row | Reason |
|---|---|---|
| 2026-12-14 TS-8 (2026-12-09 TS-4) | TS-5 above | older feature (the stand-in); design by eye; issue still unfiled |
| 2026-12-14 side finding 1 (X8) | side finding 2 above | waits on FOREVER-20's recorded result |

## Claude's calls (the open decisions, made here)

| Decision | Call | Why |
|---|---|---|
| Which rows the release rule approves | **TS-1 to TS-4** | each closes a gap on the window fade (FF-1, FF-2), added after `2.0.0-release` |
| TS-5 under the release rule | **Deferred** | the gap is the older stand-in; PFE-5 only exposes it; the owner deferred it twice and it needs a by-eye design |
| P2 or P3 for W10 | **P3** | a combat-only state can never be drawn by the preview; the gap is a case and a smoke row |
| Re-open COMBAT-3 or PREV-9 | **No; new rows WIN-9 and WIN-10** | both rows' steps and expectations still hold, so their sign-offs stand; the fade is checked in the new rows |
| Smoke row IDs | **WIN-9, WIN-10, FOREVER-27** | the next free number in each theme |
| Held state words, scenarios, locale keys | **none** | preview-mode's *Exception* (anti-pattern #80); no simulator (LibKa0s#54); no new label |
| Commit order for Phase 2b | TS-1, TS-2 (cases, then TS-2's rows), TS-3, then TS-4 | cases first; smoke and docs once the count is known |
