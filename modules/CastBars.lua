local _, NS = ...

-- modules/CastBars.lua — one cast bar per tracked unit (design spec §6.2).
--
-- SECRET-SAFE BY CONSTRUCTION (design spec §7). A party member's cast name, icon, interruptibility and
-- times can all be secret. The bar never reads a time: the client's duration object goes straight
-- into StatusBar:SetTimerDuration and animates engine-side. The name and icon go straight to
-- SetText/SetTexture. `notInterruptible` never meets an `if`: it picks colors through
-- Compat.BoolValue and the shield's alpha through Compat.AlphaFromBool. The end of a cast comes from
-- the stop/interrupt events, never from comparing a remaining time.
--
-- EVENTS are registered per unit on the bar's own frame with RegisterUnitEvent, only while the
-- feature is on and the unit included, so the client filters by unit in C (not a deviation; see
-- Event Subscriptions in docs/ARCHITECTURE.md). Nothing here registers a global UNIT_SPELLCAST_*
-- event.
--
-- A stop, a failure or an interrupt RE-DERIVES the unit's cast before acting on it, instead of
-- matching cast ids (which can be secret): a new cast that started before the old one's stop arrived
-- keeps its bar.

local Perf    = NS.Perf
local Compat  = NS.Compat
local Units   = NS.Units
local Element = NS.Element
local L       = NS.L

local CastBars = NS.RegisterModule({ name = "CastBars" })
NS.CastBars = CastBars

local EVENTS = {
    "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_FAILED",
    "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_DELAYED",
    "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_STOP", "UNIT_SPELLCAST_CHANNEL_UPDATE",
    "UNIT_SPELLCAST_EMPOWER_START", "UNIT_SPELLCAST_EMPOWER_STOP", "UNIT_SPELLCAST_EMPOWER_UPDATE",
    "UNIT_SPELLCAST_INTERRUPTIBLE", "UNIT_SPELLCAST_NOT_INTERRUPTIBLE",
}
CastBars.EVENTS = EVENTS

-- Which events (re)start a bar, and the kind each implies.
local STARTS = {
    UNIT_SPELLCAST_START = "cast", UNIT_SPELLCAST_DELAYED = "cast",
    UNIT_SPELLCAST_CHANNEL_START = "channel", UNIT_SPELLCAST_CHANNEL_UPDATE = "channel",
    UNIT_SPELLCAST_EMPOWER_START = "empower", UNIT_SPELLCAST_EMPOWER_UPDATE = "empower",
}
local FAILS = { UNIT_SPELLCAST_INTERRUPTED = "interrupted", UNIT_SPELLCAST_FAILED = "failed" }

local TICK      = 0.1    -- time text and stale check, seconds
local FALLBACK_ICON = 136243

-- Placeholder content for preview mode (preview-mode): one cast state per unit, each drawn full so the
-- bar's whole size shows (a part-filled one read in game as a bar shorter than its frame), so every
-- state color on the Cast Bars page shows while unlocked (TS-1 of docs/test-sim/2026-12-09/). party1
-- keeps the plain cast: it is the one bar the stand-in shows solo. party4 is held interrupted, with no
-- countdown and no fade. party3's spell name is long, so the cut before the time text shows too (TS-1 of
-- docs/test-sim/2026-12-30/): longer than the bar at the default width and font size.
local PREVIEW_ICON = 135907
local PREVIEW = {
    party1 = { kind = "cast",    label = L["Preview cast"] },
    party2 = { kind = "channel", label = L["Preview channel"] },
    party3 = { kind = "cast",    label = L["Preview cast with a long spell name"], notInterruptible = true },
    party4 = { held = "interrupted" },
    player = { kind = "cast",    label = L["Preview cast"] },
}
-- The player's bar per client, keyed by Compat.ClientKey() (clients-§3: a per-client table, not a
-- branch). The empowered cast exists on Retail only (forever-quirks-§2); Forever, an unknown client
-- and a load without the library draw PREVIEW.player's plain cast.
local PREVIEW_PLAYER = { retail = { kind = "empower", label = L["Preview empower"] } }

