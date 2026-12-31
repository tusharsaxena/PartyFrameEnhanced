-- tests/test_profile_switch.lua — a REAL profile switch, copy and reset, and where every element ends up
-- afterwards. modules/Anchor.lua re-applies on MSG.PROFILE, and so does each feature re-bind its own
-- `cfg` on MSG.PROFILE; CallbackHandler-1.0 dispatches with next() over per-target tables, so the
-- order those handlers run in is hash order, not TOC order. Anchor therefore reads the LIVE profile
-- section and never depends on a feature having re-bound first. These cases pin that.

local T = _G.PFE_TEST
local test, assertTrue = T.test, T.assertTrue
local NS, mocks = T.NS, T.mocks
local Anchor, Units = NS.Anchor, NS.Units

local KEYS = { "castbar", "target", "pet" }
local FREE, COPY = "PFE-Free", "PFE-Copy"

local function settle()
  while mocks.__fireTimers() > 0 do end
end

local function hasProfile(name)
  for _, n in ipairs(NS.db:GetProfiles()) do
    if n == name then return true end
  end
  return false
end

-- A fixed frame for every unit, so an attached element has a provider frame to pin to and the
-- attached and free answers can never coincide.
local function withFrames(fn)
  local frames = {}
  for _, unit in ipairs(Units.LIST) do frames[unit] = mocks.CreateFrame("Frame") end
  local orig = NS.Providers.FrameFor
  NS.Providers.FrameFor = function(unit) return frames[unit] end
  local ok, err = pcall(fn, frames)
  NS.Providers.FrameFor = orig
  if not ok then error(err, 0) end
end

local function setMode(mode)
  for _, key in ipairs(KEYS) do NS.SetByPath(key .. ".anchorMode", mode) end
  settle()
end

-- Every feature's elements where `mode` puts them: the unit's provider frame when attached, the
-- feature's holder when free (a unit left out of the stack is unpinned either way).
local function assertPlaced(mode, frames, why)
  for _, key in ipairs(KEYS) do
    local spec = Anchor.__features[key]
    for _, unit in ipairs(Units.LIST) do
      local want = frames[unit]
      if mode == "free" then want = Units.IsIncluded(unit) and spec.holder or nil end
      assertTrue(spec.elements[unit].__aTarget == want,
        ("%s: %s %s is not on its %s anchor"):format(why, key, unit, mode))
    end
  end
end

-- Default attached, FREE with all three features in free placement, and the store back on Default.
local function prepare()
  local start = NS.db:GetCurrentProfile()
  setMode("attached")
  NS.db:SetProfile(FREE)
  setMode("free")
  NS.db:SetProfile(start)
  settle()
  return start
end

local function cleanup(start)
  NS.db:SetProfile(start)
  settle()
  for _, name in ipairs({ FREE, COPY }) do
    if hasProfile(name) then NS.db:DeleteProfile(name, true) end
  end
  settle()
  NS.HideSkinPicker()   -- a new profile's first-run picker, and the unlock its preview made (R6-PV)
  settle()
end

local function case(fn)
  return function()
    local start = prepare()
    local ok, err = pcall(withFrames, function(frames)
      Anchor.ApplyAll()
      fn(frames, start)
    end)
    cleanup(start)
    if not ok then error(err, 0) end
  end
end

test("profile switch: Anchor places by the NEW profile even when it hears PROFILE first", case(function(frames)
  -- red under: revert config() to the captured upvalue. With every receiver stood down, nothing
  -- re-binds a feature's `cfg`; this ApplyAll is exactly Anchor winning the hash-order race.
  assertPlaced("attached", frames, "before the switch")
  NS.BusStandDown()
  local ok, err = pcall(function()
    NS.db:SetProfile(FREE)
    Anchor.ApplyAll()
    assertPlaced("free", frames, "Anchor ahead of every feature")
  end)
  NS.BusStandUp()
  NS.OnProfileChanged()
  settle()
  if not ok then error(err, 0) end
end))

test("profile switch: a real SetProfile each way follows the profile", case(function(frames, start)
  -- red under: revert config() to the captured upvalue (whenever the bus runs Anchor first).
  for _ = 1, 2 do
    NS.db:SetProfile(FREE)
    settle()
    assertPlaced("free", frames, "switched to " .. FREE)
    NS.db:SetProfile(start)
    settle()
    assertPlaced("attached", frames, "switched back to " .. start)
  end
end))

