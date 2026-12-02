Delta: LibKa0s v1.113.0 -> v1.124.0

Written before the copy, under Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`, item RV124-PFE (Steps 0-4 of `/dev-copilot:wow-revendor-libka0s`; Steps 5-7 are the run's milestone M2, decided upfront by the owner's rulings). Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.124.0 LibKa0s testkit tools` (tag commit d77d4858, pushed).

## Step 0 pre-flight (this addon)

- Newest single-tag bundle `2026-11-24-v1.113.0` states base v1.112.0; the provenance line before the re-vendor commit `e40c77d` named v1.112.0. Verdict: ok.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` -> `42:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.113.0 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` -> `590086f` (FB2-PFE-02, the re-cut v1.113.0); its CLAUDE.md names v1.113.0. The two agree, and no CLAUDE.md commit since rolled the line.
- The payload today matches the library at v1.113.0: `diff -rq` of `git -C ../LibKa0s archive v1.113.0 LibKa0s testkit` against `libs/LibKa0s` and `tests/_kit` shows only the pruned icons and the pruned `media/sounds/callout` (no `LibKa0s sounds:` line, so none ship).
- Range: `git -C ../LibKa0s log --oneline v1.113.0..v1.124.0` (93 commits); `git -C ../LibKa0s diff --stat v1.113.0 v1.124.0` (319 files changed, most of it the ForeverDB and Verdict data).

## 3b Actual version

`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+' libs/LibKa0s/*.lua` matches the v1.113.0 minors file for file. Line and bytes agree.

## 3c Per-file minors that moved (old = this addon, new = v1.124.0)

Command: the Step 3c loop over `git -C ../LibKa0s show v1.124.0:LibKa0s/LibKa0s.xml`.

```
CorePixel.lua            PIXEL_MINOR 1 -> 2
Tooltip.lua              Tooltip 1 -> 2
TooltipBlock.lua         (new) TooltipBlock 1
ForeverDB.lua            (new) ForeverDB 4
Verdict.lua              (new) Verdict 3
VerdictConstants.lua     (new) 1
VerdictClassData.lua     (new) 1
VerdictTierTokens.lua    (new) 1
VerdictEvaluate.lua      (new) 1
VerdictReads.lua         (new) 1
VerdictCollect.lua       (new) 1
VerdictFacts.lua         (new) 1
VerdictScore.lua         (new) 1
VerdictGear.lua          (new) 2
VerdictSettings.lua      (new) 2
Feed.lua                 (new) Feed 3
FeedModel.lua            (new) 5
FeedRow.lua              (new) 4
FeedRowFit.lua           (new) 1
FeedInput.lua            (new) 2
FeedPreview.lua          (new) 1
Media.lua                Media 13 -> 14
Widgets.lua              Widgets 30 -> 31
WidgetsDragHandle.lua    DRAG_MINOR 17 -> 18
WidgetsHeader.lua        HEADER_MINOR 2 -> 3
WidgetsDragPlace.lua     (new) PLACE_MINOR 1
DebugLogDiagnostics.lua  DIAG_MINOR 11 -> 15
Options.lua              Options 38 -> 39
OptionsTabs.lua          TABS_MINOR 17 -> 18
OptionsSwitch.lua        SWITCH_MINOR 1 -> 2
OptionsIconChooser.lua   (new) CHOOSER_MINOR 1
IconBrowser.lua          BROWSER_MINOR 2 -> 3
Sim.lua                  Sim 5 -> 6
```

No cross-major skew: the addon is behind on every moved file by exactly this range, and the whole-folder copy closes it.

## 3d Diffs (before the copy)

