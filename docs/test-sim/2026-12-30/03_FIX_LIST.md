# Test and sim mode re-look, 2026-12-30: fix list

No P1. Two P2 rows are taken now; one older P2 row stays for later.

## P2: a player-visible gap

### TS-1. No cast bar placeholder has a long spell name (taken)

- **Closes:** C9 on both clients.
- **Gap.** `modules/CastBars.lua:58-64` gives every bar a short label, so a player setting width, font size or *Show
  time left* cannot see where a long name is cut before the time.
- **Fix kind:** data. party3 reads *Preview cast with a long spell name*. party1 keeps the short label, because it is
  the only bar the stand-in shows solo.
- **Files:** `modules/CastBars.lua`, `locales/enUS.lua`, `tests/test_castbars.lua`.
- **Test:** `castbars: the preview's party3 cast has a long spell name, beside its time and off with Show spell name`.
- **Smoke:** PREV-10 and CAST-14 (Retail), FOREVER-17 and FOREVER-25 (Forever), amended and reopened.

### TS-2. On Retail no target placeholder has a long name (taken)

- **Closes:** T8 on Retail. Forever's two-word sample name already reached the cut.
- **Fix kind:** data. party3's friendly NPC reads *Preview target with a long name*.
- **Files:** `modules/TargetFrames.lua`, `locales/enUS.lua`, `tests/test_targetframes.lua`.
- **Test:** `targetframes: the preview's party3 target has a long name beside its percent, on both clients`.
- **Smoke:** PREV-11 (Retail) and FOREVER-17 (Forever), amended and reopened.

### TS-3. Solo and attached, the preview shows party1 only (later)

- **Question id:** `SIM:2026-12-09:TS-4`, the first bundle that listed it (then 2026-12-14 TS-8 and 2026-12-16 TS-5).
- **Closes:** C19 and Y3 on both clients.
- **Gap.** Out of a party the stand-in stands for party1 alone (`modules/Preview.lua:64-84`), so attached placeholders
  for party2 to party4 are never seen solo, nor is a style of their own.
- **Fix kind:** code, a change to what the addon draws: a stand-in per member, laid out the way EllesmereUI, raid-style
  and classic each lay out a party.
- **Why later.** It is new drawing, judged by eye on three frame systems, and it has been deferred in every bundle.
  *Free placement* shows all five solo, and `docs/settings-panel.md` says so.

## Trade-offs

- **A long label on one unit, not on all.** The other bars keep a name that fits, so both looks show at once.
- **Tuned to the default size.** Both labels are longer than their bar at the default width and font size. A bar made
  much wider shows them whole, which is also what a live name would do. The cut itself is the client's, so only a smoke
  check can see it.
- **party3's sample cast target may be cut away** with *Show cast target* on. party1 and party2 still show it.
- **Five signed smoke checks reopen,** because what they tell the owner to expect has changed.

## Side findings (left alone)

1. FOREVER-20 and FOREVER-23 are signed, but what the client answered was never written into `docs/forever-quirks.md`
   (`:327-331` still list both as open). Until it is, nobody can say whether Forever's sample cast target matches
   the live game. Carried from 2026-12-16.
2. The empower events are registered on Forever (`modules/CastBars.lua:43`). Carried; the settings review of 2026-12-30
   asks about the matching setting rows.
3. `modules/StandIn.lua:17-18` still says "test mode". Comment only, carried.
4. Several open settings questions of 2026-12-30 (raid marker size, interrupt hold and fade time, the empower rows on
   Forever) change what is drawn or configured. Whichever are built owe a look at this data in the same change.

## Upstream items

None.

## Deferred carry-overs

TS-3 above. Its GitHub issue is still not filed; this run writes nothing to GitHub.
