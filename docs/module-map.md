# Module map

Every non-vendored file, its one-line responsibility, and why it sits where it does in the load order.
The TOC is the source of truth for order; `tests/test_loadorder.lua` pins the load-bearing positions.

## Load order

`libs/*` → `locales/*` → `core/*` → `defaults/*` → `modules/*` → `settings/*` (layout-§1).

| # | File | Responsibility | Why here |
|---|---|---|---|
| 1 | `locales/enUS.lua` | `NS.L` with the enUS keys and a key-returning fallback | first: every later file may read `NS.L` |
| 2 | `core/Namespace.lua` | `NS.name`, `NS.version`, `NS.PREFIX` | **load-bearing**: CoreSetup and PerfSetup read them at load |
| 3 | `core/Compat.lua` | every version-variant client call and secret guard, and `ClientKey`, the one client question ([compat-layer.md](compat-layer.md)) | conventional: reached at call time |
| 4 | `core/MediaSetup.lua` | `NS.Icon`, `NS.MediaFont`, the one `Media.RegisterLSM` | **load-bearing**: before Constants |
| 5 | `core/Constants.lua` | fallback media, `FONT_MONO`, logo path, the nine anchor points, the frame layering table `LAYERS` | reads NS.MediaFont at load |
| 6 | `core/State.lua` | session state: `debug`, `inCombat`, `preview`, `inParty`, `followRefused` and the first refusal's error, `followRefusedWhy` | conventional |
| 7 | `core/Bus.lua` | `NS.bus`, the `NS.busRecord` stand-down record (`LibKa0s-Bus-1.0`), `NS.NewBusTarget` / `NS.BusStandDown` / `NS.BusStandUp`, the `NS.MSG` catalog (`Bus.Catalog`) | before anything that subscribes |
| 8 | `core/Util.lua` | LSM handle and fetch, deep copy, fill-defaults | conventional |
| 9 | `core/EnvSetup.lua` | `NS.Meta`, `NS.Version` over LibKa0s-Env | conventional |
| 10 | `core/CoreSetup.lua` | printer, stringifier, class-color resolver, `NS.MakeCloseButton` (the owner bound), the icon crop `NS.CropIcon` / `NS.ICON_CROP` (Core's CropIcon at 0.08, skinning-§11; a working 0.08 crop without the library); no window skin of its own, which is `core/SkinSetup.lua`'s | **load-bearing**: after Namespace, before anything that prints |
| 11 | `core/SkinSetup.lua` | the `LibKa0s-Skin-1.0` seam (skinning-§1, §3): registers the owner `"PartyFrameEnhanced"` at file load with its brand, its read and write seams (`NS.SkinChoice`, `NS.WriteSkinChoice`, through `NS.SetByPath`), the debug console as the provider's log and the owner tokens (`NS.SKIN_TOKENS`: `pf.mover`, the HUD fills and background, `pf.stagePip`); publishes `NS.Skin` (the owner's facade), `NS.ApplySkinChoice` / `NS.ApplySkinIgnore` / `NS.ApplySkinOverride` / `NS.ApplySkinOutline` (`Skin:SetChoice` / `SetIgnore` / `SetOverride` / `SetOutline`: no argument the stored values, one half nil only the other), `NS.SkinOverride`, `NS.SkinPaintAceTree` (the Profiles page's tree), the first-run picker's `NS.MaybeShowSkinPicker` / `NS.ScheduleSkinPicker` / `NS.HideSkinPicker` / `NS.SkinPickerSpec`, the `/pfe skin` act `NS.RunSkinVerb`, the Skin tab rows' values (`NS.SKIN_SOURCE_VALUES` / `_SORTING`, `NS.SKIN_VALUES` / `_SORTING`, `NS.SKIN_OUTLINE_VALUES` / `_SORTING`) and `NS.SKIN_FALLBACK`; without the library a degraded facade that answers every vocabulary name and draws Ka0s Default from the fallback copy | **load-bearing**: after CoreSetup (`NS.Print`), before PerfSetup, DebugLogSetup and every module (`NS.Skin`) and before `settings/General.lua` (the rows' values at load); at file load so the EllesmereUI provider offers the owner before EllesmereUI dispatches its skins |
| 12 | `core/LifecycleSetup.lua` | `NS.lifecycle`: the one `LibKa0s-Lifecycle-1.0` latch, its `disabled` / `perf` holds, `NS.IsStoodDown`, `NS.ApplyEnabled` | **load-bearing**: `core/PerfSetup.lua` requires `descriptor.lifecycle`, so the instance must exist before it |
| 13 | `core/PerfSetup.lua` | `NS.Perf`: buckets, and the latch the harness takes its `perf` hold on | **load-bearing**: before every module's `local Perf = NS.Perf` |
| 14 | `core/DebugLogSetup.lua` | `NS.DebugLog`, `NS.Debug`, and the console's change gates `NS.DebugOnce` / `NS.DebugChanged` / `NS.DebugForget` and at-enable queue `NS.DebugAtEnable` (no-op stubs when the library is absent); the console descriptor, including the diagnostics report's brand, its one localized chat line and the call-time `diagnostics` hook that asks `modules/Diagnostics.lua` for its sections; the library-absent stub, whose `RunDiagnostics` prints the one library-absent line | **load-bearing**: after Constants, State, CoreSetup |
| 15 | `core/FadeSetup.lua` | the window fade's seam (LibKa0s#98, `LibKa0s-Widgets-1.0`'s WidgetsFade): registers this addon's config getter at file load (`W.RegisterFade(addonName, fn -> profile.general)`, General → Window's `fade`, `fadeIn`, `fadeOut`, `toolScale`), so the stand-in and the library's own windows (debug console, copy window, performance panel and skin picker) follow it; publishes `NS.Fade.Show` / `NS.Fade.Hide` / `NS.Fade.Shown` (logical: false from the start of a fade-out); without the library a plain Show, Hide and IsShown | conventional: the getter reads `NS.db` at call time; before `modules/StandIn.lua`, which reaches `NS.Fade` at call time |
| 16 | `core/LauncherSetup.lua` | `NS.Launcher`: the one LibDataBroker object, its icon, the left click's `openSettings`, and the accessor-and-toggle pairs the library's status tooltip and right-click options menu read (enabled + `NS.SetEnabled`, locked + `NS.ToggleLock`, version), and `openSkinPicker` (`NS.RunSkinVerb`) for the menu's *Open skin selector* row (launcher-§1/§2) | conventional: every seam is reached at click or `Register` time, and `Register` runs in `addon:OnEnable` |
| 17 | `core/Units.lua` | the five units, their target and pet tokens, labels, the include rule, the party-only rule (`InParty`) | conventional |
| 18 | `core/UnitStyle.lua` | per-unit style overrides (PFE#5): `UnitStyle.For(section, unit)`, the one resolver every paint path reads a unit's style through (the section itself, or a read-only view over the unit's sparse `<section>.units.<unit>` table); `Overrides` / `HasOverrides` / `Clear` / `ClearAll` / `WriteRoot`; the panel's per-page subject (`Editing`, `SetEditing`, `EditingFor`) | after Units (`NS.Units.LIST`); before every module and the settings seam, which reach it at call time |
| 19 | `core/Database.lua` | AceDB init (ending with the stored skin applied, `NS.ApplySkinChoice`), the migration ladder (v2 to v8, each step in [schema.md](schema.md#migrations)) | conventional (called at OnInitialize) |
| 20 | `core/PartyFrameEnhanced.lua` | AceAddon promotion, lifecycle, combat flag, the party flip, secure-write queue, module registry, VISIBILITY/PROFILE sender; the skin picker's login fuse and its take-down on the stand-down; every profile adopt applies the new profile's skin first | after the seams it reclaims and calls |
| 21 | `defaults/Profile.lua` | every profile default | before the settings pages that read it |
| 22 | `modules/Providers.lua` | the three frame-system providers (which re-sort: `resorts`; Blizzard classic's `SelfFrame`, which maps the player to `PlayerFrame`, #8), detection, the unit → frame map, `ForEachActiveFrame`; sends LAYOUT; read-only | **load-bearing**: registers first, so the lifecycle enables it before the features |
| 23 | `modules/Anchor.lua` | attached pin (memoized), free stack, drag and the position owner, secure combat fade/defer (or follow, when `SecureFollow.Covers`), `PlacementOf`, `ForEachHolder`; the holders' plate (owner token `pf.mover`), caption (`S.Text` accent) and settings mark (opens the feature's page, as a right-click on the strip does), repainted on `NS.Skin.OnLooksChanged` | after Providers, before the features that register with it |
| 24 | `modules/RangeFade.lua` | one fade frame per unit and, under it, one feature fade frame per feature that the cast bar, target frame and pet frame are parented to; on Copy party frame copies the party frame's own out-of-range alpha onto the unit's fade frame (EllesmereUI, Blizzard raid-style, by post-hooking `SetAlpha` / `SetAlphaFromBoolean`) or, on Blizzard classic, runs its own `UnitInRange` check; on Own range check (PFE#13) asks the class's friendly or resurrect spell (`Compat.KnownSpell` / `Compat.SpellInRange`, resolved per rank on `SPELLS_CHANGED`, re-asked on a 0.5 s ticker) with `UnitInRange` as the fallback and fades each feature fade frame to its own opacity; also sets each fade frame's strata and level (`general.strata`: by default the party frame's strata, one level over its highest child) and each free-placement holder's (its stack's lowest fade frame's), through `NS.RunSecure("fade:strata")`; `RangeFade.AlphaNow` reads a fade frame's alpha for the diagnostics report alone | **load-bearing**: after Providers, before every feature — the features parent their elements to `NS.RangeFade.Parent(unit, feature)` at OnEnable |
| 25 | `modules/Element.lua` | the shared element regions and their inherited layer ladder (the overlay frame over the border), the config-driven restyle (the skin's gloss and the cast icon's edge; the colors and shadow by companion through `Element.Drawn` and `S.HudFont`; the bar texture, border style and thickness, and font resolved through `NS.Skin.Resolve` and each `…FromSkin` companion, memoized on the resolved keys; `Element.FontStyle` resolves the Font flags and the HUD size the same way), class-color resolvers, the ladder's shared rungs, why an element is not shown in words (`Element.WhyNone` / `Element.WhyNot`, for the trace and the report), `Element.DressIcon` (the cast icon's 0.08 crop through `NS.CropIcon` and HUD icon edge) and `Element.ClassHex` (the cast target's and the target of target's class color) | **load-bearing**: features capture `NS.Element` at file scope |
| 26 | `modules/CastBars.lua` | cast bars: per-unit events, the secret-safe cast lifecycle, preview content (one cast state per unit; the player's row per client, through `Compat.ClientKey`), the empowered cast's stage marks (fail-closed on a secret stage share; owner token `pf.stagePip`), the cast's target after the spell's name (`Compat.SpellTarget`, class-colored only when plain) | after Element and Anchor |
| 27 | `modules/UnitButtons.lua` | the secure unit buttons the target and pet frames share: creation, state drivers, click attributes, health/name painting, and the trace's driver and not-shown lines per pass (`LogDrivers`, `LogPass`) | **load-bearing**: TargetFrames and PetFrames capture `NS.UnitButtons` at file scope |
| 28 | `modules/TargetOfTarget.lua` | the target frame's target of target (PFE#7): a third text line (`text3`, styled by Element with the other two) above or below the bar, its layout from settings, its preview sample. PFE-7's harmful auras were removed (PFE-7b, the owner's ruling of 2026-12-14) | **load-bearing**: TargetFrames captures `NS.TargetOfTarget` at file scope; after Element |
| 29 | `modules/TargetFrames.lua` | target frames: `UNIT_TARGET`, colors under secrets, raid markers, the gated health ticker (which also repaints an unresolved target, and the target of target while it is on), preview content (one reaction per unit; party4 a player target, the sample hunter from `LibKa0s-Sim-1.0`) | after UnitButtons |
| 30 | `modules/PetFrames.lua` | pet frames: owner and pet-token events, the owner's class color, raid markers | after UnitButtons |
| 31 | `modules/SecureFollow.lua` | the in-combat follow (#3): one `SecureHandlerBaseTemplate` header holding a frame ref to every target and pet button and the placement attributes its restricted snippet reads, synced out of combat only; the snippet wrapped lazily on each protected member frame of a re-sorting provider (EllesmereUI, Blizzard raid-style); `Covers`, which Anchor asks before an in-combat fade; the stand-down unwrap where ours is outermost | **load-bearing**: after Providers (reads `NS.Providers.__list` at load) and after TargetFrames and PetFrames, whose buttons its OnEnable takes frame refs to |
| 32 | `modules/StandIn.lua` | the stand-in party frame preview raises out of a party: three looks, the size, position and strata copy, drag; shown and hidden through the fader (`NS.Fade`, LibKa0s#98), so it fades in and out and `StandIn.IsShown` is the logical state | before Preview, which drives it |
| 33 | `modules/Preview.lua` | preview, with the lock as its only switch (options-ui-§15): the two shapes it takes, the live switch, the refusals and exits | **load-bearing**: after StandIn, Anchor and Providers, which it drives |
| 34 | `modules/Diagnostics.lua` | `NS.Diagnostics.Sections()`: the sections of `/pfe diagnostics` (identity, settings, units, party, frames, placement, elements, rangefade, secure, events, and the library's timing), read-only ([debug.md](debug.md)) | conventional: `core/DebugLogSetup.lua` asks for the sections at run time, and every seam they read is reached through NS then |
| 35 | `settings/Schema.lua` | the `LibKa0s-Schema-1.0` seam: the instance (registry, write seam, bracket, reset count, validation) bound onto the host names, and its degradation stub; `NS.WithDefault`, which gives a hand-written row the library's default sentence | before every page |
| 36 | `settings/Slash.lua` | `NS.COMMANDS` (incl. `skin`, `enable` / `disable`, `lock` / `unlock`, `status`, `diagnostics` and `profile`; `runDebug` asks the library's `DebugLog:DebugVerb` first, which hands `debug diagnostics` to the same report and `debug on` / `off` to `SetEnabled`, and `runProfile` routes the profile list and every switch through the library's `cli:CliProfile` / `cli:ProfileSwitch`), the Slash descriptor, `/pfe` + `/partyframeenhanced` | before OptionsSetup (the landing page renders its rows) |
| 37 | `settings/OptionsSetup.lua` | `NS.Helpers` (the Options instance) + load-completing stub; `NS.RefreshOptionsPanel` (structural), `NS.RefreshOptionsView` (the same refresh as a view switch, which keeps tab bodies, LibKa0s#160) and `NS.RefreshOptionsValues` (in place) | **load-bearing**: before every page file |
| 38 | `settings/About.lua` | the landing page body | after OptionsSetup |
| 39 | `settings/General.lua` | Master controls + All elements tabs, the Window tab (the library's three fade rows and Tool window scale, `H.FadeRows{ base = "general", toolScale = TOOL_SCALE }`, LibKa0s#98, #167), the eight `skin.*` rows and the library's Skin tab (`H.AppearanceTab`, last), the reset popup | after OptionsSetup; **load-bearing** as a block with the pages below: each registers its options page at load, and the sidebar lists them in registration order |
| 40 | `settings/ElementRows.lua` | the Size and position rows, the Marker rows of Target Frames and Pet Frames, and the composed Border / Font / Bar / Background blocks the feature pages share; `Finish` (stamps every style row `perUnit`), the page banner (*Style for*, with *Same as others*), the Defaults that drops every unit's own style, and the page builder | **load-bearing**: every feature page calls it at load |
| 41 | `settings/CastBars.lua` | the Cast Bars page | after ElementRows; sidebar order |
| 42 | `settings/TargetFrames.lua` | the Target Frames page | after ElementRows; sidebar order |
| 43 | `settings/PetFrames.lua` | the Pet Frames page | after ElementRows; sidebar order |
| 44 | `settings/Profiles.lua` | the AceDBOptions page, its AceConfigDialog tree painted for the skin owner after every Open (`NS.SkinPaintAceTree`) | last, so it is the sidebar's last page |

## Tests

`tests/run.lua` (load list, lifecycle kick, suite list), `tests/wow_mock.lua` (thin extender: unit
classes, distinct recording regions and status bars, scripted casts, unit data by token (range
included), secure attributes and state drivers, every frame's alpha calls, and the SecureHandler surface: the template-gated header, the wrap / unwrap recorder, `__changeAttribute` and the restricted environment the follow's snippets run in), `tests/degraded_env.lua` (library-absent load), `tests/launcher_env.lua` (a second whole-tree load against fake LibDataBroker-1.1 / LibDBIcon-1.0 majors, for `tests/test_launcher.lua`), `tests/mock_menu.lua` (the library's client-menu fake, copied verbatim), `tests/perf.lua`
(offline scenarios, outside the gate), and one `tests/test_*.lua` per module, the skin seam's included
(`test_skinsetup.lua`, `test_skin_holders.lua`, `test_skin_hud.lua`, `test_skin_fonts.lua`,
`test_skin_outline.lua`, `test_skin_verb.lua`, `test_skin_picker.lua`), `tests/skin_facts.lua` (the
allow rows and painted surfaces of the kit's `test_skin_values` and `test_skin_switch`). `tests/_kit/` is
vendored and never edited.

## The WoW Forever port

What the port checked, and what it changed (W2-PF-01, 2026-11-08):

- **The party frames and Edit Mode, read against Blizzard's own UI source** (Gethe/wow-ui-source, the
  `forever` branch at 1.60.1 (70862) against `live` at 12.1.5 (70783)). `PartyFrame` builds the same
  `MemberFrame1..4` parent keys through `PartyMemberFramePool` and keeps the same `UpdatePartyFrames`;
  `PartyMemberFrame.lua` and `PartyFrameTemplates.xml` are byte-identical; `CompactPartyFrame`'s
  `memberUnitFrames` and `RefreshMembers` exist (Forever adds only OnShow and OnHide hooks);
  `EditModeManagerFrame:UseRaidStylePartyFrames` and the `EditMode.Exit` EventRegistry event exist on
  both; and `CompactUnitFrame`'s `outOfRange` flag exists on Forever. The providers
  (`modules/Providers.lua`) and `Compat.UseRaidStyleParty` were already presence-guarded, so neither
  changed. How Forever behaves at run time is the smoke's to answer
  ([smoke-tests.md, WoW Forever](smoke-tests.md#wow-forever)).
- **The strata read.** `RangeFade.StackFor` tests a party frame's strata for a secret before it indexes
  the rank table, as the stand-in's `strataOf` already did: a secret strata is a string, so the type
  test passes it, and indexing a table with a secret raises.
- **Names** (forever-quirks-§4). On Forever, `UnitName` answers the first name and then the surname, so a
  one-value read shows the first name alone. The target and pet labels and the target and pet debug
  lines read `Compat.UnitCharacterName` (LibKa0s-Compat-1.0 minor 4), which answers
  "First Surname" where `RegionalUniqueNamesEnabled()` is true and UnitName's own name elsewhere. A pet
  or an NPC has no surname and reads as before. The target and pet labels sit between the bar's left
  edge and the percent with word wrap off (`modules/Element.lua`), and the stand-in's name is now
  anchored across its health bar the same way, so a two-word name too long for the frame is cut with an
  ellipsis instead of drawn past it. The stand-in never draws the player's own name: its label is
  LibKa0s-Sim-1.0's sample "you" (`Sim.SampleYouAs`, minor 9, LibKa0s#138), the name alone on Retail
  and the sample's first name and surname on Forever, with the player's real class kept for its color
  (`tests/test_standin.lua`, under the kit's `T.assertNoRealName`).
- **The default skin** (skinning-§2): a fresh profile wears WoW Forever on Forever and Ka0s Default on
  Retail (`NS.DEFAULT_SKIN`, `core/SkinSetup.lua`, from LibKa0s v1.94.0's `Skin:DefaultSkin()`).
