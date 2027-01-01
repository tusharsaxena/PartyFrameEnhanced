# Party Frame Enhanced: debug coverage, fix list (2026-12-31, third check)

Nothing to fix.

The two rows of [2026-12-31-2](../2026-12-31-2/03_FIX_LIST.md) are built, and the other code changed since then opens no new
gap.

## For LibKa0s

Nothing new. `DEBUG:missing:LibKa0s/Schema.lua:logWrite`, from 2026-12-30, still reads the same in the vendored v1.152.0
(`libs/LibKa0s/Schema.lua:481`). It is reported as LibKa0s#186, open.

## Side findings

- The suite's fake database still does not call the profile-deleted callback, so `/pfe profile delete` leaves no line in the
  measuring run although it does in the game.