`diff -r --strip-trailing-cr <scratch>/LibKa0s libs/LibKa0s` lists the moved files above as differing, the new files as `Only in <scratch>/LibKa0s`, the undeclared icons and `media/sounds/callout` as `Only in <scratch>`. No `Only in libs/LibKa0s` line: nothing removed upstream survives here. `diff -r --strip-trailing-cr <scratch>/testkit tests/_kit`: `README.md`, `bindings_xml.lua`, `client_globals_forever.lua`, `framework.lua`, `inventory.lua`, `run-automated-tests.sh` and `vendor_sync.lua` differ; `mock_foreverdb.lua`, `test_toc_paths.lua` and `toc_paths.lua` are new.

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'`: Media (`core/MediaSetup.lua:16`), Skin (`core/Database.lua:117`, `core/SkinSetup.lua:73`), Core, DebugLog, Compat, Launcher, Bus (`core/Bus.lua:40`, `modules/Diagnostics.lua:219`), Lifecycle, Env, Perf, Schema (`settings/Schema.lua:262`), Slash (`settings/Schema.lua:358`, `settings/Slash.lua:17`), Options (`settings/OptionsSetup.lua:38`). The new majors ForeverDB, Verdict, Feed and TooltipBlock have no lookup here, nor do Widgets, Tooltip and Sim (tests read `Sim.Sample` only).

## 3f Kit revision

`grep -n 'Kit.VERSION' <scratch>/testkit/framework.lua tests/_kit/framework.lua`: 60 -> 68. Both payloads move together, by construction of the whole-folder copy (the pairing rule since v1.9.0).

## 3g Contract delta

Majors both moved and consumed: Options (39, with Tabs 18, Switch 2, IconChooser 1, IconBrowser 3), Media (14), Core (CorePixel 2), DebugLog (Diagnostics 15). Read against `docs/api/Options/version-38.5.46.3.7.2.9.17.3.1.4.21.1.13.7.5.8.7.12.1.1.1.4-docs.md` (v1.113.0) and `docs/api/Options/version-39.5.46.3.7.2.9.18.3.1.4.21.1.13.7.5.8.7.12.1.1.2.4.1-docs.md` (v1.124.0). `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds no host attach site, so no host-supplied member's call site can have moved. Media 14 adds the `dash` icon, CorePixel 2 adds `Core.PixelSize`, OptionsTabs 18 adds a fourth banner act, OptionsSwitch 2 the `shownWhen {all=}` form, DebugLogDiagnostics 13-15 add ForeverDB, Verdict, Feed and TooltipBlock to the report's major list: all additive, no member change.

## Blockers

1. **Options 39 attaches five public members to every instance.** `LibKa0s/Options.lua:1278` calls `lib.__AttachIconChooser(O, d)`, which defines `O.IconChooserLease` (`OptionsIconChooser.lua:215`), `O.IconChooserStandDown` (:221), `O.IconChooserStandUp` (:226), `O.IconChooserIsStoodDown` (:231) and `O.IconChooser` (:448). `tests/test_surface_parity.lua` ("the Options stub carries every helper the degraded build can reach") enumerates the library's members against the degraded `NS.Helpers` stub (`settings/OptionsSetup.lua`), so it fails after the copy. PFE has no icon setting and no caller, so the fix is the existing convention: add the five names to the ignore list under "No caller in this addon", not no-op stubs.
2. **Kit revision 68's inventory requires the new kit suite.** `tests/run.lua` gains `{ name = "test_toc_paths", dir = "tests/_kit/" }` (LibKa0s CHANGELOG v1.123.0, *Re-vendor notes*). The TOC's comment paths resolve, so the suite passes.

Not owed here: no suite lists library files by name (the payload loads through `Loader.xmlFiles("libs/LibKa0s/LibKa0s.xml")`), no suite pins a moved minor exactly, and no host stub mirrors a changed member.

## 3h Span

The Step 3h listing prints `v1.109.0`: vendored by `ccedfa7` and re-cut by `c8d6280` (FU-RV-PFE, 2026-11-21), recorded only as the base of `2026-11-24-v1.112.0`, which the audit reads as v1.112.0 alone. The span bundle `../2026-12-01-v1.109.0-v1.109.0/` records it.

## 3i Icons

`grep -n 'LibKa0s icons:' CLAUDE.md` -> `43:LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high.`, the next non-blank line under the provenance line. Kept as written: this range adds no library-drawn icon a PFE surface wires (the `dash` icon of v1.118.0 is not drawn for PFE). No `LibKa0s sounds:` line, so the prune removes every sound pack. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop for a name the host forgot to declare.

## 3j Tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_optionssetup.lua:295` opens `info.tga`, a declared icon. Nothing to fix.
