# Test and sim mode re-look, 2026-12-09: fix list

Phase 2a. Nothing here is executed until the owner approves it (in this conversation, or by `execute`
once approved). Rows are ranked by priority; IDs are stable.

**No P1.** Nothing on a preview surface is wrong or unsafe: no missing refusal, nothing sent, nothing
written from the preview beyond the `locked` row itself, every field the placeholders set is still read,
and every id Retail draws resolves there. The one currency question (the cast icon on Forever) has no
evidence of an error, only no offline way to check it, so it is a smoke row (TS-6).

## P2: a player-visible gap

### TS-1. The cast-state colors are never drawn by the preview

- **Closes:** C3, C4 (Retail), C5, C6 in `02_COVERAGE.md`.
- **Gap.** The cast placeholder is the same plain, interruptible cast on all five units
  (`modules/CastBars.lua:299-312`). A player who changes *Channel color*, *Empowered color*, *Can't be
  interrupted color* (and its shield) or *Interrupted color* on the Cast Bars page sees nothing change
  while unlocked; the four rows are only visible once a party member actually channels, empowers, casts
  something uninterruptible or is interrupted (CAST-3 to CAST-5, SKIN-34).
- **Fix kind:** data in the unlock preview's cast set.
- **Proposal.** Give each unit its own placeholder state, through the same paint (`applyFill` and
  `stop`'s hold paint), static and full:

  | Unit | Placeholder | Fill | Text |
  |---|---|---|---|
  | party1 | plain cast (unchanged: the one the stand-in shows solo, and what `test_preview_standin:253` pins) | normal cast color or class color | `Preview cast`, `1.2` |
  | party2 | channel | channel color | `Preview channel` |
  | party3 | can't be interrupted | uninterruptible color, the shield shown per `showShield` | `Preview cast` |
  | party4 | interrupted, held (no countdown, no fade) | failed color | the client's `INTERRUPTED` (as live) |
  | player | empowered on Retail; plain cast on Forever | empower color | `Preview empower` |

  The Forever arm is gated by the addon's own client check (`NS.Compat`), not by a runtime hide, because
  the empowered cast does not exist there (§1.4).
- **Files:** `modules/CastBars.lua` (`renderPreview`), `locales/enUS.lua` (two new labels, in key order),
  `tests/test_castbars.lua`, `tests/test_preview_standin.lua` (unchanged party1), `docs/smoke-tests.md`,
  `docs/scope.md` (one line on what the preview shows).
- **Characterization test:** `castbars: preview draws each cast state on its own unit` asserting per
  unit the fill color equals `channelColor`/`uninterruptibleColor`/`failedColor`/`empowerColor` (Retail
  profile) and party4's text equals the client's interrupted word, shield alpha 1 on party3 with
  `showShield` and 0 without. `-- red under: renderPreview painting the plain cast on every unit.` A
  Forever-profile assertion that the player row is a plain cast.
- **Test churn:** `tests/test_castbars.lua:209` asserts `party3` reads `Preview cast`: still true under
  the table above. `tests/test_class_color_preview.lua:74,90` read the class color on party1 (unchanged).
- **Smoke row owed:** PREV-10 (Retail): unlocked in a party of five, or in free placement solo, each bar
  shows its state in its own color, and changing each of the four colors repaints its bar live. FOREVER-17
  (TS-6) reads the Forever arm.
- **Clients:** both (empower Retail only).
- **Trade-off stated.** Solo in attached mode only party1 shows (TS-4), so a solo player sees the
  variety only in free placement. A held state word (`/pfe unlock channel`) would show one state on
  demand everywhere, but preview-mode's exception forbids a `test` verb for this addon and is silent on
  any other spelling (gap filed); per-unit variety needs no new verb.

### TS-2. The target frame's neutral, friendly and player-class colors are never drawn

- **Closes:** T2, T3, T4.
- **Gap.** `previewColors` (`modules/TargetFrames.lua:108-120`) paints every placeholder hostile while
  *Color by reaction* is on. *Neutral color* and *Friendly color* change nothing while unlocked, and a
  player target's class color (reaction on) is never shown.
- **Fix kind:** data in the unlock preview's target set.
- **Proposal.** Per unit, with *Color by reaction* on: party1 hostile (unchanged), party2 neutral, party3
  friendly, party4 a player target in its class color, player hostile. With reaction off, every unit
  keeps today's fill (the class color resolves the player's class, options-ui-§17). party4's class: the
  class of the library's sample row TS-3 names (so the color and the name agree), else the player's own.
- **Files:** `modules/TargetFrames.lua` (`previewColors`, `paintPreview`), `tests/test_targetframes.lua`,
  `tests/test_class_color_preview.lua` (the reaction-on case reads party1: unchanged).
