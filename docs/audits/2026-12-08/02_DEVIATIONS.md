# 02 — Deviations: Ka0s Party Frame Enhanced (TOC 1.2.0, HEAD `e5d77c5`)

Audited against **Ka0s WoW Addon Standard v2.127.0 (2026-12-07)**, read from the sibling checkout at
`969d90b`. The prefix is **`PFE`**. Findings that recur keep their IDs, and new ones start at PFE-32.

## Tally

**Basis.** The *headline* counts **root** deviations only. The *total* adds the one dependent filed as
`derived from PFE-32`. The two ratified register rows (below) are **accepted** and appear in neither
count. The owed-at-adoption and decline ledger at the end carries no severity and appears in neither count.

| | High | Medium | Low | Info | Total |
|---|---|---|---|---|---|
| **Headline** (roots only) | 0 | 1 | 6 | 6 | **13** |
| **Total including dependents** | 0 | 1 | 7 | 6 | **14** |
| **MUST failures — roots** (PFE-32, PFE-33, PFE-34, PFE-35, PFE-36, PFE-37) | 0 | 1 | 5 | 0 | **6** |
| **MUST failures — including dependents** (+ PFE-32a) | 0 | 1 | 6 | 0 | **7** |
| **SHOULD failures — roots** (PFE-27) | 0 | 0 | 1 | 0 | **1** |

None of the six Info roots fails a MUST or a SHOULD.

**Verdict: minor deviations.** One Medium is open. v2.127.0 newly names the uncancelable `C_Timer.After`
retry, and this addon carries the measured instance (the skin-notice combat retry) plus three more one-shots
in Providers. The rest is two unnamed or seam-bypassing stored writes on rare paths, and documentation
shape. Since 2026-10-07 every disabled-state item and every finding on record has closed except the hub's
length, which has grown.

**Closed since 2026-10-07** (re-measured, not inherited):
- PFE-25: the regen watcher is now its own AceEvent target, `core/PartyFrameEnhanced.lua:123-124`.
- PFE-26 and PFE-26a: the re-vendor census finds 0 unrecorded tags across 43 vendored and 57 recorded.
- PFE-01: kit, plugin-name and shim-count drift all fixed.
- PFE-29: the map has four tables.
- PFE-30: `docs/settings-panel.md:12` is a `Page | Covers` table.

## Deviations (roots)

