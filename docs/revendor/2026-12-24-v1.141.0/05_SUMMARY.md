# Summary: LibKa0s v1.140.1 -> v1.141.0

- **Tag:** v1.140.1 -> v1.141.0 (pushed tag, commit `93ce128f`), base from the CLAUDE.md provenance
  line; kit revision 81 unchanged. ForeverDB 10 -> 11 and the new ForeverDBSpots 1, both
  Forever-only and pruned here. No cross-major skew, no span bundle, no base correction.
- **Declarations:** `LibKa0s icons:` and `LibKa0s forever: no.` kept. The prune removed what the
  copy brought back (the undeclared icons, 362 sound files, and the 8 Forever files incl.
  `ForeverDBSpots.lua` and `LibKa0sForever.xml`), leaving `libs/` and `tests/_kit/` byte-identical
  to v1.140.1's. No TOC change, no README credit change, no dead stub mirror.
- **Delivered free (class A):** nothing; the release touches only Forever-only files.
- **Blockers:** none (3g).
- **Adopted / declined:** none; deferred: none; no issue filed.
- **Gate:** `ka0s-bounded lua tests/run.lua` 807 passed, 0 failed, 1 skipped (808) on the default
  client and on `KA0S_KIT_CLIENT=forever`, and the same with `--jobs auto` (16 shards) on both;
  `ka0s-bounded luacheck .` 0 warnings / 0 errors in 101 files; `lua tests/perf.lua` 55 checks, 0 over;
  `docs/test-cases.md` in sync; no authored Lua changed, so the 1500-line cap and the README test badge
  are unaffected.
