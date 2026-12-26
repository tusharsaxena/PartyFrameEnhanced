# PartyFrameEnhanced: pre-release checklist, 2026-12-26

Standard v2.142.0 (sibling WowAddonStandards checkout, clean, HEAD 10ff37b = origin/master). Run as
`/dev-copilot:bump-version` Step 0b: B4, B12 and B15 are owed to later steps of the bump.

Last release: 2.1.0-release (2026-12-17), 48 commits since. HEAD 5689d42 on master.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current default branch | pass | on master (default); porcelain empty (record left out); `git fetch` ok, 0 ahead / 0 behind origin/master |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:43 v1.142.0 = newest remote tag v1.142.0 |
| releasing-§2.B3 | Standard reference current | pass | three places present (TOC X-Standard, README badge, CLAUDE.md); quirks stamps v2.142.0 = current v2.142.0 (`standard.stamps_current: true`, restamped in 3a47a4d) |
| releasing-§2.B4 | Four-suite battery | owed — Step 2 | bump-version's battery decides both halves; commit gate not run here |
| releasing-§2.B5 | Interface numbers current | pass | PartyFrameEnhanced.toc `120107, 16001`, shape matches roster `Retail · Forever`; Retail 120107 confirmed by the owner (`interface=120107`, 00_PLAN.md of the 2026-12-26 release); Forever 16001 = clients-§1; badges 12.1.7 / 1.60.1 match (`badges_match: true`) |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md both expected, both present, both stamped v2.142.0 |
| releasing-§2.B7 | Dual-client load check | pass | docs/smoke-tests.md:1786 REL-LOAD-1 `Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`, both on or after 2026-12-17 |
| releasing-§2.B8 | No smoke debt since the tag | pass | 11 checks new since 2.1.0-release, all cleared; `smoke.blocking` empty |
| releasing-§2.B9 | No open critical/high bug | pass | `timeout 30 gh issue list --repo tusharsaxena/PartyFrameEnhanced --state open --label bug --label severity:critical` and `severity:high`: both empty |
| releasing-§2.B10 | Schema change has an upgrade test | n/a | `schema.changed: false`; core/Database.lua:213 unchanged (8 steps at tag and HEAD) |
| releasing-§2.B11 | Changed hot paths have a fresh capture | n/a | no hot path changed (files below); only new OnUpdate is the long-frame watch, debug-gated |
| releasing-§2.B12 | Version named everywhere | owed — Step 4 | TOC and README top row both 2.1.0 until the bump |
| releasing-§2.B13 | No doc drift outside the README | pass | report-only analysis below: no finding |
| releasing-§2.B14 | CurseForge page matches the repo | owed — after the bump (/dev-copilot:wow-update-curseforge-project apply) | published (TOC X-Curse-Project-ID 1698335); docs/curseforge.json present at HEAD; evaluated once the bump commit is on master and pushed |
| releasing-§2.B15 | Test and sim re-look | owed — Step 1b | asked and recorded by bump-version Step 1b |
| releasing-§2.B16 | README passes wow-readme check | pass | README.md 189 lines, no finding; Usage outline below |
| releasing-§2.W1 | Older smoke debt | warn | 7 checks (below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bugs medium/low: 0; enhancements 3: #11 Support arena frames, #9 Translate the addon, #2 Attach to more frame systems |
| releasing-§2.W3 | Screenshots older than the look | warn | media/screenshots last 2026-12-13; 947ec30 (2026-12-22) spell icon crop 0.07 to 0.08 changes the cast bar icon. Fix: `/dev-copilot:wow-screenshot-showcase` |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players: false` (core/, modules/, settings/, libs/ changed) |

## B8: checks new since 2.1.0-release (all cleared, 2026-12-25)

PANEL-17 :238, PANEL-18 :247, PANEL-19 :256, PANEL-20 :265, DIAG-20 :1000, DIAG-21 :1012, SKIN-46 :1310,
SKIN-47 :1318, FOREVER-28 :1512, FOREVER-29 :1515, REL-LOAD-1 :1782 (docs/smoke-tests.md; why: new since tag).

## W1: older open checks (docs/smoke-tests.md)

- Install and panel: INSTALL-4 :64 (no Result line), PANEL-11 :194 (blank, :199)
- Preview: PREV-4 :389 (blank, "owed, AD-79-PFE", :396)
- Retired auras, no `Result: retired` line yet: UNIT-13 :596, UNIT-14 :598, UNIT-15 :599 (retired mark on the id line; a `Result: retired` line would clear each)
- Skins: SKIN-36 :1230 (failed 2026-11-02, re-opened as R3-L3, :1234)

## B11: files changed since 2.1.0-release (no perf bundle since; newest docs/perf-analysis/20261210-121508)

- core/DebugLogSetup.lua: `NS.DebugLog:WatchLongFrames(true)`; the watch's OnUpdate is set only while logging is on (libs/LibKa0s/DebugLogTiming.lua:201-216, `apply(D:IsEnabled())`, cleared when off; core/PartyFrameEnhanced.lua StandDown/StandUp release and re-arm it). Debug-only: n/a.
- libs/LibKa0s/DebugLogTiming.lua (vendored): the same gated watch. n/a.
- modules/Element.lua: `DressIcon` crops through `NS.CropIcon`; called once at frame construction (modules/Element.lua:88), not per cast. Not hot.
- core/CoreSetup.lua, core/SkinSetup.lua, modules/Preview.lua, modules/Diagnostics.lua, settings/*.lua: settings refresh in place, open timers, diagnostics timing section. Not hot.
- Other vendored libs/LibKa0s files (v1.135.0 to v1.142.0): no added OnUpdate, combat or unit-aura handler; added OnEnter tooltips are settings widgets; TooltipBlock's new OnShow hook arms only through block calls this addon never makes (no TooltipBlock use in core/, modules/, settings/).

## B13: report-only sync-docs analysis

- Docs last synced by SD-FIN-10 (8cc5f80, 2026-12-25); since then README.md changed (5fb1798, 9def6e7, b6a2890), which is B16's; b6a2890 also renamed the README section docs/data-flow.md:3 cites, and the citation names the new title; 3a47a4d restamped the quirks catalogs; 8e0427a added the docs/test-sim/2026-12-26/ bundle.
- Count claims: README Tests badge 807/807 = docs/test-cases.md Totals 807.
- Command parity: docs/slash-dispatch.md rows cover every NS.COMMANDS verb (settings/Slash.lua:22).
- Comment and doc path citations: every unresolved path token names a file in another repo (LibKa0s docs/api, the standard's ADDONS.md, Blizzard UI files), a retired doc listed as retired, or text inside the vendored quirks blocks. No in-repo citation past end of file.

## B16: wow-readme check (README.md, 189 lines)

| Rule | Result | Findings |
|---|---|---|
| Section order | pass | |
| No logo | pass | |
| H1 (item 1) | pass | `# Party Frame Enhanced (Retail and Forever)` |
| Badge row, keep-in-sync (item 2, #59) | pass | Midnight 12.1.7, Forever 1.60.1, CF 1698335, Tests 807/807 |
| Description and clients sentence (item 3) | pass | README.md:30 |
| Usage (item 5, #148) | pass | outline below |
| How it works (item 6) | pass | README.md:121 `## How the bars and frames work` |
| FAQ, Troubleshooting (items 7, 8) | pass | report row README.md:157 |
| Reporting a bug (item 9) | pass | |
| Issues (item 10) | pass | |
| Version History (item 11) | pass | top row 2.1.0 = TOC |
| Credits (item 12), no inventory (#58) | pass | Open Iconic only; icons line ships unprefixed names only |
| Screenshots (item 4) | pass | 3 images |
| No numbered lists, no placeholders | pass | |
| Slash parity (slash-commands-§4) | pass | all player verbs named; config named beside the bare `/pfe` (README.md:118); list/get/set/reset/resetall/perf/version excluded by owner ruling 2026-12-26 |
| Links resolve | pass | #reporting-a-bug |
| De-AI (check mode) | pass | nothing plainly generated |

Usage outline:

| # | Sub-section | Words |
|---|---|---|
| — | (lead) | 0 |
| 1 | Getting started | 204 |
| 2 | The settings pages | 194 |
| 3 | Skins and per-member styles | 249 |
| 4 | Fading | 102 |
| 5 | The minimap button | 52 |
| — | (configuration line, README.md:118) | 27 |
| | **Total** (target about 1250, cap 1500) | 828 |

## Commits since 2.1.0-release

See 03_VERSION.md.
