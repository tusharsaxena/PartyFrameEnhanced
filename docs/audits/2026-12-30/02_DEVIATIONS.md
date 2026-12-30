# 02 - Deviations

Against standard v2.153.1. Severity is impact, not rule strength.

**Verdict: minor deviations.**

| Tally | High | Medium | Low | Info | Total | MUST failures |
|---|---|---|---|---|---|---|
| Headline (roots only) | 0 | 0 | 5 | 0 | **5** | 4 |
| Including dependents | 0 | 0 | 5 | 0 | **5** | 4 |

There are no dependents. Recorded deviations and observations are listed below and are not counted.

## Root deviations

| ID | Section | Grade | Rule | Description | Fix direction |
|---|---|---|---|---|---|
| **PFE-40** | `slash-commands-§7` (conformance step 6), `testing-§12` | Low | MUST | The step-6 case (`tests/test_disabled.lua:200-233`) fires the baseline events through `mocks.__fire`, which walks a registry the stand-down has emptied, and asserts that nothing ran (`:220`). Only one event, `UNIT_SPELLCAST_START`, is then sent straight to a handler (`:230`). The standard asks for every event, the combat-entry one by name, each shown to reach at least one handler, with zero writes, lines and frame shows. As written, a handler that wrote saved data in combat while disabled would not turn this case red. A probe today shows the behavior is correct. | Fire every baseline event with `__fireUnconditional` and assert a count of at least 1 per event before the three zeros. |
| **PFE-39** | `standalone-windows` (*The drag strip's marks*) | Low | MUST | Recurs from 2026-12-08, when it was Info because the standard was silent. v2.128.0 settled it: an unlock strip the addon draws itself carries the settings mark or has a waiver row. The three free-placement holders draw a plate, a caption and a grip (`modules/Anchor.lua:295-316`), with no settings mark and no right-click, and the register has no row. | Draw the catalog `settings` mark beside the caption, opening the feature's page, with a right-click doing the same; or record a waiver row. |
| **PFE-41** | `options-ui-§27`, `documentation-§3` | Low | MUST | `docs/settings-panel.md` ends at `## Profiles` (`:302-308`). From v2.138.0 it ends in a `## Fixed by design` section, the register of what stays fixed and why. No settings coverage run has happened here, so uncovered elements are coverage items, not findings. | Run the coverage lens of `/dev-copilot:wow-settings` and write the section from the owner's rulings. |
| **PFE-42** | `documentation-§5`, `documentation-§3` | Low | MUST | Four statements have fallen behind the tree. (1) The `Page \| Covers` row for General omits *Tool window scale* (`docs/settings-panel.md:20`), which its own detail table has (`:115`). (2) The layout sketch heading `settings/General.lua:18-19` omits it too. (3) `docs/ARCHITECTURE.md:28` counts six Forever data files; the vendored tag has nine. (4) The map's frozen-store list (`docs/ARCHITECTURE.md:455-459`) does not name `pre-release-checklist/`, which exists. | Correct the four statements; drop the count rather than restating it. |
| **PFE-27** | `documentation-§3` (hub length) | Low | SHOULD | Recurs, much reduced. `docs/ARCHITECTURE.md` is 474 lines (675 on 2026-12-08) against roughly 400. No section is clearly past 60 lines; `## Taint Notes` (60) and `## Known Limitations` (58) are the largest that may spill. | Move Taint Notes to `docs/taint.md`, leaving a summary and one link. |

## Recorded deviations (accepted, not counted)

| Rule | What | Decided | Check |
|---|---|---|---|
| `slash-commands-§7` | A secure wrap stays attached and gated off where another addon's wrap is outermost | 2026-10-01 | Trigger not fired. #3 is closed `state:done`. |
| `library-stack-§6` | `modules/Providers.lua` reads `EllesmereUIDB` to size the preview stand-in | 2026-09-24 | Trigger not fired. |
| `architecture-§5` | `NS.HideSkinPicker` clears `locked` on a profile already left | 2026-12-08 | Trigger not fired: `Schema.lua` at v1.150.0 has no write or reset that takes a profile root. |

## Prior findings

| ID | State today |
|---|---|
| PFE-32, PFE-32a | Closed. One-shots are on canceled handles, and a test arms them before the disable. |
| PFE-33 | Closed by the `architecture-§5` register row. |
| PFE-34 | Closed. `docs/schema.md:169` and `:182` name `global.skinNotice`. |
| PFE-35, PFE-36 | Closed. The three rows exist; the per-client statement is under Module Map. |
| PFE-37, PFE-38 | Closed with #17 and #15. |
| PFE-28 | Closed. Register row 1 was re-read against v2.127.0. |
| PFE-31 | Closed. `runDebug` calls `DebugVerb`. |
| PFE-08, PFE-09 | Observations, restated below. |

## Observations (not deviations, not counted)

- **O-1 (was PFE-09).** The newest automated-test bundle, `20261226-134101`, measured `52f26f5`, 24 commits behind HEAD.
  The checkpoint is the release, so the next release run replaces it.
- **O-2 (was PFE-08).** 15 lines match the retired `§N.M` form; all cite the addon's own design spec.
- **O-3.** `core/FadeSetup.lua:37` registers the fade config at file load, where `standalone-windows` says
  `OnInitialize`. The source is a function read at each show, so the result is the same, and the file says why. Several
  other addons do this. The wording belongs to the standard to settle.
- **O-4.** The settings coverage and words reviews have not run, and there is no `docs/debug-coverage/` bundle. Those are
  the next runs of their own commands.
- **O-5.** Issue #17 is closed but still labeled `state:untriaged`. Changing the label is a GitHub write, which this run does not make.
