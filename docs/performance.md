# Performance

How much Party Frame Enhanced costs, how to measure it, and what the instruments can and cannot
resolve. The shared protocol and the record contract live with `LibKa0s-Perf-1.0`; this page is the
addon's own half.

## The harness is wired

`core/PerfSetup.lua` builds one `LibKa0s-Perf-1.0` instance at load (`NS.Perf`), with a degradation
stub when the library is absent. `/pfe perf` is the reserved verb (performance-§4), dispatched through
`NS.COMMANDS`; the library returns lines and the addon prints them. Captures persist in
`PartyFrameEnhancedPerfDB`, a ring outside the AceDB tree (performance-§5).

## Buckets

Declared in `core/PerfSetup.lua`, in report order, with nesting declared rather than explained:

| Bucket | Within | What it brackets |
|---|---|---|
| `resolve` | — | one unit → party-frame resolve pass (`modules/Providers.lua`) |
| `anchor` | — | one feature's placement pass (`modules/Anchor.lua`) |
| `castEvent` | — | one `UNIT_SPELLCAST_*` handler |
| `castRender` | `castEvent` | the start/update render inside it |
| `castTick` | — | one `OnUpdate` frame while a bar is casting, holding or fading. It counts **frames**, not text refreshes: the 0.1 s time-text throttle sits inside it, so ~40 calls/s at 40–60 fps is normal |
| `targetEvent` | — | a `UNIT_TARGET` / raid-marker handler |
| `targetTick` | — | one pass of the target-health ticker |
| `targetRender` | `targetTick` | one target frame's refresh inside that pass |
| `petEvent` | — | a pet unit event |
| `reskin` | — | any feature's config-driven restyle |

Every declared bucket is reached by a real bracket, and each nested one is noted inside the parent it
declares — `tests/test_perf_buckets.lua` pins both, inside the green gate, along with "capture off
calls the sink zero times".

## The bracket idiom

Hot paths use the gated Shape A form, reading the load-time upvalue (performance-§2):

```lua
local Perf = NS.Perf                         -- at file scope, never an NS lookup per call
local t0 = Perf.on and debugprofilestop()
-- … work …
if t0 then Perf.Note("castRender", debugprofilestop() - t0, "castEvent") end
```

Capture off costs one upvalue read, one field read and one boolean test. The offline zero-overhead
scenario (below) is the evidence, not this sentence.

## Suspend and resume — one hold on the addon's latch

