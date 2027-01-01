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
| [`20270101-025118`](20270101-025118/) | `eaad03e` | clean | 2.2.0 → 2.3.0 | 0/0 | 102 | 853/1/854 | pass (budgets 55/55) | 21349 | 3032 | 6.5 | 2.1 | 15 | 0 | **green** |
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

**854 cases** — 853 passed, 0 failed, 1 skipped. The generated inventory
[`20270101-025118/test-cases.md`](20270101-025118/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Moved **808 → 854** since the previous run.

**1 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 102 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 5 path(s) from it — `libs/`, `docs/audits/`, `docs/reviews/`, `_dev/`, `tests/_kit/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**13 scenarios** from `tests/perf.lua`; the measurements are in
[`20270101-025118/perf.json`](20270101-025118/perf.json).

| `scenario` | `iters` | `ms/iter` | `api/iter` | `bytes/iter` |
|---|---|---|---|---|
| `resolveUnchanged` | 1000 | 0.00947 | 0.0 | 0.0 |
| `anchorUnchanged` | 1000 | 0.00570 | 0.0 | 0.0 |
| `followSyncUnchanged` | 1000 | 0.00273 | 0.0 | 0.0 |
| `castStartStop` | 1000 | 0.05438 | 55.0 | 0.6 |
| `castTick` | 1000 | 0.00539 | 10.0 | 0.0 |
| `targetTickUnchanged` | 1000 | 0.00492 | 0.0 | 0.1 |
| `targetTickMoving` | 1000 | 0.00849 | 15.0 | 0.0 |
| `settingsDrag` | 200 | 0.23195 | 25.0 | 1885.8 |
| `probeOverheadOff` | 1000 | 0.01223 | 11.0 | 0.6 |
| `probeOverheadOn` | 1000 | 0.01195 | 11.0 | 1.2 |
| `restackUnchanged` | 1000 | 0.11303 | 0.0 | 0.1 |
| `ownTickUnchanged` | 1000 | 0.00478 | 0.0 | 0.0 |
| `ownTickMoving` | 1000 | 0.00836 | 0.0 | 0.0 |

**Frame budgets: 55 of 55 checks within budget** (`performance-§13`; the kit's
`perf_budget.lua`: ms against the budget times the machine factor, the other figures against
their ceilings).

| Check | Kind | Result | Figures |
|---|---|---|---|
| `debugConsoleFirstOpen` | open | ok | `ms=0.849/100 bytes=286694/292200 api=56/60 frames=17/18 widgets=0/0` |
| `debugConsoleReopen` | frame | ok | `ms=0.021/32 bytes=240/250 api=0/0 frames=0/0 widgets=0/0` |
| `perfPanelFirstOpen` | open | ok | `ms=0.684/100 bytes=296388/301800 api=63/67 frames=13/14 widgets=0/0` |
| `perfPanelReopen` | frame | ok | `ms=0.045/32 bytes=6864/6900 api=0/0 frames=0/0 widgets=0/0` |
| `skinPickerFirstOpen` | open | ok | `ms=2.938/100 bytes=584561/590900 api=490/507 frames=20/20 widgets=5/5` |
| `skinPickerReopen` | frame | ok | `ms=2.071/32 bytes=89214/90100 api=451/461 frames=0/0 widgets=5/6` |
| `aboutPageFirstOpen` | open | ok | `ms=0.468/100 bytes=258264/263100 api=3/4 frames=0/0 widgets=24/25` |
| `generalPageFirstOpen` | open | ok | `ms=0.683/100 bytes=434489/455100 api=11/12 frames=6/7 widgets=21/22` |
| `generalPageReshow` | repaint | ok | `ms=0.010/32 bytes=0/200 api=1/2 frames=0/0 widgets=0/0` |
| `generalTabAllelements` | transition | ok | `ms=0.611/32 bytes=311881/365500 api=4/5 frames=0/0 widgets=30/31` |
| `generalTabWindow` | transition | ok | `ms=0.303/32 bytes=102257/104000 api=4/5 frames=0/0 widgets=8/9` |
| `generalTabSkin` | transition | ok | `ms=1.055/32 bytes=492061/528800 api=4/5 frames=0/0 widgets=48/49` |
| `generalTabMastercontrols` | transition | ok | `ms=0.183/32 bytes=22152/22600 api=4/5 frames=0/0 widgets=0/0` |
| `generalTabSkinRevisit` | transition | ok | `ms=0.190/32 bytes=22851/23300 api=4/4 frames=0/0 widgets=0/0` |
| `castBarsPageFirstOpen` | open | ok | `ms=0.862/100 bytes=402421/410000 api=11/12 frames=6/7 widgets=13/14` |
| `castBarsPageReshow` | repaint | ok | `ms=0.015/32 bytes=0/200 api=1/2 frames=0/0 widgets=0/0` |
| `castBarsTabSizeandposition` | transition | ok | `ms=0.916/32 bytes=269711/349300 api=4/5 frames=0/0 widgets=25/26` |
| `castBarsTabBar` | transition | ok | `ms=1.516/32 bytes=586483/592000 api=20/21 frames=0/0 widgets=58/60` |
| `castBarsTabText` | transition | ok | `ms=0.695/32 bytes=345311/371300 api=8/9 frames=0/0 widgets=32/33` |
| `castBarsTabIcon` | transition | ok | `ms=0.319/32 bytes=100239/108900 api=4/5 frames=0/0 widgets=7/8` |
| `castBarsTabGeneral` | transition | ok | `ms=0.308/32 bytes=25898/27600 api=4/5 frames=0/0 widgets=0/0` |
| `castBarsTabBarRevisit` | transition | ok | `ms=0.354/32 bytes=29814/31300 api=18/18 frames=0/0 widgets=0/0` |
| `castBarsBannerUnit` | transition | ok | `ms=1.095/32 bytes=595726/755600 api=21/22 frames=0/0 widgets=60/62` |
| `castBarsBannerAll` | transition | ok | `ms=0.484/32 bytes=43604/44500 api=19/20 frames=0/0 widgets=1/1` |
| `targetFramesPageFirstOpen` | open | ok | `ms=0.674/100 bytes=363596/363900 api=11/12 frames=6/7 widgets=9/10` |
| `targetFramesPageReshow` | repaint | ok | `ms=0.016/32 bytes=0/200 api=1/2 frames=0/0 widgets=0/0` |
| `targetFramesTabSizeandposition` | transition | ok | `ms=0.632/32 bytes=310322/349300 api=4/5 frames=0/0 widgets=25/26` |
| `targetFramesTabBar` | transition | ok | `ms=1.039/32 bytes=547262/553000 api=20/21 frames=0/0 widgets=54/56` |
| `targetFramesTabText` | transition | ok | `ms=0.703/32 bytes=348466/351800 api=8/9 frames=0/0 widgets=33/34` |
| `targetFramesTabMarker` | transition | ok | `ms=0.415/32 bytes=137682/139500 api=4/5 frames=0/0 widgets=11/11` |
| `targetFramesTabGeneral` | transition | ok | `ms=0.224/32 bytes=25838/26300 api=4/5 frames=0/0 widgets=0/0` |
| `targetFramesTabBarRevisit` | transition | ok | `ms=0.297/32 bytes=29562/30100 api=18/18 frames=0/0 widgets=0/0` |
| `targetFramesBannerUnit` | transition | ok | `ms=1.046/32 bytes=563789/884500 api=21/22 frames=0/0 widgets=56/58` |
| `targetFramesBannerAll` | transition | ok | `ms=0.440/32 bytes=43412/44300 api=19/20 frames=0/0 widgets=1/1` |
| `petFramesPageFirstOpen` | open | ok | `ms=0.686/100 bytes=363331/390500 api=11/12 frames=6/7 widgets=9/10` |
| `petFramesPageReshow` | repaint | ok | `ms=0.012/32 bytes=0/200 api=1/2 frames=0/0 widgets=0/0` |
| `petFramesTabSizeandposition` | transition | ok | `ms=0.721/32 bytes=269090/272100 api=4/5 frames=0/0 widgets=25/26` |
| `petFramesTabBar` | transition | ok | `ms=0.845/32 bytes=433330/441200 api=20/21 frames=0/0 widgets=43/44` |
| `petFramesTabText` | transition | ok | `ms=0.643/32 bytes=304758/307700 api=8/9 frames=0/0 widgets=29/30` |
| `petFramesTabMarker` | transition | ok | `ms=0.378/32 bytes=137414/139200 api=4/5 frames=0/0 widgets=11/11` |
| `petFramesTabGeneral` | transition | ok | `ms=0.246/32 bytes=25579/26100 api=4/5 frames=0/0 widgets=0/0` |
| `petFramesTabBarRevisit` | transition | ok | `ms=0.280/32 bytes=27863/28400 api=18/18 frames=0/0 widgets=0/0` |
| `petFramesBannerUnit` | transition | ok | `ms=0.964/32 bytes=447866/612300 api=21/22 frames=0/0 widgets=45/46` |
| `petFramesBannerAll` | transition | ok | `ms=0.379/32 bytes=41204/42000 api=19/20 frames=0/0 widgets=1/1` |
| `reportDiagnostics` | frame | ok | `ms=2.143/32 bytes=214187/220200 api=112/116 frames=0/1 lines=100/101 widgets=0/0` |
| `reportList` | frame | ok | `ms=1.153/32 bytes=124363/124900 api=0/0 frames=0/0 lines=178/179 widgets=0/0` |
| `reportStatus` | frame | ok | `ms=0.156/32 bytes=6941/7100 api=9/10 frames=0/0 lines=7/8 widgets=0/0` |
| `reportProfileList` | frame | ok | `ms=0.036/32 bytes=1844/1900 api=0/0 frames=0/0 lines=3/4 widgets=0/0` |
| `previewStart` | transition | ok | `ms=2.020/32 bytes=15758/16600 api=431/446 frames=0/0 widgets=0/0` |
| `previewStop` | transition | ok | `ms=1.319/32 bytes=10588/11200 api=586/598 frames=0/0 widgets=0/0` |
| `previewStartStandInFirst` | transition | ok | `ms=1.209/32 bytes=57467/58700 api=347/363 frames=3/3 widgets=0/0` |
| `previewStartStandIn` | transition | ok | `ms=1.182/32 bytes=13519/13800 api=327/342 frames=0/0 widgets=0/0` |
| `previewStopStandIn` | transition | ok | `ms=1.123/32 bytes=10056/10600 api=322/329 frames=0/0 widgets=0/0` |
| `previewStartPanelOpen` | transition | ok | `ms=1.848/32 bytes=18035/19000 api=431/446 frames=0/0 widgets=0/0` |
| `previewStopPanelOpen` | transition | ok | `ms=1.479/32 bytes=12956/13600 api=586/598 frames=0/0 widgets=0/0` |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20270101-025118`](20270101-025118/) — **this run's measurement, not its diff.** Max CCN **15** across 3032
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