-- How long party1's interrupted cast is still held `seconds` after the interrupt (true) or not.
local function heldAfter(seconds)
  NS.HideSkinPicker()   -- a new profile's first-run picker unlocks, which puts placeholders on the bars
  settle()
  local el = NS.CastBars.__bars.party1
  mocks.__casts.party1 = { kind = "cast", name = "Heal" }
  el:__fire("OnEvent", "UNIT_SPELLCAST_START", "party1")
  mocks.__casts.party1 = nil
  el:__fire("OnEvent", "UNIT_SPELLCAST_INTERRUPTED", "party1")
  T.assertEqual(el.state, "holding", "the interrupt is held")
  local step = el:GetScript("OnUpdate")
  step(el, seconds)
  local held = el.state == "holding"
  while el:GetScript("OnUpdate") do step(el, 5) end
  return held
end

test("profile switch: a cast bar holds an interrupt for the new profile's time", case(function(_, start)
  -- red under: the time cached where a profile event does not refresh it (options-ui-§29).
  NS.SetByPath("castbar.holdDuration", 1.5)
  assertTrue(heldAfter(1), "this profile's 1.5 seconds")
  NS.db:SetProfile(FREE)
  T.assertFalse(heldAfter(1), "the other profile's 0.5 seconds")
  NS.db:SetProfile(start)
  assertTrue(heldAfter(1), "back on 1.5 seconds")
  NS.Helpers.RestoreDefaults("castbar", NS.Helpers.__panelFor("castbar"))
  T.assertFalse(heldAfter(1), "the page's Defaults: 0.5 seconds")
end))

test("profile switch: Reset all settings on a free profile returns it to attached", case(function(frames)
  NS.db:SetProfile(FREE)
  settle()
  assertPlaced("free", frames, "switched to " .. FREE)
  NS.Helpers.RestoreAllDefaults()
  settle()
  assertPlaced("attached", frames, "after Reset all settings")
end))

test("profile switch: copying a free profile in places by the copy", case(function(frames)
  NS.db:SetProfile(COPY)
  settle()
  assertPlaced("attached", frames, "a fresh profile")
  NS.db:CopyProfile(FREE)
  settle()
  assertPlaced("free", frames, "after copying " .. FREE)
end))

