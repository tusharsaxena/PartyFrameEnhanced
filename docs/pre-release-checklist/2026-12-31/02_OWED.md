# PartyFrameEnhanced: owed before the release, 2026-12-31

## The owner, in game

- **WIN-13** (B8), docs/smoke-tests.md:781, blank, new since 2.2.0. Retail and WoW Forever: the Tool window scale tooltip and the four windows it names.
- **REL-LOAD-1** (B7), docs/smoke-tests.md:1814. Retail and WoW Forever: log in, `/reload`, no Lua error. The recorded passes are of 2026-12-25, before the last tag.
  Run it on the build the answers below produce.
- Not blocking (W1), but reopened by this run: PREV-10 :417, PREV-11 :428, CAST-14 :537 on Retail; FOREVER-17 :1472, FOREVER-25 :1517 on WoW Forever.

No in-game performance capture is needed (B11).

## The owner, a decision

### Questions that block the release (B18, and through it B4 and B15)

- `DEBUG:unsafe:modules/TargetFrames.lua:logTarget` (modules/TargetFrames.lua:304): DC-1: test the target's name safely before logging it? *Recommended:* Yes. It can only matter with logging on, but that is when a player is helping with a bug.
- `DEBUG:unsafe:modules/SecureFollow.lua:onRefused` (modules/SecureFollow.lua:166): DC-2: keep the reason a frame refused the in-combat follow, and build no log text for it while logging is off? *Recommended:* Yes. Today the reason is lost unless logging was already on.
- `DEBUG:unsafe:core/Bus.lua:BusStandUp` (core/Bus.lua:96): DC-3: stop building the refused-event log line while logging is off? *Recommended:* Yes. No visible change.
- `DEBUG:missing:core/Database.lua:RunMigrations` (core/Database.lua:254): DC-4: keep the settings-upgrade lines from login and show them when logging is turned on? *Recommended:* Yes. Without it a log cannot say why settings changed after an update.
- `DEBUG:missing:modules/CastBars.lua:start` (modules/CastBars.lua:337): DC-5: log that a unit's cast bar shows, and that a cast event had nothing to show? *Recommended:* Yes, once per unit and not per cast. A missing cast bar is this addon's likeliest report.
- `DEBUG:missing:modules/UnitButtons.lua:Allowed` (modules/UnitButtons.lua:162): DC-6: log why a target or pet frame is not shown? *Recommended:* Yes, one line per feature when the reason changes.
- `DEBUG:missing:modules/Providers.lua:logResolve` (modules/Providers.lua:226): DC-7: say in the log why no party frames were found? *Recommended:* Yes. Everything attached disappears when this happens.
- `DEBUG:missing:settings/ElementRows.lua:RestoreDefaults` (settings/ElementRows.lua:259): DC-8: log that a page's Defaults also dropped the units' own styles? *Recommended:* Yes. Player settings are deleted here.

### Questions that change files

They do not block by themselves, but the verdict stays *blocked* while one is unanswered. `leave` closes one for this release. The
`DEAD:` and `README:` ones also clear B13 or B16.

