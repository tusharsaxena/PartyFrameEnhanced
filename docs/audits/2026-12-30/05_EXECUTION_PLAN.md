# 05 - Execution plan

Each row is one commit whose subject starts with its id. The green gate in `CLAUDE.md` runs before each. When the case count moves,
regenerate `docs/test-cases.md` and the README badge in the same commit.

| Row | ID | Work | Files | Done when |
|---|---|---|---|---|
| 1 | PFE-40 | Fire every baseline event at its handler while disabled, with a per-event count | `tests/test_disabled.lua` | Green under both kit profiles, and seen red once under the mutation its comment names |
| 2 | PFE-39 | Settings mark and right-click on the three holders, or a waiver row | `modules/Anchor.lua`, `settings/OptionsSetup.lua`, a test, `docs/settings-panel.md`, `docs/smoke-tests.md` (or only `docs/ARCHITECTURE.md`) | A test shows both clicks open the feature's page and write nothing; a new smoke row has a blank Result |
| 3 | PFE-42 | Correct the four stale statements | `docs/settings-panel.md`, `settings/General.lua` (comment), `docs/ARCHITECTURE.md` | Each statement matches the tree |
| 4 | PFE-27 | Move Taint Notes to its own doc | `docs/ARCHITECTURE.md`, `docs/taint.md` | The hub keeps a summary and one link, and the map row reads *Present* |
| 5 | PFE-41 | Settings coverage run, then the register | `docs/settings/<date>/`, `docs/settings-panel.md` | The section holds the owner's rulings with all six columns filled |

Row 1 comes first because it guards the others. Row 5 is last because it needs the owner's rulings.

None of the five blocks a release: every MUST here is graded Low (`releasing-§2.B17`, `releasing-§2.W6`).

**Owner's:** the smoke check for row 2, and the `state:` label on issue #17.
