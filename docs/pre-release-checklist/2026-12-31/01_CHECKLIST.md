# PartyFrameEnhanced: release checklist, 2026-12-31

Moment: `check`. Standard v2.153.1, read from the sibling WowAddonStandards checkout (clean, 2a41941 = origin/master).

Last release: 2.2.0-release (2026-12-26), 18 commits since. HEAD 75a94ff on feat/2026-12-30-pre-release.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0. On feat/2026-12-30-pre-release, 7 commits ahead of origin/master, not pushed |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:43 v1.150.0 = newest remote tag v1.150.0; the payload test passes in B4's gate |
| releasing-§2.B3 | Standard reference current | pass | all three places present; quirks stamps 2.153.1 = current 2.153.1 (`stamps_current: true`) |
| releasing-§2.B4 | Four-suite battery | block | Quick gate at 75a94ff is green: 814 passed, 0 failed, 1 skipped (815) on Retail and on Forever, serial and with `--jobs auto`; luacheck 0 warnings / 0 errors in 101 files. **No release battery for 2.3.0**: `holds --step tests --version 2.3.0` prints "there is no release battery for 2.3.0 under docs/automated-tests/". The tests step held it back until the 8 questions behind B18 are settled; its trial of all four suites was green |
| releasing-§2.B5 | Interface numbers current | pass | PartyFrameEnhanced.toc:1 `120107, 16001`, the shape for `Retail · Forever`; Retail 120107 and Forever 16001 were read by the pre-release run and passed as `retail=` / `forever=` (not confirmed by the owner); 16001 = clients-§1; `badges_match: true` |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md both expected, both present, both 2.153.1 |
| releasing-§2.B7 | Loads clean on each client | block | docs/smoke-tests.md:1818 (REL-LOAD-1) `Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`. Both are before the last tag's date, 2026-12-26 |
| releasing-§2.B8 | No smoke debt since the tag | block | 3 checks new since the tag; WIN-11 and WIN-12 cleared, **WIN-13** blank (docs/smoke-tests.md:781) |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/PartyFrameEnhanced --state open --label bug` with `severity:critical` and with `severity:high`: both empty |
| releasing-§2.B10 | Schema change has an upgrade test | n/a | `schema.changed: false`; core/Database.lua:213, 8 steps at the tag and at HEAD |
| releasing-§2.B11 | Hot paths have a fresh capture | n/a | no hot path changed since the tag (list below) |
| releasing-§2.B12 | Version named everywhere | owed | after the bump; the TOC and the README's top row still say 2.2.0 |
| releasing-§2.B13 | No doc drift outside the README | block | 4 findings, listed below |
| releasing-§2.B14 | CurseForge page matches the repo | owed | docs/curseforge.json is at HEAD; the page is read after the bump (`/dev-copilot:wow-update-curseforge-project apply`) |
| releasing-§2.B15 | Test and sim data re-looked at | block | the write-up that records it belongs to B4's release battery, which does not exist yet. The re-look itself is done: docs/test-sim/2026-12-30/03_FIX_LIST.md, "No P1" |
| releasing-§2.B16 | README passes the wow-readme check | block | 2 findings, README.md:25 and README.md:109 (below); every other rule passes |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | docs/audits/2026-12-30/02_DEVIATIONS.md, against 2.153.1: 0 High, 0 Medium, 5 Low |
| releasing-§2.B18 | The log can explain a bug; no unsafe line | block | docs/debug-coverage/2026-12-30/ holds (`holds --step debug` prints `holds`); its 8 blocking rows, DC-1 to DC-8, are open and unanswered (below) |
| releasing-§2.W1 | Older smoke debt | warn | 12 checks (below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | medium and low bugs: 0. Enhancements: 3 (#11 Support arena frames, #9 Translate the addon, #2 Attach to more frame systems) |
| releasing-§2.W3 | Screenshots older than the look | warn | media/screenshots/ last touched 2026-12-27; f38383b (2026-12-28) adds a row to the Window tab and 24d5108 (2026-12-30) changes two sample names in the unlock preview. Neither changes the bars in play. Showcase: captured at 04e8296 (2026-12-13), 34 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | `nothing_for_players: false`: core/, defaults/, locales/, modules/, settings/ and libs/ changed |
| releasing-§2.W5 | Seed lists checked | n/a | no docs/validate-seeds.md |
| releasing-§2.W6 | Open MUST deviations graded Low | warn | 4: PFE-40, PFE-39, PFE-42, PFE-41 (below) |
| releasing-§2.W7 | Noise and small gaps in the debug output | warn | 9 open rows: 7 missing traces or report fields, 2 noise (below) |

Verdict: blocked by B4, B7, B8, B13, B15, B16, B18, and by 37 open questions that change files, 8 of which block the release.

## B8 and B7: smoke rows that block

- WIN-13, docs/smoke-tests.md:781, blank, new since the tag. Tool window scale names this addon's windows; both clients.
- REL-LOAD-1, docs/smoke-tests.md:1814, cleared, but both dates (2026-12-25) are older than the tag. Needed again on both clients.

## B11: why no capture is needed

- modules/CastBars.lua: only the unlock preview's label table changed (`PREVIEW`). The cast event handlers and the `OnUpdate` did not.
- modules/TargetFrames.lua: only the preview's label (`PREVIEW_LABEL`, `previewLabel`, `paintPreview`).
- core/FadeSetup.lua, defaults/Profile.lua, locales/enUS.lua, settings/General.lua, settings/OptionsSetup.lua: comments, one default, strings and settings rows.
- libs/LibKa0s/ (vendored, v1.142.0 to v1.150.0): no added or changed `OnUpdate`, combat event or aura handler. The four new
  scripts are chart `OnEnter` / `OnLeave`, and the addon draws no charts. DebugLog, DebugLogWindow, PerfPanel and OptionsSkinPicker only scale their
  windows when they are built or shown.
- libs/LibKa0s/TooltipBlockRoles.lua adds functions that write into a game tooltip (`Header`, `Gap`, `Hint`). Nothing in core/, modules/ or
  settings/ calls the tooltip block, so no tooltip fill of this addon changed.

## B13: findings outside the README

From the sync-docs analysis, run without editing anything.

- core/Constants.lua:18: `FONT_MONO_NAME` has no reader in the addon or its tests. Open question `DEAD:core/Constants.lua:FONT_MONO_NAME`.
- settings/General.lua:18-19: the layout comment lists the Window tab without Tool window scale. It is the one part of `PFE-42` still open; 89cd633
  corrected the other three statements.
- docs/debug.md:73 says each migration step that ran is logged, and docs/debug.md:84 says a hidden cast is logged once per reason until the bar shows. The code does neither
  (core/Database.lua:254, modules/CastBars.lua:134-147). Open questions DC-4 and DC-17 settle them.
- tests/perf.lua:367: the comment gives `settingsDrag` as 925.9 bytes; docs/performance.md:93 has the measured 1885.8. No question was saved for it.

What came back clean: every relative link in the living docs resolves; every doc has its row in the documentation map; the unresolved file names in
comments are other repos' files or files the comment says are gone; the test total 814 agrees with docs/test-cases.md:1067.

## B16: README

Usage, by the counter: Getting started 204, The settings pages 194, Skins and per-member styles 249, Fading 107, The minimap button 52,
configuration line 27 (README.md:119), total 833. All within their caps; no lead, no table.

- README.md:25: "Players are colored by class" is true only with **Use class color** on, and it is off by default (defaults/Profile.lua:132). Open
  question `README:players colored by class`.
- README.md:109: the Window tab is described without Tool window scale (settings/General.lua:324). Open question `README:Tool window scale`.

The title, badges (12.1.7, 1.60.1, 814/814), section order, Reporting a bug, Version History, Credits, links and slash commands pass.

## B18: open rows that block

| Row | Question | Where |
|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/TargetFrames.lua:logTarget` | modules/TargetFrames.lua:304 |
| DC-2 | `DEBUG:unsafe:modules/SecureFollow.lua:onRefused` | modules/SecureFollow.lua:166 |
| DC-3 | `DEBUG:unsafe:core/Bus.lua:BusStandUp` | core/Bus.lua:96 |
| DC-4 | `DEBUG:missing:core/Database.lua:RunMigrations` | core/Database.lua:254 |
| DC-5 | `DEBUG:missing:modules/CastBars.lua:start` | modules/CastBars.lua:337 |
| DC-6 | `DEBUG:missing:modules/UnitButtons.lua:Allowed` | modules/UnitButtons.lua:162 |
| DC-7 | `DEBUG:missing:modules/Providers.lua:logResolve` | modules/Providers.lua:226 |
| DC-8 | `DEBUG:missing:settings/ElementRows.lua:RestoreDefaults` | settings/ElementRows.lua:259 |

