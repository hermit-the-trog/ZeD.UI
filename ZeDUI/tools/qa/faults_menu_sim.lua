-- ZeDUI/tools/qa/faults_menu_sim.lua  (Dec 22 2026, QA's hunt for faults, the menu's and the console's files): each
-- fault that was mended, shown on the code from before and gone in the new code, with the ordinary case beside it. The
-- functions are cut out of ZeD's own files (or a whole file is run) on Lua 5.1 against small stand-ins for the game;
-- a click is a press on one update and a release on a later one.
-- The old code is at ZED_OLD (its repo root) or ../base; with neither, the old half is left out and the sim says so.
-- What it can't show: the drawing, and what the game itself answers (its file calls, its menus, a server).
-- Run from the repo root:  lua51 ZeDUI/tools/qa/faults_menu_sim.lua
-- It prints FAIL lines and a last line "faults_menu_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]faults_menu_sim%.lua$", "")
local DIR = "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        io.write("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "") .. "\n")
    end
end
local function read(root, f)
    local h = io.open(root .. (f:find("/", 1, true) and f or (DIR .. f)), "rb")
    if not h then return nil end
    local s = h:read("*a"):gsub("\r", "")
    h:close()
    return s
end
local OLD = os.getenv("ZED_OLD") or (ROOT .. "../base")
if not OLD:find("[/\\]$") then OLD = OLD .. "/" end
local om = read(OLD, "ZeD_MainMenu.lua")
if not om or om:find("local function underMenu(", 1, true) then
    OLD = nil
    print("-- no copy from before: the faults are not shown on it")
end
-- one function at the left edge, from its first line to its "end" there; "" when a file has none of that name
local function cut(root, f, head)
    local src = assert(read(root, f), f)
    local a = src:find("\n" .. head, 1, true)
    if not a then return "" end
    return src:sub(a + 1, (select(2, src:find("\nend\n", a, true))))
end
local function run(env, name, ...)
    local fn = assert(loadstring(table.concat({ ... }, "\n"), "=" .. name))
    if not getmetatable(env) then setmetatable(env, { __index = _G }) end
    setfenv(fn, env)
    return fn()
end
local function whole(env, root, f) return run(env, f, (assert(read(root, f), f))) end
-- both(name, f): f(root) is true when the code at root does it right. The new code must; the old code must not.
local function both(name, f)
    local ok, d = f(ROOT)
    check(name, ok == true, d)
    if OLD then check(name .. ": was wrong before", f(OLD) == false) end
end
-- the ordinary case: right in both
local function same(name, f)
    local ok, d = f(ROOT)
    check(name, ok == true, d)
    if OLD then check(name .. ": as before", f(OLD) == true) end
end

