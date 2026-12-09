# 02 Candidates

Sources (Step 5): `git -C ../LibKa0s log --oneline v1.129.0..v1.130.0`, the tag's `CHANGELOG.md` block v1.130.0 (lines 13 to 114), the *What a consumer owes* line of each entry, the current Options page (`docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md`), the testkit page (`docs/api/testkit/version-73-docs.md`), and the gap rows that name this addon in Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/GAPS.md`: G-22, at its *Consumers* list, and G-23, at its *Consumers* list. Line numbers below are LibKa0s@v1.130.0 unless a file is named. The majors this addon looks up are listed in `01_DELTA.md` 3e.

## Class A: delivered on the copy, not offered

- **LG-13 (kit 73, G-23), CHANGELOG `:93-97`.** The prose gate skips `docs/seed-research/`, `docs/test-sim/` and `docs/settings-rework/`. This addon keeps both of the latter stores, and `docs/ARCHITECTURE.md:384-386` already names `settings-rework/<date>/` and `test-sim/<date>/` in its out-of-scope sentence, in documentation-§3's v2.129.0 list. No `skipDirs` waiver exists to delete (there is no `tests/prose_waivers.lua`). The G-23 consumer line for this addon is therefore met by the re-vendor alone. The prose self-test count moves 15 -> 16.
- **LG-05 (OptionsCompose 22, G-47), `:43-47`.** The composed *From skin* / *Use the skin's font* / *Use the skin's texture* tooltips name *the General page > Skin*. This addon composes `FontGroup` and `BarGroup` (`settings/ElementRows.lua:122`, `:149`) and picks up the words with no host edit. No smoke row or test quotes the old ones.
- **LG-09 (OptionsFlow 4, G-39), `:68-72`.** The no-subgroup-after-a-subsection report. Checked in `01_DELTA.md` 3g: no page here carries such a row, so the report stays silent.
- **LG-01 (Sim document correction), `:19-23`.** Docs only. This addon restates no Sim host contract: it builds no simulator, and its one Sim call is `Sim.Sample()`.
- **LG-03 (OptionsComposeMaster 2, G-11), `:31-35`.** It reaches only a `testModePath` host. This addon is `lockIsPreview` (`settings/General.lua:107`).

## Class B: host change required (candidates)

| # | Surface | Evidence | Files here | Blast radius | Recommendation |
|---|---|---|---|---|---|
| B1 | Kit 73: `Kit.installSecretValue(env)` reaching the mock env, and `Kit.expose` carrying `secret` / `reveal` / both installers (LG-12, G-22) | CHANGELOG `:87-91`; testkit page, *What changed* table; GAPS.md G-22 *Consumers* ("PartyFrameEnhanced: replace the mocks.issecretvalue nil dance ... and drop `Kit = Kit` from tests/run.lua") | `tests/run.lua`, `tests/test_castbars.lua`, `tests/test_petframes.lua`, `tests/test_targetframes.lua` | replaces test-only boilerplate. No addon code moves | **adopt**. GAPS names it for this addon. It removes three save/nil/restore dances and the hand-threaded kit table. |
| B2 | Options 41: `O.RefuseInCombat(kind, subject[, subject2])` (LG-07, G-37) | CHANGELOG `:56-60`; Options page `:2752`; WowAddonStandards `options-ui-§2` (MUST from LibKa0s v1.130.0) and anti-pattern #132 | `settings/General.lua` (the Reset-all press and its popup's `OnAccept`), `tests/test_optionssetup.lua`, `tests/test_surface_parity.lua` (comment), `docs/smoke-tests.md` (a new owed row) | additive: a refusal on a path that has none today | **adopt**. options-ui-§2 makes it a MUST owed from this re-vendor. Today the Reset-all popup can be accepted after a pull starts, and nothing refuses it. |
| B3 | Kit 73: `Kit.installSecretType(env)` (LG-12, G-22 point 3) | testkit page, `Kit.installSecretType(env)` row; GAPS.md G-22 *Verdict* item 3 | `tests/test_compat.lua` | additive cases only | **adopt**. `core/Compat.lua:74`, `:194` and `:210` each guard `IsSecret` and then test `type()`. `tests/test_compat.lua:16`'s stand-in secret is a table, so the type test alone already answers nil, and removing the guard leaves the suite green. A `type` shadow makes each guard provable, which matters for the comment at `:73` ("comparing a secret string with "" raises"). |
| B4 | OptionsCompose 22: `spec.needs` (LG-04, G-29) | CHANGELOG `:37-41`; Options page `:61-68`; options-ui-§21 *Dependent rows* (SHOULD) | `settings/ElementRows.lua` | wording on composed rows | **decline**. Every composed group here sits under its page's own *Enable ...* switch (Cast Bars, Target Frames, Pet Frames) and under no row-level switch. None of the dozens of hand rows on those tabs carries a tail for the page switch. The tails this addon writes name row-level parents (*Show raid marker*, *Color NPCs by reaction*, *Update health*), and none of those governs a composed group. A tail on the composed rows alone would make one tab disagree with itself. |
| B5 | OptionsHeader 2: `O.PageHeader{ layout }` (LG-06, G-36) | `:49-54` | none | additive | **decline**. No page-band `SimpleGroup` bridge exists. This addon never calls `PageHeader` (it appears only in the stub list `settings/OptionsSetup.lua:143`). |
| B6 | OptionsWidgets 48: `O.Section(ctx, label, { parent })` (LG-08, G-38) | `:62-66` | none | additive | **decline**. No bespoke AceGUI editor exists, and every heading is a schema subgroup. |
| B7 | Sim 8: `panel.close = "session"` (LG-02, G-21) | `:25-29` | none | additive | **decline**. No Sim instance and no step panel exist. The unlock preview is the test mode (preview-mode's *Exception*). |

## Class C: whole-module adoption

| # | Major | Evidence | Recommendation |
|---|---|---|---|
| C1 | `LibKa0s-Callout-1.0` minor 8, `opts.tag` (LG-10, G-16) | `:74-79` | **decline (settled)**. This addon draws no call-out and no toast, and the v1.129.0 bundle settled Callout as unadopted. Nothing in this release changes that. |
| C2 | `LibKa0s-WaypointArrow-1.0` minor 4, `sampleStrip` (LG-11, G-20) | `:81-85` | **decline (settled)**. A party-frame HUD has no waypoint arrow. |

The other majors this addon does not look up moved nothing in this range.
