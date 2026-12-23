-- server_new_reload_sim.lua: new server settings survive the reload Choose Mods' NEXT makes (QA, Dec 11 and Dec 22 2026).
-- The real modsNext and newAfterReload from ZeD_MainMenuServer.lua, on fakes of the game's pages and of its lists of
-- mods (ActiveMods: they outlive the reload, the Lua does not).
-- Run: lua51 server_new_reload_sim.lua (from ZeDUI/tools/qa)
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail and (": " .. tostring(detail)) or "")) end
end
local function readFile(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local ROOT = string.gsub(arg and arg[0] or "", "server_new_reload_sim%.lua$", "") .. "../../../"
local src = readFile((arg and arg[1]) or (ROOT .. "42/media/lua/client/ZeD/ZeD_MainMenuServer.lua"))
local block = src:match("(local function onlyZeDDiffers.-\nMM%.serverNewAfterReload = newAfterReload)")
assert(block, "onlyZeDDiffers to newAfterReload not in ZeD_MainMenuServer.lua")
block = block .. "\nMM._modsNext = modsNext"

local function split(s) local t = {}; for p in (s .. ";"):gmatch("([^;]*);") do if p ~= "" then t[#t + 1] = p end end; return t end
local function arr(t)   -- a Java list
    return { t = t, size = function() return #t end, get = function(_, i) return t[i + 1] end, add = function(_, v) t[#t + 1] = v end,
             clear = function() for i = #t, 1, -1 do t[i] = nil end end }
end
local function same(a, b) return table.concat(a, ";") == table.concat(b, ";") end

local W, J   -- the world of one case; J: the game's own lists, kept through a reload
local function activeMods()   -- (as the game's class has it: getById makes a list the first time)
    local A = {}
    function A.getById(id)
        if not J.lists[id] then
            local l = { mods = arr({}), order = arr({}) }
            function l:getMods() return self.mods end
            function l:getMapOrder() return self.order end
            function l:clear() self.mods:clear(); self.order:clear() end
            function l:isModActive(m) for _, x in ipairs(self.mods.t) do if x == m then return true end end; return false end
            function l:setModActive(m, on) assert(on == true); if not self:isModActive(m) then self.mods:add(m) end end
            J.lists[id] = l
        end
        return J.lists[id]
    end
    function A.requiresResetLua(l) return not same(l.mods.t, J.loaded) end
    return A
end
local ZeD
local function startLua(o)   -- the game's Lua starts: its pages new, ZeD's file read again
    local w = { calls = {}, resets = {}, editor = nil }
    local function page(vis) return { vis = vis or false, setVisible = function(self, v) self.vis = v end, getIsVisible = function(self) return self.vis end } end
    local S = { pageStart = page(true), pageNew = page(false), pageEdit = page(o.editOpen) }
    local cw = page(false)
    cw.listbox = { items = {} }
    function cw:aboutToShow()
        self.listbox.items = {}
        for _, id in ipairs(split(self.settings.mods)) do self.listbox.items[#self.listbox.items + 1] = { item = { modID = id } } end
    end
    S.pageEdit.chooseModsWindow = cw
    S.pageNew.entry = { text = "", getText = function(self) return self.text end, setText = function(self, t) self.text = t end }
    function S.pageNew:aboutToShow() self.entry:setText("servertest9") end
    local function settings(name, mods)
        local st = { name = name, mods = mods or "" }
        function st:getName() return self.name end
        function st:getServerOptions() return { getOptionByName = function(_, n) assert(n == "Mods"); return { getValue = function() return st.mods end, setValue = function(_, v) st.mods = v end } end } end
        return st
    end
    w.settings = settings
    function S.pageNew:onButtonNext()   -- Page2:onButtonNext as the game has it
        self:setVisible(false)
        cw.settings = settings(self.entry:getText())
        cw:aboutToShow()
        cw:setVisible(true)
    end
    w.S, w.cw = S, cw
    ZeD = { MainMenu = {} }
    local env
    env = setmetatable({
        MM = ZeD.MainMenu, ZED_ID = "ZeD_UI",
        sss = function() return S end,
        byGame = function(pg, fn, done) w.calls[#w.calls + 1] = pg; local r = fn(pg); if not (w.resets[1]) and done then done() end; return true end,
        getActivatedMods = function() return arr(J.loaded) end,
        getServerSettingsManager = function() return { isValidNewName = function(_, n) return not J.saved[n] end } end,
        ActiveMods = activeMods(),
    }, { __index = _G })
    function cw:onButtonNext()   -- ChooseModsWindow:onButtonNext as the game has it
        self:setVisible(false)
        local am = env.ActiveMods.getById("serversettings")
        am:getMods():clear()
        for _, it in ipairs(self.listbox.items) do am:getMods():add(it.item.modID) end
        if env.ActiveMods.requiresResetLua(am) then
            local l = {}; for i, m in ipairs(am:getMods().t) do l[i] = m end
            w.resets[#w.resets + 1] = { mods = l, reason = "ServerSettingsChange=" .. self.settings:getName() }
        else
            w.editor = { name = self.settings:getName(), opt = self.settings.mods, mods = table.concat(am:getMods().t, ";") }
            S.pageEdit:setVisible(true)
        end
    end
    local chunk = assert(loadstring("local sss, byGame = sss, byGame\n" .. block))
    setfenv(chunk, env)
    chunk()
    w.env = env
    w.run = ZeD.MainMenu.serverNewAfterReload
    w.next = ZeD.MainMenu._modsNext
    return w
end
-- a case that begins after the reload: the mods picked, for the settings of that name
local function after(o)
    J = { saved = o.saved or {}, loaded = o.loaded or o.picked or {}, lists = {} }
    W = startLua(o)
    local l = W.env.ActiveMods.getById("ZeD_newServer")
    for _, m in ipairs(o.picked or {}) do l:getMods():add(m) end
    if o.whose ~= false then l:getMapOrder():add(o.whose or "servertest") end
    return W
end
-- the whole way: at the menu with these mods on, New with this name, these picked, NEXT, and the reload if one comes
local function whole(name, on, picked, saved)
    J = { saved = saved or {}, loaded = on, lists = {} }
    W = startLua({})
    W.cw.settings = W.settings(name, table.concat(picked, ";"))
    W.cw:aboutToShow(); W.cw:setVisible(true)
    W.next(W.cw)
    local r = W.resets[1]
    if not r then return W, nil end
    J.loaded = r.mods
    local zed = false
    for _, m in ipairs(r.mods) do if m == "ZeD_UI" then zed = true end end
    if not zed then return W, r, "ZeD is off" end      -- (nothing of ZeD's runs: the game's own list, the new settings gone)
    W = startLua({})
    W.run(r.reason)
    return W, r
end

W = after({ picked = { "ZeD_UI", "BroodXIX" } })
check("SRC newAfterReload exported", type(W.run) == "function")

-- 1. the QA case: new servertest, ZeD and Seasonal Cicadas picked, both now loaded
local r = W.run("ServerSettingsChange=servertest")
check("NEW made again", r == true and W.calls[1] == W.S.pageNew, #W.calls)
check("NEW under the same name", W.cw.settings and W.cw.settings.name == "servertest", W.cw.settings and W.cw.settings.name)
check("NEW keeps the mods picked", W.cw.settings and W.cw.settings.mods == "ZeD_UI;BroodXIX", W.cw.settings and W.cw.settings.mods)
check("NEW goes on to the editor", W.editor and W.editor.mods == "ZeD_UI;BroodXIX" and #W.resets == 0)
check("NEW list page hidden", W.S.pageStart.vis == false)

-- 2. ZeD alone picked after an earlier try left another mod loaded (QA's knock-on)
W = after({ picked = { "ZeD_UI" } })
W.run("ServerSettingsChange=servertest")
check("ZED ONLY goes on", W.editor and W.editor.mods == "ZeD_UI")

-- 3. saved settings: the game reopens them, nothing here
W = after({ picked = { "ZeD_UI", "BroodXIX" }, saved = { servertest = true } })
r = W.run("ServerSettingsChange=servertest")
check("SAVED left to the game", r == false and #W.calls == 0 and not W.editor and W.S.pageStart.vis == true)

-- 4. the game already opened the editor
W = after({ picked = { "ZeD_UI", "BroodXIX" }, editOpen = true })
r = W.run("ServerSettingsChange=servertest")
check("EDIT OPEN left alone", r == false and #W.calls == 0)

-- 5. other reloads
for _, why in ipairs({ "ServerSettingsReturnToDefault", "modsChanged", "", "ServerSettingsChange=" }) do
    W = after({ picked = { "ZeD_UI" } })
    r = W.run(why)
    check("OTHER reason '" .. why .. "' ignored", r == false and #W.calls == 0)
end
W = after({ picked = { "ZeD_UI" } })
check("NIL reason ignored", W.run(nil) == false and #W.calls == 0)

-- 6. a reload that was not this one's (nothing kept, or kept for other settings)
W = after({ picked = {}, whose = false })
check("NOTHING KEPT ignored", W.run("ServerSettingsChange=servertest") == false and #W.calls == 0)
W = after({ picked = { "ZeD_UI" }, whose = "another" })
check("OTHER SETTINGS ignored", W.run("ServerSettingsChange=servertest") == false and #W.calls == 0)

-- 7. loaded mods differ from the picks: Choose Mods stays open with them, no second reload
W = after({ picked = { "ZeD_UI", "BroodXIX" }, loaded = { "ZeD_UI" } })
W.run("ServerSettingsChange=servertest")
check("DIFFERS stays on Choose Mods", not W.editor and #W.resets == 0 and W.cw.vis == true and #W.cw.listbox.items == 2)

-- 8. a name with "=" in it is taken whole
W = after({ picked = { "ZeD_UI" }, whose = "a=b" })
W.run("ServerSettingsChange=a=b")
check("NAME with '=' whole", W.cw.settings and W.cw.settings.name == "a=b", W.cw.settings and W.cw.settings.name)

-- 9. the whole way (QA, Dec 22 2026: with ZeD not picked the reload put ZeD away too and the new settings were gone)
for _, c in ipairs({
    { "no mods, another on at the menu", { "ZeD_UI", "LifestyleHobbies" }, {} },
    { "a mod but not ZeD", { "ZeD_UI", "LifestyleHobbies" }, { "BroodXIX" } },
    { "ZeD and a mod", { "ZeD_UI", "LifestyleHobbies" }, { "BroodXIX", "ZeD_UI" } },
    { "one of the two on", { "LifestyleHobbies", "ZeD_UI", "BroodXIX" }, { "LifestyleHobbies" } },
}) do
    local w, rr, off = whole("QA new", c[2], c[3])
    check("WHOLE " .. c[1] .. ": one reload, ZeD stays on", rr ~= nil and not off and #w.resets == 0, off)
    check("WHOLE " .. c[1] .. ": the editor opens on the new settings", w.editor and w.editor.name == "QA new", off or (w.editor and w.editor.name))
    check("WHOLE " .. c[1] .. ": the server's mods are the ones picked", w.editor and w.editor.opt == table.concat(c[3], ";") and w.editor.mods == table.concat(c[3], ";"), w.editor and (w.editor.opt .. " / " .. w.editor.mods))
end
do  -- only ZeD on at the menu, none picked: no reload at all
    local w, rr = whole("QA new", { "ZeD_UI" }, {})
    check("WHOLE only ZeD on, none picked: no reload", rr == nil and w.editor and w.editor.opt == "" and w.editor.mods == "")
    -- saved settings are the game's to reopen: their reload is as the game makes it
    w, rr = whole("saved one", { "ZeD_UI", "LifestyleHobbies" }, { "BroodXIX" }, { ["saved one"] = true })
    check("WHOLE saved settings: the game's own reload", rr ~= nil and table.concat(rr.mods, ";") == "BroodXIX", rr and table.concat(rr.mods, ";"))
    -- twice in a row: the first try's list is not in the second
    whole("QA one", { "ZeD_UI", "LifestyleHobbies" }, { "BroodXIX" })
    local l = J.lists["ZeD_newServer"]
    check("WHOLE the kept list is emptied after use", l and l.mods:size() == 0 and l.order:size() == 0)
end

-- 10. wiring: the game's screen file is loaded first (its own reload handler runs before this one), and the hook
-- is a caught OnResetLua handler
local reqAt = src:find('require "OptionScreens/ServerSettingsScreen"', 1, true)
local hookAt = src:find("Events.OnResetLua.Add(function(reason) pcall(newAfterReload, reason) end)", 1, true)
check("WIRE handler added after the game's file", reqAt and hookAt and reqAt < hookAt)
check("WIRE after modsNext", hookAt and src:find("local function modsNext", 1, true) < hookAt)

print("server_new_reload_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
