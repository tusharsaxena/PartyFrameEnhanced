Delta: LibKa0s v1.138.0 -> v1.139.0

Recorded before the copy. The payload comes from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.139.0 LibKa0s testkit tools` (tag object d0373e9b, commit d4f23162). The tag is **local only** (`git -C ../LibKa0s ls-remote --tags origin v1.139.0` prints nothing); it is pushed at the run's finalize, with the owner's go-ahead. Run under Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/` (M2, item FU-RV-PartyFrameEnhanced, branch `feat/2026-12-22-ir-followups`), following `/dev-copilot:wow-revendor-libka0s` non-interactively: the run's `03_SPEC.md` section 2 decides adoption, with no owner interview and no GitHub writes.

## Step 0 pre-flight (this addon's row)

```
PartyFrameEnhanced  2026-12-22-v1.138.0  base v1.137.0  vendored-before v1.137.0@10b4feb  ok
```

(`git show 10b4feb^:CLAUDE.md` names v1.137.0; the bundle's line 1 names v1.137.0.) Base correction: none.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` -> `43:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.138.0 (MIT).`; `git log -1 --format=%h -- libs/LibKa0s tests/_kit` -> `10b4feb` (IR-RV-PartyFrameEnhanced), whose CLAUDE.md names v1.138.0, and no CLAUDE.md commit since. Payload check against the claimed tag: `diff -rq --strip-trailing-cr <v1.138.0 extract>/testkit tests/_kit` clean; the library differs only by the undeclared icons, the undeclared `media/sounds/callout` packs and the seven Forever files pruned by `LibKa0s forever: no.` (all carve-outs). Base **v1.138.0**.
- Range: `git -C ../LibKa0s log --oneline v1.138.0..v1.139.0` gives 10 commits (FU-LK-VB, FU-LK-POOL, FU-LK-KEEP, FU-LK-163, FU-LK-TIPFONT, FU-LK-REV, FU-LK-REL x3, and the v1.138.0 merge). `git diff --stat v1.138.0 v1.139.0 -- LibKa0s testkit tools`: 9 files, 2153 insertions, 186 deletions. `-- LibKa0s/media testkit`: empty (no media or kit change).

## 3b/3c Per-file minors

Loop over the tag's `LibKa0s/LibKa0s.xml` and `LibKa0s/LibKa0sForever.xml` (the spec's 3c command). Old minors agree with the v1.138.0 line (3b: no claim/fact disagreement). Only files that moved:

| File | Old | New |
|---|---|---|
| `TooltipBlock.lua` | 4 | 5 |
| `TooltipBlockRoles.lua` | 1 | 2 |
| `WidgetsReorder.lua` | 8 | 9 |
| `WidgetsReorderPool.lua` | 1 | 2 |
| `WidgetsVirtualBand.lua` | 1 | 2 |
| `ExportWindow.lua` | 3 | 4 |
| `ExportChat.lua` | (new) | 1 |
| `OptionsTabbed.lua` | 5 | 6 |

No cross-major skew. No new major; one new file (`ExportChat.lua`, after `ExportWindow.lua` in `LibKa0s.xml`). No `NEEDS_*` floor rises.

## 3d Diffs

Before the copy: content and bytes differ only by the eight files above plus the carve-outs (undeclared icons, callout sounds, Forever files). After the copy, before the prune: both directions run again (see 05).

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v /libs/ | grep -v /tests/`: Bus, Compat, Core, Skin, DebugLog, Env, Widgets (core/FadeSetup.lua), Launcher, Lifecycle, Media, Perf, Sim, Options, Schema, Slash. Unchanged since v1.138.0. Of the moved majors the addon consumes **Options** (OptionsTabbed 6) and **Widgets** (Reorder 9, ReorderPool 2, VirtualBand 2); it consumes neither **TooltipBlock** nor **Export**.

## 3f Kit revision

`grep -n 'Kit.VERSION'`: tag 81, addon 81. Unchanged; both payloads still move together in one commit.

## 3g Contract delta

Majors moved and consumed: Options, Widgets. Documents read: `docs/api/Options/version-43.5.48.5.7.3.10.19.6.2.4.22.4.15.8.5.8.9.15.4.1.2.6.3-docs.md` (v1.139.0) against the v1.138.0 Options page, and the Widgets page `version-35.4.9.19.3.8.9.9.8.2.3.1.1.1.1.1.2.2-docs.md`. Every OptionsTabbed 6, WidgetsReorder 9, WidgetsReorderPool 2 and WidgetsVirtualBand 2 change is opt-in or internal ("A host that calls neither sees minor 5 exactly"; "A list that passes none of the new options is minor 1's"; VirtualBand "No member moves"). `grep -rn '__Attach'` outside libs/_kit: no host-supplied member whose call site moved.

### Blockers

- **Options degradation stub owes `KeepOwn` and `KeepDefer`.** Options doc v1.139.0 line 39 ("a degraded stub checked for parity with the live surface (`Kit.assertSurfaceParity`) adds `KeepOwn` and `KeepDefer`"); `tests/test_surface_parity.lua:99` checks `NS2.Helpers` against `LibKa0s-Options-1.0`, and the stub is `settings/OptionsSetup.lua` (the `Helpers.KeepProbe` block). Fixed in the re-vendor commit: `KeepOwn` answers `false` (the doc's answer outside a recorded draw) and `KeepDefer` answers a `part` that just runs `fn`, a no-op `done` and `false` (the doc's answer with no body recorded).
- No suite pins the `MODULES` sets of Options, Widgets, TooltipBlock or Export.

## 3h Unrecorded tags

The audit walk (payload paths plus the CLAUDE.md commits that roll the line, since the store's horizon) against the store: empty. No span bundle.

## 3i Declarations

Kept as decided by the run (03_SPEC section 2: keep the provenance, icons and `LibKa0s forever:` lines):

- `LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move, reset, settings, volume-high.` (14 Open Iconic names, unchanged; no icon art moved in this range.)
- No `LibKa0s sounds:` line (none before; the callout packs stay pruned).
- `LibKa0s forever: no.` (the TOC lists only `libs\LibKa0s\LibKa0s.xml`, never `LibKa0sForever.xml`).

Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop.

## 3j Whole-icon-folder tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v /_kit/`: `tests/test_optionssetup.lua:298` opens `info.tga`, a declared name; `tests/prose_waivers.lua:11` is a comment. No blocker.
