# Test and sim mode re-look, 2026-12-09: inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data` (unreleased command, read from the sibling
`dev-copilot` checkout), run on branch `feat/2026-12-09-addon-polish` at `cff4faf`. No focus area: the
whole addon. Read-only on addon code.

## Inputs

| Input | Value |
|---|---|
| Standard | **v2.128.0** (2026-12-08). The sibling `../WowAddonStandards` checkout was clean and its HEAD (`913f5eb`) equals `git ls-remote origin master`, so it stood in for the fetch. `STANDARDS.md` was also fetched from raw GitHub and matches. Sections read whole: preview-mode, options-ui, launcher, slash-commands, skinning, standalone-windows, frame-layering, compat, clients, client-quirks, forever-quirks, events-frames-taint, localization, savedvariables, library-stack, testing, automated-tests, documentation, anti-patterns. |
| Vendored LibKa0s | v1.129.0 (root `CLAUDE.md` provenance line). Sim document read at the tag: `git -C ../LibKa0s show v1.129.0:docs/api/Sim/version-7.3.12.5-docs.md`, matching `libs/LibKa0s/Sim.lua` minor 7 (timeline minor 3). Parts used: *Sample characters*, *The host contract (H1–H10)*, *What the library enforces, and what it only documents*. |
| Clients | `retail+forever` (`scripts/roster_clients.py PartyFrameEnhanced`). TOC `## Interface: 120105, 16001`. |
| Documented deviations | Three rows (`docs/ARCHITECTURE.md` → `## Documented deviations`): slash-commands-§7 (SecureFollow's wrap), library-stack-§6 (EllesmereUI configured party size for the stand-in), architecture-§5 (the skin picker's raw `locked` store on a left-behind profile). The second and third touch the preview. Neither allows a gap found below. |
| Last release answer | None. No `docs/automated-tests/<run>/ANALYSIS.md` carries `## Preview and simulation data`: the newest release bundle is 1.2.0 (`20261009-191745`), cut before v2.87.0, so it owed none (audit 2026-12-08, PFE-09). The next release owes the first one. |
| Last deep re-look | None. This is the first `docs/test-sim/` bundle. |
| Last audit | `docs/audits/2026-12-08/`: sample characters compliant (0 literals), `LibKa0s-Sim-1.0` not adopted (settled, LibKa0s#54), TestStrip not owed (the unlock preview is the test mode). |

## 1.1 What the addon draws

The addon draws no window of its own. Its player-visible surfaces are HUD elements pinned to (or freely
placed beside) the party frames of the active frame system (Blizzard classic, Blizzard raid-style or
EllesmereUI), one set per tracked unit, `player` and `party1` to `party4` (`core/Units.lua:10`).

**Surfaces**

| # | Surface | Source |
|---|---|---|
| 1 | **Cast bar**, one per unit: fill, spell icon (side, on/off), spell name, time left, spark, the can't-be-interrupted shield, the failed/interrupted hold with the client's word, fade out | `modules/CastBars.lua`, `modules/Element.lua` |
| 2 | **Target frame**, one per unit: a secure unit button on `<unit>target`, health bar, name label, health percent, raid marker | `modules/TargetFrames.lua`, `modules/UnitButtons.lua` |
| 3 | **Pet frame**, one per unit: a secure unit button on the unit's pet, the same regions | `modules/PetFrames.lua`, `modules/UnitButtons.lua` |
| 4 | **Stand-in party frame** (preview only, out of a party): three looks, the player's own name and a skinned *(test)* mark | `modules/StandIn.lua`, `modules/Preview.lua:50-81` |
| 5 | **Free-placement holders** (unlocked only): a labeled plate per feature that drags the stack | `modules/Anchor.lua` |
| 6 | **Range fade** of every element with its party frame | `modules/RangeFade.lua` |
| 7 | Chat lines (lock, unlock, the refusals, the combat re-lock), the launcher's tooltip and its *Enabled* / *Locked* menu, the `/pfe status` and diagnostics reports in the debug console | `modules/Preview.lua:43-44,180-187`, `core/LauncherSetup.lua`, `settings/Slash.lua`, `modules/Diagnostics.lua` |

**Options that change rendering** (from `defaults/Profile.lua` and the settings pages; each grepped in a
render path):

- Master: `enabled`, `visibility`, `scale`, `alpha`, `locked` (the preview switch), the skin and its
  Font/texture overrides and outline.
- General: `provider` (auto, blizzard, ellesmere), `includePlayer`, `rangeFade`, `strata` (auto plus
  five), `updateHealth`, `tickInterval`.
- Per feature (cast bar, target, pet): `anchorMode` (attached, free), `point`, `relativePoint`, offsets,
  `matchWidth`, `width`, `height`, `growth`, `spacing`; the bar block (texture, alpha, fill and class
  color, background, border show/style/size/color), the text block (font, size, color and class color,
  flags, shadow), and each `*FromSkin` companion.
- Cast bar only: `channelColor`, `empowerColor`, `uninterruptibleColor`, `failedColor`, `showName`,
  `showTime`, `showIcon`, `iconSide`, `showShield`, `showSpark`, `fadeOut`.
- Target only: `colorReaction` with `hostileColor`, `neutralColor`, `friendlyColor`; `showName`,
  `showPercent`, `showMarker`, `markerPoint`, marker offsets, `clickToTarget`.
- Pet only: `showName`, `showPercent`, the marker rows, `clickToTarget`.

**States walked per surface** (kept where they apply; the matrix in `02_COVERAGE.md` has one row each):

- Amount: none shown (solo, raid: the party-only rule, `core/Units.lua:46-52`), one unit, a party of
  two to five, all five rows stacked in free placement.
- Values: a short and a long spell or unit name, health 65%, 80%, 100% (*Update health* off), a nil
  texture (the cast bar's fallback icon), a pending (not yet streamed) target.
- Variety: cast kinds (cast, channel, empower), interruptible or not, interrupted or failed; hostile,
  neutral and friendly NPCs and a player target; class colors; the three frame-system looks.
- Time: a cast's engine-driven fill, the time text, the 0.5 s failed hold, the 0.3 s fade.
- Mode: locked, unlocked (the preview), stood down (disabled, perf suspend), every skin.
- Client: the empowered cast (Evoker, Retail only; empower on Forever is unmeasured), the name shape
  (Retail name alone without realm; Forever *First Surname*, forever-quirks-§4), the stand-in's name.
- Combat: preview ends at combat start; secret cast fields, unit names, classes, reactions, health,
  range alpha (client-quirks-§2).

**Event-driven features** (in the player's words): a party member's cast shows, fills, drains (channel),
charges (empower), turns gray with a shield when it can't be interrupted, holds red with *Interrupted*
or *Failed*, and fades; a member's target appears, its health moves, its marker changes; a pet is
summoned or dismissed; a member out of range fades with their frame; someone joins or leaves and the
elements follow (and, unlocked, the stand-in swaps for the real frames); combat re-locks an unlocked
preview; Edit Mode re-anchors.

## 1.2 Inventory of test and sim data

Discovery ran both commands the brief gives, over tracked files outside `libs/`, `tests/_kit/` and
`docs/`. Name hits: `modules/Preview.lua`, and test files only (`tests/mock_menu.lua`,
`tests/test_class_color_preview.lua`, `tests/test_database.lua`, `tests/test_preview.lua`,
`tests/test_preview_standin.lua`, `tests/test_sample_names.lua`, `tests/wow_mock.lua`). Code hits outside
`tests/`: `PREVIEW_ICON` (`modules/CastBars.lua:54`), `PREVIEW_MARKER` (`modules/TargetFrames.lua:57`,
`modules/PetFrames.lua:42`), the skin picker's `PREVIEW` spec (`core/SkinSetup.lua:259`), and comments.
No `TestStrip`, no `LibKa0s-Sim-1.0` session, no `NewSeam`, no `RunVerb`, no `Sim.Sample` or
`SampleCrowd` in shipped code.

### A. Test mode

**None, by the exception.** preview-mode, first list, *Exception*: unlocking already shows the display
with its placeholder content, so the unlocked view is the test mode and *Lock frame* is its switch, with
no separate test mode, row or `test` verb. The removed `/pfe test` and *Test mode* row are recorded at
`modules/Preview.lua:7-15` and `docs/slash-dispatch.md:24`. Held state words: none (the exception
forbids a `test` verb; see the standard gap filed with this run).

### B. The unlock preview (the addon's test mode)

- **Switch, one handler.** The `locked` row (`settings/General.lua:104,136`), written by `/pfe lock`,
  `/pfe unlock`, `/pfe set locked`, Master controls' *Lock frame*, the launcher's *Locked* entry
  (`core/LauncherSetup.lua:16-25`, `NS.ToggleLock`) and the skin picker's eye
  (`core/SkinSetup.lua:258-280`, `mode = "unlock"`). Its validate is `NS.AcceptLock`
  (`modules/Preview.lua:121-148`), its onChange `NS.OnLockChanged` (`:157-159`), which sets
  `NS.State.preview` and the holders' grab (`:151-154`).
- **Refusals.** Unlocking is refused in combat, while disabled (the collection's line) and during a perf
  suspend (`modules/Preview.lua:126-143`). Locking is never refused.
- **What ends it.** Re-locking; combat start (`PLAYER_REGEN_DISABLED`, held only while unlocked,
  `:92-100,186-188`); the stand-down (`:179-182`); a profile adopted in combat (`:206-216`). A profile
  stored unlocked comes back unlocked (`:170-173`).
- **Shapes.** In a party: placeholders on the real party frames. Out of one (solo, or a raid): the
  stand-in in party1's place (`:79-81`), swapped live on every roster change (`:94`). Free placement
  draws every included unit's placeholders stacked at the holder in either case
  (`modules/UnitButtons.lua:161-167`, `modules/CastBars.lua:74-82`).
- **Data sets** (all fed through each feature's real render path; all deterministic constants; all
  session state, nothing written to SavedVariables):

| Data set | Builder | Content | Per unit? |
|---|---|---|---|
| Cast placeholder | `renderPreview` `modules/CastBars.lua:299-312` | kind `cast`, interruptible, bar full (`SetValue(1)`), name `L["Preview cast"]`, time `"1.2"`, icon `PREVIEW_ICON` 135907 (`interface/icons/spell_holy_flashheal.blp`), spark per `showSpark`, fill through `applyFill` | identical on all five |
| Target placeholder | `paintPreview` `modules/TargetFrames.lua:122-132` + `previewColors` `:108-120` | label `L["Preview target"]`, 65% (100% with *Update health* off), hostile color when *Color by reaction* is on else the fill (class color resolves the player's class), skull marker (`PREVIEW_MARKER` 8) | identical on all five |
| Pet placeholder | `paintPreview` `modules/PetFrames.lua:63-73` | label `L["Preview pet"]`, 80% (100% with *Update health* off), fill by `Element.UnitResolver` (the player's class out of a party), skull | identical on all five |
| Stand-in party frame | `StandIn.Place` `modules/StandIn.lua:249-268` | one of three looks by frame system, size from the system's settings, the measured frame or a fallback, the player's own name (`Compat.UnitCharacterName("player")`) plus `L["(test)"]` in the skin's `text.muted` | party1 only |
| Class stand-in | `Element.StandIn` `modules/Element.lua:383-388` | the player as the class source while previewing (options-ui-§17) | all |

### C. The simulator

**None.** No `LibKa0s-Sim-1.0` session, seam or setup file. The roster's Sim mode is `none`, and the
audit records the major as not adopted, settled (LibKa0s#54). A simulator is a MAY (preview-mode, *The
in-game simulator*). The Sim document's host contract H1–H10 therefore binds nothing here.

### D. One-shot previews and showcases

- **The skin picker's preview** (`core/SkinSetup.lua:204-300`): the picker unlocks while it is up
  (skinning-§10, `mode = "unlock"`), so it draws exactly B's data sets in the picked skin; every close
  puts the lock back.
- No toast, card, showcase screen or `debug hold`.

### E. Sample people

- Shipped code draws **no named sample person**. The stand-in shows the player's own character name; the
  placeholders read *Preview cast*, *Preview target* and *Preview pet*, which are unnamed labels.
- `tests/test_sample_names.lua` asserts no `Sample…`/`Mock…` person literal lives outside `tests/`
  (FB2-PFE-01). Suites draw their people from `Sim.Sample(client)` rows (`49eed27`, `74b0073`).
- No real realm and no real-looking `Name-Realm` pair outside `tests/`.

### F. Suites

| File | Cases touching the preview | Would it go red if the data stopped reaching the renderer? |
|---|---|---|
| `tests/test_preview.lua` | 8: the switch, refusal in combat, no hold API, one VISIBILITY each way, no `preview`/`test` verb, an unlocked profile restored, status, combat listen | switch-level; the data is not asserted here |
| `tests/test_preview_standin.lua` | 17: stand-in raise/lower, party vs solo vs raid, live swap, refusals, never-refused lock, combat re-lock (both shapes), master off, perf suspend, party1's target pinned to the stand-in, Frame-system re-dress, Match width, **the placeholder cast drawn full** (`:253`), the Lock frame row, status | yes for the cast fill (`bar.__value == 1`) |
| `tests/test_castbars.lua` | `:209` preview shows every included bar, text `Preview cast`, clears on exit | yes for the cast name |
| `tests/test_targetframes.lua` | `:347` preview: driver `show`, label `Preview target`, `65%`, driver restored | yes for target label and percent |
| `tests/test_class_color_preview.lua` | 7: cast fill and text, target (reaction off, and reaction on keeps hostile), pet in the player's class | yes for colors |
| `tests/test_standin.lua` | 17: source choice, size and position, secret reads, strata, the *(test)* mark and its skin repaint, the Forever two-word name, EllesmereUI configured size, the map | yes |
| `tests/test_party.lua` | `:73` unlocked solo, free-placement placeholders show | yes for visibility |
| `tests/test_anchor.lua` | `:215` unlocking arms the holders | yes |
| `tests/test_skin_picker.lua`, `tests/test_launcher.lua`, `tests/test_surface_parity.lua`, `tests/test_slash.lua`, `tests/test_disabled.lua` | the switch from the picker, the launcher's *Locked*, parity across surfaces, the verbs, the stand-down | switch-level |
| `tests/test_sample_names.lua` | the no-literal gate | yes (fails when it cannot look) |

**Not asserted anywhere:** the pet placeholder's content (`Preview pet`, `80%`, percent per
`showPercent`), the placeholder skull on the target and pet frames (`PREVIEW_MARKER`), the cast
placeholder's icon and time text, and every cast or target state the preview does not draw (see C3–C7,
T2–T4 in the matrix).

### G. Smoke rows

| ID | Client | What it runs | Results |
|---|---|---|---|
| PREV-1 | Retail | unlock and lock; cast full, target 65% skull, pet 80% | pass (owner-marked 2026-10-10) |
| PREV-2 | Retail | preview in a party | pass (2026-10-10) |
| PREV-3 | Retail | free placement plate and drag | pass (2026-10-10) |
| PREV-5 | Retail | party-only rule, `try /pfe unlock` | pass (2026-10-10) |
| PREV-6, 7, 8 | Retail | the stand-in on EllesmereUI, raid-style, classic | pass (2026-10-10) |
| PREV-9 | Retail | live switch | pass (2026-10-10) |
| CAST-8 | Retail | a profile switch from preview | owed |
| CAST-9 | Retail | the preview shows your class | owed |
| UNIT-8 | Retail | marker placement on the preview skull | pass (2026-10-10) |
| FADE-4 | Retail | the switch, and preview (full alpha) | pass (2026-10-10) |
| LAYER-1, LAYER-3 | Retail | the plate under its bars; the stand-in's strata | pass (owner, 2026-10-24) |
| COMBAT-3, COMBAT-4 | Retail | combat locks an unlocked preview; unlock refused | pass (2026-10-10) |
| STATE-9 | Retail | disable while unlocked | pass (2026-10-10) |
| SKIN-* (picker rows, SKIN-33, SKIN-34) | Retail | the picker's unlock preview; colors per skin on the preview | passed rows (2026-11-02) |
| FOREVER-10 | Forever | the stand-in, two-word name, ellipsis | passed (owner, 2026-11-08) |

No Forever row checks the cast, target or pet **placeholders** themselves (only the stand-in), so the
preview icon id has no in-game read on Forever.

### H. Docs

`README.md:29-43` (screenshots of the preview in a party and solo; the unlock paragraph), `README.md:66-67`
(the picker's preview), `docs/slash-dispatch.md:22-24,61,78` (lock, unlock, the removed `test`),
`docs/scope.md:28,36`, `docs/debug.md:83,106,172-174` (the `Preview` tag, the stand-in log, the
diagnostics fields), `docs/module-map.md:17,35,40-41`, `docs/testing.md:25,45,50-51`.

## 1.4 The client split

| Item | Retail | Forever |
|---|---|---|
| Cast placeholder | drawn | drawn; same data |
| Target and pet placeholders | drawn | drawn; same data |
| Stand-in name | the character name (no realm) | *First Surname*, cut with an ellipsis on the 72 px raid-style look (FOREVER-10) |
| Empowered casts | exist (Evoker); `empowerColor` live | the class is absent; whether `UNIT_SPELLCAST_EMPOWER_*` exists is unmeasured (forever-quirks-§2 lists the client-quirks-§3 empowered-cast entry as *assumed*); registration goes through `NS.SafeRegisterUnitEvent` with the rejected-events list, so an absent event is refused, not raised |
| Target label shape | name alone, never the realm (`tests/test_targetframes.lua:184`) | *First Surname* for a player target (`:175`, FOREVER-8) |
| Skins | Ka0s Default by default | WoW Forever by default (FOREVER-14) |

**Currency of game content.** The preview names three pieces of content:

| Id | Where | Retail | Forever |
|---|---|---|---|
| FileDataID 135907, `interface/icons/spell_holy_flashheal.blp` | `PREVIEW_ICON`, `modules/CastBars.lua:54` | in wago.tools' file list (the client's listfile), a long-lived icon present since 1.13 builds; drawn on Retail per PREV-1 | **not checkable offline**: wago.tools lists no Forever product build for it. Owed: a smoke row that reads it in game (TS-6) |
| FileDataID 136243, `interface/icons/trade_engineering.blp` | `FALLBACK_ICON` `:50` (live path, not preview) | in wago.tools' file list | not checkable offline; reached only on a nil cast texture |
| Raid target index 8 (skull) | `PREVIEW_MARKER` | client constant | client constant (UNIT-8 is Retail; FOREVER rows do not read the skull) |
| Texture paths `Interface\RaidFrame\Raid-Bar-Hp-Fill`, `Raid-Bar-Hp-Bg`, `WHITE8X8` | `modules/StandIn.lua:37-39` | drawn (PREV-7) | drawn (FOREVER-10 passed on the raid-style look) |

No season content (dungeons, affixes, item levels) is named by any data set.

## 1.5 Secret values and combat

Preview ends when combat starts and is refused during it, and there is no simulator, so **no combat-only
state can be shown in game before it is met**. Per surface that renders in combat:

| Surface | Values that arrive secret in Retail combat (client-quirks-§2) | Render path | Headless case with secrets | Kind of secret |
|---|---|---|---|---|
| Cast bar | name, texture, `notInterruptible`, duration, `isEmpowered` | `start`/`applyFill` `modules/CastBars.lua:162-187,117-137`; `Compat.CastInfo` `core/Compat.lua:93-126` | `tests/test_castbars.lua:164` (secret `notInterruptible` through the curve and `SetAlphaFromBoolean`) | local sentinel `{}` with a mock `issecretvalue`, not the kit's `Kit.secret` |
| Target frame | name, class, reaction, `UnitIsPlayer`, health, max health, `UnitExists` | `paintAll`/`paintColors` `modules/TargetFrames.lua:68-103`, `UnitButtons.RenderHealth` | `tests/test_targetframes.lua:220` (class, reaction, name, health), `:253` (`UnitExists`) | local sentinels (one with an `__index` trap) |
| Pet frame | name, health, max health | `paintAll` `modules/PetFrames.lua:52-63`, `UnitButtons.RenderHealth` | **none** for the pet path; the shared `RenderHealth` is driven with secrets only through the target case | — |
| Range fade | the frame's alpha, `outOfRange` | `copyAlpha` `modules/RangeFade.lua:99-111` | `tests/test_rangefade.lua:123,139,355` | local sentinels (`__eq` trap on one) |
| Stand-in | geometry and strata reads (out of combat only, but secret-guarded) | `modules/StandIn.lua:52-55,234-238` | `tests/test_standin.lua:116,143` | plain values marked secret by a mock `issecretvalue` |

**The combat transition.** Preview ending at combat start: `tests/test_preview.lua:114`,
`tests/test_preview_standin.lua:155` (both shapes), smoke COMBAT-3. Unlock refused in combat:
`tests/test_preview_standin.lua:108`, COMBAT-4. A profile adopted in combat relocks: `modules/Preview.lua:206-216`
(review F-001). There is no simulated combat edge (no simulator).

**The kit's simulator is unused.** `tests/_kit/secrets.lua` (kit revision 38) ships `Kit.secret` and
`Kit.installSecretValue`, which trap arithmetic, concatenation, indexing, field assignment, calls and
wrapper-to-wrapper comparison; no suite in this repo calls them. The local sentinels trap arithmetic and
concatenation through Lua's own type errors, and only some trap indexing or `==`. Neither form can trap a
boolean test or `==` against a non-table (the kit header says so), and the castbars case covers that with
an explicit assertion (the flag reaches the curve evaluator untouched).

**Restriction model.** None beyond combat lockdown; the addon sends nothing (no chat, no addon message).

## 1.7 The baseline

Run once, output to the scratchpad:

| Gate | Result |
|---|---|
| `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | 0 warnings / 0 errors in 94 files |
| `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` (Retail) | 704 passed, 0 failed, 1 skipped (705) |
| `KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` | 704 passed, 0 failed, 1 skipped (705) |

The one skip is the kit's diagnostics-contract opt-out case, which this addon does not take. The baseline
is green, so Phase 2 does not wait on it.
