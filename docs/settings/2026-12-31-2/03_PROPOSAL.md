# Settings review 2026-12-31, second pass: proposal

## The target panel

The panel as it draws today. No row is added or moved. One tooltip changes, on General > All elements > Party frames:

> **Frame strata.** Which layer the cast bars, target frames and pet frames draw on. Match party frames puts them on your
> party frames' layer, just above them, so windows that cover your party frames cover these too. Pick a higher layer if
> something hides them. The layer this frame draws in. Background and Low draw under most of the interface, Medium is the
> default for displays, and High draws over other windows, in the same layer as the game's Settings window. Dialog and
> above also cover confirmation dialogs, this addon's debug console and the Settings window, so a frame placed there can
> hide them. Default: Match party frames.

## Decisions

### D-1. Move the default of *Frame strata* to the end of its tooltip

- **Id:** `SETTINGS:words:General/All elements`
- **Finding:** SR-1.
- **Options:** fix (recommended), or keep as it is.
- **Consequences:** the same words in another order. No label, stored value, path or migration. The build marks the
  library's strata sentences as part of what the row changes instead of as its tail (`settings/General.lua:214`). One new
  test case pins the order, and one smoke row covers the hover.

## The standards check

| Rule | Result |
|---|---|
| options-ui-§25, §27 (coverage, the register) | met |
| options-ui-§36 (no save box on a settings page) | met: no page draws a text box |
| options-ui-§7, §13, §34 (headings, tabs, density) | met |
| options-ui-§21, §33, §35 (words) | met |
| options-ui-§32 (a complete row) | met by every row but one, SR-1 |
| frame-layering-§1 (the strata tooltip) | met, and still met after D-1: the library's text stays whole and only a sentence of this row's own comes before it |
| every other rule the earlier checks list | met, unchanged |

## Trade-offs

None to weigh.

## Mockups

None: no tab gains or loses a row.

## Fixed-by-design draft

None: the 13 rows in `docs/settings-panel.md` cover everything that has no control.
