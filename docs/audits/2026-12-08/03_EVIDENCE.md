# 03 — Evidence: Ka0s Party Frame Enhanced (HEAD `e5d77c5`, standard v2.127.0)

Every command below ran from the repo root on 2026-12-08. Output is pasted as it printed (trimmed where
marked), and each block states what it covered and what it left out. Every cited `file:line` was re-read
before it was written, and the cited text is quoted beside it.

## E0. Standard source and kind

```
$ git -C ../WowAddonStandards status --porcelain          # (empty)
$ git -C ../WowAddonStandards rev-parse HEAD
969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f
$ git -C ../WowAddonStandards ls-remote origin refs/heads/master
969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f	refs/heads/master
$ head -1 ../WowAddonStandards/standards/STANDARDS.md
# Ka0s WoW Addon Standard (v2.127.0, 2026-12-07)
$ dev-copilot-profile
profile=wow  kind=addon  name=PartyFrameEnhanced  reason=toc:## Interface
```

`standards/ADDONS.md:32`: "| Ka0s Party Frame Enhanced | … | Retail · Forever | Enabled · Locked | unlock | none |"

## E1. Tests, lint, complexity (all through `~/.claude/dev-copilot/bin/ka0s-bounded`)

```
$ ka0s-bounded lua tests/run.lua
687 passed, 0 failed, 1 skipped, 688 total          EXIT 0
$ KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua
687 passed, 0 failed, 1 skipped, 688 total          EXIT 0
  SKIP  diagnostics contract: an addon that opts out lands the report and leaves logging off — this addon
        keeps the default (Kit.diagnostics.enablesLogging is not false) …        (the one declared skip, both runs)
$ ka0s-bounded luacheck .
Total: 0 warnings / 0 errors in 94 files            EXIT 0
$ ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle
  complexity  pass  — 0 warnings (fun rate 0.00), 16157 NLOC / 2278 funcs, avg NLOC 6.5, avg CCN 2.1 (max 14) …
  record:  newest bundle 20261104-042115 measured a9b2e43, 68 commit(s) behind HEAD
$ tail -1 docs/automated-tests/20261104-042115/complexity.txt (totals row)
     15614       6.5     2.1       51.6     2188            0      0.00    0.00
$ git rev-list --count a9b2e43..HEAD
68
$ ka0s-bounded lua tests/run.lua --list > <scratch>/list.md; diff docs/test-cases.md <scratch>/list.md
(no output: INVENTORY-IDENTICAL)
```

Scope: the suite and lint cover what `tests/run.lua` and `.luacheckrc` cover. `.luacheckrc:8` reads
`exclude_files = { "libs/", "docs/audits/", "docs/reviews/", "_dev/", "tests/_kit/" }`, with no bare `tests/`.
The config has no top-level `ignore`: every `212/self` is per file (`.luacheckrc:68-94`). `tests/_kit/framework.lua:20`:
`Kit.VERSION = 68`. Manifests `20261009-191745` through `20261104-042115` carry `blindFiles` 0, and from
`20261031-202100` on `crashedFiles` 0. RESULTS.md watch list (`docs/automated-tests/RESULTS.md:110-115`):
`| Function | CCN | Location | Disposition |` then "None.". `grep -c 'Accepted'` gives 0.

## E2. Vendored payloads (library-stack-§7, testing-§11)

```
$ grep -n 'Bundles \[LibKa0s\]' CLAUDE.md README.md
CLAUDE.md:42:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).
$ grep -n -A1 'Bundles \[LibKa0s\]' CLAUDE.md | tail -1
43-LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high.
$ git -C ../LibKa0s archive v1.124.1 LibKa0s testkit | tar -x -C <scratch>/lk
$ diff -r <scratch>/lk/LibKa0s libs/LibKa0s | wc -l
216
$ diff -r <scratch>/lk/LibKa0s libs/LibKa0s | grep -v '^Only in <scratch>/lk/LibKa0s/media/icons'
Only in <scratch>/lk/LibKa0s/media/sounds: callout
$ diff -r <scratch>/lk/testkit tests/_kit | wc -l
0
$ find libs/LibKa0s/media/icons -type f | sort
CREDITS.txt LICENSE-open-iconic.txt chevron-down.tga chevron-up.tga clear.tga close.tga confirm.tga copy.tga
eye.tga info.tga move.tga reset.tga settings.tga volume-high.tga
```