- `PFE-40` (tests/test_disabled.lua:220): Should the disabled-state test fire every baseline event at its handler and prove each one was reached (05_EXECUTION_PLAN.md row 1, slash-commands-§7 and testing-§12, MUST, Low)? *Recommended:* Yes. It is a test-only change and it guards the rest.
- `PFE-39` (modules/Anchor.lua:311): Should the three free-placement holders get a settings mark and a right-click that open their own page, or a waiver row instead (05_EXECUTION_PLAN.md row 2, standalone-windows The drag strip's marks, MUST, Low)? *Recommended:* Yes, add the mark. The library already opens a named page and the icon is already shipped.
- `PFE-42` (docs/settings-panel.md:20): Should the four statements that have fallen behind the code be corrected (05_EXECUTION_PLAN.md row 3, documentation-§5 and documentation-§3, MUST, Low)? *Recommended:* Yes.
- `PFE-27` (docs/ARCHITECTURE.md:234): Should Taint Notes move out of docs/ARCHITECTURE.md into docs/taint.md to shorten the hub (05_EXECUTION_PLAN.md row 4, documentation-§3, SHOULD, Low)? *Recommended:* Yes, but it can wait: this is a SHOULD and nothing is wrong in the text.
- `PFE-41` (docs/settings-panel.md:302): Should docs/settings-panel.md gain its Fixed by design section from a settings coverage run (05_EXECUTION_PLAN.md row 5, options-ui-§27 and documentation-§3, MUST, Low)? *Recommended:* Yes, through /dev-copilot:wow-settings after this release, because the rows need your rulings.
- `SETTINGS:gap:docs/settings-panel.md:fixed-by-design` (docs/settings/2026-12-30/03_PROPOSAL.md:205): Should these 13 fixed looks and behaviors be written down as fixed by design: placing a free stack by drag only, how time and percent are written, where text sits, the icon size, the size of the shield, spark and stage marks, the game's own art for them, the 50% fade on classic party frames, the own range check's spells and pace, party-only display, left click only, the order of a free stack, the unlocked sample data, and when the skin picker opens? *Recommended:* Yes, adopt all 13. Name any row you would rather have as a setting.
- `SETTINGS:gap:modules/CastBars.lua:cast end timing` (modules/CastBars.lua:48): Should players be able to set how long an interrupted cast stays on its bar and how long a cast bar takes to fade out? *Recommended:* Yes, build both.
- `SETTINGS:gap:modules/Element.lua:raid marker size` (modules/Element.lua:202): Should the raid marker on target and pet frames get a size of its own? *Recommended:* Yes, build it.
- `SETTINGS:gap:settings/CastBars.lua:empower rows on Forever` (settings/CastBars.lua:55): Should Show empower stages and Empowered color disappear from the settings on WoW Forever, where no spell is empowered? *Recommended:* Yes, build it.
- `SETTINGS:words:General/All elements` (settings/General.lua:292): Should the wording and graying on General > All elements be fixed, including renaming Target health refresh (seconds) to Target health update interval (seconds)? *Recommended:* Yes, fix.
- `SETTINGS:words:Feature pages/General` (settings/CastBars.lua:40): Should the tooltips on the General tab of Cast Bars, Target Frames and Pet Frames be fixed? *Recommended:* Yes, fix.
- `SETTINGS:words:Feature pages/Size and position` (settings/ElementRows.lua:45): Should the ten tooltips on Size and position, shared by the three feature pages, be fixed? *Recommended:* Yes, fix.
- `SETTINGS:words:Feature pages/Bar` (settings/TargetFrames.lua:58): Should the Bar tab be fixed: the tooltips on the three feature pages, and graying the three reaction colors while Color NPCs by reaction is off? *Recommended:* Yes, fix.
- `SETTINGS:words:Feature pages/Text` (settings/CastBars.lua:74): Should the tooltips on the Text tab of the three feature pages be fixed? *Recommended:* Yes, fix.
- `SETTINGS:words:Cast Bars/Icon` (settings/CastBars.lua:88): Should the three tooltips on Cast Bars > Icon be fixed? *Recommended:* Yes, fix.
- `SETTINGS:words:Feature pages/Marker` (settings/TargetFrames.lua:89): Should the four tooltips on the Marker tab of Target Frames and Pet Frames be fixed? *Recommended:* Yes, fix.
- `DEBUG:missing:settings/Slash.lua:PROFILE_VERBS` (settings/Slash.lua:332): DC-9: log why a /pfe profile command was refused? *Recommended:* Yes, as the other commands do.
- `DEBUG:missing:modules/Anchor.lua:SavePosition` (modules/Anchor.lua:427): DC-10: log a dragged stack whose position could not be saved? *Recommended:* Yes.
- `DEBUG:missing:modules/Providers.lua:editModeCallback` (modules/Providers.lua:440): DC-11: show two login-time problems (Edit Mode's callback, the in-combat follow) when logging is turned on? *Recommended:* Yes. Both lines exist and can never be seen.
- `DEBUG:missing:modules/RangeFade.lua:logMode` (modules/RangeFade.lua:451): DC-12: log which spells the own range check uses, and when a copied fade is refused? *Recommended:* Yes.
- `DEBUG:missing:diagnostics:settings` (modules/Diagnostics.lua:98): DC-13: add the units' own styles to the report? *Recommended:* Yes. Without it one bar that looks different cannot be explained.
- `DEBUG:missing:diagnostics:rangefade` (modules/Diagnostics.lua:182): DC-14: add each unit's current fade to the report? *Recommended:* Yes. "Why is this one faded?" has no answer today; a log line per change would be too many.
- `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` (core/SkinSetup.lua:372): DC-15: say in the log that the first-run skin picker or skin notice waits for combat to end? *Recommended:* Yes.
- `DEBUG:noise:modules/UnitButtons.lua:ApplyDriver` (modules/UnitButtons.lua:65): DC-16: replace the ten per-button driver lines with one per feature? *Recommended:* Yes. They are about half of a normal log.
- `DEBUG:noise:modules/CastBars.lua:refreshShown` (modules/CastBars.lua:137): DC-17: log a hidden cast bar once per reason, not once per cast? *Recommended:* Yes. With "In combat only", every cast by the party outside combat writes a line.
- `SIM:2026-12-09:TS-4` (docs/test-sim/2026-12-30/03_FIX_LIST.md:26): Should unlocking while solo show placeholders for the whole party when the frames are attached, and not only for party member 1? *Recommended:* Leave it for this release. It is new drawing that has to be judged by eye on three frame systems, and Free placement already shows all five solo.
- `DEAD:core/Constants.lua:FONT_MONO_NAME` (core/Constants.lua:18): Should the unused constant FONT_MONO_NAME be removed? *Recommended:* Yes. It is one unused line.
- `README:players colored by class` (README.md:25 against defaults/Profile.lua:132 and modules/TargetFrames.lua:82-94): Should the README say that target frames color players by class only once Use class color is turned on? *Recommended:* Yes, correct the README. To have class color on by default instead, say so: that is a code change for the target frames' fill.
- `README:Tool window scale` (README.md:109 against settings/General.lua:324): Should the README mention the new Tool window scale setting? *Recommended:* Yes, add the sentence.

### Other

- `DEBUG:missing:LibKa0s/Schema.lua:logWrite` (libs/LibKa0s/Schema.lua:481): Report on LibKa0s that the log line for one unit's setting does not name the unit? *Recommended:* Yes, one low-severity issue. Nothing changes in this addon.
- tests/perf.lua:367 (B13): the comment says 925.9 bytes where the figure is now 1885.8. No question was saved for it, so it needs your word: correct
  the comment, or leave it.
- docs/debug.md:73 and :84 (B13) follow DC-4 and DC-17. A yes makes the text true. With *leave* or *no* on either, the docs step has to correct the text.
- Confirm the version, 2.3.0.
- Retail 120107 and Forever 16001 were read by the run. Nothing to do unless one looks wrong.
- Warnings to read: 12 older smoke checks (W1), 3 enhancement issues (W2), screenshots older than two small changes (W3), 4 Low deviations (W6), 9
  debug rows (W7). They are listed in 01_CHECKLIST.md.
- GitHub issue #17 is closed but still labeled `state:untriaged` (from the audit).

## A command

- `/dev-copilot:wow-pre-release PartyFrameEnhanced`, after the answers. It runs all of these:
  - B18 and W7: `/dev-copilot:wow-debug-coverage fix`, for the approved rows.
  - B13: `/dev-copilot:wow-apply-fixes` for `PFE-42` and the `DEAD:` constant, then `/dev-copilot:sync-docs`.
  - B16: `/dev-copilot:wow-readme apply`, for README.md:25 and README.md:109.
  - B4 and B15: `/dev-copilot:wow-automated-tests release=2.3.0 commit`.
- W3, if wanted: `/dev-copilot:wow-screenshot-showcase`.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply`, then `/dev-copilot:wow-release-checklist after-bump`.
- docs/testing.md:160 and docs/automated-tests/README.md:13 show `--release 2.2.0` as their example. The 2.2.0 re-check blocked on the same line.
