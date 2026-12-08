# Review findings: PartyFrameEnhanced, 2026-12-08

**Verdict: minor issues.** Nothing blocks a release. There are 2 Medium and 6 Low findings, and no Critical or High.

**Resolved scope:** the whole repository (`all`) at `e5d77c5` on `feat/2026-12-08-collection-sweep`, with a clean tree. Profile `wow`, kind `addon`. Clients `retail+forever`, from `scripts/roster_clients.py`.

Standards cross-check: I read the sibling `../WowAddonStandards` checkout at `969d90b`. It was clean, its HEAD matched `origin/master` per `ls-remote`, and I fetched no copy. That is standard **v2.127.0 (2026-12-07)**.

## Measurement run

I ran everything below from scratch today. I wrote output only to a scratch path outside the repo and left every committed artifact untouched. The runner was `~/.claude/dev-copilot/bin/ka0s-bounded` (shortened to `kb` below). The interpreter was `/usr/bin/lua` (Lua 5.1); `luajit` is not installed.

| Suite | Result | Command |
|---|---|---|
| luacheck | **pass**: 0 warnings / 0 errors in 94 files | `kb luacheck .` |
| Headless suite, Retail | **pass**: 687 passed, 0 failed, 1 skipped, 688 total | `kb lua tests/run.lua` |
| Headless suite, Forever | **pass**: 687 passed, 0 failed, 1 skipped, 688 total | `KA0S_KIT_CLIENT=forever kb lua tests/run.lua` |
| Test-case inventory | **pass**: Total **687** under both profiles, identical to each other | `kb lua tests/run.lua --list` (and with `KA0S_KIT_CLIENT=forever`) |
| Offline perf (`tests/perf.lua`) | **ran**, both profiles, every assertion held (exit 0) | `kb lua tests/perf.lua` (and with `KA0S_KIT_CLIENT=forever`) |
| Complexity (sighted, kit rev 68) | **pass**: 0 warnings, max CCN 14, 16157 NLOC / 2278 functions, no blind files, no crashed files | `kb bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` |
| `make test` | **not applicable**: no root `Makefile` | — |
| Vendor sync, `libs/LibKa0s/` | **pass**: compared with `git archive v1.124.1 LibKa0s` (the tag named in CLAUDE.md's provenance line). The only differences are 216 `Only in <archive>` lines: the icon catalog this consumer prunes by design, and `media/sounds/callout` (CLAUDE.md lists the 12 icons it keeps). No file differs in content. | `diff -rq <archive>/LibKa0s libs/LibKa0s` |
| Vendor sync, `tests/_kit/` | **pass**: identical to `testkit/` at v1.124.1 | `diff -rq <archive>/testkit tests/_kit` |
| Cross-addon, class 1 (slash tokens) | **clean**: 21 roster addons, 40 roots, no collisions, no raw `SLASH_*` in loaded source. This addon owns `pfe` and `partyframeenhanced`. | the two loops in the review spec, run from the GIT directory |
| Cross-addon, class 2 (vendored minors) | **split, 2 lines**: 19 addons are at the v1.124.1 line. LootHistory and TradeCraft carry `Feed:5 ForeverDB:5 Recipes:1` where the rest carry `Feed:4 ForeverDB:4` and no Recipes. Mid-sweep; see **F-008**. | the class-2 loop |
| Cross-addon, class 3 (payload bytes) | **clean**: against AbsorbTracker, the only difference is one pruned media directory (`media/icons/phosphor`). This addon has 200 payload files and AbsorbTracker 202. | `diff -rq AbsorbTracker/libs/LibKa0s PartyFrameEnhanced/libs/LibKa0s` |
| Cross-addon, class 4 (`## Interface:`) | **clean**: one Retail slot value (`120105`) and one Forever slot value (`16001`) across the roster. This addon's line is `120105, 16001`, the right shape for `retail+forever`. | the class-4 loop |
| Library baseline at v1.124.1 | 29 majors; kit revision 68; 6390 payload files at the tag (icon catalog included). The per-major minors line matches this addon's class-2 line exactly. | `git -C ../LibKa0s …` (the review spec's baseline table) |

**Committed artifacts compared with today's run:**

