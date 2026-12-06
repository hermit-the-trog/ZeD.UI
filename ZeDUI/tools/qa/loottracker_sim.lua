-- ZeDUI/tools/qa/loottracker_sim.lua  (Dec 5 2026)
-- Loot Tracker support (ModSupport/LootTrackerB42.lua; a player's report, Lark; the director: "Add support").
-- Loads the real ContainerGates.lua and the support file with the game faked, and checks:
--   * ContainerGates keeps what each side's lists drew (trackShown, shownNow, shownList) and forgets what went
--   * a container shown in the World window's lists for the mod's misclick time counts once (markOpened), not
--     before; one the mod does not count is never sent; one that leaves gets updateSeen; the Character window's
--     lists count nothing
--   * the stand-in under the mod's map wrappers: on ZeD's map (the pass flag) the game's own prerender and
--     right-click never run and the mod's wrappers do; on the game's map the game's own run
--   * the extension: drawMap and groundMenu go through the mod's wrappers, a paper map gets nothing; the band
--     button flips the mod's overlay; the side list carries the mod's window buttons but Items
--   * MapsTab: a right-click and the controller's menu on empty ground call the extensions' groundMenu
-- Run: lua.exe ZeDUI/tools/qa/loottracker_sim.lua (from the repo root)

local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local pass, fail = 0, 0
local function ok(c, name) if c then pass = pass + 1 else fail = fail + 1; print("FAIL " .. name) end end

-- the game, faked
local preUI = {}
local ticks = {}
Events = {
    OnPreUIDraw = { Add = function(f) preUI[#preUI + 1] = f end },
    OnTickEvenPaused = { Add = function(f) ticks[#ticks + 1] = f end },
    OnTick = { Add = function(f) end },
}
local function frame() for _, f in ipairs(preUI) do f() end end
local now = 0
getTimestampMs = function() return now end
getActivatedMods = function()
    local l = { "\\ZeD-UI", "\\LootTrackerB42" }
    return { size = function() return #l end, get = function(_, i) return l[i + 1] end }
end
require = function() end
ZeD = { MapsTab = {}, ModSupport = {} }
local ext
ZeD.MapsTab.addExtension = function(id, def) ext = def; ext.id = id end

local gameRan = {}
ISWorldMap = {
    prerender = function(self) gameRan[#gameRan + 1] = "prerender" end,
    onRightMouseUp = function(self) gameRan[#gameRan + 1] = "rmu"; return "game" end,
}

assert(loadstring(slurp("42/media/lua/client/ZeD/ContainerGates.lua")))()
local G = ZeD.ContainerGates

-- the mod, faked
local marked, seen = {}, {}
local settings = {}
LootTracker = {
    sandbox = function(name, d) return name == "MisclickSeconds" and 1.5 or d end,
    shouldCount = function(inv) return inv.crate == true end,
    markOpened = function(inv) marked[#marked + 1] = inv; return true end,
    updateSeen = function(inv) seen[#seen + 1] = inv end,
    data = function() return { settings = settings } end,
    text = function(k, d) return d end,
    MapButtons = {
        { id = "LT_Tags", text = "Tags", onClick = function() LootTracker._tags = true end },
        { id = "towns", text = function() return "Towns" end, onClick = function() end },
        { id = "LT_Items", text = "Items", onClick = function() end },
    },
}

assert(loadstring(slurp("42/media/lua/client/ZeD/ModSupport/LootTrackerB42.lua")))()
local S = ZeD.ModSupport.LootTracker
ok(S ~= nil and ext ~= nil and ext.id == "LootTrackerB42", "the support loads and registers its map extension")

-- the mod wraps the stand-in at game start, as LT_MapDraw / LT_MapMenu do
local modRan = {}
do
    local p0, r0 = ISWorldMap.prerender, ISWorldMap.onRightMouseUp
    ISWorldMap.prerender = function(self, ...) p0(self, ...); modRan[#modRan + 1] = "draw" end
    ISWorldMap.onRightMouseUp = function(self, x, y)
        local r = r0(self, x, y)
        modRan[#modRan + 1] = "menu"
        if not r then return true end
        return r
    end
end

-- 1. ContainerGates' record
local crate, bag, floor = { crate = true }, { crate = false }, { crate = false }
local worldList, charList = { _ccSide = "world" }, { _ccSide = "char" }
local function draw(list, inv) G.seen(list, inv, {}) end
frame(); draw(worldList, crate); draw(charList, bag)
ok(G.shownNow(crate, "world") and not G.shownNow(crate, "char"), "1: a crate on the World window's list is shown there only")
frame(); frame(); frame()
ok(not G.shownNow(crate, "world"), "1: three frames undrawn: not shown")
local l = G.shownList("world")
ok(#l == 0 and G._shown.world[crate] == nil, "1: gone ones are forgotten")

-- 2. counting
local function tick5() for _ = 1, 5 do for _, f in ipairs(ticks) do f() end end end
local function show(ms, ...) -- the lists draw these for ms, a frame each 50 ms, the tick each 250 ms
    local invs = { ... }
    local t = 0
    while t < ms do
        frame()
        for _, inv in ipairs(invs) do draw(worldList, inv) end
        now = now + 50; t = t + 50
        if t % 250 == 0 then tick5() end
    end
end
marked, seen = {}, {}
show(1000, crate, floor)
ok(#marked == 0, "2: not counted before the misclick time")
show(1000, crate, floor)
ok(#marked == 1 and marked[1] == crate, "2: counted once after it (" .. #marked .. ")")
show(2000, crate, floor)
ok(#marked == 1, "2: only once while it stays")
show(500, floor)
ok(#seen == 1 and seen[1] == crate, "2: it left: its item count is kept (updateSeen)")
show(3000, floor)
ok(#marked == 1, "2: the floor (the mod does not count it) is never sent")
local crate2 = { crate = true }
marked = {}
frame(); draw(charList, crate2); now = now + 3000; tick5(); frame(); draw(charList, crate2); tick5()
ok(#marked == 0, "2: the Character window's lists count nothing")
show(1000, crate2); show(300, floor)
ok(#marked == 0, "2: a look shorter than the misclick time counts nothing")

-- 2b. a container the World window shows on its own counts only once he picks it (QA's look at punch 294)
local autoInv = nil
ZeD_WorldWindow = { chosenByWindow = function(inv) return inv == autoInv end }
local cup = { crate = true }
marked = {}
autoInv = cup
show(3000, cup, floor)
ok(#marked == 0, "2b: the window's own pick does not count, however long it shows")
autoInv = nil   -- (he picks it: a click on it in the world, the strip, the pad)
show(1000, cup, floor)
ok(#marked == 0, "2b: his pick's clock starts at the pick")
show(1000, cup, floor)
ok(#marked == 1 and marked[1] == cup, "2b: then it counts")
local WW = slurp("42/media/lua/client/ZeD/ZeD_WorldWindow.lua")
local _, clears = WW:gsub("_autoInv = nil", "")
ok(clears >= 7, "2b: his picks clear the window's own (the strip, the world click, the columns, the pad: " .. clears .. ")")
ok(WW:find("win._autoInv = c and c.inventory or nil", 1, true) ~= nil, "2b: a turn or a container coming into reach is the window's own pick")
ok(WW:find("function ZeD_WorldWindow.chosenByWindow(inv)", 1, true) ~= nil, "2b: the reader is there")

-- 3. the stand-in
local mp = { playerObj = { getPlayerNum = function() return 0 end } }
gameRan, modRan = {}, {}
S.through(mp, "prerender")
ok(#gameRan == 0 and modRan[1] == "draw", "3: on ZeD's map: the mod draws, the game's prerender does not run")
ok(rawget(mp, "_zedLootPass") == nil and mp.playerNum == 0, "3: the flag comes down; the map has a player number")
gameRan, modRan = {}, {}
local r = S.through(mp, "onRightMouseUp", 5, 6)
ok(#gameRan == 0 and modRan[1] == "menu" and r == true, "3: the right-click: only the mod's menu")
gameRan, modRan = {}, {}
ISWorldMap.prerender({})
ok(gameRan[1] == "prerender" and modRan[1] == "draw", "3: on the game's own map the game's prerender runs")

-- 4. the extension
gameRan, modRan = {}, {}
ext.drawMap(mp, {})
ok(modRan[1] == "draw", "4: drawMap runs the mod's drawing")
modRan = {}
ext.drawMap({ _paperItem = {} }, {})
ok(#modRan == 0, "4: a paper map gets nothing")
ok(ext.groundMenu(mp, {}, 1, 2, 3, 4) == true, "4: groundMenu runs the mod's menu")
settings.overlay = nil
local b = ext.button({})
ok(b and b.on == true and b.text == "Loot: On", "4: the band button reads the overlay")
b.activate()
ok(settings.overlay == false and ext.button({}).text == "Loot: Off", "4: and flips it")
local side = ext.side({ _worldMapPanel = mp })
ok(side and #side.rows == 2 and side.rows[1].title == "Tags" and side.rows[2].title == "Towns",
    "4: the side list has the mod's windows, Items left out")
side.rows[1].activate({ _worldMapPanel = mp })
ok(LootTracker._tags == true, "4: a row opens its window")

-- 5. MapsTab's wiring
local M = slurp("42/media/lua/client/ZeD/MapsTab.lua")
local rmd = M:match("function ZeD_WorldMap:onRightMouseDown%(x, y%).-\nend\n") or ""
ok(rmd:find("Ext.groundMenu(self, self._parentWin, x, y, ax, ay)", 1, true) ~= nil, "5: a right-click on ground asks the extensions")
local gp = M:match("function ZeD%.MapsTab%.gpContextMenuAtCursor%(win%).-\nend\n") or ""
ok(gp:find("Ext.groundMenu(mp, win, cx, cy, ax, ay)", 1, true) ~= nil, "5: the controller's menu too")
local E = slurp("42/media/lua/client/ZeD/MapsTabExt.lua")
ok(E:find('call(d, "groundMenu", mp, win, x, y, absX, absY)', 1, true) ~= nil, "5: MapsTabExt calls each extension's groundMenu")

print(("loottracker_sim: %d pass, %d fail"):format(pass, fail))
if fail > 0 then os.exit(1) end
