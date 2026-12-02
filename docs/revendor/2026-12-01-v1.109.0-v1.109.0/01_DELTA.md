Delta: LibKa0s v1.109.0 -> v1.109.0 (span: v1.109.0)

Written 2026-12-01 by RV124-PFE, beside `../2026-12-01-v1.124.0/`. A records-only back-fill: the one tag this addon vendored without a bundle the audit counts. No code, library or kit file moved because of it.

## Listing

```sh
horizon=$(ls -1 docs/revendor | sort | head -1 | cut -c1-10)    # 2026-09-23
# the audit's walk over libs/LibKa0s and tests/_kit, plus the CLAUDE.md commits that roll the line
# -> vendored.txt; every docs/revendor/ bundle's tags -> recorded.txt
grep -vxF -f recorded.txt vendored.txt
```

Output:

```
v1.109.0
```

(The full script is revendor-libka0s Step 3h.)

v1.109.0 (library tag commit d5b62f35) was vendored by `ccedfa7` (FU-RV-PFE: Re-vendor LibKa0s v1.109.0 (kit revision 59) and standard v2.117.0), base v1.108.0, and re-cut by `c8d6280` (Compat.lua minor 5 and Sim.lua minor 4 from the re-cut tag). It kept no bundle of its own; `../2026-11-24-v1.112.0/` names it as its base, which the audit reads as v1.112.0 alone. Minors that moved v1.108.0 -> v1.109.0: Compat 4 -> 5, Callout 5 -> 6, CalloutRoute (new) 1, CalloutSound (new) 1, SkinPaintControls 19 -> 20, SkinPaintNav (new) 1, OptionsCompose 20 -> 21, OptionsComposeMaster (new) 1, Sim 3 -> 4; kit 58 -> 59.
