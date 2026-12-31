# Test and sim mode re-look, 2026-12-31, second pass: coverage

No row was added, removed or changed verdict, so the matrix is the one in
[2026-12-31](../2026-12-31/02_COVERAGE.md), with its marks and the rows it carries from the earlier bundles.

## Totals

| | Retail | Forever |
|---|---|---|
| Rows | 123 | 123 |
| `U` or `P` (the preview draws it) | 81 | 77 |
| `K` or `M` only (a case or a smoke row) | 20 | 16 |
| `—` (not covered) | 2 | 2 |
| `n/a` | 20 | 28 |

The two `—` rows, C19 and Y3, are one gap: solo and attached, only party1's placeholders show (TS-2).

## Event-driven features with no scenario step

None new. No simulator, for the reason in the [2026-12-09](../2026-12-09/02_COVERAGE.md) bundle: the target and pet
frames are secure buttons on real units, which a seam cannot make exist.

## Standards check, v2.154.0

`preview-mode` did not change between v2.153.1 and v2.154.0, and neither did the code it governs, so every verdict of
the last bundle stands.

| Rule | Verdict |
|---|---|
| preview-mode, test-mode bullet, *Exception* | compliant |
| preview-mode, *Sample characters*, rules 1 to 6 | compliant |
| preview-mode, *Kept current*: Coverage, Currency, Fidelity | compliant |
| preview-mode, *The in-game simulator* (MAY) | not applicable |
| standalone-windows, *Typed text is saved on Enter or Save* (new) | not applicable: no text box in a window of the addon's own |
