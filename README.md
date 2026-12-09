# Party Frame Enhanced

![WoW](https://img.shields.io/badge/WoW-Midnight_12.1.5_and_Forever_1.60.1-purple)
![CurseForge Version](https://img.shields.io/curseforge/v/1698335)
![License](https://img.shields.io/badge/License-MIT-orange)
![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)
![Tests](https://img.shields.io/badge/Tests-720%2F720_passing-green)

Supports Retail and WoW Forever. Party frames show you everyone's health. They don't show you what the healer is halfway through
casting, or which mob the tank actually has targeted. Party Frame Enhanced puts that next to each
party member's frame: a cast bar, a small frame for whatever they're targeting, and one for their pet.

It works with Blizzard's party frames (classic or raid-style) and with EllesmereUI's. It figures out
which one you're using and attaches to it. If you'd rather not tie anything to your party frames, any
of the three can live in its own movable stack instead.

- Cast bars change color with the kind of cast. They show a small shield when the cast can't be
  interrupted, and flash red when someone interrupts it.
- Target frames show the target's name, health and raid marker. Players are colored by class and
  everything else by hostility. Click one to target that unit.
- Pet frames show the pet's name, health and raid marker, and clicking one targets the pet.
- Nine skins change the look of every bar, frame and line of text in one pick.

## Screenshots

**_Live (in a party)_**

![Live (in a party)](https://media.forgecdn.net/attachments/1951/827/partframeenhanced-screenshot-01-png.png)

**_Unlocked (preview, in a party)_**

![Unlocked (preview, in a party)](https://media.forgecdn.net/attachments/1951/828/partframeenhanced-screenshot-02-png.png)

**_Unlocked (preview, solo)_**

![Unlocked (preview, solo)](https://media.forgecdn.net/attachments/1951/829/partframeenhanced-screenshot-03-png.png)

## Usage

Install it and join a party. Each member gets a cast bar across the top of their frame, a target
frame just to the right, and their pet's frame below that. Everything starts locked. Type
`/pfe unlock`, or untick **Lock frame** on the **General** page, and every bar and frame fills with
made-up data so you can see what you're arranging. Each member's bars show a different state (a cast,
a channel, one you can't interrupt, an interrupt, and on Retail an empowered cast on your own), and the
target frames show a hostile, a neutral and a friendly target plus a player, so every color you pick
shows up right away. Solo, you get a stand-in party frame to hang party1's set on; switch an element
to free placement to see all five. `/pfe lock` brings the real data back. It won't unlock in combat, and a pull locks it for you.

Setting it up the way you like takes three steps. The **Cast Bars**, **Target Frames** and
**Pet Frames** pages are laid out the same way, so you do each step once per feature.

- Pick what you want. The first box on each page's **General** tab turns that feature on or off,
  so switch off anything you don't need. The **General** page's **All elements** tab decides whether
  you get a row for yourself too (**Include my own row**) and which party frames to attach to. Leave
  **Frame system** on **Automatic** unless you run both Blizzard's frames and EllesmereUI's. The
  same tab holds **Frame strata**, the layer everything draws on, and **Update health** for the
  target and pet frames.
- Place each feature on its **Size and position** tab. Attached, it sits on each party frame, and
  the anchor points and X and Y offsets nudge it into place. Switch **Anchor mode** to **Free
  placement** and all five go in one stack you drag wherever you want, with a growth direction and
  spacing. The tab only shows the settings for the mode you picked.
- Make it look right. Start with a skin on the **General** page's **Skin** tab, which sets the
  texture, border, font, text shadow and most colors for everything. After that, the **Bar** tab holds the
  fill, the colors, the background and the border, and the **Text** tab chooses which text is shown
  and its font. Untick a **Use the skin's** box there to use your own pick instead. Cast bars get a
  color for each kind of cast, target frames can color NPCs by how they feel about you, and target
  and pet frames have a **Marker** tab for the raid marker.

When someone wanders out of range, their cast bar, target frame and pet frame dim with their party
frame (untick **Fade with party frames** if you'd rather they didn't). The minimap button opens the
settings on a left click. A right click gives you **Enabled** and **Locked** switches, then **Open
settings** and **Open skin selector**. You can hide the button on the **General** page.

`/pfe skin` opens the skin picker. Pick a skin from its list to preview it on your bars and frames,
and **Apply** keeps it; close the picker without applying and your old skin comes back. If your
frames are locked, they unlock while the picker is up so the preview has something to paint; the eye
turns that unlock off and on, and closing the picker puts the lock back the way it was.

Everything else is under Settings → AddOns → Ka0s Party Frame Enhanced, which `/pfe` opens, and
`/pfe help` (or `/partyframeenhanced help`) lists every command.

## How it works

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
| My own row is missing | Blizzard's classic party layout doesn't show you. Use the raid-style layout, EllesmereUI, or free placement. |
| Target or pet frames are missing after someone joined mid-fight | On EllesmereUI and Blizzard's raid-style party frames they should move with their party member straight away; if they fade instead, send `/pfe diagnostics` with a bug report. On Blizzard's classic party frames they come back when combat ends, because the game doesn't let addons move clickable frames in combat. |
| Cast bars or target frames draw over other windows, or hide behind something | By default they sit on the same layer as your party frames, so a window that covers your party frames covers them too. To change that, pick another layer under **Frame strata** on the **General** page. |
| My bars changed texture and font after an update, or a window asked me to choose a skin | The addon now wears a skin, picked on the **General** page's **Skin** tab (the window that asks shows once per profile). The bar texture, border, font, colors and text shadow follow the skin unless you untick **Use the skin's texture**, **border**, **font**, **color** or **shadow** on a page's **Bar** and **Text** tabs. The update puts every profile on the skin once: your own colors and picks are kept and come back when you untick the box. Cast state, reaction and class colors never follow it, and your font sizes stay as you set them: while the font follows the skin, a skin with a wider or narrower face draws the text a little smaller or larger so it takes the same room. **Font flags** start on **From skin**, which follows the Skin tab's **Font outline** (all text, HUD text only, or off); pick a flag to keep your own. `/pfe skin` opens the skin window again whenever you want it. |
| A border I didn't ask for appears, or **Show border** does nothing | Show border is off by default. A skin with no border of its own (**Ka0s Default** among them) draws your **Show border**, **Border style** and thickness. Azeroth, High Contrast, WoW Default and WoW Midnight have their own border, which draws whatever Show border says; untick **Use the skin's border** on the same **Bar** tab to use yours. |
| The settings panel won't open, or it's grayed out | It locks in combat on purpose. Try again once combat ends. |
| Something looks wrong and I want to report it | Follow [Reporting a bug](#reporting-a-bug) below. |

## Reporting a bug

- Type `/pfe debug on` and reproduce the bug.
- Type `/pfe diagnostics`.
- If the debug window isn't open, open it with `/pfe debug`. Press **Copy**, copy the entire output, and include it with your bug report.

The report is added after the debug trace in the same window, so one copy carries both.

## Issues and feature requests

I track bugs and feature requests at
[https://github.com/tusharsaxena/PartyFrameEnhanced/issues](https://github.com/tusharsaxena/PartyFrameEnhanced/issues).
Please file them there rather than in comments. That list is the addon's whole backlog, so anything
you file there gets seen.

## Version History

| Version | Date | Highlights |
|---|---|---|
| Unreleased | Unreleased | - Runs on WoW Forever as well as Retail, from one download.<br>- Skins: pick one of nine on the **General** page's new **Skin** tab, or in the picker that `/pfe skin` opens (it also shows once on each profile). The skin dresses the bars and the text (and the settings panel, if you untick **Ignore settings panel**), and every profile moves onto it once with your own colors and picks kept: untick a **Use the skin's** box on a **Bar** or **Text** tab to get yours back.<br>- The **Skin** tab can also swap the skin's font and bar texture, choose where text gets an outline (**Font outline**), keep the fonts in the game's own look, take the look from EllesmereUI, and copy your choice to your other Ka0s addons. Font lists draw each font in its own face.<br>- New **Frame strata** setting. By default the bars and frames now sit on your party frames' layer, so they no longer draw over windows that cover your party frames.<br>- Unlocked, each party member's cast bar shows a different kind of cast and each target frame a different reaction (or a player), so every color you set shows at once. Solo, **Use class color** in the preview shows your own class.<br>- Settings moved: the **General** page's party frame and health settings share one **All elements** tab, each feature's Border tab is now the end of its **Bar** tab, and **Show spark** moved from the **Icon** tab to **Bar**. The **Text** tab opens with which text is shown.<br>- Settings renamed: Size & Position is **Size and position**, with a **Position** heading, and sizes and offsets end in "(px)". Master alpha is **Master opacity**, Fade out is **Fade out when a cast ends**, Cast color is **Normal cast color**, Health refresh is **Target health refresh**, and the marker's Anchor point is **Bar anchor point**.<br>- The minimap button's right-click menu has **Open skin selector**.<br>- `/pfe status` writes its report to the debug console, where you can copy it.<br>- The **Reset all settings** confirmation can no longer be accepted in combat.<br>- The addon does less work in a raid, where it shows nothing. |
| 1.2.0 | 2026-10-09 | - When EllesmereUI or Blizzard raid-style frames re-sort your party in combat, target and pet frames now move with them instead of fading until combat ends.<br>- `/pfe profile` lists your profiles and `/pfe profile <name>` switches to one. A name that doesn't exist is refused with the list (and a did-you-mean if only the case is off), and switching is blocked in combat.<br>- `/pfe diagnostics` turns debug logging on for the rest of the session, and the debug console has a Diagnostics link that runs the same report.<br>- Copying an unlocked profile mid-fight no longer unlocks your frames.<br>- `/pfe status` no longer says "unlocked" twice. |
| 1.1.0 | 2026-09-27 | - When a party member is out of range, their cast bar, target frame and pet frame fade with their party frame. Turn off **Fade with party frames** if you'd rather they didn't.<br>- Raid markers draw above the border, pet frames get their own raid marker, and the marker sits at the top of the bar by default.<br>- The minimap button's tooltip shows whether the addon is enabled and locked. Left-click opens settings, and right-click gives you Enabled and Locked switches.<br>- `/pfe diagnostics` writes a report to paste into a bug report, and the README has a new "Reporting a bug" section.<br>- The Size & Position tab only shows the settings for the placement you picked, and the settings panel stays locked during combat. |
| 1.0.1 | 2026-09-18 | - Fixed the target frame of someone who joins your party while already targeting something: it stayed blank and red until they changed target, and now fills in with the right name and color straight away. |
| 1.0.0 | 2026-09-18 | - First version: cast bars, target frames and pet frames for your party, attached to Blizzard or EllesmereUI party frames or placed freely. |

## Credits

The close, copy and clear marks on the debug console and the perf panel, the skin picker's settings
and preview marks, and the small marks LibKa0s draws beside skinned controls, come from [Open Iconic](https://github.com/iconic/open-iconic) by Waybury,
under the MIT license. Only the icons the addon draws are shipped. The icons are bundled inside
the LibKa0s payload, with their license text beside them
(`libs/LibKa0s/media/icons/LICENSE-open-iconic.txt`).
