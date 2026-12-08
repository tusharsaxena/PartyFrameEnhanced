# Execution plan: PartyFrameEnhanced review, 2026-12-08

## M1: Secret-safety (C-01, C-02)

**Done when:** luacheck is clean and tests show 688/688 on both clients. The probe step in 03 is recorded.

| Task | Role | Findings / changes | Files |
|---|---|---|---|
| T1.1 | security-fixer | F-001 / C-01 | `core/Compat.lua`, `modules/CastBars.lua`, `modules/UnitButtons.lua`, `tests/test_compat.lua`, `docs/test-cases.md`, `README.md` (badge) |
| T1.2 | doc-writer | F-003 / C-02 | `docs/midnight-quirks.md` (only the addon's own section) |

T1.1 and T1.2 are **parallelizable**, because their files do not overlap.

**Checkpoint:** the owner runs the C-01 client probe in a dungeon.

## M2: Profile re-bind and roster gating (C-03, C-04)

**Done when:** tests show 691/691 on both clients.

| Task | Role | Findings / changes | Files |
|---|---|---|---|
| T2.1 | refactorer | F-002 / C-03 | `modules/TargetFrames.lua`, `modules/PetFrames.lua`, `tests/test_profile_switch.lua`, `docs/test-cases.md`, `README.md` |
| T2.2 | refactorer | F-004 / C-04 | `modules/CastBars.lua`, `modules/Providers.lua`, `core/Units.lua`, `tests/test_providers.lua`, `docs/test-cases.md`, `README.md` |

These tasks must be serialized:

- T2.2 and T1.1 both touch `modules/CastBars.lua`.
- Every task that adds tests touches `docs/test-cases.md` and `README.md`.

Run order: T1.1, then T2.1, then T2.2.

## M3: Perf and hygiene (C-05, C-06)

**Done when:** tests show 692/692, and `docs/performance.md` equals that session's `tests/perf.lua` run.

| Task | Role | Findings / changes | Files |
|---|---|---|---|
| T3.1 | perf-analyst | F-005, F-006 / C-05 | `tests/perf.lua`, `modules/RangeFade.lua` (only if the number warrants it), `docs/performance.md` |
| T3.2 | refactorer | F-007 / C-06 | `core/SkinSetup.lua`, `tests/test_skin_picker.lua`, `docs/test-cases.md`, `README.md` |

T3.1 and T3.2 are **parallelizable**. T3.2 must still follow M2, because of the shared inventory and badge files.

## M4: Cross-repo re-vendor (C-07, F-008)

- **Handoff:** this milestone is part of the collection sweep on `feat/2026-12-08-collection-sweep`, with the same tag in every roster addon.
- **Done when:** a **re-vendor commit** in this repo moves `libs/LibKa0s` and `tests/_kit/` to the sweep's tag. The class-2 loop reports one line across the roster.
- `libs/` is not hand-edited in any task.

**Checkpoint:** run the full 03 regression suite on Retail and on Forever before the tag.

## Commits

Make one commit per task, in the run order above. For example:

- `fix(secret): compare possibly-secret cast and unit values with nil (F-001)`
- `docs(quirks): drop the claim that truth tests on secrets are safe (F-003)`
- `fix(profile): re-bind target/pet cfg at every bulk entry (F-002)`
- `perf(roster): skip raid roster recolor and burst timers (F-004)`
- `perf(test): add restackUnchanged scenario; refresh performance.md (F-005, F-006)`
- `fix(skin): reuse the picker bus target; cancel notice retry on stand-down (F-007)`
- `chore(libs): re-vendor LibKa0s <tag> (F-008)`
