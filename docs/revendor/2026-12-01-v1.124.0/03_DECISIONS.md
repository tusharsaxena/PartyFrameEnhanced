# 03 Decisions

Pre-decided by Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/00_PLAN.md` (*Owner rulings*, asked
upfront 2026-12-01) and recorded in that bundle's `plan-data/declined.tsv`. No interview. No issues are filed (owner
rulings of 2026-11-06 and 2026-12-01).

| Candidate | Decision | Reason |
|---|---|---|
| `dropRecord` (`W.DropRecord` / `W.ApplyDropRecord`) | Declined | Owner ruling 2026-12-01: "PFE `W.DropRecord`, PanelMaster `W.SnapNearest`: not chosen". The surface does what discovery claimed, but it changes where a vertical stack pins horizontally, which the owner did not choose. |
| `draghandle-place` (DragHandle place spec) | Not applicable (skipped) | The DragHandle place spec ruling covers only the six addons whose unlock is on DragHandle. PFE's unlock is hand-built around secure-element drag forwarding, and the library's own note keeps hand-built unlocks as they are. Nothing bespoke would be retired without a large secure-frame refactor and no defect to fix. |

Result: no adoption in this repo; the code is unchanged by M2.