There is no `suspend`/`resume` pair on the Perf descriptor any more, and that is the point. Being
inert has exactly one implementation here (`NS.StandDown` / `NS.StandUp`, `core/PartyFrameEnhanced.lua`),
reached through one `LibKa0s-Lifecycle-1.0` latch in `core/LifecycleSetup.lua`. The harness takes the
**`perf`** hold for its suspended arm; the stored `enabled` path takes the **`disabled`** hold. A
second teardown path written beside this one would be two mechanisms that must agree about what
"inert" means, and they diverge on the first module added after the second was written
(anti-pattern #85).

**Standing down** unregisters every module's event frames, cancels every timer, publishes
`VISIBILITY` so every element's show-decision ladder answers no at the source, and then unregisters
every bus receiver. Step 0 of that ladder reads the **latch** (`NS.IsStoodDown()`), not a boolean of
its own, so nothing can re-show an element behind its back. **Standing up** replays the bus
registrations, re-registers the lifecycle events, re-reads the combat state, flushes any deferred
secure write, and rebuilds from **current** settings — never from a snapshot taken on the way down
(performance-§6).

`NS.Perf.suspended` still reads as it always did, and is now a **view** of the latch rather than a
second copy of it: `lib:New` refuses a write to it. Releasing one hold never stands the addon up
while the other is held, which is what stops a capture ending under a player who disabled the addon
halfway through it from resurrecting the addon they switched off.

## Offline scenarios (`lua tests/perf.lua`)

Outside the green gate. It builds the worst realistic case — five units in a party, all three features
on, attached to Blizzard's raid-style frames — and asserts only deterministic quantities: API calls on
the addon's own elements and bytes allocated per iteration, each isolated by a full collect. Timings
print for orientation only.

**Reference point: SimplePartyTargets.** Its in-game captures showed ~7 full passes a second over 11
blocks and **46 `SetPoint` calls per block per pass** before per-owner updates, an anchor memo and event
filtering brought them down. The scenarios below pin the same properties here from the first release.

| Scenario | What it runs | API calls / iter | Bytes / iter | Asserted |
|---|---|---|---|---|
| resolve coalescing | 40 layout requests in one frame | — | — | exactly **1** resolve |
| `resolveUnchanged` | a resolve that finds the frames it had | 0 | 0 | 0 API calls; ≤ 24 bytes |
| `anchorUnchanged` | all three features' placement, nothing changed | 0 (**0 `SetPoint`**) | 0 | 0 `SetPoint`; ≤ 24 bytes |
| `followSyncUnchanged` | the in-combat follow's header sync (`modules/SecureFollow.lua`, #3), nothing changed: every LAYOUT, CONFIG, PROFILE and VISIBILITY runs it | 0 (0 attribute writes) | 0 | 0 attribute writes; ≤ 24 bytes (set 2026-10-01) |
| `castStartStop` | start + stop on all five cast bars, after one untimed warm-up cycle | 55 | 0.6 | ≤ 24 bytes |
| `castTick` | five casting bars at the 0.1 s text refresh | 10 | 0 | ≤ 24 bytes |
| `targetTickUnchanged` | a ticker pass, five targets, health unchanged | 0 | 0.1 | 0 API calls; ≤ 24 bytes |
| `targetTickMoving` | a ticker pass, five targets, health changing | 15 | 0 | ≤ 24 bytes |
| `settingsDrag` | one color-picker commit on the cast bars | 25 (0 `SetPoint`) | 1885.8 (1887.0 under the Forever profile) | reported only |
| `probeOverheadOff` / `On` | one cast cycle, capture off vs on | 11 / 11 | 0.6 / 1.2 | off: 0 bracket calls (`debugprofilestop` + `Perf.Note`), the stand-in for instrumentation absent; same API count; off ≤ 24 bytes |
| `restackUnchanged` | the range-fade restack (`modules/RangeFade.lua`, through `RangeFade.SyncStrata`), nothing changed, over five member frames of 24 stub descendants each (twelve children, three of them aura containers of four buttons): every LAYOUT, VISIBILITY, PROFILE and general/master CONFIG runs it | 0 | 0.1 | ≤ 24 bytes (set 2026-12-08) |
| `ownTickUnchanged` | Own range check's ticker (`modules/RangeFade.lua`, PFE#13), four members, every answer as last time: every 0.5 s while it is on, in a party, with a spell to ask | 0 | 0 | ≤ 24 bytes (set 2026-12-14) |
| `ownTickMoving` | the same, every member crossing the range each tick, so all twelve feature fade frames (four members, three features) are written | 0 | 0 | ≤ 24 bytes (set 2026-12-14) |

Figures from 2026-10-01 (Lua 5.1.5, WSL2), runs of `tests/perf.lua` that agreed to the last digit,
re-measured on 2026-10-31 over three runs at LibKa0s v1.83.0. Every API and bytes figure held except
`targetTickUnchanged`, which has read 0.1 bytes/iter since run `20261009-191745`, under its ceiling.
Re-measured on 2026-12-08 at LibKa0s v1.124.1 under both kit profiles (`lua tests/perf.lua` and
`KA0S_KIT_CLIENT=forever lua tests/perf.lua`), which agreed on every API and bytes figure except
`settingsDrag` (925.8 then; it rose on 2026-12-14, see *Where `settingsDrag` grew*): `castStartStop` and `probeOverheadOff` read 0.6 bytes/iter and `probeOverheadOn` 1.2,
where the table used to show 0, 0 and 0.5. That residue is **not** a per-cycle allocation: the same
scenarios at 5000 iterations read 0.1 / 0.1 / 0.2 and at 20000 read 0.0 / 0.0 / 0.1, so it is a fixed
~600 bytes per measured run (about 1.2 KB with capture on) spread over N, the same shape as the
first-cast warm-up below. All three sit well under their 24-byte ceilings, and the table reports the
1000-iteration figures as the runner prints them.
Re-measured on 2026-12-31 at LibKa0s v1.152.0 under both kit profiles: every API and bytes figure in the table held.
Every ceiling is the figure measured plus 24 bytes — less than the 64 bytes one extra table costs, so
the smallest allocation added to a hot path fails the run. Each was set on 2026-09-15 (`followSyncUnchanged`'s on 2026-10-01, when the scenario was added); `castStartStop`'s
was re-derived on 2026-10-01 from 41 (16.6 + 24) to 24 (0 + 24), for the reason below.

**Where `castStartStop`'s bytes came from (issue #12).** It read 16.6 bytes per iteration on
2026-09-15, 3.6 from `a8e3a44` (the stand-down latch), and 3.6 or 5.4 at commits that touched no cast
path (the PF-12 slash stub, the PF-15 locale strings). It was never a per-cycle allocation. It was a
**first-cast warm-up**: one-time table growth on each bar, spread over the 1000 measured iterations.
Measured on 2026-10-01 in a scratch copy of `tests/perf.lua` with the collector stopped around the
cycles:

| Cycles run (n) | Bytes allocated | Retained after a full collect |
|---|---|---|
| 1 | 3560 | 3560 |
| 10 | 0 | 0 |
| 100 | 0 | 0 |
| 1000 | 0 | 0 |
| 5000 | 0 | 0 |

Each row runs after the ones above it, so n = 1 is the very first cycle. 3560 / 1000 = 3.56, the
reported 3.6. Stepping one unit at a time, the first `UNIT_SPELLCAST_START` on each bar allocates and
keeps about 696 bytes (776 on the first bar, which pays 80 bytes once); every stop, and every later
start, allocates nothing. Diffing table keys across that first cycle shows where it goes: fields
appearing for the first time, each able to force a one-time rehash of a table's hash part.

- **The addon's own lazily set fields**, on the element (`modules/CastBars.lua`'s `setTicking`, `start`
  and `stop`): `tick`, `__ticking`, `__manualFill`, `fade`.
- **The mock's recorder fields**: `__scripts.OnUpdate`, the bar's `__color` / `__min` / `__max`,
  `text.__text`, `text2.__text`, `icon.__texture`, `shield.__alpha`.

Whether one of those keys crosses a power-of-two boundary in its table's hash part depends on how many
keys the element and the mock tables already hold, which unrelated commits change. That is the 3.6 /
5.4 flicker, and the earlier 16.6. Steady state is 0 per cycle.

`tests/perf.lua` now runs one untimed cycle before measuring, through the same `castCycle()` the
measured body runs, so the two cannot drift. `castStartStop` read 0 on 2026-10-01 and reads 0.6 at
2026-12-08 (a fixed ~600 bytes per run, not per cycle; see above), and its ceiling is 0 + 24 like
every other hot path's. The 1000 measured iterations still run and are still asserted, so a real
per-cycle allocation is not hidden by the warm-up. The fields are deliberately **not** pre-seeded in
`CastBars:OnEnable`: in the client the cost is a few hundred bytes once per bar, which nothing can
observe.

### Frame budgets (performance-§13, LibKa0s#149)

After the hot paths, `tests/perf.lua` runs 55 frame-budget checks through the kit's
`tests/_kit/perf_budget.lua`, one `budget:` line each. Wall clock (the largest iteration) is held to
the owner's budgets times the kit's machine factor (2): first open 50 ms, a transition, repaint or other
frame 16 ms. The deterministic figures are held strictly to the `BUDGET_CEIL` table: bytes (gross, the
collector stopped), client API calls, AceGUI widgets acquired, frames created, and for each report the
lines it wrote. The kit's AceGUI is a mock, so the ms is Lua logic only. The widget counts carry the
in-client cost.

The addon has no standalone window. The checks cover:

- **The library windows it configures:** the debug console, the perf panel and the first-run skin
  picker, each on first open and re-open.
- **Its own settings pages:** About, then General and the three feature pages. Each gets a first draw,
  a re-show and every tab switch, and each feature page's "Style for" banner is switched All units →
  party1 and back. A **revisit** check clicks back onto a tab already visited (General's Skin tab and
  each feature page's Bar tab), which the kept tabs show again without building them. The click back
  onto each page's first tab, from the second, is a revisit too: the first tab was drawn with the
  page, so its ceiling is 0 widgets.
- **The report verbs:** `diagnostics`, `list`, `status` and `profile list`.
- **The preview start (`/pfe unlock`):** in a party, out of one (the stand-in's first raise on its own),
  and with the General page on screen.
- **The preview stop (`/pfe lock`):** in a party, out of one (the stand-in lowered) and with the General
  page on screen. Turning test mode off is a transition too (performance-§13).

There is no sim mode and no stepped work of the addon's own. The Profiles page is AceDBOptions' and is
not mocked.

The ceilings were measured on 2026-12-20 under both kit profiles. Each is the larger figure plus about
2%, and a byte ceiling is never below 200. The byte figures are deterministic within a profile but can
differ between the two, where a table rehash falls at another point; `previewStart` also varies by about
1 KB between runs (the open timer's console line), so its ceiling takes the larger run. Four were re-pinned on
2026-12-28 for LibKa0s v1.148.0, which added the Tool window scale row (`tests/perf.lua` names them). The seven preview
rows run with debug logging off since 2026-12-31, as the client does unless a player turns it on, and their ceilings came
down with them. Six others rose that day for the settings review's four new rows (the `options-ui-§29` row under
[Documented deviations](ARCHITECTURE.md#documented-deviations)), and the diagnostics report's line ceiling went from 99 to
101 for its two new lines. Nothing measures over budget offline.

### What the 2026-12-19 perf run changed (PL-R-PartyFrameEnhanced)

The audit (Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/inputs/audit/PartyFrameEnhanced.md`)
measured nothing over budget offline and estimated the Bar, Text and Skin tabs (rows 1-3) and the skin
picker's first open (row 4) near the budgets in the client. Before → after, offline, the larger of the
two kit profiles:

| Check | Before | After | Change |
|---|---|---|---|
| A click back onto a feature page's Bar tab | 43-58 widgets, 424-564 KB | 0 widgets, 28-30 KB | kept tabs (LibKa0s OptionsTabbed 4, `keep = true` in `settings/ElementRows.lua`) |
| A click back onto General's Skin tab | 48 widgets, 562 KB | 0 widgets, 23 KB | the same, `settings/General.lua` |
| `/pfe unlock` with General on screen (row 6) | 38 widgets, 425 KB | 0 widgets, 32 KB | the lock refreshes values in place (`NS.RefreshOptionsValues`, RefreshScalars) |
| The skin picker's first open (row 4) | about 744 KB, every skin's face loaded in the open | 579 KB, no skin face loaded in the open | `skinPickerWarm = "idle"` (LibKa0s Options 42) |
| The first settings page's show | every LibSharedMedia face walked in its frame | the stepped preload started, no face loaded | `fontPreload = "idle"` |

A first visit to a tab still builds it (20-60 widgets, the TabBar / TabText / TabSkin checks), and a
shownWhen write and `/pfe set` still rebuild the page on screen (a structural refresh), which also lets
the kept tabs go. A banner unit switch, a profile change and a skin change keep them (LibKa0s v1.138.0,
below). The open timer adds a few client calls to every timed draw (the API ceilings moved by 3) and
about 10 KB to an unlock while logging is on.

**In game.** `/pfe debug on`, then the settings pages and the lock: each page draw writes a
`[TIMING] settings <Page>` line (`(first)` on its first draw of the session, judged against 50 ms; a
later draw against 16 ms), each tab click `settings <Page> tab <Tab>`, and each unlock or lock
`unlock` / `lock` with its stand-in, visibility and panel parts. A line over its budget says so. The
diagnostics report's `timing` section lists each label's count and its first, last and largest ms, and
a frame over 100 ms while logging is on writes a `long frame` line naming the last timed work. Rows 1-4
are estimates until those lines are read in game (smoke DIAG-20).

### What LibKa0s v1.138.0 changed (LibKa0s#160, IR-R-PartyFrameEnhanced)

The audit's fix list, item 2, second half, was owed to the library at v1.137.0 and arrives with
OptionsTabbed minor 5. It is no longer a deviation here:

- **A first visit** to a schema tab draws the rows above the fold in the click's frame and the rest a
  step a frame through LibKa0s-Stepper-1.0 (5 ms steps). If the player scrolls before the rows land,
  the rows under the view are drawn first. Every tab this addon draws is a schema tab
  (`H.RenderTabbedSchema`), so the library does this with nothing of the addon's own.
- **Kept bodies survive every view switch.** A profile change (`NS.OnProfileChanged` and the reset and
  copy handlers in `core/PartyFrameEnhanced.lua`) and the banner's unit switch
  (`settings/ElementRows.lua`) refresh through `NS.RefreshOptionsView`, which runs `RefreshAllPanels`
  under `O.ViewSwitch(nil, ...)`. The tab on screen and every kept tab are then shown again with their
  values re-read, not built. A skin change is a switch in the library itself (OptionsScroll minor 15).
  A body is kept per unit (the library keys it on `ctx.unit`). No tab of this addon has a host-drawn
  shape that no refresher redraws, so none takes an `O.KeepProbe`. `keep = true` stays on every
  tabbed page.

The offline perf scenarios do not give the scroll a viewport height, so they still draw a first visit
whole, and their ceilings measure the whole first visit (the re-vendor re-pinned eight byte ceilings,
`tests/perf.lua`). The banner's switch back to All units now re-shows the kept body: 1 widget and about
43 KB, where it built 45-61 widgets and 440-720 KB, and the three `…BannerAll` rows are pinned down to
that. The party1 bodies the switch keeps hold their widgets, so three later first draws allocate
1.3-5% more bytes, re-pinned the same day. The step itself is the library's, measured in its own `tests/perf.lua`
(`options.tabFirstFold`, `options.tabFirstSteps`). In game, DIAG-20's `tab <Tab>` lines read the
click's frame; smoke rows PANEL-19 and PANEL-20 check the step and the kept bodies.

### Large loads, login frames and timers (performance-§14)

- **Large data: none.** No LoadOnDemand dependency, no ForeverDB or QuestieDB use and no embedded data
  file (`DEPENDENCIES.md` says so). The kit's `test_foreverdb_loads` suite runs in `tests/run.lua` and
  finds no load. The diagnostics report therefore has no large-load line to show.
- **The login, world-entry and regen frames.** `OnEnable` at `PLAYER_LOGIN` builds the HUD's fixed set of
  frames (3.2-3.8 ms offline, the audit's row 7), which is the addon's function rather than unasked
  work. `PLAYER_ENTERING_WORLD` republishes `VISIBILITY` and lights the first-run picker's
  two-second fuse (`NS.ScheduleSkinPicker`), so the picker never opens in that frame.
  `PLAYER_REGEN_ENABLED` finishes the secure writes combat deferred, which cannot wait. The font
  preload and the picker's faces go to the library's idle queue, never these frames.
- **Timers over SavedVariables.** None: the addon arms no login timer that walks its SavedVariables.

### Where `settingsDrag` grew (596 → 925.9 → 1885.8)

Measured, not inferred: `tests/perf.lua` was run on every commit from `6722124` (the perf pass) to
`f5d11ec` (PF-18), and each move was then isolated by removing the suspected lines from a scratch
copy of the tree and re-running. The structure signature in `modules/Element.lua` is not the
cause: after `6722124` itself, which added it and brought the drag down from 3.9 KB, every commit
that touched that file measured the same as its parent.

| Commit | Bytes / iter | Cause |
|---|---|---|
| `c381dc8`, `9089559` (LibKa0s v1.37.0, v1.39.0 re-vendors) | 606.9 → 606.7 → 595.9 | library side; this is the 596 the table used to show |
| `285623b` (free placement grabbable by its name plate and its bars) | 595.9 → 885.9 | **the kit mock, not the addon.** `refreshHolder` now calls `RegisterForDrag` on the five elements and `EnableMouse` on the new grip. The mock frame defines neither, so its catch-all `__index` returns a fresh no-op closure on every call: six closures of 48 bytes each, 288 bytes. With those two calls removed the scenario reads 597.9. In the client both are C methods and allocate nothing in Lua |
| `f14b096` (LibKa0s v1.47.0 re-vendor, `OptionsWidgets.lua` only) | 885.9 → 895.9 | library side |
| `8aa8a10` (PF-11, settings on `LibKa0s-Schema-1.0`) | 895.9 → 935.9 | the only change on this path: `NS.SetByPath`, which the scenario calls, became the Schema instance's `Set` in place of the hand-written setter |
| `f5d11ec` (PF-18) | 935.9 → 925.9 | a change to `tests/perf.lua` itself; no addon code moved |
| `c729eba` (PFE-4, the empowered cast's stage marks) | 925.8 → 1885.8 | **the kit mock again.** Every restyle repaints each bar's four stage marks (`paintPips` in `modules/CastBars.lua`), and the mock texture does not define `SetColorTexture`, so its catch-all `__index` builds a 48-byte closure per call: 20 calls, 960 bytes. Found on 2026-12-30 by bisecting `lua tests/perf.lua`; with the `paintPips` call removed from a scratch copy the scenario reads 925.8. In the client it is a C method |

Take away the mock's 1248 bytes and the drag costs about 638 bytes in the addon and the library
together, against about 596 at the perf pass. PF-11's 40 bytes account for nearly all of the rise.

### The restack walk (2026-12-08)

`restackUnchanged` was added on 2026-12-08 (review F-005) and first read **4588.5 bytes/iter**. The
level walk in `modules/RangeFade.lua` built, for every frame it visited, a closure and a table of its
children (`pcall(function() return { frame:GetChildren() } end)`), plus a fresh visited set per unit
and a holder visitor closure per restack. The walk now reads the children as varargs straight off
`pcall(frame.GetChildren, frame)` with `select`, reuses one weak-keyed visited set emptied at the start
of each walk, and stacks the holders through one hoisted visitor: 920.1 after the walk, 720.1 after the
visitor. The last 720 bytes were the kit mock's, not the addon's: the member frame answered
`IsForbidden` through the mock's catch-all `__index` (a fresh 96-byte closure per read) and
`GetFrameStrata` built 48 bytes per call, once per unit each. The scenario now has the member frames
answer both directly, as the client's do, and reads 0.1 under both kit profiles.

### What the pass changed (2026-09-15)

The first run of these scenarios found four real costs; each fix is in the tree and pinned above.

| Finding | Before | After | Fix |
|---|---|---|---|
| Every dotted setting read built a `gmatch` iterator — hit per element per pass by the show decision (`general.includePlayer`) and per resolve (`general.provider`) | resolve: 88 bytes | 0 | the addon's own path reader walked with `find`/`sub`, which yield already-interned strings; reads now go through `LibKa0s-Schema-1.0`'s `Read`, which splits a path once and keeps the parts |
| Every restyle re-laid-out every region, so a color drag re-anchored five bars per 50 ms commit | drag: 115 API calls, **40 `SetPoint`**, 3.9 KB | 25 calls, **0 `SetPoint`**, 596 B | `Element.Reskin` memoizes a structure signature and skips layout when only colors moved (the KickCD F-015 lesson) |
| A color-resolver closure was built on every paint | a closure per paint | one per element / per class | `Element.UnitResolver`, cached `Element.ClassResolver` |
| Measurement noise: cast records, mock duration objects, the kit's AceTimer queue entries and the mock's color recorder were counted as the addon's garbage | cast cycle: 917 B; ticker: 240 B | 16.6 B; 0 | the scenarios build client data outside the measured loop; the ticker pass is called directly; the mock recorders reuse their tables |

## In-game captures

Protocol, bundle shape and the capture index: [perf-analysis/README.md](./perf-analysis/README.md).
Read the **bucket** figures as the addon's cost; treat `fps.deltaMsPerFrame` below ~0.5 ms/frame as
unresolved, not as zero.
