# Architecture — Ka0s Party Frame Enhanced

The engineer's hub. Each section summarizes and links to its topic doc; the design record behind it is
[superpowers/specs/2026-09-15-party-frame-enhanced-design.md](superpowers/specs/2026-09-15-party-frame-enhanced-design.md).
The resume point is this document and the repo's GitHub issues: the v0.1.0 build plan under
[superpowers/plans/](superpowers/plans/) is history, not a live ledger.

## Overview

Party Frame Enhanced adds a **cast bar**, a **target frame** and a **pet frame** for the player and
party1–party4. Each feature either attaches its five elements to the party frame currently showing
each unit — Blizzard classic, Blizzard raid-style or EllesmereUI, detected by a provider layer — or
stacks them in one movable free-placement group. Every element fades with its party member's frame
when that member is out of range (`modules/RangeFade.lua`). What it deliberately leaves out is
[scope.md](scope.md).

It runs on Retail Midnight and WoW Forever from one codebase (Interface 120105, 16001); see
[Per-client features](#per-client-features).

It is **party-only**: solo or in a raid it shows nothing and registers no unit event; only the wiring
that notices a party forming stays, and its roster handlers return early there. `/pfe unlock` previews
it anyway, on the real party frames in a party and on a stand-in party frame out of one
([the design](superpowers/specs/2026-09-15-test-mode-design.md)).

Substrate: Ace3 (AceAddon, AceEvent, AceTimer, AceConsole, AceDB, AceGUI, AceConfig + AceDBOptions
for the Profiles page only), LibSharedMedia-3.0 for the media lists (every media picker is LibKa0s's own, `Ka0sMedia_*`),
and **LibKa0s** vendored whole at the tag `CLAUDE.md`'s provenance line names, except `media/icons/`, which is pruned to the `LibKa0s icons:` line under it (library-stack-§7), plus **LibDataBroker-1.1** and **LibDBIcon-1.0** for the
launcher. The addon consumes thirteen LibKa0s majors through one setup file each — Media
(`core/MediaSetup.lua`), Env (`core/EnvSetup.lua`), Core (`core/CoreSetup.lua`), Skin
(`core/SkinSetup.lua`, [§ Skins](#skins)), Compat
(`core/Compat.lua`, the `IsSecret` guard and the `UnitCharacterName` reader), Bus (`core/Bus.lua`), Lifecycle
(`core/LifecycleSetup.lua`), Perf (`core/PerfSetup.lua`), DebugLog (`core/DebugLogSetup.lua`),
Launcher (`core/LauncherSetup.lua`), Schema (`settings/Schema.lua`), Slash (`settings/Slash.lua`)
and Options (`settings/OptionsSetup.lua`). **Pool, Item and Widgets are vendored, not wired**: fifteen elements
are created once at enable and never churn (so no pool), the addon handles no items, and it orders
nothing (so no reorder list). **Glow and Sim are vendored, not wired** either: nothing here glows, and
secure unit frames cannot show made-up units, so there is no simulator (LibKa0s#54). **Schema was adopted last** (#14): it waited on the library's
`writeThrough` list (Schema minor 2), without which a library-less load, whose Master controls
composer is hollow, would have stopped `/pfe enable`, `/pfe disable` and `/pfe lock` from writing.

Build status: v1.2.0 is the latest release (2026-10-09), gated on the release run
[automated-tests/20261009-191745/](automated-tests/20261009-191745/ANALYSIS.md). What v1.2.0 adds over
v1.1.0: target and pet frames follow an in-combat re-sort of the EllesmereUI or Blizzard raid-style party
frames through SecureFollow instead of fading until combat ends; `/pfe profile` lists the profiles and
`/pfe profile <name>` switches through the library's `CliProfile`; `/pfe diagnostics` turns debug logging
on for the session and the console carries a Diagnostics link; a profile adopted unlocked in combat is
relocked instead of previewed; `/pfe status` prints one unlocked flag. v1.1.0 (2026-09-27) was gated on
[automated-tests/20260927-030324/](automated-tests/20260927-030324/ANALYSIS.md). v1.0.1 shipped with the
offline perf pass, the release-candidate record, the first standards audit, the in-game smoke pass and
the first party perf captures done. What v1.1.0 added over v1.0.1: every element fades
with its party member's frame when they are out of range; the raid marker draws above the border,
pet frames get one, and its default anchor is Top; the Size & Position section draws only the
placement block the anchor mode uses; the launcher shows a status tooltip, opens settings on a left
click and an Enabled / Locked options menu on a right click; `/pfe diagnostics` writes a
diagnostics report for bug reports. LibKa0s is re-vendored whole (v1.62.0 in the release, and since
then the tag `CLAUDE.md`'s provenance line names), except `media/icons/`, which is pruned to the
`CLAUDE.md` `LibKa0s icons:` line (library-stack-§7), and what each re-vendor brought and what this
addon adopted from it is recorded per tag under [revendor/](revendor/).

### The WoW Forever port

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
  one-value read shows the first name alone. The target and pet labels, the stand-in's name and the
  target and pet debug lines read `Compat.UnitCharacterName` (LibKa0s-Compat-1.0 minor 4), which answers
  "First Surname" where `RegionalUniqueNamesEnabled()` is true and UnitName's own name elsewhere. A pet
  or an NPC has no surname and reads as before. The target and pet labels sit between the bar's left
  edge and the percent with word wrap off (`modules/Element.lua`), and the stand-in's name is now
  anchored across its health bar the same way, so a two-word name too long for the frame is cut with an
  ellipsis instead of drawn past it.
- **The default skin** (skinning-§2): a fresh profile wears WoW Forever on Forever and Ka0s Default on
  Retail (`NS.DEFAULT_SKIN`, `core/SkinSetup.lua`, from LibKa0s v1.94.0's `Skin:DefaultSkin()`).

## Module Map

Forty-one files load, in the fixed folder order `libs → locales → core → defaults → modules →
settings`. The load-bearing positions are Namespace (publishes `NS.PREFIX`), MediaSetup before
Constants (`FONT_MONO`), CoreSetup before anything that prints, SkinSetup after CoreSetup and before
PerfSetup, DebugLogSetup, every module and General (it registers the skin owner at file load and
publishes `NS.Skin` and the skin rows' values), LifecycleSetup before PerfSetup (which requires the latch),
PerfSetup before every module that captures `NS.Perf`, DebugLogSetup after its three inputs, Providers first among the modules, RangeFade before the features that parent to it, Element
and UnitButtons before the features that capture them, SecureFollow after Providers and the target
and pet features, StandIn before Preview and Preview after every feature, Schema before
every settings file, OptionsSetup and ElementRows before every page, and the pages from General down,
whose order is the settings sidebar's; the TOC comments each one and
`tests/test_loadorder.lua` pins the ones a mistake would break silently. Full table:
[module-map.md](module-map.md).

### Per-client features

The addon serves Retail and WoW Forever (clients-§1; the roster's Clients value is `Retail · Forever`).
**All features serve both clients.** No module, settings page or tab, slash verb, launcher entry, key
binding or event registration carries a `clients` declaration, and the addon never asks which client it
is on. It ships no seed list (clients-§5). The headless suite runs under both kit profiles (clients-§6),
and the kit's missing-globals suite checks the tracked source against both clients' API sets.

What the WoW Forever port checked and changed is in [The WoW Forever port](#the-wow-forever-port).

## Settings Schema

One schema (`settings/Schema.lua`) drives the panel, the CLI and the resets, and **one write seam** —
`NS.SetByPath` — carries every write to a schema path: the panel (the Options descriptor's `set` /
`applyDefault`), `/pfe set`, `/pfe lock`/`unlock` and every reset. **The seam is the library's**:
`settings/Schema.lua` builds one `LibKa0s-Schema-1.0` instance over `NS.Schema` and binds the host
names onto its members (`NS.SetByPath = inst.Set`, `NS.FindSchemaRow`, `NS.ApplyDefault`, `NS.Bulk`,
the reset count, `NS.ValidateSchema`). A write to a path no row declares is refused, never stored.
The seam asks the row's `validate` first (the lock refuses an unlock in combat there, before
anything is stored, and prints its own one line), then stores a copy of the value, logs one `[Set]`
line (one per bulk act, counting only the rows that changed), runs the row's `onChange`, and
publishes `CONFIG(<section>)` through the descriptor's `announce`.

**`writeThrough = { "enabled", "locked" }`** (options-ui-§1 route (a)). On a library-less load the
Master controls composer is hollow, so those two paths have no row, yet `/pfe enable|disable`
(`runEnabled`), `/pfe lock|unlock` (`runLock`) and `modules/Preview.lua`'s `forceLock` (the combat,
master-switch and perf re-lock) still write them. The instance and the host's degradation stub take
the same list: a listed row-less path is stored raw, with no row's `onChange` and no CONFIG; any
other row-less path is refused. On a full load the composed row takes the write as usual. The stub
(`HostSchemaStub`, copied from the library's reference stub) is write-completing and log-silent;
`tests/test_surface_parity.lua` pins it against the live instance and the library.

- **The skin rows:** `skin.source`, `skin.skin`, `skin.ignorePanel`, `skin.ignoreFonts`,
  `skin.font`, `skin.texture`, `skin.outline` and `skin.pickerSeen`, General's Skin tab (key `Appearance`). They
  are schema rows like any other, written only through `NS.SetByPath`, but `skipRender`: the
  library's tab draws them ([§ Skins](#skins)).
- **Structural registries:** none. The player creates and deletes nothing.
- **Named non-setting state:** `castbar.position`, `target.position` and `pet.position` — each
  feature's free-placement anchor, written only by a drag. Owner: `modules/Anchor.lua`; writers: its
  drag-stop handler and `Anchor.ResetPositions` (the *Reset position* button, `/pfe resetposition`).
- **Session-only rows:** `state.debugConsole` (the console window's visibility) — one row, not two.
  `state.testMode` was the second until options-ui-§15 exempted this addon from the Test mode row:
  unlocking already is its preview.
- **Global rows:** `global.minimap.shown` (the launcher's minimap button) — stored, not session-only,
  but in the **account-wide** store rather than the profile, because launcher-§3 fixes LibDBIcon's own
  table there. `settings/General.lua` stamps the row's own `get`/`set` onto the composed row by path
  (as it does the console row's), inverting the row's SHOWN sense onto LibDBIcon's stored
  `global.minimap.hide` and calling `NS.Launcher:SetShown`; the library honors a row's own storage
  ahead of the profile. The path reads in the row's own sense (launcher-§3) and is a CLI name only:
  no `shown` key is ever stored (anti-pattern #81). `NS.IsGlobalSetting` names it: the validator
  skips its resolution check (the path is not a storage path; the storage default is pinned by a
  test instead), and the profile-reset count skips it. **A global row survives every reset the
  panel ships** — *Reset all settings* and a page's own **Defaults** button — because launcher-§3
  makes that a property of the setting. The instance's `resetExempt` refuses it inside the bulk
  bracket both panel resets open, and Reset All's `skipRestoreAll` vetoes it too. `/pfe reset <path>`
  runs outside a bracket and is unaffected.

Shapes, defaults and the migration ladder: [schema.md](schema.md). The panel tree:
[settings-panel.md](settings-panel.md). Profiles: [profiles.md](profiles.md).

## Message Bus

Closed bus on AceEvent messages (`core/Bus.lua`); each receiver registers on its own
`NS.NewBusTarget()`, and every message has exactly one sending file (`tests/test_bus.lua` reads the
source to check).

The stand-down record is **`LibKa0s-Bus-1.0`** (`libs/LibKa0s/Bus.lua`, `docs/api/Bus/version-2-docs.md`
in LibKa0s). `core/Bus.lua` builds one record with `Bus:New{ name, isDown }`, where `isDown` asks
`NS.IsStoodDown` at call time, and keeps the host's names as one-line delegates: `NS.NewBusTarget`
(a tracked target per receiver), `NS.BusStandDown` (events and messages down, the record kept) and
`NS.BusStandUp` (the record replayed as it is now; an entry the client refuses is named on the debug
console). A registration a receiver makes while the addon is stood down is recorded and goes live at
the stand-up. `NS.MSG` is `Bus.Catalog(addonName, {...})`: validated once at load, and strict, so a
mistyped key raises at the call site. The publisher `NS.bus` stays host code. Without the library,
`core/Bus.lua` falls back to the untracked-target stub the Bus document prescribes (see Known
Limitations).

| Message | Sender | Payload | Consumers |
|---|---|---|---|
| `Ka0s_PartyFrameEnhanced_LayoutChanged` | `modules/Providers.lua` | none | Anchor (re-places every feature), CastBars, TargetFrames, PetFrames (re-decide visibility), RangeFade (re-hooks and re-seeds each unit's fade), SecureFollow (wraps the active re-sorting provider's new frames, re-syncs its header) |
| `Ka0s_PartyFrameEnhanced_ConfigChanged` | `settings/Schema.lua` (the write seam) | section: `master` / `general` / `castbar` / `target` / `pet` / `skin` (the Skin tab's rows; only SecureFollow's every-section re-sync hears it, and it changes nothing there: a skin change repaints through `NS.Skin.OnLooksChanged`, not the bus) | CastBars, TargetFrames, PetFrames (their own section, `master`, `general`); Anchor (a feature's section, `master`, `general`); Providers, RangeFade (`general`, `master`); Preview (`general`: re-dresses the stand-in while previewing); SecureFollow (every section: re-syncs its header's attributes, writing only what changed) |
| `Ka0s_PartyFrameEnhanced_VisibilityChanged` | `core/PartyFrameEnhanced.lua` (`NS.PublishVisibility`) | none | CastBars, TargetFrames, PetFrames, RangeFade, SecureFollow |
| `Ka0s_PartyFrameEnhanced_ProfileChanged` | `core/PartyFrameEnhanced.lua` | none | CastBars, TargetFrames, PetFrames, Providers, Anchor, RangeFade, Preview (applies the new profile's lock state; in combat it relocks a profile stored unlocked instead, with the combat re-lock line), SecureFollow |

## Slash Commands

`/pfe` and `/partyframeenhanced`, nineteen verbs in `NS.COMMANDS` — the thirteen reserved ones
(`enable` and `disable` among them, aliases for the `enabled` row and never a second switch, and
`diagnostics`, which writes the report [debug.md](debug.md) describes), the reserved `skin` (the
skin picker on demand, LibKa0s v1.82.0's `O.SkinVerb`) plus
`resetposition`, `lock`, `unlock`, `status` and `profile`. The dispatcher is registered in
`OnInitialize` in either state, so `/pfe` answers while the addon is disabled and the pair is never
one-way (slash-commands-§2). What it answers then is the **whole reserved set, behaving normally** —
and the bare `/pfe` opens the settings panel, which is the case that settled the standard's v2.57.0
reversal of an earlier narrowing. The gate is `LibKa0s-Slash-1.0`'s: `settings/Slash.lua` hands it an
`isEnabled` reader, a `brandName` and the live set (`LIVE_WHILE_DISABLED`, the standard's thirteen reserved verbs plus this
addon's `status` and `profile`, so the report runs while the addon is disabled), and the library refuses everything else on one line it owns the
wording of. `skin` and the three verbs that drive what this addon draws — `resetposition`, `lock`,
`unlock` — are what is left. `profile` keeps its sub-verbs and routes the list and every switch (`profile <name>`,
`profile use <name>`) through the library's `cli:CliProfile` / `cli:ProfileSwitch` (Slash minor 17),
given the store through the descriptor's `profiles` field, so an unknown name is refused and never
created. `status` is this addon's one report verb besides `diagnostics` (debug-logging-§15): its
lines go to the debug console through `NS.DebugLog:Report`, ungated, with the console revealed and
one chat pointer, and without the library the stub prints them in chat with no pointer. Every other
verb's output (acknowledgments, refusals, usage, the help index, `/pfe list`, the profile list) stays
in chat. Table and behavior: [slash-dispatch.md](slash-dispatch.md).

## Launcher

**One object, registered twice** (launcher-§1). `core/LauncherSetup.lua` builds a single
LibDataBroker-1.1 object of `type = "launcher"` through `LibKa0s-Launcher-1.0` and hands it to
LibDBIcon-1.0: LibDBIcon draws the minimap button from it and any broker display (Titan Panel,
ElvUI data texts, Bazooka) draws its own row from the very same object, so there is one `OnClick`,
one icon, one label and one identity.

| | |
|---|---|
| Owner | `core/LauncherSetup.lua` (`NS.Launcher`), an instance of `LibKa0s-Launcher-1.0` |
| Name | `PartyFrameEnhanced`, the **folder** name, on **both** registrations — LibDBIcon keys the button's saved position by it, so a second spelling would drop the angle the player dragged it to |
| Icon | `media/logos/partyframeenhanced.logo.128.tga`, the same file the TOC's `## IconTexture` names (launcher-§4, layout-§4): 128×128, uncompressed 32-bit |
| Label | `Ka0s Party Frame Enhanced` — the **brand name in plain text** (launcher-§1). It is what a broker display prints in its row, beside the other Ka0s addons' rows, so it carries the shared `Ka0s ` prefix and **no escape sequence**. Deliberately not the TOC `## Title` (a Title may carry color escapes) and not the folder name (that is the registration *Name* above); the two are never wired to each other |
| Left click | **always** `NS.OpenOptionsPanel` (`openSettings`), on this addon as on every other, in **either** state (launcher-§2, standard v2.67.0; Launcher minor 4). The settings panel is setup and is where a disabled addon is re-enabled; this click and the bare `/pfe` are the two routes to it |
| Right click | **the options menu**, the client's own context menu built by the library (`MenuUtil.CreateContextMenu`), titled with the label, one checkbox per pair the descriptor passes: *Enabled* (`isEnabled` + `setEnabled` = `NS.SetEnabled`, the `/pfe enable` / `/pfe disable` handler, so the write, the panel refresh and the `enabled = …` echo are the verbs' own) and *Locked* (`isLocked` + `toggleLock` = `NS.ToggleLock`, the seam that drives the `locked` row the Lock frame checkbox and `/pfe lock` / `/pfe unlock` write, holding no copy of that state), then two action rows (Launcher minor 6): *Open settings* (`openSettings`, on every host and never grayed) and *Open skin selector* (`openSkinPicker` = `NS.RunSkinVerb`, the `/pfe skin` handler, offered while `PartyFrameEnhanced` is a registered `LibKa0s-Skin-1.0` owner and grayed while disabled, as the verb refuses then). These are the checkboxes WowAddonStandards' `standards/ADDONS.md` gives this addon. No *Test mode* (unlocking is the preview, options-ui-§15) and no *Show window* (no primary window). **While disabled** the library grays *Locked* — `Locked (enable the addon first)` — and a grayed entry calls nothing, so no SavedVariable is written; *Enabled* stays live. `NS.ToggleLock` keeps its own `cli:DisabledLine()` gate for any other caller. Where the client has no `MenuUtil`, right-click opens the panel instead |
| Tooltip | **drawn by the library** (launcher-§1, Launcher minor 3), on every hover and **while disabled**: `Ka0s Party Frame Enhanced  v<## Version>`, `Enabled: Yes\|No`, `Locked: Yes\|No`, `Left-click: Open settings`, `Right-click: Options menu`. The descriptor only answers its questions (`isEnabled`, `isLocked`, `version` = `NS.Version()`), each read on every show. **No `Test mode` line**: the addon passes no `isTestMode`. No `onTooltipShow`: nothing of the addon's own to add |
| Visibility | one Master-controls row, `global.minimap.shown`, inverting onto LibDBIcon's stored `hide` (see *Settings Schema* → Global rows) |
| Registered | from `addon:OnEnable`, because the library resolves `db.global.minimap` at `Register` time and AceDB builds that table in `OnInitialize`. Idempotent |
| Degradation | no stub. LibKa0s absent → no `NS.Launcher`, and its two callers already guard on it. LibDataBroker or LibDBIcon absent → the library reports it on one line and `Register` answers `false`; neither is a dependency, because LibKa0s is vendored into addons whose `libs/` folders are not identical |

There is deliberately **no** setting that disables the broker object and none that reassigns either
button: a broker display already offers its own per-plugin toggle, and what each button does is the
library's, the same on every addon (launcher-§2), rather than a preference.

## Event Subscriptions

| Event | Where | Why |
|---|---|---|
| `PLAYER_ENTERING_WORLD` | `core/PartyFrameEnhanced.lua` | republish VISIBILITY; on the login or reload entry only, light the first-run skin picker's two-second fuse (`NS.ScheduleSkinPicker`) |
| `PLAYER_REGEN_ENABLED` (a one-shot bus target, armed only while a picker start is held in combat) | `core/SkinSetup.lua` | show the first-run skin picker once combat ends; released the moment it fires, and by the stand-down |
| `PLAYER_REGEN_DISABLED` / `_ENABLED` | `core/PartyFrameEnhanced.lua` | the combat flag; ENABLED flushes the secure-write queue |
| `ADDON_ACTION_BLOCKED` / `_FORBIDDEN` | `core/PartyFrameEnhanced.lua` | log a blocked action blamed on this addon, ungated |
| `GROUP_ROSTER_UPDATE` | `core/PartyFrameEnhanced.lua` | the party-only flip (`NS.Units.InParty`): republish VISIBILITY |
| `GROUP_ROSTER_UPDATE`, `PLAYER_ENTERING_WORLD`, `EDIT_MODE_LAYOUTS_UPDATED`, `PLAYER_REGEN_ENABLED`, `ADDON_LOADED` (EllesmereUI) | `modules/Providers.lua` (AceEvent, own target) | re-resolve the unit → frame map; a roster change only in a party or while the map still holds a frame (the flip out of one), so a steady raid arms nothing (PFE-11) |
| `EditMode.Exit` (EventRegistry callback) | `modules/Providers.lua` | re-resolve after Edit Mode closes |
| `UNIT_SPELLCAST_*` ×13 (per unit, `RegisterUnitEvent`) | `modules/CastBars.lua` | cast bars |
| `GROUP_ROSTER_UPDATE` (AceEvent, the module's own target) | `modules/CastBars.lua` | repaint the class-following colors (`recolorAll`): a member joining, leaving or swapping slots publishes no VISIBILITY (FB-PFE-01); in a party only (PFE-11) |
| `UNIT_TARGET` (per owner, `RegisterUnitEvent`); `PLAYER_TARGET_CHANGED` and `RAID_TARGET_UPDATE` (AceEvent, the module's own target) -- all held only while the feature is on and in a party (`syncEvents`) | `modules/TargetFrames.lua` | target frames. `UNIT_TARGET` never fires for the player's own target, hence `PLAYER_TARGET_CHANGED`; the client does not dispatch unit events (such as `UNIT_NAME_UPDATE`) for compound tokens, so the repeating timer also repaints whole any shown button whose unit was unresolved (nil name) when it was painted -- e.g. a new member's target. Health comes from the same gated repeating timer |
| `UNIT_PET` (owner), `UNIT_HEALTH` / `UNIT_MAXHEALTH` / `UNIT_NAME_UPDATE` (pet token), all `RegisterUnitEvent`; `RAID_TARGET_UPDATE` (AceEvent, the module's own target) -- all held only while the feature is on and in a party (`syncEvents`) | `modules/PetFrames.lua` | pet frames |
| `UNIT_IN_RANGE_UPDATE` (AceEvent, the module's own target; registered only while the fade is on, in a party, on Blizzard's classic frames) | `modules/RangeFade.lua` | the classic frames' own range check: `PartyMemberFrame` never fades for range, so there is nothing to copy. On EllesmereUI and raid-style frames the fade comes from post-hooks on each member frame's `SetAlpha` / `SetAlphaFromBoolean` instead, and no event is registered |
| `PLAYER_REGEN_DISABLED` and `GROUP_ROSTER_UPDATE`, both only while preview is on (`listen(on)`) | `modules/Preview.lua` (AceEvent, own target) | re-lock before lockdown, so nothing clickable survives into the fight; switch between the stand-in and the real party frames |
| `PLAYER_REGEN_ENABLED` (armed only while a secure write is queued) | `core/PartyFrameEnhanced.lua` (AceEvent, its own target: not the addon object, not the bus) | finish a secure write the stand-down could not make under lockdown. **The one registration a disabled addon keeps** (slash-commands-§7), and it is released the moment it fires |

Every row in this table registers through `NS.SafeRegisterEvent` / `NS.SafeRegisterUnitEvent` /
`NS.SafeRegisterEvents` (LibKa0s-Core minor 8, published in `core/CoreSetup.lua`), so a name the client
refuses costs only itself and lands once in `NS.RejectedEvents`, which the `/pfe status` report names
(events-frames-taint-§1; `docs/midnight-quirks.md`).

**Every registration in this table except the last comes off while the addon is stood down** — for
either reason. Not gated: unregistered. See *The disabled state is total* below.

The unit events above are registered only in a party (the party-only rule): each feature's
`syncEvents` re-runs on VISIBILITY, which the roster flip republishes.

Lifecycle, roster and Edit Mode events use AceEvent, each module on its own target. The per-unit
game events are registered with `RegisterUnitEvent` on each element's own frame, so the client filters
by unit in C rather than dispatching every unit's event into Lua. That is not a deviation from
events-frames-taint-§1: the registrations sit on the elements themselves, not on frames made for
events, as the standard's v2.63.0 changelog (item 5) ruled when it retired this addon's register row.

## The disabled state is total

**Disabled means the addon is not running.** Not hidden, not quiet, not skipping a repaint — not
running (slash-commands-§7, anti-pattern #85). A player who unticks *Enable Party Frame Enhanced*
has asked for the same outcome they would get by unticking the addon in Blizzard's own AddOns list,
minus the `/reload`.

### One latch, two named holds

`core/LifecycleSetup.lua` builds one `LibKa0s-Lifecycle-1.0` instance. The addon is stood down
whenever **at least one** hold is taken and stands up only when the **last** one is released.

| Hold | Taken by | Lifetime |
|---|---|---|
| `disabled` | the stored `enabled` path — the Master-controls checkbox, `/pfe enable`, `/pfe disable`, `/pfe set enabled`, and an AceDB profile switch, all through `NS.ApplyEnabled` | **persisted**; surviving a `/reload` is the whole point of the setting |
| `perf` | `LibKa0s-Perf-1.0` itself, for the capture's suspended arm. The host never writes it | **session-only**, never persisted |

Releasing one hold **never** stands up an addon the other is still holding down, and that is the one
sentence the latch exists for: `/pfe disable` and `/pfe enable` are both live, so a player can use
either *during* a suspended perf arm. A resume that called a bare stand-up would bring the addon back
mid-capture and silently ruin the run. There is no `:StandUp()` member to call.

`NS.Perf.suspended` is a **view** of the latch, not a second copy; the library refuses a write to it.
`NS.IsStoodDown()` is the one question every show ladder asks.

### What stands down

`NS.StandDown` (`core/PartyFrameEnhanced.lua`), in this order, and the order is load-bearing:

1. the lifecycle events come off the addon object, and the first-run skin picker comes down
   (`NS.HideSkinPicker`: a shown picker closed without marking it seen, a held start, a lit login
   fuse and the one-time skin notice's combat retry dropped), so it comes back on the next login the
   addon stands up for;
2. every module's `Suspend` runs — every `RegisterUnitEvent` on every element frame actually
   **unregistered**, every timer and `OnUpdate` canceled, and the ten target and pet buttons' secure
   visibility state drivers **unregistered** (`UnitButtons.Release`), not replaced with `"hide"`:
   at once out of combat, deferred to `PLAYER_REGEN_ENABLED` in combat. A feature that is merely
   switched off keeps its `"hide"` driver; only the stand-down releases it. Providers also
   unregisters its `EditMode.Exit` EventRegistry callback, cancels its queued next-frame resolve and
   the burst's 0.1 s and 0.5 s follow-ups, and its resolve burst arms nothing while suspended. Every
   one-shot the addon arms is a cancelable handle (`C_Timer.NewTimer` or AceTimer), never a
   `C_Timer.After`, which returns none and would fire on a stood-down addon (PFE-1).
   SecureFollow gates every in-combat follow off (`<f>-live` false, `pfe-provider`
   `"none"`) and unwraps each member frame where its wrap is the outermost; where another addon
   wrapped the same script after it, that wrap is restored and ours stays attached, gated off (the
   `slash-commands-§7` row under Documented deviations). That restoring re-wrap runs through
   `xpcall` with `geterrorhandler()`, as the wrap itself is guarded: a refusal is reported, never
   discarded, and the unwrap pass goes on to the next frame;
3. `VISIBILITY` is published, so every element's show ladder re-decides and answers no **at the
   source** — a hidden frame comes back on a combat transition or a settings change, so hiding
   imperatively is not enough;
4. every bus receiver is unregistered, events and messages both (`NS.BusStandDown`, `core/Bus.lua`).

A handler that merely early-returns does **not** satisfy any of this. An early return means the addon
did not stop watching, it stopped reacting, and it still pays the dispatch the player switched it off
to stop paying.

Secure work — a state driver, `SetAttribute`, a `SetPoint` on a secure button — is refused under
combat lockdown, so a stand-down that lands in combat holds the write pending and finishes it on
`PLAYER_REGEN_ENABLED`. That listener lives on its own AceEvent target (not the addon object, whose
`PLAYER_REGEN_ENABLED` is `OnLeaveCombat`, and not a bus target, which the stand-down releases), is
armed only while something is queued, and unregisters itself the moment it fires.

### What survives, because it is setup

The chat command registration, the dispatcher and the `COMMANDS` table; the settings-category
registration and the panel body; the AceDB handle, the single write seam and AceDB's
`OnProfileChanged` / `OnProfileCopied` / `OnProfileReset` callbacks (a profile switch can flip
`enabled` with nothing else touched, so `adoptProfile` re-evaluates the latch before it publishes
anything); the launcher's registration; and the skin owner's registration with `LibKa0s-Skin-1.0`
(its recorded frames and `OnLooksChanged` listeners, so a skin picked while the addon is off is worn
when it stands up). None of these is a feature, and keeping them live costs
nothing the stand-down was trying to reclaim.

### Standing back up

`NS.StandUp` replays the bus registrations, re-registers the lifecycle events, re-reads the combat
state, flushes any deferred secure write and runs every module's `Resume` — rebuilding from the
settings **as they are now**, never from a snapshot taken on the way down (performance-§6). A setting
changed while the addon was off comes back correctly.

### The evidence

`tests/test_disabled.lua` is the conformance suite slash-commands-§7 requires, and every negative
assertion in it reads the **registration set** out of the kit's recording mock rather than a
handler's return value — a suite written against an early return cannot tell a draw gate from a
stand-down. It carries the falsification comments on the three negative steps, and all three were
proven red by mutation: dropping the teardown from `NS.StandDown`, a raw frame that writes and prints
on entering combat while disabled, and replacing the latch with a boolean.

## Taint Notes

- **Never touch the frames we attach to**, with the one exception the next bullet names. No `Hide`,
  `SetParent`, `SetPoint` or call into a Blizzard or EllesmereUI frame; change detection is
  `hooksecurefunc` and `HookScript` only. The preview
  stand-in (`modules/StandIn.lua`) reads another frame's size and position through getters only and
  is never anchored, parented or hooked to one. Imitating EllesmereUI, it takes EllesmereUI's
  configured party frame size, which `modules/Providers.lua` reads from EllesmereUI's saved settings
  (read-only, nil-guarded at every step): EllesmereUI's hidden party buttons carry its raid size
  until it lays out a party, so measuring one copies the wrong frame.
- **The in-combat follow wraps another addon's or Blizzard's frame** (#3, `modules/SecureFollow.lua`).
  On the providers that re-sort in combat (EllesmereUI, Blizzard raid-style), each protected member
  frame gets `SecureHandlerWrapScript(frame, "OnAttributeChanged", header, snippet)` from our one
  `SecureHandlerBaseTemplate` header: lazily, out of combat only, once per frame, never on Blizzard
  classic or an unprotected frame. The snippet is a pre-body that never answers false, so the frame's
  own handler always runs; it reads only our header's attributes and frame refs and moves only our
  own target and pet buttons. The header's attributes and frame refs are written out of combat only
  (`NS.RunSecure("follow:sync")`), so a frame followed in combat uses the placement as it stood when
  combat began, and the regen pass corrects it. A refused wrap is caught, counted in
  `NS.State.followRefused` and that frame keeps the fade. `modules/Providers.lua` stays read-only:
  it only hands the frames out. Whether the client accepts the wrap from a third-party header, and
  whether it taints EllesmereUI's `SecureGroupHeader_Update` or Blizzard's sort, is unprovable offline;
  the owner's smoke checks COMBAT-6, COMBAT-9 and COMBAT-10 passed in the client on 2026-10-02.
- **Secure buttons are created at `OnEnable`**, out of combat, never later: the ten
  `SecureUnitButtonTemplate` target and pet buttons (`modules/UnitButtons.lua`). Their parent is
  their unit's fade frame (`modules/RangeFade.lua`), set at creation and never changed. The fade
  frame is plain and never moved; its alpha changes freely, and alpha is not protected. It is hidden
  on stand-down and shown on stand-up, before `NS.PublishVisibility`, through
  `NS.RunSecure("fade:shown")`, so a stand-down in combat waits for `PLAYER_REGEN_ENABLED`. The
  free-placement holders (`modules/Anchor.lua`), which secure buttons anchor to, do the same under
  `holder:shown`. Their strata and level (General → *Frame strata*: by default the party frame's
  strata, a level above its highest child), and the holders' (their stack's lowest fade frame's),
  are written the same way, under `fade:strata`.
- **The out-of-range fade copies, it never calls in.** `modules/RangeFade.lua` post-hooks each member
  frame's `SetAlpha` and `SetAlphaFromBoolean` with `hooksecurefunc` and replays the call on its own
  fade frame. A secret flag goes to `SetAlphaFromBoolean` untouched; a secret number is tried on
  `SetAlpha` under `pcall`, falling back to a raid-style frame's own `outOfRange` flag.
- **Their visibility is a state driver**, not Lua: `[@party1target,exists] show; hide`, with General
  visibility folded in as `[combat]`/`[nocombat]`. Lua re-issues a driver only when a setting, preview
  or frame presence changes, through `NS.RunSecure`.
- **A secure button's restyle (size, anchors) is one secure write** (`target:reskin`, `pet:reskin`);
  painting its regions is not protected and happens in combat.
- **Every secure write goes through `NS.RunSecure(key, fn)`**: run now out of combat, queued under its
  key in combat (the latest write per key wins), flushed on `PLAYER_REGEN_ENABLED`
  (events-frames-taint-§2). The flush takes the whole queue and empties it **before** running
  anything, then runs each write through `xpcall` with the client's `geterrorhandler()`: a write
  that raises still reaches BugSack, the writes after it still land, the queue ends empty, its key
  can queue again, and `OnLeaveCombat` still publishes `VISIBILITY`. `tests/test_lifecycle.lua`
  pins the queue.
- **Settings refuse to open in combat** (the library's gate, options-ui-§2) — never deferred. A page
  already on screen when combat starts, or reached through the AddOns sidebar in combat, goes under
  the library's gray cover and refuses every write, Defaults and tab click until combat ends (LibKa0s
  v1.46); nothing touches Blizzard's settings window, and the addon keeps no combat guard of its own.
- **Secret values** are never compared, formatted or used in arithmetic; they are handed to C methods
  that accept them. The binding rules are the spec's §7.

## Frame layering

Where each frame sits in the draw order (frame-layering, standard v2.88.0). The strata and levels
themselves live once in `NS.Constants.LAYERS` (`core/Constants.lua`), whose header comment states the
whole stack; every `SetFrameStrata` and `SetFrameLevel` the addon makes reads it, and every level is
relative to a base frame. The tiers, bottom up:

- **Fade frame** (one per unit, `modules/RangeFade.lua`): the stacking root. Host-matched by default
  (the party frame's strata, one level over its highest readable descendant), or the player's fixed
  *Frame strata*. Its strata row's tooltip is the library's `O.StrataTooltip`, which says what Dialog
  covers.
- **Free-placement holder** (`modules/Anchor.lua`): the drag backplate, on its stack's lowest fade
  frame's strata and level, so its plate draws under every element.
- **Elements** (cast bar, target frame, pet frame): children of the fade frame. Inside each, an
  inherited ladder: root regions < status bar < border frame < a mouse-off overlay frame carrying both
  texts, the spark, the shield and the raid marker (`modules/Element.lua`).
- **Stand-in** (`modules/StandIn.lua`, preview out of a party): the imitated frame system's strata,
  LOW when it cannot be read.
- **Library and Blizzard tiers**: the LibKa0s debug console and perf panel (DIALOG, toplevel), its copy
  window (FULLSCREEN) and menus (FULLSCREEN_DIALOG), the first-run skin picker (the library's, DIALOG),
  Blizzard's Settings panel (HIGH) and StaticPopups (DIALOG), tooltips (TOOLTIP).

## Skins

The 2026-10-29 skinning rollout (Ka0sAddonsCommonTasks `docs/2026-10-29-SKINNING_ROLLOUT/`, items
PF-01 to PF-05) adopted `LibKa0s-Skin-1.0` (skinning-§1 to §6). The shape is LootHistory's, the
collection's first adopter; only the paths, the brand and the preview are this addon's.

- **The seam.** `core/SkinSetup.lua` registers the owner `"PartyFrameEnhanced"` (the folder name) at
  file load, labeled *Ka0s Party Frame Enhanced*, with its read and write seams (`NS.SkinChoice`,
  `NS.WriteSkinChoice`, both through the one write seam `NS.SetByPath`), the debug console as the
  EllesmereUI provider's log, and this addon's one **owner token**, `pf.mover` (the free-placement
  plate's wash: Ka0s Default's exact `0, 0.6, 1, 0.25`, every other skin its `list.sel`, except High Contrast, whose `list.sel` is opaque black, so
  its plate is its yellow focus color at 0.25; gap PF-G1).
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
  plain mouse-off child on the icon's bounds, carries a 1 px edge in every skin, and zooms the icon so
  its own edge never shows (LibKa0s v1.85.0 R3-L3). The cast bar is a HUD, so the call passes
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
  draws: the plate reads `pf.mover`, and the caption takes `S.Text`'s accent role (gold under Ka0s
  Default, as before, in the skin's body face).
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
  row under *Documented deviations*).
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

## Known Limitations

- **Retail and WoW Forever** (Interface 120105, 16001), one codebase and no client branching: every
  feature serves both clients ([Per-client features](#per-client-features)). No Classic flavor.
- Party only, by design: solo or in a raid of any size nothing shows (`/pfe unlock` previews it). Arena
  frames are not attached to (#11).
- Blizzard (both layouts) and EllesmereUI are the only frame systems detected; others use free
  placement (#2).
- Blizzard's classic party layout never shows the player, so the player's attached elements have no
  frame there (free placement covers it; #8).
- Secure target/pet frames can't be moved by Lua in combat. On the providers that re-sort in combat
  (EllesmereUI, Blizzard raid-style), a restricted snippet wrapped on each member frame moves them
  beside the right member at once (`modules/SecureFollow.lua`); a member frame created in combat
  (unwrapped until regen), an unprotected or refused frame, and Blizzard classic keep the
  fade-until-combat-ends fallback. A placement changed in combat (`/pfe set`) is followed with the
  old placement until regen. Smoke checks COMBAT-6 and COMBAT-9 to COMBAT-12 passed in the client on
  2026-10-02 (#3).
- English only (#9).
- The out-of-range fade copies the party frame. On Blizzard's classic layout, which does not fade,
  it is the fixed ~40-yard `UnitInRange` check at 0.5. Spell-based ranges and a per-feature opacity
  are #13. Whether the client takes a **secret number** on `SetAlpha` is unverified, so the
  raid-style copy has a fallback through the frame's `outOfRange` flag (smoke check FADE-2).
- On a load without LibKa0s the bus has no stand-down record: `core/Bus.lua` falls back to the
  untracked-target stub `LibKa0s-Bus-1.0`'s document prescribes, so each receiver still gets its own
  target, but a disable leaves the bus registrations live. The modules' own `Suspend` hooks and the
  show ladder's stood-down rung still apply. `tests/test_bus.lua` pins it.
- On a load without LibKa0s, `/pfe enable`, `/pfe disable`, `/pfe lock` and `/pfe unlock` store the
  switch through the schema's `writeThrough` list but run no row `onChange`, because the composed row
  is not there to carry one (unchanged from before the Schema adoption). The stored value is what the
  next load reads. `tests/test_schema.lua` pins the writes.
- On a load without LibKa0s there is no skin: no Skin tab, no picker, and every surface draws what it
  drew before skins (the HUD the player's own picks, the holders their fixed plate and gold caption),
  from `core/SkinSetup.lua`'s degraded facade. The `skin.*` rows are still stored and read.

Every deferred item is a GitHub issue (#1–#14 and #16; #13 and #16 still `state:untriaged`); the spec's §10 is the list
#1–#13 were filed from, and #14 was the deferred `LibKa0s-Schema-1.0` adoption, now landed. #15 is a
player's report from the WoW Forever client (interface 16001), then unsupported: checkbox rows failed to
render in the settings panel there (`AceGUIWidget-CheckBox.lua`'s `SetValue` called the global
`SetDesaturation`, which Forever lacks). The vendored Ace3 (ac3d1225, CheckBox v27) carries the fix and
the addon now serves Forever; smoke check FOREVER-4 is the client's word on it.

## Documentation map

### Required (documentation-§3, Tier 1)

| Doc | Covers |
|---|---|
| `ARCHITECTURE.md` | This file — the hub |
| `scope.md` | What the addon does and, explicitly, what it leaves out |
| `module-map.md` | Every file, its responsibility, and the load order |
| `schema.md` | SavedVariables, defaults, named non-setting state, migrations |
| `settings-panel.md` | The `Page \| Covers` table and the page → tab → row tree |
| `data-flow.md` | Frames found → elements placed → elements filled → shown or not |
| `common-tasks.md` | Recipes: a setting, a verb, a provider, a report section, a bracket, a string, a re-vendor |

### Conditional (documentation-§3, Tier 2)

| Doc | Status | Trigger |
|---|---|---|
| `perf-analysis/README.md` | Present | The performance harness is wired (`core/PerfSetup.lua`) |
| `slash-dispatch.md` | Present | 19 commands in `NS.COMMANDS` (trigger: eight or more) |
| `profiles.md` | Present | A profile control ships (`settings/Profiles.lua`) |
| `midnight-quirks.md` | Present | Clients `Retail · Forever` includes Retail (client-quirks-§1): the vendored client-quirks catalog (client-quirks-§1), plus the cast bars' and providers' secret-value workarounds |
| `forever-quirks.md` | Present | The addon ships on WoW Forever (Clients `Retail · Forever`): the vendored Forever quirks catalog (forever-quirks-§1); its own section holds none yet |
| `compat-layer.md` | Present | `core/Compat.lua` publishes 14 shims (the standard's grep over `core/Compat.lua`, `grep -cE '^\s*function\s+[A-Za-z_][A-Za-z0-9_]*\.' core/Compat.lua`), plus `IsSecret` routed from `LibKa0s-Compat-1.0`, which is the library's and is not counted (trigger: three or more) |
| `message-bus.md` | Not applicable | 4 messages (trigger: more than ten) |
| `debug.md` | Present | The diagnostics report is a debug surface (`/pfe diagnostics`, `modules/Diagnostics.lua`) |
| `known-limitations.md` | Not applicable | `## Known Limitations` here is 41 lines (trigger: roughly 60) |
| `taint.md` | Not applicable | `## Taint Notes` here is 56 lines (trigger: roughly 60) |
| `forever-probes.md` | Not applicable | Clients includes Forever, but no unanswered Forever probe is recorded (trigger: a Forever port carries an unanswered probe) |

### Verification and record (documentation-§3)

| Doc | Covers |
|---|---|
| `testing.md` | The harness, lint, the green commit gate, the release gate, the vendored-payload check |
| `smoke-tests.md` | The in-game smoke-test suite, including the `## Non-English client` checks (LOC) |
| `test-cases.md` | The generated case inventory (authoritative pass count) |
| `performance.md` | Buckets, the bracket idiom, the latch the perf hold is taken on, the offline scenarios |
| `automated-tests/README.md` | What the automated-test record is and how to produce it |
| `automated-tests/RESULTS.md` | One row per run; generated by the runner, never hand-edited apart from the watch list's `Disposition` column |

### Addon-specific (documentation-§3, Tier 3)

| Doc | Covers |
|---|---|

None.

Frozen material named once as directories, never row by row: `automated-tests/<run>/`,
`perf-analysis/<run>/`, `revendor/<date>/`, `audits/`, `reviews/` and `superpowers/` (the v0.1.0
design spec and its checkpointed build plan).

## Documented deviations

| Rule | What differs | Why | Decided | Re-check trigger |
|---|---|---|---|---|
| `slash-commands-§7` | On stand-down, `modules/SecureFollow.lua` unwraps a member frame's `OnAttributeChanged` only where its `SecureHandlerWrapScript` wrap is the outermost. Where another addon wrapped the same script after it, that wrap is restored exactly and ours stays attached while disabled, its snippet gated off (`<f>-live` false, `pfe-provider` `"none"`) — a gate, which §7 permits only for one-way hooks | `SecureHandlerUnwrapScript` pops the outermost wrap whoever owns it; there is no by-header unwrap, so removing ours from under another addon's wrap would mean tearing theirs off. The gated wrapper does no work beyond an attribute read per `unit` change on that one frame | 2026-10-01 (GI-PF-02, #3; owner default D9 in the 2026-10-01 GitHub issue pass, pending the owner's ratification) | Blizzard offers a safe by-header unwrap, or the standard extends the `hooksecurefunc` carve-out to secure wraps that cannot be unwrapped safely |
| `library-stack-§6` | `modules/Providers.lua` `ellesmereConfiguredSize()` reads `EllesmereUIDB.profiles[active].addons.EllesmereUIRaidFrames.partyFrameWidth` / `partyFrameHeight`, read-only and nil-guarded, only to size the preview stand-in out of a party | EllesmereUI's hidden party buttons carry its raid size until it lays out a party, so measuring one copies the wrong frame; the fallback is EllesmereUI's own 125 × 60. Filed by the 2026-09-23 audit as PFE-15 (`docs/audits/2026-09-23/`); registered by commit 79cd225 (PF-22). It is not skinning-§5's skin gate, which this addon never reads or copies (the library's `SkinEUI.lua` owns it): skinning-§5 keeps a row ratified before the provider existed (2026-10-29 skinning rollout, DECISIONS PartyFrameEnhanced D9) | 2026-09-24 | EllesmereUI exposes its configured party size through a frame or API, or its hidden party buttons report party size |
| `architecture-§5` | `core/SkinSetup.lua` `NS.HideSkinPicker` clears `locked` on the profile a profile event left behind (`owed.locked = nil`, a raw store into that profile's table) instead of writing it through `NS.SetByPath`, when the first-run skin picker's preview unlocked that profile and the picker is taken down after AceDB switched | The write seam addresses the ACTIVE profile only: this addon's `resolveRoot` (settings/Schema.lua) answers `NS.db.profile`, and LibKa0s-Schema-1.0 at v1.124.1 offers no write or reset against a given profile root (`S.Set` reacts and announces as a change to the live profile, and `lib.Write` is the raw helper the seam itself calls). The store only puts back the stored default (nil, which reads locked) on a profile nothing is listening to; `tests/test_skin_picker.lua` pins it (PFE-6, audit PFE-33) | 2026-12-08 (PFE-6) | LibKa0s-Schema-1.0 gains a write or reset that takes a profile root |

### Files over the 1500-line cap

Nothing is over the cap today. `layout-§1` caps an authored `.lua` file at 1500 lines, and this
census is where a breach would be dispositioned; `libs/` and `tests/_kit/` are vendored and out of
scope. The kit's `tests/_kit/test_layout_cap.lua` holds this section against the tracked tree on
every run, so a file crossing the cap reddens the suite until it gets a row here.
