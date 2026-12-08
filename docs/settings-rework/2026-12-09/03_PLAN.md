# Settings rework 2026-12-09: Phase 2b plan

`/dev-copilot:wow-settings-rework` Phase 2b (execute), run on the collection branch
`feat/2026-12-09-addon-polish` (the run's fence: no `feat/<date>-settings-rework` branch). It applies
[02_PROPOSAL.md](02_PROPOSAL.md) as [APPROVAL.md](APPROVAL.md) amends it. The proposal, inventory and
approval are frozen; only this ledger moves.

## The approved layout

No tab, page or row moves, and no schema path, `order`, `shownWhen` or `disabledIf` changes.

- **G1.** General's Defaults tooltip reads *Restore Master controls, All elements and the Skin tab on
  this profile to their addon defaults. Minimap button is not changed.* (options-ui-§13). The old
  key is dropped.
- **P1.** Size and position's middle subsection, on all three feature pages, is *Position*, not
  *Placement* (options-ui-§16, XC-18). One edit in `ElementRows.Position`.
- **S1 (amendment 1).** Every pixel label carries "(px)": *Width (px)*, *Height (px)*, *X offset
  (px)*, *Y offset (px)*, *Spacing (px)* on Size and position, and *X offset (px)* / *Y offset (px)*
  on Target and Pet → Marker, with no "Marker" prefix (options-ui-§21 *Units*). Tooltips keep "in
  pixels".
- **S2 (amendment 2).** "Needs <parent>." tooltip tails: *Icon side* (Needs Show spell icon.),
  *Target health refresh (seconds)* (Needs Update health.), and the three Marker dependents (Needs
  Show raid marker.). *Icon side* gets no `disabledIf`.
- **S3 (amendment 2).** *Master alpha* → *Master opacity* in `docs/settings-panel.md` (:14, :32) and
  the `settings/General.lua:8` comment.

## Owner's answers (APPROVAL.md)

- Decision: approve-amended. D1 yes; D2 keep *Show shield* on Icon (T3); D3 fold S1, S2, S3; leave
  S4, S5, S6 out.
- G1's text kept word for word. It names only tabs and *Minimap button*, none of which was renamed.

## Claude's calls

- Locale keys swapped in place, which is the file's own key order. The two Marker tooltip keys that
  shared one line are now one per line.
- `docs/settings-panel.md`'s Size and position note said the switched blocks were *dimmed*. They are
  hidden by `shownWhen` (LibKa0s v1.45.0 on), so the note and the two block rows now say so. Doc
  drift, fixed in passing.
- `docs/data-flow.md:84` also said *Master alpha*; it now says *Master opacity*, as S3 does elsewhere.
- Smoke: step text updated in PANEL-2 (Master opacity), PANEL-6 (Position, the px labels), PANEL-8,
  PANEL-9, CAST-7 and UNIT-8 (px labels); their sign-offs stand, as the proposal rules for PANEL-6.
  A new PANEL-12 covers the words this rework changed, Result owed.
- G1 is pinned by building the General page with `CreatePanel` intercepted, so the case checks the
  tooltip the page actually passes, not only the locale string.

## Side findings left alone

- S4: *Match party frame width* dimmed, not hidden, under ruling D-4, unrecorded against
  options-ui-§22. Needs an owner re-ruling.
- S5: options-ui-§4's five-page threshold. Standard gap, filed in Phase 2a.
- S6: *Width* / *Height* tooltips say "before Master scale", not the exact multiplier tail. Waits on
  the standard.
- The *Frame strata* Layer-versus-one-row-merge question (T4). Standard gap, filed in Phase 2a.
- `modules/RangeFade.lua:8` still says "the Master alpha" in a comment. Out of scope (code comment
  not named by S3); left for sync-docs.

## Ledger

| Step | What | Status | Commit |
|---|---|---|---|
| 1 | Plan (this file) | done | Phase 2b commit |
| 2 | Rows: P1 subgroup rename in `settings/ElementRows.lua` | done | Phase 2b commit |
| 3 | Hooks | n/a (no hook moves) | |
| 4 | Duplicates | n/a (none) | |
| 5 | Words: G1, S1, S2, S3; old keys dropped; leftover grep clean | done | Phase 2b commit |
| 6 | Tests: `test_optionssetup.lua` updated; three new layout cases plus Needs tails; inventory and badge 704 | done | Phase 2b commit |
| 7 | Docs: settings-panel, data-flow, smoke-tests, settings-file comments | done | Phase 2b commit |
| 8 | Gate: luacheck 0/0; Retail 704 passed, 0 failed, 1 skipped; Forever the same | done | Phase 2b commit |
| 9 | Finish: report | done | |
