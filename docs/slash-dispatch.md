# Slash dispatch

`/pfe` and `/partyframeenhanced` are registered through AceConsole (`settings/Slash.lua`,
`Sl:Register`). Dispatch, help rendering, formatting and value parsing are `LibKa0s-Slash-1.0`'s; the
addon owns the ordered `NS.COMMANDS` table of positional `{name, desc, fn}` triples and passes it in.
The landing page renders the same table.

## Commands

| Verb | What it does | Reserved |
|---|---|---|
| `help` | the command list | yes |
| `config` (alias `options`) | opens the settings panel on its landing page (bare `/pfe` does the same); refused in combat with a gray notice | yes |
| `skin` | the skin picker a new profile shows, on demand, whatever `skin.pickerSeen` says (LibKa0s v1.82.0's `O.SkinVerb`, through `NS.RunSkinVerb` with `NS.SkinPickerSpec()`). In combat a gray line on every call and nothing shown; queued behind another Ka0s addon's picker, the library's line; without LibKa0s, `/pfe skin is unavailable: the LibKa0s library did not load.` **Refuses while the addon is disabled** | yes |
| `enable` / `disable` | the addon-wide switch. **Aliases for the Master-controls *Enable Party Frame Enhanced* row** (slash-commands-§2), never a second switch: both write `enabled` through `NS.SetByPath`, run its `onChange` (`NS.PublishVisibility`) and hold no state of their own. On a load without LibKa0s the row is absent and the write lands through the schema's `writeThrough` list, without the `onChange`. The echo is the shared `path = value` formatter, read back from the store after the write | yes |
| `list` | every setting and its value, grouped by page | yes |
| `get <path>` | one setting's value | yes |
| `set <path> <value>` | sets a setting through the write seam; echoes the stored value | yes |
| `reset <path>` | one setting back to its default | yes |
| `resetall` | the global reset: the active profile back to defaults | yes |
| `resetposition` | every free-placement stack back to its default position (`NS.Anchor.ResetPositions`). **Refuses while the addon is disabled** — one line, the library's | no |
| `lock` | locks the elements and leaves preview mode. **Refuses while the addon is disabled** | no |
| `unlock` | unlocks them for dragging, with placeholder content; refused in combat with a gray notice. **Refuses while the addon is disabled**, at the dispatcher — before the write seam | no |
| ~~`test`~~ | **Removed** (options-ui-§15). Unlocking already is this addon's preview, so `unlock` / `lock` are the switch and a second verb for the same state was the finding (anti-pattern #80). What it did — placeholders at the real party frames in a party, a stand-in party frame for party1 out of one, refused in combat, disabled or suspended; ends when combat starts | no |
| `status` | the detected frame system, which units have a frame, each feature's state, how the out-of-range fade is running (copied from a frame system, the classic frames' own range check, Own range check by your spells, waiting, or off), whether preview is up and on what, and anything switched off (including not being in a party). **A report** (debug-logging-§15): written to the debug console through `NS.DebugLog:Report` under a `/pfe status` header, whether logging is on or off and without changing it, the console revealed, and exactly one chat line, *status: N lines written to the debug console. Use Copy to share it.* Without LibKa0s the lines print in chat with no pointer | no |
| `debug [on\|off\|diagnostics]` | bare (or any other word): toggles the console window; `on`/`off`: the session logging flag; `diagnostics`, in any case: the diagnostics report, the same as the verb below | yes |
| `diagnostics` | writes the diagnostics report into the debug console, after whatever it already holds, whether logging is on or off, turns logging on for the session if it was off, and reveals the console. These two forms are the only ones: `/pfe diag`, `/pfe dump` and `/pfe dx` are unknown commands, and `/pfe debug diag` toggles the console. What it prints: [debug.md](debug.md) | yes |
| `perf [...]` | the LibKa0s-Perf guided capture; bare opens the step panel | yes |
| `version` | the addon version from the TOC | yes |
| `profile [<name>\|list\|current\|use\|new\|copy\|delete\|reset]` | profile management. Bare lists the profiles, the current one marked, and then the sub-verbs. A first word that is a sub-verb, in any case, runs it; anything else is a profile **name** and switches to it: the whole rest of the line, one pair of surrounding quotes stripped, case and inner spaces kept (`/pfe profile "Tank Two"`). The list and the switch are `LibKa0s-Slash-1.0` minor 17's `cli:CliProfile` and `cli:ProfileSwitch`, so they read as every Ka0s addon's do, and `use <name>` routes through the same `ProfileSwitch`. A switch goes only to a profile that exists and never creates one: an unknown name is refused with a *Did you mean* for a case-only mismatch and the list, the current profile answers *Already on profile*, and a switch in combat is refused. A profile named like a sub-verb is reached with `use`. The other sub-verbs check the name first too: `new` refuses a name that already exists instead of wiping it (so it only ever creates, and switches with no reset after: one PROFILE broadcast), `copy` refuses a missing name and the current profile, and `delete` refuses a missing name as well as the current profile. **Live while the addon is disabled** | no |