-- Empowered-cast stage pips (PFE#4): one thin mark at the end of each stage, up to MAX_PIPS. The
-- client's UnitEmpoweredStagePercentages answers each stage's share of the cast (the last entry is
-- the hold at full charge, so its end, the bar's own end, draws no mark). Retail only: Forever has
-- no empowered casts and no such API (forever-quirks-§2), so this stays inert there. The preview
-- draws PREVIEW_STAGES, a three-stage empower, on the player's Retail row.
local MAX_PIPS = 4
local PIP_WIDTH = 2
local PIP_END = 0.999    -- a cumulative share at or past this is the bar's end: no mark
local PREVIEW_STAGES = { 0.3, 0.25, 0.25, 0.2 }

-- The cast's target (PFE#6), drawn after the spell's name as "Flash Heal » Tank" while Show cast
-- target is on. The separator is U+00BB, not an arrow (U+2192): the default HUD face (Ka0s Prototype)
-- and most bundled faces have no arrow glyph, and every one has ». With Show spell name off the target
-- draws alone behind TARGET_LEAD.
local TARGET_SEP, TARGET_LEAD = " \194\187 ", "\194\187 "

local bars = {}          -- unit → element
CastBars.__bars = bars
local cfg                -- NS.db.profile.castbar, re-bound by rebind() (below)
-- Interrupt hold duration and Cast fade duration, seconds. Read on the bar's OnUpdate, so taken here
-- once per rebind() (options-ui-§29) and copied onto a bar as its cast ends.
local holdTime, fadeTime
local suspended = false

-- The section the `cfg` upvalue holds, re-bound to the LIVE profile at every bulk entry (refreshAll,
-- reskinAll, syncEvents). Not only on PROFILE: AceDB's SetProfile strips the OUTGOING profile of every
-- value equal to its default, in place, before the switch, and the bus runs PROFILE receivers in hash
-- order. So Preview's PROFILE receiver (its VISIBILITY), adoptProfile's skin step (OnLooksChanged) or
-- the enable latch's Resume can reach a bar first, and a preview cast filled from the stale table read
-- nil for `uninterruptibleColor` (R6-PF1). Nil until OnEnable, which every entry's guard relies on.
local function rebind()
    if cfg then
        cfg = NS.db.profile.castbar
        holdTime, fadeTime = cfg.holdDuration, cfg.fadeDuration
    end
    return cfg
end

-- The style one bar draws with (PFE#5, core/UnitStyle.lua): the section itself, or its unit's
-- read-through view when the unit has a style of its own. Every style key a bar paints is read
-- through this; the switches and the layout (enabled, fadeOut, anchorMode) stay on `cfg`.
local function style(el)
    return NS.UnitStyle.For("castbar", el.unit)
end

-- ── the show decision (design spec §6.7) ─────────────────────────────────────────────────────────────

local function shouldShow(el)
    if not Element.MasterShows() or not cfg.enabled then return false end
    if NS.State.preview then return true end
    if not Units.InParty() then return false end
    if not Element.VisibilityAllows() then return false end
    if not Units.IsIncluded(el.unit) then return false end
    if cfg.anchorMode ~= "free" and not NS.Providers.FrameFor(el.unit) then return false end
    return el.state ~= "idle"
end

-- What the trace says of a casting bar (debug-logging-§8): that it shows, or which rung hides it.
-- Both on change per unit, never per cast (§9): the shown line once until the bar was hidden for a
-- reason, the reason once until the bar shows. The end of a cast re-arms neither. `__hiddenWhy` is
-- the state the diagnostics report prints. Reached only while logging is on.
local function traceShown(el, show)
    if el.state ~= "casting" or el.__previewing then el.__hiddenWhy = nil return end
    local shows, hidden = "Cast:shows:" .. el.unit, "Cast:hidden:" .. el.unit
    if show then
        el.__hiddenWhy = nil
        if NS.DebugOnce(shows, "Cast", "%s bar shows (%s)", el.unit, el.kind) then NS.DebugForget(hidden) end
        return
    end
    local why = Element.WhyNot(cfg, el.unit, "cast bars off") or "addon stood down"
    el.__hiddenWhy = why
    if NS.DebugChanged(hidden, "Cast", "%s is casting but hidden: %s", el.unit, why) then
        NS.DebugForget(shows)
    end
end

local function refreshShown(el)
    local show = shouldShow(el)
    if show then el:Show() else el:Hide() end
    if NS.State.debug then traceShown(el, show) else el.__hiddenWhy = nil end
end

-- ── painting ──────────────────────────────────────────────────────────────────────────────────

-- The fill: the kind's color, or the uninterruptible color, chosen by a flag that may be secret. The
-- plain cast's follows the skin (Element.FillColor); the cast states are meaning colors and do not.
-- Every channel is computed from plain inputs first (a secret cannot be multiplied), then chosen.
local function applyFill(el)
    local st = style(el)
    local r, g, b, a
    if el.kind == "channel" then
        local c = st.channelColor
        r, g, b, a = c.r, c.g, c.b, c.a or 1
    elseif el.kind == "empower" then
        local c = st.empowerColor
        r, g, b, a = c.r, c.g, c.b, c.a or 1
    else
        r, g, b, a = Element.FillColor(st, Element.UnitResolver(el, el.unit), "pf.castFill")
    end
    local u, fill = st.uninterruptibleColor, st.barAlpha or 1
    local flag = el.notInterruptible
    el.bar:SetStatusBarColor(
        Compat.BoolValue(flag, u.r, r), Compat.BoolValue(flag, u.g, g),
        Compat.BoolValue(flag, u.b, b), Compat.BoolValue(flag, (u.a or 1) * fill, (a or 1) * fill))
    if st.showShield then
        Compat.AlphaFromBool(el.shield, flag, 1, 0)
    else
        el.shield:SetAlpha(0)
    end
end

-- ── empowered stage pips (PFE#4) ─────────────────────────────────────────────────────────────

local function stagesNotGiven(unit)
    NS.DebugOnce("Cast:stagesNotGiven", "Cast", "empower stages not given (%s): no stage marks", unit)
    return nil
end

--- The unit's stage shares as the client's own plain table, or nil. FAIL CLOSED: a secret table or
--- any secret entry answers nil (no pips) before a single share meets arithmetic, because whether
--- these returns are secret for a party member is unmeasured (docs/midnight-quirks.md, Empowered
--- casts). An empowered cast left without marks says why in the debug console, once per reason: the
--- call raised, the client gave nothing usable, or a value is secret.
local function readStages(unit)
    local fn = UnitEmpoweredStagePercentages
    if type(fn) ~= "function" then return nil end
    local ok, shares = pcall(fn, unit)
    if not ok then
        NS.DebugOnce("Cast:stagesRefused", "Cast", "empower stages refused (%s): %s", unit, shares)
        return nil
    end
    if Compat.IsSecret(shares) then
        NS.DebugOnce("Cast:stagesSecret", "Cast", "empower stages are secret (%s): no stage marks", unit)
        return nil
    end
    -- No answer, an answer of another shape and an empty table all leave the bar without marks.
    if type(shares) ~= "table" or shares[1] == nil then return stagesNotGiven(unit) end
    for i = 1, MAX_PIPS + 1 do
        local v = shares[i]
        if v == nil then break end
        if Compat.IsSecret(v) then
            NS.DebugOnce("Cast:stagesSecret", "Cast", "empower stages are secret (%s): no stage marks", unit)
            return nil
        end
        if type(v) ~= "number" then return stagesNotGiven(unit) end
    end
    return shares
end

--- Place the marks recorded in el.__stageAt across the bar's current width. Re-run on every
--- size change of the bar (OnSizeChanged, wired at build) and every restyle. The width is read
--- back off the bar (attached and matching the party frame, it comes from the party frame's
--- edges, not from a setting), and a bar handed a secret (the cast colors and the shield take one
--- in combat) has secret geometry (docs/midnight-quirks.md): a secret width or height draws no
--- marks rather than meeting arithmetic. Logged once to the debug console.
local function layoutPips(el)
    local pips, at, n = el.pips, el.__stageAt, el.__stageCount or 0
    if not pips then return end
    local bar = el.bar
    local w, h = bar:GetWidth(), bar:GetHeight()
    if n > 0 and (Compat.IsSecret(w) or Compat.IsSecret(h)) then
        NS.DebugOnce("Cast:stagesGeom", "Cast", "cast bar width is secret (%s): no stage marks", el.unit)
        n = 0
    end
    if n > 0 then w, h = w or 0, h or 0 end
    for i = 1, MAX_PIPS do
        local pip = pips[i]
        if i <= n then
            pip:ClearAllPoints()
            pip:SetSize(PIP_WIDTH, h)
            pip:SetPoint("CENTER", bar, "LEFT", at[i] * w, 0)
            pip:Show()
        else
            pip:Hide()
        end
    end
end

--- Paint the marks from this addon's own token `pf.stagePip` (core/SkinSetup.lua), read at call
--- time so a skin switch (reskinAll, on OnLooksChanged) draws the new skin's color.
local function paintPips(el)
    local r, g, b, a = NS.Skin.Color("pf.stagePip")
    for i = 1, MAX_PIPS do
        local pip = el.pips[i]
        if r == nil then pip:SetTexture(nil) else pip:SetColorTexture(r, g, b, a) end
    end
end

local function clearPips(el)
    el.__stageCount = 0
    layoutPips(el)
end

--- Turn plain stage shares into cumulative marks (the bar's own end excluded) and draw them.
--- `shares` is plain by construction: readStages's checks or the preview's constants.
local function setStages(el, shares)
    local at, n, sum = el.__stageAt, 0, 0
    if shares then
        for i = 1, MAX_PIPS do
            local v = shares[i]
            if v == nil then break end
            sum = sum + v
            if sum >= PIP_END then break end
            n = n + 1
            at[n] = sum
        end
    end
    el.__stageCount = n
    layoutPips(el)
end

--- The marks for what the bar shows now: an empowered cast with Show empower stages on draws its
--- stages (the preview's sample while previewing); anything else draws none.
local function applyStages(el)
    if el.kind ~= "empower" or el.state ~= "casting" or not style(el).showEmpowerStages then
        clearPips(el)
    elseif el.__previewing then
        setStages(el, PREVIEW_STAGES)
    else
        setStages(el, readStages(el.unit))
    end
end

-- ── the cast's target (PFE#6) ─────────────────────────────────────────────────────────────────

-- The target's class color: Element.ClassHex (the token is plain by construction: Compat.SpellTarget
-- drops a secret one, the preview's sample is a table row).
local classHex = Element.ClassHex

--- The main text: the spell's name, its target, both, or nothing. `name` and `target` may be secret,
--- so neither is ever truth-tested, compared with anything but nil, concatenated or measured in Lua:
--- both go straight to SetText / SetFormattedText, which render a secret. `hex` is plain or nil.
local function paintLabel(el, name, target, hex)
    local showSpell = style(el).showName and name ~= nil
    if target == nil then
        if showSpell then el.text:SetText(name) else el.text:SetText("") end
        return
    end
    local sep = TARGET_SEP
    if not showSpell then name, sep = "", TARGET_LEAD end
    if hex then
        el.text:SetFormattedText("%s%s|c%s%s|r", name, sep, hex, target)
    else
        el.text:SetFormattedText("%s%s%s", name, sep, target)
    end
end

--- The preview's target: the library's first sample protagonist in the shape a live name takes (the
--- first name and surname where names carry one, forever-quirks-§4), in its class color; without
--- LibKa0s-Sim-1.0 the "Preview target" label, uncolored (preview-mode, *Sample characters*).
local function previewTarget()
    local Sim = LibStub and LibStub("LibKa0s-Sim-1.0", true)
    local person = Sim and Sim.Sample and Sim.Sample()[1]
    if type(person) ~= "table" then return L["Preview target"], nil end
    return person.surname ~= nil and person.fullName or person.name, classHex(person.classFile)
end

-- ── the per-bar clock (only while something is showing) ──────────────────────────────────────

local onUpdate

local function setTicking(el, on)
    if on and not el.__ticking then
        el.__ticking, el.tick = true, 0
        el:SetScript("OnUpdate", onUpdate)
    elseif not on and el.__ticking then
        el.__ticking = false
        el:SetScript("OnUpdate", nil)
    end
end

local function idle(el)
    el.state, el.kind, el.duration, el.notInterruptible = "idle", nil, nil, nil
    clearPips(el)
    setTicking(el, false)
    el:SetAlpha(el.__alpha or 1)
    refreshShown(el)
end

--- Show what `el.unit` is casting now, or go idle when it is casting nothing.
local function start(el, hint)
    local kind, name, texture, notInterruptible = Compat.CastInfo(el.unit, hint)
    if not kind then
        idle(el)
        return
    end
    el.kind, el.state, el.notInterruptible = kind, "casting", notInterruptible
    el.duration = Compat.CastDuration(el.unit, kind)
    el.__manualFill = not Compat.ApplyTimer(el.bar, el.duration, kind)
    if el.__manualFill then
        if el.duration then
            el.bar:SetMinMaxValues(0, el.duration:GetTotalDuration())
        else
            el.bar:SetMinMaxValues(0, 1)
            el.bar:SetValue(0)
        end
    end
    -- Compared with nil, never truth-tested: the name may be secret (docs/midnight-quirks.md §2).
    -- An `x and name or ""` would truth-test it in the `or`. The target is read at each start (a
    -- re-target mid-cast is a new cast to the client), and only while Show cast target is on.
    local st = style(el)
    local target, classToken
    if st.showTarget then target, classToken = Compat.SpellTarget(el.unit) end
    paintLabel(el, name, target, classHex(classToken))
    el.text2:SetText("")
    if el.icon then el.icon:SetTexture(texture == nil and FALLBACK_ICON or texture) end
    if st.showSpark then el.spark:Show() else el.spark:Hide() end
    applyFill(el)
    applyStages(el)
    el:SetAlpha(el.__alpha or 1)
    setTicking(el, true)
    refreshShown(el)
end

--- The hold paint of an interrupted or failed cast: frozen full in the failed color, with the client's
--- own localized word. Shared by stop() and the preview's held placeholder, which counts and logs
--- nothing (a preview writes nothing, preview-mode).
local function paintHeld(el, reason)
    local st = style(el)
    local c = st.failedColor
    clearPips(el)
    el.spark:Hide()
    el.shield:SetAlpha(0)
    el.bar:SetMinMaxValues(0, 1)
    el.bar:SetValue(1)
    el.bar:SetStatusBarColor(c.r, c.g, c.b, (c.a or 1) * (st.barAlpha or 1))
    el.text:SetText(reason == "failed" and (FAILED or L["Failed"]) or (INTERRUPTED or L["Interrupted"]))
    el.text2:SetText("")
end

--- Begin the fade. The bar keeps the length it started with, so a slider moved mid-fade waits for
--- the next cast that ends.
local function beginFade(el)
    el.state, el.fade, el.fadeLength = "fading", fadeTime, fadeTime
end

--- End the current cast: plainly (hide or fade), or as interrupted/failed (hold in the failed
--- color with the client's own localized word, then fade).
local function stop(el, reason)
    if el.state ~= "casting" then return end
    el.kind, el.duration, el.notInterruptible = nil, nil, nil
    if reason then
        el.state, el.hold = "holding", holdTime
        paintHeld(el, reason)
        NS.CombatStats.castsInterrupted = (NS.CombatStats.castsInterrupted or 0) + 1
        NS.Debug("Cast", "%s %s", el.unit, reason)
        return
    end
    el.spark:Hide()
    el.shield:SetAlpha(0)
    clearPips(el)
    if cfg.fadeOut then
        beginFade(el)
        return
    end
    idle(el)
end

-- One step per bar state. A bar only ticks while it is casting, holding an interrupt, or fading.

-- Casting: the manual fill (a build without SetTimerDuration), then at TICK intervals the stale
-- check and the time text.
local function tickCasting(el, elapsed)
    local d = el.duration
    if el.__manualFill and d then
        el.bar:SetValue(el.kind == "channel" and d:GetRemainingDuration() or d:GetElapsedDuration())
    end
    el.tick = el.tick + elapsed
    if el.tick < TICK then return end
    el.tick = 0
    -- A stop the client never sent (CC, a zone change): nil-ness is never secret.
    if UnitCastingInfo(el.unit) == nil and UnitChannelInfo(el.unit) == nil then
        stop(el, nil)
    elseif d and style(el).showTime then
        el.text2:SetFormattedText("%.1f", d:GetRemainingDuration())
    end
end

-- Holding an interrupted or failed cast: count down, then fade or hide.
local function tickHolding(el, elapsed)
    el.hold = el.hold - elapsed
    if el.hold > 0 then return end
    if cfg.fadeOut then beginFade(el) else idle(el) end
end

-- Fading out: alpha down to nothing, then idle.
local function tickFading(el, elapsed)
    el.fade = el.fade - elapsed
    if el.fade <= 0 then
        idle(el)
        return
    end
    el:SetAlpha((el.__alpha or 1) * el.fade / el.fadeLength)
end

-- Built once at file load; the handler only looks a step up.
local TICKS = { casting = tickCasting, holding = tickHolding, fading = tickFading }

function onUpdate(el, elapsed)
    local t0 = Perf.on and debugprofilestop()
    local step = TICKS[el.state]
    if step then step(el, elapsed) end
    if t0 then Perf.Note("castTick", debugprofilestop() - t0) end
end

-- ── events ────────────────────────────────────────────────────────────────────────────────────

-- The other end of a cast event: the client gave no cast to show. Once per unit until one is read.
local function traceRead(el)
    local key = "Cast:unread:" .. el.unit
    if el.state == "casting" then
        NS.DebugForget(key)
    else
        NS.DebugOnce(key, "Cast", "%s cast event, but the client gives no cast", el.unit)
    end
end

local function render(el, hint)
    local t1 = Perf.on and debugprofilestop()
    start(el, hint)
    if el.state == "casting" then
        NS.CombatStats.castsStarted = (NS.CombatStats.castsStarted or 0) + 1
    end
    if NS.State.debug then traceRead(el) end
    if t1 then Perf.Note("castRender", debugprofilestop() - t1, "castEvent") end
end

local function onEvent(el, event)
    if el.__previewing then return end
    local t0 = Perf.on and debugprofilestop()
    local hint = STARTS[event]
    if hint then
        render(el, hint)
    elseif event == "UNIT_SPELLCAST_INTERRUPTIBLE" or event == "UNIT_SPELLCAST_NOT_INTERRUPTIBLE" then
        if el.state == "casting" then
            -- A plain flag from the event's own name replaces the possibly secret one.
            el.notInterruptible = event == "UNIT_SPELLCAST_NOT_INTERRUPTIBLE"
            applyFill(el)
        end
    elseif Compat.CastInfo(el.unit) then
        -- A stop or failure, but the unit is already casting again: keep the bar on the new cast.
        render(el, el.kind)
    else
        stop(el, FAILS[event])
    end
    if t0 then Perf.Note("castEvent", debugprofilestop() - t0) end
end

-- ── preview (preview-mode: placeholder data through the real render path) ────────────────────

local function previewSpec(unit)
    if unit == "player" then
        local key = Compat.ClientKey()
        return key ~= nil and PREVIEW_PLAYER[key] or PREVIEW.player
    end
    return PREVIEW[unit]
end

-- The unit's placeholder through the live paint: applyFill for a cast, a channel or an empower (the
-- uninterruptible flag picking its color and shield exactly as live), paintHeld for the interrupt.
local function renderPreview(el)
    local spec = previewSpec(el.unit)
    el.__previewing = true
    el.duration = nil
    setTicking(el, false)
    if el.icon then el.icon:SetTexture(PREVIEW_ICON) end
    if spec.held then
        el.kind, el.state, el.notInterruptible = nil, "holding", nil
        paintHeld(el, spec.held)
    else
        el.kind, el.state, el.notInterruptible = spec.kind, "casting", spec.notInterruptible == true
        el.bar:SetMinMaxValues(0, 1)
        el.bar:SetValue(1)
        local st = style(el)
        local target, hex
        if st.showTarget then target, hex = previewTarget() end
        paintLabel(el, spec.label, target, hex)
        el.text2:SetText(st.showTime and "1.2" or "")
        if st.showSpark then el.spark:Show() else el.spark:Hide() end
        applyFill(el)
        applyStages(el)
    end
    el:SetAlpha(el.__alpha or 1)
end

local function refresh(el)
    if NS.State.preview then
        renderPreview(el)
    elseif el.__previewing then
        el.__previewing = nil
        start(el)
        return
    end
    refreshShown(el)
end

local function refreshAll()
    rebind()
    for _, unit in ipairs(Units.LIST) do refresh(bars[unit]) end
end

-- ── configuration ─────────────────────────────────────────────────────────────────────────────

local function reskinAll()
    rebind()
    local t0 = Perf.on and debugprofilestop()
    for _, unit in ipairs(Units.LIST) do
        local el = bars[unit]
        local st = style(el)
        Element.Reskin(el, st, st)
        paintPips(el)
        -- A party member's own class is never secret, so the library resolver is safe here.
        Element.ApplyColors(el, st, Element.UnitResolver(el, unit))
        if el.state == "casting" then
            applyFill(el)
            applyStages(el)
        end
    end
    if t0 then Perf.Note("reskin", debugprofilestop() - t0) end
end

-- The colors that follow a unit's class (background, border, text) for every bar, without the
-- restyle: a party flip, a preview toggle or a roster change moves the unit each bar describes, and
-- those colors are otherwise painted only on a config change (FB-PFE-01). A party member's own class
-- is never secret. Plain frames, so legal in combat.
local function recolorAll()
    for _, unit in ipairs(Units.LIST) do
        local el = bars[unit]
        if el then Element.ApplyColors(el, style(el), Element.UnitResolver(el, unit)) end
    end
end

-- Registered only while the feature is on and the unit included: a disabled unit costs no dispatch.
local function syncEvents()
    rebind()
    local on = not suspended and NS.GetSetting("enabled") == true and cfg.enabled and Units.InParty()
    local changed, listening = 0, 0
    for _, unit in ipairs(Units.LIST) do
        local el = bars[unit]
        if on and Units.IsIncluded(unit) then
            if not el.__registered then
                for i = 1, #EVENTS do
                    NS.SafeRegisterUnitEvent(el, EVENTS[i], NS.RejectedEvents, unit)
                end
                el.__registered = true
                changed = changed + 1
                start(el)
            end
            listening = listening + 1
        elseif el.__registered then
            el:UnregisterAllEvents()
            el.__registered = false
            changed = changed + 1
            idle(el)
        end
    end
    if changed > 0 then NS.Debug("Cast", "listening for %d unit(s)", listening) end
end

-- ── lifecycle ─────────────────────────────────────────────────────────────────────────────────

-- Anchor's reads are LIVE, never the `cfg` upvalue: the PROFILE handler that re-binds `cfg` may run
-- after Anchor's own (modules/Anchor.lua, placementOf).
local function liveSection() return NS.db.profile.castbar end

local function slotSize()
    local scale = NS.GetSetting("scale") or 1
    local c = liveSection()
    return (c.width or 140) * scale, (c.height or 16) * scale
end

function CastBars:OnEnable()
    cfg = NS.db.profile.castbar
    rebind()
    for _, unit in ipairs(Units.LIST) do
        -- Parented to the unit's cast bar fade frame, which dims it when the member is out of range
        -- (modules/RangeFade.lua).
        local el = CreateFrame("Frame", "PartyFrameEnhancedCastBar_" .. unit, NS.RangeFade.Parent(unit, "castbar"))
        Element.Build(el, { icon = true, spark = true, shield = true })
        el.unit, el.state = unit, "idle"
        -- The stage marks ride the overlay's ARTWORK layer: over the fill and the border, under the
        -- text (OVERLAY). Built once, hidden until an empowered cast asks for them.
        el.pips, el.__stageAt, el.__stageCount = {}, {}, 0
        for i = 1, MAX_PIPS do
            local pip = el.overlay:CreateTexture(nil, "ARTWORK")
            pip:Hide()
            el.pips[i] = pip
        end
        el.bar:SetScript("OnSizeChanged", function() layoutPips(el) end)
        el:SetScript("OnEvent", onEvent)
        el:Hide()
        bars[unit] = el
    end
    NS.Anchor.Register({
        key = "castbar", label = L["Cast bars"], secure = false, elements = bars,
        config = liveSection,
        slotSize = slotSize,
        defaultPosition = { "CENTER", 0, -180 },
    })
    reskinAll()
    syncEvents()
    NS.Anchor.Apply("castbar")
end

function CastBars:Suspend()
    suspended = true
    syncEvents()
end

function CastBars:Resume()
    suspended = false
    syncEvents()
    refreshAll()
end

local ev = NS.NewBusTarget()
CastBars.__ev = ev

ev:RegisterMessage(NS.MSG.CONFIG, function(_, section)
    if not cfg then return end
    if section == "castbar" or section == "master" then
        reskinAll()
        syncEvents()
        refreshAll()
    elseif section == "general" then
        syncEvents()
        refreshAll()
    end
end)
ev:RegisterMessage(NS.MSG.PROFILE, function()
    if not cfg then return end
    reskinAll()
    syncEvents()
    refreshAll()
end)
-- VISIBILITY also carries the party flip (core/PartyFrameEnhanced.lua), so events follow it.
ev:RegisterMessage(NS.MSG.VISIBILITY, function()
    if not cfg then return end
    syncEvents()
    recolorAll()
    refreshAll()
end)
-- A member joining, leaving or swapping slots inside a party publishes no VISIBILITY (only the party
-- flip does), and the new occupant's class is what the text colors follow. Out of a party the bars
-- are hidden and the flip's VISIBILITY already recolored them, so a raid's roster changes skip it.
NS.SafeRegisterEvent(ev, "GROUP_ROSTER_UPDATE", function()
    if cfg and Units.InParty() then recolorAll() end
end, NS.RejectedEvents)
ev:RegisterMessage(NS.MSG.LAYOUT, function() if cfg then refreshAll() end end)

-- A skin switch, a font or texture override, or EllesmereUI's looks moving restyles every cast bar
-- (skinning-§6): the media keys a companion follows resolve anew. Not a bus message: the library
-- owns the notification, and a hidden, stood-down bar restyled here is drawn right when it comes
-- back. Cast bars are plain frames, so no secure write is involved.
NS.Skin.OnLooksChanged(function() if cfg then reskinAll() end end)