- **Characterization test:** `targetframes: preview draws hostile, neutral, friendly and a player's
  class with reaction on` asserting each bar's color against the swatch. `-- red under: previewColors
  returning hostileColor for every unit.`
- **Test churn:** `tests/test_targetframes.lua:347` (party1: unchanged); `tests/test_class_color_preview.lua:152-170`
  (party1 hostile: unchanged).
- **Smoke row owed:** PREV-11 (Retail): unlocked, the four target placeholders read red, yellow, green
  and a class color; each swatch repaints its bar live.
- **Clients:** both.

### TS-3. A long name and the client's name shape are never drawn on a target placeholder

- **Closes:** T8, T9.
- **Gap.** *Preview target* is short and the same on both clients, so the player cannot see, before a
  live party, how a real name sits between the bar's left edge and the percent: a long name cut with an
  ellipsis, or a Forever *First Surname* pair (forever-quirks-§4). Tested headless only
  (`tests/test_targetframes.lua:175,184,192`) and on Forever in game (FOREVER-8).
- **Fix kind:** data in the unlock preview's target set (party4's player target from TS-2).
- **Proposal.** party4's label is the sample hunter's character name from `Sim.Sample(client)` (LibKa0s
  `docs/api/Sim/version-7.3.12.5-docs.md`, *Sample characters*), shaped by the addon's own name read: on
  Retail the name alone (no realm, as live), on Forever *First Surname*. That is a named sample person
  from the library, which preview-mode, *Sample characters*, rule 6 requires and allows; with the library
  absent the label falls back to *Preview target* (the rule's degraded path: unnamed rows).
- **Files:** `modules/TargetFrames.lua`, `tests/test_targetframes.lua`, `tests/test_sample_names.lua`
  (its header says the addon draws no sample person: one line changes), `docs/smoke-tests.md`.
- **Characterization test:** `targetframes: party4's placeholder is the library's sample hunter in the
  client's name shape` asserting the label equals `Sim.Sample("retail")` hunter name (Retail profile)
  and the two-word pair (Forever profile), and `Preview target` when `LibKa0s-Sim-1.0` is absent.
  `-- red under: a literal label, or the realm left on.`
- **Smoke row owed:** folded into PREV-11 (Retail: the name, no realm) and FOREVER-17 (the two-word name,
  cut inside the frame).
- **Clients:** both.
- **Open decision:** whether a sample person belongs on the preview at all (recommended: yes, one, on
  party4 only), or whether a long placeholder label (`Preview target with a long name`) is enough.

### TS-4. Solo in attached mode, the preview shows one unit (Deferred, recommended)

- **Closes:** C19 (and widens TS-1 and TS-2 to solo attached play).
- **Gap.** Out of a party the stand-in stands in for party1 only (`modules/Preview.lua:79-81`,
  `modules/Providers.lua:251`), so a player arranging attached elements solo sees one set; the full
  party of five (and your own row on raid-style or EllesmereUI) is seen only in a real party (PREV-2) or
  in free placement.
- **Fix kind:** data (stand-ins for party2 to party4 and the player), a sizable change: each frame
  system's member layout (classic's column, raid-style's grid and its Edit Mode options, EllesmereUI's
  configured spacing) would have to be imitated, and the stand-in spec
  (`docs/superpowers/specs/2026-09-15-test-mode-design.md` §3) widened.
- **Recommendation:** Deferred, with free placement as the solo route, and a GitHub issue filed. Reason:
  the cost is a new layout imitation per frame system, each judged by eye in game, for a view a
  follower dungeon already gives.
- **Clients:** both.

## P3: depth

### TS-5. The pet placeholder and the placeholder skulls are not asserted

- **Closes:** P1, P2, and the preview half of T10 and P4 (`K` added beside `U`).
- **Gap.** No case asserts the pet placeholder's label (`Preview pet`), its 80% (100% with *Update
  health* off) and its percent per `showPercent`, nor that the target and pet placeholders carry the
  skull (`PREVIEW_MARKER`) and hide it with *Show raid marker* off. A broken pet preview stays green.
- **Fix kind:** suite-only.
- **Files:** `tests/test_petframes.lua`, `tests/test_targetframes.lua`.
- **Characterization tests:** `petframes: preview shows every allowed button with placeholder content`
  (label, 80%, `showPercent` off clears the percent, *Update health* off reads 100%) and `preview: the
  target and pet placeholders carry the skull, and none with Show raid marker off`. These pin existing
  behavior, so they pass first; each carries the mutation that reddens it (`-- red under: paintPreview
  passing 65 for the pet`, `-- red under: dropping SetRaidTargetIconTexture from paintPreview`) and is
  verified red by that mutation (testing-§12).
- **Smoke row owed:** none (PREV-1 covers it in game).
- **Clients:** both (suite runs under both profiles).

### TS-6. No Forever smoke row reads the preview's placeholders, so the cast icon id is unchecked there

- **Closes:** the Forever half of C11, and the in-game read §1.4's currency check owes.
- **Gap.** FileDataID 135907 (`spell_holy_flashheal.blp`) resolves in the Retail file list but cannot be
  checked offline for the Forever client; FOREVER-10 checks the stand-in only. clients-§6 asks every
  check to name its client.