- `docs/test-cases.md`: **agrees**. Total 687; the only diff line is the runner's own slot-wait banner. The README badge `Tests-687/687_passing` agrees too.
- `docs/automated-tests/RESULTS.md`: **stale but not contradicted**. The newest bundle is `20261104-042115` at `a9b2e43`, 68 commits behind HEAD. It recorded 2188 functions, max CCN 14, 647/1/648. Today's run has 2278 functions, max CCN 14 and 687/1/688. Its watch list is empty, and today's run warns on nothing, so there is no drift in the watch list.
- `docs/performance.md`: **stale on three figures** (F-006). `castStartStop` reads 0.6 bytes/iter today, against 0 in the write-up. `probeOverheadOff` and `probeOverheadOn` read 0.6 and 1.2, against 0 and 0.5. All three are under their 24-byte ceilings.

**Blizzard symbols checked against source** (`events-frames-taint-§9`), all at `wow-ui-source@440c243` (the `live` branch). None of these is a finding:

- `CompactPartyFrameMixin:RefreshMembers` is at `Blizzard_UnitFrame/Shared/CompactPartyFrame.lua:159`.
- `PartyFrameMixin:UpdatePartyFrames` is at `Blizzard_UnitFrame/Shared/PartyFrame.lua:160`.
- `EditModeManagerFrameMixin:UseRaidStylePartyFrames` is at `Blizzard_EditMode/Shared/EditModeManager.lua:468`.
- The CompactUnitFrame `outOfRange` field is written at `Blizzard_UnitFrame/Shared/CompactUnitFrame.lua:1050-1051`, and its `SetAlpha` at `:1518`.
- `displayedUnit` is set at `CompactUnitFrame.lua:244`.
- The classic `unitToken` field is set at `Blizzard_UnitFrame/Mainline/PartyMemberFrame.lua:334`.

**Not run here, because it needs the client:** taint under real combat, the secret-value probe behind F-001, the in-combat follow, and the in-client half of the cross-addon pass. All of these are in `03_SMOKE_TESTS.md`.

---

## Medium

### F-001: Truth tests on values the client can make secret `[taint]`

- **Where:**
  - `core/Compat.lua:98`: `if name then return "cast", name, texture, notInterruptible end`
  - `core/Compat.lua:100`: `if not cname then return nil end`
  - `core/Compat.lua:210`: `if ok and index and SetRaidTargetIconTexture then`
  - `modules/CastBars.lua:179`: `el.text:SetText(cfg.showName and name or "")`
  - `modules/CastBars.lua:181`: `if el.icon then el.icon:SetTexture(texture or FALLBACK_ICON) end`
  - `modules/CastBars.lua:229`: `if not UnitCastingInfo(el.unit) and not UnitChannelInfo(el.unit) then`
  - `modules/UnitButtons.lua:113`: `if pct then`, where the value comes from `UnitHealthPercent` on a compound token at `:112`
  - `modules/UnitButtons.lua:137`: `btn.text:SetText(name or "")`
  - `modules/UnitButtons.lua:152`: `btn.text:SetText(showName and name or "")`
- **Problem:** Each of these is a truth test (`if s`, `not s`, `s or x`) on a string or number the client can return secret: a party member's cast name or texture, a compound token's name, health percent or marker index. The vendored catalog at `docs/midnight-quirks.md:97-98` says such a test "is contested (§6); until it is probed, compare with `nil`". The open probe at `docs/midnight-quirks.md:323` names this addon as one of the two that rely on it. One sibling, MultiMeters, records `value or 0` raising on a secret number. That is the same shape as `:113`.
- **Impact:** If a build raises on these tests, every party cast bar and every target-frame percent breaks inside instances, on every event and every 0.2 s tick. The fix (compare with `nil`) costs nothing.
- **Reachability:** Any player in a party inside an instance, in combat, on the default profile (`target.showPercent` defaults to true). It runs on every party-member cast event, every 0.1 s cast tick and every 0.2 s target tick. **Unverified either way:** the owner-marked smoke checks CAST-5 and UNIT-2 (`docs/smoke-tests.md:324-325`, `:360-361`, 2026-10-10) record zero Lua errors in a dungeon in combat. That is evidence it did not raise on that build. It is not evidence for 12.1.5. I graded Medium rather than guessing upward.
- **Test coverage:** The suites over these paths (`test_compat`, `test_castbars`, `test_targetframes`) cannot go red for this. A Lua mock cannot trap a truth test, so their green does not cover it.
- **Fix direction:** Compare with `nil` (`name ~= nil`, `texture == nil and FALLBACK_ICON or texture`), as the vendored catalog at `docs/midnight-quirks.md:98` directs. That stays inside the standard (client-quirks §2).

