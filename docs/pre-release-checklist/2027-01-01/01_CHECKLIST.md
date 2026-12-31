# PartyFrameEnhanced: release checklist, 2027-01-01

Moment: `check`. Standard v2.154.0, fetched from the standard's repository.

Last release: 2.2.0-release (2026-12-26), 69 commits since. HEAD b9aa4ec on feat/2026-12-30-pre-release.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty before this record; after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0. 58 commits ahead of origin/master, not pushed |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:43 v1.152.0 = newest remote tag v1.152.0; the payload test passes in B4's gate |
| releasing-§2.B3 | Standard reference current | pass | all three places present; both quirks stamps 2.154.0 = current 2.154.0 (`stamps_current: true`) |
| releasing-§2.B4 | Four-suite battery | pass | Gate at b9aa4ec: 853 passed, 0 failed, 1 skipped (854) on Retail and on Forever, each serial and with four jobs; luacheck 0 warnings / 0 errors in 102 files. Battery docs/automated-tests/20270101-025118/manifest.json: release 2.3.0, four suites `pass`, `failed` 0, complexity `warnings` 0, `blindFiles` 0, `crashedFiles` 0; its ANALYSIS.md records Forever at 0 failed. `holds --step tests --version 2.3.0` prints `holds` |
| releasing-§2.B5 | Interface numbers current | pass | PartyFrameEnhanced.toc:1 `120107, 16001`, the shape for `Retail · Forever`. The pre-release run read 120107 and 16001 as Live and passed them as `retail=` / `forever=` (not confirmed by the owner); 16001 = clients-§1; `badges_match: true` |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md both expected, both present, both 2.154.0 |
| releasing-§2.B7 | Loads clean on each client | block | docs/smoke-tests.md:1922 (REL-LOAD-1) `Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`. Both are before the last tag's date, 2026-12-26 |
| releasing-§2.B8 | No smoke debt since the tag | block | 17 checks new since the tag; WIN-11 and WIN-12 cleared, **15 blank** (listed below) |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/PartyFrameEnhanced --state open --label bug` with `severity:critical` and with `severity:high`: both empty |
| releasing-§2.B10 | Schema change has an upgrade test | n/a | the helper answered `null` because core/Database.lua changed; its diff only moves one debug line behind the at-enable queue and adds another (:254-256, :264-267). No migration step was added: 8 steps at the tag and at HEAD |
| releasing-§2.B11 | Hot paths have a fresh capture | block | modules/CastBars.lua changed the cast bars' `OnUpdate` steps and their cast-event handlers since the tag (below). The newest capture, docs/perf-analysis/20261210-121508/, is older than the tag |
| releasing-§2.B12 | Version named everywhere | owed | after the bump; the TOC and the README's top row still say 2.2.0 |
| releasing-§2.B13 | No doc drift outside the README | block | 1 finding: tests/perf.lua:367 (below) |
| releasing-§2.B14 | CurseForge page matches the repo | owed | docs/curseforge.json is at HEAD. After the bump: `/dev-copilot:wow-update-curseforge-project apply` |
| releasing-§2.B15 | Test and sim data re-looked at | pass | the battery's ANALYSIS.md, *Preview and simulation data*: Deferred, with its evidence. The one open row is P2, `SIM:2026-12-09:TS-4`, which the owner left on 2026-12-31. No P1 in docs/test-sim/2026-12-31-3/03_FIX_LIST.md |
| releasing-§2.B16 | README passes the wow-readme check | pass | 196 lines, no finding. Usage by the counter: 204, 217, 275, 129, 52, configuration line 27 (README.md:123), total 904; caps 300 and 1500. No lead, no table |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | docs/audits/2026-12-31/02_DEVIATIONS.md, against 2.154.0: 0 MUST failures |
| releasing-§2.B18 | The log can explain a bug; no unsafe line | pass | docs/debug-coverage/2026-12-31-3/ holds (`holds --step debug` prints `holds`); its 03_FIX_LIST.md says "Nothing to fix" and 04_PLAN.md is closed |
| releasing-§2.W1 | Older smoke debt | warn | 18 checks (below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | medium and low bugs: 0. Enhancements: 3 (#11 Support arena frames, #9 Translate the addon, #2 Attach to more frame systems) |
| releasing-§2.W3 | Screenshots older than the look | warn | media/screenshots/ last touched 2026-12-27. Newer and visible: 736b7f5, 96c30dd, 23bdb75 and f38383b (settings pages), 8fd139a (the gear on unlocked stacks), 24d5108 (two sample names). At the default settings the bars in play look the same. Showcase: captured at 04e8296 (2026-12-13), 60 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | `nothing_for_players: false`: core/, defaults/, locales/, modules/, settings/ and libs/ changed |
| releasing-§2.W5 | Seed lists checked | n/a | no docs/validate-seeds.md |
| releasing-§2.W6 | Open MUST deviations graded Low | pass | none. The audit's one row, PFE-43, is a SHOULD and is closed by d3d139c: docs/ARCHITECTURE.md:52 no longer counts the files |
| releasing-§2.W7 | Noise and small gaps in the debug output | pass | no open row. Lines in that bundle: 239 in a normal session, 2 in the steady state, 82 in the report |

Verdict: blocked by B7, B8, B11 and B13, and by one open question that changes a file (`DOCS:tests/perf.lua:settingsDrag bytes`).

## B8 and B7: smoke rows that block (docs/smoke-tests.md)

- PANEL-21 :281, blank, new since tag: every tooltip says its default
- PREV-14 :470, blank, new since tag: a stack's settings gear and right-click; Retail, then WoW Forever
- CAST-15 :564, blank, new since tag: how long an ended cast stays up
- UNIT-19 :652, blank, new since tag: the raid marker's own size
- LAYER-5 :755, blank, new since tag: the Frame strata tooltip ends with its default; both clients
- WIN-13 :821, blank, new since tag: Tool window scale names this addon's windows; both clients
- DIAG-22 :1078, blank, new since tag: why a target or pet frame is not shown
- DIAG-23 :1085, blank, new since tag: what the console says of cast bars
- DIAG-24 :1091, blank, new since tag: why no party frames were found, and what login held
- DIAG-25 :1099, blank, new since tag: an act that did nothing says why
- DIAG-26 :1104, blank, new since tag: out-of-range fade in the console and the report
- DIAG-27 :1110, blank, new since tag: a skin picker held for combat
- DIAG-28 :1114, blank, new since tag: missing stage marks and a wrap that stays; Retail, with an Evoker in the party
- FOREVER-19 :1570, blank, id line changed since tag: no empowered-cast settings on WoW Forever
- FOREVER-30 :1624, blank, new since tag: PANEL-21, CAST-15 and UNIT-19 again on WoW Forever
- REL-LOAD-1 :1918 (B7), cleared, but both dates (2026-12-25) are older than the tag. Needed again on both clients.

## B11: the hot paths that changed

All in modules/CastBars.lua, from 736b7f5 (the two new sliders) and f909456 (the debug trace):

- The bar's `OnUpdate` (`onUpdate`, :467): `tickHolding` (:448) and `tickFading` (:455) read the player's hold and fade lengths where they used to
  read two constants. A fade now divides by the length its bar started with, kept on the bar.
- The cast events: `stop` (:407) and `beginFade` (:401) set those lengths, and `render` (:486) gained one check of the logging flag. `traceRead`
  behind it runs only while logging is on.

Neither change is debug-only, so the row applies however small it is. The offline battery shows `castTick` and `castStartStop` at the same API
calls and bytes as for 2.2.0, but the offline suite does not stand in for a capture.

Changed since the tag and judged not to need one:

- modules/TargetFrames.lua, modules/PetFrames.lua, modules/UnitButtons.lua: the preview's label, and trace lines that return at once with logging off.
- modules/RangeFade.lua: a log line after a refused copy, the report's `AlphaNow`, and the mode line. The range ticker is untouched.
- modules/Element.lua: *Marker size* in the layout pass, and the reasons the log and the report print. No per-frame or combat event code.
- modules/Providers.lua, modules/SecureFollow.lua, modules/Anchor.lua: resolve, wrap and placement passes; the additions are log lines and the
  stacks' gear.
- libs/LibKa0s/ (vendored, v1.142.0 to v1.152.0): no added or changed `OnUpdate`, combat event or aura handler. The save box and the tooltip
  headers are not used by this addon.

## B13: the finding outside the README

- tests/perf.lua:367: the comment says "288 of its 925.9 bytes" of `settingsDrag`. The battery and docs/performance.md:93 say 1885.8, of which
  1248 are the test kit's. The 2026-12-31 record listed it with no question behind it, so nothing picked it up. It is now the open question
  `DOCS:tests/perf.lua:settingsDrag bytes`.

What came back clean: 147 relative links and anchors in the living docs; every file in `docs/` against the documentation map; every Lua file
against the module map; 19 commands against docs/slash-dispatch.md; 17 shims; 853 cases against docs/test-cases.md; the new settings in
docs/schema.md and docs/settings-panel.md; the six widened ceilings against tests/perf.lua. The unresolved file names in comments are other
repos' files or files the comment says are gone. No export without a caller in the addon or its tests.

## W1: older open checks (docs/smoke-tests.md)

- Passed before, and blank again because this release changed what they check: PANEL-3 :139, PANEL-8 :166, PANEL-9 :180, PANEL-10 :191,
  PANEL-12 :203, PREV-10 :429, PREV-11 :440, CAST-14 :557, UNIT-10 :603, FOREVER-17 :1555, FOREVER-25 :1602. Their opening lines did not
  change since the tag, so they are not B8 rows.
- Already open at the tag: PANEL-11 :197 (blank), PREV-4 :401 ("owed, AD-79-PFE"), INSTALL-4 :64 (blank).
- No Result line: UNIT-13 :629, UNIT-14 :631 and UNIT-15 :632. Their titles say retired; a `Result: retired` line would close them.
- Failed: SKIN-36 :1332 (2026-11-02, re-opened as R3-L3).
