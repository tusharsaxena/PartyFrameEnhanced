# PartyFrameEnhanced: pre-release checklist, 2026-12-26

Standard v2.142.0 (fetched STANDARDS.md names v2.142.0; sections read from the sibling WowAddonStandards
checkout, clean, HEAD 10ff37b = `git ls-remote origin master`). Re-run of releasing-§4 step 7 after the
owner's 2.2.0 re-version: the re-version commit is on master and pushed, so B4's bump half, B12, B14 and
B15 evaluate against it.

Last release: 2.1.0-release (2026-12-17), 51 commits since. HEAD d75234a on master.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current default branch | pass | on master (default); porcelain empty (record left out); `git fetch` ok, 0 ahead / 0 behind origin/master |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:43 v1.142.0 = newest remote tag v1.142.0 |
| releasing-§2.B3 | Standard reference current | pass | three places present (TOC X-Standard, README badge, CLAUDE.md); quirks stamps v2.142.0 = current (`standard.stamps_current: true`) |
| releasing-§2.B4 | Four-suite battery | pass | check: `ka0s-bounded lua tests/run.lua` 807 passed, 0 failed, 1 skipped (808), the same with `--jobs auto` 807/0/1 (16 shards); `KA0S_KIT_CLIENT=forever` 807/0/1 (808), with `--jobs auto` 807/0/1; `ka0s-bounded luacheck .` 0 warnings / 0 errors in 101 files. bump: docs/automated-tests/20261226-134101/manifest.json (release 2.2.0, at 52f26f5, clean, committed in d75234a): lint, tests, perf, complexity all `pass`, complexity warnings 0, blindFiles 0, verdict green |
| releasing-§2.B5 | Interface numbers current | pass | PartyFrameEnhanced.toc `120107, 16001`, shape matches roster `Retail · Forever`; Retail 120107 confirmed by the owner (`interface=120107`); Forever 16001 = clients-§1; badges 12.1.7 / 1.60.1 match (`badges_match: true`) |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md both expected, both present, both stamped v2.142.0 |
| releasing-§2.B7 | Dual-client load check | pass | docs/smoke-tests.md:1786 REL-LOAD-1 `Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`, both on or after 2026-12-17 |
| releasing-§2.B8 | No smoke debt since the tag | pass | 12 checks new since 2.1.0-release, all cleared; `smoke.blocking` empty |
| releasing-§2.B9 | No open critical/high bug | pass | `timeout 30 gh issue list --repo tusharsaxena/PartyFrameEnhanced --state open --label bug --label severity:critical` and `severity:high`: both empty |
| releasing-§2.B10 | Schema change has an upgrade test | n/a | `schema.changed: false`; core/Database.lua:213 unchanged (8 steps at tag and HEAD) |
| releasing-§2.B11 | Changed hot paths have a fresh capture | n/a | no hot path changed (files below); the only new OnUpdate is the debug-gated long-frame watch; both bumps changed only `NS.version` (core/Namespace.lua:6) |
| releasing-§2.B12 | Version named everywhere | pass | PartyFrameEnhanced.toc:5 `## Version: 2.2.0`; README.md:177 top row `2.2.0 \| 2026-12-26`; core/Namespace.lua:6 `NS.version = "2.2.0"`; the README's only version badge is CurseForge's live one |
| releasing-§2.B13 | No doc drift outside the README | block | docs/automated-tests/README.md:13 still reads `--release 2.1.1` (finding below). Fix: `/dev-copilot:sync-docs`, commit |
| releasing-§2.B14 | CurseForge page matches the repo | pass | published (TOC X-Curse-Project-ID 1698335); docs/curseforge.json at HEAD; Ka0sAddonsCommonTasks/docs/2026-12-26-RELEASE/CF_SYNC.md, *Second pass, after every addon was re-versioned to 2.2.0*: the lead's apply after the push, save PUT answered 200 carrying the 2.2.0 row, the public page shows `2.2.0 2026-12-26`, name/slug/summary equal the repo, no other managed source changed since the 2026-12-24/25 sync. No browser opened by this run |
| releasing-§2.B15 | Test and sim re-look | pass | docs/automated-tests/20261226-134101/ANALYSIS.md:73 `## Preview and simulation data`, :75 Current (carried from the 2.1.1 run, from the re-look bundle docs/test-sim/2026-12-26/, 8e0427a) |
| releasing-§2.B16 | README passes wow-readme check | pass | README.md 190 lines, no finding; Usage outline below |
| releasing-§2.W1 | Older smoke debt | warn | 7 checks (below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bugs medium/low: 0; enhancements 3: #11 Support arena frames, #9 Translate the addon, #2 Attach to more frame systems |
| releasing-§2.W3 | Screenshots older than the look | warn | media/screenshots last 2026-12-13; 947ec30 (2026-12-22) spell icon crop 0.07 to 0.08 changes the cast bar icon. Fix: `/dev-copilot:wow-screenshot-showcase` |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players: false` (core/, modules/, settings/, libs/ changed) |

## B13: report-only sync-docs analysis

Finding (blocks):

- docs/automated-tests/README.md:13 `tests/_kit/run-automated-tests.sh --release 2.1.1  # the release run, before the tag`.
  An outdated version number in a doc (sync-docs: "Outdated version number anywhere docs mention it"). Every
  bump has rolled this line (368442f to 2.0.0, ab6cc7c to 2.1.0, 36393cc to 2.1.1); the 2.2.0 re-version
  d75234a rolled its twin, docs/testing.md:159, to `--release 2.2.0` and left this one. Fix:
  `/dev-copilot:sync-docs` (or the one-line roll to 2.2.0), committed on master.

Otherwise clean:

- Since the record commit 52f26f5 only the re-version d75234a landed: TOC, README Version History row, `NS.version`, docs/scope.md:48 (`none ships in v2.2.0`), docs/testing.md:159, docs/smoke-tests.md SLASH-4 example, two test literals, the 20261226-134101 bundle and its RESULTS.md row (docs/automated-tests/RESULTS.md:35).
- Count claims: README Tests badge 807/807 = docs/test-cases.md Totals 807 = the release run's 807 passed.
- Command parity: docs/slash-dispatch.md rows cover every NS.COMMANDS verb (settings/Slash.lua:22).
- Comment and doc path citations: unchanged since the earlier run; every unresolved path token names a file in another repo, a retired doc listed as retired, or text inside the vendored quirks blocks. No in-repo citation past end of file.

## B8: checks new since 2.1.0-release (all cleared)

SLASH-4 :105 (why: id line changed since tag; the bumps update its example, now `v2.2.0`, Result pass
owner-marked 2026-10-10), PANEL-17 :238, PANEL-18 :247, PANEL-19 :256, PANEL-20 :265, DIAG-20 :1000,
DIAG-21 :1012, SKIN-46 :1310, SKIN-47 :1318, FOREVER-28 :1512, FOREVER-29 :1515, REL-LOAD-1 :1782
(docs/smoke-tests.md; why: new since tag unless stated).

## W1: older open checks (docs/smoke-tests.md)

- Install and panel: INSTALL-4 :64 (no Result line), PANEL-11 :194 (blank)
- Preview: PREV-4 :389 (blank, "owed, AD-79-PFE")
- Retired auras, no `Result: retired` line yet: UNIT-13 :596, UNIT-14 :598, UNIT-15 :599 (retired mark on the id line; a `Result: retired` line would clear each)
- Skins: SKIN-36 :1230 (failed 2026-11-02, re-opened as R3-L3)

## B11: files changed since 2.1.0-release (no perf bundle since; newest docs/perf-analysis/20261210-121508)

- core/DebugLogSetup.lua: `NS.DebugLog:WatchLongFrames(true)`; the watch's OnUpdate is set only while logging is on (libs/LibKa0s/DebugLogTiming.lua:201-216, `apply(D:IsEnabled())`, cleared when off). Debug-only: n/a.
- libs/LibKa0s/DebugLogTiming.lua (vendored): the same gated watch. n/a.
- modules/Element.lua: `DressIcon` crops through `NS.CropIcon`; called once at frame construction (modules/Element.lua:88), not per cast. Not hot.
- core/CoreSetup.lua, core/SkinSetup.lua, modules/Preview.lua, modules/Diagnostics.lua, settings/*.lua: settings refresh in place, open timers, diagnostics timing section. Not hot.
- core/Namespace.lua: the bumps' version constant only.
- Other vendored libs/LibKa0s files (v1.135.0 to v1.142.0): no added OnUpdate, combat or unit-aura handler; added OnEnter tooltips are settings widgets; TooltipBlock's new OnShow hook arms only through block calls this addon never makes.

## B16: wow-readme check (README.md, 190 lines)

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
| Version History (item 11) | pass | top row 2.2.0 (2026-12-26) = TOC, bulleted highlights; the 2.1.1 row was retitled, not left beside it |
| Credits (item 12), no inventory (#58) | pass | Open Iconic only |
| Screenshots (item 4) | pass | 3 images |
| No numbered lists, no placeholders | pass | the 2.2.0 row carries neither |
| Slash parity (slash-commands-§4) | pass | all player verbs named; config named beside the bare `/pfe` (README.md:118); settings CLI, perf and version left to help by owner ruling 2026-12-26 |
| Links resolve | pass | #reporting-a-bug |
| De-AI (check mode) | pass | nothing plainly generated |

Usage outline (unchanged by the re-version; the README diff since 52f26f5 is the Version History row label):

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
