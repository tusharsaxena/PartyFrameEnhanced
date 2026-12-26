# PartyFrameEnhanced: pre-release check, 2026-12-26

- Standard: v2.142.0
- HEAD: 8ca50a3 on master ("REL: doc drift (B13): the release-run example names 2.2.0"), 2 commits ahead of origin/master (f35741f, the earlier record, and 8ca50a3), 0 behind
- Last tag: 2.1.0-release (2026-12-17), 53 commits since (41 without merges)
- Run as releasing-§4 step 7 (re-run after the B13 fix), `interface=120107` (owner-confirmed), with `commit`

Verdict: ready

Proposed version: 2.2.0 (minor), ruled by the owner for every addon ("make them a minor version increase - so they should all be on 2.2.0 now") and written by d75234a; the owner confirms it. See 03_VERSION.md

Next: on the owner's ask, push master (f35741f, 8ca50a3 and this record), then create and push the `2.2.0-release` tag on master's head (releasing-§4 steps 8 and 9).

Blockers: 14 passed / 0 blocking / 0 owed / 2 n/a (B10, B11) / 0 not evaluated. Warnings raised: 3 (W1, W2, W3).
