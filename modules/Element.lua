local _, NS = ...

-- modules/Element.lua — what the three features' elements have in common: the regions (background,
-- status bar, border, an overlay frame carrying two text lines and the optional spark / shield /
-- marker, an optional icon), the config-driven restyle, the unit-colored parts, and the first rungs
-- of every element's show decision.
--
-- Built onto a root the feature creates — a plain Frame for a cast bar, a SecureUnitButtonTemplate
-- button for a target or pet frame — so one set of drawing code serves both.

local C = NS.Constants

local Element = {}
NS.Element = Element

local SPARK_TEXTURE  = "Interface\\CastingBar\\UI-CastingBar-Spark"
-- Blizzard's own cast-bar shield rather than LibKa0s's `shield` icon, deliberately: a party cast bar
-- is read against the default UI's cast bars, and the shield means "cannot be interrupted" there.
local SHIELD_TEXTURE = "Interface\\CastingBar\\UI-CastingBar-Small-Shield"
local MARKER_TEXTURE = "Interface\\TargetingFrame\\UI-RaidTargetingIcons"

-- A composer flag value meaning "no outline" is SetFont's empty string.
local FONT_FLAGS = { NONE = "" }

-- The border style that is no edge at all: LibSharedMedia's key, Ka0s Default's `bar.borderStyle`.
local NO_EDGE = "None"

-- The spell icon's edge is the skin's own (cause A1): no setting offers one. It is a 1 px outline in
-- every skin (LibKa0s R3-L3), the icon art is zoomed so its own edge never shows, and the record
-- replays it on a skin change. The cast bar is a HUD, so `hud = true` (SkinPaintControls minor 17,
-- R4-HUD) draws the skin's HUD `icon.border`, black under Ka0s Default, never a window's gray
-- `icon.outline`. S.IconBorder takes the Texture itself (minor 15): its holder rides the icon's own
-- show and hide.
local ICON_EDGE = { fromSkin = true, hud = true }

--- The flags and the size `cfg`'s text draws with now (LibKa0s v1.82.0, SkinPaintExtras minor 7;
--- rulings D-07 and D-09). Flags: a picked one as stored; From skin ("@skin", the default) through
--- the Skin tab's Font outline, S.FontFlags. Size: on the skin's face (the font companion on) the
--- stored size scaled by the skin's HUD size over Ka0s Default's, S.HudFontSize, so the text is as
--- wide in every skin; on the player's own face, or while the owner ignores fonts, as stored. The
--- stored values are never rewritten. Both resolve at RESKIN time and enter the structure signature,
--- so an outline or skin change restyles.
function Element.FontStyle(cfg)
    local stored = cfg.fontFlags
    if stored ~= nil and FONT_FLAGS[stored] then stored = FONT_FLAGS[stored] end
    local flags = NS.Skin.FontFlags(stored)
    local size = NS.Skin.HudFontSize(cfg.fontSize or 11, cfg.fontFromSkin == true)
    return flags, size
end

--- Dress an icon texture as the cast bar's spell icon is: its art cropped the library's ICON_CROP
--- (0.08) a side past its own edge (NS.CropIcon, skinning-§11), and the skin's HUD icon border
--- (ICON_EDGE). The spell icon is always game icon art, so it is always cropped.
function Element.DressIcon(tex)
    NS.CropIcon(tex)
    NS.Skin.IconBorder(tex, ICON_EDGE)
    return tex
end