Scope: the whole ship folder and the whole testkit at the tag `CLAUDE.md` names, not `HEAD`. The 215 icon
lines are all `Only in <tag>` for undeclared icons. No line reads `differ`, and no line reads
`Only in libs/…`. `media/sounds/` is empty and the repo has no `LibKa0s sounds:` line, which means `none`.

## E3. Line endings (line-endings-§1–§7)

```
$ tr -d '\r' < .gitattributes | grep -n '^\* text=auto eol=\(crlf\|lf\)$'
26:* text=auto eol=crlf
$ tr -d '\r' < .gitattributes | grep -nE '^\*\.(sh|py) text eol=lf$'
36:*.sh text eol=lf
37:*.py text eol=lf
$ tr -d '\r' < .gitattributes | grep -c ' binary$'
20
$ diff <(tr -d '\r' < .gitattributes | head -84) <canonical client-bound body from line-endings.md>
(no output; the file is 84 lines, so it has no tail)
$ git ls-files -z | xargs -0 sh -c '<the playbook's byte-count loop>' sh | tr -cd '\0' | wc -c
0
```

Scope: the whole tracked set with no exclusions. Gate: `tests/run.lua:146`
`{ name = "test_eol", dir = "tests/_kit/" },`.

## E4. Packaging, generators, bindings, logo

```
$ <AUDIT.md packaging checks (a), (b), (c)>        # (no output from any of the three)
$ git ls-files '*.py' '*.sh'
tests/_kit/run-automated-tests.sh                  # vendored, not a generator
$ ls Bindings.xml                                  # No such file
$ python3 (TGA header of media/logos/partyframeenhanced.logo.128.tga)
type 2 w 128 h 128 bpp 32
```

`PartyFrameEnhanced.toc:13` reads `## X-Curse-Project-ID: 1698335`.

## E5. Register and issue store (read first)

