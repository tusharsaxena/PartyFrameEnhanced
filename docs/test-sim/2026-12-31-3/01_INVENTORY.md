# Test and sim mode re-look, 2026-12-31, third pass: inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.2.0), run by `/dev-copilot:wow-pre-release` on
`feat/2026-12-30-pre-release` at `e6585ed`.

**Scope.** The whole addon, by its delta. Every change under `core/`, `modules/`, `settings/`, `defaults/`, `locales/`,
`libs/` and the TOC since [the second pass](../2026-12-31-2/01_INVENTORY.md) (`e333580`) was read, with the cast bar's
preview paint beside it. Everything else is carried by reference.

## Inputs

| Input | Value |
|---|---|
| Standard | **v2.154.0**, unchanged since the second pass: the sibling `../WowAddonStandards` checkout is clean, its HEAD `e0d5927` equal to `git ls-remote origin master`. |
| Vendored LibKa0s | **v1.152.0**, unchanged. |
| Clients | `retail+forever`. TOC unchanged. |
| Owner's answers | `SIM:2026-12-09:TS-4` is `leave`, "not in this release", filed for the fixes step. None is filed for this step. |

## What changed since the last bundle

| Commit | Change | Touches the preview? |
|---|---|---|
| `b31f4d7` | `readStages` (`modules/CastBars.lua`) logs why an empowered cast has no stage marks; the stand-down's `[Follow]` line (`modules/SecureFollow.lua`) names a client refusal | no: the preview draws `PREVIEW_STAGES` (`modules/CastBars.lua:285-286`) and never calls `readStages`. The answers that leave a bar without marks are the same as before. |
| `b968d43` | the *Frame strata* tooltip says its default last | no |
| `00d9ef8`, `e5f8ea4` | the unused `NS.ResolvePath` and `NS.SetPath` exports removed | no: nothing in the addon or its suites names them |

The rest are docs and dated records.

## 1.1 to 1.5

No new surface, option, player-visible state or event-driven feature, and no change to a data set, builder, sample
person, client gate or secret-value path. Two debug lines are new; they are covered by two cases in
`tests/test_debug_reasons.lua` and by smoke row DIAG-28.

## 1.7 The baseline

At `e6585ed`: luacheck 0 warnings / 0 errors in 102 files; 853 passed, 0 failed, 1 skipped on Retail and on WoW
Forever, serial and with `--jobs 4`. The skip is the kit's declared diagnostics opt-out case.