--- Add the shared regions to `root`. opts = { icon, spark, shield, marker }.
function Element.Build(root, opts)
    opts = opts or {}
    -- THE LADDER (frame-layering-§3; core/Constants.lua LAYERS.LEVEL), every rung INHERITED, never
    -- set: root regions (background, icon) < the status bar (FILL) < the border frame, a child of
    -- the bar (BORDER) < the overlay frame, a child of the border (OVERLAY). A region draws under
    -- every child frame of its own frame, so text, spark, shield and marker drawn on the bar sat
    -- under the border's edge; on the overlay they draw over it. Inherited because the whole ladder
    -- then moves with the fade frame whenever modules/RangeFade.lua restacks it: an explicit level
    -- set here at build would have to be re-asserted on every restack.
    local bar = CreateFrame("StatusBar", nil, root)
    root.bar = bar
    root.bg = root:CreateTexture(nil, "BACKGROUND")
    -- Always shown, so the overlay riding it always draws: Show border off clears its backdrop
    -- instead (applyBorder).
    root.border = CreateFrame("Frame", nil, bar, "BackdropTemplate")
    -- Mouse-off, so a click-to-target button under it keeps its click.
    local overlay = CreateFrame("Frame", nil, root.border)
    overlay:SetAllPoints(bar)
    overlay:EnableMouse(false)
    root.overlay = overlay
    root.text = overlay:CreateFontString(nil, "OVERLAY")
    root.text:SetJustifyH("LEFT")
    root.text:SetWordWrap(false)
    root.text2 = overlay:CreateFontString(nil, "OVERLAY")
    root.text2:SetJustifyH("RIGHT")
    if opts.icon then
        root.icon = root:CreateTexture(nil, "ARTWORK")
        Element.DressIcon(root.icon)
    end
    if opts.spark then
        root.spark = overlay:CreateTexture(nil, "OVERLAY")
        root.spark:SetTexture(SPARK_TEXTURE)
        root.spark:SetBlendMode("ADD")
    end
    if opts.shield then
        root.shield = overlay:CreateTexture(nil, "OVERLAY")
        root.shield:SetTexture(SHIELD_TEXTURE)
    end
    if opts.marker then
        root.marker = overlay:CreateTexture(nil, "OVERLAY")
        root.marker:SetTexture(MARKER_TEXTURE)
    end
    -- The alpha this element wants; Anchor's combat fade restores to it (modules/Anchor.lua).
    root.__alpha = 1
    return root
end

-- ── the restyle's parts ───────────────────────────────────────────────────────────────────────

-- The icon square at one end, or none. Answers how far the bar is inset on each side.
local function applyIcon(el, h, look)
    if not el.icon then return 0, 0 end
    if not look.showIcon then
        el.icon:Hide()
        return 0, 0
    end
    el.icon:Show()
    el.icon:SetSize(h, h)
    el.icon:ClearAllPoints()
    if look.iconSide == "RIGHT" then
        el.icon:SetPoint("TOPRIGHT", el, "TOPRIGHT", 0, 0)
        return 0, h
    end
    el.icon:SetPoint("TOPLEFT", el, "TOPLEFT", 0, 0)
    return h, 0
end

-- ── the HUD style the skin governs (skinning-§6) ─────────────────────────────────────────────────
--
-- Three media picks follow the skin while their composer companion (`<key>FromSkin`, default true:
-- X3 of the 2026-10-29 rollout) is on: the bar texture (`bar.texture`), the border (S.BarBorder,
-- below) and the text face (`hud.font`). Since LibKa0s
-- v1.82.0 the size scales with the skin while the face does and the flags' From skin follows the
-- Font outline (Element.FontStyle, rulings D-07 and D-09). Each resolves through the facade at
-- RESKIN time, never on the cast OnUpdate or the target ticker, and the resolved LSM key, not the
-- stored pick, enters the structure signature, so a skin switch moves the memo. A skin that leaves a
-- token alone falls back to the player's own pick. Never S.BarTexture: that records the bar and
-- would repaint it over the player's own pick once the companion is turned off (Risks R4).
--
-- The HUD's colors and shadow follow it too (FS-PF-FLIP, the owner's ruling of 2026-11-01, causes
-- D2, D3, D4 and D6), each with a companion of its own: Element.Drawn and applyFont below. A class
-- color and every meaning color come first and have no companion.
local function resolved(token, pick, fromSkin)
    if fromSkin ~= true then return pick end
    local v = NS.Skin.Resolve(token, pick, true)
    if type(v) ~= "string" or v == "" then return pick end
    return v
end

--- The media keys `cfg` draws with now: bar texture, border style, font face, then the border's
--- thickness and whether it shows. The border is S.BarBorder's whole answer, the owner's ruling of
--- 2026-11-01 and AuraMaster's reading too: a real style in the skin wins, Show border included,
--- at the skin's thickness; a skin's None is no border of its own, so the stored style, Show border
--- and thickness stand, companion on or off. The style's companion governs the thickness as well
--- (OptionsCompose `fromSkin = "bar"`). The Scope's
--- *Ignore fonts* keeps the player's own face whatever the font companion says, and the library
--- decides it: while the owner ignores fonts, S.Resolve("hud.font", pick, true) answers the stored
--- pick (LibKa0s v1.81.0, Skin minor 8), and a nil answer falls back to the pick in resolved(). The
--- exception fires OnLooksChanged, and the face it answers is in the signature, so a toggle
--- restyles.
function Element.MediaKeys(cfg)
    local style, show, size = NS.Skin.BarBorder(cfg.borderStyle, cfg.borderShow, cfg.borderSize or 1,
        cfg.borderStyleFromSkin == true)
    return resolved("bar.texture", cfg.barTexture, cfg.barTextureFromSkin), style,
        resolved("hud.font", cfg.font, cfg.fontFromSkin), size, show == true
