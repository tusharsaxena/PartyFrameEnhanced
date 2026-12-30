# Test and sim mode re-look, 2026-12-30: inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.1.0), run by `/dev-copilot:wow-pre-release` on
`feat/2026-12-30-pre-release` at `921bcec`.

**Scope.** The whole addon. What changed since [2026-12-26](../2026-12-26/01_INVENTORY.md) was read afresh. The rows
of the four earlier bundles were re-read against today's code for fidelity and are carried by reference, and every
row they left at `K`, `M` or `—` was asked again whether the preview could draw it.

## Inputs

| Input | Value |
|---|---|
| Standard | **v2.153.1**, from the sibling `../WowAddonStandards` checkout: clean, HEAD `2a41941` equal to `git ls-remote origin master`. `preview-mode` read against its v2.142.0 text: only *Kept current at every release* moved (the re-look runs before the bump, through this command, and an open P1 blocks the release). No rule about the data changed. |
| Vendored LibKa0s | **v1.150.0**. `Sim.lua` minor 9, as on 2026-12-26; the document at the tag is `docs/api/Sim/version-9.3.14.9-docs.md`. Between v1.142.0 and v1.150.0 only the step panel's two files changed, and this addon opens no step panel. |
| Clients | `retail+forever`. TOC `## Interface: 120107, 16001`, unchanged since the last re-look. |
| Documented deviations | Three rows, none about the preview. |
| Last release answer | `docs/automated-tests/20261226-134101/ANALYSIS.md`: Current. |
| Owner's answers | None filed for this step in `docs/pre-release-checklist/attempt.json`. |

## What changed since 2026-12-26

| Commit | Change | Touches the preview? |
|---|---|---|
| `d75234a`, `36393cc` | versions 2.1.1 and 2.2.0 | no |
| `f38383b` | *Tool window scale* on General > Window | no: it scales the library's own windows (WIN-11, WIN-12) |
| `b916950`, `51e0ef9` | that row's tooltip names this addon's windows; comments | no (WIN-13) |
| `b0cc38f` to `295b6a3` | LibKa0s v1.143.0 to v1.150.0 | no preview surface |

## 1.1 What the addon draws

The surface and state list is the earlier bundles' (§1.1 of 2026-12-09, 2026-12-14, 2026-12-16 and 2026-12-26). One row
is new:

| # | Feature | What the player sees | Source |
|---|---|---|---|
| N4 | *Tool window scale* | the debug console, copy, performance and skin picker windows change size | `settings/General.lua:303-327` |

No new event-driven feature.

## 1.2 The inventory

Both discovery commands were run over tracked files outside `libs/`, `tests/_kit/` and `docs/`; no switch or builder
is new.

- **A. Test mode.** None of its own: unlocking is the preview (preview-mode's *Exception*), *Lock frame* the switch.
- **B. The unlock preview.** `PREVIEW`, `PREVIEW_PLAYER` and `PREVIEW_STAGES` (`modules/CastBars.lua:58-80`), one cast
  state per unit; `PREVIEW_REACTION` and the sample hunter (`modules/TargetFrames.lua:121-139`); the target of target
  (`modules/TargetOfTarget.lua:87-103`); the pet placeholder (`modules/PetFrames.lua:72-85`); party4 out of range
  (`modules/RangeFade.lua:181-187`); the stand-in (`modules/StandIn.lua`). All are fixed tables, so nothing is random,
  and nothing is stored but `locked`. **Every label is short**: no cast name reaches the time text, and on Retail no
  target name reaches the percent.
- **C. The simulator.** None (a MAY, settled not adopted, LibKa0s#54).
- **D. One-shot previews.** The skin picker's, which is the unlock preview.
- **E. Sample people.** `Sim.Sample()[1]`, `Sim.Sample()[2]` and `Sim.SampleYouAs` only. No person literal and no realm
  in shipped code (`tests/test_sample_names.lua`).
- **F. Suites.** `tests/test_preview.lua`, `test_preview_standin.lua`, `test_standin.lua`, `test_class_color_preview.lua`,
  `test_sample_names.lua`, `test_fade.lua` and the preview cases of `test_castbars.lua`, `test_targetframes.lua`,
  `test_petframes.lua`, `test_rangefade.lua` and `test_skin_picker.lua`.
- **G. Smoke rows.** PREV-1 to 13, CAST-12, CAST-14, UNIT-17, FADE-11, WIN-9, WIN-10, FOREVER-10, 17, 18, 25, 27, all
  signed at the start of this run.
- **H. Docs.** `docs/scope.md` *Unlocked*, `docs/testing.md`, `docs/smoke-tests.md`.

## 1.4 The client split

Unchanged: the player's own bar is an empowered cast on Retail and a plain cast on Forever, and sample names take each
client's shape. The one game-content id is the icon's FileDataID 135907, read in game on both clients (PREV-10,
FOREVER-17). No season content.

## 1.5 Secret values and combat

Unchanged. The preview ends when combat starts and is refused in it. The combat paths of the cast, target, pet and
range code are driven by the kit's secret simulator. No combat read is new.

## 1.7 The baseline

At `921bcec`: luacheck 0 warnings / 0 errors in 101 files; 812 passed, 0 failed, 1 skipped on Retail and on WoW
Forever, serial and with `--jobs auto`. The skip is the kit's declared diagnostics opt-out case.
