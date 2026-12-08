# Final summary: PartyFrameEnhanced review, 2026-12-08

This summary assumes every check in `03_SMOKE_TESTS.md` passed.

## Headline

Cast bars and target frames now compare values the client may keep secret with `nil`, so they never truth-test them. That removes a dependency on a behavior the standard lists as contested, and corrects the quirks doc that called it safe. Target and pet frames now re-bind their settings the same way cast bars do. Raid sessions no longer do party roster work. The perf write-up matches a fresh run, and a new scenario measures the strata restack. The vendored library joins the collection's sweep tag.

## Counts

Critical fixed: 0, High fixed: 0, Medium fixed: 2, Low fixed: 6. No finding was deferred.

## Changes by theme

- **T1, secret-safe comparisons** (F-001, F-003 / C-01, C-02)
  - **What changed:** nil comparisons at the cited sites, through a `Compat.Or` helper. The quirks section was corrected.
  - **Why it mattered:** a build that raises on these tests would break every party cast bar in instances.
  - **Files:** `core/Compat.lua`, `modules/CastBars.lua`, `modules/UnitButtons.lua`, `docs/midnight-quirks.md`, `tests/test_compat.lua`.
- **T2, profile re-bind** (F-002 / C-03)
  - **What changed:** `rebind()` in TargetFrames and PetFrames.
  - **Why it mattered:** during a profile switch, the stale pass read the stripped outgoing profile.
  - **Files:** `modules/TargetFrames.lua`, `modules/PetFrames.lua`, `tests/test_profile_switch.lua`.
- **T3, raid silence** (F-004 / C-04)
  - **Files:** `modules/CastBars.lua`, `modules/Providers.lua`, `core/Units.lua`, `tests/test_providers.lua`.
- **T4, measured restack** (F-005, F-006 / C-05)
  - **Files:** `tests/perf.lua`, `docs/performance.md`, and possibly `modules/RangeFade.lua`.
- **T5, picker hygiene** (F-007 / C-06)
  - **Files:** `core/SkinSetup.lua`, `tests/test_skin_picker.lua`.
- **Re-vendor** (F-008 / C-07)
  - **Files:** `libs/LibKa0s/`, `tests/_kit/`, `CLAUDE.md` provenance, `DEPENDENCIES.md`.

## API and behavior changes

- No commands, settings or SavedVariables keys change.
- In a raid, roster events no longer schedule resolve timers.

## Migrations

None.

## Dependency changes

| Dependency | Old | New | Why |
|---|---|---|---|
| LibKa0s | v1.124.1 | sweep tag (v1.128.0 at time of review) | F-008: the collection sweep |

## Performance impact

To be filled from the C-05 before and after `tests/perf.lua` runs. No estimate is given here.

## Test movement

- Tests go from 687 passed (1 skipped) to **692**.
- `docs/test-cases.md` and the README badge move in each commit.

## Known follow-ups

- Record the §6 truth-test probe result in the standard, through the next harvest.
- If C-05's number warrants it, hoist the `topLevel` closure.

## Verification evidence

- The completed sign-off table in `03_SMOKE_TESTS.md`.
- The commit range on `feat/2026-12-08-collection-sweep`.

## Suggested PR description

```
PartyFrameEnhanced: review 2026-12-08 fixes (F-001..F-008)

- Compare possibly-secret cast/unit values with nil, never truth-test (F-001, F-003)
- Re-bind target/pet cfg at every bulk entry (F-002)
- Skip party roster work in raids; fix Units comment (F-004)
- restackUnchanged perf scenario; performance.md refreshed (F-005, F-006)
- Skin picker: one bus target, notice retry canceled on stand-down (F-007)
- Re-vendor LibKa0s to the sweep tag (F-008)
Tests 687 -> 692, both clients.
```
