# Settings rework 2026-12-09: lead approval

**Decision: approve-amended.**

The run lead's delegate made this call for the owner, under the owner's ruling in
`Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/00_PLAN.md`. It covers
[02_PROPOSAL.md](02_PROPOSAL.md), read against [01_INVENTORY.md](01_INVENTORY.md), the addon's
settings code, and the standard's options-ui section (v2.128.0). The proposal files are not changed.

## What was checked

- `settings/ElementRows.lua:66` and `:70` give both *Size and position* rows `subgroup = L["Placement"]`,
  and all three feature pages build that tab from this one function. The rename is one edit.
- `settings/General.lua:390` and `locales/enUS.lua:213` hold the General Defaults tooltip, "Restore
  every General setting on this profile to its addon default." That text does not say that the Skin
  tab is reset or that *Minimap button* is not.
- options-ui-§13 (Defaults bullet): the button's tooltip "says what it resets". G1 is a fix the
  standard requires. It is not a matter of taste.
- options-ui-§16 (XC-18, SHOULD) names the subsections *Size*, *Position*, then *Layer*. P1 adopts that
  wording.
- options-ui-§21 *Units* (MUST): "Pixels are '(px)'." The labels named in side finding S1 really do
  lack it (`locales/enUS.lua:89-94`, `:165`).

## Judgment

- **Does it make settings easier to find?** Yes, a little, which is all this panel needs. G1 tells the
  player what Defaults will wipe before they press it. P1 removes the third "placement" on a tab that
  already has *Free placement* as both a selector value and a heading.
- **Does it keep every schema path?** Yes. No row changes path, page, group or `order`.
  `defaults/Profile.lua` is not touched, so no migration is needed.
- **Does it break the standard or muscle memory?** No. No tab, page or row moves. The only visible
  changes are one heading's text and one tooltip's text.
- **Is it churn for its own sake?** No. It turns down the four moves it could have made (C3 to C6),
  each for a reason that holds up: ruling D-4 and options-ui-§22 for *Match party frame width*,
  parent-tab affinity and Defaults scope for the target refresh, the two-line tab floor for *Show
  shield*, and the one-row merge for *Frame strata*. I would have asked for that restraint anyway.

A plain "no-change" was ruled out because G1 fixes a MUST-level tooltip gap. Leaving it would knowingly
keep a Defaults button that wipes the skin without saying so.

## Amendments

1. **Fold S1 into Phase 2b (MUST).** Add "(px)" to every pixel label: *Width (px)*, *Height (px)*,
   *X offset (px)*, *Y offset (px)* and *Spacing (px)* on Size and position, on all three pages, and
   *X offset (px)* / *Y offset (px)* on the Marker tab (Target, Pet). The Marker tab already gives the
   object, so no "Marker" prefix is needed. Swap the locale keys in key order, drop the old keys, and
   grep for leftovers. The tooltips may keep "in pixels". The labels must not read "(in px)". This
   changes labels only, with no path and no migration. Update every test, `docs/settings-panel.md` and
   smoke step that quotes these labels.
2. **Fold S2 and S3 into Phase 2b.** S2: add the "Needs <parent>." tooltip line to *Icon side*
   ("Needs Show spell icon."), *Target health refresh (seconds)* ("Needs Update health.") and the three
   Marker dependents ("Needs Show raid marker."). Leave *Icon side* without a `disabledIf`, because
   adding one is a behavior change outside a wording pass. S3: change *Master alpha* to *Master
   opacity* in `docs/settings-panel.md:14`, `:32` and the `settings/General.lua:8` comment.
3. **D2: keep *Show shield* on the Icon tab.** This is the proposal's recommendation, for its T3
   reasons.
4. **Leave S4, S5 and S6 out of Phase 2b**, as the proposal recommends. S4 needs an owner re-ruling of
   D-4 against options-ui-§22. S5 and S6 wait on the standard.
5. **Keep G1's proposed tooltip text word for word.** If amendment 1 or 2 renames anything the tooltip
   quotes, quote the new label instead. As drafted it names only tabs and *Minimap button*, so it
   should not need to change.

The rest of the proposal is approved as written: G1, P1, the test, doc and smoke-record changes it
lists for Phase 2b, and the handling of PANEL-6's sign-off.
