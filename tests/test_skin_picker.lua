-- tests/test_skin_picker.lua — the first-run skin picker on this addon's seam (core/SkinSetup.lua;
-- LibKa0s OptionsSkinPicker 1, LibKa0s#64), and the Profiles page's AceGUI tree painted for this
-- owner (settings/Profiles.lua, NS.SkinPaintAceTree).
--
-- What this addon owes the picker, and nothing the library pins itself (LootHistory's
-- tests/test_skin_picker.lua is the shape): the spec it hands O.SkinPicker (its owner, its two
-- seams, the Skin tab's page and key, the eye, the close); WHEN it shows (a profile whose
-- `skin.pickerSeen` is false, once after the login or reload entry and after every profile event,
-- never while the addon stands down, held through combat); that only the player's close marks it
-- seen; and that the eye is this addon's preview, the unlock. The trigger cases spy on
-- O.SkinPicker; the window cases drive the library's real one.
--
-- Leaves the harness on Ka0s Default, the picker down and marked unseen, the elements locked.

local T = _G.PFE_TEST
local NS, mocks = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local O = NS.Helpers
local Skin = mocks.LibStub("LibKa0s-Skin-1.0")
local OWNER = "PartyFrameEnhanced"
local PATH = "skin.pickerSeen"

local function settle()
  while mocks.__fireTimers() > 0 do end
end

local function quietly(fn)
  local cf = mocks.DEFAULT_CHAT_FRAME
  local add = cf.AddMessage
  cf.AddMessage = function() end
  local ok, err = pcall(fn)
  cf.AddMessage = add
  if not ok then error(err, 0) end
end

