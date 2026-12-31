# 03 - Evidence

Every `file:line` was read again before this was written. Unless a row says otherwise, a sweep covers `git ls-files`
without `libs/` and `tests/_kit/`.

## E1. PFE-43

- `docs/ARCHITECTURE.md:51`: "Forty-four files load, in the fixed folder order `libs → locales → core → defaults → modules →".
- Sweep: number words and digits before `files`, `modules`, `verbs`, `suites` and the like, over the live docs (frozen
  folders, smoke tests and generated files left out). Other hits name their members (`docs/ARCHITECTURE.md:163`), carry a
  version (`docs/testing.md:83`) or use the map's own trigger form. This one does none of those.

## E2. The disabled state

**The TOC-loaded files, swept for unregister, cancel and `OnUpdate`:** `core/PartyFrameEnhanced.lua:194`, `:130`, `:144`;
`core/SkinSetup.lua:327`, `:331`, `:410`; `modules/CastBars.lua:326`, `:609`; `modules/PetFrames.lua:153`, `:165`;
`modules/Preview.lua:97-98`; `modules/Providers.lua:49`, `:465`, `:490`; `modules/RangeFade.lua:419`, `:667-668`;
`modules/TargetFrames.lua:258`, `:348`, `:366`; `modules/UnitButtons.lua:160`.

**Probe** (a line added to the step-6 case in a scratch copy, after every handler had been called):

```
PROBE events 28 timers 1 regs 0
ARMED by event|event|PLAYER_ENTERING_WORLD|nil
```

The one timer comes from calling the `PLAYER_ENTERING_WORLD` handler by hand. The client cannot do that, because the
registration is gone.

**Mutations in the scratch copy.** It holds no `docs/` or `media/`, so its baseline has 17 failures from suites
that read those folders. None of them is a `disabled:` case.

| Mutation | `disabled:` cases red |
|---|---|
| `each("Suspend")` removed from `NS.StandDown` | 12 |
| `editModeCallback(false)` removed from `Providers:Suspend` | 8 |
| `forceLock`'s guard removed (`modules/Preview.lua:173`), the one the test's comment names | 1: "or printed a line (expected 0, got 1)" |
| A print added to the combat-entry handler | 1 |
| The cast bars' roster handler writes a new saved key | 1: "no handler wrote a saved value (expected 0, got 1)" |
| The same handler writes `locked = true`, already the stored value | 0 (observation O-1) |

**The ten steps** of `tests/test_disabled.lua` are each asserted. Step 6: per-event reach (`:238`), combat entry by name (`:243`),
zero writes, lines and frames (`:246-248`).

## E3. Closed findings

- PFE-39: `modules/Anchor.lua:301` `NS.Icon("settings")`; `:315` the click; `:328-329` the right-click; tests at
  `tests/test_anchor.lua:244`, `:268`, `:275`; smoke row `docs/smoke-tests.md:470`, no result recorded.
- PFE-41: `docs/settings-panel.md:320`. PFE-27: `wc -l docs/ARCHITECTURE.md` gives 437; largest sections 58, 57, 57.

## E4. Library, media and wiring

- `diff -r --strip-trailing-cr` of `libs/LibKa0s` and `tests/_kit` against tag v1.152.0: no `differ` line, nothing only
  in the addon. What is only in the library is undeclared icons and sounds and the Forever data files.
- One close-button wrapper: `core/CoreSetup.lua:141`. `core/DebugLogSetup.lua`'s stub answers `DebugOnce`, `DebugForget` and
  `DebugAtEnable`, which the code added since the last audit uses.
- The four bus messages are declared at `core/Bus.lua:105-108`.

## E5. Mechanical runs

```
luacheck .                            0 warnings / 0 errors in 102 files
lua tests/run.lua                     852 passed, 0 failed, 1 skipped, 853 total      (Retail; Forever the same)
lua tests/run.lua --jobs 4            852 passed, 0 failed, 1 skipped, 853 total (4 shards)      (both clients)
lua tests/perf.lua                    budget: 55 checks, 0 over (factor 2)
run-automated-tests.sh --suite complexity --no-bundle
                                      0 warnings, 21249 NLOC / 3013 funcs, avg CCN 2.1 (max 15)
line-endings straggler count          0      (all tracked files, vendored included)
files over 1500 lines                 0      (files of 1000 or more: 0)
re-vendor tags without a record       0 of 67
```

Quirks blocks against the catalogs, both directions: `midnight-quirks.md` 324 lines and `forever-quirks.md` 307, no line
different or missing. The complexity watch list has no function and no file row.

## E6. Issues (read only)

Open: #2, #9, #11, all triaged. #1 is declined (raid frames), which the hub records as scope. #17: observation O-5.
