Delta: LibKa0s v1.133.0 -> v1.134.0

Recorded before the copy. The payload comes from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.134.0 LibKa0s testkit tools` (tag object e977ef52, commit a7d4b3a8). The tag is **local only** (`git -C ../LibKa0s ls-remote --tags origin v1.134.0` prints nothing); it is pushed at the run's finalize, with the owner's go-ahead. Run under Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/` (milestone M2, item FF-1, branch `feat/2026-12-15-fade-fold-marker`), following `/dev-copilot:wow-revendor-libka0s` 2.30.0 non-interactively: the run's plan (calls C1-C8) and host brief (`plan-data/api-brief.md`) decide adoption, with no owner interview and no GitHub writes.

## Step 0 pre-flight (this addon's row)

```
PartyFrameEnhanced  2026-12-14-v1.133.0  base v1.132.0  vendored-before v1.132.0@f2c89f7  ok
```

Base correction: none.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` -> `42:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.133.0 (MIT).`; `git log -1 --format=%h -- libs/LibKa0s tests/_kit` -> `f2c89f7` (RV133-PFE, v1.133.0). They agree. Base **v1.133.0**.
- Range: `git -C ../LibKa0s log --oneline v1.133.0..v1.134.0` gives 8 commits: `dae90103` (LK-139 releasing.md icon row), `c0f12ea0` (the issue-batch merge), `dad7f028` (LK-FOLD), `0605e005` (LK-FADE), `c3d7a6a8` (LK-REV), `fda63234` (LK-REL v1.134.0), `c80e28ef` (release-gate splits), `a7d4b3a8` (the release record). `git diff --stat v1.133.0 v1.134.0 -- LibKa0s testkit tools`: 15 files, 932 insertions, 44 deletions.

## 3b/3c Per-file minors

| File | Old | New |
|---|---|---|
| `WidgetsFade.lua` | (absent) | `FADE_MINOR` 1 |
| `WidgetsHeader.lua` | `HEADER_MINOR` 5 | 6 |
| `WidgetsCopyWindow.lua` | `COPY_MINOR` 8 | 9 |
| `OptionsAppearance.lua` | `APPEARANCE_MINOR` 8 | 9 |
| `OptionsSkinPicker.lua` | `PICKER_MINOR` 13 | 14 |
| `DebugLog.lua` | `MINOR` 24 | 25 |
| `ExportWindow.lua` | `WINDOW_MINOR` 1 | 2 |
| `PerfPanel.lua` | `PANEL_MINOR` 14 | 15 |
| `SimPanelRender.lua` | `RENDER_MINOR` 7 | 8 |
| `IconBrowser.lua` | `BROWSER_MINOR` 4 | 5 |
| `WaypointArrow.lua` | `MINOR` 4 | 5 |

Keys: Widgets 32.4.7.19.3.8.8.9.6.2.3.1.1, Options 41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.9.14.3.1.2.5.2, DebugLog 25.17.2.6, Export 1.2, Perf 19.1.1.15, Sim 9.3.13.8, IconBrowser 1.3.5.1, WaypointArrow 5.3. One payload file added (`WidgetsFade.lua`, which `LibKa0s.xml` loads after `WidgetsFramePick.lua`); no major new, no `NEEDS_*` floor rises, no cross-major skew.

## 3d Diffs

Before the copy, `diff -rq --strip-trailing-cr <tag>/LibKa0s libs/LibKa0s` listed the 11 moved files, `LibKa0s.xml`, `Only in <tag>: WidgetsFade.lua` and the pruned `media/icons`/`media/sounds` entries; `<tag>/testkit` against `tests/_kit` listed `framework.lua`, `mock_base.lua` and `README.md`.

## 3e Consumption

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0"' core modules settings`: Bus, Compat, Core, Skin, DebugLog (`core/DebugLogSetup.lua:12`), Env, Launcher, Lifecycle, Media, Perf (`core/PerfSetup.lua:10`), Sim (`modules/CastBars.lua:308`, `modules/StandIn.lua:46`, `modules/TargetFrames.lua:129`, `modules/TargetOfTarget.lua:90`), Options (`settings/OptionsSetup.lua:38`), Schema, Slash. Widgets is reached through the Options instance and the library windows; FF-2 adds the first direct lookup. Export, IconBrowser and WaypointArrow are not reached by this addon. The harness loads the library from `LibKa0s.xml` (`tests/run.lua:24`), so the new file needs no runner line.

## 3f Kit revision

`Kit.VERSION` 75 -> 76 (`mock_base.lua` sets `LIBKA0S_FADE_MODE = "instant"`). No suite here pins `KIT_VERSION` or a `MODULES.*` minor, so nothing re-pins.

## 3g Contract delta

- **Library windows fade (DebugLog 25, WidgetsCopyWindow 9, PerfPanel 15, SimPanelRender 8):** the console, its copy window, the perf panel and the sim step panel fade with the defaults from the copy on, and their `IsShown` answers are logical (false from the start of a fade-out). Host sites that read them: `core/PerfSetup.lua:69` (shows the console when it is not shown; a show during a fade-out now reverses it, which is the intent) and `tests/test_slash.lua:570` (asserts the console shows; instant headless). None hides and then re-reads, so no blocker.
- **WidgetsHeader 6:** `W.Fold`'s `spec.marker`. This addon calls no `W.Fold` (its frames are HUDs with no title band), so nothing to re-pin.
- **OptionsAppearance 9:** `O.FadeRows`, `lib.FadeRows`, `lib.FadeDefaults`, `lib.WINDOW_STRINGS`. Additive, adopted by FF-2.

## Blockers

- **The degraded Options stub lacks `FadeRows`.** `tests/test_surface_parity.lua` (kit `Kit.setSurfaceSource` against the live instance) went red: `FadeRows is missing (live: function)`. Fixed in the FF-1 commit: `settings/OptionsSetup.lua`'s stub gains a hollow `Helpers.FadeRows` (answers no rows), like the composers; FF-2 gives it its caller.

## 3h Unrecorded tags

None: v1.133.0 has its bundle (`../2026-12-14-v1.133.0/`).

## 3i Icon declaration

Unchanged: `CLAUDE.md:43` `LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move, reset, settings, volume-high.` The fade and the fold marker draw no icon.

## 3j Tests that assume the whole icon folder

Unchanged from the v1.133.0 bundle: `tests/test_optionssetup.lua:297` opens the declared `info.tga` only.

## After the copy (Step 4)

- `cp -r` of both payloads, then `diff -rq --strip-trailing-cr` and `diff -rq` of both payloads were empty before the prune.
- Provenance line 42 rolled to v1.134.0 (CRLF kept).
- `lua <scratch>/tools/prune-icons.lua .`: the 14 declared marks kept, the undeclared icons removed, and the 362 sound files removed (no `LibKa0s sounds:` line). After the prune, `diff -rq` lists only `Only in <tag>/LibKa0s/media/icons|sounds` lines.