| ID | Section | Grade | Rule strength | Description | Fix direction |
|---|---|---|---|---|---|
| **PFE-32** | `slash-commands-§7` (*Every timer, ticker and `OnUpdate` is canceled*, the v2.127.0 one-shot `C_Timer.After` sentence) | Medium | MUST | Four uncancelable `C_Timer.After` callbacks can fire after a stand-down. **(1)** The skin-notice combat retry `_G.C_Timer.After(NOTICE_RETRY, …)` (`core/SkinSetup.lua:406`) is the measured case the standard names. Its callback re-enters `NS.MaybeShowSkinNotice`, whose stood-down branch (`:397-399`) calls `O.SkinNotice(nil, noticeStore, true)`, and the `noticeStore.set` closure (`:391`) can write `db.global.skinNotice`. **(2)** `Providers.Request`'s next-frame resolve (`modules/Providers.lua:60`). **(3, 4)** `burst()`'s 0.1 s and 0.5 s follow-ups (`:71`, `:72`). The Providers bodies are gated (`suspended` at `:58`/`:224`, `burstGen` bumped at `:400`), but the rule files a timer that can wake after a stand-down "whatever its body checks". **Why Medium and not High:** the one possible write is the library's notice record, an account-wide version number no player sees and no setting reads. Reaching it needs the notice to be pending, the player to be in combat when it would show, and a disable inside the next 5 s. That is reachable but degraded. | Arm each callback on a cancelable timer and cancel it at stand-down. For the notice: `C_Timer.NewTimer` (or `NS.addon:ScheduleTimer`) kept in a local, canceled and `noticeWaiting` reset in `NS.HideSkinPicker` (already the stand-down's entry). For Providers: keep the three handles and cancel them in `Providers:Suspend`, or move them to AceTimer on the addon object, whose `CancelAllTimers` the stand-down can call. |
| **PFE-33** | `architecture-§5` (class (a): a schema-row write outside the single write seam) | Low | MUST | `core/SkinSetup.lua:350` writes `owed.locked = nil` straight into a profile table. `locked` is the *Lock frame* row's path. The path runs when a profile event closes the skin picker after its eye unlocked the profile it left. The value restored is the stored default, so behavior is correct. No user can see the bypass. | Route the restore through the Schema instance against that profile's root (or the seam's reset-to-default for one path), or, if no seam call can address a non-active profile, file a `## Documented deviations` row with a trigger. |
| **PFE-34** | `architecture-§5` (class (e), named non-setting state) / `documentation-§3` (`schema.md` covers the whole SavedVariables shape) | Low | MUST | `global.skinNotice`, the one-time skin notice's seen-version record, is written by the addon's own `noticeStore.set` closure (`core/SkinSetup.lua:389-392`) and named nowhere. `docs/schema.md`'s `## Global` block (`:127-131`) lists only `schemaVersion` and `minimap`, and no live doc mentions the key. Unnamed (e) state is a doc-only MUST failure. | One naming sentence in `docs/schema.md`: storage key `global.skinNotice` (a number, account-wide), owner `core/SkinSetup.lua`, writer `noticeStore.set`, reached through `O.SkinNotice` from `NS.MaybeShowSkinNotice`. Add the key to the `## Global` block. |
| **PFE-35** | `documentation-§3` (*Not applicable is a valid state, and it MUST be stated*; Tier 2 triggers) | Low | MUST | The Conditional table (`docs/ARCHITECTURE.md:628-639`) carries no row for three Tier 2 docs: `known-limitations.md` (Known Limitations is 41 lines, under the threshold), `taint.md` (Taint Notes is 56 lines, under the threshold) and `forever-probes.md` (new at v2.127.0; no unanswered Forever probe is recorded). All three are absent docs with no row, so a reader cannot tell *not applicable* from *not written*. The `midnight-quirks.md` row's trigger also still reads "Always (documentation-§3)" (`:635`). Since v2.117.0 the trigger is "Clients includes Retail". | Add three *Not applicable* rows with the measured trigger state: "Known Limitations is 41 lines (trigger: roughly 60)", "Taint Notes is 56 lines (trigger: roughly 60)", and "Clients includes Forever; no unanswered probe (the W2 Forever smoke passed 2026-11-08)". Restate the midnight row as "Clients `Retail · Forever` includes Retail". Watch Taint Notes: four more lines spill it. |
| **PFE-36** | `clients-§4` (*per-client feature table* in Module Map) | Low | MUST | The "all features serve both clients" statement is `### Per-client features` under `## Overview` (`docs/ARCHITECTURE.md:59-64`). clients-§4 places it "in the section that lists the addon's modules (*Module Map*)", or in `docs/module-map.md` once that section spills. The content is right and only its home is wrong. | Move the subsection under `## Module Map`, keeping the W2-PF-01 port notes (`:66-91`) in Overview or in `docs/module-map.md`. The Module Map section is 15 lines, so it has room. |
| **PFE-37** | `documentation-§5` (keeping docs in sync) | Low | MUST | `docs/smoke-tests.md:62-66` (INSTALL-4) still lists the **v1.91.0** per-file minors and names five of the twelve declared icons (clear, close, copy, eye and settings). The vendored tag is v1.124.1, and `CLAUDE.md:43` declares twelve icons. Issue #17 tracks it (open, `state:untriaged`). It was left alone on purpose because the change alters what an in-game check expects. Doc-only. | Restate INSTALL-4 against the provenance line (tag only, or regenerate the minor list from the v1.124.1 payload) and all twelve icons, then reopen the check for the owner's smoke. Close #17 in the same change. |
| **PFE-27** | `documentation-§3` (*the whole file SHOULD stay under roughly 400 lines*) | Low | SHOULD | The hub is **675 lines**, up from 435 on 2026-10-07 and 359 on 2026-09-23. No mandated content section is past about 60 lines, so the growth is elsewhere. `## Overview` is 85 lines and carries a release-by-release narrative (`:40-57`) that copies the README's Version History and `docs/revendor/`. Two non-mandated sections add the rest: `## Skins` (143 lines, `:430-572`) and `## The disabled state is total` (86 lines, `:266-351`). | Cut Overview's build-status narrative to one line pointing at the README's Version History and `docs/revendor/`. Move `## Skins`' detail into a Tier 3 doc (`docs/skins.md`, registered in Addon-specific) or into `settings-panel.md`/`data-flow.md`, and the disabled-state detail into `data-flow.md` or `performance.md`, leaving a summary and one link each. |
| **PFE-38** | `audit-review-history` (the issue store is the working queue; observation) | Info | — | #15 ("Settings missing and LUA errors when opening some settings on WoW:F", 2026-09-27) is still open `state:triaged`. Its diagnosed cause, AceGUI's CheckBox calling the missing `SetDesaturation`, is gone. The vendored widget is `"CheckBox", 27` (`libs/AceGUI-3.0/widgets/AceGUIWidget-CheckBox.lua:4`), which calls `SetDesaturated` (`:127`, `:130`) and arrived with Ace3 `ac3d1225` (`c3cf185`). The owner's Forever smoke passed in `1e5c92a` (2026-11-08). An open issue for a fixed bug misleads the next reader of the backlog. | Owner: confirm on Forever and close #15 as `state:done`, citing `c3cf185` and `1e5c92a`. |
| **PFE-28** | `audit-review-history` (register MUST 2: a row whose cited rule changed is reported) | Info | — | Row 1 (`docs/ARCHITECTURE.md:667`, `slash-commands-§7`) is accepted. Its cited rule changed at v2.127.0, which widened the one-way carve-out from `hooksecurefunc` to "a registration the API gives no way to undo" (`AddTooltipPostCall`, a third-party one-shot) while keeping "MUST NOT generalize … to anything that has a real unregister". The row's trigger ("the standard extends the `hooksecurefunc` carve-out to secure wraps that cannot be unwrapped safely") has **not** fired literally. `SecureHandlerUnwrapScript` is a real unregister, unsafe only under another addon's wrap, so the row stays. Row 1's Decided cell still reads "pending the owner's ratification" (a carry-over from 2026-10-07). Row 2's citation nit is fixed (it now cites PFE-15 and `79cd225`). | Owner: drop "pending the owner's ratification" from row 1 (the row is the ratification). Optionally note v2.127.0's widening in the row's Why and keep the trigger. |
| **PFE-31** | `slash-commands-§3` / `debug-logging-§5` (observation) | Info | — | `runDebug` (`settings/Slash.lua:259-270`) still hand-routes `diagnostics` → `on`/`off` → `Toggle`, a small second copy of `NS.DebugLog:DebugVerb(rest)`, which both arms of `core/DebugLogSetup.lua` answer (stub at `:90-93`). Correct order, correct seams. | `if NS.DebugLog:DebugVerb(rest) then return end; NS.DebugLog:Toggle()`. |
| **PFE-08** | `documentation-§6` (observation) | Info | — | The retired-notation sweep finds **17** `§N.M` matches on 15 lines in 11 files. All of them cite the addon's own design spec (`design spec §6.4` and the like), and none cites the standard. The `filename-§N` range check over **546** citations finds 0 out of range and 0 unknown. Live docs carry 0 present-tense `path:line` citations. | None required. |
| **PFE-09** | `automated-tests-§3/§4/§6` (observation) | Info | — | The newest record `20261104-042115` (`a9b2e43`) is **68 commits** behind HEAD. The newest release bundle is 1.2.0 (`20261009-191745`, before v2.87.0, so it owes no `## Preview and simulation data`). Today's sighted measurement is 2278 functions (2188 then), 16157 NLOC (15614 then), max CCN 14 and 0 warnings, with 0 files in the band. No drift crossed a threshold. The skins and Forever work is unreleased, and the checkpoint is the release. | Cut the next tag only from a fresh `run-automated-tests.sh --release <v>`, which also owes the first `## Preview and simulation data` section (the unlock preview: Current, Refreshed or Deferred). |
| **PFE-39** | `standalone-windows` (*The drag strip's marks*, observation and a harvest note) | Info | — | The free-placement holders are hand-built unlock strips: a `pf.mover` plate plus a caption (`modules/Anchor.lua:291-300`). They carry no settings mark and register no right-click. standalone-windows names "Ka0s Party Frame Enhanced's holders" as hand-built and outside the unlock-anchor rule, and the right-click rule binds a hand-built strip only "while it carries a settings mark". So neither rule is broken. The standard does not say whether a hand-built strip owes the settings mark (or a waiver row) that a `DragHandle` strip owes. | None owed today. Note for the next harvest: say whether a hand-built unlock strip owes a gear or a waiver row. |

## Dependents (excluded from the headline)

| ID | Derived from | Section | Grade | Rule strength | Description |
|---|---|---|---|---|---|
| **PFE-32a** | PFE-32 | `testing-§12` / `slash-commands-§7` (step 4) | Low | MUST | Step 4 (`tests/test_disabled.lua:121-128`) cannot go red under PFE-32. The suite's `enable(on)` helper (`:70`) calls `settle()` (`:26`, which drains `mocks.__fireTimers()` until empty) straight after the disable write, so a `C_Timer.After` armed before the disable fires and vanishes before the assertion reads `#mocks.__timers()`. The suite also never drives the combat notice path. It does not graduate: its grade is below the root's, no user can reach it, and fixing the root's timers plus one case that arms them first repairs it. |

## Recorded deviations (accepted; not counted)

| Register row | Rule | Decided | Check result |
|---|---|---|---|
| `docs/ARCHITECTURE.md:667` | `slash-commands-§7`: SecureFollow leaves its wrap attached and gated off where another addon's wrap is outermost | 2026-10-01 (#3, GI-PF-02 = `abfd7e9`, D9) | Trigger not fired. Ids resolve (#3 closed `state:done`; `abfd7e9` is a commit). **Accepted.** The cited rule changed at v2.127.0 (PFE-28). |
| `docs/ARCHITECTURE.md:668` | `library-stack-§6`: `ellesmereConfiguredSize()` reads `EllesmereUIDB` (`modules/Providers.lua:315`) | 2026-09-24 | Rule unchanged. Trigger not fired. Ids resolve (PFE-15 in `docs/audits/2026-09-23/`, `79cd225`). It also covers skinning check (f)'s `EllesmereUIDB` hit, because the row predates the provider (skinning-§5). **Accepted.** |

## Owed-at-adoption and adoption-decline ledger (no severity; not counted)

The owner asked that adoption declines be collated where they can be reviewed later, not filed as
issues. This table is that collation for this repo. It covers every LibKa0s surface this addon has not
adopted, together with what happened to it. Each line is drawn from the re-vendor bundles'
`03_DECISIONS.md` and `05_SUMMARY.md` and from the code. None of them is a MUST or SHOULD departure, so none
needs a register row or an issue.

| Surface | State | Where recorded | Status today |
|---|---|---|---|
| `W.DropRecord` / `W.ApplyDropRecord` (LibKa0s v1.124.0) | **Declined** (owner ruling 2026-12-01) | `docs/revendor/2026-12-01-v1.124.0/03_DECISIONS.md` | Stands. It would move where a vertical stack pins horizontally. |
| DragHandle place spec (v1.123.0) | Not applicable | same file | The holders are hand-built (secure drag forwarding). standalone-windows puts them outside the anchor rule (PFE-39). |
| Compat client helpers, the `clients` descriptor gate, the kit's `forever` profile (v1.92.0) | Declined, "deferred to the addon's Forever port" | `docs/revendor/2026-11-07-v1.92.0/03_DECISIONS.md` | **Resolved by the port (W2-PF-01).** The kit's forever profile is adopted (the suite runs under both). The gate and helpers are unneeded because no feature is per-client. |
| `opts.beforeGroup`/`afterSubgroup`, `note` row, `O.PositionBlock`, `O.PageBanner{acts}`, `LibKa0s-Charts-1.0` (v1.84.0) | Declined by the run brief | `docs/revendor/2026-10-31-v1.84.0/03_DECISIONS.md` | Stands. `PositionBlock` does not fit the anchor modes, and nothing else has a use. |
| `LibKa0s-Sim-1.0` | Not adopted (settled, LibKa0s#54) | v1.75.0, v1.76.0 and v1.84.0 bundles | Stands. A simulator is a MAY, and the roster's Sim mode is `none`. |
| Drawer, SearchBox, TestStrip, `Item.BonusIDsFromLink`, Glow (v1.75.0) | Not adopted, no use | `docs/revendor/2026-10-22-v1.75.0/05_SUMMARY.md` | Stands. TestStrip is not owed because unlocking is the preview (preview-mode exception). |
| `Kit.secret`, `WidgetsLineChart`, `WidgetsAutocomplete` (v1.69.0–v1.71.0) | Not adopted, no use | `docs/revendor/2026-10-07-v1.71.0/05_SUMMARY.md` | Stands. |
| `tooltipPlace` / descriptor `place` (v1.68.0) | Declined, not applicable | `docs/revendor/2026-10-02-v1.68.0/05_SUMMARY.md` | Stands (no `DragHandle`). |
| LibKa0s#79 report seam (`D:Report`) | Adopted | `0ef421f` (AD-79-PFE) | Compliant. |
| LibKa0s#87 sample characters (`Sim.Sample`) | Adopted | `49eed27` (AD-87-PFE), `74b0073` | Compliant. The literal grep finds 0. |
| LibKa0s#86 title-bar strip (`HeaderButtons`) | Owed at adoption, nothing to adopt | code: the addon draws no window of its own | No surface. |
| LibKa0s#92 tooltip placers (`LibKa0s-Tooltip-1.0`) | Owed at adoption, nothing to adopt | code: no addon-drawn tooltip (`SetOwner`/`ANCHOR_` grep finds 0) | No surface. |
| Launcher `extraEntries` | Not adopted | `core/LauncherSetup.lua` | MAY. The roster column lists none. |

## Checked and compliant (not filed)

Every check below was run, and its command is in `03_EVIDENCE.md`:

- **Vendoring and provenance:** both `diff -r` checks at v1.124.1 (only declared-icon and sound-pack
  `Only in` lines). The provenance and icons lines are in `CLAUDE.md` only. The sound subset is empty (no
  line, so `none`). No removed `__` member is mirrored.
- **README:** the bare standard badge, no logo, no numbered list, no library inventory, no font text,
  `/pfe skin` in Usage, `## Reporting a bug` verbatim, and Open Iconic credited.
- **Line endings:** pin, carve-outs, binaries, a body byte-identical to the canonical file, 0 strays, and
  the gate wired.
- **Packaging:** checks (a), (b) and (c) print nothing. No generator outside `tools/`. No `Bindings.xml`.
- **TOC and clients:** TOC annotations, `test_toc_paths` green, `IconTexture` TGA header (2/128/128/32),
  `X-Curse-Project-ID` present. Clients `Retail · Forever`: a two-number Interface line, no gate, 0
  `WOW_PROJECT_`/`GetBuildInfo` hits, suite green under both profiles, smoke covering both
  (`## WoW Forever`), dual-client badge and supported-clients sentence, no seed list, 0 `ForeverDB` reads.
- **Events and hooks:** no chat sending (§11). Both Blizzard hooks resolve in
  `wow-ui-source@440c243`. No Blizzard handler is called (§10). `SafeRegister*` everywhere. Bus literals
  appear only in `core/Bus.lua`, with PascalCase tails.
- **Frame layering:** 0 hits for `SetFrameStrata("`, absolute `SetFrameLevel` and sibling-relative
  `SetFrameLevel`. `LAYERS` is in `core/Constants.lua:60`.
- **Skinning:** owner registered at load. The literal grep's hits are seam reads or the stand-in's
  imitation of the party frame (preview stand-ins keep the imitated look). `test_skin_values` and
  `test_skin_switch` are declared. The preview mode `unlock` matches the roster. 0 hits for
  `stockDefault`, `LSM30_` and `EllesmereUIDB` beyond the ratified row. No host dropdown.
- **Display characters:** only safe-set glyphs (`—`, `·`) in painted strings. Arrows appear only in
  debug-console lines, which use the monospace face.
- **Options UI:** §21 vocabulary greps clean. `disabledIf` only on non-color rows. No reorder arrows. No
  `.frame`/`.content` leak. No settings-window close in combat. No keybinding API.
- **Launcher:** one object, the label matches, menu entries match the roster, the minimap row is
  reset-exempt.
- **Slash, debug and diagnostics:** `enable`/`disable` are aliases on the seam. `diagnostics` is a single row
  and live while disabled. The library debug sink is passed to Slash, Options, Launcher and Lifecycle.
- **Disabled-state suite:** steps 1–10 with their red-under comments (except PFE-32a).
- **Lint and tests:** lint scope, the inventory byte-identical to `--list`, badge 687/687.
- **Complexity and records:** runner executable, watch list empty (0 Accepted), no `docs/complexity.md`
  or `docs/perf-runs/`. Re-vendor census 0 unrecorded. No new `docs/superpowers/` files. No `LEDGER.md`
  and no `[status]` prefixes. US English sweep clean. Self-naming headers on every source file.
