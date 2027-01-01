# 03 - Evidence

Run from the repo root at `295b6a3`. Default census scope:
`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`. Load-list scope: the `.lua` lines of the TOC, `libs\` excluded.

## PFE-40: the step-6 case

- `tests/test_disabled.lua:215`: `ran = ran + mocks.__fire(event, "player")`
- `tests/test_disabled.lua:219`: `ran = ran + mocks.__fire("PLAYER_REGEN_DISABLED")`
- `tests/test_disabled.lua:220`: `assertEqual(ran, 0, "the client had nobody to dispatch to")`
- `tests/test_disabled.lua:230`: `assertEqual(mocks.__fireUnconditional(bar, "UNIT_SPELLCAST_START", bar.unit), 1,`
- Rule, `slash-commands-§7` step 6: "assert that the kit's `__fireUnconditional` returned **at least 1** for each event
  fired, per event".

Behavior probe. A `git archive HEAD` copy in a scratch directory, with a loop added to this case that sends each
distinct baseline registration to its first registrant while disabled:

```text
28 client events (unit and plain, PLAYER_REGEN_DISABLED among them): each returned 1
4 bus messages (Ka0s_PartyFrameEnhanced_*): each returned 0
PROBE writes 0 printed 0 shown 0 before 0
```

Scope: one registrant per event name, not every registrant. Cases in that copy that need a git index failed for lack
of one; they do not touch this case.

## PFE-39: the holders

- `modules/Anchor.lua:295`: `holder.plate = holder:CreateTexture(nil, "BACKGROUND")`
- `modules/Anchor.lua:299`: `holder.label = holder:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")`
- `modules/Anchor.lua:311`: `holder.grip = CreateFrame("Frame", nil, holder)`
- `modules/Anchor.lua:315`: `holder.grip:RegisterForDrag("LeftButton")`
- `grep -nE 'RightButton|onRightClick|OnMouseUp|NS.Icon' modules/*.lua` printed nothing.
- `docs/ARCHITECTURE.md`, `## Documented deviations`: three rows, none for `standalone-windows`.
- Rule: a strip the addon draws itself for a `DragHandle`'s job "carries the settings mark, drawn from the catalog, or
  records the same waiver row, from v2.128.0 on any tag".

## PFE-41: no register of fixed elements

- `grep -n '^## ' docs/settings-panel.md`: General (26), Per-unit style (139), Cast Bars (160), Target Frames (220), Pet
  Frames (264), Profiles (302). The file is 308 lines.
- `docs/settings/`, `docs/settings-coverage/` and `docs/settings-review/` do not exist.
- Rule, `documentation-§3`, the `settings-panel.md` row: "From v2.138.0 it ends in the **`## Fixed by design`** section".

## PFE-42: stale statements

- `docs/settings-panel.md:20`: "**Window**: the window fade (LibKa0s#98), *Fade windows and displays*, *Fade-in duration
  (s)*, *Fade-out duration (s)*". Against `:115`: "| Tool window scale | `general.toolScale` |".
- `settings/General.lua:18-19`: `Window [Fade windows and displays]` / `[Fade-in duration (s)] [Fade-out duration (s)]`.
  Against `settings/General.lua:324`: `H.FadeRows({ base = "general", toolScale = TOOL_SCALE, ...`.
- `docs/ARCHITECTURE.md:28`: "the Forever data aggregate (`LibKa0sForever.xml` and its six files)".
  `git -C ../LibKa0s show v1.150.0:LibKa0s/LibKa0sForever.xml | grep -c Script` printed `9`.
- `docs/ARCHITECTURE.md:455-459`: the frozen list names `automated-tests`, `perf-analysis`, `revendor`,
  `settings-rework`, `test-sim`, `audits`, `reviews` and `superpowers`. `docs/pre-release-checklist/2026-12-26/` exists.

## PFE-27: hub length

`wc -l docs/ARCHITECTURE.md` printed `474`. Lines per `## ` section: Overview 39, Module Map 28, Settings Schema 57,
Message Bus 20, Slash Commands 14, Launcher 20, Event Subscriptions 32, The disabled state is total 16, Taint Notes 60,
Window fade 18, Frame layering 23, Skins 14, Known Limitations 58, Documentation map 54, Documented deviations 14.

## Mechanical checks

| Check | Command or scope | Result |
|---|---|---|
| Lint | `ka0s-bounded luacheck .` | 0 / 0 in 101 files |
| Tests, Retail | `lua tests/run.lua` | 812 passed, 0 failed, 1 skipped, 813 total |
| Tests, other three gate runs | `KA0S_KIT_CLIENT=forever lua tests/run.lua`, and both clients with `--jobs auto` | the same counts |
| Perf | `lua tests/perf.lua` | `budget: 55 checks, 0 over (factor 2)`, exit 0 |
| Complexity | `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | pass, 0 warnings, 19928 NLOC, 2824 functions, max CCN 15 (19855, 2817 and 15 on 2026-12-26) |
| Watch list | `docs/automated-tests/RESULTS.md` | no warned function, no file in the band, 0 Accepted |
| Test inventory | `lua tests/run.lua --list` against `docs/test-cases.md` | identical, 812 |
| Payload drift | `git archive v1.150.0` (`a3048753`) into scratch, `diff -r` on both folders | 0 files differ; only undeclared icons, sounds and Forever data absent; kit identical |
| Line endings | `git ls-files -z` byte-count sweep, whole tracked set | 0 strays |
| `.gitattributes` | diff against `line-endings`' CRLF body | identical |
| Re-vendor census | tags vendored since the first bundle against tags recorded | 0 unrecorded |
| Quirks blocks | diff against `client-quirks.md` and `forever-quirks.md` | 0 lines differ (324 and 307 lines) |
| LOC cap | default census | 0 files at 1000 lines or more; 27331 lines in total |
| Uncancelable timers | `C_Timer.After` over the load list | 0 |
| Bus literals | `Send`/`RegisterMessage("Ka0s_` over authored code and tests | 0 |
| Compat shims | the standard's grep over `core/Compat.lua` | 17, as the map says |
| Live `path:line` citations | live docs and root docs | 0 |
| Retired `§N.M` | tracked `.md`, `.lua`, `.toc`, with vendored trees and dated bundles excluded | 15 lines, all the addon's own spec |
| README | `documentation-§1` greps | H1, linked badges and Credits as required; no library inventory; Usage 843 words across its `###` bodies |
| Private media | the `media/` tree | logos and screenshots only |
| Issues | `gh issue list --state all --json ...` | open #2, #9, #11, all `state:triaged`; #1 closed `state:will-not-do` (raid frames, scope, no rule declined) |

**Hand-drawn marks.** The three Blizzard textures in `modules/Element.lua:16-20` (spark, cast shield, raid markers) are display
art, not control marks, and `:17-18` gives the reason for the shield. No control outside the settings panel draws a word or
glyph where the catalog has a mark.
