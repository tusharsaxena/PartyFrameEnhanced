# Smoke tests: PartyFrameEnhanced review, 2026-12-08

The checks below confirm the changes in `02_PROPOSED_CHANGES.md`. The client checks are for the owner to run in game; this agent ran none of them.

## Pre-flight (headless, from the repo root)

```
~/.claude/dev-copilot/bin/ka0s-bounded luacheck .
~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua
KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua
~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua --list
~/.claude/dev-copilot/bin/ka0s-bounded lua tests/perf.lua
KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/perf.lua
~/.claude/dev-copilot/bin/ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle
```

**Baseline today:**

- luacheck 0/0.
- Tests 687 passed, 1 skipped, 688 total, on each client.
- Complexity max CCN 14, 0 warnings.

**Pass:** luacheck still reports 0/0. Tests reach 692 passed, 0 failed, on both clients, after C-01, C-03, C-04 and C-06. `--list` Total equals `docs/test-cases.md` and the README badge. Max CCN stays at 15 or below.

## Per-change checks

### C-01: nil comparisons (F-001)

- **Setup:** a party in a follower dungeon, with the default profile.
- **Automated:**
  - Run `tests/test_compat.lua`. The new `Compat.Or` case is green.
  - `git grep -nE 'if (not )?(name|cname|pct|texture) then|(name|texture) or ' -- core modules` returns no hits on the cited lines.
- **Client, the probe that settles the §6 entry (`docs/midnight-quirks.md:323`):**
  1. **Before the fix**, in combat in a dungeon, run `/run local n=UnitCastingInfo("party1"); print(issecretvalue(n), pcall(function() return n and 1 end))` while party1 casts. Record the build and both outputs.
  2. Repeat with `UnitHealth("party1target")` and `pcall(function() return (UnitHealth("party1target") or 0) end)`.
- **Client, after the fix:** repeat CAST-1 through CAST-5 and UNIT-1 through UNIT-2 in a dungeon, in combat.
- **Expected:** zero Lua errors, with names, icons, percents and the shield shown as before.
- **Pass/Fail:** **pass** means no error that names `CastBars.lua`, `UnitButtons.lua` or `Compat.lua`, and the probe result is recorded with the build.

### C-02: the quirks doc (F-003)

- **Steps:** read `docs/midnight-quirks.md` below `<!-- END VENDORED -->`.
- `git diff` shows no change above that marker.
- **Pass:** no sentence calls `if name then` safe, and the vendored block is byte-identical.

### C-03: live re-bind (F-002)

- **Automated:** run `tests/test_profile_switch.lua`. The two new cases are green: after the switch, `OnLooksChanged` and `Resume` read the new section, and no `ApplyClicks(…, false)` occurs.
- **Client:**
  1. Make two profiles on different skins, with *Click to target* on in both.
  2. In a party, `/pfe profile` switch from one to the other out of combat.
- **Expected:** target and pet frames restyle once, clicks still target, and there are no Lua errors.
- **Pass:** the new skin shows and a click on a target frame targets the unit.

### C-04: raid gating (F-004)

- **Automated:** the new `tests/test_providers.lua` case is green. In a raid, one roster event schedules exactly one timer.
- **Client:**
  1. Join a raid and run `/pfe diagnostics`. No PFE frames are shown.
  2. Leave to a 5-player party. The elements return within a second.
- **Pass:** the elements appear after the party flip, and there are no errors.

### C-05: restack scenario and perf doc (F-005, F-006)

- **Steps:** run `kb lua tests/perf.lua`. A `restackUnchanged` line prints bytes and calls.
- **Expected:** the `docs/performance.md` rows equal today's run (castStartStop 0.6, probeOverhead 0.6 / 1.2, or the new figures if the code changed).
- **Pass:** the doc matches the run within the same session.

### C-06: picker deferral (F-007)

- **Automated:** the new `tests/test_skin_picker.lua` case shows that two combat-held starts leave one bus target.
- **Client:**
  1. On a fresh profile, enter combat before the picker appears.
  2. Leave combat. The picker shows once.
  3. Run `/pfe disable` during a pending notice retry.
- **Pass:** nothing prints after the disable.

### C-07: re-vendor (F-008)

- **Steps:**
  - Run the class-2 loop again. Every roster addon reports one line.
  - `diff -rq` the new `libs/LibKa0s` against `git archive <tag>` and see only pruned media.
- **Client:** load PFE with LootHistory and run `/pfe diagnostics`.
- **Pass:** the full report prints, and its library section names the new minor.

## Regression suite (client)

- The `docs/smoke-tests.md` sections CAST, UNIT, FADE, COMBAT-1 to 12 and DIAG, on Retail and on Forever.
- `/console scriptErrors 1` stays silent throughout.

## Performance spot-check

- Run `tests/perf.lua` before and after C-05, in the same session, and compare the `restackUnchanged` bytes per iteration.
- In game, `/pfe perf start party` around 10 combat entries, before and after.

## Sign-off

| ID | Tested? | Pass/Fail | Notes |
|---|---|---|---|
| C-01 | | | record the §6 probe result + build |
| C-02 | | | |
| C-03 | | | |
| C-04 | | | |
| C-05 | | | |
| C-06 | | | |
| C-07 | | | cross-repo sweep tag |
