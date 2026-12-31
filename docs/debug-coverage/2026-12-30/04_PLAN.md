# Party Frame Enhanced: debug coverage, plan (2026-12-30)

Status: closed

On 2026-12-31 the owner answered every row "yes, as recommended". All seventeen are built. The answers are in
`docs/pre-release-checklist/attempt.json`, under the same ids. The tests are in `tests/test_debug_reasons.lua`, each seen
failing first.

## The ledger

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/TargetFrames.lua:logTarget` | yes, 2026-12-31 | `tests/test_debug_reasons.lua` | DIAG-22, owed | 58034b1 |
| DC-2 | `DEBUG:unsafe:modules/SecureFollow.lua:onRefused` | yes, 2026-12-31 | `tests/test_debug_reasons.lua` | DIAG-24, owed | ca877bc |
| DC-3 | `DEBUG:unsafe:core/Bus.lua:BusStandUp` | yes, 2026-12-31 | `tests/test_debug_reasons.lua` | none: only a refused event shows it | ca877bc |
| DC-4 | `DEBUG:missing:core/Database.lua:RunMigrations` | yes, 2026-12-31 | `tests/test_debug_reasons.lua` | DIAG-24, owed | ca877bc |
| DC-5 | `DEBUG:missing:modules/CastBars.lua:start` | yes, 2026-12-31 | `tests/test_debug_reasons.lua` | DIAG-23, owed | f909456 |
| DC-6 | `DEBUG:missing:modules/UnitButtons.lua:Allowed` | yes, 2026-12-31 | `tests/test_debug_reasons.lua` | DIAG-22, owed | 58034b1 |
| DC-7 | `DEBUG:missing:modules/Providers.lua:logResolve` | yes, 2026-12-31 | `tests/test_debug_reasons.lua` | DIAG-24, owed | ca877bc |
| DC-8 | `DEBUG:missing:settings/ElementRows.lua:RestoreDefaults` | yes, 2026-12-31 | `tests/test_debug_reasons.lua` | DIAG-25, owed | eaea157 |
| DC-9 | `DEBUG:missing:settings/Slash.lua:PROFILE_VERBS` | yes, 2026-12-31 | `tests/test_debug_reasons.lua` | DIAG-25, owed | eaea157 |
| DC-10 | `DEBUG:missing:modules/Anchor.lua:SavePosition` | yes, 2026-12-31 | `tests/test_debug_reasons.lua` | DIAG-25, owed | eaea157 |
| DC-11 | `DEBUG:missing:modules/Providers.lua:editModeCallback` | yes, 2026-12-31 | `tests/test_debug_reasons.lua` | DIAG-24, owed | ca877bc |
| DC-12 | `DEBUG:missing:modules/RangeFade.lua:logMode` | yes, 2026-12-31 | `tests/test_debug_reasons.lua` | DIAG-26, owed | eaea157 |
| DC-13 | `DEBUG:missing:diagnostics:settings` | yes, 2026-12-31 | `tests/test_debug_reasons.lua` | DIAG-26, owed | eaea157 |
| DC-14 | `DEBUG:missing:diagnostics:rangefade` | yes, 2026-12-31 | `tests/test_debug_reasons.lua` | DIAG-26, owed | eaea157 |
| DC-15 | `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` | yes, 2026-12-31 | `tests/test_debug_reasons.lua` | DIAG-27, owed | eaea157 |
| DC-16 | `DEBUG:noise:modules/UnitButtons.lua:ApplyDriver` | yes, 2026-12-31 | `tests/test_debug_reasons.lua` | DIAG-22, owed | 58034b1 |
| DC-17 | `DEBUG:noise:modules/CastBars.lua:refreshShown` | yes, 2026-12-31 | `tests/test_debug_reasons.lua` | DIAG-23, owed | f909456 |
| L-1 | `DEBUG:missing:LibKa0s/Schema.lua:logWrite` | yes, 2026-12-31: report it | none, library | none | none here |

The two flows that stay untraced are in `docs/debug.md`, under *Not traced on purpose*: each cast that shows as it should,
and each member going in or out of range.

## The counts, before and after

The same script and the same session, on both clients, from the suite's fakes. The report grew by one line of its own before
this work began (79 to 80), so its "before" is the later figure.

| | Before | After |
|---|---|---|
| Lines in a normal session | 349 | 239 |
| Of those, driver lines | 178 | 40 |
| Lines in a steady state of 100 passes (nine paths) | 100 | 2 |
| Lines in the diagnostics report, running | 80 | 82 |
| Lines in the diagnostics report, stood down | 71 | 72 |
| Lines with logging off | 0 | 0 |

The two steady lines are one edge each: a bar that shows again after it was hidden, and the first cast of a hundred hidden
ones. The report's new lines are the units' own styles, and what each unit is faded to now.

## Beyond the rows

- `tests/perf.lua`: the report's own line ceiling moved from 99 to 101 (it prints 100). No other ceiling went up.
- The same file measured the seven unlock and lock rows with logging on, because the report row before them turned it on.
  They run with it off now, as in play, and their ceilings came down to the new figures.
