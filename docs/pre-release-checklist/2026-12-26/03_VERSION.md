# PartyFrameEnhanced: version proposal, 2026-12-26

Base: 2.1.0 (TOC `## Version:` at 2.1.0-release). Version: **2.2.0 (minor)**.

**The owner ruled 2.2.0 for every addon** (2026-12-26, after the first bumps were pushed and synced: "for all
of the addons, make them a minor version increase - so they should all be on 2.2.0 now";
Ka0sAddonsCommonTasks/docs/2026-12-26-RELEASE/00_PLAN.md, *Later rulings*). The re-version commit d75234a
"Release 2.2.0" wrote it over the first bump's 2.1.1 (36393cc), with a fresh `--release 2.2.0` battery. No
`2.1.1-release` tag was ever created.

releasing-§3's own reading differs. The helper proposes minor (2.2.0) from two commits, but the diffs read
patch, which is what the first bump took:

- 5fb1798 "README: Usage in feature sub-sections": README.md only, a restructure of existing text. No new player surface: none.
- b574d4d "X-1: kept tabs on General and the three feature pages": settings/General.lua and settings/ElementRows.lua render with `keep = true`, so a tab body is kept between clicks. A speed-up, no new setting, row or verb: patch.

No defaults, locales or slash verbs changed since the tag. `proposal.flags`: none. The owner's ruling, not
the commit reading, sets 2.2.0.

| Commit | Level | Reason |
|---|---|---|
| 8ca50a3 REL: doc drift (B13): the release-run example names 2.2.0 | none | docs only (docs/automated-tests/README.md:13) |
| f35741f REL: pre-release record after the bump and the CurseForge sync | none | record only |
| d75234a Release 2.2.0 | none | the re-version to the owner's 2.2.0 |
| 52f26f5 REL: pre-release record after the bump and the CurseForge sync | none | record only |
| 36393cc Release 2.1.1 | none | the first bump |
| 5fb1798 README: Usage in feature sub-sections | none (helper: minor) | README restructure, no new surface |
| 9def6e7 SD-FIN-10: README review | patch | wording |
| 8cc5f80, 098cf32, fcddc06, 151195e, 71f5543, 3e16c26, a91162a, 560362a, e495303, c427cf7, ffe7607, e450d47, 5c79f33, e055a08 | none | docs, tests or record only |
| f21a417, 984f96b, c316e5a, 3f13e1b, 91e59e3, 10b4feb, 99d44b4 | patch | LibKa0s re-vendors (v1.137.0 to v1.142.0) |
| 4792f7b SD-FU: sync docs (README test badge) | patch | wording |
| 59f66cd, dbb3d86 review fixes; 1d437b0 docs and smoke rows | patch | fixes |
| 69d9170 kept tab bodies survive a profile change | patch | fix |
| 947ec30 icon art cropped 0.08 through the library | patch | visual fix |
| c467c51 skin picker warm and font preload in idle time | patch | performance |
| b574d4d kept tabs | patch (helper: minor) | speed-up, no new control |
| 9f8707b lock refreshes panel values in place | patch | performance |
| ef8cd6f open timer on settings pages and preview | patch | debug timing |
| b6a2890 README config verb and How it works title | patch | wording |
| 3a47a4d, 8e0427a | none | quirks restamp, test/sim bundle |
