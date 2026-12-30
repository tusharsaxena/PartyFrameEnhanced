# Architecture — Ka0s Party Frame Enhanced

The engineer's hub. Each section summarizes and links to its topic doc; the design record behind it is
[superpowers/specs/2026-09-15-party-frame-enhanced-design.md](superpowers/specs/2026-09-15-party-frame-enhanced-design.md).
The resume point is this document and the repo's GitHub issues: the v0.1.0 build plan under
[superpowers/plans/](superpowers/plans/) is history, not a live ledger.

## Overview

Party Frame Enhanced adds a **cast bar**, a **target frame** and a **pet frame** for the player and
party1–party4. Each feature either attaches its five elements to the party frame currently showing
each unit — Blizzard classic, Blizzard raid-style or EllesmereUI, detected by a provider layer — or
stacks them in one movable free-placement group. Every element fades when its party member is out of
range, copying the member's party frame by default or by the addon's own spell-range check at a
per-feature opacity (`modules/RangeFade.lua`). What it deliberately leaves out is
[scope.md](scope.md).

It runs on Retail Midnight and WoW Forever from one codebase (Interface 120107, 16001); see
[Per-client features](#per-client-features).

It is **party-only**: solo or in a raid it shows nothing and registers no unit event; only the wiring
that notices a party forming stays, and its roster handlers return early there. `/pfe unlock` previews
it anyway, on the real party frames in a party and on a stand-in party frame out of one
([the design](superpowers/specs/2026-09-15-test-mode-design.md)).

Substrate: Ace3 (AceAddon, AceEvent, AceTimer, AceConsole, AceDB, AceGUI, AceConfig + AceDBOptions
for the Profiles page only), LibSharedMedia-3.0 for the media lists (every media picker is LibKa0s's own, `Ka0sMedia_*`),
and **LibKa0s** vendored whole at the tag `CLAUDE.md`'s provenance line names, except `media/icons/`, which is pruned to the `LibKa0s icons:` line under it (library-stack-§7), and the Forever data aggregate (`LibKa0sForever.xml` and the files it lists), which the `LibKa0s forever: no.` line prunes because the addon reads neither ForeverDB nor Recipes (the TOC lists only `LibKa0s.xml`), plus **LibDataBroker-1.1** and **LibDBIcon-1.0** for the
launcher. The addon consumes fourteen LibKa0s majors through one setup file each — Media
(`core/MediaSetup.lua`), Env (`core/EnvSetup.lua`), Core (`core/CoreSetup.lua`), Skin
(`core/SkinSetup.lua`, [§ Skins](#skins)), Compat
(`core/Compat.lua`, the `IsSecret` guard and the `UnitCharacterName` reader), Bus (`core/Bus.lua`), Lifecycle
(`core/LifecycleSetup.lua`), Perf (`core/PerfSetup.lua`), DebugLog (`core/DebugLogSetup.lua`),
Launcher (`core/LauncherSetup.lua`), Widgets for the window fade alone (`core/FadeSetup.lua`,
[§ Window fade](#window-fade)), Schema (`settings/Schema.lua`), Slash (`settings/Slash.lua`)
and Options (`settings/OptionsSetup.lua`). **Sim is read for its data only**: `modules/TargetFrames.lua`
takes the first sample protagonist from `Sim.Sample()` for party4's preview target (preview-mode,
*Sample characters*; nil without the library, and the frame draws an NPC placeholder), but secure unit
frames cannot show made-up units, so there is no simulator (LibKa0s#54). **Every other major (Pool,
Item, Glow and the rest) is vendored, not wired**: no element churns, no item is handled,
and nothing is reordered or glows.

Release history is the README's [Version History](../README.md#version-history); the release gate
runs are under [automated-tests/](automated-tests/), and what each LibKa0s re-vendor brought and what
this addon adopted from it is recorded per tag under [revendor/](revendor/).

## Module Map

Forty-four files load, in the fixed folder order `libs → locales → core → defaults → modules →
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
binding or event registration carries a `clients` declaration. The one client question is
`NS.Compat.ClientKey()`, read only to pick the player's row of the cast bars' preview data (the empowered
cast placeholder is Retail's; a per-client table, not a feature, TS-1 of
[test-sim/2026-12-09/](test-sim/2026-12-09/04_PLAN.md)). It ships no seed list (clients-§5). The headless suite runs under both kit profiles (clients-§6),
and the kit's missing-globals suite checks the tracked source against both clients' API sets.

What the WoW Forever port checked and changed is in
[module-map.md, The WoW Forever port](module-map.md#the-wow-forever-port).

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

**`writeThrough = { "enabled", "locked" }`** (options-ui-§1 route (a)) lets `/pfe enable|disable`,
`/pfe lock|unlock` and Preview's `forceLock` still store those two paths on a library-less load, where
the Master controls composer is hollow; the host stub (`HostSchemaStub`) takes the same list, and
`tests/test_surface_parity.lua` pins it. Detail: [schema.md](schema.md#the-write-seam).

**An open page after a write, and the frame budgets** (performance-§13). `NS.RefreshOptionsPanel` is
the structural refresh (the page on screen is drawn again, a hidden one marked dirty), used where a
write can change a page's shape: `/pfe set`, the enable verbs, a reset. `NS.RefreshOptionsValues` is
the in-place tier (LibKa0s RefreshScalars): widgets re-read their values and nothing is built. The lock
uses it on every path (modules/Preview.lua, `/pfe lock|unlock`). `NS.RefreshOptionsView` is the
structural refresh run as a view switch (`O.ViewSwitch(nil, ...)`, LibKa0s#160): a profile change,
reset or copy and the banner's unit switch use it, so the kept tab bodies survive and re-read their
values. General and the three feature pages
pass `keep = true` to `RenderTabbedSchema`, so a click back onto a visited tab shows it again, and the
library draws a first visit's rows above the fold first and steps the rest (OptionsTabbed minor 5); every
draw and tab click runs inside the debug console's open timer (`NS.TimedRender`,
`NS.TimedTabRerender` in settings/OptionsSetup.lua), which `/pfe debug` prints as `[TIMING]` lines.
Figures: [performance.md](performance.md#frame-budgets-performance-13-libka0s149).

- **The skin rows:** `skin.source`, `skin.skin`, `skin.ignorePanel`, `skin.ignoreFonts`,
  `skin.font`, `skin.texture`, `skin.outline` and `skin.pickerSeen`, General's Skin tab (key `Appearance`). They
  are schema rows like any other, written only through `NS.SetByPath`, but `skipRender`: the
  library's tab draws them ([§ Skins](#skins)).
- **Per-unit style overrides** (PFE#5): `<section>.units.<unit>`, a sparse table of the style keys one
  unit overrides on Cast Bars, Target Frames or Pet Frames. Every style row is `perUnit`; while a
  feature page's banner edits one unit, the descriptor passes it as the schema instance id and
  `resolveRoot` stores the write under that unit. Every paint path reads a unit's style through the one
  resolver, `NS.UnitStyle.For` (`core/UnitStyle.lua`). Detail:
  [schema.md](schema.md#per-unit-style-overrides-pfe5).
- **Structural registries:** none. The player creates and deletes nothing.
- **Named non-setting state:** `castbar.position`, `target.position` and `pet.position` — each
  feature's free-placement anchor, written only by a drag. Owner: `modules/Anchor.lua`; writers: its
  drag-stop handler and `Anchor.ResetPositions` (the *Reset position* button, `/pfe resetposition`).
- **Session-only rows:** `state.debugConsole` (the console window's visibility), the only one:
  unlocking is the preview, so there is no Test mode row (options-ui-§15).
- **Global rows:** `global.minimap.shown` (the launcher's minimap button), in the **account-wide**
  store because launcher-§3 fixes LibDBIcon's own table there. `settings/General.lua` stamps the
  row's own inverting `get`/`set` onto it (the row says *shown*, LibDBIcon stores `hide`; no `shown`
  key is ever stored, anti-pattern #81), and it survives every reset the panel ships
  (`NS.IsGlobalSetting`, the instance's `resetExempt`). Why and how: [schema.md](schema.md#global).

Shapes, defaults and the migration ladder: [schema.md](schema.md). The panel tree:
[settings-panel.md](settings-panel.md). Profiles: [profiles.md](profiles.md).

## Message Bus

Closed bus on AceEvent messages (`core/Bus.lua`); each receiver registers on its own
`NS.NewBusTarget()`, and every message has exactly one sending file (`tests/test_bus.lua` checks).

The stand-down record is **`LibKa0s-Bus-1.0`**: `core/Bus.lua` builds one record with
`Bus:New{ name, isDown }` (`isDown` asks `NS.IsStoodDown`) and keeps the host's names as delegates
(`NS.NewBusTarget`, `NS.BusStandDown`, `NS.BusStandUp`, which replays the record as it is now, so a
registration made while stood down goes live at the stand-up, and names any entry the client refuses
on the debug console). `NS.MSG` is a strict `Bus.Catalog`, so a mistyped key raises at the call site;
the publisher `NS.bus` stays host code. Without the library `core/Bus.lua` falls back to the
untracked-target stub (Known Limitations).

| Message | Sender | Payload | Consumers |
|---|---|---|---|
| `Ka0s_PartyFrameEnhanced_LayoutChanged` | `modules/Providers.lua` | none | Anchor (re-places every feature), CastBars, TargetFrames, PetFrames (re-decide visibility), RangeFade (re-hooks and re-seeds each unit's fade), SecureFollow (wraps the active re-sorting provider's new frames, re-syncs its header) |
| `Ka0s_PartyFrameEnhanced_ConfigChanged` | `settings/Schema.lua` (the write seam; `NS.AnnounceSection` when a unit's own style is dropped) | section: `master` / `general` / `castbar` / `target` / `pet` / `skin` (the Skin tab's rows; only SecureFollow's every-section re-sync hears it, and it changes nothing there: a skin change repaints through `NS.Skin.OnLooksChanged`, not the bus) | CastBars, TargetFrames, PetFrames (their own section, `master`, `general`); Anchor (a feature's section, `master`, `general`); Providers, RangeFade (`general`, `master`); Preview (`general`: re-dresses the stand-in while previewing); SecureFollow (every section: re-syncs its header's attributes, writing only what changed) |
| `Ka0s_PartyFrameEnhanced_VisibilityChanged` | `core/PartyFrameEnhanced.lua` (`NS.PublishVisibility`) | none | CastBars, TargetFrames, PetFrames, RangeFade, SecureFollow |
| `Ka0s_PartyFrameEnhanced_ProfileChanged` | `core/PartyFrameEnhanced.lua` | none | CastBars, TargetFrames, PetFrames, Providers, Anchor, RangeFade, Preview (applies the new profile's lock state; in combat it relocks a profile stored unlocked instead, with the combat re-lock line), SecureFollow |

## Slash Commands

`/pfe` and `/partyframeenhanced`, nineteen verbs in `NS.COMMANDS`: the thirteen reserved ones (`enable`
and `disable` are aliases for the `enabled` row, never a second switch; `diagnostics` writes the report
[debug.md](debug.md) describes), the reserved `skin` (the picker on demand, `O.SkinVerb`), plus
`resetposition`, `lock`, `unlock`, `status` and `profile`. The dispatcher is registered in
`OnInitialize` in either state (slash-commands-§2). While disabled, `LibKa0s-Slash-1.0`'s gate keeps
the reserved set plus `status` and `profile` live (`LIVE_WHILE_DISABLED`; the bare `/pfe` opens the
panel) and refuses `skin`, `resetposition`, `lock` and `unlock` on one line the library words.
`profile` switches and lists through the library's `cli:CliProfile` / `cli:ProfileSwitch`, so an
unknown name is refused and never created. `status` is a report (debug-logging-§15): written to the
debug console with one chat pointer. Every other verb answers in chat. Table and behavior:
[slash-dispatch.md](slash-dispatch.md).

## Launcher

**One object, registered twice** (launcher-§1): one LibDataBroker-1.1 `launcher` object, built through
`LibKa0s-Launcher-1.0`, drives both LibDBIcon's minimap button and any broker display's row.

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

There is deliberately **no** setting that disables the broker object or reassigns a button (launcher-§2).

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
| `UNIT_IN_RANGE_UPDATE` (AceEvent, the module's own target; registered only while the fade is on, in a party, on Blizzard's classic frames or on Own range check) | `modules/RangeFade.lua` | the classic frames' own range check under Copy party frame: `PartyMemberFrame` never fades for range, so there is nothing to copy. On EllesmereUI and raid-style frames Copy party frame comes from post-hooks on each member frame's `SetAlpha` / `SetAlphaFromBoolean` instead. Under Own range check it re-measures a member whose UnitInRange answer changed |
| `SPELLS_CHANGED` (AceEvent, the module's own target; only while Own range check is on) and a 0.5 s AceTimer repeating timer (only on Own range check, in a party, with a friendly or resurrect spell resolved) | `modules/RangeFade.lua` | Own range check (PFE#13): the event re-resolves the class's spells to the highest rank known; the timer re-asks `C_Spell.IsSpellInRange`, which has no event. A plain answer that has not changed writes nothing |
| `PLAYER_REGEN_DISABLED` and `GROUP_ROSTER_UPDATE`, both only while preview is on (`listen(on)`) | `modules/Preview.lua` (AceEvent, own target) | re-lock before lockdown, so nothing clickable survives into the fight; switch between the stand-in and the real party frames |
| `PLAYER_REGEN_ENABLED` (armed only while a secure write is queued) | `core/PartyFrameEnhanced.lua` (AceEvent, its own target: not the addon object, not the bus) | finish a secure write the stand-down could not make under lockdown. **The one registration a disabled addon keeps** (slash-commands-§7), and it is released the moment it fires |

Every row in this table registers through `NS.SafeRegisterEvent` / `NS.SafeRegisterUnitEvent` /
`NS.SafeRegisterEvents` (LibKa0s-Core minor 8, published in `core/CoreSetup.lua`), so a name the client
refuses costs only itself and lands once in `NS.RejectedEvents`, which the `/pfe status` report names
(events-frames-taint-§1; `docs/midnight-quirks.md`).

**Every registration in this table except the last comes off while the addon is stood down**, for
either reason: not gated, unregistered (*The disabled state is total*, below). The unit events are
registered only in a party: each feature's `syncEvents` re-runs on VISIBILITY, which the roster flip
republishes. They sit on each element's own frame through `RegisterUnitEvent`, so the client filters
by unit in C; that is not a deviation from events-frames-taint-§1 (the standard's v2.63.0 changelog,
item 5). Lifecycle, roster and Edit Mode events use AceEvent, each module on its own target.

## The disabled state is total

**Disabled means the addon is not running** (slash-commands-§7, anti-pattern #85): the outcome of
unticking it in Blizzard's AddOns list, minus the `/reload`. One `LibKa0s-Lifecycle-1.0` latch
(`core/LifecycleSetup.lua`) holds the addon down while at least one of two holds is taken: `disabled`
(the persisted `enabled` path, through `NS.ApplyEnabled`) and `perf` (the Perf library's suspended
arm, session-only). Releasing one never stands up an addon the other still holds, and
`NS.IsStoodDown()` is the one question every show ladder asks. `NS.StandDown` takes the skin picker
down, runs every module's `Suspend` (unit events unregistered, timers canceled, state drivers
released, SecureFollow gated off), publishes `VISIBILITY` and then releases every bus receiver; secure
work that lands in combat finishes on `PLAYER_REGEN_ENABLED`. Setup survives: the slash dispatcher,
the settings panel, AceDB and its profile callbacks, the launcher and the skin owner. `NS.StandUp`
rebuilds from the settings as they are now. `tests/test_disabled.lua` is the conformance suite and
reads the registration set, never a handler's return. The order, what survives and why, and the
evidence: [data-flow.md](data-flow.md#the-disabled-state-is-total).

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
  their unit's feature fade frame, a child of the unit's fade frame (`modules/RangeFade.lua`), set at
  creation and never changed. The fade frames are plain and never moved; their alpha changes freely,
  and alpha is not protected. They are hidden
  on stand-down and shown on stand-up, before `NS.PublishVisibility`, through
  `NS.RunSecure("fade:shown")`, so a stand-down in combat waits for `PLAYER_REGEN_ENABLED`. The
  free-placement holders (`modules/Anchor.lua`), which secure buttons anchor to, do the same under
  `holder:shown`. Their strata and level (General → *Frame strata*: by default the party frame's
  strata, a level above its highest child), and the holders' (their stack's lowest fade frame's),
  are written the same way, under `fade:strata`.
- **The out-of-range fade copies, it never calls in.** On Copy party frame `modules/RangeFade.lua`
  post-hooks each member frame's `SetAlpha` and `SetAlphaFromBoolean` with `hooksecurefunc` and
  replays the call on the unit's fade frame. A secret flag goes to `SetAlphaFromBoolean` untouched; a
  secret number is tried on `SetAlpha` under `pcall`, falling back to a raid-style frame's own
  `outOfRange` flag. On Own range check (PFE#13) the hooks copy nothing and the module asks
  `C_Spell.IsSpellInRange` and `UnitInRange` itself, writing each feature's fade frame; a secret
  answer goes to `SetAlphaFromBoolean` the same way and is never compared.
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

## Window fade

LibKa0s#98 (standard v2.133.0, LibKa0s v1.134.0's WidgetsFade). General → **Window** holds the library's three
rows (`H.FadeRows{ base = "general", toolScale = TOOL_SCALE }`): `general.fade`, `general.fadeIn` and `general.fadeOut`,
on at 0.2 s each; and Tool window scale (`general.toolScale`, 1; LibKa0s#167), the size of those library windows.
`core/FadeSetup.lua` registers the getter for the owner `"PartyFrameEnhanced"` at file load, so the library reads
them at every show and hide, for this addon's display and for the library's windows it opens (debug console, copy
window, performance panel and skin picker), and publishes `NS.Fade.Show` / `Hide` / `Shown`.

- **Routed:** preview's stand-in party frame (`modules/StandIn.lua`): `StandIn.Show`, `StandIn.Hide` and
  `StandIn.IsShown` (logical, false from the start of a fade-out) go through `NS.Fade`. It is the one display
  this addon builds on its own.
- **Not routed, by design (call C8):** the cast bars show and hide per cast event and keep their own cast-end fade
  (Cast Bars → *Fade out*); the target and pet frames are secure buttons the client's state driver shows; the
  per-unit fade frames and the free-placement holders are containers that parent secure buttons and whose alpha is
  the out-of-range fade's (possibly secret, never read back). Hiding them on a stand-down stays immediate.
- This addon has no folded window, so the fold's mode marker (WidgetsHeader minor 6) does not apply.

## Frame layering

Where each frame sits in the draw order (frame-layering, standard v2.88.0). The strata and levels
themselves live once in `NS.Constants.LAYERS` (`core/Constants.lua`), whose header comment states the
whole stack; every `SetFrameStrata` and `SetFrameLevel` the addon makes reads it, and every level is
relative to a base frame. The tiers, bottom up:

- **Fade frame** (one per unit, `modules/RangeFade.lua`): the stacking root. Host-matched by default
  (the party frame's strata, one level over its highest readable descendant), or the player's fixed
  *Frame strata*. Its strata row's tooltip is the library's `O.StrataTooltip`, which says what Dialog
  covers. Under it, one **feature fade frame** per feature (cast bar, target frame, pet frame), which
  inherits its strata and level and carries Own range check's per-feature opacity.
- **Free-placement holder** (`modules/Anchor.lua`): the drag backplate, on its stack's lowest fade
  frame's strata and level, so its plate draws under every element.
- **Elements** (cast bar, target frame, pet frame): children of their feature fade frame. Inside each, an
  inherited ladder: root regions < status bar < border frame < a mouse-off overlay frame carrying both
  texts, the spark, the shield and the raid marker (`modules/Element.lua`).
- **Stand-in** (`modules/StandIn.lua`, preview out of a party): the imitated frame system's strata,
  LOW when it cannot be read.
- **Library and Blizzard tiers**: the LibKa0s debug console and perf panel (DIALOG, toplevel), its copy
  window (FULLSCREEN) and menus (FULLSCREEN_DIALOG), the first-run skin picker (the library's, DIALOG),
  Blizzard's Settings panel (HIGH) and StaticPopups (DIALOG), tooltips (TOOLTIP).

## Skins

`LibKa0s-Skin-1.0` (skinning-§1 to §6), adopted in the 2026-10-29 skinning rollout. `core/SkinSetup.lua`
registers the owner `"PartyFrameEnhanced"` at file load, with its read and write seams through
`NS.SetByPath` and its owner tokens (`NS.SKIN_TOKENS`: `pf.mover`, the HUD fills and background, and
`pf.stagePip`), and publishes `NS.Skin`, the facade every surface this
addon draws reads (a degraded facade answers without the library). The choice is per profile: eight
`skin.` rows, drawn by the library's Skin tab on General. The HUD follows the skin's bar texture,
border, font, size, outline, colors and shadow through per-section *Use the skin's …* companions; the
free-placement holders read `pf.mover`; the first-run skin picker previews through unlock mode. The
stand-in party frame stays unskinned on purpose (skinning-§9). The seam, the repaint flow, the HUD's
companions, the schema steps onto the skin, the picker, and what stays unskinned:
[skins.md](skins.md).

## Known Limitations

- **Retail and WoW Forever** (Interface 120107, 16001), one codebase and no client branching: every
  feature serves both clients ([Per-client features](#per-client-features)). No Classic flavor.
- A unit's own style (PFE#5) is set from the settings panel only: `/pfe set` and `/pfe get` address
  the shared style every unit draws ([schema.md](schema.md#per-unit-style-overrides-pfe5)).
- Party only, by design: solo or in a raid of any size nothing shows (`/pfe unlock` previews it). Arena
  frames are not attached to (#11).
- Blizzard (both layouts) and EllesmereUI are the only frame systems detected; others use free
  placement (#2).
- Blizzard's classic party layout never shows the player, so there the player's row attaches to the
  player's own unit frame, `PlayerFrame`, while *Include my own row* is on (#8, PFE-8). The attached
  sides and offsets are the party frames' own, so on the default layout the player's target frame can
  sit over Blizzard's TargetFrame; free placement, or a per-feature side and offset, moves it (UNIT-12
  records what the owner sees).
- Secure target/pet frames can't be moved by Lua in combat. On the providers that re-sort in combat
  (EllesmereUI, Blizzard raid-style), a restricted snippet wrapped on each member frame moves them
  beside the right member at once (`modules/SecureFollow.lua`); a member frame created in combat
  (unwrapped until regen), an unprotected or refused frame, and Blizzard classic keep the
  fade-until-combat-ends fallback. A placement changed in combat (`/pfe set`) is followed with the
  old placement until regen. Smoke checks COMBAT-6 and COMBAT-9 to COMBAT-12 passed in the client on
  2026-10-02 (#3).
- English only (#9).
- The out-of-range fade copies the party frame by default. On Blizzard's classic layout, which does
  not fade, Copy party frame is the fixed ~40-yard `UnitInRange` check at 0.5; Own range check
  (#13, PFE-13) measures by the player's own spells at a per-feature opacity on every layout. Whether
  the client takes a **secret number** on `SetAlpha` is unverified, so the raid-style copy has a
  fallback through the frame's `outOfRange` flag (smoke check FADE-2). Own range check's spell table
  (`FRIENDLY_SPELLS`, `REZ_SPELLS`) is lifted from EllesmereUI's and resolved per rank on WoW Forever;
  whether `C_Spell.IsSpellInRange` answers a secret in combat, and whether a superseded Forever rank
  still answers, is unmeasured (FADE-7 to FADE-9, FOREVER-22). Target frames measure the range to the party
  member, not to the member's target.
- The target frames' target of target (#7, PFE-7) refreshes on the target health ticker, because a
  compound token such as `party1targettarget` gets no events; the ticker runs while the line is on. It
  is a name, so it keeps updating in combat. Whether the name reads on a compound token is unmeasured;
  UNIT-16, UNIT-17 and FOREVER-23 were marked passed on the owner's word (2026-12-16). PFE-7 also drew
  the target's harmful auras; the owner removed them (ruling 2026-12-14, PFE-7b), the v8 migration
  deletes their stored keys, and UNIT-18 was marked passed the same way.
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

Every deferred item is a GitHub issue. Open: #2 (more frame systems), #9 (translation) and #11 (arena
frames). The 2026-12-13 issue batch closed #4 (the empowered cast's stage marks, PFE-4), #5 (per-unit
style, PFE-5), #6 (the cast's target, PFE-6), #7 (the target of target, PFE-7, with the auras then
removed by PFE-7b), #8 (the player's row on Blizzard's classic layout, PFE-8), #13 (Own range check,
PFE-13) and #16 (the Cast Bars *Icon side* dimming, PFE-16). #14, the `LibKa0s-Schema-1.0` adoption,
has landed, and #1 (raid frames) is closed as will-not-do. #15, a Forever checkbox report from before
the port, is fixed by the vendored Ace3 (CheckBox v27); smoke check FOREVER-4 is the client's word on it.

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
| `compat-layer.md` | Present | `core/Compat.lua` publishes 17 shims (the standard's grep over `core/Compat.lua`, `grep -cE '^\s*function\s+[A-Za-z_][A-Za-z0-9_]*\.' core/Compat.lua`), plus `IsSecret`, `UnitCharacterName` and `ClientKey` routed from `LibKa0s-Compat-1.0`, which are the library's and are not counted (trigger: three or more) |
| `message-bus.md` | Not applicable | 4 messages (trigger: more than ten) |
| `debug.md` | Present | The diagnostics report is a debug surface (`/pfe diagnostics`, `modules/Diagnostics.lua`) |
| `known-limitations.md` | Not applicable | `## Known Limitations` here is 58 lines (trigger: roughly 60) |
| `taint.md` | Not applicable | `## Taint Notes` here is 60 lines (trigger: roughly 60) |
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
| `skins.md` | How the addon wears `LibKa0s-Skin-1.0`: the seam, the per-profile choice, the repaint flow, the HUD's skin companions, the schema steps onto the skin, the first-run picker, what stays unskinned, the kit's two skin gates |
| `curseforge.json` | The CurseForge-only project settings (categories, flags, relations, logo hash) that `/dev-copilot:wow-update-curseforge-project` manages; absent keys are unmanaged |

Frozen material named once as directories, never row by row: `automated-tests/<run>/`,
`debug-coverage/<date>/` (the debug output checks), `perf-analysis/<run>/`,
`pre-release-checklist/<date>/` (the release checks; `attempt.json` beside them is the working file of the release in progress),
`revendor/<date>/`, `settings/<date>/` (the settings reviews),
`settings-rework/<date>/`, `test-sim/<date>/` (the test and
sim mode re-looks: the preview's inventory, coverage matrix, fix list and execution plan), `audits/`,
`reviews/` and `superpowers/` (the v0.1.0 design spec and its checkpointed build plan, and the test-mode
design and plan that `/pfe test` was built from before the lock became the only preview switch).

## Documented deviations

| Rule | What differs | Why | Decided | Re-check trigger |
|---|---|---|---|---|
| `slash-commands-§7` | On stand-down, `modules/SecureFollow.lua` unwraps a member frame's `OnAttributeChanged` only where its `SecureHandlerWrapScript` wrap is the outermost. Where another addon wrapped the same script after it, that wrap is restored exactly and ours stays attached while disabled, its snippet gated off (`<f>-live` false, `pfe-provider` `"none"`) — a gate, which §7 permits only for one-way hooks | `SecureHandlerUnwrapScript` pops the outermost wrap whoever owns it; there is no by-header unwrap, so removing ours from under another addon's wrap would mean tearing theirs off. The gated wrapper does no work beyond an attribute read per `unit` change on that one frame. v2.127.0 widened §7's one-way carve-out from `hooksecurefunc` alone to any registration the API gives no way to undo (`AddTooltipPostCall`, a third-party one-shot); a secure wrap still falls outside it, because `SecureHandlerUnwrapScript` exists and is only unsafe when ours is not the outermost wrap, so this row stands | 2026-10-01 (GI-PF-02, #3; owner default D9 in the 2026-10-01 GitHub issue pass; the row is the ratification, re-read against v2.127.0 on 2026-12-08) | Blizzard offers a safe by-header unwrap, or the standard extends the `hooksecurefunc` carve-out to secure wraps that cannot be unwrapped safely |
| `library-stack-§6` | `modules/Providers.lua` `ellesmereConfiguredSize()` reads `EllesmereUIDB.profiles[active].addons.EllesmereUIRaidFrames.partyFrameWidth` / `partyFrameHeight`, read-only and nil-guarded, only to size the preview stand-in out of a party | EllesmereUI's hidden party buttons carry its raid size until it lays out a party, so measuring one copies the wrong frame; the fallback is EllesmereUI's own 125 × 60. Filed by the 2026-09-23 audit as PFE-15 (`docs/audits/2026-09-23/`); registered by commit 79cd225 (PF-22). It is not skinning-§5's skin gate, which this addon never reads or copies (the library's `SkinEUI.lua` owns it): skinning-§5 keeps a row ratified before the provider existed (2026-10-29 skinning rollout, DECISIONS PartyFrameEnhanced D9) | 2026-09-24 | EllesmereUI exposes its configured party size through a frame or API, or its hidden party buttons report party size |
| `architecture-§5` | `core/SkinSetup.lua` `NS.HideSkinPicker` clears `locked` on the profile a profile event left behind (`owed.locked = nil`, a raw store into that profile's table) instead of writing it through `NS.SetByPath`, when the first-run skin picker's preview unlocked that profile and the picker is taken down after AceDB switched | The write seam addresses the ACTIVE profile only: this addon's `resolveRoot` (settings/Schema.lua) answers `NS.db.profile`, and LibKa0s-Schema-1.0 at v1.130.0 offers no write or reset against a given profile root (`S.Set` reacts and announces as a change to the live profile, and `lib.Write` is the raw helper the seam itself calls). The store only puts back the stored default (nil, which reads locked) on a profile nothing is listening to; `tests/test_skin_picker.lua` pins it (PFE-6, audit PFE-33) | 2026-12-08 (PFE-6) | LibKa0s-Schema-1.0 gains a write or reset that takes a profile root |

### Files over the 1500-line cap

Nothing is over the cap today. `layout-§1` caps an authored `.lua` file at 1500 lines, and this
census is where a breach would be dispositioned; `libs/` and `tests/_kit/` are vendored and out of
scope. The kit's `tests/_kit/test_layout_cap.lua` holds this section against the tracked tree on
every run, so a file crossing the cap reddens the suite until it gets a row here.
