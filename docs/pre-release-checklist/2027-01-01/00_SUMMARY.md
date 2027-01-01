# PartyFrameEnhanced: release checklist, 2027-01-01

- Moment: `check`. Standard v2.154.0, read from a clean checkout at the remote's master.
- HEAD: ac488d7 on feat/2026-12-30-pre-release, not pushed.
- Last tag: 2.2.0-release (2026-12-26), 73 commits since.

Verdict: blocked by B4 alone, because the commit gate was not run at this HEAD (this run was told to run no suite). The battery itself
still holds. No question is open.

Proposed version: 2.3.0 (minor); the owner confirms it.

Next: run the commit gate at HEAD and this checklist again, `/dev-copilot:wow-pre-release PartyFrameEnhanced` (releasing-§4 step 1).

Blockers: 13 passed, 1 blocking and waived (B11), 2 owed, 1 n/a, 1 not evaluated (B4). Warnings raised: 3.
