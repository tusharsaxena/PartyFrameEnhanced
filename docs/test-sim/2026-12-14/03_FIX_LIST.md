# Test and sim mode re-look, 2026-12-14: fix list

Phase 2a. Rows are ranked by priority; IDs are stable. Approval is recorded below (*Owner approval*), so
Phase 2b may run from this file; files 01 to 03 are frozen from that approval on.

**No P1.** Nothing on a preview surface is wrong or unsafe. No refusal is missing, nothing is sent and
nothing is written beyond the `locked` row. Every field the batch's preview data sets is read by its
renderer, the removed auras left no preview data behind, and no data set names a new id. The one fidelity
question, the Forever preview's sample cast target (X8), has no evidence of an error yet. It is a side
finding, decided once FOREVER-20 records what the live client answers.

## Owner approval

The owner's instruction in this conversation (2026-12-14): *"add test mode/sim mode data for all the new
features you added - e.g. in AbsorbTracker, add sim mode data for the new heal absorbs"*. Under it:

- **APPROVED:** every P1 row (there are none), and every P2 or P3 row that closes a gap on one of the
  batch's features (test-mode data, a held state word, a scenario or step, a characterization case, a
  smoke row, a doc line). That is **TS-1 to TS-7**.
- **DEFERRED** for the owner to choose later: rows about older features. That is **TS-8** (the 2026-12-09
  carry-over).

