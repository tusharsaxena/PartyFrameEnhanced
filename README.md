# Party Frame Enhanced (Retail and Forever)

![Interface](https://img.shields.io/badge/Midnight-12.1.7-purple)
![Interface](https://img.shields.io/badge/Forever-1.60.1-brown)
![CurseForge Version](https://img.shields.io/curseforge/v/1698335)
<br>
[![License](https://img.shields.io/badge/License-MIT-orange)](LICENSE)
[![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)](https://github.com/tusharsaxena/WowAddonStandards)
[![Tests](https://img.shields.io/badge/Tests-853%2F853_passing-green)](docs/automated-tests/RESULTS.md)

![Party Frame Enhanced: Cast bars, targets and pets for your party](https://media.forgecdn.net/attachments/2505/273/partyframeenhanced-showcase-webp.webp)

Party frames show you everyone's health. They don't show you what the healer is halfway through
casting, or which mob the tank actually has targeted. Party Frame Enhanced puts that next to each
party member's frame: a cast bar, a small frame for whatever they're targeting, and one for their pet.

It works with Blizzard's party frames (classic or raid-style) and with EllesmereUI's. It figures out
which one you're using and attaches to it. If you'd rather not tie anything to your party frames, any
of the three can live in its own movable stack instead.

- Cast bars change color with the kind of cast. They show a small shield when the cast can't be
  interrupted, and flash red when someone interrupts it. On Retail, an Evoker's empowered spell
  shows a thin mark at the end of each stage. Turn on **Show cast target** (Cast Bars, **Text** tab)
  to see who a spell is aimed at, as in *Flash Heal » Tank*.
- Target frames show the target's name, health and raid marker. NPCs are colored by hostility; turn
  on **Use class color** (Target Frames, **Bar** tab) to color players by class. Click a frame to
  target that unit. **Show target of target** (Target Frames, **Text** tab) adds a line saying who
  the target is targeting.
- Pet frames show the pet's name, health and raid marker, and clicking one targets the pet.
- Nine skins change the look of every bar, frame and line of text in one pick.

Supports Retail and WoW Forever.

## Screenshots

**_See what your party is doing_**

![See what your party is doing](https://media.forgecdn.net/attachments/2505/274/partyframeenhanced-showcase-01-jpg.jpg)

**_Three frames per party member_**

![Three frames per party member](https://media.forgecdn.net/attachments/2505/275/partyframeenhanced-showcase-02-jpg.jpg)

**_Nine skins, one click_**

![Nine skins, one click](https://media.forgecdn.net/attachments/2505/276/partyframeenhanced-showcase-03-jpg.jpg)

## Usage

### Getting started

Install it and join a party. Each member gets a cast bar across the top of their frame, a target
frame just to the right, and their pet's frame below that. Everything starts locked. Type
`/pfe unlock`, or untick **Lock frame** on the **General** page, and every bar and frame fills with
made-up data so you can see what you're arranging. Each member shows a different cast state (a cast,
a channel, one you can't interrupt, an interrupt, and on Retail an empowered cast with stage marks on
your own row), and the target frames show a hostile, a neutral and a friendly target plus a player,
so every color you pick shows up at once. Sample names fill in **Show cast target** and **Show
target of target** when they are on, and with **Own range check** the fourth member is dimmed to the
opacities you set. Solo, you get a stand-in party frame with the first member's bars on it, and on
Blizzard's classic party layout your own row sits beside your player frame; switch a feature to free
placement to see all five. `/pfe lock` brings the real data back. It won't unlock in combat, and a
pull locks it for you.

### The settings pages

The **Cast Bars**, **Target Frames** and **Pet Frames** pages are laid out the same way, so
setting things up goes the same on each.

- Pick what you want. The first box on each page's **General** tab turns that feature on or off.
  The **General** page's **All elements** tab decides whether you get a row for yourself too
  (**Include my own row**) and which party frames to attach to; leave **Frame system** on
  **Automatic** unless you run both Blizzard's frames and EllesmereUI's. The same tab holds **Frame
  strata**, the layer everything draws on, and **Update health** for the target and pet frames.
- Place each feature on its **Size and position** tab. Attached, it sits on each party frame, and
  the anchor points and X and Y offsets nudge it into place. Switch **Anchor mode** to **Free
  placement** and all five go in one stack you drag wherever you want, with a growth direction and
  spacing; `/pfe resetposition` puts every stack back in its default spot. While unlocked, each
  stack has a small gear beside its name; click it, or right-click the name, to open that feature's
  settings page. The tab only shows the settings for the mode you picked.

The **Profiles** page keeps separate setups, and `/pfe profile` lists them or switches to one by name.

### Skins and per-member styles

Start with a skin on the **General** page's **Skin** tab, which sets the texture, border, font, text
shadow and most colors for everything. Then the **Bar** tab holds the fill, colors, background and
border, and the **Text** tab chooses which text is shown and its font. Untick a **Use the skin's**
box there to use your own pick instead. Cast bars get a color for each kind of cast, an **Icon** tab
for the spell icon and the shield, and two sliders on their **General** tab for how long an
interrupted cast stays up and how long a bar takes to fade out. Target frames can color NPCs by how
they feel about you, and target and pet frames have a **Marker** tab for the raid marker and its size.

Give one member a look of their own. **Style for**, above the tabs on each page, picks **All
units** or one member. Pick one and the style tabs change that member alone, and the list marks
them **(own style)**. **Same as others** puts them back on the shared look.

`/pfe skin` opens the skin picker you saw on first login. Pick a skin from its list to preview it on
your bars and frames, and **Apply** keeps it; close the picker without applying and your old skin
comes back. Locked frames unlock while the picker is up so the preview has something to paint; the
eye turns that off and on, and closing the picker puts the lock back. A new install starts on the
Ka0s Default skin on Retail and the WoW Forever skin on Forever. On Forever, names show first name
and surname.

### Fading

When someone wanders out of range, their cast bar, target frame and pet frame dim with their party
frame. **Out-of-range fade** on the **General** page changes that: **Own range check** measures the
range with one of your own spells (a heal, a rogue's Shadowstep, or a resurrect when they are dead;
about 40 yards when you have no spell that fits), and gives cast bars, target frames and pet frames
an opacity each; **Off** never dims them. The stand-in party frame and the addon's windows, such as
the debug console, fade in and out; the **General** page's **Window** tab sets how fast, or turns the
fade off. The same tab's **Tool window scale** makes the debug console, the skin picker and the
addon's other tool windows bigger or smaller.

### The minimap button

The minimap button opens the settings on a left click. A right click gives you **Enabled** and
**Locked** switches, then **Open settings** and **Open skin selector**. You can hide the button on
the **General** page. `/pfe disable` switches the whole addon off without unloading it, and
`/pfe enable` turns it back on.

Everything else is under Settings → AddOns → Ka0s Party Frame Enhanced, which `/pfe` (or `/pfe config`) opens, and
`/pfe help` (or `/partyframeenhanced help`) lists every command.

## How the bars and frames work

In Midnight, a lot of what a party member is doing is secret to addons, a cast's name and timing
included. An addon can hand those values to the game to draw, but it can't read them. Party Frame
Enhanced is built around that, so a pull can't break it.

- When your group or your layout changes, the addon checks the party frames on screen and works out
  which frame shows which party member. It only reads them. It never moves, hides or restyles them.
- Each cast bar, target frame and pet frame gets pinned to the frame showing its party member, or put
  in its feature's stack if that feature is in free placement.
- Cast bars start and stop on the game's own cast events. The bar gets the game's cast timer as it
  is and the game runs the countdown, so the addon never reads the time left. Target frames update
  the moment a member switches target, and their health refreshes a few times a second while
  they're visible. Pet frames follow the pet's health events.

## FAQ

| Question | Answer |
|---|---|
| Does it replace my party frames? | No. It adds to them and never moves, hides or restyles them. |
| Does it work in raids? | No, and that's on purpose. It's party-only: in a raid, or solo, it shows nothing. |
| Does it work with ElvUI, Cell or Grid2? | Not as an attachment yet. Use free placement, which works with any setup. |
| Why can't it hide the target frame when a party member targets me? | The game hides "is that you?" from addons in combat, so the addon has no way to tell. |
| Do I need EllesmereUI? | No. It's optional; without it the addon uses Blizzard's frames. |

## Troubleshooting

| Symptom | Fix |
|---|---|
| Nothing shows next to my party frames | Type `/pfe status`. It writes a short report to the debug console (chat tells you it did) that says which party frames the addon found, which members have a frame, and whether something is switched off. The usual culprits are **General visibility** set to **Never** or the wrong **Frame system** on the **General** page. Solo or in a raid, nothing shows on purpose; `/pfe unlock` shows you what it would look like. |
| My own row is missing | Make sure **Include my own row** is ticked on the **General** page. On Blizzard's classic party layout, which doesn't show you, your row attaches to your own player frame instead. |
| Target or pet frames are missing after someone joined mid-fight | On EllesmereUI and Blizzard's raid-style party frames they should move with their party member straight away; if they fade instead, send `/pfe diagnostics` with a bug report. On Blizzard's classic party frames they come back when combat ends, because the game doesn't let addons move clickable frames in combat. |
| Cast bars or target frames draw over other windows, or hide behind something | By default they sit on your party frames' layer, so whatever covers your party frames covers them too. Pick another layer under **Frame strata** on the **General** page. |
| My bars changed texture and font after an update, or a window asked me to choose a skin | The addon now wears a skin (the picker shows once per profile). Texture, border, font, colors and text shadow follow it unless you untick **Use the skin's texture**, **border**, **font**, **color** or **shadow** on a page's **Bar** and **Text** tabs, which brings back your own picks, kept from before. Cast state, reaction and class colors never follow the skin. Font sizes stay as you set them, though a skin's wider or narrower face draws slightly smaller or larger to fill the same room. **Font flags** start on **From skin**, following the Skin tab's **Font outline**; pick a flag to keep your own. |
| A border I didn't ask for appears, or **Show border** does nothing | Show border is off by default. A skin with no border of its own (**Ka0s Default** among them) draws your **Show border**, **Border style** and thickness. Azeroth, High Contrast, WoW Default and WoW Midnight draw their own border even with Show border off; untick **Use the skin's border** on the same **Bar** tab to use yours. |
| The settings panel won't open, or it's grayed out | It locks in combat on purpose. Try again once combat ends. |
| Something looks wrong and I want to report it | Follow [Reporting a bug](#reporting-a-bug) below. |

## Reporting a bug

- Type `/pfe debug on` and reproduce the bug.
- Type `/pfe diagnostics`.
- If the debug window isn't open, open it with `/pfe debug`. Press **Copy**, copy the entire output, and include it with your bug report.

The report is added after the debug trace in the same window, so one copy carries both.

## Issues and feature requests

Bugs and feature requests are tracked in the
[GitHub issues](https://github.com/tusharsaxena/PartyFrameEnhanced/issues). Please file them there
rather than in comments. That list is the addon's whole backlog, so anything you file there gets seen.

## Version History

| Version | Date | Highlights |
|---|---|---|
| 2.3.0 | 2027-01-02 | - Added a small gear beside the name of each unlocked **Free placement** stack. Click it, or right-click the name, to open that feature's settings page.<br>- Added two sliders to the **Cast Bars** page's **General** tab: how long an interrupted or failed cast stays up, and how long a bar takes to fade out.<br>- Added a **Marker size** setting for the raid marker on target and pet frames. At 0, the default, the marker stays as tall as the bar.<br>- Added a **Tool window scale** setting to the **General** page's **Window** tab. It resizes the debug console, the skin picker and the addon's other tool windows, and leaves your bars and frames alone.<br>- Reworded the settings tooltips to give the default value and name any other setting they depend on. On WoW Forever, the two empowered-cast settings no longer show, because no spell there uses them. |
| 2.2.0 | 2026-12-26 | - A settings tab you have already opened comes back at once when you click it again, and keeps its place when you change profile or pick another member on the banner<br>- Locking or unlocking the frames with a settings page open updates the page where it stands instead of redrawing it<br>- The first-run skin picker and the font list now load a few seconds after the loading screen, so opening either the first time no longer stalls the game<br>- Spell icons on the cast bars are trimmed slightly tighter, the same as in the other Ka0s addons |
| 2.1.0 | 2026-12-17 | - Added a style for each party member. The Cast Bars, Target Frames and Pet Frames pages have a Style for picker, so one member's bar, text and icon can differ from the rest, and Same as others puts them back.<br>- Added Own range check to the out-of-range fade. It measures range with your class's heal or resurrect spell and dims cast bars, target frames and pet frames to an opacity you set for each.<br>- Added stage marks to empowered cast bars on Retail, and a Show cast target option that writes who a cast is aimed at after the spell name, as in Flash Heal » Tank.<br>- Added an optional target-of-target line under each target frame. On Blizzard's classic party layout your own row now attaches to the player frame.<br>- Added a Window tab to the General page that fades the unlock preview's stand-in frame and the addon's windows in and out. The stand-in now shows a sample name instead of your character's. |
| 2.0.0 | 2026-12-13 | - Added WoW Forever support. One download runs on Forever and on Retail.<br>- Added skins. Pick one of nine on the **General** page's **Skin** tab or with `/pfe skin`. A skin dresses the bars, the text and, if you want, the settings panel. The tab can also swap the font, bar texture and outline, or take the look from EllesmereUI, and the **Use the skin's** boxes on each **Bar** and **Text** tab keep your own colors.<br>- Added a **Frame strata** setting. By default the bars and frames now sit on your party frames' layer and no longer draw over windows that cover them.<br>- Reorganized the settings: party frame and health settings share one **All elements** tab, border options moved to the end of each **Bar** tab, and several settings were renamed. Unlocked, each party member shows a different cast and target reaction, so every color you set is visible at once.<br>- Moved the `/pfe status` report to the debug console, blocked the **Reset all settings** confirmation in combat, and cut the work the addon does in a raid, where it shows nothing. |
| 1.2.0 | 2026-10-09 | - When EllesmereUI or Blizzard raid-style frames re-sort your party in combat, target and pet frames now move with them instead of fading until combat ends.<br>- `/pfe profile` lists your profiles and `/pfe profile name` switches to one. A name that doesn't exist is refused with the list (and a did-you-mean if only the case is off), and switching is blocked in combat.<br>- `/pfe diagnostics` turns debug logging on for the rest of the session, and the debug console has a Diagnostics link that runs the same report.<br>- Copying an unlocked profile mid-fight no longer unlocks your frames.<br>- `/pfe status` no longer says "unlocked" twice. |
| 1.1.0 | 2026-09-27 | - When a party member is out of range, their cast bar, target frame and pet frame fade with their party frame. Turn off **Fade with party frames** if you'd rather they didn't.<br>- Raid markers draw above the border, pet frames get their own raid marker, and the marker sits at the top of the bar by default.<br>- The minimap button's tooltip shows whether the addon is enabled and locked. Left-click opens settings, and right-click gives you Enabled and Locked switches.<br>- `/pfe diagnostics` writes a report to paste into a bug report, and the README has a new "Reporting a bug" section.<br>- The Size & Position tab only shows the settings for the placement you picked, and the settings panel stays locked during combat. |
| 1.0.1 | 2026-09-18 | - Fixed the target frame of someone who joins your party while already targeting something: it stayed blank and red until they changed target, and now fills in with the right name and color straight away. |
| 1.0.0 | 2026-09-18 | - First version: cast bars, target frames and pet frames for your party, attached to Blizzard or EllesmereUI party frames or placed freely. |

## Credits

The close, copy, clear, minimize and expand marks on the debug console, the perf panel's close mark,
the skin picker's settings and preview marks, the gear on the free-placement stacks, and the small
marks beside skinned controls, come from [Open Iconic](https://github.com/iconic/open-iconic) by
Waybury, under the MIT license. Only the icons the addon draws are shipped, with the set's license
text beside them.
