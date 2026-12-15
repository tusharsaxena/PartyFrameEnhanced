# Test and sim mode re-look, 2026-12-14: inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.30.0, the installed plugin), run on branch
`feat/2026-12-14-test-sim` at `9341e24`. **Focus area:** the features the 2026-12-13 issue batch added
(merged 2026-12-14): empowered-cast stage marks (PFE-4), the cast's target on the cast bar (PFE-6),
per-feature range fade with an opacity per feature (PFE-13), per-unit style overrides (PFE-5), the target
frames' target of target with the auras removed by the owner's ruling (PFE-7, PFE-7b), the player's row on
PlayerFrame on Blizzard's classic party layout (PFE-8), and Cast Bars > Icon side dimmed while the spell
icon is off (PFE-16). The inventory and the standards check still cover the whole addon. Read-only on
addon code.

## Inputs

| Input | Value |
|---|---|
| Standard | **v2.132.0** (2026-12-14). The sibling `../WowAddonStandards` checkout was clean and its HEAD (`8980ee5`) equals `git ls-remote origin master`, so it stood in for the fetch; `STANDARDS.md` was also fetched from raw GitHub (to the session scratchpad) and names the same version. Section files discovered by following the Sections list. Read whole: preview-mode. Read for the rules this bundle cites: options-ui (§15, §17), clients (§3, §4, §6), client-quirks (§2), forever-quirks (§2, §4), testing (§5, §12), documentation (§3, Documentation map), slash-commands, launcher, skinning (§10), anti-patterns (#80, #97). |
| Vendored LibKa0s | v1.133.0 (root `CLAUDE.md` provenance line). `libs/LibKa0s/Sim.lua` is minor 9; the Sim document at the tag is `git -C ../LibKa0s show v1.133.0:docs/api/Sim/version-9.3.13.7-docs.md`. Part used: *Sample characters* (`Sim.Sample(client)`, the sample "you", minor 9). The host contract H1-H10 binds nothing here: the addon has no simulator (C below). |
| Clients | `retail+forever` (`scripts/roster_clients.py PartyFrameEnhanced`). TOC `## Interface: 120105, 16001`. |
| Documented deviations | Three rows (`docs/ARCHITECTURE.md` -> `## Documented deviations`): slash-commands-§7 (SecureFollow's wrap), library-stack-§6 (EllesmereUI's configured party size for the stand-in), architecture-§5 (the skin picker's raw `locked` store on a left-behind profile). None allows a gap found below. |
| Last release answer | `docs/automated-tests/20261210-233859/ANALYSIS.md`, `## Preview and simulation data`: **Refreshed**, citing the 2026-12-09 test-sim pass. It predates the 2026-12-13 batch, so none of the focus features was in it. |
| Last deep re-look | `docs/test-sim/2026-12-09/` (01 to 04). Its fixes TS-1 to TS-3 and TS-5 to TS-8 landed; its **TS-4 is Deferred** (solo in attached mode the preview shows party1 only), carried forward in `03_FIX_LIST.md`. |

## 1.1 What the addon draws (focus rows)

The addon draws no window of its own: HUD elements beside (or freely placed away from) the party frames of
the active frame system, one set per tracked unit (`player`, `party1` to `party4`, `core/Units.lua`). The
whole-addon surface list is unchanged from `docs/test-sim/2026-12-09/01_INVENTORY.md` §1.1. What the batch
added:

| # | Feature | What the player sees | Source |
|---|---|---|---|
| 1 | **Empowered stage marks** (PFE-4) | a thin mark at the end of each stage of an empowered cast, up to four (`MAX_PIPS`), none at the bar's end; in the skin's `pf.stagePip` color; *Show empower stages* (Cast Bars > Bar > Fill) on by default. Retail only | `modules/CastBars.lua:70-78,180-278` |
| 2 | **The cast's target** (PFE-6) | `Spell » Target`, the target in its class color; `» Target` alone with *Show spell name* off; the name alone for a cast with no target; *Show cast target* (Cast Bars > Text) off by default | `modules/CastBars.lua:80-84,286-312,357-360`, `core/Compat.lua:142-155` |
| 3 | **Out-of-range fade, Own range check** (PFE-13) | General > All elements > *Out-of-range fade*: Off, Copy party frame (default), Own range check; under Own, each feature fades to its own opacity (*Cast bar opacity*, *Target frame opacity*, *Pet frame opacity*, 0.5 each), measured by a class heal or resurrect, UnitInRange otherwise | `modules/RangeFade.lua:1-27,76-330`, `settings/General.lua:244-261`, `defaults/Profile.lua:43-46` |
| 4 | **Per-unit style overrides** (PFE-5) | on each feature page a *Style for* banner (All units, Player, Party 1 to 4); a unit's own Bar, Text, Icon or Marker rows paint that unit alone; *Same as others* clears them | `core/UnitStyle.lua`, `settings/ElementRows.lua`, every paint path's `style(el)` |
| 5 | **Target of target** (PFE-7, auras removed by PFE-7b) | a third line `» Name` above or below each target frame, in the class color when a player; *Show target of target* off by default, *Target of target position* | `modules/TargetOfTarget.lua`, `modules/TargetFrames.lua:24-27,101,138-152` |
| 6 | **Your row on PlayerFrame** (PFE-8) | on Blizzard's classic party layout, with *Include my own row*, your attached cast bar, target and pet frames sit beside PlayerFrame | `modules/Providers.lua:170-181,199-208,262-265` |
| 7 | **Icon side dims** (PFE-16) | Cast Bars > Icon > *Icon side* grayed while *Show spell icon* is off | `settings/CastBars.lua:34-37,78-86` |

**Options that change rendering (focus):** `castbar.showEmpowerStages`, `castbar.showTarget`,
`castbar.showName` (with the target), `target.showToT`, `target.totPoint`, `general.rangeFadeMode`,
`general.rangeAlphaCast`, `general.rangeAlphaTarget`, `general.rangeAlphaPet` (sliders 0 to 1),
`general.includePlayer` (with the classic layout), every per-unit style row under `<section>.units.<unit>`,
`castbar.showIcon` (the dim). Each was grepped to a render path, except PFE-16's, which is panel-only.

**States walked (focus rows; the matrix in `02_COVERAGE.md` has one row each):**

- Amount: three-stage and four-stage empowers (the five-share cap), no stage at all; a cast with and
  without a target; one unit with its own style, several, none; the player row shown or not.
- Values: a long or two-word target or target-of-target name; opacity 0 and 1; a library-absent load
  (the unnamed fallback labels).
- Variety: a player target in its class color against an NPC; a dead member (the resurrect check);
  a class with no range spell; raid-style against classic.
- Mode: locked, unlocked solo (the stand-in), unlocked in a party, free placement; each fade mode.
- Client: empower and its stage API on Retail only; the identity shape of the sample names (Retail name
  alone, Forever *First Surname*, forever-quirks-§4); whether Forever answers a cast target at all
  (unmeasured, FOREVER-20); spell ranks for Own range check on Forever (FOREVER-22).
- Combat: secret stage shares and a secret bar width; secret target and target-of-target names and
  classes; a secret Own range check answer.

**Event-driven features (in the player's words):** a member charges an empowered spell and the marks
appear; a member casts on someone and the bar names them; a member's target turns to someone and the line
under the target frame follows; a member walks out of my heal's range and their elements dim, each to its
own opacity; a member dies and is measured by my resurrect; I get into a vehicle or move PlayerFrame in Edit
Mode and my row follows.

## 1.2 Inventory of test and sim data

Discovery ran both commands from the spec over tracked files outside `libs/`, `tests/_kit/` and `docs/`.
Name hits are unchanged from the 2026-12-09 bundle (`modules/Preview.lua` and test files). New code hits:
`PREVIEW_STAGES` (`modules/CastBars.lua:78`), `previewTarget` (`:307`), `previewToT` and
`TargetOfTarget.PaintPreview` (`modules/TargetOfTarget.lua:88-103`), and the two `LibStub("LibKa0s-Sim-1.0",
true)` reads behind them. No `TestStrip`, no `NewSeam`, no `RunVerb`, no `SampleCrowd`.

### A. Test mode

**None, by the exception** (preview-mode, test-mode bullet, *Exception*): unlocking is the preview and
*Lock frame* its switch. **Held state words: none**, and none may be added: the lock verbs take no state
argument (the same bullet, MUST NOT; anti-pattern #80). The two means the exception allows for showing more
than one state are per-instance variety and the state whose settings section is in view.

### B. The unlock preview (the addon's test mode)

Switch, refusals, lifetime and shapes are unchanged since the 2026-12-09 bundle (§B there). The data sets,
with the batch's additions in bold:

| Data set | Builder | Content | Per unit? |
|---|---|---|---|
| Cast placeholder | `renderPreview` `modules/CastBars.lua:500-523`, `PREVIEW` `:57-68` | party1 plain cast, party2 channel, party3 can't be interrupted, party4 held interrupted, player empowered on Retail (plain elsewhere, by `Compat.ClientKey()`) | yes |
| **Stage marks** | `applyStages` `:270-278` -> `setStages(el, PREVIEW_STAGES)` | `{0.3, 0.25, 0.25, 0.2}`: three marks at 30%, 55% and 80%, through the live `setStages`/`layoutPips`; only on the empowered row, only with *Show empower stages* | player row, Retail only |
| **Cast target** | `previewTarget` `:307-312`, painted by `paintLabel` `:289-302` | `Sim.Sample()[1]` (the hunter): the name alone on Retail, first name and surname on Forever, in its class color; without the library `L["Preview target"]`, uncolored; never on the held bar | every non-held unit, while *Show cast target* is on |
| Target placeholder | `paintPreview` `modules/TargetFrames.lua:156-172` | reactions per unit (party1 hostile, party2 neutral, party3 friendly, player hostile), party4 the sample hunter as a player target | yes |
| **Target of target** | `TargetOfTarget.PaintPreview` `modules/TargetOfTarget.lua:97-103`, `previewToT` `:88-94` | `Sim.Sample()[2]` in the client's name shape and its class color, through the live `setLine`; without the library `L["Preview target of target"]`; empty with *Show target of target* off; placed by `TargetOfTarget.Layout` from `totPoint` | identical on all five |
| Pet placeholder | `paintPreview` `modules/PetFrames.lua` | `Preview pet`, 80%, skull | identical on all five |
| **Per-unit styles** | every placeholder paints through `NS.UnitStyle.For(section, unit)` (`CastBars.lua:105-107`, `TargetFrames.lua:62-64`, PetFrames' `style`) | whatever own style the player gave a unit, drawn on that unit's placeholder | yes, by the player's data |
| **Range fade** | `RangeFade.active()` `modules/RangeFade.lua:169-172` answers false while previewing | **full alpha on every unit and feature in every mode**: no data set draws the Own range check opacities | all |
| **Your row on PlayerFrame** | `Providers.Resolve` `modules/Providers.lua:255-279` | in a party on the classic layout the player's placeholders pin to PlayerFrame (`collectSelf`); **solo the provider is asleep** (`asleep()` `:222-224`), so only the stand-in fills party1 and the player row has no frame in attached mode | in a party only |
| Stand-in party frame | `StandIn.Place`, `modules/Preview.lua:52-81` | unchanged: the sample "you" (Sim minor 9) and *(test)* | party1 only |

All builders are constant or read the library's fixed rows: deterministic. Every store is session state;
nothing is written to SavedVariables.

### C. The simulator

**None.** No `LibKa0s-Sim-1.0` session, seam or setup file; the library is read only for its sample rows.
A simulator is a MAY (preview-mode, *The in-game simulator*), settled not adopted (LibKa0s#54, audit
2026-12-08). Every event-driven feature above is therefore covered by the unlock preview, a headless case
or a smoke row, never by a scenario step.

### D. One-shot previews and showcases

The skin picker's preview (`core/SkinSetup.lua`, skinning-§10) draws B's data sets in the picked skin,
the stage marks' `pf.stagePip` color included. No other.

### E. Sample people

| Person | Where | Source |
|---|---|---|
| The sample hunter (`Sim.Sample()[1]`) | party4's target placeholder; **every non-held cast placeholder's target** | library |
| **The second protagonist** (`Sim.Sample()[2]`) | **every target placeholder's target-of-target line** | library |
| The sample "you" | the stand-in's name | library (Sim minor 9) |

No `Sample…`/`Mock…` literal in shipped code (`tests/test_sample_names.lua` holds it). No real realm.

### F. Suites (focus cases)

| Case | Asserts | Red if the data stopped reaching the renderer? |
|---|---|---|
| `tests/test_castbars.lua:434` the preview's Retail player row draws sample stage marks; Forever draws none | marks at 60, 110, 160 px of 200; none with *Show empower stages* off; none on the other units; none after lock | yes |
| `tests/test_castbars.lua:329,342,351,360,377,401,407,421` live stage marks | three marks from four shares, width follow, none on cast/channel, secret shares and secret width fail closed (kit `T.secret`), no API, the switch, the skin token | live path; **no case draws four marks or crosses `MAX_PIPS`** |
| `tests/test_castbars.lua:581` the preview's casts show the sample target | party1 and party2 `label » name` in the hunter's hex, party4 `Interrupted` alone | yes; **the library-absent fallback is not asserted** |
| `tests/test_castbars.lua:492,500,517,543,551` live cast target | off by default, class color, no target, name off, secret name and class (kit) | live path |
| `tests/test_targetframes.lua:754` preview draws a sample target of target | the sample's name is in party1's line | yes for the name; **not the class color, not the off state, not the library-absent label** |
| `tests/test_targetframes.lua:641,673,684,702,722,743` | auras gone, off by default, ticker on the compound token, class color live, secret name (kit), layout | live path |
| `tests/test_unitstyle.lua:108,130` | own style on party1's cast bar, party2's target and party1's pet, in the preview | yes |
| `tests/test_rangefade.lua:185` off, in preview, or with no party frame, every fade is full alpha | party1's unit fade at 1 in preview | pins today's full alpha (would move with a preview sample) |
| `tests/test_rangefade.lua:268,291,314,340,356` Own range check | per-feature opacity, rank resolve, resurrect, a secret answer (a local `__eq` sentinel, not the kit's), the ticker | live path |
| `tests/test_providers.lua:96,105,118,130,147` | PlayerFrame pin in a party, *Include my own row*, vehicle and hide, raid-style unaffected | live path; **no case unlocks solo on the classic look** |
| `tests/test_settings_layout.lua` | *Icon side* `dim=true`, `disabledIf` flips with `showIcon` | panel |

### G. Smoke rows (focus)

| ID | Client | What it runs | Results |
|---|---|---|---|
| CAST-11 | Retail | live stage marks, resize, switch, combat record, skin | owed |
| CAST-12 | Retail | the preview's three marks on your row (free placement) | owed |
| CAST-13 | Retail | the cast's target live, name off, combat record | owed |
| CAST-14 | **not named** | the preview's sample target | owed |
| UNIT-12 | Retail | your row on PlayerFrame, in a party | owed |
| UNIT-16 | Retail (by context) | target of target live, above/below | owed |
| UNIT-17 | **not named** | target of target in the preview | owed |
| UNIT-18 | either | no target auras after the build | owed |
| FADE-6 to FADE-10 | Retail | the mode row, per-feature opacity, short reach, dead and combat, no spell | owed |
| FADE-4 | Retail | the mode, and preview at full opacity | owed (rewritten by PFE-13) |
| PANEL-13 to PANEL-16 | Retail | Icon side dim, the banner, own style (solo needs free placement), Same as others | owed |
| FOREVER-19 to FOREVER-24 | Forever | empower inert, cast target record, own row, rank range, ToT, per-unit style | owed |

**No row checks the batch's preview data on WoW Forever** (the two-word sample target and target of target
cut inside their bars), and no row can check the Own range check opacities or your row on PlayerFrame
**before** a party exists.

### H. Docs

`docs/scope.md` and the README's unlock paragraph describe the 2026-12-09 per-unit preview (cast states,
reactions, the sample hunter) and not the batch's preview data (stage marks, sample cast target, sample
target of target). `docs/settings-panel.md` documents the *Style for* banner without saying that solo in
attached mode only Party 1's placeholder shows. `modules/RangeFade.lua:48-49` documents full alpha in
preview. `docs/smoke-tests.md` *Before you start* names one per-client preview difference (the player's
empowered bar).

## 1.4 The client split

| Item | Retail | Forever |
|---|---|---|
| Stage marks | drawn in the preview on the player's empowered row; live on an Evoker's empower | **n/a**: no empowered cast and no `UnitEmpoweredStagePercentages` (forever-quirks-§2; `readStages` answers nil). The preview's player row is a plain cast (by `Compat.ClientKey()`), so no marks. FOREVER-19 checks they never draw |
| Cast target sample | the hunter's name alone | the hunter's first name and surname (forever-quirks-§4). **Whether the live Forever client answers `UnitSpellTargetName` for a party member is unmeasured** (FOREVER-20 records it). The preview draws a sample regardless |
| Target of target sample | the second protagonist's name alone | first name and surname |
| Range fade, Own range check | spell ids per class | each id resolved to the highest rank known (`Compat.KnownSpell`, FOREVER-22) |
| Your row on PlayerFrame | classic layout via Edit Mode's *Use Raid-Style Party Frames* off | same (FOREVER-21) |
| Per-unit style | same path | same path (FOREVER-24) |

**Currency.** The batch names no new game content in preview data: `PREVIEW_STAGES` are shares, the sample
people are library data, and the cast icon is still FileDataID 135907 (the 2026-12-09 bundle's TS-6 and
FOREVER-17). The Own range check spell lists (`modules/RangeFade.lua:89-108`) are live data, checked
against the spellbook at run time (`Compat.KnownSpell`), never handed to a preview. No season content.

## 1.5 Secret values and combat

The unlock preview ends at combat start and is refused during it, and there is no simulator, so every
combat state below is `K` at best and `M` in game.

| Surface | Secret in Retail combat (client-quirks-§2) | Render path | Headless case with secrets | Kind |
|---|---|---|---|---|
| Stage marks | the stage shares (unmeasured for a party member), the bar's width after a secret color | `readStages` `CastBars.lua:184-204`, `layoutPips` `:212-233` | `test_castbars.lua:360,377` | kit (`T.secret`, `T.installSecretValue`) |
| Cast target | `UnitSpellTargetName`, `UnitSpellTargetClass` | `Compat.SpellTarget`, `paintLabel` | `test_castbars.lua:551` | kit |
| Target of target | the name on `partyNtargettarget`, its class, player-ness | `TargetOfTarget.Paint` | `test_targetframes.lua:722` | kit |
| Own range check | `C_Spell.IsSpellInRange`, `UnitInRange`, `UnitIsDeadOrGhost` | `RangeFade.InRange`, `ownAlpha` -> `Compat.AlphaFromBool` | `test_rangefade.lua:340` | **a local sentinel with an `__eq` trap only** (arithmetic, concatenation and indexing not trapped) |
| Per-unit style, PlayerFrame pin | none new (style rows are plain stored data; PlayerFrame is mapped by name) | n/a | n/a | n/a |

On Forever no value is secret on these paths (forever-quirks-§3 measures `UnitStat` only), so the secret
rows are `n/a` there. **The combat transition** (preview ending at combat start, unlock refused) is
unchanged and covered (`test_preview.lua:114`, `test_preview_standin.lua:108,155`, COMBAT-3, COMBAT-4).

## 1.7 The baseline

Run once on `9341e24`, output to the session scratchpad:

| Gate | Result |
|---|---|
| `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | 0 warnings / 0 errors in 98 files |
| `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` (Retail) | 769 passed, 0 failed, 1 skipped (770) |
| `KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` | 769 passed, 0 failed, 1 skipped (770) |

The skip is the kit's diagnostics-contract opt-out case, as on 2026-12-09. Green, so Phase 2 does not wait.
