-- ZeDUI/tools/qa/annlikki_highlights_sim.lua  (1.1, Dec 10 2026)
-- Support for AnnLikki's Highlight Dead Animals (3794631052) and Highlight Interactibles (3794630177)
-- (ModSupport/AnnLikkiHighlights.lua; a player's ask, the director's go for 1.1). With no game running:
--   STAND-IN  the two mods' own files (read from the Workshop copy; LUA path override: ANNLIKKI_WS) load on a fake
--             game with ZeD's support file; their own icon is worked through the stand-in column:
--               * both read off, then each turns on and off by itself (the mod's own toggle: its first scan runs),
--                 the other untouched
--               * the game's prerender and ZeD's column hook never see the stand-in; the real column still reaches
--                 both, and the mods' own icon on it still works (and its hover text shows, through the stand-in)
--               * the pointer, the button, getTexture and ISToolTip are the game's again after every call, an error
--                 in the chain included (and that error is logged, not thrown)
--               * a mod on whose icon never answers has no switch (logged once); neither mod on: nothing registered
--   FORAGE    the Foraging tab's Highlights rows (the real code, cut from ForagingTab.lua): head and rows only when
--             a switch shows, the tick box and words, the help line, a click in a row turns it over (not outside
--             the body); the World window's controller stops for them (A turns one over)
--   WHEEL     the World wheel's Search ring gets the add-ons' "search" slices after its three
-- Run from the repo root:  lua51 ZeDUI/tools/qa/annlikki_highlights_sim.lua
-- It prints FAIL lines and a last line "annlikki_highlights_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]annlikki_highlights_sim%.lua$", "")
local CLIENT = ROOT .. "42/media/lua/client/ZeD/"
local WS = os.getenv("ANNLIKKI_WS") or "C:/steamcmd/steamapps/workshop/content/108600/"
local ACH_FILE = WS .. "3794631052/mods/HighlightDeadAnimals/42.20/media/lua/client/AnimalCorpseHighlightMain.lua"
local PI_FILE = WS .. "3794630177/mods/HighlightInreractibles/42.20/media/lua/client/PickupableIndicatorMain.lua"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(s) print("-- " .. s) end

local function readFile(p)
    local f = io.open(p, "rb")
    if not f then return nil end
    local s = f:read("*a")
    f:close()
    return (string.gsub(s, "\r\n", "\n"))
end
local function run(src, name)
    local chunk, err = loadstring(src, "=" .. name)
    if not chunk then return false, err end
    return pcall(chunk)
end

-- ============================================================================
-- THE FAKE GAME (built fresh for each scenario)
-- ============================================================================
local W   -- the world's record of one scenario
local ORIG = {}

