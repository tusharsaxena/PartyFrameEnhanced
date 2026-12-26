# PartyFrameEnhanced: owed before the release, 2026-12-26

## The owner, a decision

- Confirm the version: 2.1.1 proposed (patch). See 03_VERSION.md.
- W1: 7 older open smoke checks: INSTALL-4 :64 (no Result line), PANEL-11 :194 (blank), PREV-4 :389 (blank), UNIT-13 :596, UNIT-14 :598, UNIT-15 :599 (retired on the id line, no `Result: retired` line), SKIN-36 :1230 (failed 2026-11-02).
- W2: 3 open enhancements (#11, #9, #2); no medium or low bugs.
- W3 (optional): `/dev-copilot:wow-screenshot-showcase`: screenshots date from 2026-12-13; 947ec30 changed the cast bar icon crop.

## The bump

- B4 (battery), B12 (version everywhere), B15 (test and sim re-look): `/dev-copilot:bump-version 2.1.1`.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply`, once the bump commit is on master and pushed (releasing-§4), then a re-run of this check.
