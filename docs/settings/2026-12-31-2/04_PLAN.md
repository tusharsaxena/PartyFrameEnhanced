Status: closed
Lenses: coverage, layout, words

# Settings review 2026-12-31, second pass: plan

## Rulings

- **D-1:** fix, as recommended (2026-12-31). Saved as `SETTINGS:words:General/All elements`.

## Final layout

As the panel draws. D-1 moves no row.

## Claude's calls

- The default goes after the library's strata sentences, not between them, because those sentences say what the choices do.
- The reviewed-tooltips case that already read this row now pins that the default is its last sentence. A new case would
  have repeated it, so the case count does not move.

## Ledger

| Decision | Finding | Ruling | Files | Test | Smoke row | Status | Commit |
|---|---|---|---|---|---|---|---|
| D-1 | SR-1 | fix | `settings/General.lua` | `tests/test_settings_layout.lua`, the reviewed tooltips | LAYER-5 | built | `SETTINGS SR-1` |
