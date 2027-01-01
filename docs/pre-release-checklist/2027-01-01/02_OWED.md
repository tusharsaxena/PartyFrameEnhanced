# PartyFrameEnhanced: owed before the release, 2027-01-01

## A command

- B4: the commit gate at HEAD, as CLAUDE.md writes it (the suite on Retail and on WoW Forever, serial and with jobs, and luacheck), then this
  checklist again: `/dev-copilot:wow-pre-release PartyFrameEnhanced`. The release battery still holds and need not be run again.
- W3, if wanted: `/dev-copilot:wow-screenshot-showcase`.

## The owner, in game

Nothing that blocks. Not blocking (W1), 18 older checks in docs/smoke-tests.md that are still open:

- Blank again because this release changed what they check: PANEL-3 :139, PANEL-8 :166, PANEL-9 :180, PANEL-10 :191, PANEL-12 :203,
  PREV-10 :429, PREV-11 :440, CAST-14 :557, UNIT-10 :603, FOREVER-17 :1555, FOREVER-25 :1602.
- Open since before the tag: PANEL-11 :197, PREV-4 :401, INSTALL-4 :64, and SKIN-36 :1332 (failed 2026-11-02, re-opened as R3-L3).
- Retired by their titles but with no Result line: UNIT-13 :629, UNIT-14 :631, UNIT-15 :632.

## The owner, a decision

- Confirm the version, 2.3.0.
- Retail 120107 and Forever 16001 were read by the run. Nothing to do unless one looks wrong.
- Warnings to read: 18 older smoke checks (W1), 3 enhancement issues (W2), screenshots older than the settings pages (W3).

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply`, then `/dev-copilot:wow-release-checklist after-bump`.
- docs/testing.md:161 and docs/automated-tests/README.md:13 show `--release 2.2.0` as their example, and docs/scope.md:53 says "none ships in
  v2.2.0". All three go out of date with the bump.
