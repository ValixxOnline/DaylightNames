-- Abbreviated names, and names cut to 4, 10 or 15 characters, on Daylight UI's
-- existing Name style menus. Full stays the stored default, so nothing changes
-- until a style is picked. A secret name is returned as given. An NPC title
-- stays on its own line, because only the name string is shaped.

local ADDON, ns = ...

local DUI = DaylightUI
local API = DUI and DUI.API
if not API or API.major ~= 1 or (API.minor or 0) < 3 then return end

local ICON = "Interface\\AddOns\\DaylightNames\\Media\\icon.png"
local MODES = { abbr = true, ["10"] = true, ["15"] = true, ["4"] = true }
local LIMIT = { ["10"] = 10, ["15"] = 15, ["4"] = 4 }

local cache = { abbr = {}, ["10"] = {}, ["15"] = {}, ["4"] = {} }
local counted = { abbr = 0, ["10"] = 0, ["15"] = 0, ["4"] = 0 }

local SEP = Constants and Constants.CharacterNameSeparatorConsts
    and Constants.CharacterNameSeparatorConsts.CHARACTERNAME_SURNAME_SEPARATOR or " "
local sepPat = (SEP ~= " " and SEP ~= "") and SEP:gsub("%W", "%%%0") or nil

local function secret(v)
    return issecretvalue and issecretvalue(v)
end

local function plain(v)
    if secret(v) or type(v) ~= "string" or v == "" then return nil end
    return v
end

local function utf8Prefix(text, n)
    local bytes, i, chars = #text, 1, 0
    while i <= bytes do
        if chars == n then return text:sub(1, i - 1) end
        local b = text:byte(i)
        i = i + ((b < 128 and 1) or (b < 224 and 2) or (b < 240 and 3) or 4)
        chars = chars + 1
    end
    return text
end

