# Settings review 2026-12-30: findings

## Coverage now

50 elements and knobs. 24 are reached by a settings row (most of the looks through a skin token as well), 3 by a skin
token alone, 1 by a library row, 1 is on the skin gate's allow-list, 1 does not apply, and 20 have no control. Of those 20,
three are worth a setting (SC-1, SC-2) and 17 belong on a fixed-by-design register that does not exist yet (SC-3). The
totals are the same on both clients, except that the two empower-stage lines exist on Retail only.

These are coverage items and not violations: this is the addon's first bundle that covers coverage (options-ui-§25,
*Commencement*).

## Missing (SC)

- **SC-1** (P2). **How long a cast bar lingers.** An interrupted or failed cast stays up in its color for 0.5 seconds
  (`HOLD_TIME`, `modules/CastBars.lua:48`), and every bar then takes 0.3 seconds to fade (`FADE_TIME`, `:49`). *Fade out when
  a cast ends* turns the fade on or off, and nothing changes either time. Half a second is short for noticing in a pull
  that a kick landed. Rule: options-ui-§25 (every duration a player could reasonably want different).
- **SC-2** (P2). **The size of the raid marker.** On target and pet frames it is always as tall as the bar
  (`modules/Element.lua:202`), so 20 px and 14 px as shipped. A player can move it but not size it, and making it bigger
  means a taller bar. Rule: options-ui-§25 (an icon's size is a row).
- **SC-3** (P3). **No fixed-by-design register.** `docs/settings-panel.md` has no `## Fixed by design` section
  (options-ui-§27). The audit of today lists the missing section as PFE-41. What is new here is its content:
  `03_PROPOSAL.md` drafts 13 rows for 17 elements, because some share a row.
- **SC-4** (P2, WoW Forever only). **Two settings that can never do anything there.** *Show empower stages* and *Empowered
  color* (`settings/CastBars.lua:55`, `:61`) are drawn on both clients, and WoW Forever has no empowered casts. The first
  one's tooltip even says "Retail only." Rule: clients-§4 (a feature of one client is absent on the other, "not present and
  inert"; a Forever player's settings panel shows no trace of it).

## Misplaced (SL)

None. Every tab holds rows that change what it is named for, the fixed places are in order, no tab or section passes a
ceiling or falls under the two-line floor, and no control is drawn twice.

## Badly worded (SR)

The addon writes 90 of the 161 drawn tooltips itself, and none says its default (options-ui-§32, #146). The library adds
the sentence to the other 71. Seven of the 90 are palette swatches, where the sentence is optional. The rest each owe one.

### General > All elements

- **SR-1.** *Target health refresh (seconds)* (`general.tickInterval`, `settings/General.lua:292`): the glossary's word for
  this is *interval* (options-ui-§33, #147). Fix: *Target health update interval (seconds)*, 39 characters.
- **SR-2.** The same row is grayed, and says "Needs Update health.", whenever *Update health* is off. It is still read then
  if *Show target of target* is on, because that line is repainted by the same timer
  (`modules/TargetFrames.lua:229` to `:256`). So the pace cannot be changed while it is in use. Rule: options-ui-§22 and §32
  (gray only a row that does nothing). Kind: definition. Fix: gray it only while *Update health* is off and no unit shows
  the target of target. Tooltip: "How often a shown target frame's health is updated. Also the pace of Show target of
  target. A lower value is smoother and costs more. Pet frames follow the game's own health events. Default: 0.2 seconds.
  Needs Update health or Show target of target (Target Frames > Text)."
- **SR-3.** *Cast bar opacity*, *Target frame opacity* and *Pet frame opacity* (`settings/General.lua:259` to `:264`) show 0.5
  where every other opacity in the panel shows 50%. They say "How opaque ..." and not that Master opacity multiplies them,
  which it does. Rule: options-ui-§33 (Opacity), §21 (*Rows a Master row multiplies*). Fix: the percent readout, and "Opacity
  of a party member's cast bar while they are out of your range. Default: 50%. Needs Out-of-range fade set to Own range
  check. Multiplied by Master opacity on the General page > Master controls." The target row keeps "The range is to the
  member, not to their target."
- **SR-4.** Five rows have no default: *Frame system* (Automatic), *Include my own row* (on), *Frame strata* (Match party
  frames), *Out-of-range fade* (Copy party frame) and *Update health* (on).
- **SR-5.** The page's **Defaults** tooltip (`settings/General.lua:471`) leaves the glossary's pattern, which is newer than its
  wording of 2026-12-09. Fix: "Restore every General setting on this profile to its default: Master controls, All
  elements, Window and the Skin tab. Minimap button is not changed."

### Cast Bars, Target Frames, Pet Frames > General

- **SR-6.** *Enable cast bars*, *Enable target frames* and *Enable pet frames* describe what is shown and not what stops
  (options-ui-§33, Enable). Fix, for cast bars: "Turn cast bars on: one for each party member, and for you when your own row
  is included. While it is off, none are shown and no casts are followed. Default: on." The other two follow.
- **SR-7.** *Fade out when a cast ends* and both *Click to target* rows have no default. All three are on.
- **SR-8.** The three **Defaults** tooltips leave the pattern. Fix: "Restore every Cast Bars setting on this profile to its
  default: every tab, and each unit's own style."

### Cast Bars, Target Frames, Pet Frames > Size and position

One function writes these ten rows for all three pages (`settings/ElementRows.lua:45`), so they say "element" where the
page could say what it is.

- **SR-9.** *Width (px)* and *Height (px)* say "Element width in pixels, before Master scale. Dimmed while ...". Rule:
  options-ui-§33 (Width), §21 (Multiplied tail). Fix: "Width of each cast bar, in pixels. Not read while Match party frame
  width stretches it. Default: 140 px. Multiplied by Master scale on the General page > Master controls." The 2026-12-09
  pass left the tail out until the standard settled it, and options-ui-§32 has since made it part of a complete row.
- **SR-10.** *Match party frame width*: "Attached only (dimmed in free placement): ..." is not the *Needs* form. Fix: "Stretch
  each cast bar across its party frame, edge to edge. Width (px) is not read while this does. Default: on. Needs Anchor
  mode set to Attach to party frames."
- **SR-11.** *Anchor point*, *Party frame point*, *X offset (px)* and *Y offset (px)*: "nudge" and "pin" for the glossary's
  *offset* and *anchor*. Fix: "The point of each cast bar pinned to its party frame.", "The point on the party frame it is
  pinned to.", "Horizontal offset from the anchor, in pixels." and "Vertical offset from the anchor, in pixels.", each with
  its default.
- **SR-12.** *Anchor mode*, *Growth direction* and *Spacing (px)* have no default, and the last two leave the pattern. Fix:
  "Which way new cast bars are added to the stack. Default: Down." and "Gap between the cast bars in the stack, in pixels.
  Default: 4 px."

### Cast Bars, Target Frames, Pet Frames > Bar

- **SR-13.** *Hostile color*, *Neutral color* and *Friendly color* (`settings/TargetFrames.lua:58` to `:65`) say "Needs Color NPCs
  by reaction." and stay live while it is off, when nothing reads them. Rule: options-ui-§32, #146 (a dependent row is
  grayed; options-ui-§17 allows it for a swatch that is wholly unread). Kind: definition. Fix: gray the three.
- **SR-14.** *Use the skin's color* under Fill, Background and Border, on all three pages, does not say that *Use class color*
  wins over it, though it does (`modules/Element.lua:326`), and has no default. Rule: options-ui-§32 (side effects,
  default). Fix, for Fill: "Draw the fill in the skin's color. Bar color is not read while this is on, and Use class color
  comes first. Default: on." On Cast Bars it names *Normal cast color*.
- **SR-15.** *Show spark*, *Show empower stages* and *Color NPCs by reaction* have no default (all on), and the first two leave
  the *Show* pattern. Fix: "Show a bright edge where the fill ends. Default: on." and "Show a thin mark at the end of each
  stage of an empowered spell (Evoker). Default: on."
- **SR-16.** The four cast state colors and three reaction colors say "Fill color ..." and "Bar color for ...". Fix, by the
  Color pattern: "The color the bar is drawn in while channeling." and so on. They keep no default, as the swatch shows it.

### Cast Bars, Target Frames, Pet Frames > Text

- **SR-17.** The nine rows under *Shown text* (three, four and two) have no default, and most leave the *Show* pattern: "The
  spell's name on the bar.", "The unit's name.". Fix: "Show the spell's name on the bar. Default: on.", "Show the target's
  name on the bar. Default: on." and so on. *Show health percent* is on for target frames and off for pet frames.
- **SR-18.** *Use the skin's color* as SR-14, and *Use the skin's shadow* has no default (on).

### Cast Bars > Icon

- **SR-19.** *Show spell icon* (on), *Icon side* (Left) and *Show shield* (on) have no default, and the two *Show* rows leave the
  pattern. Fix: "Show the spell's icon at one end of the bar. Default: on.", "Which end of the bar the icon sits at.
  Default: Left. Needs Show spell icon." and "Show a small shield on a cast that cannot be interrupted. Default: on."

### Target Frames, Pet Frames > Marker

- **SR-20.** Four rows on each page have no default, the two offsets say "nudge", and nothing says that Master scale
  multiplies them (`modules/Element.lua:203`). Fix: "Show the target's raid marker, when it has one. Default: on.", "The point
  on the bar the marker's center sits on. Default: Top. Needs Show raid marker." and "Horizontal offset from the anchor, in
  pixels. Default: 0 px. Needs Show raid marker. Multiplied by Master scale on the General page > Master controls."

### Checks with no hit

- **Tooltips.** Every drawn row has one.
- **Defaults agree.** Every row's default equals the AceDB default on both clients.
- **Units, ranges, label length.** Every other number has its unit and a usable range. No label is over 40 characters.
- **Names and order.** No tab or section is named for code or by a catch-all.
- **Location texts.** Every page, tab and control they name exists.
- **Live and safe.** Every write goes through the one seam and redraws at once. The combat lock is the library's.

## Upstream items

- **U-1** (LibKa0s, options-ui-§32 and §33). *Background color* says only "The background color.", and the *Skin* tab's rows
  have no default sentence. KickCD's and Ka0s Absorb Tracker's reviews of today already ask the owner to report this, so
  it is not asked again here.

## Side findings

- **The empower events are registered on WoW Forever** (`modules/CastBars.lua:29`), where they never fire. The test and sim
  re-look of 2026-12-26 recorded it. It costs nothing in play. D-4 is about the settings alone.
- **The audit's stale statements** in `docs/settings-panel.md` (PFE-42) and the holders' missing settings mark (PFE-39) are
  not raised again here.

## Taste notes

- *Bar anchor point* on Marker and *Anchor point* on Size and position are two names for close ideas. Each tooltip says
  which point it means.
- *Interrupted color* also colors a cast that failed. Its tooltip says so.

## For another part

None: all three parts ran.

## Carried forward

| Item | Ruling | Reason |
|---|---|---|
| *Show shield* on Icon and not on Bar (2026-12-09, D2) | keep | Icon would fall under two lines. Unchanged. |
| *Match party frame width* under *Position* and dimmed, not hidden (S4) | keep | It sits in its selector's own block. Unchanged; only its words come back, as SR-10. |
| *Target health refresh (seconds)* beside *Update health* (T2) | keep | The place stays. Its name and graying are SR-1 and SR-2. |
| *Frame strata* under *Party frames* (T4) | keep | options-ui-§16 has since said the same: under the frames it layers. |
| The five-page threshold (S5) | closed | v2.129.0 dropped it (options-ui-§4). |
| The Master scale tail (S6) | reopened as SR-9 | The standard it waited for exists since v2.138.0. |
