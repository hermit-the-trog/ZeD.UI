-- ZeDUI/tools/qa/menu_items_sim.lua  (1.2 bridge, Dec 10 2026)
-- What other mods add to the game's main menu, offered from ZeD's desk (ZeD_MenuItems.lua). The real file runs here
-- over a stand-in main screen with small stand-in mods written for this check; no game running:
--   NONE      no such mod: ZeD's menus and pause window as they were
--   LABEL     a mod's item in the menu column: a row in the desk's Settings menu, pressing the mod's own
--   BUTTON    a mod's button on the screen; the game's own and ZeD's never; a mod ZeD supports never
--   PANEL     a mod's panel under the desk: brought in front (check mark), put away again; a full-screen one left alone
--   MODS      a mod that works on the game's Mods screen: the row opens the game's, every part of it passes ZeD's
--             redirect until the menu is back
--   PAUSE     the pause window's extra buttons: labels, buttons with a controller only, no word said twice
--   OVER      a mod's window over the desk takes the pointer; nothing else does
--   ERRORS    a mod's error: logged, its row gone, ZeD's rows as they were
--   GAMECALL  42.23: a label on the game's own handler is run by the game
-- Run from the repo root:  lua51 ZeDUI/tools/qa/menu_items_sim.lua
-- It prints FAIL lines and a last line "menu_items_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]menu_items_sim%.lua$", "")
local FILE = ROOT .. "42/media/lua/client/ZeD/ZeD_MenuItems.lua"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(s) print("-- " .. s) end