local function freshGame(modIds)
    W = { gridCalls = 0, vanillaStandIn = 0, vanillaReal = 0, zedHookStandIn = 0, tipsAdded = 0, tipDesc = nil,
          switches = {}, slices = {}, logs = {}, ev = {}, mouseX = 0, mouseY = 0, down = false }
    local ev = W.ev
    local function evt(name)
        ev[name] = ev[name] or {}
        return { Add = function(f) ev[name][#ev[name] + 1] = f end, Remove = function() end }
    end
    Events = setmetatable({}, { __index = function(t, k) local e = evt(k); rawset(t, k, e); return e end })
    require = function() end
    getActivatedMods = function()
        return { size = function() return #modIds end, get = function(_, i) return modIds[i + 1] end }
    end
    getTimestampMs = function() return W.now or 1000 end
    getText = function(k) return "T:" .. tostring(k) end
    instanceof = function() return false end
    local player = { getX = function() return 100.5 end, getY = function() return 200.5 end, getZ = function() return 0 end,
                     getPlayerNum = function() return 0 end }
    getPlayer = function() return player end
    getCell = function() return { getGridSquare = function() W.gridCalls = W.gridCalls + 1; return nil end } end
    -- the game's pointer, button and pictures (kept, to check they come back)
    getMouseX = function() return W.mouseX end
    getMouseY = function() return W.mouseY end
    isMouseButtonDown = function(b) return W.down and b == 0 end
    getTexture = function(path) return { texPath = path } end
    ISToolTip = { }
    ISToolTip.__index = ISToolTip
    function ISToolTip:new() return setmetatable({ visible = false }, ISToolTip) end
    function ISToolTip:initialise() end
    function ISToolTip:addToUIManager() W.tipsAdded = W.tipsAdded + 1; W.tipDesc = self.description end
    function ISToolTip:setVisible(v) self.visible = v end
    function ISToolTip:getIsVisible() return self.visible end
    function ISToolTip:render() end
    function ISToolTip:setX() end
    function ISToolTip:setY() end
    function ISToolTip:removeFromUIManager() end
    ORIG.getMouseX, ORIG.getMouseY, ORIG.isMouseButtonDown, ORIG.getTexture, ORIG.ISToolTip =
        getMouseX, getMouseY, isMouseButtonDown, getTexture, ISToolTip
    ISUIElement = { new = function() return {} end }
    GroundCoverItems = {}
    getPlayerData = function() return nil end
    -- the column's class: the game's prerender, then ZeD's column hook over it (as Overrides/Belt.lua puts it at
    -- OnGameBoot, before the support file's guard)
    ISEquippedItem = {}
    ISEquippedItem.prerender = function(self)
        if rawget(self, "_zedHLStandIn") then W.vanillaStandIn = W.vanillaStandIn + 1 else W.vanillaReal = W.vanillaReal + 1 end
    end
    local vanillaPre = ISEquippedItem.prerender
    ISEquippedItem.prerender = function(self)
        if rawget(self, "_zedHLStandIn") then W.zedHookStandIn = W.zedHookStandIn + 1; error("ZeD's column hook got the stand-in") end
        return vanillaPre(self)
    end
    ZeD = {
        tr = function(k) return "Z:" .. tostring(k) end,
        logOnce = function(key, msg) if not W.logs[key] then W.logs[key] = tostring(msg) end end,
        ForagingTab = { addSwitch = function(id, def) W.switches[#W.switches + 1] = def; def.id = id; return true end },
        DpadWheels = { addSlice = function(wheel, id, def) W.slices[#W.slices + 1] = { wheel = wheel, def = def }; def.id = id; return true end },
    }
end

local function fire(name) for _, f in ipairs(W.ev[name] or {}) do f() end end

local function globalsBack()
    return getMouseX == ORIG.getMouseX and getMouseY == ORIG.getMouseY and isMouseButtonDown == ORIG.isMouseButtonDown
        and getTexture == ORIG.getTexture and ISToolTip == ORIG.ISToolTip
end

local ACH_SRC, PI_SRC = readFile(ACH_FILE), readFile(PI_FILE)
local SUPPORT_SRC = readFile(CLIENT .. "ModSupport/AnnLikkiHighlights.lua")
check("the support file is there", SUPPORT_SRC ~= nil)

-- one scenario: the mods' files (those named), ZeD's support file, then OnGameBoot and OnGameStart
local function boot(modIds, files)
    freshGame(modIds)
    for _, f in ipairs(files) do
        local ok, err = run(f.src, f.name)
        check("the mod's file loads: " .. f.name, ok, err)
    end
    local ok, err = run(SUPPORT_SRC or "", "AnnLikkiHighlights.lua")
    check("the support file loads", ok, err)
    fire("OnGameBoot")
    fire("OnGameStart")
    return ZeD.ModSupport and ZeD.ModSupport.AnnLikkiHighlights
end

-- ============================================================================
section("STAND-IN: both mods on, their own files")
-- ============================================================================
if not (ACH_SRC and PI_SRC) then
    print("NOTE the Workshop copies of the two mods are not here (" .. WS .. "); set ANNLIKKI_WS to their folder")
    check("the two mods' files are readable", false, WS)
else
    local files = { { src = ACH_SRC, name = "AnimalCorpseHighlightMain.lua" }, { src = PI_SRC, name = "PickupableIndicatorMain.lua" } }
    local HL = boot({ "\\ZeD-UI", "\\HighlightDeadAnimals", "\\HighlightInteractibles" }, files)
    check("the support's table is there", HL ~= nil)
    check("two Foraging switches, two Search slices", #W.switches == 2 and #W.slices == 2, #W.switches .. "/" .. #W.slices)
    check("the slices go on the Search ring", W.slices[1] and W.slices[1].wheel == "search" and W.slices[2].wheel == "search")
    check("Dead animals first", W.switches[1] and W.switches[1].id == "zed.hl.deadAnimals")

    local sDead, sPick = W.switches[1], W.switches[2]
    check("both available", HL.available("deadAnimals") and HL.available("interactibles"))
    check("both off when the game starts (as the mods are)", not HL.isOn("deadAnimals") and not HL.isOn("interactibles"))
    check("the switch reads off", sDead.on() == false and sPick.on() == false)
    check("the switches show", sDead.visible() and sPick.visible())
    check("labels and help are ZeD's words", sDead.label() == "Z:UI_ZeD_HL_DeadAnimals" and sPick.help() == "Z:UI_ZeD_HL_HelpInteractibles")
    check("globals back after a read", globalsBack())
    check("the game's prerender never saw the stand-in", W.vanillaStandIn == 0 and W.zedHookStandIn == 0,
          W.vanillaStandIn .. "/" .. W.zedHookStandIn)

    -- Dead animals on: the mod's own toggle runs its first scan (radius 15: 31 x 31 squares)
    local g0 = W.gridCalls
    sDead.toggle()
    check("Dead animals on", HL.isOn("deadAnimals"))
    check("its own first scan ran (961 squares)", W.gridCalls - g0 == 961, W.gridCalls - g0)
    check("Interactibles untouched", not HL.isOn("interactibles"))
    check("globals back after a press", globalsBack())
    check("no hover text added during the calls", W.tipsAdded == 0, W.tipsAdded)
    check("still never the game's prerender", W.vanillaStandIn == 0 and W.zedHookStandIn == 0)

    -- its walking scan runs now (the mod's OnPlayerUpdate, every third square moved): proof it is really on
    local g1 = W.gridCalls
    local px = 100
    local player = getPlayer()
    for i = 1, 3 do px = px + 1; player.getX = function() return px end; fire("OnPlayerUpdate") end
    check("the mod scans as you walk (it is on)", W.gridCalls - g1 >= 961, W.gridCalls - g1)

    -- Interactibles on through the wheel's slice (radius 10: 21 x 21)
    local slPick = W.slices[2].def
    check("the slice shows", slPick.visible())
    local e = slPick.entry()
    check("the slice's words and state", e.name == "Z:UI_ZeD_HL_WheelInteractibles" and e.detail == "Z:UI_ZeD_HL_Off" and e.icon == "r_pick_up")
    local g2 = W.gridCalls
    e.run()
    check("Interactibles on (the wheel)", HL.isOn("interactibles"))
    check("its first scan ran (441 squares)", W.gridCalls - g2 >= 441, W.gridCalls - g2)
    check("the slice now reads On", slPick.entry().detail == "Z:UI_ZeD_HL_On")
    check("Dead animals still on", HL.isOn("deadAnimals"))

    -- both off again
    sDead.toggle()
    check("Dead animals off", not HL.isOn("deadAnimals"))
    sPick.toggle()
    check("Interactibles off", not HL.isOn("interactibles"))
    check("a third press turns it on again (the press latch was let go)", (function() sPick.toggle(); return HL.isOn("interactibles") end)())
    check("globals back", globalsBack())

    -- the read is kept a second (one call a second while the tab shows), then read again
    W.now = 5000
    HL.read(true)
    local before = W.vanillaReal
    local calls = 0
    local pre = ISEquippedItem.prerender
    ISEquippedItem.prerender = function(self, ...) calls = calls + 1; return pre(self, ...) end
    for i = 1, 30 do HL.isOn("deadAnimals") end
    check("kept: no call within the second", calls == 0, calls)
    W.now = 6100
    HL.isOn("deadAnimals")
    check("read again after the second", calls == 1, calls)
    ISEquippedItem.prerender = pre

    -- the real column (a server, -debug): the game's prerender runs; the mods' own icon works as before
    local realBtn = { getHeight = function() return 32 end, getWidth = function() return 40 end,
                      getAbsoluteX = function() return 10 end, getAbsoluteY = function() return 300 end,
                      getX = function() return 0 end, getY = function() return 280 end }
    local drawn = {}
    local real = { searchBtn = realBtn, drawTextureScaled = function(self, tex, x) drawn[#drawn + 1] = { tex = tex, x = x } end }
    W.mouseX, W.mouseY, W.down = 11, 301, false   -- the pointer on the real Forage button
    ISEquippedItem.prerender(real)
    check("the real column reaches the game's prerender", W.vanillaReal == before + 1, W.vanillaReal - before)
    check("the mods draw their icons on the real column", #drawn == 2, #drawn)
    local piX = nil
    for _, d in ipairs(drawn) do
        if type(d.tex) == "table" and tostring(d.tex.texPath):find("pi_icon_on", 1, true) then piX = d.x end
    end
    check("with the game's own pictures (Interactibles on)", piX ~= nil)
    if piX then
        W.mouseX, W.mouseY = 10 + piX + 1, 301   -- on its icon: its hover text, through the stand-in, shows
        ISEquippedItem.prerender(real)
        check("its hover text shows with its own words", W.tipsAdded >= 1 and W.tipDesc == "T:UI_PI_Toggle_Tooltip", tostring(W.tipDesc))
        W.down = true
        ISEquippedItem.prerender(real)   -- its own press
        W.down = false
        W.mouseX = 500
        ISEquippedItem.prerender(real)
        check("its own icon still turns it over (off)", not HL.read(true).interactibles.on)
    end
    W.mouseX, W.mouseY = 0, 0

    -- an error in the chain (another mod's wrap over the mods): logged, globals back, no switch
    local good = ISEquippedItem.prerender
    ISEquippedItem.prerender = function(self) if rawget(self, "_zedHLStandIn") then error("boom") end; return good(self) end
    local okR = pcall(HL.read, true)
    check("an error in the chain is not thrown", okR)
    check("globals back after an error", globalsBack())
    check("the error is logged", W.logs["AnnLikki highlights call"] ~= nil)
    check("no switch while it fails", not sDead.visible() and not sPick.visible())
    check("a toggle then does nothing, quietly", pcall(sDead.toggle))
    ISEquippedItem.prerender = good
    W.now = 9000
    check("back when the chain answers again", sDead.visible())
end

-- ============================================================================
section("STAND-IN: one mod on; a mod whose icon never answers; neither on")
-- ============================================================================
if ACH_SRC then
    local HL = boot({ "\\HighlightDeadAnimals" }, { { src = ACH_SRC, name = "AnimalCorpseHighlightMain.lua" } })
    check("only Dead animals registered", #W.switches == 1 and W.switches[1].id == "zed.hl.deadAnimals")
    W.switches[1].toggle()
    check("and it works alone", HL.isOn("deadAnimals"))
end
do
    -- the mod is on, its game start has run, but its wrap is not there (an update changed it)
    local HL = boot({ "\\HighlightInteractibles" }, {})
    _G.PickupableIndicator_loaded = true
    check("registered (the mod is on)", #W.switches == 1)
    check("no switch: its icon does not answer", not W.switches[1].visible())
    check("logged once", W.logs["AnnLikki highlights interactibles"] ~= nil)
    check("a toggle does nothing", HL.toggle("interactibles") == false)
    _G.PickupableIndicator_loaded = nil
end
do
    local HL = boot({ "\\ZeD-UI", "\\SomethingElse" }, {})
    check("neither mod on: the file returns at once", HL == nil and #W.switches == 0 and #W.slices == 0)
    check("and the column is left alone", ISEquippedItem._zedHLGuard == nil)
end

-- ============================================================================
section("FORAGE: the Highlights rows (ForagingTab.lua, cut)")
-- ============================================================================
local function cutBetween(src, open, close)
    local a = src:find(open, 1, true)
    if not a then return nil end
    local e = src:find(close, a, true)
    if not e then return nil end
    return src:sub(a, e - 1)
end
local function cutFn(src, open)
    local a = src:find(open, 1, true)
    if not a then return nil end
    local e = src:find("\nend\n", a, true)
    if not e then return nil end
    return src:sub(a, e + 4)
end

local FT_SRC = readFile(CLIENT .. "ForagingTab.lua") or ""
local WW_SRC = readFile(CLIENT .. "ZeD_WorldWindow.lua") or ""
local DW_SRC = readFile(CLIENT .. "ZeD_DpadWheels.lua") or ""
local API_SRC = readFile(CLIENT .. "ZeD_AddonAPI.lua") or ""

ZeD = { ForagingTab = {} }
local okApi, errApi = run(API_SRC, "ZeD_AddonAPI.lua")
check("ZeD_AddonAPI.lua loads", okApi, errApi)
local logged = {}
ZeD.logOnce = function(k, m) logged[k] = m end
local words = { UI_ZeD_Forage_Highlights = "Highlights", UI_ZeD_Forage_SwitchOn = "Turn on", UI_ZeD_Forage_SwitchOff = "Turn off" }
ZeD.tr = function(k) return words[k] or k end
local drawnText, boxes, heads, helps, marks = {}, {}, {}, {}, {}
local mouse = { x = -1, y = -1 }
ZeD.T = { px = function(n) return n end, checkboxSz = 12, fontF2 = "F2", text = { r = 1, g = 1, b = 1 }, textOnFocus = { r = 0, g = 0, b = 0 } }
ZeD.TM = { getFontHeight = function() return 10 end, MeasureStringX = function(_, f, s) return #s * 6 end }
ZeD.Atoms = {
    mouseIn = function(panel, x, y, w, h) return mouse.x >= x and mouse.x < x + w and mouse.y >= y and mouse.y < y + h end,
    drawCheckbox = function(panel, x, y, on, hov, dis) boxes[#boxes + 1] = { x = x, y = y, on = on, hov = hov } end,
    truncateText = function(s, f, room) if #s * 6 > room then return s:sub(1, math.max(1, math.floor(room / 6) - 3)) .. "..." end; return s end,
}
ZeD.Help = { set = function(p, s) helps[#helps + 1] = s end }
local focusId = nil
local prefix = table.concat({
    "local SUB_HEADER_H, SWITCH_ROW_H, GRID_PAD_X = 15, 20, 12\n",
    "local function drawSubHeader(panel, x, y, w, text) HEADS[#HEADS + 1] = text; return 15 end\n",
    "local function _gpFocusMatches(win, fn) local el = FOCUS(); if not el then return false end; return fn(el) end\n",
    "local function _paintGpCue(panel, x, y, w, h) MARKS[#MARKS + 1] = { x = x, y = y }; return true end\n",
})
HEADS, MARKS = heads, marks
FOCUS = function() if focusId then return { forageSwitch = focusId } end; return nil end
local swBlock = cutBetween(FT_SRC, "ZeD.ForagingTab._switches = ZeD.API.registry()", "-- ============================================================================\n-- DRAW: RECENT FINDS")
local clickFn = cutFn(FT_SRC, "function ZeD.ForagingTab.onClick(win, x, y)")
check("the switches' block is in ForagingTab.lua", swBlock ~= nil)
check("the tab's click is there", clickFn ~= nil)
local expose = "\nFT_DRAW, FT_SHOWN, FT_HEIGHT = drawSwitches, shownSwitches, switchesHeight\n"
local okFT, errFT = run(prefix .. (swBlock or "") .. expose .. (clickFn or ""), "ForagingTab.lua (cut)")
check("the cut runs", okFT, errFT)
local FT = ZeD.ForagingTab
local panel = { drawText = function(self, s, x, y) drawnText[#drawnText + 1] = { s = s, x = x, y = y } end }
local win = { _playerObj = {} }

if okFT then
    local list, n = FT_SHOWN(win._playerObj)
    check("none registered: none shown, no height", n == 0 and FT_HEIGHT(n) == 0)
    check("none: no head, no rows", FT_DRAW(panel, win, 0, 100, 300, list, n) == 0 and #heads == 0 and #boxes == 0)

    local state = { a = false, b = true }
    local showB = true
    local toggles = {}
    FT.addSwitch("a", { order = 20, label = function() return "Dead animals" end, on = function() return state.a end,
        toggle = function(p) toggles[#toggles + 1] = "a"; state.a = not state.a end, help = function() return "help a" end })
    FT.addSwitch("b", { order = 10, visible = function() return showB end, label = function() return "Things to pick up" end,
        on = function() return state.b end, toggle = function() toggles[#toggles + 1] = "b"; state.b = not state.b end })
    FT.addSwitch("bad", { order = 30, visible = function() error("nope") end, label = function() return "bad" end })
    list, n = FT_SHOWN(win._playerObj)
    check("two shown (a visible() that throws leaves its row out)", n == 2, n)
    check("in order: b (10) then a (20)", list[1].def.id == "b" and list[2].def.id == "a")
    check("the throw was logged", logged["add-on forage switch bad visible"] ~= nil)
    check("height: the head and two rows", FT_HEIGHT(n) == 15 + 3 + 40, FT_HEIGHT(n))   -- (3: the first box stands clear of the head's line, punch 351)

    mouse.x, mouse.y = 50, 100 + 15 + 3 + 20 + 5   -- on the second row (a)
    local h = FT_DRAW(panel, win, 0, 100, 300, list, n)
    check("drawn height matches", h == 58, h)
    check("the head says Highlights", heads[1] == "Highlights")
    check("two tick boxes, b on and a off", #boxes == 2 and boxes[1].on == true and boxes[2].on == false)
    check("tick boxes at the grid's inset, in the rows", boxes[1].x == 12 and boxes[1].y == 118 + 4 and boxes[2].y == 138 + 4)
    check("the pointed row is hovered", boxes[2].hov == true and boxes[1].hov == false)
    check("the words after the box", drawnText[1] and drawnText[1].s == "Things to pick up" and drawnText[1].x == 12 + 12 + 6)
    check("the help line of the pointed row", helps[#helps] == "help a")
    local z = win._forageSwitchZones
    check("a zone per row", z and #z == 2 and z[1].id == "b" and z[2].id == "a" and z[2].y == 138 and z[2].h == 20)

    -- the click: in the body only
    win._forageBodyTop, win._forageBodyBottom = 100, 400
    check("a click on row a turns a over", FT.onClick(win, 50, 143) == true and state.a == true and toggles[#toggles] == "a")
    win._forageBodyTop = 150
    local nT = #toggles
    check("not under the header (outside the body)", FT.onClick(win, 50, 120) == false and #toggles == nT)
    win._forageBodyTop = 100

    -- the controller's mark on the focused row
    focusId = "a"
    marks = {}; MARKS = marks
    boxes = {}
    drawnText = {}
    mouse.x, mouse.y = -1, -1
    list, n = FT_SHOWN(win._playerObj)
    FT_DRAW(panel, win, 0, 100, 300, list, n)
    check("the mark on the focused row only", #marks == 1 and marks[1].y == 139, #marks)
    check("its help shows while focused", helps[#helps] == "help a")
    focusId = nil

    -- a hidden switch leaves no row and no zone
    showB = false
    list, n = FT_SHOWN(win._playerObj)
    FT_DRAW(panel, win, 0, 100, 300, list, n)
    check("b hidden: one row, one zone", n == 1 and #win._forageSwitchZones == 1 and win._forageSwitchZones[1].id == "a")
    showB = true
    list, n = FT_SHOWN(win._playerObj)
    FT_DRAW(panel, win, 0, 100, 300, list, n)

    -- the same id again replaces it in place
    FT.addSwitch("a", { order = 20, label = function() return "Again" end, on = function() return false end, toggle = function() end })
    list, n = FT_SHOWN(win._playerObj)
    check("the same id again: still two", n == 2 and list[2].label == "Again")
    check("toggleSwitch with an unknown id: false", FT.toggleSwitch(win, "nope") == false)

    -- the World window's controller stops (ZeD_WorldWindow.lua, _buildForageFocusables, cut)
    local fb = cutFn(WW_SRC, "local function _buildForageFocusables(win)")
    check("the World window's forage stops are there", fb ~= nil)
    ISSearchManager = { getManager = function() return { isSearchMode = false } end }
    local okW, errW = run((fb or "") .. "\nFT_STOPS = _buildForageFocusables\n", "ZeD_WorldWindow.lua (cut)")
    check("the stops' cut runs", okW, errW)
    if okW then
        FT.addSwitch("a", { order = 20, label = function() return "Dead animals" end, on = function() return state.a end,
            toggle = function() toggles[#toggles + 1] = "a"; state.a = not state.a end })
        list, n = FT_SHOWN(win._playerObj)
        FT_DRAW(panel, win, 0, 100, 300, list, n)
        local els = FT_STOPS(win)
        local sw = {}
        for _, el in ipairs(els) do if el.forageSwitch then sw[#sw + 1] = el end end
        check("a stop per switch row", #sw == 2 and sw[1].id == "forage:switch:b" and sw[2].id == "forage:switch:a")
        check("at the rows' places", sw[2] and sw[2].y == 138 and sw[2].h == 20 and sw[2].w == 300)
        check("A's prompt says what it does", sw[1] and sw[1].promptA == "Turn off" and sw[2].promptA == (state.a and "Turn off" or "Turn on"))
        local was = state.a
        if sw[2] then sw[2].onActivate(win, sw[2]) end
        check("A turns it over", state.a ~= was)
    end
end

-- ============================================================================
section("WHEEL: the Search ring's add-on slices (ZeD_DpadWheels.lua, cut)")
-- ============================================================================
do
    local addS = cutFn(DW_SRC, "function D.addSlice(wheel, id, def)")
    local addonS = cutFn(DW_SRC, "function D.addonSlices(wheel, ring, p, pn)")
    local search = cutFn(DW_SRC, "function Wd.search(p, pn)")
    check("the wheel's pieces are there", addS and addonS and search)
    local pre = "local D = { _slices = {} }\nlocal Wd = {}\nlocal H = {}\nlocal function safe(fn, ...) local ok, v = pcall(fn, ...); if ok then return v end end\n"
        .. "local function tr(k) return k end\n"
    getText = function(k) return k end
    ISSearchManager = { getManager = function() return { isSearchMode = false, closeIcons = {} } end }
    local okD, errD = run(pre .. (addS or "") .. (addonS or "") .. (search or "") .. "\nDW_D, DW_Wd = D, Wd\n", "ZeD_DpadWheels.lua (cut)")
    check("the cut runs", okD, errD)
    if okD then
        local ring = DW_Wd.search({}, 0)
        check("no add-ons: the game's three", #ring == 3, #ring)
        DW_D.addSlice("search", "x", { entry = function() return { name = "Highlight dead animals", icon = "skull", run = function() end } end })
        DW_D.addSlice("search", "y", { visible = function() return false end, entry = function() return { name = "hidden" } end })
        ring = DW_Wd.search({}, 0)
        check("one add-on slice after the three (a hidden one left out)", #ring == 4 and ring[4].name == "Highlight dead animals", #ring)
        check("the three keep their places", ring[1].icon == "eye" and ring[3].icon == "box_up")
    end
end

print(string.format("annlikki_highlights_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
