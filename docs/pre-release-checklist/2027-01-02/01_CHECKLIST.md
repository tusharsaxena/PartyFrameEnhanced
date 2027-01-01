# PartyFrameEnhanced: release checklist, 2027-01-02

Last release: 2.2.0-release (2026-12-26), 84 commits since, merges included. HEAD d64fa2d9 on feat/2026-12-30-pre-release. Moment: check. Standard v2.154.0.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0; on feat/2026-12-30-pre-release |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:43 v1.152.0 = newest remote tag v1.152.0; the payload test passed in B4's gate at this HEAD |
| releasing-§2.B3 | Standard reference current | pass | all three places present; both quirks stamps 2.154.0 = current 2.154.0 (`stamps_current: true`) |
| releasing-§2.B4 | Four-suite battery | pass | The gate at HEAD d64fa2d9, in a clone of that commit: Total: 0 warnings / 0 errors in 102 files; Retail 853 passed, 0 failed, 1 skipped, 854 total (4 shards); Forever 853 passed, 0 failed, 1 skipped, 854 total (4 shards). The battery, docs/automated-tests/20270101-025118 for 2.3.0, still covers the tree (`holds --step tests` prints `holds`): only documents changed since |
| releasing-§2.B5 | Interface numbers current | pass | PartyFrameEnhanced.toc:1 `120107, 16001`, the shape for `Retail · Forever`. The pre-release run read 120107 and 16001 as Live and passed them as `retail=` / `forever=` (not confirmed by the owner); 16001 = clients-§1; `badges_match: true` |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md both expected, both present, both 2.154.0 |
| releasing-§2.B7 | Loads clean on each client | pass | docs/smoke-tests.md:1922 (REL-LOAD-1) `Result: Retail: owner reported pass (2027-01-01); Forever: owner reported pass (2027-01-01)`; the last tag is of 2026-12-26 |
| releasing-§2.B8 | No smoke debt since the tag | pass | 17 checks new since the tag, all cleared; the helper's `smoke.blocking` is empty. The owner passed 15 of them on 2027-01-01 (commit ac488d7, listed below); WIN-11 and WIN-12 on 2026-12-29 |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/PartyFrameEnhanced --state open --label bug` with `severity:critical` and with `severity:high`: both empty |
| releasing-§2.B10 | Schema change has an upgrade test | n/a | the helper answered `null` because core/Database.lua changed; its diff only moves one debug line behind the at-enable queue and adds another (:254-256, :264-267). No migration step was added: 8 steps at the tag and at HEAD |
| releasing-§2.B11 | Hot paths have a fresh capture | block (waived by the owner 2027-01-01: "skip perf") | modules/CastBars.lua changed the cast bars' `OnUpdate` steps and their cast-event handlers since the tag (below). The newest capture, docs/perf-analysis/20261210-121508/, is older than the tag. The waiver is in the attempt file |
| releasing-§2.B12 | Version named everywhere | owed | after the bump; the TOC and the README's top row still say 2.2.0 |
| releasing-§2.B13 | No doc drift outside the README | pass | The sync-docs analysis was run over the whole addon again on 2027-01-02. What it found wrong in the live docs is fixed in the commits named below the table |
| releasing-§2.B14 | CurseForge page matches the repo | owed | docs/curseforge.json is at HEAD. After the bump: `/dev-copilot:wow-update-curseforge-project apply` |
| releasing-§2.B15 | Test and sim data re-looked at | pass | the battery's ANALYSIS.md, *Preview and simulation data*: Deferred, with its evidence. The one open row is P2, `SIM:2026-12-09:TS-4`, which the owner left on 2026-12-31. No P1 in docs/test-sim/2026-12-31-3/03_FIX_LIST.md |
| releasing-§2.B16 | README passes the wow-readme check | pass | No finding. README.md has not changed since the last record. 196 lines, Usage 904 words (cap 1500), no sub-section over 300 |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | docs/audits/2026-12-31/02_DEVIATIONS.md, against 2.154.0: 0 MUST failures |
| releasing-§2.B18 | The log can explain a bug; no unsafe line | pass | docs/debug-coverage/2026-12-31-3/ holds (`holds --step debug` prints `holds`); its 03_FIX_LIST.md says "Nothing to fix" and 04_PLAN.md is closed |
| releasing-§2.W1 | Older smoke debt | warn | 18 checks (below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | medium and low bugs: 0. Enhancements: 3 (#11 Support arena frames, #9 Translate the addon, #2 Attach to more frame systems) |
| releasing-§2.W3 | Screenshots older than the look | warn | media/screenshots/ last touched 2026-12-27. Newer and visible: 736b7f5, 96c30dd, 23bdb75 and f38383b (settings pages), 8fd139a (the gear on unlocked stacks), 24d5108 (two sample names). At the default settings the bars in play look the same. Showcase: captured at 04e8296 (2026-12-13), 60 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | `nothing_for_players: false`: core/, defaults/, locales/, modules/, settings/ and libs/ changed |
| releasing-§2.W5 | Seed lists checked | n/a | no docs/validate-seeds.md |
| releasing-§2.W6 | Open MUST deviations graded Low | pass | none. The audit's one row, PFE-43, is a SHOULD and is closed by d3d139c: docs/ARCHITECTURE.md:52 no longer counts the files |
| releasing-§2.W7 | Noise and small gaps in the debug output | pass | no open row. Lines in that bundle: 239 in a normal session, 2 in the steady state, 82 in the report |

## What changed since the last record (2027-01-01, at 37b6e84a)

Only documents. Every row but B1, B4, B13 and B16 is carried, and the facts behind them were read again for this record.

- d64fa2d Docs: last sync before 2.3.0 (the report reads the fade frame's alpha)

## The last docs sync

- docs/midnight-quirks.md, in the addon's own section, said a fade frame's GetAlpha is never read back. The diagnostics report reads it (modules/RangeFade.lua:299), and nothing acts on it.
- The one older finding, tests/perf.lua:367, stays ruled by the owner 2027-01-01: leave.

# The lists of the last record, carried

Where these name a count, a line or a HEAD, they speak of 37b6e84a.

Verdict: ready. B12 and B14 are owed after the bump, B11 is waived, and no question in the attempt file is open.

## B8 and B7: the checks the owner passed on 2027-01-01 (docs/smoke-tests.md)

PANEL-21 :281, PREV-14 :470, CAST-15 :564, UNIT-19 :652, LAYER-5 :755, WIN-13 :821, DIAG-22 :1078, DIAG-23 :1085,
DIAG-24 :1091, DIAG-25 :1099, DIAG-26 :1104, DIAG-27 :1110, DIAG-28 :1114, FOREVER-19 :1570, FOREVER-30 :1624,
and REL-LOAD-1 :1918 (B7) on both clients. FOREVER-19 counted because its opening line changed since the tag, the others because they are new.

## B11: the hot paths that changed

All in modules/CastBars.lua, from 736b7f5 (the two new sliders) and f909456 (the debug trace):

- The bar's `OnUpdate` (`onUpdate`, :467): `tickHolding` (:448) and `tickFading` (:455) read the player's hold and fade lengths where they used to
  read two constants. A fade now divides by the length its bar started with, kept on the bar.
- The cast events: `stop` (:407) and `beginFade` (:401) set those lengths, and `render` (:486) gained one check of the logging flag. `traceRead`
  behind it runs only while logging is on.

Neither change is debug-only, so the row applies however small it is. The offline battery shows `castTick` and `castStartStop` at the same API
calls and bytes as for 2.2.0, but the offline suite does not stand in for a capture.

The owner waived the capture for this release on 2027-01-01 ("skip perf"). The waiver ends with the release tag.

Changed since the tag and judged not to need one:

- modules/TargetFrames.lua, modules/PetFrames.lua, modules/UnitButtons.lua: the preview's label, and trace lines that return at once with logging off.
- modules/RangeFade.lua: a log line after a refused copy, the report's `AlphaNow`, and the mode line. The range ticker is untouched.
- modules/Element.lua: *Marker size* in the layout pass, and the reasons the log and the report print. No per-frame or combat event code.
- modules/Providers.lua, modules/SecureFollow.lua, modules/Anchor.lua: resolve, wrap and placement passes; the additions are log lines and the
  stacks' gear.
- libs/LibKa0s/ (vendored, v1.142.0 to v1.152.0): no added or changed `OnUpdate`, combat event or aura handler. The save box and the tooltip
  headers are not used by this addon.

## B13: the finding outside the README, ruled

- tests/perf.lua:367: the comment says "288 of its 925.9 bytes" of `settingsDrag`. The battery and docs/performance.md:93 say 1885.8, of which
  1248 are the test kit's. `DOCS:tests/perf.lua:settingsDrag bytes`, ruled by the owner 2027-01-01: leave. The evidence is the same at this HEAD.

What came back clean at b9aa4ec: 147 relative links and anchors in the living docs; every file in `docs/` against the documentation map; every Lua file
against the module map; 19 commands against docs/slash-dispatch.md; 17 shims; 853 cases against docs/test-cases.md; the new settings in
docs/schema.md and docs/settings-panel.md; the six widened ceilings against tests/perf.lua. The unresolved file names in comments are other
repos' files or files the comment says are gone. No export without a caller in the addon or its tests.

## W1: older open checks (docs/smoke-tests.md)

The owner's results of 2027-01-01 were recorded for the B7 and B8 checks only; these 18 kept the Results they had.

- Passed before, and blank again because this release changed what they check: PANEL-3 :139, PANEL-8 :166, PANEL-9 :180, PANEL-10 :191,
  PANEL-12 :203, PREV-10 :429, PREV-11 :440, CAST-14 :557, UNIT-10 :603, FOREVER-17 :1555, FOREVER-25 :1602. Their opening lines did not
  change since the tag, so they are not B8 rows.
- Already open at the tag: PANEL-11 :197 (blank), PREV-4 :401 ("owed, AD-79-PFE"), INSTALL-4 :64 (blank).
- No Result line: UNIT-13 :629, UNIT-14 :631 and UNIT-15 :632. Their titles say retired; a `Result: retired` line would close them.
- Failed: SKIN-36 :1332 (2026-11-02, re-opened as R3-L3).
