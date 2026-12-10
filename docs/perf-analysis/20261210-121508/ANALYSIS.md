# Analysis — 20261210-121508

- **Addon:** Ka0s Party Frame Enhanced 1.2.0 (record schema 2, client interface 16001 — WoW Forever)
- **Record validated:** dump `addon` = `PartyFrameEnhanced`, the repository this bundle sits in; dump
  `version` = `1.2.0`, matching `PartyFrameEnhanced.toc:5` (`## Version: 1.2.0`); dump `schema` = 2,
  matching the vendored `libs/LibKa0s/Perf.lua:54` (`lib.SCHEMA = 2`); dump `interface` 16001 is the
  Forever half of `PartyFrameEnhanced.toc:1` (`## Interface: 120105, 16001`). Both arms have frames
  (7463 and 5652), so the delta was computed rather than zeroed. Every rounded figure in
  [`report.md`](report.md) reconciles with the four-decimal figure in [`dump.json`](dump.json):
  39.7010 s → 39.7s, 187.9801 → 188.0 fps, 5.3197 → 5.32 ms/frame; 32.8320 s → 32.8s, 172.1491 →
  172.1 fps, 5.8089 → 5.81 ms/frame; −0.4892 → −0.49 ms/frame, which is also 5.3197 − 5.8089 exactly.
  The run log's `ENDED` lines carry the same rounded figures, and the report's empty bucket table
  matches the dump's `"buckets":{}`. `dump.json` is byte-identical to the dump line in the paste.
  Nothing failed.
- **Captured:** 2026-12-10 12:15 local (the record's `timestamp` 1796885108, which is when the run
  finished), label `2026-12-10 12:13`. The stamp is derived from that timestamp, not reconstructed.
- **Who / where:** Traxex (realm blank in the record), level 48 Hunter (the record's `spec` reads
  `Hunter`) · Desolace (no subzone) · solo
- **Delta:** −0.49 ms/frame — **backwards-signed and below the 0.5 ms/frame line: unresolved, and the
  sign says the environment moved** (see The arms)
- **Previous capture:** [20260918-104528](../20260918-104528/ANALYSIS.md)

## Headline

The first capture on WoW Forever and the first on 1.2.0, and it measured **nothing of the addon**:
`buckets` is `{}` in [`dump.json`](dump.json), so not one bracketed path ran in either arm, and the
accounted cost is **0 ms per second of combat**. That is the expected result, not a fault: the addon is
party-only (`core/Units.lua:51-53`), and a solo hunter never registers the unit events that every
bucket sits behind. The frame-time delta is −0.49 ms/frame, the suspended arm slower; with the addon
doing no bracketed work, that is close to an A/A reading of the instrument's noise on ~35 s Forever
arms. Nothing to act on for performance; the action is a Forever capture **in a party**.

## The arms

Both figures come from [`dump.json`](dump.json)'s `fps` block; the rounded forms are in
[`report.md`](report.md).

| Arm | Seconds | Frames | Avg fps | ms/frame |
|---|---|---|---|---|
| active (addon running) | 39.7010 | 7463 | 187.9801 | 5.3197 |
| suspended (addon inert) | 32.8320 | 5652 | 172.1491 | 5.8089 |
| **delta** (active − suspended) | +6.869 | +1811 | +15.831 | **−0.4892** |

The delta is **unresolved**: its magnitude is just under the ~0.5 ms/frame line below which
`performance-§8` says the instrument cannot see the addon, and its sign is **backwards** (the arm with
the addon inert ran slower), which `performance-§7` names as the tell that the environment moved
between the arms. Two more things weaken it:

1. **The floor is not calibrated for these arms.** The ±0.3 ms/frame run-to-run spread was measured
   on 60–80 s arms. These ran 39.7 s and 32.8 s, about half that, so the spread here is wider by an
   amount no capture has measured. 30–40 s is what a Forever arm can be for this owner, so this is a
   property of every Forever capture, not a fault of this one.
