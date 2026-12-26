# Test and sim mode re-look, 2026-12-26: fix list

**Needs nothing.** No P1, no P2 and no P3 row. Since the 2026-12-16 re-look the preview gained no data set,
state or route: the lock now re-reads an open panel in place (N1), the placeholder cast icon is cropped
through the library (N2) and a toggle writes a `[TIMING]` line (N3). The unlock draws N1 and N2 on both
clients, a headless case pins each, and their smoke rows are signed. Every earlier data set still reaches
a renderer that reads it, no id changed and the Interface numbers are those the last re-look graded.

PartyFrameEnhanced has no sim mode (no `LibKa0s-Sim-1.0` session; a MAY, settled not adopted, LibKa0s#54)
and its test mode is the unlock preview (preview-mode's *Exception*), so "test / sim mode data" means the
unlock preview's data. Nothing in it needs regenerating for this release.

For the next `/dev-copilot:bump-version` Step 1b: this bundle supports **Current** for the preview data.

## Considered and not proposed

- **A case driving `/pfe unlock` (not the picker) with a page open and asserting `RefreshOptionsValues`
  rather than the structural refresh.** `tests/test_skin_picker.lua:465` pins the picker's route and the
  three other routes call the same `NS.SetByPath("locked")` → `setPreview` path; PANEL-18 reads it in game
  on Retail and FOREVER-28 on Forever. The value is a performance property, not something the preview
  draws.
- **A preview row for the `[TIMING]` line.** Debug output, not a display.

## Deferred carry-overs

- **TS-5 of 2026-12-16** (carried from 2026-12-14 TS-8 and 2026-12-09 TS-4): solo in attached mode the
  preview shows party1 only (Y3). Unchanged reason: a stand-in per member imitating each frame system's
  layout, judged by eye, deferred by the owner three times; free placement stays the documented solo
  route. The GitHub issue owed since 2026-12-09 is still unfiled (this run makes no GitHub writes).

## Side findings (carried, left alone)

From `docs/test-sim/2026-12-16/03_FIX_LIST.md`, re-checked and still as recorded: the fader's config
registered at file load (`core/FadeSetup.lua`) with no deviation row; FOREVER-20 and FOREVER-23's results
not written into `docs/forever-quirks.md`; the empower events registered on Forever;
`modules/StandIn.lua`'s header sentence on the secure buttons.

## Upstream items

None.

## Rulings (2026-12-26)

Lead's judgement under the owner's go-ahead (Ka0sAddonsCommonTasks docs/2026-12-26-RELEASE/TEST_SIM_RULINGS.md): Nothing proposed; Step 1b Current, citing this bundle.
