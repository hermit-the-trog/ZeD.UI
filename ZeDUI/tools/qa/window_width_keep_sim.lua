-- ZeDUI/tools/qa/window_width_keep_sim.lua  (Dec 23 2026, Build; punch 346, a window's dragged width comes back)
-- The width the player drags the Character or the World window to is the width that comes back when it is opened
-- again, in list view and in grid view, with a tab open beside the list or not.
-- It runs the REAL code, with no game running: Organisms.lua (the resize drag, Reset this window), WindowHalves.lua
-- (the grid's hug), the two windows' saved layout, drawer width, tab press and width model cut out of
-- ZeD_CharacterWindow.lua and ZeD_WorldWindow.lua, fitInvW from Scale.lua and hugInvW from InventoryRenderer.lua. The
-- frames go as the game's: the drag, then onResize's clamp to the window's least width, then the drawings in each
-- window's own order (the Character window's drawer before its list, the World window's after it).
--   LIST, GRID     a drag with no tab open: closed and opened, the same width and the same kept edge
--   TAB            a drag with a tab open beside the list: the tab closed (its own press, Loot, the controller's A), and
--                  the window closed and opened
--   VIEW           grid to list after a drag: the list as wide as the window was dragged; a grid never dragged gives
--                  the list its old width back, to the pixel
--   HEIGHT         a drag of the foot leaves the list's width as it was
--   BACK           a drag in and back out in one press, beside a tab, does too, with the list whole or partly held back
--   CAP            a small screen's full card squeezes the list: a drag that finds no room is not taken for a new width
--   FIT            a small screen's fitted width set again by a drag is the player's, saved as it is
--   FOLD           a drag beside a drawer its half folded: kept, and the drawer's close adds nothing to it
--   RESET          Reset this window after a drag: the usual width in the usual place, and it comes back so; a grid
--                  turned to a list beside a tab after it has that width too, not the one from before the reset
--   ROLL           a narrow window rolled up to its title bar and down again, and a first opening at a width under the
--                  library's least: as wide as it was, in its place. Rolled up by the pointer (in the update) and by a
--                  controller's aiming (in the tick, so its frame draws once before the game's next resize)
--   HIDDEN         the list hidden beside a tab and shown again, or the tab closed on it: the list at its own width
--   HELD BACK      what the half screen has no room for beside a tab: the list has it again as the tab closes
--   COLUMNS        the Character window's grid after its columns close: the grid's own width again; open, whole cells
--                  from the columns' own width, as the World window's; and a second press on the container that was on
--                  show alone (a column already, so the World window counts it once). One column left, the container on
--                  show and a pick too: a drag there is kept, and a drag that pushes the other column out as well
--   CARD           an item's card open beside the columns: a tab pressed, a plain click on another container and the card
--                  closed, or a column opened and closed again, leave the list as wide as it was dragged and the
--                  Character window's right edge in its place; a column opened over a card stays open,
--                  as wide as it is with no card, near the screen's right edge too
--   SHUT           the World window's columns closed at the screen's right edge, with no drawer open: moved from there, the next
--                  tab's close and the next opening leave it where he put it
--   PUSHED OUT     a small screen's World window, three columns, an object's card (a lock, a door) with no room beside it:
--                  the columns it pushed out come back as it closes, those containers and no other, though a step in
--                  between put the crates in another order, took one out of reach or found it locked
--   ONE            one column (the main list or the floor hidden beside one pick) is the one list: a drag in and out beside a
--                  card, or out as far as it goes, is kept, and what two columns were owed beside a card is not added to it
--   WIDEST         the left edge dragged out past the widest the window goes: the right one stays
--   CORNER         a window narrower and lower than usual in the screen's bottom right corner is opened there again
--   SPLIT          split view: the second player's columns, opened by his part's left edge, stay in his part
--   ANY            two thousand steps in no order (drags, tabs, views, openings): the list is always as wide as the last
--                  drag left it
-- Run from the repo root:  lua51 ZeDUI/tools/qa/window_width_keep_sim.lua
-- It prints FAIL lines and a last line "window_width_keep_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]window_width_keep_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local SRC = (arg and arg[1]) or ROOT   -- (another tree's Lua, to show the checks on older code)
local CLIENT = SRC .. "42/media/lua/client/ZeD/"
local VERBOSE = arg and arg[2] == "v"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1 end
    if not ok or VERBOSE then print((ok and "ok   " or "FAIL ") .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function slurp(p)
    local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close()
    return (s:gsub("\r\n", "\n"))
end
local function cut(src, a, b, past)
    local i = assert(src:find(a, 1, true), "start not found: " .. a)
    local j, k = src:find(b, i + #a, true)
    assert(j, "end not found: " .. b)
    return src:sub(i, past and k or (j - 1))
end

-- ---------------------------------------------------------------------------
-- THE GAME
-- ---------------------------------------------------------------------------
local SW, SH = 1920, 1080
local MX, MY, DOWN, CLOCK = 0, 0, false, 100000
function getTimestampMs() return CLOCK end
function getMouseX() return MX end
function getMouseY() return MY end
function isMouseButtonDown(b) return b == 0 and DOWN end
function getCore() return { getScreenWidth = function() return SW end, getScreenHeight = function() return SH end } end
UIManager = { getMillisSinceLastRender = function() return 16 end }
local MD = {}
local PLAYER = { getModData = function() return MD end }
function getSpecificPlayer() return PLAYER end
function getPlayer() return PLAYER end
function require() end
Events = {}

ISPanel = {}
ISPanel.__index = ISPanel
function ISPanel:derive(name) local o = {}; setmetatable(o, self); self.__index = self; o.Type = name; return o end
function ISPanel:new(x, y, w, h)
    local o = { x = x, y = y, width = w, height = h, visible = true }
    setmetatable(o, self); self.__index = self
    return o
end
function ISPanel:initialise() end
function ISPanel:createChildren() end
function ISPanel:addToUIManager() end
function ISPanel:removeFromUIManager() end
function ISPanel:bringToTop() end
function ISPanel:setCapture() end
function ISPanel:getX() return self.x end
function ISPanel:getY() return self.y end
function ISPanel:getAbsoluteX() return self.x end
function ISPanel:getAbsoluteY() return self.y end
function ISPanel:getWidth() return self.width end
function ISPanel:getHeight() return self.height end
-- (as ISUIElement's: a top-level panel is kept on the screen, against the width it has)
function ISPanel:setX(v) self.x = math.max(0, math.min(v, SW - self.width)) end
function ISPanel:setY(v) self.y = math.max(0, math.min(v, SH - self.height)) end
function ISPanel:setWidth(v)
    if v ~= self.width then self.dirty = true end
    self.width = v
    self.x = math.max(0, math.min(self.x, SW - v))
end
function ISPanel:setHeight(v)
    if v ~= self.height then self.dirty = true end
    self.height = v
    self.y = math.max(0, math.min(self.y, SH - v))
end
function ISPanel:setMaxDrawHeight() end
function ISPanel:clearMaxDrawHeight() end
function ISPanel:getChildren() return self.kids end
function ISPanel:setVisible(v) self.visible = v and true or false end
function ISPanel:isVisible() return self.visible end
function ISPanel:getIsVisible() return self.visible end
ISUIElement = ISPanel

local function rgb() return { r = 0, g = 0, b = 0, a = 1 } end
-- (root: the screen's own scale; Large multiplies it by 1.15, but the library's least window, 360 by 220 or Large's 400
-- by 260, takes the root alone: Tokens.lua's SP)
local function mkT(root, large)
    local sc = root * (large and 1.15 or 1)
    local px = function(v) return math.floor(v * sc + 0.5) end
    return { scale = sc, px = px, line = px, hair = 1, borderW = 1, closeBoxSz = px(14), titleBarH = px(26),
             minWinW = math.floor((large and 400 or 360) * root + 0.5), minWinH = math.floor((large and 260 or 220) * root + 0.5), stripH = px(22),
             sp = { sm = px(10), md = px(8), scrollbarW = px(14), titleBoxPad = px(4) },
             hover = rgb(), surf2 = rgb(), borderS = rgb(), accent = rgb(), textDim = rgb(), textHead = rgb() }
end
local stub
stub = setmetatable({}, { __index = function() return stub end, __call = function() return nil end })
ZeD = { T = mkT(1), Settings = { syncWindowAccent = function() end }, TextSizes = {}, Help = {}, Atoms = {}, Molecules = {},
        tr = function(k) return k end, Compat = {}, Safe = { on = function() return false end, guard = function(s, f) return f(s) end },
        uiSound = function() end, NearbyLoot = { on = function() return false end } }
ZeD_CharacterWindow, ZeD_WorldWindow = {}, {}
setmetatable(ZeD, { __index = function(_, k) if k == "splitWindows" or k == "Input" or k == "Scale" or k == "_pendingCharAccent" or k == "_pendingWorldAccent" then return nil end return nil end })
do
    -- (the files' own look-ups of ZeD's other parts while they load: anything is there, and does nothing)
    local mt = getmetatable(_G)
    setmetatable(_G, { __index = function() return stub end })
    assert(loadstring(slurp(CLIENT .. "Organisms.lua"), "@Organisms"))()
    assert(loadstring(slurp(CLIENT .. "WindowHalves.lua"), "@WindowHalves"))()
    setmetatable(_G, mt)
end
ZeD.Curtain = { sync = function() end, finishUnroll = function(w) w._rolled = false end }

do   -- the grid's whole widths and the small screens' fit, the real ones
    local IR = slurp(CLIENT .. "InventoryRenderer.lua")
    ZeD.InventoryRenderer = { MIN_COL_W = tonumber(IR:match("local MIN_COL_W%s*=%s*(%d+)")) or 140, rebuildColStates = function() end, keepPicks = function() end }
    assert(loadstring(IR:match("local GRID_CELL, GRID_GAP = [^\n]+") .. "\n"
        .. cut(IR, "function ZeD.InventoryRenderer.gridHugW(colW, how)", "\nend\n", true)
        .. cut(IR, "function ZeD.InventoryRenderer.hugInvW(invW, n, xferW, how)", "\nend\n", true)))()
    local ss = slurp(SRC .. "42/media/lua/shared/ZeD/Scale.lua")
    ZeD.Scale = assert(loadstring("local S = {}\n" .. ss:match("(S%.INV_W_U, S%.INV_MIN_U[^\n]+)") .. "\n"
        .. cut(ss, "function S.fitInvW(T, room, stripsU)", "\nend\n", true) .. "return S"))()
end

-- ---------------------------------------------------------------------------
-- THE TWO WINDOWS
-- ---------------------------------------------------------------------------
local cwSrc = slurp(CLIENT .. "ZeD_CharacterWindow.lua")
local wwSrc = slurp(CLIENT .. "ZeD_WorldWindow.lua")
local STRIPS = "local TAB_STRIP_W, CONTAINER_STRIP_W, ACTION_TAB_STRIP_W, ITEM_CARD_W, DRAWER_W, SKILLS_DRAWER_W, TAB_DRAWER_W, INV_MIN_BESIDE_CARD, DRAWER_PX_SPEED = 36, 36, 36, 220, 220, 480, 480, 180, 2080\n"
    .. "local function getActiveScroll() end\nlocal function getWorldActiveScroll() end\nlocal function _clearGpFocusState() end\nlocal function _syncRingZonesToActiveTab() end\nlocal function _syncWorldRingZones() end\nlocal function dropObjectCard() end\nlocal exitWorldMC, _switchWorldTabForNav\nlocal function getWorldTabDrawerW() return 480 end\n"

local C = assert(loadstring(STRIPS
    .. cut(cwSrc, "local function charStateOf(win)", "-- Per-tab drawer width")
    .. cut(cwSrc, "local TAB_DRAWER_WIDTHS = {", "-- ============================================================================\n-- MULTI-CONTAINER HELPERS")
    .. "local function getR() return ZeD.InventoryRenderer end\n"
    .. cut(cwSrc, "local function getMcCapacity(win)", "local function getColumnAtX(")
    .. cut(cwSrc, "local function enterMultiContainer(win, content)", "\nend\n", true)
    .. cut(cwSrc, "local function exitMultiContainer(win, content", "--- The Loot columns closed, back to the one list")
    .. cut(cwSrc, "local function mcToggleContainer(win, content, cIdx)", "\nend\n", true)
    .. cut(cwSrc, "function ZeD_CharacterWindow._showAlone(win, content, cIdx)", "\nend\n", true)
    .. cut(cwSrc, "local function _switchTabForNav(win, content, tabId)", "\nend\n", true)
    .. "local function press(win, content, tabId)\nlocal T, mcActive = ZeD.T, #(win._mcSelected or {}) > 0\n"
    .. cut(cwSrc, "            if tabId == \"loot\" then\n                -- LOOT: snap", "                -- Reset tab scroll + cache") .. "end\nend\n"
    .. "local function model(win, content)\nlocal self = win._drawerPanel\nlocal T = ZeD.T\n"
    .. cut(cwSrc, "        local targetW = getTargetDrawerW(win)\n        local effW = win._drawerEffW", "        -- Content panel: positioned after tab drawer, width = residual invW\n")
    .. "content:setWidth(math.max(invW, 0)); content:setVisible(invW > 0)\nend\n"
    .. "local function listButton(win, content)\nlocal T = ZeD.T\n"
    .. cut(cwSrc, "                local currentView = win._viewedContainer or win._activeContainer\n                if currentView == win._activeContainer and win._invDrawerOpen then", "                    content._inventory = win._containers[win._activeContainer].inventory\n") .. "end\nend\n"
    .. "local function least(win, winW)\nlocal T = ZeD.T\n" .. cut(cwSrc, "    win.minimumHeight = T.px(220)\n", "    win._maxWinW = maxWinW") .. "end\n"
    .. "return { save = saveCharState, restore = restoreCharState, press = press, pad = _switchTabForNav, model = model, least = least, closeColumns = exitMultiContainer, listButton = listButton, column = mcToggleContainer, alone = ZeD_CharacterWindow._showAlone }", "@char"))()

local W = assert(loadstring(STRIPS
    .. cut(wwSrc, "--- INV_MIN_BESIDE_CARD do not fit together", "-- Drawer width dispatch"):gsub("^[^\n]*\n", "")
    .. cut(wwSrc, "function ZeD_WorldWindow.tabCardW(", "\nend\n", true)
    .. wwSrc:match("\n(local OBJECT_CARD_W%s*=%s*%d+)") .. "\n" .. cut(wwSrc, "function ZeD_WorldWindow.objectDrawerW(", "\nend\n", true)
    .. cut(wwSrc, "local function getWorldTargetDrawerW(win)", "-- A drawer that widened the window")
    .. cut(wwSrc, "local function settleCapPush(win)", "\nend\n", true)
    .. cut(wwSrc, "local function worldStateOf(win)", "-- ============================================================================\n-- UTILITY")
    .. cut(wwSrc, "exitWorldMC = function(win, content", "\nend\n", true)
    .. "local mcToggleWorldContainer\nlocal function getR() return ZeD.InventoryRenderer end\n"
    .. cut(wwSrc, "local function getMcCapacity(win)", "local function getColumnAtX(")
    .. cut(wwSrc, "local function enterWorldMC(win, content)", "\nend\n", true)
    .. cut(wwSrc, "local function snapWorldColumns(win)", "-- (KISS #10) A plain click on a container's picture on Loot")
    .. cut(wwSrc, "function ZeD_WorldWindow._showAlone(win, content, cIdx)", "\nend\n", true)
    .. "function ZeD_WorldWindow.stepSim(win, oldContainers)\n" .. cut(wwSrc, "        -- Remap _mcSelected indices by inventory identity\n", "        win._mcSelected = newSelected\n", true) .. "end\n"
    .. cut(wwSrc, "_switchWorldTabForNav = function(win, content, tabId)", "\nend\n", true)
    .. "local function press(win, content, tabId)\nlocal T = ZeD.T\n"
    .. cut(wwSrc, "            if tabId == \"loot\" then\n                -- LOOT: snap", "                -- Reset tab scroll\n") .. "end\nend\n"
    .. "local function model(win, content)\nlocal self = win._drawerPanel\nlocal T = ZeD.T\n"
    .. cut(wwSrc, "        local targetW = getWorldTargetDrawerW(win)\n        local effW = win._drawerEffW", "        -- Content: positioned after container strip, width = residual invW\n") .. "win.maximumWidth = maxW\n"
    .. "content:setWidth(math.max(invW, 0)); content:setVisible(invW > 0)\nend\n"
    .. "local function listButton(win, content)\nlocal T, zid = ZeD.T, 1\n"
    .. cut(wwSrc, "                    local currentView = win._viewedContainer or win._activeContainer\n                    if zid == currentView and win._invDrawerOpen then", "                    else\n                        -- Different container: switch to it") .. "end\nend\n"
    .. "local function select(win)\nlocal content, inv = win._mainContent, {}\nif content then\n"
    .. cut(wwSrc, "                    content._lastClickedItem = nil\n                end\n                if not win._invDrawerOpen then", "                return true\n            end\n        end\n        if (n + paused)") .. "end\n"
    .. "local function least(win, winW)\nlocal T = ZeD.T\n" .. cut(wwSrc, "    win.minimumHeight = T.px(220)\n", "    win._maxWinW = maxWinW") .. "end\n"
    -- the turn rule of the container list's refresh: he faces another way, the first crate there is number to
    .. "local function turn(win, to)\nlocal content, oldActive, oldContainers, newActiveIdx, byWindow = win._mainContent, nil, nil, win._activeContainer, false\n"
    .. "local pick0 = ZeD_WorldWindow._pickShown\nZeD_WorldWindow._pickShown = function() return to end\n"
    .. "win._playerObj, win._lookDir = { getDir = function() return 'E' end, shouldBeTurning = function() return false end }, 'N'\n"
    .. cut(wwSrc, "        do\n            local faceDir = win._playerObj and win._playerObj:getDir()", "        -- (1.1: One list just turned on by its key")
    .. "win._activeContainer, win._playerObj, ZeD_WorldWindow._pickShown = newActiveIdx, nil, pick0\nend\n"
    .. "return { save = saveWorldState, restore = restoreWorldState, press = press, pad = _switchWorldTabForNav, model = model, least = least, closeColumns = exitWorldMC, listButton = listButton, select = select, column = mcToggleWorldContainer, alone = ZeD_WorldWindow._showAlone, turn = turn }", "@world"))()
-- the World window's own line that sets the width after its restore (the restore must win)
local worldAfter = assert(loadstring("local win, invW = ...\n" .. assert(wwSrc:match("\n(    win%._baseInvW = [^\n]*invW[^\n]*)\n"), "the World window's _baseInvW line")))
check("SRC the World window's restore comes before that line",
    (wwSrc:find("    restoreWorldState(win, playerObj)", 1, true) or 1e9) < (wwSrc:find("\n    win._baseInvW = ", 1, true) or 0))

-- the least size the window's own frame sets each time it draws (ZeD_Window:_drawFrame)
local leastSize = assert(loadstring("local self, T = ...\nlocal tbH, w = T.titleBarH, self:getWidth()\n"
    .. cut(slurp(CLIENT .. "Organisms.lua"), "    -- Reactive minimums", "\n\n", true)))

local M
local OPEN = {}
ZeD_CharacterWindow.getWindow = function() return OPEN.char end
ZeD_WorldWindow.getWindow = function() return OPEN.world end

-- a window as its toggle opens it (the toggles' own sums), then its saved layout
local function openWin(k, grid)
    local T = ZeD.T
    local maxWinW, invW = math.floor(SW * 0.5), 372
    local mid = math.floor(SW / 2)
    local room = (k == "char") and (mid - T.px(5)) or (SW - (mid + T.px(5)))
    local fitU = ZeD.Scale.fitInvW(T, math.min(maxWinW, room), 72)
    if type(fitU) == "number" then invW = fitU end
    local w = math.min(T.px(36) + T.px(invW) + T.px(36), maxWinW)
    local win = ZeD_Window:new((k == "char") and (mid - w - T.px(5)) or (mid + T.px(5)), 0, w, math.min(T.px(420), SH - T.px(80)), k)
    win.minimumWidth, win.minimumHeight = T.minWinW, T.minWinH   -- (the library's own, then the toggle's)
    M[k].least(win, w)
    win._maxWinW, win.playerNum, win._playerObj, win.resizable = maxWinW, 0, PLAYER, true
    win.key, win.grid = k, grid
    win._drawerPanel = ISPanel:new(0, 0, 0, 0)
    win._mainContent = ISPanel:new(0, 0, T.px(invW), 100)
    win.kids = { win._drawerPanel, win._mainContent }
    win._containers, win._activeContainer = { {} }, 1
    win._mcSelected, win._mainVisible, win._invDrawerOpen = {}, true, true
    win._activeTab, win._drawerOpen, win._drawerEffW, win._prevEffW = "loot", false, 0, 0
    if type(fitU) == "number" then win._fitInvW, win._fitFromInvW = fitU, 372 end
    if k == "char" then
        win._baseInvW, win._anchorRightEdge = invW, win:getX() + w
        C.restore(win, PLAYER)
    else
        W.restore(win, PLAYER)
        win._activeTab, win._drawerOpen, win._drawerMode = "loot", false, nil
        worldAfter(win, invW)
    end
    win.dirty = true
    OPEN[k] = win
    return win
end
M = { char = C, world = W }

-- the list's drawing: it tells the window whether it is a grid (InventoryRenderer's own rule, STATE in list_grid_width_sim)
local function drawList(win)
    local c = win._mainContent
    if not c.visible then return end
    local n = math.max(1, #(c._selectedContainers or {}))
    c._hugN, c._hugXfer, c._hugCols = win.grid and n or nil, n > 1 and ZeD.T.px(32) or 0, n
end
local function frame(win, tick)
    CLOCK = CLOCK + 16
    -- the update: the drag's step (ZeD_Window:_updateResize), then the game's onResize (never under the least width)
    if win._resizing then
        if DOWN then win:_resizeStep() else win:_stopResize() end
    end
    if win.dirty then
        win.dirty = false
        if win.width < (win.minimumWidth or 0) then win.width = win.minimumWidth end
        if win.height < (win.minimumHeight or 0) then win.height = win.minimumHeight end
    end
    if tick then tick() end   -- (the game's tick: after the windows' update, before they draw, GameWindow.logic)
    -- the draw: the window's own frame sets the library's least size first, then its children draw (none while it is rolled
    -- up), the drawer setting the window's own least width
    leastSize(win, ZeD.T)
    if win.windowShaded then return end
    if win.key == "world" then drawList(win) end
    M[win.key].model(win, win._mainContent)
    if win.key == "char" then drawList(win) end
end
local function frames(win, n) for _ = 1, n or 60 do frame(win) end end   -- (60: a drawer's slide and a rest)
-- a drag of the window's free side edge (the Character window's left, the World window's right) or its foot, to the
-- pointer's px off the edge, in steps (back: and to where it began again before the button is let go)
local function drag(win, dx, mode, back)
    local m = mode or ((win.key == "char") and "w" or "e")
    local ex = (m == "w" or m == "sw") and win:getX() or (win:getX() + win:getWidth())
    MX, MY, DOWN = ex, win:getY() + win:getHeight(), true
    win:_startResize(m)
    for i = 1, 8 do MX = ex + math.floor(dx * i / 8 + 0.5); frame(win) end
    if back then for i = 7, 0, -1 do MX = ex + math.floor(dx * i / 8 + 0.5); frame(win) end end
    DOWN = false
    frames(win, 3)
end
-- a drag that leaves the list about u units wide
local function dragTo(win, u)
    local d = ZeD.T.px(u) - win._mainContent:getWidth()
    drag(win, (win.key == "char") and -d or d)
end
-- closed and opened again, as a restart of the game does from the save
local function reopen(win)   -- (at least 60 frames: its tab slides open again)
    M[win.key].save(win)
    local w = openWin(win.key, win.grid)
    frames(w)
    return w
end
local function side(win) return win._mainContent:getWidth() end
-- the edge that stays (the Character window's right, the World window's left), less what the screen's edge pushed it by
local function edge(win)
    local push = win._drawerCapPush or 0
    return (win.key == "char") and (win:getX() + win:getWidth() - push) or (win:getX() + push)
end
local function fresh(k, grid)
    MD, OPEN.char, OPEN.world = {}, nil, nil
    local w = openWin(k, grid)
    frames(w, 5)
    return w
end
local function setup(su) SW, SH = su[2], su[3]; ZeD.T = mkT(su[4], su[5]) end
local function tab(win, how)   -- a press on Health's place in the strip ("press"), on Loot ("loot"), or the controller's A ("pad")
    if how == "pad" then M[win.key].pad(win, win._mainContent, "health")
    else M[win.key].press(win, win._mainContent, (how == "loot") and "loot" or "health") end
    frames(win)
end
-- an item picked (its card slides open where no tab is) or let go
local function card(win, on)
    win._drawerItem = on and {} or nil
    if win._drawerMode ~= "tab" then win._drawerMode, win._drawerOpen = on and "item" or nil, on or #win._mcSelected > 0 end
    frames(win)
end
-- four containers on Loot, the first on show (on the body in the Character window, a crate in the World window)
local function four(win)
    win._containers, win._activeContainer = { { isMain = win.key == "char" }, {}, {}, { isFloor = win.key == "world" } }, 1
end
-- the width a list or a grid takes for the list's width u (px)
local function shown(win, px) return win.grid and ZeD.InventoryRenderer.hugInvW(px, 1, 0, false) or px end

local SETUPS = {
    { "1080p", 1920, 1080, 1 }, { "1080p Large", 1920, 1080, 1, true }, { "1440p", 2560, 1440, 4 / 3 },
    { "4K", 3840, 2160, 2 }, { "4K Large", 3840, 2160, 2, true }, { "4K at 1.75 Large", 3840, 2160, 1.75, true },
    { "1280x800", 1280, 800, 0.75 }, { "1280x800 Large", 1280, 800, 0.75, true },
    { "1366x768 Large", 1366, 768, 0.75, true }, { "2560x1080 Large", 2560, 1080, 1, true },
}

for _, su in ipairs(SETUPS) do
    setup(su)
    local T = ZeD.T
    for _, k in ipairs({ "char", "world" }) do
        for _, grid in ipairs({ false, true }) do
            local tag = su[1] .. " " .. k .. (grid and " GRID" or " LIST")
            -- LIST, GRID: no tab open
            local w = fresh(k, grid)
            local s0, base0, e0 = side(w), w._baseInvW, edge(w)
            dragTo(w, 200)
            local s, e = side(w), edge(w)
            check(tag .. ": the drag made it as narrow as a list goes", s <= T.px(200), s0 .. " to " .. s)
            w = reopen(w)
            check(tag .. ", no tab: closed and opened, as narrow as he left it", side(w) == s, s .. " back " .. side(w))
            check(tag .. ", no tab: its kept edge where it was", edge(w) == e, e .. " back " .. edge(w))
            w = reopen(w)
            check(tag .. ", no tab: opened a third time, the same", side(w) == s, s .. " back " .. side(w))
            tab(w, "loot")
            check(tag .. ", no tab: a press on Loot after that, the same", side(w) == s and edge(w) == e, s .. " now " .. side(w))
            -- TAB: beside a tab, closed three ways, and left open
            for _, how in ipairs({ "press", "loot", "pad", "left open" }) do
                w = fresh(k, grid)
                tab(w, "press")
                local before = side(w)
                dragTo(w, 200)
                s, e = side(w), edge(w)
                local t2 = tag .. ", a tab open (" .. how .. ")"
                if s == before then s = s0 end   -- (no room to drag beside a full card: nothing was set, CAP)
                if how ~= "left open" then
                    tab(w, how)
                    check(t2 .. ": closed, the list keeps the width he gave it", side(w) == s, s .. " now " .. side(w))
                end
                w = reopen(w)
                if w._drawerOpen then tab(w, "press") end
                check(t2 .. ": the window closed and opened, the same", side(w) == s, s .. " back " .. side(w))
                if s ~= s0 then check(t2 .. ": in its place", edge(w) == e, e .. " back " .. edge(w)) end
            end
            -- HEIGHT: the foot; the corner pressed and let go
            w = fresh(k, grid)
            for _, open in ipairs({ false, true }) do
                if open then tab(w, "press") end
                drag(w, 0, "s")
                drag(w, 0, "se")
                check(tag .. (open and ", a tab open" or "") .. ": the foot dragged, the list's width is not taken", w._baseInvW == base0, w._baseInvW)
            end
            -- BACK: in by 40 and out again beside a tab, the tab closed both ways: the usual list, and one so wide that the
            -- half screen holds part of it back
            for _, u in ipairs(grid and {} or { false, 560 }) do
                for _, how in ipairs({ "press", "loot" }) do
                    w = fresh(k, false)
                    if u then dragTo(w, u) end
                    s = side(w)
                    tab(w, "press")
                    drag(w, (k == "char") and T.px(40) or -T.px(40), nil, true)
                    tab(w, how)
                    check(tag .. (u and ", a wide list" or "") .. ", BACK (" .. how .. "): in and out beside a tab, the list as wide as before", side(w) == s, s .. " now " .. side(w))
                end
            end
            -- CAP: dragged out as far as the screen lets it, where there is no room for it
            w = fresh(k, grid)
            tab(w, "press")
            if w:getWidth() >= w._maxWinW - 1 then
                local lost = w._drawerCapLost
                drag(w, (k == "char") and -40 or 40)
                check(tag .. ", CAP: a drag with no room is not taken", w._baseInvW == base0 and w._drawerCapLost == lost, w._baseInvW .. ", " .. tostring(w._drawerCapLost) .. " held back")
                tab(w, "press")
                check(tag .. ", CAP: the tab closed, the list as wide as before it opened", side(w) == s0, s0 .. " now " .. side(w))
            end
            -- RESET, after a drag
            w = fresh(k, grid)
            dragTo(w, 200)
            ZeD_Window.resetLayout(k, 0)
            frames(w, 5)
            s, e = side(w), edge(w)
            -- (as a fresh opening, but for the two windows' rooms, 5 units apart, and a rounding)
            check(tag .. ", RESET: the usual width again, in the usual place", math.abs(T.px(w._baseInvW) - T.px(base0)) <= T.px(5) + 1
                and s == shown(w, T.px(w._baseInvW)) and e == e0, s0 .. " at " .. e0 .. ", now " .. s .. " at " .. e)
            w = reopen(w)
            check(tag .. ", RESET: and it comes back so", side(w) == s and edge(w) == e, s .. " at " .. e .. ", back " .. side(w) .. " at " .. edge(w))
            if grid then
                for _, u in ipairs({ 200, 560 }) do
                    w = fresh(k, true)
                    dragTo(w, u)
                    ZeD_Window.resetLayout(k, 0)
                    frames(w, 5)
                    local usual = w._baseInvW
                    tab(w, "press")
                    w.grid = false; frames(w, 5)
                    tab(w, "press")
                    check(tag .. ", RESET: dragged to " .. u .. " before it, turned to a list beside a tab after it: the usual width",
                        side(w) == T.px(usual) and w._baseInvW == usual, T.px(usual) .. " now " .. side(w))
                end
            end
        end

        -- VIEW: the list's width, grid and back
        local w = fresh(k, false)
        dragTo(w, 260)
        local s = side(w)
        w.grid = true; frames(w, 5)
        check(su[1] .. " " .. k .. ", VIEW: the grid hugs whole cells", side(w) == shown(w, s), side(w))
        w.grid = false; frames(w, 5)
        check(su[1] .. " " .. k .. ", VIEW: never dragged as a grid, the list's own width back", side(w) == s, s .. " now " .. side(w))
        w.grid = true; frames(w, 5)
        dragTo(w, 200)
        w.grid = false; frames(w, 5)
        check(su[1] .. " " .. k .. ", VIEW: dragged as a grid, the list as narrow (its least)", side(w) == T.px(200), side(w))
        tab(w, "press")
        w.grid = true; frames(w, 5)
        local g0 = side(w)
        dragTo(w, 320)
        if side(w) ~= g0 then
            s = side(w)
            w.grid = false; frames(w, 5)
            check(su[1] .. " " .. k .. ", VIEW: dragged as a grid beside a tab, the list as wide", side(w) == s, s .. " now " .. side(w))
        end
    end

    -- FIT: a small screen's fitted width, dragged away from and back to: his from then on, not the 372 it came from
    for _, k in ipairs({ "char", "world" }) do
        local w = fresh(k, false)
        if w._fitInvW then
            local s = side(w)
            dragTo(w, 200)
            drag(w, (k == "char") and (side(w) - s) or (s - side(w)))
            M[k].save(w)
            check(su[1] .. " " .. k .. ", FIT: the fitted width set by a drag is saved as it is", side(w) == s
                and math.abs(MD.ZeD_WinState[k].w - 72 - w._baseInvW) < 0.01, s .. ", saved " .. MD.ZeD_WinState[k].w - 72 .. " units")
        end
    end

    -- FOLD: the Character window's drawer folded by its half, and the window dragged
    local w = fresh("char", false)
    tab(w, "press")
    w._halves = { key = "char", side = "left", foldTab = "health" }
    w._drawerOpen, w._drawerMode = false, nil
    frames(w)
    dragTo(w, 210)
    local s = side(w)
    check(su[1] .. ", FOLD: the dragged width is the list's", T.px(w._baseInvW) == s, s .. " kept " .. w._baseInvW)
    w._halves.foldTab = nil
    w._drawerOpen, w._drawerMode = true, "tab"
    frames(w)
    tab(w, "press")
    check(su[1] .. ", FOLD: the drawer back and closed, the same", side(w) == s, s .. " now " .. side(w))

    -- ROLL: rolled up to the title bar and down (the pointer gone two seconds, and back), narrow; and a first opening
    for _, k in ipairs({ "char", "world" }) do
        for _, grid in ipairs({ false, true }) do
            local tag = su[1] .. " " .. k .. (grid and " GRID" or " LIST")
            local r = fresh(k, grid)
            dragTo(r, 200)
            for _, open in ipairs({ false, true }) do
                if open then tab(r, "press") end
                for _, by in ipairs({ "the pointer", "a controller's aiming" }) do
                    local s1, e1, b1 = side(r), edge(r), r._baseInvW
                    if by == "the pointer" then r:setWindowShaded(true) else frame(r, function() r:setWindowShaded(true) end) end
                    frames(r, 5)
                    r:setWindowShaded(false); frames(r, 5)
                    check(tag .. (open and ", a tab open" or "") .. ", ROLL: up by " .. by .. " and down, the same width in the same place",
                        side(r) == s1 and edge(r) == e1 and r._baseInvW == b1, s1 .. " at " .. e1 .. ", now " .. side(r) .. " at " .. edge(r))
                end
            end
            MD, OPEN.char, OPEN.world = {}, nil, nil
            r = openWin(k, grid)
            local made = side(r)
            frames(r, 5)
            check(tag .. ", ROLL: a first opening is as wide as it was made", side(r) == shown(r, made), made .. ", drawn " .. side(r))
            M[k].save(r)
            check(tag .. ", ROLL: and is saved as the usual width", math.abs(MD.ZeD_WinState[k].w - 444) < 0.01, MD.ZeD_WinState[k].w)
        end
    end

    -- HIDDEN: a press on the bag on show, beside a tab, hides the list; the tab is closed on it, or another press shows it
    for _, k in ipairs({ "char", "world" }) do
        for _, grid in ipairs({ false, true }) do
            for _, narrow in ipairs({ false, true }) do
                for _, way in ipairs({ "press", "pad", "loot", "shown first", "a container picked in the world" }) do
                    local tag = su[1] .. " " .. k .. (grid and " GRID" or " LIST") .. (narrow and " narrow" or "") .. ", HIDDEN (" .. way .. ")"
                    local r = fresh(k, grid)
                    if narrow then dragTo(r, 240) end
                    local s1, e1, b1 = side(r), edge(r), r._baseInvW
                    tab(r, "press")
                    M[k].listButton(r, r._mainContent); frames(r)
                    check(tag .. ": the list hidden", side(r) == 0, side(r))
                    if way == "shown first" or way == "a container picked in the world" then
                        if way == "shown first" or k == "char" then M[k].listButton(r, r._mainContent) else M[k].select(r) end
                        frames(r)
                        check(tag .. ": shown again beside the tab", side(r) > 0 and side(r) <= s1, side(r))
                        tab(r, "press")
                    else tab(r, way) end
                    check(tag .. ": the tab closed, the list as wide as it was, in its place", side(r) == s1 and edge(r) == e1 and r._baseInvW == b1,
                        s1 .. " at " .. e1 .. ", now " .. side(r) .. " at " .. edge(r))
                end
            end
        end
        -- HELD BACK: the half screen has no room for the whole list beside the tab. What it holds back comes back as the
        -- tab closes: a grid turned to a list there, and (the list at the half screen) a grid after a press on Loot
        local r = fresh(k, false)
        local list = side(r)
        tab(r, "press")
        local room = r._maxWinW - 2 * T.px(36) - r._drawerPanel:getWidth()
        tab(r, "press")
        for d = 1, T.px(60) do
            if room + d >= T.px(200) and ZeD.InventoryRenderer.hugInvW(room + d, 1, 0, false) <= room then
                drag(r, (k == "char") and (list - room - d) or (room + d - list))
                r.grid = true; frames(r, 5)
                tab(r, "press")
                r.grid = false; frames(r, 5)
                tab(r, "press")
                check(su[1] .. " " .. k .. ", HELD BACK: turned to a list beside the tab, its whole width as the tab closes", side(r) == room + d, room + d .. " now " .. side(r))
                break
            end
        end
        r = fresh(k, false)
        drag(r, (k == "char") and -SW or SW)
        local wide = side(r)
        r.grid = true; frames(r, 5)
        tab(r, "press")
        tab(r, "loot")
        check(su[1] .. " " .. k .. ", HELD BACK: a grid from the half screen's list hugs again after Loot", side(r) == shown(r, wide), side(r) .. " of " .. wide)
    end

    -- COLUMNS: two bags side by side as grids (the window at the columns' own width first, as the presses set it), closed
    do
        local got = {}
        for _, k in ipairs({ "char", "world" }) do
            local r = fresh(k, true)
            local s1 = side(r)
            r._mcSelected, r._mainContent._selectedContainers = { 2 }, { 2, 1 }
            r:setWidth(2 * T.px(36) + 2 * T.px(220) + T.px(32))
            if k == "char" then r:setX(r._anchorRightEdge - r:getWidth()); r._lastSetX = r:getX() end
            frames(r, 5)
            got[k] = side(r)
            M[k].closeColumns(r, r._mainContent)
            frames(r, 5)
            check(su[1] .. " " .. k .. ", COLUMNS: closed, the grid as wide as before them", side(r) == s1, s1 .. " now " .. side(r))
        end
        check(su[1] .. ", COLUMNS: two grids as wide in the Character window as in the World window", got.char == got.world, got.char .. " and " .. got.world)
        -- a crate on show alone, Ctrl-click another, then Ctrl-click the first: it is a pick and the container on show, one
        -- column of the two, and the grids hug as they did
        local r = fresh("world", true)
        r._containers, r._activeContainer = { { isFloor = true }, {}, {} }, 2
        W.column(r, r._mainContent, 3); frames(r, 5)
        W.column(r, r._mainContent, 2); frames(r, 5)
        local n = #r._mainContent._selectedContainers
        check(su[1] .. ", COLUMNS: the container on show picked too: two columns, whole cells", #r._mcSelected == 2 and n == 2
            and side(r) == ZeD.InventoryRenderer.hugInvW(side(r), 2, T.px(32), false), #r._mcSelected .. " picks, " .. n .. " columns, " .. side(r))
        -- (the same two as lists: the window no wider than for two, and pressed again, the pick alone gone, as wide still)
        r = fresh("world", false)
        r._containers, r._activeContainer = { { isFloor = true }, {}, {} }, 2
        W.column(r, r._mainContent, 3); frames(r, 5)
        local two = r:getWidth()
        W.column(r, r._mainContent, 2); frames(r, 5)
        check(su[1] .. ", COLUMNS: two lists, the one on show picked too: as wide as two", r:getWidth() == two, two .. " now " .. r:getWidth())
        W.column(r, r._mainContent, 2); frames(r, 5)
        check(su[1] .. ", COLUMNS: and with that pick gone again", r:getWidth() == two, two .. " now " .. r:getWidth())
        -- one column, that container a pick too: it is the one list, so a drag there is its width, on the next click and
        -- at the next opening
        for _, grid in ipairs({ false, true }) do
            local how = grid and " as a grid" or " as a list"
            r = fresh("world", grid); four(r)
            W.column(r, r._mainContent, 1); frames(r, 5)
            dragTo(r, 260)
            local s = side(r)
            local o = reopen(r)   -- (a small screen's fit can be narrower)
            check(su[1] .. ", COLUMNS: the one on show Ctrl-clicked alone, then dragged" .. how .. ": opened again, as wide",
                side(o) == (o._fitInvW and shown(o, T.px(o._fitInvW)) or s), s .. " now " .. side(o))
            r = fresh("world", grid); four(r)
            W.column(r, r._mainContent, 1); frames(r, 5)
            dragTo(r, 260)
            s = side(r)
            W.alone(r, r._mainContent, 2); frames(r, 5)
            check(su[1] .. ", COLUMNS: and a plain click on another container" .. how, side(r) == s, s .. " now " .. side(r))
        end
        -- (two, that one picked too, dragged so narrow that the other goes: the one list again, and its width kept)
        r = fresh("world", false); four(r)
        W.column(r, r._mainContent, 2); frames(r, 5)
        W.column(r, r._mainContent, 1); frames(r, 5)
        dragTo(r, 230)
        local s = side(r)
        check(su[1] .. ", COLUMNS: dragged until the other column goes: one list, no pick left", #r._mcSelected == 0 and not r._mainContent._selectedContainers, #r._mcSelected .. " picks")
        r = reopen(r)
        check(su[1] .. ", COLUMNS: and opened again, as wide", side(r) == (r._fitInvW and T.px(r._fitInvW) or s), s .. " now " .. side(r))
    end

    -- CARD: columns with an item's card open
    for _, k in ipairs({ "char", "world" }) do
        for _, u in ipairs({ 372, 700 }) do
            for _, grid in ipairs({ false, true }) do
                local name = su[1] .. " " .. k .. (grid and " grid" or " list") .. " of " .. u .. ", CARD: "
                local function start(cols)
                    local r = fresh(k, grid); four(r)
                    if u ~= 372 then dragTo(r, u) end
                    local s = side(r)
                    for i = 1, cols do M[k].column(r, r._mainContent, i + 1); frames(r, 5) end
                    return r, s, edge(r)   -- (the edge with the columns open: three can need more room than it leaves them)
                end
                for _, how in ipairs({ "press", "pad" }) do
                    local r, s = start(1)
                    card(r, true)
                    tab(r, how); tab(r, how)
                    check(name .. "a tab opened and closed (" .. how .. "): the list as wide as before", side(r) == s, s .. " now " .. side(r))
                    r = reopen(r)
                    check(name .. "and opened again", side(r) == (r._fitInvW and shown(r, T.px(r._fitInvW)) or s), s .. " now " .. side(r))
                end
                local r, s, e = start(2)
                card(r, true)
                M[k].alone(r, r._mainContent, 3); frames(r, 5)
                card(r, false)
                check(name .. "a plain click on a container, the card closed: as wide as before", side(r) == s, s .. " now " .. side(r))
                if k == "char" then check(name .. "and the right edge in its place", edge(r) == e, e .. " now " .. edge(r)) end
                r, s, e = start(1)
                card(r, true)
                for _ = 1, 4 do M[k].column(r, r._mainContent, 3); frames(r, 5) end
                if k == "char" then check(name .. "columns opened and closed beside it: the right edge in its place", edge(r) == e, e .. " now " .. edge(r)) end
                r = start(0)
                card(r, true)
                M[k].column(r, r._mainContent, 2); frames(r)
                check(name .. "a column opened over it stays open", #r._mcSelected == 1 and #(r._mainContent._selectedContainers or {}) == 2, #r._mcSelected .. " picks")
            end
        end
        -- (a list hidden beside a tab, the window then dragged wider and that side rolled up: it comes down as the tab closes)
        local r = fresh(k, false)
        local s = side(r)
        tab(r, "press")
        M[k].listButton(r, r._mainContent); frames(r)
        r._rolled = true
        tab(r, "press")
        check(su[1] .. " " .. k .. ", HIDDEN: the tab closed on a side rolled up too: down, the list at its width", not r._rolled and side(r) == s, tostring(r._rolled) .. ", " .. s .. " now " .. side(r))
    end
end

-- SHUT: a wide list's columns are narrower than it. Closed at the screen's right edge, the window goes left for the list;
-- with no drawer open that is its place, and no later close or save takes it back
for _, su in ipairs(SETUPS) do
    setup(su)
    local w = fresh("world", false); four(w)
    dragTo(w, 700)
    W.column(w, w._mainContent, 2); frames(w, 5)
    w:setX(SW - w:getWidth()); frames(w, 2)
    W.alone(w, w._mainContent, 2); frames(w, 5)
    w:setX(ZeD.T.px(60)); frames(w, 2)
    local x = w:getX()
    tab(w, "press"); tab(w, "press")
    check(su[1] .. " world, SHUT: a tab opened and closed, the window where he put it", w:getX() == x, x .. " now " .. w:getX())
    w = reopen(w)
    check(su[1] .. " world, SHUT: and opened again", w:getX() == x, x .. " now " .. w:getX())
end

-- PUSHED OUT: an object's card beside three columns. A step reads the containers again, in another order (stepSim: the
-- window's own remap of its picks); the places the card's columns were kept by were other crates' then
do
    local pushed, pushedAll = 0, 0
    for _, su in ipairs(SETUPS) do
        setup(su)
        local T, name = ZeD.T, su[1] .. " world, PUSHED OUT: "
        local function start(picks, shown)
            local w = fresh("world", false)
            w._containers = {}
            for i, nm in ipairs({ "crate", "bag", "shelf", "fridge", "floor" }) do w._containers[i] = { inventory = nm, isFloor = nm == "floor" or nil } end
            w._activeContainer = shown or 1
            for _, ci in ipairs(picks or { 2, 3 }) do W.column(w, w._mainContent, ci); frames(w, 5) end
            return w
        end
        local function picks(w)
            local t = {}
            for i, ci in ipairs(w._mcSelected) do t[i] = tostring((w._containers[ci] or {}).inventory) end
            return table.concat(t, " ") .. ", on show " .. tostring(w._containers[w._activeContainer].inventory)
        end
        local function lists(w)
            local t = {}
            for i, ci in ipairs(w._mainContent._selectedContainers or {}) do t[i] = tostring((w._containers[ci] or {}).inventory) end
            return table.concat(t, " ")
        end
        local function object(w, on)
            w._drawerObject = on and { def = {} } or nil
            w._drawerMode, w._drawerOpen = on and "object" or nil, on or #w._mcSelected > 0
            frames(w)
        end
        local function step(w, order, locked)
            local old = w._containers
            local shown = old[w._activeContainer].inventory
            w._containers = {}
            for i, nm in ipairs(order) do
                w._containers[i] = { inventory = nm, isFloor = nm == "floor" or nil, locked = nm == locked or nil }
                if nm == shown then w._activeContainer = i end
            end
            ZeD_WorldWindow.stepSim(w, old)
            frames(w, 5)
        end
        local w = start()
        local was, on = picks(w), lists(w)
        local wide0 = w:getWidth()
        object(w, true)
        -- (353, A6: room for one list only. Every column goes, and every one comes back)
        if #w._mcSelected == 0 then
            pushedAll = pushedAll + 1
            local one = w:getWidth()
            object(w, false)
            check(name .. "none left beside the card, all back as it closes", picks(w) == was and lists(w) == on and w:getWidth() == wide0,
                was .. ", " .. wide0 .. " wide; now " .. picks(w) .. ", " .. w:getWidth())
            frames(w)
            check(name .. "... and they stay", picks(w) == was and lists(w) == on and w:getWidth() == wide0, picks(w) .. ", " .. w:getWidth())
            object(w, true)
            check(name .. "... the card again, the one list again", #w._mcSelected == 0 and w:getWidth() == one, picks(w) .. ", " .. w:getWidth())
            object(w, false)
            check(name .. "... and back again", picks(w) == was and w:getWidth() == wide0, picks(w) .. ", " .. w:getWidth())
            w = start()
            object(w, true); step(w, { "fridge", "shelf", "bag", "crate", "floor" }); object(w, false)
            check(name .. "none left, a step in between: the same ones back", picks(w) == was and lists(w) == on, picks(w))
            w = start()
            object(w, true); step(w, { "fridge", "stove", "crate", "shelf", "floor" }); object(w, false)
            check(name .. "none left, one out of reach: the other alone", picks(w) == "shelf, on show crate", picks(w))
            w = start()
            object(w, true); step(w, { "crate", "floor" }); object(w, false)
            check(name .. "none left, both out of reach: the one list", picks(w) == ", on show crate", picks(w))
            -- (C7) a turn to face another crate is no list he picked
            w = start()
            object(w, true); W.turn(w, 4); frames(w, 5); object(w, false)
            check(name .. "none left, a turn to another crate: the same ones back", picks(w) == was and lists(w) == on, picks(w))
            w = start({}); W.turn(w, 4)
            check(name .. "one list, a turn to another crate: it shows", picks(w) == ", on show fridge", picks(w))
            -- (an item's card in its place, looked at for longer than the wait)
            w = start()
            object(w, true)
            w._drawerObject, w._drawerItem, w._drawerMode, w._drawerOpen = nil, {}, "item", true
            for _ = 1, 10 do CLOCK = CLOCK + 500; frames(w, 2) end
            w._drawerItem, w._drawerMode, w._drawerOpen = nil, nil, false
            frames(w)
            check(name .. "none left, an item's card for five seconds: the same ones back", picks(w) == was and lists(w) == on, picks(w))
            w = start()
            object(w, true); W.alone(w, w._mainContent, 4); frames(w, 5); object(w, false)
            check(name .. "none left, another shown by hand beside the card: that one stays alone", picks(w) == ", on show fridge", picks(w))
            w = start()
            object(w, true); object(w, false)
            W.alone(w, w._mainContent, 1); frames(w, 5)
            check(name .. "all back and closed by hand: closed", picks(w) == ", on show crate", picks(w))
        end
        if #w._mcSelected == 1 then   -- (one of the two went: a screen with room for all three, or for one, has nothing to show here)
            pushed = pushed + 1
            object(w, false)
            check(name .. "back as the card closes", picks(w) == was and lists(w) == on, was .. "; now " .. picks(w))
            local wide = w:getWidth()
            for _, order in ipairs({ { "fridge", "shelf", "bag", "crate", "floor" }, { "bag", "shelf", "crate", "floor" }, { "stove", "crate", "fridge", "bag", "shelf", "floor" } }) do
                w = start()
                object(w, true); step(w, order); object(w, false)
                check(name .. "a step to " .. table.concat(order, " ") .. ": the same ones back", picks(w) == was and lists(w) == on and w:getWidth() == wide,
                    was .. ", " .. wide .. " wide; now " .. picks(w) .. ", " .. w:getWidth())
            end
            -- (the first pick is the one that goes)
            w = start()
            object(w, true); step(w, { "fridge", "stove", "crate", "shelf", "floor" }); object(w, false)
            check(name .. "that one out of reach: no other in its place", picks(w) == "shelf, on show crate", picks(w))
            w = start()
            object(w, true); step(w, { "fridge", "bag", "crate", "shelf", "floor" }, "bag"); object(w, false)
            check(name .. "that one locked: left out", picks(w) == "shelf, on show crate", picks(w))
            -- (four, the one on show picked too, so a column already: counted twice, they had room for four and not for
            -- the five it made)
            w = start({})
            w:setX(SW - T.px(36) - T.px(36) - T.px(840)); frames(w, 2)
            for _, ci in ipairs({ 1, 2, 3, 4 }) do W.column(w, w._mainContent, ci); frames(w, 5) end
            was, on = picks(w), lists(w)
            object(w, true)
            local left = #w._mcSelected
            object(w, false)
            check(name .. "four, the one on show picked too: all back", was == "crate bag shelf fridge, on show crate" and left == 1
                and picks(w) == was and lists(w) == on, left .. " left of " .. was .. "; now " .. picks(w))
            -- (the columns closed by hand beside the card, others picked: his own from then on)
            w = start()
            object(w, true)
            W.alone(w, w._mainContent, 4); frames(w, 5)
            W.column(w, w._mainContent, 3); frames(w, 5)
            object(w, false)
            W.column(w, w._mainContent, 1); frames(w, 5)
            check(name .. "the columns closed by hand, others picked: none comes back uninvited", picks(w) == "shelf crate, on show fridge", picks(w))
        end
    end
    check("PUSHED OUT: a screen where the card pushes one out", pushed > 0, pushed)
    check("PUSHED OUT: a screen where the card pushes all out", pushedAll > 0, pushedAll)
end

-- ONE: one column, the first container hidden beside one pick
for _, su in ipairs(SETUPS) do
    setup(su)
    for _, k in ipairs({ "char", "world" }) do
        local name = su[1] .. " " .. k .. ", ONE: "
        local function start()
            local w = fresh(k, false); four(w)
            if k == "world" then w._activeContainer = 4 end   -- (the floor on show, as main is in the Character window)
            return w, w._activeContainer
        end
        local w, first = start()
        local s, e = side(w), edge(w)
        M[k].column(w, w._mainContent, 2); frames(w, 5)
        M[k].column(w, w._mainContent, first); frames(w, 5)
        check(name .. "one column, as wide as the list", #w._mcSelected == 1 and #w._mainContent._selectedContainers == 1 and side(w) == s, side(w))
        card(w, true)
        dragTo(w, 220); dragTo(w, 280)
        check(name .. "beside a card, dragged in and out again: as wide as he left it, the other edge in its place",
            side(w) == ZeD.T.px(280) and edge(w) == e, ZeD.T.px(280) .. " at " .. e .. ", now " .. side(w) .. " at " .. edge(w))
        local s1 = side(w)
        card(w, false)
        check(name .. "the card closed, the same", side(w) == s1 and edge(w) == e, s1 .. " at " .. e .. ", now " .. side(w) .. " at " .. edge(w))
        if k == "world" then w:setX(ZeD.T.px(20)); frames(w, 2); e = edge(w) end   -- (more than half the screen to go out in)
        drag(w, (k == "char") and -w:getX() or SW - w:getX() - w:getWidth())
        s1 = side(w)
        check(name .. "dragged out as far as it goes, no wider than the one list", w:getWidth() <= w._maxWinW, w:getWidth() .. " of " .. w._maxWinW)
        M[k].alone(w, w._mainContent, 3); frames(w, 5)
        check(name .. "and a plain click on another container, as wide", side(w) == s1 and edge(w) == e, s1 .. " at " .. e .. ", now " .. side(w) .. " at " .. edge(w))
        w, first = start()
        M[k].column(w, w._mainContent, 2); frames(w, 5)
        card(w, true)
        M[k].column(w, w._mainContent, first); frames(w, 5)
        card(w, false)
        check(name .. "two columns beside a card, one hidden, the card closed: as wide as the list", side(w) == s, s .. " now " .. side(w))
    end
end

-- CARD: a column opened over a card, the World window at any place: what it gives with no card open
for _, su in ipairs(SETUPS) do
    setup(su)
    for _, u in ipairs({ 200, 372 }) do
        for tenth = 0, 10, 2 do
            local got = {}
            for i = 1, 2 do
                local w = fresh("world", false); four(w)
                dragTo(w, u)
                w:setX(math.floor((SW - w:getWidth()) * (tenth == 10 and 9 or tenth) / 10)); frames(w, 2)
                if i == 2 then card(w, true) end
                W.column(w, w._mainContent, 2); frames(w)
                got[i] = #w._mcSelected .. " picks, " .. w:getWidth() .. " wide at " .. w:getX()
            end
            check(su[1] .. " world list of " .. u .. ", CARD: a column opened over it, the window " .. (tenth == 10 and 9 or tenth) .. " tenths across: as with no card", got[1] == got[2], got[1] .. "; over a card " .. got[2])
        end
    end
end

-- WIDEST: the left edge dragged out further than the half screen, beside a tab and with none
for _, su in ipairs(SETUPS) do
    setup(su)
    for _, k in ipairs({ "char", "world" }) do
        for _, open in ipairs({ false, true }) do
            local w = fresh(k, false)
            dragTo(w, 260)
            w:setX(SW - w:getWidth()); frames(w, 2)
            if open then tab(w, "press") end
            local right = w:getX() + w:getWidth()
            drag(w, -w:getX(), "w")
            check(su[1] .. " " .. k .. (open and ", a tab open" or "") .. ", WIDEST: the left edge dragged out, the right one in its place",
                w:getX() + w:getWidth() == right and w:getWidth() == w._maxWinW, right .. " now " .. w:getX() + w:getWidth() .. ", " .. w:getWidth() .. " wide")
        end
    end
end

-- CORNER: narrow and low, against the screen's right edge and foot
for _, su in ipairs(SETUPS) do
    setup(su)
    for _, k in ipairs({ "char", "world" }) do
        local w = fresh(k, false)
        dragTo(w, 200)
        drag(w, 0, "s")   -- (a drag leaves the size a whole number of its own)
        w:setHeight(ZeD.T.px(300))
        w:setX(SW - w:getWidth()); w:setY(SH - w:getHeight()); frames(w, 2)
        local x, y = w:getX(), w:getY()
        w = reopen(w)
        check(su[1] .. " " .. k .. ", CORNER: opened again where it was", math.abs(w:getX() - x) <= 1 and math.abs(w:getY() - y) <= 1,
            x .. ", " .. y .. " now " .. w:getX() .. ", " .. w:getY())
    end
end

-- SPLIT: two parts side by side, the Character window of the second near its part's left edge
for _, su in ipairs(SETUPS) do
    setup(su)
    local half = math.floor(SW / 2)
    local w = fresh("char", false); four(w)
    ZeD.splitWindows, ZeD.playerRect = true, function(p) return p * half, 0, half, SH end
    w.playerNum = 1
    dragTo(w, 200)
    w:setX(half + ZeD.T.px(10)); frames(w, 2)
    C.column(w, w._mainContent, 2); frames(w, 5)
    check(su[1] .. ", SPLIT: two columns, in the player's own part", #w._mcSelected == 1 and w:getX() == half, half .. " now " .. w:getX())
    ZeD.splitWindows, ZeD.playerRect = nil, nil
end

-- ANY: steps in no order. The list's width is what the last drag that moved it left (never under a list's least), and
-- every step that ends with no tab open shows it: a list at that width, a grid at the whole cells it holds
local seed = 7
local function rnd(n) seed = (seed * 16807) % 2147483647; return seed % n + 1 end
for _, su in ipairs(SETUPS) do
    setup(su)
    local T = ZeD.T
    for _, k in ipairs({ "char", "world" }) do
        local w = fresh(k, false)
        local px = side(w)
        local bad, at, log = 0, "", {}
        for step = 1, 100 do
            local act = rnd(10)
            if act <= 3 then
                local b4 = side(w)
                drag(w, rnd(301) - 151, (act == 3) and "se" or nil)
                -- (a list hidden beside a tab has no width to give, and the width it has anyway is no new one)
                if side(w) ~= b4 and w._invDrawerOpen and side(w) ~= shown(w, px) then px = math.max(side(w), T.px(200)) end
            elseif act == 4 then tab(w, "press")
            elseif act == 5 then tab(w, "loot")
            elseif act == 6 then tab(w, "pad")
            elseif act == 7 then w.grid = not w.grid; frames(w, 5)
            elseif act == 8 then
                w = reopen(w)
                -- (a small screen's fit: wider than leaves room for a full card, it opens at the width that does)
                if w._fitInvW then px = math.min(px, T.px(w._fitInvW)) end
            elseif act == 9 then w:setWindowShaded(true); frames(w, 5); w:setWindowShaded(false); frames(w, 5)
            elseif act == 10 then if w._drawerOpen then M[k].listButton(w, w._mainContent); frames(w) end
            end
            log[#log + 1] = act
            if not w._drawerOpen and side(w) ~= shown(w, px) then
                bad = bad + 1
                if at == "" then at = "step " .. step .. " (" .. act .. ", after " .. table.concat(log, " ", math.max(1, #log - 6)) .. "): " .. side(w) .. ", not " .. shown(w, px) end
                px = math.max(side(w), T.px(200))
            end
        end
        check(su[1] .. " " .. k .. ", ANY: always the width of the last drag", bad == 0, bad .. " of 100, first at " .. at)
    end
end

print("window_width_keep_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
