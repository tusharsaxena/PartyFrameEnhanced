local _, NS = ...

-- core/UnitStyle.lua — per-unit style overrides (PFE#5).
--
-- Each feature section (castbar, target, pet) holds ONE style, the base every unit draws. A unit may
-- override any style row of it, stored SPARSELY under the section's `units` table:
--
--     castbar = { barColor = {...}, ..., units = { party2 = { barColor = {...}, fontSize = 14 } } }
--
-- Only the keys the player changed for that unit are stored; every other key reads through to the
-- base, so a later change to the base still reaches the unit. No migration: the base keys are where
-- they always were, and a profile with no `units` table draws exactly as before. "Same as others" on
-- the feature page clears the unit's table (UnitStyle.Clear), and the unit draws the base again.
--
-- THE ONE RESOLVER. Every paint path reads a unit's style through UnitStyle.For(section, unit): the
-- base section table itself when the unit overrides nothing (no allocation, the common case), else a
-- read-only view whose every key is the override when stored, the base otherwise. A view is built
-- once per (section, unit) and kept until the stored tables it reads are replaced (a profile switch
-- or reset), so a warm paint allocates nothing.
--
-- WHAT IS OVERRIDABLE is the row's own `perUnit` flag (settings/ElementRows.lua stamps it on every row
-- of the Bar, Text, Icon, Marker and Auras tabs). The General tab's switches and the Size and position
-- tab stay one setting per feature: the free-placement stack and its slot size are one layout.
--
-- THE PANEL'S SUBJECT. Each feature page edits "All units" (the base) or one unit, picked on the page
-- banner. That choice is session state, per page, and it routes the panel's reads and writes:
-- settings/OptionsSetup.lua's descriptor hands UnitStyle.EditingFor(path) to NS.GetSetting and
-- NS.SetByPath as the schema's instance id, and settings/Schema.lua's resolveRoot stores a write
-- with an id under the unit's table. `/pfe set` passes no id, so the CLI edits the base.

local UnitStyle = {}
NS.UnitStyle = UnitStyle

-- The sections that carry per-unit overrides; each is also its settings page's key.
UnitStyle.SECTIONS = { castbar = true, target = true, pet = true }

local views = {}     -- section -> unit -> { base = , ov = , view = }
local editing = {}   -- page/section -> unit being edited, nil for All units

local function sectionTable(section)
    local db = NS.db
    local profile = db and db.profile
    return profile and profile[section]
end

--- The unit's stored override table for `section`, or nil when it overrides nothing (absent or
--- empty).
function UnitStyle.Overrides(section, unit)
    local s = sectionTable(section)
    local units = type(s) == "table" and s.units or nil
    local ov = type(units) == "table" and units[unit] or nil
    if type(ov) == "table" and next(ov) ~= nil then return ov end
    return nil
end

--- Whether `unit` overrides anything on `section`.
function UnitStyle.HasOverrides(section, unit)
    return UnitStyle.Overrides(section, unit) ~= nil
end

--- The style `unit` draws `section` with: the base table, or the unit's read-through view.
function UnitStyle.For(section, unit)
    local base = sectionTable(section)
    if unit == nil or base == nil then return base end
    local ov = UnitStyle.Overrides(section, unit)
    if not ov then return base end
    local byUnit = views[section]
    if not byUnit then
        byUnit = {}
        views[section] = byUnit
    end
    local v = byUnit[unit]
    if v and v.base == base and v.ov == ov then return v.view end
    local view = setmetatable({}, {
        __index = function(_, k)
            local x = ov[k]
            if x ~= nil then return x end
            return base[k]
        end,
        __newindex = function() error("UnitStyle: a unit's style view is read-only", 2) end,
    })
    byUnit[unit] = { base = base, ov = ov, view = view }
    return view
end

--- The table a write with instance id `unit` lands in, created on demand: the schema's resolveRoot
--- (settings/Schema.lua) calls it for a per-unit row only.
function UnitStyle.WriteRoot(section, unit)
    local s = sectionTable(section)
    if type(s) ~= "table" then return nil end
    if type(s.units) ~= "table" then s.units = {} end
    if type(s.units[unit]) ~= "table" then s.units[unit] = {} end
    return s.units[unit]
end

--- One stored override's value, or nil when the unit does not override `key`.
function UnitStyle.Read(section, unit, key)
    local ov = UnitStyle.Overrides(section, unit)
    if ov then return ov[key] end
    return nil
end

--- Drop every override `unit` holds on `section`. Answers whether there was anything to drop. The
--- caller announces (settings/ElementRows.lua publishes CONFIG for the section).
function UnitStyle.Clear(section, unit)
    local s = sectionTable(section)
    local units = type(s) == "table" and s.units or nil
    if type(units) ~= "table" or units[unit] == nil then return false end
    local had = UnitStyle.HasOverrides(section, unit)
    units[unit] = nil
    if next(units) == nil then s.units = nil end
    return had
end

--- Drop every unit's overrides on `section` (the page's Defaults). Answers how many units had any.
function UnitStyle.ClearAll(section)
    local n = 0
    for _, unit in ipairs(NS.Units.LIST) do
        if UnitStyle.Clear(section, unit) then n = n + 1 end
    end
    local s = sectionTable(section)
    if type(s) == "table" then s.units = nil end
    return n
end

-- ── the panel's subject (session state) ───────────────────────────────────────────────────────

--- The unit the `page` is editing, or nil for All units.
function UnitStyle.Editing(page)
    return editing[page]
end

--- Pick the unit `page` edits; nil (or "all") is All units.
function UnitStyle.SetEditing(page, unit)
    if unit == "all" then unit = nil end
    if unit ~= nil and not NS.Units.INDEX[unit] then unit = nil end
    editing[page] = unit
end

--- The instance id the panel reads and writes `path` with: the edited unit when `path` is a
--- per-unit row of a page editing one unit, else nil (the base).
function UnitStyle.EditingFor(path)
    if type(path) ~= "string" then return nil end
    local section = path:match("^(%a+)%.")
    local unit = section and editing[section]
    if not unit then return nil end
    local row = NS.FindSchemaRow and NS.FindSchemaRow(path)
    if row and row.perUnit then return unit end
    return nil
end
