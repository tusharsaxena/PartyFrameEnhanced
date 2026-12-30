Delta: LibKa0s v1.149.0 -> v1.150.0

The `libka0s` step of the 2026-12-30 pre-release chain.

## Base

- `grep -n 'Bundles' CLAUDE.md`: v1.149.0.
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` gives `b916950`, and `CLAUDE.md` at that commit names the same tag.
- The newest bundle, `2026-12-29-v1.149.0`, states base v1.148.0, which is what the line named before `b916950`. No correction is owed.
- Every tag vendored since the first bundle is recorded (step 3h's listing, empty output), so no span bundle is owed.

## Payload before the copy

`diff -rq --strip-trailing-cr` of the v1.149.0 tag against `libs/LibKa0s/` and `tests/_kit/`: only the undeclared icons,
the undeclared sound pack and the Forever files were missing here. Nothing had forked, and the plain `diff -rq` agreed.

## Per-file minors

Every file `LibKa0s.xml` loads is at the same minor in both tags and in this addon. One Forever file moved:

| File | Old | New | Here |
|---|---|---|---|
| `ForeverDBCreatures.lua` | 5 | 6 | Pruned under `forever: no` |

So `libs/LibKa0s/` does not change in this re-vendor. Only `tests/_kit/` does.

## Test kit

`grep -n 'Kit.VERSION =' framework.lua`: revision 83 -> 84. `degradation.lua` now also holds a ForeverDB stand-in's
`RecipeTaught` to nil. This addon has no ForeverDB stand-in. Both payloads were copied together, as the pairing rule asks.

## Majors this addon looks up

Bus, Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf, Schema, Sim, Skin, Slash, Widgets.

## Contract changes under those majors

None: none of them moved a minor.

## Blockers

None. No suite pins `ForeverDBCreatures` or the kit revision, and no suite assumes the whole icon folder.

## Declarations

- **Icons:** kept. Every name is one the library draws for a surface this addon wires (the tag's `docs/releasing.md`,
  *Library-drawn icons are the host's to declare*), and `eye` is the skin picker's preview mark
  (`libs/LibKa0s/OptionsSkinPicker.lua:26`, wired at `core/SkinSetup.lua:267`).
- **Forever:** `no.` kept. No Lua in `core/`, `modules/` or `settings/` names `ForeverDB`, `Recipes` or `GatherNodes`, and
  the TOC loads `libs\LibKa0s\LibKa0s.xml` alone (`PartyFrameEnhanced.toc:31`).