## W1: older open checks (docs/smoke-tests.md)

- Preview, reopened by 24d5108 because what they should show changed: PREV-10 :417, PREV-11 :428, CAST-14 :537, FOREVER-17 :1472, FOREVER-25 :1517
  (all blank). Their opening lines did not change, so they are not counted as new under B8.
- Other blank: PANEL-11 :194, PREV-4 :389 ("owed, AD-79-PFE").
- No Result line: INSTALL-4 :64; UNIT-13 :600, UNIT-14 :602 and UNIT-15 :603, which are marked retired and need a `Result: retired` line.
- Failed: SKIN-36 :1249 (2026-11-02, re-opened as R3-L3).

## W6: open MUST deviations graded Low

- PFE-40, tests/test_disabled.lua:220: the disabled-state test does not reach every handler.
- PFE-39, modules/Anchor.lua:311: the free-placement holders have no settings mark.
- PFE-42, settings/General.lua:18-19: one stale comment left.
- PFE-41, docs/settings-panel.md:302: no Fixed by design section.

PFE-27 is a SHOULD and is not counted here.

## W7: open debug rows that do not block

- DC-9 `DEBUG:missing:settings/Slash.lua:PROFILE_VERBS`, settings/Slash.lua:332
- DC-10 `DEBUG:missing:modules/Anchor.lua:SavePosition`, modules/Anchor.lua:427
- DC-11 `DEBUG:missing:modules/Providers.lua:editModeCallback`, modules/Providers.lua:440
- DC-12 `DEBUG:missing:modules/RangeFade.lua:logMode`, modules/RangeFade.lua:451
- DC-13 `DEBUG:missing:diagnostics:settings`, modules/Diagnostics.lua:98
- DC-14 `DEBUG:missing:diagnostics:rangefade`, modules/Diagnostics.lua:182
- DC-15 `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker`, core/SkinSetup.lua:372
- DC-16 `DEBUG:noise:modules/UnitButtons.lua:ApplyDriver`, modules/UnitButtons.lua:65
- DC-17 `DEBUG:noise:modules/CastBars.lua:refreshShown`, modules/CastBars.lua:137

Counts in that bundle: 349 lines in a normal session, 100 in the steady state (all from DC-17), 79 in the report. They come from a headless run with fakes.
