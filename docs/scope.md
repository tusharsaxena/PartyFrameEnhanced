# Scope

## What it does

Adds three **elements** for the player and party1–party4, which neither Blizzard's party frames nor
EllesmereUI's show:

- a **cast bar** per party member;
- a **target frame** per party member — what that member is targeting: name, health, class or
  reaction color, raid marker; click to target it; optionally (PFE#7, both off by default) up to four of
  the target's harmful auras and a target-of-target line;
- a **pet frame** per party member — name, health, raid marker; click to target the pet.

**Unlocked** (`/pfe unlock`), every element shows made-up content through its live paint, one state per
unit so each color setting shows: the cast bars a plain cast (party1), a channel (party2), a cast that
cannot be interrupted (party3), a held interrupt (party4) and, on Retail, an empowered cast (your own);
the target frames a hostile, neutral and friendly NPC and, on party4, a player target, the collection's
sample hunter (`LibKa0s-Sim-1.0`) in its class color; the pet frames one placeholder each. Solo in
attached mode only party1's set shows, on the stand-in party frame; free placement shows all five.

Each feature either **attaches** its elements to the party frame currently showing each unit
(Blizzard classic, Blizzard raid-style, or EllesmereUI — detected automatically, overridable) or
stacks them in one movable **free-placement** group. Every element fades with its party member's
frame when that member is out of range. On the frame systems that re-sort in combat (EllesmereUI,
Blizzard raid-style), the clickable target and pet frames follow their member through an in-combat
reshuffle by a restricted snippet wrapped on the member frames (`modules/SecureFollow.lua`, #3, not
yet confirmed in the client); anything that snippet does not cover fades out and comes back on
`PLAYER_REGEN_ENABLED`.

It runs on **Retail Midnight and WoW Forever** (Interface 120107, 16001), from one codebase; every
feature serves both clients. English only.

## What it deliberately does not do

- **Raid frames, or anything out of a party.** The addon is party-only by design: solo or in a raid it
  shows nothing (`/pfe unlock` previews it). Arena frames are a separate feature (#11).
- **Other frame systems** — ElvUI, Cell, Grid2, VuhDo, DandersFrames. The provider interface makes
  each one additive, but none ships in v2.0.0 (#2).
- **Replace or restyle the party frames themselves.** It never hides, reparents, moves or calls into a
  Blizzard or EllesmereUI frame; it only reads their position and unit, and only through
  `hooksecurefunc` / `HookScript`. The one attachment is the in-combat follow's secure wrap on a
  re-sorting provider's member frames, whose pre-body moves only this addon's own buttons and never
  blocks the frame's own handler (`docs/ARCHITECTURE.md`, Taint Notes). The one other read is EllesmereUI's configured party frame size,
  taken read-only from its saved settings (`EllesmereUIDB`) to size the preview stand-in out of a
  party (a recorded `library-stack-§6` deviation in `docs/ARCHITECTURE.md`).
- **Power, focus, buffs, aura timers.** The target frame is a compact "who is my party member
  hitting or healing" readout, not a second unit frame. Its two extras (PFE#7) stop at up to four
  harmful aura icons with stack counts and one target-of-target line; the auras are drawn out of combat
  only, because the game refuses aura reads to addons in combat (client-quirks-§2).
- **Range to a member's target.** Own range check (PFE#13) measures the range to the party member;
  a target frame never fades by the range to the member's target, a compound token outside
  `UnitInRange`'s group-member domain (the owner's ruling, 2026-12-13).
- **Per-unit styling.** Every element of one feature shares one style; only position differs.
- **Decide anything from a secret value.** "Hide the target frame when the target is me" is not
  offered: comparing a compound unit token is always secret in Midnight, so it cannot be decided in
  Lua.
- **Follow a mid-combat reshuffle on Blizzard's classic party frames**, or onto a member frame created
  in combat. Lua cannot move secure frames in combat, and there is no wrapped frame to move them from,
  so they fade out when their anchor stops matching and come back on `PLAYER_REGEN_ENABLED`.
- **Translate.** English only for now; the locale seam ships.

Why these limits exist, with the evidence, is the design spec:
[superpowers/specs/2026-09-15-party-frame-enhanced-design.md](superpowers/specs/2026-09-15-party-frame-enhanced-design.md).
