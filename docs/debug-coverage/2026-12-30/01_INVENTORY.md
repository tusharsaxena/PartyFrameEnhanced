# Party Frame Enhanced: debug coverage, inventory (2026-12-30)

- **Standard:** v2.153.1
- **Evaluated:** f80e9ba3687882a6db15f5424f41ab50da0e9add
- **Clients:** Retail and WoW Forever (roster). One codebase; every row below is for both.
- **LibKa0s:** v1.150.0, read from the vendored files.
- **Earlier bundles:** none. The newest audit files no debug-logging deviation.
- **Read in the standard:** `debug-logging` whole; `releasing-§2` B18 and W7; anti-patterns #90 and #91. The other sections
  the check names were not read for this bundle.
- **Commit gate:** 812 passed, 0 failed, 1 skipped, for Retail and for WoW Forever, in order and with `--jobs auto`;
  luacheck 0 warnings, 0 errors in 101 files.

Debug logging is off at every login and lasts one session (`NS.State.debug`).

## Flows and decision points

| Flow | Class | Where | Trace today |
|---|---|---|---|
| F1 login, saved settings upgraded | main | `core/Database.lua:241` | `[Migrate]`, for a failed step only (DC-4) |
| F2 login, frames built, launcher | main | `core/LauncherSetup.lua`, `modules/Providers.lua:432`, `modules/SecureFollow.lua:220` | `[Init]`, `[Launcher]`; two facts are lost (DC-11) |
| F3 party joined or left, party frames found | main | `core/PartyFrameEnhanced.lua:270`, `modules/Providers.lua:226` | `[Party]`, `[Provider]`; no cause when none is found (DC-7) |
| F4 cast event to bar shown or hidden | main | `modules/CastBars.lua:337`, `modules/CastBars.lua:133` | `[Cast]` when hidden, per cast (DC-17), and when interrupted; nothing when shown or unreadable (DC-5) |
| F5 combat entered and left, held secure writes | main | `core/PartyFrameEnhanced.lua:280`, `core/PartyFrameEnhanced.lua:293` | `[Combat]`, `[Secure]` |
| F6 target frame shown or hidden, and painted | main | `modules/TargetFrames.lua:274`, `modules/UnitButtons.lua:162` | `[Target]` (DC-1), `[Secure]` (DC-16); no reason when hidden (DC-6) |
| F7 pet frame shown or hidden | main | `modules/PetFrames.lua:111`, `modules/UnitButtons.lua:162` | `[Pet]`, `[Secure]`; no reason when hidden (DC-6) |
| F8 range fade | minor | `modules/RangeFade.lua:449` | `[Fade]`, on change (DC-12, DC-14) |
| F9 elements placed, stack dragged, positions reset | main | `modules/Anchor.lua:248`, `modules/Anchor.lua:423` | `[Anchor]`; a drop that cannot be read is silent (DC-10) |
| F10 in-combat follow | minor | `modules/SecureFollow.lua:163` | `[Follow]` (DC-2) |
| F11 unlock and lock, the stand-in | main | `modules/Preview.lua:61` to `modules/Preview.lua:146` | `[Preview]`, refusals with their guard |
| F12 setting written, reset, a unit's own style | main | `settings/Schema.lua:302`, `settings/ElementRows.lua:211` | `[Set]`; Defaults dropping unit styles is silent (DC-8) |
| F13 profile switched, copied, reset, deleted | main | `core/PartyFrameEnhanced.lua:351` | `[Profile]`, `[Set]` |
| F14 verb unknown or refused | minor | `settings/Slash.lua:514` | `[Cmd]`; the profile verbs' own refusals are chat only (DC-9) |
| F15 stand-down and stand-up | main | `core/LifecycleSetup.lua:29`, `core/Bus.lua:83` | `[Lifecycle]`; refused events under `[Bus]` (DC-3) |
| F16 first-run skin picker and notice | minor | `core/SkinSetup.lua:365`, `core/SkinSetup.lua:423` | held for combat is silent (DC-15) |
| F17 settings opened, refused in combat | main | `settings/OptionsSetup.lua:48` | `[Cfg]`, `[TIMING]` |
| F18 action blocked by the client | main | `core/PartyFrameEnhanced.lua:310` | `[Secure]`, always written |

## The addon's own lines

| Tag | Where | Fires |
|---|---|---|
| `[Migrate]` | `core/Database.lua:250` (always written), `:254` | per step, at login |
| `[Bus]` | `core/Bus.lua:96` | per stand-up with a refusal |
| `[State]`, `[Party]`, `[Combat]` | `core/PartyFrameEnhanced.lua:257`, `:270`, `:280`, `:293` | per event |
| `[Secure]` | `core/PartyFrameEnhanced.lua:68`, `:106`, `:180`, `:310` (always written); `modules/UnitButtons.lua:65`, `:80` | per key held; per flush; per button |
| `[Profile]`, `[Set]` for profiles | `core/PartyFrameEnhanced.lua:327`, `:367` | per event |
| `[Provider]` | `modules/Providers.lua:232`, `:413`, `:442` | on change; once |
| `[Anchor]` | `modules/Anchor.lua:248`, `:430`, `:437` | per pass that moved something; per act |
| `[Cast]` | `modules/CastBars.lua:137`, `:145`, `:190`, `:198`, `:218`, `:396`, `:596` | per hidden cast; per interrupt; on change; once |
| `[Target]` | `modules/TargetFrames.lua:250`, `:254`, `:305` | on change |
| `[Pet]` | `modules/PetFrames.lua:115` | on change |
| `[Fade]` | `modules/RangeFade.lua:451`, `:562`, `:590` | on change |
| `[Follow]` | `modules/SecureFollow.lua:167`, `:188`, `:214`, `:223` | per pass that wrapped something; once |
| `[Preview]` | `modules/Preview.lua:61`, `:72`, `:109`, `:114`, `:137`, `:139`, `:146` | per act |
| `[Set]` for a unit's style | `settings/ElementRows.lua:211` | per act |

The library writes `[Debug]`, `[Init]`, `[Set]`, `[Cmd]`, `[Cfg]`, `[Launcher]`, `[Lifecycle]`, `[Skin]`, `[TIMING]`, `[Perf]` and
`[Diag]` through the sinks the addon passes it.

## The report's sections (`modules/Diagnostics.lua`)

| Section | What it prints |
|---|---|
| identity | stored and code schema version, profile, the holds, preview, combat, party, the perf state |
| settings | what differs from the defaults, and five always |
| party | per unit: included, class |
| frames | the frame system chosen and found, and the frame per unit; the resolve's state |
| placement | per feature: mode, stored and applied position |
| elements | per feature per unit: shown, and its own state |
| rangefade | mode, spells found, the unit map |
| secure | held writes, blocked actions, the in-combat follow |
| events | what the client refused; any missing library part |
| timing | how long pages, unlock and lock took |
