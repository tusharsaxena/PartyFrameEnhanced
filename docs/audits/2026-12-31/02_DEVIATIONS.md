# 02 - Deviations

Against standard v2.154.0. Severity is impact, not rule strength.

**Verdict: minor deviations.**

| Tally | High | Medium | Low | Info | Total | MUST failures |
|---|---|---|---|---|---|---|
| Headline (roots only) | 0 | 0 | 1 | 0 | **1** | 0 |
| Including dependents | 0 | 0 | 1 | 0 | **1** | 0 |

There are no dependents. Recorded deviations and observations are listed below and are not counted.

## Root deviations

| ID | Section | Grade | Rule | Description | Fix direction |
|---|---|---|---|---|---|
| **PFE-43** | `documentation-§6` (counting the repo's own tree) | Low | SHOULD | `docs/ARCHITECTURE.md:51` says "Forty-four files load", a present-tense count with no date. It is right today, and the next added file makes it wrong with nothing to catch it. | Write it as a rule: every file the TOC lists loads in the fixed folder order. |

## Recorded deviations (accepted, not counted)

| Rule | What | Decided | Check |
|---|---|---|---|
| `slash-commands-§7` | A secure wrap stays attached and gated off where another addon's wrap is outermost | 2026-10-01 | Trigger not fired. |
| `library-stack-§6` | `modules/Providers.lua` reads `EllesmereUIDB` to size the preview stand-in | 2026-09-24 | No sign that the trigger fired; EllesmereUI itself was not checked. |
| `architecture-§5` | `NS.HideSkinPicker` clears `locked` on a profile already left | 2026-12-08 | Trigger not fired: `Schema.lua` at v1.152.0 has no write or reset that takes a profile root. |
| `options-ui-§29` | Six offline perf ceilings widened for four new sliders | 2026-12-31 | Trigger not fired: all six hold. |

## Prior findings

| ID | State today |
|---|---|
| PFE-40 | Closed. Every baseline event is sent at its handler and counted (`tests/test_disabled.lua:238`). |
| PFE-39 | Closed. The three holders carry the catalog `settings` mark, and a right-click opens the same page. Smoke row PREV-14 is owed. |
| PFE-41 | Closed. The register is written, 13 rows. |
| PFE-42 | Closed. All four statements match the tree. |
| PFE-27 | Closed. The hub is 437 lines with no section past 60; the standard says its figures are approximate and an audit reports the shape. |

## Observations (not deviations, not counted)

- **O-1.** The step-6 case compares saved data before and after, so it cannot see a handler write a value that is
  already there. The kit says so and suggests a sentinel. `locked` is already `true` once the addon is off, so a combat-entry
  write of `locked = true` that printed nothing would pass. No such write exists.
- **O-2.** The newest automated-test bundle, `20261226-134101`, measured `52f26f5`, 64 commits behind HEAD. The next
  release run replaces it.
- **O-3.** A test is named for "Health refresh pace" (`tests/test_targetframes.lua:317`), wording the settings no longer use.
- **O-4.** `core/FadeSetup.lua:37` registers the fade at file load, where `standalone-windows` says `OnInitialize`. The result is
  the same; the wording belongs to the standard.
- **O-5.** Issue #17 is closed but still labeled `state:untriaged`. That is a GitHub write, which this run does not make.
- **O-6.** Comments that match the retired `§N.M` form all cite the addon's own design spec.
