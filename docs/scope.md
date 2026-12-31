# Scope

## What it does

Adds three **elements** for the player and party1–party4, which neither Blizzard's party frames nor
EllesmereUI's show:

- a **cast bar** per party member;
- a **target frame** per party member — what that member is targeting: name, health, class or
  reaction color, raid marker; click to target it; optionally (PFE#7, off by default) a target-of-target line;
- a **pet frame** per party member — name, health, raid marker; click to target the pet.

**Unlocked** (`/pfe unlock`), every element shows made-up content through its live paint, one state per
unit so each color setting shows: the cast bars a plain cast (party1), a channel (party2), a cast that
cannot be interrupted (party3), a held interrupt (party4) and, on Retail, an empowered cast (your own);
the target frames a hostile, neutral and friendly NPC and, on party4, a player target, the collection's
sample hunter (`LibKa0s-Sim-1.0`) in its class color; the pet frames one placeholder each. The 2026-12-13
batch's features show too: three stage marks on your empowered cast (Retail, *Show empower stages*), the
library's first sample person after each cast and channel with *Show cast target*, its second as every
target's target of target with *Show target of target*, each in its class color (*Preview target* and
*Preview target of target* without the library). Party3's cast bar and target frame carry a long name, so
where a name is cut before the time or the percent shows
([test-sim/2026-12-30/](test-sim/2026-12-30/04_PLAN.md)). Under *Own range check*, party4 is the member out
of range, its cast bar, target frame and pet frame at their three opacities. Solo in attached mode only
party1's set shows, on the stand-in party frame, plus your own row beside your player frame on the
classic look with *Include my own row* on; free placement shows all five
([test-sim/2026-12-14/](test-sim/2026-12-14/04_PLAN.md)). Each free-placement stack shows its name and a gear
beside it while unlocked; the gear, or a right-click on the name or the plate behind the stack, opens that
feature's settings page. The stand-in fades in on unlock and out on lock by
General > **Window**, while the placeholders on it appear and leave at once; a join, a leave or a combat start
moves them at once too, and the stand-in fades on its own ([test-sim/2026-12-16/](test-sim/2026-12-16/04_PLAN.md)).

Each feature either **attaches** its elements to the party frame currently showing each unit
(Blizzard classic, Blizzard raid-style, or EllesmereUI — detected automatically, overridable) or
stacks them in one movable **free-placement** group. Every element fades when its party member is out
of range, copying the member's party frame by default or, under *Own range check* (PFE#13), measured by
the player's own spells at an opacity per feature. A unit may carry a style of its own (PFE#5, each
feature page's *Style for*). On the frame systems that re-sort in combat (EllesmereUI,
Blizzard raid-style), the clickable target and pet frames follow their member through an in-combat
reshuffle by a restricted snippet wrapped on the member frames (`modules/SecureFollow.lua`, #3; smoke
checks COMBAT-6 and COMBAT-9 to COMBAT-12 passed in the client on 2026-10-02); anything that snippet does not cover fades out and comes back on
`PLAYER_REGEN_ENABLED`.

It runs on **Retail Midnight and WoW Forever** (Interface 120107, 16001), from one codebase; every
feature serves both clients but the empowered cast's stage marks and color, which are Retail's
([ARCHITECTURE.md](ARCHITECTURE.md#per-client-features)). English only.

## What it deliberately does not do

- **Raid frames, or anything out of a party.** The addon is party-only by design: solo or in a raid it
  shows nothing (`/pfe unlock` previews it). Arena frames are a separate feature (#11).
- **Other frame systems** — ElvUI, Cell, Grid2, VuhDo, DandersFrames. The provider interface makes
  each one additive, but none ships in v2.2.0 (#2).
- **Replace or restyle the party frames themselves.** It never hides, reparents, moves or calls into a
  Blizzard or EllesmereUI frame; it only reads their position and unit, and only through
  `hooksecurefunc` / `HookScript`. The one attachment is the in-combat follow's secure wrap on a
  re-sorting provider's member frames, whose pre-body moves only this addon's own buttons and never
  blocks the frame's own handler ([taint.md](taint.md)). The one other read is EllesmereUI's configured party frame size,
  taken read-only from its saved settings (`EllesmereUIDB`) to size the preview stand-in out of a
  party (a recorded `library-stack-§6` deviation in `docs/ARCHITECTURE.md`).
- **Auras, power, focus.** The target frame is a compact "who is my party member hitting or healing"
  readout, not a second unit frame. Its one extra (PFE#7) is a target-of-target line. PFE-7 also drew
  the target's harmful auras; the owner removed them (ruling 2026-12-14, PFE-7b): no aura is read or
  drawn.
- **Range to a member's target.** Own range check (PFE#13) measures the range to the party member;
  a target frame never fades by the range to the member's target, a compound token outside
  `UnitInRange`'s group-member domain (the owner's ruling, 2026-12-13).
- **Per-unit placement or switches.** A unit's own style (PFE#5) covers the Bar, Text, Icon and Marker
  tabs only: each feature's switches and its Size and position tab stay one setting for every unit,
  because the free stack is one layout and its position is one holder.
- **Decide anything from a secret value.** "Hide the target frame when the target is me" is not
  offered: comparing a compound unit token is always secret in Midnight, so it cannot be decided in
  Lua.
- **Follow a mid-combat reshuffle on Blizzard's classic party frames**, or onto a member frame created
  in combat. Lua cannot move secure frames in combat, and there is no wrapped frame to move them from,
  so they fade out when their anchor stops matching and come back on `PLAYER_REGEN_ENABLED`.
- **Translate.** English only for now; the locale seam ships.

Why these limits exist, with the evidence, is the design spec:
[superpowers/specs/2026-09-15-party-frame-enhanced-design.md](superpowers/specs/2026-09-15-party-frame-enhanced-design.md).
