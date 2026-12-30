# Party Frame Enhanced: debug coverage, fix list (2026-12-30)

Every row is for both clients. None is in the newest audit (`docs/audits/2026-12-30/`).

## Blocks a release

| Row | Stable id | Flow | Where | Rule |
|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/TargetFrames.lua:logTarget` | F6 | `modules/TargetFrames.lua:304` | debug-logging-§4 |
| DC-2 | `DEBUG:unsafe:modules/SecureFollow.lua:onRefused` | F10 | `modules/SecureFollow.lua:166`, `modules/SecureFollow.lua:167` | debug-logging-§4, §8 |
| DC-3 | `DEBUG:unsafe:core/Bus.lua:BusStandUp` | F15 | `core/Bus.lua:96` | debug-logging-§4 |
| DC-4 | `DEBUG:missing:core/Database.lua:RunMigrations` | F1 | `core/Database.lua:254`, `core/Database.lua:262` | debug-logging-§8 |
| DC-5 | `DEBUG:missing:modules/CastBars.lua:start` | F4 | `modules/CastBars.lua:337`, `modules/CastBars.lua:339` | debug-logging-§8 |
| DC-6 | `DEBUG:missing:modules/UnitButtons.lua:Allowed` | F6, F7 | `modules/UnitButtons.lua:162` | debug-logging-§8 |
| DC-7 | `DEBUG:missing:modules/Providers.lua:logResolve` | F3 | `modules/Providers.lua:226`, `modules/Providers.lua:198` | debug-logging-§8 |
| DC-8 | `DEBUG:missing:settings/ElementRows.lua:RestoreDefaults` | F12 | `settings/ElementRows.lua:259` | debug-logging-§8, §10 |

| Row | Before | After, with an example | Fires | Test |
|---|---|---|---|---|
| DC-1 | The line tests the target's name for being there with `or`. The client may hand that name over as a secret value, and testing one may raise an error; the addon's own notes say to compare with nil instead, as the pet line does | The name is compared with nil. The line reads the same: `[Target] party1 targets Boar`, `[Target] party1 targets <secret>`, `[Target] party1 targets nothing` | on change, as today | the three wordings, and a source check that no name is tested bare (the kit's stand-in for a secret cannot catch such a test) |
| DC-2 | The refusal's text and key are built with logging off. The reason is then thrown away: the frame is never tried again and the report has only a count | Nothing is built for the log while it is off. The first reason is kept as it came, and the report prints it: `follow: header=yes wrapped=4 refused=1 (<the client's words>)` | once per distinct reason, as today | a refused frame with logging off joins no text, and the report names the reason |
| DC-3 | When the client refuses an event as the addon is switched back on, the list of names is joined for the log, logging on or off | Nothing is joined while logging is off. The line reads the same while it is on, and the report still lists refused events | per stand-up with a refusal | a refused event with logging off joins no text; with it on, one line |
| DC-4 | The upgrade runs at login, when logging is always off, so its success lines can never appear. A failed step does appear | The lines wait and appear when logging is turned on: `[Migrate] v6 -> v7 (1 profiles)`, and `[Migrate] profile 'Default' moved onto the skin` when the check after the ladder changes one | once per login that upgrades | an old store upgraded with logging off, then on: the lines are there once; a current store holds nothing |
| DC-5 | A cast that shows a bar leaves no line. A cast event whose details the client does not give ends in no bar and no line either | `[Cast] party1 bar shows (cast)` when a unit's bar first shows, and again after it was hidden for a reason; `[Cast] party1 cast event, but the client gives no cast` for the other end | on change, per unit; not per cast | a shown cast, 100 more, and an event with nothing to read: one line, none, one line |
| DC-6 | A target or pet frame that is not allowed to show leaves `driver: hide` and no reason. The cast bars give theirs | `[Target] party3 not shown: no party frame for the unit`, `[Pet] all not shown: not in a party`, in the words the cast bars use; the report's button lines gain the same reason | on change, per feature | each reason played for both features |
| DC-7 | `[Provider] none: no party frames`, whatever the cause. A frame on screen whose unit cannot be read is skipped without a word | `[Provider] none: ellesmere is chosen but not loaded`, `... not in a party`, `... addon disabled`, `... no party frames on screen`; and `[Provider] 1 frame on screen without a readable unit` | on change, as today | each cause played once |
| DC-8 | A page's Defaults also drops every unit's own style, and no line says so. Dropping one unit's style has a line | `[Set] castbar: 2 units back to the shared style` | per press that dropped any | a page with two unit styles: one line; with none: no line |

DC-2 and DC-3 cost something only when the client refuses a frame or an event. They are listed as blocking because an
unsafe line always is.

## Does not block

| Row | Stable id | Flow | Where | Rule |
|---|---|---|---|---|
| DC-9 | `DEBUG:missing:settings/Slash.lua:PROFILE_VERBS` | F14 | `settings/Slash.lua:332`, `settings/Slash.lua:340`, `settings/Slash.lua:341`, `settings/Slash.lua:346`, `settings/Slash.lua:350` | debug-logging-§8 |
| DC-10 | `DEBUG:missing:modules/Anchor.lua:SavePosition` | F9 | `modules/Anchor.lua:427` | debug-logging-§8 |
| DC-11 | `DEBUG:missing:modules/Providers.lua:editModeCallback` | F2 | `modules/Providers.lua:440`, `modules/SecureFollow.lua:223` | debug-logging-§8 |
| DC-12 | `DEBUG:missing:modules/RangeFade.lua:logMode` | F8 | `modules/RangeFade.lua:451`, `modules/RangeFade.lua:200` | debug-logging-§8 |
| DC-13 | `DEBUG:missing:diagnostics:settings` | F12 | `modules/Diagnostics.lua:98` | debug-logging-§15 |
| DC-14 | `DEBUG:missing:diagnostics:rangefade` | F8 | `modules/Diagnostics.lua:182` | debug-logging-§15 |
| DC-15 | `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` | F16 | `core/SkinSetup.lua:372`, `core/SkinSetup.lua:423` | debug-logging-§8 |
| DC-16 | `DEBUG:noise:modules/UnitButtons.lua:ApplyDriver` | F6, F7 | `modules/UnitButtons.lua:65`, `modules/UnitButtons.lua:80` | debug-logging-§9 |
| DC-17 | `DEBUG:noise:modules/CastBars.lua:refreshShown` | F4 | `modules/CastBars.lua:137`, `modules/CastBars.lua:145` | debug-logging-§9 |

| Row | Before | After, with an example | Fires | Test |
|---|---|---|---|---|
| DC-9 | Chat only | `[Cmd] refused profile delete: current profile`, `[Cmd] refused profile copy: not found` | per refusal | each guard played |
| DC-10 | A dragged stack whose position the client does not give is not saved, and nothing says so | `[Anchor] castbar drop not saved: no position to read` | per event | a drop with no point |
| DC-11 | Two login facts go to the gated log, which is off at login, so they never appear: Edit Mode's exit callback refused, and the client lacking the secure-wrap call | The same two lines, held and shown when logging is turned on | once per login | each refused at login, then logging on |
| DC-12 | `[Fade] own, listening yes` does not name the spells the check found, or that it found none and fades nobody. A copied fade the client refuses is replaced without a word | `[Fade] own, listening yes, spells: heal 2061, resurrect 2006` or `spells: none for this class`; `[Fade] copied opacity refused: using the frame's own flag` | on change; the refusal once | a class with and without the spells; a refused opacity twice gives one line |
| DC-13 | The report lists settings that differ from the defaults, but not the styles one unit has of its own | `units: castbar party2 barAlpha=0.5`, one line per unit with a style, `units: none` without | in the report | a unit style set, and none |
| DC-14 | The report says how the range fade works, not which units are faded now | `fade now: player=1 party1=0.4 party2=<secret>`, on one line | in the report | one unit faded, and a secret opacity |
| DC-15 | Nothing | `[Skin] picker held: in combat`, `[Skin] notice held: in combat` | once per hold | the picker asked for in combat |
| DC-16 | One line per button, ten each time a party forms, visibility changes or the frames are unlocked: 178 of the 349 lines in a normal session | One line per feature: `[Secure] Target: 5 driver(s) set, [@party1target,exists] show; hide`. The report keeps each button's own | per feature per change | a party formed gives two lines, not ten |
| DC-17 | `is casting but hidden` comes back with every cast, because the end of the cast forgets it: 100 casts gave 100 lines. `docs/debug.md` says once per reason until the bar shows | Once per reason until the bar shows | on change | 100 hidden casts give one line; a shown bar brings the line back |

**Better left untraced** (to go in `docs/debug.md` with the ruling): each cast that shows as it should, each health update,
each member going in or out of range, and each pass of the range check. The end-of-combat line counts casts and target
events, and DC-14 puts the current fade in the report.

## For LibKa0s

- **L-1** `DEBUG:missing:LibKa0s/Schema.lua:logWrite` (`libs/LibKa0s/Schema.lua:481`): when a setting is written for one unit, the `[Set]` line names the
  setting and not the unit. `castbar.barAlpha = 0.5` for party2 reads the same as for everyone. The unit is known there.
  Low severity.
- Three more reach this addon and are already asked about by other addons' bundles of today, so they are not asked again:
  `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer`, `DEBUG:unsafe:LibKa0s/Schema.lua:ResetCounted` and
  `DEBUG:noise:LibKa0s/OptionsWidgets.lua:throttledCommit`.

## Side findings

- `docs/debug.md` has a "Deliberately not logged" part but no `## Not traced on purpose` heading. A ruling that leaves a flow
  untraced should add it.
- The suite's fake database does not call the profile-deleted callback, so `/pfe profile delete` leaves no line in the
  measuring run although it does in the game.