local function abbreviate(text)
    local words = sepPat and text:gsub(sepPat, " ") or text
    local parts = {}
    for word in words:gmatch("%S+") do parts[#parts + 1] = word end
    if #parts < 2 then return nil end
    for i = 1, #parts - 1 do
        parts[i] = utf8Prefix(parts[i], 1) .. "."
    end
    return table.concat(parts, " ")
end

function ns.Short(name, mode)
    if secret(name) or type(name) ~= "string" then return name end
    local box = cache[mode]
    if not box then return name end
    local hit = box[name]
    if hit then return hit end
    local s
    if mode == "abbr" then
        s = abbreviate(name)
    else
        local cut = utf8Prefix(name, LIMIT[mode])
        s = cut:match("^(.-)%s*$")
    end
    s = s or name
    if counted[mode] >= 256 then
        wipe(box)
        counted[mode] = 0
    end
    box[name] = s
    counted[mode] = counted[mode] + 1
    return s
end

local function shape(first, last, style)
    if not MODES[style] then return nil end
    if not plain(first) then return first end
    if secret(last) then return first end
    local full = first
    if type(last) == "string" and last ~= "" then full = first .. " " .. last end
    return ns.Short(full, style)
end

local function addStyles()
    local styles, order = DUI.NAME_STYLES, DUI.NAME_STYLE_ORDER
    if type(styles) ~= "table" or type(order) ~= "table" then return end
    styles.abbr = "Abbreviated"
    styles["10"] = "10 Characters"
    styles["15"] = "15 Characters"
    styles["4"] = "4 Characters"
    local have = {}
    for i = 1, #order do have[order[i]] = true end
    for _, key in ipairs({ "abbr", "10", "15", "4" }) do
        if not have[key] then order[#order + 1] = key end
    end
end

local NOTE = " Abbreviated keeps the last word and turns the words before it into initials (I. Stormrage). "
    .. "4, 10 and 15 Characters keep that many letters of the full name. A secret name stays whole."

local function noteRows()
    if type(DUI.Modules) ~= "function" then return end
    for _, mod in DUI.Modules() do
        local pages = mod.options and mod.options.pages
        if type(pages) == "table" then
            for _, page in ipairs(pages) do
                for _, group in ipairs(page.groups or {}) do
                    for _, item in ipairs(group.items or {}) do
                        if item.values == DUI.NAME_STYLES and type(item.desc) == "string"
                            and not item.desc:find("I. Stormrage", 1, true) then
                            item.desc = item.desc .. NOTE
                        end
                    end
                end
            end
        end
    end
end

local hooked = {}

local function meterMode()
    return API.GetSetting(ADDON, "meter") or "full"
end

local function paintMeter(m)
    local mode = meterMode()
    if not MODES[mode] or not m or m.dead then return end
    if m.Mode and m.Mode().threat then return end
    local rows = m.rows
    if type(rows) ~= "table" then return end
    for i = 1, #rows do
        local row = rows[i]
        local src = row.src
        if src and row.on and row.name then
            local name = src.name
            if Ambiguate and not secret(name) then
                local ok, n = pcall(Ambiguate, name, "short")
                if ok and type(n) == "string" then name = n end
            end
            row.name:SetText(ns.Short(name, mode))
        end
    end
end

local function hookMeter(m)
    if type(m) ~= "table" or type(m.Draw) ~= "function" or hooked[m] then return end
    hooked[m] = true
    local draw = m.Draw
    function m.Draw(...)
        draw(...)
        paintMeter(m)
    end
end

local function hookMeters()
    local mod = DUI:GetModule("InfoPanel")
    local Meter = mod and mod.ns and mod.ns.Meter
    if type(Meter) ~= "table" then return end
    hookMeter(Meter)
    if type(Meter.New) == "function" and not Meter._daylightNamesNew then
        Meter._daylightNamesNew = true
        local new = Meter.New
        function Meter.New(m, opts)
            m = new(m, opts)
            hookMeter(m)
            return m
        end
    end
    if type(Meter.Register) == "function" and not Meter._daylightNamesReg then
        Meter._daylightNamesReg = true
        local reg = Meter.Register
        function Meter.Register(view)
            hookMeter(view)
            return reg(view)
        end
    end
end

local function redrawMeters()
    for m in pairs(hooked) do
        if m.MarkDirty then m.MarkDirty() end
        if m.Draw then pcall(m.Draw) end
    end
end

local FORMATS = {
    full = "Full name", abbr = "Abbreviated",
    ["10"] = "10 Characters", ["15"] = "15 Characters", ["4"] = "4 Characters",
}
local FORMAT_ORDER = { "full", "abbr", "10", "15", "4" }

local STYLE_DESC = "How this name is written. Abbreviated keeps the last word and turns the words before it into initials (I. Stormrage). 4, 10 and 15 Characters keep that many letters. A secret name stays whole."

local function styleRow(element, label, desc)
    local path = "lastNames." .. element
    return {
        type = "dropdown",
        label = label,
        desc = desc or STYLE_DESC,
        values = DUI.NAME_STYLES,
        order = DUI.NAME_STYLE_ORDER,
        get = function() return DUI.NameStyle(element) end,
        set = function(v) DUI:Set("general", path, v) end,
        default = function()
            local d = DUI.DB.GENERAL_DEFAULTS.lastNames
            return (d and d[element]) or "full"
        end,
    }
end

local function repaintPlates()
    local mod = DUI:GetModule("Nameplates")
    local nsPlates = mod and mod.ns
    local Manager = nsPlates and nsPlates.Manager
    local Plate = nsPlates and nsPlates.Plate
    if not (Manager and type(Manager.Each) == "function" and Plate) then return end
    Manager.Each(function(p)
        if Plate.UpdateName then Plate.UpdateName(p) end
        if Plate.UpdateMobTarget then Plate.UpdateMobTarget(p) end
    end)
end

local function plateSaved(key)
    local v = API.GetSetting(ADDON, key)
    if type(v) == "string" and DUI.NAME_STYLES[v] then return v end
end

local function plateRow(key, label, desc)
    return {
        type = "dropdown",
        label = label,
        desc = desc,
        values = DUI.NAME_STYLES,
        order = DUI.NAME_STYLE_ORDER,
        get = function() return plateSaved(key) or DUI.NameStyle("nameplates") end,
        set = function(v)
            if type(v) ~= "string" or not DUI.NAME_STYLES[v] then v = nil end
            DUI:Set(ADDON, key, v)
            repaintPlates()
        end,
        isSet = function() return plateSaved(key) ~= nil end,
        reset = function() end,
    }
end

local pluginSpec = {
    needs = { 1, 3 },
    icon = ICON,
    title = "Valixx's Names",
    short = "Names",
    blurb = "Abbreviated names, and names cut to 4, 10 or 15 characters.",
}

local moduleSpec = {
    plugin = ADDON,
    label = "Names",
    defaults = { meter = "full" },
    options = { pages = { {
        id = "main",
        label = "Names",
        groups = {
            {
                label = "Unit frames",
                items = {
                    styleRow("player", "Player"),
                    styleRow("target", "Target"),
                    styleRow("targettarget", "Target of target"),
                    styleRow("focus", "Focus"),
                    styleRow("pet", "Pet"),
                    styleRow("party", "Party"),
                    styleRow("raid", "Raid"),
                },
            },
            {
                label = "Nameplates",
                items = {
                    plateRow("plateFriendly", "Friendly",
                        "Friendly players. Until you pick one, this follows Nameplates > Name style. " .. STYLE_DESC),
                    plateRow("plateNpc", "NPC",
                        "Friendly NPCs. A title stays on its own line. Until you pick one, this follows Nameplates > Name style. " .. STYLE_DESC),
                    plateRow("plateEnemy", "Enemy",
                        "Anyone you can attack, players and NPCs. Until you pick one, this follows Nameplates > Name style. " .. STYLE_DESC),
                    {
                        type = "toggle",
                        label = "Shorten long names",
                        desc = "Names longer than 16 letters keep their last word and turn the words before it into initials (V. Verwüstet), on every plate. This is Daylight UI's own switch: turning it off here turns it off there too.",
                        get = function() return API.GetSetting("Nameplates", "shortNames") == true end,
                        set = function(on) DUI:Set("Nameplates", "shortNames", on and true or false) end,
                        default = function() return false end,
                    },
                },
            },
            {
                label = "Elsewhere",
                items = {
                    styleRow("tooltip", "Tooltips"),
                    styleRow("threat", "Threat meter"),
                    styleRow("character", "Character window"),
                    styleRow("inspect", "Inspect"),
                    styleRow("rolls", "Loot rolls"),
                },
            },
            {
                label = "Damage meter",
                items = {
                    {
                        type = "dropdown",
                        key = "meter",
                        label = "Damage meter names",
                        values = FORMATS,
                        order = FORMAT_ORDER,
                        desc = "How names read on the damage, healing and death rows. Full name leaves them as they are. The threat meter uses the row above.",
                        onSet = function() redrawMeters() end,
                    },
                },
            },
        },
    } } },
}

local plugin
if ns.Hub then
    plugin = ns.Hub.Join({
        addon = ADDON,
        dui = DUI,
        plugin = pluginSpec,
        module = moduleSpec,
        hubIcon = ICON,
    })
else
    plugin = DUI:RegisterPlugin(ADDON, pluginSpec)
    if plugin and not plugin.off then DUI:RegisterModule(ADDON, moduleSpec) end
end
if not plugin or plugin.off then return end

local styleName = DUI.StyleName
local plateOverride
if type(styleName) == "function" then
    function DUI.StyleName(first, last, style)
        if plateOverride then style = plateOverride end
        local shaped = shape(first, last, style)
        if shaped ~= nil then return shaped end
        return styleName(first, last, style)
    end
end

local function plainCall(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, ...)
    if not ok or secret(v) then return nil end
    return v
end

local function plateKind(unit)
    if type(unit) ~= "string" then return nil end
    local mod = DUI:GetModule("Nameplates")
    local Plate = mod and mod.ns and mod.ns.Plate
    local friendly
    if Plate and type(Plate.IsFriendly) == "function" then
        local ok, v = pcall(Plate.IsFriendly, unit)
        if ok and v == true then friendly = true elseif ok and v == false then friendly = false end
    end
    if friendly == nil then
        local attack = plainCall(UnitCanAttack, "player", unit)
        if attack == nil then return nil end
        friendly = attack == false
    end
    if not friendly then return "plateEnemy" end
    local player = plainCall(UnitIsPlayer, unit)
    if player == nil then return nil end
    if player == true then return "plateFriendly" end
    return "plateNpc"
end

local unitName = DUI.UnitName
if type(unitName) == "function" then
    function DUI.UnitName(unit, element, ...)
        if element ~= "nameplates" or plateOverride then return unitName(unit, element, ...) end
        local kind = plateKind(unit)
        local style = kind and plateSaved(kind)
        if not style then return unitName(unit, element, ...) end
        plateOverride = style
        local ok, name = pcall(unitName, unit, element, ...)
        plateOverride = nil
        if not ok then return unitName(unit, element, ...) end
        return name
    end
end

addStyles()
noteRows()

local makeStyle = DUI.NameStyleOption
if type(makeStyle) == "function" then
    function DUI.NameStyleOption(element, where, extra)
        local row = makeStyle(element, where, extra)
        if type(row) == "table" and type(row.desc) == "string" and not row.desc:find("I. Stormrage", 1, true) then
            row.desc = row.desc .. NOTE
        end
        return row
    end
end

hookMeters()
