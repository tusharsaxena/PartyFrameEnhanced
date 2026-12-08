# 04 — Technical design: closing the 2026-12-08 findings

Keyed to `02_DEVIATIONS.md`. Code changes are confined to `core/SkinSetup.lua`, `modules/Providers.lua`
and `tests/`. Everything else is documentation. Nothing here changes a stored key, a default or a schema
version.

## PFE-32 (Medium) and PFE-32a: cancelable one-shots

**The shape.** Each callback that can wake after a stand-down gets a handle, and the stand-down cancels it.
Two homes already exist, so no new stand-down path is needed, and none should be built (a second teardown
would be anti-pattern #85's other face).

- **Skin notice (`core/SkinSetup.lua:404-410`).** Replace `_G.C_Timer.After(NOTICE_RETRY, fn)` with a handle
  kept in the file's locals:
  - preferred: `noticeTimer = NS.addon:ScheduleTimer(fn, NOTICE_RETRY)`. AceTimer is already the shape this
    file uses for `pickerTimer` (`:424-428`), and the stand-down's `dropPickerTimer()` pattern (`:325-328`)
    cancels it;
  - fallback where `NS.addon.ScheduleTimer` is absent (a library-less build): `C_Timer.NewTimer`, canceled
    through its `:Cancel()`.

  Add `dropNoticeTimer()` beside `dropPickerTimer()`. It cancels the handle and resets `noticeWaiting =
  false`, and `NS.HideSkinPicker` calls it, since that function is already the stand-down's entry for the
  picker (`:339-352`). With the timer gone, the stood-down branch at `:397-399` is reached only from a
  player-caused path (a profile adopt), and the standard does not reach that write.
- **Providers (`modules/Providers.lua:57-73`).** Keep three handles: the next-frame resolve and the two burst
  follow-ups.
  - `Request`: `scheduled = C_Timer.NewTimer(0, runScheduled)`, so the boolean becomes the handle.
    `runScheduled` sets `scheduled = nil` before it resolves.
  - `burst`: `follow1 = C_Timer.NewTimer(0.1, …)` and `follow2 = C_Timer.NewTimer(0.5, …)`. A newer burst
    cancels both before arming its own, which replaces the `burstGen` comparison. Keep `burstGen` if
    another reader uses it.
  - `Providers:Suspend` (`:397-404`): cancel all three and nil them, beside `ev:UnregisterAllEvents()`.

  Alternative: AceTimer on the addon object (`NS.addon:ScheduleTimer`) with handles canceled the same way.
  It is equivalent. Pick whichever the kit's mock records as a cancelable handle; both `C_Timer.NewTimer`
  and AceTimer are recorded (`tests/_kit/mock_record.lua:77`).
- **The suite (PFE-32a).** Add a case to `tests/test_disabled.lua` that arms the timers and then disables
  **without** `settle()`. Call `NS.Providers.Request()` and fire one burst event (for example
  `GROUP_ROSTER_UPDATE`). Then put the notice into its combat-retry state: mock `InCombatLockdown` true, make
  the notice pending and call `NS.MaybeShowSkinNotice()`. Then `NS.SetByPath("enabled", false)` and assert
  `#mocks.__timers() == 0` before any drain. Carry `-- red under: C_Timer.After in core/SkinSetup.lua's
  notice retry or modules/Providers.lua's Request/burst`. Mutation-test it against today's code first. It
  must go red, which proves the case can fail (testing-§12). A sibling case asserts no write to
  `db.global.skinNotice` after the disable plus a full `settle()`.

**Risks.** `scheduled` changing from boolean to handle touches `Providers.ResolveState()` (`:273-274`), which
the diagnostics and the tests read. Keep the field's meaning ("a resolve is queued") by answering
`scheduled ~= nil`. A `C_Timer.NewTimer` handle canceled after it fired is harmless.

## PFE-33: the left-behind profile's lock

`core/SkinSetup.lua:350` restores `locked` on a profile that is no longer active. The write seam addresses
the active profile only. Two options, in order of preference:
1. Route the write through the `LibKa0s-Schema-1.0` instance with an explicit root, if the vendored minor
   offers one (check the Schema API document at v1.124.1 for a root-taking write or reset). That covers
   `locked`'s `validate` and the seam's one debug line.
2. If no root-taking call exists, keep the direct write and register it: a `## Documented deviations` row
   citing `architecture-§5`, saying what differs (one restore of a stored default on a non-active profile
   table, only on the picker's profile-event close), why (the seam cannot address a non-active profile),
   Decided, and the trigger "LibKa0s-Schema-1.0 gains a root-taking write". Also file the upstream question
   for the next harvest.

## PFE-34: name `global.skinNotice`

`docs/schema.md`: add `global.skinNotice = nil -- the one-time skin notice's seen version (a number); written
by the library's O.SkinNotice through core/SkinSetup.lua's noticeStore` to the `## Global` block. Add a bullet
under `## Named non-setting state (architecture-§5)` naming the key, its owner (`core/SkinSetup.lua`) and its
writer (`noticeStore.set`, reached from `NS.MaybeShowSkinNotice`). No code change.

## PFE-35, PFE-36, PFE-27: hub reshaping (one `sync-docs` pass)

- **PFE-35.** Add three *Not applicable* rows to `### Conditional` with the measured trigger state:
  `known-limitations.md` (41 lines against roughly 60), `taint.md` (56 against roughly 60) and
  `forever-probes.md` (Clients includes Forever, and no unanswered probe is recorded; the own section of
  `docs/forever-quirks.md` is empty). Restate the `midnight-quirks.md` trigger as "Clients `Retail · Forever`
  includes Retail (v2.117.0)".
- **PFE-36.** Move `### Per-client features` (`:59-64`) under `## Module Map`. Keep the W2-PF-01 port notes
  (`:66-91`), or move them to `docs/module-map.md` with a one-line pointer.
- **PFE-27.** Do this in the same pass, because it moves the same text:
  - Overview: replace the build-status narrative (`:40-57`) with one sentence pointing at the README's
    Version History, `docs/revendor/` and `docs/automated-tests/RESULTS.md`.
  - `## Skins` (143 lines): spill to a Tier 3 `docs/skins.md` registered in `### Addon-specific`, or split it
    across `settings-panel.md` (the tab and picker) and `data-flow.md` (the restyle pipeline), leaving a
    5–10 line summary and one link.
  - `## The disabled state is total` (86 lines): summary plus one link to the detail in `data-flow.md`
    (stand-down pipeline) or `performance.md` (the latch's perf hold).
  - Target: under about 400 lines. Expected landing: about 380.

  Do PFE-35 before PFE-27 so that the Taint Notes and Known Limitations counts in the new rows are
  re-measured after any reshaping.

## PFE-37: INSTALL-4

Rewrite INSTALL-4 (`docs/smoke-tests.md:62-66`) to cite the tag by reference ("the tag `CLAUDE.md`'s
provenance line names") with no frozen minor list, or regenerate the list from the v1.124.1 payload. List
all twelve declared icons, saying which surface draws each (console: close, copy, clear; skin picker:
settings, eye, confirm, chevrons, reset; perf panel: close; and so on). Reset its Result to pending for the
owner. Close #17.

## PFE-38, PFE-28, PFE-31, PFE-39 (Info)

- PFE-38: owner action only. Close #15 `state:done` after a Forever look at General → Master controls.
- PFE-28: an owner edit to register row 1's Decided cell (drop "pending the owner's ratification"). A note
  on v2.127.0's widening is optional.
- PFE-31: a three-line simplification of `runDebug` onto `DebugVerb`. `tests/test_slash.lua` already covers
  both diagnostics forms.
- PFE-39: no repo change. It is a harvest note for WowAddonStandards.

## Adoption ledger

No action. Per the owner's instruction, adoption declines are **not** filed as issues. The ledger in
`02_DEVIATIONS.md` is the collation for this repo. A future decline recorded by a re-vendor run's
`03_DECISIONS.md` belongs in the same kind of list, not in the issue store.
