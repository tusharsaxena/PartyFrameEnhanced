# 03 Decisions

Pre-decided by the run, not interviewed: Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/00_PLAN.md` (*Owner rulings*: "Re-vendor adoptions: the lead decides. Adopt the clear-value candidates, each with a characterization test first and a green gate"; "Declines: no GitHub issue", recorded in that run's `DECLINES.md`) and `01_SPEC.md` §6 (`SkinNoticeArm` in every addon with `NOTICE_RETRY`). No issue is filed.

| Candidate | Decision | Reason | Commit |
|---|---|---|---|
| B1 `O.SkinNoticeArm` | adopt (mandated) | Retires the hand-rolled retry, its two flags and `dropNoticeTimer`; the retry stays on this addon's AceTimer through `schedule` / `cancel` | `be76fa2` |
| B2 Slash `isPerfHeld` | adopt | A standard gap (slash-commands-§7): under a capture `resetposition` and `skin` ran on a stood-down addon, and `unlock` answered a host wording. Retires `REFUSED_SUSPENDED` and its locale key | `352a9fe` |
| B3 `S.Escape` | adopt | Retires the stand-in's hand-built escape; bytes unchanged | `b648152` |
| B4 to B13, C1, C2 | declined | Each row is in the run's `plan-data/declines/PartyFrameEnhanced.md` (collated into `DECLINES.md`), with its evidence | none |