end

-- The status bar between the insets, and the background behind it in the same texture. The skin's
-- gloss goes on once the bar has its texture (cause A3): it belongs to the skin's texture, so a
-- player's own stays plain, and the record follows a skin change with no call from here.
local function applyBar(el, textureKey, fromSkin, left, right)
    local bar = el.bar
    bar:ClearAllPoints()
    bar:SetPoint("TOPLEFT", el, "TOPLEFT", left, 0)
    bar:SetPoint("BOTTOMRIGHT", el, "BOTTOMRIGHT", -right, 0)
    local texture = NS.FetchMedia("statusbar", textureKey, C.FALLBACK_TEXTURE)
    bar:SetStatusBarTexture(texture)
    el.bg:ClearAllPoints()
    el.bg:SetAllPoints(bar)
    el.bg:SetTexture(texture)
    NS.Skin.BarGloss(bar, fromSkin)
end

-- The spark, the shield and the raid marker, each anchored ONCE. The spark rides the fill texture's
-- right edge and is never positioned from the fill, which can be secret (the KickCD lesson). The
-- marker's center sits on the configured point of the bar, nudged by its offsets, at its own size
-- or the bar's height (target and pet frames).
local function applyMarks(el, h, cfg, scale)
    local bar = el.bar
    if el.spark then
        el.spark:ClearAllPoints()
        el.spark:SetSize(math.max(8, h * 0.6), h * 2)
        el.spark:SetPoint("CENTER", bar:GetStatusBarTexture(), "RIGHT", 0, 0)
    end
    if el.shield then
        el.shield:ClearAllPoints()
        el.shield:SetSize(h * 1.6, h * 1.6)
        el.shield:SetPoint("CENTER", bar, "LEFT", 0, 0)
    end
    if el.marker then
        el.marker:ClearAllPoints()
        local own = cfg.markerSize or 0
        local side = own > 0 and own * scale or h   -- 0 is the bar's height
        el.marker:SetSize(side, side)
        el.marker:SetPoint("CENTER", bar, cfg.markerPoint or "LEFT",
            (cfg.markerOffsetX or 0) * scale, (cfg.markerOffsetY or 0) * scale)
    end
end

-- The border frame is never hidden: the overlay frame is its child (Element.Build). Not shown, or on
-- a style that is no edge, its edge is cleared and it lies over the element's own rect. `el.__edge`
-- says an edge is up, for Element.ApplyColors.
local function applyBorder(el, show, styleKey, size)
    local b = el.border
    el.__edge = show and styleKey ~= NO_EDGE
    if not el.__edge then
        b:ClearBackdrop()
        b:ClearAllPoints()
        b:SetAllPoints(el)
        return
    end
    local out = math.floor(size / 2 + 0.5)
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", el, "TOPLEFT", -out, out)
    b:SetPoint("BOTTOMRIGHT", el, "BOTTOMRIGHT", out, -out)
    b:SetBackdrop({ edgeFile = NS.FetchMedia("border", styleKey, C.FALLBACK_BORDER),
                    edgeSize = size })
end

-- One string's face, size, flags and shadow through the library's one call (S.HudFont): a 12.0.7
-- client draws only a font object's shadow, so the string wears one of its own. The stored row and
-- its companion go in as they are, and the library applies S.HudShadow's answers. Unrecorded, so a
-- skin change reaches it through the restyle, and structureSignature signs the resolved shadow.
-- One table, refilled: the library reads it and keeps nothing.
local fontOpts = {}

local function applyFont(fs, font, size, flags, cfg)
    fontOpts.face, fontOpts.size, fontOpts.flags = font, size, flags
    fontOpts.shadow, fontOpts.shadowFromSkin = cfg.fontShadow, cfg.fontShadowFromSkin == true
    NS.Skin.HudFont(fs, fontOpts)
