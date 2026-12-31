# PartyFrameEnhanced: owed before the release, 2027-01-01

## The owner, in game

- **REL-LOAD-1** (B7), docs/smoke-tests.md:1918. Retail and WoW Forever: log in, `/reload`, no Lua error. The recorded passes are of 2026-12-25,
  before the last tag.
- The 15 rows of B8, all in docs/smoke-tests.md, all blank and all new or changed since 2.2.0:
  - **PANEL-21** :281, every tooltip says its default
  - **PREV-14** :470, a stack's settings gear and right-click; Retail, then WoW Forever
  - **CAST-15** :564, how long an ended cast stays up
  - **UNIT-19** :652, the raid marker's own size
  - **LAYER-5** :755, the Frame strata tooltip ends with its default; both clients
  - **WIN-13** :821, Tool window scale names this addon's windows; both clients
  - **DIAG-22** :1078, why a target or pet frame is not shown
  - **DIAG-23** :1085, what the console says of cast bars
  - **DIAG-24** :1091, why no party frames were found, and what login held
  - **DIAG-25** :1099, an act that did nothing says why
  - **DIAG-26** :1104, out-of-range fade in the console and the report
  - **DIAG-27** :1110, a skin picker held for combat
  - **DIAG-28** :1114, missing stage marks and a wrap that stays; Retail, with an Evoker in the party
  - **FOREVER-19** :1570, no empowered-cast settings on WoW Forever
  - **FOREVER-30** :1624, PANEL-21, CAST-15 and UNIT-19 again on WoW Forever
- **A performance capture** (B11) for the cast bars' `OnUpdate` and cast-event handlers, modules/CastBars.lua:401-473 and :486. Take it in a
  party whose members are casting: the last capture was made solo, where this addon does nothing, and measured none of it. Record it with
  `/dev-copilot:wow-perf-analysis`. You may waive this one instead; see below.
- Not blocking (W1), but blank again because this release changed what they check: PANEL-3 :139, PANEL-8 :166, PANEL-9 :180, PANEL-10 :191,
  PANEL-12 :203, PREV-10 :429, PREV-11 :440, CAST-14 :557, UNIT-10 :603, FOREVER-17 :1555, FOREVER-25 :1602.

## The owner, a decision

- `DOCS:tests/perf.lua:settingsDrag bytes` (tests/perf.lua:367 against docs/performance.md:93): should the comment that gives
  `settingsDrag` as 925.9 bytes be brought up to date, or left for this release? *Recommended:* Leave it. It is a comment in a test file on a
  figure nothing asserts, docs/performance.md already has the measured 1885.8, and any edit under tests/ means running the release battery again.
- B11: capture it, or waive it with your reason. The change is two lengths read from the settings and one flag check.
- Confirm the version, 2.3.0.
- Retail 120107 and Forever 16001 were read by the run. Nothing to do unless one looks wrong.
- Warnings to read: 18 older smoke checks (W1), 3 enhancement issues (W2), screenshots older than the settings pages (W3).

## A command

- `/dev-copilot:wow-pre-release PartyFrameEnhanced`, after the rows and the answer above. With *leave* on the question no file changes, so the
  battery still holds.
- W3, if wanted: `/dev-copilot:wow-screenshot-showcase`.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply`, then `/dev-copilot:wow-release-checklist after-bump`.
- docs/testing.md:161 and docs/automated-tests/README.md:13 show `--release 2.2.0` as their example, and docs/scope.md:53 says "none ships in
  v2.2.0". All three go out of date with the bump.
