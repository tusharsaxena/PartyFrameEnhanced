# Party Frame Enhanced: debug coverage, inventory (2026-12-31, third check)

- **Standard:** v2.154.0 (`debug-logging` reads as it did for the last bundle)
- **Evaluated:** b31f4d77ac1750ec1af9e09acef033e391c11172
- **Clients:** Retail and WoW Forever (roster). One codebase; every row below is for both.
- **LibKa0s:** v1.152.0, read from the vendored files.
- **Earlier bundles:** [2026-12-30](../2026-12-30/01_INVENTORY.md), seventeen rows, all built;
  [2026-12-31](../2026-12-31/01_INVENTORY.md), nothing to fix; [2026-12-31-2](../2026-12-31-2/01_INVENTORY.md), two rows, built
  just before this check. The newest audit (`docs/audits/2026-12-31/`) files no debug-logging deviation.
- **Changed since the last bundle:** the two rows themselves (`modules/CastBars.lua`, `modules/SecureFollow.lua`); two unused
  exports removed from `settings/Schema.lua`; the order of the words in one tooltip (`settings/General.lua`); comments in
  `modules/Providers.lua` and `modules/UnitButtons.lua`. No flow and no report section came or went.
- **Read in the standard:** `debug-logging-§8` and `debug-logging-§9` again, the rest of that section unchanged since the
  last check; `releasing-§2` B18 and W7.
- **Commit gate:** 853 passed, 0 failed, 1 skipped, for Retail and for WoW Forever, serial and with 4 jobs; luacheck 0
  warnings, 0 errors in 102 files; no function above CCN 15; 55 perf budget checks, 0 over.

Debug logging is off at every login and lasts one session (`NS.State.debug`).

## Flows and decision points

| Flow | Class | Where | Trace |
|---|---|---|---|
| F1 login, saved settings upgraded | main | `core/Database.lua:241` | `[Migrate]`, held until logging is on; a failed step always |
| F2 login, frames built, launcher | main | `core/LauncherSetup.lua:97`, `modules/Providers.lua:477`, `modules/SecureFollow.lua:234` | `[Init]`, `[Launcher]`; Edit Mode's refusal and a missing secure wrap, held |
| F3 party joined or left, party frames found | main | `core/PartyFrameEnhanced.lua:268`, `modules/Providers.lua:297` | `[Party]`, `[Provider]` with the cause when none is found |
| F4 cast event to bar shown or hidden | main | `modules/CastBars.lua:349`, `modules/CastBars.lua:145` | `[Cast]`: shows, hidden and why, interrupted, nothing to read |
| F4a an empowered cast's stage marks drawn or not (Retail) | minor | `modules/CastBars.lua:192`, `modules/CastBars.lua:224` | `[Cast]`: refused with the client's words, not given, or secret |
| F5 combat entered and left, held secure writes | main | `core/PartyFrameEnhanced.lua:280`, `core/PartyFrameEnhanced.lua:287` | `[Combat]`, `[Secure]` |
| F6 target frame shown or hidden, and painted | main | `modules/TargetFrames.lua:299`, `modules/UnitButtons.lua:245` | `[Target]` with the reason when hidden, `[Secure]` |
| F7 pet frame shown or hidden | main | `modules/PetFrames.lua:101`, `modules/UnitButtons.lua:245` | `[Pet]` with the reason when hidden, `[Secure]` |
| F8 range fade | minor | `modules/RangeFade.lua:479` | `[Fade]`, on change, with the spells; a refused opacity once |
| F9 elements placed, stack dragged, positions reset | main | `modules/Anchor.lua:249`, `modules/Anchor.lua:475` | `[Anchor]`, a drop that is not saved included |
| F10 in-combat follow, attached and taken off | minor | `modules/SecureFollow.lua:164`, `modules/SecureFollow.lua:202` | `[Follow]`; a wrap that stays has a line for each of its two causes |
| F11 unlock and lock, the stand-in | main | `modules/Preview.lua:61` to `modules/Preview.lua:146` | `[Preview]`, refusals with their guard |
| F12 setting written, reset, a unit's own style | main | `settings/Schema.lua:303`, `settings/ElementRows.lua:292` | `[Set]`, the styles a page's Defaults drops included |
| F13 profile switched, copied, reset, deleted | main | `core/PartyFrameEnhanced.lua:325` | `[Profile]`, `[Set]` |
| F14 verb unknown or refused | minor | `settings/Slash.lua:303`, `settings/Slash.lua:524` | `[Cmd]` with the guard |
| F15 stand-down and stand-up | main | `core/LifecycleSetup.lua:29`, `core/Bus.lua:83` | `[Lifecycle]`; refused events under `[Bus]` |
| F16 first-run skin picker and notice | minor | `core/SkinSetup.lua:365`, `core/SkinSetup.lua:412` | `[Skin]` when held for combat |
| F17 settings opened, refused in combat | main | `settings/OptionsSetup.lua:48` | `[Cfg]`, `[TIMING]` |
| F18 action blocked by the client | main | `core/PartyFrameEnhanced.lua:308` | `[Secure]`, always written |
| F19 settings opened from a stack's mark or a right-click | minor | `modules/Anchor.lua:300` | F17's: the library opens or refuses, and says so |

