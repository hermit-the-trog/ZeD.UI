-- ZeDUI/tools/qa/side_buttons_sim.lua  (1.2, Dec 10 2026): what mods hang on the game's side panel, as boxes on the
-- belt (ZeD_SideButtons.lua), no game running. Runs the real file with ZeD_StepAside.lua's ownerOfFn and the belt's own
-- addBox, _extrasNow and _extraMenu (cut from ZeD_Belt.lua), against stand-in mods of the kinds the Dec 10 survey found
-- (written here, none copied):
--   A a slide-out of two places beside crafting, pressed on the mouse's down (Project Cook's kind)
--   B a slide-out of three with a list of places, label and picture each, on the mouse's up (Knox Buildworks')
--   C a loose button (Home Inventory's)     D a button in the column (Companion Dogs', Off-Grid's)
--   G a mini-map of its own in place of the game's (TwisTonFire's)
--   E a panel of its own that always shows, F a window kept on the column: neither is a slide-out
-- Run from the repo root:  lua51 ZeDUI/tools/qa/side_buttons_sim.lua
local ROOT = "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function ok(c, name, d)
    checks = checks + 1
    if not c then failed = failed + 1; io.write("FAIL " .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "") .. "\n") end
end
local realPrint = print
print = function() end
local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local function cut(src, head)
    local a = assert(src:find(head, 1, true), head)
    local _, b = src:find("\nend\n", a, true)
    return src:sub(a, b)
end

