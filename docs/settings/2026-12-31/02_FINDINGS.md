# Settings review 2026-12-31: findings

## Coverage now

51 elements and knobs. 27 are reached by a settings row, 4 by a skin token alone, 1 by a library row, 1 is on the skin
gate's allow-list, 1 does not apply, and 17 are covered by the 13 rows of `## Fixed by design`. No element is left with no
control and no register row. The totals are the same on both clients, except that the empower-stage lines exist on Retail
only.

No register row's *Re-open when* has fired.

## Missing (SC)

None. The settings mark beside a free stack's name (element 51) is new. It wears the skin's own tokens, and its size is
the one the library's strip marks have, so it needs neither a setting nor a register row.

## Misplaced (SL)

None. The four new rows sit where the final layout of 2026-12-30 puts them, each beside the row that grays it or that it
belongs to. No tab passes a ceiling.

## Badly worded (SR)

None. All 94 tooltips this addon writes were read as the hover draws them. Each says what its setting changes. Every one
that is not a color says its default once, and that default equals the stored one. The new label fits its budget.

## Upstream items

- **U-1**, carried from 2026-12-30 (LibKa0s, options-ui-§32 and §33): *Background color* says only "The background color.",
  and the *Skin* tab's rows have no default sentence. Other addons' reviews already ask the owner to report it.

## Side findings

- The empower events are still registered on WoW Forever (`modules/CastBars.lua`), where they never fire. It costs nothing
  in play and was recorded before.

## Taste notes

- *Interrupt hold duration (seconds)* also holds a cast that failed. Its tooltip says so, as *Interrupted color*'s does.
- *Anchor mode* and *Frame system* still say "element", where one row speaks of all three displays or of any one of them.

## For another part

None: all three parts ran.

## Carried forward

| Item | Ruling | Reason |
|---|---|---|
| D-1 to D-11 of 2026-12-30 | built | Nothing was left unruled, so no question moves here. |
| The four *keep* rulings that review carried (*Show shield* on Icon, *Match party frame width* dimmed, the place of the update interval, *Frame strata* under *Party frames*) | keep | Unchanged. |
