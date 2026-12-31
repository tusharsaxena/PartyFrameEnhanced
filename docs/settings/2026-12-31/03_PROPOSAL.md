# Settings review 2026-12-31: proposal

## The target panel

The panel as it draws today. No row is added, moved or worded again.

## Decisions

None. Nothing here needs the owner's ruling.

## The standards check

| Rule | Result |
|---|---|
| options-ui-§25, §27 (coverage, the register) | met: every element has a control or a register row |
| options-ui-§26, §28, §29 (new settings) | met: each default draws what was drawn before, and the two cast times are cached at each restyle. Six offline ceilings moved, recorded in `docs/ARCHITECTURE.md`, *Documented deviations* |
| clients-§4 (one client's features) | met: the two empowered-cast settings are absent on WoW Forever |
| options-ui-§7, §13, §34 (headings, tabs, density) | met |
| options-ui-§21, §32, §33, §35 (words) | met |
| options-ui-§17, §22 (dimmed rows, swatches) | met: the three reaction colors dim only while nothing reads them |
| every other rule the 2026-12-30 check lists | met, unchanged |

## Trade-offs

None to weigh.

## Mockups

None: no tab gains or loses a row.

## Fixed-by-design draft

None: the 13 rows in `docs/settings-panel.md` cover everything that has no control.
