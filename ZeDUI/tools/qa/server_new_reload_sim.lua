-- server_new_reload_sim.lua: new server settings survive the reload Choose Mods' NEXT makes (QA, Dec 11 2026).
-- The real newAfterReload from ZeD_MainMenuServer.lua, on fakes of the game's pages.
-- Run: lua51 server_new_reload_sim.lua (from ZeDUI/tools/qa)
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail and (": " .. tostring(detail)) or "")) end
end
local function readFile(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local ROOT = string.gsub(arg and arg[0] or "", "server_new_reload_sim%.lua$", "") .. "../../../"
local src = readFile(ROOT .. "42/media/lua/client/ZeD/ZeD_MainMenuServer.lua")
local block = src:match("(local NEW_RELOAD = .-\nMM%.serverNewAfterReload = newAfterReload)")
assert(block, "newAfterReload not in ZeD_MainMenuServer.lua")

local function split(s) local t = {}; for p in (s .. ";"):gmatch("([^;]*);") do if p ~= "" then t[#t + 1] = p end end; return t end
local function arr(t) return { size = function() return #t end, get = function(_, i) return t[i + 1] end } end

local W   -- the world of one case
local function newWorld(o)
    local w = { saved = o.saved or {}, picked = o.picked or {}, loaded = o.loaded or o.picked or {}, calls = {}, nexts = 0 }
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
    function S.pageNew:onButtonNext()   -- Page2:onButtonNext as the game has it
        self:setVisible(false)
        local st = { name = self.entry:getText(), mods = "" }
        function st:getServerOptions() return { getOptionByName = function(_, n) assert(n == "Mods"); return { getValue = function() return st.mods end, setValue = function(_, v) st.mods = v end } end } end
        cw.settings = st
        cw:aboutToShow()
        cw:setVisible(true)
    end
    w.S, w.cw = S, cw
    return w
end

ZeD = { MainMenu = {} }
local env = setmetatable({
    MM = ZeD.MainMenu,
    sss = function() return W.S end,
    byGame = function(pg, fn, done) W.calls[#W.calls + 1] = pg; fn(pg); if done then done() end; return true end,
    onlyZeDDiffers = function(ids)
        local a, b = {}, {}
        for _, id in ipairs(W.loaded) do if id ~= "ZeD_UI" then a[#a + 1] = id end end
        for _, id in ipairs(ids) do if id ~= "ZeD_UI" then b[#b + 1] = id end end
        if #a ~= #b then return false end
        for i = 1, #a do if a[i] ~= b[i] then return false end end
        return true
    end,
    modsNext = function(cw)
        W.nexts = W.nexts + 1
        W.nextIds = {}
        for _, it in ipairs(cw.listbox.items) do W.nextIds[#W.nextIds + 1] = it.item.modID end
    end,
    getServerSettingsManager = function() return { isValidNewName = function(_, n) return not W.saved[n] end } end,
    ActiveMods = { getById = function(id) assert(id == "serversettings"); return { getMods = function() return arr(W.picked) end } end },
}, { __index = _G })
local chunk = assert(loadstring("local sss, byGame, onlyZeDDiffers, modsNext = sss, byGame, onlyZeDDiffers, modsNext\n" .. block))
setfenv(chunk, env)
chunk()
local run = ZeD.MainMenu.serverNewAfterReload
check("SRC newAfterReload exported", type(run) == "function")

-- 1. the QA case: new servertest, ZeD and Seasonal Cicadas picked, both now loaded
W = newWorld({ picked = { "ZeD_UI", "BroodXIX" } })
local r = run("ServerSettingsChange=servertest")
check("NEW made again", r == true and #W.calls == 1 and W.calls[1] == W.S.pageNew, #W.calls)
check("NEW under the same name", W.cw.settings and W.cw.settings.name == "servertest", W.cw.settings and W.cw.settings.name)
check("NEW keeps the mods picked", W.cw.settings and W.cw.settings.mods == "ZeD_UI;BroodXIX", W.cw.settings and W.cw.settings.mods)
check("NEW goes on to the editor", W.nexts == 1 and table.concat(W.nextIds or {}, ";") == "ZeD_UI;BroodXIX", W.nexts)
check("NEW list page hidden", W.S.pageStart.vis == false)

-- 2. ZeD alone picked after an earlier try left another mod loaded (QA's knock-on)
W = newWorld({ picked = { "ZeD_UI" } })
run("ServerSettingsChange=servertest")
check("ZED ONLY goes on", W.nexts == 1 and W.cw.settings.mods == "ZeD_UI", W.nexts)

-- 3. saved settings: the game reopens them, nothing here
W = newWorld({ picked = { "ZeD_UI", "BroodXIX" }, saved = { servertest = true } })
r = run("ServerSettingsChange=servertest")
check("SAVED left to the game", r == false and #W.calls == 0 and W.nexts == 0 and W.S.pageStart.vis == true)

-- 4. the game already opened the editor
W = newWorld({ picked = { "ZeD_UI", "BroodXIX" }, editOpen = true })
r = run("ServerSettingsChange=servertest")
check("EDIT OPEN left alone", r == false and #W.calls == 0)

-- 5. other reloads
for _, why in ipairs({ "ServerSettingsReturnToDefault", "modsChanged", "", "ServerSettingsChange=" }) do
    W = newWorld({ picked = { "ZeD_UI" } })
    r = run(why)
    check("OTHER reason '" .. why .. "' ignored", r == false and #W.calls == 0)
end
W = newWorld({ picked = { "ZeD_UI" } })
check("NIL reason ignored", run(nil) == false and #W.calls == 0)

-- 6. no mods picked
W = newWorld({ picked = {} })
check("NO MODS ignored", run("ServerSettingsChange=servertest") == false and #W.calls == 0)

-- 7. loaded mods differ from the picks: Choose Mods stays open with them, no second reload
W = newWorld({ picked = { "ZeD_UI", "BroodXIX" }, loaded = { "ZeD_UI" } })
run("ServerSettingsChange=servertest")
check("DIFFERS stays on Choose Mods", W.nexts == 0 and W.cw.vis == true and #W.cw.listbox.items == 2)

-- 8. a name with "=" in it is taken whole
W = newWorld({ picked = { "ZeD_UI" } })
run("ServerSettingsChange=a=b")
check("NAME with '=' whole", W.cw.settings and W.cw.settings.name == "a=b", W.cw.settings and W.cw.settings.name)

-- 9. wiring: the game's screen file is loaded first (its own reload handler runs before this one), and the hook
-- is a caught OnResetLua handler
local reqAt = src:find('require "OptionScreens/ServerSettingsScreen"', 1, true)
local hookAt = src:find("Events.OnResetLua.Add(function(reason) pcall(newAfterReload, reason) end)", 1, true)
check("WIRE handler added after the game's file", reqAt and hookAt and reqAt < hookAt)
check("WIRE after modsNext", hookAt and src:find("local function modsNext", 1, true) < hookAt)

print("server_new_reload_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
