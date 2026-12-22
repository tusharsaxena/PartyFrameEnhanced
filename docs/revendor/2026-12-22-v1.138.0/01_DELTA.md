Delta: LibKa0s v1.137.0 -> v1.138.0

Recorded before the commit. The payload comes from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.138.0 LibKa0s testkit tools` (tag object 7faae3b1, commit 7ad5fbc1). The tag is **local only** (`git -C ../LibKa0s ls-remote --tags origin v1.138.0` prints nothing); it is pushed at the run's finalize, with the owner's go-ahead. Run under Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/` (M3, item IR-RV-PartyFrameEnhanced, branch `feat/2026-12-21-is-redesign-lk140`), following `/dev-copilot:wow-revendor-libka0s` non-interactively: the run's bundle decides adoption (`IR-R-PartyFrameEnhanced`), with no owner interview and no GitHub writes.

## Step 0 pre-flight (this addon's row)

```
PartyFrameEnhanced  2026-12-20-v1.137.0  base v1.135.0  vendored-before v1.135.0@99d44b4  ok
```

(`git show 99d44b4^:CLAUDE.md` names v1.135.0; the bundle's line 1 names v1.135.0.) Base correction: none.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` -> `43:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.137.0 (MIT).`; `git log -1 --format=%h -- libs/LibKa0s tests/_kit` -> `99d44b4` (PL-RV-PartyFrameEnhanced), whose CLAUDE.md names v1.137.0. They agree, and no CLAUDE.md commit since. Payload check against the claimed tag: `diff -rq --strip-trailing-cr <v1.137.0 extract>/testkit tests/_kit` clean; the library differs only by the undeclared icons and the undeclared `media/sounds/callout` packs (both carve-outs). Base **v1.137.0**.
- Range: `git -C ../LibKa0s log --oneline v1.137.0..v1.138.0` gives 22 commits. `git diff --stat v1.137.0 v1.138.0 -- LibKa0s testkit tools`: 46 files, 5156 insertions, 1296 deletions.

## 3b/3c Per-file minors

Loop over the tag's `LibKa0s/LibKa0s.xml` and `LibKa0s/LibKa0sForever.xml` (the spec's 3c command). Old minors agree with the v1.137.0 line (3b: no claim/fact disagreement). Only files that moved:

| File | Old | New |
|---|---|---|
| `CoreIcon.lua` | (new) | 1 |
| `TooltipBlock.lua` | 3 | 4 |
| `TooltipBlockRoles.lua` | (new) | 1 |
| `FeedModel.lua` | 8 | 9 |
| `FeedRow.lua` | 8 | 9 |
| `WaypointArrowProvider.lua` | (new) | 1 |
| `SkinPaintExtras.lua` | 19 | 20 |
| `SkinPaintTitle.lua` | (new) | 1 |
| `SkinPaintControls.lua` | 21 | 22 |
| `SkinEUI.lua` | 5 | 6 |
| `Widgets.lua` | 34 | 35 |
| `WidgetsReorder.lua` | 7 | 8 |
| `WidgetsAutocomplete.lua` | 8 | 9 |
| `WidgetsHeader.lua` | 7 | 8 |
| `WidgetsReorderPool.lua` | (new) | 1 |
| `WidgetsVirtualBand.lua` | (new) | 1 |
| `Export.lua` | 1 | 2 |
| `ExportWindow.lua` | 2 | 3 |
| `DebugLog.lua` | 26 | 27 |
| `DebugLogDiagnostics.lua` | 18 | 19 |
| `Options.lua` | 42 | 43 |
| `OptionsFlow.lua` | 4 | 5 |
| `OptionsIdSuggest.lua` | 2 | 3 |
| `OptionsIdList.lua` | 9 | 10 |
| `OptionsTabbed.lua` | 4 | 5 |
| `OptionsScroll.lua` | 14 | 15 |
| `OptionsNav.lua` | 7 | 8 |
| `OptionsIconChooser.lua` | 2 | 3 |
| `IconBrowserWindow.lua` | 3 | 4 |
| `ForeverDB.lua` | 8 | 10 |
| `ForeverDBCreatures.lua` | 2 | 3 |
| `ForeverDBLoad.lua` | 1 | 2 |
| `Recipes.lua` | 2 | 3 |
| `RecipesForever.lua` | 1 | 2 |

