-- ZeDUI/tools/qa/step_dash_sim.lua  (Dec 10 2026, Build 1.2)
-- A mod that draws the whole car dashboard (Realistic Dashboard & Gauges, the two Retro dashboards): ZeD's steps aside
-- by itself. The real SafeMode.lua and ZeD_StepAside.lua on Lua 5.1 stubs, with stand-in mods that carry the real
-- mods' ids; the hand-back checks fail on step aside as it was (git show BASE).
--   * a mod that wraps the game's dash, and one that names its class through a copy: the dashboard, and only it, is
--     handed back, once, with the note; the next start changes nothing
--   * the id on with none of its code in the game's dash: ZeD keeps it; the player takes it back: it stays ZeD's
--   * two of them on: the later loaded, the same one at every start; the mod gone: ZeD's again
--   * its drawing fails: caught, ZeD's again after three, kept; failing as it takes the car: at once; with no such
--     mod the game's dash is not touched
-- What it can't show: the dashes drawn.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/step_dash_sim.lua

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]step_dash_sim%.lua$", "")
local BASE = "fafa82c40"   -- before this change
local SAP, SMP = "42/media/lua/client/ZeD/ZeD_StepAside.lua", "42/media/lua/client/ZeD/SafeMode.lua"
local out = print
print = function() end
require = function() end

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        out("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function readFile(path)
    local f = io.open(path, "rb")
    if not f then return nil end
    local s = f:read("*a")
    f:close()
    return s
end
local function gitShow(path)
    local pipe = io.popen('git -C "' .. (ROOT ~= "" and ROOT or ".") .. '" show ' .. BASE .. ':' .. path .. ' 2>NUL')
    local s = pipe and pipe:read("*a") or ""
    if pipe then pipe:close() end
    return s
end

-- ---------------------------------------------------------------------------
-- THE GAME, as far as step aside asks
-- ---------------------------------------------------------------------------
local GAME = [[
ISVehicleDashboard = {}
ISVehicleDashboard.__index = ISVehicleDashboard
function ISVehicleDashboard:createChildren() end
function ISVehicleDashboard:setVehicle(v) self.vehicle = v end
function ISVehicleDashboard:prerender() self.drawn = "game" end
function ISVehicleDashboard:render(...) self.given = select("#", ...) end
]]
local WRAPS = [[
local was, wasSet = ISVehicleDashboard.prerender, ISVehicleDashboard.setVehicle
function ISVehicleDashboard:prerender()
    was(self)
    if FAIL_DRAW then error("the mod's drawing") end
    self.drawn = "mod"
end
function ISVehicleDashboard:setVehicle(v)
    if FAIL_SET then error("the mod's setVehicle") end
    wasSet(self, v)
end
]]
local COPIES = [[
local DASH = ISVehicleDashboard
function DASH:createChildren() end
function DASH:prerender() self.drawn = "mod" end
function DASH:render() end
]]
local MODS = {
    ZeD_UI = "", RealisticDash = WRAPS, RetroDashboard = COPIES, RetroDashboardDigital = COPIES, SomeOther = WRAPS, Idle = "",
}
local MODLIST, FILES, OPTS, NOTES, HOOKS = {}, {}, nil, {}, {}
local clock = 0
function getTimestampMs() clock = clock + 1000; return clock end
function getActivatedMods()
    return { size = function() return #MODLIST end, get = function(_, i) return MODLIST[i + 1] end }
end
function getModInfoByID(id)
    return { getDir = function() return "C:/sim/mods/" .. id end, getName = function() return id end, getId = function() return id end }
end
local function reader(text)
    local at = text:gmatch("(.-)\r?\n")
    return { readLine = function() return at() end, close = function() end }
end
function getModFileReader(id) return MODS[id] and reader(MODS[id]) or nil end
function getFileReader(name) return FILES[name] and reader(FILES[name]) or nil end
function getFileWriter(name)
    local buf = {}
    return { write = function(_, s) buf[#buf + 1] = s end, close = function() FILES[name] = table.concat(buf) end }
end
function instanceof(o, c) return c == "LuaClosure" and type(o) == "function" end
function getFilenameOfClosure(fn) return (debug.getinfo(fn, "S").source:gsub("^@", "")) end
function getFirstLineOfClosure(fn) return debug.getinfo(fn, "S").linedefined end
function getSpecificPlayer() return nil end

local SCREENS = { "windows", "belt", "dashboard", "wheels", "charinfo" }
local function start(list, src)
    MODLIST, NOTES, HOOKS, FAIL_DRAW, FAIL_SET = list, {}, {}, false, false
    ISInventoryPage, ISHotbar, ISCharacterInfoWindow, ISRadialMenu = nil, nil, nil, nil
    assert(loadstring(GAME, "@C:/game/media/lua/client/Vehicles/ISUI/ISVehicleDashboard.lua"))()
    ZeD = { Settings = { screenOptions = {} }, tr = function(k, a) return k .. ":" .. tostring(a) end,
            Messages = { notice = function(_, text) NOTES[#NOTES + 1] = text end } }
    ZeD.Compat = { fileReader = function(n) return getFileReader(n, false) end, fileWriter = function(n, a) return getFileWriter(n, true, a and true or false) end }   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
    OPTS = OPTS or {}
    for _, s in ipairs(SCREENS) do
        OPTS[s] = OPTS[s] or { v = 1, getValue = function(o) return o.v end, setValue = function(o, v) o.v = v end }
        ZeD.Settings.screenOptions[s] = OPTS[s]
    end
    assert(loadstring(readFile(ROOT .. SMP), "@C:/sim/mods/ZeD_UI/42/media/lua/client/ZeD/SafeMode.lua"))()
    ZeD.Safe.register("dashboard", { leave = function() HOOKS[#HOOKS + 1] = "leave" end, enter = function() HOOKS[#HOOKS + 1] = "enter" end })
    assert(loadstring(src, "@C:/sim/mods/ZeD_UI/42/media/lua/client/ZeD/ZeD_StepAside.lua"))()
    for _, id in ipairs(list) do
        if MODS[id] ~= "" then assert(loadstring(MODS[id], "@C:/sim/mods/" .. id .. "/42/media/lua/client/" .. id .. ".lua"))() end
    end
    local untouched = ISVehicleDashboard.prerender
    ZeD.StepAside.check()
    return untouched == ISVehicleDashboard.prerender
end
local function fresh(list, src) OPTS, FILES = nil, {}; return start(list, src) end
local function aside()
    local t = {}
    for _, s in ipairs(SCREENS) do if ZeD.Safe.on(s) then t[#t + 1] = s end end
    return table.concat(t, ",")
end
local function dash() return setmetatable({}, ISVehicleDashboard) end

local function run(src)
    local res, why = {}, {}
    local function try(name, fn)
        local ok, pass, d = pcall(fn)
        res[name], why[name] = ok and pass == true, ok and d or pass
    end
    try("none", function()
        local same = fresh({ "ZeD_UI", "Idle", "SomeOther" }, src)
        return same and aside() == "" and #NOTES == 0, aside()
    end)
    for _, id in ipairs({ "RealisticDash", "RetroDashboard", "RetroDashboardDigital" }) do
        try(id, function()
            fresh({ id, "ZeD_UI" }, src)
            local first, notes, under = aside(), #NOTES, ZeD.StepAside.underFor("dashboard")
            local d = dash()
            d:setVehicle("car"); d:prerender()
            start({ id, "ZeD_UI" }, src)
            return first == "dashboard" and notes == 1 and under ~= nil and d.drawn == "mod" and d.vehicle == "car"
                and aside() == "dashboard" and #NOTES == 0, first .. ", " .. notes .. " notes, then " .. aside()
        end)
    end
    try("args", function()   -- (whatever a caller gives goes through the catch around the mod's dash)
        fresh({ "ZeD_UI", "RealisticDash" }, src)
        local d = dash()
        d:render(1, nil, 3)
        return aside() == "dashboard" and d.given == 3, d.given
    end)
    try("idle", function()   -- (its file never ran)
        local was = MODS.RealisticDash
        MODS.RealisticDash = ""
        fresh({ "ZeD_UI", "RealisticDash" }, src)
        MODS.RealisticDash = was
        return aside() == ""
    end)
    try("takeback", function()
        fresh({ "ZeD_UI", "RealisticDash" }, src)
        OPTS.dashboard.v = 1
        start({ "ZeD_UI", "RealisticDash" }, src)
        start({ "ZeD_UI", "RealisticDash" }, src)
        return aside() == "" and #NOTES == 0 and FILES["ZeD_step_aside.txt"]:find("kept=dashboard|RealisticDash", 1, true) ~= nil, aside()
    end)
    try("two", function()
        fresh({ "ZeD_UI", "RealisticDash", "RetroDashboard" }, src)
        local a = ZeD.StepAside.record().set.dashboard.id
        start({ "ZeD_UI", "RealisticDash", "RetroDashboard" }, src)
        return a == "RetroDashboard" and ZeD.StepAside.record().set.dashboard.id == a and #NOTES == 0, a
    end)
    try("gone", function()
        fresh({ "ZeD_UI", "RealisticDash" }, src)
        local on = aside()
        start({ "ZeD_UI" }, src)
        return on == "dashboard" and aside() == "", aside()
    end)
    try("fails", function()
        fresh({ "ZeD_UI", "RealisticDash" }, src)
        local d = dash()
        FAIL_DRAW = true
        d:prerender(); d:prerender()
        local two = aside()
        d:prerender()
        local three, back = aside(), HOOKS[#HOOKS]
        start({ "ZeD_UI", "RealisticDash" }, src)
        return two == "dashboard" and three == "" and back == "enter" and aside() == "" and #NOTES == 0, two .. "/" .. three
    end)
    try("failsSet", function()
        fresh({ "ZeD_UI", "RealisticDash" }, src)
        FAIL_SET = true
        dash():setVehicle("car")
        return aside() == "", aside()
    end)
    return res, why
end

local ALL = { "none", "RealisticDash", "RetroDashboard", "RetroDashboardDigital", "args", "idle", "takeback", "two", "gone", "fails", "failsSet" }
local src = readFile(ROOT .. SAP)
check("ZeD_StepAside.lua is read", src ~= nil)
local res, why = run(src or "")
for _, b in ipairs(ALL) do check(b, res[b] == true, why[b]) end
local old = gitShow(SAP)
if old ~= "" then
    local ro, wo = run(old)
    check("none, as it was", ro.none, wo.none)
    for _, b in ipairs({ "RealisticDash", "RetroDashboard", "RetroDashboardDigital", "two", "gone", "fails", "failsSet" }) do
        check(b .. " fails on step aside as it was", ro[b] ~= true, wo[b])
    end
else
    out("(no git: the old checks skipped)")
end
out("step_dash_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
