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
| [`20261226-134101`](20261226-134101/) | `52f26f5` | clean | 2.1.1 → 2.2.0 | 0/0 | 101 | 807/1/808 | pass (budgets 55/55) | 19855 | 2817 | 6.5 | 2.1 | 15 | 0 | **green** |
| [`20261226-111059`](20261226-111059/) | `5689d42` | clean | 2.1.0 → 2.1.1 | 0/0 | 101 | 807/1/808 | pass (budgets 55/55) | 19855 | 2817 | 6.5 | 2.1 | 15 | 0 | **green** |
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

**808 cases** — 807 passed, 0 failed, 1 skipped. The generated inventory
[`20261226-134101/test-cases.md`](20261226-134101/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Unchanged from the previous run at 808 cases.

**1 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 101 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 5 path(s) from it — `libs/`, `docs/audits/`, `docs/reviews/`, `_dev/`, `tests/_kit/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**13 scenarios** from `tests/perf.lua`; the measurements are in
[`20261226-134101/perf.json`](20261226-134101/perf.json).

| `scenario` | `iters` | `ms/iter` | `api/iter` | `bytes/iter` |
|---|---|---|---|---|
| `resolveUnchanged` | 1000 | 0.01503 | 0.0 | 0.0 |
| `anchorUnchanged` | 1000 | 0.00794 | 0.0 | 0.0 |
| `followSyncUnchanged` | 1000 | 0.00426 | 0.0 | 0.0 |
| `castStartStop` | 1000 | 0.09590 | 55.0 | 0.6 |
| `castTick` | 1000 | 0.00819 | 10.0 | 0.0 |
| `targetTickUnchanged` | 1000 | 0.00793 | 0.0 | 0.1 |
| `targetTickMoving` | 1000 | 0.01382 | 15.0 | 0.0 |
| `settingsDrag` | 200 | 0.27294 | 25.0 | 1885.8 |
| `probeOverheadOff` | 1000 | 0.01570 | 11.0 | 0.6 |
| `probeOverheadOn` | 1000 | 0.01906 | 11.0 | 1.2 |
| `restackUnchanged` | 1000 | 0.19490 | 0.0 | 0.1 |
| `ownTickUnchanged` | 1000 | 0.00963 | 0.0 | 0.0 |
| `ownTickMoving` | 1000 | 0.01269 | 0.0 | 0.0 |

**Frame budgets: 55 of 55 checks within budget** (`performance-§13`; the kit's
`perf_budget.lua`: ms against the budget times the machine factor, the other figures against
their ceilings).

| Check | Kind | Result | Figures |
|---|---|---|---|
| `debugConsoleFirstOpen` | open | ok | `ms=0.849/100 bytes=286460/292200 api=56/60 frames=17/18 widgets=0/0` |
| `debugConsoleReopen` | frame | ok | `ms=0.019/32 bytes=96/200 api=0/0 frames=0/0 widgets=0/0` |
| `perfPanelFirstOpen` | open | ok | `ms=0.761/100 bytes=296060/301800 api=63/67 frames=13/14 widgets=0/0` |
| `perfPanelReopen` | frame | ok | `ms=0.050/32 bytes=6720/6900 api=0/0 frames=0/0 widgets=0/0` |
| `skinPickerFirstOpen` | open | ok | `ms=4.416/100 bytes=579569/590900 api=490/507 frames=20/20 widgets=5/5` |
| `skinPickerReopen` | frame | ok | `ms=2.744/32 bytes=89070/90100 api=451/461 frames=0/0 widgets=5/6` |
| `aboutPageFirstOpen` | open | ok | `ms=0.631/100 bytes=237784/263100 api=3/4 frames=0/0 widgets=24/25` |
| `generalPageFirstOpen` | open | ok | `ms=0.971/100 bytes=452969/455100 api=11/12 frames=6/7 widgets=21/22` |
| `generalPageReshow` | repaint | ok | `ms=0.015/32 bytes=0/200 api=1/2 frames=0/0 widgets=0/0` |
| `generalTabAllelements` | transition | ok | `ms=1.036/32 bytes=309401/365500 api=4/5 frames=0/0 widgets=30/31` |
| `generalTabWindow` | transition | ok | `ms=0.500/32 bytes=91097/92500 api=4/5 frames=0/0 widgets=7/8` |
| `generalTabSkin` | transition | ok | `ms=1.693/32 bytes=492061/528800 api=4/5 frames=0/0 widgets=48/49` |
| `generalTabMastercontrols` | transition | ok | `ms=0.423/32 bytes=22152/22600 api=4/5 frames=0/0 widgets=0/0` |
| `generalTabSkinRevisit` | transition | ok | `ms=0.332/32 bytes=22851/23300 api=4/4 frames=0/0 widgets=0/0` |
| `castBarsPageFirstOpen` | open | ok | `ms=0.923/100 bytes=364325/371200 api=11/12 frames=6/7 widgets=9/10` |
| `castBarsPageReshow` | repaint | ok | `ms=0.015/32 bytes=0/200 api=1/2 frames=0/0 widgets=0/0` |
| `castBarsTabSizeandposition` | transition | ok | `ms=1.157/32 bytes=272463/349300 api=4/5 frames=0/0 widgets=25/26` |
| `castBarsTabBar` | transition | ok | `ms=1.476/32 bytes=580787/592000 api=20/21 frames=0/0 widgets=58/60` |
| `castBarsTabText` | transition | ok | `ms=0.987/32 bytes=332095/371300 api=8/9 frames=0/0 widgets=32/33` |
| `castBarsTabIcon` | transition | ok | `ms=0.434/32 bytes=107103/108900 api=4/5 frames=0/0 widgets=7/8` |
| `castBarsTabGeneral` | transition | ok | `ms=0.579/32 bytes=25770/26300 api=4/5 frames=0/0 widgets=0/0` |
| `castBarsTabBarRevisit` | transition | ok | `ms=0.513/32 bytes=29718/30300 api=18/18 frames=0/0 widgets=0/0` |
| `castBarsBannerUnit` | transition | ok | `ms=2.161/32 bytes=591342/755600 api=21/22 frames=0/0 widgets=60/62` |
| `castBarsBannerAll` | transition | ok | `ms=0.550/32 bytes=43572/44500 api=19/20 frames=0/0 widgets=1/1` |
| `targetFramesPageFirstOpen` | open | ok | `ms=0.719/100 bytes=363052/363900 api=11/12 frames=6/7 widgets=9/10` |
| `targetFramesPageReshow` | repaint | ok | `ms=0.017/32 bytes=0/200 api=1/2 frames=0/0 widgets=0/0` |
| `targetFramesTabSizeandposition` | transition | ok | `ms=0.767/32 bytes=308338/349300 api=4/5 frames=0/0 widgets=25/26` |
| `targetFramesTabBar` | transition | ok | `ms=1.150/32 bytes=542542/553000 api=20/21 frames=0/0 widgets=54/56` |
| `targetFramesTabText` | transition | ok | `ms=0.896/32 bytes=345282/351800 api=8/9 frames=0/0 widgets=33/34` |
| `targetFramesTabMarker` | transition | ok | `ms=0.583/32 bytes=126282/128400 api=4/5 frames=0/0 widgets=10/11` |
| `targetFramesTabGeneral` | transition | ok | `ms=0.723/32 bytes=25774/26300 api=4/5 frames=0/0 widgets=0/0` |
| `targetFramesTabBarRevisit` | transition | ok | `ms=1.160/32 bytes=29498/30100 api=18/18 frames=0/0 widgets=0/0` |
| `targetFramesBannerUnit` | transition | ok | `ms=1.566/32 bytes=553949/884500 api=21/22 frames=0/0 widgets=56/58` |
| `targetFramesBannerAll` | transition | ok | `ms=0.915/32 bytes=43348/44300 api=19/20 frames=0/0 widgets=1/1` |
| `petFramesPageFirstOpen` | open | ok | `ms=1.848/100 bytes=383267/390500 api=11/12 frames=6/7 widgets=9/10` |
| `petFramesPageReshow` | repaint | ok | `ms=0.019/32 bytes=0/200 api=1/2 frames=0/0 widgets=0/0` |
| `petFramesTabSizeandposition` | transition | ok | `ms=1.062/32 bytes=267106/272100 api=4/5 frames=0/0 widgets=25/26` |
| `petFramesTabBar` | transition | ok | `ms=1.191/32 bytes=429426/431400 api=20/21 frames=0/0 widgets=43/44` |
| `petFramesTabText` | transition | ok | `ms=0.928/32 bytes=302054/307700 api=8/9 frames=0/0 widgets=29/30` |
| `petFramesTabMarker` | transition | ok | `ms=0.522/32 bytes=126014/128200 api=4/5 frames=0/0 widgets=10/11` |
| `petFramesTabGeneral` | transition | ok | `ms=0.355/32 bytes=25515/26100 api=4/5 frames=0/0 widgets=0/0` |
| `petFramesTabBarRevisit` | transition | ok | `ms=0.489/32 bytes=27799/28400 api=18/18 frames=0/0 widgets=0/0` |
| `petFramesBannerUnit` | transition | ok | `ms=1.441/32 bytes=443962/612300 api=21/22 frames=0/0 widgets=45/46` |
| `petFramesBannerAll` | transition | ok | `ms=1.257/32 bytes=41140/42000 api=19/20 frames=0/0 widgets=1/1` |
| `reportDiagnostics` | frame | ok | `ms=6.423/32 bytes=213969/220200 api=113/116 frames=1/1 lines=97/99 widgets=0/0` |
| `reportList` | frame | ok | `ms=2.020/32 bytes=122429/124900 api=0/0 frames=0/0 lines=173/177 widgets=0/0` |
| `reportStatus` | frame | ok | `ms=0.259/32 bytes=6797/6800 api=9/10 frames=0/0 lines=7/8 widgets=0/0` |
| `reportProfileList` | frame | ok | `ms=0.044/32 bytes=1844/1900 api=0/0 frames=0/0 lines=3/4 widgets=0/0` |
| `previewStart` | transition | ok | `ms=3.222/32 bytes=36193/38500 api=445/460 frames=0/0 widgets=0/0` |
| `previewStop` | transition | ok | `ms=3.040/32 bytes=24700/25500 api=600/612 frames=0/0 widgets=0/0` |
| `previewStartStandInFirst` | transition | ok | `ms=2.905/32 bytes=87061/88900 api=375/390 frames=3/3 widgets=0/0` |
| `previewStartStandIn` | transition | ok | `ms=2.857/32 bytes=25323/43200 api=338/352 frames=0/0 widgets=0/0` |
| `previewStopStandIn` | transition | ok | `ms=2.115/32 bytes=20692/22300 api=332/339 frames=0/0 widgets=0/0` |
| `previewStartPanelOpen` | transition | ok | `ms=4.189/32 bytes=30383/32600 api=445/460 frames=0/0 widgets=0/0` |
| `previewStopPanelOpen` | transition | ok | `ms=5.464/32 bytes=27082/28000 api=600/612 frames=0/0 widgets=0/0` |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20261226-134101`](20261226-134101/) — **this run's measurement, not its diff.** Max CCN **15** across 2817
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

