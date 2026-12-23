-- ZeDUI/tools/qa/menu_leave_sim.lua  (Dec 22 2026): what was typed or changed on the main menu is not lost by leaving a
-- window the short way (the menu bar, a desktop icon, the power button, File > Continue). The real ZeD_MainMenuMail.lua,
-- ZeD_MailStore.lua, ZeD_MainMenuNotes.lua, ZeD_MainMenuOptions.lua, ZeD_MainMenuSandbox.lua, ZeD_MainMenuServer.lua and
-- ZeD_MainMenuJoin.lua run on Lua 5.1 over desk_stub.lua, with the real MM.leaveGuard, MM.leaveRun and MM.showView cut out
-- of ZeD_MainMenu.lua. It checks:
--   Mail     a half-written letter is on the disk when the window is left or a game starts, comes back in its own mailbox
--            after a restart, and is gone once it is sent or thrown away
--   Options  Back's question first, then Discard changes or Apply goes on with the move; Options picked again keeps the changes
--   Server   the same for the settings and for a region's spawn points; Keep editing stays; a Lua reload is not talked over
--            in a running game Escape and a controller's Start (the real hook, cut out of Overrides/Prompts.lua) ask first,
--            and Apply goes on to the game with its font or display questions answered
--   Join     the form and its words are still there on return; Cancel on a new server keeps its words, never a password
-- What it can't show: the drawing, the game's own pages (stood in for by what their Lua does).
-- Run from the repo root:  lua51 ZeDUI/tools/qa/menu_leave_sim.lua   (SIM_ROOT=<another tree>/ runs it on that tree's files)
-- It prints FAIL lines and a last line "menu_leave_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = os.getenv("SIM_ROOT") or string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]menu_leave_sim%.lua$", "")
local CDIR = ROOT .. "42/media/lua/client/ZeD/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(s) print("-- " .. s) end
-- a part that stops on an error is one failure, and the parts after it still run
local function part(name, fn)
    section(name)
    local ok, err = pcall(fn)
    if not ok then check(name .. ": runs to its end", false, err) end
end

local D = dofile(ROOT .. "ZeDUI/tools/qa/desk_stub.lua")
local W, DISK = D.W, D.DISK

-- the real way off a view, in place of the stub's: before the notes file wraps it
local MENU
do
    local f = assert(io.open(CDIR .. "ZeD_MainMenu.lua", "rb"))
    MENU = string.gsub(f:read("*a"), "\r\n", "\n")
    f:close()
end
local M = { inGame = false, delay = 0, bottomPanel = { vis = true } }
function M.bottomPanel:isVisible() return self.vis end
function M.bottomPanel:setVisible(v) self.vis = v end
MainScreen = { onMenuItemMouseDownMainMenu = function() end, instance = M, resetLuaIfNeeded = function() end }
local function realLeave()
    local MM = ZeD.MainMenu
    MM.unfocusEntries = function() end
    MM.isUp = function() return true end
    local src = "local MM = ZeD.MainMenu\nlocal function ms() return MainScreen.instance end\n"
    for _, n in ipairs({ "leaveGuard", "pauseHolds", "leaveRun", "showView" }) do
        src = src .. assert(string.match(MENU, "\n(function MM%." .. n .. "%(.-\nend\n)"), n)
    end
    assert(loadstring(src, "@leave"))()
end

-- ---------------------------------------------------------------------------
-- MAIL
-- ---------------------------------------------------------------------------
local MM, MS, mw
-- the game's Lua starting over: every file read again, only the disk carried across
local function restart()
    ZeD.MailStore, ZeD.DeskNotes = nil, nil
    MM = ZeD.MainMenu
    for k in pairs(MM) do if string.find(tostring(k), "^_") then MM[k] = nil end end
    MM.views, MM.leftApps, MM.flushNotepad = {}, nil, nil
    realLeave()
    D.boot(ROOT, true)
    MS = ZeD.MailStore
    mw = D.buildDesk().mailWin
end
local function onDisk(word)
    for _, text in pairs(DISK) do if string.find(text, word, 1, true) then return true end end
    return false
