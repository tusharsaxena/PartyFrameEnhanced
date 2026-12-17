# Automated test results

<!-- Regenerated whole by tests/_kit/run-automated-tests.sh on every run. -->
<!-- This file is OVERWRITTEN IN PLACE — the git history of this one path is the trend line. -->
<!-- Everything here is generated EXCEPT the watch list's Disposition column. -->

One row per run. The frozen evidence for each is in the dated folder beside this file;
the analysis of a given run is its `ANALYSIS.md`.

**`lint` and `tests` gate the run and gate the commit** (`testing-§4`).
**`perf` and `complexity` never fail a run and never block a commit** — they are recorded,
read and compared, not thresholded (`performance-§9`, `performance-§10`).

**The tag is gated on all four suites at `pass`, plus zero functions above CCN 15**
(`automated-tests-§3`, *The release gate*), evaluated by `/dev-copilot:bump-version` from the
`manifest.json` the release run writes — not by this script, whose exit code is unchanged.

A `skip` is a suite that did not run at all. It is never a pass, and at the release gate it is
**NOT EVALUATED** rather than passed: install the tool and re-run. A `—` is a suite that was
not selected, which is a different fact again.

The **Tests** cell reads `passed/skipped/total`.

**Commit** is the short sha the run measured and **Tree** is whether that tree was clean at the
time. Both are read from git by the runner; neither is ever typed. A **dirty** row measured bytes
that no sha can bring back, so it is kept as an experiment honestly labeled rather than dropped —
and a release record is refused outright on a dirty tree, so no release row can be one.

A row reading `unknown` in both cells was recorded before the runner emitted them. That is what
the record holds about those runs — it is not `clean`, and it is not reconstructed from git
archaeology, for the same reason a skip is never a pass (`automated-tests-§4`).

| Run | Commit | Tree | Version | Lint w/e | Files | Tests | Perf | NLOC | Funcs | Avg NLOC | Avg CCN | Max CCN | CCN warn | Verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [`20261217-224021`](20261217-224021/) | `c206366` | clean | 2.0.0 → 2.1.0 | 0/0 | 100 | 787/1/788 | pass | 19200 | 2684 | 6.6 | 2.1 | 15 | 0 | **green** |
| [`20261210-233859`](20261210-233859/) | `edb0b11` | clean | 1.2.0 → 2.0.0 | 0/0 | 94 | 721/1/722 | pass | 17034 | 2410 | 6.5 | 2.1 | 14 | 0 | **green** |
| [`20261209-183515`](20261209-183515/) | `13551ac` | clean | 1.2.0 | 0/0 | 94 | 720/1/721 | pass | 17017 | 2409 | 6.5 | 2.1 | 14 | 0 | **green** |
| [`20261104-042115`](20261104-042115/) | `a9b2e43` | clean | 1.2.0 | 0/0 | 92 | 647/1/648 | pass | 15614 | 2188 | 6.5 | 2.1 | 14 | 0 | **green** |
| [`20261101-210026`](20261101-210026/) | `a376cf8` | clean | 1.2.0 | 0/0 | 91 | 633/1/634 | pass | 15219 | 2133 | 6.5 | 2.1 | 14 | 0 | **green** |
| [`20261101-202024`](20261101-202024/) | `ab05a0c` | clean | 1.2.0 | 0/0 | 91 | 633/1/634 | pass | 15217 | 2132 | 6.5 | 2.1 | 14 | 0 | **green** |
| [`20261101-143700`](20261101-143700/) | `aa832f0` | clean | 1.2.0 | 0/0 | 91 | 593/1/594 | pass | 14964 | 2074 | 6.5 | 2.1 | 15 | 0 | **green** |
| [`20261101-025420`](20261101-025420/) | `b1b2c4a` | clean | 1.2.0 | 0/0 | 90 | 566/1/567 | pass | 14292 | 1998 | 6.4 | 2.1 | 15 | 0 | **green** |
| [`20261101-001136`](20261101-001136/) | `b75dc68` | clean | 1.2.0 | 0/0 | 90 | 565/1/566 | pass | 14279 | 1997 | 6.4 | 2.1 | 15 | 0 | **green** |
| [`20261031-211517`](20261031-211517/) | `f942fe1` | clean | 1.2.0 | 0/0 | 90 | 565/1/566 | pass | 14279 | 1997 | 6.4 | 2.1 | 15 | 0 | **green** |
| [`20261031-202100`](20261031-202100/) | `531f3bc` | clean | 1.2.0 | 0/0 | 90 | 565/1/566 | pass | 14275 | 1996 | 6.4 | 2.1 | 15 | 0 | **green** |
| [`20261009-191745`](20261009-191745/) | `5ef0164` | clean | 1.1.0 → 1.2.0 | 0/0 | 79 | 463/1/464 | pass | 11581 | 1639 | 6.4 | 2.1 | 14 | 0 | **green** |
| [`20260927-030324`](20260927-030324/) | `692cec2` | clean | 1.0.1 → 1.1.0 | 0/0 | 75 | 383/0/383 | pass | 9976 | 1318 | 6.3 | 2.1 | 14 | 0 | **green** |
| [`20260926-193107`](20260926-193107/) | `09cc55e` | clean | 1.0.1 | 0/0 | 75 | 383/0/383 | pass | 9976 | 1318 | 6.3 | 2.1 | 14 | 0 | **green** |
| [`20260926-160553`](20260926-160553/) | `8250bd2` | clean | 1.0.1 | 0/0 | 75 | 383/0/383 | pass | 9976 | 1318 | 6.3 | 2.1 | 14 | 0 | **green** |
| [`20260924-110428`](20260924-110428/) | `c888121` | clean | 1.0.1 | 0/0 | 72 | 342/0/342 | pass | 9154 | 1192 | 6.3 | 2.2 | 14 | 0 | **green** |
| [`20260918-121606`](20260918-121606/) | unknown | unknown | 1.0.0 → 1.0.1 | 0/0 | 70 | 227/0/227 | pass | 7378 | 942 | 6.3 | 2.2 | 14 | 0 | **green** |
| [`20260918-111950`](20260918-111950/) | unknown | unknown | 0.1.0 → 1.0.0 | 0/0 | 70 | 227/0/227 | pass | 7357 | 940 | 6.3 | 2.2 | 15 | 0 | **green** |
| [`20260918-110125`](20260918-110125/) | unknown | unknown | 0.1.0 | 0/0 | 70 | 227/0/227 | pass | 7357 | 940 | 6.3 | 2.2 | 15 | 0 | **green** |
| [`20260918-105401`](20260918-105401/) | unknown | unknown | 0.1.0 | 0/0 | 70 | 226/0/226 | pass | 7322 | 936 | 6.2 | 2.2 | 16 | 1 | **green** |
| [`20260916-184541`](20260916-184541/) | unknown | unknown | 0.1.0 | 0/0 | 68 | 212/0/212 | pass | 6868 | 880 | 6.1 | 2.2 | 15 | 0 | **green** |
| [`20260916-094218`](20260916-094218/) | unknown | unknown | 0.1.0 | 0/0 | 66 | 185/0/185 | pass | 6452 | 824 | 6.1 | 2.3 | 15 | 0 | **green** |
| [`20260915-154839`](20260915-154839/) | unknown | unknown | 0.1.0 → 0.1.0 | 0/0 | 61 | 136/0/136 | pass | 5242 | 678 | 5.8 | 2.3 | 15 | 0 | **green** |
| [`20260915-150853`](20260915-150853/) | unknown | unknown | 0.1.0 → 0.1.0 | 0/0 | 59 | 129/0/129 | pass | 4995 | 664 | 5.7 | 2.3 | 15 | 0 | **green** |
| [`20260915-141340`](20260915-141340/) | unknown | unknown | 0.1.0 | 0/0 | 39 | 66/0/66 | pass | 1828 | 288 | 4.3 | 2.0 | 15 | 0 | **green** |