- **Fix kind:** smoke.
- **Smoke row owed:** FOREVER-17 (Forever): solo, `/pfe unlock` → party1's cast bar shows the Flash Heal
  icon (not a blank square or a question mark), *Preview cast* and `1.2`; the target placeholder 65%
  with a skull; the pet placeholder 80% with a skull; with TS-1 and TS-3 landed, in free placement the
  player's bar is a plain cast (no empower on Forever) and party4's target reads a two-word name cut
  inside the frame. Result blank.
- **Files:** `docs/smoke-tests.md` (the row, the index's FOREVER range).
- **Clients:** Forever.

### TS-7. The combat paths run on local secret sentinels, and the pet path on none

- **Closes:** P6 (`—` to `K`), and deepens C5, T13, G5.
- **Gap.** Every secret case builds its own sentinel (`tests/test_castbars.lua:164`,
  `tests/test_targetframes.lua:220,253`, `tests/test_rangefade.lua:123,139,355`). The kit's simulator
  (`tests/_kit/secrets.lua`, `Kit.secret`, `Kit.installSecretValue`) traps indexing, field assignment,
  calls and wrapper comparison as well, and restores the global it replaced. The pet frame's name and
  health path (`modules/PetFrames.lua:52-63`) has no secret case at all; it shares
  `UnitButtons.RenderHealth` with the target, but its own `paintAll` and `logPet` are not driven.
- **Fix kind:** suite-only.
- **Proposal.** Add `petframes: a secret pet name and health go to the widgets untouched` on
  `Kit.secret` (assert through `Kit.reveal` what the bar and text were handed, and that `logPet`'s
  `SafeToString` is what reaches the console). Move the castbars and targetframes secret cases to
  `Kit.secret` with `Kit.installSecretValue`'s restore in teardown; leave the range-fade and stand-in
  cases on their sentinels (their traps are already specific to what they pin).
- **Characterization test:** the new pet case, `-- red under: a truth test or a concatenation of the pet
  name in paintAll or logPet`. The moved cases keep their own `red under:` lines.
- **Test churn:** the moved cases change their setup only; their assertions stay.
- **Smoke row owed:** none (UNIT-2 and FOREVER-16 cover combat in game).
- **Clients:** both.

### TS-8. Docs for the store and the preview's content

- **Fix kind:** doc.
- **What.** Register `docs/test-sim/` once in `docs/ARCHITECTURE.md` → `## Documentation map` as a
  repo-own frozen store (documentation-§3); with TS-1 to TS-3 landed, say what the preview draws per
  unit in `docs/scope.md` and the README's unlock paragraph (`README.md:42`); `docs/testing.md`'s suite
  rows; regenerate `docs/test-cases.md` and the README badge when the case count moves (testing-§5).
- **Clients:** both.

## Side findings (reported, left alone)

1. **The empowered cast on Forever (clients-§4, clients-§6).** `modules/CastBars.lua:34` registers the
   three `UNIT_SPELLCAST_EMPOWER_*` events and the Cast Bars page shows *Empowered color*
   (`settings/CastBars.lua:53`) on both clients, while the class that empowers does not exist on WoW
   Forever and whether those events exist there is unmeasured (forever-quirks-§2 lists the entry as
   *assumed*). `docs/smoke-tests.md` *Before you start* says nothing is absent on either client. Owed
   elsewhere: a Forever probe of the events, then either a `Compat.ForClient` gate on the registration
   and a `clients = { "retail" }` on the row, or a recorded reason they stay. A settings-rework or audit
   item, not this command's.
2. **`modules/StandIn.lua:17-18`'s header** still says the secure buttons pin to the stand-in "out of
   combat, the only time test mode runs"; there is no test mode, only the unlock preview. Comment-only.

## Upstream items

None. The addon uses no step panel, strip or simulator. The sample row TS-3 reads exists at v1.129.0
(`Sim.Sample`, Sim minor 3+). The kit's secret simulator (TS-7) exists at kit revision 38.

## Deferred carry-overs

None: this is the first `docs/test-sim/` bundle, and no release answer exists yet.

## Standard gaps filed with this run

Written to the run's gaps file (Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/plan-data/gaps/PartyFrameEnhanced.md`):

1. preview-mode, *Kept current at every release*, *Coverage*, asks only that elements the preview
   **draws** appear in the placeholder data; it is silent on a configurable state (a meaning color, a
   reaction color) that the preview never draws, which is exactly TS-1 and TS-2.
2. preview-mode's *Exception* removes the `test` verb from an addon whose unlocked view is its preview,
   and nothing gives such an addon a sanctioned way to hold a placeholder state on demand (the
   command's preferred "held state word"); TS-1 works around it with per-unit variety.

## Open decisions (for the owner)

1. Take TS-1 (cast states per unit) now? Recommended: yes, with the unit table above.
2. Take TS-2 (reaction colors per unit) now? Recommended: yes.
3. TS-3: one library sample person on party4's target placeholder, or a long placeholder label?
   Recommended: the library's sample hunter.
4. TS-4: defer with an issue (recommended), or build the party2 to party4 stand-ins now?
5. TS-5, TS-6, TS-7, TS-8: take all four (recommended).
6. Spelling of the two new labels: `Preview channel` and `Preview empower` (recommended), or reuse
   `Preview cast` on every bar and let the color carry the state.