--- Run `fn(calls)` with O.SkinPicker replaced by a recorder: each call's spec, in order.
local function spying(fn)
  local real = O.SkinPicker
  local calls = {}
  O.SkinPicker = function(spec)
    calls[#calls + 1] = spec
    return { spy = true }
  end
  local ok, err = pcall(fn, calls)
  O.SkinPicker = real
  if not ok then error(err, 0) end
end

--- The picker down (quietly), this profile's key back to false and Ka0s Default worn, whatever
--- `fn` raised.
local function clean(fn)
  return function()
    local ok, err = pcall(function()
      quietly(function()
        NS.HideSkinPicker()
        NS.SetByPath(PATH, false)
        fn()
      end)
    end)
    quietly(function()
      NS.HideSkinPicker()
      if NS.db:GetCurrentProfile() ~= "Default" then NS.db:SetProfile("Default") end
      NS.HideSkinPicker()
      NS.SetByPath(PATH, false)
      NS.WriteSkinChoice("ka0s", "ka0s")
      Skin:SetChoice(OWNER, "ka0s", "ka0s")
      if NS.GetSetting("locked") ~= true then NS.SetByPath("locked", true) end
      settle()
    end)
    if not ok then error(err, 0) end
  end
end

-- ── the key and the spec ─────────────────────────────────────────────────────────────────────

test("Skin picker: the spec names this owner, its seams, the Skin tab and the eye", function()
  -- red under: a set that is not the write seam (a pick would never reach the profile), or a page
  -- or tab key O.SelectTab does not know (the gear would open the panel on the wrong tab).
  local spec = NS.SkinPickerSpec()
  assertEqual(spec.owner, OWNER)
  assertTrue(rawequal(spec.get, NS.SkinChoice), "get is the read seam")
  assertTrue(rawequal(spec.set, NS.WriteSkinChoice), "set is the write seam")
  assertEqual(spec.page, "general")
  assertEqual(spec.tab, "Appearance", "the Skin tab's key")
  assertTrue(O.__panelFor("general") ~= nil, "\"general\" is a page O.SelectTab finds")
  assertEqual(spec.onPreview, nil, "the one-shot eye is gone (spec.preview replaces it)")
  local pv = spec.preview
  assertTrue(type(pv) == "table", "spec.preview, the picker's preview contract")
  assertEqual(pv.mode, "unlock", "this addon's preview is its unlocked view")
  for _, k in ipairs({ "enter", "exit", "isActive", "isShown" }) do
    assertEqual(type(pv[k]), "function", "spec.preview." .. k)
  end
  assertEqual(type(spec.onClose), "function")
end)

-- ── when it shows ────────────────────────────────────────────────────────────────────────────

test("Skin picker: an unseen profile shows it; a seen one does not", clean(function()
  spying(function(calls)
    NS.MaybeShowSkinPicker()
    assertEqual(#calls, 1, "pickerSeen false: the picker shows")
    assertEqual(calls[1].owner, OWNER)
    NS.SetByPath(PATH, true)
    NS.MaybeShowSkinPicker()
    assertEqual(#calls, 1, "pickerSeen true: it does not show again")
  end)
end))

test("Skin picker: the login or reload entry lights a two-second fuse; a zone change does not", clean(function()
  -- red under: dropping the call from addon:OnEnterWorld, or calling it on every zone change.
  spying(function(calls)
    NS.addon:OnEnterWorld("PLAYER_ENTERING_WORLD", false, false)
    settle()
    assertEqual(#calls, 0, "a zone change shows nothing")
    NS.addon:OnEnterWorld("PLAYER_ENTERING_WORLD", true, false)
    NS.addon:OnEnterWorld("PLAYER_ENTERING_WORLD", false, true)
    assertEqual(#calls, 0, "nothing before the fuse burns")
    settle()
    assertEqual(#calls, 1, "the login fuse shows the picker, once for two entries")
  end)
end))

test("Skin picker: the stand-down puts out a lit fuse", clean(function()
  spying(function(calls)
    NS.addon:OnEnterWorld("PLAYER_ENTERING_WORLD", true, false)
    NS.SetByPath("enabled", false)
    local ok, err = pcall(function()
      assertTrue(NS.IsStoodDown(), "the switch stood the addon down")
      settle()
      assertEqual(#calls, 0, "a stood-down addon's fuse shows nothing")
    end)
    NS.SetByPath("enabled", true)
    settle()
    if not ok then error(err, 0) end
  end)
end))

test("Skin picker: in combat a start waits for PLAYER_REGEN_ENABLED, once", clean(function()
  local real = mocks.InCombatLockdown
  mocks.InCombatLockdown = function() return true end
  local ok, err = pcall(function()
    spying(function(calls)
      assertEqual(NS.MaybeShowSkinPicker(), nil)
      NS.MaybeShowSkinPicker()
      assertEqual(#calls, 0, "nothing shows in combat")
      mocks.InCombatLockdown = function() return false end
      mocks.__fireEvent("PLAYER_REGEN_ENABLED")
      assertEqual(#calls, 1, "the combat edge shows it, once for two held starts")
      mocks.__fireEvent("PLAYER_REGEN_ENABLED")
      assertEqual(#calls, 1, "the one-shot target is gone")
    end)
  end)
  mocks.InCombatLockdown = real
  if not ok then error(err, 0) end
end))

test("Skin picker: a held start is dropped by the stand-down's HideSkinPicker", clean(function()
  local real = mocks.InCombatLockdown
  mocks.InCombatLockdown = function() return true end
  local ok, err = pcall(function()
    spying(function(calls)
      NS.MaybeShowSkinPicker()
      NS.HideSkinPicker()
      mocks.InCombatLockdown = function() return false end
      mocks.__fireEvent("PLAYER_REGEN_ENABLED")
      assertEqual(#calls, 0, "a dropped start must not fire on the combat edge")
    end)
  end)
  mocks.InCombatLockdown = real
  if not ok then error(err, 0) end
end))

test("Skin picker: never while the addon is switched off", clean(function()
  spying(function(calls)
    NS.SetByPath("enabled", false)
    local ok, err = pcall(function()
      assertTrue(NS.IsStoodDown(), "the switch stood the addon down")
      NS.MaybeShowSkinPicker()
      assertEqual(#calls, 0, "a disabled addon shows no picker")
    end)
    NS.SetByPath("enabled", true)
    settle()
    if not ok then error(err, 0) end
  end)
end))

test("Skin picker: a new profile and a reset profile show it again", clean(function()
  -- Both start from the defaults, pickerSeen false (O3). red under: no call on the profile adopt
  -- path, or one before the latch re-reads the new profile's switch.
  local db = NS.db
  NS.SetByPath(PATH, true)
  spying(function(calls)
    db:SetProfile("PickerProbe")
    settle()
    assertEqual(#calls, 1, "a new profile shows the picker")
    NS.SetByPath(PATH, true)
    db:ResetProfile()
    settle()
    assertEqual(#calls, 2, "a reset profile shows it again")
    NS.SetByPath(PATH, true)
    db:SetProfile("Default")
    settle()
    assertEqual(#calls, 2, "back on a profile that has seen it: no picker")
  end)
  if db.DeleteProfile then pcall(db.DeleteProfile, db, "PickerProbe", true) end
end))

-- ── the real window ──────────────────────────────────────────────────────────────────────────

test("Skin picker: the player's close marks it seen; this addon's own hide does not", clean(function()
  local f = NS.MaybeShowSkinPicker()
  assertTrue(f ~= nil and f:IsShown(), "the library's picker did not show")
  NS.HideSkinPicker()
  assertEqual(NS.GetSetting(PATH), false, "a stand-down hide is not the player's close")
  f = NS.MaybeShowSkinPicker()
  assertTrue(f ~= nil and f:IsShown(), "it shows again while unseen")
  O.HideSkinPicker()
  assertEqual(NS.GetSetting(PATH), true, "the player's close sets pickerSeen")
  assertEqual(NS.MaybeShowSkinPicker(), nil, "and it does not show again")
end))

test("Skin picker: a profile that has seen it takes a shown picker down, unmarked", clean(function()
  local f = NS.MaybeShowSkinPicker()
  assertTrue(f ~= nil and f:IsShown())
  NS.db.profile.skin.pickerSeen = true
  NS.MaybeShowSkinPicker()
  assertFalse(f:IsShown(), "the picker stayed up on a profile that has seen it")
end))

test("Skin picker: a profile switch takes a shown picker down before the new skin", clean(function()
  -- red under: the hide after NS.ApplySkinChoice (the put-back would undo the new profile's skin).
  local f = NS.MaybeShowSkinPicker()
  assertTrue(f ~= nil and f:IsShown())
  local order = {}
  local hide, apply = NS.HideSkinPicker, NS.ApplySkinChoice
  NS.HideSkinPicker = function(...) order[#order + 1] = "hide"; return hide(...) end
  NS.ApplySkinChoice = function(...) order[#order + 1] = "apply"; return apply(...) end
  local downAfter
  local ok, err = pcall(function()
    spying(function()
      NS.db:SetProfile("PickerProbe2")
      settle()
      downAfter = not f:IsShown()
    end)
  end)
  NS.HideSkinPicker, NS.ApplySkinChoice = hide, apply
  if NS.db.DeleteProfile then
    NS.db:SetProfile("Default")
    pcall(NS.db.DeleteProfile, NS.db, "PickerProbe2", true)
  end
  if not ok then error(err, 0) end
  assertEqual(order[1], "hide", "the picker goes down first")
  assertEqual(order[2], "apply", "then the new profile's skin")
  assertTrue(downAfter, "the old profile's showing is down")
end))

-- THE PREVIEW (LibKa0s OptionsSkinPicker minor 11, spec.preview; Ka0sAddonsCommonTasks
-- docs/2026-11-03-SMOKE_ROUND6, R6-PV): the picker shown with the elements locked unlocks them, the
-- eye toggles the lock, and every close puts the lock back as it was at open. Each case drives the
-- library's real window; the lock is read from the store, the one place the panel, the launcher and
-- `/pfe lock` all read.

local function locked() return NS.GetSetting("locked") ~= false end

--- The picker shown on this profile with the elements locked (`unlocked` false) or unlocked.
local function shownWith(unlocked)
  NS.SetByPath("locked", not unlocked)
  settle()
  local f = NS.MaybeShowSkinPicker()
  assertTrue(f ~= nil and f:IsShown(), "the library's picker did not show")
  settle()
  return f
end

test("Skin picker: shown with the elements locked, it unlocks them through the write seam", clean(function()
  -- red under: the one-shot onPreview (nothing happens until the eye is pressed), or an enter that
  -- writes around the seam (preview would not follow the stored lock).
  local f = shownWith(false)
  assertFalse(locked(), "the picker's show unlocks")
  assertTrue(NS.State.preview == true, "and preview is on")
  assertTrue(f.preview.lit == true, "the eye is lit while unlocked")
end))

test("Skin picker: the eye toggles the lock, both ways", clean(function()
  local f = shownWith(false)
  f.preview:__fire("OnClick")
  settle()
  assertTrue(locked(), "the eye locks an unlocked addon")
  assertFalse(NS.State.preview == true, "and preview is off")
  assertFalse(f.preview.lit == true, "the eye dims")
  f.preview:__fire("OnClick")
  settle()
  assertFalse(locked(), "a second press unlocks again")
  assertTrue(f.preview.lit == true, "and lights it")
  assertTrue(f:IsShown(), "the eye never closes the picker")
end))

-- Every close route the library has; each must put the lock back.
local ROUTES = {
  { "Apply", function(f) f.apply:__fire("OnClick") end },
  { "the close control", function(f) f.close:__fire("OnClick") end },
  { "Escape", function(f) f:Hide(); f:__fire("OnHide") end },   -- what UISpecialFrames does
  { "O.HideSkinPicker", function() O.HideSkinPicker() end },
  { "this addon's own hide", function() NS.HideSkinPicker() end },
}

test("Skin picker: every close locks again what the picker unlocked", clean(function()
  -- red under: the enter-only eye of 2026-10-29 (D6), which left the addon unlocked after the close.
  for _, r in ipairs(ROUTES) do
    local f = shownWith(false)
    assertFalse(locked(), r[1] .. ": the show unlocks")
    r[2](f)
    settle()
    assertFalse(f:IsShown(), r[1] .. ": the picker closed")
    assertTrue(locked(), r[1] .. ": the close locks again")
    assertFalse(NS.State.preview == true, r[1] .. ": preview is off after the close")
    NS.SetByPath(PATH, false)
  end
end))

test("Skin picker: elements already unlocked are left alone, and the close keeps them unlocked", clean(function()
  -- red under: a show that enters or toggles regardless, or a restore that locks what the picker
  -- found unlocked.
  for _, r in ipairs(ROUTES) do
    local f = shownWith(true)
    assertFalse(locked(), r[1] .. ": the show leaves an unlocked addon unlocked")
    f.preview:__fire("OnClick")
    settle()
    assertTrue(locked(), r[1] .. ": the eye locks it")
    r[2](f)
    settle()
    assertFalse(locked(), r[1] .. ": the close unlocks it again, as it was at open")
    NS.SetByPath(PATH, false)
  end
end))

test("Skin picker: an eye pressed back to the opening state leaves nothing to undo", clean(function()
  local f = shownWith(false)
  f.preview:__fire("OnClick")   -- locked: the state at open
  settle()
  assertTrue(locked())
  f.close:__fire("OnClick")
  settle()
  assertTrue(locked(), "the close leaves it locked")
end))

test("Skin picker: a profile switch under the picker's unlock leaves the profile it left stored locked", clean(function()
  -- red under: a restore that only reads the live profile. The profile event closes the picker after
  -- AceDB switched, so the new profile reads locked, nothing is undone, and the profile left behind
  -- keeps the picker's `locked = false`: switching back would come back unlocked.
  shownWith(false)
  local left = NS.db.profile
  assertEqual(left.locked, false, "the picker's show unlocked the profile it opened on")
  spying(function()
    NS.db:SetProfile("PickerProbe3")
    settle()
  end)
  local stored = left.locked
  local back
  spying(function()   -- Default is still unseen, so a real picker would show and unlock it again
    NS.db:SetProfile("Default")
    settle()
    back = locked()
  end)
  if NS.db.DeleteProfile then pcall(NS.db.DeleteProfile, NS.db, "PickerProbe3", true) end
  assertEqual(stored, nil, "the profile left behind is back on its stored default, which reads locked")
  assertTrue(back, "and comes back locked")
end))

test("Skin picker: a profile switch leaves a profile the picker found unlocked as it was", clean(function()
  shownWith(true)
  local left = NS.db.profile
  spying(function()
    NS.db:SetProfile("PickerProbe4")
    settle()
  end)
  local stored = left.locked
  -- Back on a locked Default: the case is about what the switch stored, not a return into preview.
  left.locked = nil
  NS.db:SetProfile("Default")
  settle()
  if NS.db.DeleteProfile then pcall(NS.db.DeleteProfile, NS.db, "PickerProbe4", true) end
  assertEqual(stored, false, "the player's own unlock is not the picker's to undo")
end))

test("Skin picker: a restore parked through combat is the player's unlock, not one a profile switch undoes", clean(function()
  -- red under: an owed profile taken from every enter("picker"), the end-of-combat restore's
  -- included. The player unlocked before opening; the eye locked; the close came in combat, so the
  -- library parked the unlock back. After combat that unlock lands, and a profile switch must leave it.
  local f = shownWith(true)
  f.preview:__fire("OnClick")
  settle()
  assertTrue(locked(), "the eye locked it")
  local real = mocks.InCombatLockdown
  mocks.InCombatLockdown = function() return true end
  local ok, err = pcall(function() f.close:__fire("OnClick") end)
  mocks.InCombatLockdown = real
  if not ok then error(err, 0) end
  assertTrue(locked(), "the restore's unlock is refused in combat")
  -- The library's end-of-combat park (OptionsRegistry's lib.__parkFrame), fired as its own suite does.
  local park = mocks.LibStub("LibKa0s-Options-1.0").__parkFrame
  assertTrue(park ~= nil, "the restore was parked")
  park:__fire("OnEvent", "PLAYER_REGEN_ENABLED")
  settle()
  assertFalse(locked(), "the parked restore unlocks once combat ends")
  local left = NS.db.profile
  spying(function()
    NS.db:SetProfile("PickerProbe5")
    settle()
  end)
  local stored = left.locked
  left.locked = nil
  NS.db:SetProfile("Default")
  settle()
  if NS.db.DeleteProfile then pcall(NS.db.DeleteProfile, NS.db, "PickerProbe5", true) end
  assertEqual(stored, false, "the profile left behind keeps the player's unlock")
end))

test("Skin picker: a close in combat that owes nothing leaves the next showing's unlock owed to its profile", clean(function()
  -- red under: an eye flag a close in combat keeps when no restore was parked. The next showing's
  -- opening unlock then reads as a parked restore, records no owed profile, and a profile switch
  -- under it leaves the profile behind stored unlocked.
  local f = shownWith(false)
  f.preview:__fire("OnClick")   -- locked again: the state at open, so nothing is owed
  settle()
  assertTrue(locked(), "the eye locked it")
  local real = mocks.InCombatLockdown
  mocks.InCombatLockdown = function() return true end
  local ok, err = pcall(function() f.close:__fire("OnClick") end)
  mocks.InCombatLockdown = real
  if not ok then error(err, 0) end
  assertTrue(locked(), "the close in combat leaves it locked")
  NS.SetByPath(PATH, false)
  shownWith(false)
  local left = NS.db.profile
  assertEqual(left.locked, false, "the next showing unlocks the profile it opened on")
  spying(function()
    NS.db:SetProfile("PickerProbe6")
    settle()
  end)
  local stored = left.locked
  left.locked = nil
  NS.db:SetProfile("Default")
  settle()
  if NS.db.DeleteProfile then pcall(NS.db.DeleteProfile, NS.db, "PickerProbe6", true) end
  assertEqual(stored, nil, "the profile left behind is back on its stored default, which reads locked")
end))

test("Skin picker: the preview's unlock in combat is the unlock's own refusal", clean(function()
  local real = mocks.InCombatLockdown
  mocks.InCombatLockdown = function() return true end
  local ok, err = pcall(function() NS.SkinPickerSpec().preview.enter("eye") end)
  mocks.InCombatLockdown = real
  if not ok then error(err, 0) end
  assertTrue(locked(), "no unlock in combat")
  assertFalse(NS.SkinPickerSpec().preview.isActive(), "isActive reads the refused unlock as off")
end))

test("Skin picker: the preview's enter and exit write the lock through the seam and refresh the panel in place", clean(function()
  -- red under: an enter that skips the panel refresh (an open Lock frame checkbox would go stale),
  -- or one that rebuilds the page (RefreshOptionsPanel) where re-reading its values is enough, as
  -- /pfe lock and unlock do (01_AUDIT row 6).
  local pv = NS.SkinPickerSpec().preview
  local realValues, realPanel, values, panels = NS.RefreshOptionsValues, NS.RefreshOptionsPanel, 0, 0
  NS.RefreshOptionsValues = function(...) values = values + 1; if realValues then return realValues(...) end end
  NS.RefreshOptionsPanel = function(...) panels = panels + 1; if realPanel then return realPanel(...) end end
  local ok, err = pcall(function()
    pv.enter("picker")
    settle()
    assertFalse(locked(), "enter unlocks")
    assertTrue(pv.isActive() and pv.isShown(), "isActive and isShown read the unlock")
    pv.exit("picker")
    settle()
    assertTrue(locked(), "exit locks")
    assertFalse(pv.isActive() or pv.isShown(), "and both read it back")
  end)
  NS.RefreshOptionsValues, NS.RefreshOptionsPanel = realValues, realPanel
  if not ok then error(err, 0) end
  assertTrue(values >= 2, "each write re-reads the panel's values, as /pfe lock and unlock do")
  assertEqual(panels, 0, "and no write rebuilds the panel")
end))

test("Skin picker: Apply with no pick saves nothing and marks the picker seen", clean(function()
  -- The window's own controls are the library's; this addon owns the seams they reach.
  local f = NS.MaybeShowSkinPicker()
  assertTrue(f ~= nil and f:IsShown())
  assertTrue(f.apply ~= nil, "the window has Apply")
  f.apply:__fire("OnClick")
  settle()
  assertFalse(f:IsShown(), "Apply closes the window")
  assertEqual(select(2, NS.SkinChoice()), "ka0s", "nothing picked, nothing saved")
  assertEqual(NS.GetSetting(PATH), true, "Apply marks the picker seen")
end))

test("Skin picker: a new profile closed with no choice wears and stores the client's default skin", clean(function()
  -- The owner's ruling of 2026-12-10 (PF-LK-04, LibKa0s v1.131.0: OptionsSkinPicker 13 settles a
  -- store with no skin on Skin:DefaultSkin()). This addon's profile default already reads
  -- DefaultSkin() (defaults/Profile.lua), so a new profile's get answers it and the close leaves it.
  -- red under: a profile default that is not the client's skin, or a close that wrote another skin.
  local client = dofile("tests/_kit/mock_client.lua").current() == "forever" and "forever" or "ka0s"
  local db = NS.db
  db:SetProfile("PickerDefaultProbe")
  settle()
  local f = NS.MaybeShowSkinPicker()
  assertTrue(f ~= nil and f:IsShown(), "a new profile shows the picker")
  assertTrue(f.close ~= nil, "the window has its close control")
  f.close:__fire("OnClick")
  settle()
  assertFalse(f:IsShown(), "the close control closes the window")
  assertEqual(select(2, NS.SkinChoice()), client, "the profile answers the client's default skin")
  assertEqual(select(2, Skin:GetChoice(OWNER)), client, "and worn")
  assertEqual(NS.GetSetting(PATH), true, "the close marks the picker seen")
  db:SetProfile("Default")
  if db.DeleteProfile then pcall(db.DeleteProfile, db, "PickerDefaultProbe", true) end
end))

test("Skin picker: the write seam a saved pick reaches stores both halves", clean(function()
  -- Apply, the gear and Apply to all call spec.set(source, key); a pick itself never does.
  NS.SkinPickerSpec().set("ka0s", "obsidian")
  assertEqual(select(2, NS.SkinChoice()), "obsidian")
  assertEqual(NS.GetSetting("skin.source"), "ka0s")
end))

-- ── the one-time skin notice's combat retry (O.SkinNoticeArm) ───────────────────────────────

--- `fn(g, Options)` with the account record and the library's session claim cleared, both put back
--- and combat lifted after, whatever `fn` raised.
local function noticeFresh(fn)
  local Options = mocks.LibStub("LibKa0s-Options-1.0")
  local g = NS.db.global
  local savedNotice, savedClaim, savedLockdown = g.skinNotice, Options.__noticeClaimed, mocks.InCombatLockdown
  g.skinNotice, Options.__noticeClaimed = nil, nil
  local ok, err = pcall(fn, g, Options)
  mocks.InCombatLockdown = savedLockdown
  settle()
  NS.HideSkinPicker()
  g.skinNotice, Options.__noticeClaimed = savedNotice, savedClaim
  if not ok then error(err, 0) end
end

test("Skin notice: in combat it arms one retry, and the retry claims the notice once combat ends", clean(function()
  -- red under: no retry (the notice is lost to a login in combat), or a second ask in combat arming
  -- a second retry.
  noticeFresh(function(g, Options)
    mocks.InCombatLockdown = function() return true end
    local before = #mocks.__timers()
    local frame, why = NS.MaybeShowSkinNotice()
    assertEqual(frame, nil)
    assertEqual(why, "combat")
    assertEqual(select(2, NS.MaybeShowSkinNotice()), "combat")
    assertEqual(#mocks.__timers() - before, 1, "one retry armed for two asks in combat")
    assertEqual(g.skinNotice, nil, "nothing is claimed in combat")
    mocks.InCombatLockdown = function() return false end
    settle()
    assertEqual(g.skinNotice, Options.SKIN_NOTICE_VERSION, "the retry claimed the notice out of combat")
  end)
end))

test("Skin notice: the stand-down puts out an armed retry", clean(function()
  -- red under: a retry the stand-down's HideSkinPicker does not cancel.
  noticeFresh(function()
    mocks.InCombatLockdown = function() return true end
    local before = #mocks.__timers()
    NS.MaybeShowSkinNotice()
    assertEqual(#mocks.__timers() - before, 1, "precondition: the retry is armed")
    NS.HideSkinPicker()
    assertEqual(#mocks.__timers() - before, 0, "the stand-down's entry canceled it")
  end)
end))

-- ── the Profiles page's AceGUI tree ──────────────────────────────────────────────────────────

--- Build the Profiles page over stub AceConfig libraries and show it once; answers the containers
--- NS.SkinPaintAceTree was handed, in order, with the owner each paint named.
local function profilesPaints()
  local libs = mocks.__libs
  local saved = {}
  for _, n in ipairs({ "AceDBOptions-3.0", "AceConfig-3.0", "AceConfigDialog-3.0", "AceGUI-3.0" }) do
    saved[n] = libs[n]
  end
  local opened = 0
  libs["AceDBOptions-3.0"] = { GetOptionsTable = function() return { type = "group" } end }
  libs["AceConfig-3.0"] = { RegisterOptionsTable = function() end }
  libs["AceConfigDialog-3.0"] = { Open = function() opened = opened + 1 end }
  libs["AceGUI-3.0"] = {
    Create = function()
      return { frame = mocks.CreateFrame("Frame"), SetLayout = function() end }
    end,
  }
  local H = NS.Helpers
  local builder, ctx
  local register, createPanel = NS.RegisterOptionsPage, H.CreatePanel
  local paintTree = Skin.PaintAceTree
  local paints = {}
  Skin.PaintAceTree = function(_, owner, container)
    paints[#paints + 1] = { owner = owner, container = container, opened = opened }
    return 1
  end
  NS.RegisterOptionsPage = function(_, _, b) builder = b end
  H.CreatePanel = function(...) ctx = createPanel(...); return ctx end
  local ok, err = pcall(function()
    local Loader = dofile("tests/_kit/loader.lua")
    Loader.addonName = OWNER
    Loader.load("settings/Profiles.lua", NS, mocks)
    assertTrue(builder ~= nil, "settings/Profiles.lua registered no page")
    builder({})
    assertTrue(ctx ~= nil, "the page built no panel")
    ctx.panel:Show()
    ctx.panel:__fire("OnShow")
  end)
  NS.RegisterOptionsPage, H.CreatePanel, Skin.PaintAceTree = register, createPanel, paintTree
  for n, v in pairs(saved) do libs[n] = v end
  for _, n in ipairs({ "AceDBOptions-3.0", "AceConfig-3.0", "AceConfigDialog-3.0", "AceGUI-3.0" }) do
    if saved[n] == nil then libs[n] = nil end
  end
  mocks.__subcategories["Profiles"] = nil
  if ctx then
    ctx.panel:Hide()
    ctx.panel:__fire("OnHide")
  end
  if not ok then error(err, 0) end
  return paints
end

test("Profiles page: the tree AceConfigDialog drew is painted for this owner, after the Open", function()
  -- red under: no paint (AceConfigDialog acquires past the owner proxy, so its rows stay stock
  -- under every skin), or a paint before the Open (the rows it draws would miss it).
  local paints = profilesPaints()
  assertTrue(#paints >= 1, "the Profiles renderer painted nothing")
  assertEqual(paints[1].owner, OWNER)
  assertTrue(paints[1].container ~= nil and paints[1].container.frame ~= nil, "the container is painted")
  assertTrue(paints[1].opened >= 1, "painted after AceConfigDialog:Open")
end)

test("Profiles page: the seam binds the owner and degrades to nothing painted", function()
  local real = Skin.PaintAceTree
  local seen
  Skin.PaintAceTree = function(_, owner) seen = owner; return 3 end
  local n = NS.SkinPaintAceTree({})
  Skin.PaintAceTree = real
  assertEqual(seen, OWNER)
  assertEqual(n, 3)
  Skin.PaintAceTree = nil
  local ok, got = pcall(NS.SkinPaintAceTree, {})
  Skin.PaintAceTree = real
  assertTrue(ok, "a copy without SkinAce must not raise")
  assertEqual(got, 0)
end)
