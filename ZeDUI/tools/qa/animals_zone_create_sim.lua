-- ZeDUI/tools/qa/animals_zone_create_sim.lua  (Dec 22 2026, Build; QA's bug hunt c02-B1)
-- Create on the Animals tab's zone question. The real AnimalsTab.lua loads on Lua 5.1 stubs of the game; the zone is
-- drawn through its own functions (AT.startZoneCreate, the pad's, the mouse's press on Create).
--   23      a game whose zones have no createSurroundingFence (42.23): one press makes one zone, nothing throws, the
--           drawing ends, the world's right-click comes back, a second press makes nothing
--   22      a game that has it: called once, on the new zone
--   LATER   the hot save flag, the refresh or the zone itself fails: the drawing and the world menu are not left behind
-- Then the tab as it was (git show BASE), where 23 and LATER must fail.
-- What it can't show: the drawing, the game's own zone.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/animals_zone_create_sim.lua

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]animals_zone_create_sim%.lua$", "")
local BASE = "1e0345559"   -- before the fix
local FILE = "42/media/lua/client/ZeD/AnimalsTab.lua"
local out = print
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        out("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end

local W
-- opts: fence (the zone has the 42.22 call), breakAt = "flag" / "refresh" / "new" / "fence"
local function load(src, opts)
    W = { zones = {}, fences = 0, flags = 0, refreshed = 0, see = false, opts = opts }
    require = function() end
    print = function() end
    Events = { OnTick = { Add = function() end } }
    getText = function(k) return k end
    getTextOrNull = function() return nil end
    getTimestampMs = function() return 1000 end
    ISWorldObjectContextMenu = { disableWorldMenu = false }
    local player = { getX = function() return 100.5 end, getY = function() return 200.5 end, getZ = function() return 0 end,
                     setSeeDesignationZone = function(_, on) W.see = on end }
    getSpecificPlayer = function() return player end
    getSquare = function(x, y, z)
        return { flagForHotSave = function()
            if opts.breakAt == "flag" then error("flag") end
            W.flags = W.flags + 1
            W.flagAt = x .. "," .. y .. "," .. z
        end }
    end
    DesignationZoneAnimal = {
        getZoneByName = function(n) for _, z in ipairs(W.zones) do if z.name == n then return z end end return nil end,
        new = function(name, x, y, z, x2, y2, stream)
            if opts.breakAt == "new" then error("new") end
            local zone = { name = name, x = x, y = y, z = z, x2 = x2, y2 = y2 }
            if opts.fence then
                function zone:createSurroundingFence()
                    if opts.breakAt == "fence" then error("fence") end
                    W.fences = W.fences + 1; W.fenced = self
                end
            end
            W.zones[#W.zones + 1] = zone
            return zone
        end,
    }
    ZeD = {
        T = { px = function(n) return n end },
        tr = function(k, n) return n and (k .. " " .. tostring(n)) or k end,
        textCase = function(s) return s end,
        AnimalsAlertPoller = { refreshCache = function() if opts.breakAt == "refresh" then error("refresh") end; W.refreshed = W.refreshed + 1 end },
        Atoms = {}, Molecules = {}, AnimalsData = {},
    }
    assert(loadstring(src, "@AnimalsTab.lua"))()
    return ZeD.AnimalsTab
end

-- draws a 6 by 6 zone with the pad and stops on the question
local function toQuestion(AT, win)
    AT.startZoneCreate(win)
    AT.gpMoveCursor(win, 3, 3); AT.gpConfirm(win)
    AT.gpMoveCursor(win, 5, 5); AT.gpConfirm(win)
    win._zoneConfirmYes = { x = 10, y = 10, w = 60, h = 20 }   -- (where the band drew Create)
    return win._zoneCreate.phase == "confirm" and ISWorldObjectContextMenu.disableWorldMenu == true
end
local function ended(AT, win)
    return win._zoneCreate.active == false and win._zoneCreate.phase == "idle" and AT._zoneDrawWin == nil
        and ISWorldObjectContextMenu.disableWorldMenu == false and W.see == false
end
local function state(win)
    return "active " .. tostring(win._zoneCreate.active) .. ", menu off " .. tostring(ISWorldObjectContextMenu.disableWorldMenu)
        .. ", zones " .. #W.zones
end

local function run(src)
    local r, why = {}, {}
    -- 42.23, the mouse
    local AT = load(src, {})
    local win = { playerNum = 0 }
    r.QUESTION = toQuestion(AT, win)
    local ok1, e1 = pcall(AT.onClick, win, 20, 15)
    r.M23 = ok1 and #W.zones == 1 and ended(AT, win) and W.flags == 1 and W.refreshed == 1
    why.M23 = tostring(e1) .. "; " .. state(win)
    -- (nothing else on the overview is under this press)
    pcall(AT.onClick, win, 20, 15)
    r.TWICE = #W.zones == 1; why.TWICE = #W.zones
    local z = W.zones[1]
    r.WHERE = z ~= nil and z.x == 103 and z.y == 203 and z.x2 == 109 and z.y2 == 209 and z.z == 0
        and z.name == "UI_ZeD_Animals_ZoneAutoName 1" and (W.flagAt == nil or W.flagAt == "103,203,0")
    -- 42.23, the pad's A; then a second zone takes the next number
    AT = load(src, {}); win = { playerNum = 0 }
    toQuestion(AT, win)
    local ok2 = pcall(AT.gpConfirm, win)
    r.P23 = ok2 and #W.zones == 1 and ended(AT, win) and win._animalsFocusAfterCreate == "UI_ZeD_Animals_ZoneAutoName 1"
    why.P23 = state(win)
    toQuestion(AT, win); pcall(AT.gpConfirm, win)
    r.NEXT = #W.zones == 2 and W.zones[2].name == "UI_ZeD_Animals_ZoneAutoName 2"
    -- 42.22
    AT = load(src, { fence = true }); win = { playerNum = 0 }
    toQuestion(AT, win)
    local ok3 = pcall(AT.onClick, win, 20, 15)
    r.M22 = ok3 and W.fences == 1 and W.fenced == W.zones[1] and #W.zones == 1 and ended(AT, win)
    why.M22 = "fences " .. W.fences .. ", " .. state(win)
    -- a later step fails
    for _, at in ipairs({ "flag", "refresh", "new", "fence" }) do
        AT = load(src, { fence = true, breakAt = at }); win = { playerNum = 0 }
        toQuestion(AT, win)
        local ok = pcall(AT.onClick, win, 20, 15)
        pcall(AT.onClick, win, 20, 15)
        r["LATER " .. at] = not ok and ended(AT, win) and #W.zones == (at == "new" and 0 or 1)
        why["LATER " .. at] = state(win)
    end
    return r, why
end

local f = assert(io.open(ROOT .. FILE, "rb"))
local src = f:read("*a"); f:close()
local r, why = run(src)
local FAULT = { "M23", "TWICE", "P23", "LATER flag", "LATER refresh", "LATER new", "LATER fence" }
for _, n in ipairs({ "QUESTION", "WHERE", "NEXT", "M22" }) do check(n, r[n], why[n]) end
for _, n in ipairs(FAULT) do check(n, r[n], why[n]) end

local pipe = io.popen('git -C "' .. (ROOT ~= "" and ROOT or ".") .. '" show ' .. BASE .. ":" .. FILE .. " 2>NUL")
local old = pipe and pipe:read("*a") or ""
if pipe then pipe:close() end
if old ~= "" then
    local ro, wo = run(old)
    check("the old tab: the question comes up", ro.QUESTION)
    check("the old tab: 42.22 worked", ro.M22, wo.M22)
    for _, n in ipairs(FAULT) do
        check(n .. " fails on the old tab", ro[n] ~= true, wo[n])
        out("old tab, " .. n .. ": " .. tostring(wo[n]))
    end
else
    out("(no git: the old tab's checks skipped)")
end

out("animals_zone_create_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
