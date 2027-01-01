-- tests/test_settings_layout.lua — the settings layout (item 020, 2026-10-24): where every row is
-- drawn, under which tab and heading, in which order, with which words. And the guard that a layout
-- change stays a layout change: every stored path, its page, type, default, range, values, and
-- whether it has an onChange, a dim or a shownWhen, pinned as it was before the layout moved.

local T = _G.PFE_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local NS = T.NS

-- ── the guard: the SET of settings, and everything stored or behavioral about each ──────────

local function ser(v)
  if type(v) == "table" then
    local keys = {}
    for k in pairs(v) do keys[#keys + 1] = k end
    table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
    local parts = {}
    for _, k in ipairs(keys) do parts[#parts + 1] = tostring(k) .. "=" .. ser(v[k]) end
    return "{" .. table.concat(parts, ",") .. "}"
  elseif type(v) == "function" then return "fn"
  else return tostring(v) end
end

local function valueKeys(values)
  if type(values) ~= "table" then return ser(values) end
  local keys = {}
  for k in pairs(values) do keys[#keys + 1] = tostring(k) end
  table.sort(keys)
  return table.concat(keys, ",")
end

-- What a layout change must leave alone. Labels, tooltips, group, subgroup and order are absent on
-- purpose: those are exactly what a layout change moves.
local function signature(row)
  return table.concat({ tostring(row.page), tostring(row.type), ser(row.default), ser(row.min),
    ser(row.max), ser(row.step), valueKeys(row.values), tostring(row.sessionOnly == true),
    "onChange=" .. tostring(row.onChange ~= nil), "dim=" .. tostring(row.disabledIf ~= nil),
    "shown=" .. ser(row.shownWhen) }, "|")
end

-- The client's default skin under the active kit profile (LibKa0s v1.94.0, skinning-§2): WoW Forever
-- on forever, Ka0s Default on retail. Pinned from the profile, never read back from the addon.
local CLIENT_SKIN = dofile("tests/_kit/mock_client.lua").current() == "forever" and "forever" or "ka0s"

-- Pinned from the schema at the commit before item 020's first edit (93e4eb3). Regenerate only for
-- a change that is MEANT to add, remove or redefine a setting, never for a layout move.
local PINNED = {
  ["alpha"] = "general|number|1|0|1|0.05|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.anchorMode"] = "castbar|string|attached|nil|nil|nil|attached,free|false|onChange=false|dim=false|shown=nil",
  ["castbar.barAlpha"] = "castbar|number|1|0|1|0.05|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.barColor"] = "castbar|color|{a=1,b=0,g=0.7,r=1}|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.barTexture"] = "castbar|string|Ka0s Default|nil|nil|nil|fn|false|onChange=false|dim=true|shown=nil",
  ["castbar.barTextureFromSkin"] = "castbar|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.barColorFromSkin"] = "castbar|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.bgColorFromSkin"] = "castbar|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.borderColorFromSkin"] = "castbar|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.fontColorFromSkin"] = "castbar|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.fontShadowFromSkin"] = "castbar|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.bgColor"] = "castbar|color|{a=0.6,b=0,g=0,r=0}|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.borderColor"] = "castbar|color|{a=1,b=0,g=0,r=0}|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.borderShow"] = "castbar|bool|false|nil|nil|nil|nil|false|onChange=false|dim=true|shown=nil",
  ["castbar.borderSize"] = "castbar|number|8|0|16|1|nil|false|onChange=false|dim=true|shown=nil",
  ["castbar.borderStyle"] = "castbar|string|Blizzard Tooltip|nil|nil|nil|fn|false|onChange=false|dim=true|shown=nil",
  ["castbar.borderStyleFromSkin"] = "castbar|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.channelColor"] = "castbar|color|{a=1,b=1,g=0.7,r=0.3}|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.empowerColor"] = "castbar|color|{a=1,b=1,g=0.5,r=0.8}|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.enabled"] = "castbar|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.fadeOut"] = "castbar|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  -- The two times a cast bar lingers (settings review 2026-12-30, D-2): meant to be added.
  ["castbar.fadeDuration"] = "castbar|number|0.3|0.1|2|0.1|nil|false|onChange=false|dim=true|shown=nil",
  ["castbar.holdDuration"] = "castbar|number|0.5|0|3|0.1|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.failedColor"] = "castbar|color|{a=1,b=0.2,g=0.2,r=0.9}|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.font"] = "castbar|string|Ka0s Prototype|nil|nil|nil|fn|false|onChange=false|dim=true|shown=nil",
  ["castbar.fontFromSkin"] = "castbar|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.fontColor"] = "castbar|color|{a=1,b=1,g=1,r=1}|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.fontFlags"] = "castbar|string|@skin|nil|nil|nil|,@skin,MONOCHROME,OUTLINE,OUTLINE, MONOCHROME,THICKOUTLINE|false|onChange=false|dim=false|shown=nil",
  ["castbar.fontShadow"] = "castbar|bool|false|nil|nil|nil|nil|false|onChange=false|dim=true|shown=nil",
  ["castbar.fontSize"] = "castbar|number|11|6|32|1|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.growth"] = "castbar|string|DOWN|nil|nil|nil|DOWN,LEFT,RIGHT,UP|false|onChange=false|dim=false|shown={equals=free,path=castbar.anchorMode}",
  ["castbar.height"] = "castbar|number|16|8|60|1|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.iconSide"] = "castbar|string|LEFT|nil|nil|nil|LEFT,RIGHT|false|onChange=false|dim=true|shown=nil",
  ["castbar.matchWidth"] = "castbar|bool|true|nil|nil|nil|nil|false|onChange=false|dim=true|shown=nil",
  ["castbar.offsetX"] = "castbar|number|0|-200|200|1|nil|false|onChange=false|dim=false|shown={equals=attached,path=castbar.anchorMode}",
  ["castbar.offsetY"] = "castbar|number|0|-200|200|1|nil|false|onChange=false|dim=false|shown={equals=attached,path=castbar.anchorMode}",
  ["castbar.point"] = "castbar|string|TOP|nil|nil|nil|BOTTOM,BOTTOMLEFT,BOTTOMRIGHT,CENTER,LEFT,RIGHT,TOP,TOPLEFT,TOPRIGHT|false|onChange=false|dim=false|shown={equals=attached,path=castbar.anchorMode}",
  ["castbar.relativePoint"] = "castbar|string|TOP|nil|nil|nil|BOTTOM,BOTTOMLEFT,BOTTOMRIGHT,CENTER,LEFT,RIGHT,TOP,TOPLEFT,TOPRIGHT|false|onChange=false|dim=false|shown={equals=attached,path=castbar.anchorMode}",
  ["castbar.showEmpowerStages"] = "castbar|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.showIcon"] = "castbar|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.showName"] = "castbar|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.showShield"] = "castbar|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.showSpark"] = "castbar|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.showTarget"] = "castbar|bool|false|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.showTime"] = "castbar|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.spacing"] = "castbar|number|4|0|40|1|nil|false|onChange=false|dim=false|shown={equals=free,path=castbar.anchorMode}",
  ["castbar.uninterruptibleColor"] = "castbar|color|{a=1,b=0.6,g=0.6,r=0.6}|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.useClassColorBar"] = "castbar|bool|false|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.useClassColorBg"] = "castbar|bool|false|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.useClassColorBorder"] = "castbar|bool|false|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.useClassColorFont"] = "castbar|bool|false|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["castbar.width"] = "castbar|number|140|40|400|1|nil|false|onChange=false|dim=true|shown=nil",
  ["enabled"] = "general|bool|true|nil|nil|nil|nil|false|onChange=true|dim=false|shown=nil",
  ["general.includePlayer"] = "general|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  -- The window fade (LibKa0s#98, FF-2): three settings MEANT to be added, from the library's O.FadeRows.
  ["general.fade"] = "general|bool|true|nil|nil|nil|nil|false|onChange=true|dim=false|shown=nil",
  ["general.fadeIn"] = "general|number|0.2|0|1|0.05|nil|false|onChange=true|dim=true|shown=nil",
  ["general.fadeOut"] = "general|number|0.2|0|1|0.05|nil|false|onChange=true|dim=true|shown=nil",
  -- Tool window scale (LibKa0s#167, RV-PF): FadeRows' opt-in fourth row, meant to be added too.
  ["general.toolScale"] = "general|number|1|0.5|2|0.05|nil|false|onChange=true|dim=false|shown=nil",
  ["general.provider"] = "general|string|auto|nil|nil|nil|auto,blizzard,ellesmere|false|onChange=false|dim=false|shown=nil",
  ["general.rangeAlphaCast"] = "general|number|0.5|0|1|0.05|nil|false|onChange=false|dim=true|shown=nil",
  ["general.rangeAlphaPet"] = "general|number|0.5|0|1|0.05|nil|false|onChange=false|dim=true|shown=nil",
  ["general.rangeAlphaTarget"] = "general|number|0.5|0|1|0.05|nil|false|onChange=false|dim=true|shown=nil",
  ["general.rangeFadeMode"] = "general|string|copy|nil|nil|nil|copy,off,own|false|onChange=false|dim=false|shown=nil",
  ["general.strata"] = "general|string|auto|nil|nil|nil|auto,background,dialog,high,low,medium|false|onChange=false|dim=false|shown=nil",
  ["general.tickInterval"] = "general|number|0.2|0.1|1|0.05|nil|false|onChange=false|dim=true|shown=nil",
  ["general.updateHealth"] = "general|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["global.minimap.shown"] = "general|bool|true|nil|nil|nil|nil|false|onChange=true|dim=false|shown=nil",
  ["locked"] = "general|bool|true|nil|nil|nil|nil|false|onChange=true|dim=false|shown=nil",
  ["pet.anchorMode"] = "pet|string|attached|nil|nil|nil|attached,free|false|onChange=false|dim=false|shown=nil",
  ["pet.barAlpha"] = "pet|number|1|0|1|0.05|nil|false|onChange=false|dim=false|shown=nil",
  ["pet.barColor"] = "pet|color|{a=1,b=0.35,g=0.7,r=0.35}|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["pet.barTexture"] = "pet|string|Ka0s Default|nil|nil|nil|fn|false|onChange=false|dim=true|shown=nil",
  ["pet.barTextureFromSkin"] = "pet|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["pet.barColorFromSkin"] = "pet|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["pet.bgColorFromSkin"] = "pet|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["pet.borderColorFromSkin"] = "pet|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["pet.fontColorFromSkin"] = "pet|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["pet.fontShadowFromSkin"] = "pet|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["pet.bgColor"] = "pet|color|{a=0.6,b=0,g=0,r=0}|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["pet.borderColor"] = "pet|color|{a=1,b=0,g=0,r=0}|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["pet.borderShow"] = "pet|bool|false|nil|nil|nil|nil|false|onChange=false|dim=true|shown=nil",
  ["pet.borderSize"] = "pet|number|8|0|16|1|nil|false|onChange=false|dim=true|shown=nil",
  ["pet.borderStyle"] = "pet|string|Blizzard Tooltip|nil|nil|nil|fn|false|onChange=false|dim=true|shown=nil",
  ["pet.borderStyleFromSkin"] = "pet|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["pet.clickToTarget"] = "pet|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["pet.enabled"] = "pet|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["pet.font"] = "pet|string|Ka0s Prototype|nil|nil|nil|fn|false|onChange=false|dim=true|shown=nil",
  ["pet.fontFromSkin"] = "pet|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["pet.fontColor"] = "pet|color|{a=1,b=1,g=1,r=1}|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["pet.fontFlags"] = "pet|string|@skin|nil|nil|nil|,@skin,MONOCHROME,OUTLINE,OUTLINE, MONOCHROME,THICKOUTLINE|false|onChange=false|dim=false|shown=nil",
  ["pet.fontShadow"] = "pet|bool|false|nil|nil|nil|nil|false|onChange=false|dim=true|shown=nil",
  ["pet.fontSize"] = "pet|number|9|6|32|1|nil|false|onChange=false|dim=false|shown=nil",
  ["pet.growth"] = "pet|string|DOWN|nil|nil|nil|DOWN,LEFT,RIGHT,UP|false|onChange=false|dim=false|shown={equals=free,path=pet.anchorMode}",
  ["pet.height"] = "pet|number|14|8|60|1|nil|false|onChange=false|dim=false|shown=nil",
  ["pet.markerOffsetX"] = "pet|number|0|-100|100|1|nil|false|onChange=false|dim=true|shown=nil",
  ["pet.markerOffsetY"] = "pet|number|0|-100|100|1|nil|false|onChange=false|dim=true|shown=nil",
  ["pet.markerSize"] = "pet|number|0|0|64|1|nil|false|onChange=false|dim=true|shown=nil",   -- D-3 of docs/settings/2026-12-30/
  ["pet.markerPoint"] = "pet|string|TOP|nil|nil|nil|BOTTOM,BOTTOMLEFT,BOTTOMRIGHT,CENTER,LEFT,RIGHT,TOP,TOPLEFT,TOPRIGHT|false|onChange=false|dim=true|shown=nil",
  ["pet.matchWidth"] = "pet|bool|false|nil|nil|nil|nil|false|onChange=false|dim=true|shown=nil",
  ["pet.offsetX"] = "pet|number|4|-200|200|1|nil|false|onChange=false|dim=false|shown={equals=attached,path=pet.anchorMode}",
  ["pet.offsetY"] = "pet|number|-20|-200|200|1|nil|false|onChange=false|dim=false|shown={equals=attached,path=pet.anchorMode}",
  ["pet.point"] = "pet|string|TOPLEFT|nil|nil|nil|BOTTOM,BOTTOMLEFT,BOTTOMRIGHT,CENTER,LEFT,RIGHT,TOP,TOPLEFT,TOPRIGHT|false|onChange=false|dim=false|shown={equals=attached,path=pet.anchorMode}",
  ["pet.relativePoint"] = "pet|string|TOPRIGHT|nil|nil|nil|BOTTOM,BOTTOMLEFT,BOTTOMRIGHT,CENTER,LEFT,RIGHT,TOP,TOPLEFT,TOPRIGHT|false|onChange=false|dim=false|shown={equals=attached,path=pet.anchorMode}",
  ["pet.showMarker"] = "pet|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["pet.showName"] = "pet|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["pet.showPercent"] = "pet|bool|false|nil|nil|nil|nil|false|onChange=false|dim=true|shown=nil",
  ["pet.spacing"] = "pet|number|4|0|40|1|nil|false|onChange=false|dim=false|shown={equals=free,path=pet.anchorMode}",
  ["pet.useClassColorBar"] = "pet|bool|false|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["pet.useClassColorBg"] = "pet|bool|false|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["pet.useClassColorBorder"] = "pet|bool|false|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["pet.useClassColorFont"] = "pet|bool|false|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["pet.width"] = "pet|number|80|40|400|1|nil|false|onChange=false|dim=true|shown=nil",
  ["scale"] = "general|number|1|0.5|2|0.05|nil|false|onChange=false|dim=false|shown=nil",
  ["skin.font"] = "general|string||nil|nil|nil|nil|false|onChange=true|dim=false|shown=nil",
  ["skin.ignoreFonts"] = "general|bool|false|nil|nil|nil|nil|false|onChange=true|dim=false|shown=nil",
  ["skin.ignorePanel"] = "general|bool|true|nil|nil|nil|nil|false|onChange=true|dim=false|shown=nil",
  ["skin.outline"] = "general|string|hud|nil|nil|nil|all,hud,off|false|onChange=true|dim=false|shown=nil",
  ["skin.pickerSeen"] = "general|bool|false|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["skin.skin"] = "general|string|" .. CLIENT_SKIN .. "|nil|nil|nil|azeroth,contrast,ember,forever,glass,ka0s,midnight,obsidian,wow|false|onChange=true|dim=false|shown=nil",
  ["skin.source"] = "general|string|ka0s|nil|nil|nil|eui,ka0s|false|onChange=true|dim=false|shown=nil",
  ["skin.texture"] = "general|string||nil|nil|nil|nil|false|onChange=true|dim=false|shown=nil",
  ["state.debugConsole"] = "general|bool|nil|nil|nil|nil|nil|true|onChange=true|dim=false|shown=nil",
  ["target.showToT"] = "target|bool|false|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["target.totPoint"] = "target|string|BOTTOM|nil|nil|nil|BOTTOM,TOP|false|onChange=false|dim=true|shown=nil",
  ["target.anchorMode"] = "target|string|attached|nil|nil|nil|attached,free|false|onChange=false|dim=false|shown=nil",
  ["target.barAlpha"] = "target|number|1|0|1|0.05|nil|false|onChange=false|dim=false|shown=nil",
  ["target.barColor"] = "target|color|{a=1,b=0.25,g=0.75,r=0.25}|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["target.barTexture"] = "target|string|Ka0s Default|nil|nil|nil|fn|false|onChange=false|dim=true|shown=nil",
  ["target.barTextureFromSkin"] = "target|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["target.barColorFromSkin"] = "target|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["target.bgColorFromSkin"] = "target|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["target.borderColorFromSkin"] = "target|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["target.fontColorFromSkin"] = "target|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["target.fontShadowFromSkin"] = "target|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["target.bgColor"] = "target|color|{a=0.6,b=0,g=0,r=0}|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["target.borderColor"] = "target|color|{a=1,b=0,g=0,r=0}|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["target.borderShow"] = "target|bool|false|nil|nil|nil|nil|false|onChange=false|dim=true|shown=nil",
  ["target.borderSize"] = "target|number|8|0|16|1|nil|false|onChange=false|dim=true|shown=nil",
  ["target.borderStyle"] = "target|string|Blizzard Tooltip|nil|nil|nil|fn|false|onChange=false|dim=true|shown=nil",
  ["target.borderStyleFromSkin"] = "target|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["target.clickToTarget"] = "target|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["target.colorReaction"] = "target|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["target.enabled"] = "target|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["target.font"] = "target|string|Ka0s Prototype|nil|nil|nil|fn|false|onChange=false|dim=true|shown=nil",
  ["target.fontFromSkin"] = "target|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["target.fontColor"] = "target|color|{a=1,b=1,g=1,r=1}|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["target.fontFlags"] = "target|string|@skin|nil|nil|nil|,@skin,MONOCHROME,OUTLINE,OUTLINE, MONOCHROME,THICKOUTLINE|false|onChange=false|dim=false|shown=nil",
  ["target.fontShadow"] = "target|bool|false|nil|nil|nil|nil|false|onChange=false|dim=true|shown=nil",
  ["target.fontSize"] = "target|number|10|6|32|1|nil|false|onChange=false|dim=false|shown=nil",
  ["target.friendlyColor"] = "target|color|{a=1,b=0.25,g=0.75,r=0.25}|nil|nil|nil|nil|false|onChange=false|dim=true|shown=nil",
  ["target.growth"] = "target|string|DOWN|nil|nil|nil|DOWN,LEFT,RIGHT,UP|false|onChange=false|dim=false|shown={equals=free,path=target.anchorMode}",
  ["target.height"] = "target|number|20|8|60|1|nil|false|onChange=false|dim=false|shown=nil",
  ["target.hostileColor"] = "target|color|{a=1,b=0.2,g=0.2,r=0.85}|nil|nil|nil|nil|false|onChange=false|dim=true|shown=nil",
  ["target.markerOffsetX"] = "target|number|0|-100|100|1|nil|false|onChange=false|dim=true|shown=nil",
  ["target.markerOffsetY"] = "target|number|0|-100|100|1|nil|false|onChange=false|dim=true|shown=nil",
  ["target.markerSize"] = "target|number|0|0|64|1|nil|false|onChange=false|dim=true|shown=nil",
  ["target.markerPoint"] = "target|string|TOP|nil|nil|nil|BOTTOM,BOTTOMLEFT,BOTTOMRIGHT,CENTER,LEFT,RIGHT,TOP,TOPLEFT,TOPRIGHT|false|onChange=false|dim=true|shown=nil",
  ["target.matchWidth"] = "target|bool|false|nil|nil|nil|nil|false|onChange=false|dim=true|shown=nil",
  ["target.neutralColor"] = "target|color|{a=1,b=0.2,g=0.8,r=0.9}|nil|nil|nil|nil|false|onChange=false|dim=true|shown=nil",
  ["target.offsetX"] = "target|number|4|-200|200|1|nil|false|onChange=false|dim=false|shown={equals=attached,path=target.anchorMode}",
  ["target.offsetY"] = "target|number|0|-200|200|1|nil|false|onChange=false|dim=false|shown={equals=attached,path=target.anchorMode}",
  ["target.point"] = "target|string|TOPLEFT|nil|nil|nil|BOTTOM,BOTTOMLEFT,BOTTOMRIGHT,CENTER,LEFT,RIGHT,TOP,TOPLEFT,TOPRIGHT|false|onChange=false|dim=false|shown={equals=attached,path=target.anchorMode}",
  ["target.relativePoint"] = "target|string|TOPRIGHT|nil|nil|nil|BOTTOM,BOTTOMLEFT,BOTTOMRIGHT,CENTER,LEFT,RIGHT,TOP,TOPLEFT,TOPRIGHT|false|onChange=false|dim=false|shown={equals=attached,path=target.anchorMode}",
  ["target.showMarker"] = "target|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["target.showName"] = "target|bool|true|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["target.showPercent"] = "target|bool|true|nil|nil|nil|nil|false|onChange=false|dim=true|shown=nil",
  ["target.spacing"] = "target|number|4|0|40|1|nil|false|onChange=false|dim=false|shown={equals=free,path=target.anchorMode}",
  ["target.useClassColorBar"] = "target|bool|false|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["target.useClassColorBg"] = "target|bool|false|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["target.useClassColorBorder"] = "target|bool|false|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["target.useClassColorFont"] = "target|bool|false|nil|nil|nil|nil|false|onChange=false|dim=false|shown=nil",
  ["target.width"] = "target|number|110|40|400|1|nil|false|onChange=false|dim=true|shown=nil",
  ["visibility"] = "general|string|always|nil|nil|nil|always,inCombat,never,outOfCombat|false|onChange=true|dim=false|shown=nil",
}

