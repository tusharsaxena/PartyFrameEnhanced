# Test and sim mode re-look, 2026-12-16: inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.31.2, the installed plugin), run on branch
`feat/2026-12-16-pre-release` at `6395b25`. **Scope:** everything the coming release carries, that is every
commit on master since the tag `2.0.0-release` (`git log 2.0.0-release..HEAD`). The inventory and the
standards check still cover the whole addon. Read-only on addon code.

## Inputs

| Input | Value |
|---|---|
| Standard | **v2.134.0** (2026-12-16). `STANDARDS.md` fetched from raw GitHub to the session scratchpad; the sibling `../WowAddonStandards` checkout was clean and its HEAD (`4d318fe`) equals `git ls-remote origin master`, so its section files stood in for the per-section fetches. Section files found by following the Sections list. Read whole: preview-mode. Read for the rules this bundle cites: standalone-windows (*Fading in and out*), options-ui (§24, the Window tab), testing (§5, §12), clients (§6), anti-patterns (#80, #134). |
| Vendored LibKa0s | **v1.135.0** (root `CLAUDE.md` provenance line). `libs/LibKa0s/Sim.lua` is minor 9; the Sim document at the tag is `git -C ../LibKa0s show v1.135.0:docs/api/Sim/version-9.3.13.8-docs.md` (its top entry: the step panel fades, LibKa0s#98). Parts used: *Sample characters*. The host contract H1-H10 binds nothing: the addon has no simulator (C below). The fader read is `libs/LibKa0s/WidgetsFade.lua` (WidgetsFade minor 1): `FADER:Show` on a frame already shown answers at once without restarting a fade, a show during a fade-out reverses it, and combat completes every fade-out under way. |
| Clients | `retail+forever` (`scripts/roster_clients.py PartyFrameEnhanced`). TOC `## Interface: 120105, 16001`. |
| Documented deviations | Three rows (`docs/ARCHITECTURE.md` -> `## Documented deviations`), unchanged since 2026-12-14. None allows a gap found below. The elements left out of the fader are recorded in `docs/ARCHITECTURE.md` -> `## Window fade` as call C8, which the standard itself allows (standalone-windows, *Fading in and out*, "What does not fade"), so no deviation row is owed for them. |
| Last release answer | `docs/automated-tests/20261210-233859/ANALYSIS.md`, `## Preview and simulation data`: **Refreshed** (2026-12-10), before the 2.0.0 tag. |
| Last deep re-look | `docs/test-sim/2026-12-14/` (01 to 04). TS-1 to TS-7 landed (merged `9748a3c`); **TS-8 is Deferred** (solo in attached mode the preview shows party1 only), carried forward here. |

## What the release carries (2.0.0-release..HEAD)

| Commits | Change | Player-visible? | Re-looked |
|---|---|---|---|
| `c64823b` RV-PFE | re-vendor v1.132.0; the stand-in draws the sample "you" | yes (the stand-in's name) | 2026-12-09/12-14 bundles; PREV-12 |
| `18456bb`..`6f8c483` PFE-4, -6, -8, -13, -7, -5, -7b, -16, PFE-REV | the 2026-12-13 issue batch | yes | **2026-12-14 bundle** (TS-1 to TS-7 landed) |
| `f2c89f7` RV133-PFE | re-vendor v1.133.0 | no new surface | revendor bundle |
| `471f748`..`8a86cdf` TS-0..TS-7 | the 2026-12-14 preview data | yes (preview) | that bundle's 04_PLAN ledger |
| `4053829` FF-1 | re-vendor v1.134.0: the library's windows (debug console, copy window, perf panel) fade | yes | **this bundle** |
| `984bdeb` FF-2, `d6ea464` FF-REV | **the window fade:** General > Window (three rows), `core/FadeSetup.lua`, the stand-in party frame shown and hidden through the fader, `StandIn.IsShown` logical | yes | **this bundle** |
| `dca9004` R8B-RV1 | re-vendor v1.135.0 (Core 22, Widgets 33, WidgetsHeader 7: resize grips on locked windows) | no addon surface: PFE builds no resizable window | revendor bundle |
| `55819e1` R9-SMOKE | smoke rows since the tag marked passed on the owner's word | docs | G below |

So the one feature this re-look adds to the 2026-12-14 matrix is **the window fade** (FF-1, FF-2). The
2026-12-14 rows were re-checked against today's code for fidelity (below) and are carried by reference.

## 1.1 What the addon draws

The addon draws no window of its own: HUD elements beside (or freely placed away from) the party frames of
the active frame system, one set per tracked unit (`player`, `party1` to `party4`), plus, while unlocked
solo, the **stand-in party frame** (`modules/StandIn.lua`). The whole-addon surface list is unchanged from
`docs/test-sim/2026-12-09/01_INVENTORY.md` §1.1 and the batch rows from `docs/test-sim/2026-12-14/01_INVENTORY.md`
§1.1. New since then:

| # | Feature | What the player sees | Source |
|---|---|---|---|
| W1 | **General > Window tab** | *Fade windows and displays* (on), *Fade-in duration (s)* and *Fade-out duration (s)* (0 to 1 in 0.05, 0.2), the sliders dim while the box is off; the page's *Defaults* tooltip names Window | `settings/General.lua:302-317`, `defaults/Profile.lua:56-62`, `locales/enUS.lua:238-239` |
| W2 | **The stand-in fades in** | `/pfe unlock` solo: the stand-in rises from nothing over *Fade-in duration*; the party1 placeholders pinned to it appear at once (they are not routed, C8) | `modules/StandIn.lua:289-302`, `core/FadeSetup.lua:41-48`, `modules/Preview.lua:65-69` |
| W3 | **The stand-in fades out** | `/pfe lock`: it fades away over *Fade-out duration*; it counts as hidden from the start (`/pfe status`, the re-dress) | `modules/StandIn.lua:296-302`, `modules/Preview.lua:71-75,195` |
| W4 | **Reversal** | lock and unlock within a fade: the stand-in turns round from its current alpha | library (`WidgetsFade.lua` `FADER:Show`), reached through `StandIn.Show` |
| W5 | **Off / 0 s** | the stand-in appears and goes at once | library, reading this addon's getter |
| W6 | **The library's windows** | `/pfe debug`, its Copy window, `/pfe perf`'s panel fade by this addon's settings; Escape closes at once | library; getter registered by `core/FadeSetup.lua:36-39` |
| W7 | **Per profile** | each profile's own three values, read at every show and hide with no reload | `core/FadeSetup.lua:36-39` (a function source) |
| W8 | **Roster churn while the stand-in is up or fading** | in a raid, unlocked, every `GROUP_ROSTER_UPDATE` re-runs `raiseStandIn` (`modules/Preview.lua:65-69,79-81`), so `StandIn.Show` is called on a frame mid-fade-in or at rest | `modules/Preview.lua:79-81,94` |
| W9 | **Joining or leaving a party while unlocked** | the stand-in fades out as the real frames take the placeholders (the map moves at once, `SetStandIn(nil)` before the hide), and fades back in on leaving | `modules/Preview.lua:71-81` |
| W10 | **Combat while unlocked** | `PLAYER_REGEN_DISABLED` re-locks (`onCombat`, `modules/Preview.lua:186-188`), the map clears at once and the stand-in (an insecure plain frame) fades out; it is not covered by the library's "fade-outs under way finish at combat start" because its fade-out starts in the same event | `modules/Preview.lua:32-36,186-188`, `modules/StandIn.lua:17-18` |
| W11 | **The elements do not fade** | cast bars, target and pet frames, the fade frames and holders: shown and hidden by cast events, the state driver and the out-of-range fade, never the fader (C8) | `docs/ARCHITECTURE.md` -> `## Window fade` |

**Options that change rendering (new):** `general.fade` (bool), `general.fadeIn`, `general.fadeOut`
(sliders, 0 and 1 as states, 0 = no fade). Each was grepped to its reader: the getter in
`core/FadeSetup.lua:36-39`, which the library reads at every `Fade.Show` / `Fade.Hide`.

**States walked (new rows):** Mode: unlocked solo (stand-in), unlocked in a party (no stand-in), in a raid
(stand-in, roster spam), locked; fade on, off, 0 s, 1 s. Time: fade-in start, mid, end; fade-out mid; a
second toggle mid-fade. Combat: combat start while the stand-in is at rest, mid-fade-in, mid-fade-out.
Client: identical path on both (the fader is client-agnostic; the stand-in's name shape differs by client
and was covered on 2026-12-14). Amount, values, variety: n/a (one frame, no data).

**Event-driven features (new, in the player's words):** I unlock and the stand-in fades in; I lock and it
fades out; a raid's roster changes while I place things and the stand-in does not flicker; I join a party
while unlocked and the stand-in fades away as the real frames take over; I pull a mob while unlocked and the
preview locks, the stand-in goes, and nothing is left on screen.

**Fidelity re-check of the 2026-12-14 rows.** Every data set listed there still feeds a renderer that reads
it: `PREVIEW_STAGES` (`modules/CastBars.lua`), `previewTarget`, `TargetOfTarget.PaintPreview`,
`RangeFade`'s `previewAlpha` (TS-1), `Providers`' `fillStandIn` (TS-2). No option a data set sets has been
removed (FF-2 only added `general.fade*`). The stand-in's builder is unchanged apart from its show and hide.

## 1.2 Inventory of test and sim data

Discovery ran both commands from the spec over tracked files outside `libs/`, `tests/_kit/` and `docs/`.
Name hits are unchanged from 2026-12-14 apart from `tests/test_fade.lua` (new). Code hits are unchanged; no
`TestStrip`, no `NewSeam`, no `RunVerb`, no `SampleCrowd`.

### A. Test mode

**None, by the exception** (preview-mode, test-mode bullet, *Exception*): unlocking is the preview and *Lock
frame* its switch. **Held state words: none, and none may be added** (the same bullet, MUST NOT; anti-pattern
#80).

### B. The unlock preview (the addon's test mode)

The data sets are those of `docs/test-sim/2026-12-14/01_INVENTORY.md` §B, with TS-1 (party4 out of range
under *Own range check*) and TS-2 (your row on PlayerFrame solo on the classic look) landed. New since:

| Data set | Builder | Content | Per unit? |
|---|---|---|---|
| **Stand-in visibility, through the fader** | `raiseStandIn` / `lowerStandIn` (`modules/Preview.lua:65-75`) -> `StandIn.Show` / `StandIn.Hide` -> `NS.Fade` (`core/FadeSetup.lua`) | the stand-in fades by the profile's `general.fade*`; `StandIn.IsShown` is logical | party1's stand-in only |

The unlock preview *is* the data set for W2 to W5 and W7: no sample is needed to see a fade. All builders
are constant; every store is session state; nothing is written to SavedVariables (the three fade keys are
player settings, written only by the panel and `/pfe set`).

### C. The simulator

**None.** No `LibKa0s-Sim-1.0` session, seam or setup file; the library is read only for its sample rows. A
simulator is a MAY (preview-mode, *The in-game simulator*), settled not adopted (LibKa0s#54). Every
event-driven feature is covered by the unlock preview, a headless case or a smoke row.

### D. One-shot previews and showcases

The skin picker's preview (`core/SkinSetup.lua`, skinning-§10): it unlocks while the picker is up, so the
stand-in fades in and out with it, through the same `raiseStandIn` / `lowerStandIn`. No other.

### E. Sample people

Unchanged since 2026-12-14: the sample hunter (`Sim.Sample()[1]`), the second protagonist (`Sim.Sample()[2]`)
and the sample "you" (the stand-in's name), all library data. No `Sample…`/`Mock…` literal in shipped code
(`tests/test_sample_names.lua` holds it). No real realm.

### F. Suites (new and touched cases)

| Case | Asserts | Red if the data stopped reaching the renderer? |
|---|---|---|
| `tests/test_fade.lua:42` defaults | on, 0.2, 0.2, profile-scoped | yes |
| `tests/test_fade.lua:52` the getter | the library reads this addon's values for its owner, re-read after a write | yes |
| `tests/test_fade.lua:68` the Window tab | group order, labels, slider ranges | yes |
| `tests/test_fade.lua:93` fade in | `StandIn.Show` starts a live fade-in from 0, half way at 0.1 s, at rest at 1 | yes, **but calls `StandIn.Show` directly**, not the unlock |
| `tests/test_fade.lua:109` fade out | the real Hide at the end, logically hidden from the start | yes, `StandIn.Hide` directly |
| `tests/test_fade.lua:124` reversal | a show at half way out reverses from 0.5 | yes, `StandIn.Show`/`Hide` directly, **not the lock verbs** |
| `tests/test_fade.lua:141` off / 0 s | no fade either way | yes |
| `tests/test_preview_standin.lua:59,133` unlock/lock, join/leave | stand-in shown, map | **instant fades only** (kit revision 76): a fade-out that ran on after a join, or a stand-in left mapped while it fades, is not seen |
| `tests/test_preview.lua:114` combat re-locks | the lock, the event released | **instant fades only**; the stand-in's state after a combat start with a live fade is not asserted |
| (none) | roster churn while the stand-in fades in or is at rest | **no case** (W8) |
| (none) | the placeholders show at full alpha at once while the stand-in fades in (C8) | **no case** (W11) |

### G. Smoke rows

| ID | Client | What it runs | Results |
|---|---|---|---|
| WIN-1 to WIN-8 | Retail | the Window tab, fade in, out, reversal, 0 s, off, the library's windows, per profile | passed (owner-marked 2026-12-16) |
| FOREVER-26 | Forever | WIN-1 to WIN-7 on Forever | passed (owner-marked 2026-12-16) |
| PREV-9 | Retail | live switch: join and leave with the stand-in up | passed 2026-10-10, **before the fade**; its steps do not mention the fade |
| COMBAT-3 | Retail | combat locks an unlocked preview | passed 2026-10-10, **before the fade** |
| CAST-*, UNIT-*, FADE-*, PREV-10 to -13, PANEL-13 to -16, FOREVER-17 to -25 | as on 2026-12-14 | the batch and its preview data | passed (owner-marked 2026-12-16) |

**No row checks a join, a leave or a combat start while the stand-in is fading**, on either client.

### H. Docs

`README.md:88-90` says the stand-in and the library's windows fade and where the setting lives.
`docs/ARCHITECTURE.md` -> `## Window fade` records what is routed and C8. `docs/testing.md:65-75` names
`tests/test_fade.lua` and the instant kit mode. `docs/settings-panel.md` documents the Window tab.
**`docs/scope.md`'s *Unlocked* paragraph (`:13-25`) does not say that the stand-in fades in and out or that
the placeholders appear at once.** `modules/StandIn.lua:17-18`'s header still says the secure buttons pin to
the stand-in "out of combat, the only time test mode runs" (carried side finding).

## 1.4 The client split

| Item | Retail | Forever |
|---|---|---|
| The Window tab, the getter | same path | same path (FOREVER-26) |
| The stand-in's fade | same path; the library's fader is client-agnostic | same path (FOREVER-26 runs WIN-1 to WIN-7) |
| Join / leave / combat while fading | unchecked (W8 to W10) | unchecked |
| The 2026-12-14 rows | as recorded there | as recorded there, FOREVER-25 passed |

**Currency.** The release names no new game content in preview data. The fade carries no ids. The cast
icon (FileDataID 135907) and the Own range check spell lists are unchanged since 2026-12-14. No season
content.

## 1.5 Secret values and combat

The unlock preview ends at combat start and is refused during it; there is no simulator. The fade adds no
secret value: it animates the stand-in's alpha only, the stand-in is an insecure frame, and none of its
inputs is a combat read (the three settings are plain stored numbers). Secret-value coverage for the
batch's paths is unchanged since 2026-12-14 (TS-5 moved Own range check to the kit's simulator).

**The combat transition with a live fade** is the one new combat row (W10): `onCombat` re-locks at
`PLAYER_REGEN_DISABLED` while secure writes are still allowed, the map clears first (`lowerStandIn`), and
the stand-in's fade-out then runs on in combat. That is harmless by design (an insecure frame, no secure
button anchored to it any more), but nothing asserts it: `tests/test_preview.lua:114` and
`tests/test_preview_standin.lua` run with the kit's instant fades, and COMBAT-3 was signed before the fade.

## 1.7 The baseline

Run once on `6395b25`, output to the session scratchpad:

| Gate | Result |
|---|---|
| `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | 0 warnings / 0 errors in 100 files |
| `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` (Retail) | 781 passed, 0 failed, 1 skipped (782) |
| `KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` | 781 passed, 0 failed, 1 skipped (782) |

The skip is the kit's diagnostics-contract opt-out case, as before. Green, so Phase 2 does not wait.