`docs/ARCHITECTURE.md:663` `## Documented deviations`. Row 1 is at `:667`. Its Decided cell reads "2026-10-01
(GI-PF-02, #3; owner default D9 in the 2026-10-01 GitHub issue pass, pending the owner's ratification)".
Its trigger reads "Blizzard offers a safe by-header unwrap, or the standard extends the `hooksecurefunc`
carve-out to secure wraps that cannot be unwrapped safely". Row 2 is at `:668`. Its Why reads "… Filed by the
2026-09-23 audit as PFE-15 (`docs/audits/2026-09-23/`); registered by commit 79cd225 (PF-22) …".

```
$ git cat-file -t 79cd225; git cat-file -t abfd7e9
commit
commit
$ gh issue list --state all --limit 200 --json number,title,state,labels,url,body   (17 issues)
1 CLOSED will-not-do  Support raid frames
2 OPEN triaged  Attach to more frame systems …      3 CLOSED done  Re-anchor … through a secure handler
4–9, 11 OPEN triaged (features)                      10, 12, 14 CLOSED done
13 OPEN untriaged  Fade elements by their own range check …
15 OPEN triaged  Settings missing and LUA errors when opening some settings on WoW:F
16 OPEN untriaged  Cast Bars > Icon: dim Icon side …
17 OPEN untriaged  Smoke INSTALL-4 lists only five of the twelve declared icons
$ ls docs/pending                                  # No such file or directory
```

v2.127.0's change to the rule row 1 cites, `slash-commands.md:214`: "The **one sanctioned exception is a
registration the API gives no way to undo** (widened from `hooksecurefunc` alone in v2.127.0) … An addon
**MUST NOT** generalize this carve-out to anything that has a real unregister".

**PFE-38.** #15's 2026-10-03 comment names the cause: "the bundled AceGUI-3.0 CheckBox widget calls the
Blizzard global `SetDesaturation` (`AceGUIWidget-CheckBox.lua:130`), which the WoW:F client does not define."
The vendored widget today reads `libs/AceGUI-3.0/widgets/AceGUIWidget-CheckBox.lua:4`:
`local Type, Version = "CheckBox", 27`, then `:127` `self.check:SetDesaturated(true)` and `:130`
`self.check:SetDesaturated(false)`. The fixes arrived in commit `c3cf185` ("WFP-ACE-PFE: Vendor Ace3 ac3d1225
(CheckBox v27, ColorPicker v29, AceDB 40)") and in the smoke `1e5c92a` ("W2-SMOKE: Record the owner's WoW
Forever smoke pass").

## E6. PFE-32: one-shot timers that outlive the stand-down

The standard's text, `slash-commands.md:216`: "A callback that can fire after a stand-down **MUST** be armed
on a cancelable timer — `C_Timer.NewTimer`, or AceTimer, which `CancelAllTimers` takes — and that timer
**MUST** be canceled at stand-down. The skin notice's combat retry in the per-addon `core/SkinSetup.lua`
(`C_Timer.After(NOTICE_RETRY, …)` inside `NS.MaybeShowSkinNotice`, whose stood-down branch can still write
`db.global.skinNotice`) is the measured case".

Census over the TOC-derived load list (41 authored files; `libs/` and `tests/` excluded, since the client
loads no test file):

```
$ loadlist | xargs grep -nE 'C_Timer\.|NewTicker|ScheduleTimer|ScheduleRepeatingTimer|SetScript\("OnUpdate"'
core/SkinSetup.lua:404:    if why == "combat" and not noticeWaiting and type(_G.C_Timer) == "table" and _G.C_Timer.After then
core/SkinSetup.lua:406:        _G.C_Timer.After(NOTICE_RETRY, function()
core/SkinSetup.lua:424:    if pickerTimer or not (NS.addon and NS.addon.ScheduleTimer) then return end
core/SkinSetup.lua:425:    pickerTimer = NS.addon:ScheduleTimer(function()
modules/CastBars.lua:147:        el:SetScript("OnUpdate", onUpdate)
modules/CastBars.lua:150:        el:SetScript("OnUpdate", nil)
modules/Providers.lua:60:    C_Timer.After(0, runScheduled)
modules/Providers.lua:71:    C_Timer.After(0.1, function() if gen == burstGen then Providers.Request() end end)
modules/Providers.lua:72:    C_Timer.After(0.5, function() if gen == burstGen then Providers.Request() end end)
modules/TargetFrames.lua:181:        ticker, tickerInterval = NS.addon:ScheduleRepeatingTimer(tick, interval), interval
settings/OptionsSetup.lua:81:    scheduleTimer = function(fn, delay) return NS.addon:ScheduleTimer(fn, delay) end,
```

The four `C_Timer.After` lines are the finding. The AceTimer handles and the `OnUpdate` are cancelable, and
`tests/test_disabled.lua` step 4 sees them.

- `core/SkinSetup.lua:389-392`:
  `local noticeStore = { get = …, set = function(v) local g = noticeGlobal(); if g then g.skinNotice = v end end, }`
- `core/SkinSetup.lua:397-399`: `if NS.IsStoodDown and NS.IsStoodDown() then` / `-- A stood-down addon shows
  nothing, but a seen record still silences the rest (SG-L3).` / `O.SkinNotice(nil, noticeStore, true)`
- `core/SkinSetup.lua:406-409`: `_G.C_Timer.After(NOTICE_RETRY, function()` / `noticeWaiting = false` /
  `NS.MaybeShowSkinNotice()` / `end)`. `:381` reads `local NOTICE_RETRY = 5`.
- `modules/Providers.lua:57-60`: `function Providers.Request()` / `if suspended or scheduled then return end` /
  `scheduled = true` / `C_Timer.After(0, runScheduled)`
- `modules/Providers.lua:71-72`: the two follow-ups quoted above. `:224` reads `if suspended then return end`
  (top of `Providers.Resolve`). `:400` reads `burstGen = burstGen + 1` (inside `Providers:Suspend`).

**PFE-32a.** `tests/test_disabled.lua:26`: `local function settle() while mocks.__fireTimers() > 0 do end end`.
`:70`: `local function enable(on) NS.SetByPath("enabled", on) settle() end`. `:125`:
`assertEqual(#mocks.__timers(), 0, "no AceTimer handle, no C_Timer ticker, no OnUpdate")`. The disable
drains every pending timer before step 4 reads the queue.

## E7. PFE-33 and PFE-34: stored writes (architecture-§5)

```
$ grep -rnE '(profile|global|db|owed|sec|p|g)\.[A-Za-z_.]+ *= *[^=]' --include='*.lua' core modules settings \
    | grep -iE 'profile|global|db\.|owed\.|sec\.|skinNotice|\bg\.' | grep -v '^\S*:[0-9]*:\s*--'
core/Database.lua:66:            sec.barTextureFromSkin = true            # load-pass step (class c)
core/Database.lua:67:            sec.fontFromSkin = true                  # load-pass step
core/Database.lua:68:            sec.borderStyleFromSkin = sec.borderShow ~= true
core/Database.lua:82:        if type(sec) == "table" and sec.fontFlags == "OUTLINE" then sec.fontFlags = "@skin" end
core/Database.lua:217:            g.schemaVersion = stamp                   # the runner's stamp
core/Database.lua:220:    if stamp < NS.SCHEMA_VERSION then g.schemaVersion = NS.SCHEMA_VERSION end
core/SkinSetup.lua:350:    if owed and NS.db and owed ~= NS.db.profile and owed.locked == false then owed.locked = nil end
core/SkinSetup.lua:391:    set = function(v) local g = noticeGlobal(); if g then g.skinNotice = v end end,
```

Scope: `core/`, `modules/` and `settings/`, with comments dropped. The `Database.lua` hits are the load pass
(named in `docs/schema.md`). The two `SkinSetup.lua` hits are PFE-33 and PFE-34.

```
$ grep -rn 'skinNotice' docs/*.md README.md CLAUDE.md DEPENDENCIES.md      # (no output)
```

`docs/schema.md:127-131`: `## Global`, then a code block listing only
`global.schemaVersion = 0 …` and `global.minimap = { hide = false } …`. `docs/schema.md:120` opens
`## Named non-setting state (architecture-§5)`, whose one bullet names the three `*.position` keys.

## E8. PFE-35, PFE-36, PFE-27: hub shape

```
$ awk '/^## /{print NR": "$0}' docs/ARCHITECTURE.md; wc -l docs/ARCHITECTURE.md
8: ## Overview            93: ## Module Map        108: ## Settings Schema     158: ## Message Bus
182: ## Slash Commands    205: ## Launcher         230: ## Event Subscriptions 266: ## The disabled state is total
352: ## Taint Notes       408: ## Frame layering   430: ## Skins               573: ## Known Limitations
614: ## Documentation map 663: ## Documented deviations
675 docs/ARCHITECTURE.md
```

Section lengths from those offsets: Overview 85, Module Map 15, Settings Schema 50, Message Bus 24, Slash
Commands 23, Event Subscriptions 36, Taint Notes 56, Known Limitations 41. Two non-mandated sections add
86 (the disabled state) and 143 (Skins).

- `docs/ARCHITECTURE.md:628-639`, the Conditional table, has eight rows (perf-analysis/README, slash-dispatch,
  profiles, midnight-quirks, forever-quirks, compat-layer, message-bus, debug). No row names
  `known-limitations.md`, `taint.md` or `forever-probes.md`. `:635`: "| `midnight-quirks.md` | Present |
  Always (documentation-§3): the vendored client-quirks catalog …".
- `documentation.md:342-343`: "A Tier 2 doc whose trigger has not fired is recorded as a row in
  `## Documentation map` carrying the trigger — not silently absent."
- `docs/ARCHITECTURE.md:59`: `### Per-client features` (inside `## Overview`, which runs `:8-92`). `:62`:
  "**All features serve both clients.**"
- `docs/ARCHITECTURE.md:40`: "Build status: v1.2.0 is the latest release (2026-10-09), gated on the release run …",
  the opening of the release narrative that runs to `:57`.
- Probe sweep for forever-probes (code and live docs, quirks files excluded):
  `git grep -niE 'probe|unmeasured|not yet measured' -- core modules settings docs/*.md` finds only the
  perf probe and a concat probe in `core/CoreSetup.lua:22`. `docs/forever-quirks.md:322-324`:
  "## PartyFrameEnhanced-specific quirks" / "None recorded yet."

Docs census (the `.md` files under `docs/`, the frozen stores excluded):

```
$ git ls-files 'docs/*.md' | grep -vE '^docs/(audits|reviews|revendor|superpowers|investigations|seed-research)/|^docs/automated-tests/[0-9]|^docs/perf-analysis/[0-9]'
docs/ARCHITECTURE.md docs/automated-tests/README.md docs/automated-tests/RESULTS.md docs/common-tasks.md
docs/compat-layer.md docs/data-flow.md docs/debug.md docs/forever-quirks.md docs/midnight-quirks.md
docs/module-map.md docs/perf-analysis/README.md docs/performance.md docs/profiles.md docs/schema.md
docs/scope.md docs/settings-panel.md docs/slash-dispatch.md docs/smoke-tests.md docs/test-cases.md docs/testing.md
```

All 20 are registered exactly once. No row dangles, and the hub's self-row is a MAY, filed neither way.

Quirks blocks (the text between the `BEGIN VENDORED` and `END VENDORED` markers, CR stripped, diffed
against the section files at `969d90b`):

```
midnight-quirks: 0 diff lines        forever-quirks: 0 diff lines
```

`docs/midnight-quirks.md:8` carries the stamp `<!-- BEGIN VENDORED: quirks catalog v2.127.0 (source: WowAddonStandards) -->`, and
`docs/forever-quirks.md:12` carries `<!-- BEGIN VENDORED: forever quirks catalog v2.127.0 (source: WowAddonStandards) -->`.

```
$ cat core/Compat*.lua | grep -cE '^\s*function\s+[A-Za-z_][A-Za-z0-9_]*\.'
14
```

## E9. PFE-37: smoke drift

`docs/smoke-tests.md:62-63`: "**INSTALL-4. A clean load on the vendored LibKa0s.** With `libs/LibKa0s` at
the tag `CLAUDE.md`'s provenance line names (v1.91.0: Core 17, …". `:66`: "`LibKa0s icons:` line declares
(clear, close, copy, eye, settings; the last two are the skin picker's)". Compare `CLAUDE.md:42-43` (v1.124.1,
twelve icons). Issue #17 records the same thing.

## E10. Re-vendor bundles (audit-review-history)

```
horizon 2026-09-23
$ <AUDIT.md vendored/recorded loop>; wc -l vendored recorded
43
57
$ grep -vxF -f recorded.txt vendored.txt          # (no output: 0 unrecorded)
```

## E11. Events, hooks and chat (events-frames-taint-§1/§9/§10/§11)

```
$ loadlist | xargs grep -nE 'Register(Unit)?Event|RegisterMessage|RegisterBucketEvent'   (trimmed)
every raw event registration goes through NS.SafeRegisterEvent / SafeRegisterUnitEvent / SafeRegisterEvents
($ e.g. modules/Providers.lua:365-367, modules/CastBars.lua:364, core/PartyFrameEnhanced.lua:135, :169)
$ grep -rnE 'hooksecurefunc|HookScript' (load list): modules/Providers.lua:84-86, :92; modules/RangeFade.lua:136, :138;
  modules/TargetFrames.lua:322-323
$ grep -n 'hookMethod(' modules/Providers.lua
140:        hookMethod("CompactPartyFrame.RefreshMembers", CompactPartyFrame, "RefreshMembers")
159:        hookMethod("PartyFrame.UpdatePartyFrames", PartyFrame, "UpdatePartyFrames")
$ gh api repos/Gethe/wow-ui-source/commits/live --jq .sha      # 12.1.7 (71319), 2026-12-05
440c243e015489ff216f2f57a92530ee10643c2d
```

- `wow-ui-source@440c243:Interface/AddOns/Blizzard_UnitFrame/Shared/PartyFrame.lua:160`: `function PartyFrameMixin:UpdatePartyFrames()`
- `wow-ui-source@440c243:Interface/AddOns/Blizzard_UnitFrame/Shared/CompactPartyFrame.lua:159`: `function CompactPartyFrameMixin:RefreshMembers()`
- The other hooks target widget methods and scripts (`SetAlpha`, `SetAlphaFromBoolean`, `OnShow`, `OnHide`,
  `OnAttributeChanged`), not UI-source functions.
- §10: a grep for `Blizzard_*` and FrameXML handler calls finds none. §11: `SendChatMessage|macrotext` finds 0.

## E12. Clients, frame layering, skinning, display characters, options (code scope `core modules settings locales defaults`)

```
WOW_PROJECT_|GetBuildInfo                         -> 0
ForeverDB reads / LoadAddOn                       -> 0
SetFrameStrata("  /  SetFrameLevel(<n>  /  SetFrameLevel(x:GetFrameLevel()   -> 0 / 0 / 0
TestStrip|DragHandle|HeaderButtons|onRightClick|tooltipPlace|place = {      -> 0
SetOwner(|ANCHOR_|GetCursorPosition               -> settings/ElementRows.lua:29, :69 (ANCHOR_MODES, a local name; not tooltips)
DevTools_Dump / "(Sample|Mock)…" / "probe"        -> 0 / 0 / 0
EllesmereUIDB                                     -> modules/Providers.lua:315 (register row 2)
stockDefault / LSM30_ / SharedMediaWidgets dir    -> 0 / 0 / absent
MakeCloseButton(                                  -> core/CoreSetup.lua:125 (the one wrapper)
SettingsPanel|HideUIPanel|ToggleGameMenu|OpenToCategory -> 0
Keybinding API                                    -> 0
(Send|Register)Message("Ka0s_                     -> 0;  "Ka0s_…" literals only core/Bus.lua:104-107, PascalCase tails
RegisterOwner(                                    -> core/SkinSetup.lua:543
Set(TextColor|ColorTexture|VertexColor|Backdrop…)( outside SkinSetup ->
  modules/Anchor.lua:268 (paintPlate: NS.Skin.Color("pf.mover") at :264), modules/Element.lua:343-352
  (Element.Drawn resolve), modules/StandIn.lua:103, :105, :131 (the stand-in imitates the party frame)
§21 units/Max/alpha/&                             -> the only hits are debug strings' "(s)" plurals; no label
disabledIf                                        -> non-color rows only (settings/ElementRows.lua:62, :73, General.lua:245, Pet/TargetFrames marker and health rows)
non-ASCII / \2xx escapes in painted strings       -> — (\226\128\148) and · (\194\183): both in the safe set; → only in debug lines
```

`core/Constants.lua:60` reads `C.LAYERS = {`. `core/SkinSetup.lua:258-259` reads `local PREVIEW = {` /
`mode = "unlock",`. `tests/run.lua:137-138` declares `test_skin_values` and `test_skin_switch` with `dir = "tests/_kit/"`.

## E13. Slash, launcher, debug

- `settings/Slash.lua:100-104`: `local LIVE_WHILE_DISABLED = { "help", "config", "version", "enable",
  "disable", "debug", "perf", "get", "set", "list", "reset", "resetall", "diagnostics", "status", "profile", }`
- `settings/Slash.lua:61`: `function() NS.DebugLog:RunDiagnostics() end},`. `:259-270` is `runDebug` (PFE-31).
- `core/LauncherSetup.lua:46-103` (descriptor): `label = "Ka0s Party Frame Enhanced"`,
  `isEnabled`, `setEnabled = function(on) NS.SetEnabled(on) end`, `isLocked`, `toggleLock`, `debug`, `debugAtEnable`.
- `settings/OptionsSetup.lua:48`: `debug = function(tag, fmt, ...) NS.Debug(tag, fmt, ...) end,`.
- `core/DebugLogSetup.lua:113`, `:116`: `name = addonName,` / `addonName = addonName,`. `:90-93` is the stub's
  `DebugVerb`.
- `settings/General.lua:99-123`: `H.MasterControls({ … lockIsPreview = true, … })`.

## E14. Disabled-state suite (slash-commands-§7 steps)

`tests/run.lua:126` lists `"test_disabled",`. In `tests/test_disabled.lua`:

| Step | Line |
|---|---|
| 1 | `:97-100` (`R_on = regs()`, `assertTrue(#R_on > 0, …)`) |
| 3 | `:105`, `:109` (`-- red under:`), `:117` (by count), `:118` (by name) |
| 4 | `:121-128` (PFE-32a) |
| 5 | `:140-145` |
| 6 | `:186` (red under), `:204` (`PLAYER_REGEN_DISABLED`), `:215` (`__fireUnconditional` asserted `1`) |
| 7 | `:273`, `:296` (live-verb red-unders) |
| 8 | `:406`, `:409` (`OnClick` Left/Right) |
| 9 | `:328`, `:337`, `:343`, `:350` |
| 10 | `:360-369` |

## E15. Citation and notation sweeps (documentation-§6)

Scope: tracked `.lua`, `.md` and `.toc` files, excluding `libs/`, `tests/_kit/` and the frozen stores
(118 files).

```
filename-§N citations: 546, out of range 0, unknown 0
retired §N.M matches: 17 on 15 lines in 11 files (all "design spec §…")
present-tense path:line in live docs: 0
```

## E16. Adoption ledger sources

- `docs/revendor/2026-12-01-v1.124.0/03_DECISIONS.md`: "| `dropRecord` (`W.DropRecord` / `W.ApplyDropRecord`) | Declined | Owner ruling 2026-12-01 …"
- `docs/revendor/2026-11-07-v1.92.0/03_DECISIONS.md`: "| 1 | Compat client helpers | declined | deferred to the addon's Forever port |" (rows 2 and 3 the same)
- `docs/revendor/2026-10-31-v1.84.0/03_DECISIONS.md`: "| `O.PositionBlock` | declined, the shape does not fit the anchor modes |"
- `docs/revendor/2026-10-22-v1.75.0/05_SUMMARY.md:29-30`: "**Not adopted in this run:** Drawer, SearchBox, TestStrip, Item.BonusIDsFromLink, Glow and Sim"
- `docs/revendor/2026-10-02-v1.68.0/05_SUMMARY.md:16`: "**Declined:** `tooltipPlace` / descriptor `place`, as not applicable …"