test("profile switch: a switch, a copy and a reset each forget unsaved settings text once, before the redraw", case(function(_, start)
  -- red under: adoptProfile without the DropSaveDrafts call (LibKa0s v1.151.0, "What a consumer owes"):
  -- text typed for the profile that was left comes back on the page of the one taken up.
  local H = NS.Helpers
  local drop, view = H.DropSaveDrafts, NS.RefreshOptionsView
  assertTrue(type(drop) == "function", "the library has DropSaveDrafts")
  local seen = {}
  H.DropSaveDrafts = function(rows)
    seen[#seen + 1] = rows == nil and "drop" or "drop some"
    return drop(rows)
  end
  NS.RefreshOptionsView = function() seen[#seen + 1] = "draw"; return view() end
  local function heard(act)
    seen = {}
    act()
    settle()
    return table.concat(seen, ",")
  end
  local ok, err = pcall(function()
    T.assertEqual(heard(function() NS.db:SetProfile(COPY) end), "drop,draw", "a switch")
    T.assertEqual(heard(function() NS.db:CopyProfile(FREE) end), "drop,draw", "a copy")
    T.assertEqual(heard(function() NS.db:ResetProfile() end), "drop,draw", "a reset")
  end)
  H.DropSaveDrafts, NS.RefreshOptionsView = drop, view
  NS.db:SetProfile(start)
  if not ok then error(err, 0) end
end))

-- ── a profile adopted in combat cannot turn preview on (review F-001) ─────────────────────────
-- `/pfe profile copy <name>` has no combat check of its own, so a copy mid-fight reaches Preview's
-- PROFILE receiver through CopyProfile -> OnProfileCopied -> adoptProfile. The combat re-lock at
-- PLAYER_REGEN_DISABLED has already fired by then, so the receiver itself has to hold the refusal.

local SRC = "PFE-Src"
local COMBAT_LINE = "Locked \226\128\148 combat started"

local function chatSince(before)
  local out = {}
  for i = before + 1, #mocks.__chat do out[#out + 1] = mocks.__chat[i] end
  return table.concat(out, "\n")
end

local function anyCastPreview()
  for _, el in pairs(Anchor.__features.castbar.elements) do
    if el.__previewing then return true end
  end
  return false
end

-- SRC stored with `locked = srcLocked` (raw, so nothing is published from it), the store on a fresh
-- COPY profile locked out of preview, then the copy made with InCombatLockdown stubbed true.
local function copyInCombat(srcLocked)
  local start = NS.db:GetCurrentProfile()
  local savedCombat = mocks.InCombatLockdown
  local result = {}
  local ok, err = pcall(withFrames, function()
    -- Each new profile's first-run picker comes up and its preview unlocks the elements (spec.preview,
    -- R6-PV); this addon's own hide takes it down and locks them again, before SRC's raw lock is laid.
    NS.db:SetProfile(SRC)
    settle()
    NS.HideSkinPicker()
    NS.db.profile.locked = srcLocked
    NS.db:SetProfile(COPY)
    settle()
    NS.HideSkinPicker()
    settle()
    T.assertFalse(NS.State.preview, "precondition: preview is off before the copy")
    mocks.InCombatLockdown = function() return true end
    local before = #mocks.__chat
    NS.db:CopyProfile(SRC)
    settle()
    result.preview = NS.State.preview
    result.locked = NS.GetSetting("locked")
    result.chat = chatSince(before)
    result.castPreview = anyCastPreview()
  end)
  mocks.InCombatLockdown = savedCombat
  NS.db:SetProfile(start)
  settle()
  for _, name in ipairs({ SRC, COPY }) do
    if hasProfile(name) then NS.db:DeleteProfile(name, true) end
  end
  settle()
  NS.HideSkinPicker()   -- a new profile's first-run picker, and the unlock its preview made (R6-PV)
  settle()
  if not ok then error(err, 0) end
  return result
end

test("profile switch: copying an unlocked profile in combat keeps preview off and relocks it", function()
  -- red under: the PROFILE receiver calling applyLock(locked == false) with no combat branch —
  -- preview turns on mid-fight and the cast bars show their placeholders.
  local r = copyInCombat(false)
  T.assertFalse(r.preview, "preview stays off in combat")
  T.assertEqual(r.locked, true, "the stored profile is relocked")
  assertTrue(r.chat:find(COMBAT_LINE, 1, true) ~= nil, "the combat re-lock line is printed: " .. r.chat)
  T.assertFalse(r.castPreview, "no cast-bar placeholder")
end)

test("profile switch: copying a locked profile in combat changes nothing and says nothing", function()
  -- red under: the combat branch firing whatever the stored lock (a re-lock line nobody needed).
  local r = copyInCombat(true)
  T.assertFalse(r.preview, "preview stays off")
  T.assertEqual(r.locked, true, "still locked")
  assertTrue(r.chat:find(COMBAT_LINE, 1, true) == nil, "no re-lock line: " .. r.chat)
  T.assertFalse(r.castPreview, "no cast-bar placeholder")
end)

-- ── a cast bar painted before its own PROFILE receiver re-binds (R6-PF1) ──────────────────────
-- AceDB's SetProfile strips the OUTGOING profile of every value equal to its default before the
-- switch (removeDefaults, modeled by the kit's AceDB fake), so a feature still holding the old
-- `db.profile.castbar` reads nil for every color it never changed. Two paths reach the cast bars
-- before CastBars' own PROFILE receiver re-binds: Preview's PROFILE receiver (hash order) entering
-- preview and publishing VISIBILITY, and adoptProfile's skin step firing OnLooksChanged. Either one
-- painting a preview cast from the stale table raised "attempt to index local 'u'" in applyFill.

local STALE, GLASS = "PFE-Stale", "PFE-Glass"

local function errorsSince(before)
  local out = {}
  for i = before + 1, #mocks.__handledErrors do out[#out + 1] = tostring(mocks.__handledErrors[i]) end
  return table.concat(out, "\n")
end

-- `fn(start)` with the start profile unlocked into preview, every handled error counted, and the
-- store put back on `start`, locked, with `names` deleted, whatever `fn` raised.
local function fromPreview(names, fn)
  local start = NS.db:GetCurrentProfile()
  local seen = NS.GetSetting("skin.pickerSeen")
  local before = #mocks.__handledErrors
  local ok, err = pcall(function()
    NS.SetByPath("locked", false)
    settle()
    assertTrue(NS.State.preview == true, "precondition: the start profile is in preview")
    fn(start)
  end)
  NS.BusStandUp()
  if NS.db:GetCurrentProfile() ~= start then NS.db:SetProfile(start) end
  settle()
  NS.HideSkinPicker()
  NS.SetByPath("skin.pickerSeen", seen)
  NS.SetByPath("locked", true)
  settle()
  for _, name in ipairs(names) do
    if hasProfile(name) then NS.db:DeleteProfile(name, true) end
  end
  settle()
  if not ok then error(err, 0) end
  T.assertEqual(errorsSince(before), "", "no error reached the error handler")
end

test("profile switch: VISIBILITY heard before CastBars' PROFILE paints the preview cast from the new profile", function()
  -- red under: the `cfg` upvalue read as it stands. With every receiver stood down nothing re-binds
  -- it, so this VISIBILITY is exactly Preview's PROFILE receiver winning the hash-order race.
  fromPreview({ STALE }, function()
    NS.BusStandDown()
    NS.db:SetProfile(STALE)
    NS.BusStandUp()
    assertTrue(NS.State.preview == true, "preview is still on, as Preview has not heard PROFILE")
    local ok, err = pcall(NS.PublishVisibility)
    NS.OnProfileChanged()
    settle()
    assertTrue(ok, "VISIBILITY ahead of PROFILE: " .. tostring(err))
    assertTrue(NS.CastBars.__bars.party1.__previewing == true, "the preview cast was painted")
  end)
end)

test("profile switch: leaving preview for a profile on another skin repaints the cast bars without an error", function()
  -- red under: reskinAll reading the `cfg` upvalue. adoptProfile's skin step fires OnLooksChanged
  -- before any PROFILE receiver runs, and the preview's casting bars refill from the stripped table.
  fromPreview({ GLASS }, function(start)
    NS.db:SetProfile(GLASS)
    settle()
    NS.HideSkinPicker()
    NS.SetByPath("skin.pickerSeen", true)
    NS.WriteSkinChoice("ka0s", "glass")
    NS.SetByPath("locked", true)
    settle()
    NS.db:SetProfile(start)
    settle()
    NS.HideSkinPicker()
    NS.SetByPath("skin.pickerSeen", true)
    NS.SetByPath("locked", false)
    settle()
    assertTrue(NS.State.preview == true, "precondition: back in preview on the start profile")
    assertTrue(NS.CastBars.__bars.party1.state == "casting", "precondition: the preview cast is up")
    local before = #mocks.__handledErrors
    NS.db:SetProfile(GLASS)
    settle()
    T.assertEqual(errorsSince(before), "", "the skin step's repaint raised nothing")
  end)
end)

-- ── target and pet frames read the NEW profile from the skin step on (PFE-4) ──────────────────
-- adoptProfile's skin step fires OnLooksChanged, and the enable latch runs, before any PROFILE
-- receiver re-binds. TargetFrames' and PetFrames' reskinAll then read the stripped OUTGOING profile,
-- the class CastBars' rebind() closed (R6-PF1).

local CLICKS = "PFE-Clicks"

test("profile switch: the skin step's reskin applies the NEW profile's click-to-target, never the old one's", function()
  -- red under: TargetFrames' or PetFrames' reskinAll reading the `cfg` upvalue as it stands. The
  -- profile left behind keeps its non-default `clickToTarget = false`, so a stale reskin queues
  -- ApplyClicks(false) before the PROFILE receiver puts the new profile's true back.
  local start = NS.db:GetCurrentProfile()
  local seen = NS.GetSetting("skin.pickerSeen")
  local UB = NS.UnitButtons
  local realApply = UB.ApplyClicks
  local calls = {}
  local ok, err = pcall(function()
    NS.db:SetProfile(CLICKS)
    settle()
    NS.HideSkinPicker()
    NS.SetByPath("skin.pickerSeen", true)
    NS.WriteSkinChoice("ka0s", "glass")
    settle()
    NS.db:SetProfile(start)
    settle()
    NS.HideSkinPicker()
    NS.SetByPath("skin.pickerSeen", true)
    NS.SetByPath("target.clickToTarget", false)
    NS.SetByPath("pet.clickToTarget", false)
    settle()
    UB.ApplyClicks = function(btn, on)
      calls[#calls + 1] = tostring(btn.__key) .. "=" .. tostring(on)
      return realApply(btn, on)
    end
    NS.db:SetProfile(CLICKS)
    settle()
    UB.ApplyClicks = realApply
  end)
  UB.ApplyClicks = realApply
  if NS.db:GetCurrentProfile() ~= start then NS.db:SetProfile(start) end
  settle()
  NS.HideSkinPicker()
  NS.SetByPath("target.clickToTarget", true)
  NS.SetByPath("pet.clickToTarget", true)
  NS.SetByPath("skin.pickerSeen", seen)
  settle()
  if hasProfile(CLICKS) then NS.db:DeleteProfile(CLICKS, true) end
  settle()
  if not ok then error(err, 0) end
  assertTrue(#calls > 0, "precondition: the switch applied clicks")
  for _, c in ipairs(calls) do
    assertTrue(c:find("=true", 1, true) ~= nil, "a stale click write after the switch: " .. c)
  end
end)