end
part("Mail: a half-written letter", function()
    restart()
    local rosa = MS.box("10.0.0.5:16261", "Rosa", "Test Server"); MS.dialed(rosa)
    W.clock = W.clock + 5000
    local ned = MS.box("192.168.1.9:16261", "Ned", "Other Place"); MS.dialed(ned)
    local boxFile = DISK[MS.fileOf(rosa.n)]
    MM.showView("mail"); D.frame()
    mw.boxKey = rosa.key
    mw:startCompose(); D.frame()
    mw.toEntry:setText("Ada"); mw.subjEntry:setText("nails"); mw.textEntry:setText("Half a letter | with a bar\nand a second line")
    MM.showView("main")
    check("left by the menu bar: the letter is on the disk", onDisk("Half a letter"))
    check("the mailbox's own file is not written for it", DISK[MS.fileOf(rosa.n)] == boxFile)
    MM.showView("mail"); D.frame()
    check("shown again: still writing it", mw.compose ~= nil and mw.toEntry:getText() == "Ada")
    mw.textEntry:setText("A longer letter")
    MM.flushNotepad()          -- (what File > Continue runs before the game's own item: ZeD_MainMenu.lua's fire)
    check("a game started from the window: kept first", onDisk("A longer letter"))
    restart()
    MM.showView("mail"); D.frame()
    check("after a restart: the letter is open again", mw.compose ~= nil and mw.textEntry:getText() == "A longer letter"
        and mw.toEntry:getText() == "Ada" and mw.subjEntry:getText() == "nails", mw.compose and mw.textEntry:getText())
    check("in its own mailbox, not the one dialed into last", mw:box().user == "Rosa", mw:box().user)
    check("its fields show", mw.textEntry:isVisible() == true)
    mw:cancelCompose(false)
    check("Cancel asks about it", mw.confirm == "discard", mw.confirm)
    mw:cancelCompose(true)
    check("thrown away: gone from the disk", mw.compose == nil and not onDisk("A longer letter"))
    restart()
    MM.showView("mail"); D.frame()
    check("and it does not come back", mw.compose == nil)
    -- sent
    mw:startCompose("Ada", "", ""); mw.textEntry:setText("Ready to go")
    MM.showView("main"); MM.showView("mail"); D.frame()
    mw:put()
    restart()
    MM.showView("mail"); D.frame()
    check("put in the Outbox: no draft left", mw.compose == nil)
    -- both presses in one frame: one letter in the Outbox
    mw:startCompose("Ada", "", ""); mw.textEntry:setText("Only once")
    local out = #MS.load(mw:box()).outbox
    mw:put(); mw:put(); D.frame(2000)
    check("Put in Outbox twice in a frame: one letter, no draft", #MS.load(mw:box()).outbox == out + 1 and MS.draft() == nil, #MS.load(mw:box()).outbox - out)
    -- only a name typed yet
    mw:startCompose(); mw.toEntry:setText("Bo")
    MM.showView("main"); restart()
    MM.showView("mail"); D.frame()
    check("a letter with only its To typed comes back", mw.compose ~= nil and mw.toEntry:getText() == "Bo" and mw.textEntry:getText() == "", mw.compose and mw.toEntry:getText())
    mw:cancelCompose(true)
    -- a write that fails is not taken for kept
    mw:startCompose(); mw.textEntry:setText("Written on the second try")
    local writer = MS.io.writer
    MS.io.writer = function() return nil end
    mw:keepDraft()
    MS.io.writer = writer
    mw:keepDraft()
    check("a write that failed is tried again", onDisk("Written on the second try"))
    mw:cancelCompose(true)
    -- typed and left alone: kept while the window is up, not only on the way out
    mw:startCompose(); mw.textEntry:setText("Typed and the power went")
    D.frame(2000)
    check("kept while it is written", onDisk("Typed and the power went"))
    -- an untouched reply is no draft
    mw:cancelCompose(true)
    mw:startCompose("Ada", "Re: x", "> quoted only")
    MM.showView("main")
    check("an untouched reply keeps nothing", not onDisk("quoted only"))
    -- a mailbox that is gone: its letter opens in no other
    MS.saveDraft("nowhere/Nobody", "Ada", "", "For another mailbox")
    restart()
    MM.showView("mail"); D.frame()
    check("a letter whose mailbox is gone opens in no other", mw.compose == nil)
end)

-- ---------------------------------------------------------------------------
-- THE WINDOWS OVER THE GAME'S SCREENS
-- ---------------------------------------------------------------------------
MM = ZeD.MainMenu
MM.views, MM.flushNotepad = {}, nil
realLeave()
UIFont = setmetatable({}, { __index = function(_, k) return k end })
GameKeyboard = { setDoLuaKeyPressed = function() end }
Joypad = {}
MainOptions = { loadKeys = function() end }
ISTextEntryBox.setMasked = function() end
MM.dropWheel = function() return false end
ZeD.GameCall = { call = function(t, fn, _, o) fn(t); if o and o.done then o.done() end; return true end }
ZeD.QuickChords = { defaultName = function() return nil end }
local GO = { changed = false, restored = 0, applied = 0 }
function GO:restoreOriginalValues() self.restored = self.restored + 1; self.back() end
local mainOptions = { gameOptions = GO, resetLua = false, toUI = function() end }
M.mainOptions = mainOptions
local function load(name)
    local real = require
    require = function() end
    local ok, err = pcall(function() assert(loadfile(CDIR .. name))() end)
    require = real
    if not ok then check(name .. " loads", false, err) end
end
for _, n in ipairs({ "OptionGroups", "Options", "Sandbox", "Server", "Join" }) do load("ZeD_MainMenu" .. n .. ".lua") end
local root = ISPanel:new(0, 0, 1920, 1080)
MM.root = root
root.win = ZeD_MMWindow.new(ZeD_MMWindow, "main"); root:addChild(root.win)
MM.view = "main"
MM.activeWindow = function() return ({ options = root.optsWin, srvset = root.srvWin, join = root.joinWin })[MM.view] or root.win end
local STRIP
local strip = MM.ui.stripSpecs
local function answer(w, id)
    STRIP = {}
    MM.ui.stripSpecs = function(_, _, _, _, l, r) for _, g in ipairs({ l, r }) do for _, b in ipairs(g) do STRIP[b[1]] = b[3] end end; return 0 end
    w:buildStrip(0, 20, 600)
    MM.ui.stripSpecs = strip
    if not STRIP[id] then return false end
    STRIP[id]()
    return true
end

part("Options: changes not applied", function()
    local w = ZeD_MMOptions:new(false)
    root:addChild(w); root.optsWin = w
    local tick = { selected = { false }, options = { "x" }, ID = "t1" }
    local row = { kind = "tick", control = tick, label = "Row" }
    w.pages = function() return { { raw = "p" } } end
    w.rowsFor = function() return { row } end
    GO.back = function() tick.selected[1] = false end
    function mainOptions:apply(close) GO.applied = GO.applied + 1; GO.changed = false; if close then w:finish() end end
    local function change() tick.selected[1] = true; GO.changed = true end
    MM.showView("options")
    MM.showView("credits")
    check("nothing changed: the move goes through", MM.view == "credits" and w.confirm == false, MM.view)
    MM.showView("options"); change()
    MM.openOptions()
    check("Options picked again while it is up: the change stays", tick.selected[1] == true and w:changedCount() == 1, w:changedCount())
    MM.showView("mods")
    check("the menu bar's move asks Back's question", MM.view == "options" and w.confirm == "back", MM.view)
    if w.confirm then
        w:close()
        check("the close box under it keeps editing", MM.view == "options" and w.confirm == false and tick.selected[1] == true and w._leaveGo == nil, w.confirm)
        MM.deskAt = "icons"
        MM.showView("mods")
        check("asked from an icon: the controller is on the question", MM.deskAt == nil and w.focusId == "confirm:apply", tostring(MM.deskAt) .. " " .. tostring(w.focusId))
        w:joyB()
        check("B keeps editing and forgets the move", MM.view == "options" and w.confirm == false and tick.selected[1] == true and w._leaveGo == nil)
        MM.showView("mods")
        answer(w, "confirm:yes")
    end
    check("Discard changes drops them and goes on to Mods", MM.view == "mods" and tick.selected[1] == false and GO.changed == false, MM.view)
    MM.showView("options"); change()
    local started = 0
    local function continue() if MM.leaveGuard(continue) then return end; started = started + 1 end
    continue()
    check("Continue asks first", started == 0 and w.confirm == "back", started)
    check("a game being joined (a Steam invite) is not held back", MM.leaveGuard(function() end, "connect") == false)
    if w.confirm then answer(w, "confirm:apply") end
    check("Apply applies, then starts the game", GO.applied == 1 and started == 1 and w.confirm == false, GO.applied .. "," .. started)
    -- (Dec 22 2026: the move answered with Apply stayed on the window, and the next visit's Back, with nothing changed,
    -- made that move again)
    tick.selected[1] = false
    MM.view = "main"; MM.showView("options"); w:back()
    check("the next visit: Back with nothing changed starts no game", started == 1, started)
    check("the next visit: Back with nothing changed goes to the main window", MM.view == "main", MM.view)
    -- Apply with a restart to tell of: the move waits for its OK
    tick.selected[1] = false
    MM.showView("options"); change()
    local plain = mainOptions.apply
    function mainOptions:apply() GO.changed = false; w:askRestart(true) end
    function mainOptions:onRestartRequiredClick() w:finish() end
    MM.showView("mods")
    if w.confirm then answer(w, "confirm:apply") end
    check("the restart note is read first", MM.view == "options" and w.confirm == "restart", tostring(w.confirm))
    if w.confirm then answer(w, "confirm:yes") end
    check("then the move goes on", MM.view == "mods", MM.view)
    tick.selected[1] = false
    MM.showView("options"); w:back()
    check("the visit after that: Back goes to the main window, not to Mods", MM.view == "main", MM.view)
    -- Apply that makes the game reload its Lua: the main window, no move over the reload
    tick.selected[1] = false
    MM.showView("options"); change()
    mainOptions.apply = function(self) GO.changed = false; self.resetLua = true; w:finish() end
    MM.showView("mods")
    if w.confirm then answer(w, "confirm:apply") end
    check("a reload coming: the main window", MM.view == "main", MM.view)
    mainOptions.apply, mainOptions.resetLua = plain, false
    -- the screen settings question
    local kept
    function mainOptions:onConfirmMonitorSettingsClick(b) kept = b.internal end
    MM.showView("options")
    w:askMonitor(false)
    MM.showView("mods")
    check("Keep these screen settings? is answered No, as Back does", kept == "NO" and MM.view == "options" and w.confirm == false, tostring(kept) .. " " .. MM.view)
    -- the game's flag up with nothing changed (OP46): no question
    GO.changed = true
    MM.showView("mods")
    check("nothing really changed: no question", MM.view == "mods" and w.confirm == false, MM.view)
    -- a key being waited for goes with the window
    tick.selected[1], GO.changed = false, false
    MM.showView("options")
    w._keyEntry = nil; w.confirm = "key"
    MM.showView("mods")
    check("left while a key was waited for: the wait ends", MM.view == "mods" and w.confirm == false, w.confirm)
    -- Back itself, as before
    tick.selected[1] = false
    MM.showView("options"); change(); w:back()
    check("Back still asks", w.confirm == "back")
    answer(w, "confirm:yes")
    check("and its Discard still goes to the main window", MM.view == "main" and tick.selected[1] == false, MM.view)
    -- the windows built on this one do not take its question
    GO.changed = true
    local looks = ZeD_MMOptions:derive("Looks"); looks.changedCount = function() return 3 end
    local l = ZeD_MMOptions.new(looks, false); l.kind = "looks"
    check("a window built on it is left to itself", not (l.askLeave and l:askLeave(function() end, "main")) and l.confirm == false)
    GO.changed = false
end)

-- (Dec 22 2026: Escape in a running game shut the pause screen with Options up, and its changes were gone without a word)
part("Options in a running game: Escape", function()
    local w = ZeD_MMOptions:new(true)
    root:addChild(w)
    local tick = { selected = { false }, options = { "x" }, ID = "t2" }
    w.pages = function() return { { raw = "p" } } end
    w.rowsFor = function() return { { kind = "tick", control = tick, label = "Row" } } end
    GO.back = function() tick.selected[1] = false end
    GO.applied = 0
    function mainOptions:apply(close) GO.applied = GO.applied + 1; GO.changed = false; if close then w:finish() end end
    local up, resumed = true, 0
    M.inGame = true
    M.isVisible = function() return up end
    local function escape() local go = function() resumed, up = resumed + 1, false end; if not MM.pauseHolds(go) then go() end end
    local function open() up, resumed, MM.pauseView, MM.pauseOpts = true, 0, "options", w; w:onShow() end
    local function change() tick.selected[1] = true; GO.changed = true end
    open(); escape()
    check("nothing changed: straight back to the game", resumed == 1 and w.confirm == false, w.confirm)
    open(); change(); escape()
    check("changed: it asks and the pause screen stays", resumed == 0 and w.confirm == "back" and tick.selected[1] == true, w.confirm)
    escape()
    check("Escape on the question keeps editing", resumed == 0 and w.confirm == false and tick.selected[1] == true and w._leaveGo == nil, w.confirm)
    escape(); answer(w, "confirm:yes")
    check("Discard changes drops them and goes back to the game", resumed == 1 and tick.selected[1] == false and MM.pauseView == "pause", resumed)
    open(); change(); escape(); answer(w, "confirm:apply")
    check("Apply applies and goes back to the game", resumed == 1 and GO.applied == 1 and w.confirm == false, resumed .. "," .. GO.applied)
    tick.selected[1] = false
    open(); change(); w:back()
    answer(w, "confirm:yes")
    check("Back's own question still ends on the pause screen", resumed == 0 and up and MM.pauseView == "pause", resumed)
    open(); w.confirm = "key"; escape()
    check("a key being set: the key goes on as before", resumed == 1, resumed)
    w.confirm = false
    MM.pauseView = "pause"; up, resumed = true, 0; change(); escape()
    check("the pause window itself is not held", resumed == 1, resumed)
    GO.changed = false
    M.inGame, M.isVisible, MM.pauseOpts, MM.pauseView = false, nil, nil, nil
end)

-- (Dec 23 2026: Start shut the pause screen by itself, past the key's handler)
part("Options in a running game: Start on a controller", function()
    local f = assert(io.open(CDIR .. "Overrides/Prompts.lua", "rb"))
    local src = string.gsub(f:read("*a"), "\r\n", "\n"); f:close()
    local hook = string.match(src, "\n(local function hookStart%(%).-\nend\n)")
    check("the hook is there", hook ~= nil and string.find(src, "\n    hookStart%(%)\n") ~= nil)
    if not hook then return end
    local up, resumed, byKey, safe = true, 0, 0, false
    JoypadControllerData = { onPauseButtonPressed = function(self)
        if up then up, resumed = false, resumed + 1 else up = true end
        self.joypad.inMainMenu = up
    end }
    local env = setmetatable({ ZeD = setmetatable({ MainMenu = MM, Safe = { on = function() return safe end },
        openPauseScreen = function() up, byKey = false, byKey + 1 end }, { __index = ZeD }) }, { __index = _G })
    local fn = assert(loadstring(hook .. "hookStart(); hookStart()", "@hookStart")); setfenv(fn, env); fn()
    local c = setmetatable({ joypad = {} }, { __index = JoypadControllerData })

    local w = ZeD_MMOptions:new(true)
    root:addChild(w)
    local tick = { selected = { false }, options = { "x" }, ID = "t3" }
    w.pages = function() return { { raw = "p" } } end
    w.rowsFor = function() return { { kind = "tick", control = tick, label = "Row" } } end
    GO.back = function() tick.selected[1] = false end
    local after
    function mainOptions:close() w:finish() end
    function mainOptions:apply(close)
        GO.changed = false
        self.resetLua = after == "font"
        if after == "monitor" then w:askMonitor(close); return end
        if close then self:close() end
    end
    function mainOptions:onConfirmMonitorSettingsClick(_, close) if close then self:close() end end
    M.inGame = true
    M.isVisible = function() return up end
    local function open(a) tick.selected[1] = false; up, resumed, byKey, after, MM.pauseView, MM.pauseOpts = true, 0, 0, a, "options", w; w:onShow() end
    local function change() tick.selected[1] = true; GO.changed = true end
    local function start() c:onPauseButtonPressed() end

    up = false; start()
    check("in play Start opens the pause screen once", up == true and c.joypad.inMainMenu == true)
    open(); start()
    check("nothing changed: straight back to the game", resumed == 1 and not up and w.confirm == false)
    open(); change(); start()
    check("changed: it asks and the pause screen stays", resumed == 0 and up and w.confirm == "back" and tick.selected[1] == true, w.confirm)
    start()
    check("Start on the question keeps editing", resumed == 0 and up and w.confirm == false and tick.selected[1] == true, w.confirm)
    start(); answer(w, "confirm:yes")
    check("Discard changes goes back to the game, the controller with it", resumed == 1 and not up and tick.selected[1] == false and c.joypad.inMainMenu == false, resumed)
    open(); change(); start(); c.joypad = nil; answer(w, "confirm:yes")
    check("the controller gone meanwhile: Escape's way back", resumed == 0 and byKey == 1 and not up, byKey)
    c.joypad = {}
    open(); change(); w.confirm = "key"; start()
    check("a key being set: Start cancels that alone", resumed == 0 and up and w.confirm == false and tick.selected[1] == true, w.confirm)
    open(); change(); safe = true; start(); safe = false
    check("safe mode: the game's own", resumed == 1)
    MM.pauseView = "pause"; up, resumed = true, 0; change(); start()
    check("the pause window itself is not held", resumed == 1)

    -- what Apply asks or reloads after it does not lose the way back
    open("font"); change(); start(); answer(w, "confirm:apply")
    check("Apply with a font or language changed goes back to the game", resumed == 1 and not up, resumed)
    open(); change(); start(); answer(w, "confirm:yes")
    check("... and Discard after it", resumed == 1 and not up, resumed)
    mainOptions.resetLua = false
    for _, keep in ipairs({ true, false }) do
        open("monitor"); change(); start(); answer(w, "confirm:apply")
        check("Apply with the display changed asks to keep it", w.confirm == "monitor" and up and resumed == 0, w.confirm)
        w:answerMonitor(keep)
        check("... and its answer goes back to the game", resumed == 1 and not up and w.confirm == false, resumed)
    end
    open("monitor"); change(); start(); answer(w, "confirm:apply"); w:answerMonitor(false, true)
    check("... but nobody there to answer: the pause screen stays", resumed == 0 and up and w._leaveGo == nil and MM.pauseView == "pause", resumed)
    open(); change(); start(); up = false   -- (shut some other way under the question)
    open(); w:back()
    check("a move left over from then is not run by Back", resumed == 0 and up and MM.pauseView == "pause", resumed)
    GO.changed = false
    w.inGame, w._leaveGo = false, function() resumed = resumed + 1 end; w.confirm = false
    w:askMonitor(true)
    check("at the main menu the display question still drops the move (the game reloads its Lua)", w._leaveGo == nil)
    w.confirm, w.inGame = false, true
    mainOptions.close, mainOptions.onConfirmMonitorSettingsClick, mainOptions.resetLua = nil, nil, nil
    M.inGame, M.isVisible, MM.pauseOpts, MM.pauseView = false, nil, nil, nil
    JoypadControllerData = nil
end)

-- the game's server settings screen, as its Lua has it (Page3 the editor, Page7 the spawn points)
part("Server settings", function()
    local function page(vis) return { vis = vis, setVisible = function(self, v) self.vis = v end, getIsVisible = function(self) return self.vis end } end
    local S = { pageStart = page(false), pageEdit = page(true), pageSpawnPoints = page(false) }
    ServerSettingsScreen = { instance = S }
    local reload, reloads, cancels = false, 0, 0
    ActiveMods = { getById = function(id) return id end, requiresResetLua = function() return reload end }
    local port = { Type = "ISTextEntryBox", text = "16261", getText = function(self) return self.text end }
    S.pageStart.listbox = { items = {}, selected = 1 }
    S.pageEdit.controls = { INI = { DefaultPort = port } }
    S.pageEdit.listbox = { items = {} }
    S.pageEdit.customui = {}
    function S.pageEdit:onButtonCancel()
        cancels = cancels + 1
        self:setVisible(false); S.pageStart:setVisible(true)
        if ActiveMods.requiresResetLua(ActiveMods.getById("default")) then reloads = reloads + 1 end
    end
    local pg = S.pageSpawnPoints
    pg.profListBox = { items = {}, selected = 1, clear = function(self) self.items = {} end, addItem = function(self, text, item) self.items[#self.items + 1] = { text = text, item = item } end }
    pg.pointListBox = { items = {}, selected = 1 }
    function pg:fillPointList() end
    function pg:fillProfessionCombo() end
    function pg:onButtonCancel() self:setVisible(false); S.pageEdit:setVisible(true) end
    ZeD.Compat.refuses = function() return false end
    luautils = { stringStarts = function(t, p) return string.sub(t, 1, #p) == p end }
    string.contains = string.contains or function(t, p) return string.find(t, p, 1, true) ~= nil end
    string.trim = string.trim or function(t) return (string.gsub(string.gsub(t, "^%s+", ""), "%s+$", "")) end
    string.split = string.split or function(t, sep) local o = {}; for p in string.gmatch(t, "[^" .. sep .. "]+") do o[#o + 1] = p end; return o end

    local w = ZeD_MMServer:new()
    root:addChild(w); root.srvWin = w
    local function open()
        S.pageStart.vis, S.pageEdit.vis, pg.vis = false, true, false
        port.text = "16261"
        MM.view = "main"; MM.showView("srvset")
        w._mode = "edit"; w:enterMode("edit", nil)
    end
    open()
    MM.showView("credits")
    check("nothing changed: the move goes through", MM.view == "credits" and cancels == 0, MM.view)
    open(); port.text = "16300"
    MM.showView("credits")
    check("an option changed: the menu bar's move asks Back's question", MM.view == "srvset" and w.confirm == "discard", MM.view)
    if w.confirm then
        check("the hand lands on Keep editing", w.focusId == "confirm:no", w.focusId)
        w:close()
        check("the close box under it keeps editing", MM.view == "srvset" and w.confirm == false and cancels == 0 and S.pageEdit.vis, cancels)
        MM.showView("credits"); w:keyEscape()
        check("Escape keeps editing", w.confirm == false and w._leaveGo == nil and port.text == "16300")
        MM.showView("credits"); answer(w, "confirm:yes")
    end
    check("Discard changes cancels the edit and goes on", MM.view == "credits" and cancels == 1 and S.pageStart.vis, MM.view .. " " .. cancels)
    -- once off the edit page nothing holds
    open(); port.text = "16300"; w:refreshDiff(true)
    S.pageEdit.vis, S.pageStart.vis = false, true          -- (saved: the game's page is the list)
    MM.showView("credits")
    check("saved: no question from the last edit", MM.view == "credits", MM.view)
    -- the maps, regions and Workshop pages
    open(); w.dirty = true
    MM.showView("credits")
    check("a map or region changed counts too", MM.view == "srvset" and w.confirm == "discard", MM.view)
    w:setConfirm(false)
    -- the Mods page's own Choose mods
    w._choosing = true
    MM.showView("mods")
    check("Choose mods on the Mods page is no leave", MM.view == "mods", MM.view)
    w._choosing = nil
    -- a Lua reload
    open(); port.text = "16300"; reload = true
    MM.showView("credits")
    if w.confirm then answer(w, "confirm:yes") end
    check("Cancel reloads the game's Lua: the move is not made over it", reloads == 1 and MM.view == "srvset", reloads .. " " .. MM.view)
    reload = false
    -- a region's spawn points
    local BTN = {}
    w.button = function(_, id, _, _, _, fn) BTN[id] = fn; return 0 end
    w.drawList, w.label, w.place, w.why = function() end, function() return 0 end, function() end, function(_, _, _, cy) return cy end
    local region = { name = "R", file = "servertest_spawnpoints.lua" }
    local panel = { Type = "SpawnRegionsPanel", listbox = { items = { { item = region } }, selected = 1 },
                    entry = { getText = function() return "" end },
                    settings = { loadSpawnPointsFile = function() return { unemployed = { { posX = 1, posY = 2, posZ = 0 } } } end } }
    local function points() open(); w:drawCustom(panel, 0, 0, 500, 500); BTN.regEdit(); w._mode = "points"; w:enterMode("points", "edit") end
    cancels = 0
    points()
    check("the spawn points are up", w:mode() == "points" and #pg.profListBox.items == 1, w:mode())
    MM.showView("credits")
    check("not touched: the move goes through", MM.view == "credits", MM.view)
    points()
    table.insert(pg.profListBox.items[1].item.points, { posX = 5, posY = 6, posZ = 0 })
    MM.showView("credits")
    check("a point added: it asks", MM.view == "srvset" and w.confirm == "discard", MM.view)
    if w.confirm then answer(w, "confirm:yes") end
    check("Discard changes leaves both pages and goes on", MM.view == "credits" and cancels == 1 and not pg.vis, MM.view .. " " .. cancels)
    points()
    table.insert(pg.profListBox.items[1].item.points, { posX = 5, posY = 6, posZ = 0 })
    w:back()
    check("Back on the points asks the same", w.confirm == "discard" and pg.vis)
    answer(w, "confirm:yes")
    check("and goes back to the edit page only", not pg.vis and S.pageEdit.vis and cancels == 1 and w.confirm == false, cancels)
    points(); w:back()
    check("points not touched: Back leaves without asking", not pg.vis and S.pageEdit.vis and w.confirm == false)
end)

part("Join: a form half filled in", function()
    getSteamModeActive = function() return false end
    getServerList = function() return {} end
    getMaxUsernameLength = function() return 32 end
    getMinUsernameLength = function() return 1 end
    detectBadWords = function() return false end
    profanityFilterCheck = function() return false end
    local CORE = getCore()
    CORE.getOptionStreamerMode = function() return false end
    getCore = function() return CORE end
    string.trim = string.trim or function(t) return (string.gsub(string.gsub(t, "^%s+", ""), "%s+$", "")) end
    M.multiplayer = { created = true, refreshList = function() end, requestServerList = function() end }
    local added = {}
    addServerToAccountList = function(sv) added[#added + 1] = sv end
    updateServerToAccountList = function() end
    local function server(name, ip, port, pwd)
        local o = { n = name, i = ip, p = port, w = pwd or "" }
        function o:getName() return self.n end function o:setName(v) self.n = v end
        function o:getIp() return self.i end function o:setIp(v) self.i = v end
        function o:getPort() return self.p end function o:setPort(v) self.p = v end
        function o:getServerPassword() return self.w end function o:setServerPassword(v) self.w = v end
        function o:getAccounts() return { size = function() return 0 end } end
        return o
    end
    Server = { new = function() return server() end }
    local w = ZeD_MMJoin:new()
    root:addChild(w); root.joinWin = w
    for _, e in ipairs(w._fields) do e.getInternalText = nil end   -- (the stub's own mark over its call)
    MM.view = "main"; MM.showView("join")
    w:openServerForm(nil)
    MM.showView("mods"); MM.showView("join")
    check("an empty form is not kept: the list", w.page == "list", w.page)
    w:openServerForm(nil)
    w.fName:setText("My friends"); w.fAddr:setText("play.example.net"); w.fPort:setText("16300"); w.fSrvPwd:setText("hunter2")
    MM.showView("mods"); MM.showView("join")
    check("left by the menu bar and back: the form is still up", w.page == "server" and w.form ~= nil, w.page)
    check("with everything typed in it", w.fName:getText() == "My friends" and w.fAddr:getText() == "play.example.net" and w.fPort:getText() == "16300")
    if w.page ~= "list" then w:back() end
    check("Cancel shows the list", w.page == "list" and MM.view == "join", w.page)
    check("its password is gone with it", w.fSrvPwd:getText() == "", w.fSrvPwd:getText())
    w:openServerForm(nil)
    check("Add server again: the words are there", w.fName:getText() == "My friends" and w.fAddr:getText() == "play.example.net" and w.fPort:getText() == "16300", w.fName:getText())
    check("never the password", w.fSrvPwd:getText() == "")
    local kept = false
    local seen = {}
    local function scan(t) if seen[t] then return end; seen[t] = true; for k, v in pairs(t) do if type(v) == "table" and k ~= "parent" then scan(v) elseif v == "hunter2" then kept = true end end end
    scan(w)
    check("and it is kept nowhere in the window", not kept)
    local file = false
    for _, text in pairs(DISK) do if string.find(text, "hunter2", 1, true) or string.find(text, "My friends", 1, true) then file = true end end
    check("nothing of the form is written to a file", not file)
    w:saveServerForm()
    check("saved", #added == 1 and added[1].i == "play.example.net", #added)
    w:openServerForm(nil)
    check("the next Add server starts empty", w.fName:getText() == "" and w.fPort:getText() == "16261", w.fName:getText())
    w:back()
    -- streamer mode: the masked fields answer getText with stars, and the words still save
    CORE.getOptionStreamerMode = function() return true end
    local stars = function(self) return string.rep("*", #self.text) end
    w:openServerForm(nil)
    w.fAddr.getText, w.fPort.getText = stars, stars
    w.fName:setText("Masked"); w.fAddr:setText("play.masked.net"); w.fPort:setText("16400")
    w:saveServerForm()
    check("streamer mode: a new server saves as typed", #added == 2 and added[2].i == "play.masked.net" and added[2].p == 16400, #added)
    w.fAddr.getText, w.fPort.getText = nil, nil
    CORE.getOptionStreamerMode = function() return false end
    if w.page ~= "list" then w:closeForm() end
    -- editing a saved server
    local sv = server("Old", "1.2.3.4", 16261, "pw")
    w:openServerForm(sv)
    MM.showView("mods"); MM.showView("join")
    check("a saved server's form not touched: the list", w.page == "list", w.page)
    w:openServerForm(sv); w.fAddr:setText("9.9.9.9")
    MM.showView("mods"); MM.showView("join")
    check("an edit under way is kept through a leave", w.page == "server" and w.form and w.form.server == sv and w.fAddr:getText() == "9.9.9.9", w.page)
    if w.page ~= "list" then w:back() end
    w:openServerForm(sv)
    check("Cancel on an edit drops it: the saved one stands", w.fAddr:getText() == "1.2.3.4", w.fAddr:getText())
    w:back()
    -- a new account
    w:openAccountForm(sv, nil, false)
    w.fUser:setText("Rosa"); w.fPwd:setText("hunter3"); w.form.remember = false
    MM.showView("mods"); MM.showView("join")
    check("a new account's form is kept through a leave", w.page == "account" and w.fUser:getText() == "Rosa" and w.form.remember == false, w.page)
    if w.page ~= "list" then w:keyEscape(); if w.page ~= "list" then w:keyEscape() end end
    w:openAccountForm(server("Other", "5.5.5.5", 1), nil, false)
    check("another server's new account starts empty", w.fUser:getText() == "", w.fUser:getText())
    w:closeForm()
    w:openAccountForm(sv, nil, false)
    check("the same server's: the name and the tick are there, no password", w.fUser:getText() == "Rosa" and w.form.remember == false and w.fPwd:getText() == "", w.fUser:getText())
end)

print("menu_leave_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
