# 02 Candidates

Sources: the tag's `CHANGELOG.md` v1.139.0 block (`git -C ../LibKa0s show v1.139.0:CHANGELOG.md`) and its "What a consumer owes" / "To adopt" paragraphs, with `docs/api/` per moved major. The Options stub blocker 3g found is in `01_DELTA.md`, not here.

## A. Delivered on the re-vendor alone

- **FU-LK-VB, the band never redrawn inside its own pass** (WidgetsVirtualBand 2): internal; the addon draws no VirtualBand, so nothing visible here.
- **FU-LK-TIPFONT** (TooltipBlock 5, TooltipBlockRoles 2): internal; the addon looks up no TooltipBlock.
- Every OptionsTabbed 6, WidgetsReorder 9 and WidgetsReorderPool 2 change is opt-in: a host that passes none of the new options sees the v1.138.0 behaviour.

## B. Host change required

| Candidate | Evidence | Touches | Blast radius | Recommendation |
|---|---|---|---|---|
| `O.KeepOwn` / `O.KeepDefer` for kept bodies with the host's own objects or a later fill | `CHANGELOG.md` v1.139.0 "A kept tab body carries the host's own objects"; Options doc line 24-39 | none: no settings tab holds a reorder controller, pooled list or fill timer | - | deferred, out of scope (03_SPEC section 2 names no item for this addon) |
| ReorderPool kinds, heights, headings, host widgets, stepped build; `RowBox` | "The pooled reorder list takes kinds..." | none: no `ReorderList`/`ReorderPool` site | - | deferred, out of scope |
| Export window rows, chat, memory (#163) and `Export.ChatSend` | "The export window prints to chat..." | none: no Export consumption | - | deferred, out of scope |

## C. Whole-module adoption

TooltipBlock, WaypointArrow, Feed, Export, Verdict, IconBrowser, Item, Callout, Charts and Pool remain unconsumed: deferred, out of scope for this run. ForeverDB and Recipes stay pruned by `LibKa0s forever: no.`.
