# Settings review 2026-12-31, second pass: findings

## Coverage now

The same as the first pass: 51 elements and knobs. 27 are reached by a settings row, 4 by a skin token alone, 1 by a
library row, 1 is on the skin gate's allow-list, 1 does not apply, and 17 are covered by the 13 rows of
`## Fixed by design`. None is left with no control and no register row, on either client.

Every register row still names code that exists, and no *Re-open when* has fired.

## Missing (SC)

None.

## Misplaced (SL)

None. The fullest section holds 9 rows and the fullest tab 4 sections, against ceilings of 12 and 6.

## Badly worded (SR)

### General > All elements

- **SR-1.** *Frame strata* (`general.strata`, `settings/General.lua:214`) says its default in the middle of its tooltip:
  "... Pick a higher layer if something hides them. Default: Match party frames. The layer this frame draws in. Background
  and Low draw under most of the interface, ..." Rule: options-ui-§32 puts the default after everything that says what the
  row changes, and only the fixed tails after it (#146). Kind: wording. The three sentences about layers are the library's
  strata tooltip, which frame-layering-§1 requires. They stay whole. Only the default moves behind them. It is the one row
  of the panel with this order, and the first pass missed it.

## Upstream items

- **U-1**, carried from 2026-12-30 (LibKa0s, options-ui-§32 and §33): *Background color* says only "The background color.",
  and the *Skin* tab's rows have no default sentence. Other addons' reviews already ask the owner to report it.

## Side findings

- The empower events are still registered on WoW Forever (`modules/CastBars.lua`), where they never fire. Carried, and
  recorded before.

## Taste notes

- *Interrupt hold duration (seconds)* also holds a cast that failed. Its tooltip says so. Carried.
- *Anchor mode* and *Frame system* still say "element". Carried.

## For another part

None: all three parts ran.

## Carried forward

| Item | Ruling | Reason |
|---|---|---|
| The four *keep* rulings carried since 2026-12-30 (*Show shield* on Icon, *Match party frame width* dimmed, the place of the update interval, *Frame strata* under *Party frames*) | keep | Unchanged. SR-1 is about the row's words and not its place. |
