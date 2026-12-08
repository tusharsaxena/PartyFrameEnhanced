# Test and sim mode re-look, 2026-12-09: coverage and standards check

Rows from `01_INVENTORY.md` §1.1; sources from §1.2. There is no test mode beside the unlock preview and
no simulator, so the columns are:

- **U (R)** and **U (F)**: the unlock preview on Retail and on WoW Forever. `U` is drawn in all three
  shapes (in a party on the real frames, solo on the stand-in, free placement anywhere); a note names a
  narrower shape. `P` is the skin picker's preview, which is the unlock preview in the picked skin.
- **K**: headless cases (`file:line`), run under both kit profiles.
- **M (R)** and **M (F)**: smoke rows on each client.

Marks are the command's: `U`, `P`, `K:<file>:<line>`, `M:<ID>`, `—` (not covered), `n/a` (with reason).
A row with no `U`/`P` is invisible to a player who unlocks to judge or place the display.

## Cast bars

| # | Row | U (R) | U (F) | K | M (R) | M (F) |
|---|---|---|---|---|---|---|
| C1 | Plain cast, normal cast color | U | U | K:test_castbars:87; K:test_preview_standin:253 | M:PREV-1, CAST-1 | M:FOREVER-12 |
| C2 | The engine-driven fill mid-cast (part filled) | n/a: drawn full by design, so the frame's whole size shows (`modules/CastBars.lua:52-53`) | n/a | K:test_castbars:87, :103 | M:CAST-1 | M:FOREVER-12 |
| C3 | Channel: channel color, draining | — | — | K:test_castbars:103 (drain only, not the color) | M:CAST-3 | M:FOREVER-12 |
| C4 | Empowered cast: empower color | — | n/a: no Evoker; the event's existence is unmeasured | — | M:SKIN-34 (under Obsidian only) | n/a |
| C5 | Can't be interrupted: gray fill and the shield (`showShield`) | — | — | K:test_castbars:164 (secret flag) | M:CAST-5 | — |
| C6 | Interrupted or failed: failed color, the client's word, the hold | — | — | K:test_castbars:129 | M:CAST-4 | M:FOREVER-12 |
| C7 | Fade out after a stop (`fadeOut`) | n/a: a transition, needs a live stop | n/a | K:test_castbars:129 | M:CAST-4 | M:FOREVER-12 |
| C8 | Spell name, on and off | U | U | K:test_castbars:209 | M:CAST-7 | M:FOREVER-12 |
| C9 | A long or localized spell name cut before the time text | — (*Preview cast* is short) | — | — | M:LOC-3 | — |
| C10 | Time text, on and off | U (`1.2`) | U | K:test_castbars:119 (live) | M:CAST-1 | — |
| C11 | Icon, its side, on and off | U | U, id unverified (§1.4) | K:test_castbars:87 (live) | M:CAST-1, SKIN-36 | — |
| C12 | Spark | U | U | — | — | — |
| C13 | Class color on fill and text | U (the player's class) | U | K:test_class_color_preview:74, :90 | M:CAST-9 | — |
| C14 | Bar, border, font and text styling, companions | U | U | K:test_skin_flip, test_skin_hud | M:CAST-7, SKIN rows | M:FOREVER-14 |
| C15 | Every skin | P | P | K:test_skin_picker | M:SKIN rows (picker) | M:FOREVER-14 |
| C16 | Attached per member: points and offsets | U (in a party: present members; solo: party1 on the stand-in) | U | K:test_anchor:84 | M:PREV-6, CAST-1 | M:FOREVER-10 |
| C17 | Match party frame width | U | U | K:test_preview_standin:237; K:test_anchor:114 | M:CAST-1 | — |
| C18 | Free placement: five rows stacked, growth, spacing | U (any group state) | U | K:test_anchor:127; K:test_party:73 | M:PREV-3 | — |
| C19 | Attached, a **full party of five** outside a party | — (solo shows party1 alone) | — | — | M:PREV-2 (needs a real party) | — |
| C20 | Your own row (`includePlayer`) | U (in a party on raid-style or EllesmereUI; free placement anywhere) | U | — | M:CAST-2 | — |

## Target frames

| # | Row | U (R) | U (F) | K | M (R) | M (F) |
|---|---|---|---|---|---|---|
| T1 | Hostile NPC, reaction color | U | U | K:test_targetframes:146; K:test_class_color_preview:152 | M:UNIT-1 | M:FOREVER-8 |
| T2 | Neutral NPC, neutral color | — | — | — | M:UNIT-6 | — |
| T3 | Friendly NPC, friendly color | — | — | — | M:UNIT-3, UNIT-6 | — |
| T4 | A player target in its class color, reaction on | — | — | K:test_targetframes:208-214 (label only) | M:UNIT-6 | M:FOREVER-8 |
| T5 | Class color with reaction off | U | U | K:test_class_color_preview:152 | M:CAST-9 | — |
| T6 | Health and percent | U (65%) | U | K:test_targetframes:347 | M:PREV-1, UNIT-2 | — |
| T7 | *Update health* off: full, no percent | U | U | K:test_targetframes:297 | M:UNIT-10 | — |
| T8 | A long name cut before the percent | — | — | K:test_targetframes:192 | — | M:FOREVER-8 |
| T9 | The client's name shape (Retail name alone, Forever *First Surname*) | — | — | K:test_targetframes:175, :184 | — | M:FOREVER-8 |
| T10 | Raid marker and its placement | U (skull) | U | K:test_targetframes:328 (live; no preview case) | M:UNIT-7, UNIT-8 | — |
| T11 | Marker over the border | U | U | K:test_targetframes:469 | M:UNIT-9 | — |
| T12 | A target not yet streamed | n/a: a streaming transient | n/a | K:test_targetframes:429 | M:UNIT-3 | — |
| T13 | Combat: secret class, reaction, name, health, `UnitExists` | n/a: preview ends at combat | n/a | K:test_targetframes:220, :253 (local sentinels) | M:UNIT-2 | M:FOREVER-16 |
| T14 | Click to target | n/a: the placeholder's token has no unit | n/a | K:test_targetframes:136 | M:UNIT-11 | — |

## Pet frames

| # | Row | U (R) | U (F) | K | M (R) | M (F) |
|---|---|---|---|---|---|---|
| P1 | Placeholder name and health | U (*Preview pet*, 80%) | U | — | M:PREV-1 | — |
| P2 | Percent on and off | U | U | — | — | — |
| P3 | The owner's class color | U | U | K:test_class_color_preview:172; K:test_petframes:62 | M:CAST-9, UNIT-6 | — |
| P4 | Raid marker | U (skull) | U | K:test_petframes:104 (live; no preview case) | M:UNIT-8 | — |
| P5 | A pet summoned or dismissed | n/a: a transition | n/a | K:test_petframes:45 | M:UNIT-4 | M:FOREVER-9 |
| P6 | Combat: secret pet name and health | n/a: preview ends at combat | n/a | — (no pet case with secrets) | — | — |

## Stand-in party frame

| # | Row | U (R) | U (F) | K | M (R) | M (F) |
|---|---|---|---|---|---|---|
| S1 | EllesmereUI look, its configured size | U (solo) | U | K:test_standin:46, :217 | M:PREV-6 | — |
| S2 | Blizzard raid-style look | U | U | K:test_standin:46 | M:PREV-7 | M:FOREVER-10 |
| S3 | Blizzard classic look | U | U | K:test_standin:46 | M:PREV-8 | — |
| S4 | Size from the frame, the settings or the fallback; the center | U | U | K:test_standin:93, :105, :116 | M:PREV-6, 7, 8 | — |
| S5 | The *(test)* mark in the skin's muted text | U | U | K:test_standin:151, :163 | M:PREV-6 | M:FOREVER-10 |
| S6 | A long name cut inside the frame | U | U (*First Surname*) | K:test_standin:191 | — | M:FOREVER-10 |
| S7 | The live swap on join, leave and raid | U | U | K:test_preview_standin:82, :91 | M:PREV-9 | — |

## Holders, General and the switch

| # | Row | U (R) | U (F) | K | M (R) | M (F) |
|---|---|---|---|---|---|---|
| H1 | The free-placement plate: label, drag, strata | U | U | K:test_anchor:215 | M:PREV-3, LAYER-1 | — |
| G1 | Master scale and alpha | U | U | — | — | — |
| G2 | Frame strata | U | U | K:test_rangefade strata cases | M:FADE-5, LAYER-4 | — |
| G3 | Frame system switch | U (stand-in re-dress) | U | K:test_preview_standin:224 | M:CAST-6 | — |
| G4 | General visibility | n/a: preview shows past it by design | n/a | K:test_castbars:191 | M:PREV-4 | — |
| G5 | Range fade | n/a: preview pins full alpha | n/a | K:test_rangefade:123, :139 | M:FADE-1 to 4 | M:FOREVER-11 |
| G6 | Health refresh pace | n/a: a rate, nothing static to show | n/a | K:test_targetframes:315 | M:UNIT-10 | — |
| X1 | Unlock and lock from every surface (verb, *Lock frame*, launcher *Locked*, picker eye) | U | U | K:test_preview, test_launcher, test_skin_picker, test_surface_parity | M:PREV-1, LAUNCH-4, SKIN picker rows | M:FOREVER-15 |
| X2 | Unlock refused (combat, disabled, perf) | n/a: a chat line, not data | n/a | K:test_preview_standin:108 | M:COMBAT-4, STATE-2 | — |
| X3 | Combat re-locks | n/a | n/a | K:test_preview:114; K:test_preview_standin:155 | M:COMBAT-3 | M:FOREVER-16 |
| X4 | The stand-down ends preview | n/a | n/a | K:test_preview_standin:172, :185 | M:STATE-9 | — |

## Totals

58 rows.

| | Retail | Forever |
|---|---|---|
| Covered by `U` or `P` (the player can see it before meeting it) | 34 | 34 |
| `K` or `M` only (tested, not previewable) | 15 (C2, C3, C4, C5, C6, C7, C9, T2, T3, T4, T8, T9, T13, P5, G5) | 14 (C4 is n/a) |
| `—` (nothing) | 2 (C19, P6) | 2 |
| `n/a` | 7 (T12, T14, G4, G6, X2, X3, X4) | 8 (+ C4) |

Of the `K`/`M`-only rows, C2, C7, P5 and T13 cannot be previewed by a static preview at all (a
transition, or combat); C3, C4, C5, C6 (the cast-state colors), T2, T3, T4 (the reaction colors), C9, T8
and T9 (names) are static end states a placeholder could draw.

## Event-driven features with no scenario step

There is no simulator, so no feature has a step. The reason, for each below, is the same: the roster's
Sim mode is `none`, `LibKa0s-Sim-1.0` is not adopted (settled, LibKa0s#54), and the target and pet
elements are **secure unit buttons** whose state drivers evaluate `[@<unit>target,exists]` in C, so a seam
that answers `NS.Compat` cannot make a made-up unit exist. The cast bars read through `Compat.CastInfo`
and could in principle be fed by a seam, but they draw only against a party frame, and preview-mode's
simulator **MUST** refuse in a group: the one place a seam could feed them is solo on the stand-in.

| Feature | Step that would exercise it | Why not |
|---|---|---|
| A cast starts, fills, ends | a `UNIT_SPELLCAST_START` step on party1 | no simulator (above) |
| A channel drains | a `CHANNEL_START` step | no simulator |
| An empowered cast charges (Retail) | an `EMPOWER_START` step | no simulator |
| A cast turns uninterruptible | a `NOT_INTERRUPTIBLE` step | no simulator |
| A cast is interrupted or fails, holds, fades | an `INTERRUPTED` step | no simulator |
| A member's target appears, its health moves | a `UNIT_TARGET` step | secure button on a real token |
| A marker is set | a `RAID_TARGET_UPDATE` step | secure button on a real token |
| A pet is summoned or dismissed | a `UNIT_PET` step | secure button on a real token |
| A member out of range fades | a range step | the fade copies the party frame's own alpha calls |
| Someone joins or leaves; the elements follow | a roster step | needs real party frames and their secure re-sort |
| Combat re-locks an unlocked preview | a simulated combat edge | the end of the preview cannot be drawn by the preview; covered by K and M (X3) |

The static end states of the first five rows are what TS-1 and TS-2 propose to draw in the preview
instead.

## Standards check (v2.128.0)

| Rule | Where | Verdict |
|---|---|---|
| preview-mode, first list: a positionable display ships a preview | the unlock preview, `modules/Preview.lua` | compliant |
| preview-mode, the *Exception*: unlocking is the test mode and *Lock frame* its switch; no test mode, row or `test` verb | `modules/Preview.lua:7-15`; `docs/slash-dispatch.md:24`; `tests/test_preview.lua:45,68`; `tests/test_preview_standin.lua:262,285` | compliant |
| preview-mode, *A test mode MUST say so on the display*, and *Where the strip sits* | explicit test mode only; does not apply under the exception (its own last paragraph). The stand-in carries a *(test)* mark anyway | not applicable; anti-patterns #97 and #118 not graded |
| preview-mode, the launcher drives the same switch (launcher-§2) | *Locked* entry is `NS.ToggleLock`, grayed while disabled (`core/LauncherSetup.lua:16-25`) | compliant |
| preview-mode, the skin picker enters the mode (skinning-§10) | `core/SkinSetup.lua:258-300`, `mode = "unlock"`, put back on every close | compliant |
| preview-mode, the same render path | all three placeholders go through each feature's own paint (`renderPreview`, `paintPreview` through `UnitButtons.RenderPreview` and the real colors) | compliant |
| preview-mode, cleared on re-lock (the exception's case) | `applyLock` `modules/Preview.lua:151-154`; `tests/test_preview_standin.lua:58` | compliant |
| options-ui-§15, Master controls: *Lock frame* is the switch; no *Test mode*, no *Sim mode* row | `settings/General.lua:104,136` | compliant |
| slash-commands-§7, the switch refuses while disabled with the one line | `modules/Preview.lua:129-135`; `settings/Slash.lua:154-155` | compliant |
| preview-mode, *The in-game simulator* (MAY) | none shipped | not applicable; anti-patterns #112 and #126 not graded |
| preview-mode, *Sample characters*, rules 1 to 5 and rule 6 | no named sample person in shipped code (the player's own name on the stand-in); `tests/test_sample_names.lua` asserts no literal outside `tests/`; suites read `Sim.Sample` rows | compliant; anti-pattern #128 not graded |
| preview-mode, *Kept current at every release*: **coverage** | 15 rows previewable only by `K`/`M` (above), 2 rows uncovered | the rule's *Coverage* bullet asks only for elements "that the preview draws"; it is silent on configurable states the preview never draws (gap filed, see `03_FIX_LIST.md`) |
| preview-mode, *Kept current at every release*: **currency** | 135907 checked for Retail against the client's file list; unverifiable offline for Forever | one smoke row owed (TS-6) |
| preview-mode, *Kept current at every release*: **fidelity** | every field the placeholders set is still read (`text`, `text2`, `icon`, `spark`, the fill, the marker); every option they read is still in the schema (`showName`, `showTime`, `showSpark`, `showMarker`, `showPercent`, `colorReaction`, `hostileColor`, `updateHealth`); no step exists to drive a vanished control | compliant |
| preview-mode, *Kept current at every release*: the record | no release since v2.87.0; the next release's `ANALYSIS.md` owes `## Preview and simulation data` (audit PFE-09) | owed at the next release, not now |
| events-frames-taint-§11, nothing sent under either mode | the addon sends no chat or addon message | compliant |
| localization: placeholder labels through `L`, names never | `L["Preview cast"]`, `L["Preview target"]`, `L["Preview pet"]`, `L["(test)"]` (`locales/enUS.lua:116,138,151`); the stand-in's name is the client's | compliant |
| savedvariables: preview state session-only | `NS.State.preview` (`core/State.lua:18`); the stored value is `locked`, a profile row by design (a profile saved unlocked comes back unlocked) | compliant |
| clients-§4, per-client features gated at registration | the empowered-cast events and the *Empowered color* row are registered on Forever, where the class is absent and the events unmeasured | side finding (not this command's to grade; see `03_FIX_LIST.md`) |
| clients-§6, smoke covers both clients | no Forever row reads the cast, target or pet placeholders (only the stand-in, FOREVER-10) | TS-6 |
| testing-§12, a test that cannot fail | the preview cases assert the data reaching the widget (labels, fill, colors); none asserts a negative without a `red under:` comment | compliant for what is asserted; the pet placeholder and the skulls are not asserted (TS-5) |
| client-quirks-§2 and testing: combat paths with secrets | secret cases exist for cast, target, range fade, stand-in, all on local sentinels; none for the pet path | TS-7 |
