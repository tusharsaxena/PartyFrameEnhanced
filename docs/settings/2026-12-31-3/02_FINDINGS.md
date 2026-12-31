# Settings review 2026-12-31, third pass: findings

## Coverage now

The same as the second pass: 51 elements and knobs, none without a control or a register row on either client.

## Missing (SC)

None.

## Misplaced (SL)

None.

## Badly worded (SR)

None. The second pass's SR-1 is built.

## Upstream items

- **U-1**, carried from 2026-12-30 (LibKa0s, options-ui-§32 and §33): *Background color* says only "The background color.",
  and the *Skin* tab's rows have no default sentence.

## Side findings

- The empower events are still registered on WoW Forever (`modules/CastBars.lua`), where they never fire. Carried.

## Taste notes

- *Interrupt hold duration (seconds)* also holds a cast that failed. Its tooltip says so. Carried.
- *Anchor mode* and *Frame system* still say "element". Carried.

## For another part

None: all three parts ran.

## Carried forward

| Item | Ruling | Reason |
|---|---|---|
| The four *keep* rulings carried since 2026-12-30 | keep | Unchanged. |
