-- ZeDUI/tools/qa/map_admin_menu_sim.lua  (Dec 5 2026)
-- The game's admin map tools on ZeD's map (a player's report, Lark, on a hosted server; the director: "do number 1").
-- Runs MapsTab's own isMapAdmin, applyAdminView and openAdminMenu (cut from the file) on a fake map and menu:
--   * only an admin on a server, or debug, gets the menu (the game's own test); a paper map never does
--   * the menu: cell grid, tile grid, the whole map (each checked as it stands), then Teleport here on real ground
--   * each switch flips the map's own setting (CellGrid, TileGrid, HideUnvisited) and a second pick flips it back
--   * Teleport here sends the game's /teleportto on a server and moves the character alone in debug
--   * someone no longer an admin gets the plain map back (applyAdminView)
--   * the wiring: empty ground under a right-click and under the controller's cursor opens it; a restyle keeps it;
--     the map's render takes it away from a non-admin; the three words are in all the languages
-- Run: lua.exe ZeDUI/tools/qa/map_admin_menu_sim.lua (from the repo root)

local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local function cut(src, head)
    local a = assert(src:find(head, 1, true), head)
    local _, b = src:find("\nend\n", a, true)
    return src:sub(a, b)
end
local SRC = slurp("42/media/lua/client/ZeD/MapsTab.lua")

local pass, fail = 0, 0
local function ok(c, name) if c then pass = pass + 1 else fail = fail + 1; print("FAIL " .. name) end end

-- the game, faked
local debugOn, client, level = false, true, "admin"
getDebug = function() return debugOn end
isClient = function() return client end
getAccessLevel = function() return level end
local sent, teleported = nil, nil
SendCommandToServer = function(s) sent = s end
local player = { teleportTo = function(self, x, y, z) teleported = { x, y, z } end }
getSpecificPlayer = function() return player end
local validGround = true
getWorld = function() return { getMetaGrid = function() return { isValidChunk = function() return validGround end } end } end
getText = function(k) return k end
ZeD = { MapsTab = {}, tr = function(k) return k end }

local menu
ISContextMenu = { get = function(pn, x, y)
    menu = { x = x, y = y, opts = {} }
    function menu:addOption(name, target, fn, ...)
        local o = { name = name, target = target, fn = fn, args = { ... } }
        table.insert(self.opts, o); return o
    end
    function menu:setOptionChecked(o, v) o.checked = v end
    return menu
end }
local function pick(name)
    for _, o in ipairs(menu.opts) do if o.name == name then o.fn(o.target, unpack(o.args)); return true end end
    return false
end
local function find(name) for _, o in ipairs(menu.opts) do if o.name == name then return o end end end

-- (the keep, adminPn and applyAdminView share locals: one chunk from the keep to applyAdminView's end)
do
    local a = assert(SRC:find("ZeD.MapsTab._adminKeep = ", 1, true))
    local h = assert(SRC:find("function ZeD.MapsTab.applyAdminView(", a, true))
    local _, b = SRC:find("\nend\n", h, true)
    assert(loadstring(SRC:sub(a, b)))()
end
for _, h in ipairs({ "function ZeD.MapsTab.isMapAdmin(", "function ZeD.MapsTab.openAdminMenu(" }) do
    assert(loadstring(cut(SRC, h)))()
end
local M = ZeD.MapsTab

local function newMap()
    local b = {}
    return { bools = b, mapAPI = {
        setBoolean = function(_, k, v) b[k] = v end,
        uiToWorldX = function(_, x, y) return 1000 + x end,
        uiToWorldY = function(_, x, y) return 2000 + y end,
    } }
end

-- 1. who gets it
do
    local mp = newMap()
    level = "admin"; client = true
    ok(M.openAdminMenu(mp, 5, 6, 50, 60) == true, "1: an admin on a server gets the menu")
    menu = nil; level = "None"
    ok(M.openAdminMenu(mp, 5, 6, 50, 60) == false and menu == nil, "1: a player who is not an admin gets nothing")
    level = "moderator"
    ok(M.openAdminMenu(mp, 5, 6, 50, 60) == false, "1: a moderator gets nothing (the game's own test is admin)")
    level = "admin"; client = false
    ok(M.openAdminMenu(mp, 5, 6, 50, 60) == false, "1: alone, not in debug: nothing (admin is a server's)")
    debugOn = true
    ok(M.openAdminMenu(mp, 5, 6, 50, 60) == true, "1: debug gets it")
    debugOn = false; client = true
    local paper = newMap(); paper._paperItem = {}
    ok(M.openAdminMenu(paper, 5, 6, 50, 60) == false, "1: a paper map gets nothing")
end

-- 2. the menu
do
    local mp = newMap()
    M.openAdminMenu(mp, 5, 6, 50, 60)
    ok(menu.x == 50 and menu.y == 60, "2: the menu opens at the press")
    ok(#menu.opts == 4, "2: four lines (" .. #menu.opts .. ")")
    ok(menu.opts[1].name == "UI_ZeD_Map_CellGrid" and menu.opts[2].name == "UI_ZeD_Map_TileGrid"
        and menu.opts[3].name == "UI_ZeD_Map_ShowAll" and menu.opts[4].name == "IGUI_ZombiePopulation_TeleportHere",
        "2: the grids, the whole map, then the game's Teleport here")
    ok(menu.opts[1].checked == false and menu.opts[3].checked == false, "2: nothing checked at first")
    validGround = false
    M.openAdminMenu(mp, 5, 6, 50, 60)
    ok(#menu.opts == 3 and not find("IGUI_ZombiePopulation_TeleportHere"), "2: no Teleport off the map's ground")
    validGround = true
end

-- 3. the switches
do
    local mp = newMap()
    M.openAdminMenu(mp, 5, 6, 50, 60); pick("UI_ZeD_Map_CellGrid")
    ok(mp.bools.CellGrid == true and mp.bools.HideUnvisited == true, "3: cell grid on, unvisited still hidden")
    M.openAdminMenu(mp, 5, 6, 50, 60)
    ok(find("UI_ZeD_Map_CellGrid").checked == true, "3: the menu shows it checked")
    pick("UI_ZeD_Map_ShowAll")
    ok(mp.bools.HideUnvisited == false, "3: the whole map shows")
    M.openAdminMenu(mp, 5, 6, 50, 60); pick("UI_ZeD_Map_TileGrid")
    ok(mp.bools.TileGrid == true and mp._adminViewOn == true, "3: tile grid on")
    M.openAdminMenu(mp, 5, 6, 50, 60); pick("UI_ZeD_Map_CellGrid")
    ok(mp.bools.CellGrid == false and mp.bools.TileGrid == true, "3: a second pick turns the cell grid off alone")
    M.openAdminMenu(mp, 5, 6, 50, 60); pick("UI_ZeD_Map_TileGrid")
    M.openAdminMenu(mp, 5, 6, 50, 60); pick("UI_ZeD_Map_ShowAll")
    ok(mp.bools.HideUnvisited == true and mp._adminViewOn == nil, "3: all off: the plain map, nothing to keep")
end

-- 4. Teleport here
do
    local mp = newMap()
    sent, teleported = nil, nil
    M.openAdminMenu(mp, 5, 6, 50, 60); pick("IGUI_ZombiePopulation_TeleportHere")
    ok(sent == "/teleportto 1005,2006,0" and teleported == nil, "4: on a server, the game's /teleportto (" .. tostring(sent) .. ")")
    sent = nil; client = false; debugOn = true
    M.openAdminMenu(mp, 5, 6, 50, 60); pick("IGUI_ZombiePopulation_TeleportHere")
    ok(sent == nil and teleported and teleported[1] == 1005 and teleported[2] == 2006, "4: alone in debug, the character moves")
    client = true; debugOn = false
end

-- 5. no longer an admin
do
    local mp = newMap()
    M.openAdminMenu(mp, 5, 6, 50, 60); pick("UI_ZeD_Map_ShowAll")
    M.openAdminMenu(mp, 5, 6, 50, 60); pick("UI_ZeD_Map_CellGrid")
    level = "None"
    M.applyAdminView(mp)
    ok(mp.bools.HideUnvisited == true and mp.bools.CellGrid == false and mp._adminViewOn == nil,
        "5: someone no longer an admin sees the plain map")
    level = "admin"
end

-- 5b. a map opened again keeps the switches its player left on (punch list 295a)
do
    M._adminKeep = {}
    local mp = newMap(); mp.playerNum = 0
    M.openAdminMenu(mp, 5, 6, 50, 60); pick("UI_ZeD_Map_CellGrid")
    M.openAdminMenu(mp, 5, 6, 50, 60); pick("UI_ZeD_Map_ShowAll")
    local again = newMap(); again.playerNum = 0
    ok(M.adminKept(again) ~= nil, "5b: the new map finds the kept switches")
    M.applyAdminView(again)
    ok(again.bools.CellGrid == true and again.bools.HideUnvisited == false and again._adminViewOn == true,
        "5b: the map opened again has the cell grid and the whole map on")
    local other = newMap(); other.playerNum = 1
    M.applyAdminView(other)
    ok(other.bools.CellGrid == false and other._adminViewOn == nil, "5b: split view's second player keeps their own")
    M.openAdminMenu(again, 5, 6, 50, 60); pick("UI_ZeD_Map_CellGrid")
    M.openAdminMenu(again, 5, 6, 50, 60); pick("UI_ZeD_Map_ShowAll")
    local third = newMap(); third.playerNum = 0
    M.applyAdminView(third)
    ok(M.adminKept(third) == nil and third.bools.CellGrid == false and third._adminViewOn == nil,
        "5b: switched all off, the next map opens plain")
    M._adminKeep = {}
end

-- 6. wiring
do
    local rmd = SRC:match("function ZeD_WorldMap:onRightMouseDown%(x, y%).-\nend\n") or ""
    ok(rmd:find("openAdminMenu(self, x, y", 1, true) ~= nil, "6: a right-click on empty ground opens it")
    local gp = SRC:match("function ZeD%.MapsTab%.gpContextMenuAtCursor%(win%).-\nend\n") or ""
    ok(gp:find("openAdminMenu(mp, cx, cy, ax, ay, shown)", 1, true) ~= nil, "6: the controller's cursor opens it too")
    local st = SRC:match("function ZeD_WorldMap:applyStyle%(style%).-\nend\n") or ""
    ok(st:find("if self._adminViewOn or (ZeD.MapsTab.adminKept and ZeD.MapsTab.adminKept(self)) then ZeD.MapsTab.applyAdminView(self) end", 1, true) ~= nil, "6: a restyle keeps it")
    local r = SRC:match("function ZeD_WorldMap:render%(%).-\nend\n") or ""
    ok(r:find("self._adminViewOn and not ZeD.MapsTab.isMapAdmin()", 1, true) ~= nil, "6: the render takes it from a non-admin")
    local langs, missing = 0, {}
    local p = io.popen('dir /b "42\\media\\lua\\shared\\Translate"')
    for L in p:lines() do
        langs = langs + 1
        local t = slurp("42/media/lua/shared/Translate/" .. L .. "/UI.json")
        for _, k in ipairs({ "UI_ZeD_Map_CellGrid", "UI_ZeD_Map_TileGrid", "UI_ZeD_Map_ShowAll" }) do
            if not t:find('"' .. k .. '"', 1, true) then table.insert(missing, L .. ":" .. k) end
        end
    end
    p:close()
    ok(langs >= 28 and #missing == 0, "6: the three words in all " .. langs .. " languages " .. table.concat(missing, " "))
end

print(("map_admin_menu_sim: %d pass, %d fail"):format(pass, fail))
if fail > 0 then os.exit(1) end