test("layout: every stored path, its page, default, range, values and wiring are unchanged", function()
  local seen, count = {}, 0
  for _, row in ipairs(NS.Schema) do
    if row.path then
      count = count + 1
      seen[row.path] = true
      -- red under: a moved key, a changed default or range, a row re-stamped to another page's
      -- Defaults, or a dim added or dropped (none of which a layout change may do)
      assertEqual(signature(row), PINNED[row.path] or "(not pinned)", row.path)
    end
  end
  for path in pairs(PINNED) do assertTrue(seen[path], path .. " is still a setting") end
  assertEqual(count, 173, "the set of settings")
end)

-- ── the layout ───────────────────────────────────────────────────────────────────────────────

local function tip(row) return row.tooltip or row.desc or "" end

local function endsWith(s, tail) return s:sub(-#tail) == tail end

-- `page`'s rows in drawn order: tabs in first-registration order of `group`, rows by `order`
-- inside a tab (settings/Schema.lua), registration order breaking a tie.
local function drawn(page)
  local tabs, byTab = {}, {}
  for i, row in ipairs(NS.SchemaForPage(page)) do
    if row.group and not byTab[row.group] then
      byTab[row.group] = {}
      tabs[#tabs + 1] = row.group
    end
    if row.group then byTab[row.group][#byTab[row.group] + 1] = { row = row, i = i } end
  end
  for _, list in pairs(byTab) do
    table.sort(list, function(a, b)
      local oa, ob = a.row.order or 0, b.row.order or 0
      if oa ~= ob then return oa < ob end
      return a.i < b.i
    end)
    for k, e in ipairs(list) do list[k] = e.row end
  end
  return tabs, byTab
end

-- The subsection headings a tab draws, in order: one each time `subgroup` changes.
local function headings(rows)
  local out, last = {}, false
  for _, row in ipairs(rows) do
    if row.subgroup ~= last then
      if row.subgroup then out[#out + 1] = row.subgroup end
      last = row.subgroup
    end
  end
  return table.concat(out, ",")
end

local function paths(rows, prefix)
  local out = {}
  for _, row in ipairs(rows) do out[#out + 1] = (row.path or ""):gsub("^" .. prefix:gsub("%.", "%%."), "") end
  return table.concat(out, ",")
end

local function byPath(page)
  local out = {}
  for _, row in ipairs(NS.SchemaForPage(page)) do if row.path then out[row.path] = row end end
  return out
end

test("layout: General has four tabs; All elements holds Party frames, Out-of-range fade, then Health updates", function()
  local L = NS.L
  local tabs, byTab = drawn("general")
  -- red under: the old Party frames and Health updates tabs still standing on their own. The third
  -- is the skin rows' group, "Appearance", the key of the library's Skin tab (skinning-§3), last;
  -- Window (LibKa0s#98, FF-2) sits before it, after the schema-drawn tabs.
  assertEqual(table.concat(tabs, ","), NS.Helpers.MASTER_GROUP .. "," .. L["All elements"] .. ",Window,Appearance")
  local tab = byTab[L["All elements"]]
  assertEqual(paths(tab, ""), "general.provider,general.includePlayer,general.strata,"
    .. "general.rangeFadeMode,general.rangeAlphaCast,general.rangeAlphaTarget,general.rangeAlphaPet,"
    .. "general.updateHealth,general.tickInterval")
  assertEqual(headings(tab), L["Party frames"] .. "," .. L["Out-of-range fade"] .. "," .. L["Health updates"])
  local rows = byPath("general")
  assertEqual(rows["general.tickInterval"].label, "Target health update interval (seconds)")
end)

test("layout: Lock frame says it is the preview switch, in the library's words and a combat note", function()
  local locked = byPath("general")["locked"]
  local text = tip(locked)
  -- red under: the composer's generic "Stop the frame being dragged." alone (no lockIsPreview)
  assertTrue(text:find("this is the addon's test mode", 1, true) ~= nil, text)
  assertTrue(endsWith(text, NS.L["Unlocking is refused in combat, and combat locks it again."]), text)
end)

test("layout: every feature page's tabs, with Border merged into Bar", function()
  local L = NS.L
  local expect = {
    castbar = { L["General"], L["Size and position"], L["Bar"], L["Text"], L["Icon"] },
    target  = { L["General"], L["Size and position"], L["Bar"], L["Text"], L["Marker"] },
    pet     = { L["General"], L["Size and position"], L["Bar"], L["Text"], L["Marker"] },
  }
  local barHeadings = {
    castbar = { L["Fill"], L["Cast state colors"], L["Background"], L["Border"] },
    target  = { L["Fill"], L["Reaction colors"], L["Background"], L["Border"] },
    pet     = { L["Fill"], L["Background"], L["Border"] },
  }
  for page, want in pairs(expect) do
    local tabs, byTab = drawn(page)
    assertEqual(table.concat(tabs, ","), table.concat(want, ","), page .. ": tabs")
    local bar = byTab[L["Bar"]]
    assertEqual(headings(bar), table.concat(barHeadings[page], ","), page .. ": Bar headings")
    assertEqual(bar[#bar].path, page .. ".borderColorFromSkin", page .. ": the border block closes Bar")
    local rows = byPath(page)
    assertEqual(rows[page .. ".borderShow"].subgroup, L["Border"])
    assertEqual(rows[page .. ".borderShow"].order, 140, page .. ": border after the background")
  end
end)

test("layout: Text opens with Shown text, then the font block", function()
  local L = NS.L
  local first = { castbar = "showName,showTarget,showTime", target = "showName,showPercent,showToT,totPoint", pet = "showName,showPercent" }
  for page, shown in pairs(first) do
    local _, byTab = drawn(page)
    local text = byTab[L["Text"]]
    assertEqual(headings(text), L["Shown text"] .. "," .. L["Font"], page)
    assertEqual(paths(text, page .. "."),
      shown .. ",font,fontSize,fontColor,useClassColorFont,fontFlags,fontShadow,fontFromSkin,"
      .. "fontColorFromSkin,fontShadowFromSkin", page)
  end
end)

test("layout: Size and position keeps Size first, and its tooltips say why a row is dimmed", function()
  local L = NS.L
  for _, page in ipairs({ "castbar", "target", "pet" }) do
    local rows = byPath(page)
    assertEqual(rows[page .. ".width"].group, L["Size and position"])
    assertTrue(tip(rows[page .. ".width"]):find("Not read while Match party frame width stretches it.", 1, true) ~= nil)
    assertTrue(endsWith(tip(rows[page .. ".matchWidth"]), "Needs Anchor mode set to Attach to party frames."), page)
  end
end)

test("layout: Size and position's headings read Size, Position, then the two switched blocks", function()
  local L = NS.L
  for _, page in ipairs({ "castbar", "target", "pet" }) do
    local _, byTab = drawn(page)
    -- red under: the old Placement heading (options-ui-§16 names it Position), or a heading split
    assertEqual(headings(byTab[L["Size and position"]]), table.concat({ L["Size"], L["Position"],
      L["Attached to party frames"], L["Free placement"] }, ","), page)
  end
end)

test("layout: every pixel row's label carries (px)", function()
  local want = { width = "Width (px)", height = "Height (px)", offsetX = "X offset (px)",
                 offsetY = "Y offset (px)", spacing = "Spacing (px)" }
  for _, page in ipairs({ "castbar", "target", "pet" }) do
    local rows = byPath(page)
    -- red under: a bare "Width" or "X offset" label (options-ui-§21 Units: pixels are "(px)")
    for key, label in pairs(want) do assertEqual(rows[page .. "." .. key].label, label, page .. "." .. key) end
    if page ~= "castbar" then
      -- The Marker tab gives the object, so the label carries no "Marker" prefix.
      assertEqual(rows[page .. ".markerOffsetX"].label, "X offset (px)", page)
      assertEqual(rows[page .. ".markerOffsetY"].label, "Y offset (px)", page)
    end
  end
end)

test("layout: General's Defaults tooltip says what it resets, and what it leaves", function()
  local H, captured = NS.Helpers, nil
  local page
  for _, p in ipairs(H.__pages()) do if p.key == "general" then page = p end end
  assertTrue(page ~= nil, "the General page was built")
  local createPanel = H.CreatePanel
  -- Capture the opts, then stop the builder before it registers a second General page.
  H.CreatePanel = function(_, _, opts) captured = opts; error("stop", 0) end
  pcall(page.builder, {})
  H.CreatePanel = createPanel
  -- red under: a text that leaves out the Skin tab, or the Minimap button it does not touch
  -- (options-ui-§13), or one off the glossary's pattern (options-ui-§33)
  assertEqual(captured and captured.defaultsTooltip, "Restore every General setting on this profile to its default: "
    .. "Master controls, All elements, Window and the Skin tab. Minimap button is not changed.")
end)

-- D-6 of docs/settings/2026-12-30/.
test("layout: each feature page's Defaults tooltip says it resets every tab and each unit's own style", function()
  local H, createPanel, got = NS.Helpers, NS.Helpers.CreatePanel, {}
  -- red under: the wording before the glossary's (options-ui-§33).
  H.CreatePanel = function(_, _, opts) got[opts.pageKey] = opts.defaultsTooltip; error("stop", 0) end
  for _, p in ipairs(H.__pages()) do pcall(p.builder, {}) end
  H.CreatePanel = createPanel
  for page, title in pairs({ castbar = "Cast Bars", target = "Target Frames", pet = "Pet Frames" }) do
    assertEqual(got[page], ("Restore every %s setting on this profile to its default: every tab, and each unit's own "
      .. "style."):format(title))
  end
end)

test("layout: the Cast Bars words, and Show spark rides the Fill block", function()
  local L = NS.L
  local rows = byPath("castbar")
  assertEqual(rows["castbar.fadeOut"].label, L["Fade out when a cast ends"])
  assertEqual(rows["castbar.barColor"].label, L["Normal cast color"])
  assertEqual(rows["castbar.channelColor"].subgroup, L["Cast state colors"])
  local _, byTab = drawn("castbar")
  assertEqual(paths(byTab[L["Bar"]], "castbar."), "barTexture,barAlpha,barColor,useClassColorBar,"
    .. "barTextureFromSkin,barColorFromSkin,showSpark,showEmpowerStages,channelColor,empowerColor,uninterruptibleColor,failedColor,bgColor,"
    .. "useClassColorBg,bgColorFromSkin,borderShow,borderStyle,borderSize,borderColor,useClassColorBorder,"
    .. "borderStyleFromSkin,borderColorFromSkin")
  assertEqual(rows["castbar.showSpark"].subgroup, L["Fill"])
  assertEqual(rows["castbar.showEmpowerStages"].subgroup, L["Fill"], "the stage marks ride the fill too")
  assertEqual(paths(byTab[L["Icon"]], "castbar."), "showIcon,iconSide,showShield")
end)

-- D-4 of docs/settings/2026-12-30/: no spell is empowered on WoW Forever, so its two settings are absent
-- there (clients-§4), not present and doing nothing.
local CLIENT = dofile("tests/_kit/mock_client.lua").current()

test("layout: the two empower settings exist on Retail alone, on the page, its Defaults and every verb", function()
  local mocks, cfg = T.mocks, NS.db.profile.castbar
  local lib = mocks.LibStub("LibKa0s-Options-1.0")
  local retail = CLIENT ~= "forever"
  local function said(msg)
    local before = #mocks.__chat
    NS.Slash:OnSlash(msg)
    return table.concat(mocks.__chat, "\n", before + 1)
  end
  local drawnPaths = {}
  for _, row in ipairs(lib.__GateClients(NS.SchemaForPage("castbar"))) do drawnPaths[row.path or ""] = true end
  assertTrue(drawnPaths["castbar.channelColor"], "a row with no declaration is drawn on both")
  for _, key in ipairs({ "showEmpowerStages", "empowerColor" }) do
    local path = "castbar." .. key
    -- red under: a row with no `clients`, or one whose declaration the composer's copy dropped.
    assertEqual(drawnPaths[path] == true, retail, path .. " on the page")
    assertEqual(said("get " .. path):find("Setting not found", 1, true) == nil, retail, "/pfe get " .. path)
  end
  cfg.showEmpowerStages = false
  said("set castbar.showEmpowerStages true")
  assertEqual(cfg.showEmpowerStages, retail, "/pfe set writes on Retail alone")
  cfg.showEmpowerStages = false
  NS.Helpers.RestoreDefaults("castbar", NS.Helpers.__panelFor("castbar"))
  assertEqual(cfg.showEmpowerStages, retail, "the page's Defaults leaves a stored value it does not show")
  cfg.showEmpowerStages = NS.defaults.profile.castbar.showEmpowerStages
end)

test("layout: dependants say what they need, and the marker's point names the bar", function()
  local L = NS.L
  for _, page in ipairs({ "target", "pet" }) do
    local rows = byPath(page)
    assertTrue(endsWith(tip(rows[page .. ".showPercent"]),
      "Needs Update health (the General page > All elements)."), page)
    assertEqual(rows[page .. ".markerPoint"].label, L["Bar anchor point"], page)
    for _, key in ipairs({ "markerPoint", "markerSize", "markerOffsetX", "markerOffsetY" }) do
      -- red under: a Marker dependent whose tooltip does not name its switch (options-ui-§21)
      assertTrue(tip(rows[page .. "." .. key]):find("Needs Show raid marker.", 1, true) ~= nil, page .. "." .. key)
    end
  end
  assertTrue(endsWith(tip(byPath("castbar")["castbar.iconSide"]), "Needs Show spell icon."), "iconSide")
  local rows = byPath("target")
  for _, key in ipairs({ "hostileColor", "neutralColor", "friendlyColor" }) do
    assertTrue(endsWith(tip(rows["target." .. key]), "Needs Color NPCs by reaction."), key)
  end
end)

-- The settings review of 2026-12-30: each hand-written tooltip as a player reads it, the library's default
-- sentence included (options-ui-§32, §33).
local SCALED = " Multiplied by Master scale on the General page > Master controls."
local OWN_RANGE = " Needs Out-of-range fade set to Own range check. Multiplied by Master opacity on the General "
  .. "page > Master controls."

local WORDS = {
  -- D-5: General > All elements.
  ["general.provider"] = "Which party frames the elements attach to. Automatic uses EllesmereUI's party frames when "
    .. "they are shown and Blizzard's otherwise. Default: Automatic.",
  ["general.includePlayer"] = "Show a cast bar, target frame and pet frame for yourself too, wherever your party "
    .. "frames show you (and always in free placement). Default: on.",
  ["general.updateHealth"] = "Track health on target and pet frames. Off: their bars stay full with no percent, and "
    .. "no health updates run. Default: on.",
  ["general.tickInterval"] = "How often a shown target frame's health is updated. Also the pace of Show target of "
    .. "target. A lower value is smoother and costs more. Pet frames follow the game's own health events. Default: "
    .. "0.2 seconds. Needs Update health or Show target of target (Target Frames > Text).",
  ["general.rangeAlphaCast"] = "Opacity of a party member's cast bar while they are out of your range. Default: 50%."
    .. OWN_RANGE,
  ["general.rangeAlphaTarget"] = "Opacity of a party member's target frame while the member is out of your range. "
    .. "The range is to the member, not to their target. Default: 50%." .. OWN_RANGE,
  ["general.rangeAlphaPet"] = "Opacity of a party member's pet frame while the member is out of your range. "
    .. "Default: 50%." .. OWN_RANGE,
  -- D-2 and D-3: the settings the review added.
  ["castbar.holdDuration"] = "How long an interrupted or failed cast stays on its bar. 0 hides or fades it at once. "
    .. "Default: 0.5 seconds.",
  ["castbar.fadeDuration"] = "How long a cast bar takes to fade out when a cast ends. Default: 0.3 seconds. Needs "
    .. "Fade out when a cast ends.",
  ["target.markerSize"] = "Width and height of the raid marker, in pixels. 0 keeps it as tall as the bar. Default: "
    .. "0, the bar's height. Needs Show raid marker." .. SCALED,
}
WORDS["pet.markerSize"] = WORDS["target.markerSize"]

-- D-6: the feature pages' General tabs.
WORDS["castbar.enabled"] = "Turn cast bars on: one for each party member, and for you when your own row is included. "
  .. "While it is off, none are shown and no casts are followed. Default: on."
WORDS["target.enabled"] = "Turn target frames on: one for each party member's target, and for yours when your own row "
  .. "is included. While it is off, none are shown and no targets are followed. Default: on."
WORDS["pet.enabled"] = "Turn pet frames on: one for each party member's pet, and for yours when your own row is "
  .. "included. While it is off, none are shown and no pets are followed. Default: on."
WORDS["castbar.fadeOut"] = "Fade the bar out when a cast ends, including after an interrupted cast's hold, instead of "
  .. "hiding it at once. Default: on."
WORDS["target.clickToTarget"] = "Left-click a target frame to target that unit yourself. Applied out of combat. "
  .. "Default: on."
WORDS["pet.clickToTarget"] = "Left-click a pet frame to target that pet. Applied out of combat. Default: on."

-- D-7: Size and position. One row set for the three pages, each naming its own display.
for page, w in pairs({
  castbar = { one = "cast bar", many = "cast bars", width = 140, height = 16, match = "on", point = "Top",
    rel = "Top", x = 0, y = 0 },
  target = { one = "target frame", many = "target frames", width = 110, height = 20, match = "off",
    point = "Top left", rel = "Top right", x = 4, y = 0 },
  pet = { one = "pet frame", many = "pet frames", width = 80, height = 14, match = "off",
    point = "Top left", rel = "Top right", x = 4, y = -20 },
}) do
  local function says(key, text) WORDS[page .. "." .. key] = text end
  says("width", ("Width of each %s, in pixels. Not read while Match party frame width stretches it. Default: %d px.")
    :format(w.one, w.width) .. SCALED)
  says("height", ("Height of each %s, in pixels. Default: %d px."):format(w.one, w.height) .. SCALED)
  says("anchorMode", "Attach each element to its party member's frame, or keep all five in one stack you place "
    .. "yourself. Default: Attach to party frames.")
  says("matchWidth", ("Stretch each %s across its party frame, edge to edge. Width (px) is not read while this does. "
    .. "Default: %s. Needs Anchor mode set to Attach to party frames."):format(w.one, w.match))
  says("point", ("The point of each %s pinned to its party frame. Default: %s."):format(w.one, w.point))
  says("relativePoint", ("The point on the party frame it is pinned to. Default: %s."):format(w.rel))
  says("offsetX", ("Horizontal offset from the anchor, in pixels. Default: %d px."):format(w.x))
  says("offsetY", ("Vertical offset from the anchor, in pixels. Default: %d px."):format(w.y))
  says("growth", ("Which way new %s are added to the stack. Default: Down."):format(w.many))
  says("spacing", ("Gap between the %s in the stack, in pixels. Default: 4 px."):format(w.many))
end

-- D-8: Bar. A swatch has no default sentence: it shows its own.
local CLASS_FIRST = " is not read while this is on, and Use class color comes first. Default: on."
for _, page in ipairs({ "castbar", "target", "pet" }) do
  WORDS[page .. ".barColorFromSkin"] = "Draw the fill in the skin's color. "
    .. (page == "castbar" and "Normal cast color" or "Bar color") .. CLASS_FIRST
  WORDS[page .. ".bgColorFromSkin"] = "Draw the background in the skin's color. Background color" .. CLASS_FIRST
  WORDS[page .. ".borderColorFromSkin"] = "Draw the border in the skin's color. Border color" .. CLASS_FIRST
end
WORDS["castbar.showSpark"] = "Show a bright edge where the fill ends. Default: on."
WORDS["castbar.showEmpowerStages"] = "Show a thin mark at the end of each stage of an empowered spell (Evoker). "
  .. "Default: on."
WORDS["castbar.channelColor"] = "The color the bar is drawn in while channeling."
WORDS["castbar.empowerColor"] = "The color the bar is drawn in while charging an empowered spell."
WORDS["castbar.uninterruptibleColor"] = "The color the bar is drawn in for a cast that cannot be interrupted."
WORDS["castbar.failedColor"] = "The color the bar is drawn in while an interrupted or failed cast is held."
WORDS["target.colorReaction"] = "Color a non-player target by how it feels about you. When the game hides that, the "
  .. "hostile color is used. Default: on."
for _, kind in ipairs({ "hostile", "neutral", "friendly" }) do
  WORDS["target." .. kind .. "Color"] = ("The color the bar is drawn in for a %s NPC. Needs Color NPCs by reaction.")
    :format(kind)
end

-- D-9: Text.
for _, page in ipairs({ "castbar", "target", "pet" }) do
  WORDS[page .. ".fontColorFromSkin"] = "Draw the text in the skin's color. Font color" .. CLASS_FIRST
  WORDS[page .. ".fontShadowFromSkin"] = "Draw the skin's text shadow. Font shadow is not read while this is on. "
    .. "Default: on."
end
WORDS["castbar.showName"] = "Show the spell's name on the bar. Default: on."
WORDS["castbar.showTarget"] = "Show who the spell is aimed at, after its name (Flash Heal \194\187 Tank), in their "
  .. "class color when the game says. Nothing shows for a spell with no target. Default: off."
WORDS["castbar.showTime"] = "Show the seconds left on the cast, at the bar's right end. Default: on."
for page, percent in pairs({ target = "on", pet = "off" }) do
  WORDS[page .. ".showName"] = ("Show the %s's name on the bar. Default: on."):format(page)
  WORDS[page .. ".showPercent"] = ("Show the %s's health as a percentage, at the bar's right end. Default: %s. Needs "
    .. "Update health (the General page > All elements)."):format(page, percent)
end
WORDS["target.showToT"] = "Show who the target is targeting, on a line of its own, in their class color when the game "
  .. "says. Default: off."
WORDS["target.totPoint"] = "Whether the line sits below or above the bar. Default: Below the bar. Needs Show target "
  .. "of target."

-- D-10: Cast Bars > Icon.
WORDS["castbar.showIcon"] = "Show the spell's icon at one end of the bar. Default: on."
WORDS["castbar.iconSide"] = "Which end of the bar the icon sits at. Default: Left. Needs Show spell icon."
WORDS["castbar.showShield"] = "Show a small shield on a cast that cannot be interrupted. Default: on."

-- D-11: Marker.
for _, page in ipairs({ "target", "pet" }) do
  WORDS[page .. ".showMarker"] = ("Show the %s's raid marker, when it has one. Default: on."):format(page)
  WORDS[page .. ".markerPoint"] = "The point on the bar the marker's center sits on. Default: Top. Needs Show raid "
    .. "marker."
  WORDS[page .. ".markerOffsetX"] = "Horizontal offset from the anchor, in pixels. Default: 0 px. Needs Show raid "
    .. "marker." .. SCALED
  WORDS[page .. ".markerOffsetY"] = "Vertical offset from the anchor, in pixels. Default: 0 px. Needs Show raid "
    .. "marker." .. SCALED
end

-- What the maker draws for `row`: its words, with the default put in at the hover.
local function read(row)
  return T.mocks.LibStub("LibKa0s-Options-1.0").__withDefault(row, tip(row))
end

test("layout: the reviewed tooltips read as they were ruled, the default in its place", function()
  -- red under: a row that lost its stamp, a default that moved with no word here, or a changed sentence.
  for path, want in pairs(WORDS) do
    local row = NS.FindSchemaRow(path)
    assertTrue(row ~= nil, path .. " is a setting")
    assertEqual(read(row), want, path)
  end
  -- The rows whose words are pinned elsewhere, or are long: the default alone.
  local fade = "Off never fades them. Default: Copy party frame."
  assertTrue(read(NS.FindSchemaRow("general.rangeFadeMode")):find(fade, 1, true) ~= nil, "rangeFadeMode: " .. fade)
  -- red under: the default between the row's own words and the library's layer sentences (the review's SR-1).
  local strata, last = read(NS.FindSchemaRow("general.strata")), " Default: Match party frames."
  assertEqual(strata:sub(-#last), last, "Frame strata ends with its default")
end)

test("layout: every drawn row of the feature pages and All elements says its default, once", function()
  -- red under: a new row registered without NS.WithDefault (options-ui-§32). A swatch shows its own.
  for _, page in ipairs({ "general", "castbar", "target", "pet" }) do
    for _, row in ipairs(NS.SchemaForPage(page)) do
      if row.type ~= "color" and (page ~= "general" or row.group == NS.L["All elements"]) then
        local _, n = read(row):gsub("Default: ", "")
        assertEqual(n, 1, row.path .. ": " .. read(row))
      end
    end
  end
end)

-- D-5: the pace is read by the health updates and by the target of target line.
test("layout: the target update interval dims only when neither reader wants it", function()
  local dim = NS.FindSchemaRow("general.tickInterval").disabledIf
  local US, d = NS.UnitStyle, NS.defaults.profile
  local ok, err = pcall(function()
    assertTrue(not dim(), "live with Update health on")
    NS.SetByPath("general.updateHealth", false)
    assertTrue(dim(), "nothing reads it")
    -- red under: a dim that asks Update health alone (the review's SR-2).
    NS.SetByPath("target.showToT", true)
    assertTrue(not dim(), "live for Show target of target")
    NS.SetByPath("target.showToT", false)
    US.SetEditing("target", "party2")
    NS.SetByPath("target.showToT", true, US.EditingFor("target.showToT"))
    assertTrue(not dim(), "live for one unit's own style")
  end)
  US.ClearAll("target")
  US.SetEditing("target", nil)
  NS.SetByPath("target.showToT", d.target.showToT)
  NS.SetByPath("general.updateHealth", d.general.updateHealth)
  T.mocks.__fireTimers()
  if not ok then error(err, 0) end
end)

-- D-8: a swatch nothing reads is grayed (options-ui-§32); every other swatch stays live (options-ui-§17).
test("layout: the three reaction colors dim with Color NPCs by reaction off, for the unit on screen", function()
  local US = NS.UnitStyle
  local path = "target.colorReaction"
  local function each(want, why)
    for _, key in ipairs({ "hostileColor", "neutralColor", "friendlyColor" }) do
      assertEqual(NS.FindSchemaRow("target." .. key).disabledIf() == true, want, key .. ": " .. why)
    end
  end
  local ok, err = pcall(function()
    each(false, "live while the coloring is on")
    NS.SetByPath(path, false)
    -- red under: the three left live, as they were (the review's SR-13).
    each(true, "nothing reads it")
    US.SetEditing("target", "party2")
    NS.SetByPath(path, true, US.EditingFor(path))
    each(false, "party2's own style has the coloring on")
  end)
  US.ClearAll("target")
  US.SetEditing("target", nil)
  NS.SetByPath(path, NS.defaults.profile.target.colorReaction)
  if not ok then error(err, 0) end
end)

test("layout: every opacity on the panel reads as a percentage", function()
  for _, row in ipairs(NS.Schema) do
    if row.path and (row.path:find("[aA]lpha$") or row.path:find("rangeAlpha", 1, true)) then
      assertEqual(row.isPercent, true, row.path)
    end
  end
end)

-- PFE-16: Icon side dims while Show spell icon is off, like the Marker rows; Show shield never dims,
-- because the shield does not depend on the icon.
test("layout: Cast Bars Icon side dims with Show spell icon off; Show shield stays live", function()
  local rows = byPath("castbar")
  local side, shield = rows["castbar.iconSide"], rows["castbar.showShield"]
  assertTrue(type(side.disabledIf) == "function", "iconSide carries disabledIf")
  assertEqual(shield.disabledIf, nil, "showShield stays live")
  NS.SetByPath("castbar.showIcon", false)
  assertTrue(side.disabledIf(), "dim while the icon is off")
  NS.SetByPath("castbar.showIcon", true)
  assertTrue(not side.disabledIf(), "live while the icon is on")
  NS.SetByPath("castbar.showIcon", NS.defaults.profile.castbar.showIcon)
end)

test("layout: every media row is a Ka0sMedia picker, font and border among them", function()
  local seen = {}
  for _, page in ipairs({ "castbar", "target", "pet" }) do
    for path, row in pairs(byPath(page)) do
      local control = row.dialogControl
      if control then
        assertTrue(control:find("^Ka0sMedia_") ~= nil, path .. " draws " .. tostring(control))
        seen[control] = true
      end
    end
  end
  assertTrue(seen.Ka0sMedia_Font, "a font row")
  assertTrue(seen.Ka0sMedia_Border, "a border row")
end)
