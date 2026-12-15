Delta: LibKa0s v1.134.0 -> v1.135.0

Recorded before the copy. The payload comes from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.135.0 LibKa0s testkit tools` (tag object 9a7e646f, commit ec4c6d03). The tag is **local only** (`git -C ../LibKa0s ls-remote --tags origin v1.135.0` prints nothing); it is pushed at the run's finalize, with the owner's go-ahead. Run under Ka0sAddonsCommonTasks `docs/2026-12-15-OWNER_FEEDBACK_ROUND8/` (round 8b, item R8B-RV1, branch `feat/2026-12-16-owner-feedback-r8b`), following `/dev-copilot:wow-revendor-libka0s` 2.31.2 non-interactively: the run's grip brief (`plan-data/grip-brief.md`) decides adoption, with no owner interview and no GitHub writes.

## Step 0 pre-flight (this addon's row)

```
PartyFrameEnhanced  2026-12-15-v1.134.0  base v1.133.0  vendored-before v1.133.0@4053829  ok
```

Base correction: none.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` -> `42:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.134.0 (MIT).`; `git log -1 --format=%h -- libs/LibKa0s tests/_kit` -> `4053829` (FF-1, v1.134.0). They agree. Base **v1.134.0**.
- Range: `git -C ../LibKa0s log --oneline v1.134.0..v1.135.0` gives 4 commits: `a4124ae9` (the fade/fold merge), `c6f27cd2` (R8B-LK1), `07386942` (R8B-LK2 v1.135.0), `ec4c6d03` (the release record). `git diff --stat v1.134.0 v1.135.0 -- LibKa0s testkit tools`: 4 files, 103 insertions, 41 deletions.

## 3b/3c Per-file minors

| File | Old | New |
|---|---|---|
| `Core.lua` | `MINOR` 21 | 22 |
| `Widgets.lua` | `MINOR` 32 | 33 |
| `WidgetsHeader.lua` | `HEADER_MINOR` 6 | 7 |
| `OptionsComposeMaster.lua` | `MASTER_MINOR` 3 | 4 |

Keys: Core 22.3, Widgets 33.4.7.19.3.8.8.9.7.2.3.1.1, Options 41.5.48.4.7.2.9.19.3.2.4.22.4.13.7.5.8.9.14.3.1.2.5.2. No payload file added, no major new, no `NEEDS_*` floor rises, no cross-major skew.

## 3d Diffs

Before the copy, `diff -rq --strip-trailing-cr <tag>/LibKa0s libs/LibKa0s` listed the four moved files and the pruned `media/icons`/`media/sounds` entries; `<tag>/testkit` against `tests/_kit` was empty.

## 3e Consumption

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0"' core modules settings`: Bus, Compat, Core (`core/CoreSetup.lua:16`), DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf, Schema, Sim, Skin, Slash, Widgets. No host call of `MakeResizable`, `W.Footer`'s `opts.resize` or `W.Fold` (`grep -rnE "MakeResizable|resizeGrip|StartSizing|opts.resize|SetResizable|gripShown|SetGrip" core modules settings` finds nothing). The composed *Lock frame* row is consumed (`settings/`), with `lockIsPreview`.

## 3f Kit revision

`Kit.VERSION` 76 -> 76 (unchanged). No suite here pins `KIT_VERSION` or a `MODULES.*` minor, so nothing re-pins.

## 3g Contract delta

- **Core 22 `MakeResizable` `opts.isLocked`, `grip:Sync()`, `Core.SyncResizeGrips`:** additive. Without `isLocked` a grip is minor 21's. The library's own grips (debug console, perf panel, sim step panel, copy window) have no lock and are unchanged.
- **WidgetsHeader 7 / Widgets 33:** `W.Fold` and `W.Footer` grip changes; this addon calls neither directly.
- **OptionsComposeMaster 4:** the plain *Lock frame* tooltip sentence moves to "Stop the frame being dragged or resized." This addon's row passes `lockIsPreview`, whose sentence is unchanged; `tests/test_settings_layout.lua:302` pins that sentence, not the old plain one, so nothing re-pins.
- **Core stub (releasing.md step 8):** `core/CoreSetup.lua`'s degraded branch publishes `NS.*` members, not a stub of the Core library table, and `tests/test_surface_parity.lua` derives its parity from those publications; so there is no `SyncResizeGrips` member to add.

## Blockers

None.

## 3h Unrecorded tags

None: v1.134.0 has its bundle (`../2026-12-15-v1.134.0/`).

## 3i Icon declaration

Unchanged: `CLAUDE.md:43` `LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move, reset, settings, volume-high.` The grip lock draws no new icon.

## 3j Tests that assume the whole icon folder

Unchanged from the v1.134.0 bundle: `tests/test_optionssetup.lua:297` opens the declared `info.tga` only.

## After the copy (Step 4)

- `cp -r` of both payloads, then `diff -rq --strip-trailing-cr` and `diff -rq` of both payloads were empty before the prune.
- Provenance line 42 rolled to v1.135.0.
- `lua <scratch>/tools/prune-icons.lua .`: the 14 declared marks kept, the undeclared icons removed, and the 362 sound files removed (no `LibKa0s sounds:` line). After the prune `git status` shows no `media/` change: the shipped set is what v1.134.0's prune left.
