# Smoke tests — Ka0s Party Frame Enhanced

These are the in-client checks the headless suite cannot make: what the live client draws, the secure
and secret-value paths, and the three frame systems the addon attaches to. The headless gate
(`lua tests/run.lua`, `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`) covers the pure logic. Run a pass on a live **Retail (Midnight
12.1.7 / Interface 120107)** client, starting from a clean `/reload`, theme by theme; turn logging on
(`/pfe debug on`) only where a check says so. Record each check on its `Result:` line: the date and
PASS, or FAIL and what you saw. A new pass overwrites the old results, and git keeps them. IDs are
`<THEME>-<n>`: a new check takes the next free number in its theme, and a retired number is not reused.

## Index

| ID range | Theme | What it covers |
|---|---|---|
| INSTALL-1 – 4 | Install and load | fresh install, `/reload`, the AddOn-list logo, a clean load on the vendored LibKa0s |
| SLASH-1 – 7 | Slash commands | help, the long alias, unknown verbs, version, list, set and reset, `/pfe skin` |
| PANEL-1 – 21 | Settings panel | the landing page, the General tabs, the Defaults button, Size and position, every page after the descriptor names the addon, the 2026-10-24 layout of the Cast Bars, Target Frames and Pet Frames pages, the 2026-12-09 settings-rework words, Icon side's dimming, the per-unit style banner, one member's own style, Same as others and the resets, kept tabs, unlocking with a page open, a first visit drawn above the fold, kept tabs through a profile change and a unit switch, every tooltip with its default and fitting on screen |
| PROFILE-1 – 11 | Profiles | the Profiles page, the `profile` verb and its sub-verbs, Reset all settings, and its refusal in combat |
| STATE-1 – 9 | Enable, disable and stand-down | the live surface, refusals, the total stand-down |
| PREV-1 – 14 | Preview, placement and status | unlock, free placement, `/pfe status`, the party-only rule, the stand-in, the cast states and the target reactions in the preview, the stand-in's sample name, your row on the player frame in the solo preview, the settings mark and right-click on a free-placement stack |
| CAST-1 – 15 | Cast bars | placement per member, channels, interrupts, the frame-system switch, settings, a profile switch from preview, the preview's class color, a roster change repainting the text, the empowered cast's stage marks live and in the preview, the cast's target live and in the preview, how long an interrupted cast stays up and a bar takes to fade |
| UNIT-1 – 19 | Target and pet frames | placement, health, colors, raid markers, health updates, click to target, your own row on the classic party frames, the target of target and in the preview, the target auras gone (PFE-7b; UNIT-13 – 15 retired), the raid marker's own size |
| FADE-1 – 11 | Out-of-range fade | EllesmereUI, Blizzard raid-style and classic, the mode and preview, frame strata, Own range check: the mode row and its migration, per-feature opacity, short reach, a dead member and combat, a class with no spell, party4 out of range in the preview |
| WIN-1 – 13 | Window fade | the General → Window tab, the stand-in fading in and out, a reversal by a quick second toggle, 0 s and the switch off, the library's windows following the setting, a profile switch, combat starting while the stand-in is up or fading in, a join or a leave while it fades, Tool window scale (RV-PF), the default a composed row's tooltip says (RV-PF), the windows Tool window scale's tooltip names (R2-PF) |
| LAYER-1 – 5 | Frame layering | the free-placement plate under its bars, texts and marks over the border, the stand-in's strata, the strata tooltip and its default |
| LAUNCH-1 – 8 | Minimap button and broker | the logo, the tooltip, both clicks, the broker object, the account-wide row |
| COMBAT-1 – 12 | Combat | the panel refusal and lock, the combat re-lock, unlock refusal, visibility, the in-combat follow through a re-sort (join, leave, EllesmereUI, disabled, a placement changed in combat), toggles and moves |
| DIAG-1 – 28 | Debug console, diagnostics and perf | the console, the `[Init]` line, perf runs, the diagnostics report, resizing the three windows, the Diagnostics link, diagnostics turning logging on, the library's slash refusals and stand-down edges in the console, the launcher's login line, feature verbs under a capture, the console's fold, the [TIMING] lines, the windows' titles bounded, why a target or pet frame is not shown, what the console says of cast bars, why no party frames were found and what login held for the console, what a player's own act was refused, each unit's fade and own style in the report, a skin picker held for combat, why stage marks are missing and why a wrap stays |
| SKIN-1 – 47 | Skins | the one-time HUD reset's visible change under Ka0s Default and that it runs once, the Skin tab, every skin live on the HUD, a companion off, the holders, the settings pages and the Profiles tree, the tool windows, the Font and texture overrides, what stays unskinned, EllesmereUI on and off and the reload back, copy to every Ka0s addon, profiles, combat, the first-run picker (login, preview, Apply, close, the eye, the gear, profiles, the stand-down, across Ka0s addons), Ignore fonts on the HUD and the tool windows, Show border under Ka0s Default, the Font outline, Font flags From skin, the HUD's and the windows' width in every skin, a stored pick of the deleted Friz, the cast icon's black HUD edge, the skin list's outside-press close, the tool windows' header band, the picker's preview (unlock mode), Font shadow dimmed while the skin's shadow draws, the stand-in's (test) mark following the skin, the picker's faces and every font loaded in idle time, the cast icon cropped 0.08 |
| FOREVER-1 – 30 | WoW Forever | the checks re-run on a live WoW Forever client: the AddOns list, a clean load, the settings panel, both Blizzard layouts and Edit Mode, two-word names on the target and pet frames and the stand-in, range fade, cast bars, profiles across a full restart, the default skin, the launcher, diagnostics, combat, the unlock preview's placeholders, the stand-in's sample name, the empowered-cast settings absent, Show cast target, your own row on the classic party frames, Own range check by spell rank, target of target, per-unit style, the 2026-12-13 batch's preview data, the window fade, the stand-in's fade through combat and a join or a leave, the 2026-12-19 perf run, the 2026-12-21 icon crop and kept-tab run, the 2026-12-30 settings review |
| LOC-1 – 4 | Non-English client | load, class colors, spell names and detection on deDE or frFR |

## Before you start

- **Clients (clients-§6).** The addon serves Retail and WoW Forever. Every check outside the WoW
  Forever section runs on **Retail**, where its recorded result was taken. The **WoW Forever** section
  names the checks to re-run on a live **Forever** client. Two settings are Retail's alone, the ones for
  empowered casts, and FOREVER-19 checks that they are absent there. The other per-client difference is
  preview data: your own cast bar's placeholder is an empowered cast on Retail (PREV-10) and a plain cast on Forever (FOREVER-17).
- Turn on Lua errors: `/console scriptErrors 1`, or BugSack. "Zero Lua errors" means nothing reaches
  the error frame or BugSack during the check. Watch chat for the cyan `[PFE]` prefix.
- "In combat" means hitting a target dummy.
- Most checks need a party; a follower dungeon is enough. Pet checks need a hunter or warlock in the
  party (or your own). The fade and stand-in checks name the frame system they need: Blizzard
  raid-style (Edit Mode raid-style party frames on), Blizzard classic (raid-style off), or EllesmereUI.
  Run the CAST checks once on each of the three.
- Run the PROFILE checks in order: later ones use the profiles earlier ones make. LAUNCH-7 uses the
  `Test` profile from PROFILE-2.
- LAUNCH-5 needs a broker display (Titan Panel, ElvUI data texts or Bazooka).
- The LOC checks need a deDE or frFR client; LOC-1 and LOC-4 may be signed off on English.
- Some checks read `WTF/Account/<ACCOUNT>/SavedVariables/PartyFrameEnhanced.lua` after a logout.

## Install and load

- **INSTALL-1. Fresh install.** Delete `WTF/Account/<ACCOUNT>/SavedVariables/PartyFrameEnhanced.lua`
  and log in → the world is reached with zero Lua errors. *Failure:* an error naming
  `PartyFrameEnhanced\core\…`, or an addon line in chat without the `[PFE]` prefix. Result: pass (owner-marked 2026-10-10)
