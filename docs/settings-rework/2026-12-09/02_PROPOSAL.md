# Settings rework 2026-12-09: proposal

`/dev-copilot:wow-settings-rework`, Phase 2a (propose). Checked against the standard **v2.128.0**
and LibKa0s **v1.129.0**. The evidence is in [01_INVENTORY.md](01_INVENTORY.md). Phase 2b has not
run. The owner approves this proposal first, and the files here are frozen from that approval.

## 1. What is confusing now

| # | Row | Tab | What it really changes | Evidence |
|---|---|---|---|---|
| C1 | General's header **Defaults** | General (all tabs) | It resets Master controls, All elements **and the Skin tab**, but leaves *Minimap button* alone. Its tooltip says only "every General setting". | `settings/General.lua:390`, `:263-364`; `locales/enUS.lua:213`; `docs/settings-panel.md` *Resets* |
| C2 | the *Placement* heading | Size and position (all three feature pages) | It holds *Anchor mode* and *Match party frame width*. The standard's name for this subsection is *Position*. | `settings/ElementRows.lua:66-73`; options-ui-§16 (XC-18) |
| C3 | *Width* / *Match party frame width* | Size and position: Size / Placement | Both decide the element's width, and they sit one heading apart. | `settings/ElementRows.lua:59-73` |
| C4 | *Target health refresh (seconds)* | General → All elements → Health updates | It changes target frames only. | `modules/TargetFrames.lua` is its only reader |
| C5 | *Show shield* | Cast Bars → Icon | It draws on the bar's left end, not on the icon. Its partner, *Can't be interrupted color*, is on Bar. | `modules/Element.lua:187-190`; `modules/CastBars.lua:128-137` |
| C6 | *Frame strata* | General → All elements → Party frames | A lone strata row. The standard's *Layer* heading for it would be a one-row subsection. | options-ui-§16 strata bullet against options-ui-§7 one-row merge |

## 2. The proposed layout

Small, on purpose. The tab structure stays as it is on every page. Two changes are proposed.
**No schema path moves, no row changes page, and no tab is added or removed.**

### Landing page: unchanged (options-ui-§5)

### General: unchanged, apart from its Defaults tooltip

```
[ Master controls ][ All elements ][ Skin ]
Master controls   composed, unchanged
All elements      -- Party frames --   [Frame system][Include my own row] / [Fade with party frames][Frame strata]
                  -- Health updates -- [Update health][Target health refresh (seconds)]
Skin              the library's tab, unchanged
```

- **Change G1 (fixes C1): rewrite the General Defaults tooltip** so it lists what the button
  resets. Proposed text, a new locale key in the file's key order:
  *"Restore Master controls, All elements and the Skin tab on this profile to their addon defaults.
  Minimap button is not changed."*
  The old key goes in the same change. No suite case catches an unused locale key here, so Phase 2b
  greps for it. Rule: options-ui-§13
  (the Defaults tooltip says what it resets).
- *Target health refresh (seconds)* **stays** with *Update health* (C4: see trade-off T2).
- *Frame strata* **stays** under *Party frames* (C6: see trade-off T4 and the gap filed).

### Cast Bars, Target Frames, Pet Frames: one heading renamed

```
Size and position   -- Size --                      [Width][Height]
                    -- Position --                  [Anchor mode][Match party frame width]
                    -- Attached to party frames --  (shownWhen attached) [Anchor point][Party frame point] / [X offset][Y offset]
                    -- Free placement --            (shownWhen free)     [Growth direction][Spacing]
```

- **Change P1 (fixes C2): rename the subgroup *Placement* to *Position*.** It is one edit in
  `ElementRows.Position` (`settings/ElementRows.lua:66`, `:70`), and the three pages inherit it. The
  locale key `Placement` is swapped for `Position`, in key order. Rows, `order`, `shownWhen` and
  `disabledIf` are untouched. Rule: options-ui-§16 (XC-18, *Size*, *Position*, then *Layer*).
- *Match party frame width* **stays** in the selector's block (C3: see trade-off T1).
- *Show shield* **stays** on the Icon tab (C5: see trade-off T3). Every other tab is unchanged:
  General, Bar (Fill, palette, Background, Border), Text (Shown text, Font), Icon and Marker.

### Profiles: unchanged (options-ui-§3)

### What Phase 2b would touch