### F-002: Target and pet frames read a stale `cfg` while a profile is being adopted `[design]`

- **Where:**
  - `modules/TargetFrames.lua:366-367`: `ev:RegisterMessage(NS.MSG.PROFILE, whenReady(function()` / `cfg, gen = NS.db.profile.target, NS.db.profile.general`
  - `modules/PetFrames.lua:225-226`: the same for `pet`
  - Reached first from `core/PartyFrameEnhanced.lua:331` (`if NS.ApplySkinChoice then NS.ApplySkinChoice() end`, which fires `OnLooksChanged`) and `:335` (`NS.ReevaluateEnabled()`, which can run each module's `Resume`)
  - Both run before `:336` (`publishProfile()`), which is what re-binds `cfg`.
- **Problem:** On a profile switch, copy or reset, the `OnLooksChanged` receivers (`modules/TargetFrames.lua:383`, `modules/PetFrames.lua:242`) and the latch's `Resume` run `reskinAll` and `refreshAll` against the **outgoing** profile's section. AceDB has already stripped that table of every default-valued key. CastBars fixed exactly this class with `rebind()` (`modules/CastBars.lua:67-68`, finding R6-PF1, a nil `uninterruptibleColor`). The two secure-button features never received the same fix.
- **Impact:** Today it self-heals within the same dispatch. Each nil read lands on a guard (`Element.Stored`, `modules/Element.lua:357`) or an `or` default, and the PROFILE receiver repaints. But the stale pass queues secure writes it will immediately replace. For example, `cfg.clickToTarget` reads nil, so `ApplyClicks(btn, false)` runs at `modules/TargetFrames.lua:301`. The pass also does a full restyle twice. The first new read of a stripped sub-table (`cfg.X.r`) on this path becomes the R6-PF1 crash again.
- **Reachability:** Any player who switches, copies or resets a profile where the new profile changes the skin or the `enabled` state. It happens once per such profile event.

## Low

### F-003: `docs/midnight-quirks.md` contradicts itself on truth tests `[naming]`

- **Where:** `docs/midnight-quirks.md:349-350`, the addon's own section: "Nil-ness of a return is never secret either, which is what makes `if name then` and the stale-bar check safe." The vendored block at `:97-98` in the same file says a truth test "is contested (§6); until it is probed, compare with `nil`".
- **Problem:** The addon's section treats a nil comparison and a truth test as the same thing. The standard keeps them apart.
- **Impact:** A maintainer reading the addon's section will keep writing the pattern behind F-001.
- **Reachability:** A doc; no runtime effect.

### F-004: In a raid the addon still does roster work, and a comment says it does not `[perf]` `[naming]`

- **Where:**
  - `core/Units.lua:46`: "Solo or in a raid of any size the addon shows nothing and registers nothing."
  - `modules/CastBars.lua:455`: `NS.SafeRegisterEvent(ev, "GROUP_ROSTER_UPDATE", function() if cfg then recolorAll() end end,`. There is no `InParty` gate.
  - `modules/Providers.lua:353` and `:365`: `GROUP_ROSTER_UPDATE` is one of the `BURST_EVENTS`, so every roster event runs `burst()` (`:66-72`), which schedules three resolves and allocates two closures.
- **Problem:** Raid roster churn recolors five hidden cast bars and schedules three resolves that each find an empty map. The comment claims nothing is registered.
- **Impact:** Small, steady waste in raids. The comment misleads anyone auditing the disabled and solo paths.
- **Reachability:** Any player in a raid with the addon enabled, on every `GROUP_ROSTER_UPDATE`.

### F-005: Each restack walks the party frame's whole subtree and allocates as it goes `[perf]`

- **Where:**
  - `modules/RangeFade.lua:232` (`local function topLevel(frame, seen)`) and `:240` (`local okKids, kids = pcall(function() return { frame:GetChildren() } end)`)
  - Called from `RangeFade.StackFor` at `:280`
  - Run by `restack` at `:307` on every `LAYOUT`, `VISIBILITY`, `PROFILE` and general `CONFIG` (`:408-413`). In combat it is deferred through `syncStrata` at `:331`.
- **Problem:** Each restack makes one closure, one table and one `seen` set per descendant, for five units, recursively through every child frame. Blizzard's raid-style frames carry dozens of aura buttons. No `tests/perf.lua` scenario covers it.
- **Impact:** Cost is **unverified**: no scenario and no capture bucket measures it. It runs on every combat transition and every re-sort, not per frame.
- **Reachability:** Any player in a party with the elements attached. It runs once per out-of-combat layout or visibility event, and once at each regen flush.

### F-006: `docs/performance.md` no longer matches today's offline run `[perf]`

- **Where:**
  - `docs/performance.md:89`: `castStartStop` … `| 55 | 0 |`
  - `:94`: `probeOverheadOff` / `On` … `| 0 / 0.5 |`
  - `:134`: "`castStartStop` reads 0"
- **Problem:** Today's `kb lua tests/perf.lua` reads castStartStop **0.6**, probeOverheadOff **0.6** and probeOverheadOn **1.2** bytes/iter. The Forever profile gives the same bytes. All are under the 24-byte ceilings.
- **Impact:** The write-up claims "steady state is exactly 0", which today's run contradicts. It is a small drift, but it is the evidence the zero-overhead claim rests on.
- **Reachability:** Docs only; no runtime effect.

### F-007: Two leftovers on the skin picker's deferral paths `[error-handling]`

- **Where:**
  - `core/SkinSetup.lua:363-371`: a combat-held picker start takes a **new** bus target each time (`:365`, `pickerTarget = NS.NewBusTarget and NS.NewBusTarget()`). `dropPickerDeferral` (`:322`) calls `UnregisterAllEvents()` on it but never releases it from the bus record.
  - `core/SkinSetup.lua:404-406`: the notice's `C_Timer.After(NOTICE_RETRY, …)` retry is never canceled at a stand-down.
- **Problem:** The bus record grows by one dead target for every combat-held picker start, and slash-commands-§7 asks for every timer to be canceled on the stand-down. On a stood-down addon the retry fires at most once more, takes the stood-down branch and stops.
- **Impact:** Negligible today: a few tables per session and one stray callback.
- **Reachability:** A player whose first-run picker or one-time skin notice comes due while they are in combat. That is once per profile, or once per release.

### F-008: LootHistory and TradeCraft override this addon's diagnostics library code `[cross-addon]`

- **Where:** This addon's `libs/LibKa0s` (v1.124.1) compared with LootHistory's (v1.128.0) and TradeCraft's (v1.127.0).
  - Class 2: `Feed` 4→5, `ForeverDB` 4→5, `Recipes` absent→1.
  - Per-file minors that differ from LootHistory: `DIAG_MINOR` 15→16 (`DebugLogDiagnostics.lua`), `HEADER_MINOR` 3→4 (`WidgetsHeader.lua`), plus Feed files this addon does not wire.
- **Problem:** LibStub admits the higher minor whatever the load order. With either sibling loaded, `/pfe diagnostics` and `/pfe debug diagnostics` run DebugLogDiagnostics minor 16, which this addon never tested.
- **Impact:** This is the expected state mid-sweep, and minors are additive. It is latent unless minor 16 changed something this addon's sections rely on.
- **Reachability:** Any player running PartyFrameEnhanced together with LootHistory or TradeCraft. All three repos are involved.
- **Fix direction:** Re-vendor the whole `libs/LibKa0s` folder to the sweep's tag as its own commit. Never edit either copy.

---

No `[upstream]` findings: no defect was found inside `libs/` or `tests/_kit/`.

**Non-findings I measured and recorded:**

- Lint: clean.
- Locale coverage: 245 distinct `L["…"]` keys across core, modules and settings, and 0 missing from `locales/enUS.lua`, checked by a scratch Python scan over `git ls-files '*.lua'` minus `libs/`, `tests/` and `locales/`.
- Load lists: `tests/run.lua:24-25` derives them from the TOC (`Loader.tocFiles`), with the library from its XML.
- The disabled conformance suite carries 18 `red under:` notes and asserts on the mock's registration set.
- Every Blizzard hook resolves in the live source (listed above).
- No interface-number detection and no `WOW_PROJECT_*` read in authored code.
