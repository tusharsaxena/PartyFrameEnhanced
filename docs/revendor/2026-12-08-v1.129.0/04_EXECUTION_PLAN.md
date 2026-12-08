# 04 Execution plan

One commit per adopted candidate, each gated (luacheck 0/0, `lua tests/run.lua` and `KA0S_KIT_CLIENT=forever lua tests/run.lua` green, through `ka0s-bounded`).

| Candidate | Files | Test written first | Proving assertion | Commit |
|---|---|---|---|---|
| B1 | `core/SkinSetup.lua`, `docs/schema.md`, `tests/test_surface_parity.lua` (comment) | `tests/test_skin_picker.lua`: "Skin notice: in combat it arms one retry, and the retry claims the notice once combat ends" and "the stand-down puts out an armed retry", green on the old block | one timer for two asks in combat; `global.skinNotice` equals `SKIN_NOTICE_VERSION` after combat; zero timers after `NS.HideSkinPicker`; test_disabled's PFE-1 cases stay green | `be76fa2` |
| B2 | `settings/Slash.lua`, `modules/Preview.lua`, `locales/enUS.lua`, `tests/skin_facts.lua`, `docs/slash-dispatch.md`, `docs/smoke-tests.md` (DIAG-18) | `tests/test_disabled.lua`: "under the perf hold alone a feature verb prints the perf line and writes nothing", red on the old wording | one chat line carrying `PerfHeldLine()` (pinned to `PERF_HELD_LINE` by `T.assertLibraryConstant`), zero SavedVariables writes, `locked` unchanged, a live verb still answers, the disabled line under both holds; test_preview_standin holds the seam's line to the gate's | `352a9fe` |
| B3 | `modules/StandIn.lua` | none new: test_standin's "(test) mark reads the skin's text.muted" already pins the bytes under two skins | the escaped mark's `|cffRRGGBB` equals the hand formula's | `b648152` |