- **INSTALL-2. Reload.** `/reload` → no Lua errors. Result: pass (owner-marked 2026-10-10)
- **INSTALL-3. AddOn-list logo.** At character select, open the AddOn list → **Ka0s Party Frame
  Enhanced** with its notes line and the addon's own logo as its icon, not a Blizzard achievement icon
  and not a blank square. *Failure:* a blank square means `media/logos/partyframeenhanced.logo.128.tga`
  did not load; it draws nothing and raises nothing, so nothing else will tell you (anti-pattern #82).
  Result: pass (owner-marked 2026-10-10)
- **INSTALL-4. A clean load on the vendored LibKa0s.** With `libs/LibKa0s` at the tag `CLAUDE.md`'s provenance
  line names (the per-file LibStub minors are that tag's, recorded in its
  [revendor/](revendor/) bundle, so this check does not restate them), log in, then `/reload` twice → no
  Lua error, and no chat line from LibKa0s about a missing or older module. `/pfe config` → every page
  draws as it did. `/pfe status` writes its report to the debug console, and `/pfe unlock` unlocks the
  frames. *Failure:* a page that comes up empty, or an error naming `PartyFrameEnhanced\libs\LibKa0s\…`.
  Then the fourteen icons the `LibKa0s icons:` line declares, each where it draws:
  - **clear, copy, close**: `/pfe debug on`, open the console → its Clear and Copy controls and its
    close x draw as icons, not blank squares or text; **Copy** → the copy window's close x draws too;
    `/pfe perf` → the step panel's close x draws as an icon, matching the console's.
  - **the minimize and expand marks**: on the open console, its minimize mark (between Clear and the gear) draws as
    a dash-like minimize icon; click it → the console folds and the mark draws as the expand icon (DIAG-19).
  - **eye, settings, chevron-down, reset**: `/pfe skin` → the skin picker's preview eye and its header
    gear draw as icons, and its skin dropdown's arrow is a chevron; pick a font or texture override in
    the picker → the reset mark beside that row draws as an icon.
  - **chevron-down, chevron-up, confirm**: with a Ka0s skin applied, `/pfe config` → a dropdown's arrow
    (General's frame-source dropdown, say) is a chevron; a page long enough to scroll shows chevron
    arrows on its scrollbar's up and down steps; General → Skin → with the EllesmereUI skin source
    picked, each EllesmereUI condition line leads with a check (met) or an x (not met) drawn as an icon.
  - **info, move, volume-high**: declared with the library's skinned-chrome set (the v1.85.0
    re-vendor, [revendor/2026-11-01-v1.85.0/](revendor/2026-11-01-v1.85.0/)); they draw on surfaces this
    addon does not build today (an IdList's or a drag strip's help mark, a reorder handle, a sound row),
    so there is nothing to look at. Note it if one shows up anywhere as a blank square.

  *Failure:* a blank square is a name missing from the declaration: the prune removed its art, the path
  still resolves, and no headless gate sees it. Result:
  (History: reopened by the v1.138.0 re-vendor, IR-RV-PartyFrameEnhanced, 2026-12-22, with the icon declaration
  unchanged, `LibKa0s forever: no` and the library's seven Forever files pruned; last passed (owner-marked)
  2026-12-16 against v1.134.0. Reopened by the v1.134.0 re-vendor, FF-1, 2026-12-15, with the icon declaration unchanged; reopened by the v1.133.0 re-vendor, RV133-PFE, 2026-12-14, with the minimize mark's two icons declared; reopened by the v1.132.0 re-vendor, RV-PFE, 2026-12-13; last passed 2026-12-10 against v1.131.0. Restated for all twelve declared icons and the v1.124.1 tag, 2026-12-08, PFE-10; reopened by
  the v1.129.0 re-vendor, RV-PartyFrameEnhanced; previously passed 2026-11-24 against five icons.)

## Slash commands

- **SLASH-1. Bare slash and help.** Out of combat, `/pfe` alone → the settings panel opens on the
  landing page (in combat it refuses; see COMBAT-1). `/pfe help` → the help block: a version line and
  nineteen verbs (help, config, skin, enable, disable, list, get, set, reset, resetall, resetposition,
  lock, unlock, status, debug, diagnostics, perf, version, profile), each a gold `/pfe <verb>`, an em
  dash and a white description; `skin` reads *Choose a skin: open the skin picker*. Result: Owner reported pass, 2026-10-31
- **SLASH-2. The long alias.** `/partyframeenhanced` and `/partyframeenhanced help` → the same as
  `/pfe` and `/pfe help`. Result: pass (owner-marked 2026-10-10)
- **SLASH-3. Unknown verb.** `/pfe wibble` → `unknown command 'wibble'`, then the help block. Result: pass (owner-marked 2026-10-10)
- **SLASH-4. Version.** `/pfe version` → `[PFE] v<the TOC version>` (`[PFE] v2.2.0` on 2.2.0).
  Result: pass (owner-marked 2026-10-10)
- **SLASH-5. List.** `/pfe list` → a green header, the `[general]` group, then `path = value` rows
  with gold paths and white values, and no trailing colons. Result: pass (owner-marked 2026-10-10)
- **SLASH-6. Set, reset and a bad value.** `/pfe set general.provider blizzard` →
  `general.provider = blizzard`; `/pfe reset general.provider` → `general.provider = auto`.
  `/pfe set scale abc` → `Invalid value for scale`, then an indented `expected a number`, and nothing
  changes. Result: pass (owner-marked 2026-10-10)
- **SLASH-7. `/pfe skin` opens the skin picker (PF-01 of the 2026-10-30 skin fonts run; D-16).** On a
  profile that has already closed the first-run picker, `/pfe skin` → the **Choose a skin** window
  opens, with **Ka0s Party Frame Enhanced** above its dropdown, exactly as on a new profile; preview,
  Apply, the eye and the gear behave as SKIN-18 to SKIN-20 say. Close it, `/pfe skin` again → it opens
  again. In combat (a target dummy) → a gray *cannot open the skin picker during combat* line on
  every try, and no window. `/pfe disable`, then `/pfe skin` → the one *is disabled — enable it with
  /pfe enable* line and no window; `/pfe enable`. *Failure:* `unknown command 'skin'`, no window on a
  seen profile, a window in combat or while disabled. Result: Owner reported pass, 2026-10-31

## Settings panel

- **PANEL-1. Landing page.** Out of combat, `/pfe config` → Settings opens on **Ka0s Party Frame
  Enhanced**: the logo renders, and the Notes line and the slash-command list show (the same rows as
  `/pfe help`). Result: pass (owner-marked 2026-10-10)
- **PANEL-2. General → Master controls.** Open **General** → a four-tab strip, **Master controls**,
  **All elements**, **Window**, **Skin** (PANEL-3 checks All elements, UNIT-10 its health controls, WIN-1
  the Window tab, SKIN-3 the Skin tab). Master controls holds,
  in order, *Enable Party Frame Enhanced* · *General visibility* / *Master scale* · *Master opacity* /
  *Lock frame* · *Debug console* / *Minimap button*, then the button pair *Reset position* · *Reset
  all settings*. *General visibility* is a dropdown of four: Always, Only in combat, Only out of
  combat, Never. Hover *Lock frame* → the tooltip says that while it is unlocked the display shows
  placeholder content and that this is the addon's test mode, then that unlocking is refused in combat
  and combat locks it again. *Failure:* a box labeled *Test mode* is the duplicate-switch finding
  (options-ui-§15 exempts this addon; anti-pattern #80). (Amended by PF-05 of the 2026-10-29 skinning
  rollout: the third tab, **Skin**. Amended by FF-2 of the 2026-12-15 fade run: **Window** before **Skin**,
  so the strip has four tabs; reopened.) Result: pass (owner-marked 2026-12-16)
- **PANEL-3. General → All elements.** The **All elements** tab → a *Party frames* heading over
  *Frame system* (Automatic / Blizzard / EllesmereUI) · *Include my own row* / *Frame strata*, then an
  *Out-of-range fade* heading over *Out-of-range fade* (alone on its line) then *Cast bar opacity* ·
  *Target frame opacity* / *Pet frame opacity*, then a *Health updates* heading over *Update health* · *Target health
  update interval (seconds)*. The three opacities read 50%, not 0.5. Note every value, `/reload`, reopen → every value is as it was, and `/pfe list` shows the
  same `general.*` paths as before the layout change, except `general.rangeFadeMode` and the three
  `general.rangeAlpha*` paths in place of `general.rangeFade` (PFE-13). *Failure:* a tab other than Master controls,
  All elements and Skin, a row missing, or a value that moved. (Amended by PF-05 of the 2026-10-29
  skinning rollout: Skin is the third tab.) Result:
- **PANEL-4. The Defaults button.** It renders in the dark/gold options style, not as a red stone
  button (it is built on first show, after any UI skin loaded). Result: pass (owner-marked 2026-10-10)
- **PANEL-5. Page Defaults.** `/pfe debug on`. Change *Master scale* and *Frame system*, then press
  General's **Defaults** → both revert, and the console shows one `[Set] reset general: 2 rows` line,
  not two `[Set]` lines. Result: pass (owner-marked 2026-10-10)
- **PANEL-6. Size and position shows only what applies.** Cast Bars → Size and position opens with the
  *Size* block (Width (px), Height (px)), then *Position*. With *Attach to party frames*, the *Attached to party
  frames* block is drawn and there is no *Free placement* heading at all; with *Match party frame
  width* ticked, *Width* is grayed. Switch to *Free placement* → the tab redraws at once with the *Free
  placement* block (Growth direction, Spacing (px)) in place of the attached one, and *Match party frame
  width* grayed. With the page open, `/pfe set castbar.anchorMode attached` → it redraws back. Repeat
  on the Target Frames and Pet Frames pages. *Failure:* the redraw lags one click behind, an empty
  heading is left behind, or the dropdown closes itself mid-choice with a Lua error. Result: pass (owner-marked 2026-10-10)
- **PANEL-7. Every page after the descriptor names the addon.** The Options descriptor now passes
  `addonName` (LibKa0s#42). `/reload` → no Lua error on load. `/pfe debug on`, then `/pfe config` and
  open every page (General and its tabs, Cast Bars, Target Frames, Pet Frames, Profiles) → each
  renders exactly as before. This addon has no item list, so no help mark is drawn and the console
  shows no `[Cfg] help art:` line. Result: pass (owner-marked 2026-10-10)
- **PANEL-8. Cast Bars layout.** Cast Bars → five tabs: General, Size and position, Bar, Text, Icon
  (no Border tab). General: *Enable cast bars* / *Interrupt hold duration (seconds)* / *Fade out
  when a cast ends* · *Cast fade duration (seconds)*. Bar: a *Fill* heading
  over *Bar texture* · *Bar opacity* / *Normal cast color* · *Use class color* / *Use the skin's
  texture* · *Use the skin's color* · *Show spark*, then *Cast state colors* (Channel · Empowered / Can't be interrupted ·
  Interrupted), *Background* (with its own *Use the skin's color*), and *Border* last (*Show border*, unticked, then style, thickness, color, *Use the
  skin's border*, *Use the skin's color*). Text: *Shown text* (*Show spell name* · *Show cast target* · *Show time left*) above *Font*, whose block
  ends with *Use the skin's font*, *Use the skin's color* and *Use the skin's shadow*. In a new profile every *Use the skin's …* box is ticked and
  *Bar texture* and *Font* are grayed, while no color swatch is; *Border style* and *Border thickness* are grayed while Show border is off, and go live when it is ticked under a skin whose border is None. Icon: *Show spell icon* · *Icon side* / *Show shield*. Hover *Width (px)*
  → *Not read while Match party frame width stretches it.*, then its default; *Match party frame width* → it ends
  *Needs Anchor mode set to Attach to party frames.* Change one row on each tab,
  `/reload` → every value kept; the page's **Defaults** still resets the border rows. *Failure:* a row
  missing or duplicated, or a value that moved. (Amended by PF-05 of the 2026-10-29 skinning rollout:
  the three *Use the skin's …* companions, PF-03; by FS-PF-FLIP: the color and shadow companions; and by FS-PF-GATE: Show border off by default, the None rows live.) Result:
- **PANEL-9. Target Frames layout.** Target Frames → five tabs: General, Size and position, Bar, Text,
  Marker. Bar: *Fill*, *Reaction colors*, *Background*, *Border*; hover *Hostile color* → the tooltip
  ends *Needs Color NPCs by reaction.*; untick *Color NPCs by reaction* → the three reaction colors gray out, tick it →
  they are live again. Text: *Shown text* (*Show name* · *Show health percent* · *Show
  target of target* · *Target of target position*) above *Font*; hover *Show health percent* → it ends
  *Needs Update health (the General page > All elements).* Fill, Border and Font each carry their *Use
  the skin's …* box, as on Cast Bars (PANEL-8). Marker: *Show raid marker* / *Bar anchor point* ·
  *Marker size (px, 0 = bar height)* / *X offset (px)* · *Y offset (px)*. Hover *Target of target position* with the line off → its tooltip
  ends *Needs Show target of target.* Change one row on each tab, `/reload` → every value kept. *Failure:* a row missing, or a value that
  moved. (Amended by PF-05 of the 2026-10-29 skinning rollout: the companions; by PFE-7 of the
  2026-12-13 issue batch: the two target-of-target rows; by PFE-7b: the Auras tab removed.) Result:
- **PANEL-10. Pet Frames layout.** Pet Frames → five tabs: General, Size and position, Bar, Text,
  Marker. Bar: *Fill*,
  *Background*, *Border*. Text and Marker as on Target Frames, with the same *Show health percent*
  tooltip and *Bar anchor point*, and the three *Use the skin's …* boxes. Change one row on each tab,
  `/reload` → every value kept. *Failure:* a row missing, or a value that moved. (Amended by PF-05 of
  the 2026-10-29 skinning rollout: the companions.) Result:
- **PANEL-11. The one media picker (LibKa0s#73).** Cast Bars → **Text** → open **Font** → the skinned
  `Ka0sMedia_Font` pullout: rows in their own faces, wearing the current skin, and a pick lands on the
  bar. Cast Bars → **Bar** → open the **Border** style → each row beside its swatch, sitting level with
  the rows around it, and a pick lands on the bar. Switch skins with a pullout open, then reopen it →
  it wears the new skin. *Failure:* a stock SharedMedia pullout, a blank list, or a Lua error at login
  now that AceGUI-3.0-SharedMediaWidgets is gone. Result:
- **PANEL-12. The settings-rework words (2026-12-09).** Hover General's **Defaults** → *Restore
  every General setting on this profile to its default: Master controls, All elements, Window and the
  Skin tab. Minimap button is not changed.* On Cast Bars, Target Frames and Pet Frames → Size and position, the second
  heading reads *Position*, and every pixel row reads *Width (px)*, *Height (px)*, *X offset (px)*,
  *Y offset (px)* or *Spacing (px)*; on Target Frames and Pet Frames → Marker, *X offset (px)* and
  *Y offset (px)*. Hover Cast Bars → Icon → *Icon side* → the tooltip ends *Needs Show spell icon.*;
  General → All elements → *Target health update interval (seconds)* → *Needs Update health or Show target
  of target (Target Frames > Text).*; each Marker
  row under *Show raid marker* → *Needs Show raid marker.*, followed on the size and the two offsets by
  *Multiplied by Master scale on the General page > Master controls.* *Failure:* a bare *Width* or *X offset*,
  a *Placement* heading, or a label cut off by its slider. Result:
- **PANEL-13. Icon side dims with Show spell icon (PFE-16, issue #16).** Cast Bars → **Icon** → untick
  *Show spell icon* → *Icon side* grays out at once and cannot be changed, while *Show shield* stays
  live. Tick it again → *Icon side* is live again and keeps the side it had. Hover the grayed *Icon side*
  → its tooltip still ends *Needs Show spell icon.* Run it on Retail and on WoW Forever. *Failure:* *Icon
  side* live while the icon is off, *Show shield* grayed, or the side reset by the toggle. Result: pass (owner-marked 2026-12-16)
- **PANEL-14. The Style for banner (PFE-5, issue #5).** Open Cast Bars, Target Frames and Pet Frames in
  turn → each draws a *Style for* picker above its tabs, reading *All units*, with every tab as before
  and no button beside it. Open the picker → *All units*, *Player*, *Party 1* to *Party 4*. Pick *Party 2*
  → only the style tabs show (Cast Bars: Bar, Text, Icon; Target Frames: Bar, Text, Marker; Pet
  Frames: Bar, Text, Marker), General and Size and position are gone, and *Same as others* sits beside
  the picker. Pick *All units* → every tab is back. *Failure:* the banner missing on a page, General or
  Size and position drawn while a unit is picked, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **PANEL-15. One member's own style (PFE-5).** In a party (or solo with `/pfe unlock` and free
  placement, where every placeholder shows), Cast Bars → *Style for* → *Party 2* → Bar → untick *Use the
  skin's color* and pick a bright fill, and Text → *Font size* → 16 → only Party 2's cast bar changes;
  the picker now lists *Party 2 (own style)*. Pick *All units* → the rows show the shared values, and
  changing the shared font size moves every bar but Party 2's; a shared row Party 2 never changed (Show
  time left, say) still moves Party 2 too. Repeat on Target Frames (Marker → untick *Show raid marker*
  for *Party 1*) and Pet Frames (Text → untick *Show name* for *Player*). `/reload` → every own style
  is still there, and each page is back on *All units*. *Failure:* a change on one unit reaching
  another, a shared change not reaching a unit that never overrode that row, or an own style lost on
  reload. Result: pass (owner-marked 2026-12-16)
- **PANEL-16. Same as others, Defaults and a profile reset (PFE-5).** With PANEL-15's own styles in
  place: Cast Bars → *Style for* → *Party 2* → *Same as others* → Party 2's bar draws the shared style
  at once and the picker drops *(own style)*. Target Frames → *Defaults* → every row is back at its
  default and Party 1's marker shows again (no unit is marked *(own style)*). Pet Frames → Profiles →
  *Reset Profile* → Player's pet name shows again. In combat, click *Same as others* → refused with the
  gray notice, nothing changes. *Failure:* an own style that survives its clear, a stale *(own style)*
  mark, or a change in combat. Result: pass (owner-marked 2026-12-16)
- **PANEL-17. A visited tab is kept, its values re-read (PL-R-PartyFrameEnhanced, LibKa0s v1.137.0 `keep`).**
  Cast Bars → **Bar** → change *Bar color*, then **Text** → back to **Bar** → the tab shows at once with the new
  color, no flicker or scroll jump. General → **Master controls**, then **All elements**, then `/pfe unlock` →
  back to **Master controls** → *Lock frame* reads unticked (a value changed while the tab was away); `/pfe lock`.
  General → **Skin** → pick **Ember** in the skin dropdown, **Window**, back to **Skin** → it reads Ember. On
  Target Frames pick *Style for* → *Party 2* → only the style tabs draw, for Party 2; back to *All units* → every
  tab, the shared values. `/pfe set castbar.height 16` with Cast Bars → Size and position open → the slider
  moves to 16. *Failure:* a kept tab showing an old value, a tab drawn empty or twice, a Party 2 tab showing
  the shared style, or a Lua error. Result: owner reported pass (2026-12-25)
- **PANEL-18. Unlocking with the General page open redraws nothing (PL-R-PartyFrameEnhanced, audit row 6).**
  General → Master controls, scrolled a little down, untick **Lock frame** → the placeholders appear, the box
  stays unticked, and the page neither flickers nor jumps to the top. Tick it again → locked, the page still
  where it was. `/pfe unlock` and `/pfe lock` with the page open → the box follows each. With the page open
  and the skin picker up (`/pfe skin`), press the picker's eye twice → the box follows each press and the page
  neither flickers nor jumps; then Window and back to Master controls → no redraw. Unlocked, enter
  combat → the box ticks itself (the combat re-lock). Out of combat, `/pfe disable`, then untick **Lock frame**
  → the disabled line prints and the box ticks back. `/pfe enable`. *Failure:* the page redrawn or scrolled to
  the top by a toggle, a box out of step with the lock, or a Lua error. Result: owner reported pass (2026-12-25)
- **PANEL-19. A first visit to a tab draws the top rows first (IR-R-PartyFrameEnhanced, LibKa0s#160,
  OptionsTabbed 5).** `/reload`, then open **Cast Bars** → click **Bar** for the first time this session → the
  rows at the top of the tab draw in the click's frame and the rows below the fold arrive within a frame or
  two, in order, with no gap, duplicate or reordering. `/reload` again, click **Text** and at once scroll the
  tab down → the rows under the view draw first, and the rest fill in. Click another tab while the rows are
  still landing → that tab draws cleanly, with no row of the first left behind. Repeat on **Target Frames** and
  **Pet Frames**, and on General → **Skin**. With `/pfe debug on`, the first `settings <Page> tab <Tab>` line of
  each is under 16 ms (note the largest in the Result). *Failure:* a row missing, drawn twice or out of order, a
  row of one tab left on another, a scrollbar that does not grow as the rows land, or a Lua error. Result: owner reported pass (2026-12-25)
- **PANEL-20. Kept tabs survive a profile change and the banner's unit switch (IR-R-PartyFrameEnhanced,
  LibKa0s#160).** Open **Cast Bars** → **Size and position**. In Profiles make a second profile whose cast bar
  *Height (px)* differs, then switch to it with the settings panel showing Cast Bars → Size and position → the
  tab stays on screen without a flicker or a jump to the top, and *Height (px)* reads the new profile's value.
  Switch back → the first value. `/pfe profile use <name>` from chat with the page open → the same. *Reset
  Profile* with the page open → every value reads its default. On **Pet Frames** → **Bar**, pick *Style for* →
  *Party 3* → the style tabs draw for Party 3; back to *All units* → the Bar tab shows at once with the shared
  values, no rebuild flicker. Change *Bar color* under Party 3, back to *All units* → the shared color, not
  Party 3's. Pick a skin on General → Skin, back to a feature page's visited tab → it wears the new skin.
  *Failure:* a tab showing the old profile's, another unit's or the old skin's value, a tab drawn empty or
  twice, or a Lua error. Result: owner reported pass (2026-12-25)
- **PANEL-21. Every tooltip says its default (ST-05 to ST-11, docs/settings/2026-12-30/).** On General → All
  elements, and on every tab of Cast Bars, Target Frames and Pet Frames, hover each control → the tooltip says what
  the setting changes, then *Default: …*, then what it needs and what multiplies it. Color swatches and buttons say
  no default. On Size and position the words name the page's own display (*Width of each cast bar*, *of each target
  frame*, *of each pet frame*). Read the longest ones, *Out-of-range fade* and *Frame strata*, with the panel at the
  bottom of the screen → each fits on screen, whole. *Failure:* a default that is not what page **Defaults** gives, a
  default said twice, *element* where a cast bar is meant, or a tooltip cut by the screen's edge. Result: pass (the owner's word, 2027-01-01)

## Profiles

- **PROFILE-1. Profiles page.** Open **Profiles** → AceDBOptions' controls render inside the canvas,
  with no error. Result: pass (owner-marked 2026-10-10)
- **PROFILE-2. Create a profile.** `/pfe profile new Test` → `Created and switched to new profile
  'Test'`, and its settings are at their defaults. Result: pass (owner-marked 2026-10-10)
- **PROFILE-3. The list.** `/pfe profile` → a green `Profiles` header with no trailing colon, one row
  per profile sorted by name ignoring case, the current one followed by `(current)`, the hint row
  `/pfe profile <name> switches profile`, then `Profile commands` and its seven sub-verb rows.
  `/pfe profile list` and `/pfe profile LIST` → the same list without the sub-verb rows.
  `/pfe profile current` → `Current profile: Test`. Result: pass (owner-marked 2026-10-10)
- **PROFILE-4. Switch by name.** In a party, on Test, set Cast Bars → Size and position → *Anchor mode*
  to *Free placement*. `/pfe debug on`, then `/pfe profile Default` → `Switched to profile 'Default'.`,
  one `[Profile] changed → Default` line on the console, and the cast bars go back over the party
  frames with no `/reload`. `/pfe profile use Test` → the same switch the other way, and the bars go
  back to the free stack. `/pfe profile Test` again → `Already on profile 'Test'.` and nothing
  changes. Result: pass (owner-marked 2026-10-10)
- **PROFILE-5. Unknown name refused.** `/pfe profile Typo` → `No profile named 'Typo'.`, then the list.
  `/pfe profile test` → the same refusal, `Did you mean 'Test'?`, and the list. `/pfe profile use Typo`
  → the same refusal. `/pfe profile list` then shows no `Typo` and no `test`. Result: pass (owner-marked 2026-10-10)
- **PROFILE-6. Quotes and spaces.** `/pfe profile new Tank Two`, then `/pfe profile Default`.
  `/pfe profile "Tank Two"` → `Switched to profile 'Tank Two'.` `/pfe profile Default`, then
  `/pfe profile 'Tank Two'` → the same. `/pfe profile Default`, then `/pfe profile delete Tank Two` →
  `Deleted profile 'Tank Two'`. Result: pass (owner-marked 2026-10-10)
- **PROFILE-7. While disabled.** On Default, `/pfe disable`. `/pfe profile` → the list and the
  sub-verb help, with no refusal line. `/pfe profile Test` → `Switched to profile 'Test'.`, and
  because Test has the addon on, the addon stands back up and its elements return. `/pfe profile
  Default` → down again. `/pfe enable` afterwards. Result: pass (owner-marked 2026-10-10)
- **PROFILE-8. In combat.** On Default, on a target dummy, in combat: `/pfe profile Test` → `Can't
  switch profiles in combat.`, and `/pfe profile current` still reads `Default`. `/pfe profile use
  Test` → the same refusal. Leave combat, `/pfe profile Test` → it switches. Result: pass (owner-marked 2026-10-10)
- **PROFILE-9. Sub-verbs refuse bad names.** `/pfe profile new Healer`; `/pfe set castbar.width 222`;
  `/pfe profile Default`; `/pfe profile new Healer` → one *already exists* line, and Healer still has
  width 222 (`/pfe profile Healer`, then `/pfe get castbar.width`). `/pfe profile copy Nope` and
  `/pfe profile copy <current>` → one refusal line each, with no Lua error frame.
  `/pfe profile delete Nope` → refused, with no *Deleted* line. Result: pass (owner-marked 2026-10-10)
- **PROFILE-10. Reset all settings.** With a second profile on the list, change some settings and
  press General's *Reset all settings* → a popup reading, verbatim, *"Reset this profile to the addon's
  defaults? Everything you have configured or added in it is discarded — your other profiles are not
  affected."* → **Yes** → the settings are back at their defaults, you are still on the same profile,
  and the profile list is unchanged. The button's tooltip names *"the same thing Profiles -> Reset
  Profile does"*, with a plain `->` for the arrow. `/pfe resetall` does the same act. Result: pass (owner-marked 2026-10-10)
- **PROFILE-11. Reset all settings refuses in combat (options-ui-§2, LibKa0s v1.130.0).** Change Master opacity,
  press General's *Reset all settings* and leave the popup open. Pull a training dummy, then press **Yes**
  while in combat → one gray *settings are locked during combat* line and no *All settings reset to
  defaults* line, and Master opacity keeps your value. Leave combat, press *Reset all settings* again →
  the popup opens, and **Yes** now resets. `/debug` on shows one `Cfg` line, *defaults all refused (in
  combat)*. Result: pass (owner-marked 2026-12-10)

## Enable, disable and stand-down

- **STATE-1. Disable and enable.** `/pfe disable` → `enabled = false` in the same gold/white shape
  `/pfe set` prints, everything the addon draws goes, and the General page's *Enable Party Frame
  Enhanced* unticks if open. While disabled: `/pfe` still opens the panel, `/pfe help` still lists
  `enable`, `/pfe version` still answers, and `/pfe list`, `/pfe get` and `/pfe set` still read and
  repair settings. `/pfe enable` → `enabled = true` and it all comes back. *Failure:* any of those going
  quiet; the switch would only go one way (slash-commands-§2). Result: pass (owner-marked 2026-10-10)
- **STATE-2. Feature verbs refuse while disabled.** While disabled, `/pfe unlock`, `/pfe lock` and
  `/pfe resetposition` each answer on one tagged line naming `/pfe enable`, and nothing moves: no
  stand-in appears, no stack jumps back to its default position. *Failure:* a second line, a lecture
  about the state, or a verb that prints the refusal and then acts anyway. Result: pass (owner-marked 2026-10-10)
- **STATE-3. The stand-down is total.** While disabled, `/pfe debug on`, then enter and leave combat,
  join and leave a party, and switch target → no `[Cast]`, `[Target]`, `[Pet]`, `[Party]` or `[Secure]`
  line, because nothing is registered to produce one. *Failure:* any line at all: the addon stopped
  reacting rather than stopping watching, and it still pays the dispatch on every event. Result: pass (owner-marked 2026-10-10)
- **STATE-4. The launcher and Lock frame while disabled.** While disabled, left-click the minimap
  button → the settings panel opens, as it does while running, and nothing unlocks. Right-click it →
  the options menu with *Enabled* unticked and live, and *Locked (enable the addon first)* grayed;
  clicking the grayed entry does nothing. On the General page, untick *Lock frame* → one tagged line
  (*Ka0s Party Frame Enhanced is disabled — enable it with /pfe enable*), and the box snaps back to
  ticked. *Failure:* a menu entry that unlocks (it would write the stored tree of an addon the player
  switched off), a left click that refuses, or a gray *cannot unlock* line from the checkbox, which is
  a second wording of the one refusal (slash-commands-§7). Result: pass (owner-marked 2026-10-10)
- **STATE-5. Enable comes back from current settings.** While disabled, `/pfe set castbar.enabled
  false`, then `/pfe enable` → everything else comes back and the cast bars stay off. `/reload` → the
  same. `/pfe set castbar.enabled true` afterwards. *Failure:* the addon standing up into the state it
  had when it went down. Result: pass (owner-marked 2026-10-10)
- **STATE-6. Target and pet frames through a stand-down.** In a party with a pet out and a member
  targeting something, `/pfe disable` out of combat, then `/pfe enable` → the target and pet frames
  return. Then enter combat, `/pfe disable` (the panel refuses every write in combat, so the command is
  the route), and leave combat → no `ADDON_ACTION_BLOCKED` on the debug console, and the frames are
  gone. `/pfe enable` out of combat → they return. *Failure:* a blocked-action line (the state driver
  was touched under lockdown), or frames that stay gone after the re-enable. Result: pass (owner-marked 2026-10-10)
- **STATE-7. Edit Mode through a stand-down.** In a party, `/pfe disable` and `/pfe debug on`, then
  open and close Edit Mode, switching the party frames between raid-style and classic so a resolve has
  something to report → no `[Provider]` line. `/pfe enable` and do the same again → the resolve burst
  runs and a `[Provider]` line names the frames. *Failure:* a resolve line while disabled (the
  `EditMode.Exit` callback survived the stand-down), or none after the re-enable. Result: pass (owner-marked 2026-10-10)
- **STATE-8. Fade frames and holders through a stand-down in combat.** In a party, enter combat, then
  `/pfe disable`. Still in combat,
  `/run print(PartyFrameEnhanced_Fade_party1:IsShown(), PartyFrameEnhanced_castbar_Holder:IsShown())`
  → `true true` (the hide waits for the lockdown to lift). Leave combat and run it again →
  `false false`. `/pfe enable` → `true true`, and the elements come back where they were. *Failure:*
  `ADDON_ACTION_BLOCKED` on the debug console, frames still shown after combat, or frames still hidden
  after the re-enable. Result: pass (owner-marked 2026-10-10)
- **STATE-9. Disable while unlocked.** `/pfe unlock`, then `/pfe disable` → *Locked — the addon was
  disabled*, and no placeholder or stand-in is left on screen. `/pfe enable` afterwards. Result: pass (owner-marked 2026-10-10)

## Preview, placement and status

- **PREV-1. Unlock and lock.** `/pfe unlock` → `Elements unlocked — drag them into place`, the General
  page's *Lock frame* unticks if open, and every enabled element shows placeholder content: a cast bar
  drawn full (its whole size shows), a target frame at 65% with a skull, and a pet frame at 80%.
  `/pfe lock` → `Elements locked`, all of it goes, and live data returns. Unticking *Lock frame* on General
  starts the same preview. *Failure:* a placeholder left behind after locking (preview-mode MUST).
  Result: pass (owner-marked 2026-10-10)
- **PREV-2. Preview in a party.** In a party, `/pfe unlock` → placeholders on every element at the real
  party frames, with no stand-in and no plate; `/pfe lock` → gone. Result: pass (owner-marked 2026-10-10)
- **PREV-3. Free placement drags.** Set Cast Bars → Size and position → *Anchor mode* to *Free
  placement* and unlock → a translucent plate labeled *Cast bars* appears over the stack. Drag it,
  lock, `/reload` → the stack is where you left it. General → *Reset position* (or
  `/pfe resetposition`) → back to its default. Result: pass (owner-marked 2026-10-10)
- **PREV-4. Status, a console report (amended at AD-79-PFE; debug-logging-§15).** With the debug
  console closed and logging off (`/pfe debug off`), `/pfe status` → the console opens on its own and
  shows a `[Status] /pfe status` header, then the frame system in use, each unit with *frame* or a
  dash, each feature's state, and a *Note:* line when something is switched off (set *General
  visibility* to *Never* and run it again). Chat gets exactly **one** line, *status: N lines written to
  the debug console. Use Copy to share it.*, and none of the report. The console's Debug toggle still
  reads OFF. **Copy** → the report pastes as plain words. *Failure:* the report in chat, a second chat
  line, an empty console with logging off, or logging turned on by the report. Result: (owed, AD-79-PFE)
- **PREV-5. Party-only.** Solo: nothing shows, attached or free placement, and the `/pfe status` report ends with
  *not in a party — nothing shows until you join one (try /pfe unlock)*. Join a party → everything
  shows. Convert to a raid → it all goes again. Result: pass (owner-marked 2026-10-10)
- **PREV-6. Stand-in, EllesmereUI.** Solo, EllesmereUI loaded, *Frame system* Automatic, `/pfe debug
  on`: `/pfe unlock` → one stand-in party frame where EllesmereUI's first party frame sits, at its
  size, with a flat class-colored bar and a gray *(test)* after the sample name (PREV-12). It draws beneath what
  attaches to it, so the cast bar's spell icon shows whole. Party1's cast bar, target frame (skull) and
  pet frame attach to it, and the Size and position offsets move them. Drag it → they follow. The console
  logs a `[Preview]` line naming where the size came from: `settings` (your EllesmereUI party frame
  width and height). *Failure:* a stand-in of a different size from your EllesmereUI party frames, or
  `frame` or `fallback` in the `[Preview]` line (EllesmereUI's settings could not be read). Result: pass (owner-marked 2026-10-10)
- **PREV-7. Stand-in, Blizzard raid-style.** Blizzard frames with Edit Mode raid-style party frames
  on → the same as PREV-6 in the raid-bar look. If the stand-in came up at screen center, note whether
  the 72 × 36 fallback matched. Result: pass (owner-marked 2026-10-10)
- **PREV-8. Stand-in, Blizzard classic.** Raid-style off → the same as PREV-6 with a portrait, a green
  health bar and a mana bar. If the stand-in came up at screen center, note whether the 120 × 53
  fallback matched. Result: pass (owner-marked 2026-10-10)
- **PREV-9. Live switch.** With the stand-in up, the `/pfe status` report reads *unlocked (stand-in)*. Join a
  party → the stand-in goes, the placeholders move to the real frames, and the report reads
  *unlocked (your party frames)*. Leave → the stand-in comes back. Result: pass (owner-marked 2026-10-10)
- **PREV-10. The cast states in the preview (TS-1, docs/test-sim/2026-12-09/).** Retail. In a party of
  five, or solo with Cast Bars → Size and position → *Anchor mode* on *Free placement*, `/pfe unlock` →
  each cast bar shows one state, drawn full: party1 a plain cast (*Preview cast*, `1.2`, the Flash Heal
  icon), party2 *Preview channel* in the channel color, party3 *Preview cast with a long spell name* in the
  can't-be-interrupted color with the shield, cut with an ellipsis before its `1.2` (TS-1,
  docs/test-sim/2026-12-30/; at the default width and font size), party4 the client's
  interrupted word in the interrupted color with no time and no fade, and your own bar *Preview empower* in the empowered color. On the Cast Bars page, change *Channel
  color*, *Empowered color*, *Can't be interrupted color* and *Interrupted color* in turn → each repaints
  its own bar at once; untick *Show shield* → party3's shield goes. `/pfe lock` → every bar goes. Zero Lua
  errors. *Failure:* every bar the same plain cast, a color change that waits for a live cast, a long
  name running under the time or past the bar, or a held bar that fades away while unlocked. Result:
- **PREV-11. The target reactions and the sample name in the preview (TS-2 and TS-3,
  docs/test-sim/2026-12-09/).** Retail. As PREV-10 (a party of five, or solo in free placement), with
  Target Frames → *Color NPCs by reaction* on and *Use class color* on, `/pfe unlock` → the target
  placeholders read hostile red (party1 and your own), neutral yellow (party2), friendly green (party3),
  and party4 in the Hunter's pale class green, labeled with the collection's sample hunter's name alone
  (one word, no realm) where the others read *Preview target*, party3's *Preview target with a long name*,
  cut with an ellipsis before its percent (TS-2, docs/test-sim/2026-12-30/; at the default width and font
  size). Change *Hostile
  color*, *Neutral color* and *Friendly color* in turn → each repaints its own placeholders at once. Untick
  *Color NPCs by reaction* → every placeholder takes the bar fill in your class color, and party4 stays
  Hunter green. *Failure:* every placeholder red with reaction on, a swatch that changes nothing while
  unlocked, a long name running under the percent or past the bar, or a realm after party4's name. Result:
- **PREV-12. The stand-in never shows your real name (RV-PFE, LibKa0s#138).** Retail, solo. `/pfe unlock`
  on each *Frame system* look (EllesmereUI, Blizzard raid-style, Blizzard classic) → the stand-in party
  frame's name line reads the collection's sample name for you (one word, no realm, the same name Ka0s
  test modes use for "you" in every addon), then the gray *(test)* mark. The bar keeps **your own class
  color**, and on the classic look the portrait is still your own character. Party1's cast bar, target
  and pet frames still attach to it, and a click on the target frame still targets as before (nothing
  secure moved). `/pfe lock` → it goes. *Failure:* your character's name or realm anywhere on the
  stand-in, or a class color that is not yours. Result: pass (owner-marked 2026-12-16)
- **PREV-13. Your row on the player frame in the solo preview (TS-2, docs/test-sim/2026-12-14/).** Retail,
  solo, Edit Mode's *Use Raid-Style Party Frames* off and EllesmereUI's raid frames not loaded (or General
  → *Frame system* on *Blizzard*), General → All elements → *Include my own row* ticked, and every
  feature's *Anchor mode* on *Attached*. `/pfe unlock` → your cast bar, target frame and pet frame
  placeholders sit beside your own player frame, as UNIT-12 places them in a party, while party1's sit
  beside the stand-in. Untick *Include my own row* → your placeholders go; tick it → they return. Turn
  *Use Raid-Style Party Frames* on → your placeholders go (the raid-style look has no player frame solo);
  turn it off again. `/pfe lock` → every placeholder goes. **Record** whether your target placeholder
  covers Blizzard's own target frame. *Failure:* your placeholders nowhere or at the screen's center while
  included on the classic look, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **PREV-14. A stack's settings mark and right-click (PFE-39).** Retail, then WoW Forever. Cast Bars, Target
  Frames and Pet Frames → Size and position → *Anchor mode* on *Free placement*, then `/pfe unlock` → a small gray
  gear sits just right of each stack's name. Point at it → it lights up and a tooltip above it says *Open settings*.
  Click the gear, right-click the gear, right-click the name and right-click the plate where it shows (a wide
  *Spacing* leaves room) → each opens that feature's own page. Drag from the gear → the stack moves. Click and
  right-click a target frame in the stack → no page opens. Pick another skin → the gear takes its color with no
  reload. `/pfe lock` → the gears go with the names. *Failure:* no gear, a gear over the name, the landing page or
  another feature's page, or a Lua error. Result: pass (the owner's word, 2027-01-01)

## Cast bars

- **CAST-1. Attached over each frame.** On a fresh profile, in a party, watch a healer cast → a bar
  appears across the top of that member's own party frame, as wide as the frame, with the spell's icon
  at the left, its name, and seconds counting down at the right. It fills left to right and hides when
  the cast lands. *Failure:* a bar on the wrong member (the unit → frame map is wrong), or a bar that
  never hides. Result: pass (owner-marked 2026-10-10)
- **CAST-2. Your own row.** Raid-style or EllesmereUI (self shown): cast something → your bar appears
  over your own frame. Classic layout: no player bar (the layout never shows you); switch Cast Bars →
  Size and position → *Anchor mode* to *Free placement* and cast again → your bar appears in the stack.
  Result: pass (owner-marked 2026-10-10)
- **CAST-3. Channels drain.** Watch a channel (Penance, Mind Flay on a dummy) → the bar starts full and
  drains. Result: pass (owner-marked 2026-10-10)
- **CAST-4. Interrupt.** Interrupt a party member's cast, or have a mob interrupt one → the bar turns
  the interrupted color, shows the client's own word for *Interrupted*, holds about half a second, then
  fades. Result: pass (owner-marked 2026-10-10)
- **CAST-5. Can't be interrupted.** A cast flagged uninterruptible shows the gray fill and the shield
  icon. In a dungeon, in combat, zero Lua errors throughout (the flag is secret there). *Failure:* an
  error mentioning `secret` or `compare` from `CastBars.lua`. Result: pass (owner-marked 2026-10-10)
- **CAST-6. Frame-system switch.** With EllesmereUI loaded, set General → *Frame system* to *Blizzard*
  while EllesmereUI hides Blizzard's frames → the bars disappear (no Blizzard frames on screen). Back
  to *Automatic* → they return under EllesmereUI's frames. Result: pass (owner-marked 2026-10-10)
- **CAST-7. Settings.** Cast Bars page → five tabs (General, Size and position, Bar, Text, Icon).
  Change *Normal cast color*, *Height (px)* and *Font size* → live bars restyle at once. Turn *Enable cast bars*
  off → no bar appears on the next cast. Result: pass (owner, 2026-10-24)
- **CAST-8. A profile switch from preview (R6-PF1).** `/console scriptErrors 1`. Make two profiles,
  `A` on Ka0s Default and `B` on another skin (Glass), both past the first-run skin picker. On `A`,
  `/pfe unlock` → the preview cast bars show. `/pfe profile B` → the bars repaint in B's skin and B's
  lock with zero Lua errors. *Failure:* an error raised in `CastBars.lua` (`attempt to index local
  'u'`). Then `/pfe lock`, `/pfe profile A`, `/pfe unlock`, `/pfe profile B`, `/pfe unlock`, and
  switch back and forth between the two unlocked profiles a few times → still zero Lua errors, and
  the preview casts keep their fill color. Run it once solo and once in a party. Result: owner reported pass (2026-12-25)
- **CAST-9. The preview shows your class (FB-PFE-01; Ka0sAddonsCommonTasks S-P1; amended for TS-1 and
  TS-2 of docs/test-sim/2026-12-09/).** Out of a party, `/pfe unlock`. Cast Bars → Bar → Fill: tick *Use
  class color for fill* → the plain-cast preview bar (party1, the one the stand-in carries) draws your
  class color, not the normal cast color, with *Use the skin's color* ticked and unticked; the state bars
  (PREV-10) keep their state colors, which do not follow the class. Cast Bars → Text: tick its *Use class
  color* → the preview's spell name and time draw your class color, ticked or unticked skin box alike.
  Target Frames with *Color by reaction* off and *Use class color* on → the preview target bars draw your
  class color (party4's player target its own, PREV-11); with reaction on → party1's target the hostile
  color. Pet Frames with *Use
  class color* on → the preview pet bars draw your class color. *Failure:* the orange cast color or
  the white font color on any preview bar. Result: pass (owner-marked 2026-12-10)
- **CAST-10. A roster change repaints the text (FB-PFE-01; Ka0sAddonsCommonTasks S-P2).** In a party,
  Cast Bars → Text → *Use class color* on, *Use the skin's color* off. A member of one class casts →
  their spell name is in their class color. Have that member leave and another class join (or two
  members swap slots) → the next cast's text is in the new member's class color, with no /reload and
  no settings change. Result: owner reported pass (2026-12-25)
- **CAST-11. Empowered stage marks (PFE-4, issue #4).** Retail, an Evoker in a party (yours or a
  member's). Cast Bars → Bar → *Fill* ends *Show spark* · *Show empower stages* (ticked in a new
  profile). Charge Fire Breath or Dream Breath → the bar fills in the Empowered color with a thin light
  mark at the end of each stage (three for a three-stage spell, four with Font of Magic), and no mark at
  the bar's right end. Resize the bar (Cast Bars → Size and position → *Height (px)*, or untick *Match
  party frame width* and change *Width (px)*) → the marks stay on the stage boundaries. Untick *Show
  empower stages* mid-charge → the marks go at once; tick it → they come back. Repeat in a dungeon, in
  combat, with `/pfe debug on`: zero Lua errors (no `secret` or `compare` error from `CastBars.lua`).
  **Record which you see in combat:** the marks, or none plus one `[Cast] empower stages are secret`
  console line (the client hides the stage shares there; the bar is right to draw nothing). Switch skin
  (`/pfe skin`, pick Glass) → the marks redraw in the new skin's HUD text color. *Failure:* marks at the
  wrong places (all bunched at the left: the raw shares rather than their sum), a mark at the bar's end,
  marks left on a plain cast or channel after the empowered one ends, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **CAST-12. The preview's empowered cast shows its stages (PFE-4).** Retail, solo. Cast Bars → Size and
  position → *Anchor mode* → *Free placement*, then `/pfe unlock` → your own bar shows *Preview empower*
  with three marks (at about 30%, 55% and 80% of the bar), and no other bar has marks. Untick *Show
  empower stages* → they go. `/pfe lock`, and set the anchor mode back. *Failure:* marks on a cast,
  channel or interrupt placeholder, or none on the empower. Result: pass (owner-marked 2026-12-16)