-- ---------------------------------------------------------------------------
-- the stand-in game
-- ---------------------------------------------------------------------------
require = function() end
local WORDS = { UI_mainscreen_mods = "MODS" }
getText = function(k) return WORDS[k] or k end
local clock = 1000
getTimestampMs = function() return clock end
local mouse = { x = 0, y = 0 }
getMouseX = function() return mouse.x end
getMouseY = function() return mouse.y end
getCore = function() return { getScreenWidth = function() return 1920 end, getScreenHeight = function() return 1080 end } end
local uiList = {}
UIManager = { getUI = function() return { size = function() return #uiList end, get = function(_, i) return uiList[i + 1] end } end }

local Base = {}
Base.__index = Base
function Base:isVisible() return self._vis ~= false end
function Base:setVisible(v) self._vis = v end
function Base:getChildren() return self.children end
function Base:addChild(e) e.parent = self; table.insert(self.childrenInOrder, e); self.children[e] = e end
function Base:removeChild(e)
    for i, c in ipairs(self.childrenInOrder) do if c == e then table.remove(self.childrenInOrder, i); break end end
    self.children[e] = nil
end
function Base:isMouseOver() return mouse.x >= self.x and mouse.x < self.x + self.width and mouse.y >= self.y and mouse.y < self.y + self.height end
local function new(x, y, w, h, t)
    t = t or {}
    t.x, t.y, t.width, t.height = x, y, w, h
    t.children, t.childrenInOrder = {}, {}
    return setmetatable(t, Base)
end
-- a window of its own, as the engine lists it
local function java(e) return { isVisible = function() return e:isVisible() end, isPointOver = function() return e:isMouseOver() end, getTable = function() return e end } end

ISLabel = {}
local owner = {}      -- [function] = the mod whose file it is in
local modA = { id = "ModA", name = "Mod A" }
local modB = { id = "ModB", name = "Mod <RGB:1,0,0> B" }
local modS = { id = "Supported", name = "Supported" }

local logged, gameCalls, views = {}, {}, {}
local needGC, safeOn, guard = false, false, false
local m, root, MM, MI
local game = {}       -- the game's own functions

local function label(name, internal, fn) return new(0, 0, 100, 20, { name = name, internal = internal, onMouseDown = fn }) end
local function button(title, fn, extra)
    local b = new(0, 0, 80, 25, extra)
    b.title, b.onclick, b.enable = title, fn, true
    b.forceClick = function(self) if self:isVisible() then self.onclick(self.target, self) end end
    return b
end

local function fresh(inGame)
    owner, logged, gameCalls, views, uiList = {}, {}, {}, {}, {}
    needGC, safeOn, guard = false, false, false
    mouse.x, mouse.y = 0, 0
    clock = clock + 10000
    game.menu = function(item) game.last = item end
    ZeD = { Safe = { on = function() return safeOn end },
            btnCase = function(s) return s:sub(1, 1):upper() .. s:sub(2):lower() end,
            logOnce = function(k, e) logged[#logged + 1] = k .. ": " .. tostring(e) end,
            StepAside = { SUPPORTED = { Supported = true }, mods = function() return {} end, ownerOfFn = function(f) return owner[f] end },
            GameCall = { needed = function() return needGC end, call = function(t, f, a) gameCalls[#gameCalls + 1] = { t, f, a } end },
    }
    local p0 = 0
    ZeD.MainMenu = {
        ctx = { open = "settings" },
        gamepad = function() return MM.padOn == true end,
        menuItems = function(key)
            if key == "settings" then return { { text = "Options" }, { text = "Mods (3)" } } end
            if key == "file" then return { { text = "Continue" } } end
            return {}
        end,
        toVanilla = function() m.bottomPanel:setVisible(false) end,
        leaveGuard = function(go) if guard then MM.held = go; return true end return false end,
        redirectPass = nil,
    }
    MM = ZeD.MainMenu
    m = new(0, 0, 1920, 1080)
    m.inGame = inGame or false
    m.delay = 0
    m.javaObject = { isVisible = function() return true end, isPointOver = function() return true end, getTable = function() return m end }
    MainScreen = { instance = m }
    m.bottomPanel = new(100, 300, 400, 400)
    m:addChild(m.bottomPanel)
    for _, k in ipairs({ "OPTIONS", "MODS", "EXIT" }) do m.bottomPanel:addChild(label(k, k, game.menu)) end
    m.bottomPanel:addChild(label("Press", nil, nil))   -- the game's controller words: nothing to press
    m.termsOfService = button("TERMS", function() end)
    m:addChild(m.termsOfService)
    m.modSelect = new(0, 0, 1920, 1080)
    m.modSelect._vis = false
    m.modSelect.model = { reloadMods = function() views[#views + 1] = "reload" end }
    m:addChild(m.modSelect)
    -- ZeD's desk, and the redirect ZeD puts on the game's Mods screen
    root = new(0, 0, 1920, 1080)
    m:addChild(root)
    if inGame then MM.pause = new(700, 300, 500, 400, { ctx = {} }) else MM.root = root end
    local orig = m.modSelect.setVisible
    m.modSelect.setVisible = function(self, v)
        if v and MM.root and not (MM.redirectPass and MM.redirectPass(self)) then orig(self, false); views[#views + 1] = "zed mods"; return end
        if v then views[#views + 1] = "game mods" end
        orig(self, v)
    end
    ModSelector = { instance = m.modSelect, showNagPanel = function() end, prerender = function() end,
                    ModListPanel = { updateView = function() end }, Model = { filterMods = function() end } }
    ModInfoPanel, ModListPresets, DebugScenarios, JoypadState = nil, nil, nil, nil
    uiList = { m.javaObject }
    ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
    local f, err = loadfile(FILE)
    check("the file parses", f ~= nil, err)
    local ok, e = pcall(f)
    check("the file loads", ok, e)
    MI = ZeD.MenuItems
    uiList[1] = m.javaObject
end
local function texts(t)
    local out = {}
    for _, it in ipairs(t) do out[#out + 1] = type(it) == "table" and tostring(it.text) or tostring(it) end
    return table.concat(out, "|")
end
local function later() clock = clock + 1000 end
local function settings() later(); return MM.menuItems("settings") end
local function row(name) for _, r in ipairs(settings()) do if type(r) == "table" and r.text == name then return r end end end
local PLAIN = "Options|Mods (3)"

-- ============================================================================
section("NONE")
-- ============================================================================
fresh()
check("the Settings menu is ZeD's own", texts(settings()) == PLAIN, texts(settings()))
check("the File menu too", texts(MM.menuItems("file")) == "Continue")
check("no pause buttons at the main menu", #MM.modPauseItems({}) == 0)
check("nothing over the desk", MM.modOver() == false)
check("no mod on the Mods screen", #MI.modsMods() == 0)
m.modSelect:setVisible(true)
check("the Mods screen is ZeD's", views[1] == "zed mods")

-- ============================================================================
section("LABEL")
-- ============================================================================
fresh()
local pressed = {}
local item = label("LOAD MANUAL SAVE", "A_LOAD", function(self, x, y) pressed[#pressed + 1] = { self, x, y } end)
m.bottomPanel:addChild(item)
check("a row at the foot of Settings", texts(settings()) == PLAIN .. "|-|Load manual save", texts(settings()))
check("no other menu has it", texts(MM.menuItems("file")) == "Continue")
MM.ctx.open = "settings"
row("Load manual save").fn()
check("picking it presses the mod's own", #pressed == 1 and pressed[1][1] == item and pressed[1][2] == 0 and pressed[1][3] == 0)
check("and shuts the pull-down", MM.ctx.open == nil)
item:setVisible(false)
check("hidden by its mod: no row", texts(settings()) == PLAIN)
item:setVisible(true)
m.pzoptMenuOption = item
check("PZ Optimization's item: its own support has it", texts(settings()) == PLAIN)
m.pzoptMenuOption = nil
safeOn = true
check("safe mode: nothing", texts(settings()) == PLAIN)
safeOn = false
MM.respawn = {}
check("the desk after a death: nothing", texts(settings()) == PLAIN)
MM.respawn = nil
for i = 1, 12 do m.bottomPanel:addChild(label("ITEM " .. i, "X" .. i, function() end)) end
check("eight rows at most", #settings() == 2 + 1 + 8, #settings())
-- the reading holds half a second
fresh()
settings()
m.bottomPanel:addChild(label("LATE", "LATE", function() end))
check("not read again within half a second", texts(MM.menuItems("settings")) == PLAIN)
check("read again after it", row("Late") ~= nil)
-- loaded again (a Lua reload): one row, not two
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
assert(loadfile(FILE))()
check("loaded twice: one row", texts(settings()) == PLAIN .. "|-|Late", texts(settings()))

-- ============================================================================
section("BUTTON")
-- ============================================================================
fresh()
local hits = 0
local click = function() hits = hits + 1 end
owner[click] = modA
local b = button("Mod Updates", click)
m:addChild(b)
check("a mod's button: a row", row("Mod updates") ~= nil, texts(settings()))
row("Mod updates").fn()
check("pressed", hits == 1)
check("the game's own button never", row("Terms") == nil)
local plainClick = function() end
m:addChild(button("From the game", plainClick))
check("a button no mod wrote: no row", row("From the game") == nil)
local sup = function() end
owner[sup] = modS
m:addChild(button("Supported thing", sup))
check("a mod ZeD supports: no row", row("Supported thing") == nil)
b.title = ""
b.tooltip = "Check <LINE> updates"
check("no title: its tooltip", row("Check updates") ~= nil, texts(settings()))
b.tooltip = nil
check("nor that: the mod's name", row("Mod A") ~= nil, texts(settings()))

-- ============================================================================
section("PANEL")
-- ============================================================================
fresh()
m:removeChild(root)
local paint = function() end
owner[paint] = modB
local panel = new(1400, 800, 400, 200, { prerender = paint })
m:addChild(panel)
m:addChild(root)
local r = row("Mod B")
check("a panel under the desk: a row with the mod's name", r ~= nil, texts(settings()))
check("no check mark yet", r and not r.check)
r.fn()
check("in front of the desk", m.childrenInOrder[#m.childrenInOrder] == panel and panel:isVisible())
check("the desk still there", m.children[root] == root)
check("a check mark", row("Mod B") and row("Mod B").check == true)
mouse.x, mouse.y = 1500, 900
check("the desk does not answer under it", MM.modOver() == true)
mouse.x = 10
check("and does beside it", MM.modOver() == false)
row("Mod B").fn()
check("put away", not panel:isVisible())
check("the row stays, unchecked", row("Mod B") ~= nil and not row("Mod B").check)
mouse.x = 1500
check("the desk answers again", MM.modOver() == false)
row("Mod B").fn()
check("and back", panel:isVisible())
-- a panel folded to its button at the edge opens as it comes up
panel:setVisible(false)
panel.collapsed = true
panel.onClickCollapse = function(s) s.collapsed = not s.collapsed end
row("Mod B").fn()
check("a folded panel opens", panel:isVisible() and panel.collapsed == false)
row("Mod B").fn(); row("Mod B").fn()
check("and an open one stays open", panel:isVisible() and panel.collapsed == false)
panel.collapsed, panel.onClickCollapse = nil, nil
-- two panels of one mod: one row
local p2 = new(0, 0, 100, 100, { prerender = paint })
m:removeChild(root); m:removeChild(panel)
MI.front = {}
m:addChild(panel); m:addChild(p2); m:addChild(root)
local n = 0
for _, x in ipairs(settings()) do if type(x) == "table" and x.text == "Mod B" then n = n + 1 end end
check("one row a mod", n == 1, n)
-- what is left alone
fresh()
m:removeChild(root)
owner[paint] = modB
m:addChild(new(0, 0, 1920, 1080, { prerender = paint }))
m:addChild(new(0, 0, 5, 5, { prerender = paint }))
local hid = new(0, 0, 400, 200, { prerender = paint })
hid._vis = false
m:addChild(hid)
m:addChild(new(0, 0, 400, 200, { prerender = function() end }))
m:addChild(root)
m:addChild(new(0, 0, 400, 200, { prerender = paint }))
check("one the size of the screen, a speck, a hidden one, one no mod wrote, one in front already: no row",
    texts(settings()) == PLAIN, texts(settings()))

-- ============================================================================
section("BUTTONS ON A HIDDEN SCREEN")
-- ============================================================================
fresh()
do
    local theirs, gone = function() game.copied = (game.copied or 0) + 1 end, function() end
    owner[theirs], owner[gone] = modA, modA
    local scr = new(0, 0, 800, 600)
    local own, nextB = button("Cancel", function() end), button("Next", theirs)
    local pic, off = button("", theirs, { tooltip = "Use my mods" }), button("Hidden", gone)
    off:setVisible(false)
    for _, b in ipairs({ own, nextB, pic, off }) do scr:addChild(b) end
    local list = MI.buttonsOn(scr, { [nextB] = true })
    check("a mod's button, by its hover text", #list == 1 and list[1].text == "Use my mods", #list)
    if list[1] then list[1].fn() end
    check("picking it presses it", game.copied == 1, game.copied)
    check("no screen: none", #MI.buttonsOn(nil, {}) == 0)
end

-- ============================================================================
section("MODS")
-- ============================================================================
fresh()
owner[ModSelector.Model.filterMods] = modA
check("a mod on the list alone: no row (ZeD's screen uses the list as well)", texts(settings()) == PLAIN)
fresh()
owner[ModSelector.ModListPanel.updateView] = modA
r = row("Mods: Mod A")
check("a mod on the screen: a row", r ~= nil, texts(settings()))
r.fn()
check("the game's screen comes up", views[1] == "game mods" and m.modSelect:isVisible(), table.concat(views, ","))
check("its list read", views[2] == "reload")
check("the desk steps aside", not m.bottomPanel:isVisible())
m.modSelect:setVisible(false)
m.modSelect:setVisible(true)
check("a part of it shut: the game's again", views[3] == "game mods")
m.modSelect:setVisible(false)
m.bottomPanel:setVisible(true)
m.modSelect:setVisible(true)
check("the menu back: ZeD's from then on", views[4] == "zed mods")
guard = true
m.bottomPanel:setVisible(true)
views = {}
row("Mods: Mod A").fn()
check("unsaved work asks first", MM.held ~= nil and #views == 0)
guard = false
MM.held()
check("and goes on", views[1] == "game mods")
-- an error on the way: the desk back
m.bottomPanel:setVisible(true)
m.modSelect:setVisible(false)
m.modSelect.model.reloadMods = function() error("boom") end
MI.openMods()
check("an error: the desk is back", m.bottomPanel:isVisible() and not m.modSelect:isVisible())
check("logged", #logged == 1)
check("and the row gone", row("Mods: Mod A") == nil)
-- a support file's own pass still counts
fresh()
local other = {}
MI._pass0 = function(s) return s == other end
check("another's pass kept", MM.redirectPass(other) == true and MM.redirectPass(m.modSelect) == false)

-- ============================================================================
section("PAUSE")
-- ============================================================================
fresh(true)
local saved = 0
m.bottomPanel:addChild(label("SAVE GAME", "A_SAVE", function() saved = saved + 1 end))
m.bottomPanel:addChild(label("OPTIONS", "MINE", function() end))
click = function() hits = hits + 1 end
owner[click] = modA
m:addChild(button("Quests", click))
local list = { { "resume", "Resume" }, { "options", "Options" } }
later()
local more = MM.modPauseItems(list)
check("the mod's item, not the one ZeD already says, and no button with the mouse", #more == 1 and more[1][2] == "Save game",
    more[1] and more[1][2])
more[1][3]()
check("pressed", saved == 1)
MM.padOn = true
later()
more = MM.modPauseItems(list)
check("with a controller its button too", #more == 2 and more[2][2] == "Quests")
for i = 1, 9 do m.bottomPanel:addChild(label("MORE " .. i, "M" .. i, function() end)) end
later()
check("four at most", #MM.modPauseItems(list) == 4)
check("nothing of it in the desk's menu", texts(settings()) == PLAIN)
check("the desk's pointer check stays out of a game", MM.modOver() == false)

-- ============================================================================
section("OVER")
-- ============================================================================
fresh()
owner[paint] = modB
local win = new(700, 300, 400, 400, { prerender = paint })
uiList[2] = java(win)
mouse.x, mouse.y = 800, 400
check("a mod's window over the desk", MM.modOver() == true)
mouse.x = 100
check("not beside it", MM.modOver() == false)
mouse.x = 800
win:setVisible(false)
check("not once it is shut", MM.modOver() == false)
win:setVisible(true)
uiList = { java(win), m.javaObject }
check("not one behind the menu", MM.modOver() == false)
uiList = { m.javaObject, java(new(0, 0, 1920, 1080, { prerender = paint })) }
check("not one the size of the screen", MM.modOver() == false)
uiList = { m.javaObject, java(new(700, 300, 400, 400, { prerender = function() end })) }
check("not the game's or ZeD's", MM.modOver() == false)
UIManager.getUI = function() error("boom") end
check("an error: the desk answers", MM.modOver() == false)
check("and it is not asked again", MM.modOver() == false and #logged == 1)
UIManager.getUI = function() return { size = function() return #uiList end, get = function(_, i) return uiList[i + 1] end } end

-- ============================================================================
section("ERRORS")
-- ============================================================================
fresh()
m.bottomPanel:addChild(label("BAD", "BAD", function() error("boom") end))
m.bottomPanel:addChild(label("GOOD", "GOOD", function() end))
check("both there", row("Bad") ~= nil and row("Good") ~= nil)
check("its error is not thrown", pcall(row("Bad").fn))
check("logged", #logged == 1)
check("its row gone, the other kept", row("Bad") == nil and row("Good") ~= nil)
local odd = setmetatable({ name = "ODD" }, { __index = function(_, k) if k == "isVisible" then error("boom") end end })
table.insert(m.bottomPanel.childrenInOrder, odd)
check("a broken thing in the column: the rest stay", row("Good") ~= nil)
m.bottomPanel.childrenInOrder = nil
m.bottomPanel.getChildren = function() error("boom") end
check("the column cannot be read: ZeD's own rows", texts(settings()) == PLAIN, texts(settings()))

-- ============================================================================
section("GAMECALL")
-- ============================================================================
fresh()
needGC = true
local own = function() pressed[#pressed + 1] = "own" end
owner[own] = modA
pressed = {}
m.bottomPanel:addChild(label("GAMES", "SANDBOXSETTINGS", game.menu))
m.bottomPanel:addChild(label("OWN", "OWN", own))
row("Games").fn()
check("on the game's handler: run by the game", #gameCalls == 1 and gameCalls[1][2] == game.menu)
row("Own").fn()
check("on the mod's own: pressed as it is", #gameCalls == 1 and pressed[1] == "own")

print(string.format("menu_items_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