## The addon's own lines

| Tag | Where | Fires |
|---|---|---|
| `[Migrate]` | `core/Database.lua:256`, `:265`; a failed step, always written | once per login that upgrades |
| `[Bus]` | `core/Bus.lua:97` | per stand-up with a refusal |
| `[State]`, `[Party]`, `[Combat]` | `core/PartyFrameEnhanced.lua:259`, `:272`, `:282`, `:295` | per event |
| `[Secure]` | `core/PartyFrameEnhanced.lua:68`, `:108`, `:182`, and a blocked action, always written; `modules/UnitButtons.lua:85`, `:87`, `:89` | per key held; per flush; per feature per change |
| `[Profile]`, `[Set]` for profiles | `core/PartyFrameEnhanced.lua:329`, `:372` | per event |
| `[Provider]` | `modules/Providers.lua:251`, `:254`, `:257`, `:440`, `:470`, `:474` | on change; once |
| `[Anchor]` | `modules/Anchor.lua:249`, `:480`, `:485`, `:492` | per pass that moved something; per act |
| `[Cast]` | `modules/CastBars.lua:135`, `:140`, `:183`, `:197`, `:201`, `:210`, `:230`, `:414`, `:482`, `:625` | on change per unit; per interrupt; once |
| `[Target]` | `modules/TargetFrames.lua:260`, `:264`, `:318`; `modules/UnitButtons.lua:136` | on change |
| `[Pet]` | `modules/PetFrames.lua:116`; `modules/UnitButtons.lua:136` | on change |
| `[Fade]` | `modules/RangeFade.lua:205`, `:208`, `:482`, `:593`, `:621` | on change; once |
| `[Follow]` | `modules/SecureFollow.lua:171`, `:192`, `:225`, `:228`, `:238` | per pass that wrapped something; per stand-down that left a wrap; once |
| `[Preview]` | `modules/Preview.lua:61`, `:109`, `:114`, `:137`, `:139`, `:146`; `settings/Slash.lua:162` | per act |
| `[Set]` for a unit's style | `settings/ElementRows.lua:247`, `:298` | per act |
| `[Cmd]` | `settings/Slash.lua:305` | per refusal |
| `[Skin]` | `core/SkinSetup.lua:380`, `:424` | once per hold |

The library writes `[Debug]`, `[Init]`, `[Set]`, `[Cmd]`, `[Cfg]`, `[Launcher]`, `[Lifecycle]`, `[Skin]`, `[TIMING]`, `[Perf]` and
`[Diag]` through the sinks the addon passes it.

## The report's sections (`modules/Diagnostics.lua`)

| Section | What it prints |
|---|---|
| identity | stored and code schema version, profile, the holds, preview, combat, party, the perf state |
| settings | what differs from the defaults, and five always |
| units | the styles units have of their own |
| party | per unit: included, class |
| frames | the frame system chosen and found, and the frame per unit; the resolve's state |
| placement | per feature: mode, stored and applied position |
| elements | per feature per unit: shown, its own state, and why it is not shown |
| rangefade | mode, spells found, the unit map, what each unit is faded to now |
| secure | held writes, blocked actions, the in-combat follow and the first reason it was refused |
| events | what the client refused; any missing library part |
| timing | how long pages, unlock and lock took |

## Errors the addon catches

Each `pcall` was read again, against debug-logging-§8, *Errors caught*.

| Where | What says so |
|---|---|
| `core/Compat.lua`, every one | nothing, listed in `docs/debug.md`, *Deliberately not logged* |
| `core/Database.lua:232`, `modules/Providers.lua:463` and `:465`, `modules/SecureFollow.lua:177` and `:203`, `modules/CastBars.lua:195` | a line with the client's words |
| `core/PartyFrameEnhanced.lua:103`, `modules/SecureFollow.lua:209` | the client's own error handler |
| `core/CoreSetup.lua:82` | the list of refused events in the report |
| `core/SkinSetup.lua:353`, `settings/Schema.lua:209` | raised again |
| `modules/RangeFade.lua:201` | a line that names the stand-in |
| `modules/RangeFade.lua:532`, `:537`, `:554`, `:571`, `modules/StandIn.lua:78`, `core/CoreSetup.lua:24`, `:51`, `:54`, `core/Util.lua:28` | nothing: a probe of a frame, a unit or a font that may refuse by design, where drawing with the fallback is the intended result |
| `modules/Diagnostics.lua`, `modules/RangeFade.lua:303` | `unreadable` in the report |
