# 02 Candidates

Sources (Step 5): `git -C ../LibKa0s log --oneline v1.130.1..v1.131.0`, the tag's `CHANGELOG.md` block `## v1.131.0`, and the three API pages whose version moved: `docs/api/Perf/version-18.1.1.14-docs.md`, `docs/api/TooltipBlock/version-3-docs.md` and `docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.13.3.1.2.5.2-docs.md`. The run's `plan-data/items.tsv` pre-decides the scope: this re-vendor carries PF-LK-01, -02 and -04 and adopts nothing beyond them.

## Class A: delivered on the copy, not offered

- **PF-LK-01, Perf 18** (`docs/api/Perf/version-18.1.1.14-docs.md:25`). An empty capture's report prints `(no bucket fired)` under the bucket header, so a `/pfe perf` report with no bucket fired no longer reads as a truncated paste (this addon's capture 20261210-121508 was one of the two that triggered it). No host change.
- **PF-LK-04, OptionsSkinPicker 13 / OptionsSkinPickerQueue 3** (`docs/api/Options/version-...-docs.md:24-31`). A player's close of the skin picker on a profile with no stored skin settles it on the client's default. This addon's `get` already answers `Skin:DefaultSkin()` for a new profile (`01_DELTA.md` 3g), so the close already left WoW Forever worn on Forever and Ka0s Default on Retail, and still does. The re-vendor commit adds `tests/test_skin_picker.lua`'s case *a new profile closed with no choice wears and stores the client's default skin*, which drives the real window's close control on a new profile and passes under both kit clients.

## Class B: host change required

- **PF-LK-02, TooltipBlock 3's `perfParent`** (`docs/api/TooltipBlock/version-3-docs.md`; CHANGELOG `### The tooltip block's bracket states where it ran`). A host whose tooltip block runs inside one of its own buckets names that bucket. Not applicable: this addon builds no tooltip block (`01_DELTA.md` 3e), so there is nothing to pass a parent from.

The perf-parent fix this run owes this addon (castRender within castEvent, targetRender within targetTick) is item PF-PFE-01, on the addon's own `perf.Note` calls, and is not a library surface; it lands in its own commit.

## Class C: whole-module adoption

None new. No major was added in this range, so the unadopted-module picture is the v1.130.1 bundle's.