local now = 1000000
function getTimestampMs() return now end
local nop = function() end
local function tr(k, a) return a ~= nil and (tostring(k) .. ":" .. tostring(a)) or tostring(k) end
function getText(k) return tostring(k) end
Keyboard = { KEY_RETURN = 28, KEY_DELETE = 211, KEY_UP = 200, KEY_DOWN = 208 }
function string:trim() return (self:gsub("^%s+", ""):gsub("%s+$", "")) end
local function jl(t) return { size = function() return #t end, get = function(_, i) return t[i + 1] end } end
local T = setmetatable({ px = function(v) return v end, hair = 1 }, { __index = function() return { r = 1, g = 1, b = 1, a = 1 } end })
-- a disk of named files: reader and writer as the game's (locked[name] = true: it is there and cannot be read)
local function disk()
    local D = { files = {}, locked = {} }
    function D.reader(name)
        if D.locked[name] or not D.files[name] then return nil end
        local t, i = {}, 0
        for l in D.files[name]:gmatch("([^\n]*)\n") do t[#t + 1] = l end
        return { readLine = function() i = i + 1; return t[i] end, close = nop }
    end
    function D.writer(name)
        local b = {}
        return { write = function(_, s) b[#b + 1] = s end, close = function() D.files[name] = (table.concat(b):gsub("\r", "")) end }
    end
    return D
end

-- ---------------------------------------------------------------------------
-- c34-B2: Allow in Invite friends, then a letter in Find
-- ---------------------------------------------------------------------------
do
    local function invite(root)
        local src = read(root, "ZeD_MainMenuPlayers.lua")
        local a = src:find('{ id = "allow"', 1, true)
        local b = select(2, src:find('InviteAllow") }', a, true))
        local file, g = {}, { invited = {} }
        function g:toggleAllowDeny(i) self.invited[i] = not self.invited[i] end
        function g:saveInvitedFile() file = {}; for k, v in pairs(self.invited) do file[k] = v end end
        function g:fillList() self.invited = {}; for k, v in pairs(file) do self.invited[k] = v end end
        local btn = run({ g = g, e = { index = 3 }, allowed = false, tr = tr, MM = { clickSound = nop } }, "allow", "return " .. src:sub(a, b))
        return g, btn
    end
    both("c34-B2 an Allow outlives a letter typed in Find", function(root)
        local g, btn = invite(root)
        btn.fn(); g:fillList()
        return g.invited[3] == true
    end)
    same("c34-B2 Allow and Deny turn it on and off", function(root)
        local g, btn = invite(root)
        btn.fn(); local on = g.invited[3]; btn.fn()
        return on == true and g.invited[3] == false
    end)
end

-- ---------------------------------------------------------------------------
-- c34-S1: Return under "Delete this save?";  c34-B4: a rename's kept answer
-- ---------------------------------------------------------------------------
do
    local function win(root, f, class)
        local env = { MM = { now = function() return now end }, [class] = {} }
        run(env, f, cut(root, f, "function " .. class .. ":keyOther("))
        local did = {}
        local w = setmetatable({ find = { isFocused = function() return false end }, view = {} }, { __index = env[class] })
        for _, k in ipairs({ "delete", "play", "openSel", "askDelete", "rename" }) do w[k] = function() did[#did + 1] = k end end
        return w, did
    end
    for f, class in pairs({ ["ZeD_MainMenuSaves.lua"] = "ZeD_MMLoad", ["ZeD_MainMenuMemoriam.lua"] = "ZeD_MMMemoriam" }) do
        both("c34-S1 Return does not say yes to Delete: " .. class, function(root)
            local w, did = win(root, f, class)
            w.confirm = "delete"
            return w:keyOther(Keyboard.KEY_RETURN) == true and #did == 0
        end)
        same("c34-S1 Return opens the picked one: " .. class, function(root)
            local w, did = win(root, f, class)
            return w:keyOther(Keyboard.KEY_RETURN) == true and #did == 1 and (did[1] == "play" or did[1] == "openSel")
        end)
    end
    both("c34-B4 a name's old answer is not kept for the next rename", function(root)
        local env = { ZeD = {}, ZeD_MMLoad = {} }
        run(env, "rename", cut(root, "ZeD_MainMenuSaves.lua", "function ZeD_MMLoad:startRename("))
        local w = { _renameChecked = "Sandbox/one", selected = function() return { key = "k", saveName = "n" } end, setConfirm = nop,
            renameEntry = { setText = nop, setVisible = nop, focus = nop } }
        env.ZeD_MMLoad.startRename(w)
        return w._renameChecked == nil
    end)
end

-- ---------------------------------------------------------------------------
-- N2: the window box's menu over a pause window's buttons
-- ---------------------------------------------------------------------------
do
    local function pause(root)
        local st = { down = false, fired = 0 }
        local wm = { _ctx = { open = false }, isReallyVisible = function() return true end }
        local env = { MM = {}, ZeD = { MouseTick = { down = function() return st.down end }, WindowMenu = { current = wm } },
            blocked = function() return false end, hoverSound = nop, now = function() return now end,
            getMouseX = function() return 50 end, getMouseY = function() return 50 end }
        run(env, "pointer", cut(root, "ZeD_MainMenu.lua", "local function hitAt("), cut(root, "ZeD_MainMenu.lua", "local function underMenu("),
            cut(root, "ZeD_MainMenu.lua", "function MM.pointer("))
        local ctx = {}
        local panel = { isVisible = function() return true end, _hits = { { id = "quit", x = 0, y = 0, w = 100, h = 100, fn = function() st.fired = st.fired + 1 end } } }
        local function step(down) now = now + 100; st.down = down; env.MM.pointer(ctx, { panel }) end
        return st, wm, step, env, panel
    end
    both("N2 a click on a row of the window menu presses nothing under it", function(root)
        local st, wm, step = pause(root)
        step(false); wm._ctx.open = true; step(false); step(true); step(true)
        wm._ctx.open = false   -- (the row's release closes the menu before the next update)
        step(false)
        return st.fired == 0, st.fired
    end)
    both("N2 a click between two updates too", function(root)
        local st, wm, step = pause(root)
        wm._ctx.open = true; step(false)
        wm._ctx.open = false; step(true); step(false)   -- (MouseTick holds a quick press down for one update)
        return st.fired == 0, st.fired
    end)
    both("N2 the next click after the menu presses the button once", function(root)
        local st, wm, step = pause(root)
        wm._ctx.open = true; step(false); step(true); wm._ctx.open = false; step(false); step(false)
        step(true); step(false)
        return st.fired == 1, st.fired
    end)
    -- (the real MouseTick: the last click in play is still kept when the pause page's pointer first asks)
    both("N2 the last click in play presses nothing on the page that opens under the mouse", function(root)
        local st, _, _, env, panel = pause(root)
        local d, sample = false, nil
        local tick = { getTimestampMs = getTimestampMs, isMouseButtonDown = function(b) return b == 0 and d end, getMouseX = env.getMouseX, getMouseY = env.getMouseY,
            Events = { OnPreUIDraw = { Add = function(f) sample = f end } } }
        whole(tick, root, "ZeD_MouseTick.lua")
        env.ZeD.MouseTick = tick.ZeD.MouseTick
        local ctx = {}
        local function update() now = now + 100; sample(); env.MM.pointer(ctx, { panel }) end
        update(); update()                                        -- (a first pause, and back to the game)
        d = true; now = now + 20; sample(); d = false; now = now + 20; sample()   -- (a click in play)
        now = now + 60000
        update(); update(); update()
        local ghost = st.fired
        d = true; now = now + 20; sample(); d = false; update(); update()
        return ghost == 0 and st.fired == 1, ghost .. " " .. st.fired
    end)
    both("N2 a quick click on the menu's ZeD setup presses nothing in the Options it opens", function(root)
        local st, _, _, env, panel = pause(root)
        local options = {}   -- (Options has a pointer of its own, which never saw the menu)
        st.down = true; env.MM.pointer(options, { panel }); now = now + 100
        st.down = false; env.MM.pointer(options, { panel }); now = now + 100
        return st.fired == 0, st.fired
    end)
    same("N2 with no menu, a click presses the button once", function(root)
        local st, _, step = pause(root)
        step(false); step(true); step(true); step(false); step(false)
        return st.fired == 1, st.fired
    end)
end

-- ---------------------------------------------------------------------------
-- c42-B2, c42-B4: the description's blocks and its size
-- ---------------------------------------------------------------------------
do
    local function text(root)
        local env = { require = nop, ZeD = { T = T, Text = {}, tr = tr } }
        return whole(env, root, "ZeD_WorkshopText.lua") or env.ZeD.BB, env
    end
    local flat = function(s) return (s:gsub("%s+", "")) end
    for name, s in pairs({
        ["a quote's author"] = "[quote=Bob]hello[/quote]",
        ["a table with no header row"] = "[table][tr][td]a[/td][td]b[/td][/tr][/table]",
        ["a link over two lines"] = "[url=https://example.com]one\ntwo[/url]",
    }) do
        both("c42-B2 a trip through the editor keeps " .. name, function(root)
            local BB = text(root)
            local w = BB.write(BB.parse("before\n\n" .. s .. "\n\nafter"))
            return flat(w) == flat("before" .. s .. "after"), w
        end)
    end
    same("c42-B2 a heading, a list and a link are still blocks of their own", function(root)
        local bs = text(root).parse("[h1]Top[/h1]\n[list]\n[*]one\n[*]two\n[/list]\n\n[url=https://example.com]a link[/url]\n")
        return bs[1].kind == "h1" and bs[2].kind == "list" and bs[3].kind == "url", #bs
    end)
    -- (the game's strings hold characters; Lua 5.1's hold bytes, so a stand-in for string.byte says what each one is)
    local BB, env = text(ROOT)
    check("c42-B4 plain letters are a byte each", BB.bytes("hello") == 5)
    check("c42-B4 an accented letter is two", BB.bytes("caf\233") == 5, BB.bytes("caf\233"))
    local fake = setmetatable({ byte = function() return 0x4E2D end }, { __index = string })
    env.string = fake
    check("c42-B4 a Chinese one is three", BB.bytes("\200\201") == 6, BB.bytes("\200\201"))
    fake.byte = function() return 0xD83D end
    check("c42-B4 one outside the first 65,536 is four, from its two halves", BB.bytes("\202\203") == 4, BB.bytes("\202\203"))
    for _, f in ipairs({ "ZeD_MainMenuWorkshop.lua", "ZeD_MainMenuDescEdit.lua" }) do
        both("c42-B4 " .. f .. " counts in bytes", function(root)
            local src = read(root, f)
            return src:find("BB.bytes(", 1, true) ~= nil and not src:find("#self.desc", 1, true) and not src:find("local n = #self:text()", 1, true)
        end)
    end
end

-- ---------------------------------------------------------------------------
-- c29-B1: a key set on the keyboard map (42.23: a mod gets its own copy of a file opened by name)
-- ---------------------------------------------------------------------------
do
    local ONE = "local function gameKeys() return (GameFile and GameFile.KEYS_B42) or nil end"
    local function map(root, own)
        local mods, game = disk(), { lines = { "Forward=17" } }
        mods.files["keysB42.ini"] = "Forward=17\n"
        local env = { KM = { FILE = "keysB42.ini" }, ZeD = { Compat = { fileReader = mods.reader, fileWriter = mods.writer } } }
        if own then env.GameFile = { KEYS_B42 = {
            lines = function() return jl(game.lines) end,
            writer = function() local t = {}; return { write = function(_, l) t[#t + 1] = (l:gsub("%s+$", "")) end, close = function() game.lines = t end } end } } end
        local F = "ZeD_KeyboardMap.lua"
        local f = run(env, F, read(root, F):find(ONE, 1, true) and ONE or "",
            cut(root, F, "local function readLines("), cut(root, F, "local function writeLines("), "return { readLines, writeLines }")
        return f[1], f[2], game, mods
    end
    both("c29-B1 on 42.23 the key goes into the game's own file", function(root)
        local rd, wr, game = map(root, true)
        local l = rd(); l[1] = "Forward=30"
        return wr(l) and game.lines[1] == "Forward=30"
    end)
    same("c29-B1 on 42.22 by its name, as before", function(root)
        local rd, wr, _, mods = map(root, false)
        local l = rd(); l[1] = "Forward=30"
        return wr(l) and mods.files["keysB42.ini"] == "Forward=30\n"
    end)
end

-- ---------------------------------------------------------------------------
-- c31: the server list, its forms and the connecting window
-- ---------------------------------------------------------------------------
do
    local F = "ZeD_MainMenuJoin.lua"
    both("c31-B1 the public list is kept as the game's own screen keeps it", function(root)
        local src, n = read(root, F), {}
        local up = cut(root, F, "local function upkeep(")
        if up == "" or not src:find("pcall(upkeep, m)", 1, true) then return false end
        local m = {}
        for _, k in ipairs({ "updatePublicServers", "updateListSort", "updatePingSort" }) do m[k] = function() n[#n + 1] = k end end
        run({}, F, up, "return upkeep")(m)
        return table.concat(n, " ") == "updatePublicServers updateListSort updatePingSort"
    end)
    both("c31-B1 Back keeps the pings", function(root)
        local kept = 0
        local env = { MM = { clickSound = nop, showView = nop }, ZeD_MMJoin = {}, getSteamModeActive = function() return false end,
            savePublicServerPings = function() kept = kept + 1 end, MainScreen = { resetLuaIfNeeded = nop } }
        run(env, F, cut(root, F, "function ZeD_MMJoin:back("))
        env.ZeD_MMJoin.back({ page = "list" })
        return kept == 1
    end)
    -- two saved servers on one address, an account under each
    local function join(root)
        local function srv(id) return { mods = "Modded", desc = "Come in", getMods = function(s) return s.mods end, setMods = function(s, v) s.mods = v end,
            getDescription = function(s) return s.desc end, setDescription = function(s, v) s.desc = v end, getID = function() return id end, getIp = function() return "10.0.0.1" end, getPort = function() return 16261 end,
            setName = nop, setIp = nop, setPort = nop, setServerPassword = nop } end
        local function acct()
            local a = { kind = 2 }
            for _, k in ipairs({ "setUserName", "encryptPwd", "setPwd", "setSavePwd", "setLastLogonNow", "setUseSteamRelay" }) do a[k] = nop end
            function a:getUserName() return "sam" end
            function a:setAuthType(v) self.kind = v end
            function a:isSavePwd() return true end
            return a
        end
        local s1, s2, a1, a2 = srv(1), srv(2), acct(), acct()
        local asked = {}
        local m = { refreshList = nop, onSelectInternetServer = function(_, sv) asked[#asked + 1] = sv; sv.mods, sv.desc = "", "" end, accountList = { items = {
            { item = { type = "server", server = s1 } }, { item = { type = "account", server = s1, account = a1 } },
            { item = { type = "server", server = s2 } }, { item = { type = "account", server = s2, account = a2 } } } } }
        local env = { MM = { clickSound = nop, noteServer = nop }, ZeD_MMJoin = {}, ZeD_MMWindow = { joyDir = nop }, mp = function() return m end,
            ROW_H = 10, SUB_H = 8, s = function(v) return v == nil and "" or tostring(v) end,
            keyOf = function(x) return x:getIp() .. ":" .. x:getPort() end, any = function(t) for _ in pairs(t or {}) do return true end return false end,
            getSteamModeActive = function() return false end, updateServerToAccountList = nop, updateAccountToAccountList = nop }
        run(env, F, cut(root, F, "function ZeD_MMJoin:savedRows("), cut(root, F, "function ZeD_MMJoin:pickSaved("), cut(root, F, "function ZeD_MMJoin:saveServerForm("),
            cut(root, F, "function ZeD_MMJoin:saveAccountForm("), (cut(root, F, "local function askDetails(") or "") .. "\n" .. cut(root, F, "function ZeD_MMJoin:joyDir("))
        local field = function(t) return { getText = function() return t end, getInternalText = function() return t end } end
        local w = setmetatable({ fName = field("n"), fAddr = field("10.0.0.1"), fPort = field("16261"), fSrvPwd = field(""), fUser = field("sam"), fPwd = field(""),
            serverProblems = function() return {} end, accountProblems = function() return {} end, closeForm = function(self) self.form = nil end, scroll = 0 }, { __index = env.ZeD_MMJoin })
        return w, { s1, s2, a1, a2 }, asked, env, m, srv
    end
    both("c31-B7 the second server on an address stays picked after Save", function(root)
        local w, o = join(root)
        w.form = { server = o[2] }; w:saveServerForm()
        return w.sel == "s:10.0.0.1:16261#2", w.sel
    end)
    both("c31-B7 and an account under it", function(root)
        local w, o = join(root)
        w.form = { server = o[2], account = o[4], remember = true }; w:saveAccountForm()
        return w.sel == "a:10.0.0.1:16261#2:sam", w.sel
    end)
    both("c31-B7 a server just added on an address already there is the one picked", function(root)
        local w, _, _, env, m, srv = join(root)
        local at = m.accountList.items
        env.Server = { new = function() return srv(0) end }
        -- (the game's list is built again from its database, where the new one has a number: 3)
        env.addServerToAccountList = function() at[#at + 1] = { item = { type = "server", server = srv(3) } } end
        w.form = {}; w:saveServerForm()
        return w.sel == "s:10.0.0.1:16261#3", w.sel
    end)
    -- the public list sorted again by itself (c31-B1) with the controller on a row
    local function hand(root, focus, sel, order)
        local f = cut(root, F, "function ZeD_MMJoin:keepHand(")
        if f == "" then return nil end
        local env = { ZeD_MMJoin = {}, ZeD = { T = T } }
        run(env, F, f)
        local rows = {}
        for k in order:gmatch("%a") do rows[#rows + 1] = { key = k, h = 10 } end
        local w = { focusId = focus, sel = sel, scroll = 0, _list = { h = 20 } }
        env.ZeD_MMJoin.keepHand(w, rows)
        return w.focusId, w.scroll
    end
    both("c31-B1 the controller stays on the picked server as the list sorts again", function(root)
        local f, y = hand(root, "row:1", "a", "bcda")
        return f == "row:4" and y == 20 and read(root, F):find("then self:keepHand(rows) end", 1, true) ~= nil, tostring(f) .. " " .. tostring(y)
    end)
    check("c31-B1 and off the rows it is left alone", hand(ROOT, "sort:ping", "a", "ba") == "sort:ping")
    check("c31-B1 and with the row where it was", select(2, hand(ROOT, "row:2", "b", "abcd")) == 0 and hand(ROOT, "row:2", "b", "abcd") == "row:2")
    check("c31-B1 and with nothing picked in the list", hand(ROOT, "row:2", "z", "ab") == "row:2")
    same("c31-B7 the first keeps the plain key", function(root)
        local w, o = join(root)
        w.form = { server = o[1] }; w:saveServerForm()
        return w.sel == "s:10.0.0.1:16261", w.sel
    end)
    both("c31-B6 an account edited keeps how it signs in", function(root)
        local w, o = join(root)
        w.form = { server = o[1], account = o[3], remember = true }; w:saveAccountForm()
        return o[3].kind == 2, o[3].kind
    end)
    both("c31-B5 the controller on a public row asks for its details, once a row", function(root)
        local w, o, asked = join(root)
        w.focusId, w.sel, w._list = "r2", "p1", { h = 100 }
        w._specs = { { id = "r2", rowRef = { key = "p2", kind = "public", server = o[2] }, ry = 0, rh = 10 } }
        w:joyDir("down"); w:joyDir("down")
        return #asked == 1 and asked[1] == o[2] and w.sel == "p2" and o[2].mods == "Modded" and o[2].desc == "Come in"   -- (QA's menu1-1)
    end)
    same("c31-B5 a saved row asks for nothing", function(root)
        local w, o, asked = join(root)
        w.focusId, w.sel, w._list = "r2", "p1", { h = 100 }
        w._specs = { { id = "r2", rowRef = { key = "s2", kind = "server", server = o[2] }, ry = 0, rh = 10 } }
        w:joyDir("down")
        return #asked == 0 and w.sel == "s2"
    end)
    local function prompt(root, connecting, title)
        local env = { ZeD_MMConnect = {}, MM = { gamepad = function() return true end }, ZeD = { btnCase = function(s) return s end, tr = tr },
            cts = function() return { connecting = connecting, backBtn = { getTitle = function() return title end } } end }
        run(env, F, cut(root, F, "function ZeD_MMConnect:getFooterPrompts("))
        return env.ZeD_MMConnect.getFooterPrompts({})[1].label
    end
    both("c31-B10 B says Abort while the world still loads", function(root)
        return prompt(root, false, "UI_coopscreen_btn_abort") == "UI_coopscreen_btn_abort"
    end)
    same("c31-B10 and Back after a failure", function(root) return prompt(root, false, "UI_btn_back") == "UI_btn_back" end)
end

-- ---------------------------------------------------------------------------
-- c31-B2, c31-B3: Documents and Mail
-- ---------------------------------------------------------------------------
do
    local function docs(root)
        local env = { ZeD_MMDocs = {}, ZeD_MMWindow = { joyDir = nop }, MM = { now = function() return now end } }
        run(env, "docs", cut(root, "ZeD_MainMenuDocs.lua", "function ZeD_MMDocs:keyOther("), cut(root, "ZeD_MainMenuDocs.lua", "function ZeD_MMDocs:joyDir("))
        return env.ZeD_MMDocs
    end
    both("c31-B2 the Return that gave a name does not open the note", function(root)
        local opened, src = 0, read(root, "ZeD_MainMenuDocs.lua")
        local w = { _enterAt = src:find("self._enterAt = MM.now()", 1, true) and now or nil, open = function() opened = opened + 1 end }
        now = now + 40
        docs(root).keyOther(w, Keyboard.KEY_RETURN)
        return opened == 0
    end)
    same("c31-B2 a Return of its own opens it", function(root)
        local opened = 0
        docs(root).keyOther({ _enterAt = now - 2000, open = function() opened = opened + 1 end }, Keyboard.KEY_RETURN)
        return opened == 1
    end)
    both("c31-B3 Documents follows the controller, down and up", function(root)
        local C = docs(root)
        if not C.joyDir then return false end
        local w = { scroll = 0, focusId = "d9", _list = { y = 100, h = 60 }, _specs = { { id = "d9", listId = "docs", y = 150, h = 20 } } }
        C.joyDir(w, "down")
        local a = w.scroll
        w._specs[1].y = 90; C.joyDir(w, "up")
        local b = w.scroll
        w._specs[1].y = 120; C.joyDir(w, "up")
        return a == 10 and b == 0 and w.scroll == 0, a .. " " .. b
    end)
    both("c31-B3 Mail too", function(root)
        local env = { ZeD_MMMail = {}, ZeD_MMWindow = { joyDir = nop } }
        run(env, "mail", cut(root, "ZeD_MainMenuMail.lua", "function ZeD_MMMail:joyDir("))
        if not env.ZeD_MMMail.joyDir then return false end
        local w = { lscroll = 0, focusId = "m", _list = { y = 0, h = 50 }, _specs = { { id = "m", listId = "letters", y = 45, h = 20 } } }
        env.ZeD_MMMail.joyDir(w, "down")
        return w.lscroll == 15
    end)
end

-- ---------------------------------------------------------------------------
-- c34-B1, c34-B5: a mod's key in Options
-- ---------------------------------------------------------------------------
do
    local F = "ZeD_MainMenuOptions.lua"
    local function options(root)
        local mine = { isModBind = true, keyCode = 99, txt = { getName = function() return "Reload" end }, btn = { setTitle = nop } }
        local game = { keyCode = 98, txt = { getName = function() return "Reload" end }, btn = { setTitle = nop } }
        local env = { ZeD_MMOptions = {}, ZeD = {}, keyLabel = function() return "" end,
            mo = function() return { gameOptions = { restoreOriginalValues = nop }, toUI = nop } end,
            MainOptions = { loadKeys = nop, keyText = { game, mine }, keys = { { value = "Reload", key = 19 } } },
            PZAPI = { ModOptions = { Data = { { data = { { type = "keybind", key = 44, element = mine } } } } } } }
        run(env, F, cut(root, F, "function ZeD_MMOptions:discard("))
        env.ZeD_MMOptions.discard({ finish = nop })
        return mine, game
    end
    both("c34-B1 Discard puts a mod's key back", function(root) local mine = options(root); return mine.keyCode == 44, mine.keyCode end)
    same("c34-B1 and the game's own, as before", function(root) local _, game = options(root); return game.keyCode == 19, game.keyCode end)
    local function keyOfRow(root) return run({}, F, cut(root, F, "local function rowKey("), "return rowKey") end
    local function named() return { getName = function() return "Open" end } end
    both("c34-B5 two mods' keys of one name are two rows", function(root)
        local rowKey = keyOfRow(root)
        return rowKey({ kind = "key", entry = { isModBind = true, txt = named() } }) ~= rowKey({ kind = "key", entry = { isModBind = true, txt = named() } })
    end)
    -- (the game's tostring writes a table's contents out: a row named by it had another name once its key was changed,
    -- and the change was not seen. Punch 340, QA, Dec 22 2026)
    check("340 a mod's key keeps its row when the key changes", (function()
        local e = { isModBind = true, keyCode = 44, txt = named() }
        local env = { tostring = function(v)
            if type(v) ~= "table" then return tostring(v) end
            return "table 0x1{ keyCode=" .. tostring(v.keyCode) .. " }"
        end }
        local rowKey = run(env, F, cut(ROOT, F, "local function rowKey("), "return rowKey")
        local r = { kind = "key", entry = e }
        local was = rowKey(r); e.keyCode = 45
        return rowKey(r) == was
    end)())
    same("c34-B5 a game key goes by its name", function(root) return keyOfRow(root)({ kind = "key", entry = { txt = named() } }) == "key:Open" end)
end

-- ---------------------------------------------------------------------------
-- c35-B1: Back in Traits while joined to a server;  c35-B2: a region's spawn points
-- ---------------------------------------------------------------------------
do
    local function back(root, client, prev)
        local did = {}
        local p = { previousScreen = prev, onOptionMouseDown = function(_, b) did[#did + 1] = "game " .. b.internal end }
        local env = { ZeD_MMTraits = {}, prof = function() return p end, isClient = function() return client end,
            MM = { clickSound = nop, toVanilla = nop, showView = function(v) did[#did + 1] = "zed " .. v end } }
        run(env, "traits", cut(root, "ZeD_MainMenuTraits.lua", "function ZeD_MMTraits:back("))
        env.ZeD_MMTraits.back({})
        return table.concat(did, " ")
    end
    both("c35-B1 on a server with no screen before, the game's Back leaves it", function(root) return back(root, true, nil) == "game BACK", back(root, true, nil) end)
    -- Spawn's twin: left for New game once, then a server with several regions
    local function spawnBack(root, client, prev)
        local did, v = {}, { previousScreen = prev }
        local env = { ZeD_MMSpawn = {}, vanilla = function() return v end, isClient = function() return client end, MapSpawnSelect = { clickBack = function() did[#did + 1] = "game BACK" end },
            MM = { clickSound = nop, toVanilla = nop, showView = function(n) did[#did + 1] = "zed " .. n end } }
        run(env, "spawn", cut(root, "ZeD_MainMenuSpawn.lua", "function ZeD_MMSpawn:back("))
        env.ZeD_MMSpawn.back({ syncToVanilla = nop })
        return table.concat(did, " ")
    end
    both("c35-B1 Spawn's Back too", function(root) return spawnBack(root, true, nil) == "game BACK", spawnBack(root, true, nil) end)
    same("c35-B1 Spawn off a server, New game", function(root) return spawnBack(root, false, nil) == "zed newgame" and spawnBack(root, false, "NewGameScreen") == "game BACK" end)
    same("c35-B1 with a screen before it, that one", function(root) return back(root, true, {}) == "game BACK" end)
    same("c35-B1 off a server, New game", function(root) return back(root, false, nil) == "zed newgame" end)

    -- how: "reads" (the game answers a mod), "game" (only its own page may), "none" (the file is not readable)
    local function points(root, how)
        local shown, pg = 0, {}
        pg.profListBox = { items = {}, clear = function(s) s.items = {} end, addItem = function(s, t, d) s.items[#s.items + 1] = { text = t, item = d } end }
        local pts = { unemployed = { { x = 1 } }, chef = { { x = 2 } } }
        local settings = { loadSpawnPointsFile = function()
            if how == "reads" then return pts end
            error(how == "game" and "loadSpawnPointsFile is not available to mods" or "no such file")
        end }
        function pg:addProfessionToList() error("no profession by that name") end
        function pg:fillProfessionList() for k, v in pairs(pts) do self:addProfessionToList(k, v) end end
        pg.fillPointList, pg.fillProfessionCombo, pg.setVisible = nop, nop, function() shown = shown + 1 end
        -- (the list of refused calls is GameCompat's own at that root)
        local listed = read(root, "42/media/lua/shared/ZeD/GameCompat.lua"):find("loadSpawnPointsFile = true", 1, true) ~= nil
        local C = { refuses = function() return listed end, noteRefused = nop, isRefused = function(r) return r:find("not available", 1, true) ~= nil end }
        local env = { ZeD = { Compat = C }, sss = function() return { pageSpawnPoints = pg, pageEdit = { setVisible = nop } } end,
            profLabel = tostring, profDef = nop, pointsMark = nop, holdJoypad = nop }
        run(env, "points", cut(root, "ZeD_MainMenuServer.lua", "local function addProf("), cut(root, "ZeD_MainMenuServer.lua", "local function openPoints("), "return openPoints")(
            { settings = settings, listbox = { selected = 1, items = { { item = { file = "points.lua" } } } } })
        return #pg.profListBox.items, shown
    end
    both("c35-B2 a region's points show where the game lets a mod read them", function(root) local n = points(root, "reads"); return n == 2, n end)
    both("c35-B2 and through the game's page where it does not", function(root) local n = points(root, "game"); return n == 2, n end)
    both("c35-B2 a file that cannot be read is not opened as an empty one", function(root) return select(2, points(root, "none")) == 0 end)
end

-- ---------------------------------------------------------------------------
-- c41-B2: the game's own Lua files;  c41-B3: the tutorial's windows;  c31-B4: a swatch's clip;  N13: a preset's name
-- ---------------------------------------------------------------------------
do
    local function list(root)
        local env = { ZeD = {} }
        whole(env, root, "ZeD_VanillaLua.lua")
        local n, set = 0, {}
        for l in env.ZeD.VanillaLua.list:gmatch("[^\n]+") do n = n + 1; set[l] = true end
        return env.ZeD.VanillaLua, n, set
    end
    both("c41-B2 the list of the game's files is 42.23's", function(root) return list(root).build == "42.23", list(root).build end)
    same("c41-B2 its count is its length, and a known file is in it", function(root)
        local V, n, set = list(root)
        return V.count == n and set["client/isui/isinventorypane.lua"] == true, n
    end)

    both("c41-B3 the tutorial holds World open with Character closed", function(root)
        local F = "ZeD_Tutorial.lua"
        local world = { isReallyVisible = function() return true end }
        local env = { TU = { STEPS = { { target = function() return { x = 0, y = 0, w = 1, h = 1 } end } } }, R = { on = true, i = 1, pn = 0, anchor = {}, keys = { setVisible = nop } },
            charWin = function() return nil end, worldWin = function() return world end, ZeD = { Balloon = { draw = function() return nil end } } }
        run(env, F, cut(root, F, "local function holdOpen("), cut(root, F, "function TU.draw("))
        env.TU.draw({})
        return world._outSince == now + 500
    end)

    both("c31-B4 a swatch's frame is drawn inside the body's clip", function(root)
        -- (the game: an inner clip leaves its rectangle behind when it is cleared)
        local F = "ZeD_MainMenuDesktopPick.lua"
        local clip, at = "body", nil
        local env = { ZeD_MMDesktopPick = {}, NAME_GAP = 2, DT = { drawChip = function() clip = "swatch"; return true end, nameText = tostring, nameKey = tostring },
            MM = { gamepad = function() return false end, ctx = {}, textW = function() return 5 end },
            ZeD = { T = T, tr = tostring, Atoms = { frame = function() at = at or clip end, truncateText = function(t) return t end } } }
        run(env, F, cut(root, F, "function ZeD_MMDesktopPick:drawSwatch("))
        env.ZeD_MMDesktopPick.drawSwatch({ kind = "desk", pickFn = nop, _hits = {}, _specs = {}, getAbsoluteX = function() return 0 end, getAbsoluteY = function() return 0 end, _body = { x = 0, y = 20, w = 300, h = 200 }, drawText = nop, drawRect = nop,
            clearStencilRect = function() clip = "none" end, setStencilRect = function(_, x, y, w, h) clip = (y == 20 and w == 300 and h == 200) and "body" or "other" end },
            "teal", 0, 10, 40, 30, 60, 10, 0, "other")
        return at == "body", at
    end)

    local function offered(root, presets, picked)
        local said
        local env = { ZeD_MMSandbox = {}, SAFE_ANSWER = {}, MM = { ctx = {} }, ZeD = { tr = function() return "New" end }, sand = function() return { presets = presets } end }
        run(env, "sandbox", cut(root, "ZeD_MainMenuSandbox.lua", "function ZeD_MMSandbox:setConfirm("))
        env.ZeD_MMSandbox.setConfirm({ commitCell = nop, preset = function() return picked end,
            field = { setText = function(_, t) said = t end, setVisible = nop, focus = nop } }, "save")
        return said
    end
    both("N13 a second new preset is offered a name of its own", function(root)
        return offered(root, { { name = "New", userDefined = true }, { name = "New 1", userDefined = true } }) == "New 2"
    end)
    same("N13 the first is offered the plain one", function(root) return offered(root, { { name = "New" } }) == "New" end)
    same("N13 the player's picked preset keeps its name", function(root)
        local p = { name = "Hard", userDefined = true }
        return offered(root, { p }, p) == "Hard"
    end)
end

-- ---------------------------------------------------------------------------
-- N6, N12, c25-B7, c26: the Lua console
-- ---------------------------------------------------------------------------
do
    local function console(root)
        local D = disk()
        local store = { reader = function(_, n) return D.reader(n) end, writer = function(_, n) return D.writer(n) end }
        local env = { require = nop, print = nop, getModStorage = function() return store end, ZeD = { tr = tr, T = T } }
        whole(env, root, "ZeD_ConsoleLog.lua")
        whole(env, root, "ZeD_ConsoleScratch.lua")
        local e2 = setmetatable({ W = {}, S = env.ZeD.ConsoleScratch, DC = { allowed = function() return true end }, RUN_AT = 1, sound = nop, tr = tr, T = T,
            blank = function(s) return tostring(s or ""):find("%S") == nil end }, { __index = env })
        local src = {}
        for _, f in ipairs({ "startNaming", "nameDone", "useSide", "padHistory", "loadCode" }) do src[#src + 1] = cut(root, "ZeD_DebugConsole.lua", "function W:" .. f .. "(") end
        run(e2, "console", unpack(src))
        local function entry() local t = ""; return { setText = function(_, v) t = v end, getText = function() return t end, focus = nop, unfocus = nop } end
        local w = setmetatable({ box = "", nameE = entry(), pad = entry(), sFold = {} }, { __index = e2.W })
        function w:padText() return self.box end
        function w:_padSet(s) self.box = s end
        env.ZeD.ConsoleScratch.load()
        return w, env.ZeD.ConsoleScratch, env.ZeD.ConsoleLog
    end
    local function save(w, code) w.box = code; w:startNaming("save"); w:nameDone(true) end
    -- (an emptied box starts a new script: W:_padKeys drops the snippet it came from)
    local function empty(w) w.box, w._snipName, w._snipText = "", nil, nil end
    both("N6 two scripts with one first line are two snippets", function(root)
        local w, S = console(root)
        save(w, "-- try\nx = 1"); empty(w); save(w, "-- try\nx = 2")
        return #S.snippets == 2 and S.snippets[1].code == "-- try\nx = 1" and S.snippets[2].name == "-- try 2", #S.snippets
    end)
    same("N6 a snippet opened, changed and saved is still that one", function(root)
        local w, S = console(root)
        save(w, "-- try\nx = 1"); empty(w)
        w:useSide({ t = "snip", i = 1 }); save(w, "-- try\nx = 5")
        return #S.snippets == 1 and S.snippets[1].code == "-- try\nx = 5"
    end)
    same("N6 the same script saved twice is one", function(root)
        local w, S = console(root)
        save(w, "a()"); empty(w); save(w, "a()")
        return #S.snippets == 1
    end)
    do
        local w, S = console(ROOT)
        local long = string.rep("a", 60)
        save(w, long .. "\n1"); empty(w); save(w, long .. "\n2")
        check("N6 a long first line keeps to the name's length", #S.snippets == 2 and #S.snippets[2].name <= S.NAME_MAX, S.snippets[2] and S.snippets[2].name)
        check("N6 an emptied box lets the snippet go", read(ROOT, "ZeD_DebugConsole.lua"):find('if text == "" then self._snipName = nil end', 1, true) ~= nil)
    end
    both("N12 a snippet clicked over a typed script: Down brings the script back", function(root)
        local w = console(root)
        save(w, "snip()"); empty(w)
        w.box = "half a script"; w:useSide({ t = "snip", i = 1 })
        w:padHistory(1)
        return w.box == "half a script", w.box
    end)
    same("N12 a kept run and back, as before", function(root)
        local w, S = console(root)
        S.addHistory("old()"); w.box = "typing"
        w:padHistory(-1)
        local up = w.box
        w:padHistory(1)
        return up == "old()" and w.box == "typing", w.box
    end)
    both("c26-B3 a run that fails is the console's own error, without the Java class", function(root)
        local _, S, L = console(root)
        local row, real = nil, L.addError
        L.addError = function(...) row = real(...); return row end
        S.run('error("it broke java.lang.RuntimeException", 0)')
        return row ~= nil and row.msg == "it broke" and row.mod == L.CONSOLE, row and (row.msg .. " " .. row.mod)
    end)
    both("c26-B4 a print that only says Exception is no error", function(root)
        local _, _, L = console(root)
        return not L.startsError("Exception list loaded: 4 mods")
    end)
    same("c26-B4 the game's own errors still are", function(root)
        local _, _, L = console(root)
        return L.startsError("java.lang.RuntimeException: attempted index of non-table") == true
            and L.startsError("Exception thrown") == true and L.startsError("ERROR: General") == true and L.startsError("hello") == false
    end)
    local function send(root, line)
        local got
        local env = { require = nop, ZeD = { tr = tr }, SendCommandToServer = function(t) got = t end }
        whole(env, root, "ZeD_ConsoleCommands.lua")
        local CC = env.ZeD.ConsoleCommands
        CC.byName = { kick = { name = "kick" } }
        return CC.send(line), got
    end
    both("c25-B7 a command typed with no slash is sent with one", function(root) local r, got = send(root, "kick bob"); return r == "sent" and got == "/kick bob", got end)
    both("c25-B7 a line that is no command is not sent", function(root) local r, got = send(root, "hello there"); return r == false and got == nil end)
    same("c25-B7 a slash line goes as it is", function(root) local r, got = send(root, "/kick bob"); return r == "sent" and got == "/kick bob", got end)
end

-- ---------------------------------------------------------------------------
-- c27-B4, c27-B5: the desk's notes;  c29-B4: In memoriam
-- ---------------------------------------------------------------------------
do
    local sec = 5000
    local function notes(root)
        local D = disk()
        local env = { ZeD = {}, getTimestamp = function() return sec end, require = nop }
        whole(env, root, "ZeD_DeskNotes.lua")
        local N = env.ZeD.DeskNotes
        N.io = { reader = D.reader, writer = D.writer, there = function(n) return D.files[n] ~= nil end }
        return N, D
    end
    -- (GameCompat's own answer, over a mod storage with the game's exists; with none, as 42.22, it cannot say)
    local function there(root, storage)
        local env = { require = nop, getModStorage = storage and function() return storage end or nil }
        whole(env, root, "42/media/lua/shared/ZeD/GameCompat.lua")
        return env.ZeD.Compat.fileThere
    end
    check("c27-B4 a file that is there is told from one that is not", (function()
        local f = there(ROOT, { exists = function(_, n) return n == "a.txt" end })
        return f("a.txt") == true and f("b.txt") == false and there(ROOT)("a.txt") == nil
    end)())
    both("c27-B4 a note list held by another program is not written over", function(root)
        local N, D = notes(root)
        N.create("one", "a"); N.create("two", "b"); N.reset()
        D.locked[N.INDEX_FILE] = true
        N.create("three", "c")
        D.locked[N.INDEX_FILE] = nil; sec = sec + 2; N.reset()
        local l = N.list()
        return l[1] ~= nil and l[1].name == "one" and l[2] ~= nil and l[2].name == "two"
    end)
    both("c27-B4 and it is read again a second later, with no restart", function(root)
        local N, D = notes(root)
        N.create("one", "a"); N.reset()
        D.locked[N.INDEX_FILE] = true; N.list()
        D.locked[N.INDEX_FILE] = nil; sec = sec + 2
        return #N.list() == 1 and N.create("two", "b") ~= nil and #N.list() == 2
    end)
    both("c27-B4 the Pasties likewise", function(root)
        local N, D = notes(root)
        N.newPastie(0.1, 0.1); N.newPastie(0.2, 0.2); N.reset()
        D.locked[N.PASTIES_FILE] = true; N.newPastie(0.3, 0.3)
        D.locked[N.PASTIES_FILE] = nil; sec = sec + 2; N.reset()
        return #N.pasties() == 2, #N.pasties()
    end)
    same("c27-B4 an empty desk takes its first note", function(root)
        local N = notes(root)
        return #N.list() == 0 and N.create("one", "a") ~= nil and #N.list() == 1 and N.newPastie(0.5, 0.5) ~= nil
    end)
    both("c27-B5 a numbered name fits the name's length", function(root)
        local N = notes(root)
        local long = string.rep("n", N.NAME_MAX)
        N.create(long, "a"); N.create(long, "b"); N.reset()
        local l = N.list()
        return #l == 2 and l[1].name ~= l[2].name and #l[2].name <= N.NAME_MAX, l[2] and #l[2].name
    end)
    same("c27-B5 a short one is as before", function(root)
        local N = notes(root)
        N.create("Untitled 1", "a")
        return N.freshName("Untitled") == "Untitled 2", N.freshName("Untitled")
    end)

    local function memoriam(root)
        local D = disk()
        local env = { ZeD = { tr = tr }, require = nop, getTimestamp = function() return sec end }
        whole(env, root, "ZeD_InMemoriam.lua")
        local IM = env.ZeD.InMemoriam
        IM.io = { reader = D.reader, writer = D.writer }
        return IM, D
    end
    both("c29-B4 a report file held for a moment keeps its reports at the next death", function(root)
        local IM, D = memoriam(root)
        IM.add({ id = "one", name = "Ann" }); IM.reset()
        D.locked[IM.FILE] = true; IM.list()
        D.locked[IM.FILE] = nil
        IM.add({ id = "two", name = "Ben" }); IM.reset()
        return #IM.list() == 2, #IM.list()
    end)
    same("c29-B4 the first report of all", function(root)
        local IM = memoriam(root)
        return #IM.list() == 0 and IM.add({ id = "one", name = "Ann" }) == true and #IM.list() == 1
    end)
end

-- ---------------------------------------------------------------------------
-- c38-S4: saves handled while the game's list is still being read, or two deletes at once
-- ---------------------------------------------------------------------------
do
    local function saves(root)
        local order, queue, taken = {}, {}, true
        local lb = { items = { { text = "Sandbox/one" }, { text = "Sandbox/two" }, { text = "Sandbox/three" } }, selected = 1 }
        local function on(word) return function() order[#order + 1] = word .. " " .. lb.items[lb.selected].text end end
        local ls = { listbox = lb, listCache = {}, configPanel = { onChooseMods = on("mods"), onBrowseFiles = on("folder") }, isVisible = function() return false end, setVisible = nop }
        local env = { require = nop, print = nop, MainScreen = { instance = { loadScreen = ls } },
            ZeD = { Compat = { refuses = function() return true end }, GameCall = { needed = function() return true end,
                call = function(_, fn, _, o) if not taken then return false end; queue[#queue + 1] = { fn = fn, o = o or {} }; return true end } },
            LoadGameScreen = { instance = ls, setSaveGamesList = function() lb.selected = 1; order[#order + 1] = "read" end,
                -- (the game's own delete leaves its list on the first row)
                onDeleteModalClick = function() order[#order + 1] = "delete " .. table.remove(lb.items, lb.selected).text; lb.selected = 1 end } }
        whole(env, root, "ZeD_SaveAccess.lua")
        local function pass()
            local q = queue
            queue = {}
            for _, c in ipairs(q) do c.fn(); if c.o.done then c.o.done() end end
        end
        return env.ZeD.SaveAccess, order, pass, function(v) taken = v end
    end
    both("c38-S4 two deletes in one frame delete the two that were asked for", function(root)
        local SA, order, pass = saves(root)
        local done = 0
        SA.delete("Sandbox/two", function() done = done + 1 end)
        SA.delete("Sandbox/three", function() done = done + 1 end)
        for _ = 1, 4 do pass() end
        return table.concat(order, ", ") == "delete Sandbox/two, delete Sandbox/three" and done == 2, table.concat(order, ", ")
    end)
    both("c38-S4 Choose mods waits for the list", function(root)
        local SA, order, pass = saves(root)
        SA.reread()
        local r = SA.chooseMods("Sandbox/two", nil)
        for _ = 1, 4 do pass() end
        return r == true and table.concat(order, ", ") == "read, mods Sandbox/two", table.concat(order, ", ")
    end)
    both("c38-S4 and Show folder", function(root)
        local SA, order, pass = saves(root)
        SA.reread(); SA.showFolder("Sandbox/two")
        for _ = 1, 4 do pass() end
        return table.concat(order, ", ") == "read, folder Sandbox/two", table.concat(order, ", ")
    end)
    same("c38-S4 with nothing under way, at once", function(root)
        local SA, order, pass = saves(root)
        local r = SA.chooseMods("Sandbox/two", nil); pass()
        SA.delete("Sandbox/three"); pass()
        return r == true and table.concat(order, ", ") == "mods Sandbox/two, delete Sandbox/three", table.concat(order, ", ")
    end)
    local SA, order, pass, take = saves(ROOT)
    local said
    take(false); SA.delete("Sandbox/two", function(good) said = good end)
    take(true); SA.delete("Sandbox/two"); pass()
    check("c38-S4 a delete the game never took says so, and the next still goes", said == false and order[1] == "delete Sandbox/two", tostring(said) .. " " .. table.concat(order, ", "))
end

-- ---------------------------------------------------------------------------
-- c33-B4, c33-B6, c33-B7: ZeD setup's rows
-- ---------------------------------------------------------------------------
do
    local function setup(root, lite, on, after, more)
        local function combo(id, sel) return { type = "combobox", id = id, name = id, selected = sel, values = {}, element = {}, getValue = function(o) return o.selected end } end
        local sw, dep, look = combo("sw", on and 2 or 1), combo("dep", 1), combo("baseTheme", 1)
        local owners = { ZeD_UI = { data = { look }, dict = { baseTheme = look } }, Addon = { data = { sw, dep }, dict = { sw = sw, dep = dep } } }
        local env = { require = nop, print = nop, getTextOrNull = nop, getFileReader = nop, PZAPI = { ModOptions = { getOptions = function(_, o) return owners[o] end } },
            ZeD = { tr = tr, btnCase = function(s) return s end, Settings = { lite = function() return lite end }, QuickChords = { CHORDS = { "LB+A" } }, Options = { rev = 1, logOnce = nop, groups = {
                { owner = "Addon", title = "Add-on", after = after, rows = { { "sw", "onoff" }, { "dep", "onoff", showIf = "sw", nameKey = "DepName" }, more } } } } } }
        whole(env, root, "ZeD_MainMenuOptionGroups.lua")
        local mods = {}
        for _, o in ipairs({ look, sw, dep }) do mods[#mods + 1] = { kind = "combo", control = o.element, label = o.name } end
        local built = env.ZeD.MainMenu.optionGroups.build({ { raw = "UI_mainscreen_mods" } }, function(p) return p.raw == "UI_mainscreen_mods" and mods or {} end).zed
        local has = {}
        for _, r in ipairs(built) do has[r.kind == "header" and ("#" .. r.text) or (r.kind == "chord" and "chord" or r.label)] = r end
        return has, mods
    end
    both("c33-B4 a row its switch hides is still marked as ZeD setup's", function(root)
        local has, mods = setup(root, false, false)
        return has.dep == nil and has.sw ~= nil and mods[3].zedOwn == true and mods[3].labelKey == "DepName"
    end)
    same("c33-B4 an option named twice shows by the one that is not hidden", function(root)
        return setup(root, false, false, nil, { "dep", "onoff" }).dep ~= nil and setup(root, false, true, nil, { "dep", "onoff" }).dep ~= nil
    end)
    same("c33-B4 with the switch on it shows", function(root)
        local has, mods = setup(root, false, true)
        return has.dep ~= nil and has.sw ~= nil and mods[3].zedOwn == true
    end)
    both("c33-B6 in Lite an add-on's group after a group Lite leaves out still shows", function(root)
        return setup(root, true, true, "UI_ZeD_Options_ZedChords")["#Add-on"] ~= nil
    end)
    same("c33-B6 in Full, as before", function(root) return setup(root, false, true, "UI_ZeD_Options_ZedChords")["#Add-on"] ~= nil end)
    both("c33-B7 Find on ZeD setup has the chords", function(root)
        local has = setup(root, false, true)
        return has.chord ~= nil and has.chord.zedOwn == true
    end)
end

print("faults_menu_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
