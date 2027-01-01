# PartyFrameEnhanced: release checklist, 2027-01-02

HEAD 44795ae7 on master. Moment: after-bump. Standard v2.154.0. Carried rows speak of the commit they were read at, and their lists are in the ready record: `git show 5e179147^:docs/pre-release-checklist/2027-01-02/01_CHECKLIST.md`.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; on master; HEAD and origin/master are both 44795ae7 after `git fetch` |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | carried from the ready record of 2027-01-02: CLAUDE.md:43 v1.152.0 = newest remote tag v1.152.0; the payload test passed in B4's gate at this HEAD |
| releasing-§2.B3 | Standard reference current | pass | carried from the ready record of 2027-01-02: all three places present; both quirks stamps 2.154.0 = current 2.154.0 (`stamps_current: true`) |
| releasing-§2.B4 | Four-suite battery | pass | The gate on this tree, in a clone (5e179147, the same tree as HEAD): Total: 0 warnings / 0 errors in 102 files; 853 passed, 0 failed, 1 skipped, 854 total (4 shards); 853 passed, 0 failed, 1 skipped, 854 total (4 shards). The battery docs/automated-tests/20270101-025118 for 2.3.0 still covers it (`holds --step tests` prints `holds`) |
| releasing-§2.B5 | Interface numbers current | pass | carried from the ready record of 2027-01-02: PartyFrameEnhanced.toc:1 `120107, 16001`, the shape for `Retail · Forever`. The pre-release run read 120107 and 16001 as Live and passed them as `retail=` / `forever=` (not confirmed by the owner); 16001 = clients-§1; `badges_match: true` |
| releasing-§2.B6 | Quirks catalogs current | pass | carried from the ready record of 2027-01-02: docs/midnight-quirks.md and docs/forever-quirks.md both expected, both present, both 2.154.0 |
| releasing-§2.B7 | Loads clean on each client | pass | carried from the ready record of 2027-01-02: docs/smoke-tests.md:1922 (REL-LOAD-1) `Result: Retail: owner reported pass (2027-01-01); Forever: owner reported pass (2027-01-01)`; the last tag is of 2026-12-26 |
| releasing-§2.B8 | No smoke debt since the tag | pass | carried from the ready record of 2027-01-02: 17 checks new since the tag, all cleared; the helper's `smoke.blocking` is empty. The owner passed 15 of them on 2027-01-01 (commit ac488d7, listed below); WIN-11 and WIN-12 on 2026-12-29 |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/PartyFrameEnhanced --state open --label bug` with `severity:critical`, then `severity:high`: both list nothing |
| releasing-§2.B10 | Schema change has an upgrade test | n/a | carried from the ready record of 2027-01-02: the helper answered `null` because core/Database.lua changed; its diff only moves one debug line behind the at-enable queue and adds another (:254-256, :264-267). No migration step was added: 8 steps at the tag and at HEAD |
| releasing-§2.B11 | Hot paths have a fresh capture | block (waived by the owner 2027-01-01: "skip perf") | carried from the ready record of 2027-01-02: modules/CastBars.lua changed the cast bars' `OnUpdate` steps and their cast-event handlers since the tag (below). The newest capture, docs/perf-analysis/20261210-121508/, is older than the tag. The waiver is in the attempt file |
| releasing-§2.B12 | Version named everywhere | pass | `PartyFrameEnhanced.toc` and the README Version History top row (2027-01-02) say 2.3.0, and so does `core/Namespace.lua:6` |
| releasing-§2.B13 | No doc drift outside the README | pass | Only the files changed since the ready record were looked at, 8 of them: each change is the version number (and its release date), the README row. None misstates the code |
| releasing-§2.B14 | CurseForge page matches the repo | pass | The live project, read on authors.curseforge.com after the last save, against master at 44795ae7: all 19 fields `same` (`preview` false) |
| releasing-§2.B15 | Test and sim data re-looked at | pass | carried from the ready record of 2027-01-02: the battery's ANALYSIS.md, *Preview and simulation data*: Deferred, with its evidence. The one open row is P2, `SIM:2026-12-09:TS-4`, which the owner left on 2026-12-31. No P1 in docs/test-sim/2026-12-31-3/03_FIX_LIST.md |
| releasing-§2.B16 | README passes the wow-readme check | pass | carried from the ready record of 2027-01-02: No finding. README.md has not changed since the last record. 196 lines, Usage 904 words (cap 1500), no sub-section over 300 |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | carried from the ready record of 2027-01-02: docs/audits/2026-12-31/02_DEVIATIONS.md, against 2.154.0: 0 MUST failures |
| releasing-§2.B18 | The log can explain a bug; no unsafe line | pass | carried from the ready record of 2027-01-02: docs/debug-coverage/2026-12-31-3/ holds (`holds --step debug` prints `holds`); its 03_FIX_LIST.md says "Nothing to fix" and 04_PLAN.md is closed |
| releasing-§2.W1 | Older smoke debt | warn | carried from the ready record of 2027-01-02: 18 checks (below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | carried from the ready record of 2027-01-02: medium and low bugs: 0. Enhancements: 3 (#11 Support arena frames, #9 Translate the addon, #2 Attach to more frame systems) |
| releasing-§2.W3 | Screenshots older than the look | warn | carried from the ready record of 2027-01-02: media/screenshots/ last touched 2026-12-27. Newer and visible: 736b7f5, 96c30dd, 23bdb75 and f38383b (settings pages), 8fd139a (the gear on unlocked stacks), 24d5108 (two sample names). At the default settings the bars in play look the same. Showcase: captured at 04e8296 (2026-12-13), 60 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | carried from the ready record of 2027-01-02: `nothing_for_players: false`: core/, defaults/, locales/, modules/, settings/ and libs/ changed |
| releasing-§2.W5 | Seed lists checked | n/a | carried from the ready record of 2027-01-02: no docs/validate-seeds.md |
| releasing-§2.W6 | Open MUST deviations graded Low | pass | carried from the ready record of 2027-01-02: none. The audit's one row, PFE-43, is a SHOULD and is closed by d3d139c: docs/ARCHITECTURE.md:52 no longer counts the files |
| releasing-§2.W7 | Noise and small gaps in the debug output | pass | carried from the ready record of 2027-01-02: no open row. Lines in that bundle: 239 in a normal session, 2 in the steady state, 82 in the report |

## B13: the files changed since the ready record

- `PartyFrameEnhanced.toc`
- `README.md`
- `core/Namespace.lua`
- `docs/scope.md`
- `docs/smoke-tests.md`
- `docs/testing.md`
- `tests/test_envsetup.lua`
- `tests/test_slash.lua`
