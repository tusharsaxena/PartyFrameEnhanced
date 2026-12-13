Delta: LibKa0s v1.131.1 -> v1.131.1 (span: v1.131.1)

Written 2026-12-13 by RV-PFE, beside `../2026-12-13-v1.132.0/`. A records-only back-fill: the one tag this addon vendored without a bundle the audit counts. No code, library or kit file moved because of it.

## Listing

```sh
horizon=$(ls -1 docs/revendor | sort | head -1 | cut -c1-10)    # 2026-09-23
# the audit's walk over libs/LibKa0s and tests/_kit, plus the CLAUDE.md commits that roll the line
# -> vendored.txt; every docs/revendor/ bundle's tags -> recorded.txt
grep -vxF -f recorded.txt vendored.txt
```

Output:

```
v1.131.1
```

(The full script is revendor-libka0s Step 3h.)

v1.131.1 (library tag commit ba1af8e1) was vendored by `051ca04` (RV-1311: re-vendor LibKa0s v1.131.1), base v1.131.0, as the collection-wide hotfix sweep of 2026-12-12. It kept no bundle of its own. Minors that moved v1.131.0 -> v1.131.1: SimPanelRender 6 -> 7 (under `d.panel.close = "session"` the stop's unpin gives the step panel's close mark its header slot back). `git -C ../LibKa0s diff --stat v1.131.0 v1.131.1 -- LibKa0s testkit` lists that one file; the kit stayed at revision 74.