No cross-major skew: every file the addon carried was at its v1.137.0 minor. No major is new and no `NEEDS_*` floor rises. The six Forever data files (`ForeverDB*.lua`, `Recipes*.lua`, `GatherNodes.lua`) move from `LibKa0s.xml` to the new second aggregate `LibKa0sForever.xml` (LibKa0s#153); their minors are listed above for completeness and are pruned here (below).

## 3d Diffs

Before the copy, against the v1.137.0 extract: content clean apart from the carve-outs. After `cp -r` of both payloads and before the prune: `diff -rq --strip-trailing-cr` and `diff -rq` against the v1.138.0 extract, both payloads, both empty. No `Only in libs/LibKa0s` file (nothing removed upstream).

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0"' core modules settings defaults locales`: Bus, Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf, Schema, Sim, Skin, Slash, Widgets. No lookup of ForeverDB, Recipes, Export, TooltipBlock, WaypointArrow or Feed. The one ForeverDB reference is `tests/test_disabled.lua:92`, nil-guarded (`fdb and fdb.__loadFrame`), which settles the load scheduler's frame when present; after the Forever prune the major is absent and the guard skips it.

## 3f Kit revision

`Kit.VERSION` 78 -> 81 (79 mask textures in the paint recorder, 80 the `LibKa0s forever:` declaration and `Loader.libKa0sFiles`, 81 the diagnostics contract drains a stepped report). Both payloads move together in one commit (the pairing rule), satisfied by the whole-folder copy.

## 3g Contract delta → Blockers

Majors moved and consumed: Core (CoreIcon, new), Skin (SkinPaintExtras, SkinPaintTitle, SkinPaintControls, SkinEUI), Widgets (Widgets, WidgetsReorder, WidgetsAutocomplete, WidgetsHeader, new ReorderPool and VirtualBand), Options (Options, OptionsFlow, OptionsIdSuggest, OptionsIdList, OptionsTabbed, OptionsScroll, OptionsNav, OptionsIconChooser), DebugLog (DebugLog, DebugLogDiagnostics). `grep -rn '__Attach' --exclude-dir=libs --exclude-dir=_kit`: no host site, so no host-supplied member's call site can move.

**Blockers**, from the tag's `CHANGELOG.md` v1.138.0 "What a consumer owes" paragraphs, fixed in the re-vendor commit:

1. **Options stub parity** (LibKa0s#160, `CHANGELOG.md` "Kept tab bodies across every switch": "a host stub of the instance answering `Kit.assertSurfaceParity` adds `KeepProbe`"; `LibKa0s/OptionsTabbed.lua` `O.KeepProbe`). Red under the new kit: `parity: the Options stub carries every helper the degraded build can reach` ("KeepProbe is missing"). Fix: `settings/OptionsSetup.lua` library-absent stub gains `Helpers.KeepProbe = function() end`.
2. **Offline perf byte ceilings** (same #160 paragraph: the kept-body probes and stepped first visit; OptionsTabbed 5, OptionsScroll 15). `lua tests/perf.lua` went from 0 over (master) to 8 over, every one `over=bytes` by 0.003-1.9%, identical on both kit profiles; every tab transition allocates 2.4-4.2 KB more, no count moved. Fix: the eight rows in `tests/perf.lua` `BUDGET_CEIL` re-pinned by the file's own rule (measured, plus about 2%, rounded up), with the reason in its ceiling comment: generalTabWindow 90100->92500, castBarsPageFirstOpen 363900->371200, castBarsTabBar 579700->592000, castBarsTabIcon 106400->108900, targetFramesTabMarker 123500->128400, petFramesTabSizeandposition 265600->272100, petFramesTabText 301500->307700, petFramesTabMarker 123300->128200.

The remaining owes do not apply: no suite pins a moved minor, `KIT_VERSION` or `W.IconText`'s coords, no harness loads library files by name, no Core/TooltipBlock/ForeverDB/Recipes/Export stub.

## 3h Span

The audit's listing (vendored tags since the store's horizon, against recorded bundles): empty. No span bundle.

## 3i Declarations

- Icons, kept: `LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move, reset, settings, volume-high.` (CLAUDE.md:44, decided by the previous bundles; the run does not change it).
- Sounds: no line (none), unchanged.
- **Forever, new:** `LibKa0s forever: no.` written directly under the icons line (CLAUDE.md:45), as the run's plan decides for every addon but Item Search and TradeCraft (`04_EXECUTION_PLAN.md` M3). The addon reads neither ForeverDB nor Recipes (3e). `PartyFrameEnhanced.toc` lists only `libs\LibKa0s\LibKa0s.xml`, never `LibKa0sForever.xml`.
- Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop.

## 3j Tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v /_kit/`: `tests/test_optionssetup.lua:298` opens `info.tga`, which is declared; `tests/prose_waivers.lua:11` is a comment. No blocker.
