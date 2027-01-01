Delta: LibKa0s v1.150.0 -> v1.151.1

The `libka0s` step of the 2026-12-31 pre-release chain. v1.151.0 was never vendored here on its own; the range covers it.
Both tags were local to `../LibKa0s` and not pushed when this was written.

## Base

- `grep -n 'Bundles' CLAUDE.md`: v1.150.0.
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` gives `295b6a3`, and `CLAUDE.md` at that commit names the same tag.
- The newest bundle, `2026-12-30-v1.150.0`, states base v1.149.0, which is what the line named before `295b6a3`. No correction is owed.
- Every tag vendored since the first bundle is recorded (step 3h's listing, empty output), so no span bundle is owed.

## Payload before the copy

`diff -rq` of the v1.150.0 tag against `libs/LibKa0s/` and `tests/_kit/`: only the undeclared icons, the undeclared sound
pack and the Forever files were missing here. Nothing had forked.

## Per-file minors

Step 3c's loop over the tag's `LibKa0s.xml`; every file not listed is at the same minor.

| File | Old | New |
|---|---|---|
| `WidgetsSaveBox.lua` | none | 2 |
| `OptionsSaveBox.lua` | none | 2 |
| `Options.lua` | 43 | 45 |
| `OptionsWidgets.lua` | 49 | 51 |

## Test kit

`grep -n 'Kit.VERSION *=' framework.lua`: revision 84 in both, and `tests/_kit/` does not change. Both payloads were copied
together, as the pairing rule asks.

## Majors this addon looks up

Bus, Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf, Schema, Sim, Skin, Slash, Widgets. No lookup
site calls an `__Attach*` entry point.

## Contract changes under those majors

Read from the tag's `docs/api/Options/` and `docs/api/Widgets/` documents for the old and the new version, and from the two
`CHANGELOG.md` blocks.

- **Options:** a `dialogControl = "EditBox"` row is a save box, and reads the `true` or `false` its `set` answers. This
  addon's `set` dropped the schema's answer. The library then falls back to reading the value again, so nothing broke.
- **Options:** a page's Defaults reads exactly `false` from `applyDefault` as "this row was left alone". This addon's
  `applyDefault` dropped the answer as well.
- **Options:** a host calls `O.DropSaveDrafts()` when its profile is changed, copied or reset.
- **Widgets:** the new file adds members and changes none.

## Blockers

None. What a consumer owes is carried in the same commit as the copy (`05_SUMMARY.md`). No suite pins the moved minors or
assumes the whole icon folder, and every library load list in `tests/` comes from `LibKa0s.xml`.

## Declarations

- **Icons:** kept. The save box draws `confirm`, which the line already names.
- **Forever:** `no.` kept. No Lua in `core/`, `modules/`, `settings/` or `locales/` names `ForeverDB`, `Recipes` or
  `GatherNodes`, and the TOC loads `libs\LibKa0s\LibKa0s.xml` alone (`PartyFrameEnhanced.toc:31`).
