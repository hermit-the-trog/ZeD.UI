-- ZeDUI/tools/qa/gamecall_sim.lua  (Dec 9 2026, 42.23 RC3, Build): the game's own menu functions run by the game.
-- 42.23 RC3 refuses its save calls when any function from a mod file is on the Lua stack. ZeD_GameCall.lua hands the
-- game's function to a game button whose update the engine calls straight from Java. Loads the real ZeD_GameCall.lua
-- over a faked ISButton, ISUIElement and interface list (one engine pass = each element's update, then its
-- children's, as UIElement.update does), and reads the sources that use it.
--   RUN    on 42.23: nothing runs at the call; one engine pass runs fn(target, button, args) once with the fields on
--          the button, then done; the button leaves the list; a second pass runs nothing
--   UPDATE the button's update is the game's own ISButton.forceClick (no ZeD function under the game's), its click
--          sound off
--   OLD    before 42.23: at once, the same arguments, done after
--   WIRED  the main screen's build is the game's own again (ZeD attaches after, on the game's events); Continue, a
--          save's Play, New game, Next on world / sandbox / spawn / traits / looks, a question's answer, a save's mod
--          list accept and the Load screen's list, delete, rename, player and folder go through it
--   HOST   the Host screen and the server settings: the files' calls never with ZeD on the stack, one at a time
-- Run from the repo root:  lua51 ZeDUI/tools/qa/gamecall_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]gamecall_sim%.lua$", "")
local Z = ROOT .. "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function readFile(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end

function require() end
local UI = {}
local function el(o)
    o = o or {}
    o.children = {}
    o.visible = true
    function o:initialise() end
    function o:instantiate() self.javaObject = {} end
    function o:addChild(c) self.children[#self.children + 1] = c; c.parent = self end
    function o:addToUIManager() UI[#UI + 1] = self end
    function o:removeFromUIManager() for i, e in ipairs(UI) do if e == self then table.remove(UI, i); return end end end
    function o:getIsVisible() return self.visible end
    return o
end
ISUIElement = { new = function(_, x, y, w, h) return el({}) end }
local sounds = {}
ISButton = {}
function ISButton.forceClick(self)
    if not self:getIsVisible() or not self.enable then return end
    sounds[#sounds + 1] = self.sounds.activate
    self.onclick(self.target, self, self.onClickArgs[1], self.onClickArgs[2], self.onClickArgs[3], self.onClickArgs[4])
end
function ISButton:new(x, y, w, h, title, target, onclick)
    local o = el({ target = target, onclick = onclick, onClickArgs = {}, enable = true, sounds = { activate = "UIActivateButton" } })
    return o
end
-- one engine pass: every element in the list, its own update first, then its children's
local P = pcall   -- (the engine's LuaCaller.pcallvoid: an update that fails is caught, the children still update)
local update
update = function(e) if e.update then P(e.update, e) end; for _, c in ipairs(e.children) do update(c) end end
local function pass() local list = {}; for i, e in ipairs(UI) do list[i] = e end; for _, e in ipairs(list) do update(e) end end

local ver = 23
rawset = nil   -- (QA, Dec 9 2026: rawset failed in ZeD_GameCall.finish on RC3; the code must not need it)
ZeD = { Compat = { atLeast = function(a, b) return a < 42 or (a == 42 and ver >= b) end } }
assert(loadfile(Z .. "ZeD_GameCall.lua"))()
local GC = ZeD.GameCall

-- RUN
local got, doneN = {}, 0
local target = { name = "ls" }
local function fn(t, b, a1, a2) got[#got + 1] = { t = t, internal = b.internal, a1 = a1, a2 = a2, upd = rawget(b, "update") } end
GC.call(target, fn, { "one", "two" }, { fields = { internal = "YES" }, done = function() doneN = doneN + 1 end })
check("RUN nothing runs at the call", #got == 0 and doneN == 0)
check("RUN one button in the list", #UI == 1)
check("UPDATE the button's update is the game's forceClick", rawget(UI[1], "update") == ISButton.forceClick)
check("UPDATE its click sound is off", UI[1].sounds.activate == "")
pass()
check("RUN one pass runs it once", #got == 1, #got)
check("RUN the target, the fields and the arguments", got[1] and got[1].t == target and got[1].internal == "YES" and got[1].a1 == "one" and got[1].a2 == "two")
check("RUN done after", doneN == 1)
check("RUN the button leaves the list", #UI == 0)
check("RUN the silent sound was the one played", sounds[1] == "")
pass()
check("RUN a second pass runs nothing", #got == 1 and doneN == 1)
-- a button the list still holds after finish (a removal that did not take) never presses again
local stuck = nil
GC.call(target, fn, nil, { done = function() stuck = UI[1] end })
local keepRemove = UI[1].removeFromUIManager
UI[1].removeFromUIManager = function() error("no") end
pass()
local before = #got
if stuck then update(stuck) end
check("RUN a button left in the list after finish never presses again", stuck ~= nil and #got == before, #got - before)
UI = {}
-- two calls in one pass both run, each once
local got0, done0 = #got, doneN
GC.call(target, fn, nil, { done = function() doneN = doneN + 1 end })
GC.call(target, fn, nil, { done = function() doneN = doneN + 1 end })
pass(); pass()
check("RUN two calls, each once", #got == got0 + 2 and doneN == done0 + 2, #got - got0)
-- a function that fails still lets the button go
GC.call(target, function() error("boom") end, nil, {})
pass()
check("RUN a failing function: the button still leaves the list", #UI == 0, #UI)
-- the game reloads its Lua inside the call: the old file's globals are gone, finish still runs without a call to nil
do
    local keepZeD, keepPcall = ZeD, pcall
    local doneR = 0
    GC.call(target, function() ZeD = nil end, nil, { done = function() doneR = doneR + 1 end })
    local ok, err = keepPcall(pass)
    local held0 = #UI
    ZeD = keepZeD
    check("RELOAD finish after a reload: no error", ok, err)
    check("RELOAD no call back into the old screens", doneR == 0)
    local held = UI[1]
    local before = #got
    if held then keepPcall(update, held) end
    check("RELOAD the button left behind never presses or reads a global", held == nil or (#got == before and held.update ~= ISButton.forceClick))
    UI = {}
end
-- the item handler
MainScreen = { _zedItemOrig = function(item, x) got[#got + 1] = { item = item } end }
GC.item({ internal = "LATESTSAVE" })
UI = {}
-- OLD
ver = 22
got, doneN = {}, 0
GC.call(target, fn, { "a" }, { fields = { internal = "NEXT" }, done = function() doneN = doneN + 1 end })
check("OLD at once, before 42.23", #got == 1 and got[1].internal == "NEXT" and got[1].a1 == "a" and doneN == 1 and #UI == 0)

-- WIRED
local mm = readFile(Z .. "Overrides/MainMenu.lua")
check("WIRED the main screen's build is the game's own", mm:find("function MainScreen:instantiate", 1, true) == nil
    and mm:find("MainScreen.instantiate = O.instantiate", 1, true) ~= nil)
check("WIRED ZeD attaches after the game's own handlers", mm:find("Events.OnMainMenuEnter.Add(afterInstantiate)", 1, true) ~= nil
    and mm:find("Events.OnGameStart.Add(afterInstantiate)", 1, true) ~= nil)
check("WIRED safe mode's menu items", mm:find("ZeD.GameCall.item(item)", 1, true) ~= nil)
check("WIRED the menu items", readFile(Z .. "ZeD_MainMenuOptions.lua"):find("return ZeD.GameCall.item(item)", 1, true) ~= nil)
local sv = readFile(Z .. "ZeD_MainMenuSaves.lua")
check("WIRED a save's Play", sv:find("ZeD.GameCall.call(stand, LoadGameScreen.clickPlay)", 1, true) ~= nil and sv:find("MainScreen.continueLatestSave(", 1, true) == nil)
check("WIRED New game", sv:find("ZeD.GameCall.call(ng, NewGameScreen.clickPlay)", 1, true) ~= nil)
check("WIRED spawn Next", select(2, readFile(Z .. "ZeD_MainMenuSpawn.lua"):gsub("ZeD%.GameCall%.call%(v, ", "")) == 2)
for f, v in pairs({ Looks = "v", Traits = "p", World = "w", Sandbox = "s" }) do
    local src = readFile(Z .. "ZeD_MainMenu" .. f .. ".lua")
    local ok = src:find("ZeD.GameCall.call(" .. v .. ", " .. v .. ".onOptionMouseDown", 1, true) ~= nil
    if f == "Looks" or f == "Traits" then   -- (punch 317: through MM.handOver, which brings the desk back when a mod refuses)
        ok = src:find("MM.handOver(" .. v .. ", " .. v .. ".onOptionMouseDown", 1, true) ~= nil
            and readFile(Z .. "ZeD_MainMenu.lua"):find("ZeD.GameCall.call(screen, fn, nil, { fields = fields, done", 1, true) ~= nil
    end
    check("WIRED " .. f .. " Next", ok)
end
check("WIRED a question's answer", readFile(Z .. "ZeD_Prompt.lua"):find("GC.call(target, fn, { p1, p2 }", 1, true) ~= nil)
check("WIRED a save's mod list accept", readFile(Z .. "ZeD_MainMenuMods.lua"):find("ZeD.GameCall.call(m, m.acceptChanges", 1, true) ~= nil)
local sa = readFile(Z .. "ZeD_SaveAccess.lua")
for _, w in ipairs({ "LoadGameScreen.setSaveGamesList", "LoadGameScreen.onDeleteModalClick", "ls.configPanel.onRenameSavefile",
                     "ls.configPanel.onPlayerSelected", "ls.configPanel.onBrowseFiles" }) do
    check("WIRED the Load screen's " .. w, sa:find(w, 1, true) ~= nil)
end
check("WIRED no Load screen function called from ZeD directly", sa:find("ls:setSaveGamesList()", 1, true) == nil
    and sa:find("cp:onRenameSavefile()", 1, true) == nil and sa:find("LoadGameScreen.onDeleteModalClick(ls", 1, true) == nil)

-- HOST (Ache, Dec 10 2026, "Can't host a game with this mod enabled"): the Host screen and the server settings. The
-- real ZeD_MainMenuHost.lua over a faked host screen whose file calls fail, as the game's do up to RC3, when a ZeD
-- file is on the stack.
do
    ver = 23
    UI = {}
    local sv2 = readFile(Z .. "ZeD_MainMenuServer.lua")
    for _, w in ipairs({ "p1:onButtonEdit()", "p1:onButtonBack()", "S.pageNew:onButtonNext()", "p:onButtonAccept()", "S.pageDelete:onButtonAccept()",
                         "cw:onButtonNext()", "pe:onButtonSave()", "S.pageSpawnPoints:onButtonAccept()", "panel:onButtonApplyPreset()" }) do
        check("HOST server settings: not called from ZeD: " .. w, sv2:find(w, 1, true) == nil)
    end
    check("HOST the menu's Host a game", readFile(Z .. "ZeD_MainMenu.lua"):find("ZeD.GameCall.call(c, c.aboutToShow", 1, true) ~= nil)
    check("HOST the stick's hold is one local, named before its first use", sv2:find("local holdJoypad", 1, true) ~= nil
        and sv2:find("local holdJoypad", 1, true) < sv2:find("holdJoypad()", 1, true) and sv2:find("local function holdJoypad", 1, true) == nil)
    local clock, ran, refused = 5000, {}, 0
    local function files(what)
        if debug.traceback():find("ZeD_MainMenuHost", 1, true) then refused = refused + 1; error(what .. " is not available to mods (mod ZeD_UI)") end
        ran[#ran + 1] = what
    end
    local c = { uiStatus = "idle", abortButton = {}, accountNameEntry = { getText = function() return "Angel" end } }
    function c:isVisible() return true end
    function c:onStartButtonDown() files("start"); self.uiStatus = "launching" end
    function c:onEditSettings() files("edit") end
    function c:onBackButtonDown() files("back") end
    function c:onDeleteWorldStep2(button) if button.internal == "YES" then files("delete") end end
    function c:onSettingsSelected() files("pick") end
    local keep = { MainScreen, getSteamModeActive, checkServerName, CoopConnection, ZeD_MMWindow }
    MainScreen = { instance = { onlineCoopScreen = c }, _zedItemOrig = MainScreen._zedItemOrig }
    getSteamModeActive = function() return true end
    checkServerName = function() return nil end
    CoopConnection = { servername = "servertest" }
    local items
    ZeD.MainMenu = { U = {}, ui = {}, ctx = {}, now = function() return clock end, clickSound = function() end, addView = function() end,
                     openPopup = function(_, l) items = l end, showView = function() end }
    ZeD.T = { px = function(n) return n end }
    ZeD_MMWindow = { derive = function() return {} end }
    assert(loadfile(Z .. "ZeD_MainMenuHost.lua"))()
    local H = ZeD_MMHost
    local h = setmetatable({ confirm = false }, { __index = H })
    h:start()
    check("HOST Start runs nothing with ZeD on the stack", #ran == 0 and refused == 0)
    h:start()
    pass(); pass()
    check("HOST Start, pressed twice, launches once", #ran == 1 and ran[1] == "start" and c.uiStatus == "launching" and refused == 0, #ran)
    h:start(); pass()
    check("HOST no second start while a server starts", #ran == 1)
    c.uiStatus = "idle"
    h:editSettings(); pass()
    h:back(); pass()
    h.confirm = "deleteWorld"; h:answer(true); pass()
    c.options, c.selected, c.target, c.onChange = { "a", "b" }, 1, c, c.onSettingsSelected
    function c:getOptionText(i) return self.options[i] end
    h:openCombo(c, {}); items[2].fn(); pass()
    check("HOST settings, Back, delete and the settings' pick, each by the game", table.concat(ran, ",") == "start,edit,back,delete,pick" and refused == 0
        and c.selected == 2, table.concat(ran, ",") .. " refused " .. refused)
    ver = 22
    h:editSettings()
    check("HOST before 42.23: at once", refused == 1 and #UI == 0)   -- (refused only by this sim's fake)
    -- the note when the server has no ZeD (Hermit, Dec 10 2026)
    local wsList = {}
    -- the real helper the note and the server settings' Save share (ZeD_MainMenuServer.lua)
    local helper = sv2:match("(function MM%.serverWorkshopMissing.-\nend)")
    assert(helper, "serverWorkshopMissing not in ZeD_MainMenuServer.lua")
    assert(loadstring("local MM = ZeD.MainMenu" .. "\n" .. helper))()
    local disk, reads, refuse = { bare = "", other = "\\Foo;Bar", on = "Foo;ZeD_UI", on2 = "\\ZeD_UI;Foo", near = "ZeD_UI_More" }, 0, false
    local notes = {}
    ZeD.Compat.refuses = function(n) return notes[n] == true end
    ZeD.Compat.noteRefused = function(n, err) if tostring(err):find("not available to mods", 1, true) then notes[n] = true; return true end; return false end
    serverFileExists = function(n) return disk[n:gsub("%.ini$", "")] ~= nil end
    ServerSettings = { new = function(n)
        return { loadFiles = function() reads = reads + 1; if refuse then error("ServerSettings.loadFiles is not available to mods (mod ZeD_UI)") end end,
                 getServerOptions = function() return { getOptionByName = function(_, o) return { getValue = function()
                     if o == "WorkshopItems" then return wsList[n] or "" end
                     return disk[n] end } end } end } end }
    getText = function() return "Manage settings..." end
    ZeD.MainMenu.ui.plain = function(t) return t end
    ZeD.tr = function(k, a1) return k .. ":" .. tostring(a1) end
    local function noteOn(n) CoopConnection.servername = n; return h:zedOffNote() end
    local NOTE = "UI_ZeD_Host_ZedOff:Manage settings"
    check("NOTE a server with no mods", noteOn("bare") == NOTE, noteOn("bare"))
    check("NOTE a server never started", noteOn("servertest") == NOTE)
    check("NOTE a server with other mods", noteOn("other") == NOTE and noteOn("near") == NOTE)
    check("NOTE none when ZeD is in its mods", noteOn("on") == nil and noteOn("on2") == nil)
    -- (Ache, Dec 11 2026: ZeD on the Mods list, the Steam Workshop list empty, and the server ran without it)
    local keepInfo = getModInfoByID
    getModInfoByID = function(id) if id == "ZeD_UI" then return { getWorkshopID = function() return "3848838351" end } end end
    disk.wsoff, disk.wson, wsList.wson = "ZeD_UI", "ZeD_UI;Foo", "111;3848838351"
    check("NOTE a Workshop ZeD on the Mods list but not the Workshop list: ZeD is off there", noteOn("wsoff") == NOTE, noteOn("wsoff"))
    check("NOTE none when both lists have it", noteOn("wson") == nil, noteOn("wson"))
    getModInfoByID = function(id) if id == "ZeD_UI" then return { getWorkshopID = function() return "" end } end end
    disk.dev = "ZeD_UI"
    check("NOTE a copy from a folder needs no number", noteOn("dev") == nil)
    getModInfoByID = function(id)
        local w = ({ ZeD_UI = "3848838351", Foo = "222", Bar = "222", Loose = "" })[id]
        if w then return { getWorkshopID = function() return w end } end
    end
    local M = ZeD.MainMenu.serverWorkshopMissing
    local got = M({ "\\ZeD_UI", "Foo", "Bar", "Loose", "Gone" }, { ["111"] = true })
    check("SAVE the Workshop numbers the list lacks, once each, none for a folder mod or one not installed", table.concat(got, ";") == "3848838351;222", table.concat(got, ";"))
    check("SAVE none when the list has them", #M({ "ZeD_UI", "Foo" }, { ["3848838351"] = true, ["222"] = true }) == 0)
    -- the Save itself: the real fillWorkshop on the game's two panels
    local fill = sv2:match("(function ZeD_MMServer:fillWorkshop.-\nend)")
    assert(fill, "fillWorkshop not in ZeD_MainMenuServer.lua")
    local keepSrv = ZeD_MMServer
    ZeD_MMServer = {}
    assert(loadstring("local MM = ZeD.MainMenu" .. "\n" .. fill))()
    local added = {}
    local wp = { listbox = { items = { { item = { workshopID = "111" } } } }, addItemToList = function(_, w) added[#added + 1] = w end }
    local mp = { listbox = { items = { { item = { modID = "ZeD_UI" } }, { item = { modID = "Foo" } } } } }
    local srv = { customPanel = function(_, t) return ({ ServerSettingsScreenWorkshopPanel = wp, ServerSettingsScreenModsPanel = mp })[t] end }
    local n = ZeD_MMServer.fillWorkshop(srv)
    check("SAVE the server's Workshop list gets ZeD's number and the other mods' before the game saves", n == 2 and table.concat(added, ";") == "3848838351;222", table.concat(added, ";"))
    check("HOST Save fills the Workshop list first", sv2:find("pcall(self.fillWorkshop, self)", 1, true) ~= nil
        and sv2:find("pcall(self.fillWorkshop, self)", 1, true) < sv2:find("byGame(pe, pe.onButtonSave)", 1, true))
    ZeD_MMServer, getModInfoByID = keepSrv, keepInfo
    noteOn("on2")   -- (back on the server the checks below read again)
    local r0 = reads
    for _ = 1, 50 do h:zedOffNote() end
    check("NOTE not read every frame", reads == r0, reads - r0)
    disk.on2 = ""
    c.accountNameEntry.getText = function() return "" end
    h.account = { setText = function() end }
    h:onShow()
    check("NOTE read again as the screen opens", h:zedOffNote() == NOTE)
    refuse = true
    check("NOTE nothing said where the game refuses the files, and not asked again", noteOn("bare") == nil and noteOn("other") == nil and reads == r0 + 2, reads - r0)
    ver, UI = 23, {}
    ZeD.MainMenu, ZeD.T, ZeD.tr = nil, nil, nil
    MainScreen, getSteamModeActive, checkServerName, CoopConnection, ZeD_MMWindow = keep[1], keep[2], keep[3], keep[4], keep[5]
end

-- SAVES: the Load screen's list read by the game, then told; delete then a fresh read
ver = 23
UI = {}
ZeD.Compat.refuses = function(name) return true end
ZeD.Compat.noteRefused = function() return true end
local reads = 0
LoadGameScreen = {}
function LoadGameScreen.setSaveGamesList(self)
    reads = reads + 1
    self.listCache, self.listbox.items = {}, {}
    for _, k in ipairs(self._disk) do
        self.listCache[k] = { gameMode = "Sandbox", saveName = k:match("[^/]+$"), playerAlive = true, lastPlayed = "x" }
        self.listbox.items[#self.listbox.items + 1] = { text = k }
    end
end
function LoadGameScreen.onDeleteModalClick(self, button)
    if button.internal ~= "YES" then return end
    local sel = self.listbox.items[self.listbox.selected]
    for i, k in ipairs(self._disk) do if k == sel.text then table.remove(self._disk, i); break end end
end
local ls = { _disk = { "Sandbox/A", "Sandbox/B" }, listbox = { items = {} }, configPanel = {} }
function ls:isVisible() return false end
function ls:setVisible() end
MainScreen = { instance = { loadScreen = ls }, _zedItemOrig = MainScreen._zedItemOrig }
getFileSeparator = function() return "/" end
assert(loadfile(Z .. "ZeD_SaveAccess.lua"))()
local SA = ZeD.SaveAccess
local told = 0
SA.onRead(function() told = told + 1; SA.forget(); SA.keys() end)
check("SAVES nothing read before the game has run it", #SA.keys() == 0 and reads == 0)
pass()
check("SAVES one engine pass reads the list once", reads == 1, reads)
check("SAVES the keys in the game's order", table.concat(SA.keys(), ",") == "Sandbox/A,Sandbox/B")
check("SAVES the info from the game's list", SA.info("Sandbox/B") and SA.info("Sandbox/B").saveName == "B")
check("SAVES the views were told, and a listener's forget asks nothing more", told == 1 and #UI == 0)
pass()
check("SAVES no read again until asked", reads == 1)
Core = { getMyDocumentFolder = function() return "Docs" end }
fileExists = function() return true end
local reloaded = 0
getTexture = function(path) return { reloadFromFile = function() reloaded = reloaded + 1 end } end
Texture = { reload = function() reloaded = reloaded + 1 end }
check("SAVES a save's picture loads", SA.ownPicture("Sandbox/B") ~= nil)
local after = nil
SA.delete("Sandbox/A", function(ok) SA.afterRead(function() after = SA.keys() end) end)
pass()   -- the game's delete
pass()   -- the game's fresh read
local okF, errF = pcall(SA.forget)
check("SAVES forget after a delete (the list's flag, not the pictures' table)", okF, errF)
local okP, errP = pcall(SA.ownPicture, "Sandbox/B")
check("SAVES the picture after a delete: read again from its file", okP and reloaded == 1, tostring(errP) .. " " .. reloaded)
-- Choose mods: the game's own, on this save's row, the pad's focus handed through and put back
local chose = nil
ls.joyfocus = "mine"
function ls.configPanel.onChooseMods(cp, button)
    chose = { row = ls.listbox.items[ls.listbox.selected].text, joy = ls.joyfocus, cp = cp }
end
SA.chooseMods("Sandbox/B", "pad1")
check("MODS nothing at the call", chose == nil)
pass()
check("MODS the game's Choose mods ran on the save's row with the pad", chose and chose.row == "Sandbox/B" and chose.joy == "pad1" and chose.cp == ls.configPanel)
check("MODS the Load screen's own pad focus back after", ls.joyfocus == "mine" and #UI == 0)
check("MODS a save not in the list: nothing asked", SA.chooseMods("Sandbox/Nope", nil) == false and #UI == 0)
check("WIRED a save's Choose mods", readFile(Z .. "ZeD_MainMenuSaves.lua"):find("return ZeD.SaveAccess.chooseMods(s.key, jd)", 1, true) ~= nil)
check("SAVES delete by the game, then a fresh read", after and table.concat(after, ",") == "Sandbox/B", after and table.concat(after, ","))

local mt = readFile(Z .. "MapsTab.lua")
check("WIRED the map's labels loaded by the game's mini-map code", mt:find("ZeD.GameCall.call(stand, mini,", 1, true) ~= nil and mt:find("local gameMini = ISMiniMapInner and ISMiniMapInner.prerender", 1, true) ~= nil
    and mt:find("ISWorldMap.initDataAndStyle(mp)", 1, true) == nil)

print("gamecall_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