end

-- Both text lines in the configured face: the name on the left, clipped by the right-hand one.
-- `flags` and `size` are Element.FontStyle's, resolved once per restyle.
local function applyFonts(el, cfg, fontKey, scale, flags, size)
    local font = NS.FetchMedia("font", fontKey, C.FALLBACK_FONT)
    size = size * scale
    applyFont(el.text, font, size, flags, cfg)
    applyFont(el.text2, font, size, flags, cfg)
    -- A third line, the target frame's target of target (PFE#7): same face, placed by its feature.
    if el.text3 then applyFont(el.text3, font, size, flags, cfg) end
    el.text2:ClearAllPoints()
    el.text2:SetPoint("RIGHT", el.bar, "RIGHT", -3, 0)
    el.text:ClearAllPoints()
    el.text:SetPoint("LEFT", el.bar, "LEFT", 3, 0)
    el.text:SetPoint("RIGHT", el.text2, "LEFT", -2, 0)
end

-- Every config field the structural half reads, in one string. A color picker commits every 50 ms,
-- and before this memo each commit re-laid-out every region of every element — 40 SetPoint calls
-- and a fresh backdrop table per commit on the cast bars alone (tests/perf.lua's settingsDrag; the
-- same finding KickCD recorded as F-015). IF YOU ADD A CONFIG READ TO THE STRUCTURAL HALF, ADD THE
-- FIELD HERE, or the new setting silently does nothing until some other structural field moves.
-- The three media keys are the RESOLVED ones (Element.MediaKeys): a companion toggle, a skin switch
-- or a font or texture override moves them, and the memo with them. So are the font flags and size
-- (Element.FontStyle): the Skin tab's Font outline and a skin's HUD size move them. The texture's
-- companion goes in beside its key: the gloss reads it, and a pick equal to the skin's leaves the key
-- where it was. The thickness and Show border are
-- the resolved ones, and the shadow the RESOLVED one beside its companion and stored row (LibKa0s
-- Options doc, Moving to, section 5): two skins with one face and different shadows must restyle.
local function shadowSign(cfg)
    local x, y, r, g, b, a = NS.Skin.HudShadow()
    return ("%s,%s,%s,%s,%s,%s,%s,%s"):format(tostring(x), tostring(y), tostring(r), tostring(g),
        tostring(b), tostring(a), tostring(cfg.fontShadowFromSkin), tostring(cfg.fontShadow))
end

local function structureSignature(cfg, look, scale, textureKey, styleKey, fontKey, flags, size, edgeSize,
                                  edgeShown)
    return ("%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s"):format(
        tostring(scale), tostring(cfg.width), tostring(cfg.height), tostring(cfg.anchorMode),
        tostring(cfg.matchWidth), tostring(look.showIcon), tostring(look.iconSide),
        tostring(textureKey), tostring(edgeShown), tostring(styleKey),
        tostring(edgeSize), tostring(fontKey), tostring(size),
        tostring(flags), shadowSign(cfg), tostring(cfg.markerPoint),
        tostring(cfg.markerOffsetX), tostring(cfg.markerOffsetY), tostring(cfg.markerSize),
        tostring(cfg.barTextureFromSkin))
end

local function applyMasterAlpha(el)
    el.__alpha = NS.GetSetting("alpha") or 1
    if not el.__combatFaded then el:SetAlpha(el.__alpha) end
end

--- The config-driven restyle: size, bar texture, icon layout, spark and shield placement, border,
--- fonts and master alpha. Runs on a settings or profile change, never on the hot path. `look`
--- carries the feature's icon choice ({ showIcon, iconSide }); nil for a feature without one.
--- The structural half is skipped when nothing it reads has changed; `force` re-runs it anyway.
--- Returns true when the structural half ran.
function Element.Reskin(el, cfg, look, force)
    local scale = NS.GetSetting("scale") or 1
    look = look or {}
    local textureKey, styleKey, fontKey, edgeSize, edgeShown = Element.MediaKeys(cfg)
    local flags, size = Element.FontStyle(cfg)
    local sig = structureSignature(cfg, look, scale, textureKey, styleKey, fontKey, flags, size, edgeSize,
        edgeShown)
    if force or el.__structure ~= sig then
        el.__structure = sig
        local h = (cfg.height or 16) * scale
        el:SetHeight(h)
        -- Attached and matching the party frame's width, the two edge anchors set the width.
        if cfg.anchorMode == "free" or not cfg.matchWidth then el:SetWidth((cfg.width or 100) * scale) end
        applyBar(el, textureKey, cfg.barTextureFromSkin == true, applyIcon(el, h, look))
        applyMarks(el, h, cfg, scale)
        applyBorder(el, edgeShown, styleKey, edgeSize)
        applyFonts(el, cfg, fontKey, scale, flags, size)
        applyMasterAlpha(el)
        return true
    end
    applyMasterAlpha(el)
    return false
