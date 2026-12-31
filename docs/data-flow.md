# Data flow

The core mechanic as a pipeline. The README's *How the bars and frames work* is the same pipeline told to a player;
the two must not contradict each other.

## 0. Whether the addon is awake

`NS.Units.InParty()`: `IsInGroup() and not IsInRaid()`. Out of a party the provider map is empty, no
unit event is registered, and every element is hidden unless preview is on. `GROUP_ROSTER_UPDATE`
republishes VISIBILITY when the answer flips, and each feature re-syncs its events from it. Out of a
party the roster handlers that stay registered return early: Providers bursts only while its map still
holds a frame (the flip out of a party empties it), and the cast bars recolor only in a party (PFE-11).

## 1. Where the frames are

```
GROUP_ROSTER_UPDATE / PLAYER_ENTERING_WORLD / EDIT_MODE_* / ADDON_LOADED(EllesmereUI)
  + hooksecurefunc on the frame systems' refresh functions + OnShow/OnHide/OnAttributeChanged hooks
        │  (each only sets a flag and schedules)
        ▼
Providers: one coalesced resolve on the next frame, follow-ups at 0.1 s and 0.5 s
        │  (C_Timer.NewTimer handles: the stand-down's Providers:Suspend cancels all three)
        │  pick the provider (Automatic: EllesmereUI if shown, else Blizzard raid-style/classic)
        │  read each visible member frame's unit (displayedUnit → unit → GetAttribute("unit")),
        │  reject secrets; only player/party1–4 map (a raidN token maps to nothing);
        │  Blizzard classic shows no player, so the player maps to PlayerFrame (#8)
        ▼
unit → frame map ── changed? ──► LAYOUT message
```

Preview out of a party adds one source: the stand-in fills party1 when no real frame does
(`Providers.SetStandIn`, resolved at once rather than next frame).

## 2. Where each element goes

```
LAYOUT / CONFIG(section) / PROFILE
        ▼
Anchor, per feature:
  attached → SetPoint(element, point, FrameFor(unit), relativePoint, x, y)   (skipped if the key is unchanged)
  free     → stack the five elements from the feature's saved position (growth, spacing)
  secure element in combat, its new frame wrapped by SecureFollow (Covers) → not faded: the snippet
                            already moved it; forget the memo; PLAYER_REGEN_ENABLED re-pins
  secure element in combat, anything else → fade to 0 and mark dirty; PLAYER_REGEN_ENABLED re-anchors

In combat, on a re-sorting provider (EllesmereUI, Blizzard raid-style), modules/SecureFollow.lua:
member frame's `unit` attribute changes (secure code, the provider's own sort)
        ▼
our wrapped OnAttributeChanged pre-body (restricted), reading our header's attributes
  (pfe-provider, <f>-live, <f>-point/-rel/-x/-y, <f>-match and the edges, synced out of combat only)
        ▼
ClearAllPoints + SetPoint on that unit's target and pet buttons, anchored to the member frame
```

## 3. What each element shows

```
Cast bar      UNIT_SPELLCAST_* (RegisterUnitEvent per unit)
                → UnitCastingInfo / UnitChannelInfo (name, texture, notInterruptible)
                → duration object → StatusBar:SetTimerDuration   (never Lua arithmetic on a secret)
                → stop / interrupted / failed from the event, not from the clock
              empowered cast (PFE#4) → UnitEmpoweredStagePercentages → one mark per stage
                (none when a share is secret, or the client refuses or gives none; the console says which)
              Show cast target (PFE#6) → UnitSpellTargetName / UnitSpellTargetClass
                → SetFormattedText after the spell's name (class color only when plain)
Target frame  UNIT_TARGET (per owner) / PLAYER_TARGET_CHANGED (the player's own)
                → name, class/reaction color, marker
              health ticker (0.2 s, only while a target frame is shown) → SetMinMaxValues/SetValue,
                and a full repaint of a shown button whose unit had not resolved (nil name);
                while target of target is on (PFE#7) it also runs for it:
                UnitName(partyNtargettarget) → SetFormattedText
Pet frame     UNIT_PET (owner) + UNIT_HEALTH / UNIT_MAXHEALTH / UNIT_NAME_UPDATE (per pet token)
                → name, owner's class color, marker
              RAID_TARGET_UPDATE → every allowed pet frame's marker
```

