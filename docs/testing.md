# Testing

How to verify Ka0s Party Frame Enhanced. The two automated gates must be green **before every
commit** and before tagging a release; the in-game smoke tests run before a release, after bumping
`## Interface:`, and after refreshing vendored libraries. Conforms to the standard's `testing`
section.

What to install is [`../DEPENDENCIES.md`](../DEPENDENCIES.md); this page is how to verify.

## The green gate (every commit)

| Check | Command | Expected |
|---|---|---|
| Unit tests | `lua tests/run.lua` | every suite green (non-zero exit on any failure) |
| Unit tests, as WoW Forever | `KA0S_KIT_CLIENT=forever lua tests/run.lua` | the same, under the kit's `forever` profile; the addon serves both clients, so both runs gate (clients-§6, testing) |
| Unit tests, sharded | `lua tests/run.lua --jobs auto`, then `KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs auto` | the same counts as the serial runs; every suite stands on its own (see [Suite order and `--jobs`](#suite-order-and---jobs)) |
| Lint | `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | `0 warnings / 0 errors` |
| Syntax-check one file | `luac5.1 -p <path/to/file.lua>` | no output |
| In-game smoke tests | manual | [smoke-tests.md](./smoke-tests.md) |

`.luacheckrc` carries **no top-level `ignore`**. Twelve `files[...]` stanzas each name one file. Eleven
of them name one code (`212/self`) for receivers a calling convention forces on a body that does not read them —
`core/PartyFrameEnhanced.lua` (AceAddon/AceEvent handlers), `core/Database.lua` (`NS:InitDB`,
`NS:RunMigrations`), `settings/Slash.lua` (the degraded `SlashLib:New` and the `Sl:` methods), and the
eight modules whose lifecycle hooks are colon methods (`modules/Providers.lua`, `CastBars.lua`,
`TargetFrames.lua`, `PetFrames.lua`, `RangeFade.lua`, `Preview.lua`, `SecureFollow.lua`, `Anchor.lua`). The reason for each
sits above it in `.luacheckrc`. The twelfth, `tests/mock_menu.lua`, adds `432/self` to `212/self`: it
is LibKa0s v1.58.0's client-menu fake copied verbatim, mirroring the client's method shapes. A thirteenth
stanza, `files["tests/"]`, declares the harness globals for the test tree only, so no shipped file can
reach for them.

## What the suite covers

The harness is the vendored LibKa0s testkit under `tests/_kit/` (never edited here). `tests/run.lua`
holds only this addon's load list — the library half derived from `libs/LibKa0s/LibKa0s.xml`, the
addon half from `PartyFrameEnhanced.toc` — the lifecycle kick (`NS:InitDB()`, then
`NS.addon:OnEnable()`, which enables every module and registers the settings panel) and the suite list.
The secret-value simulator reaches the suites through `Kit.expose` itself (kit revision 73):
`T.secret`, `T.reveal`, `T.installSecretValue` and `T.installSecretType`. The cast, target and pet
combat-path cases, and Own range check's secret range answer, run on it through `T.installSecretValue(mocks)`, which sets the mock the loader's
environment reads first as well as the global, and whose restore puts both back. `tests/test_compat.lua`
adds `T.installSecretType(mocks)` for the guards that test `IsSecret` and then `type()`. In the client a
secret string's type is `"string"`, and the shadow answers the same for a kit wrapper, so only the
guard rejects it.
`tests/wow_mock.lua` is a thin extender over the kit's base mock. `tests/launcher_env.lua` loads the
whole tree a second time against fake LibDataBroker-1.1 / LibDBIcon-1.0 majors, because the main
world is deliberately the broker-less one, and installs `tests/mock_menu.lua` (the library's own
client-menu fake, copied verbatim, since the kit ships none) so `tests/test_launcher.lua` can drive
the right-click options menu.

The suites test what is **this addon's**: each setup file's descriptor and degradation stub, the
schema and its write seam, the slash table, the lifecycle and the secure-write queue, the providers,
the anchor engine, the three features, preview mode (with the 2026-12-13 batch's preview data, pinned by
[test-sim/2026-12-14/](test-sim/2026-12-14/04_PLAN.md): party4 out of range under Own range check in
`tests/test_rangefade.lua`, your row on PlayerFrame solo in `tests/test_preview_standin.lua`, four stage marks
and the library-absent sample fallbacks in `tests/test_castbars.lua` and `tests/test_targetframes.lua`, which also hold party3's long
names, [test-sim/2026-12-30/](test-sim/2026-12-30/04_PLAN.md)), the
diagnostics report's sections
(`tests/test_diagnostics.lua`), the console's reason lines (`tests/test_debug_reasons.lua`: why a frame is not shown,
what was refused, what login held), perf-bucket coverage, and the skin seam: the owner and its rows
(`tests/test_skinsetup.lua`), the holders' paint (`tests/test_skin_holders.lua`), the HUD's media
and the v2 reset (`tests/test_skin_hud.lua`), the HUD's Font flags and sizes under LibKa0s v1.82.0 and
the v3 migration (`tests/test_skin_fonts.lua`), the colors, shadow, border, gloss, icon edge and v4 and v5 steps
(`tests/test_skin_flip.lua`), "Use class color" in the preview (the player stand-in, `Element.StandIn`)
and after a roster change (`tests/test_class_color_preview.lua`, FB-PFE-01), the gate that no sample person
is typed outside `tests/` (`tests/test_sample_names.lua`, FB2-PFE-01, LibKa0s#104), the Font outline (`tests/test_skin_outline.lua`), the
`/pfe skin` verb (`tests/test_skin_verb.lua`), the first-run picker and the Profiles tree
(`tests/test_skin_picker.lua`), the window fade (`tests/test_fade.lua`, LibKa0s#98: the General > Window
defaults and rows, Tool window scale and its reach to an open debug console (LibKa0s#167), the windows its tooltip names (LibKa0s#179), the getter `core/FadeSetup.lua` registers, and the stand-in's fade in, fade out, reversal,
0 s and the switch off; and, through the preview's real routes with the fade live, `/pfe lock` then `/pfe unlock`
inside the fade-out, a roster update mid-fade, a join and a leave while it fades, the placeholders at full alpha
on a fading stand-in, and a combat start re-locking at rest and mid-fade-in, TS-1 and TS-2 of
[test-sim/2026-12-16/](test-sim/2026-12-16/04_PLAN.md)), and the kit's typed-value gate and skin-switch test, whose facts are
`tests/skin_facts.lua`. The library's own
internals are tested in the LibKa0s repo and not again here (testing-§8).

**Fades run instant headless.** Kit revision 76's mock sets `LIBKA0S_FADE_MODE = "instant"`, so every show
and hide routed through the library's fader completes inside its call and an end-state assertion needs no
change. `tests/test_fade.lua` tests the ramp itself: it switches the library to `W.FadeMode("live")`, steps
it with `W.FadeStep(seconds)` or ends it with `W.FadeFinish()`, and puts the mode back with
`W.FadeMode(nil)`.

Ten suites arrive with the vendored kit (revision 84, from v1.150.0; the tenth since v1.137.0) and are wired by the pair
form testing-§9 prescribes, `{ name = "<suite>", dir = "tests/_kit/" }`: `test_prose` (below),
`test_skin_values` and `test_skin_switch` (the two skin gates, whose facts are `tests/skin_facts.lua`),
`test_client_globals` (no call of a global function a client lacks, checked against both clients' API
sets), `test_diagnostics_contract` (debug-logging-§14's report), which runs against this addon's own
dispatcher through the `Kit.diagnostics` facts `tests/run.lua` sets, `test_eol` (every tracked file
carries the terminator `.gitattributes` declares, and `.gitattributes` itself is line-endings-§5's
canonical body), `test_toc_paths` (kit revision 68, LibKa0s#112: every `core\`, `modules\` or
`settings\` path a comment line of `PartyFrameEnhanced.toc` names resolves to a tracked file or the
folder one sits in, so a stale TOC comment fails), `test_layout_cap`, which holds the
`### Files over the 1500-line cap` census in [ARCHITECTURE.md](./ARCHITECTURE.md) against every
authored `.lua` file the repo tracks (layout-§1), and `test_lizard_sighted` (the complexity suite's
sanitizer and parity check), and `test_foreverdb_loads` (kit revision 77, performance-§14: no
addon code loads ForeverDB, ForeverDB_Full or ForeverDB_Locales itself; this addon loads none). A kit
suite left undeclared, or shadowed by a bare entry, reddens the kit's suite inventory.

`tests/test_frame_budgets.lua` holds the behavior behind performance-§13 (the 2026-12-19 perf run):
the debug console's open timer on every settings page draw, tab click, banner switch and preview
start, the lock refreshing an open page's values in place, the kept tabs re-showing a visited tab
with its values re-read, and the font preload and skin picker warm on the library's idle queue.
`tests/perf.lua` holds the matching widget, byte and API ceilings ([performance.md](./performance.md)).

`tests/test_disabled.lua` is the stand-down conformance suite slash-commands-§7 requires, and it is
written the way that section insists on: every negative assertion reads the **registration set** out
of the kit's recording mock (`mocks.__registrations`, `__timers`, `__svWrites`, `__printed`), never a
handler's return value. A suite that asserts "the handler returned early" certifies the draw gate it
exists to catch, because an early return is exactly what a draw gate does. `__fire` dispatches through
the live registry; `__fireUnconditional` reaches a handler anyway, so "nothing ran" is a claim about
the addon rather than about the harness. The three negative steps carry testing-§12 falsification
comments and were each proven red by mutation before the suite was kept. Step 4 reads the live timer
set after `enable(false)` has drained the queue, so two later cases (PFE-1, PFE-2) arm a resolve, a
burst's follow-ups and the skin notice's combat retry, disable through the seam **without** settling,
and assert nothing armed survives; red under a `C_Timer.After` armed before the disable.

`tests/_kit/test_prose.lua` is the US-English prose gate (localization-§5), shipped in the kit and
wired as `{ name = "test_prose", dir = "tests/_kit/" }`: it copies the standard's published
`BRITISH` and `ALLOWED` lists **whole** and scans every authored file the repo tracks, skipping only
`libs/`, `tests/_kit/` and the frozen evidence bundles. A British form
the lists miss is added upstream in the standard first, never locally. `tests/prose_waivers.lua` waives
one word stem in one file, `CLAUDE.md`, whose `LibKa0s icons:` line must name the console's
minimize mark by the library's British-spelled catalog name (LibKa0s v1.133.0).

The **degraded path** is proven by a real load with the library absent — `tests/degraded_env.lua`
loads the whole TOC without `libs/LibKa0s` — never by hand-stubbing the member under test.

## Suite order and `--jobs`

`lua tests/run.lua --jobs N` (or `--jobs auto`) fans the suites out to N child runs, each with
`--shard I/N`. Every shard loads every suite file, so what a suite publishes at load time is there, but
runs only its own contiguous slice of the `suites` list in `tests/run.lua`. `auto` picks N from the
machine, so the slice boundaries move from one machine to the next, and **every suite has to stand on
its own**: it may not lean on state an earlier suite left behind, and it must not leave state behind
that a later one would trip on. The kit's only hook is `afterSuite`; there is no before-suite hook, so
a suite that needs a setting sets it in its own cases and puts it back.

No helper is needed here. `tests/run.lua` already runs the whole lifecycle kick (`NS:InitDB()`, then
`NS.addon:OnEnable()`, then drains the timers) before any suite loads, so every shard starts from an
enabled addon with its elements built, and the suites that move the group context, the skin or a
setting restore it themselves. They put back the value they **found**, not the one they assume is
the default: `tests/test_targetframes.lua` once ended a case by writing `general.includePlayer = false`
(the default is on), and in a `--jobs 4` shard that began with it, `tests/test_petframes.lua` met a player
pet button that had stood down without ever being painted.

To check one suite alone, run it as its own shard: `lua tests/run.lua --shard I/N`, where N is the
number of entries in `suites` and I the suite's place in it (and again with
`KA0S_KIT_CLIENT=forever`). The green gate's `--jobs auto` row is what catches a new order dependency;
because a different N moves the boundaries, a green `auto` run on its own proves little, and the
one-suite sweep is the faithful check.

## Automated test records — the consolidated run

All four out-of-game suites go through one vendored runner, and every recorded run lands in
[`automated-tests/`](./automated-tests/):

```sh
tests/_kit/run-automated-tests.sh                                          # all four, writes a bundle
tests/_kit/run-automated-tests.sh --suite lint --suite tests --no-bundle   # the green gate, Retail; writes nothing
KA0S_KIT_CLIENT=forever tests/_kit/run-automated-tests.sh --suite tests --no-bundle   # and as WoW Forever
tests/_kit/run-automated-tests.sh --release 2.3.0                          # the release run
```

The runner passes the environment through, so `KA0S_KIT_CLIENT` picks the kit profile for its `tests` suite.
The addon serves Retail and WoW Forever, so the `tests` suite gates under **both** profiles (clients-§6).

There are **two checkpoints**, and a suite's answer differs between them:

| Suite | Command | Run + commit | Release tag |
|---|---|---|---|
| `lint` | `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | **gates** | **gates** |
| `tests` | `lua tests/run.lua`, then `KA0S_KIT_CLIENT=forever lua tests/run.lua` | **gates**, both profiles | **gates**, both profiles |
| `perf` | `lua tests/perf.lua` | no — recorded | **gates** — `pass` required |
| `complexity` | `bash tests/_kit/run-automated-tests.sh --suite complexity` (sighted: the vendored kit measures a sanitized shadow, with parity) | no — recorded | **gates** — `pass`, zero functions above CCN 15 |

**`perf` and `complexity` never fail a run and never block a commit** (`performance-§9`,
`performance-§10`): a threshold that fails a run teaches everyone to reach for `--no-verify`. They
contribute `amber`, a signal rather than a stop. **A missing tool is a skip recorded with its
reason**, never a pass.

**At the tag, all four gate** (`automated-tests-§3`, *The release gate*): the release run's
`manifest.json` must show all four suites at `pass` and `suites.complexity.warnings` at `0`.
`/dev-copilot:bump-version` evaluates that — the runner's exit code is unchanged — and a `skip` there is
**NOT EVALUATED**, never passed.

`lua tests/perf.lua` is documented in [performance.md](./performance.md).

## Verifying the vendored LibKa0s copies

`tests/test_vendor_sync.lua` asks the authoritative question inside the suite: are `libs/LibKa0s/`
and `tests/_kit/` exactly what LibKa0s published at the tag [`../CLAUDE.md`](../CLAUDE.md) names? It
reads that blob out of the sibling `../LibKa0s` checkout with `git`, strips CR from the working-tree
side only, and **skips** with the reason when the sibling is absent. It also checks that
`tests/_kit/run-automated-tests.sh` is recorded `100755` in the index. The by-eye version:

```sh
tag=$(grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9]+\.[0-9]+\.[0-9]+' CLAUDE.md | grep -oE 'v[0-9.]+$')
rm -rf "/tmp/libka0s-$tag" && mkdir -p "/tmp/libka0s-$tag"
git -C ../LibKa0s archive "$tag" LibKa0s testkit | tar -x -C "/tmp/libka0s-$tag"
diff -r --strip-trailing-cr "/tmp/libka0s-$tag/LibKa0s" libs/LibKa0s   # MUST be empty
diff -r --strip-trailing-cr "/tmp/libka0s-$tag/testkit" tests/_kit     # MUST be empty
```

Never re-vendor from the sibling's working tree: another branch may be checked out there. Vendor from
the tag with `git archive`, and move the provenance line in the same commit as the bytes.

## Current status

The **authoritative** case list and count is the generated [test-cases.md](./test-cases.md)
(testing-§5). This page quotes no number, so there is nothing here to drift.

## The test-case inventory and the badge

`docs/test-cases.md` is **generated, never hand-edited**:

```sh
lua tests/run.lua --list > docs/test-cases.md
diff <(lua tests/run.lua --list) docs/test-cases.md   # no output == in sync
```

Whenever the suite changes — a case added, removed or renamed, or the pass count moves — regenerate
the inventory **and** update the README `Tests` badge (`Tests-X%2FY_passing-green`) **in the same
change**. There is no CI and no dynamic badge.
