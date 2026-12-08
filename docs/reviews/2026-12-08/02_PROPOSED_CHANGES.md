# Proposed changes: PartyFrameEnhanced review, 2026-12-08

**Standard:** v2.127.0 (2026-12-07), read from the sibling checkout `../WowAddonStandards` at `969d90b`. It was clean and equal to `origin/master` per `ls-remote`. No network fetch was needed.

This is a guardrail on the fixes below, not a compliance audit.

## HLD: themes

### T1: Compare secrets with `nil`, never truth-test them (F-001, F-003)

- **Rationale:** The vendored catalog (client-quirks §2, mirrored at `docs/midnight-quirks.md:97-98`) says a truth test on a non-boolean secret is contested, and that code should compare with `nil` until someone probes it. Every site in F-001 can be rewritten so that no operand is ever truth-tested. Behavior stays the same on a build where the test is safe, and it survives a build where it raises.
- **Alternatives rejected:**
  - Wrap each site in `pcall`. That hides a raise rather than avoiding it, and it allocates on the cast hot path.
  - Gate each site with `issecretvalue`. That changes behavior: a secret name would render as nothing instead of being passed to `SetText`.
- **Trade-off:** `x == nil and A or x` reads worse than `x or A`. One local helper, `Compat.Or(v, fallback)`, keeps the call sites legible. It sits in `core/Compat.lua`, which is the addon's own compat layer. It is not a library re-implementation, because LibKa0s-Compat ships no such member.

### T2: One pattern for re-binding the profile section (F-002)

- **Rationale:** CastBars already re-binds `cfg` to the live profile at every bulk entry (`rebind()`, `modules/CastBars.lua:67-68`). TargetFrames and PetFrames re-bind only in their PROFILE receiver, which runs after the skin step and the latch.
- **Alternatives rejected:**
  - Reorder `adoptProfile` to publish PROFILE before the skin step. That breaks the documented ordering at `core/PartyFrameEnhanced.lua:328-335`: the skin must land first, and the latch must be up before the messages go out.
  - Read `NS.db.profile.<section>` inline everywhere. That spreads the read across about 30 sites.
- **Trade-off:** One small function per module, called at each bulk entry (`reconfigure`, `refreshAll`, `recolor`, the `OnLooksChanged` receiver), exactly as CastBars does.

### T3: Keep raid and solo silent (F-004)

- **Rationale:** Gate CastBars' roster recolor on `Units.InParty()` and correct the false comment.
- **Alternatives rejected:** Moving the Providers burst off `GROUP_ROSTER_UPDATE`. The burst is needed in a party, where roster events signal re-sorts. A cheap early return in `burst()` when not in a party and not previewing (`State.preview`) is enough.
- **Note on the stand-in:** the stand-in is pushed through `SetStandIn`, which resolves directly. The early return does not touch it.

### T4: Measure before optimizing the restack (F-005, F-006)

- Add a `restackUnchanged` scenario to `tests/perf.lua` that measures bytes per iteration of `RangeFade` restack against a mock party frame with N children. Only then hoist the `GetChildren` closure, if the number warrants it.
- Re-measure and correct `docs/performance.md`.

### T5: Tidy the skin picker's deferral (F-007)

- Reuse one picker bus target rather than taking a new one per hold.
- Track the notice retry's generation, so that a stand-down invalidates the pending callback.

### Cross-addon (F-008)

- Re-vendor `libs/LibKa0s` to the collection sweep's tag (v1.128.0) as its own commit, through `/dev-copilot:wow-revendor-libka0s`.
- This is not a local edit of `libs/`, and there is no upstream defect to fix.

## Upstream change-set

None. No defect was found under `libs/` or `tests/_kit/`. F-008 is closed by a **re-vendor commit** in this addon, not by an upstream change.

## LLD: change-sets

### C-01 (F-001): Nil comparisons at every secret-reachable truth test

**`core/Compat.lua`**

Add the helper:

```lua
--- `v`, or `fallback` when `v` is nil. Never truth-tests `v`: a secret string or number is
--- compared with nil only (client-quirks §2; docs/midnight-quirks.md).
function Compat.Or(v, fallback)
    if v == nil then return fallback end
    return v
end
```

Change the existing sites:

- `:98`: `if name then` → `if name ~= nil then`
- `:100`: `if not cname then return nil end` → `if cname == nil then return nil end`
- `:210`: `if ok and index and SetRaidTargetIconTexture then` → `if ok and index ~= nil and SetRaidTargetIconTexture then`

**`modules/CastBars.lua`**

- `:179` → `el.text:SetText(cfg.showName and Compat.Or(name, "") or "")`. The middle operand is never nil, so the `and`/`or` truth-tests only plain values.
- `:181` → `el.icon:SetTexture(Compat.Or(texture, FALLBACK_ICON))`
- `:229` → `if UnitCastingInfo(el.unit) == nil and UnitChannelInfo(el.unit) == nil then`

**`modules/UnitButtons.lua`**

- `:112-113` → `local pct = showPercent and Compat.HealthPercent(token) or nil` / `if pct ~= nil then`. `showPercent` is a plain boolean, and `pct` is never truth-tested here.
- `:137` → `btn.text:SetText(Compat.Or(name, ""))`
- `:152` → `btn.text:SetText(showName and Compat.Or(name, "") or "")`

