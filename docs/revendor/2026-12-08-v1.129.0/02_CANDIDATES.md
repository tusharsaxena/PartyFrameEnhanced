# 02 Candidates

Sources (Step 5): `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0`, the tag's `CHANGELOG.md` blocks v1.125.0 to v1.129.0 (lines 13 to 341), and the *What a consumer owes* line of each entry. Majors this addon looks up are in `01_DELTA.md` 3e. Line numbers below are LibKa0s@v1.129.0 `CHANGELOG.md`.

## Class A: delivered on the copy, not offered

- PFE-15 (review F-008): this copy is now the roster's newest, so LootHistory's and TradeCraft's newer minors no longer override it at runtime.
- The P1 hygiene moves (LKA-7 to LKA-13: Core, Lifecycle, Bus, Schema, Skin, DebugLog, Slash, Launcher, Options, Perf), with no member, signature or floor change.
- Kit revisions 69 to 72: the cheaper `M.__fire` (LIB-ORB-3, `:65`) and one-way registrations recorded.
- The secret-number readers (LKA-25), ForeverDB's combat refusal (LKA-21, `:158`), Recipes' fresh empty answer (LKA-20, `:164`), the Feed and Toast fixes and LineFont (LIB-IS-43, `:146`): modules this addon does not look up.

## Class B: host change required (candidates)

| # | Surface | Evidence | Files here | Blast radius | Recommendation |
|---|---|---|---|---|---|
| B1 | `O.SkinNoticeArm(spec, store, opts)` (Options, LIB-PCS-25) | `:107` | `core/SkinSetup.lua` | replaces the hand-rolled `NOTICE_RETRY` block | adopt (mandated, 01_SPEC.md §6) |
| B2 | Slash descriptor `isPerfHeld` and `Sl:PerfHeldLine()` (Slash 24, LIB-ABT-6) | `:121` | `settings/Slash.lua`, `modules/Preview.lua` | replaces this addon's own gray perf-run unlock refusal; fixes `resetposition` and `skin` running under a capture | adopt: closes slash-commands-§7's *Which refusal, by hold* gap |
| B3 | Facade `S.Escape(token, text)` (Skin 19, LIB-TC-35) | `:152` | `modules/StandIn.lua` | replaces the stand-in's hand-built escape | adopt: byte-identical, already pinned by test_standin |
| B4 | `Core.PixelStop` / `RefreshPixels` / Footer `pixelStopAt` (ISS-LK132) | `:72` | none | additive hardening | decline: no frame under a foreign parent |
| B5 | `place.width` (ISS-LK131) | `:79` | none | additive | decline: no `spec.place` host |
| B6 | `TextRow { gapBelow }` / `Section { gapAbove }`, kit `T.flushNotes` (ISS-LK127) | `:86` | none | additive | decline: no site (issue survey: clean) |
| B7 | function `tooltip` / `desc` (ISS-LK133) | `:94` | none | additive | decline: no tooltip names a live value |
| B8 | `lib.CreateMediaPicker` (LIB-LKST-17) | `:101` | none | additive | decline: no private media widget |
| B9 | IconBrowser `fileIdOnly`, `onPickerOpen`/`onPickerClose`; OptionsIconChooser 2 | `:113` | none | additive | decline: no icon setting |
| B10 | Sim `panel.onShown`, `panel.close = false` | `:127`, `:134` | none | additive | decline: no Sim instance |
| B11 | DebugLog `unchangedSuffix` (LIB-CM-17) | `:140` | none | additive | decline: no held-pass counter to retire |
| B12 | kit `M.__hooks()` / `M.__fireHooks()` (LIB-DW-18) | `:65` | `tests/test_rangefade.lua` | replaces a test recorder that models a different thing | decline |
| B13 | kit `Kit.run{ afterSuite }` (rev 71) | `:236` | none | additive | decline: no teardown need |

## Class C: whole-module adoption

| # | Major | Evidence | Recommendation |
|---|---|---|---|
| C1 | `LibKa0s-Export-1.0` (new) | `:197` | decline: no table view |
| C2 | `LibKa0s-Recipes-1.0` (v1.127.0) | `:265` | decline: no recipe or gathering data |

The other majors without a lookup here (Callout, Charts, Feed, ForeverDB, Glow, Item, Pool, Role, Toast, Tooltip, TooltipBlock, Verdict, WaypointArrow, Widgets) moved nothing in this range that a party-frame HUD has a use for, and earlier bundles settled them.