PartyFrameEnhanced has no sim mode (no `LibKa0s-Sim-1.0` session; a MAY, settled not adopted,
LibKa0s#54), and its test mode is the unlock preview (preview-mode's *Exception*). So "test mode / sim mode
data" here means **unlock-preview data**, plus the cases and smoke rows that pin it. No row proposes a
simulator.

## P2: a player-visible gap

### TS-1. The Own range check opacities are never drawn by the preview (APPROVED)

- **Closes:** F1, F2 in `02_COVERAGE.md`, both clients.
- **Gap.** `RangeFade.active()` answers false while previewing (`modules/RangeFade.lua:169-172`), so
  every element draws at full alpha in every fade mode. A player who picks *Own range check* and sets
  *Cast bar opacity*, *Target frame opacity* and *Pet frame opacity* (General > All elements >
  Out-of-range fade) sees nothing change while unlocked. The three looks show only once a real member walks
  out of range (FADE-7, FOREVER-22). preview-mode, *Kept current at every release*, Coverage, counts a
  configurable look for a display state that no placeholder draws as uncovered.
- **Fix kind:** data in the unlock preview (per-instance state, the means preview-mode's *Exception*
  allows).
- **Proposal.** While previewing with *Out-of-range fade* on **Own range check**, **party4** is the
  placeholder member out of range: each of its three feature fade frames is set to that feature's opacity
  through the live write (`Compat.AlphaFromBool(ff, false, 1, alphas[feature])`, as `ownAlpha` does with
  a plain flag). Every other unit, and every unit under *Off* and *Copy party frame*, stays at full alpha
  as today. No ticker runs and no range is read while previewing. A slider change (CONFIG `general`)
  redraws party4 at once, and re-locking hands the fade back to the live path (`update()` on VISIBILITY).
- **Files:** `modules/RangeFade.lua` (`apply`, `update`, the header's preview sentence at `:48-49`),
  `tests/test_rangefade.lua`, `docs/smoke-tests.md`, `docs/scope.md`, `README.md` (the unlock paragraph).
- **Characterization test:** `rangefade: under Own range check the preview draws party4 out of range at
  each feature's opacity`. It asserts party4's cast, target and pet feature fades at 0.3, 0.6 and 0.2
  after those slider writes, party1 to party3 and the player at 1, and every feature fade at 1 under
  *Copy party frame* and *Off*. It also asserts that no range API was called while previewing.
  `-- red under: active() answering false in preview, so party4 draws at full alpha.`
- **Test churn:** `tests/test_rangefade.lua:185` reads party1's unit fade under the default mode:
  unchanged.
- **Smoke rows owed:** FADE-11 (Retail), and FOREVER-25 (TS-6) on Forever. Results blank.
- **Clients:** both.
- **Trade-off stated.** Solo in attached mode only party1 shows (TS-8 below), so a solo player sees the
  dim in free placement or in a party. **party1** was rejected: it is the one placeholder a solo player
  places against, and dimming it hides the cast-state and reaction colors the 2026-12-09 pass put there.
  **Drawing the state while its settings section is in view** (the other means the exception allows)
  was rejected for now: the addon has no hook for which panel section is shown, and building one costs
  more than the gap. A held state word is ruled out by the exception (the lock verbs take no state).

### TS-2. Solo on the classic look, your row never pins to PlayerFrame in the preview (APPROVED)

- **Closes:** A2, both clients.
- **Gap.** PFE-8 pins the player's attached elements to PlayerFrame on Blizzard's classic party layout,
  but only through the provider's resolve, which sleeps out of a party (`modules/Providers.lua:222-224`).
  Unlocked solo, the stand-in fills party1 (`:268-269`) and the player row has no frame. A solo player
  with *Include my own row* on cannot see or arrange the new placement until a party forms (UNIT-12 and
  FOREVER-21 are party-only), although PlayerFrame is on screen the whole time.
- **Fix kind:** data (the preview's frame map).
- **Proposal.** In `Providers.Resolve`, beside the stand-in's party1 fill: while the stand-in stands in
  and the look it was dressed as is the classic layout (`Providers.StandInSource()` id `blizzard-party`),
  map `player` through that provider's own `SelfFrame` and `collectSelf`. The same *Include my own row*
  gate, the same visibility check and the same hook apply, so a real party resolve is unchanged. The
  raid-style and EllesmereUI looks draw no player frame solo, so they stay as they are.
- **Files:** `modules/Providers.lua`, `tests/test_preview_standin.lua`, `docs/smoke-tests.md`,
  `docs/scope.md`, `README.md`.
- **Characterization test:** `preview: solo on the classic look with Include my own row, your row's
  placeholders pin to PlayerFrame`. Unlocked solo on the classic look, it asserts
  `Providers.FrameFor("player") == PlayerFrame` and that the player's cast bar shows. With *Include my own
  row* off, or on the raid-style look, the map is nil; after `/pfe lock` it is nil. `-- red under: the
  asleep resolve skipping SelfFrame.`
- **Test churn:** `tests/test_standin.lua:305` asserts `FrameFor("player")` is nil with the stand-in set
  while asleep. It stays true only if that case's look is not classic or *Include my own row* is off. The
  executor checks that and, if needed, pins the case to the raid-style look rather than changing what it
  asserts.
- **Smoke rows owed:** PREV-13 (Retail), FOREVER-25 (TS-6). Results blank.
- **Clients:** both.
- **Risk.** The secure target and pet buttons then anchor to PlayerFrame solo, out of combat only, as they
  do to the stand-in today. Combat re-locks the preview, and the anchor write goes through the secure
  queue. UNIT-12's record of whether the player's target frame covers Blizzard's TargetFrame now applies
  solo too.

## P3: depth

### TS-3. No case draws four stage marks or crosses MAX_PIPS (APPROVED)

- **Closes:** E4's suite cell.
- **Gap.** Every stage-mark case feeds at most four shares (three marks). Four marks (five shares, Font
  of Magic), and the cap at `MAX_PIPS` for a longer table, are checked only live (CAST-11).
- **Fix kind:** suite-only.
- **Characterization test:** `castbars: a five-share empower draws four marks, and shares past MAX_PIPS
  draw none` (five shares of 0.2 on a 200 px bar give `40.0,80.0,120.0,160.0`; seven shares still give
  four marks). It pins existing behavior, so it passes first, and is verified red by its mutation
  (testing-§12). `-- red under: MAX_PIPS lowered to 3, or the setStages loop unbounded.`
- **Files:** `tests/test_castbars.lua`.
- **Smoke row owed:** none (CAST-11).
- **Clients:** the suite runs under both profiles. The marks are Retail's, and the case drives the
  stage table through the mock's API.

### TS-4. The batch's preview fallbacks and the target of target's preview look are not asserted (APPROVED)

- **Closes:** X7, O7 (suite cells), and the preview halves of O3 and O4.
- **Gap.** With `LibKa0s-Sim-1.0` absent, the cast target falls back to `Preview target`, uncolored
  (`modules/CastBars.lua:310`), and the target of target to `Preview target of target`
  (`modules/TargetOfTarget.lua:91`). preview-mode, *Sample characters*, requires that a load with the
  library absent draw no named person of the addon's own, and neither fallback is pinned. The preview
  case for the target of target (`tests/test_targetframes.lua:754`) asserts the name only, not the class
  color and not that the line goes with *Show target of target* off.
- **Fix kind:** suite-only.
- **Characterization tests:** `castbars: without LibKa0s-Sim-1.0 the preview's cast target reads Preview
  target, uncolored`, and `targetframes: the preview's target of target is in the sample's class color,
  goes with the setting off, and reads Preview target of target without the library`. Each hides the
  library from `LibStub` the way the 2026-12-09 TS-3 case does. They pin existing behavior, each verified
  red by its mutation. `-- red under: a literal person in the fallback, or the class hex dropped from
  PaintPreview.`
- **Files:** `tests/test_castbars.lua`, `tests/test_targetframes.lua`.
- **Smoke row owed:** none (UNIT-17 and CAST-14 read the look in game).
- **Clients:** both (the Forever profile checks the two-word shape the existing `who` derives).

### TS-5. Own range check's secret case runs on a local sentinel (APPROVED)

- **Closes:** deepens F4.
- **Gap.** `tests/test_rangefade.lua:340` builds a table with an `__eq` trap only. The stage-mark, cast
  target and target-of-target cases already use the kit's simulator (`T.secret`,
  `T.installSecretValue`), which also traps arithmetic, concatenation, indexing and calls. A regression
  that did arithmetic on the range answer would stay green here (testing-§12; client-quirks-§2).
- **Fix kind:** suite-only.
- **Proposal.** Move the case to `T.secret(false)` with `T.installSecretValue(mocks)` and its restore in
  teardown. Keep the assertion (`rawequal(call[1], SECRET)`) and the `ownLast` check.
- **Characterization test:** the moved case. `-- red under: branching on, comparing or doing arithmetic
  on the flag before SetAlphaFromBoolean.`
- **Files:** `tests/test_rangefade.lua`.
- **Clients:** both.

### TS-6. Smoke rows: name each check's client, and read the batch's preview data on Forever (APPROVED)

- **Closes:** the Forever smoke cells of X1, O1, F1, A2, Y6, and clients-§6 for CAST-14 and UNIT-17.
- **Gap.** CAST-14 and UNIT-17 name no client. No row reads the batch's preview data on WoW Forever: the
  sample's first name and surname cut inside the cast bar and the target-of-target line, party4's dim
  (TS-1), your row on PlayerFrame solo (TS-2). clients-§6 asks every check to name its client.
- **Fix kind:** smoke.
- **Rows.** FADE-11 (Retail, TS-1): unlocked in free placement, *Own range check*, the three opacities set
  apart, so party4's cast bar, target frame and pet frame read three opacities, the rest full, a slider
  moves party4 live, and *Copy party frame* brings it back to full. PREV-13 (Retail, TS-2): solo, classic
  look, *Include my own row* on, attached, `/pfe unlock` puts your cast bar, target and pet placeholders
  beside your player frame, and `/pfe lock` clears them. FOREVER-25 (Forever): CAST-14, UNIT-17, FADE-11
  and PREV-13 on a live Forever client, with the two-word sample names cut inside their bars. CAST-14 and
  UNIT-17 gain "Retail." (both still owed, so no sign-off is lost). All Results blank. The index's PREV,
  FADE and FOREVER ranges follow.
- **Files:** `docs/smoke-tests.md`.
- **Clients:** both.

### TS-7. Docs for the batch's preview data (APPROVED)

- **Closes:** Y3's doc cell, and documentation for TS-1 and TS-2.
- **Fix kind:** doc.
- **What.** In `docs/scope.md` and the README's unlock paragraph, say what the preview now draws for the
  batch: stage marks on your empowered row (Retail), the sample's name after each cast with *Show cast
  target*, the sample target of target, party4 dimmed under *Own range check*, and your row on PlayerFrame
  solo on the classic look. In `docs/settings-panel.md`'s *Style for* note, say that solo in attached
  mode only Party 1's placeholder shows, so free placement is the solo route for another unit's style
  (until TS-8). Also update `modules/RangeFade.lua`'s header sentence, `docs/testing.md`'s suite rows, and
  regenerate `docs/test-cases.md` and the README badge when the case count moves (testing-§5).
- **Clients:** both.

## Deferred (older features)

### TS-8. Solo in attached mode the preview shows party1 only (DEFERRED, carried from 2026-12-09 TS-4)

- **Closes:** Y3 (per-unit style on Party 2 to 4 or Player, solo attached) and the 2026-12-09 C19.
- **Why it is back.** The 2026-12-09 pass deferred stand-ins for party2 to party4 and the player, because
  each frame system's member layout would have to be imitated and judged by eye. PFE-5 adds weight: a solo
  player editing Party 3's own style in attached mode sees nothing change. TS-2 covers only the player row,
  and only on the classic look, where the real PlayerFrame exists.
- **Status:** still Deferred, for the owner. The stand-in is an older feature, and free placement stays
  the solo route (TS-7 documents it). **The GitHub issue the 2026-12-09 plan owed has not been filed**
  (none on the repo, checked 2026-12-14). The owner files it, or rules it out.

## Side findings (reported, left alone)

1. **The Forever preview may draw a cast target the live client never draws (X8).** `previewTarget`
   draws the sample on every client. Whether WoW Forever answers `UnitSpellTargetName` for a party member
   is unmeasured (FOREVER-20 records it). If FOREVER-20 records "the spell's name alone", the preview
   should stop drawing a target on Forever, through the per-client table `PREVIEW_PLAYER` already uses
   (`Compat.ClientKey()`, clients-§3), and the Cast Bars row's tooltip should say so. That is decided on
   evidence, not here.
2. **The empower events are registered on Forever** (carried from 2026-12-09, side finding 1). FOREVER-19
   now checks that the marks are inert there. The registration question (`modules/CastBars.lua:34`,
   clients-§4) stands.
3. **`modules/StandIn.lua:17-18`'s header** still says the secure buttons pin to the stand-in "out of
   combat, the only time test mode runs" (carried, comment-only).
4. **X4, the target uncolored, is not proposed.** It is the text's own color, a look the preview already
   shows wherever *Use class color* is off, so a sample for it adds nothing a player would judge.

## Upstream items

None. The sample rows used (`Sim.Sample()[1]`, `[2]`, the sample "you") exist at v1.133.0, and the kit's
secret simulator (TS-5) is already exposed as `T.secret` and `T.installSecretValue`.

## Deferred carry-overs

| From | Row | Reason |
|---|---|---|
| 2026-12-09 | TS-4 (solo attached shows party1 only) | carried as TS-8 above; issue still unfiled |

## Claude's calls (the open decisions, made here)

| Decision | Call | Why |
|---|---|---|
| Which unit is the out-of-range sample (TS-1) | **party4** | it is already the "odd one" (the interrupted cast, the player target), and it keeps party1, the solo stand-in's unit, at full opacity for placement and color judging |
| Which fade modes draw a sample (TS-1) | **Own range check only** | only that mode has a configurable look; *Copy party frame* copies the frame system's own alpha, which a preview cannot know, and FADE-4 pins the full-alpha preview |
| Held state words | **none** | preview-mode's *Exception*: the lock verbs take no state argument (anti-pattern #80) |
| New scenarios | **none** | no simulator (a MAY, LibKa0s#54) |
| New locale keys | **none** | TS-1 and TS-2 add no label; the sample names are library data and never pass `L` |
| `/pfe status` while previewing under Own | **unchanged ("off")** | status reports the live fade, which is suspended while previewing |
| Smoke row IDs | **FADE-11, PREV-13, FOREVER-25** | the next free number in each theme |
| Commit order for Phase 2b | TS-3, TS-4, TS-5 (suite-only), then TS-1, TS-2, then TS-6 with TS-7 | the pinning cases first; each fix with its own case, written red first where additive |
