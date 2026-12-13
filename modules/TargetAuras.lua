local _, NS = ...

-- modules/TargetAuras.lua — a target frame's two extras (PFE#7): up to four harmful auras on the
-- target, as plain icons beside the bar, and the target's own target (target of target) as a text
-- line above or below it. Both are off by default; modules/TargetFrames.lua builds, lays out and
-- paints them through the four members below.
--
-- NO NEW SECURE FRAMES. The icons are textures on a plain, mouse-off frame under the button's
-- overlay, and the line is a third font string on the overlay (Element styles it with the other two).
-- Placement is a write on the secure button's descendants, so Layout runs inside TargetFrames'
-- reskin, which is one RunSecure write; painting textures and text is not protected and runs in
-- combat.
--
-- REFRESH. `partyNtarget` and `partyNtargettarget` are compound tokens: the client sends them no
-- UNIT_AURA and no UNIT_NAME_UPDATE, so both are repainted on the target frame's own ticker, which
-- runs while either extra is on and a button is shown, and on every repaint the frame already makes.
--
-- AURAS ARE SECRET IN COMBAT. While C_Secrets.ShouldAurasBeSecret answers true, every combat context
-- on both clients, the aura readers raise (client-quirks-§2; forever-quirks-§3). The icons are then
-- HIDDEN rather than left on the last list read: a target's debuffs move every few seconds in a fight,
-- and a stale icon is worse than none. They come back on the first tick after combat. The target of
-- target is a name, which the client renders secret or not, so it keeps updating in combat.

local Compat  = NS.Compat
local Element = NS.Element
local C       = NS.Constants
local L       = NS.L

local TargetAuras = {}
NS.TargetAuras = TargetAuras

local MAX = 4          -- the owner's ruling: up to four
TargetAuras.MAX = MAX
local GAP = 2          -- between the bar and the first icon, and between icons (before Master scale)
local FILTER_ALL, FILTER_DISPEL = "HARMFUL", "HARMFUL|RAID"
TargetAuras.FILTER_ALL, TargetAuras.FILTER_DISPEL = FILTER_ALL, FILTER_DISPEL
local TOT_LEAD = "\194\187 "   -- », the cast bar's target separator (every bundled face has it)

-- The preview's auras: stock icons both clients carry, one with a stack count so the count shows.
local PREVIEW_ICONS = {
    "Interface\\Icons\\Spell_Shadow_ShadowWordPain", "Interface\\Icons\\Spell_Fire_Immolation",
    "Interface\\Icons\\Spell_Nature_Slow", "Interface\\Icons\\Spell_Shadow_CurseOfTounges",
}
local PREVIEW_COUNTS = { nil, 3, nil, nil }

--- Add the extras' regions to a target button (once, at OnEnable). `totToken` is the token of the
--- unit the button's target is targeting.
function TargetAuras.Build(btn, totToken)
    local holder = CreateFrame("Frame", nil, btn.overlay)
    holder:EnableMouse(false)
    holder:SetAllPoints(btn)
    btn.auraHolder = holder
    local icons = {}
    for i = 1, MAX do
        local icon = Element.DressIcon(holder:CreateTexture(nil, "ARTWORK"))
        icon:Hide()
        local count = holder:CreateFontString(nil, "OVERLAY")
        count:SetJustifyH("RIGHT")
        count:Hide()
        icon.count = count
        icons[i] = icon
    end
    btn.auras = icons
    local line = btn.overlay:CreateFontString(nil, "OVERLAY")
    line:SetJustifyH("LEFT")
    line:SetWordWrap(false)
    btn.text3 = line
    btn.totToken = totToken
end

-- The text line's height as laid out, for icons stacked past it on the same side.
local function lineHeight(btn)
    local _, size = btn.text:GetFont()
    return type(size) == "number" and size + GAP or 12
end

-- One icon's anchor: the first against the button (or past the line on its side), the rest in a row.
local function placeIcon(icon, i, prev, btn, side, gap, push)
    icon:ClearAllPoints()
    if side == "LEFT" then
        if i == 1 then icon:SetPoint("RIGHT", btn, "LEFT", -gap, 0)
        else icon:SetPoint("RIGHT", prev, "LEFT", -gap, 0) end
    elseif side == "TOP" then
        if i == 1 then icon:SetPoint("BOTTOMLEFT", btn, "TOPLEFT", 0, gap + push)
        else icon:SetPoint("LEFT", prev, "RIGHT", gap, 0) end
    elseif side == "BOTTOM" then
        if i == 1 then icon:SetPoint("TOPLEFT", btn, "BOTTOMLEFT", 0, -(gap + push))
        else icon:SetPoint("LEFT", prev, "RIGHT", gap, 0) end
    else
        if i == 1 then icon:SetPoint("LEFT", btn, "RIGHT", gap, 0)
        else icon:SetPoint("LEFT", prev, "RIGHT", gap, 0) end
    end
end

