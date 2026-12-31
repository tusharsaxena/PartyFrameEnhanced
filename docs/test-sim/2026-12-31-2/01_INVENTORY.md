# Test and sim mode re-look, 2026-12-31, second pass: inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.2.0), run by `/dev-copilot:wow-pre-release` on
`feat/2026-12-30-pre-release` at `8913f52`.

**Scope.** The whole addon, by its delta. Every change under `core/`, `modules/`, `settings/`, `defaults/` and
`locales/` since [this morning's bundle](../2026-12-31/01_INVENTORY.md) (`a976642`) was read, and the preview's data
sets, builders and paint functions were read again. Rows no change touches are carried by reference.

## Inputs

| Input | Value |
|---|---|
| Standard | **v2.154.0**, from the sibling `../WowAddonStandards` checkout: clean, HEAD `e0d5927` equal to `git ls-remote origin master`. Against v2.153.1, `preview-mode` is identical; the new rule is the save box, for text boxes in an addon's own windows, and this addon has none. |
| Vendored LibKa0s | **v1.152.0** (v1.151.1 before). Between the tags only the save box and its two settings hooks changed: no Sim, Skin, Launcher or fade file. |
| Clients | `retail+forever`. TOC `## Interface: 120107, 16001`, unchanged. |
| Last release answer | `docs/automated-tests/20261226-134101/ANALYSIS.md`: Current. |
| Owner's answers | One, unchanged: `SIM:2026-12-09:TS-4` is `leave`, "not in this release". It is filed for the fixes step. |

## What changed since the last bundle

One commit touches addon code.

| Commit | Change | Touches the preview? |
|---|---|---|
| `5fedbcc` | LibKa0s v1.152.0; `DropSaveDrafts` gone from a profile change, and the panel's `set` and `applyDefault` no longer pass an answer back | no: a profile change still brings the preview into line through the PROFILE message |

The rest are docs, audit, settings and debug bundles, and the quirks catalogs' stamps.

## 1.1 What the addon draws

No new surface, option, state or event-driven feature.

## 1.2 The inventory

- **A. Test mode.** None of its own: unlocking is the preview (preview-mode's *Exception*), *Lock frame* the switch.
- **B. The unlock preview.** `PREVIEW`, `PREVIEW_PLAYER`, `PREVIEW_STAGES` (`modules/CastBars.lua:57-77`);
  `PREVIEW_REACTION`, `PREVIEW_LABEL` and the sample hunter (`modules/TargetFrames.lua:124-136`); the target of target
  (`modules/TargetOfTarget.lua:89`); the pet placeholder (`modules/PetFrames.lua:72`); party4 out of range
  (`modules/RangeFade.lua:184`); the stand-in (`modules/StandIn.lua`). Unchanged: fixed tables, nothing random, nothing
  stored but `locked`.
- **C. The simulator.** None (a MAY, settled not adopted, LibKa0s#54).
- **D. One-shot previews.** The skin picker's, which is the unlock preview.
- **E. Sample people.** `Sim.Sample()[1]`, `Sim.Sample()[2]` and `Sim.SampleYouAs` only.
- **F. Suites.** The two cases `5fedbcc` removed were about the save box. No preview case changed.
- **G. Smoke rows.** No row added or changed. Those owed are listed in [04_PLAN.md](04_PLAN.md).
- **H. Docs.** `docs/scope.md` *Unlocked* still says what the code draws.

## 1.4 and 1.5 The client split, secret values and combat

As in the last bundle. The preview's one game-content id is still the icon's FileDataID 135907, and no season content
is drawn.

## 1.7 The baseline

At `8913f52`: luacheck 0 warnings / 0 errors in 102 files; 852 passed, 0 failed, 1 skipped on Retail and on WoW
Forever, serial and with `--jobs 4`. The skip is the kit's declared diagnostics opt-out case.
