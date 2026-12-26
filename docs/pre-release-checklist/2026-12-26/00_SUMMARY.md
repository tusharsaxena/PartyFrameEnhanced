# PartyFrameEnhanced: pre-release check, 2026-12-26

- Standard: v2.142.0
- HEAD: d75234a on master (the re-version commit "Release 2.2.0", pushed)
- Last tag: 2.1.0-release (2026-12-17), 51 commits since
- Run as releasing-§4 step 7 (re-run after the 2.2.0 re-version, the push and the second CurseForge sync), `interface=120107` (owner-confirmed), with `commit`

Verdict: blocked by B13

Proposed version: 2.2.0 (minor), ruled by the owner for every addon ("make them a minor version increase - so they should all be on 2.2.0 now") and written by d75234a; the owner confirms it. See 03_VERSION.md

Next: `/dev-copilot:sync-docs` to roll docs/automated-tests/README.md:13 (`--release 2.1.1`) to 2.2.0, commit it on master, then re-run this check; then the push and the `2.2.0-release` tag on the owner's ask (releasing-§4 steps 7 to 9).

Blockers: 13 passed / 1 blocking (B13) / 0 owed / 2 n/a (B10, B11) / 0 not evaluated. Warnings raised: 3 (W1, W2, W3).
