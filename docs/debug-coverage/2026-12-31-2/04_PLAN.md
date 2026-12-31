# Party Frame Enhanced: debug coverage, plan (2026-12-31, second check)

Status: closed

On 2026-12-31 the owner answered both rows "yes, as recommended". Both are built. The answers are in
`docs/pre-release-checklist/attempt.json`, under the same ids. Each test was seen failing first.

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-1 | `DEBUG:missing:modules/CastBars.lua:readStages` | yes, 2026-12-31 | `tests/test_debug_reasons.lua` | DIAG-28, owed | b31f4d7 |
| DC-2 | `DEBUG:missing:modules/SecureFollow.lua:unwrapFrame` | yes, 2026-12-31 | `tests/test_debug_reasons.lua` | DIAG-28, owed | b31f4d7 |

DC-1's "not given" line also covers an empty table and an answer of another shape, which leave the bar without marks in the
same way.

## The counts, before and after

The same script and the same session, on both clients, from the suite's fakes. Neither new line belongs to a normal session.

| | Before | After |
|---|---|---|
| Lines in a normal session | 239 | 239 |
| Lines in a steady state of 100 passes (nine paths) | 2 | 2 |
| Lines in the diagnostics report, running | 82 | 82 |
| Lines with logging off | 0 | 0 |

The check made after this work is [2026-12-31-3](../2026-12-31-3/03_FIX_LIST.md).
