# 05 — Execution plan (2026-12-08 audit)

The hand-off to remediation. The green gate runs before every commit, all three commands through
`~/.claude/dev-copilot/bin/ka0s-bounded`: `lua tests/run.lua`, `KA0S_KIT_CLIENT=forever lua tests/run.lua`
and `luacheck .` (baseline today: 687 passed / 1 skipped / 688 under both profiles; 0/0 in 94 files). If the
case count moves, regenerate `docs/test-cases.md` and the README badge in the same commit (testing-§5).

## Sprint 1: the stand-down timers (PFE-32, PFE-32a). Code, Medium.

- [ ] **S1.1 (PFE-32a, first).** Add the failing case to `tests/test_disabled.lua`. It arms
      `Providers.Request`, a burst and the notice's combat retry, then disables with no `settle()` and asserts
      `#mocks.__timers() == 0`. Add a sibling case asserting no `db.global.skinNotice` write after a full
      settle. Confirm both are **red** on today's code, and record the failure line in the commit message
      (testing-§12, testing-§13).
- [ ] **S1.2 (PFE-32).** `core/SkinSetup.lua`: put the notice retry on a handle
      (`NS.addon:ScheduleTimer`, falling back to `C_Timer.NewTimer`). Add `dropNoticeTimer()` (cancel the
      handle, reset `noticeWaiting`) and call it from `NS.HideSkinPicker`.
- [ ] **S1.3 (PFE-32).** `modules/Providers.lua`: give `Request`'s resolve and `burst`'s two follow-ups
      handles, cancel them in `Providers:Suspend`, and keep `ResolveState().scheduled` meaning "queued".
- [ ] **S1.4.** Gate is green under both profiles. S1.1's cases are green. `tests/test_providers.lua` and
      `tests/test_skin_picker.lua` are still green.
- [ ] **S1.5.** Docs: one line each in `docs/ARCHITECTURE.md` → `## The disabled state is total` (or its
      spill target after Sprint 3) and `docs/data-flow.md`, saying the one-shots are canceled at stand-down.

## Sprint 2: stored writes (PFE-33, PFE-34). Low.

- [ ] **S2.1 (PFE-34).** `docs/schema.md`: add `global.skinNotice` to `## Global` and a naming bullet under
      `## Named non-setting state`.
- [ ] **S2.2 (PFE-33).** Read the Schema API document at v1.124.1. If it has a root-taking write or reset,
      route `core/SkinSetup.lua:350` through it, with a test in `tests/test_skin_picker.lua` that switches
      profile while the picker's eye is unlocked and asserts the left profile's `locked` is back to `nil`
      through the seam's debug line. Otherwise register the `architecture-§5` row (04 option 2) and note the
      upstream question.

## Sprint 3: docs shape (PFE-35, PFE-36, PFE-27, PFE-37). One `sync-docs` pass, docs only.

- [ ] **S3.1 (PFE-35).** Add three *Not applicable* rows to `### Conditional` (`known-limitations.md`,
      `taint.md`, `forever-probes.md`) with measured counts, and restate the `midnight-quirks.md` trigger.
- [ ] **S3.2 (PFE-36).** Move `### Per-client features` under `## Module Map`.
- [ ] **S3.3 (PFE-27).** Cut Overview's release narrative to one pointer. Spill `## Skins` and
      `## The disabled state is total` (Tier 3 `docs/skins.md` registered in `### Addon-specific`, or the
      Tier 1 targets). Re-measure: hub under about 400 lines, every mandated section under about 60. Then
      re-check S3.1's two line counts.
- [ ] **S3.4 (PFE-37).** Rewrite INSTALL-4 against the provenance line and the twelve declared icons, reset
      its Result to pending, and close #17 in the same change.
- [ ] **S3.5.** `docs/test-cases.md` and the badge only if Sprint 1 moved the count (it will: +2 cases).

## Sprint 4: owner items (PFE-38, PFE-28). No agent action.

- [ ] **S4.1 (PFE-38).** Owner: confirm checkboxes draw on Forever, then close #15 as `state:done`
      (citing `c3cf185`, `1e5c92a`).
- [ ] **S4.2 (PFE-28).** Owner: drop "pending the owner's ratification" from register row 1. The row is the
      ratification.

## Optional (Info)

- [ ] **PFE-31.** Collapse `runDebug` onto `NS.DebugLog:DebugVerb(rest)`, then `Toggle()`.
- [ ] **PFE-09.** Cut the next release only from `run-automated-tests.sh --release <v>`. Its `ANALYSIS.md` owes
      the first `## Preview and simulation data` section (preview-mode, *Kept current at every release*).
- [ ] **PFE-39.** Harvest note to WowAddonStandards: does a hand-built unlock strip owe a settings mark or a
      waiver row?

## Adoption declines

Per the owner's instruction, **no issue is filed** for any adoption decline. The collated list is
`02_DEVIATIONS.md` → *Owed-at-adoption and adoption-decline ledger*. Re-read it at the owner's next review.
Nothing in it blocks a sprint above.

## Order and dependencies

Sprint 1 → Sprint 2 → Sprint 3. Sprint 3 goes last because it re-measures the hub after Sprints 1 and 2 add
their lines. Sprint 4 is independent. Each sprint is one commit or a short series, on the owner's branch,
never auto-committed.