## The disabled state

**The addon stands down; the command surface does not.** Those are two separate facts and they are
not in tension. The stand-down is total — every registration unregistered, every timer canceled,
nothing drawn, nothing written from a game event (slash-commands-§7, and
[ARCHITECTURE.md](ARCHITECTURE.md#the-disabled-state-is-total)) — while the dispatcher, the
`COMMANDS` table, the settings registration and the launcher registration are **setup**, not
features: they come up on load in either state and stay up. Keeping them live costs nothing the
stand-down was trying to reclaim. The addon is inert; its command surface is not the addon.

`Sl:Register` runs in `addon:OnInitialize` in either state, so `/pfe` is always registered.

**Every reserved verb answers, and the bare `/pfe` opens the settings panel.** `help`, `config`,
`version`, `enable`, `disable`, `debug`, `diagnostics`, `perf` and the whole schema CLI — `get`, `set`, `list`,
`reset`, `resetall` — all behave exactly as they do when the addon is running. A player must be able
to read and repair settings and to reach the panel while the addon is off, which is precisely when
they are most likely to need to, and `enable` above all or the switch only goes one way. `debug`,
`diagnostics` and `perf` are diagnostics rather than features: the usual reason to reach for any of
them is that the addon is misbehaving. The report says the addon is stood down rather than printing
empty data.

> The standard narrowed this surface to `enable` and `help` at v2.56.0 and **reversed it at
> v2.57.0**, after `/pfe` on a disabled addon answered with a refusal instead of the panel — the one
> surface a player uses to switch it back on by hand. This addon tracks the reversal (LibKa0s
> v1.41.0, `LibKa0s-Slash-1.0` minor 13).

**Only a verb that drives the features refuses.** With `enabled` false, `skin`, `resetposition`,
`lock` and `unlock` answer on **one** tagged line and do nothing else — no partial work, no side
effect, no second line. The last three drive what the addon draws, and unlocking *is* this addon's
preview switch (options-ui-§15); `skin` opens the picker, which unlocks while it is up (its eye toggles the lock, and a close
locks again what it unlocked), and the reserved verb is
refused while disabled (ruling D-16 of the 2026-10-30 skin fonts run). Acting would be wrong twice over: the player asked for something the addon is
standing down from, and a silent no-op leaves them with no clue why nothing happened.

**The gate is the library's.** `settings/Slash.lua` hands `LibKa0s-Slash-1.0` an `isEnabled` reader
and a `brandName`, and the dispatcher does the rest; the refusal's wording lives in
`cli:DisabledLine()` and is the collection's, never re-spelled here. The gate sits **after** the
`COMMANDS` lookup, so a typo still gets `unknown command '<verb>'` and the index: a misspelling is
the addon failing to understand, not the addon refusing. The same answer goes to a reserved verb the
addon never registered: nothing was refused, so nothing says it was (`LibKa0s-Slash-1.0` minor 14).

**The perf hold has its own line.** The descriptor's `isPerfHeld` reads `NS.lifecycle:IsHeld("perf")`
at dispatch time (`LibKa0s-Slash-1.0` minor 24, LibKa0s v1.129.0). With `enabled` on and a perf capture
holding the addon down, the same four feature verbs answer the collection's `cli:PerfHeldLine()`, *Not
available during a performance capture.*, and reach no handler; `/pfe enable` would be false advice
there (slash-commands-§7, *Which refusal, by hold*). The disabled line wins when both holds are taken.
The Lock frame row's validate (`NS.AcceptLock`, `modules/Preview.lua`) prints the same line through
`NS.PerfHeldLine()`, as its disabled arm prints `NS.DisabledLine()`. Until v1.129.0 this addon refused
an unlock under a perf run in its own gray wording and let `resetposition` and `skin` run.

**Its refusals reach the debug console too.** The descriptor's `debug` is this addon's gated sink,
so every refusal the dispatcher decides (this gate, an unknown verb, a `get` / `set` / `reset` the
parser or the store refuses, a refused profile switch) writes one `[Cmd] refused <verb>: <guard>`
line after its chat line (`LibKa0s-Slash-1.0` minor 18). The addon logs none of them itself, and
matches no chat line to find them; a refusal `settings/Slash.lua` decides (the lock toggle, the
profile sub-verbs) is its own. The tags: [debug.md](debug.md).

**The live set this addon declares** is the standard's thirteen reserved verbs (`diagnostics` joined
them at `LibKa0s-Slash-1.0` minor 16) plus two of its own, on the same
reasoning rather than as exceptions to it: **`status`** is a diagnostic like `debug` (it changes
nothing, and its first flag is `addon disabled`, so refusing it would delete the answer), and
**`profile`** is settings management in the class of the schema CLI (a switch to a profile that has the addon on stands it back up through the
profile handler; `profile` is not on the library's `lib.LIVE_VERBS`, so the host lists it). Declaring `liveVerbs` **replaces**
the library's default, so the thirteen are spelled out beside them. Widening is conformant; narrowing
would not be.

`tests/test_slash.lua` and `tests/test_disabled.lua` pin all of it: the bare `/pfe` opens the panel
while disabled, every reserved verb but `skin` answers normally, the four refused verbs (`skin`,
`resetposition`, `lock`, `unlock`) answer on exactly one line matching the library's own, and the seam
is never entered.

## Output

The library's shape and colors (slash-commands-§5): green header, azure `[page]` groups, gold paths,
white values, no trailing colon; every line carries the cyan `[PFE]` tag through `NS.Print`.

## Degraded

With LibKa0s absent the stub in `settings/Slash.lua` still dispatches the host verbs; the schema verbs
(`list`, `get`, `set`, `reset`, `resetall`) each print the one library-absent line
(`/pfe <verb> is unavailable: the LibKa0s library did not load.`), and both forms of the report print
the same line for `/pfe diagnostics` from the DebugLog stub in `core/DebugLogSetup.lua`. `enable` and `disable` still
WRITE — through the schema's `writeThrough` list, and only their echo degrades to that line — because
the pair must never be one-way, whatever else is missing. The stub carries the library's two profile
members, `CliProfile` and `ProfileSwitch`, and both print the same library-absent line for `/pfe profile`
and switch nothing, so `profile <name>`, `profile list` and `profile use` degrade to that line and the
bare `profile` prints it above the sub-verbs; `current`, `new`, `copy`, `delete` and `reset` still act
on AceDB. The stub is the shape the
library's Slash document (version 17, *The degradation stub*) prescribes: the help, landing and
profile rows render as plain `cmd  desc`, with no copy of the library's formatter or parser.

The stub carries the disabled gate too, in the library's shape: the same live set, the same
after-the-lookup ordering (a reserved verb with no registered command is unknown here too), the same
one-line refusal built from the same format string, and the same line under the `help` header. That
format string is the one library string the stub carries, and `tests/test_surface_parity.lua` pins it
byte for byte against the library's `DISABLED_LINE_FORMAT`. `core/LifecycleSetup.lua` likewise degrades to a hold-set latch of its
own — the library's contract at its smallest, not a second mechanism — so a build without LibKa0s
still stands down, and still stands up only when the last hold is released.