- **CAST-13. The cast's target on the bar (PFE-6, issue #6).** Retail, in a party with a healer.
  Cast Bars → Text → *Shown text* reads *Show spell name* · *Show cast target* · *Show time left*, with
  *Show cast target* unticked in a new profile. Tick it. Have the healer cast a heal on the tank → the
  bar reads *Flash Heal » Tank* (the spell, a » and the tank's name), the name in the tank's class
  color. A cast with no target (a hearthstone, a mount) shows the spell's name
  alone, with no ». Untick *Show spell name* → the next cast shows *» Tank* alone. Untick *Show cast
  target* → the next cast shows the name alone again. Repeat in a dungeon, in combat, with `/pfe debug
  on`: zero Lua errors (no `secret` or `compare` error from `CastBars.lua` or `Compat.lua`).
  **Record which you see in combat:** the target in its class color, the target in white (the client
  hides its class there), or no target at all (the client answers nothing for a party member; the
  bar is right to draw the name alone). *Failure:* a target on the wrong member's bar, a box or a
  missing glyph where the » should be, a » with nothing after it, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **CAST-14. The preview shows a sample target (PFE-6).** Retail. Solo, Cast Bars → Size and position →
  *Anchor mode* → *Free placement*, then `/pfe unlock`, and tick Cast Bars → Text → *Show cast target* →
  each cast and channel placeholder reads its label, a », and the same sample name (in the sample's
  class color), except party3's, whose long spell name (TS-1, docs/test-sim/2026-12-30/) is cut with an
  ellipsis at the default width and may hide the target; the interrupted bar reads *Interrupted*
  alone. Untick it → the labels alone. `/pfe lock`, and set the anchor mode back. *Failure:* your own name as the target, or a target on the
  interrupted bar. Result:
- **CAST-15. How long an ended cast stays up (ST-02, docs/settings/2026-12-30/).** Cast Bars → **General**
  shows *Interrupt hold duration (seconds)* at 0.5 on a line of its own, then *Fade out when a cast ends*
  beside *Cast fade duration (seconds)* at 0.3. Set the hold to 2 and interrupt a party member's cast (your
  own will do, with *Include my own row* on) → the *Interrupted* bar stays about 2 seconds, then fades.
  Set *Cast fade duration* to 1 and let a cast finish → the bar takes about a second to fade out. Untick
  *Fade out when a cast ends* → *Cast fade duration* grays out and the next bar goes at once. Set the hold
  to 0 → an interrupted bar goes at once. Page **Defaults** → 0.5, on and 0.3 again. *Failure:* a bar that
  keeps the old time, one that never goes, or the slider live while the fade is off. Result: pass (the owner's word, 2027-01-01)

## Target and pet frames

- **UNIT-1. Target frame beside each member.** A party member targets a mob → a small frame appears to
  the right of their party frame with the mob's name, a red health bar (hostile) and its health
  percent. They clear target → it disappears. *Failure:* the frame beside the wrong member, or one
  that stays after they clear target. Result: pass (owner-marked 2026-10-10)
- **UNIT-2. Health moves.** The member's target takes damage → the bar and percent drop within a
  fraction of a second (the 0.2 s refresh), in combat, with zero Lua errors in a dungeon. *Failure:* an
  error naming `secret`, `compare` or `index` from `TargetFrames.lua` or `UnitButtons.lua`. Result: pass (owner-marked 2026-10-10)
- **UNIT-3. A new member's target.** Invite someone who is already targeting a friendly NPC → their
  target frame shows the NPC's name in green within a fraction of a second, with no need for them to
  retarget. *Failure:* a red frame with no name that stays until they change target. Result: pass (owner-marked 2026-10-10)
- **UNIT-4. A pet appears.** A hunter or warlock in the party → a small frame to the right of their
  party frame, under their target frame, with the pet's name and health. They dismiss it → the frame
  disappears. Summon another → it shows the new pet. Result: pass (owner-marked 2026-10-10)
- **UNIT-5. Your own pet.** On a pet class with your own row included, raid-style or EllesmereUI →
  your pet's frame sits to the right of your party frame, under your target frame. Result: pass (owner-marked 2026-10-10)
- **UNIT-6. Colors.** A friendly NPC target → green; a neutral one → yellow. Tick *Use class color* on
  Target Frames → Bar and have a member target a player → the player's class color. Tick *Use class
  color* on Pet Frames → Bar → a hunter's pet takes hunter green, a warlock's warlock purple. Result: pass (owner-marked 2026-10-10)
- **UNIT-7. Raid markers.** Mark a member's target with a skull → the skull appears on that target
  frame. Mark a member's pet → the skull appears on that pet frame; clear it → it goes. Result: pass (owner-marked 2026-10-10)
- **UNIT-8. Marker placement.** `/pfe unlock` (the preview shows a skull on every target frame).
  Target Frames → Marker: set *Bar anchor point* to *Right* → the skull's center moves to the bar's right
  end; drag *X offset (px)* and *Y offset (px)* → it follows, live. Untick *Show raid marker* → the skull goes
  and the three placement controls gray out. Repeat on Pet Frames → Marker. *Failure:* the skull stays
  put until `/reload`. Result: pass (owner-marked 2026-10-10)
- **UNIT-9. Marker over the border.** Target Frames → Bar → Border: tick *Show border* and pick a style (under Ka0s Default, whose border is None, your style draws), and mark a member's
  target → the skull draws on top of the border's edge. Repeat on Pet Frames. *Failure:* the border's
  line cuts across the skull. Result: Passed (owner, 2026-11-02)
- **UNIT-10. Health updates off.** General → All elements → Health updates: untick *Update health* →
  *Target health update interval* grays out, and so does Text → *Show health percent* on both Target Frames and Pet Frames.
  With a member targeting a mob, its bar sits full with no percent while the mob takes damage, and a
  pet's bar does the same while the pet takes damage. `/pfe debug on` shows no `[Target] health ticker
  started` line (one followed at once by `health ticker stopped` is the unresolved-target repaint, and
  is expected). Tick it back → the real health and percent return at once on both. With a target up,
  drag *Target health update interval* to 1 → the bar updates about once a second straight away, with no need to
  retarget. Untick *Update health* and tick Target Frames → Text → *Show target of target* → the interval
  is live again, and the line follows its pace. Result:
- **UNIT-11. Click to target.** Click a target frame → you target that unit, in combat too. Click a pet
  frame → you target the pet. Out of combat, untick *Click to target* on Target Frames → clicks pass
  through; tick it back → clicks target again (toggling it in combat, through `/pfe set`, is
  COMBAT-7). Result: pass (owner-marked 2026-10-10)
- **UNIT-12. Your own row on Blizzard's classic party frames (PFE-8, issue #8).** Retail, in a party,
  Edit Mode's *Use Raid-Style Party Frames* off, General → All elements → *Include my own row* ticked,
  and every feature's *Anchor mode* on *Attached*. Target a mob, cast a spell with a cast time and, on a
  pet class, have your pet out → your cast bar, target frame and pet frame sit beside your own player
  frame (top left by default), as each member's sit beside their party frame, and draw over the player
  frame's art, not under it. **Record** whether your target frame or pet frame covers Blizzard's own
  target frame (to the right of the player frame), and if so the side and offsets that clear it. Click
  your target frame → you target the mob. Open Edit Mode, move the player frame and close it → your
  elements move with it at once. Untick *Include my own row* → your elements go; tick it → they come
  back. If a vehicle is at hand, get in → they stay on the player frame. Turn *Use Raid-Style Party
  Frames* on → they move to your raid-style frame. *Failure:* your elements in free placement or missing
  while included, elements under the player frame, elements left where the player frame was before the
  move, an `ADDON_ACTION_BLOCKED` naming PartyFrameEnhanced, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **UNIT-13. Retired (PFE-7b).** Harmful auras on a target frame, out of combat. The owner removed the
  target frames' auras (ruling 2026-12-14); UNIT-18 checks that they are gone. Not run.
- **UNIT-14. Retired (PFE-7b).** Auras in combat. Removed with the auras. Not run.
- **UNIT-15. Retired (PFE-7b).** Only dispellable by me. Removed with the auras. Not run.
- **UNIT-16. Target of target.** Target Frames → Text: tick *Show target of target*. A member targets a
  mob that is attacking someone → a line *» Name* appears under that member's target frame, in the
  victim's class color when it is a player, and follows the mob's target as it changes, in combat
  too. *Target of target position* → *Above the bar* → the line moves above. **Record** whether the
  line under the bar is covered by an attached pet frame (pet frames sit under the target frames by
  default). Untick → the line goes. *Failure:* a stale name, a name on the wrong frame, or a Lua error.
  Result: pass (owner-marked 2026-12-16)
- **UNIT-17. Target of target in the preview.** Retail. `/pfe unlock` with *Show target of target* ticked →
  every target placeholder shows a *» Name* line with a sample character's name, and no aura icon
  beside it. Untick → the line goes. `/pfe lock`. (Rewritten by PFE-7b: the sample auras are gone.)
  Result: pass (owner-marked 2026-12-16)
- **UNIT-18. No target auras after the branch build (PFE-7b).** On the client that ran the 2026-12-13
  issue batch with *Show harmful auras* ticked (Target Frames → Auras), load this build → no aura icon
  beside any target frame, in or out of combat, and Target Frames has five tabs, no Auras (PANEL-9);
  pick *Party 2* under *Style for* → Bar, Text, Marker only. `/pfe set target.showAuras true` → the
  setting is not found. *Show target of target* still draws its line (UNIT-16). **Record** whether
  `PartyFrameEnhancedDB` still holds any `showAuras`, `auraDispellable`, `auraCount`, `auraSize` or
  `auraPoint` key after a `/reload` (the v8 migration deletes them; it should hold none). *Failure:* an
  aura icon, an Auras tab, a stored aura key, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **UNIT-19. The raid marker's own size (ST-03, docs/settings/2026-12-30/).** `/pfe unlock` (every target and pet
  placeholder shows a marker). Target Frames → **Marker** → *Marker size (px, 0 = bar height)* sits beside *Bar
  anchor point* and reads 0, and the marker is as tall as the bar. Set it to 32 → every target frame's marker
  grows at once around the same point; back to 0 → as tall as the bar again. Pick *Party 1* under *Style for* and
  set 48 → Party 1's marker alone grows (attached and solo, that is the stand-in's); *Same as others* → it goes
  back. Untick *Show raid marker* → the slider grays out with the rest. Repeat on Pet Frames. *Failure:* a marker
  that moves or stretches, a size that waits for a `/reload`, or one member's size on the others. Result: pass (the owner's word, 2027-01-01)

## Out-of-range fade

- **FADE-1. EllesmereUI.** In a party with EllesmereUI's party frames, walk away from a member until
  EllesmereUI dims their frame → that member's cast bar, target frame and pet frame dim to the same
  opacity at the same moment; walk back → all return together. Change EllesmereUI's own out-of-range
  alpha → ours follows it. `/pfe status` → *Range fade: copied from EllesmereUI*. *Failure:* our
  elements stay bright, or dim to a different opacity from the frame. Result: pass (owner-marked 2026-10-10)
- **FADE-2. Blizzard raid-style, in an instance.** Raid-style party frames with Blizzard's *fade out of
  range* on → the same as FADE-1, at 0.5. Repeat inside a dungeon, in combat, where range can be
  secret → still no Lua error, and the elements still dim. *Failure:* an error naming `secret` from
  `RangeFade.lua`, or elements that stop dimming in the instance only (the secret fallback did not
  take). Result: pass (owner-marked 2026-10-10)
- **FADE-3. Blizzard classic.** Raid-style off: the classic frames themselves never dim, but a member
  past about 40 yards has their elements at half opacity. `/pfe status` → *Range fade: own range check
  (classic frames)*. Result: pass (owner-marked 2026-10-10)
- **FADE-4. The mode, and preview.** General → All elements → *Out-of-range fade*: pick *Off* → every
  element at full opacity at once, out of range or not. Pick *Copy party frame* back → the far member
  dims again. `/pfe unlock` in a party with someone out of range → every placeholder at full opacity;
  lock → the fade returns. (Rewritten by PFE-13: the *Fade with party frames* checkbox became this
  dropdown.) Result: pass (owner-marked 2026-12-16)
- **FADE-5. Frame strata.** General → All elements → *Frame strata* on *Match party frames*: open a
  window that overlaps the party frames (the Group Finder, another addon's panel) → it covers the
  cast bars, target and pet frames just as it covers the party frames. A cast on an attached cast bar
  still draws over the party frame, not behind it. Pick *High* → the elements draw over that window.
  `/pfe set general.strata dialog` in combat → no error; the change lands as combat ends. *Failure:*
  elements over a window that covers the party frames, or a cast bar hidden behind its party frame. Result: pass (owner, 2026-10-23)
- **FADE-6. The mode row, its opacities and the old switch (PFE-13, issue #13).** Before updating,
  on a second profile untick *Fade with party frames*; update and `/reload`. That profile → General →
  All elements → *Out-of-range fade* reads *Off*; a profile that never unticked it reads *Copy party
  frame*, as a new profile does. The three rows under it, *Cast bar opacity*, *Target frame opacity*
  and *Pet frame opacity* (0.5 each), are dimmed on *Off* and *Copy party frame* and live on *Own range
  check*, and each tooltip ends *Needs Out-of-range fade set to Own range check.* `/pfe get
  general.rangeFade` → refused (not found). *Failure:* the unticked profile fading again, or a slider
  live on the other two modes. Result: pass (owner-marked 2026-12-16)
- **FADE-7. Own range check, per-feature opacity (PFE-13).** Retail, on a healer (Priest, Paladin,
  Shaman, Druid or Monk), in a party. *Out-of-range fade* → *Own range check*; *Cast bar opacity* 0.3,
  *Target frame opacity* 0.6, *Pet frame opacity* 0.2. Walk away from a member (who has a pet and a
  target) until your heal is out of range → their cast bar, target frame and pet frame dim to three
  different opacities within about half a second; walk back → all three return. The party frame's own
  fade is not copied: dim the party frames' own out-of-range alpha (EllesmereUI) and ours does not
  follow. `/pfe status` → *Range fade: own range check (your spells)*. `/pfe diagnostics` → a
  `fade own:` line with `setting=own`, your heal's spell id after `friendly=`, your resurrect's after
  `rez=`, and `ticking=true`. *Failure:* all three at one opacity, a delay of seconds, or no dimming.
  Result: pass (owner-marked 2026-12-16)
- **FADE-8. Own range check, short reach (PFE-13).** An Evoker (Living Flame, ~25 yards; 30
  talented) or a Rogue with Shadowstep, in a party, on *Own range check*: stand at about 35 yards
  from a member → their elements are dimmed although the party frame (which fades at ~40 yards) is
  not. *Failure:* the elements stay bright until 40 yards. Result: pass (owner-marked 2026-12-16)
- **FADE-9. Own range check, a dead member and combat (PFE-13).** On a class with a resurrect,
  *Own range check*: a dead member's elements dim by your resurrect's range (stand near the corpse
  while their ghost runs off → the elements stay bright). Then in a dungeon, in combat, with `/pfe
  debug on`: members going in and out of range dim and return, and there is zero Lua error (no
  `secret` or `compare` error from `RangeFade.lua` or `Compat.lua`). **Record** whether the elements
  still dim in combat (if they stop, the client answers a secret the fallback cannot read). *Failure:*
  a Lua error, or a dead member measured by the ghost's position. Result: pass (owner-marked 2026-12-16)
- **FADE-10. Own range check, a class with no spell (PFE-13).** A Warrior, Hunter, Mage or Demon
  Hunter, *Own range check*: a member past about 40 yards has their elements at the three opacities;
  `/pfe diagnostics` → `friendly=nil` and `ticking=false` (the range event alone drives it). Classic
  party frames (raid-style off) behave the same. *Failure:* no dimming, or `ticking=true`. Result: pass (owner-marked 2026-12-16)
- **FADE-11. Own range check in the preview (TS-1, docs/test-sim/2026-12-14/).** Retail. Solo with Cast
  Bars, Target Frames and Pet Frames → Size and position → *Anchor mode* on *Free placement* (or in a party
  of five), General → All elements → *Out-of-range fade* → *Own range check*, *Cast bar opacity* 0.3,
  *Target frame opacity* 0.6, *Pet frame opacity* 0.2. `/pfe unlock` → party4's cast bar, target frame and
  pet frame placeholders read three different opacities, and every other placeholder is at full. Drag
  *Cast bar opacity* → party4's cast bar follows at once. *Out-of-range fade* → *Copy party frame*, then
  *Off* → party4's three placeholders are back at full each time. Back on *Own range check*, `/pfe lock`,
  and set the anchor modes back. Zero Lua errors. *Failure:* party4 at full under *Own range check*, a
  slider that waits for a re-lock, another unit dimmed, or party4 dimmed under *Copy party frame* or
  *Off*. Result: pass (owner-marked 2026-12-16)

## Frame layering

- **LAYER-1. The plate sits under its bars.** Solo (the stand-in is up), set Target Frames → Size and
  position → *Anchor mode* to *Free placement*, tick *Click to target*, and `/pfe unlock` → the
  translucent blue plate shows *behind* the target bars, between and around them, never tinting the
  bars themselves. Drag a bar or the *Target frames* caption → the whole stack moves. Pick General →
  *Frame strata* *High*, then *Low* → the plate stays under the bars on both. In a party, unlocked with
  free placement, left-click a target frame → it still targets that unit. *Failure:* a blue tint over
  the bars, a stack that will not drag, or a click on a target frame that does nothing while
  unlocked. Result: pass (owner, 2026-10-24)
- **LAYER-2. Texts and marks over the border.** On the Bar tab's Border section of Cast Bars, Target Frames and Pet Frames
  tick *Show border*, pick a style and raise its size to 12 → the name and time texts, the cast bar's spark and shield
  (an uninterruptible cast), and the raid marker on a target or pet frame all draw *over* the border's
  edge, none cut by it. Untick *Show border* → the border goes and every text, spark and marker still
  shows. *Failure:* a border edge drawn across a text, the spark or the shield, or text that vanishes
  with the border off. Result: Passed (owner, 2026-11-02)
- **LAYER-3. The stand-in's strata.** Solo, `/pfe unlock` on each frame system (EllesmereUI, Blizzard
  raid-style, Blizzard classic), then `/dump PartyFrameEnhancedStandIn:GetFrameStrata()` → the same
  strata as the imitated frame system's party frames (`/fstack` over a real party frame in a party), LOW
  where they cannot be read. Party1's cast bar still draws over the stand-in, its icon whole. *Failure:*
  the stand-in on a strata the real party frames are not on, or a cast bar hidden behind it. Result: pass (owner, 2026-10-24)
- **LAYER-4. The strata tooltip.** Hover General → All elements → *Frame strata* → the tooltip keeps its
  first sentences about the cast bars, target frames and pet frames, then explains the layers once and
  says Dialog and above also cover confirmation dialogs, this addon's debug console and the Settings
  window. The choices and the default (*Match party frames*) are unchanged. Result: pass (owner, 2026-10-24)
- **LAYER-5. The strata tooltip ends with its default (SR-1, docs/settings/2026-12-31-2/).** On Retail and on WoW
  Forever, hover General → All elements → *Frame strata* → *Default: Match party frames.* is the last sentence, after
  the ones that explain the layers. The value shown is what it was before the update. *Failure:* the default in the
  middle of the tooltip, said twice or missing. Result: pass (the owner's word, 2027-01-01)

## Window fade

The fade (LibKa0s#98, standard v2.133.0): this addon's one display of its own, preview's stand-in party frame,
and the library's windows it opens (the debug console, its Copy window, the perf step panel) fade in on show and
out on hide, on General → **Window**'s three settings. The cast bars, target frames and pet frames do not fade:
a cast bar keeps its own cast-end fade (Cast Bars → *Fade out*), and the target and pet frames are shown by the
game. Most checks are easier to see with *Fade-in duration (s)* and *Fade-out duration (s)* at 1.

- **WIN-1. General → Window.** `/pfe config` → **General** → the strip reads **Master controls**, **All
  elements**, **Window**, **Skin**. **Window** → *Fade windows and displays* (ticked), *Fade-in duration (s)* and
  *Fade-out duration (s)*, both sliders 0 to 1 in steps of 0.05 at 0.2. Untick the box → both sliders dim; tick
  it → they come back. Hover the page's *Defaults* button → its tooltip names Window; set both sliders to 0.5 and
  press *Defaults* → both are back at 0.2. *Failure:* the tab after Skin, a slider that does not dim, or the values
  left at 0.5. Result: pass (owner-marked 2026-12-16)
- **WIN-2. The stand-in fades in.** Solo (out of a party), *Fade-in duration (s)* 1 → `/pfe unlock` → the stand-in
  party frame appears from nothing over about a second; the placeholders pinned to it appear at once at their own
  opacity (they are not part of the stand-in, so they do not fade). *Failure:*
  the stand-in appears at once at full, or flickers. Result: pass (owner-marked 2026-12-16)
- **WIN-3. The stand-in fades out.** Solo and unlocked, *Fade-out duration (s)* 1 → `/pfe lock` → the stand-in
  fades away over about a second and is gone; the placeholders leave it at once. `/pfe status` while it fades →
  the stand-in reads as not shown. *Failure:* the stand-in vanishes at once, stays up, or comes back at full after
  it fades. Result: pass (owner-marked 2026-12-16)
- **WIN-4. A quick second toggle reverses the fade.** Solo and unlocked, both durations 1 → `/pfe lock`, and
  within half a second `/pfe unlock` → the stand-in turns round from the strength it had reached and fades back
  in; it never disappears. *Failure:* the stand-in disappears and reappears, jumps to full, or is left hidden.
  Result: pass (owner-marked 2026-12-16)
- **WIN-5. 0 s is no fade.** Both durations 0 → `/pfe unlock` and `/pfe lock` → the stand-in appears and goes at
  once, as before the fade. *Failure:* any ramp. Result: pass (owner-marked 2026-12-16)
- **WIN-6. The switch off.** Durations back at 1, untick *Fade windows and displays* → `/pfe unlock` and `/pfe
  lock` → the stand-in appears and goes at once; `/pfe debug` and its close x → the console opens and closes at
  once. Tick it again. *Failure:* any ramp while it is off. Result: pass (owner-marked 2026-12-16)
- **WIN-7. The library's windows follow the setting.** Both durations 1 → `/pfe debug` → the debug console fades
  in; its close x → it fades out. Open it, press **Copy** → the copy window fades in; close it → it fades out.
  `/pfe perf` → the step panel fades in; close it → it fades out. Open the console and press Escape → it closes
  at once (Escape never fades). *Failure:* a window that ignores the durations, or one left half-faded. Result: pass (owner-marked 2026-12-16)
- **WIN-8. Per profile.** Set *Fade-in duration (s)* to 1 on this profile; switch to the `Test` profile
  (PROFILE-2) → its Window tab reads its own values (0.2 by default) and `/pfe unlock` solo fades the stand-in in
  at that speed. Switch back → 1 again, with no `/reload`. *Failure:* the setting shared across profiles, or a
  switch that needs a reload. Result: pass (owner-marked 2026-12-16)
- **WIN-9. Combat while the stand-in fades (TS-2, docs/test-sim/2026-12-16/).** Retail. Solo, *Fade-out duration
  (s)* 1 → `/pfe unlock`, let the stand-in finish fading in → pull a target dummy → chat reads *Locked — combat
  started*, the stand-in fades away within about a second and is gone, and no placeholder stays on screen. Leave
  combat, *Fade-in duration (s)* 1 → `/pfe unlock` and pull a dummy half way through the fade-in → the same. No
  `ADDON_ACTION_BLOCKED` either time. *Failure:* the stand-in left up or half-faded in the fight, a placeholder
  left on it, or a blocked-action or Lua error. Result: pass (owner-marked 2026-12-17)
- **WIN-10. A join or a leave while the stand-in fades (TS-3, docs/test-sim/2026-12-16/).** Retail. Both
  durations 1, solo → `/pfe unlock`, and while the stand-in is still fading in have someone invite you → the
  placeholders jump to the real party frames at once while the stand-in fades away. Leave the party → the stand-in
  fades back in and party1's placeholders move onto it at once. *Failure:* the placeholders waiting for the fade,
  the stand-in vanishing at once or left up beside the real frames, a flicker, or a Lua error. Result: pass (owner-marked 2026-12-17)
- **WIN-11. Tool window scale (RV-PF, LibKa0s#167).** Both clients. General → **Window** → a fourth row, *Tool window
  scale*, 0.5 to 2, at 1. Set it to 1.5 with the debug console open (`/pfe debug`) → the console grows around its own
  center. Open the copy window (the console's **Copy**), the performance panel (`/pfe perf`) and the skin picker
  (`/pfe skin`) → all are larger, and each opens where it did before. The bars and frames on the HUD do not change
  size. Fold the console → its title bar stays put. Set the row back to 1 → every open window returns to its size.
  *Failure:* a window that jumps, one that opens somewhere else or off screen, a HUD element that changes size, or a
  Lua error. Result: pass (owner-marked 2026-12-29)
- **WIN-12. A composed row's tooltip says its default (RV-PF, LibKa0s#168).** Both clients. Hover three rows the library
  composes: General → Master controls → *Master scale*, Cast Bars → Text → *Font size*, and General → Window →
  *Fade-in duration (s)*. Each tooltip gives the default once (*Default: 1.* and *Default: 0.2 seconds.* on the first
  and last), and before any *Needs ...* line. *Failure:* no default, the default twice, or a Lua error. Result: pass (owner-marked 2026-12-29)
- **WIN-13. Tool window scale names this addon's windows (R2-PF, LibKa0s#179).** Both clients. General → **Window** →
  hover *Tool window scale* → "Scales this addon's debug console, copy, performance and skin picker windows. Separate
  from Master scale.", then *Default: 1.* Open each: `/pfe debug`, the console's **Copy**, `/pfe perf` and `/pfe skin`.
  *Failure:* an export, simulator or icon window named, one of the four missing, or a Lua error. Result: pass (the owner's word, 2027-01-01)

## Minimap button and broker

- **LAUNCH-1. The button and its logo.** Log in → a round button on the minimap ring showing the Party
  Frame Enhanced logo, not a blank circle and not a Blizzard icon. Drag it around the ring, `/reload` →
  it stays where you left it. *Failure:* a blank button is the 128 `.tga` not loading; a button that
  jumps back to its old angle on reload is `minimapPos` not being written to the table LibDBIcon was
  handed. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-2. The status tooltip.** Hover → `Ka0s Party Frame Enhanced  v<the TOC version>`,
  `Enabled: Yes` (green), `Locked: Yes` (green), `Left-click: Open settings`, `Right-click: Options
  menu`, and no `Test mode` line (launcher-§1). `/pfe unlock` and hover → `Locked: No` (red), the same
  hints. `/pfe disable` and hover → still shown, `Enabled: No` (red), the same hints; `/pfe enable`
  and `/pfe lock` after. *Failure:* no tooltip while disabled, a title or hint drawn twice, or a
  `Test mode` line (anti-pattern #89). Result: pass (owner-marked 2026-10-10)
- **LAUNCH-3. Left-click opens the settings.** Left-click, locked and then unlocked → the settings
  panel opens on the landing page each time, and the lock does not move. *Failure:* a left click that
  unlocks, the retired rung (b) (launcher-§2, standard v2.67.0). Result: pass (owner-marked 2026-10-10)
- **LAUNCH-4. Right-click opens the options menu.** Right-click → the client's context menu titled
  *Ka0s Party Frame Enhanced*, with exactly two checkboxes, *Enabled* (ticked) and *Locked* (ticked),
  and no *Test mode* or *Show window* entry. Click *Locked* → the elements unlock exactly as
  `/pfe unlock` unlocks them (stand-in out of a party, placeholders in one), the General page's *Lock
  frame* unticks if open, and the menu closes; right-click again → *Locked* unticked; click it →
  locked. Click *Enabled* → the same `enabled = false` echo `/pfe disable` prints and the addon goes
  down; right-click and click *Enabled* → back up with `/pfe enable`'s echo. *Failure:* an entry whose
  effect or message differs from its slash verb's (a second copy of the handler, anti-pattern #81).
  Result: pass (owner-marked 2026-10-10)
- **LAUNCH-5. The broker plugin is the same object.** With Titan Panel, ElvUI data texts or Bazooka,
  add **PartyFrameEnhanced** to the bar → the same logo and label; left-click opens the settings, and
  right-click opens the same options menu. *Failure:* an empty value cell beside the icon means the
  object was registered as a `data source` rather than a `launcher`. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-6. The Minimap button row, both ways.** General → Master controls → untick **Minimap
  button** → the button disappears at once, not at the next reload. `/reload` → still gone. Tick it →
  back. (Right-click is the options menu, which carries no hide entry.) From the CLI, with the button
  visible: `/pfe get global.minimap.shown` → `global.minimap.shown = true`; `/pfe set
  global.minimap.shown false` → `global.minimap.shown = false`, and the button hides; `/reload` →
  still hidden, and the Master controls checkbox agrees. `/pfe get global.minimap.hide` → `Setting not
  found: global.minimap.hide`. After a logout the SavedVariables file's `minimap` table holds
  `["hide"] = true` and no `shown` key. *Failure:* the checkbox and the button disagreeing (a second
  copy of one state, launcher-§3, anti-pattern #81), a `shown` key in the file, or a button hidden
  before the upgrade coming back. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-7. The button is account-wide.** Hide the button, then switch to another profile with
  `/pfe profile Test` (or `/pfe profile Default` if you are on Test) → `Switched to profile '<name>'.`,
  and the button is still hidden. Log in on a different character → still hidden. *Failure:* the
  button coming back on either means the table is profile-scoped, which launcher-§3 forbids. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-8. It survives both resets.** With the button hidden, press *Reset all settings* → still
  hidden. Press General's **Defaults** → still hidden, while the other General rows go back to their
  defaults in the same press. Show it and repeat both → it stays shown. `/pfe reset
  global.minimap.shown` is the deliberate exception and does reset it. *Failure:* either reset moving
  the row in either direction; whether the button is on the minimap is a per-installation display
  preference, like its position, and no reset may touch it (launcher-§3). Result: pass (owner-marked 2026-10-10)

## Combat

- **COMBAT-1. The panel refuses in combat.** On a target dummy, in combat: `/pfe config` → the panel
  does not open, and chat shows the gray `cannot open settings during combat — Blizzard's
  category-switch is protected`. `/pfe` alone and a left-click on the minimap button → the same gray
  refusal. Repeat → the same refusal each time, with no queue. Leave combat → nothing opens by itself.
  Result: pass (owner-marked 2026-10-10)
- **COMBAT-2. The combat lock.** Open **General** and pull a dummy → the whole page, tab strip
  included, goes under a gray *Settings are locked during combat.* cover; a click on a checkbox, a
  slider drag, a tab and Defaults change nothing, and one gray `settings are locked during combat —
  changes are refused until it ends` line prints for the whole combat. In combat, switch to **Cast
  Bars** and **Profiles** in the AddOns sidebar → each shows covered, the window stays open, with no
  Lua error and no `ADDON_ACTION_BLOCKED`. `/pfe set alpha 0.8` in combat, then leave combat → the
  cover lifts and the page shows the new value. *Failure:* a window that closes itself, a value that
  changes under the cover, or a page that stays covered after combat. Result: pass (owner-marked 2026-10-10)
- **COMBAT-3. Combat locks an unlocked preview.** Solo, with the General page open, `/pfe unlock` so
  the stand-in is up, then pull a dummy → *Locked — combat started*, the *Lock frame* box ticks
  itself, nothing is stuck on screen, and no `ADDON_ACTION_BLOCKED` on the debug console. Result: pass (owner-marked 2026-10-10)
- **COMBAT-4. Unlock refused in combat.** In combat: `/pfe unlock` → a gray *cannot unlock during
  combat* line, nothing previews or moves, and *Lock frame* stays ticked on an open General page.
  Right-click the minimap button and click *Locked* → the same line, and nothing moves. `/pfe lock`
  still works. Result: pass (owner-marked 2026-10-10)
- **COMBAT-5. General visibility in combat.** The panel is locked in combat (COMBAT-2), so this check
  uses the command. In a party with a member targeting something, `/pfe debug on`, and out of combat
  `/pfe set visibility outOfCombat` → nothing changes yet. Pull a dummy → the target and pet frames
  hide at once (the state driver's `[combat]` clause), and no cast bar shows while members cast. Still
  in combat, `/pfe set visibility always` → cast bars show again on the next cast, the target and pet
  frames stay hidden, and the console shows `[Secure] queued driver:Target:…`. Leave combat → `[Secure]
  flushed …` and the target and pet frames come back. *Failure:* a Lua error, an
  `ADDON_ACTION_BLOCKED` line, or a target frame shown in combat while the setting is *Only out of
  combat*. Result: pass (owner-marked 2026-10-10)
- **COMBAT-6. Someone joins in combat (Blizzard raid-style).** Blizzard raid-style party frames sorted
  by role, `/pfe debug on`, out of combat first so `[Follow] wrapped N blizzard-raid frame(s)` shows
  (#3). Mid-pull, have someone join → their target and pet frames appear beside the right member **in
  combat**, and every other member's target and pet frames jump to their member's new frame at once,
  with no fade; the console's `[Anchor] … followed N` line counts them. The cast bars follow as
  before. With a member out of range, the clickable frames still fade with their party frame. Blizzard's
  own frames still sort and click normally. *Failure:* a target or pet frame beside the wrong member
  during combat, a fade where a jump was expected, an `ADDON_ACTION_BLOCKED` line, or a taint error on
  the debug console or in BugSack. If the frames fade and come back at regen instead, the client did
  not change the member frames' `unit` attribute in combat or refused the wrap: note which, with
  `/pfe diagnostics`. Result: pass (owner, 2026-10-02)
- **COMBAT-7. Click to target toggled in combat.** The panel is locked in combat (COMBAT-2), so this
  check uses the command. Out of combat, `/pfe set target.clickToTarget false` → a click on a target
  frame passes through. Pull a dummy, and in combat `/pfe set target.clickToTarget true` → clicks
  still pass through until combat ends, then target again. In the next combat, `/pfe set
  target.clickToTarget false` and then `/pfe set target.clickToTarget true` before combat ends; after
  combat, left-click a target frame → you target that unit. *Failure:* the frame ignores the click
  (the untick landed at regen and the re-tick was lost), which needs a third toggle to recover.
  Result: pass (owner-marked 2026-10-10)
- **COMBAT-8. Nothing moves in combat.** In a party, `/pfe set target.anchorMode free` and `/pfe
  unlock`, then pull a dummy → combat locks the preview (COMBAT-3). In combat, with a member
  targeting the dummy, left-drag their target frame → nothing moves, with no Lua error and no
  `ADDON_ACTION_BLOCKED`. Leave combat, `/pfe unlock`, and drag the *Target frames* plate → it moves
  (PREV-3). Then `/pfe lock`, `/pfe resetposition` and `/pfe set target.anchorMode attached`.
  *Failure:* the stack moving in combat. Result: pass (owner-marked 2026-10-10)
- **COMBAT-9. Someone leaves in combat (Blizzard raid-style re-sort).** As COMBAT-6, but have someone
  leave mid-pull → the remaining members' target and pet frames follow their members to their new
  frames in combat, with no fade and no `ADDON_ACTION_BLOCKED`. Leave combat → nothing jumps a second
  time (the regen pass re-pins to where they already are). Result: pass (owner, 2026-10-02)
- **COMBAT-10. EllesmereUI in combat, and taint.** EllesmereUI party frames, `/console taintLog 1`,
  `/reload`, then `/pfe debug on` → `[Follow] wrapped N ellesmere frame(s)`. Mid-pull, have someone
  join, then someone leave → the target and pet frames follow as in COMBAT-6 and COMBAT-9. EllesmereUI's
  own frames still sort, show and click normally. After the session, `Logs/taint.log` names no
  PartyFrameEnhanced taint on EllesmereUI's `SecureGroupHeader_Update` or Blizzard's sort, and there is
  no `ADDON_ACTION_BLOCKED`. Result: pass (owner, 2026-10-02)
- **COMBAT-11. Disabled, then a re-sort in combat.** EllesmereUI or Blizzard raid-style party frames.
  Out of combat, `/pfe disable` → no error. Mid-pull, have someone join or leave → our frames stay
  hidden, nothing of ours moves, and the party frames behave normally. Leave combat, `/pfe enable` → no
  error, the frames come back beside the right members, and `[Follow] wrapped …` shows again for any
  frame the disable unwrapped. Switch to Blizzard classic in Edit Mode and repeat a reshuffle in combat
  → the fade fallback still works there. Result: pass (owner, 2026-10-02)
- **COMBAT-12. A placement changed in combat, then a re-sort.** Blizzard raid-style or EllesmereUI
  party frames. Mid-pull, `/pfe set target.offsetX 10`, then have someone join or leave → the target
  frames follow their members at the OLD offset; leave combat → they correct to the new offset. Put it
  back with `/pfe reset target.offsetX`. Result: pass (owner, 2026-10-02)

## Debug console, diagnostics and perf

- **DIAG-1. The console.** `/pfe debug` → the console window opens (monospace font, the collection's
  close, copy and clear marks, not a `×` glyph); `/pfe debug` again → it closes. The logging flag is
  untouched by both. Result: pass (owner-marked 2026-10-10)
- **DIAG-2. The `[Init]` line.** `/pfe debug on` → an `[Init]` line naming `PartyFrameEnhanced
  v<the TOC version>`, the schema version, the profile, the detected frame system and whether
  EllesmereUI's raid frames are loaded. `/reload` → logging is off again (session-only). Result: pass (owner-marked 2026-10-10)
- **DIAG-3. The perf walk.** `/pfe perf` → a status line and the step panel, whose close mark matches
  the console's. Walk `start` → `measure a` (a pull) → `measure b` → `finish` → `report` → `dump`
  without a Lua error. During arm B the addon is inert; after `finish` it is active again without a
  `/reload`. Result: pass (owner-marked 2026-10-10)
- **DIAG-4. The capture worth recording.** In a party with at least one pet class, somewhere quiet (an
  instance, not a city), start with the setup in the label (`/pfe perf start party <frame system>
  <anchor mode>`) and pull the same pack for both arms. In the report, `petEvent` has calls and
  `targetRender` per `targetTick` pass is at most the number of members with a target. Paste the buffer
  into `/dev-copilot:wow-perf-analysis`. *Failure:* `targetRender` near 5 per pass while fewer members have
  targets (hidden buttons being repainted), or no `petEvent` row with a pet out. Result: pass (owner-marked 2026-10-10)
- **DIAG-5. The diagnostics report appends, ungated.** `/pfe debug on`, join or leave a party (or
  `/pfe unlock` and `/pfe lock`) so a few trace lines land, then `/pfe diagnostics`. The trace is still
  there, above `==== Ka0s Party Frame Enhanced diagnostics begin ====`; the report ends with
  `==== Ka0s Party Frame Enhanced diagnostics end: N line(s) ====`; one chat line reads `Diagnostic
  report written to the debug console: N lines. Use Copy to share it.` The sections run in the order
  [debug.md](debug.md) lists (`[State]`, `[Set]`, `[Party]`, `[Frames]`, `[Place]`, `[Elem]`, `[Fade]`,
  `[Secure]`, `[Events]`). Then `/pfe debug off`, close the console and run `/pfe debug diagnostics`:
  the console opens and the whole report lands again below the first, after the enable lines the run
  writes (DIAG-14). *Failure:* the console cleared, or a report cut short. Result: pass (owner-marked 2026-10-10)
- **DIAG-6. Copy, and the long alias.** Press **Copy** and paste into a text editor → the trace, both
  markers and the brand are there, with no `|c` color codes or `|T` textures in the text.
  `/partyframeenhanced diagnostics` and `/partyframeenhanced debug diagnostics` → the same report as the
  short slash. Result: pass (owner-marked 2026-10-10)
- **DIAG-7. In combat, and while disabled.** In a party, run `/pfe diagnostics` in combat, and once
  more inside a dungeon while a party member casts → no Lua error; a value the client keeps secret
  prints as `<secret>`, never as an error line. Then `/pfe disable` and run `/pfe diagnostics` and
  `/pfe debug diagnostics` → both write a full report whose state lines read `enabled=false
  stoodDown=true`, and `[Frames]` and `[Fade]` say stood down. `/pfe enable` afterwards. Result: pass (owner-marked 2026-10-10)
- **DIAG-8. No short name.** `/pfe diag` → `unknown command 'diag'` and the help; `/pfe debug diag` →
  shows or hides the console like any other word after `debug`. Neither writes a report. Result: pass (owner-marked 2026-10-10)
- **DIAG-9. The buffer cap.** With logging on, drive enough traced activity (party changes, unlock and
  lock, repeated `/pfe diagnostics`) to pass 3000 lines → the footer counter reads `N / 3000 lines` and
  pins at 3000, and **Copy** opens without a noticeable hitch. Result: pass (owner-marked 2026-10-10)
- **DIAG-10. The console resizes.** `/pfe debug on`, drive a few trace lines, then `/pfe debug` → the
  console opens at its default 700 × 344 with a size grip in its bottom-right corner. Drag the grip out
  and back → the window follows on both axes, the text reflows, the scrollbar and the `N / 3000 lines`
  counter stay in step, the buffer and scroll position are kept, and no digit of the counter sits under
  the grip. Drag it as small as it goes → it stops while the title and every title-bar control still fit
  and a few lines still show. Close the console and reopen it → the new size is kept. `/reload` and
  reopen → the default size is back. With another Ka0s addon loaded, open its console too → it keeps its
  own size, whatever this one was sized to. *Failure:* a control clipped or overlapping at the minimum,
  a counter that lags the resize, or a size that survives the `/reload`. Result: pass (owner-marked 2026-10-10)
- **DIAG-11. The copy window resizes.** Press the console's **Copy** → the copy window opens at its
  default size with a grip in its bottom-right corner. Drag it larger and smaller → both axes follow, the
  text box widens and narrows with the window, and the scroll bar's down button stays clickable above
  the grip. It stops at its minimum. Close it and press **Copy** again → the size is kept; `/reload` →
  the default is back. *Failure:* text that stays at the old width after a resize, or a size kept past
  the `/reload`. Result: pass (owner-marked 2026-10-10)
- **DIAG-12. The perf panel resizes in width only.** `/pfe perf` → the step panel opens at its default
  size with a grip in its bottom-right corner. Drag the grip → the width follows and every step row
  stretches to it, the height stays put, and it will not go narrower than its default. Close and reopen
  it (`/pfe perf`) → the width is kept; `/reload` → the default is back. *Failure:* rows that do not
  stretch, a panel that grows taller, or a width kept past the `/reload`. Result: pass (owner-marked 2026-10-10)
- **DIAG-13. The Diagnostics link.** `/pfe debug` → in the console's title bar, beside the Debug
  On/Off label and a small gap after it, an orange **Diagnostics** that reads as plain text, not a
  button, and brightens under the pointer. Toggle the label between On and Off → the gap holds for
  both words. Click **Diagnostics** → the report lands below what the console holds, with the same
  markers and one chat line as `/pfe diagnostics`. *Failure:* a framed button, a link that overlaps
  or drifts from the label, or a click that writes nothing. Result: pass (owner-marked 2026-10-10)
- **DIAG-14. Diagnostics turns logging on for the session.** `/reload`, then `/pfe debug` → the
  header reads Off. Click **Diagnostics** → a chat line says logging is on, the header reads On, and
  `[Debug] logging enabled` and the `[Init]` line land just above the report's begin marker. Join or
  leave a party → a trace line lands. Run `/pfe diagnostics` again → no second `logging enabled`
  line. `/reload`, then `/pfe diagnostics` → logging turns on again the same way; `/reload` once more
  → the header reads Off. *Failure:* the flag left off after a run, a second enable line with logging
  already on, or logging still on after the `/reload`. Result: pass (owner-marked 2026-10-10)
- **DIAG-15. A slash refusal shows in the console.** `/pfe debug on`, then `/pfe notaverb` → chat
  prints `unknown command 'notaverb'` and the help, and the console gains one `[Cmd] refused
  notaverb: unknown verb` line. `/pfe disable`, then `/pfe resetposition` → chat prints the one
  disabled line, and the console gains one `[Cmd] refused resetposition: disabled` line. `/pfe
  enable` afterwards. *Failure:* no `[Cmd]` line, the same refusal logged twice, or a chat line that
  changed. Result: pass (owner-marked 2026-10-10)
- **DIAG-16. A stand-down edge shows in the console.** `/pfe debug on`, then `/pfe disable` → the
  console gains one `[Lifecycle] stood down: added disabled (holds: disabled)` line and no `[State]
  stood down` line. `/pfe enable` → one `[Lifecycle] stood up: released disabled (holds: none)`
  line. `/pfe disable` a second time while already disabled (the checkbox or the verb) → no new
  `[Lifecycle]` line. `/pfe enable` afterwards. *Failure:* no `[Lifecycle]` line, two lines for one
  edge, or a line for a disable that changed nothing. Result: pass (owner-marked 2026-10-10)
- **DIAG-17. The launcher's login line lands.** `/reload`, then `/pfe debug on` → after `[Debug]
  logging enabled` and the `[Init]` line, one `[Launcher] registered` line (or, with no broker
  library installed, the `absent` line naming it). `/pfe debug off` and `/pfe debug on` again → no
  second `[Launcher]` line. *Failure:* no `[Launcher]` line at all, or one per enable. Result: pass (owner-marked 2026-10-10)
- **DIAG-18. Feature verbs under a capture (LibKa0s v1.129.0, Slash minor 24).** `/pfe perf start`, then
  during arm B (the addon inert) `/pfe unlock`, `/pfe resetposition` and `/pfe skin` → each prints one
  line, *Not available during a performance capture.*, after the `[PFE]` tag, and nothing unlocks,
  moves or opens. Tick *Lock frame* off in the settings panel during the same arm → the same line, and
  the box stays ticked. `/pfe version` still answers. Then `/pfe disable` while the capture still
  holds → `/pfe unlock` prints the disabled line instead. Finish the walk and `/pfe enable`.
  *Failure:* the gray *cannot unlock* wording, a second line, or an unlock during the arm. Result: owner reported pass (2026-12-25)
- **DIAG-19. The console folds to its title bar (LibKa0s v1.133.0, DebugLogWindow minor 6).** `/pfe debug`
  → the console's title bar reads, left to right, Copy, Clear, the minimize mark, the gear and the close
  x. Hover the mark → the tip says minimize; click it → the log, the scrollbar, the footer and the resize
  grip hide and the window shrinks to its title bar, which stays where it was; the mark turns to expand.
  Click again → the window comes back at the height it had, the width never changed. Resize the console
  with its grip, fold and expand → the grip's height comes back. Fold it, `/pfe debug` twice (close and
  reopen) → still folded; `/reload` → it opens expanded. In combat the fold works too (no secure
  children). The Copy window and the `/pfe perf` step panel carry no minimize mark. *Failure:* a blank
  square for the mark, the title bar jumping on the first click, or a lost height. Result: pass (owner-marked 2026-12-16)
- **DIAG-20. [TIMING] lines for the settings pages and the lock (PL-R-PartyFrameEnhanced, LibKa0s#149).**
  `/reload`, `/pfe debug on`, then open the settings panel → **General**, click every tab, then **Cast Bars**,
  **Target Frames** and **Pet Frames**, clicking **Bar** and **Text** on each, then **Bar** again, and one
  *Style for* switch to *Party 1* and back. Each page's first draw writes `[TIMING] settings <Page> (first): <ms>
  ms ... heap <+MB> MB`, each tab click `settings <Page> tab <Tab>: <ms> ms`, each banner switch
  `settings <Page>: <ms> ms`. `/pfe unlock` and `/pfe lock` → `unlock: <ms> ms (stand-in <ms>, visibility
  <ms>, panel <ms>)` and `lock: ...`. `/pfe diagnostics` → a `timing` section after `events`, one line per
  label with its count and first, last and largest ms. Note in the Result the largest first-open ms and the
  largest first **Bar** and **Text** tab ms on each feature page, and the **Bar** revisit ms: the budgets are
  50 ms for a first draw and 16 ms otherwise, and a line over its budget ends `(over the <N> ms budget)`.
  `/pfe debug off` → no more lines. *Failure:* no TIMING line for a draw or a click, a line with logging
  off, or a revisit over 16 ms. Result: owner reported pass (2026-12-25)
- **DIAG-21. The windows' titles stay inside their bars (IR-R-PartyFrameEnhanced, LibKa0s#140).** Open the
  debug console (`/pfe debug`), the perf panel (`/pfe perf`) and the skin picker (`/pfe skin`) at their default
  sizes → each title is centered and whole. Drag the console and the perf panel to their narrowest → the title
  stays centered while it fits; once it does not, it slides left and ends in an ellipsis, and it never runs
  under the header's controls (Clear, Copy, the minimize mark, the gear, the close x). Fold the console → its
  fold mark sits right after the title text. Widen again → the whole title, centered. *Failure:* a title that
  overlaps a control, is cut mid-letter with no ellipsis, or stays off-center at full width. Result: owner reported pass (2026-12-25)
- **DIAG-22. Why a target or pet frame is not shown.** `/pfe debug on`, then join a party → one `[Secure]
  Target: N driver(s) set, ...` line and one for `Pet`, never a line per member. Leave the party → `[Target]
  all not shown: not in a party` and the same for `[Pet]`, once each. In a party, turn **Target Frames →
  Enable** off → `[Target] all not shown: target frames off`; turn it on again. Fight one pull inside a
  dungeon while the party changes targets → each `[Target]` line names the target or reads `<secret>`, with
  no Lua error. `/pfe diagnostics` → a button that may not show ends in `why=` and the same words. *Failure:*
  ten driver lines at a join, a hidden frame with no reason, or an error from a target line. Result: pass (the owner's word, 2027-01-01)
- **DIAG-23. What the console says of cast bars.** `/pfe debug on`, in a party inside a dungeon → the first
  cast each member's bar shows writes one `[Cast] party1 bar shows (cast)` line, and the pull after it writes no
  more of them. Set *General visibility* to *Only in combat* and let a member cast several times out of
  combat → one `is casting but hidden: General visibility` line for that member, not one per cast. Set it back
  to *Always* → the next cast says that the bar shows. *Failure:* a line per cast, `the client gives no cast`
  for a cast you can see on screen, or a Lua error. Result: pass (the owner's word, 2027-01-01)
- **DIAG-24. Why no party frames were found, and what login held.** In a party, `/pfe debug on`, then pin
  **General → All elements → Frame system** to *EllesmereUI* with EllesmereUI not loaded → one `[Provider] none:
  ellesmere is chosen but not loaded` line. Back to *Automatic* → the line names the frame system and its
  units. Leave the party → `[Provider] none: not in a party`. Then `/reload` and `/pfe debug on` → after the
  `[Init]` line, a `[Migrate]` line only at the first login after an update that changed the saved settings, and
  no `[Provider] EditMode.Exit` or `[Follow] no SecureHandlerWrapScript` line on a client that has both. In a
  party, on both clients → no `frame on screen without a readable unit` line. *Failure:* `none` with no cause,
  a line that repeats while nothing changes, or one of the login lines on a healthy client. Result: pass (the owner's word, 2027-01-01)
- **DIAG-25. An act that did nothing says why.** `/pfe debug on`. `/pfe profile copy Nope` → the chat line, and
  `[Cmd] refused profile copy: not found` on the console. Give party1 a cast bar size of its own (**Cast Bars →
  Style for → party1**), then press the page's **Defaults** → `[Set] castbar: 1 unit back to the shared style`.
  Put the Cast Bars on free placement, unlock and drag the stack → `[Anchor] castbar dragged to …`, never
  `drop not saved`. *Failure:* a refusal with no console line, or a drop that is not saved. Result: pass (the owner's word, 2027-01-01)
- **DIAG-26. Out-of-range fade in the console and the report.** In a party with one member far away,
  `/pfe debug on`. *Copy party frame*: `/pfe diagnostics` → `fade now:` gives the far member the opacity you see
  and the others 1, or `<secret>` in combat, with no error. *Own range check* → the `[Fade] own` line names the
  heal and the resurrect spell of your class, or says that it has none, and `fade now, castbar/target/pet:` gives
  three values per unit. With party1 on a style of its own → `units: castbar party1 …` in the report. Run it on both
  clients. *Failure:* a Lua error, a wrong spell, or a value that does not match the screen. Result: pass (the owner's word, 2027-01-01)
- **DIAG-27. A skin picker held for combat.** With debug on, start combat on a training dummy and switch to a
  profile made new (`/pfe profile new Smoke`) → one `[Skin] picker held: in combat` line, and the picker opens
  when combat ends. Delete the profile after. *Failure:* no line, a line that repeats, or a picker opened in
  combat. Result: pass (the owner's word, 2027-01-01)
- **DIAG-28. Missing stage marks and a wrap that stays say why.** Retail, `/pfe debug on`, with an Evoker in the
  party (yours or a member's): charge Fire Breath a few times, in and out of combat → the bar has its stage marks
  and there is no `[Cast] empower stages` line, or it has none and one line says why: `secret`, `not given`, or
  `refused` with the client's words. **Record which.** Then, on both clients, with EllesmereUI or raid-style party
  frames in a party, `/pfe disable` out of combat → no `[Follow] … wrap(s) left attached` line, unless another
  addon wraps the same frames. `/pfe enable` after. *Failure:* a bar without marks and no line, a line per
  cast, or `the client refused` on a healthy client. Result: pass (the owner's word, 2027-01-01)

## Skins

The 2026-10-29 skinning rollout's checks (Ka0sAddonsCommonTasks `docs/2026-10-29-SKINNING_ROLLOUT/`,
items PF-01 to PF-04; each check names the items it verifies). Pick skins on `/pfe config` → General →
**Skin**. "The HUD" means the cast bars, target frames and pet frames: in a party, or unlocked
(`/pfe unlock`, which shows placeholders on the real party frames, or the stand-in out of a party).
"The nine skins" are Ka0s Default, Obsidian, Azeroth, Glass, High Contrast, Ember, WoW Default, WoW
Midnight and WoW Forever. Every check also fails on a Lua error or a taint warning.

- **SKIN-1. The one-time reset, on a character from before this run (PF-03; O2, X5, D2; FS-PF-FLIP).** Before
  updating, note how the HUD looks on the shipped defaults, and tick *Show border* on Target Frames
  only. Update, log in → under **Ka0s Default** every bar wears the **Ka0s Default** bar texture and
  every bar text reads in **Prototype**. The default fills, background and white text look as they did,
  and no text shadow shows, but a color, a Font shadow or a border style you had set **no longer draws**:
  the owner's ruling of 2026-11-01 moves existing profiles onto the skin. A border style you had picked
  still draws under Ka0s Default's *None* where *Show border* is on, which it defers to, and stays
  stored and undrawn where it is off (SKIN-38). Every size is as it was. `/pfe get
  castbar.barTextureFromSkin`, `/pfe get castbar.barColorFromSkin` and `/pfe get
  target.borderStyleFromSkin` print `true`. Untick a companion → your own color or pick is back, as it
  was. After a logout the SavedVariables file has `["schemaVersion"] = 5`. *Failure:* the old texture
  or face, a changed size, or a stored color or pick lost. Result: Passed (owner, 2026-11-02)
- **SKIN-2. The reset runs once (PF-03; O2).** On Cast Bars → Bar, untick *Use the skin's texture* and
  pick *Blizzard*; on Text, untick *Use the skin's font* and pick *Friz Quadrata TT*. `/reload`, then
  log out and back in → the cast bars keep Blizzard's texture and Friz Quadrata; the target and pet
  frames still follow the skin. *Failure:* either pick reset to the skin's after the reload or the
  relog. Result: pass (owner-marked 2026-10-30)
- **SKIN-3. The Skin tab (PF-01).** Settings → General → **Skin**, the last of the three tabs → **Skin
  source** (Ka0s skins, EllesmereUI), the nine skins with their swatches under a **Look** heading
  (Ka0s Default selected in a new profile) with the library's note that a skin changes every visual
  element and that HUD style options follow the skin unless you set them leading that section,
  **Font and texture** (**Font** and **Texture**, both *Skin's default (…)* in a new profile, the skin's face or texture named in the brackets; under them
  **Reset font** and **Reset texture**, side by side, each grayed while its half is the skin's own;
  under those **Font outline**, *HUD text only* in a new profile), the Scope (**Ignore settings panel**,
  ticked in a new profile, and **Ignore fonts**, not, each half width and lined up with the
  dropdowns), and **Copy to every Ka0s addon…** under its own **Other Ka0s addons** heading (LibKa0s
  v1.82.0). General's **Defaults** puts every one of them back. *Failure:* a missing control, the tab
  anywhere but last, or Defaults leaving the skin as it was. Result: Owner reported pass, 2026-10-31
- **SKIN-4. Every skin, live, on the HUD (PF-03).** With the HUD showing and the three *Use the skin's
  …* boxes ticked on every page, pick each of the nine skins in turn, then Ka0s Default again → with
  **no reload**, each time, every cast bar, target frame and pet frame redraws in that skin's bar
  texture and its own HUD face (LibKa0s v1.82.0: Ka0s Default Prototype, Obsidian Expressway,
  Azeroth Open Sans Semibold, Glass Avant Garde, High Contrast Doris PP,
  Ember Emblem, WoW Default Ka0s Ubuntu (R3-FRIZ; Ka0s Friz Quadrata TT before), WoW Midnight Segoe UI Semibold, WoW Forever Fira Sans
  SemiBold, as of LibKa0s v1.83.0; on a default profile only WoW Default looks like an unticked box, whose
  key is the client's Friz Quadrata TT, and only while the client's own font file is the real Friz). The plain fills, the text color, the shadow
  and the icon edge follow too (SKIN-32 to SKIN-36), and Azeroth, High Contrast, WoW Default and WoW Midnight draw a border of their own (SKIN-25). The cast-state, reaction and class colors, the
  outline, the spark, the shield and the raid marker never change; the text size moves a little with the
  face, so the text keeps Ka0s Default's width (SKIN-28). *Failure:* an element still in the last
  skin until `/reload`, a changed meaning color, Friz Quadrata under any skin with its box ticked, or text
  clipped in a wider face (watch the cast bar's spell name and timer). Result: owner reported pass (2026-12-25)
- **SKIN-5. A companion off keeps your own pick (PF-03; X4).** On Target Frames, untick *Use the
  skin's font* → *Font* un-grays and the target frames draw the face it names; pick another skin → the
  target frames keep that face while the cast bars and pet frames change. Tick it again → the target
  frames follow the skin again. Repeat with *Use the skin's texture*, and with *Use the skin's border*
  under Azeroth (with *Show border* on): under a None skin that box changes nothing, the rows staying
  live. *Failure:* a ticked box whose picker is not grayed under a skin with a value of its own, or an
  unticked one that still follows the skin. Result: Passed (owner, 2026-11-02)
- **SKIN-6. The free-placement holders, every skin (PF-02).** Set all three features to *Free
  placement*, `/pfe unlock` → under **Ka0s Default** each stack's plate is the same translucent blue as
  before this run and its caption (*Cast bars*, *Target frames*, *Pet frames*) the same gold, now in
  Prototype (LibKa0s v1.82.0). Pick each other skin → with no reload each plate takes that skin's selection wash (or none,
  where the skin has none) and each caption the skin's accent color and face; under **High Contrast**
  the plate is a translucent yellow, never a solid black block. Back to Ka0s Default →
  exactly the blue and gold again. *Failure:* a plate left in the last skin's color, or a Ka0s Default
  plate a different blue, or an opaque plate under High Contrast. Result: Owner reported pass, 2026-10-31
- **SKIN-7. The settings pages, every skin (PF-01, PF-04).** On the Skin tab untick **Ignore settings
  panel**, then pick each skin and walk General's three tabs, Cast Bars, Target Frames, Pet Frames
  (their composer rows: the dropdowns, the color swatches, the check boxes, the sliders) and
  **Profiles** (AceConfigDialog's tree: its buttons, dropdowns and edit box) → each page takes the
  skin, redrawing when the skin changes. Open another Ka0s addon's settings and another AceGUI addon's,
  flip back and forth a few times → theirs stay as they were (the AceGUI pool leak check). Tick
  **Ignore settings panel** again → every page here is stock, while the HUD, the holders, the tool
  windows and the first-run picker keep the skin (the switch covers the settings panel only).
  *Failure:* a page or the Profiles tree left stock with the box unticked, or another addon's page
  skinned. Result: Owner reported pass, 2026-10-31
- **SKIN-8. The tool windows, every skin (PF-01).** Under a non-default skin (Azeroth reads clearest),
  open the debug console (`/pfe debug`), its **Copy** window and the perf panel (`/pfe perf`) → each
  wears the skin: the window edge and title, the log lines, the scroll bar, the close, copy and clear
  marks, the console's title-bar words (the logging toggle, the Diagnostics link) and the perf panel's
  step and command columns in the skin's face, and the resize grip tinted. Back to **Ka0s Default**
  with the console open → it recolors with no reload; since LibKa0s v1.81.0 those title-bar words and
  columns are Prototype (LibKa0s v1.82.0) where they were Friz Quadrata, and the grip is the client's own art. Tick
  **Ignore fonts** → those words go back to the client's face, live; tick **Ignore settings panel**
  instead → the windows keep the skin. *Failure:* a window or its lines in the old colors, a label left
  in the skin's face with Ignore fonts ticked, or a window unskinned by Ignore settings panel. Result: Owner reported pass, 2026-10-31
- **SKIN-9. The Font and texture overrides (PF-01, PF-03).** On the Skin tab pick a **Font** (any
  installed one) and a **Texture** → with no reload the HUD takes both wherever its *Use the skin's
  font* and *texture* boxes are ticked, and the holders' captions take the font; a section with a box
  unticked keeps its own pick. Press **Reset font** → the skin's face returns and the button grays;
  pick a Font again, then pick another skin → both overrides go back to *Skin's default* (LibKa0s v1.82.0:
  a skin change resets them), and so does the picker's Apply of another skin. *Failure:* an override
  that misses a ticked element, reaches an unticked one, or survives a skin change. Result: Owner reported pass, 2026-10-31
- **SKIN-10. What stays unskinned (PF-02; E-PF-3, E-PF-5, X7).** Under **Azeroth** and **High
  Contrast**: solo, `/pfe unlock` → the stand-in party frame still looks like the frame system it
  imitates (Blizzard's or EllesmereUI's), not the skin; General → *Reset all settings* → the
  confirmation is the stock popup (cancel it); `/pfe status` and `/pfe debug on` → the cyan `[PFE]`
  prefix and the green `ON` are the same as ever; hover the minimap button → the tooltip frame is
  Blizzard's. *Failure:* any of them recolored by the skin. Result: pass (owner-marked 2026-10-30)
- **SKIN-11. EllesmereUI on (PF-01; skinning-§5).** With EllesmereUI loaded, its third-party skinning on
  and Party Frame Enhanced on in its Third-Party list → Skin → **Skin source** offers **EllesmereUI**;
  choose it → with no reload the holders, the HUD's border and face (where the boxes are ticked), the
  tool windows and (with Ignore settings panel off) the settings pages take EllesmereUI's accent,
  panel color and font. *Failure:* EllesmereUI disabled although every condition holds, or no repaint.
  Result: pass (owner-marked 2026-10-30)
- **SKIN-12. EllesmereUI off (PF-01; skinning-§5).** With the source on EllesmereUI, turn Party Frame
  Enhanced off in EllesmereUI's Third-Party list (or disable EllesmereUI) and `/reload` → the
  EllesmereUI choice is disabled, the failing condition and its fix are listed on the Skin tab, and
  the addon wears its Ka0s skin. *Failure:* EllesmereUI's look still worn, or no condition named. Result: pass (owner-marked 2026-10-30)
- **SKIN-13. Back from EllesmereUI needs a reload (PF-01; skinning-§5).** With EllesmereUI as the
  source, pick **Ka0s skins** → one reload is offered; after the reload the Ka0s skin shows. Without
  EllesmereUI installed at all → the source offers it disabled, with the conditions listed, and
  nothing else changes. Result: pass (owner-marked 2026-10-30)
- **SKIN-14. Copy to every Ka0s addon (PF-01).** With Party Frame Enhanced the only Ka0s addon that uses
  skins → the button is disabled with *No other loaded Ka0s addon uses skins yet.* With another one
  loaded (Loot History, or the Ka0s Skin Tester) → the button confirms, naming it; accept → both wear
  this addon's skin with no reload, and each one's Skin tab shows it; `/reload` → still. Result: pass (owner-marked 2026-10-30)
- **SKIN-15. Profiles (PF-01).** Give two profiles different skins, switch between them on the
  Profiles page and with `/pfe profile <name>` → the skin, the HUD and the holders follow the profile
  each time, with no reload. Reset one → it is back on Ka0s Default. Result: pass (owner-marked 2026-10-30)
- **SKIN-16. Combat (PF-03).** In a party, change the skin in combat (on a target dummy) with target and
  pet frames shown → no Lua error and no taint warning; the cast bars restyle at once, and the target
  and pet frames by the end of combat at the latest. `/console taintLog 1` before, then check
  `Logs/taint.log` → nothing blames PartyFrameEnhanced. Result: pass (owner-marked 2026-10-30)
- **SKIN-17. The first-run skin picker at login (PF-04; O3).** On a character that never ran this
  build (or after Profiles → *Reset Profile*), log in → about two seconds after the world loads a small
  window titled **Choose a skin** opens about three quarters of the way up the screen, with **Ka0s
  Party Frame Enhanced** on its own line above the dropdown, whole (LibKa0s v1.81.0): a dropdown
  showing the skin worn now, an eye and a gear beside it, **Apply** under
  it, and a close mark. A zone change or a dungeon entry does not bring it back. With the addon
  disabled (`/pfe disable`, `/reload`) it never opens; enabled again and `/reload` → it opens.
  Entering the world in combat → it waits until combat ends. *Failure:* no window on a fresh profile,
  one on a profile that already closed it, one on a zone change, one while the addon is off, or a title
  or addon name that is cut off. Result: pass (owner-marked 2026-10-30)
- **SKIN-18. The picker previews, Apply saves, a close puts it back (PF-04).** Open the dropdown → every
  skin listed with three swatches, each name in its own face. Pick **Obsidian** → with no reload the
  HUD, the holders and the picker repaint; the picker stays open; `/pfe get skin.skin` still prints
  `ka0s`. Press **Apply** → it closes, Obsidian stays, `/pfe get skin.skin` prints `obsidian`, and
  `/reload` does not bring the picker back. On a fresh profile preview a skin and close with the close
  mark → the old skin comes back and `/pfe get skin.pickerSeen` prints `true`; on another, the same
  with **Escape**. *Failure:* a pick saved before Apply, the preview left on after a close, or the
  picker back after any close. Result: pass (owner-marked 2026-10-30)
- **SKIN-19. The picker's eye unlocks (PF-04; D6).** On a fresh profile, out of combat, preview
  **Azeroth** and press the eye → the addon unlocks (the same as `/pfe unlock`): in a party the
  placeholders on the real party frames, out of one the stand-in, all in the previewed skin; the
  picker stays open above them. Hover the eye → the library's tooltip (*Preview: open test mode*;
  unlocking is this addon's test mode). After closing the picker the addon is still unlocked until you
  lock it. In combat, press the eye → the unlock's own refusal line, and nothing unlocks. *Failure:*
  nothing unlocks out of combat, the picker hidden behind the HUD, or an unlock in combat. Result: pass (owner-marked 2026-10-30)
  *Since R6-PV (2026-11-04) the eye toggles and a close locks again what the picker unlocked; SKIN-43
  is the check for that, and this row's "still unlocked after closing" no longer holds.*
- **SKIN-20. The picker's gear (PF-04).** On a fresh profile preview **Obsidian** and press the gear →
  the settings panel opens on **General** with its **Skin** tab selected, showing Obsidian, and the
  picker closes; `/reload` → still Obsidian, no picker. In combat the gear says the panel cannot open
  and the picker stays up. *Failure:* the landing page or another tab, or the pick not saved. Result: pass (owner-marked 2026-10-30)
- **SKIN-21. The picker and profiles (PF-04; O3).** Close the picker on one profile, then on the
  Profiles page create a new profile → the picker opens again (a new profile starts unseen). Give a
  second profile **Azeroth** and close its picker there; on a fresh profile preview **Obsidian**, then
  switch to the Azeroth profile → the picker closes and the addon wears **Azeroth**; switch back → Ka0s
  Default, and the picker opens there again. Copy a profile that closed it into a fresh one → no
  picker. *Failure:* the previewed skin worn after the switch, or a picker on a profile that closed
  it. Result: pass (owner-marked 2026-10-30)
- **SKIN-22. The picker and the addon switched off (PF-04).** With the picker open and **Obsidian**
  previewed, `/pfe disable` → the picker closes, the addon goes back to its stored skin, and nothing is
  saved (`/pfe get skin.pickerSeen` prints `false`). `/pfe enable`, `/reload` → the picker opens again.
  Result: pass (owner-marked 2026-10-30)
- **SKIN-23. One picker across Ka0s addons, and Apply to all (PF-04).** With another Ka0s addon that
  uses skins on a fresh profile too, `/reload` → only **one** picker opens; close it → the other opens,
  naming its addon on the line above the dropdown (the title stays *Choose a skin*). Reset both profiles, `/reload`, and press **Apply to all Ka0s addons** on the
  first → both addons wear the pick, no second picker opens, and `/reload` brings neither back; the
  other addon keeps its own Font, Texture and Scope. *Failure:* two pickers at once, or one after Apply
  to all. Result: pass (owner-marked 2026-10-30)
- **SKIN-24. Ignore fonts reaches the HUD (PF-03; review fix; the library's since LibKa0s v1.81.0).** Under **Ka0s Default**, with the HUD
  showing and every *Use the skin's font* box ticked (the text in Prototype), tick **Ignore fonts** on the
  Skin tab → with no reload the cast bar, target and pet text goes back to each section's own *Font*
  (Ka0s Prototype on a default profile, since FS-PF-FLIP), as do the holders' captions; the bar textures stay the skin's.
  Untick it → the skin's face again. Repeat under **Obsidian** (its HUD face is Expressway, so on a default
  profile the text visibly goes back to Prototype), then with a section's *Font* set to something other than
  Prototype → that face. With **Ignore fonts** ticked, open a section's composer → its grayed *Font* picker
  shows the section's own face, not the skin's; the HUD text is drawn at each section's stored *Font
  size* and the Skin tab's **Font outline** is grayed. *Failure:* HUD text that keeps the skin's face
  with the box ticked. Result: Passed (owner, 2026-11-02)
- **SKIN-25. Show border, a skin's None and a real style (PF-03; X5, D2; FS-PF-GATE).** On a **new**
  profile under **Ka0s Default**, Cast Bars → Bar: **Show border** is unticked and no border appears.
  Tick it → the stored style draws at the stored thickness, *Use the skin's border* ticked, because
  Ka0s Default's border is *None*; so too under Obsidian, Glass, Ember and WoW Forever. Pick **Azeroth**,
  **High Contrast**, **WoW Default** or **WoW Midnight** → that skin's border draws, Show border on or off,
  and Show border, style and thickness gray out. Untick *Use the skin's border* → Show border is yours
  again. AuraMaster behaves alike. *Failure:* a border under a None skin with Show border off, none under
  those four, or the README's troubleshooting row missing. Result: Passed (owner, 2026-11-02)

The 2026-11-01 full skinning run's checks (Ka0sAddonsCommonTasks `docs/2026-11-01-FULL_SKINNING/`,
items FS-PF-FLIP, FS-PF-FIX and FS-PF-GATE; LibKa0s v1.85.0). Every skin has its own `bar.bg`,
`bar.border`, `icon.border`, `glow.color` and `cover.dim`; Ka0s Default's did not move.

- **SKIN-32. Ka0s Default keeps its pixels (FS-PF-FLIP).** On a new profile on **Ka0s Default**, with the
  HUD showing → the cast bar's orange fill, the target's green, the pet's lighter green, the black
  background at 0.6 and the white text look as they did before this build, with no text shadow.
  *Failure:* any of those moved. Result: Passed (owner, 2026-11-02)
- **SKIN-33. The colors follow the skin (D2, D3, D4).** `/pfe unlock`, set a target frame's *Color NPCs by
  reaction* off, pick **Obsidian**, **Azeroth** and **High Contrast** in turn → with no reload the
  plain fill and the text change color with each skin on the cast, target and pet elements. *Failure:* an
  element in the last skin's color until `/reload`, or one section left behind. Result: Passed (owner, 2026-11-02)
- **SKIN-34. Meaning colors stay (MC).** Under **Obsidian**, a channel, an empowered cast, an
  uninterruptible cast and an interrupted cast keep their own colors; a hostile, neutral and friendly
  NPC target keep theirs; *Use class color* on a bar still shows the class. *Failure:* any of those in
  the skin's fill. Result: Passed (owner, 2026-11-02)
- **SKIN-35. The shadow follows the skin (D6).** Under **Azeroth** the HUD text shows the skin's shadow,
  under **High Contrast** a heavier one, under **Ka0s Default** none. Tick **Ignore fonts** under Azeroth
  → the stored *Font shadow* decides. Untick *Use the skin's shadow* → the stored row decides under
  every skin. *Failure:* no shadow under Azeroth, or a shadow left over from the last skin. Result: Passed (owner, 2026-11-02)
- **SKIN-36. Gloss and the icon edge (A3, A1).** Pick **Glass** → every HUD bar shows a soft shine on its
  top half that ends where the fill ends; any other skin, and Glass with *Use the skin's texture*
  unticked, none. The cast bar's spell icon has a 1 px edge in the skin's HUD icon color (`icon.border`, black under Ka0s Default; R3-L3, R4-HUD) in every skin, its art zoomed so its own edge never shows,
  and follows a skin change; hiding the icon hides it; a click-to-target frame still clicks. *Failure:*
  a shine past the fill's end or on the player's own texture, or an edge left behind. Result: Failed (owner, 2026-11-02): re-opened as R3-L3
- **SKIN-37. The one step on an existing profile, and it runs once (v4).** Before updating, give a
  section its own bar color, Font shadow on and a Thick outline flag. Update, log in → it follows the
  skin, flags From skin. Untick each companion → your color and shadow are back. `/reload`, relog, and
  press **Defaults** on General and on another page → an unticked box on a page you did not reset
  stays unticked. *Failure:* a stored color lost, or a companion back on after a reload. Result: Passed (owner, 2026-11-02)

The 2026-10-30 skin fonts and feedback run's checks (Ka0sAddonsCommonTasks
`docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/`, item PF-01; LibKa0s v1.82.0). SLASH-7 and the re-opened
INSTALL-4, SLASH-1, SKIN-3, SKIN-4, SKIN-6, SKIN-8, SKIN-9 and SKIN-24 belong to it too.
- **SKIN-38. A stored Show border survives the update, whatever the style.** Before updating, on Target
  Frames leave *Show border* off and pick a **Border style**; on Cast Bars tick *Show border* and pick a
  style. Update, log in under **Ka0s Default** → Target Frames' *Show border* is unticked and draws no
  border, with your style still stored; Cast Bars' is ticked and your border draws; the pet frames, left
  alone, draw none. Tick Target Frames' → your style draws. Untick it, `/reload` → it stays off.
  (Expected result changed by FS-PF-GATE: Show border is never turned on for you.) *Failure:* a Show
  border that moved, a border under a None skin with it off, or none with it on. Result: Passed (owner, 2026-11-02)
- **SKIN-39. A stored pick of the deleted Friz lands on Ka0s Ubuntu (R3-FRIZ, v6).** Before updating,
  untick *Use the skin's font* on Cast Bars and set *Font* (or the Skin tab's Font) to *Ka0s Friz
  Quadrata TT* in two profiles; log out. Update and fully restart the client (a new font file) → the
  cast bars draw in Ubuntu and *Font* reads *Ka0s Ubuntu*; switch to the other profile → the same. A
  font set to Blizzard's own *Friz Quadrata TT* keeps it. *Failure:* the game's default face, or a row
  still naming Ka0s Friz Quadrata TT. Result: owner reported pass (2026-12-25)
- **SKIN-40. The cast icon keeps the HUD's black edge (R4-HUD).** Under **Ka0s Default**, `/pfe
  unlock` (or a party cast) → the cast bar's spell icon has a 1 px **black** edge, not the gray
  #4D4D57 outline the settings and tool windows' icons now wear. Pick **Glass**, **Ember**, **WoW
  Midnight** and **WoW Forever** in turn → the edge takes each skin's HUD icon color and follows the
  switch; back to Ka0s Default → black again. *Failure:* a gray edge under Ka0s Default, or an edge
  that keeps the last skin's color. Result: owner reported pass (2026-12-25)
- **SKIN-41. The skin list closes on a press outside it (R5-RV, LibKa0s R5-L4).** `/pfe skin` → open
  the skin list (the first dropdown), then press the picker window's body → the list closes. Open it
  again and press the game world → it closes. Open it again and press the **Font** dropdown → the
  list closes and the Font list opens. Repeat from the Skin tab's own picker in the settings pages.
  Pressing a skin row still picks it, and pressing the dropdown itself still toggles the list.
  *Failure:* a list that stays open after a press outside it, or a Font list that needs a second
  press. Result: owner reported pass (2026-12-25)
- **SKIN-42. The tool windows' header band (R5-RV, LibKa0s R5-L1 to R5-L3).** Under **Ka0s Default**,
  open the debug console (`/pfe debug`), its **Copy** window, the perf panel (`/pfe perf`) and the
  skin picker (`/pfe skin`) → each has one header band, darker than round 4, sitting flush inside the
  window's edge with no strip of body color between the edge and the band, and its title and close
  x are centered vertically on the band. Pick **Glass**, **WoW Midnight** and **WoW Default** → the
  same in each. *Failure:* a dark strip above or beside the band, two bands, or a title or close x
  sitting above or below the band's middle. Result: owner reported pass (2026-12-25)
- **SKIN-43. The picker's preview: unlock mode (R6-PV, LibKa0s R6-L1, `spec.preview` mode `unlock`).**
  Out of combat, with the elements locked: `/pfe skin` → unlock mode turns on (the same as `/pfe
  unlock`: in a party the placeholders on the real party frames, out of one the stand-in), the Lock
  frame box in the settings panel and the launcher's *Locked* line read unlocked, and the picker stays
  in front. Press the eye → the elements lock, the eye dims and its tooltip says unlock mode is off;
  press it again → they unlock, the eye lights and the tooltip says it is on. Close the picker → the
  elements are locked again; repeat with **Apply**, the close mark, **Escape** and the gear (the gear
  leaves the panel open on the Skin tab, with Lock frame ticked). Now `/pfe unlock` first, then `/pfe
  skin` → nothing changes at open; press the eye (locks), close → unlocked again, as it was. The
  first-run picker on a new profile and the one-time skin notice behave the same. In combat a press of
  the eye that would unlock prints the unlock's own refusal and nothing unlocks. With the elements
  locked, `/pfe skin`, then switch profile in the Profiles tree while the picker is up, then switch
  back → the profile you left comes back locked. Unlock is a stored
  setting: a `/reload` while the picker is up leaves the elements unlocked until `/pfe lock`.
  *Failure:* the picker opening with nothing unlocked, an eye that only unlocks, the elements left
  unlocked after any close, an unlock the player made before opening undone by the close, or an
  unlock in combat. Result: owner reported pass (2026-12-25)
- **SKIN-44. Font shadow is dimmed while the skin's shadow draws (SD-RV-PFE, LibKa0s v1.108.0, OptionsCompose
  minor 20).** On Cast Bars, Target Frames and Pet Frames, Text tab → with **Use the skin's shadow** ticked (the
  default), **Font shadow** is dimmed and reads ticked under a skin that draws a shadow (Ka0s Default draws
  none, so it reads unticked there). Untick **Use the skin's shadow** → Font shadow comes back live and shows
  your stored value; toggle it → the text's shadow follows it. Each Text tab shows one **Use the skin's
  shadow** and one **Use the skin's color**, never two. The Font color, Bar color, Background color and
  Border color swatches stay live with their companions on. *Failure:* Font shadow live while the companion
  is on, a companion row drawn twice, or a swatch dimmed. Result: passed (owner, 2026-11-24)
- **SKIN-45. The stand-in's (test) mark follows the skin; the stand-in does not (SD-SK-PFE, owner U-24).** Solo,
  `/pfe unlock` → the stand-in shows the sample name (PREV-12) and a gray *(test)* under Ka0s Default. `/pfe skin`, pick
  **Ember**, then **High Contrast** and **WoW Midnight** with the picker up → the *(test)* mark takes each
  skin's muted text color at once, with no reload, while the stand-in's ground, edge, health bar, power bar
  and name keep the imitated frame's look; the attached cast bar, target and pet frames follow the skin.
  Back to **Ka0s Default** → the mark is gray again. Repeat on each *Frame system* look (EllesmereUI,
  raid-style, Blizzard party). *Failure:* a mark that stays gray in every skin, a mark that changes only
  after re-locking, or a stand-in bar or ground that changes with the skin. Result: passed (owner, 2026-11-24)
- **SKIN-46. The picker's faces and every font load in idle time (PL-R-PartyFrameEnhanced, LibKa0s v1.137.0).**
  `/reload`, wait ten seconds, then `/pfe skin` → the picker opens without a hitch and every row of its list
  draws in its own skin's face. Open Cast Bars → Text → the *Font* dropdown → every face draws in its own
  font. Then, on a character whose profile has not seen the picker (Profiles → *Reset Profile*, `/reload`):
  the picker opens on its own two seconds in, its list rows dress in their faces within a frame or two of
  opening the list. With `/pfe debug on`, no `long frame` line names the picker or a settings page.
  *Failure:* a row or dropdown face drawn in the default font that never corrects itself, a visible hitch
  on the picker's open, or a Lua error. Result: owner reported pass (2026-12-25)
- **SKIN-47. The cast icon is cropped 0.08 a side (IR-R-PartyFrameEnhanced, skinning-§11, the owner's R10).**
  Cast Bars → **Icon** → *Show icon* ticked. `/pfe unlock` (the preview's cast bar), then a real party
  member's cast → the spell icon shows no sliver of the art's own bevel or dark rim inside the skin's black
  HUD edge, a touch tighter than before (0.08 a side, where it was 0.07), under **Ka0s Default** and each
  other skin. Without LibKa0s (only if a library-less load is being checked) the icon is cropped the same.
  *Failure:* a bevel or rim line inside the edge, an icon visibly over-zoomed, or a Lua error. Result: owner reported pass (2026-12-25)
- **SKIN-26. The Font outline setting (D-06; default moved by LibKa0s v1.83.0, D-10).** With the HUD
  showing on a default profile, Skin tab → **Font outline** reads *HUD text only* → the cast bar, target
  and pet text is outlined, and the settings pages' and the debug console's words are not (with Ignore
  settings panel unticked). Pick **All text** → with no reload the window text takes the outline too.
  Back to **HUD text only** → the HUD keeps its outline and the window text loses it. On a profile
  that stored **Off** before this version, the choice is kept. Pick **Off** →
  the HUD text loses it too. `/pfe get skin.outline` prints `off`; `/reload` → still Off; switch
  profiles → each profile keeps its own. **Copy to every Ka0s addon** → the other addon takes the
  outline too. *Failure:* an outline that stays after Off, a change that needs a reload, or the
  choice lost on `/reload`. Result: Owner reported pass, 2026-10-31
- **SKIN-27. Font flags From skin (D-07).** On a new profile, Cast Bars → Text → **Font flags** reads
  **From skin**, first in its list, and the block carries Font, Font size, Font color, Use class color,
  Font flags, Font shadow, Use the skin's font, Use the skin's color and Use the skin's shadow. With the Skin tab's **Font outline** on *Off* the
  cast bar text has no outline; pick **Thick outline** in Font flags → it draws thick under every
  Font outline choice; back to **From skin** → it follows the Skin tab again. Repeat on Target Frames
  and Pet Frames. On a character from before this run whose sections never changed Font flags, log
  in → each reads **From skin**, drawn outlined as before; a section you had set to *None* or
  *Monochrome* is moved to From skin too since FS-PF-FLIP. After a logout the SavedVariables file has `["schemaVersion"] = 5`.
  *Failure:* any section not on From skin by default, or a picked flag overridden by the Font outline.
  Result: Passed (owner, 2026-11-02)
- **SKIN-28. The HUD's width in every skin (D-08, D-09).** With the HUD showing and every *Use the
  skin's font* box ticked, note how far a party member's name reaches across the target frame under
  **Ka0s Default**; pick each other skin → the name takes about the same width in each (Obsidian draws
  a stored 10 at about 10.8, Azeroth and Glass a little smaller), and `/pfe get target.fontSize` still
  prints the size you set. Untick *Use the skin's font* on Target Frames → the target frames draw at
  the stored size in your own face under every skin. Tick **Ignore fonts** → every section draws its
  stored size. *Failure:* a stored size rewritten, text clipped or visibly wider in one skin, or a
  size that does not move back when the box is unticked. Result: Owner reported pass, 2026-10-31
- **SKIN-29. The windows' width in every skin (D-08).** With **Ignore settings panel** unticked, open
  the settings pages, the debug console (`/pfe debug`) and the perf panel (`/pfe perf`) under **Ka0s
  Default**, then under each other skin → each window's text takes about the same width as under Ka0s
  Default: no label, tab, step or column title cut off or wrapped in one skin only, with the Font
  outline on **All text**, its widest case, as well as the default. *Failure:* a label that fits under Ka0s Default and is cut off under another skin.
  Result: Owner reported pass, 2026-10-31

The 2026-10-31 font pickers and skin faces run's checks (Ka0sAddonsCommonTasks
`docs/2026-10-31-FONT_PICKERS_AND_SKIN_FACES/`, item PF-F01; LibKa0s v1.83.0). The re-opened SKIN-7
belongs to it too, since every skin's faces and sizes moved and window text is no longer outlined by
default; SKIN-3, SKIN-4, SKIN-9, SKIN-26 and SKIN-29 were re-checked at v1.83.0.

- **SKIN-30. Every media picker previews (LK-F03, D-08).** Skin tab → open **Font** → the first row
  reads *Skin's default (the face)*, every row is drawn in its own face, and the closed row wears the
  chosen one. Open **Texture** → each row shows its bar. On Cast Bars, Target Frames and Pet Frames, the
  Bar tab's texture and border pickers and the Text tab's **Font** preview each entry the same way.
  *Failure:* a plain list of names, a row blank until scrolled or reopened, or a choice that does not
  store. Result: Owner reported pass, 2026-10-31
- **SKIN-31. The new faces (D-01, D-06).** With every *Use the skin's font* box ticked, switch between
  **Ka0s Default** and **WoW Default** → the text visibly changes face, on a client whose own Friz file
  has been replaced as well. Pick each of Azeroth, Glass, High Contrast, Ember and WoW Midnight → the
  HUD's cast names, health text and timers draw with no missing glyphs and none clipped. *Failure:* two
  skins that look the same, a square where a character should be, or clipped text. Result: Owner reported pass, 2026-10-31

## WoW Forever

**Client: WoW Forever** (1.60.1, interface 16001), every check here unless it says Retail. The rest of
this file is Retail's; these checks re-run its core on Forever, where the client draws its own frames
and keeps its own `WTF`. Every Retail rule above holds: zero Lua errors, the cyan `[PFE]` prefix, no
taint warning.

**Code:** `PartyFrameEnhanced.toc` (the two-number `## Interface:` line), `modules/Providers.lua` (the
three frame systems), `core/Compat.lua` (`UseRaidStyleParty`, `UnitCharacterName`),
`modules/RangeFade.lua` (the strata read's secret guard), `modules/UnitButtons.lua` and
`modules/StandIn.lua` (the names), `core/SkinSetup.lua` (`NS.DEFAULT_SKIN`); the vendored Ace3
widgets (CheckBox v27, ColorPicker v29) and AceDB 40 under `libs/`.

**Setup.** Link the checkout into the Forever client once, from an elevated Windows prompt, then fully
restart the client:
`mklink /d "G:\Games\Blizzard\World of Warcraft\_forever_\Interface\AddOns\PartyFrameEnhanced" "D:\Profile\Users\Tushar\Documents\GIT\PartyFrameEnhanced"`.
Forever's SavedVariables are `_forever_/WTF/Account/<ACCOUNT>/SavedVariables/PartyFrameEnhanced.lua`.
Props: a party (a second player, or more), one member a Hunter or Warlock with a pet, a caster in the
party, a party member who targets another **player** (Forever names are a first name and a surname),
and a target dummy.

- **FOREVER-1. The AddOns list.** At character select → **Ka0s Party Frame Enhanced** is listed with
  its logo and is **not** marked *Out of date*, and "Load out of date AddOns" does not need to be ticked
  for it to load. Result: passed (owner, 2026-11-08)
- **FOREVER-2. A fresh install loads clean.** With no `PartyFrameEnhanced.lua` in Forever's
  SavedVariables, log in solo → zero Lua errors, `[PFE]` lines in chat, and nothing drawn (the addon is
  party-only). Result: passed (owner, 2026-11-08)
- **FOREVER-3. The settings panel.** Out of combat, `/pfe` and the minimap button's left-click → the
  panel opens on the **Ka0s Party Frame Enhanced** landing page; walk General, Cast Bars, Target Frames,
  Pet Frames and Profiles → every page draws, with no error. Result: passed (owner, 2026-11-08)
- **FOREVER-4. Checkboxes and the color picker (#15).** On General and a feature page, tick and untick
  several boxes → each draws its check and its grayed state, and no `SetDesaturation` error appears
  (the Ace3 CheckBox fix). Open a color swatch, drag the opacity to about 25% and accept → the element
  is faint, not nearly opaque. Result: passed (owner, 2026-11-08)
- **FOREVER-5. Raid-style party frames.** In a party, Edit Mode's party frame setting **Use Raid-Style
  Party Frames** on → a cast bar, a target frame and a pet frame attach beside each member's frame,
  the player's included, as CAST-1 and UNIT-1 on Retail; `/pfe debug on` and the `[Init]` line names
  Blizzard raid-style. Result: passed (owner, 2026-11-08)
- **FOREVER-6. Classic party frames.** The same setting off, `/reload` if the frames do not swap → the
  elements attach to each party member's classic frame; the player's own have no frame there and sit in
  free placement, as on Retail (#8). (Amended by PFE-8 of the 2026-12-13 issue batch: the player's own now
  attach to the player frame while *Include my own row* is on; FOREVER-21 checks that, and this row keeps
  its sign-off for the party members.) Result: passed (owner, 2026-11-08)
- **FOREVER-7. Edit Mode re-anchors.** Open Edit Mode, move the party frames, and close it → on exit
  every element moves to its member's new position at once, with no error, on both layouts.
  Result: passed (owner, 2026-11-08)
- **FOREVER-8. Two-word names on the target frames.** Have a party member target another player →
  the target frame shows that player's **first name and surname** (a "First Surname" pair), not the first
  name alone; a name too long for the frame ends in an ellipsis inside the bar, before the percent, and
  never runs past the frame. Target an NPC → its name, as on Retail. Clear the target → the frame
  hides. Result: passed (owner, 2026-11-08)
- **FOREVER-9. Pet frames.** With a Hunter or Warlock's pet out → its pet frame shows the pet's name
  and health; dismiss it → the frame hides. Result: passed (owner, 2026-11-08)
- **FOREVER-10. The stand-in out of a group.** Solo, `/pfe unlock` → the stand-in party frame shows
  with the sample's **first name and surname** (FOREVER-18) and the gray *(test)* mark; on the raid-style look (72 px wide)
  the line is cut with an ellipsis inside the frame rather than running past it. Drag it, then
  `/pfe lock` → it goes away. Result: passed (owner, 2026-11-08)
- **FOREVER-11. Range fade.** Walk away from a party member past 40 yards → their elements fade with
  their party frame on raid-style, and to half on classic; walk back → full alpha. Result: passed (owner, 2026-11-08)
- **FOREVER-12. Cast bars.** A party member casts, channels, and is interrupted → the bar fills, drains
  for the channel, and shows the client's interrupted word in the failed color, as CAST-2 to CAST-4 on
  Retail. Result: passed (owner, 2026-11-08)
- **FOREVER-13. Profiles across a full restart.** Create profile `SmokeTest` on the Profiles page, move
  the free-placement group and change a cast bar width, then **exit the client completely** and start
  it again → the same profile is active with both changes. The Profiles page names this character's
  profile key (first name and surname) with no error. Delete `SmokeTest` afterwards. Result: passed (owner, 2026-11-08)
- **FOREVER-14. The default skin per client.** On a fresh profile (Profiles page, **New**), the Skin tab
  reads **WoW Forever** and the HUD and holders wear it. On **Retail**, the same step reads **Ka0s
  Default**. Result: passed (owner, 2026-11-08)
- **FOREVER-15. The launcher and diagnostics.** Right-click the minimap button → the menu titled `Ka0s
  Party Frame Enhanced` with **Enabled** and **Locked**, each working as LAUNCH-4 describes.
  `/pfe diagnostics`, out of combat and in a party → no Lua error, and the report's `client:` line reads
  `version=1.60.1` and `interface=16001`. Result: passed (owner, 2026-11-08)
- **FOREVER-16. Combat.** In a party, on the raid-style layout, pull a dummy → the elements stay with
  their members, a click on a target frame targets that unit, `/pfe` prints COMBAT-1's gray refusal
  and opens no panel, and leaving combat shows no taint warning (`/console taintLog 1` and the client's
  `Logs/taint.log` names no `PartyFrameEnhanced` taint). Result: passed (owner, 2026-11-08)
- **FOREVER-17. The unlock preview's placeholders (TS-6, docs/test-sim/2026-12-09/).** Solo,
  `/pfe unlock` → party1's cast bar shows the Flash Heal icon (not a blank square or a question mark),
  *Preview cast* and `1.2`; the target placeholder at 65% with a skull; the pet placeholder at 80% with a
  skull. Set Cast Bars and Target Frames → Size and position → *Anchor mode* to *Free placement* → your
  own cast bar is a plain *Preview cast* (no *Preview empower*: the empowered cast is Retail's), party2
  to party4 show the channel, can't-be-interrupted and interrupted states as PREV-10 describes, and
  party3's target placeholder reads *Preview target with a long name*, cut with an ellipsis before its
  percent, and party4's the sample hunter's **first name and surname**, cut with an ellipsis
  inside the frame rather than running past it. `/pfe lock`, and set both anchor modes back. Zero Lua
  errors. Result:
- **FOREVER-18. The stand-in's sample name on WoW Forever (RV-PFE, LibKa0s#138).** Solo, `/pfe unlock`
  → the stand-in's name line reads the sample's **first name and surname** (two words, the same sample
  "you" Ka0s test modes use) and the gray *(test)* mark, never your own first name or surname; on the
  raid-style look (72 px wide) it is cut with an ellipsis inside the frame. The bar keeps your own
  class color. `/pfe lock` → it goes. Result: pass (owner-marked 2026-12-16)
- **FOREVER-19. No empowered-cast settings on WoW Forever (PFE-4, ST-04 of docs/settings/2026-12-30/).** Cast
  Bars → Bar → *Fill* ends with *Show spark*, with no *Show empower stages*, and *Cast state colors* holds
  three swatches, *Channel*, *Can't be interrupted* and *Interrupted*, with no *Empowered color*. `/pfe list`
  names neither, and `/pfe set castbar.showEmpowerStages true` → the setting is not found. Watch a party
  member's casts and channels, `/pfe unlock` on and off → no stage mark ever draws. *Failure:* either row on
  the page or in the list, a mark on any bar, or a Lua error naming `UnitEmpoweredStagePercentages`.
  Result: pass (the owner's word, 2027-01-01)
- **FOREVER-20. Show cast target on WoW Forever (PFE-6).** In a party, tick Cast Bars → Text → *Show
  cast target*, and have a member cast a heal on another → **record what the bar shows:** *Spell »
  Target* with the target class-colored, the target uncolored, or the spell's name alone (the client
  answers no target for a party member there). Any of the three is acceptable; record which in
  docs/forever-quirks.md. *Failure:* a Lua error naming `UnitSpellTargetName` or
  `UnitSpellTargetClass`, or a target on the wrong bar. Result: pass (owner-marked 2026-12-16)
- **FOREVER-21. Your own row on the classic party frames (PFE-8).** In a party, Edit Mode's *Use
  Raid-Style Party Frames* off and *Include my own row* ticked → your cast bar, target frame and pet
  frame attach beside your own player frame, as UNIT-12 on Retail, and follow it through an Edit Mode
  move. Untick *Include my own row* → they go. **Record** whether they cover Blizzard's target frame.
  *Failure:* your elements in free placement while included, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **FOREVER-22. Own range check by spell rank (PFE-13).** On a Priest, Paladin, Shaman or Druid, in a
  party, *Out-of-range fade* → *Own range check*: walk out of heal range → the member's cast bar,
  target frame and pet frame dim to their three opacities; walk back → they return. `/pfe diagnostics`
  → `friendly=` names a spell id you know (on a low-level Priest, Lesser Heal's highest rank you have
  trained). Train a new rank of that heal → `/pfe diagnostics` names the new rank's id without a
  `/reload`. **Record** in docs/forever-quirks.md whether the dimming kept working across the rank
  change. *Failure:* `friendly=nil` on a class that knows a heal, no dimming, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **FOREVER-23. Target of target on WoW Forever (PFE-7).** Run UNIT-16 and UNIT-18 on a live WoW
  Forever client. **Record** in docs/forever-quirks.md whether the target of target's name reads on
  `partyNtargettarget` and follows the target's target. *Failure:* no line, a stale name, or a Lua error
  naming `TargetOfTarget.lua`. (Rewritten by PFE-7b: the auras are gone.) Result: pass (owner-marked 2026-12-16)
- **FOREVER-24. Per-unit style on WoW Forever (PFE-5).** Run PANEL-14 and PANEL-15 on a live WoW
  Forever client (Cast Bars and Target Frames are enough). *Failure:* the banner missing, a change on
  one unit reaching another, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **FOREVER-25. The 2026-12-13 batch's preview data on WoW Forever (TS-6, docs/test-sim/2026-12-14/).**
  Run CAST-14, UNIT-17, FADE-11 and PREV-13 on a live WoW Forever client → the cast target and the target
  of target read the samples' **first name and surname** (two words), each cut with an ellipsis inside
  its bar rather than running past it; under *Own range check* party4's three placeholders are dimmed to
  their opacities; and solo on the classic party layout with *Include my own row* ticked, your
  placeholders sit beside your own player frame. *Failure:* a one-word sample name, a name running past
  its bar, party4 at full under *Own range check*, your row missing solo, or a Lua error. Result:
- **FOREVER-26. The window fade on WoW Forever (FF-2, LibKa0s#98).** Run WIN-1 to WIN-7 on a live WoW Forever
  client, solo on either Blizzard layout → the Window tab, the stand-in's fade in, fade out and reversal, 0 s, the
  switch off and the library's windows behave as on Retail. *Failure:* a ramp missing or stuck half-faded, the
  stand-in left up after `/pfe lock`, or a Lua error naming `WidgetsFade.lua` or `StandIn.lua`. Result: pass (owner-marked 2026-12-16)
- **FOREVER-27. The stand-in's fade through combat and a join or a leave on WoW Forever (TS-2, TS-3,
  docs/test-sim/2026-12-16/).** Run WIN-9 and WIN-10 on a live WoW Forever client, solo on either Blizzard layout
  → the same as on Retail. *Failure:* the stand-in left up or half-faded in the fight or beside the real frames,
  placeholders waiting for the fade, or a blocked-action or Lua error. Result: pass (owner-marked 2026-12-17)
- **FOREVER-28. The 2026-12-19 perf run on WoW Forever (PL-R-PartyFrameEnhanced).** Run PANEL-17, PANEL-18,
  DIAG-20 and SKIN-46 on a live WoW Forever client → the same as on Retail; note DIAG-20's figures for
  Forever in the Result (its frames run slower). *Failure:* as for each of the four. Result: owner reported pass (2026-12-25)
- **FOREVER-29. The 2026-12-21 icon crop and kept-tab run on WoW Forever (IR-R-PartyFrameEnhanced).** Run
  INSTALL-4, PANEL-19, PANEL-20, DIAG-21 and SKIN-47 on a live WoW Forever client → the same as on Retail.
  The addon lists no `LibKa0sForever.xml`, so no ForeverDB file loads (`/pfe diagnostics` has no large-load
  line). *Failure:* as for each of the five. Result: owner reported pass (2026-12-25)
- **FOREVER-30. The 2026-12-30 settings review on WoW Forever.** Run PANEL-21, CAST-15 and UNIT-19 on a live WoW
  Forever client → the same as on Retail. *Failure:* as for each check. Result: pass (the owner's word, 2027-01-01)

## Non-English client

What this addon touches that a client translates, enumerated from the code rather than assumed:

- **Localized `_G` reads:** two, both display-only: the client's `INTERRUPTED` and `FAILED` words on
  a stopped cast bar (`modules/CastBars.lua`), with `NS.L` English fallbacks. Nothing parses them. The
  only other `_G[...]` reads are frame names (`ERFPartyHeaderUnitButtonN`, `CompactPartyFrameMemberN`),
  which the client does not translate.
- **Tooltip lines:** none parsed.
- **Display strings where an id exists:** class colors are keyed on `UnitClass`'s second return (the
  class token, `MAGE`), never on the localized name; reaction is `UnitReaction`'s number; the frame
  systems are found by global frame names and the Edit Mode API, never by a label.
- **Strings this addon renders:** spell names and unit names come from the client and are only ever
  displayed; the addon's own words (*Interrupted*, *Failed*, labels) are `NS.L` keys with English
  values until a translation exists.
- **Headers or tokens another tool parses:** the `/pfe perf dump` record, whose keys are fixed English
  identifiers written by LibKa0s-Perf.

Checks:

- **LOC-1. Load on a German client.** Log in on deDE → zero Lua errors, `[PFE]` lines in chat, and the
  settings panel in English (untranslated, as expected). *Failure:* an error frame, or a label that
  reads as a raw key like `L["Frame system"]` (the fallback metatable missing). May be signed off on
  English: every headless case that renders a label exercises the fallback. Result: pass (owner-marked 2026-10-10)
- **LOC-2. Class colors from the token.** With *Use class color* on, have a party member target a
  player whose class has a German name (a *Magier*) → the target frame takes mage blue. *Failure:* the
  stored swatch color instead of the class color, on deDE only (the class was keyed on the localized
  name). Headless stand-in: `Compat.ClassToken` reads `UnitClass`'s second return only, and
  `tests/test_targetframes.lua` colors a `MAGE` target from the token; its mock returns the token for
  both values, so the client is the witness for a translated name. Result: pass (owner-marked 2026-10-10)
- **LOC-3. Spell names and the stop word render whole.** Watch a party member cast a spell whose German
  name has an umlaut or ß (*Blitzschlag*, *Gedankenschlag*) → the name renders without a `?` or a
  replacement box at its end, and the time text has no stray `%s` or `%.1f`. Interrupt a cast → the
  bar shows *Unterbrochen*, not *Interrupted*. *Failure:* a truncated multi-byte character at the end
  of the name (the bar clips by width, never by byte count, so this should not happen), or the English
  word on a German client (the client global was not read). The client is the only witness here: the
  English client has no multi-byte spell names, and its global is the English word. Result: pass (owner-marked 2026-10-10)
- **LOC-4. Frame-system detection.** With party frames shown, `/pfe debug on` → the `[Init]` line
  names the detected system, the same as on English. *Failure:* `frames 'none'` on deDE with party
  frames visibly on screen. May be signed off on English: detection reads no localized string. Result: pass (owner-marked 2026-10-10)

## Pending sign-off

On 2026-10-10 the owner marked every check in this file as passed, recorded on its
`Result:` line as `pass (owner-marked 2026-10-10)`; a check that already carried a dated owner pass
keeps it. A check added or rewritten after that date is listed here until its `Result:` line records
a pass.

On 2026-10-24 the owner reported that every check of the keybindings, settings layout and frame
layering run passed (the LibKa0s v1.77.0 re-vendor's INSTALL-4, the settings layout's PANEL-2, PANEL-3,
PANEL-8 to PANEL-10 and CAST-7, and the frame layering's LAYER-1 to LAYER-4), recorded on each
`Result:` line as `pass (owner, 2026-10-24)`. None is owed.

On 2026-10-30 the owner reported that every check of the skinning rollout, skin overrides and skin
library follow-ups passed (the LibKa0s v1.80.0 and v1.81.0 re-vendors' INSTALL-4, the skinning rollout's
PANEL-2, PANEL-3, PANEL-8 to PANEL-10 and SKIN-1 to SKIN-25, and the skin library follow-ups' rewritten
SKIN-4, SKIN-7, SKIN-8, SKIN-17, SKIN-23 and SKIN-24), recorded on each `Result:` line as
`pass (owner-marked 2026-10-30)`. None is owed.

On 2026-10-31 the owner reported that every check of the skin fonts and feedback run and the font
pickers and skin faces run passed (LibKa0s v1.82.0 and v1.83.0: INSTALL-4, SLASH-1, SLASH-7, SKIN-1,
SKIN-3, SKIN-4, SKIN-6 to SKIN-9, SKIN-24 and SKIN-26 to SKIN-31), recorded on each `Result:` line as
`Owner reported pass, 2026-10-31`. None is owed.

The LibKa0s v1.84.0 re-vendor (2026-10-31) reopens INSTALL-4, and its Result is empty until the owner
runs it. The re-vendor changes nothing else a player sees in this addon.

The re-cut v1.84.0 (2026-11-01) adds PANEL-11, and its Result is empty until the owner runs it.

Owed: SKIN-1, SKIN-4, SKIN-5, SKIN-24, SKIN-25, SKIN-27, PANEL-8, UNIT-9, LAYER-2 and SKIN-32 to SKIN-38 (FS-PF-FLIP, FS-PF-FIX, 2026-11-01). The LibKa0s v1.85.0 re-vendor also reopens INSTALL-4.

Owed from the owner's third smoke round (R3-FRIZ, 2026-11-02): SKIN-39, new; SKIN-4 now names Ka0s Ubuntu for WoW Default and is still owed.

Owed from the owner's fourth smoke round (R4-HUD, 2026-11-03): SKIN-40, new; SKIN-36 now names the HUD's black `icon.border` edge under Ka0s Default.

Owed from the owner's fifth smoke round (R5-RV, 2026-11-03): SKIN-41 and SKIN-42, new. The re-vendor also reopens INSTALL-4.

Owed from the owner's sixth smoke round (R6-RV, R6-PV, 2026-11-04): SKIN-43, new. The re-vendor also reopens INSTALL-4.

Owed from the sixth round's follow-up (R6-PF1, 2026-11-04): CAST-8, new. INSTALL-4 stays owed: the R6-RV2 re-vendor moves only OptionsCompose, which draws nothing new in this addon.

The LibKa0s v1.89.0 and v1.90.0 re-vendors (2026-11-06; the v1.90.0 copy refreshed once, SF2) reopen INSTALL-4. They change nothing else a player sees in this addon apart from one-physical-pixel edges on the library's dropdowns, search boxes, menus and drag strips. The owner's in-game pass of that run's collection checks (Ka0sAddonsCommonTasks `docs/2026-11-06-REVENDOR_LIBKA0S_V1_89/06_SMOKE_TESTS.md`, SM-01 and SM-09, 2026-11-06) covered every addon's reload and panels; INSTALL-4's own icon checks were not part of that pass and are owed.

The WoW Forever port (W2-PF-01, 2026-11-08) adds FOREVER-1 to FOREVER-16, all owed, and re-vendors
LibKa0s v1.94.0, which reopens INSTALL-4.

The LibKa0s v1.91.0 re-vendor (2026-11-06, FU-RV-PFE) reopens INSTALL-4. It changes nothing a player sees in this addon: the line-chart pixel change touches a widget this addon does not draw, and the four peels (CorePixel, WidgetsDropdown, SkinPaintHud, SkinAceConfirm) move code with no member or behavior change. The owner's in-game pass of that run (Ka0sAddonsCommonTasks `docs/2026-11-06-FOLLOWUPS_V1_91/`, SM-1 and SM-2, 2026-11-06) is recorded there; INSTALL-4's own icon checks are owed.

On 2026-11-02 the owner reported that every check on the smoke lists of the full skinning run and its smoke feedback batch (Ka0sAddonsCommonTasks `docs/2026-11-01-FULL_SKINNING/` and `docs/2026-11-01-SMOKE_FEEDBACK/`) passed, apart from DpsRace's clock font, the skinned look of the AceGUI Dropdown and the Ka0sMedia_Font and Ka0sMedia_Statusbar pickers, FadeNineSlice and IconBorder (`docs/2026-11-02-SMOKE_ROUND3/`, R3-SMOKE). Passed, recorded on each `Result:` line as `Passed (owner, 2026-11-02)`: INSTALL-4, LAYER-2, PANEL-8, SKIN-1, SKIN-5, SKIN-24, SKIN-25, SKIN-27, SKIN-32, SKIN-33, SKIN-34, SKIN-35, SKIN-37, SKIN-38 and UNIT-9. Failed, re-opened as R3-L3 (IconBorder's 1 px outline and zoom) and recorded as `Failed (owner, 2026-11-02): re-opened as R3-L3`: SKIN-36. Still owed: SKIN-4, whose expected result the third smoke round itself changed after the owner's run.

On 2026-11-08 the owner reported that every check of the WoW Forever port (W2-PF-01, Ka0sAddonsCommonTasks `docs/2026-11-07-WOW_FOREVER_PORT_STEP5/04_WAVE2_SMOKE.md`) passed, with a Retail sanity pass: FOREVER-1 to FOREVER-16, each recorded on its `Result:` line as `passed (owner, 2026-11-08)`.

The LibKa0s v1.108.0 re-vendor (SD-RV-PFE, 2026-11-20; Ka0sAddonsCommonTasks
`docs/2026-11-20-LIBKA0S_94_97_99_100/`) reopens INSTALL-4 and adds SKIN-44, owed. The skin-defaults item (SD-SK-PFE)
adds SKIN-45, owed.

On 2026-11-24 the owner reported that all three passed (run SKIN 11-20 of the owner's smoke sheet, a copy of
`Ka0sPendingSmoke-2026-11-23.csv`), recorded on the owner's word on each `Result:` line: INSTALL-4, SKIN-44 and
SKIN-45, `passed (owner, 2026-11-24)`.

The feedback batch (FB-PFE-01 of Ka0sAddonsCommonTasks `docs/2026-11-24-FEEDBACK_BATCH/`, LibKa0s v1.112.0, standard
v2.119.0's options-ui-§17 "A preview shows a class") re-vendors LibKa0s v1.112.0, which reopens INSTALL-4, gives the
preview the player's class on the cast, target and pet bars, and repaints the cast bars' class-following colors on a
roster change: it adds CAST-9 and CAST-10, owed. The re-vendor also drops High Contrast's HUD shadow to 1, -1 and turns
the library copy window into a companion with the close alone.

The feedback batch's round 2 (FB2-PFE-01 of Ka0sAddonsCommonTasks `docs/2026-11-24-FEEDBACK_BATCH/R2_SMOKE_FEEDBACK.md`,
LibKa0s v1.113.0, standard v2.120.0) re-vendors LibKa0s v1.113.0 (Sim 5, WidgetsDropdown 4), which reopens INSTALL-4.
It adds no check: this addon runs no sim, so no step panel opens from it; its dropdowns are the settings panel's
AceGUI pullouts and the launcher's client menu, both outside skinning-§4's *A selected entry reads apart*; and it
draws no sample person (the preview's labels and the stand-in's own name are unchanged), so nothing a player sees moves. The library's re-cut of v1.113.0 (FB2-PFE-02: a selected row is Ka0s Default's gold in every skin)
moves only WidgetsDropdown, whose menus this addon does not draw, so it adds and amends no check either.

The LibKa0s v1.124.0 re-vendor (RV124-PFE of Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`, kit
revision 68) adopts nothing: the owner declined `W.DropRecord` and the DragHandle place spec does not apply to this
addon's hand-built unlock ([revendor/2026-12-01-v1.124.0/](revendor/2026-12-01-v1.124.0/03_DECISIONS.md)). The moved
library files add members this addon does not call (the icon chooser, `Core.PixelSize`, a fourth banner act), so it
adds and amends no check, and the run's collection smoke list owes this addon none.

The LibKa0s v1.124.1 hotfix re-vendor (RV1241-PFE of Ka0sAddonsCommonTasks `docs/2026-12-02-LIBKA0S_V1_124_1_HOTFIX/`,
kit revision 68) moves only the private number readers of WidgetsDragPlace, the six Feed files and Callout, so a secret
number no longer raises when it is compared. This addon looks up none of those modules and adopts nothing
([revendor/2026-12-02-v1.124.1/](revendor/2026-12-02-v1.124.1/05_SUMMARY.md)), so it adds and amends no check.

The 2026-12-08 collection sweep's PFE-3 (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`) turns every truth
test on a possibly secret cast name, texture, health percent and raid-marker index into a comparison with nil
([midnight-quirks.md](midnight-quirks.md), the vendored §2). A mock cannot trap a truth test, so the proof is in game:
CAST-5 and UNIT-2 are owed again, in a dungeon on Retail 12.1.5 with zero Lua errors. Their `Result:` lines keep the
2026-10-10 pass until the owner re-runs them.

The sweep's PFE-10 restates INSTALL-4 against the provenance line (the tag alone, no per-file minor list) and
against all twelve icons the `LibKa0s icons:` line declares, each with where it draws (it named five before,
issue #17). That reopens INSTALL-4: its `Result:` is pending until the owner runs it.

The LibKa0s v1.129.0 re-vendor (RV-PartyFrameEnhanced of the same sweep, kit revision 72, settling PFE-15) moves ten of
the thirteen majors this addon looks up (all but Compat, Env and Media), with no member, signature or floor change under any of them, and adds six files this addon
does not load a surface from (Recipes, Export, the icon browser's lease). It keeps INSTALL-4 open against the new tag.
The Skin facade gains `Escape` (minor 19), and the library-absent facade carries it too. The stand-in's gray *(test)*
mark now draws through it (`modules/StandIn.lua` `testMark`): the live library's `Escape` in a normal build, the
facade's when the library is absent. The bytes are unchanged: `test_standin`'s "(test) mark reads the skin's text.muted"
case pins them under Ka0s Default and Ember with the old formula's output, and the parity case "the degraded Skin
facade's Escape writes the library's bytes" holds the facade's copy to the library's. No row needs a re-run for it:
the stand-in mark rows (PREV-6, SKIN-45 and FOREVER-10) look for
the same gray, and the same skin color after a switch, that the old code drew, and no row runs a library-absent build
([revendor/2026-12-08-v1.129.0/](revendor/2026-12-08-v1.129.0/01_DELTA.md)).

The test and sim mode re-look of 2026-12-09 ([test-sim/2026-12-09/](test-sim/2026-12-09/04_PLAN.md), Phase 2b) makes the
unlock preview draw one cast state per cast bar and one target reaction per target frame, with the library's sample
hunter on party4's target. It adds PREV-10, PREV-11 and FOREVER-17, all owed. It amends CAST-9's expectation, whose
Result was already owed: only the plain-cast bar follows the class now. PREV-1 keeps its sign-off, because its steps
and expectation are unchanged (every bar is still drawn full, the target at 65% with a skull, the pet at 80%).

The LibKa0s v1.130.0 re-vendor (the 2026-12-09 addon polish, kit revision 73) moves two of the majors this addon looks
up: Options (six files) and Sim (three). Under neither does a signature or a floor move. Options gains
`O.RefuseInCombat`, which this addon adopts in its own commit. OptionsFlow 4 now reports a row with no subgroup that
follows a subsection, and no page here carries one. The composed *Use the skin's font* and *Use the skin's texture*
tooltips gain a closing sentence naming *the General page > Skin*, and no row quotes them. Sim adds only an opt-in
panel pin, and this addon builds no simulator. The release keeps INSTALL-4 open against the new tag
([revendor/2026-12-09-v1.130.0/](revendor/2026-12-09-v1.130.0/01_DELTA.md)).

The LibKa0s v1.130.1 re-vendor (kit revision 74) changes only the test kit's runner, which now reads perf rows wider
than five columns. No LibStub minor moves and nothing under `libs/LibKa0s/` changes, so the payload this addon ships is
byte for byte the one INSTALL-4 passed against on 2026-12-10, and that result stands. No row is added or re-opened
([revendor/2026-12-10-v1.130.1/](revendor/2026-12-10-v1.130.1/01_DELTA.md)).

The LibKa0s v1.131.0 re-vendor (the 2026-12-10 perf findings remediation) moves two of the majors this addon looks
up: Perf (minor 18: an empty capture's report prints `(no bucket fired)` under the bucket header) and Options
(OptionsSkinPicker 13, OptionsSkinPickerQueue 3: a player's close of the skin picker settles a profile holding no
skin on the client's default). This addon's profile default is already the client's skin, WoW Forever on Forever and
Ka0s Default on Retail, so a new profile closed with the close mark keeps that skin worn, and
`tests/test_skin_picker.lua` pins it on both clients. TooltipBlock 3 also arrives, and this addon builds no tooltip
block. The payload changed, so the release keeps INSTALL-4 open against the new tag, and SKIN-18's close on a fresh
profile is worth a look on each client
([revendor/2026-12-10-v1.131.0/](revendor/2026-12-10-v1.131.0/01_DELTA.md)).

The 2026-12-13 issue batch's PFE-4 (issue #4) draws an empowered cast's stage marks on Retail, with a new Cast Bars →
Bar → Fill row, *Show empower stages* (on by default). CAST-11 and CAST-12 are new and owed, and FOREVER-19 checks the
row is inert on WoW Forever. PANEL-8's Fill list gains that row after *Show spark*; its other rows are unchanged, so it
keeps its sign-off and CAST-11 checks the new row.

The LibKa0s v1.132.0 re-vendor (the 2026-12-13 issue batch, kit revision 75) moves four of the majors this addon looks
up: Options (OptionsTabs 19, a muted tab no page here sets; OptionsComposeMaster 3, whose *Lock frame* preview tooltip
now reads "placeholder content, or your own content", which PANEL-2's paraphrase still matches), Perf (minor 19: a
capture's context leads with a `client:` line), Sim (minor 9: the sample "you") and Skin (SkinEUI 5, an EllesmereUI
checkbox option this addon does not pass). The stand-in party frame now draws the sample "you" in place of your
character's name (RV-PFE), so PREV-12 and FOREVER-18 are new and owed, PREV-6, SKIN-45 and FOREVER-10 say "the sample
name" where they said "your name" (their steps are otherwise unchanged and keep their sign-off), and INSTALL-4 is
reopened against the new tag ([revendor/2026-12-13-v1.132.0/](revendor/2026-12-13-v1.132.0/01_DELTA.md)).

The LibKa0s v1.133.0 re-vendor (the 2026-12-13 issue batch's M6 minimize rollout, RV133-PFE) moves one file,
DebugLogWindow (minor 6, LK-139): the debug console's title bar gains the stock minimize mark, inward of the
gear, and folds the console to its title bar for the session. This addon builds no titled window of its own, so
it adopts nothing (its frames are HUDs with no title band). The mark's two icons (its minimize and `expand` art) join the
`LibKa0s icons:` line. DIAG-19 is new and owed, DIAG-1's mark list still holds (it names no position), and
INSTALL-4 is reopened against the new tag with fourteen icons
([revendor/2026-12-14-v1.133.0/](revendor/2026-12-14-v1.133.0/01_DELTA.md)).

The 2026-12-13 issue batch's PFE-6 (issue #6) draws the cast's target after the spell's name, with a new Cast Bars →
Text → Shown text row, *Show cast target* (off by default). CAST-13 and CAST-14 are new and owed, and FOREVER-20
records what WoW Forever answers. PANEL-8's Text list gains that row between *Show spell name* and *Show time left*; its
other rows are unchanged, so it keeps its sign-off and CAST-13 checks the new row.

The 2026-12-13 issue batch's PFE-8 (issue #8) attaches the player's row to the player's own frame, `PlayerFrame`, on
Blizzard's classic party layout while *Include my own row* is on; it adds no setting. UNIT-12 and FOREVER-21 are new
and owed. FOREVER-6's expectation for the player's own elements changes with it; its party-member steps are unchanged,
so it keeps its sign-off and FOREVER-21 checks the player's row.

The 2026-12-13 issue batch's PFE-13 (issue #13) turns General → All elements' *Fade with party frames* checkbox into an
*Out-of-range fade* dropdown (Off / Copy party frame / Own range check) with a cast bar, target frame and pet frame
opacity each, under a new *Out-of-range fade* heading. FADE-6 to FADE-10 and FOREVER-22 are new and owed. PANEL-3 (the
tab's layout) and FADE-4 (the switch, now the dropdown) are rewritten and reopened. FADE-1 to FADE-3 and FADE-5 test
Copy party frame, which is unchanged, and keep their sign-off.

The 2026-12-13 issue batch's PFE-7 (issue #7) adds a Target Frames → Auras tab (up to four harmful auras, *Only
dispellable by me*) and a target-of-target line (Text → Shown text), both off by default. UNIT-13 to UNIT-17 and
FOREVER-23 are new and owed. PANEL-9 (the page's tabs) is rewritten and reopened; PANEL-10 now names its five tabs
itself rather than as Target Frames', with no change in the game, and keeps its sign-off.

The 2026-12-13 issue batch's PFE-5 (issue #5) adds a *Style for* banner to Cast Bars, Target Frames and Pet Frames:
one member can carry its own style, stored sparsely per unit, with *Same as others* to drop it. PANEL-14 to PANEL-16
and FOREVER-24 are new and owed. Every feature page's *Defaults* tooltip now ends *each unit's own style included.*,
and PANEL-16 checks what that Defaults drops.

The owner's ruling of 2026-12-14 on PFE-7 removed the target frames' harmful auras (PFE-7b); the target of target
stays. UNIT-13 to UNIT-15 are retired and their numbers not reused. UNIT-17 and FOREVER-23 are rewritten to the
target of target alone, PANEL-9 and PANEL-14 lose the Auras tab, and UNIT-18 (the auras gone, and their stored keys
deleted by the v8 migration, on the client that ran the branch build) is new. All are owed.

The 2026-12-14 test-and-sim re-look ([test-sim/2026-12-14/](test-sim/2026-12-14/04_PLAN.md)) adds preview data for
the batch: under *Own range check* party4's placeholders draw at the three opacities (FADE-11), and solo on the
classic look your row's placeholders sit beside your player frame (PREV-13). FADE-11, PREV-13 and FOREVER-25 (the
batch's preview data on WoW Forever) are new and owed. CAST-14 and UNIT-17 now name their client, Retail; their
steps are unchanged and both were already owed.

The 2026-12-15 fade run (Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/`, LibKa0s#98) re-vendors
LibKa0s v1.134.0 (FF-1) and adds General → **Window** (FF-2): *Fade windows and displays*, *Fade-in duration (s)*
and *Fade-out duration (s)*, on by default at 0.2 s each. The stand-in and the library's windows fade; the cast
bars, target frames and pet frames do not. WIN-1 to WIN-8 and FOREVER-26 are new and owed. PANEL-2 (the strip now
has four tabs) is amended and reopened, and INSTALL-4 is reopened against the new tag
([revendor/2026-12-15-v1.134.0/](revendor/2026-12-15-v1.134.0/01_DELTA.md)). This addon has no folded window and
no hand-built folded mode word, so the fold's marker (FF-3) adds no check.

The 2026-12-16 test-and-sim re-look ([test-sim/2026-12-16/](test-sim/2026-12-16/04_PLAN.md)) checks the stand-in's
fade on the preview's own routes: a combat start while it is up or fading in (WIN-9) and a join or a leave while it
fades (WIN-10), both on Retail, and both on WoW Forever (FOREVER-27). WIN-9, WIN-10 and FOREVER-27 are new and owed.
COMBAT-3 and PREV-9 keep their sign-offs: their steps and expectations are unchanged.

The 2026-12-19 perf run (Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/`, PL-R-PartyFrameEnhanced)
keeps each settings tab once visited (PANEL-17), refreshes an open page's values in place on a lock or unlock
(PANEL-18), times every page draw, tab click and preview start in the debug console (DIAG-20, the figures the
owner reads against the 50 ms and 16 ms budgets) and moves the font preload and the skin picker's faces to idle
time (SKIN-46). PANEL-17, PANEL-18, DIAG-20, SKIN-46 and FOREVER-28 are new and owed.

The 2026-12-21 Item Search redesign and LibKa0s #140+ run (Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`,
IR-RV-PartyFrameEnhanced and IR-R-PartyFrameEnhanced) re-vendors LibKa0s v1.138.0 and reopens INSTALL-4 against it. The
cast bar's spell icon is cropped 0.08 a side through the library (SKIN-47). A first visit to a settings tab draws the
rows above the fold first (PANEL-19), the kept tabs survive a profile change and the banner's unit switch (PANEL-20),
and the library's windows bound their titles (DIAG-21). PANEL-19, PANEL-20, DIAG-21, SKIN-47 and FOREVER-29 are new and
owed. This addon has no player icon zoom setting, so no setting moved.

The 2026-12-28 LibKa0s v1.148.0 re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`, RV-PF;
[revendor/2026-12-28-v1.148.0/](revendor/2026-12-28-v1.148.0/01_DELTA.md)) adds *Tool window scale* to General →
Window (WIN-11) and the default sentence of a composed row's tooltip (WIN-12). Both are new and owed.

The 2026-12-29 LibKa0s v1.149.0 re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-29-ISSUE_BATCH_2/`, R2-PF;
[revendor/2026-12-29-v1.149.0/](revendor/2026-12-29-v1.149.0/01_DELTA.md)) names this addon's own windows in the
*Tool window scale* tooltip (WIN-13), new and owed.

The 2026-12-30 test-and-sim re-look ([test-sim/2026-12-30/](test-sim/2026-12-30/04_PLAN.md)) gives party3's cast bar
and target frame placeholders a long name, so the unlocked view shows where a name is cut. PREV-10, PREV-11, CAST-14,
FOREVER-17 and FOREVER-25 (which runs CAST-14) say so, and are reopened: their Results are blank and owed again.

The 2026-12-30 audit's PFE-39 puts a settings mark beside each free-placement stack's name and opens the feature's page
from it or from a right-click (PREV-14), new and owed.

The 2026-12-30 settings review ([settings/2026-12-30/](settings/2026-12-30/04_PLAN.md)) adds two sliders for how long
an ended cast stays up (CAST-15) and a size for the raid marker (UNIT-19), and leaves the two empowered-cast settings
out on WoW Forever. PANEL-21 reads the tooltips of every tab. PANEL-21, CAST-15,
UNIT-19 and FOREVER-30 are new and owed. PANEL-8, PANEL-9, PANEL-10 (the new rows on the
Cast Bars, Target Frames and Pet Frames pages), FOREVER-19 (now an absence check), PANEL-3, PANEL-12 and UNIT-10 (*Target health update interval*, its
new name and when it grays out, and the new tooltip words) are rewritten and reopened.

The 2026-12-31 settings review, second pass ([settings/2026-12-31-2/](settings/2026-12-31-2/04_PLAN.md)), moves the
default of *Frame strata* to the end of its tooltip (LAYER-5), new and owed.

The 2026-12-31 debug-logging work ([debug-coverage/2026-12-30/](debug-coverage/2026-12-30/04_PLAN.md)) adds DIAG-22
to DIAG-27, new and owed. Its second check ([debug-coverage/2026-12-31-2/](debug-coverage/2026-12-31-2/04_PLAN.md)) adds
DIAG-28, new and owed.

## Release load check

- **REL-LOAD-1. The release build loads clean on each client (releasing-§2.B7).** With Lua errors on
  (`/console scriptErrors 1`, or BugSack), log in to the world on Retail, then `/reload`; repeat on WoW
  Forever. No Lua error and no taint warning at login or after the reload, on either client. **Fail:**
  any Lua error naming this addon or LibKa0s, at login or after the reload.
  Result: Retail: owner reported pass (2027-01-01); Forever: owner reported pass (2027-01-01)
