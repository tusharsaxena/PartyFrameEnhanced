std = "lua51"
max_line_length = false
codes = true

-- libs/ is vendored (LibKa0s is linted in its own repo); tests/_kit/ is a byte copy of the library's
-- testkit. Everything else under tests/ is ours and is linted (lint). Under docs/ only the frozen
-- evidence bundles are excluded, so Lua a future doc carries is still checked.
exclude_files = { "libs/", "docs/audits/", "docs/reviews/", "_dev/", "tests/_kit/" }

-- No top-level `ignore`: an entry there reaches every file. A receiver a calling convention forces
-- on a body that does not read it earns a per-file stanza at the foot of this file, naming the file
-- and the variable.

read_globals = {
  "_G", "LibStub", "CreateFrame", "UIParent", "select",
  "Settings", "C_Timer", "C_AddOns", "IsAddOnLoaded", "DEFAULT_CHAT_FRAME",
  "StaticPopup_Show", "hooksecurefunc", "InCombatLockdown", "UnitAffectingCombat",
  -- Units and their data. Several return secret values in combat; see spec §7 and core/Compat.lua.
  -- UnitExists is read in two places, each on a party token, never a compound one: NS.ClassColor
  -- (core/CoreSetup.lua) pcalls it to resolve the preview's stand-in (FB-PFE-01), and Own range check
  -- (modules/RangeFade.lua, PFE#13) skips a member who is not there. A raw UnitExists(compound
  -- token) stays the secret-value hazard core/Compat.lua documents (the "No UnitExists shim" note).
  "UnitClass", "UnitExists", "UnitName", "UnitIsPlayer", "UnitReaction",
  "UnitHealth", "UnitHealthMax", "UnitHealthPercent",
  "UnitInRange", "UnitIsDeadOrGhost",
  -- Own range check's spells (core/Compat.lua KnownSpell / SpellInRange, PFE#13).
  "C_Spell", "C_SpellBook",
  "UnitCastingInfo", "UnitChannelInfo", "UnitCastingDuration", "UnitChannelDuration",
  "UnitEmpoweredChannelDuration", "UnitEmpoweredStagePercentages", "UnitSpellTargetName", "UnitSpellTargetClass",
  "GetRaidTargetIndex", "SetRaidTargetIconTexture",
  -- The target frames' auras (core/Compat.lua AurasSecret / AuraAt, PFE#7).
  "C_Secrets", "C_UnitAuras", "UnitAura",
  "IsInRaid", "IsInGroup", "RAID_CLASS_COLORS", "issecretvalue", "C_CurveUtil",
  "Enum", "GetCVarBool", "CurveConstants",
  -- The stand-in's classic look (modules/StandIn.lua).
  "SetPortraitTexture", "UnitPowerType", "PowerBarColor",
  -- The client's own localized words for a stopped cast, displayed only.
  "INTERRUPTED", "FAILED",
  -- The client's default face, the degraded skin facade's GetFont answer (core/SkinSetup.lua).
  "STANDARD_TEXT_FONT",
  -- Secure frames (target and pet frames).
  "RegisterStateDriver", "UnregisterStateDriver",
  -- The in-combat follow's wrap on the re-sorting providers' member frames (modules/SecureFollow.lua).
  "SecureHandlerWrapScript", "SecureHandlerUnwrapScript",
  -- A raise inside the secure-write queue or the unwrap pass is handed here (core, SecureFollow).
  "geterrorhandler",
  -- Frame systems we attach to — read-only, presence-guarded (library-stack-§6).
  "EditModeManagerFrame", "CompactPartyFrame", "PartyFrame", "ERFPartyHeader",
  "ERFPartySelfButton", "EventRegistry", "PlayerFrame",
  -- EllesmereUI's saved settings: the stand-in's party frame size (modules/Providers.lua), read-only.
  "EllesmereUIDB",
  -- The perf bracket's clock (performance-§2).
  "debugprofilestop",
}

globals = {
  "PartyFrameEnhancedDB",     -- the SavedVariables write target
  "PartyFrameEnhancedPerfDB", -- the perf capture ring (core/PerfSetup.lua, performance-§5)
  "StaticPopupDialogs",       -- the Reset all settings confirmation registers here
}

-- The harness global is declared for tests/ only, so no shipped file can reach for it.
files["tests/"] = {
  globals = {
    "_G.PFE_TEST",
    "_G.PartyFrameEnhancedDB", "_G.PartyFrameEnhancedPerfDB",
  },
}

-- ── narrowed 212s: receivers a calling convention forces on bodies that do not read them ─────────

-- AceAddon calls OnInitialize/OnEnable with the addon as receiver, and AceEvent invokes a handler
-- registered by name as self[method](self, event, ...). The bodies read NS, which IS the addon.
files["core/PartyFrameEnhanced.lua"] = { ignore = { "212/self" } }

-- NS:InitDB and NS:RunMigrations are reached with a colon (OnInitialize, tests/run.lua); the
-- receiver and the namespace are one table.
files["core/Database.lua"] = { ignore = { "212/self" } }

-- The module lifecycle calls m:OnEnable() / m:Suspend() / m:Resume() with a colon
-- (core/PartyFrameEnhanced.lua's `each`); a module whose state is file-local does not read the
-- receiver.
files["modules/Providers.lua"] = { ignore = { "212/self" } }
files["modules/CastBars.lua"] = { ignore = { "212/self" } }
files["modules/TargetFrames.lua"] = { ignore = { "212/self" } }
files["modules/PetFrames.lua"] = { ignore = { "212/self" } }
files["modules/RangeFade.lua"] = { ignore = { "212/self" } }
files["modules/Preview.lua"] = { ignore = { "212/self" } }
files["modules/SecureFollow.lua"] = { ignore = { "212/self" } }

-- tests/mock_menu.lua is LibKa0s v1.58.0's own client-menu fake, copied verbatim so a re-copy is a
-- clean diff. It mirrors the client's `root:CreateCheckbox` / `element:SetEnabled` method shapes, so
-- its methods take receivers they do not read, and the element's methods shadow the root's.
files["tests/mock_menu.lua"] = { ignore = { "212/self", "432/self" } }
files["modules/Anchor.lua"] = { ignore = { "212/self" } }

-- SlashLib:New in the degraded stub mirrors the library's `lib:New(d)`, and Sl:LandingRows /
-- Sl:OnSlash / Sl:Register mirror the instance's colon methods; a stub that narrows a signature
-- lets a caller pass here and fail in the client.
files["settings/Slash.lua"] = { ignore = { "212/self" } }