## Test suite

**788 cases** — 787 passed, 0 failed, 1 skipped. The generated inventory
[`20261217-224021/test-cases.md`](20261217-224021/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Moved **722 → 788** since the previous run.

**1 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 100 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 5 path(s) from it — `libs/`, `docs/audits/`, `docs/reviews/`, `_dev/`, `tests/_kit/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**13 scenarios** from `tests/perf.lua`; the measurements are in
[`20261217-224021/perf.json`](20261217-224021/perf.json).

| `scenario` | `iters` | `ms/iter` | `api/iter` | `bytes/iter` |
|---|---|---|---|---|
| `resolveUnchanged` | 1000 | 0.01125 | 0.0 | 0.0 |
| `anchorUnchanged` | 1000 | 0.00541 | 0.0 | 0.0 |
| `followSyncUnchanged` | 1000 | 0.00275 | 0.0 | 0.0 |
| `castStartStop` | 1000 | 0.05972 | 55.0 | 0.6 |
| `castTick` | 1000 | 0.00586 | 10.0 | 0.0 |
| `targetTickUnchanged` | 1000 | 0.00630 | 0.0 | 0.1 |
| `targetTickMoving` | 1000 | 0.01050 | 15.0 | 0.0 |
| `settingsDrag` | 200 | 0.23167 | 25.0 | 1885.8 |
| `probeOverheadOff` | 1000 | 0.01504 | 11.0 | 0.6 |
| `probeOverheadOn` | 1000 | 0.01542 | 11.0 | 1.2 |
| `restackUnchanged` | 1000 | 0.13609 | 0.0 | 0.1 |
| `ownTickUnchanged` | 1000 | 0.00498 | 0.0 | 0.0 |
| `ownTickMoving` | 1000 | 0.00901 | 0.0 | 0.0 |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20261217-224021`](20261217-224021/) — **this run's measurement, not its diff.** Max CCN **15** across 2684
functions, **0** of them warned on; 0 file(s) in the 1000–1500 band and 0 over the 1500 cap
(`layout-§1`).

Every row below is generated from this run's own `lizard` output. **The `Disposition` column is
the one authored cell in this file** (`automated-tests-§4`, *the one boundary*): it is carried
forward verbatim while its entry is unchanged, and left **blank** when the entry is new — a blank
cell is this file saying something crossed and nobody has ruled on it yet.

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|

None.

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