Every paint reads its unit's style through `NS.UnitStyle.For(section, unit)` (`core/UnitStyle.lua`,
PFE#5): the section itself, or the unit's own overrides over it.

## 4. How faded it is

```
Each element is a child of its unit's feature fade frame, itself a child of the unit's fade frame
(modules/RangeFade.lua). Copy party frame writes the unit's fade frame; Own range check the feature's.
Copy party frame, EllesmereUI / Blizzard raid-style:
  member frame:SetAlpha(a)                     ─ hooksecurefunc ─►  fade:SetAlpha(a)
  member frame:SetAlphaFromBoolean(flag, t, f) ─ hooksecurefunc ─►  fade:SetAlphaFromBoolean(flag, t, f)
  (seeded from GetAlpha on LAYOUT; a secret number SetAlpha refuses → the frame's outOfRange flag)
Copy party frame, Blizzard classic (no range fade of its own):
  UNIT_IN_RANGE_UPDATE → UnitInRange(unit) → fade at 0.5 when out of range
Own range check (PFE#13), any frame system:
  0.5 s ticker (while a spell is resolved) / UNIT_IN_RANGE_UPDATE
    → dead: C_Spell.IsSpellInRange(resurrect) · alive: C_Spell.IsSpellInRange(friendly spell)
    → nil answer or no spell: UnitInRange(unit)
    → each feature fade: AlphaFromBool(flag, 1, general.rangeAlphaCast / Target / Pet)
       (a secret flag → SetAlphaFromBoolean; an unchanged plain flag writes nothing)
  SPELLS_CHANGED → re-resolve the class's spells to the highest rank known
Off / preview / suspended / no party frame (Copy party frame) → every fade 1
```

The client multiplies the fade frame's alpha into the element's own, so the element's alpha stays its
own: the Master opacity, the reshuffle fade, the cast bar's fade-out.

## 5. Whether it is shown

Every element runs the same ladder, first failing rung hides: `NS.IsStoodDown()` — the one latch,
held for a perf run or for the player's own *Enable* switch — → master enable →
feature enable → preview (show placeholders, stop) → in a party (`NS.Units.InParty`) → General
visibility vs. the combat flag → unit
included and exists → attached: a frame for the unit → the feature's own condition (casting / has a
target / has a pet). The secure target and pet frames express the later rungs as a state driver.

## The disabled state is total

Moved here from the hub ([ARCHITECTURE.md](ARCHITECTURE.md#the-disabled-state-is-total) keeps the summary).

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
   `slash-commands-§7` row under [Documented deviations](ARCHITECTURE.md#documented-deviations)). That restoring re-wrap runs through
   `xpcall` with `geterrorhandler()`, as the wrap itself is guarded: a refusal is reported, never
   discarded, and the unwrap pass goes on to the next frame. A frame whose unwrap the client itself
   refuses stays wrapped and gated off the same way, and the `[Follow]` line says so with its words;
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

## Where each stage lives

Stage 1 is `modules/Providers.lua`, stage 2 `modules/Anchor.lua`, stage 3 `modules/CastBars.lua`,
`modules/TargetFrames.lua` and `modules/PetFrames.lua` (the last two over `modules/UnitButtons.lua`),
stage 4 `modules/RangeFade.lua`, and stage 5 is each feature's `shouldShow` / state driver over
`modules/Element.lua`'s shared rungs. Preview mode (`modules/Preview.lua`, on exactly while UNLOCKED
— its only switch, options-ui-§15) is rung 3 of stage 5, and it also holds every fade at full alpha.
