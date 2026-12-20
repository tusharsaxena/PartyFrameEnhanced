# 02 Candidates

From the CHANGELOG v1.136.0 and v1.137.0 blocks and the `Since` markers in the tag's `docs/api/`.

## A. Delivered on the copy

- Skin minor 20: a skin change paints only shown frames, hidden ones on show (cheaper switch, nothing to do here).
- Options minor 42 / OptionsScroll 14 / OptionsMedia 6: without `fontPreload = "idle"` the first settings show starts the stepped font preload instead of walking every face in one frame.
- OptionsSkinPicker 15 / Queue 4: the skin picker's list builds on its first open, stepped.
- DebugLog 26 / Diagnostics 18: the refresh of a page not on screen is stated (X-13); a long report can fill a step a frame once opted in.

## B. Host change required (adopt: PL-R-PartyFrameEnhanced)

The run's bundle (`01_AUDIT.md` section 5, the PFE row: settings tabs, banner, unlock; Bar/Text/Skin tabs estimated 8-38 ms) assigns these to steps 2-3 of this run:

- `fontPreload = "idle"` and `skinPickerWarm = "idle"` in the Options descriptor (X-7, X-8; `docs/api/Options` minor 42).
- `keep = true` on tabbed settings pages, `O.ViewSwitch` around rail switches, `O.ForgetTabs` where needed (X-1; OptionsTabbed 4).
- `RefreshScalars` / `RefreshPanel(ctx, false)` where only values moved (X-13, PFE row 6).
- `D:OpenTimer` around window opens and transitions, `D:WatchLongFrames(true)`, `{ "timing", D.TimingSection }` in diagnostics (LibKa0s#149; DebugLogTiming 1).
- `stepReports = true` and `D:CancelReport()` in standDown (X-9).
- `Stepper` for any build that can run past 5 ms a frame; `Stepper.WhenIdle` for login/PEW work nobody asked for (S-2).
- `tests/_kit/perf_budget.lua` scenarios, one per window and settings page (the rollout).

## C. Whole-module adoption

- `LibKa0s-ForeverDB-1.0` (scheduler, creatures): not applicable; this addon reads no ForeverDB data.
- `W.VirtualList`, `W.SearchBox`, `W.LoadingState`: no list window and no search box in this addon; deferred, out of scope for this run unless step 2-3 finds a list that builds a frame per row.
- Verdict, Feed, IconBrowser: not used; deferred, out of scope for this run.
