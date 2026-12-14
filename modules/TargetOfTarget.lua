local _, NS = ...

-- modules/TargetOfTarget.lua — the target frame's target of target (PFE#7): the target's own target as
-- a third text line above or below the bar. Off by default; modules/TargetFrames.lua builds, lays out
-- and paints it through the members below.
--
-- PFE-7 also drew up to four of the target's harmful auras beside the bar. The owner removed them
-- (ruling 2026-12-14, PFE-7b): no aura is read or drawn, and the v8 migration step (core/Database.lua)
-- deletes their stored keys.
--
-- NO NEW SECURE FRAMES. The line is a third font string on the button's overlay (Element styles it
-- with the other two). Placement is a write on the secure button's descendants, so Layout runs inside
-- TargetFrames' reskin, which is one RunSecure write; painting text is not protected and runs in
-- combat.
--
-- REFRESH. `partyNtargettarget` is a compound token: the client sends it no UNIT_NAME_UPDATE, so the
-- line is repainted on the target frame's own ticker, which runs while it is on and a button is
-- shown, and on every repaint the frame already makes. The name is rendered secret or not by the
-- client, so the line keeps updating in combat.

local Compat  = NS.Compat
local Element = NS.Element
local L       = NS.L

local TargetOfTarget = {}
NS.TargetOfTarget = TargetOfTarget

local TOT_LEAD = "\194\187 "   -- », the cast bar's target separator (every bundled face has it)

--- Add the line to a target button (once, at OnEnable). `totToken` is the token of the unit the
--- button's target is targeting.
function TargetOfTarget.Build(btn, totToken)
    local line = btn.overlay:CreateFontString(nil, "OVERLAY")
    line:SetJustifyH("LEFT")
    line:SetWordWrap(false)
    btn.text3 = line
    btn.totToken = totToken
end

--- Place the line from `cfg` (never from geometry read back off a frame, which can be secret:
--- client-quirks-§2). Runs inside the reskin's RunSecure, after Element.Reskin styled the text.
function TargetOfTarget.Layout(btn, cfg)
    local line = btn.text3
    line:ClearAllPoints()
    if (cfg.totPoint or "BOTTOM") == "TOP" then
        line:SetPoint("BOTTOMLEFT", btn, "TOPLEFT", 2, 1)
        line:SetPoint("BOTTOMRIGHT", btn, "TOPRIGHT", -2, 1)
    else
        line:SetPoint("TOPLEFT", btn, "BOTTOMLEFT", 2, -1)
        line:SetPoint("TOPRIGHT", btn, "BOTTOMRIGHT", -2, -1)
    end
end

-- The line's text: » and the name, in the class color when one is given. The name may be secret, so
-- it only ever reaches SetFormattedText.
local function setLine(line, name, hex)
    if hex then
        line:SetFormattedText("%s|c%s%s|r", TOT_LEAD, hex, name)
    else
        line:SetFormattedText("%s%s", TOT_LEAD, name)
    end
end

--- The target of target's name after », in its class color when the game says it is a player of a
--- known class; nothing when the setting is off or there is no one. The name may be secret: compared
--- with nil only and handed straight to SetFormattedText.
function TargetOfTarget.Paint(btn, cfg)
    local line = btn.text3
    if not cfg.showToT then
        line:SetText("")
        return
    end
    local tot = btn.totToken
    local name = Compat.UnitCharacterName(tot)
    if name == nil then
        line:SetText("")
        return
    end
    setLine(line, name, Compat.IsPlayer(tot) and Element.ClassHex(Compat.ClassToken(tot)) or nil)
end

--- Whether the line is on, so the ticker has something to repaint.
function TargetOfTarget.Wanted(cfg)
    return cfg.showToT == true
end

-- The preview's target of target: the library's second sample character, in the shape a live name
-- takes and in its class color; without LibKa0s-Sim-1.0 a plain label (preview-mode, *Sample characters*).
local function previewToT()
    local Sim = LibStub and LibStub("LibKa0s-Sim-1.0", true)
    local person = Sim and Sim.Sample and Sim.Sample()[2]
    if type(person) ~= "table" then return L["Preview target of target"], nil end
    return person.surname ~= nil and person.fullName or person.name, Element.ClassHex(person.classFile)
end

--- The preview: a sample target of target, through the same line.
function TargetOfTarget.PaintPreview(btn, cfg)
    if not cfg.showToT then
        btn.text3:SetText("")
        return
    end
    setLine(btn.text3, previewToT())
end
