# PartyFrameEnhanced: owed before the release, 2026-12-26

## A command

- B13: docs/automated-tests/README.md:13 still reads `--release 2.1.1` (its twin, docs/testing.md:159, reads 2.2.0). Run `/dev-copilot:sync-docs` (or roll the one line to 2.2.0), commit on master, then re-run `/dev-copilot:wow-pre-release-check PartyFrameEnhanced interface=120107 commit`.

## The owner, a decision

- W1: 7 older open smoke checks: INSTALL-4 :64 (no Result line), PANEL-11 :194 (blank), PREV-4 :389 (blank), UNIT-13 :596, UNIT-14 :598, UNIT-15 :599 (retired on the id line, no `Result: retired` line), SKIN-36 :1230 (failed 2026-11-02).
- W2: 3 open enhancements (#11, #9, #2); no medium or low bugs.
- W3 (optional): `/dev-copilot:wow-screenshot-showcase`: screenshots date from 2026-12-13; 947ec30 changed the cast bar icon crop.

## On the owner's ask (releasing-§4 steps 7 to 9), once B13 is clear

- Push the record commit to master.
- Create the `2.2.0-release` tag on master's head, then push it.
