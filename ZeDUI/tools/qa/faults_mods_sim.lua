-- ZeDUI/tools/qa/faults_mods_sim.lua  (Dec 22 2026, Build): the Mods screen's faults (QA's hunt, c32, c33, c36 and c37),
-- with no game running. Each case is played twice: on the files as they were (commit e4cc515d2, by "git show"), where
-- the fault shows, and on the ones here, where it is gone; and the ordinary case beside it. A click is pressed on one
-- frame and let go on a later one.
-- What it can't show: the pictures, and whether Kahlua reads a pattern as Lua does (kahlua_guard.py).
-- Run from the repo root:  lua51 ZeDUI/tools/qa/faults_mods_sim.lua [path to the game's ModSelector folder]
-- It prints FAIL lines and a last line "faults_mods_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]faults_mods_sim%.lua$", "")
local GAME = arg and arg[1] or "E:/Project Zomboid/steamapps/common/ProjectZomboid/media/lua/client/OptionScreens/ModSelector"
local OLD = "e4cc515d2"
local DIR = "42/media/lua/client/ZeD/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(s) print("-- " .. s) end
local function noop() end
local function readAll(p) local f = io.open(p, "rb"); if not f then return nil end local s = f:read("*a"); f:close(); return s end
local function gitOld(rel)
    local p = io.popen("git show " .. OLD .. ":" .. rel, "rb")
    local s = p and p:read("*a") or ""
    if p then p:close() end
    return s ~= "" and s or nil
end
local kept = {}
local function srcOf(which, name)
    local k = which .. name
    if not kept[k] then
        local s = which == "old" and gitOld(DIR .. name) or readAll(ROOT .. DIR .. name)
        kept[k] = (assert(s, name):gsub("\r\n", "\n"))
    end
    return kept[k]
