# 02 Candidates

Sources (Step 5): `git -C ../LibKa0s log --oneline v1.130.0..v1.130.1`, the tag's `CHANGELOG.md` block v1.130.1 (lines 13 to 29), and the testkit page `docs/api/testkit/version-74-docs.md`. No major moved a minor in this range (`01_DELTA.md` 3c), so there is no `docs/api/<Major>/` page to diff and no `Since` marker to read.

## Class A: delivered on the copy, not offered

- **Kit revision 74 (KC-AT-1), CHANGELOG `:19-23`.** The automated-test runner counts and tables perf scenario rows wider than five columns. This addon's `tests/perf.lua:371` prints five columns, and a five-column table renders byte for byte as before, so its next automated-tests bundle records the same Perf section it would have under revision 73. Nothing to adopt.

## Class B: host change required

None. The release adds no public surface: the testkit page says no public member moves (`version-74-docs.md:19-21`), and no library file changed.

## Class C: whole-module adoption

None new. No major was added in this range, so the unadopted-module picture is the v1.130.0 bundle's.
