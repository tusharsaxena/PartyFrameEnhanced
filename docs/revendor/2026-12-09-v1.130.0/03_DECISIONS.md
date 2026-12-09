# 03 Decisions

The run decided these up front, so there was no interview. The source is Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/` P4: the run lead's rulings for this re-vendor. They adopt every candidate that `GAPS.md` names for this addon in a consumer list (G-22, G-23), plus any other candidate whose value clearly beats its cost, and decline the rest with a reason here. This run makes no GitHub writes, so no issue is filed. A decline worth tracking goes as a row in the run's `plan-data/side-findings/PartyFrameEnhanced.md` instead.

| Candidate | Decision | Reason | Commit |
|---|---|---|---|
| G-23 (kit 73 prose stores) | delivered (class A) | The re-vendor carries the kit. `docs/ARCHITECTURE.md:384-386` already names both stores, so nothing is left to adopt | `f30f3b0` |
| B1 `installSecretValue(env)` + `Kit.expose` | adopt (GAPS G-22) | Named for this addon. It retires three nil-the-mock dances and the `Kit = Kit` pass-through | `9d8b554` |
| B2 `O.RefuseInCombat` | adopt (value) | options-ui-§2 makes the refusal a MUST from this re-vendor (anti-pattern #132). Today the Reset-all popup can be accepted in combat | `3dcac6d` |
| B3 `installSecretType(env)` | adopt (value) | Makes the three `IsSecret`-then-`type()` guards in `core/Compat.lua` provable. A few test cases, and no addon code changes | `d41770c` |
| B4 `needs` | decline: never, as things stand | Composed groups here sit only under a page-wide enable switch, which no row on these pages tails. Adopting it on composed rows alone would split each tab's wording. Side-findings S-1 tracks the open question: does a page-wide switch count as a *Dependent rows* parent? | none |
| B5 `PageHeader{ layout }` | decline: never | No band bridge exists to replace | none |
| B6 `Section{ parent }` | decline: never | No bespoke editor exists | none |
| B7 Sim `close = "session"` | decline: never | No simulator exists | none |
| C1 Callout `tag` | decline: settled | No call-out exists | none |
| C2 WaypointArrow `sampleStrip` | decline: settled | No arrow exists | none |
