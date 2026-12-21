# 02 Candidates

Sources: the tag's `CHANGELOG.md` v1.138.0 block (`git -C ../LibKa0s show v1.138.0:CHANGELOG.md`) and its sections' "What a consumer owes" / "To adopt" paragraphs, with `docs/api/` per moved major. Contract changes 3g classed as blockers are in `01_DELTA.md`, not here.

## A. Delivered on the re-vendor alone

- **#140 bounded header titles** (SkinPaintTitle 1, WidgetsHeader 8): a centred title stays centred while it fits, else slides left and ends in an ellipsis. The addon draws headers through the library only.
- **#143 item 2, `S.Font` role** (SkinEUI 6): no host change.
- **#154 stepped diagnostics report** (DebugLog 27, DebugLogDiagnostics 19, kit 81): the addon already opts in with `stepReports` (adopted in v1.137.0's PL-R item), so the report fills a step a frame with nothing to add.
- **#160 kept bodies across every switch and the first visit above the fold** (Options 43, OptionsFlow 5, OptionsTabbed 5, OptionsScroll 15, OptionsNav 8): the library half arrives on the copy; the host half is a candidate (B).
- **Icon crop constant** (CoreIcon 1): every library-drawn icon crop reads `ICON_CROP` 0.08; `W.IconText` gives `0:0:100:100:8:92:8:92`.

## B. Host change required

| Candidate | Evidence | Touches | Blast radius | Recommendation |
|---|---|---|---|---|
| Icon crop sites to `Core.CropIcon` / `Core.SetIcon`, `W.IconText`, zoom floor via `Core.IconFloor` (owner R10/R11/R18) | `CHANGELOG.md` v1.138.0 "The icon crop at 0.08", "To adopt" | `modules/Element.lua:54`, the one hand-written `SetTexCoord(0.07, 0.93, 0.07, 0.93)` crop of game icon art | replaces host code | adopt: this run (`IR-R-PartyFrameEnhanced` step 1) |
| #160: profile change under `O.ViewSwitch`, `keepKey`/`KeepProbe` where needed, drop the `docs/performance.md` deviations it satisfies | `CHANGELOG.md` v1.138.0 "Kept tab bodies across every switch", "To adopt" (names PartyFrameEnhanced) | `settings/`, `docs/performance.md` | replaces host code | adopt: this run (`IR-R-PartyFrameEnhanced` step 2) |
| #161 `ReorderPool` / `IsDragging()` | "A pooled reorder list" | none: no `ReorderList` site, no `.dragging` read | - | not applicable |
| #141 waypoint provider, #142 tooltip roles, #155-#158 ForeverDB/Recipes, #159 stepped export, #162 VirtualBand | the matching CHANGELOG sections | none consumed | - | deferred, out of scope (the run's adoption matrix gives this addon none of them) |

## C. Whole-module adoption

TooltipBlock, WaypointArrow, Feed, Export, Verdict, IconBrowser, Item, Callout, Charts and Pool remain unconsumed: deferred, out of scope for this run. ForeverDB and Recipes are pruned by `LibKa0s forever: no.`.