- `settings/General.lua:390` and `locales/enUS.lua` for G1.
- `settings/ElementRows.lua:66,70` and `locales/enUS.lua` for P1, plus the header comment
  (`settings/ElementRows.lua:39-44`).
- Tests:
  - `tests/test_optionssetup.lua:97`, `:132`, `:136` and the `:166` comment.
  - A strip-order case per changed page, which here means a case pinning the Size and position
    headings: *Size*, *Position*, then the switched blocks.
  - A case pinning General's Defaults tooltip.
- Docs:
  - `docs/settings-panel.md:118` (Placement → Position) and the *Resets* paragraph.
  - The `docs/smoke-tests.md` PANEL-6 step text (*then Placement* → *then Position*) and PANEL-5.
  - The test-case inventory, `docs/test-cases.md`, and the README badge if the count moves.

## 3. Why it stays inside the standard

| Rule | Check |
|---|---|
| Landing page, options-ui-§5 | Not touched. |
| General page and Master controls, options-ui-§15, anti-pattern #68 | Master controls stays the first tab, composed, with no host words. lockIsPreview and no Test mode row are already true and already pinned. No sim, so no *Sim mode* row. |
| Keybindings tab, options-ui-§20, anti-pattern #98 | Not owed: there is no `Bindings.xml`. |
| Profiles, options-ui-§3 | Not touched. |
| Tab strip, options-ui-§13, anti-pattern #69 | 3 and 5 tabs, within the eight-tab budget. Every row keeps its `group`. Each tab holds at least two lines. Defaults stays page-wide, and G1 makes its tooltip say what it resets, which §13's last bullet requires. |
| Subsection headings, options-ui-§7, anti-pattern #71 | *Position* does not restate its tab's name. ("Size and position" holds "position", but the subsection names a subject on that tab, which is XC-18's own pairing.) No subgroup is split, no one-row subsection is added, and the master switches stay unheaded. |
| Lazy options, options-ui-§4 | The page count is unchanged at 5 counting Profiles. This is already at the SHOULD threshold (side finding S5, gap filed). The proposal adds no page. |
| Labels, options-ui-§21 | *Position* is sentence case. G1 quotes each tab and row by its exact label. Location strings are unchanged: no page or tab is renamed, and the `> All elements` tail still resolves. |
| Hidden sections, options-ui-§22 | `shownWhen` blocks unchanged. |
| Class-color companion, options-ui-§17 | Composed blocks unchanged. |
| Reorder lists, options-ui-§18, anti-pattern #75 | No ordered list on the panel. |
| Skin tab, skinning-§3 | Stays last on General, with the library's words. |
| Test mode, preview-mode | `lockIsPreview`, unchanged. |
| Default keys, launcher | No bindings. |
| Defaults, savedvariables | No stored path moves and no migration. Neither change touches `defaults/Profile.lua`. |
| Case inventory and badge, testing | Regenerated in Phase 2b if the case count moves. |
| Doc homes, documentation | `docs/settings-panel.md` stays the panel's home. |

No change needs a deviation row.

## 4. Trade-offs

- **T1. Match party frame width stays in the selector's block (C3).** Moving it under *Size*, beside
  *Width*, would put both width inputs together. But then a row that applies only to *attached*
  would sit outside the selector's block, dimmed in free placement. options-ui-§22 frowns on that
  shape, and it is the reasoning behind ruling D-4 (`tests/test_optionssetup.lua:166`, ea6f8ff).
  *Width*'s tooltip already names the switch, on the same tab. **Choice: keep.**
- **T2. Target health refresh stays on the shared tab (C4).** It has a parent switch, *Update
  health*, that both features read, and the guideline is to keep a dependent row on its parent's tab.
  Moving it to Target Frames would also move it into Target Frames' Defaults: a General Defaults
  would then reset the switch and not the pace. **Choice: keep.** Side finding S2 adds its "Needs
  Update health." tooltip line.
- **T3. Show shield stays on the Icon tab (C5).** Moving it to Bar → Cast state colors would leave
  Icon with one line (*Show spell icon*, *Icon side*), below options-ui-§13's two-line SHOULD. Icon
  would then have to fold into another tab, and none fits: Bar is the fill's styled surface and Text
  is text. The shield is an icon texture, so the tab name holds. **Choice: keep.** It is an open
  decision (D2) in case the owner reads it differently.