end
-- (the stable line has no Sort and no page finder yet: the parts on them are for 1.2, and its old files are not this commit's)
local TWELVE = readAll(ROOT .. DIR .. "ZeD_ModKinds.lua") ~= nil
local HAVE_OLD = TWELVE and gitOld(DIR .. "ZeD_ModOrder.lua") ~= nil
if not HAVE_OLD then print("faults_mods_sim: the files of " .. OLD .. " are not in this copy of the repo: only the new ones run") end
local msrc, osrc = readAll(GAME .. "/ModSelectorModel.lua"), readAll(GAME .. "/ModLoadOrderPanel.lua")
if not (msrc and osrc) then print("faults_mods_sim: the game's ModSelector files are not in " .. GAME); os.exit(1) end
osrc = osrc:gsub("\r\n", "\n")

local function between(src, a0, b0)
    local a = assert(src:find(a0, 1, true), a0)
    return src:sub(a, assert(src:find(b0, a, true), b0) - 1)
end
local FOCUS, MENU = srcOf("new", "Input/FocusManager.lua"), srcOf("new", "ZeD_MainMenu.lua")

-- ---------------------------------------------------------------------------
-- ONE WORLD: its own globals, the mods asked for, one Mods screen
-- mods: { id = { req = {}, before = {}, after = {} } }; running: the list the menu runs
-- ---------------------------------------------------------------------------
local function world(which, mods, running)
    local E = setmetatable({}, { __index = _G })
    E._G = E
    local W = { E = E, which = which, clock = 100000, FILES = {}, DISK = {}, saved = {}, said = {}, popups = {}, lists = {}, down = {} }
    local function jarr(t)
        t = t or {}
        return { size = function() return #t end, get = function(_, i) return t[i + 1] end,
                 clear = function() for i = #t, 1, -1 do t[i] = nil end end, add = function(_, v) t[#t + 1] = v end, _t = t }
    end
    -- (the game's rawget goes on to the metatable when the table has no such key: KahluaTableImpl.rawget)
    E.rawget = function(t, k)
        while type(t) == "table" do
            local v = rawget(t, k)
            if v ~= nil then return v end
            t = getmetatable(t)
        end
        return nil
    end
    local function newActive(ids)
        local a = { list = jarr(ids or {}), maps = jarr({}) }
        function a:getMods() return self.list end
        function a:getMapOrder() return self.maps end
        function a:isModActive(id) for _, x in ipairs(self.list._t) do if x == id then return true end end return false end
        function a:setModActive(id, on)
            local t = self.list._t
            if on then if not self:isModActive(id) then t[#t + 1] = id end
            else for i = #t, 1, -1 do if t[i] == id then table.remove(t, i) end end end
        end
        function a:copyFrom(o) self.list:clear(); for _, x in ipairs(o.list._t) do self.list:add(x) end end
        a.checkMissingMods, a.checkMissingMaps = noop, noop
        return a
    end
    W.run = {}
    local def = {}
    for i, id in ipairs(running) do W.run[i], def[i] = id, id end
    W.lists.default, W.lists.currentGame, W.lists.serversettings = newActive(def), newActive({}), newActive({})
    E.ActiveMods = { getById = function(id) return W.lists[id] end, requiresResetLua = function(a)
        return table.concat(a.list._t, ";") ~= table.concat(W.run, ";")
    end }
    E.getActivatedMods = function() return jarr(W.run) end
    local function reader(s) local i = 0; return { readLine = function() i = i + 1; return s[i] end, close = noop } end
    local function linesOf(buf) local out = {}; for l in table.concat(buf):gmatch("([^\n]*)\n") do out[#out + 1] = l end return out end
    E.getFileReader = function(n) return W.FILES[n] and reader(W.FILES[n]) or nil end
    E.getFileWriter = function(n)
        local buf = {}
        return { write = function(_, t) buf[#buf + 1] = t end, close = function() W.FILES[n] = linesOf(buf) end }
    end
    E.iter = function(t) local i = 0; return function() i = i + 1; if t[i] then return i, t[i] end end end
    -- (the game's own file of favorites and profiles)
    W.cfg = {}
    E.GameFile = { MOD_LIST_SETTINGS = { lines = function() return W.cfg end, writer = function()
        local buf = {}
        return { write = function(_, t) buf[#buf + 1] = t end, close = function() W.cfg = linesOf(buf) end }
    end } }
    E.luautils = { split = function(s, sep) local t = {} for x in string.gmatch(s, "([^" .. sep .. "]+)") do t[#t + 1] = x end return t end,
                   stringStarts = function(s, p) return s:sub(1, #p) == p end }
    E.table = setmetatable({ wipe = function(t) for k in pairs(t) do t[k] = nil end end }, { __index = table })
    E.string = setmetatable({ sort = function(a, b) return a > b end }, { __index = string })   -- (the game's: true when a comes after b)
    E.SandboxOptions = { isValidPresetName = function(n) return n ~= "" end }
    E.MapGroups = { new = function() return { createGroups = noop, checkMapConflicts = function() return false end, getAllMapsInOrder = function() return jarr({}) end } end }
    E.getText = function(k) return k end
    E.getTextOrNull = function() return nil end
    E.Translator = { getLanguage = function() return { name = function() return "EN" end } end }
    E.require = noop
    W.on = {}
    E.Events = setmetatable({}, { __index = function(t, k)
        local e = { Add = function(f) W.on[k] = W.on[k] or {}; table.insert(W.on[k], f) end, Remove = noop }
        rawset(t, k, e)
        return e
    end })
    function W.fire(k) for _, f in ipairs(W.on[k] or {}) do f() end end
    E.getTimestampMs = function() return W.clock end
    E.getTimestamp = function() return math.floor(W.clock / 1000) end
    E.getCore = function() return { getVersion = function() return "42.23.0 x" end, getOptionModsEnabled = function() return true end, ResetLua = noop } end
    E.fileExists = function() return false end
    E.getMapFoldersForMod = function() return jarr({}) end
    -- (a Linux disk: a folder is only there under its own name)
    E.listFilesInModDirectory = function(id, dir)
        local t = {}
        for k in pairs(W.DISK[id] or {}) do
            local d, n = k:match("^(.*)/([^/]+)$")
            if d == dir then t[#t + 1] = n end
        end
        table.sort(t)
        return jarr(t)
    end
    E.getModFileReader = function(id, path) local s = W.DISK[id] and W.DISK[id][path]; return s and reader(s) or nil end
    W.lua = {}
    E.getLoadedLuaCount = function() return #W.lua end
    E.getLoadedLua = function(i) return W.lua[i + 1] end
    E.getScriptManager = function() return setmetatable({}, { __index = function() return function() return jarr({}) end end }) end
    E.getSteamModeActive = function() return false end
    E.manipulateSavefile = function(folder) W.saved[folder] = table.concat(W.lists.currentGame.list._t, ",") end
    E.saveModsFile = function() W.savedOwn = table.concat(W.lists.default.list._t, ",") end
    E.LoadGameScreen = { instance = { onSavefileModsChanged = noop, setVisible = noop } }
    E.NewGameScreen = { instance = { setVisible = noop } }
    E.MainScreen = { instance = { delay = 0, bottomPanel = { setVisible = noop, isVisible = function() return false end } } }
    E.isMouseButtonDown = function(b) return W.down[b] == true end
    E.getMouseX, E.getMouseY = function() return W.mx or 0 end, function() return W.my or 0 end
    E.isCtrlKeyDown, E.isShiftKeyDown = function() return false end, function() return false end
    E.ModSelector = {}
    W.infos = {}
    function W.install(id, d)
        local dir = "D:/Steam/" .. id
        W.infos[id] = {
            getId = function() return id end, getName = function() return id end, getIcon = function() return "" end, getCategory = function() return "" end,
            getRequire = function() return jarr(d.req or {}) end, getIncompatible = function() return nil end,
            isAvailable = function() return true end, isAvailableSelf = function() return true end,
            getLoadAfter = function() return d.after and jarr(d.after) or nil end, getLoadBefore = function() return d.before and jarr(d.before) or nil end,
            getVersionMin = function() return nil end, getVersionMax = function() return nil end, getWorkshopID = function() return "" end,
            getVersionDir = function() return dir .. "/42" end, getCommonDir = function() return dir .. "/common" end, getDir = function() return dir end,
            getDescription = function() return "" end, getAuthors = function() return "" end, getUrl = function() return "" end,
            getPacks = function() return jarr({}) end, getTileDefs = function() return jarr({}) end,
        }
    end
    for id, d in pairs(mods) do W.install(id, d) end
    E.getModInfoByID = function(id) return W.infos[id] end
    E.getModDirectoryTable = function() local t = {}; for id in pairs(W.infos) do t[#t + 1] = id end; table.sort(t); return t end
    E.getModInfo = function(dir) return W.infos[dir] end
    -- ZeD as these files need it
    local color = { r = 1, g = 1, b = 1, a = 1 }
    local quiet = { __index = function() return noop end }
    local MM = setmetatable({ U = { STACK_PAD = 8 }, ctx = {}, view = "mods", root = { isVisible = function() return true end },
        now = function() return W.clock end, fontH = function() return 14 end, textW = function(_, s) return #tostring(s) * 7 end, bandH = function() return 40 end,
        gamepad = function() return W.pad == true end, rowLook = function() return false end, wheel = noop, _modsWheelBase = false,
        openPopup = function(id, items, anchor) W.popups[#W.popups + 1] = { id = id, items = items, anchor = anchor } end,
    }, quiet)
    MM.ui = setmetatable({ plain = function(s) return s end, placeOnTube = function() return 1000, 700 end }, quiet)
    E.ZeD = {
        MainMenu = MM,
        tr = function(k, ...) local p = { k } for _, v in ipairs({ ... }) do p[#p + 1] = tostring(v) end return table.concat(p, "|") end,
        textCase = function(s) return s end, btnCase = function(s) return s end,
        T = setmetatable({ px = function(v) return v end, checkboxSz = 12, scale = 1, buttonH = 20, titleBarH = 24, tabH = 20, hair = 1, sp = { tabPadX = 8, tabGap = 4, scrollbarW = 8 }, labels = {}, labelsText = {} }, { __index = function() return color end }),
        Font = { sdf = { head = { face = 64 } } }, Text = { draw = noop, height = function() return 20 end },
        Atoms = setmetatable({ truncateText = function(t) return t end, wrapText = function(s) return { s } end,
                               frame = function(_, _, _, _, _, _, _, t) W.thick = (W.thick or 0) + (t == 2 and 1 or 0) end }, quiet),
        Molecules = setmetatable({ buttonW = function(s) return #tostring(s) * 7 + 12 end }, quiet), Surface = setmetatable({}, quiet), PxIcon = setmetatable({}, quiet),
        Help = setmetatable({}, quiet), MouseTick = { down = function() return W.down[0] == true end },
        LABELS = {}, ModOptionsOwners = {}, VanillaLua = { list = "client/isui/isinventorypane.lua", build = "42.23" },
        Compat = { fileReader = function(n) return E.getFileReader(n) end, fileWriter = function(n) return E.getFileWriter(n) end },
    }
    E.ZeD_Window = { prerender = noop, render = noop }
    E.ZeD_MMWindow = {
        derive = function(self) local k = {}; k.__index = k; return setmetatable(k, { __index = self }) end, onShow = noop,
        joyA = function(self) for _, b in ipairs(self._specs) do if b.id == self.focusId and b.fn then b.fn(); return end end end,
        joyDir = noop,
    }
    E.ZeD_MMOptions = { nudge = function() W.nudged = (W.nudged or 0) + 1; return true end }
    local function run(src, name) local f = assert(loadstring(src, "@" .. which .. ":" .. name)); setfenv(f, E); f() end
    W.runSrc = run
    -- (a pane's scroll by controller: the menu's own lines and the focus code's, the same for both)
    E.ZeD.Input = { Focus = {} }
    run("local Focus = ZeD.Input.Focus\n" .. between(FOCUS, "function Focus.scrollView(", "-- a stop's scrollView, read"), "FocusManager.lua")
    run("local MM = ZeD.MainMenu\n" .. between(MENU, "function MM.paneView(", "-- ---------------------------------------------------------------------------\n-- CONTROLS ON THE LIBRARY"), "ZeD_MainMenu.lua")
    run(msrc, "ModSelectorModel.lua")
    -- (the Options window's palette: its own lines)
    local opts = srcOf(which, "ZeD_MainMenuOptions.lua")
    run("local MM = ZeD.MainMenu\n" .. between(opts, "local PALETTE = {", "\nend\n") .. "\nend\n"
        .. between(opts, "function ZeD_MMOptions:openPalette(r, anchor)", "-- the palette draws over the window"), "ZeD_MainMenuOptions.lua")
    for _, f in ipairs({ "ZeD_ModOrder.lua", "ZeD_ModFolders.lua", "ZeD_ModKinds.lua", "ZeD_ModScan.lua", "ZeD_ModPicks.lua", "ZeD_ModSettings.lua",
                         "ZeD_ModSafety.lua", "ZeD_ModReset.lua", "ZeD_ModFiles.lua", "ZeD_MainMenuMods.lua", "ZeD_MainMenuModsOrder.lua",
                         "ZeD_MainMenuModsFolders.lua", "ZeD_MainMenuModsSeps.lua", "ZeD_MainMenuModsPanes.lua", "ZeD_MainMenuModsFiles.lua" }) do
        if TWELVE or readAll(ROOT .. DIR .. f) then run(srcOf(which, f), f) end
    end
    -- the game's list, and the screen over it
    local m = E.ModSelector.Model:new({ updateView = noop })
    E.ModSelector.instance = { model = m }
    local s = setmetatable({}, { __index = E.ZeD_MMMods })
    s.filter, s.sort, s.page, s.hideInc, s.confirm = "all", "name", "list", false, false
    local function entry() local t = ""; return { getInternalText = function() return t end, getText = function() return t end, setText = function(_, v) t = v end,
        isFocused = function() return false end, unfocus = noop, focus = noop, setVisible = noop } end
    s.find, s.field, s.pfind = entry(), entry(), entry()
    s.width, s.height = 1000, 700
    s.drawText, s.drawRect, s.drawRectBorder, s.setStencilRect, s.clearStencilRect = noop, noop, noop, noop, noop
    s.getAbsoluteX, s.getAbsoluteY = function() return 0 end, function() return 0 end
    s.footerHeight = function() return 20 end
    s.drawDetail, s.drawProfiles, s.buildStrip = noop, noop, noop
    s.drawList = function(self, x, y, w, h) self._list = { x = x, y = y, w = w, h = h } end
    s.drawOrder = function(self, x, y, w, h) self._list = { x = x, y = y, w = w, h = h }; self:orderView() end
    s._hits, s._specs, s.scroll, s.dscroll = {}, {}, 0, 0
    s.say = function(self, t) W.said[#W.said + 1] = t; return E.ZeD_MMMods.say(self, t) end
    MM.root.modsWin = s
    W.m, W.s = m, s
    -- one drawn frame
    function W.frame() W.clock = W.clock + 8; s:prerender(); s:drawPalette() end
    -- the screen opened on a list: the flags as each way in sets them, then the show, then the first frame
    function W.open(kind, ids)
        m.isNewGame, m.loadGameFolder, m.isServerSettingsMods = false, nil, false
        local list = {}
        for i, id in ipairs(ids or {}) do list[i] = id end
        if kind == "save" then m.loadGameFolder = "S1"; W.lists.currentGame = newActive(list)
        elseif kind == "new" then m.isNewGame = true; W.lists.currentGame = newActive(list)
        elseif kind == "server" then
            m.isServerSettingsMods, m.serverSettingsMods = true, newActive(list)
            m.serverSettingsFinishFunc = function(r) local t = {} for i, e in ipairs(r) do t[i] = e.modID end W.serverGot = table.concat(t, ",") end
        end
        s:onShow()
        m:reloadMods()
        s.filter, s.sort = "all", W.sort or "name"
        W.frame()
    end
    -- the right button pressed at x, y on one frame and let go on the next: the glass passes the click on then
    function W.rclick(x, y)
        W.mx, W.my = x, y
        W.down[1] = true
        W.frame()
        W.down[1] = nil
        W.frame()
        W.popups = {}
        local r = s:rightClick(x, y)
        return W.popups[#W.popups], r
    end
    local function hitOf(id) for i = #s._hits, 1, -1 do if s._hits[i].id == id then return s._hits[i] end end end
    -- the left button on a drawn thing, the same way
    function W.clickHit(id)
        local b = assert(hitOf(id), "no " .. id)
        W.mx, W.my = b.x + 2, b.y + 2
        W.down[0] = true
        W.frame()
        W.down[0] = nil
        W.frame()
        assert(hitOf(id), "gone at the press: " .. id).fn()
    end
    function W.order() return table.concat(m:getActiveMods():getMods()._t, ",") end
    return W
end

--- fn on the old files (its answer handed to oldOk, where the fault shows) and on the new
local function both(name, mods, running, fn, oldOk, newOk)
    if HAVE_OLD then
        local ok, r = pcall(fn, world("old", mods, running))
        check(name .. ": the fault, on the old files", ok and oldOk(r), r)
    end
    local ok, r = pcall(fn, world("new", mods, running))
    check(name .. ": gone", ok and newOk(r), r)
end
--- the ordinary case: the same answer from both
local function same(name, mods, running, fn, want)
    if HAVE_OLD then
        local ok, r = pcall(fn, world("old", mods, running))
        check(name .. ": on the old files", ok and r == want, r)
    end
    local ok, r = pcall(fn, world("new", mods, running))
    check(name .. ": still so", ok and r == want, r)
end
local function is(v) return function(r) return r == v end end
local ABX = { A = {}, B = {}, X = {}, C = {} }
local ABCD, ON4 = { A = {}, B = {}, C = {}, D = {} }, { "A", "B", "C", "D" }

-- ---------------------------------------------------------------------------
section("c32-B1: Discard changes keeps the order of the list that is shown")
do
    local function discardOn(kind) return function(W)
        W.open(kind, { "X", "B", "A" })
        W.s:toggle(W.m.mods.B, true)
        assert(W.s:changed(), "nothing changed")
        W.s:discard()
        if kind == "save" then return W.saved.S1 elseif kind == "server" then return W.serverGot end
        return table.concat(W.lists.currentGame.list._t, ",")
    end end
    for _, k in ipairs({ "save", "server", "new" }) do
        both(k .. " list X, B, A over a menu running A, B", ABX, { "A", "B" }, discardOn(k), is("A,B,X"), is("X,B,A"))
    end
    same("Undo changes on the player's own list, moved, left and opened again", ABX, { "A", "B", "X" }, function(W)
        W.open()
        W.s:saveOrder({ "B", "A", "X" })
        W.open()
        W.s:revert()
        return W.order()
    end, "A,B,X")
    same("Discard on the player's own list", ABX, { "A", "B", "X" }, function(W)
        W.open()
        W.s:toggle(W.m.mods.A, true)
        W.s:discard()
        return W.savedOwn
    end, "A,B,X")
end

section("c32-B3: a right-click with Sort by kind")
if TWELVE then
    local KINDS = { A = "map", B = "map", C = "vehicle", D = "vehicle", E = "vehicle" }
    local mods = { A = {}, B = {}, C = {}, D = {}, E = {} }
    local function at(y, sort) return function(W)
        W.sort = sort or "kind"
        for id, k in pairs(KINDS) do W.E.ZeD.ModKinds.kinds[id] = k end
        W.open()
        local L = W.s._list
        local p, r = W.rclick(L.x + 60, L.y + y)
        if not p then return "no menu " .. tostring(r) end
        return tostring(W.s.focusId)
    end end
    -- (a heading of 30, A, B at 42 each, a heading, then C at 144, D, E)
    both("a press on C, low", mods, {}, at(175), is("mrow:E"), is("mrow:C"))
    both("a press on A, low", mods, {}, at(60), is("mrow:B"), is("mrow:A"))
    both("a press on the second heading", mods, {}, at(130), is("mrow:D"), is("no menu false"))
    same("A to Z has no headings: a press on the third row", mods, {}, at(90, "name"), "mrow:C")
end

section("c32-B4: a download ends while the screen is up")
do
    local function visit(W)
        W.cfg = { "!fav!:C;" }
        W.open()
        W.s:toggle(W.m.mods.A, true)
        W.s:toggleFav(W.m.mods.B)
        W.s:toggleFav(W.m.mods.C)
        W.install("New1", {})
        W.fire("OnModsModified")
        W.frame()
        local m = W.m
        return table.concat({ "changed " .. tostring(W.s:changed()), "B " .. tostring(m.mods.B.favorite ~= nil), "C " .. tostring(m.mods.C.favorite ~= nil),
                              "new " .. tostring(m.mods.New1 ~= nil) }, ", ")
    end
    both("A off, B starred, C's star taken", ABX, { "A", "B" }, visit, is("changed false, B false, C true, new true"), is("changed true, B true, C false, new true"))
    both("Undo changes after it", ABX, { "A", "B" }, function(W) visit(W); W.s:revert(); return W.order() end, is("B"), is("A,B"))
    same("nothing changed before it", ABX, { "A", "B" }, function(W)
        W.open()
        W.fire("OnModsModified")
        W.frame()
        return tostring(W.s:changed()) .. " " .. W.order()
    end, "false A,B")
end

-- ---------------------------------------------------------------------------
-- the load order page: separators over the list
local function orderPage(W, kind, ids)
    W.open(kind, ids)
    W.s:enterOrder("order")
    W.frame()
end
local function sepOver(W, id, name) W.s:orderSelect(id); W.s:sepNew(name); W.frame(); return W.s.oSepSel end
local function pressRow(W, want)
    for _, e in ipairs(W.s:orderView().ents) do
        if want(e) then local L = W.s._list; return W.rclick(L.x + 60, L.y + e.y - W.s.scroll + 5) end
    end
end
local function row(id) return function(e) return e.k == "row" and e.id == id end end

section("c33-B1: a right-click with a separator picked")
do
    both("a separator picked, then a mod's row pressed", ABCD, ON4, function(W)
        orderPage(W)
        sepOver(W, "C", "Maps")
        local p = pressRow(W, row("D"))
        return p.id .. " " .. p.items[1].text .. " " .. tostring(W.s.oSepSel ~= nil)
    end, is("sepRow Maps true"), is("orderRow D false"))
    both("a dimmed row picked first", ABCD, ON4, function(W)
        orderPage(W)
        sepOver(W, "C", "Maps")
        W.s:sepBox(W.s.oSepSel)
        W.s:heldSelect("C")
        local p = pressRow(W, row("A"))
        return p.id .. " " .. p.items[1].text
    end, is("sepHeld C"), is("orderRow A"))
    same("the separator's own row", ABCD, ON4, function(W)
        orderPage(W)
        local uid = sepOver(W, "C", "Maps")
        W.s:orderSelect("A")
        local p = pressRow(W, function(e) return e.k == "sep" end)
        return p.id .. " " .. p.items[1].text .. " " .. tostring(W.s.oSepSel == uid)
    end, "sepRow Maps true")
end

section("c33-B2: the palette with a controller")
do
    local WHITE = { r = 1, g = 1, b = 1 }   -- (555: the first swatch)
    local function pick(how) return function(W)
        W.open()
        W.pad = how ~= "mouse" and how ~= "out"
        local r = { kind = "color", control = { backgroundColor = WHITE } }
        local spec = { id = "mopt:1", x = 100, y = 100, w = 40, h = 20, optEntry = { r = r }, fn = function() W.s:openPalette(r, { x = 100, y = 100, w = 40, h = 20 }) end }
        W.s.drawDetail = function(self) self._specs[#self._specs + 1] = spec end
        W.s.focusId = "mopt:1"
        W.s.sel = "A"
        W.frame()
        W.s:joyA()
        W.frame()
        if how == "pad" then
            W.s:joyDir("right"); W.frame()
            W.s:joyDir("down"); W.frame()
            W.s:joyX(); W.s:joyY(); W.s:joyBumper(1)
            assert(W.which == "old" or (W.s.page == "list" and not W.m.mods.A.favorite and W.s.filter == "all"), "a button reached the list")
            W.s:joyA(); W.frame()
        elseif how == "every" then
            -- (every swatch: the color under the cursor is the one A takes)
            local off = {}
            for i = 1, 84 do
                W.s:openPalette(r, { x = 100, y = 100, w = 40, h = 20 })
                W.s._palette.at = i
                local under = {}
                local rect = W.s.drawRect
                W.s.drawRect = function(self, x, y, w, h, a, cr, cg, cb) under[#under + 1] = { cr, cg, cb } end
                W.s:drawPalette()
                W.s.drawRect = rect
                local u = under[#under - 84 + i]
                W.s:joyA()
                local c = r.control.backgroundColor
                if not (u[1] == c.r and u[2] == c.g and u[3] == c.b) then off[#off + 1] = i end
            end
            return #off .. " differ, the first at " .. tostring(off[1])
        elseif how == "out" then
            W.mx, W.my, W.down[0] = 900, 600, true; W.frame()
            W.down[0] = nil; W.frame()
        else W.clickHit("mods:pal:16") end
        local c = r.control.backgroundColor
        return string.format("%.1f %.1f %.1f ", c.r, c.g, c.b) .. tostring(W.s._palette ~= nil) .. " " .. tostring(W.nudged or 0)
    end end
    -- (right and down of the first swatch: the 16th, 300)
    both("right, down, A", ABX, {}, pick("pad"), is("1.0 1.0 1.0 true 1"), is("0.6 0.0 0.0 false 0"))
    same("the mouse on the same swatch", ABX, {}, pick("mouse"), "0.6 0.0 0.0 false 0")
    local got = pick("every")(world("new", ABX, {}))
    check("A takes the color under the cursor, on all 84", got == "0 differ, the first at nil", got)
    same("a press outside shuts it", ABX, {}, pick("out"), "1.0 1.0 1.0 false 0")
    both("the cursor is drawn", ABX, {}, function(W)
        W.open()
        W.pad = true
        W.s:openPalette({ control = { backgroundColor = WHITE } }, { x = 100, y = 100, w = 40, h = 20 })
        W.thick = 0
        W.frame()
        return W.thick
    end, is(0), is(1))
    same("B shuts it", ABX, {}, function(W)
        W.open()
        W.pad = true
        W.s:openPalette({ control = { backgroundColor = {} } }, { x = 1, y = 1, w = 1, h = 1 })
        W.s:joyB()
        return tostring(W.s._palette) .. " " .. W.s.page
    end, "nil list")
end

section("c33-B3: a mod moved under an off separator in a save's list")
do
    local function moveUnder(kind, grade, down, rule) return function(W)
        W.E.ZeD.ModSafety.forTurnOff = function() return { grade = grade } end
        orderPage(W, kind, ON4)
        local uid = sepOver(W, "D", "Maps")
        W.s:sepGet(uid).on = false
        W.said = {}
        local id = down and "C" or "A"
        if rule then W.E.ZeD.ModOrder.addRule(W.s.oLo, id, "after", rule) end
        if down then W.s:orderSelect(id); W.s:move(1) else W.s:sepMoveModTo(id, uid) end
        W.frame()
        if rule then return tostring(W.s.oHeldSel or W.s.order[W.s.oSel]) .. " of " .. table.concat(W.s.order, ",") end
        return tostring(W.m.mods[id].isActive) .. " " .. tostring(W.s.oHeldSel) .. " " .. tostring(W.said[#W.said])
    end end
    local OFF, KEPT = " UI_ZeD_Seps_SayLandedOff|", "UI_ZeD_Folders_SayKeptOn|"
    both("a save that keeps it on", ABCD, ON4, moveUnder("save", "careful"), is("true A" .. OFF .. "A|Maps"), is("true nil UI_ZeD_Seps_SayMovedUnder|A|Maps " .. KEPT .. "A"))
    both("one step down, the same", ABCD, ON4, moveUnder("save", "careful", true), is("true C" .. OFF .. "C|Maps"), is("true nil " .. KEPT .. "C"))
    -- (a rule puts it further down as the list is laid out again: it stays the picked one)
    local kept = moveUnder("save", "careful", true, "D")
    local function r() end
    check("a step down, a rule moving it on: the same mod is picked", (function() local ok, v = pcall(kept, world("new", ABCD, ON4)); r = v; return ok and v:sub(1, 5) == "C of " end)(), r)
    same("a save that lets it go off", ABCD, ON4, moveUnder("save", "safe"), "false A" .. OFF .. "A|Maps")
    same("the player's own list", ABCD, ON4, moveUnder(nil, "careful"), "false A" .. OFF .. "A|Maps")
end

section("c33-B5: the picked mod under a collapsed separator")
do
    -- does the list show what is picked, and is it a separator
    local function picked(W)
        local v, f = W.s:orderView(), W.s.focusId
        local n = tonumber(f:match("^orow:(%d+)$"))
        return tostring((n and v.byPlace[n] or v.at[f]) ~= nil) .. " " .. tostring(W.s.oSepSel ~= nil)
    end
    both("every mod under one, collapsed and kept; the page opened again", ABCD, ON4, function(W)
        orderPage(W)
        W.s:sepOpenClose(sepOver(W, "A", "All"), false)
        W.s:leaveOrder(true)
        W.s:enterOrder("order")
        W.frame()
        return picked(W)
    end, is("false false"), is("true true"))
    same("an open one", ABCD, ON4, function(W)
        orderPage(W)
        sepOver(W, "A", "All")
        W.s:leaveOrder(true)
        W.s:enterOrder("order")
        W.frame()
        return picked(W) .. " " .. W.s.focusId
    end, "true false orow:1")
    same("Undo with no separator collapsed", ABCD, ON4, function(W)
        orderPage(W)
        sepOver(W, "C", "Maps")
        W.s:orderSelect("A")
        W.s:move(1)
        W.s:orderUndo()
        return table.concat(W.s.order, ",") .. " " .. W.s.focusId
    end, "A,B,C,D orow:1")
end

-- ---------------------------------------------------------------------------
section("c36-B3: Auto order as the game's own Auto")
do
    -- the game's own function, on the same mods
    local GE = setmetatable({ ModLoadOrderPanel = {} }, { __index = _G })
    local a = assert(osrc:find("local function getIndexOfId", 1, true))
    local f0 = assert(osrc:find("function ModLoadOrderPanel:autoSort()", a, true))
    local f = assert(loadstring(osrc:sub(a, assert(osrc:find("\nend\n", f0, true)) + 4)))
    setfenv(f, GE)
    f()
    local function jl(t) return t and { size = function() return #t end, get = function(_, i) return t[i + 1] end } or nil end
    local function gameAuto(I, ids)
        local items = {}
        for i, id in ipairs(ids) do
            items[i] = { item = { modId = id, modInfo = { e = I[id], getLoadBefore = function() return jl(I[id].before) end } } }
        end
        local p = setmetatable({ modList = setmetatable({ items = items }, { __index = function() return noop end }),
            getLoadAfterAndRequire = function(_, mi)
                local t = {}
                for _, x in ipairs(mi.e.after) do t[#t + 1] = x end
                for _, x in ipairs(mi.e.req) do t[#t + 1] = x end
                return t
            end }, { __index = GE.ModLoadOrderPanel })
        p:autoSort()
        -- (one the game's list shows twice counts once)
        local out, seen = {}, {}
        for _, it in ipairs(p.modList.items) do local id = it.item.modId; if not seen[id] then seen[id] = true; out[#out + 1] = id end end
        return table.concat(out, ",")
    end
    local function info(t) for _, e in pairs(t) do e.installed, e.after, e.req, e.before = true, e.after or {}, e.req or {}, e.before or {} end return t end
    local function auto(I, ids) return function(W) return table.concat(W.E.ZeD.ModOrder.ruleOrder(I, ids), ",") end end
    local I = info({ ProjectSummerCar = {}, VRO = { before = { "ProjectSummerCar" } } })
    both("Vehicle Repair Overhaul, which loads before Project Summer Car", {}, {}, auto(I, { "ProjectSummerCar", "VRO" }), is("ProjectSummerCar,VRO"), is("VRO,ProjectSummerCar"))
    check("(the game's own answer)", gameAuto(I, { "ProjectSummerCar", "VRO" }) == "VRO,ProjectSummerCar", gameAuto(I, { "ProjectSummerCar", "VRO" }))
    same("no wishes: by id", {}, {}, auto(info({ a = {}, b = {}, c = {} }), { "c", "a", "b" }), "a,b,c")
    same("one that needs a later one", {}, {}, auto(info({ a = { req = { "c" } }, b = {}, c = {} }), { "a", "b", "c" }), "c,a,b")
    -- 400 lists of mods with wishes of every kind, for themselves and for mods not there included
    math.randomseed(7)
    local W = world("new", {}, {})
    local off, first = 0, nil
    for _ = 1, 400 do
        local n, t, ids = math.random(2, 12), {}, {}
        local function some() local r = {} for _ = 1, math.random(0, 2) do r[#r + 1] = "m" .. math.random(10, 10 + n) end return r end
        for i = 1, n do ids[i] = "m" .. (9 + i); t[ids[i]] = { after = some(), req = some(), before = some() } end
        info(t)
        local g, z = gameAuto(t, ids), auto(t, ids)(W)
        if g ~= z then off = off + 1; first = first or (z .. " / " .. g) end
    end
    check("400 lists: the game's order", off == 0, tostring(off) .. " differ, " .. tostring(first))
end

section("c36-B4: Undo picks where no copy can be written (42.23)")
do
    local mods, on = { A = {}, B = {}, ZeD_Picks = {} }, { "A", "B", "ZeD_Picks" }
    local PATH = "media/lua/client/x.lua"
    local function undo(writes) return function(W)
        W.FILES["ZeD_picks.txt"] = { "pick=" .. PATH .. "|A" }
        W.DISK = { A = { [PATH] = { "a" } }, B = { [PATH] = { "b" } }, ZeD_Picks = { [PATH] = { "a" } } }
        if writes then
            W.E.getModFileWriter = function(id, path)
                local t = ""
                return { write = function(_, x) t = t .. x end, close = function()
                    W.DISK[id][path] = {}
                    for l in t:gmatch("([^\n]*)\n") do table.insert(W.DISK[id][path], l) end
                end }
            end
        end
        W.open()
        W.s:undoPicks({ kind = "file", loser = "A", winner = "B", things = { PATH } })
        W.frame()
        -- (what runs after the reload: the copy of the last mod on that ships the file)
        local runs = nil
        for _, id in ipairs(W.m:getActiveMods():getMods()._t) do if W.DISK[id] and W.DISK[id][PATH] then runs = W.DISK[id][PATH][1] end end
        return runs .. " " .. tostring(W.m.mods.ZeD_Picks.isActive) .. " " .. tostring(W.s:changed()) .. " " .. W.said[#W.said]
    end end
    local SAID = " UI_ZeD_Mods_SayPicksUndone"
    both("the undone pick's copy", mods, on, undo(false), is("a true false" .. SAID), is("b false true UI_ZeD_Mods_SayPicksOff"))
    same("a game that lets it write: the helper stays on, its copy rewritten", mods, on, undo(true), "b true false" .. SAID)
end

section("mods-1's last part: what the card and the Files tab say of copies ZeD picks still holds (42.23)")
do
    local X, Y, Z = "media/lua/client/x.lua", "media/lua/client/y.lua", "media/lua/client/own/z.lua"
    local G = "media/lua/client/ISUI/ISInventoryPane.lua"   -- (the game has it too)
    local OFFED1 = "-- ZeD picks: this file is switched off in the Mods screen (Files tab). The mod's own copy is untouched."
    local MODS, ON = { A = {}, B = {}, ZeD_Picks = {} }, { "A", "B", "ZeD_Picks" }
    local function T(k, ...) local p = { "UI_ZeD_Mods_" .. k } for _, v in ipairs({ ... }) do p[#p + 1] = v end return table.concat(p, "|") end
    -- the list of picks, and what each mod has on the disk (its text a file); the menu runs all three
    local function set(W, list, disk)
        W.FILES["ZeD_picks.txt"] = list
        for id, files in pairs(disk) do
            W.DISK[id] = {}
            for path, text in pairs(files) do W.DISK[id][path] = type(text) == "table" and text or { text } end
        end
        -- (one copy of each path loaded: the last mod's)
        for _, path in ipairs({ X, Y, Z, G }) do
            for i = #ON, 1, -1 do
                if disk[ON[i]] and disk[ON[i]][path] then W.lua[#W.lua + 1] = "D:/Steam/" .. ON[i] .. "/common/" .. path; break end
            end
        end
    end
    -- the words and the buttons a pane draws
    local function drawn(W, fn)
        local s, words, verbs = W.s, {}, {}
        s.drawText = function(_, t) words[#words + 1] = tostring(t) end
        s.paneVerbs = function(_, l, _, cy) for _, v in ipairs(l) do verbs[v[1]] = v[3]; words[#words + 1] = "[" .. v[2] .. "]" end return cy end
        fn(s)
        s.drawText = noop
        return table.concat(words, "\n"), verbs
    end
    local function scanned(W)
        local MS = W.E.ZeD.ModScan
        for _ = 1, 50 do W.clock = W.clock + 8; MS.step() end
        assert(MS.res.done, "scan")
    end
    local function card(W, id) return drawn(W, function(s) s:drawConflicts(W.m.mods[id], 0, 400, 0, 0, 5000) end) end
    local function files(W, id) return drawn(W, function(s) s:drawFilesTab(W.m.mods[id], 0, 400, 0, 0, 5000) end) end
    local function has(s, w) return s:find(w, 1, true) ~= nil end
    -- the facts of the pane, short: which of the lines below it says
    local function says(s)
        local out = {}
        for _, k in ipairs({ "WhyFile|", "HeldWhy|" .. X .. "\n", "HeldWhy|UI_ZeD_Mods_AndMore|" .. X .. "|1", "EmptyWhy|B|" .. X .. "\n", "PicksAsIs", "SameTextWhy", "PickedOne|1|A", "[UI_ZeD_Mods_VerbLoadAfter", "[UI_ZeD_Mods_VerbUndoPicks]" }) do
            if has(s .. "\n", k) then out[#out + 1] = (k:gsub("[%[%]|\n]", ""):gsub("UI_ZeD_Mods_", ""):gsub("media/lua/client/", " "):gsub("AndMore x.lua1", "x.lua and 1 more")) end
        end
        return table.concat(out, ", ")
    end
    local HELD, AB = { "held=" .. X }, { A = { [X] = "a" }, B = { [X] = "b" }, ZeD_Picks = { [X] = "a, old" } }
    local PLAIN = "WhyFile, VerbLoadAfter"
    local function cardOf(list, disk, kind, act) return function(W)
        set(W, list, disk)
        W.open(kind, kind and ON or nil)
        scanned(W)
        if act then act(W) end
        return says((card(W, "A")))
    end end
    for _, kind in ipairs({ "own", "save" }) do
        both(kind .. " list: a pick undone before 42.23, its old copy held", MODS, ON, cardOf(HELD, AB, kind == "save" and "save" or nil), is(PLAIN), is("HeldWhy x.lua, VerbUndoPicks"))
    end
    both("its button turns ZeD picks off in this list, says so, and load order's card is true again", MODS, ON, function(W)
        set(W, HELD, AB)
        W.open("save", ON)
        scanned(W)
        local _, v = card(W, "A")
        if not v["cf:unpick:1"] then return "no button" end
        v["cf:unpick:1"]()
        return tostring(W.m.mods.ZeD_Picks.isActive) .. ", " .. W.said[#W.said] .. ", " .. says((card(W, "A")))
    end, is("no button"), is("false, " .. T("SayPicksOff") .. ", " .. PLAIN))
    both("Copy details names the copy that runs", MODS, ON, function(W)
        set(W, HELD, AB)
        W.open()
        scanned(W)
        local _, v = card(W, "A")
        local got
        W.s.copyText = function(_, t) got = t end
        v["cf:copy:1"]()
        return got:match("CopyRuns[^\n]*") .. (has(got, T("CopyMod", "ZeD_Picks", "ZeD_Picks")) and ", with its folder" or "")
    end, is("CopyRuns|B|B"), is("CopyRuns|ZeD_Picks|ZeD_Picks, with its folder"))
    -- (the held copy is what load order runs: nothing to say, until the order is another)
    local ASB = { A = { [X] = "a" }, B = { [X] = "b" }, ZeD_Picks = { [X] = "b" } }
    same("a held copy that is the winner's own text", MODS, ON, cardOf(HELD, ASB), PLAIN)
    both("then A set to load after B", MODS, ON, cardOf(HELD, ASB, nil, function(W) W.s:saveOrder({ "B", "A", "ZeD_Picks" }) end),
        is("WhyFile"), is("HeldWhy x.lua, VerbUndoPicks"))
    both("two files, one of them held old", MODS, ON, cardOf(HELD, { A = { [X] = "a", [Y] = "a" }, B = { [X] = "b", [Y] = "b" }, ZeD_Picks = { [X] = "a, old" } }),
        is(PLAIN), is("WhyFile, HeldWhy x.lua, VerbLoadAfter, VerbUndoPicks"))
    both("two files, both held old", MODS, ON, cardOf({ "held=" .. X, "held=" .. Y }, { A = { [X] = "a", [Y] = "a" }, B = { [X] = "b", [Y] = "b" }, ZeD_Picks = { [X] = "a, old", [Y] = "a, old" } }),
        is(PLAIN), is("HeldWhyx.lua and 1 more, VerbUndoPicks"))
    both("both mods' copies the same, the held one another", MODS, ON, cardOf(HELD, { A = { [X] = "b" }, B = { [X] = "b" }, ZeD_Picks = { [X] = "a, old" } }),
        is("SameTextWhy"), is("HeldWhy x.lua, VerbUndoPicks"))
    same("both mods' copies the same, the held one too", MODS, ON, cardOf(HELD, { A = { [X] = "b" }, B = { [X] = "b" }, ZeD_Picks = { [X] = "b" } }), "SameTextWhy")
    -- a pick still kept
    local PICK = { "pick=" .. X .. "|A" }
    both("a picked copy that is still A's text", MODS, ON, cardOf(PICK, { A = { [X] = "a" }, B = { [X] = "b" }, ZeD_Picks = { [X] = "a" } }),
        is("PickedOne1A, VerbUndoPicks"), is("PicksAsIs, PickedOne1A, VerbUndoPicks"))
    both("a picked copy A's update left old", MODS, ON, cardOf(PICK, AB), is("PickedOne1A, VerbUndoPicks"), is("HeldWhy x.lua, PickedOne1A, VerbUndoPicks"))
    -- (an empty file, as a mod ships to blank out another's: the copy sync wrote of it has one empty line)
    both("a picked copy of an empty file, still A's text", MODS, ON, cardOf(PICK, { A = { [X] = {} }, B = { [X] = "b" }, ZeD_Picks = { [X] = "" } }),
        is("PickedOne1A, VerbUndoPicks"), is("PicksAsIs, PickedOne1A, VerbUndoPicks"))
    both("a pick whose copy the helper no longer has (it was installed again)", MODS, ON, function(W)
        set(W, PICK, { A = { [X] = "a" }, B = { [X] = "b" }, ZeD_Picks = {} })
        W.open()
        scanned(W)
        return says((card(W, "A"))) .. ", tag " .. W.E.ZeD.ModScan.pickedFor("A")
    end, is("PickedOne1A, VerbUndoPicks, tag 1"), is(PLAIN .. ", tag 0"))
    -- the Files tab
    local AZ = { A = { [X] = "a", [Z] = "z" }, B = { [X] = "b" }, ZeD_Picks = { [X] = "a, old", [Z] = "z, old" } }
    local function tab(list, disk, id, path, off) return function(W)
        set(W, list, disk)
        W.open()
        scanned(W)
        if off then W.s:toggle(W.m.mods.ZeD_Picks, true) end
        W.s.fileSel = path
        local f
        for _, g in ipairs(W.E.ZeD.ModFiles.files(id)) do if g.path == path then f = g end end
        local w = files(W, id)
        local note = w:match(T("FilesGameNoWrite") .. "[^\n]*") or "none"
        return (f and W.s:fileState(W.m.mods[id], f) or "not listed") .. (has(w, T("HeldWhy", path)) and ", said" or "")
            .. (has(note, "PicksAsIs") and ", until ZeD picks is off" or "") .. (f and (", " .. (W.s:fileDetails(W.m.mods[id], f):match("CopyRuns[^\n]*") or "its own")) or "")
    end end
    local BOTH = { "held=" .. X, "held=" .. Z }
    local OLDSAID = "held, said, until ZeD picks is off, CopyRuns|ZeD_Picks|ZeD_Picks"
    both("Files, A's x.lua", MODS, ON, tab(BOTH, AZ, "A", X), is("other, CopyRuns|B|B"), is(OLDSAID))
    both("Files, B's x.lua", MODS, ON, tab(BOTH, AZ, "B", X), is("on, its own"), is(OLDSAID))
    both("Files, A's z.lua, switched off and on again before 42.23 (no other mod has it)", MODS, ON, tab(BOTH, AZ, "A", Z), is("not listed"), is(OLDSAID))
    -- (a file the game has too, in one of its folders: gone from the tab before, then said to be the one that runs)
    local GAMES = { A = { [G] = "a" }, B = { [G] = "b" }, ZeD_Picks = { [G] = "a, old" } }
    for _, id in ipairs({ "A", "B" }) do
        both("Files, " .. id .. "'s copy of a file the game has, an old one held", MODS, ON, tab({ "pick=" .. G .. "|A" }, GAMES, id, G), is("not listed"), is(OLDSAID))
    end
    both("and the held copy A's own text: a game file, as before", MODS, ON, tab({ "pick=" .. G .. "|A" }, { A = { [G] = "a" }, B = { [G] = "b" }, ZeD_Picks = { [G] = "a" } }, "A", G),
        is("not listed"), is("game, until ZeD picks is off, its own"))
    same("ZeD picks turned off: A's x.lua goes by load order", MODS, ON, tab(BOTH, AZ, "A", X, true), "other, CopyRuns|B|B")
    same("nothing held: the note says nothing of ZeD picks' copies", MODS, ON, tab({}, { A = { [X] = "a" }, B = { [X] = "b" }, ZeD_Picks = {} }, "B", X), "on, its own")
    both("a file switched off, still off", MODS, ON, tab({ "off=" .. X .. "|B" }, { A = { [X] = "a" }, B = { [X] = "b" }, ZeD_Picks = { [X] = OFFED1 } }, "B", X),
        is("off, its own"), is("off, until ZeD picks is off, its own"))
    -- the winner's copy switched off on its Files tab: neither mod's copy runs, but ZeD picks' empty one, on any version
    local OFF, OFFED = { "off=" .. X .. "|B" }, { A = { [X] = "a" }, B = { [X] = "b" }, ZeD_Picks = { [X] = OFFED1 } }
    both("the winner has it switched off", MODS, ON, cardOf(OFF, OFFED), is(PLAIN), is("EmptyWhyB x.lua, VerbUndoPicks"))
    both("one of two files", MODS, ON, cardOf(OFF, { A = { [X] = "a", [Y] = "a" }, B = { [X] = "b", [Y] = "b" }, ZeD_Picks = { [X] = OFFED1 } }),
        is(PLAIN), is("WhyFile, EmptyWhyB x.lua, VerbLoadAfter, VerbUndoPicks"))
    both("both mods' copies the same", MODS, ON, cardOf(OFF, { A = { [X] = "b" }, B = { [X] = "b" }, ZeD_Picks = { [X] = OFFED1 } }), is("SameTextWhy"), is("EmptyWhyB x.lua, VerbUndoPicks"))
    -- (punch 353, A9: B's file is on the list as switched off, but the copy in ZeD picks is not the empty one: A's ran there
    -- when the copies were last written, before 42.23. The old copy runs, and that is what the screens say)
    local AS = { A = { [X] = "a" }, B = { [X] = "b" }, ZeD_Picks = { [X] = "a, old" } }
    both("A9: switched off, but another mod's old copy is held: the card", MODS, ON, cardOf(OFF, AS), is(PLAIN), is("HeldWhy x.lua, VerbUndoPicks"))
    for _, id in ipairs({ "A", "B" }) do
        both("A9: Files, " .. id .. "'s x.lua", MODS, ON, tab(OFF, AS, id, X), is(id == "A" and "other, CopyRuns|B|B" or "off, its own"), is(OLDSAID))
    end
    both("A9: and with the other mod gone, B's x.lua", MODS, ON, tab(OFF, { A = {}, B = { [X] = "b" }, ZeD_Picks = { [X] = "a, old" } }, "B", X), is("off, its own"), is(OLDSAID))
    both("A9: how many files the tab says are off", MODS, ON, function(W)
        set(W, OFF, AS)
        W.open()
        scanned(W)
        return (files(W, "B"):match("UI_ZeD_Mods_FilesOffN[^\n]*") or "all on") .. ", " .. #W.E.ZeD.ModPicks.offFor("B")
    end, is("UI_ZeD_Mods_FilesOffN|1, 1"), is("all on, 0"))
    -- (the copy written while no mod that is on had the file does nothing too: B's file is off, as said)
    both("A9: the other empty copy", MODS, ON, tab(OFF, { A = { [X] = "a" }, B = { [X] = "b" },
        ZeD_Picks = { [X] = "-- ZeD picks: no mod that is on ships this file, so this copy does nothing." } }, "B", X),
        is("off, its own"), is("off, until ZeD picks is off, its own"))
    both("A9: a game that can write empties it as the screen opens", MODS, ON, function(W)
        W.E.getModFileWriter = function(id, path)
            local t = ""
            return { write = function(_, x) t = t .. x end, close = function() W.DISK[id][path] = { (t:gsub("\n$", "")) } end }
        end
        return cardOf(OFF, AS)(W) .. ", " .. tostring(W.DISK.ZeD_Picks[X][1] == OFFED1)
    end, is(PLAIN .. ", true"), is("EmptyWhyB x.lua, VerbLoadAfter, true"))
    same("ZeD picks turned off", MODS, ON, cardOf(OFF, OFFED, nil, function(W) W.s:toggle(W.m.mods.ZeD_Picks, true) end), PLAIN)
    -- (and on a game that can write, where a switch stays on the list while ZeD picks is off: B's own copy runs then)
    same("ZeD picks turned off on a game that can write", MODS, ON, function(W)
        W.E.getModFileWriter = function(id, path)
            local t = ""
            return { write = function(_, x) t = t .. x end, close = function() W.DISK[id][path] = { (t:gsub("\n$", "")) } end }
        end
        local r = cardOf(OFF, OFFED, nil, function(W) W.s:toggle(W.m.mods.ZeD_Picks, true) end)(W)
        for _, g in ipairs(W.E.ZeD.ModFiles.files("A")) do if g.path == X then r = r .. ", " .. W.s:fileState(W.m.mods.A, g) end end
        return r
    end, PLAIN .. ", other")
    both("Files, A's x.lua, and its box, on a game that can write; after A is set to load after B", MODS, ON, function(W)
        local f = tab(OFF, OFFED, "A", X)
        W.E.getModFileWriter = function(id, path)
            local t = ""
            return { write = function(_, x) t = t .. x end, close = function() W.DISK[id][path] = { (t:gsub("\n$", "")) } end }
        end
        local r = f(W) .. (has(files(W, "A"), T("EmptyWhy", "B", X)) and ", said" or "")
        W.s._hits, W.s._specs = {}, {}
        files(W, "A")
        for _, h in ipairs(W.s._hits) do if h.id:find(":cb$") then r = r .. ", its box can be pressed" end end
        r = r .. "; " .. says((card(W, "A")))
        W.s:saveOrder({ "B", "A", "ZeD_Picks" })
        return r .. "; " .. says((card(W, "A")))
    end, is("other, CopyRuns|B|B; " .. PLAIN .. "; WhyFile"), is("held, CopyRuns|ZeD_Picks|ZeD_Picks, said; EmptyWhyB x.lua, VerbLoadAfter; WhyFile"))
    -- (a game that can write makes the copies afresh as the screen opens: none of this)
    same("a game that can write", MODS, ON, function(W)
        W.E.getModFileWriter = function(id, path)
            local t = ""
            return { write = function(_, x) t = t .. x end, close = function()
                W.DISK[id][path] = {}
                for l in t:gmatch("([^\n]*)\n") do table.insert(W.DISK[id][path], l) end
            end }
        end
        set(W, HELD, AB)
        W.open()
        scanned(W)
        return says((card(W, "A"))) .. ", ZeD picks holds " .. W.DISK.ZeD_Picks[X][1]
    end, PLAIN .. ", ZeD picks holds b")
end

section("c36-B6: a mod that draws on every list of the game is no reason for a second Health tab")
if TWELVE then
    local function drawers(own) return function(W)
        local E = W.E
        local function class(up) local t = {}; if up then up.__index = up; setmetatable(t, up) end return t end
        local ownerOf = {}
        local function fn(id) local f = function() return id end; ownerOf[f] = id; return f end
        E.ISUIElement = class()
        E.ISScrollingListBox = class(E.ISUIElement)
        E.ISScrollingListBox.prerender = fn("BetterSafehouse")   -- (its owner search wraps the game's list box)
        E.ISHealthPanel = class(E.ISUIElement)
        E.ISHealthPanel.render = fn(own)
        E.ISHealthBodyPartListBox = class(E.ISScrollingListBox)
        E.ISHealthBodyPartListBox.doDrawItem = fn(nil)
        E.ZeD.StepAside = { SUPPORTED = {}, mods = function() return {} end,
                            ownerOfFn = function(f) local id = f and ownerOf[f]; return id and { id = id, name = id } or nil end }
        W.runSrc(srcOf(W.which, "ZeD_ModPages.lua"), "ZeD_ModPages.lua")
        E.ZeD.ModPages.findDrawers({ healthView = class(E.ISHealthPanel) })
        return tostring(E.ZeD.ModPages.drawers.health)
    end end
    both("the game's list box wrapped by a mod", {}, {}, drawers(), is("BetterSafehouse"), is("nil"))
    both("a mod that draws on the health page itself is named, and it alone", {}, {}, drawers("AnyMod"), is("AnyMod, BetterSafehouse"), is("AnyMod"))
end

section("c36-B8: folders with capitals on a disk that tells them apart")
do
    local function scan(dir) return function(W)
        W.DISK = { A = { [dir .. "/x.lua"] = { "a" } }, B = { [dir .. "/x.lua"] = { "b" } } }
        W.lua = { "D:/Steam/B/42/" .. dir .. "/x.lua" }
        W.open()
        local MS = W.E.ZeD.ModScan
        for _ = 1, 50 do W.clock = W.clock + 8; MS.step() end
        local e = MS.res.done and MS.forMod("A")
        return e and e[1] and (e[1].winner .. " " .. e[1].things[1]) or "none"
    end end
    both("a clash in ISUI", ABX, { "A", "B" }, scan("media/lua/client/ISUI"), is("none"), is("B media/lua/client/ISUI/x.lua"))
    same("a clash in client", ABX, { "A", "B" }, scan("media/lua/client"), "B media/lua/client/x.lua")
end

-- ---------------------------------------------------------------------------
section("c37-B2: several fields on one line")
do
    local function sandbox(lines) return function(W)
        W.DISK = { A = { ["media/sandbox-options.txt"] = lines } }
        local s = W.E.ZeD.ModSettings.sandbox("A")
        if not s then return "none" end
        local t = {}
        for _, o in ipairs(s.list) do
            t[#t + 1] = o.name .. " " .. o.type .. " " .. tostring(o.type == "boolean" and o.on or o.value) .. (o.range and (" " .. o.range[1] .. "-" .. o.range[2]) or "")
        end
        return table.concat(t, "; ") .. " [" .. table.concat(s.pages, "/") .. "]"
    end end
    local two = { "VERSION = 1,", "option MT.Bandage", "{", "\ttype = integer, min = 1, max = 999, default = 4,", "\tpage = MoreTraits, translation = MT_Band,", "}",
                  "option MT.On", "{", "\ttype = boolean, default = true, page = MoreTraits, translation = MT_On,", "}" }
    both("More Traits' way", {}, {}, sandbox(two),
        is("MT.Bandage integer, min = 1, max = 999, default = 4 ; MT.On boolean, default = true, page = moretraits, translation = mt_on  [MoreTraits, translation = MT_Band]"),
        is("MT.Bandage integer 4 1-999; MT.On boolean true [MoreTraits]"))
    -- (Skill Recovery Journal's way, and some thirty mods': the braces beside the fields)
    both("fields right behind the brace", {}, {}, sandbox({ "option SR.Percent", "{type = integer, min = 1, max = 100, default = 100, page = SR, translation = SR_P,}",
            "option SR.On", "{ type = boolean,", "  default = true,", "  page = SR }" }),
        is("SR.Percent  ; SR.On  true [SR }]"), is("SR.Percent integer 100 1-100; SR.On boolean true [SR]"))
    both("a whole option on one line", {}, {}, sandbox({ "option H.Box { type = boolean, default = true, page = H, translation = H_Box, }" }), is("H.Box   []"), is("H.Box boolean true [H]"))
    same("one field a line, a quoted value with commas", {}, {}, sandbox({ "option A.Tiles", "{", " type = string,", " default = \"a_1,b_2,c_3\",", " page = P,", "}" }), "A.Tiles string a_1,b_2,c_3 [P]")
    same("a note's own words are no fields", {}, {}, sandbox({ "option A.N", "{", " type = integer,", " default = 5,", "/* levels: 0 = never, default = 9, page = X */", "}" }), "A.N integer 5 []")
    same("a file with no option", {}, {}, sandbox({ "VERSION = 1," }), "none")
end

-- ---------------------------------------------------------------------------
section("c32-B5, B6 and B7: a folder's pane, X and Y, a pasted profile")
do
    local many = {}
    for i = 1, 40 do many[string.format("M%02d", i)] = {} end
    local function pane(n) return function(W)
        W.open()
        local F = W.E.ZeD.ModFolders
        F.create("Cars")
        local fid, ids = F.folders()[1].id, {}
        for i = 1, n do ids[i] = string.format("M%02d", i) end
        F.assign(ids, fid)
        W.s.fsel = fid
        W.s._specs = { { id = "outside", clipTop = 1 } }
        W.s:drawFolderDetail(500, 50, 400, 500)
        local got = false
        for _, b in ipairs(W.s._specs) do if b.scrollView then got = true; b.scrollView.set(60) end end
        return (got and "scrolls " or "stuck ") .. tostring(W.s.dscroll) .. " " .. tostring(W.s._specs[1].scrollView ~= nil)
    end end
    both("a folder of 40 mods, by controller", many, {}, pane(40), is("stuck 0 false"), is("scrolls 60 false"))
    same("one that fits", many, {}, pane(2), "stuck 0 false")
    -- (the label swatches are kept from frame to frame: a long pane's scroll stayed on them, and Down from one did
    -- nothing in the next pane that fits)
    local function longThenShort(W, draw, off)
        local function views()
            W.s._specs = {}
            draw(W)
            local n, stuck = 0, 0
            for _, b in ipairs(W.s._specs) do
                if b.scrollView then n = n + 1; if W.E.ZeD.Input.Focus.padScroll(b.scrollView, "down") then stuck = stuck + 1 end end
            end
            W.s[off] = 0
            return n > 0 and (stuck > 0 and "scrolls" or "at its end") or "free"
        end
        local a = views()
        W.short()
        return a .. ", " .. views()
    end
    local function folders(W)
        W.open()
        local F = W.E.ZeD.ModFolders
        F.create("Long"); F.create("Short")
        local fid = {}
        for _, f in ipairs(F.folders()) do fid[f.name] = f.id end
        local ids = {}
        for i = 1, 40 do ids[i] = string.format("M%02d", i) end
        F.assign(ids, fid.Long)
        W.s.fsel = fid.Long
        W.short = function() W.s.fsel = fid.Short end
        return longThenShort(W, function() W.s:drawFolderDetail(500, 50, 400, 500) end, "dscroll")
    end
    both("a folder that fits after a long one, by controller", many, {}, folders, is("free, free"), is("scrolls, free"))

    both("X on the file picker", ABX, { "A", "B", "X" }, function(W)
        orderPage(W)
        W.s:leaveOrder(false)
        W.s.page, W.s.focusId = "picks", "pfile:1"
        W.s:joyX()
        return W.s.focusId .. " " .. table.concat(W.s.order, ",")
    end, function(r) return r ~= "pfile:1 A,B,X" end, is("pfile:1 A,B,X"))
    same("X and Y on the load order page", ABX, { "A", "B", "X" }, function(W)
        orderPage(W)
        W.s:joyX()
        local x = table.concat(W.s.order, ",")
        W.s:joyY()
        return x .. " " .. table.concat(W.s.order, ",")
    end, "B,A,X A,B,X")
    same("X on the list: the star", ABX, {}, function(W) W.open(); W.s.sel = "A"; W.s:joyX(); return tostring(W.m.mods.A.favorite) end, "true")

    local function paste(text) return function(W)
        W.open()
        W.s:enterProfiles()
        W.s:setConfirm("paste")
        W.s.field:setText(text)
        W.s:pastePreset()
        local n, blank = 0, false
        for k in pairs(W.m.presets.T1 or {}) do n = n + 1; if not tostring(k):find("%S") then blank = true end end
        return n .. " " .. tostring(blank) .. " " .. W.said[#W.said]
    end end
    both("the game's own share text", ABX, {}, paste("T1:A;B;\n"), is("3 true UI_ZeD_Mods_SayAdded|T1"), is("2 false UI_ZeD_Mods_SayAdded|T1"))
    same("ZeD's own", ABX, {}, paste("T1:A;B;"), "2 false UI_ZeD_Mods_SayAdded|T1")
end

print("faults_mods_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
