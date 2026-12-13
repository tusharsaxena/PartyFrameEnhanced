# 02 Candidates

Sources (Step 5): `git -C ../LibKa0s log --oneline v1.131.1..v1.132.0`, the tag's `CHANGELOG.md` block `## v1.132.0 — 2026-12-13`, and the API pages whose version moved: `docs/api/Sim/version-9.3.13.7-docs.md`, `docs/api/testkit/version-75-docs.md`, `docs/api/Perf/version-19.1.1.14-docs.md`, `docs/api/Options/version-41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.8.13.3.1.2.5.2-docs.md`, `docs/api/Widgets/version-32.4.7.19.3.8.8.8.5.2.3.1-docs.md` and `docs/api/Skin/version-19.1.28.11.20.19.2.1.21.1.5.10-docs.md`. The run's item RV-PFE pre-decides the scope: adopt LibKa0s#138 where test or sim shows the player, and fix this repo's open LibKa0s#135 rows.

## Class A: delivered on the copy, not offered

- **LK-136, Perf 19** (`docs/api/Perf/version-19.1.1.14-docs.md`). A `/pfe perf` capture records its client and leads its report with a `client:` line; on Forever the `who:` line names the first name and surname and the ruleset. No host change.
- **LK-135, OptionsComposeMaster 3**. *Lock frame*'s preview tooltip names "placeholder content, or your own content". This addon passes `lockIsPreview`, so its tooltip takes the new sentence on the copy; the suite pins only the unchanged tail.

## Class B: host change required

- **LK-138, Sim 9 `SampleYouAs` + kit 75 `assertNoRealName`** (`docs/api/Sim/version-9.3.13.7-docs.md:23-43` and `:573-616`; `docs/api/testkit/version-75-docs.md`). The issue names this addon: the solo stand-in drew "<name> (test)" from `Compat.UnitCharacterName("player")` (`modules/StandIn.lua:263` before the change). Files: `modules/StandIn.lua`, `tests/test_standin.lua`. Recommendation: adopt (the run's item). Blast radius: replaces one label read; the frame is a plain insecure `Frame` (`modules/StandIn.lua`, `build()`), so no secure attribute or "is this me" key is involved.
  The roster-wide grep the item asks for, over this repo outside `libs/` and `tests/_kit/` (`UnitName("player")`, `UnitFullName`, `GetRealmName`, `GetNormalizedRealmName`, `CharacterKey`, `RealmKey`), finds nothing; the one player-name read on a preview path is the stand-in's `Compat.UnitCharacterName("player")`. The other preview labels are already placeholders ("Preview target", "Preview pet", "Preview cast") or a `Sim.Sample()` row (party4's player target, `modules/TargetFrames.lua:111-116`). This addon has no sim (`tests/test_sample_names.lua` header).
- **LK-TABS, OptionsTabs 19 `muted`**: no tab here stands for a switched-off section with its own enable. Not applicable.
- **LK-137, WidgetsHeader 5 `minimize` / `W.Fold`**: this addon has no standalone window of its own to fold. Not applicable.
- **LK-FP, WidgetsFramePick 1**: this addon anchors to party frames through its providers, not to a frame the player picks. Not applicable (PFE#2, more frame systems, is deferred by the owner).
- **LK-EUI, SkinEUI 5**: no `S.Checkbox` call here. Not applicable.

## Class C: whole-module adoption

None new. No major was added in this range.
