# Party Frame Enhanced: debug coverage, fix list (2026-12-31)

Nothing to fix.

The seventeen rows of [2026-12-30](../2026-12-30/03_FIX_LIST.md) are built, and the code added since then opens no new gap.

## For LibKa0s

Nothing new. `DEBUG:missing:LibKa0s/Schema.lua:logWrite`, from the last bundle, still reads the same in the vendored v1.151.1;
the owner's answer was to report it.

## Side findings

- The suite's fake database still does not call the profile-deleted callback, so `/pfe profile delete` leaves no line in the
  measuring run although it does in the game.