end

--- One color as it draws: a class color that RESOLVED first, whatever the companion says (the
--- resolver's fifth return says it did); then the skin's while the companion is on, `read` being a
--- facade member and `token` its argument where it takes one; then the stored swatch. So a class
--- toggle with no class to show, an NPC or a unit not yet known, follows the skin like a bar with the
--- toggle off. With no library the stored swatch stands, though the degraded S.Color answers a
--- token's default: there is no skin to follow (S.IsEnabled).
function Element.Drawn(resolve, stored, classOn, companion, read, token)
    local r, g, b, a, classed = resolve(stored, classOn)
    if classed or companion ~= true then return r, g, b, a end
    local S = NS.Skin
    if S.IsEnabled() then
        local sr, sg, sb, sa = S[read](token)
        if sr then return sr, sg, sb, sa end
    end
    return r, g, b, a
end

--- The plain bar fill, the one fill color a skin reaches; a feature's meaning colors come before it
--- and never reach this. `token` is the owner token that keeps the feature's pixels under Ka0s
--- Default and follows `bar.fill` everywhere else (core/SkinSetup.lua).
function Element.FillColor(cfg, resolve, token)
    return Element.Drawn(resolve, cfg.barColor, cfg.useClassColorBar, cfg.barColorFromSkin, "Color", token)
end

--- The colors that can follow a unit's class: background, border and text. `resolve(stored, on)`
--- answers r, g, b, a for one swatch and its "Use class color" companion, for the unit the element
--- describes (options-ui-§17: classColorSource = "unit"), then true as a fifth return when that is
--- the class color; an unresolvable class answers the stored swatch and no fifth return. Passed in
--- rather than chosen here, because a target frame's unit can have a secret class that must never
--- reach a table lookup (Element.ClassResolver). Each also follows the skin through its own companion
--- (Element.Drawn), which an unresolved class falls through to. The text color goes on after
--- S.HudFont, so every restyle that ran its structural half is followed by a pass through here.
function Element.ApplyColors(el, cfg, resolve)
    el.bg:SetVertexColor(Element.Drawn(resolve, cfg.bgColor, cfg.useClassColorBg, cfg.bgColorFromSkin,
        "Color", "pf.barBg"))
    if el.__edge then
        el.border:SetBackdropBorderColor(Element.Drawn(resolve, cfg.borderColor, cfg.useClassColorBorder,
            cfg.borderColorFromSkin, "Color", "bar.border"))
    end
    local r, g, b, a = Element.Drawn(resolve, cfg.fontColor, cfg.useClassColorFont, cfg.fontColorFromSkin,
        "HudTextColor")
    el.text:SetTextColor(r, g, b, a)
    el.text2:SetTextColor(r, g, b, a)
    if el.text3 then el.text3:SetTextColor(r, g, b, a) end
end

--- A class token's color as the "aarrggbb" a |c escape takes, or nil. The token must be plain (a
--- caller drops a secret one first); an unknown token answers nil, and the text then draws in its
--- font color. The cast bar's target and the target frame's target of target both use it.
function Element.ClassHex(token)
    local colors = RAID_CLASS_COLORS
    local c = token ~= nil and type(colors) == "table" and colors[token] or nil
    if type(c) ~= "table" then return nil end
    if type(c.colorStr) == "string" then return c.colorStr end
    if type(c.r) ~= "number" then return nil end
    return ("ff%02x%02x%02x"):format(math.floor(c.r * 255 + 0.5), math.floor(c.g * 255 + 0.5),
        math.floor(c.b * 255 + 0.5))
end

