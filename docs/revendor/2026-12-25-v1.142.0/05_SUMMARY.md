# Summary: LibKa0s v1.141.0 -> v1.142.0

- **Tag:** v1.141.0 -> v1.142.0 (pushed tag, commit `5c3c73b7`), base from the CLAUDE.md provenance
  line (a provenance-only roll at v1.141.0, payload matched); kit revision 81 unchanged. Toast 5 -> 6,
  Feed 5 -> 6, FeedModel 9 -> 10, FeedInput 3 -> 4, Callout 8 -> 9, CalloutSettings 7 -> 8,
  WaypointArrow 5 -> 6, WaypointArrowSettings 3 -> 4. No cross-major skew, no span bundle, no base
  correction.
- **Declarations:** `LibKa0s icons:` and `LibKa0s forever: no.` kept. The prune removed what the copy
  brought back (5826 undeclared icon files, 362 sound files, the 8 Forever files incl.
  `LibKa0sForever.xml`). No TOC change, no README credit change (same icon sets ship), no dead stub
  mirror.
- **Delivered free (class A):** nothing visible; the moved majors are not consumed.
- **Blockers:** none (3g).
- **Adopted / declined:** none. Deferred to the next settings coverage pass: the call-out, waypoint
  arrow, toast and feed settings (`02_CANDIDATES.md`). No issue filed.
- **Gate:** `ka0s-bounded lua tests/run.lua` 807 passed, 0 failed, 1 skipped (808) on the default
  client and on `KA0S_KIT_CLIENT=forever`; `ka0s-bounded luacheck .` 0 warnings / 0 errors in 101
  files; `ka0s-bounded lua tests/perf.lua` exit 0, 55 checks, 0 over. No authored Lua changed, so the
  1500-line cap and the README test badge are unaffected.