--- Place the icons and the line from `cfg` (never from geometry read back off a frame, which can be
--- secret: client-quirks-§2). Runs inside the reskin's RunSecure, after Element.Reskin styled the text.
function TargetAuras.Layout(btn, cfg, scale)
    scale = scale or 1
    local size, gap = (cfg.auraSize or 18) * scale, GAP * scale
    local side, totSide = cfg.auraPoint or "RIGHT", cfg.totPoint or "BOTTOM"
    local line = btn.text3
    line:ClearAllPoints()
    if totSide == "TOP" then
        line:SetPoint("BOTTOMLEFT", btn, "TOPLEFT", 2, 1)
        line:SetPoint("BOTTOMRIGHT", btn, "TOPRIGHT", -2, 1)
    else
        line:SetPoint("TOPLEFT", btn, "BOTTOMLEFT", 2, -1)
        line:SetPoint("TOPRIGHT", btn, "BOTTOMRIGHT", -2, -1)
    end
    -- Icons on the line's side stack past it, so neither covers the other.
    local push = (cfg.showToT and side == totSide) and lineHeight(btn) or 0
    local face, fontSize = btn.text:GetFont()
    if type(face) ~= "string" then face = C.FALLBACK_FONT end
    local countSize = math.max(7, math.floor((type(fontSize) == "number" and fontSize or 10) * 0.8 + 0.5))
    local prev
    for i, icon in ipairs(btn.auras) do
        icon:SetSize(size, size)
        placeIcon(icon, i, prev, btn, side, gap, push)
        icon.count:SetFont(face, countSize, "OUTLINE")
        icon.count:ClearAllPoints()
        icon.count:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 1, 0)
        prev = icon
    end
end

-- Show icons 1..n, hide the rest.
local function hideFrom(icons, n)
    for i = n + 1, MAX do
        icons[i]:Hide()
        icons[i].count:Hide()
    end
end

local function showIcon(icon, texture, count)
    icon:SetTexture(texture)
    icon:Show()
    if count ~= nil and count > 1 then
        icon.count:SetText(count)
        icon.count:Show()
    else
        icon.count:Hide()
    end
end

-- How many icons the settings ask for, 1-4.
local function wanted(cfg)
    local n = tonumber(cfg.auraCount) or MAX
    if n < 1 then return 1 end
    if n > MAX then return MAX end
    return math.floor(n)
end

--- The target's harmful auras, read now: nothing while the setting is off or auras are secret, and
--- nothing past the first read that raises (secret mid-walk). Answers how many icons show.
function TargetAuras.PaintAuras(btn, cfg)
    local icons, n = btn.auras, 0
    if cfg.showAuras and not Compat.AurasSecret() then
        local filter = cfg.auraDispellable and FILTER_DISPEL or FILTER_ALL
        for i = 1, wanted(cfg) do
            local ok, texture, count = Compat.AuraAt(btn.token, i, filter)
            if not ok then
                n = 0
                break
            end
            if texture == nil then break end
            showIcon(icons[i], texture, count)
            n = i
        end
    end
    hideFrom(icons, n)
    return n
end

--- The target of target's name after », in its class color when the game says it is a player of a
--- known class; nothing when the setting is off or there is no one. The name may be secret: compared
--- with nil only and handed straight to SetFormattedText.
function TargetAuras.PaintToT(btn, cfg)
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
    local hex = Compat.IsPlayer(tot) and Element.ClassHex(Compat.ClassToken(tot)) or nil
    if hex then
        line:SetFormattedText("%s|c%s%s|r", TOT_LEAD, hex, name)
    else
        line:SetFormattedText("%s%s", TOT_LEAD, name)
    end
end

--- Both extras, live.
function TargetAuras.Paint(btn, cfg)
    TargetAuras.PaintAuras(btn, cfg)
    TargetAuras.PaintToT(btn, cfg)
end

--- Whether either extra is on, so the ticker has something to repaint.
function TargetAuras.Wanted(cfg)
    return cfg.showAuras == true or cfg.showToT == true
end

-- The preview's target of target: the library's second sample character, in the shape a live name
-- takes and in its class color; without LibKa0s-Sim-1.0 a plain label (preview-mode, *Sample characters*).
local function previewToT()
    local Sim = LibStub and LibStub("LibKa0s-Sim-1.0", true)
    local person = Sim and Sim.Sample and Sim.Sample()[2]
    if type(person) ~= "table" then return L["Preview target of target"], nil end
    return person.surname ~= nil and person.fullName or person.name, Element.ClassHex(person.classFile)
end

--- The preview: as many sample icons as the settings ask for, one with a stack count, and a sample
--- target of target, through the same regions.
function TargetAuras.PaintPreview(btn, cfg)
    local icons, n = btn.auras, 0
    if cfg.showAuras then
        n = wanted(cfg)
        for i = 1, n do showIcon(icons[i], PREVIEW_ICONS[i], PREVIEW_COUNTS[i]) end
    end
    hideFrom(icons, n)
    if not cfg.showToT then
        btn.text3:SetText("")
        return
    end
    local name, hex = previewToT()
    if hex then
        btn.text3:SetFormattedText("%s|c%s%s|r", TOT_LEAD, hex, name)
    else
        btn.text3:SetFormattedText("%s%s", TOT_LEAD, name)
    end
end
