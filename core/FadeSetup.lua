local addonName, NS = ...

-- core/FadeSetup.lua — the window fade's seam (LibKa0s#98; LibKa0s-Widgets-1.0's WidgetsFade,
-- v1.134.0). The fader, its ramp, the reversal, the combat rule and the secure rule are the
-- library's. This file says where this addon's General > Window settings live and publishes
-- the three calls the addon's own display makes, NS.Fade.Show, NS.Fade.Hide and NS.Fade.Shown.
--
-- THE CONFIG IS REGISTERED AT FILE LOAD, as a function source, so it is read at every show and hide:
-- a settings write or a profile switch needs nothing else, and before NS:InitDB the getter answers
-- nil and the library reads its own defaults, which are this addon's (defaults/Profile.lua). The
-- owner name is the folder name, the same string the library's own windows (the debug console, its
-- copy window, the performance panel and the skin picker) fade under, so they follow the setting too. The library reads Tool window scale
-- (`toolScale`, LibKa0s#167) from the same table, for those windows.
--
-- WHAT IS ROUTED (call C8 of Ka0sAddonsCommonTasks docs/2026-12-15-FADE_AND_FOLDED_MARKER): preview's
-- stand-in party frame (modules/StandIn.lua), the one display this addon builds on its own. The
-- elements are not: a cast bar shows and hides per cast and keeps its own cast-end fade (Cast Bars >
-- Fade out), the target and pet frames are secure buttons the client's state driver shows, and the
-- per-unit fade frames and holders are containers whose alpha is the out-of-range fade's.
--
-- After core/CoreSetup.lua, before every module: modules/StandIn.lua takes NS.Fade at call time.

local W = LibStub and LibStub("LibKa0s-Widgets-1.0", true)

local Fade = {}
NS.Fade = Fade

if not (W and W.FadeShow and W.RegisterFade) then
    -- Degrade, never error: with no library there is no fader, so a show and a hide are immediate and
    -- the logical state is the frame's own.
    function Fade.Show(frame) frame:Show() end
    function Fade.Hide(frame) frame:Hide() end
    function Fade.Shown(frame) return frame:IsShown() == true end
    return
end

W.RegisterFade(addonName, function()
    local p = NS.db and NS.db.profile
    return p and p.general
end)

--- Show `frame` with a fade-in, or reverse a fade-out under way from its alpha now.
function Fade.Show(frame) W.FadeShow(frame, addonName) end

--- Fade `frame` out, then Hide it.
function Fade.Hide(frame) W.FadeHide(frame, addonName) end

--- Whether `frame` is LOGICALLY shown: false from the moment a fade-out starts (call C5).
function Fade.Shown(frame) return W.FadeShown(frame) end