- **T4. Frame strata keeps its place (C6).** A *Layer* subsection over one row breaks the one-row
  merge (options-ui-§7, SHOULD). Folding *Fade with party frames* into it would misname that row.
  The four *Party frames* rows are one subject: how the elements sit with the party frames.
  **Choice: keep, and file the standard gap.**
- **Defaults blast radius.** No row changes page, so no Defaults set changes. G1 only says out loud
  what General's Defaults already does. The Skin tab's rows on General's Defaults are cosmetic and
  cheap to redo. There is no costly user data on any page, since this addon keeps no imported lists
  or per-spec weights.
- **Cross-addon consistency.** *Position* matches the collection usage XC-18 settled on. The library
  drop-ins (Master controls, Skin, composed groups) keep their shared words.
- **Test churn.** Three assertions in `tests/test_optionssetup.lua` name `L["Placement"]`. The
  drawn-label case (`:126-140`) already renders both anchor modes, so it is not a first-tab-only
  case.
- **Smoke records.** PANEL-6 (signed off 2026-10-10) names *Placement* in its steps. It keeps its
  sign-off with the step text updated. It is not the page-layout row: no layout row changes shape,
  so no layout row owes a new sign-off. PANEL-5 is unaffected by G1, since only the tooltip text
  changes.

## 5. Side findings (reported, not changed)

| # | Rule | Finding | Evidence |
|---|---|---|---|
| S1 | options-ui-§21 *Units* (MUST) | Pixel labels carry no "(px)": *Width*, *Height*, *X offset*, *Y offset* (Size and position, all 3 pages), *Spacing*, and the Marker tab's *X offset* / *Y offset* (Target, Pet). Their tooltips say "in pixels". The fix is a label change only, with no migration. The 2026-12-08 audit did not catch it. | `locales/enUS.lua:89-94`; `settings/ElementRows.lua:59-92`; `settings/TargetFrames.lua:84-91`; `settings/PetFrames.lua:63-70` |
| S2 | options-ui-§21 *Dependent rows* (SHOULD) | These dependent rows' tooltips do not say "Needs <parent>.": *Icon side* (needs *Show spell icon*; no `disabledIf` either), *Target health refresh (seconds)* (needs *Update health*; it has `disabledIf`), and *Bar anchor point* / *X offset* / *Y offset* on Marker (need *Show raid marker*; they have `disabledIf`). | `settings/CastBars.lua:76-77`; `settings/General.lua:240`; `settings/TargetFrames.lua:79-91`; `settings/PetFrames.lua:58-70` |
| S3 | documentation-§5 (doc drift) | The panel draws *Master opacity*, the composer's label since compose minor 9 (`libs/LibKa0s/OptionsComposeMaster.lua:196`). The docs and comments still say *Master alpha*. | `docs/settings-panel.md:14` ("master scale / alpha"), `:32`; `settings/General.lua:8` |
| S4 | options-ui-§22 | *Match party frame width* is dimmed, not hidden, in free placement, by ruling D-4 (2026-09-19, ea6f8ff). That ruling predates §22 (v2.93.0). The row stays in the selector's block, which keeps it defensible, but nothing records D-4 against §22. | `settings/ElementRows.lua:70-73`; `tests/test_optionssetup.lua:166` |
| S5 | options-ui-§4 (SHOULD) | Counting Profiles there are 5 sub-pages, which is the threshold for a load-on-demand options addon. §4 itself says "None of the current Ka0s addons need this." A gap is filed. | `PartyFrameEnhanced.toc` settings block; options-ui-§4 |
| S6 | options-ui-§21 *Rows a Master row multiplies* (SHOULD) | *Width* / *Height* say "before Master scale" rather than the exact tail "Multiplied by Master scale on the General page > Master controls." This is arguable, since the bullet's examples are scale and opacity rows. | `locales/enUS.lua:93-94` |

S1 is the only MUST. If the owner says so, it fits Phase 2b's *Words* step at no extra structural
cost.

## 6. Open decisions

Each comes with a recommendation. Everything else above is decided.

- **D1. Approve G1 and P1 as the whole rework?** *Recommended: yes.* The panel needs no structural
  move.
- **D2. Show shield: keep on Icon (recommended), or move to Bar → Cast state colors** and fold *Show
  spell icon* / *Icon side* into it?
- **D3. Fold the side findings into Phase 2b?** *Recommended: S1 (MUST) and S2 and S3 (wording and
  docs) yes. S4, S5 and S6 no:* S4 needs the owner's re-ruling, and S5 and S6 wait on the standard.