2. **There was nothing for the delta to find.** The buckets account for 0 ms in arm A. Suspend
   removed only the always-on wiring that waits for a party to form (`core/Units.lua:45-50` describes
   it; `modules/Providers.lua:386-391` registers the resolver's share of it), none of which had work
   to do solo. So this pair is close to an A/A test, and **−0.49 ms/frame is a reading of the noise**
   on short Forever arms: 8.4% of the suspended arm's 5.81 ms frame. It is worth keeping as a reference
   for the next Forever capture, which will need a delta well past 0.5 to mean anything.

The arms are unequal: B ran 6.869 s (17.3%) shorter than A and averaged 15.8 fps less.

## The buckets — what the addon actually cost

Every figure from [`dump.json`](dump.json)'s `buckets`; `ms/s` is `totalMs` over the **active** arm's
39.7010 s, as [`report.md`](report.md) computes it. Buckets nest — **do not sum the column**.

| Bucket | Calls | Total ms | ms/s | Max ms | Parent |
|---|---|---|---|---|---|
| `resolve` | — | — | — | — | none declared, a root (`core/PerfSetup.lua:38`); **absent: never fired** |
| `anchor` | — | — | — | — | none declared, a root (`core/PerfSetup.lua:39`); **absent: never fired** |
| `castEvent` | — | — | — | — | none declared, a root (`core/PerfSetup.lua:40`); **absent: never fired** |
| `castRender` | — | — | — | — | declares `within: castEvent` (`core/PerfSetup.lua:41`); **absent**, so the nesting was not observed |
| `castTick` | — | — | — | — | none declared, a root (`core/PerfSetup.lua:42`); **absent: never fired** |
| `targetEvent` | — | — | — | — | none declared, a root (`core/PerfSetup.lua:43`); **absent: never fired** |
| `targetTick` | — | — | — | — | none declared, a root (`core/PerfSetup.lua:44`); **absent: never fired** |
| `targetRender` | — | — | — | — | declares `within: targetTick` (`core/PerfSetup.lua:45`); **absent**, so the nesting was not observed |
| `petEvent` | — | — | — | — | none declared, a root (`core/PerfSetup.lua:46`); **absent: never fired** |
| `reskin` | — | — | — | — | none declared, a root (`core/PerfSetup.lua:47`); **absent: never fired** |

**Total accounted cost: 0 ms per second of combat.** There are no root buckets to sum and no nested
ones to exclude, and no bucket carries `observedMixed`, so there is no over- or under-bound to state.
The library creates a bucket only on its first `Perf.Note` (`libs/LibKa0s/Perf.lua:697-701`), and the
brackets record only while a window is open (`libs/LibKa0s/PerfSampler.lua:228` sets `P.on`, `:238`
clears it). An empty `buckets` therefore means no bracketed call ran inside either recording window.
That also explains the report: the nest footer is printed only when some bucket in the record nests
(`libs/LibKa0s/Perf.lua:303-319`), and with no bucket there is no footer. No per-call ratio exists.

**Why every bucket is absent: the run never passed the party-only gate.** Each module registers its
unit events only in a party:

- **Cast bars** (`castEvent`, `castRender`, `castTick`): `syncEvents` registers the
  `UNIT_SPELLCAST_*` events only when `Units.InParty()` is true (`modules/CastBars.lua:395-415`, the
  test at `:397`), and `shouldShow` hides every bar out of a party (`modules/CastBars.lua:88-96`, the
  test at `:91`). No event, so no `onEvent` (`:298-317`); no shown bar, so no `OnUpdate` tick
  (`:280-285`).
- **Target frames** (`targetEvent`, `targetTick`, `targetRender`): `UNIT_TARGET` is registered only in
  a party (`modules/TargetFrames.lua:306-320`, the test at `:308`), so `onEvent`'s bracket
  (`:273-280`) never ran, and the health ticker (`:180-192`) had no allowed, visible button to tick.
- **Pet frames** (`petEvent`): `UNIT_PET` and the pet health events are registered only in a party
  (`modules/PetFrames.lua:146-161`, the test at `:148`), so `onEvent` (`:108-120`) never ran. The
  hunter's own pet was out, but nothing was registered to see it.
- **Resolve and anchor** (`resolve`, `anchor`): `Providers.Resolve` opens its bracket before it
  checks whether it is asleep (`modules/Providers.lua:238-256`), so a resolve inside a window would
  have been noted even solo. None was. Nothing in a solo fight bursts a resolve (the roster handler
  returns early out of a party, `modules/Providers.lua:374-376`), and the `PLAYER_REGEN_ENABLED`
  request (`:390`) only queues a resolve for the next frame (`:65-69`), on the same combat edge that
  closes the window; the record says it landed outside it. In arm B `Resolve` returns at once while
  suspended (`:239`). A solo resolve finds itself asleep (`:205-207`), changes nothing and sends no
  `LAYOUT`, so `Anchor.Apply` (`modules/Anchor.lua:233-246`) had nothing to place.
- **Reskin**: no setting was changed during either arm.

The lead's note on the paste, from **diagnostics run after the run** (debug logging was turned on at
12:15:09, after the report), agrees: the frame resolve read `none` with EllesmereUI's raid frames
loaded and the provider on `auto`, `inParty=false`, and every element (cast bar, target and pet, for
player and party1–4) `shown=false`. Those lines describe the addon's state after the run, not during
it, and they are not part of [`report.md`](report.md).

## What the capture did not hold constant

From the context block and run log in [`report.md`](report.md):

