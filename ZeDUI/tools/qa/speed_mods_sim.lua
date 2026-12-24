-- ZeDUI/tools/qa/speed_mods_sim.lua  (Dec 22 2026, Build): the Mods screen's speed fixes (QA's hunt, c32, c33 and c36),
-- with no game running. The files as they were before (commit e4cc515d2, by "git show") run beside the ones here, each
-- on its own stubs of 300 mods, and every answer is compared. Then, with calls counted: nothing is worked out again
-- while nothing changed, and each thing an answer depends on drops the kept one.
-- What it can't show: frame times, and anything drawn.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/speed_mods_sim.lua [path to the game's ModSelectorModel.lua]
-- It prints FAIL lines and a last line "speed_mods_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]speed_mods_sim%.lua$", "")
local VANILLA = arg and arg[1] or "E:/Project Zomboid/steamapps/common/ProjectZomboid/media/lua/client/OptionScreens/ModSelector/ModSelectorModel.lua"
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
local function srcOf(which, name) return which == "old" and gitOld(DIR .. name) or readAll(ROOT .. DIR .. name) end
-- (the stable line has no Sort yet: the parts on it are for 1.2, and its old files are not this commit's)
local TWELVE = readAll(ROOT .. DIR .. "ZeD_ModKinds.lua") ~= nil
local HAVE_OLD = TWELVE and gitOld(DIR .. "ZeD_ModKinds.lua") ~= nil
if not HAVE_OLD then print("speed_mods_sim: the files of " .. OLD .. " are not in this copy of the repo: only the new ones run") end
local vsrc = readAll(VANILLA)
if not vsrc then print("speed_mods_sim: the game's ModSelectorModel.lua is not at " .. VANILLA); os.exit(1) end

local N = 300
local function idOf(i) return string.format("Mod%03d", i) end

-- ---------------------------------------------------------------------------
-- ONE WORLD: its own globals, the same mods, and the calls it takes (C)
-- ---------------------------------------------------------------------------
-- Mod001 is needed by Mod002 to Mod040; Mod002 by Mod041 to Mod045; Mod100 and Mod101 do not go together;
-- Mod150 needs one that is not installed; Mod160 is for another version of the game; Mod170 needs both rivals
local function world(which)
    local E = setmetatable({}, { __index = _G })
    E._G = E
    local C = {}
    local function c(k) C[k] = (C[k] or 0) + 1 end
    local W = { E = E, C = C, clock = 100000, cost = 0, FILES = {}, infos = {}, loadedMods = { "Mod001", "Mod002" } }
    local function jarr(t)
        t = t or {}
        return { size = function() return #t end, get = function(_, i) return t[i + 1] end,
                 clear = function() for i = #t, 1, -1 do t[i] = nil end end, add = function(_, v) t[#t + 1] = v end, _t = t }
    end
    W.jarr = jarr
    local function newActive(ids)
        local a = { list = jarr(ids) }
        function a:getMods() c("getMods"); return self.list end
        function a:isModActive(id) for _, x in ipairs(self.list._t) do if x == id then return true end end return false end
        function a:setModActive(id, on)
            local t = self.list._t
            if on then if not self:isModActive(id) then t[#t + 1] = id end
            else for i = #t, 1, -1 do if t[i] == id then table.remove(t, i) end end end
        end
        return a
    end
    local function reader(s)
        local i = 0
        return { readLine = function() i = i + 1; if s[i] == "BREAK" then error("read failed") end return s[i] end, close = function() c("closed") end }
    end
    E.getFileReader = function(name) return W.FILES[name] and reader(W.FILES[name]) or nil end
    E.getFileWriter = function(name)
        local buf = {}
        return { write = function(_, t) if W.failWrites then error("disk full") end buf[#buf + 1] = t end,
                 close = function() c("closed"); local out = {}; for l in table.concat(buf):gmatch("([^\n]*)\n") do out[#out + 1] = l end; W.FILES[name] = out end }
    end
    E.GameFile = { MOD_LIST_SETTINGS = { writer = function() return { write = noop, close = noop } end, lines = function() return {} end } }
    E.luautils = { split = function(s, sep) local t = {} for x in string.gmatch(s, "([^" .. sep .. "]+)") do t[#t + 1] = x end return t end }
    E.SandboxOptions = { isValidPresetName = function(n) return n ~= "" end }
    E.ActiveMods = { getById = function() return W.active end, requiresResetLua = function() c("requiresResetLua"); return false end }
    E.MapGroups = { new = function() return {} end }
    E.getActivatedMods = function() return jarr(W.loadedMods or {}) end
    E.getText = function(k) return k end
    E.require = noop
    W.on = {}
    E.Events = setmetatable({}, { __index = function(t, k)
        local e = { Add = function(f) W.on[k] = W.on[k] or {}; table.insert(W.on[k], f) end, Remove = noop }
        rawset(t, k, e)
        return e
    end })
    function W.fire(k) for _, f in ipairs(W.on[k] or {}) do f() end end
    -- (the clock goes on by W.cost ms each time it is read, so a share of a frame runs out as it would)
    E.getTimestampMs = function() W.clock = W.clock + W.cost; return W.clock end
    E.getTimestamp = function() return math.floor(W.clock / 1000) end
    E.getCore = function() c("getCore"); return { getVersion = function() return "42.23.0 x" end } end
    E.fileExists = function() c("fileExists"); return false end
    E.getMapFoldersForMod = function(id) c("maps"); return jarr(id == "Mod007" and { "Town" } or {}) end
    E.listFilesInModDirectory = function(id, dir)
        local t = {}
        for k in pairs(W.DISK and W.DISK[id] or {}) do
            local d, n = k:match("^(.*)/([^/]+)$")
            if d and d:lower() == dir:lower() then t[#t + 1] = n end
        end
        table.sort(t)
        return jarr(t)
    end
    E.getModFileReader = function(id, path)
        for k, s in pairs(W.DISK and W.DISK[id] or {}) do if k:lower() == path:lower() then return reader(s) end end
        return nil
    end
    E.getLoadedLuaCount = function() return #(W.lua or {}) end
    E.getLoadedLua = function(i) c("getLoadedLua"); return W.lua[i + 1] end
    E.getScriptManager = function() return setmetatable({}, { __index = function() return function() return jarr({}) end end }) end
    E.getSteamModeActive = function() return true end
    E.getSteamWorkshopItemIDs = function() return jarr({ "1" }) end
    E.querySteamWorkshopItemDetails = function(_, fn, target) W.steam = { fn = fn, target = target } end
    E.ModSelector = {}
    local function modInfo(i)
        local id = idOf(i)
        local req = (i >= 2 and i <= 40 and { "Mod001" }) or (i >= 41 and i <= 45 and { "Mod002" }) or (i == 150 and { "NotHere" }) or (i == 170 and { "Mod100", "Mod101" }) or {}
        local bad = (i == 100 and { "Mod101" }) or (i == 101 and { "Mod100" }) or nil
        local dir = "D:/Media/Steam/" .. id
        return {
            getId = function() return id end, getName = function() return "Name " .. id end,
            getRequire = function() c("getRequire"); return jarr(req) end,
            getIncompatible = function() return bad and jarr(bad) or nil end,
            isAvailable = function() return i ~= 150 and i ~= 160 end,
            isAvailableSelf = function() c("isAvailableSelf"); return i ~= 160 end,
            getLoadAfter = function() return nil end, getLoadBefore = function() return nil end,
            getVersionMin = function() return { toString = function() return "43" end } end, getVersionMax = function() return nil end,
            getWorkshopID = function() c("getWorkshopID"); return tostring(9000 + i) end,
            getVersionDir = function() return dir .. "/42" end, getCommonDir = function() return dir .. "/common" end, getDir = function() return dir end,
            getDescription = function() c("getDescription"); return "About " .. id end, getAuthors = function() return "" end, getUrl = function() return "" end,
            getPacks = function() return jarr({}) end, getTileDefs = function() return jarr({}) end,
        }
    end
    for i = 1, N do W.infos[idOf(i)] = modInfo(i) end
    E.getModInfoByID = function(id) return W.infos[id] end
    -- ZeD as the files here need it
    local color = { r = 1, g = 1, b = 1, a = 1 }
    local quiet = { __index = function() return noop end }
    E.ZeD = {
        MainMenu = { U = {}, ui = { insetBox = noop, plain = function(s) return s end }, ctx = {}, paneView = noop, panePad = noop, scrollBar = noop, clickSound = noop, hoverSound = noop, now = function() return W.clock end, fontH = function() return 14 end,
                     textW = function(_, s) return #tostring(s) * 7 end, gamepad = function() return false end, rowLook = function() return false end },
        tr = function(k, ...) local p = { k } for _, v in ipairs({ ... }) do p[#p + 1] = tostring(v) end return table.concat(p, "|") end,
        textCase = function(s) return s end,
        T = setmetatable({ px = function(v) return v end, checkboxSz = 12, scale = 1, buttonH = 20, borderS = 1, sp = { scrollbarW = 8 } }, { __index = function() return color end }),
        Font = { sdf = { head = { face = 64 } } }, Text = { draw = noop, height = function() return 20 end },
        Atoms = setmetatable({ truncateText = function(t) return t end, wrapText = function(s, _, w)   -- (7 a letter, as textW)
            local n, l = math.max(1, math.floor((w or 1e9) / 7)), {}
            for i = 1, math.max(1, #s), n do l[#l + 1] = s:sub(i, i + n - 1) end
            return l
        end, drawRadio = function() return 10 end }, quiet),
        Molecules = setmetatable({}, quiet), Surface = setmetatable({}, quiet),
        ModOptionsOwners = {}, VanillaLua = { list = "client/isui/isinventorypane.lua", build = "42.23" },
        Compat = { fileReader = function(n) return E.getFileReader(n) end, fileWriter = function(n) return E.getFileWriter(n) end },
    }
    E.ZeD_MMWindow = { derive = function(self) local k = {}; k.__index = k; return setmetatable(k, { __index = self }) end, onShow = noop }
    E.ZeD_MMOptions = {}
    local function run(src, name) local f = assert(loadstring(src, "@" .. which .. ":" .. name)); setfenv(f, E); f() end
    run(vsrc, "ModSelectorModel.lua")
    for _, f in ipairs({ "ZeD_ModOrder.lua", "ZeD_ModFolders.lua", "ZeD_ModKinds.lua", "ZeD_ModScan.lua", "ZeD_ModPicks.lua", "ZeD_ModSettings.lua",
                         "ZeD_ModSafety.lua", "ZeD_ModReset.lua", "ZeD_ModFiles.lua", "ZeD_MainMenuMods.lua", "ZeD_MainMenuModsPanes.lua",
                         "ZeD_MainMenuModsFiles.lua" }) do
        local src = srcOf(which, f)
        if src or TWELVE then run(src, f) end
    end
    -- the game's list, and the screen over it
    function W.setup(onIds)
        W.active = newActive(onIds)
        local m = E.ModSelector.Model:new({ updateView = function() c("updateView") end })
        for i = 1, N do
            local id = idOf(i)
            local d = { modId = id, modInfo = W.infos[id], name = "Name " .. id, category = i == 9 and "map" or "" }
            d.defaultActive = W.active:isModActive(id)
            m.mods[id] = d
            m.sortedMods[#m.sortedMods + 1] = d
        end
        m:refreshMods()
        E.ModSelector.instance = { model = m }
        local s = setmetatable({}, { __index = E.ZeD_MMMods })
        s.filter, s.sort, s.page, s.hideInc, s.confirm = "all", "name", "list", false, false
        s.findText = ""
        s.find = { getInternalText = function() return s.findText end, setText = noop, isFocused = function() return false end, unfocus = noop }
        s.field = { setVisible = noop, isFocused = function() return false end, unfocus = noop }
        s.paneText = function(_, _, _, y) return y + 10 end
        s.paneNote = function(_, _, _, _, y) return y + 20 end
        s.paneVerbs = function(_, _, _, y) return y end
        s.drawText, s.drawRect, s.drawCode, s.saveName = noop, noop, noop, noop
        s.getAbsoluteX, s.getAbsoluteY = function() return 0 end, function() return 0 end
        s.setStencilRect, s.clearStencilRect = noop, noop
        s._hits, s._specs, s.scroll, s.dscroll = {}, {}, 0, 0
        W.m, W.s = m, s
    end
    function W.zero() for k in pairs(C) do C[k] = nil end end
    -- what is on, in order, and what each record says
    function W.state()
        local t = { table.concat(W.active.list._t, ",") }
        for i = 1, N do
            local d = W.m.mods[idOf(i)]
            t[#t + 1] = (d.isActive and "1" or "0") .. (d.isIncompatible and "x" or "") .. (d.isAvailable and "a" or "")
        end
        return table.concat(t, ";")
    end
    return W
end

local A, B = world(HAVE_OLD and "old" or "new"), world("new")   -- (before, now)
local both = { A, B }
local function same(name, fn)
    local a, b = fn(A), fn(B)
    check(name .. ": as before", a == b, tostring(a):sub(1, 150) .. " / " .. tostring(b):sub(1, 150))
end
local function onSet(from, to) local t = {} for i = from, to do t[#t + 1] = idOf(i) end return t end
local function names(l) local t = {} for i, d in ipairs(l) do t[i] = d.modId end return table.concat(t, ",") end
local function sorted(t) table.sort(t); return table.concat(t, ",") end
local function setupBoth() for _, W in ipairs(both) do W.setup(onSet(1, 60)); W.zero() end end

-- ---------------------------------------------------------------------------
section("c32-S1: a click walks the mods once")
do
    setupBoth()
    same("Mod001 off, 44 mods with it", function(W) W.s:toggle(W.m.mods.Mod001, true); return W.state() end)
    check("one walk over the mods for that click", B.C.updateView == 1, B.C.updateView)
    if HAVE_OLD then check("(it was one for each mod)", A.C.updateView > 40, A.C.updateView) end
    B.zero()
    same("Mod041 on, its two requirements with it", function(W) W.s:toggle(W.m.mods.Mod041, true); return W.state() end)
    check("one walk again", B.C.updateView == 1, B.C.updateView)
    same("Mod100 on: its rival cannot follow", function(W)
        W.s:toggle(W.m.mods.Mod100, true)
        local _, cannot = W.s:modsOnBatch({ "Mod101", "Mod110" }, {})
        return W.state() .. table.concat(cannot, ",")
    end)
    same("a batch of all of them", function(W)
        local want = {}
        for i = 1, N do want[idOf(i)] = true end
        W.s:applyOnSet(want, false)
        return W.state()
    end)
    check("the model's own walk is back after", rawget(B.m, "refreshMods") == nil and B.m._zedOne == nil)
    setupBoth()
    same("two rivals asked for in one batch", function(W) W.s:applyOnSet({ Mod100 = true, Mod101 = true }, false); return W.state() end)
    check("only one of them goes on", (B.m.mods.Mod100.isActive == true) ~= (B.m.mods.Mod101.isActive == true))
    -- (the game's cascade asks between two of its walks whether the next one can go on: oneRefresh answers it)
    setupBoth()
    same("a mod that needs both rivals", function(W) W.s:toggle(W.m.mods.Mod170, true); return W.state() end)
    check("the second rival stays off", B.m.mods.Mod170.isActive and B.m.mods.Mod100.isActive and not B.m.mods.Mod101.isActive)
    local ok = pcall(B.E.ZeD_MMMods.oneRefresh, B.m, function() B.m:refreshMods(); error("x") end)
    check("a fault inside: the walk is put back and the fault passed on", not ok and rawget(B.m, "refreshMods") == nil and B.m._zedOne == nil)
end

-- ---------------------------------------------------------------------------
section("c32-B2: the sorts")
if TWELVE then
    setupBoth()
    for _, W in ipairs(both) do
        W.FILES["ZeD_modsadded.txt"] = {}
        for i = 1, N do W.FILES["ZeD_modsadded.txt"][i] = idOf(i) .. "=" .. tostring((i * 37) % 50) end
    end
    for _, mode in ipairs({ "added", "updated", "kind" }) do
        same("sorted by " .. mode, function(W)
            W.s.sort = mode
            local r
            for _ = 1, 5 do W.clock = W.clock + 600; r = W.s:rows() end
            return names(r)
        end)
    end
    -- (the order alone would be the same by the game's table.sort: it compares every pair of rows already in order)
    B.setup(onSet(1, 60))
    B.FILES["ZeD_modsadded.txt"] = { "Mod007=5" }
    B.E.ZeD.ModKinds.added = nil
    local ts, sorts = table.sort, 0
    table.sort = function(...) sorts = sorts + 1; return ts(...) end
    for _, mode in ipairs({ "added", "updated", "kind" }) do B.s.sort = mode; B.s:rows() end
    table.sort = ts
    check("no sort by the game's own, nor for the file of when each was added", sorts == 0, sorts)
    check("(that file was written)", #B.FILES["ZeD_modsadded.txt"] == N, #B.FILES["ZeD_modsadded.txt"])
end

section("c32-S2: the rows, the counts and the problems wait for a change")
do
    setupBoth()
    for _, W in ipairs(both) do W.m.mods.Mod030.favorite = true end
    for _, f in ipairs({ "all", "enabled", "off", "favs", "maps", "problems", "conflicts" }) do
        same("the rows of " .. f, function(W) W.s.filter = f; W.clock = W.clock + 2000; return names(W.s:rows()) end)
    end
    same("the counts", function(W) W.clock = W.clock + 2000; return table.concat({ W.s:counts() }, ",") end)
    same("the problems in words", function(W)
        local t = {}
        for _, id in ipairs({ "Mod001", "Mod100", "Mod101", "Mod150", "Mod160" }) do t[#t + 1] = tostring(W.s:problem(W.m.mods[id])) end
        return table.concat(t, ";")
    end)
    B.s.filter = "problems"
    local r1 = B.s:rows()
    B.s:counts()
    B.zero()
    for _ = 1, 20 do B.clock = B.clock + 700; B.s:rows(); B.s:counts(); B.s:problem(B.m.mods.Mod100) end
    check("14 seconds with no change: the same rows", B.s:rows() == r1)
    check("and no mod asked", (B.C.isAvailableSelf or 0) == 0 and (B.C.getRequire or 0) == 0)
    for _, W in ipairs(both) do W.s.filter = "enabled"; W.s:rows(); W.s:toggle(W.m.mods.Mod100, true) end
    same("a mod on: the rows follow at once", function(W) return names(W.s:rows()) end)
    check("it is among them", names(B.s:rows()):find("Mod100", 1, true) ~= nil)
    same("and the counts", function(W) return table.concat({ W.s:counts() }, ",") end)
    for _, W in ipairs(both) do W.s.filter = "all"; W.s:rows(); W.s.findText = "mod04" end
    same("Find drops them", function(W) return names(W.s:rows()) end)
    for _, W in ipairs(both) do W.s.findText = "9012" end
    same("Find by Workshop number", function(W) return names(W.s:rows()) end)
    check("one mod", names(B.s:rows()) == "Mod012", names(B.s:rows()))
    for _, W in ipairs(both) do W.s.findText = ""; W.s.hideInc = true end
    same("Hide incompatible drops them", function(W) return names(W.s:rows()) end)
    for _, W in ipairs(both) do W.s.hideInc = false; W.s:rows() end
    -- one more mod, as a download brings it
    for _, W in ipairs(both) do
        local info = setmetatable({ getId = function() return "New1" end, getName = function() return "New1" end }, { __index = W.infos.Mod200 })
        local d = { modId = "New1", modInfo = info, name = "New1", category = "", isAvailable = true }
        W.m.mods.New1 = d
        W.m.sortedMods[#W.m.sortedMods + 1] = d
        W.clock = W.clock + 2000
    end
    same("one more mod in the list", function(W) return names(W.s:rows()) end)
    check("it is there", names(B.s:rows()):find("New1", 1, true) ~= nil)
    same("and it is counted", function(W) return table.concat({ W.s:counts() }, ",") end)
    -- a conflict found
    for _, W in ipairs(both) do
        W.s.filter = "conflicts"
        W.s:rows()
        local e = { kind = "file", loser = "Mod005", winner = "Mod006", things = { "media/lua/client/a.lua" }, nouns = {}, key = "k" }
        W.E.ZeD.ModScan.res = { byMod = { Mod005 = { e }, Mod006 = { e } }, overrides = {}, adds = {}, done = true, startedAt = 1 }
        W.clock = W.clock + 2000
    end
    same("a conflict found: the Conflicts tab", function(W) return names(W.s:rows()) end)
    check("both mods are there", names(B.s:rows()) == "Mod005,Mod006", names(B.s:rows()))
    same("and it is counted", function(W) return table.concat({ W.s:counts() }, ",") end)
    for _, W in ipairs(both) do W.E.ZeD.ModScan.hide(W.E.ZeD.ModScan.res.byMod.Mod005[1]) end
    check("hidden: gone at once", names(B.s:rows()) == "")
    check("and from the count", select(6, B.s:counts()) == 0, select(6, B.s:counts()))
    -- Steam's answer
    for _, W in ipairs(both) do
        W.s.filter, W.s.sort = "all", "updated"
        W.s:rows(); W.s:counts()
        local ws = W.E.ZeD.ModScan.ws
        ws.items = { ["9123"] = { id = "9123", title = "T", state = "ok", updated = 77, size = 1, children = 0 } }
        ws.order = { ws.items["9123"] }
        W.clock = W.clock + 2000
    end
    same("Steam answers: Updated follows", function(W) return names(W.s:rows()) end)
    if TWELVE then check("the mod with a date is first", B.s:rows()[1].modId == "Mod123", B.s:rows()[1].modId) end
    same("and the Workshop tab's count", function(W) return table.concat({ W.s:counts() }, ",") end)
end

section("what is kept goes with what it was made of")
do
    B.setup(onSet(1, 60))
    local s, m = B.s, B.m
    -- the load order
    local ids, place = s:onOrder()
    check("the order: kept", s:onOrder() == ids and #ids == 60 and place.Mod060 == 60, #ids)
    s:toggle(m.mods.Mod060, true)
    check("a mod off: made again", #s:onOrder() == 59 and select(2, s:onOrder()).Mod060 == nil, #s:onOrder())
    m:setModActive("Mod059", false)
    m:refreshMods()
    check("another part of the game turns one off: made again", #s:onOrder() == 58, #s:onOrder())
    m:setModActive("Mod059", true)
    m:refreshMods()
    s:pending()
    local was = B.E.ActiveMods.requiresResetLua
    B.E.ActiveMods.requiresResetLua = function() return true end
    s:toggle(m.mods.Mod060, true)
    check("back on, nothing waiting but the order", s:pending() == "UI_ZeD_Mods_PendingReload|UI_ZeD_Mods_LoadOrderChanged", s:pending())
    B.E.ActiveMods.requiresResetLua = was
    s:dirty()
    check("nothing waiting: no line, no Undo changes", s:pending() == nil and s._pendUndo == false)
    B.E.ActiveMods.requiresResetLua = function() return true end
    s:onOrder()
    s:saveOrder({ "Mod060", "Mod001" })
    check("the order saved: the new one at once", s:onOrder()[1] == "Mod060", s:onOrder()[1])
    check("and the band says so at once, with Undo changes", s:pending() ~= nil and s._pendUndo == true)
    B.E.ActiveMods.requiresResetLua = was
    -- the picked mod's description
    s:drawAbout(m.mods.Mod005, 0, 300, 0, 0, 600)
    B.zero()
    local said = {}
    s.drawText = function(_, l) said[#said + 1] = tostring(l) end
    s:drawAbout(m.mods.Mod005, 0, 300, 0, 0, 600)
    check("the description: read once", (B.C.getDescription or 0) == 0, B.C.getDescription)
    s:drawAbout(m.mods.Mod006, 0, 300, 0, 0, 600)
    s.drawText = noop
    check("another mod picked: its own", table.concat(said, "|"):find("About Mod006", 1, true) ~= nil)
    -- "added N minutes ago" goes on by itself
    if TWELVE then
        s.sort = "added"
        B.E.ZeD.ModKinds.addedAt = function() return 50 end
        local n1 = s:rowNote(m.mods.Mod005)
        B.clock = B.clock + 4000000
        check("the note under a mod moves on with the time", n1 ~= nil and s:rowNote(m.mods.Mod005) ~= n1, n1)
    end
    -- the list read again (a download while the screen is up): new records in the same table
    for _ = 1, 10 do s:warmFind() end
    for i = 1, N do local o, r = m.sortedMods[i], {}; for k, v in pairs(o) do r[k] = v end; m.sortedMods[i] = r; m.mods[r.modId] = r end
    m:refreshMods()
    for _ = 1, 10 do s:warmFind() end
    local held, stale = 0, 0
    for r in pairs(s._hay) do held = held + 1; if m.mods[r.modId] ~= r then stale = stale + 1 end end
    check("the list read again: Find's texts are of the records there now", held == N and stale == 0, held .. " " .. stale)
    -- an error's jump to a mod that is not in the list yet
    s._pendingJump = { name = "Late", file = "media/lua/client/L.lua" }
    for _ = 1, 3 do s:resolveJump() end
    local d = { modId = "Late", modInfo = B.infos.Mod200, name = "Late", category = "", isAvailable = true }
    m.mods.Late = d
    m.sortedMods[#m.sortedMods + 1] = d
    m:refreshMods()
    s:resolveJump()
    check("an error's jump: found once the list has its mod", s.sel == "Late" and s._pendingJump == nil and s._fileJump == "media/lua/client/L.lua", s.sel)
    -- the screen opened again
    s:rows(); s:counts()
    s._rowSpecs = { [d] = {} }
    s:onShow()
    check("the screen opened again: nothing is held by the records of the last visit",
        s._hay == nil and s._rowSpecs == nil and s._noteC == nil and s._rowsC == nil and s._cnt == nil and s._probC == nil and s._descC == nil)
end

section("c32-S2: the kinds, a slice each frame")
if TWELVE then
    B.setup(onSet(1, 60))
    B.E.ZeD.ModKinds.forget()
    B.s.sort = "kind"
    B.cost = 1
    local frames = 0
    local K = B.E.ZeD.ModKinds
    local now1, reads, most = K.kindNow, 0, 0
    K.kindNow = function(...) reads = reads + 1; return now1(...) end
    repeat
        frames, reads = frames + 1, 0
        B.s:rows()
        most = math.max(most, reads)
        B.clock = B.clock + 8
        if frames == 1 then check("(the first frame reads a share)", reads > 0 and reads < 10, reads); B.first = reads end
    until B.s._rowsC.known or frames > 5000
    K.kindNow = now1
    B.cost = 0
    check("one share a frame, on the frames that put the rows in order too", most == B.first, most .. " " .. tostring(B.first))
    check("a slice every frame: the 300 kinds known in under 400 frames", frames < 400, frames)
    local r = B.s:rows()
    B.zero()
    for _ = 1, 10 do B.clock = B.clock + 700; B.s:rows() end
    check("then nothing is read or sorted again", B.s:rows() == r and (B.C.fileExists or 0) == 0 and (B.C.maps or 0) == 0)
end

section("Find's texts are made a few each frame")
do
    B.setup(onSet(1, 60))
    B.zero()
    B.s:warmFind()
    check("40 in a frame", B.C.getWorkshopID == 40, B.C.getWorkshopID)
    for _ = 1, 10 do B.s:warmFind() end
    check("each mod once", B.C.getWorkshopID == N, B.C.getWorkshopID)
    B.s:rows()
    B.zero()
    B.s.findText = "mod1"
    check("the first letter then asks no mod", #B.s:rows() == 100 and (B.C.getWorkshopID or 0) == 0, #B.s:rows())
end

-- ---------------------------------------------------------------------------
section("c32-S4: the profiles")
do
    local function preset(from, to, extra) local t = {} for i = from, to do t[idOf(i)] = "" end if extra then t[extra] = "" end return t end
    setupBoth()
    for _, W in ipairs(both) do W.m.presets = { P1 = preset(1, 60), P2 = preset(50, 160), P3 = preset(1, 10, "Gone") } end
    local function diffOf(W, n)
        local d, t = W.s:profileDiff({ name = n }), {}
        for _, k in ipairs({ "on", "off", "missing", "cannot" }) do
            local l = {}
            for i, v in ipairs(d[k]) do l[i] = type(v) == "table" and v.modId or tostring(v) end
            t[#t + 1] = k .. "=" .. sorted(l)
        end
        return table.concat(t, ";")
    end
    for _, n in ipairs({ "P1", "P2", "P3" }) do same("what " .. n .. " would change", function(W) return diffOf(W, n) end) end
    same("the profile in use", function(W) return tostring(W.s:profileInUse()) end)
    check("it is P1", B.s:profileInUse() == "P1", B.s:profileInUse())
    local d1 = B.s:profileDiff({ name = "P2" })
    B.zero()
    for _ = 1, 10 do B.clock = B.clock + 1500; B.s:profileDiff({ name = "P2" }); B.s:profileInUse() end
    check("nothing worked out again while nothing changed", B.s:profileDiff({ name = "P2" }) == d1 and next(B.C) == nil, next(B.C))
    for _, W in ipairs(both) do W.s:toggle(W.m.mods.Mod060, true) end
    same("a mod off: P2 again", function(W) return diffOf(W, "P2") end)
    same("and no profile is in use", function(W) return tostring(W.s:profileInUse()) end)
    setupBoth()
    for _, W in ipairs(both) do W.m.presets = { P1 = preset(1, 60), P4 = preset(1, 60), P2 = preset(50, 160), P3 = preset(1, 10, "Gone with a name long enough for two lines of the pane") } end
    same("two profiles alike", function(W) return tostring(W.s:profileInUse()) end)
    for _, W in ipairs(both) do W.s.preset = "P4" end
    same("the one last loaded wins", function(W) return tostring(W.s:profileInUse()) end)
    check("at once", B.s:profileInUse() == "P4", B.s:profileInUse())
    -- the page as it is drawn: the lines in sight, their places and the length of the whole
    local function page(W, name, scroll)
        local s, t = W.s, {}
        local calls = 0
        s.psel, s.dscroll, s._hits, s._specs = name, scroll, {}, {}
        s.drawText = function(_, l, x, y) calls = calls + 1; if y > 40 and y < 240 then t[#t + 1] = tostring(l) .. "@" .. x .. "," .. y end end
        s:drawProfiles(0, 50, 600, 200)
        s.drawText = noop
        W.calls = calls
        return s._detail.contentH .. " " .. table.concat(t, " ")
    end
    for _, name in ipairs({ "P2", "P3", "P1" }) do
        for _, sc in ipairs({ 0, 300, 1100, 2400 }) do same("the pane of " .. name .. " scrolled by " .. sc, function(W) return page(W, name, sc) end) end
    end
    page(B, "P2", 300)
    check("P2's pane: the lines near the view, not its 150 mods", B.calls < 60, B.calls)
    -- (Dec 24 2026, QA's look: the line about No mods the band has no room for, over what loading it does)
    local note, noteY
    B.s.paneNote = function(_, t, _, _, y) note, noteY = t, y; return y + 20 end
    local function loadingY(t) return tonumber(t:match("ProfLoadingIt@%d+,(%d+)")) end
    local y0 = loadingY(page(B, nil, 0))
    check("No mods: nothing in the pane while the band says it", note == nil and y0 ~= nil, note)
    B.s._zedNote = "the whole line"
    local y1 = loadingY(page(B, nil, 0))
    check("no room in the band: the pane says it, over what loading it does", note == "the whole line" and y1 and noteY < y1 and y1 > y0, tostring(noteY) .. " " .. tostring(y1))
    note = nil
    page(B, "P2", 0)
    check("not in a saved profile's pane", note == nil, note)
    B.s._zedNote = nil
end

-- ---------------------------------------------------------------------------
section("c33-S2, c36-S1: what goes off with a mod")
do
    setupBoth()
    for _, W in ipairs(both) do W.E.ZeD.ModScan.res = { byMod = {}, overrides = {}, adds = {}, done = false, startedAt = 1 } end
    local function deps(W, id)
        local a, t = W.E.ZeD.ModSafety.forTurnOff(W.m, W.m.mods[id]), {}
        for i, x in ipairs(a.deps) do t[i] = x.name end
        return a.grade .. ":" .. #t .. ":" .. sorted(t)
    end
    for _, id in ipairs({ "Mod001", "Mod002", "Mod003", "Mod050" }) do same("with " .. id, function(W) return deps(W, id) end) end
    B.zero()
    check("44 of them with Mod001", deps(B, "Mod001"):find(":44:", 1, true) ~= nil, deps(B, "Mod001"))
    check("no mod asked for what it needs", (B.C.getRequire or 0) == 0, B.C.getRequire)
    local s, n = B.s, 0
    local SF = B.E.ZeD.ModSafety
    local real = SF.forTurnOff
    SF.forTurnOff = function(...) n = n + 1; return real(...) end
    local function draw(id) s:drawTurnOff(B.m.mods[id], 0, 300, 0, 0, 600) end
    for _ = 1, 30 do draw("Mod001") end
    check("30 frames of the About tab: once", n == 1, n)
    draw("Mod002")
    check("another mod picked: again", n == 2, n)
    B.E.ZeD.ModScan.res.done = true
    draw("Mod002")
    check("the scan done: again", n == 3, n)
    s:toggle(B.m.mods.Mod041, true)
    draw("Mod002")
    check("a mod off: again", n == 4, n)
    B.m:refreshMods()
    draw("Mod002")
    check("the list walked again by the game (another list opened): again", n == 5, n)
    SF.forTurnOff = real
    A.s:toggle(A.m.mods.Mod041, true)
    same("Mod002 with one of its five off", function(W) return deps(W, "Mod002") end)
    check("four go off with it", deps(B, "Mod002"):find(":4:", 1, true) ~= nil, deps(B, "Mod002"))
end

section("whether anything changed, for the Options tab's button")
do
    B.setup(onSet(1, 60))
    local s = B.s
    check("nothing yet", s:unsaved() == false)
    B.zero()
    for _ = 1, 10 do B.clock = B.clock + 500; s:unsaved() end
    check("not asked again", (B.C.requiresResetLua or 0) == 0, B.C.requiresResetLua)
    s:toggle(B.m.mods.Mod060, true)
    check("a mod off: yes", s:unsaved() == true)
    s:toggle(B.m.mods.Mod060, true)
    check("back on: no", s:unsaved() == false)
    local was = B.E.ActiveMods.requiresResetLua
    B.E.ActiveMods.requiresResetLua = function() return true end
    s:saveOrder({ "Mod060", "Mod001" })
    check("the load order changed: yes", s:unsaved() == true)
    B.E.ActiveMods.requiresResetLua = was
end

-- ---------------------------------------------------------------------------
section("c32-S3, c36-S4: a mod's files")
do
    for _, W in ipairs(both) do
        W.loadedMods = { "Mod001", "Mod002" }   -- (as from the start: the game loads them once)
        W.DISK = { Mod001 = {}, Mod002 = { ["media/lua/client/B.lua"] = { "x" } } }
        W.lua = {}
        for i = 1, 120 do
            local side = (i % 3 == 0) and "shared" or ((i % 3 == 1) and "client" or "server")
            local p = "media/lua/" .. side .. "/Sub/File" .. string.format("%03d", (i * 7) % 121) .. ".lua"
            W.DISK.Mod001[p] = { "F = {}" }
            W.lua[#W.lua + 1] = (i % 2 == 0) and ("D:\\Media\\Steam\\Mod001\\42\\" .. p:gsub("/", "\\")) or ("D:/Media/Steam/Mod001/common/" .. p)
        end
        W.lua[#W.lua + 1] = "D:/Media/Steam/Mod002/42/media/lua/client/B.lua"
        W.lua[#W.lua + 1] = "D:/Media/Steam/Mod001/42/media/registries.lua"
        for i = 1, 500 do W.lua[#W.lua + 1] = "E:/Game/media/lua/client/ISUI/G" .. i .. ".lua" end
        W.setup({ "Mod001", "Mod002" })
    end
    local function list(W, id) local t = {} for i, f in ipairs(W.E.ZeD.ModFiles.files(id)) do t[i] = f.side .. ":" .. f.sub .. ":" .. f.key end return table.concat(t, " ") end
    same("the files of a mod, in a library under D:/Media", function(W) return list(W, "Mod001") end)
    check("all 120 of them", #B.E.ZeD.ModFiles.files("Mod001") == 120, #B.E.ZeD.ModFiles.files("Mod001"))
    B.zero()
    same("the next mod's", function(W) return list(W, "Mod002") end)
    check("the next mod picked asks for its own file only", B.C.getLoadedLua == 1, B.C.getLoadedLua)
    local l1 = B.E.ZeD.ModFiles.files("Mod001")
    check("a mod's list is kept", B.E.ZeD.ModFiles.files("Mod001") == l1)
    B.fire("OnGameStart")
    B.zero()
    check("a game starting drops what was read", B.E.ZeD.ModFiles.files("Mod001") ~= l1 and (B.C.getLoadedLua or 0) >= #B.lua, B.C.getLoadedLua)
    same("read again, the same files", function(W) return list(W, "Mod001") end)
    B.zero()
    for _ = 1, 50 do B.E.ZeD.ModFiles.isGameFile("media/lua/client/ISUI/New.lua") end
    check("the build is asked once", (B.C.getCore or 0) <= 1, B.C.getCore)
    -- the tab: the same places for every row, and only those near worked out
    for _, W in ipairs(both) do
        local s = W.s
        s.stepFiles = noop
        s.canSwitchFiles, s.canSwitchBack = function() return false end, function() return false end
        s.fileState = function() W.C.state = (W.C.state or 0) + 1; return "on" end
        s.drawFileCard = function(_, _, _, _, _, _, y) return y + 100 end
    end
    local function tab(W, scroll, focus, sel)
        W.zero()
        W.s._specs, W.s._hits, W.s.focusId, W.s.fileSel = {}, {}, focus, sel
        local y = W.s:drawFilesTab(W.m.mods.Mod001, 0, 300, 50 - scroll, 50, 300)
        local seen = { tostring(y) }
        for _, h in ipairs(W.s._hits) do seen[#seen + 1] = h.id .. "@" .. h.y .. "+" .. h.h end
        return table.concat(seen, " ")
    end
    for _, k in ipairs({ { 0 }, { 900 }, { 2000, "mfile:70" }, { 99999 } }) do
        same("the tab scrolled by " .. k[1], function(W) return tab(W, k[1], k[2]) end)
    end
    same("with a file picked out of sight", function(W) return tab(W, 2000, nil, W.E.ZeD.ModFiles.files("Mod001")[3].path) end)
    tab(B, 900, "mfile:100")
    check("a frame works out the rows near, not all 120", B.C.state < 60, B.C.state)
    local ids = {}
    for _, sp in ipairs(B.s._specs) do ids[sp.id] = true end
    check("the controller's stops: the first, the last, the focused one and those beside it",
        ids["mfile:1"] and ids["mfile:120"] and ids["mfile:99"] and ids["mfile:100"] and ids["mfile:101"])
end

section("the lines of a mod's file")
do
    for _, W in ipairs(both) do
        W.DISK.Mod001["media/a.txt"] = { "one", "two", "three" }
        W.DISK.Mod001["media/b.txt"] = { "one", "two", "BREAK", "four" }
    end
    same("a whole file", function(W) return table.concat(W.E.ZeD.ModSettings.readLines("Mod001", "media/a.txt"), "|") end)
    same("one that fails partway keeps the lines before", function(W) return table.concat(W.E.ZeD.ModSettings.readLines("Mod001", "media/b.txt"), "|") end)
    same("none", function(W) return tostring(W.E.ZeD.ModSettings.readLines("Mod001", "media/none.txt")) end)
end

section("a reset's look through a mod's code (builds before 42.23)")
do
    for _, W in ipairs(both) do
        W.E.ZeD.Compat.perModStorage = function() return false end
        W.loadedMods, W.DISK.Mod020 = {}, {}
        for i = 1, 40 do W.DISK.Mod020["media/lua/client/R" .. i .. ".lua"] = { 'local f = "settings' .. i .. '.ini"', "x", "y" } end
        W.FILES["settings7.ini"] = { "a=1" }
        W.E.listFilesInZomboidLuaDirectory = function(d) return W.jarr(d == "" and { "settings7.ini", "other.ini" } or {}) end
        W.cost = 1
        W.frames = 0
        repeat W.frames = W.frames + 1; W.found = W.E.ZeD.ModReset.find("Mod020") until W.found or W.frames > 500
        W.cost = 0
        W.E.ZeD.Compat.perModStorage = nil
    end
    same("what it finds", function(W) local t = {} for i, f in ipairs(W.found and W.found.files or {}) do t[i] = tostring(type(f) == "table" and (f.path or f.name or f[1]) or f) end return #t .. sorted(t) .. tostring(W.found and W.found.any) end)
    check("the settings file it names", B.found ~= nil and B.found.any == true)
    check("a few files a frame", B.frames > 5 and B.frames < 100, B.frames)
end

section("c33-S1, c36-S7: the file picker")
do
    local P, s = B.E.ZeD.ModPicks, B.s
    local la, lb = { "a", "b", "c", "d" }, { "a", "x", "c", "d" }
    local nd, ne = 0, 0
    local dc, ex, li = P.diffCount, P.excerpt, P.lines
    P.lines = function(id) return id == "Mod001" and la or lb end
    P.diffCount = function(...) nd = nd + 1; return dc(...) end
    P.excerpt = function(...) ne = ne + 1; return ex(...) end
    s.pickFor, s.pickFiles, s.pickDraft = { loser = "Mod001", winner = "Mod002" }, { "media/lua/client/A.lua" }, {}
    s._hits, s._specs = {}, {}
    for _ = 1, 20 do s:drawPickCompare(0, 0, 600, 500) end
    check("20 frames: compared once", nd == 1 and ne == 1, nd .. " " .. ne)
    s:drawPickCompare(0, 0, 600, 900)
    check("taller boxes: the lines again, not the count", nd == 1 and ne == 2, nd .. " " .. ne)
    lb = { "a", "b", "c", "d" }
    s:drawPickCompare(0, 0, 600, 900)
    check("a copy read again: both", nd == 2 and ne == 3, nd .. " " .. ne)
    P.diffCount, P.excerpt, P.lines = dc, ex, li
    for _, W in ipairs(both) do W.E.ZeD.ModPicks.commit({ "media/lua/client/A.lua" }, { ["media/lua/client/A.lua"] = "Mod001" }) end
    same("the picks as written", function(W) return table.concat(W.FILES["ZeD_picks.txt"] or {}, "\n") end)
    check("the pick is in the file", table.concat(B.FILES["ZeD_picks.txt"] or {}, "\n"):find("pick=media/lua/client/A.lua|Mod001", 1, true) ~= nil)
    B.zero()
    B.failWrites = true
    local ok = pcall(P.commit, { "media/lua/client/A.lua" }, {})
    B.failWrites = nil
    check("a write that fails: the file shut, no fault", ok and (B.C.closed or 0) >= 1, B.C.closed)
end

-- ---------------------------------------------------------------------------
section("the conflict scan")
do
    for _, W in ipairs(both) do
        W.loadedMods, W.DISK, W.lua = {}, {}, {}
        for i = 1, 30 do
            local id = idOf(i)
            W.loadedMods[i] = id
            W.DISK[id] = { ["media/lua/client/Own" .. i .. ".lua"] = { "x" } }
            W.lua[#W.lua + 1] = "D:/Media/Steam/" .. id .. "/42/media/lua/client/Own" .. i .. ".lua"
        end
        W.DISK.Mod003["media/lua/client/Shared.lua"] = { "a" }
        W.DISK.Mod004["media/lua/client/Shared.lua"] = { "b" }
        W.DISK.Mod005["media/lua/client/Shared.lua"] = { "b" }
        W.lua[#W.lua + 1] = "D:/Media/Steam/Mod005/42/media/lua/client/Shared.lua"
        W.E.ZeD.ModPicks.reset()
        W.E.ZeD.ModScan.start()
        W.cost = 1
        local steps = 0
        while W.E.ZeD.ModScan.scanning() and steps < 5000 do W.E.ZeD.ModScan.step(); steps = steps + 1 end
        W.cost = 0
        check("the scan ends", steps < 5000, steps)
    end
    same("the conflicts found", function(W)
        local t = {}
        for id, l in pairs(W.E.ZeD.ModScan.res.byMod) do for _, e in ipairs(l) do t[#t + 1] = id .. "=" .. e.key .. ":" .. table.concat(e.things, "+") .. ":" .. tostring(e.same) .. tostring(e.sameAll) end end
        return sorted(t)
    end)
    local e3 = B.E.ZeD.ModScan.res.byMod.Mod003 or {}
    check("Shared.lua: Mod003's copy never runs, Mod004's is the same text", #e3 == 1 and e3[1].winner == "Mod005" and B.E.ZeD.ModScan.sameFor("Mod004") == 1, #e3)
end

section("Steam's answer")
do
    local titles = 0
    local function item(i, title, upd)
        return { getIDString = function() return tostring(9000 + i) end, getTitle = function() titles = titles + 1; return title or ("T" .. string.format("%03d", (i * 7) % 211)) end,
                 getState = function() return "Subscribed|Installed" end, getTimeUpdated = function() return upd or 5 end,
                 getFileSize = function() return 10 end, getNumChildren = function() return 0 end }
    end
    local function answer(W, change)
        local l = {}
        for i = 1, 200 do l[i] = item(i) end
        if change then l[7] = item(7, "Anew", 9) end
        W.clock = W.clock + 60000
        W.E.ZeD.ModScan.wsPoll(true)
        W.steam.fn(W.steam.target, "Completed", W.jarr(l))
    end
    for _, W in ipairs(both) do answer(W) end
    same("200 items by title", function(W) local t = {} for i, it in ipairs(W.E.ZeD.ModScan.ws.order) do t[i] = it.id .. it.title .. it.state .. it.updated end return #t .. table.concat(t, ",") end)
    local MS = B.E.ZeD.ModScan
    local items, order = MS.ws.items, MS.ws.order
    answer(B)
    check("nothing new: the same tables", MS.ws.items == items and MS.ws.order == order and MS.ws.pending == false)
    B.cost = 1
    titles = 0
    answer(B, true)
    check("a long answer: a few items a frame, the old list still up", titles < 10 and MS.ws.pending == true and MS.ws.items == items, titles)
    local frames = 0
    while MS.ws.pending and frames < 1000 do MS.wsPoll(true); frames = frames + 1 end
    B.cost = 0
    check("then the whole of it, sorted", MS.ws.items ~= items and #MS.ws.order == 200 and MS.ws.order[1].title == "Anew" and frames > 10, frames)
    check("the item that updated while the game ran is noted", MS.ws.updatedNow["9007"] == true)
    B.loadedMods = { "Mod001", "Mod007" }
    check("and its mod named", table.concat(MS.updatedLoaded(), ",") == "Mod007", table.concat(MS.updatedLoaded(), ","))
    B.zero()
    MS.updatedLoaded()
    check("no mod asked again", (B.C.getWorkshopID or 0) == 0, B.C.getWorkshopID)
    MS.ws.updatedNow = {}
    check("nothing updated: none", #MS.updatedLoaded() == 0)
    B.clock = B.clock + 60000
    MS.wsPoll(true)
    check("a question out", MS.ws.pending == true)
    B.steam.fn(B.steam.target, "Failed", nil)
    check("a failed answer lets the next be asked", MS.ws.pending == false)
    B.clock = B.clock + 60000
    MS.wsPoll(true)
    B.steam.fn(B.steam.target, "Completed", { size = function() return 3 end, get = function() error("gone") end })
    check("an answer that cannot be read: no fault, and the list stays", MS.ws.pending == false and #MS.ws.order == 200)
end

section("the folders' file")
do
    same("coded names read twice", function(W)
        local F = W.E.ZeD.ModFolders
        local lines = { "version=2", "next=3", "folder=1|1|" .. F.encode("My folder"), "member=" .. F.encode("Mod | 1") .. "|1", "member=" .. F.encode("Mod002") .. "|1" }
        local t = {}
        for _ = 1, 2 do local M = F.parse(lines); for k, v in pairs(M.member) do t[#t + 1] = k .. "=" .. v end; t[#t + 1] = M.folders[1].name end
        return sorted(t)
    end)
    local F = B.E.ZeD.ModFolders
    local dec, n = F.decodeV2, 0
    F.decodeV2 = function(v) n = n + 1; return dec(v) end
    local lines = { "version=2", "next=3", "folder=1|1|" .. F.encode("Other folder"), "member=" .. F.encode("Mod099") .. "|1" }
    for _ = 1, 3 do F.parse(lines) end
    F.decodeV2 = dec
    check("each coded name put together once", n == 2, n)
end

print("speed_mods_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
