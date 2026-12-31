# Test and sim mode re-look, 2026-12-31: inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.1.1), run by `/dev-copilot:wow-pre-release` on
`feat/2026-12-30-pre-release` at `8274acb`.

**Scope.** The whole addon. Every change under `core/`, `modules/`, `settings/`, `defaults/` and `locales/` since
[2026-12-30](../2026-12-30/01_INVENTORY.md) (`24d5108`) was read. The preview's data sets were read again whole. The
rows of the five earlier bundles that no change touches are carried by reference.

## Inputs

| Input | Value |
|---|---|
| Standard | **v2.153.1**, from the sibling `../WowAddonStandards` checkout: clean, HEAD `2a41941` equal to `git ls-remote origin master`. The same commit as on 2026-12-30, so no rule moved. |
| Vendored LibKa0s | **v1.151.1** (v1.150.0 on 2026-12-30). Between the two tags no Sim, Skin or fade file changed; the save box is a settings control. |
| Clients | `retail+forever`. TOC `## Interface: 120107, 16001`, unchanged. |
| Documented deviations | The one new row is about offline perf ceilings, not the preview. |
| Last release answer | `docs/automated-tests/20261226-134101/ANALYSIS.md`: Current. |
| Owner's answers | One: `SIM:2026-12-09:TS-4` is `leave`, "not in this release". It is filed for the fixes step. |

## What changed since 2026-12-30

| Commit | Change | Touches the preview? |
|---|---|---|
| `e90a059` | LibKa0s v1.151.1 | no |
| `8fd139a` | a settings mark beside each free-placement stack's name, and a right-click on its strip | yes: shown only while unlocked (N8) |
| `4e7b85e`, `c65872c`, `7156e30` | docs, a comment, an unused constant | no |
| `736b7f5` | *Interrupt hold duration* and *Cast fade duration* | no: both time a transition (N6, N7) |
| `96c30dd` | *Marker size* on target and pet frames | yes: the sample skulls take it (N5) |
| `23bdb75` | *Show empower stages* and *Empowered color* absent on WoW Forever | no: Forever's preview already draws a plain cast there |
| `07eff39` to `0f5c808` | wording and graying in the panel; three opacities read as percentages | no: the same values are stored |
| `58034b1` to `eaea157` | debug lines and report rows | no |

## 1.1 What the addon draws: new rows

| # | Feature | What the player sees | Source |
|---|---|---|---|
| N5 | *Marker size*: 0 (the bar's height) up to 64 px, per unit | the raid marker grows around its point | `modules/Element.lua:202-204` |
| N6 | *Interrupt hold duration*: 0 to 3 s | how long an interrupted bar stays | `modules/CastBars.lua`, `stop` and `tickHolding` |
| N7 | *Cast fade duration*: 0.1 to 2 s | how long a bar takes to fade out | `modules/CastBars.lua`, `beginFade` and `tickFading` |
| N8 | the stack's settings mark | a gear beside each free-placement stack's name | `modules/Anchor.lua`, `buildSettingsMark` |

No new event-driven feature.

## 1.2 The inventory

No switch, builder or data set was added or removed.

- **A. Test mode.** None of its own: unlocking is the preview (preview-mode's *Exception*), *Lock frame* the switch.
- **B. The unlock preview.** `PREVIEW`, `PREVIEW_PLAYER` and `PREVIEW_STAGES` (`modules/CastBars.lua`);
  `PREVIEW_REACTION`, `PREVIEW_LABEL` and the sample hunter (`modules/TargetFrames.lua`); the target of target
  (`modules/TargetOfTarget.lua`); the pet placeholder (`modules/PetFrames.lua`); party4 out of range
  (`modules/RangeFade.lua`); the stand-in (`modules/StandIn.lua`). All fixed tables, nothing random, nothing stored but
  `locked`.
- **C. The simulator.** None (a MAY, settled not adopted, LibKa0s#54).
- **D. One-shot previews.** The skin picker's, which is the unlock preview.
- **E. Sample people.** `Sim.Sample()[1]`, `Sim.Sample()[2]` and `Sim.SampleYouAs` only.
- **F. Suites.** As on 2026-12-30, plus `tests/test_anchor.lua`'s three settings-mark cases and
  `tests/test_unitstyle.lua`'s marker size case.
- **G. Smoke rows.** New since: PREV-14, CAST-15, UNIT-19 and FOREVER-30, all owed. Owed from 2026-12-30: PREV-10,
  PREV-11, CAST-14, FOREVER-17, FOREVER-25.
- **H. Docs.** `docs/scope.md` *Unlocked*, `docs/testing.md`, `docs/smoke-tests.md`.

## 1.4 The client split

The new rows draw the same on both clients. The empowered cast stays Retail's: its sample is keyed by
`Compat.ClientKey()`, and since `23bdb75` its two settings are Retail's as well, so sample and settings now agree. The
one game-content id is still the icon's FileDataID 135907. No season content.

## 1.5 Secret values and combat

The preview still ends when combat starts and is refused in it. No new row reads a combat value: the marker's size and
both durations come from settings. `logTarget`'s name compare is now `nil`-only, which is a debug line.

## 1.7 The baseline

At `8274acb`: luacheck 0 warnings / 0 errors in 102 files; 854 passed, 0 failed, 1 skipped on Retail and on WoW
Forever, serial and with `--jobs 4`. The skip is the kit's declared diagnostics opt-out case.
