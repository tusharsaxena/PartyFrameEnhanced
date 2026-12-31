# Party Frame Enhanced: debug coverage, fix list (2026-12-31, second check)

Two rows, neither of which blocks a release. Both are caught errors that the two earlier checks did not list. The code they
describe has not changed; this time every `pcall` was read against its own line (`01_INVENTORY.md`, *Errors the addon
catches*). No line is unsafe and none is noise.

### DC-1 · say why an empowered cast has no stage marks

- **Id:** `DEBUG:missing:modules/CastBars.lua:readStages`. **Flow:** F4a, minor. **Rule:** debug-logging-§8, *Errors caught*
  and *Refusals and no-ops*. **Blocks:** no. **Clients:** Retail; the empowered settings are not on WoW Forever.
- **Where:** `modules/CastBars.lua:189` and `modules/CastBars.lua:190`.
- **Before:** when the client's stage call raises, or answers nothing for an empowered cast, no marks are drawn and no line
  says so. The error is dropped. Only a secret value has a line.
- **After:** `[Cast] empower stages refused (party1): <the client's words>` for a call that raises, and
  `[Cast] empower stages not given (party1): no stage marks` for no answer. Through `NS.DebugOnce`, with the error passed as
  it came.
- **How often:** once each until the console is cleared. Adds nothing to the counts of a normal session.
- **Test:** an empowered cast with a fake that raises, then with one that answers nothing: one line each, still one after a
  hundred casts, none with logging off.
- **Recommendation:** yes. Whether the client answers this call for party members has never been measured
  (`docs/midnight-quirks.md:458`), so a first report from play would have nothing to go on.

### DC-2 · name the real cause when the in-combat follow cannot be taken off a frame

- **Id:** `DEBUG:missing:modules/SecureFollow.lua:unwrapFrame`. **Flow:** F10, minor. **Rule:** debug-logging-§8, *Errors
  caught*. **Blocks:** no. **Clients:** both.
- **Where:** `modules/SecureFollow.lua:203`, and the line at `modules/SecureFollow.lua:218`.
- **Before:** when the client refuses the unwrap, the error is dropped and the frame is counted with the others:
  `[Follow] 5 wrap(s) left attached and gated off: another wrap is outermost`. No other addon was involved.
- **After:** the refused ones have their own line with the reason:
  `[Follow] 5 wrap(s) left attached and gated off: the client refused (<its words>)`. The present line stays for the frames
  another addon wrapped.
- **How often:** at most one line per stand-down. Adds nothing to the counts of a normal session.
- **Test:** a stand-down with a fake that refuses the unwrap: the new line and not the old one; with another addon's wrap
  outermost, the old line only; nothing with logging off.
- **Recommendation:** yes. As it stands the log blames another addon.

## For LibKa0s

Nothing new. `DEBUG:missing:LibKa0s/Schema.lua:logWrite`, from 2026-12-30, still reads the same in the vendored v1.152.0
(`libs/LibKa0s/Schema.lua:481`). It is reported as LibKa0s#186, open.

## Side findings

- The suite's fake database still does not call the profile-deleted callback, so `/pfe profile delete` leaves no line in the
  measuring run although it does in the game.