local CLOCK, PAD, LOGGED, PANEL, MODE
local function event()
    local e = { fns = {} }
    e.Add = function(f) e.fns[#e.fns + 1] = f end
    e.Remove = function(f) for i = #e.fns, 1, -1 do if e.fns[i] == f then table.remove(e.fns, i) end end end
    e.fire = function() local l = {}; for i, f in ipairs(e.fns) do l[i] = f end; for _, f in ipairs(l) do f() end end
    return e
end
local TEX = {}
local function tex(name) local u = newproxy(); TEX[u] = name; return u end

-- the game's pieces: a UI element
local El = {}
El.__index = El
function El.make(x, y, w, h) return setmetatable({ x = x, y = y, w = w, h = h, vis = true }, El) end
function El:getX() return self.x end
function El:getY() return self.y end
function El:getWidth() return self.w end
function El:getHeight() return self.h end
function El:getMouseX() return -500 end
function El:getMouseY() return -500 end
function El:setVisible(v) self.vis = v end
function El:getIsVisible() return self.vis end
local function btn(fn, target, w, h)
    local b = El.make(0, 0, w or 48, h or 36)
    b.onclick, b.target, b.onClickArgs, b.enable = fn, target, {}, true
    return b
end

local function column()
    local p = El.make(0, 0, 48, 400)
    p.children, p.mouseOverList = {}, {}
    for i, k in ipairs({ "invBtn", "healthBtn", "craftingBtn", "buildBtn", "zoneBtn" }) do
        p[k] = btn(function() end, p)
        p[k].parent, p[k].vis = p, false
        p.children[i] = p[k]
    end
    p.heartIconOn = tex("heart")
    p.inventory = El.make(0, 0, 400, 400)          -- (the game's inventory page: its mouse wrapped by some mod)
    p.inventory.vis = false
    p.mapPopup = El.make(0, 0, 96, 36)             -- (the game's own slide-out)
    p.mapPopup.vis = false
    p.mapPopup.onMouseUp = assert(loadstring("return function() end", "@E:/Game/media/lua/client/ISUI/ISEquippedItem.lua"))()
    return p
end

local function modFn(id, src) return assert(loadstring("return " .. src, "@C:/Z/mods/" .. id .. "/42/media/lua/client/x.lua"))() end
local ACTIVE
local function fresh(active)
    CLOCK, PAD, LOGGED, MODE, ACTIVE = 100000, nil, {}, "Sandbox", active
    require = function() end
    instanceof = function(v, c) if c == "Texture" then return TEX[v] ~= nil end return c == "LuaClosure" end
    getFilenameOfClosure = function(fn) return (debug.getinfo(fn, "S").source:gsub("^@", "")) end
    getActivatedMods = function() return { size = function() return #ACTIVE end, get = function(_, i) return ACTIVE[i + 1] end } end
    getModInfoByID = function(id)
        id = id:gsub("^\\", "")
        return { getDir = function() return "C:/Z/mods/" .. id end, getName = function() return id .. " name" end, getId = function() return id end }
    end
    getFileReader, getFileWriter = function() end, function() end
    getTimestampMs = function() return CLOCK end
    getText, getTextOrNull = function(k) return k end, function(k) return k end
    getCore = function() return { getGameMode = function() return MODE end } end
    JoypadState = { players = {} }
    Events = { OnTick = event(), OnGameStart = event(), OnMainMenuEnter = event(), EveryOneMinute = event() }
    getPlayerData = function() return { equipped = PANEL } end
    ISMiniMap, getPlayerMiniMap = { InitPlayer = function() end, ToggleMiniMap = function() end }, function() return {} end
    ISEquippedItem = { prerender = assert(loadstring("return function() end", "@E:/Game/media/lua/client/ISUI/ISEquippedItem.lua"))() }
    PANEL = column()
    PANEL.inventory.onMouseUp = modFn("Cook", "function() end")
    ZeD = { tr = function(k) return k end, T = { px = function(v) return v end }, logOnce = function(k, e) LOGGED[#LOGGED + 1] = k end }
    -- the belt: its boxes of other mods, its own code
    local S = slurp(ROOT .. "ZeD_Belt.lua")
    ZeD.Belt = {}
    local a = assert(S:find("\nB._meters = B._meters", 1, true))
    local b = assert(S:find("\n-- B.addHold(id, fn)", a, true))
    local chunk = "local B = ZeD.Belt\nlocal END_GAP = 6\nZeD_BeltHUD = {}\n" .. S:sub(a, b)
        .. cut(S, "function ZeD_BeltHUD:_extrasNow(") .. cut(S, "function ZeD_BeltHUD:_extraBoxes(")
        .. cut(S, "local function extraSpec(") .. cut(S, "function ZeD_BeltHUD:_extraMenu(")
    assert(loadstring(chunk, "=belt"))()
    ZeD_BeltHUD.__index = ZeD_BeltHUD
    for _, f in ipairs({ "ZeD_StepAside.lua", "ZeD_SideButtons.lua" }) do assert(loadfile(ROOT .. f))() end
    local hud = setmetatable({ playerNum = 0, getAbsoluteX = function() return 0 end, getAbsoluteY = function() return 0 end }, ZeD_BeltHUD)
    getMouseX, getMouseY = function() return 0 end, function() return 0 end
    return hud
end
local function wraps(id) ISEquippedItem.prerender = modFn(id, "function() end") end
local function start() Events.OnGameStart.fire(); for _ = 1, 601 do Events.OnTick.fire() end end
local function boxes(hud) CLOCK = CLOCK + 6000; hud:_extrasNow({}); hud:_extrasNow({}); return hud._xlist, hud._xs end
local function press(hud, id) return hud:_extraMenu({ id = id, x = 10, y = 10, w = 40, h = 40 }, true) end

-- none
local hud = fresh({ "ZeD_UI", "Other" })
local NT = #Events.OnTick.fns
start()
ok(#boxes(hud) == 0 and #ZeD.Belt._extras == 0 and not ZeD.SideButtons.on, "no mod on the column: nothing")
ok(#Events.OnTick.fns == NT and #Events.EveryOneMinute.fns == 0, "no mod: nothing left running")

-- A
hud = fresh({ "ZeD_UI", "\\Cook" })
wraps("Cook")
local A = El.make(0, 0, 96, 36)
A.vis, A.cookingOff, A.cookingOn, A.heart = false, tex("pan"), tex("pan on"), PANEL.heartIconOn
A.onMouseDown = modFn("Cook", "function(self, x, y) self.got = math.floor(x / 48); if self.boom then error('bad mod') end end")
PANEL.craftingPopup = A
start()
local list, st = boxes(hud)
ok(#list == 1, "A: one box", #list)
local id = list[1]
ok(st[id].tex == A.cookingOff, "A: the mod's picture, not the game's heart", TEX[st[id].tex])
ok(st[id].name == "Cook name", "A: the mod's name", st[id].name)
ok(press(hud, id) == nil and A.got == 1, "A: the press is on the mod's place, not the game's button", A.got)
ok(A:getMouseX() == -500, "A: its pointer is its own again")
A.boom = true
PANEL.buildBtn.vis = false
ok(pcall(press, hud, id) and #LOGGED == 1 and A:getMouseX() == -500, "A: the mod's error is caught and said once")
-- the window's open: the mod shows its slide-out
A.vis = true
ok(#boxes(hud) == 1, "A: the box stays while the slide-out shows")
-- a new character: a new column
PANEL = column()
ok(#boxes(hud) == 0, "A: a column without it: no box")
local A2 = El.make(0, 0, 96, 36)
A2.vis, A2.onMouseUp = false, A.onMouseDown
PANEL.craftingPopup = A2
ok(#boxes(hud) == 1 and press(hud, hud._xlist[1]) == nil and A2.got == 1, "A: on the new column, the new one's")
ok(hud._xs[hud._xlist[1]].icon == "more", "A: no picture to be found: ZeD's icon")
PANEL = nil
ok(#boxes(hud) == 0, "A: no column at all: no box, no error")

-- a mod whose hooks sit under another's: its slide-out tells
hud = fresh({ "ZeD_UI", "Cook" })
PANEL.craftingPopup = A2
start()
ok(#boxes(hud) == 1, "A: found by the slide-out alone")

-- B
hud = fresh({ "ZeD_UI", "Build" })
wraps("Build")
local pic = { tex("b0"), tex("b1"), tex("b2") }
local B = El.make(0, 0, 150, 54)
B.vis = false
B.entries = { { icon = pic[1], label = "Build" }, { icon = pic[2], label = "Catalog" }, { icon = pic[3], label = "Plan" } }
B.onMouseDown = modFn("Build", "function() return true end")
B.onMouseUp = modFn("Build", "function(self, x) self.got = math.floor(self:getMouseX() / 48); self.x2 = x; self.owner.buildBtn:setVisible(true) end")
B.owner = PANEL
PANEL.buildPopup = B
start()
list, st = boxes(hud)
ok(#list == 2, "B: a box for each of the mod's places", #list)
ok(st[list[1]].name == "Catalog" and st[list[2]].name == "Plan", "B: their own words")
ok(st[list[1]].tex == pic[2] and st[list[2]].tex == pic[3], "B: their own pictures")
press(hud, list[2])
ok(B.got == 2 and B.x2 == 120, "B: pressed in its place, by either way of asking the pointer", B.got)
ok(PANEL.buildBtn.vis == false, "B: the game's button the mod showed is hidden again")

-- C, D, E, F
hud = fresh({ "ZeD_UI", "Home", "Dogs" })
wraps("Home")
local hits = {}
local C = btn(modFn("Home", "function(t, b) t.home = b end"), PANEL)
C.vis, C.tooltip, C.image = false, "Home inventory", tex("home")
PANEL.homePopup = C
local D = btn(modFn("Dogs", "function(t, b) t.dogs = b end"), PANEL)
D.parent = PANEL
D.image = tex("dog")
PANEL.children[99] = D
PANEL._zedOverAll = { { object = D, displayString = "Dogs" } }
local E = El.make(0, 0, 96, 36)
E.onMouseUp = modFn("Dogs", "function() end")
PANEL.dogPanel = E
local F = El.make(0, 0, 600, 400)
F.vis, F.onMouseUp = false, E.onMouseUp
PANEL.dogWindow = F
start()
list, st = boxes(hud)
local ck
for k, t in pairs(st) do if t.e == C then ck = k end end
ok(#list == 2 and ck and st[ck].name == "Home inventory" and st[ck].tex == C.image, "C: the loose button, its words and picture (and D's)", #list)
-- (before the column's own first frame too: the list is made here then, QA's hunt c39-S2, Dec 22 2026)
ok(D.vis == false and D._zedBoxed and PANEL._zedHiddenBtns and PANEL._zedHiddenBtns[1] == D, "D: the column's button left the column for its box (Dec 17)")
PANEL._zedHiddenBtns = {}
D.vis, D._zedBoxed = true, nil
boxes(hud)
ok(#PANEL._zedHiddenBtns == 1 and PANEL._zedHiddenBtns[1] == D, "D: on the list safe mode shows again")
press(hud, ck)
ok(PANEL.home == C, "C: pressed as the game presses it")
C.enable = false; PANEL.home = nil
press(hud, ck)
ok(PANEL.home == nil, "C: not while it is off")
JoypadState.players[1] = {}
list, st = boxes(hud)
ok(#list == 2, "D: with a controller, the column's button too", #list)
local dk
for k, t in pairs(st) do if t.e == D then dk = k; ok(t.name == "Dogs", "D: its hover words", t.name) end end
press(hud, dk)
ok(PANEL.dogs == D, "D: pressed")
D.vis = false
ok(#boxes(hud) == 2, "D: hidden by ZeD, its box stays")
local G2 = btn(modFn("Dogs", "function() end"), PANEL)
G2.parent, G2.vis = PANEL, false
PANEL.dogsOff = G2

ok(#boxes(hud) == 2, "a column button its mod hides: no box")
MODE = "Tutorial"
ok(#boxes(hud) == 0, "the Tutorial: none")
MODE = "Sandbox"
hud.playerNum = 1
ok(#boxes(hud) == 0, "the other players' belts: none")

-- a button that comes later (learned in play)
hud = fresh({ "ZeD_UI", "Late" })
wraps("Late")
start()
ok(#boxes(hud) == 0 and ZeD.SideButtons.on, "late: nothing yet")
local L = btn(modFn("Late", "function() end"), PANEL)
L.title = "Almanac"
PANEL.late = L
CLOCK = CLOCK + 60000
Events.EveryOneMinute.fire()
list, st = boxes(hud)
ok(#list == 1 and st[list[1]].name == "Almanac", "late: there within a minute")
ok(#LOGGED == 0, "nothing logged")

-- G
hud = fresh({ "ZeD_UI", "Mini" })
ISMiniMap.ToggleMiniMap = modFn("Mini", "function() end")
start()
ok(#boxes(hud) == 0, "G: a mod's step in the game's mini-map: no box")
hud = fresh({ "ZeD_UI", "Mini" })
MINI = 0
ISMiniMap.InitPlayer = modFn("Mini", "function() end")
ISMiniMap.ToggleMiniMap = modFn("Mini", "function(pn) MINI = MINI + 1 + pn end")
getPlayerMiniMap = function() return nil end
start()
list, st = boxes(hud)
ok(#list == 1 and st[list[1]].icon == "minimap" and st[list[1]].name == "IGUI_ToggleMinimap", "G: a mod's own mini-map: a box", #list)
press(hud, list[1])
ok(MINI == 1, "G: pressed, its mini-map opens and closes", MINI)

-- the belt draws a box's picture with no item
local SRC = slurp(ROOT .. "ZeD_Belt.lua")
ok(SRC:find("o.tex, o.icon = st.tex, st.icon", 1, true) and SRC:find("elseif o.tex then", 1, true), "the belt draws a box's own picture")

print = realPrint
print("side_buttons_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
