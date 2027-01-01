# Test and sim mode re-look, 2026-12-31: fix list

No P1 and no new P2. Two P3 rows, both text, are taken now. The one older P2 row stays for later, as the owner ruled.

## P3: depth

### TS-1. The stand-in's header still says "test mode" (taken)

- **Gap.** `modules/StandIn.lua:18` named a test mode this addon has not had since unlocking became the preview. Side
  finding 3 of 2026-12-30, carried since 2026-12-16.
- **Fix kind:** a comment. No behavior changes, so no test and no smoke row. Both clients.

### TS-2. The scope page leaves out the stacks' settings mark (taken)

- **Closes:** N8's doc side. PFE-39 added the gear and the right-click to the unlocked view, and `docs/scope.md`'s
  *Unlocked* paragraph lists everything else that view shows.
- **Fix kind:** a doc line. Its smoke row, PREV-14, exists already and is owed. Both clients.

## P2: later

### TS-3. Solo and attached, the preview shows party1 only (later)

- **Question id:** `SIM:2026-12-09:TS-4`. The owner answered `leave` on 2026-12-31: not in this release. Nothing about
  it has changed since, so it is not asked again.
- **Closes:** C19 and Y3 on both clients.
- **Fix kind:** code, a change to what the addon draws: a stand-in per member.
- *Free placement* shows all five solo, and `docs/settings-panel.md` says so.

## Trade-offs

- **No sample at the largest marker size.** The preview draws the size the player has set, so the slider shows its own
  extremes. A sample fixed at 64 px would show a look nobody chose.
- **No way to play the hold or the fade while unlocked.** Both are transitions. Looping them would make the held
  placeholder come and go under the pointer of a player placing it. CAST-15 reads them on a real cast.

## Side findings (left alone)

1. FOREVER-20 and FOREVER-23 are signed, but what the client answered was never written into `docs/forever-quirks.md`,
   which still lists both as open. Only the owner knows what was seen. Carried from 2026-12-16.
2. The empower events are registered on WoW Forever too (`modules/CastBars.lua:30-37`). Harmless: a refused
   registration is caught, and no spell is empowered there. Carried.

Side finding 4 of 2026-12-30 is closed: the settings it named are built, and this run looked at their data.

## Upstream items

None.

## Deferred carry-overs

TS-3 above. Its GitHub issue is still not filed; this run writes nothing to GitHub.
