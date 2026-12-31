# Test and sim mode re-look, 2026-12-31, second pass: fix list

No P1 and no new P2. One P3 row, comments only, is taken now. The one older P2 row stays for later, as the owner ruled.

## P3: depth

### TS-1. Six more comments still name the removed test mode (taken)

- **Gap.** This morning's TS-1 corrected `modules/StandIn.lua`'s header and missed the same words in
  `modules/Providers.lua` (lines 51, 281, 350, 352 and 429) and `modules/UnitButtons.lua:244`. Unlocking is the only
  preview.
- **Fix kind:** comments. No behavior changes, so no test and no smoke row. Both clients.

## P2: later

### TS-2. Solo and attached, the preview shows party1 only (later)

- **Question id:** `SIM:2026-12-09:TS-4`. The owner answered `leave` on 2026-12-31: not in this release. Nothing about
  it has changed since, so it is not asked again.
- **Closes:** C19 and Y3 on both clients.
- **Fix kind:** code, a change to what the addon draws: a stand-in per member. *Free placement* shows all five solo.

## Side findings (left alone)

1. FOREVER-20 and FOREVER-23 are signed, but what the client answered was never written into `docs/forever-quirks.md`.
   Only the owner knows what was seen. Carried from 2026-12-16.
2. The empower events are registered on WoW Forever too (`modules/CastBars.lua:30-37`). Harmless. Carried.

## Upstream items

None.

## Deferred carry-overs

TS-2 above.