--- The stored swatch's channels.
function Element.Stored(stored)
    if type(stored) ~= "table" then return 1, 1, 1, 1 end
    return stored.r or 1, stored.g or 1, stored.b or 1, stored.a or 1
end

-- One resolver per class token, built once: a target frame repaints its colors on every target
-- change, and a fresh closure per repaint is garbage the ticker's neighbors pay for.
local classResolvers = {}
local NO_CLASS = "\0none"

--- A resolver for a class token already known to be plain (or nil): the class color with the
--- stored alpha and a fifth return of true when the companion is on and the class resolves, the
--- stored swatch otherwise.
function Element.ClassResolver(classToken)
    local key = classToken or NO_CLASS
    local resolver = classResolvers[key]
    if resolver then return resolver end
    local c = classToken and type(RAID_CLASS_COLORS) == "table" and RAID_CLASS_COLORS[classToken]
    resolver = function(stored, on)
        local r, g, b, a = Element.Stored(stored)
        if on and type(c) == "table" and type(c.r) == "number" then return c.r, c.g, c.b, a, true end
        return r, g, b, a
    end
    classResolvers[key] = resolver
    return resolver
end

--- The stand-in a preview resolves a class on (options-ui-§17, standard v2.119.0: "A preview shows a
--- class"): the player while preview is on, nil otherwise. The library uses it only while the
--- described unit does not exist (Core minor 20), so a real party member still wins (FB-PFE-01).
function Element.StandIn()
    if NS.State.preview then return "player" end
    return nil
end

--- A resolver for a party member's own class (never secret), cached on the element, with the same
--- five returns. Out of a party the preview draws on party1, which does not exist: it resolves the
--- player stand-in, read at call time so the one cached closure serves both modes.
function Element.UnitResolver(el, unit)
    local resolver = el.__unitResolver
    if not resolver then
        resolver = function(stored, on)
            local standIn = Element.StandIn()
            local r, g, b, a = NS.ResolveColor(stored, on, unit, standIn)
            return r, g, b, a, on and NS.ClassColor(unit, standIn) ~= nil
        end
        el.__unitResolver = resolver
    end
    return resolver
end

-- ── the show decision's shared rungs (design spec §6.7) ──────────────────────────────────────────────

--- Rungs 0–1: the addon is not STOOD DOWN — for either reason, a perf-run hold or the player's own
--- `enabled` hold (slash-commands-§7) — and the master switch is on.
---
--- Step 0, and it reads the LATCH rather than a boolean of its own, so nothing can re-show an
--- element behind the stand-down's back: a combat transition, a target swap or a settings change all
--- re-enter this ladder and all get the same answer. Refusing at the source is what the standard
--- asks for instead of hiding frames imperatively, because a hidden frame comes back.
function Element.MasterShows()
    if NS.IsStoodDown() then return false end
    return NS.GetSetting("enabled") == true
end

--- Rung 4: General visibility against the event-driven combat flag (never InCombatLockdown, which
--- is a secure-write gate, events-frames-taint-§2).
function Element.VisibilityAllows()
    local mode = NS.GetSetting("visibility")
    if mode == "never" then return false end
    if mode == "inCombat" then return NS.State.inCombat == true end
    if mode == "outOfCombat" then return NS.State.inCombat ~= true end
    return true
end

--- Which rung keeps a feature's elements off the screen for every unit, in words, or nil. The words
--- are one set for all three features, in the debug trace (debug-logging-§8, the not-shown decision)
--- and the diagnostics report. Mirrors the show decisions and decides nothing itself. `off` is what to
--- say when the feature's own switch is off.
function Element.WhyNone(cfg, off)
    if NS.Perf.suspended then return "suspended by a perf run" end
    if NS.GetSetting("enabled") ~= true then return "addon disabled" end
    if not cfg.enabled then return off end
    if NS.State.preview then return nil end
    if not NS.Units.InParty() then return "not in a party" end
    if not Element.VisibilityAllows() then return "General visibility" end
    return nil
end

--- The same for one unit: the feature's rung, or the unit's own.
function Element.WhyNot(cfg, unit, off)
    local why = Element.WhyNone(cfg, off)
    if why then return why end
    if not NS.Units.IsIncluded(unit) then return "unit not included" end
    if cfg.anchorMode ~= "free" and not NS.Providers.FrameFor(unit) then return "no party frame for the unit" end
    return nil
end
