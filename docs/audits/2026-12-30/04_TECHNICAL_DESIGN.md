# 04 - Technical design

Nothing here changes stored data. Only PFE-39 changes what a player sees.

## PFE-40: make step 6 able to fail

- **Before.** The case proves the client has nobody to dispatch to, and reaches one handler of one event.
- **After.** The baseline keeps the raw registrations beside `R_on`. While disabled, the case sends each distinct client event to its
  registrant with `mocks.__fireUnconditional`, asserts at least 1 per event by name, `PLAYER_REGEN_DISABLED` among them,
  then asserts zero writes, zero lines and zero frame shows. The empty-registry assertion stays.
- Bus messages return 0 from that function, so the case leaves them out of the per-event count, or calls their handlers directly.
- The falsification comment names a real mutation: a write added to `onCombat` in `modules/Preview.lua` with its preview
  guard removed. Watch it go red once.

## PFE-39: a settings mark on the holders

- **Before.** An unlocked free-placement stack shows a plate and its name. A right-click does nothing.
- **After.** The catalog `settings` mark (already declared in `CLAUDE.md`) sits beside the name. Clicking it, or right-clicking the
  name or the plate, opens that feature's page: Cast Bars, Target Frames or Pet Frames.
- `Helpers.OpenOptionsPanel(pageKey)` already takes a page and carries the library's combat refusal. `NS.OpenOptionsPanel`
  (`settings/OptionsSetup.lua:216`) passes none today, so it forwards one.
- The mark is a child of `holder.grip`, shown and hidden with it, tinted from the header marks' tokens, with a tooltip.
  The elements keep their own clicks; only the strip answers the right-click.
- With no library, `NS.Icon` answers nil and no mark is drawn.
- **Alternative.** A `standalone-windows` waiver row naming the three holders. No code changes.

## PFE-41: the fixed-by-design register

- **Before.** `docs/settings-panel.md` ends at Profiles.
- **After.** It ends in `## Fixed by design`, one table with the six columns of `options-ui-§27`, each row with a reason, a
  re-open trigger and a ruling.
- The rows need the owner's rulings, so they come from a coverage run. Likely candidates, for that run to judge: the 0.5 s
  interrupt hold and 0.3 s fade, the stage mark width, and the Copy party frame opacity on the classic layout.

## PFE-42: four stale statements

- **Before.** The lines cited in `03_EVIDENCE.md`.
- **After.** Add *Tool window scale* to the General row and to the `settings/General.lua` header sketch. In the hub, say
  "`LibKa0sForever.xml` and the files it lists". Add `pre-release-checklist/` to the frozen list.

## PFE-27: hub length

- **Before.** 474 lines, with Taint Notes at 60.
- **After.** Taint Notes moves whole to `docs/taint.md`, leaving a short summary and one link; its Conditional row changes to
  *Present*. The hub lands near 425 lines. No rule text is lost.
