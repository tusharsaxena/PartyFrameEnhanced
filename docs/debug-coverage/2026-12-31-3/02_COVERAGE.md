# Party Frame Enhanced: debug coverage, coverage and counts (2026-12-31, third check)

## Each flow against the output

| Flow | Trace | Report | Not covered |
|---|---|---|---|
| F1 upgrade | `[Migrate]` | identity (the two versions) | |
| F2 login | `[Init]`, `[Launcher]`, `[Provider]`, `[Follow]` | secure (follow) | |
| F3 party frames | `[Party]`, `[Provider]` | party, frames | |
| F4 cast bars | `[Cast]`, `[Combat]` | elements | each later cast, on purpose (`docs/debug.md`) |
| F4a stage marks | `[Cast]` with the cause | none | |
| F5 combat | `[Combat]`, `[Secure]` | identity, secure | |
| F6 target frames | `[Target]`, `[Secure]` | elements | |
| F7 pet frames | `[Pet]`, `[Secure]` | elements | |
| F8 range fade | `[Fade]` | rangefade | each member crossing the range, on purpose (`docs/debug.md`) |
| F9 placement | `[Anchor]` | placement | |
| F10 follow | `[Follow]` | secure | |
| F11 unlock | `[Preview]` | identity | |
| F12 settings | `[Set]` | settings, units | which unit a `[Set]` line is for (the library's, reported as LibKa0s#186) |
| F13 profiles | `[Profile]`, `[Set]` | identity | |
| F14 verbs | `[Cmd]` | none | |
| F15 off and on | `[Lifecycle]`, `[Bus]` | identity, events | |
| F16 skin picker | `[Skin]` | none | |
| F17, F19 settings window | `[Cfg]`, `[TIMING]` | timing | |
| F18 blocked action | `[Secure]` | secure | |

## Bug reports tried

The same seven as in the last bundle (the one closed bug that describes play, and the ones the addon's flows make
likely). CurseForge still has one player comment, which is feedback.

| Report | From the log and the report today |
|---|---|
| "Settings missing and errors on Forever" (#15) | Yes. The report names a missing library part and refused events, and an upgrade that ran is in the log. |
| "Nothing shows" | Yes. `[Provider] none:` gives the cause, and the hidden lines give each feature's. |
| "One member has no cast bar" | Yes. The unit's bar shows, is hidden for a named reason, or had a cast the client did not describe. With none of the three, no cast event came. |
| "The target or pet frames are gone" | Yes. `[Target] all not shown: not in a party`, and `why=` in the report. |
| "One member's elements are faded for no reason" | Yes, from a report made while it shows: `fade now:` beside the mode and the spells. |
| "One bar looks different from the others" | Yes. `units: castbar party2 barAlpha=0.5`. |
| "An empowered cast has no stage marks" | Yes. The client refused the stages, gave none, or gave a secret value, and the log says which. |

## The counts

Made headless, with the suite's fakes, by the script below. They are not counts from the game. The session is the one of the
three earlier bundles, step for step, and every count is what the last bundle recorded.

| | Retail | WoW Forever | 2026-12-31, second check |
|---|---|---|---|
| Lines in a normal session (steps 1 to 3) | 239 | 239 | 239 |
| Of those, driver lines | 40 | 40 | 40 |
| Lines in the steady state (step 4, nine paths of 100 passes) | 2, one edge each | 2, the same | 2 |
| Lines in the report, running | 82 of 1200 | 82 of 1200 | 82 |
| Lines in the report, stood down | 72 | 72 | 72 |
| Lines written with logging off | 0 | 0 | 0 |
| Texts formatted for a debug line with logging off | 0 | 0 | 0 |

The two steady lines come from the first cast of each hundred: party1's bar shows again after step 2i hid it, and then it
is hidden for a reason. The ninety-nine after each write nothing.

The off count sees `string.format`, `table.concat` and `tostring` called from the addon's own files. The entries it prints in
`modules/Element.lua` build the key that tells whether an element needs restyling, and those in `settings/Slash.lua` are chat
answers; none is a debug line.

```text
report lines that name party2's own bar opacity: 1
== logging on
    0  1a login and enable, an older store upgraded (logging is always off here)
    6  1b debug on
    5  1c a loading screen, solo
   12  2a joined a party
    1  2b a cast shown to its end
    1  2c a cast interrupted
    1  2d a cast event, no cast to read
    8  2e party3's frame goes
    1  2f party3 casts, no frame
    6  2g party3's frame is back
    5  2h visibility in combat only
    1  2i a cast out of combat, hidden
    3  2j visibility always
    2  2k party1 targets
    2  2l party1 drops the target
    1  2m a pet out
    1  2n the pet gone
    2  2o own range check on
    0  2p party2 out of range
    2  2q copy party frame
    3  2r target frames off
    2  2s target frames on
   10  2t pinned to EllesmereUI, not installed
    8  2u frame system Automatic
    3  2v combat entered
    7  2w re-sorted in combat
    1  2x unlock refused in combat
    4  2y combat left
    6  2z unlocked in the party
    8  2aa locked
    2  2ab cast bars placed freely
    6  2ac unlocked
    1  2ad stack dragged
    9  2ae locked, positions reset
    2  2af attached again
   11  2ag the party became a raid
   13  2ah unlocked outside a party (stand-in)
   12  2ai locked
   11  2aj a party again
    1  3a settings opened
    4  3b the four pages shown
    5  3c a setting changed
    1  3d one unit's own style
    0  3e the page's Defaults drops 1 unit style
    1  3f unknown verb
   11  3g profile created
    1  3h profile new, name taken (refused)
   12  3i profile switched
    1  3j delete the current profile (refused)
    1  3k copy a missing profile (refused)
    0  3l profile deleted
   10  3m stand-down
    1  3n a verb while disabled (refused)
   11  3o stand-up
    1  4a 100 casts shown
    1  4b 100 casts, hidden for one reason
    0  4c 100 target events, same target
    0  4d 100 health ticks
    0  4e 100 pet health events
    0  4f 100 roster updates, same party
    0  4g 100 placement passes
    0  4h 100 visibility passes
    0  4i 100 own range ticks
   19  5a (apart) disabled in combat
    3  5b (apart) combat over, the held work done
of the normal session, driver lines: 40, stack lines: 0
normal session: 239   steady state: 2
report: 82  (Diag 19, State 5, Set 8, Party 6, Frames 8, Place 3, Elem 15, Fade 4, Secure 5, Events 3, TIMING 6)
report, stood down: 72  (Diag 19, State 5, Set 8, Party 6, Frames 1, Place 3, Elem 15, Fade 1, Secure 5, Events 3, TIMING 6)
report lines that name party2's own bar opacity: 1
== logging off: 0 lines written
  1020  modules/Element.lua:273
  1020  modules/Element.lua:274
  1020  modules/Element.lua:280
   765  modules/Element.lua:281
   765  modules/Element.lua:282
   765  modules/Element.lua:283
   510  modules/Element.lua:284
   765  modules/Element.lua:285
   255  modules/Element.lua:286
     1  settings/Slash.lua:341
     1  settings/Slash.lua:344
     1  settings/Slash.lua:351
     1  settings/Slash.lua:362
```

The output is the same for both clients.

A hundred empowered casts for each answer and one stand-down were played apart, on Retail, with fakes that refuse. Both ends
now say why, once:

```text
-- 100 casts, stages given marks=2
   [Cast] party1 bar shows (empower)
-- 100 casts, stages call raises marks=0
   [Cast] empower stages refused (party1): client says no
   [Cast] party1 bar shows (empower)
-- 100 casts, stages nil marks=0
   [Cast] empower stages not given (party1): no stage marks
   [Cast] party1 bar shows (empower)
-- stand-down, every unwrap raises
   [Set] enabled = false
   [Lifecycle] stood down: added disabled (holds: disabled)
   [Fade] off, listening no, 5 frame(s) hooked
   [Cast] listening for 0 unit(s)
   [Secure] Target: 5 driver(s) released
   [Secure] Pet: 5 driver(s) released
   [Follow] 5 wrap(s) left attached and gated off: the client refused (client says no)
```

**Not measured by the script, played by the suite** (`tests/test_debug_reasons.lua`): a frame or an event the client refuses, a
refused opacity, the page's own Defaults button, the skin picker held for combat, a class with spells. **Not measured at
all:** a real secret value; the line for a deleted profile, which AceDB's callback writes and the fake does not call; the
minimap button (the fake has no LibDataBroker); the lines for the level each unit's elements stack at, which the fakes never
change; page times and long frames, which need the game's clock. Those were read in the source, and the smoke checks DIAG-22
to DIAG-28 cover what the game alone can show.

## The measuring script

Run from the addon's root: `ka0s-bounded lua <path>/measure.lua`, with `verbose` to see the lines, and with
`KA0S_KIT_CLIENT=forever` for WoW Forever (leave it unset for Retail). It is not kept in the repository as a file.

```lua
-- measure.lua: one normal session of Party Frame Enhanced with debug logging on, then off (fakes throughout).
-- Run from the addon's root: ka0s-bounded lua <this file> [verbose]; KA0S_KIT_CLIENT=forever for WoW Forever.
local VERBOSE = arg and arg[1] == "verbose"
local Loader = dofile("tests/_kit/loader.lua")
local buildMocks = dofile("tests/wow_mock.lua")
Loader.addonName = "PartyFrameEnhanced"
local realPrint = print
local real = { format = string.format, concat = table.concat, tostring = tostring }
local built                                   -- "file:line" -> calls, while counting
local function hook(tbl, name)
  tbl[name] = function(...)
    if built then
      local i = debug.getinfo(2, "Sl")
      local src = i and i.source or ""
      if src:find("core/", 1, true) or src:find("modules/", 1, true) or src:find("settings/", 1, true) then
        local k = src:gsub("^@", "") .. ":" .. i.currentline
        built[k] = (built[k] or 0) + 1
      end
    end
    return real[name](...)
  end
end

local function session(on)
  local M, NS = buildMocks(), {}
  M.print = function() end
  M.DEFAULT_CHAT_FRAME.AddMessage = function() end
  M.__context.inGroup, M.__context.inRaid = false, false
  Loader.loadAll(Loader.xmlFiles("libs/LibKa0s/LibKa0s.xml"), NS, M)
  Loader.loadAll(Loader.tocFiles("PartyFrameEnhanced.toc"), NS, M)
  -- An older saved store, so the settings ladder has work.
  _G.PartyFrameEnhancedDB = { global = { schemaVersion = 6 },
    profiles = { Default = { general = { rangeFade = false }, skin = { pickerSeen = true } } } }
  M.PartyFrameEnhancedDB = _G.PartyFrameEnhancedDB
  local buf, steps, last = NS.DebugLog.buffer, {}, 0
  local function step(name)
    steps[#steps + 1] = { name = name, n = #buf - last, from = last + 1, to = #buf }
    last = #buf
  end
  local function settle() for _ = 1, 4 do if M.__fireTimers() == 0 then break end end; M.__runStateDrivers() end
  local function slash(s) NS.Slash:OnSlash(s); settle() end
  local function ev(e, ...) M.__fireEvent(e, ...); settle() end
  local function set(p, v) NS.SetByPath(p, v); settle() end
  local combat = false
  M.UnitAffectingCombat = function() return combat end
  M.InCombatLockdown = function() return combat end
  -- Blizzard's raid-style party frames, hidden while solo.
  local cpf = M.CreateFrame("Frame", "CompactPartyFrame"); cpf:Hide()
  cpf.memberUnitFrames = {}
  for i, unit in ipairs({ "player", "party1", "party2", "party3", "party4" }) do
    local f = M.CreateFrame("Button"); rawset(f, "unit", unit); f:Show(); cpf.memberUnitFrames[i] = f
  end
  M.CompactPartyFrame = cpf
  M.EditModeManagerFrame = { UseRaidStylePartyFrames = function() return true end }
  local mem = cpf.memberUnitFrames
  built = (not on) and {} or nil

  NS:InitDB(); NS.addon:OnEnable(); settle(); step("1a login and enable, an older store upgraded (logging is always off here)")
  if on then slash("debug on") end; step("1b debug on")
  ev("PLAYER_ENTERING_WORLD", false, false); step("1c a loading screen, solo")
  local function party(yes, raid)
    M.__context.inGroup, M.__context.inRaid = yes, raid or false
    if yes and not raid then cpf:Show() else cpf:Hide() end
    ev("GROUP_ROSTER_UPDATE")
  end
  party(true); step("2a joined a party")
  local bar = NS.CastBars.__bars
  local function cast(unit) M.__casts[unit] = { kind = "cast", name = "Heal", remaining = 1, total = 2 }; bar[unit]:__fire("OnEvent", "UNIT_SPELLCAST_START", unit) end
  local function finish(unit, e)
    M.__casts[unit] = nil; bar[unit]:__fire("OnEvent", e or "UNIT_SPELLCAST_STOP", unit)
    local up = bar[unit]:GetScript("OnUpdate")
    for _ = 1, 4 do if up then up(bar[unit], 1) end end
  end
  cast("party1"); finish("party1"); step("2b a cast shown to its end")
  cast("party1"); finish("party1", "UNIT_SPELLCAST_INTERRUPTED"); step("2c a cast interrupted")
  M.__casts.party1 = nil; bar.party1:__fire("OnEvent", "UNIT_SPELLCAST_START", "party1"); step("2d a cast event, no cast to read")
  mem[4]:Hide(); NS.Providers.Request(); settle(); step("2e party3's frame goes")
  cast("party3"); finish("party3"); step("2f party3 casts, no frame")
  mem[4]:Show(); NS.Providers.Request(); settle(); step("2g party3's frame is back")
  slash("set visibility inCombat"); step("2h visibility in combat only")
  cast("party1"); finish("party1"); step("2i a cast out of combat, hidden")
  slash("set visibility always"); step("2j visibility always")
  local tb, pb = NS.TargetFrames.__buttons, NS.PetFrames.__buttons
  M.__units.party1target = { name = "Boar", health = 5, healthMax = 10, reaction = 2 }
  tb.party1:__fire("OnEvent", "UNIT_TARGET", "party1"); settle(); step("2k party1 targets")
  M.__units.party1target = { exists = false }; tb.party1:__fire("OnEvent", "UNIT_TARGET", "party1"); settle(); step("2l party1 drops the target")
  M.__units.partypet2 = { name = "Wolf" }; pb.party2:__fire("OnEvent", "UNIT_PET", "party2"); step("2m a pet out")
  M.__units.partypet2 = { exists = false }; pb.party2:__fire("OnEvent", "UNIT_PET", "party2"); step("2n the pet gone")
  slash("set general.rangeFadeMode own"); step("2o own range check on")
  M.UnitInRange = function(u) return u ~= "party2", true end
  ev("UNIT_IN_RANGE_UPDATE", "party2"); step("2p party2 out of range")
  slash("set general.rangeFadeMode copy"); step("2q copy party frame")
  slash("set target.enabled false"); step("2r target frames off")
  slash("set target.enabled true"); step("2s target frames on")
  slash("set general.provider ellesmere"); step("2t pinned to EllesmereUI, not installed")
  slash("set general.provider auto"); step("2u frame system Automatic")
  combat = true; ev("PLAYER_REGEN_DISABLED"); step("2v combat entered")
  rawset(mem[2], "unit", "party2"); rawset(mem[3], "unit", "party1"); NS.Providers.Request(); settle(); step("2w re-sorted in combat")
  slash("unlock"); step("2x unlock refused in combat")
  combat = false; ev("PLAYER_REGEN_ENABLED"); step("2y combat left")
  slash("unlock"); step("2z unlocked in the party")
  slash("lock"); step("2aa locked")
  slash("set castbar.anchorMode free"); step("2ab cast bars placed freely")
  slash("unlock"); step("2ac unlocked")
  local h = NS.Anchor.__features.castbar.holder
  rawset(h, "GetPoint", function() return "TOPLEFT", nil, "TOPLEFT", 40, -60 end); h:__fire("OnDragStop"); rawset(h, "GetPoint", nil); step("2ad stack dragged")
  slash("lock"); slash("resetposition"); step("2ae locked, positions reset")
  slash("set castbar.anchorMode attached"); step("2af attached again")
  party(true, true); step("2ag the party became a raid")
  slash("unlock"); step("2ah unlocked outside a party (stand-in)")
  slash("lock"); step("2ai locked")
  party(true); step("2aj a party again")
  NS.OpenOptionsPanel(); settle(); step("3a settings opened")
  for _, n in ipairs({ "General", "Cast Bars", "Target Frames", "Pet Frames" }) do
    local p = M.__subcategories and M.__subcategories[n]
    if p then p:Show(); p:__fire("OnShow"); settle() end
  end
  step("3b the four pages shown")
  slash("set castbar.height 20"); step("3c a setting changed")
  NS.SetByPath("castbar.barAlpha", 0.5, "party2"); settle(); step("3d one unit's own style")
  local dropped = NS.UnitStyle.ClearAll("castbar"); step("3e the page's Defaults drops " .. dropped .. " unit style")
  slash("nosuchverb"); step("3f unknown verb")
  slash("profile new Alt"); step("3g profile created")
  slash("profile new Alt"); step("3h profile new, name taken (refused)")
  slash("profile use Default"); step("3i profile switched")
  slash("profile delete Default"); step("3j delete the current profile (refused)")
  slash("profile copy Nope"); step("3k copy a missing profile (refused)")
  slash("profile delete Alt"); step("3l profile deleted")
  slash("disable"); step("3m stand-down")
  slash("unlock"); step("3n a verb while disabled (refused)")
  slash("enable"); step("3o stand-up")
  local normal = #buf
  for _ = 1, 100 do cast("party1"); finish("party1") end; step("4a 100 casts shown")
  slash("set visibility inCombat"); last = #buf
  for _ = 1, 100 do cast("party1"); finish("party1") end; step("4b 100 casts, hidden for one reason")
  slash("set visibility always"); last = #buf
  M.__units.party1target = { name = "Boar", health = 5, healthMax = 10 }; tb.party1:__fire("OnEvent", "UNIT_TARGET", "party1"); settle(); last = #buf
  for _ = 1, 100 do tb.party1:__fire("OnEvent", "UNIT_TARGET", "party1") end; step("4c 100 target events, same target")
  for _ = 1, 100 do NS.TargetFrames.__tick() end; step("4d 100 health ticks")
  for _ = 1, 100 do pb.party1:__fire("OnEvent", "UNIT_HEALTH", "partypet1") end; step("4e 100 pet health events")
  for _ = 1, 100 do ev("GROUP_ROSTER_UPDATE") end; step("4f 100 roster updates, same party")
  for _ = 1, 100 do NS.bus:SendMessage(NS.MSG.LAYOUT) end; step("4g 100 placement passes")
  for _ = 1, 100 do NS.PublishVisibility() end; step("4h 100 visibility passes")
  slash("set general.rangeFadeMode own"); last = #buf
  for _ = 1, 100 do NS.RangeFade.__tick() end; step("4i 100 own range ticks")
  slash("set general.rangeFadeMode copy"); last = #buf
  local eager = built; built = nil
  combat = true; ev("PLAYER_REGEN_DISABLED"); last = #buf
  slash("disable"); step("5a (apart) disabled in combat")
  combat = false; ev("PLAYER_REGEN_ENABLED"); step("5b (apart) combat over, the held work done")
  slash("enable"); last = #buf
  -- Apart: how many report lines name a style one unit was given.
  NS.SetByPath("castbar.barAlpha", 0.5, "party2")
  local named = 0
  for _, l in ipairs(NS.DebugLog:BuildDiagnostics().lines) do if l[2]:find("0.5", 1, true) and l[1] == "Set" then named = named + 1 end end
  realPrint("report lines that name party2's own bar opacity: " .. named)
  NS.UnitStyle.ClearAll("castbar")
  return NS, steps, buf, normal, eager, M
end

hook(string, "format"); hook(table, "concat"); hook(_G, "tostring")
local NS, steps, buf, normal = session(true)
realPrint("== logging on")
local steady = 0
for _, s in ipairs(steps) do
  realPrint(real.format("%5d  %s", s.n, s.name))
  if s.name:sub(1, 1) == "4" then steady = steady + s.n end
  if VERBOSE then for i = s.from, math.min(s.to, s.from + 13) do realPrint("         " .. buf[i]) end end
end
local drivers, stacks = 0, 0
for i = 1, normal do
  if buf[i]:find(" driver", 1, true) then drivers = drivers + 1 end
  if buf[i]:find(" stacks at ", 1, true) or buf[i]:find(" holder at ", 1, true) then stacks = stacks + 1 end
end
realPrint("of the normal session, driver lines: " .. drivers .. ", stack lines: " .. stacks)
realPrint("normal session: " .. normal .. "   steady state: " .. steady)
for _, down in ipairs({ false, true }) do
  if down then NS.SetByPath("enabled", false) end
  local r, per, order = NS.DebugLog:BuildDiagnostics(), {}, {}
  for _, l in ipairs(r.lines) do
    local tag = l[1]
    if not per[tag] then per[tag] = 0; order[#order + 1] = tag end
    per[tag] = per[tag] + 1
  end
  local out = {}
  for _, t in ipairs(order) do out[#out + 1] = t .. " " .. per[t] end
  realPrint((down and "report, stood down: " or "report: ") .. #r.lines .. "  (" .. real.concat(out, ", ") .. ")")
end
local _, _, off, _, eager = session(false)
realPrint("== logging off: " .. #off .. " lines written")
local keys = {}
for k in pairs(eager) do keys[#keys + 1] = k end
table.sort(keys)
for _, k in ipairs(keys) do realPrint(real.format("%6d  %s", eager[k], k)) end
```
