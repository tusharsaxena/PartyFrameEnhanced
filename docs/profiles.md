# Profiles

AceDB profiles are user-visible: `settings/Profiles.lua` ships the AceDBOptions page (create, switch,
copy, reset, delete, and the per-character/class/realm scopes), and `/pfe profile …` offers the same
acts from chat.

## The `profile` verb

| Input | What it does |
|---|---|
| `/pfe profile` | lists the profiles, the current one marked, then the sub-verbs |
| `/pfe profile <name>` | switches to an existing profile; `"Tank Two"` or `'Tank Two'` strips the quotes, and case and spaces are kept |
| `/pfe profile list` / `current` | the list; the current profile's name |
| `/pfe profile use <name>` | the same switch as `profile <name>`, and the way to reach a profile named like a sub-verb |
| `/pfe profile new` / `copy` / `delete <name>`, `reset` | create and switch, copy into the current profile, delete, reset the current profile |

A first word is a sub-verb in any case (`/pfe profile LIST`); anything else is a profile name. The
list and the switch are `LibKa0s-Slash-1.0`'s (`cli:CliProfile`, `cli:ProfileSwitch`, minor 17), so
they read the same in every Ka0s addon. A switch goes only to a profile that exists: an unknown name
prints *No profile named*, a *Did you mean* when one profile matches but for case, and the list, and
creates nothing. Switching to the current profile says so, and a switch in combat is refused. The verb
answers while the addon is disabled; a switch to a profile that has the addon on stands it back up.
The switch's one debug line is the handler's below, not the verb's.

## What lives in a profile

Everything in `defaults/Profile.lua`: Master controls, the frame-system choice, and every feature's
settings — including each feature's free-placement position, so switching profile moves the stacks
too. The skin is in the profile too (`skin.*`: the source, the skin, the Scope, the Font and
texture overrides, the Font outline and whether the first-run skin picker was closed), so a switch changes the look. Session state (the debug flag, preview mode, the combat flag) is never in a profile.

The perf capture ring (`PartyFrameEnhancedPerfDB`) is deliberately **outside** the profile tree, so a
copy, reset or switch never touches it.

## What happens on a profile event

`core/Database.lua` registers one handler per AceDB event; each logs its one debug line
(debug-logging-§10) and then publishes **PROFILE** and **VISIBILITY**, forgets any unsaved text in a
settings box (`O.DropSaveDrafts`, LibKa0s v1.151.0), and refreshes an open panel.
Every module rebuilds from the new profile off that one message.

Before any of that, the adopt takes a shown first-run skin picker down without marking it seen (a
pending preview is put back), then applies the new profile's skin (`NS.ApplySkinChoice`), so every
handler of the messages already reads it. After the messages, the picker shows again if the new
profile has not closed it: a new or reset profile starts unseen (ruling O3), a copy carries the
source's flag, and the addon must be standing up.

The skin step and the enable latch run **before** PROFILE is published, and AceDB has already stripped
the outgoing profile of every value equal to its default, in place. So the cast bars, the target frames
and the pet frames never trust the section they bound at OnEnable: each re-binds it to the live profile
at every bulk entry (`rebind()` in `refreshAll`, `reskinAll`, `syncEvents` and the `OnLooksChanged`
receiver), so the skin step's repaint already reads the new profile (R6-PF1 for the cast bars, PFE-4
for the target and pet frames; `tests/test_profile_switch.lua`).

The lock state comes with the profile, with one exception: a profile stored unlocked and adopted in
combat (a `/pfe profile copy`, which has no combat check of its own, or another addon's
`SetProfile`) is relocked and stored locked, and prints *Locked — combat started*, so preview never
turns on mid-fight.

| Event | Debug line |
|---|---|
| switch | `[Profile] changed → <name>` |
| copy | `[Set] copied profile '<source>' → '<current>'` |
| reset | `[Set] reset profile '<name>' to defaults (N rows)` — N only when the addon drove the reset |

`/pfe profile new <name>` is a switch and nothing more: it refuses a name that already exists, so
`SetProfile` only ever creates, and a new profile is all defaults already. It writes the one
`[Profile] changed` line and publishes **PROFILE** once; there is no reset after it.

## The one step onto the skin

Each profile carries `skin.fullSkinReset`, the record of schema v4's step (FS-PF-FLIP,
[schema.md](schema.md#migrations)). The step runs from the ladder and first in every profile adopt
(switch, copy, reset), so a profile that never met the ladder still moves once, and a companion turned
off afterwards stays off. It has no schema row, so no Defaults button reaches it; a profile reset clears
it, and the step then runs against defaults.

## Reset all settings

`/pfe resetall`, the General page's *Reset all settings* and Profiles → *Reset Profile* are **one act**:
the active profile back to defaults, the profile list untouched (options-ui-§12).