**Tests:** add one case to `tests/test_compat.lua` pinning `Compat.Or`, covering nil, false (passes through), a string and a number. That adds **1 case**, so 687 becomes **688**. `docs/test-cases.md` and the README `Tests-…` badge must move **in the same change**.

**Risk:** behavior is identical on every plain value, because none of these sites ever receives `false`. `UnitCastingInfo` answers a string or nil.

**Standards conformance:** this is client-quirks §2's own directive. No library member is re-implemented: `Compat.Or` is a one-line nil helper, and LibKa0s-Compat ships nothing equivalent.

### C-02 (F-003): Correct the addon's section of `docs/midnight-quirks.md`

- Rewrite `:349-350` so that it states nil-ness checks are written as `~= nil`, and point to the vendored §2 and the §6 probe.
- Edit only the addon's section, which sits below `<!-- END VENDORED -->` at `:328`. The vendored block is re-stamped from the standard and is never hand-edited.
- **Standards conformance:** documentation §3 (Tier 2 quirks file). The vendored block is untouched.

### C-03 (F-002): Live re-bind in TargetFrames and PetFrames

In both modules:

```lua
local function rebind()
    if cfg then cfg, gen = NS.db.profile.target, NS.db.profile.general end   -- .pet in PetFrames
    return cfg
end
```

- Call `rebind()` first in `reconfigure`, `refreshAll`, `syncEvents` and the `OnLooksChanged` receiver.
- Call it inside the deferred `reskinAll` closure too, so a combat-deferred restyle reads the live section.
- The PROFILE receiver keeps its assignment. With `rebind()` it becomes redundant but harmless.
- **Tests:** add `tests/test_profile_switch.lua` cases mirroring the CastBars R6-PF1 case: switch to a profile on a different skin, then assert that `OnLooksChanged` and `Resume` read the **new** section. A spy on `ApplyClicks` should see no `false` on a profile whose `clickToTarget` is true. That is **2 cases**, one per feature, and they move the inventory and badge in the same change.
- **Risk:** low. CastBars has shipped this shape since R6-PF1.

### C-04 (F-004): Gate the raid and solo roster work

- `modules/CastBars.lua:455` → `function() if cfg and Units.InParty() then recolorAll() end end`
  - The VISIBILITY receiver at `:447-452` already recolors on the party flip.
- `modules/Providers.lua:66` (`burst`): add `if not Units.InParty() and not NS.State.preview then Providers.Request() return end` after the `suspended` guard. One resolve still runs to empty the map; the two follow-up timers and their closures are skipped.
- `core/Units.lua:46`: correct the comment. Out of a party the addon shows nothing; it keeps only the roster and world listeners that detect joining a party.
- **Tests:** one case in `tests/test_providers.lua`: in a raid, one roster event schedules exactly 1 `C_Timer.After`. That is **+1 case**.
- **Risk:** joining a party out of a raid is still caught. The lifecycle's own `OnRosterUpdate` publishes VISIBILITY on the flip, and the PROFILE and VISIBILITY receivers re-request.

### C-05 (F-005, F-006): Measure the restack, then correct the write-up

- Add a `restackUnchanged` scenario to `tests/perf.lua`: a mock party frame with 40 children, measuring bytes and calls per `RangeFade.SyncStrata()` pass.
  - Report it only, with no ceiling, until the first measurement exists.
  - Scenarios never count as test cases (testing-§7), so the inventory does not move.
- Hoist the closure out of `topLevel` only if the scenario shows the allocation matters: pass `frame` to a file-scope `local function children(f) return { f:GetChildren() } end` under `pcall(children, frame)`.
- Re-measure and correct the castStartStop and probeOverhead rows at `docs/performance.md:89`, `:94` and `:134`, with today's date.
- **Expected direction:** the next release's `RESULTS.md` regeneration should show function count +2 (the helper and the scenario) and no CCN movement.

### C-06 (F-007): Skin picker deferral hygiene

- `core/SkinSetup.lua:363-371`: make `pickerTarget` a single file-scope target created on first need. `dropPickerDeferral` unregisters it and keeps the reference.
- `:404-409`: add a `noticeGen` counter. `NS.HideSkinPicker()`, which the stand-down calls, bumps it, and the retry callback returns when its captured generation is stale.
- **Tests:** one case in `tests/test_skin_picker.lua`: two combat-held starts leave one bus target. That is **+1 case**.

### C-07 (F-008): Re-vendor

- Run `/dev-copilot:wow-revendor-libka0s` to the collection's tag, as its own commit.
- The CLAUDE.md provenance line, `DEPENDENCIES.md` and the vendor-sync test move with it.

## Pass-count movement

| Change | Cases |
|---|---|
| C-01 | +1 |
| C-03 | +2 |
| C-04 | +1 |
| C-06 | +1 |
| **Total** | **687 → 692** |

`docs/test-cases.md` and the README badge move in each change, not later.

## Standards conformance summary

- No change targets `libs/` or `tests/_kit/`.
- No change re-implements a library surface.
- No change adds a strata, level or registration.
- C-04 removes dispatch, in line with slash-commands-§7.
- C-02 leaves the vendored catalog block untouched.
