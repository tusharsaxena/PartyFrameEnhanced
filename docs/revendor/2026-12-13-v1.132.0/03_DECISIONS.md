# 03 Decisions

The run's brief decided on the owner's behalf (non-interactive; the owner was not interviewed): adopt LibKa0s#138 where test or sim shows the player, and record every other candidate here. No GitHub issue was filed from this run; would-be issues go to the run lead.

| Item | Decision | Reason | Commit |
|---|---|---|---|
| LK-136, Perf 19 `client:` line | delivered (class A) | Reaches the addon on the copy | the RV-PFE commit |
| LK-135, Lock frame preview sentence | delivered (class A) | `lockIsPreview` already passed | the RV-PFE commit |
| LK-138, sample "you" on the stand-in | adopt | The run's item; the owner's ruling keeps the real class (and spec), swaps name and realm | the RV-PFE commit |
| LK-TABS, muted tab | declined (never: not applicable) | No tab here stands for a switched-off section. Would-be issue: `state:will-not-do`, `severity:low` | - |
| LK-137, minimize mark and fold | declined (never: not applicable) | No standalone window of this addon's own to fold. Would-be issue: `state:will-not-do`, `severity:low` | - |
| LK-FP, frame picker | declined (not now) | No pick-a-frame surface; would matter only with PFE#2 (more frame systems), which the owner deferred. Would-be issue: `state:triaged`, `severity:low` | - |
| LK-EUI, EllesmereUI checkbox inset | declined (never: not applicable) | No `S.Checkbox` call here. Would-be issue: `state:will-not-do`, `severity:low` | - |

**LK-138 decision detail.** The stand-in draws `Sim.SampleYouAs(nil, <real classFile>, nil)`: the client's sample name (Retail the name alone, Forever the first name and surname), the player's real class. The spec is passed as nil because the stand-in draws no spec, so reading one (Retail `specID`, Forever talent tree) would add a client read nothing uses; the doc allows either to be nil (`docs/api/Sim/version-9.3.13.7-docs.md`, *SampleYouAs*). The class color is still read from `UnitClass("player")` as before, and the portrait on the classic look is still `SetPortraitTexture(..., "player")`: neither names the player. With the library absent the label is empty, never the real name.

**LibKa0s#135 rows naming this addon** (issue body in Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/inputs/issues/LibKa0s.json`):

| Row | Section | State |
|---|---|---|
| PartyFrameEnhanced S-3 (`/pfe profile <name>` in the 1.2.0 Version History row) | To address | already done: `README.md:148` reads `/pfe profile name` |
| PartyFrameEnhanced S-1 (no "Needs Enable ..." tail on composed rows) | Reviewed, not needed | nothing to do |
| PartyFrameEnhanced S-2 (`modules/TargetFrames.lua` resolves Sim directly) | Reviewed, not needed | nothing to do; `modules/StandIn.lua` now resolves Sim the same documented, nil-guarded way |

Nothing was left unreached.
