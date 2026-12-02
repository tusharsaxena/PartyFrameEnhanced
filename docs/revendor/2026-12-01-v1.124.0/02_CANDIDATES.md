# 02 Candidates

Source: Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/inputs/discovery.json`, entry `PartyFrameEnhanced`
(a scan and a skeptic pass). Each claim was re-checked against the tree after the v1.124.0 re-vendor; line numbers below
are current.

## `dropRecord`: `W.DropRecord` / `W.ApplyDropRecord` (WidgetsDragPlace 1, Widgets 31, LibKa0s#120 free drop)

- Evidence. `modules/Anchor.lua:423` `Anchor.SavePosition` stores whatever point `StopMovingOrSizing` left
  (`spec.holder:GetPoint(1)`, `:426`), and `placeHolder` (`:102-109`) re-anchors with
  `SetPoint(point, UIParent, point, x, y)`. `STACK_POINT` (`:50`, DOWN=TOPLEFT, UP=BOTTOMLEFT, LEFT=TOPRIGHT) and the
  stack sizing (`:173`) grow the holder around whichever point was saved. Default positions are CENTER
  (`modules/CastBars.lua:408`, `modules/TargetFrames.lua:336`, `modules/PetFrames.lua:195`). Library:
  `libs/LibKa0s/WidgetsDragPlace.lua:159` `lib.DropRecord(left, bottom, right, top, W, H, grow)` (pure, point ==
  relPoint, BOTTOM when growing up, else TOP, horizontal part centered for vertical growth) and `:263`
  `lib.ApplyDropRecord`; docs `LibKa0s/docs/api/Widgets/version-31.4.7.18.3.8.8.7.3.2.1-docs.md`.
- Change it would make. In `Anchor.SavePosition`, store `W.DropRecord(...)` from the holder's edges and UIParent's size
  as `{ point, x, y }`, feature-detected, with the `GetPoint` path as fallback; add `"Widgets"` to
  `modules/Diagnostics.lua:33` `CONSUMED`.
- Value. A free-placement stack would keep the edge it grows from when include-self, size or spacing changes.
- Risk. Visible placement change: for DOWN/UP growth the record is centered horizontally (TOP/BOTTOM, not
  TOPLEFT/BOTTOMLEFT), so a width change grows symmetrically, unlike today's left-pinned slots. Positions saved before
  the change keep their old point until the next drag. It would be PFE's first use of the Widgets major.
- First-pass recommendation: owner's call (effort S).

## `draghandle-place`: DragHandle place spec / `dock = "anchor"` / `openSettings` (WidgetsDragHandle 18)

- Evidence. `modules/Anchor.lua:284-340` builds a bespoke unlock (plate texture, caption label, a grip frame sized to the
  label at `:304-316`), and drags are forwarded from the holder and its secure elements through `NS.RunSecure`
  (`:360`, `:394`). PFE consumes no Widgets major (no `LibStub("LibKa0s-Widgets-1.0")` in core, modules or settings;
  `CONSUMED` at `modules/Diagnostics.lua:33-36` omits it). LibKa0s CHANGELOG v1.123.0, *The unlock anchor*
  (`CHANGELOG.md:134`): adoption is per display already on `DragHandle`; hand-built unlocks stay as they are.
- Change it would make. None that fits: DragHandle would replace the plate, label and grip with a strip and still lack
  the secure-element drag forwarding.
- First-pass recommendation: skip (effort L).

## Checked and not applicable

`Core.PixelSize` (no `__PixelSize` read; borders go through `NS.Skin`); TooltipBlock and Tooltip minor 2 (no
GameTooltip or SetOwner use outside libs); `O.IconChooser` and `IB.Lease` (no icon setting); `shownWhen {all=}`
(`settings/ElementRows.lua` uses single conditions); WidgetsHeader badge, crop and shown state (no WidgetsHeader use);
Feed, FeedPreview, FeedRow, FeedModel changes (not a Feed host); OptionsTabs 18 PageBanner fourth act (no caller);
ForeverDB (no item, NPC or quest lookups); Verdict and VerdictSettings (no gear verdicts); Sim lazy stand-up and
`Sim:Cover` (PFE's preview is its own StandIn); seed contracts (no seed data); `Kit.keybindThroughTab` mock (no caller);
kit 62/66/67 changes (passive; the gate passes). Pre-existing observation outside the span, not a re-vendor item:
`modules/Diagnostics.lua:33` `CONSUMED` omits Skin although `core/SkinSetup.lua` consumes it.
