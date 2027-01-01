# Skins

How this addon wears `LibKa0s-Skin-1.0`. Moved out of the hub ([ARCHITECTURE.md](ARCHITECTURE.md#skins)
keeps the summary).

The 2026-10-29 skinning rollout (Ka0sAddonsCommonTasks `docs/2026-10-29-SKINNING_ROLLOUT/`, items
PF-01 to PF-05) adopted `LibKa0s-Skin-1.0` (skinning-§1 to §6). The shape is LootHistory's, the
collection's first adopter; only the paths, the brand and the preview are this addon's.

- **The seam.** `core/SkinSetup.lua` registers the owner `"PartyFrameEnhanced"` (the folder name) at
  file load, labeled *Ka0s Party Frame Enhanced*, with its read and write seams (`NS.SkinChoice`,
  `NS.WriteSkinChoice`, both through the one write seam `NS.SetByPath`), the debug console as the
  EllesmereUI provider's log, and this addon's **owner tokens** (`NS.SKIN_TOKENS`): `pf.mover` (the free-placement
  plate's wash: Ka0s Default's exact `0, 0.6, 1, 0.25`, every other skin its `list.sel`, except High Contrast, whose `list.sel` is opaque black, so
  its plate is its yellow focus color at 0.25; gap PF-G1), the HUD fills and background below, and
  `pf.stagePip` (an empowered cast's stage marks, PFE-4: Ka0s Default's `1, 1, 1, 0.85`, every other skin
  its `hud.text`, because the marks sit over the fill and the background alike, as the text does).
  It publishes `NS.Skin`, the owner's facade, which every surface this addon draws reads, and
  `NS.ApplySkinChoice`, `NS.ApplySkinIgnore`, `NS.ApplySkinOverride`, `NS.ApplySkinOutline`,
  `NS.SkinPaintAceTree`, the picker's four functions and `NS.RunSkinVerb`
  ([module-map.md](module-map.md)). Without the library a degraded facade
  answers every vocabulary name, `Token` and `Color` from `NS.SKIN_FALLBACK` and the owner token's
  default, and `Resolve` answers the player's own pick, so the addon draws what it drew before skins.
  `tests/test_surface_parity.lua` holds the degraded facade and the fallback copy to the live library.
- **The choice is per profile.** Eight rows under `skin.` ([schema.md](schema.md)): the source and the
  skin, the Scope's two exceptions (*Ignore settings panel*, on in a new profile, and *Ignore fonts*),
  the Font and texture overrides (`""` for the skin's own), the Font outline and `pickerSeen`. All but `pickerSeen` are
  drawn by the library's Skin tab (`O.AppearanceTab`, key `Appearance`), General's last tab, since the
  page has no Keybindings tab ([settings-panel.md](settings-panel.md#skin)). Each row's `onChange`
  applies only its own half, so a tab pick or another addon's *Copy to every Ka0s addon* is one
  effective `Skin:SetChoice` and one repaint, while a bare `/pfe set skin.skin obsidian` still
  repaints.
- **Repaint flow.** `NS.ApplySkinChoice` runs at the end of `NS:InitDB` and first in every profile
  adopt (switch, copy, reset), before the latch and the PROFILE message, applying the stored pair
  with the stored exceptions and overrides. `Skin:SetChoice` repaints every frame recorded for the
  owner and then fires `NS.Skin.OnLooksChanged`, on which the free-placement holders, the cast bars,
  the target frames and the pet frames each restyle (the target and pet frames' secure restyle
  through `NS.RunSecure`, deferred to combat's end under lockdown).
- **The HUD follows the skin's bar texture, border style and font** (skinning-§6).
  Each of `castbar`, `target` and `pet` has `barTextureFromSkin`, `borderStyleFromSkin` and
  `fontFromSkin`, the composers' *Use the skin's …* companions, default true (X3). `modules/Element.lua`
  resolves the picks through `S.Resolve("bar.texture" | "hud.font", pick, companion)` and the border
  through `S.BarBorder` at restyle time only, never on the hot path, and falls back to the player's pick where
  the facade answers nothing (since LibKa0s v1.81.0 every Ka0s skin names its own `hud.font`, so
  for the face that is the degraded facade). Since LibKa0s v1.82.0 two more follow it, through
  `Element.FontStyle` at restyle time, both in the structure signature: the **size**, while the face
  follows the skin (`S.HudFontSize(stored, fontFromSkin)`: the stored size times the skin's HUD size
  over Ka0s Default's 12, so the text is as wide in every skin; the stored value is never
  rewritten; its own face or *Ignore fonts* draws the stored size), and the **Font flags**' default,
  *From skin* (`"@skin"`, `S.FontFlags`), which follows the Skin tab's *Font outline* (OUTLINE under
  All text and HUD text only, none under Off); a flag the player picked wins. **The colors and the
  shadow follow it too** (FS-PF-FLIP, the owner's rulings of 2026-11-01, reversing X4): five
  companions per section, drawn by `Element.Drawn` after a class color that resolved (a class toggle
  with no class to show, an NPC say, follows the skin) and on no meaning color. In preview a unit
  that does not exist resolves the player stand-in (`Element.StandIn`, LibKa0s Core minor 20, FB-PFE-01),
  and the cast bars repaint those colors on VISIBILITY and GROUP_ROSTER_UPDATE. Ka0s
  Default keeps its pixels through the owner tokens `pf.castFill`, `pf.targetFill`, `pf.petFill` and
  `pf.barBg`. The shadow goes through `S.HudFont`, which puts a font object on each string, so the
  structure signature signs the resolved `S.HudShadow()`, and a restyle that ran is followed by the
  colors. A skin switch recolors the target and pet frames at once, whatever the media keys did.
  The spark, the shield, the raid marker and the cast-state, reaction and class colors stay the
  client's or the player's under every skin. The skin's gloss (`S.BarGloss`, cause A3) sits on the
  fill while the bar's texture is the skin's. The Font and texture overrides reach the HUD through the same tokens (`hud.font`,
  `bar.texture`) wherever a companion is on. The Scope's *Ignore fonts* keeps each section's own face
  whatever its font companion says, and the library decides it: while the owner ignores fonts,
  `S.Resolve("hud.font", pick, true)` answers the stored pick (LibKa0s v1.81.0, Skin minor 8), so
  `Element.MediaKeys` composes nothing of its own. The border is `S.BarBorder`'s answer, as in
  AuraMaster: a skin's real style wins, Show border included, at the skin's thickness; a skin's *None*
  is no border of its own, so the stored Show border, style and thickness stand with the companion on
  or off (the owner's ruling of 2026-11-01; the README's troubleshooting table and smoke check SKIN-25
  say so). Show border therefore stays off by default: on, it would draw the shipped Blizzard Tooltip
  on every untouched profile. No schema step writes it, so a stored Show border stands. A
  `None` style clears the backdrop as Show border off does, so no border color is set on it.
- **Cast icon edge (cause A1).** `S.IconBorder` takes the icon Texture itself: the library's holder, a
  plain mouse-off child on the icon's bounds, carries a 1 px edge in every skin (LibKa0s v1.85.0
  R3-L3). The icon itself is cropped 0.08 a side through `NS.CropIcon` (the library's `CropIcon` at
  `ICON_CROP`, skinning-§11), so its own edge never shows; IconBorder's zoom only tightens, and stays
  at the same 0.08. The cast bar is a HUD, so the call passes
  `hud = true` (R4-HUD): the edge is the skin's HUD `icon.border` (black under Ka0s Default), never
  the window `icon.outline` (gray #4D4D57 under Ka0s Default), through every replay and skin switch.
  It has no setting, and it shows and hides with the icon.
- **The one-time reset (O2).** Schema v2's profile step sets the texture and font companions true on
  every stored HUD section, and the border companion true except where the section draws a border
  (`borderShow = true`), where it is written false so the border survives Ka0s Default's `None`
  (DECISIONS PartyFrameEnhanced D2; [schema.md](schema.md#migrations)). **So under Ka0s Default the
  HUD looks different after this run** (X5, D11): the bars draw the Ka0s Default bar instead of
  Blizzard's and their text Ka0s Default's HUD face (Oxanium SemiBold then, Prototype since LibKa0s
  v1.82.0) instead of Friz Quadrata. That is the rulings' intended change, not a regression.
- **The one step onto the skin (FS-PF-FLIP).** Schema v4, `NS.ResetProfileToSkin`, moves existing
  profiles too, by the owner's ruling, including the border v2 kept: `Skin.FollowOnce` over the listed
  companions and `fontFlags`, gated per profile by `skin.fullSkinReset`, which has no schema row. It
  also runs after every `RunMigrations` and first in every profile adopt. Stored colors and picks
  stay for a player who turns a companion off ([schema.md](schema.md#migrations)).
- **The free-placement holders** (`modules/Anchor.lua`) are the one surface outside the HUD this addon
  draws: the plate reads `pf.mover`, the caption takes `S.Text`'s accent role (gold under Ka0s
  Default, as before, in the skin's body face), and the settings mark beside it rests in `icon.tint` and
  lights `text.link` under the pointer.
- **The first-run skin picker** (O3; X6). `NS.MaybeShowSkinPicker` shows the library's picker
  (`O.SkinPicker`) while the profile's `skin.pickerSeen` is false and the addon stands up: two seconds
  after the login or reload entry, and after every profile event, because a new, copied or reset
  profile carries its own flag; a start in combat waits for `PLAYER_REGEN_ENABLED`. Only the player's
  close writes `pickerSeen`; `NS.HideSkinPicker` (the stand-down, and first in every profile adopt)
  takes it down unmarked. Its gear opens General on the Skin tab. **Its preview is unlock mode**
  (`spec.preview`, mode `"unlock"`, LibKa0s OptionsSkinPicker minor 11; R6-PV), because unlocking
  is this addon's preview (options-ui-§15): the placeholders on the real party frames, or the
  stand-in out of a party. A picker shown with the elements locked unlocks them, the eye toggles
  the lock (lit while unlocked), and every close puts the lock back as it was at open; an unlock the
  player made before the picker opened is left alone. Enter and exit write `locked` through the
  write seam and redraw the panel, the path `/pfe lock` and `/pfe unlock` take, so the refusals
  (combat, a perf suspend, disabled) hold and the Lock frame box and the launcher stay in step. A
  profile event closes the picker after AceDB switched, so the profile a showing's own unlock was
  written to is put back to its stored default there (`owedProfile` in `core/SkinSetup.lua`). The
  lock is stored, so a `/reload` while the picker is up leaves the elements unlocked until `/pfe
  lock`. This replaces the enter-only eye of DECISIONS D6. Since LibKa0s v1.81.0
  (OptionsSkinPicker minor 2) the window is titled *Choose a skin* and the brand, *Ka0s Party Frame
  Enhanced*, has its own line above the dropdown (`frame.ownerLabel`), the window widening to fit it. Since
  LibKa0s v1.83.0 it also carries the Skin tab's rows: Font and Texture as media pickers, Font outline
  and the Scope. They preview like a skin pick, and Apply saves them through `NS.WriteSkinChoice`.
  `/pfe skin` (`NS.RunSkinVerb`, `O.SkinVerb`) shows the same window on demand.
- **The library draws the rest.** The settings pages (the Options descriptor's `addonName` is the
  owner), the debug console and its copy window, and the perf panel are the library's and carry the
  owner already. The Profiles page's AceConfigDialog tree is painted after every Open
  (`NS.SkinPaintAceTree`, `settings/Profiles.lua`); nothing is painted while *Ignore settings panel*
  is on. That switch covers the settings panel only: the tool windows, the first-run picker, the
  holders and the HUD keep the skin whatever it says. *Ignore fonts* reaches every string the library
  paints, the tool windows' labels and the HUD included (LibKa0s v1.81.0). This addon places no
  library widget on a settings page of its own, so it passes no `panel` flag.
- **The EllesmereUI provider** is the library's (`SkinEUI.lua`). With source `eui` and its gate
  holding, the owner wears EllesmereUI's look (Ka0s Default with EllesmereUI's accent, panel color
  and font over it); otherwise the Ka0s skin, and the Skin tab names the failing condition. `ka0s` to
  `eui` is live; back needs one reload. `## OptionalDeps` already names EllesmereUI. This addon reads
  `EllesmereUIDB` itself only for the stand-in's size, never for the skin gate (the `library-stack-§6`
  row under [Documented deviations](ARCHITECTURE.md#documented-deviations)).
- **What stays unskinned, on purpose.** The stand-in party frame (`modules/StandIn.lua`) imitates the
  frame system it stands in for, so offsets tuned against it hold: skinning-§9's *Preview stand-ins*
  class (owner U-24, 2026-11-20). Its *(test)* mark is this addon's own annotation, so it reads
  `text.muted` and repaints on a skin switch; the picker's unlock preview changes only the mark and
  the attached elements. The reset confirmation is a
  StaticPopup (Blizzard's). Chat lines (`NS.PREFIX`, the `ON` / `OFF` marks, refusals) go to the
  chat frame, which is not a skinned surface (X7). The launcher's tooltip is GameTooltip, drawn by
  `LibKa0s-Launcher-1.0`.
- **The two skin gates (kit revision 50, skinning-§1).** `test_skin_values` fails on a typed color or
  texture no kit category takes and no row in `tests/skin_facts.lua` names: the rows are the stand-in's
  look, art and fallback hues (cause `SD-RULE`, the plan item holding the owner's U-24), one unreachable
  default (a kit row category, revision 58) and the preview refusals' chat lines (L13). `test_skin_switch`
  takes the painted surfaces the same file declares, each part of each element (the bar texture and the
  background texture with `expect = "texture"`, drawn through a LibSharedMedia fake that gives every key
  a path of its own, and both text lines), the spell icon's edge, a holder's plate and caption and the
  stand-in's *(test)* mark, and fails one whose drawn families do not each change under a probe skin
  (kit revision 58).