- **Arm length.** A ran 39.701 s, B ran 32.832 s, 17.3% shorter. Both are about half the 60–80 s the
  resolution figure assumes, which is the practical ceiling on Forever.
- **The pulls.** Nothing ties the two arms to the same mob. A 16 s gap separates them (`Experiment A
  ENDED` 12:14:15, `Experiment B RECORDING` 12:14:31), with the suspend landing at 12:14:20.
- **No `/reload` and no zone change.** One `run started` banner and no world transition in the log.
  The `where:` line is taken once, at 12:13:26, so arm B's zone is inferred from the absence of a
  transition.
- **Solo, open world, both arms.** Desolace is a quiet zone, as `performance-§7` asks. Solo is also
  why the addon had nothing to do.
- **The suspend is clean in the log.** `addon SUSPENDED — inert` before arm B armed, and `addon
  RESUMED — events and frames restored` before the save, as `performance-§6` requires. The record
  carries one aggregate `buckets` object for both arms, so "arm B contributed nothing" is shown here
  only in the trivial sense that nothing contributed at all.
- **Not recorded:** the frame system and anchor mode (the label is the default timestamp). The
  post-run note supplies the frame system (EllesmereUI raid frames, provider `auto`).

## What moved

Compared against [20260918-104528](../20260918-104528/dump.json) on `ms/s` and per-call ratios. This
comparison is **close to meaningless**, and the table says why: different client (Forever 16001
against Retail 120100), different addon version (1.2.0 against 0.1.0), different class and level
(level 48 hunter against level 90 Protection Paladin), and solo against a party of five. Under the
party-only rule a solo run cannot exercise any path the previous capture measured.

| Figure | 20260918-104528 | 20261210-121508 | Movement |
|---|---|---|---|
| Accounted cost | 0.800 ms/s | 0 ms/s | the paths did not run (solo, party-only) |
| Buckets present | 6 of 10 | 0 of 10 | every bucket gone |
| Frame time, active arm | 16.9015 ms | 5.3197 ms | different client and machine load; not comparable |
| Frame-time delta | +0.8864 ms/frame | −0.4892 ms/frame | both about the pulls, not the addon |

- **No per-call ratio can move**: there are no calls. `targetTick`'s 0.0706 ms per pass, `castTick`'s
  0.0041 ms per call and the rest of the previous baseline stand untested on 1.2.0 and on Forever.
- **The four in-game captures' deltas now read +1.63, +1.45, +0.89 and −0.49 ms/frame.** The bracketed
  cost explained about 1.5% or less of each of the first three; this one has zero bracketed cost and
  still moved 0.49. Across the store, the delta has never tracked the addon.
- **20260918-104528's Action 1 cannot be done as written.** It asked for a solo capture to confirm the
  ticker renders at most one target button per pass. Under the party-only rule (`dc0b37a`, which
  landed after the solo 20260915-161824 capture and before both 2026-09-18 captures), a solo run
  renders none, and this capture shows exactly that: no `targetTick` at all. The check now needs a
  party of two, where at most two rows can have a target.

## Actions

1. **Take the next Forever capture in a party, ideally with a pet class in it.** A party of two or more
   on Forever is the only way any of the ten buckets can fire, and a hunter or warlock member makes
   `petEvent` fire too. Put the setup in the label, e.g. `/pfe perf start party ellesmere attached`.
   Arms of 30–40 s are fine; judge the delta against this capture's −0.49 ms/frame noise reading
   rather than the 60–80 s floor. **New here** for Forever; it also carries forward 20260918-104528's
   Action 4 (measure the pet path), still open: `petEvent` has never fired in four captures.
2. **Retire the solo hidden-button check and re-state it for a party of two.** 20260918-104528's
   Action 1 asked for `targetRender` per `targetTick` ≤ 1 solo; under the party-only rule solo renders
   nothing. In a party of two the bound is ≤ 2 per pass. **Carried forward from 20260918-104528,
   re-scoped here.**
3. **Find out how many party cast bars actually showed** with `/pfe debug on` during a party pull, to
   tell "followers rarely cast" from "party bars aren't registering" (`castTick` read under one bar
   per frame in both 2026-09-18 party captures). **Carried forward from 20260918-104528's Action 2**,
   still untracked in an issue.
4. **Treat a solo capture as a no-op for this addon.** A solo run can only produce `"buckets":{}`, so
   it measures the instrument, not the addon. The store README's capture advice already says the
   useful arm is a party pull; this capture is the evidence. **New here**; documentation only, no code
   change.

**Reference for Forever (no addon work, ~35 s arms):** delta −0.4892 ms/frame on a 5.81 ms frame,
with the addon doing no bracketed work. A future Forever delta no larger than this in magnitude says
nothing about the addon.
