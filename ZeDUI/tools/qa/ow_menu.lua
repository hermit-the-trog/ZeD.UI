-- ZeDUI/tools/qa/ow_menu.lua  (Dec 23 2026, QA; tag ow_menu): MAIN MENU ONLY. What was left to press at the main menu of
-- punch 258, 260, 261, 73j and 315 (S91), and B7 and B11 of punch 353. Both builds, once and unattended. No character, no kit, no Steam.
-- How to start it: ow_menu.txt. key_post.ps1 has to run beside the game (the wheel and the click in the Workshop's list).
--
-- WHAT IT PRESSES
--   260  The Workshop page's Your mods list with 40 made-up folders: the real wheel to the last one and a real click on it;
--        then the controller held Down to the last one, and A picks it.
--   73j  The Workshop form with the controller: A on a tag, on who can see it, on the title, on Edit description.
--   258  Scrolled with the controller to the end and out again: the World step's maps, the Spawn step's words, a letter in
--        Mail, the description editor's preview, the Workshop's own form.
--   B7   A controller types in the menu's fields: the Workshop's change note and a block of the description, both typed in until they
--        are taller than the room under them; Find on the Mods list; the name that New folder and Profiles, New ask for, where the
--        hand lands. And a question in the band keeps the hand: Load game's Delete and Rename, the Notepad's Rename.
--   B11  Options: Find's box is not on the button map's page or on Game sounds', and is there again after.
--   261  B at "Keep these display settings?" answers No: the old setting is back, Options stays.
--   315  (S91) New server settings with a second mod picked, Next with the controller, the game's own reload, and where the
--        controller stands after it. The reload ends this script; the second mod (zqa_second, made by ow_many_mods.ps1
--        -Second) goes on from there and prints the last lines under this tag. Without that mod the part is left out.
-- WHAT IS REAL AND WHAT IS NOT. The windows, their drawing and every press are the game's and ZeD's own. The controller is a
-- stand-in for controller 0 below JoypadControllerData:update (as fx_pad.lua; at the main menu it belongs to no player), and
-- its first A takes the menu as a player's does. The worlds, the town, the letter and the Workshop folders are made up in
-- memory, since a new game folder has none; nothing of them is written, and Save, Upload and Open in Steam are not pressed.
-- Load game shows the test folder's own saves: its Play, Delete and Rename are stand-ins that only count, and nothing may come to them.
-- For B7 the hand is set on the note, the block, Find and New folder by the script; the presses from there on are the controller's.
-- NOT SEEN HERE: Steam's own list of folders and an upload.
-- THE RELOAD that the game asks for after the display question is read and taken back on the same frame (as fm_left.lua).
-- PUTS BACK: vertical sync, every stand-in, the pointer, the note about mods, the main window.
local TAG = "ow_menu"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local MM = ZeD and ZeD.MainMenu
if getPlayer() ~= nil or not (MM and MM.showView and MM.leaveRun and MM.openOptions and MM.worldCards and ZeD_MMWindow and ZeD.MailStore and ZeD.Compat
    and ZeD.Keyboard and MainScreen and MainScreen.instance and JoypadState and JoypadButton) then
    say("FAIL set-up: the main menu with ZeD-GUI on"); say("VERDICT FAIL 1"); say("DONE")
    return
end
local S = { pass = 0, fail = 0, frames = 0, stages = {}, si = 1, maxMs = 540000, start = getTimestampMs(), stands = {} }
local X = {}                 -- the part that runs: X.over says it is left out from here on
local H, G = {}, { asks = {}, ready = false }
local P = { held = {}, dirs = {}, ax = {}, index = {}, n = 0 }
local FLAG, SECOND, SERVER = "zqa_ow_second.txt", "zqa_second", "QAreload"

local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. (detail ~= nil and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function note(s) say("NOTE " .. tostring(s)) end
-- a set-up: silent when it is there; when it is not, a failing line, and the rest of the part is left out
local function need(ok, what, detail)
    if ok then return true end
    check(false, "set-up: " .. what, detail)
    X.over = true
    return false
end
local function after(ms, fn) S.stages[#S.stages + 1] = { ms = ms, fn = fn } end
local function waitFor(cond, most, fn) S.stages[#S.stages + 1] = { ms = most, cond = cond, fn = fn or function() end } end
local function C(fn) return function(met) if not (S.dead or X.over) then fn(met) end end end
local function over(cond) return function() return S.dead or X.over or cond() end end
local function stand(t, k, v) S.stands[#S.stands + 1] = { t, k, rawget(t, k) }; t[k] = v end
local function putBack()
    for i = #S.stands, 1, -1 do
        local s = S.stands[i]
        S.stands[i] = nil
        s[1][s[2]] = s[3]
    end
end
local function shot(name, look)
    after(600, C(function()
        getCore():TakeFullScreenshot("zqa_ow_" .. name .. ".png")
        note("picture zqa_ow_" .. name .. ": " .. look)
    end))
    after(2000, function() end)
end

-- ----------------------------------------------------------------------------
-- The game's request for a reload: its two words, read and taken back before the game acts on them (fm_left.lua)
-- ----------------------------------------------------------------------------
function G.find()
    local core = getCore()
    for i = 0, getNumClassFields(core) - 1 do
        local f = getClassField(core, i)
        local n = f and f:getName()
        if n == "delayResetLuaActiveMods" then G.mods = f elseif n == "delayResetLuaReason" then G.why = f end
        if G.mods and G.why then return true end
    end
    return false
end
function G.drop() getCore():DelayResetLua(nil, nil) end
function G.take()
    if not G.mods then return end
    local mods = getClassFieldVal(getCore(), G.mods)
    if mods == nil then return end
    local why = getClassFieldVal(getCore(), G.why)
    G.drop()
    G.asks[#G.asks + 1] = { mods = tostring(mods), why = tostring(why) }
end
function G.try()
    G.drop()
    if not G.find() then return "the core's two fields were not found" end
    if getClassFieldVal(getCore(), G.mods) ~= nil then G.mods = nil; return "the first field cannot be read" end
    getCore():DelayResetLua("default", "zqa_ow_menu")
    G.asks = {}
    local ok, e = pcall(G.take)
    G.drop()
    local a = G.asks[1]
    G.asks = {}
    if not ok then return tostring(e) end
    if not (a and a.mods == "default" and a.why == "zqa_ow_menu") then return "read as " .. (a and (a.mods .. ", " .. a.why) or "nothing") end
    if getClassFieldVal(getCore(), G.mods) ~= nil then return "it was not taken back" end
    G.ready = true
    return nil
end

-- ----------------------------------------------------------------------------
-- The stand-in controller (fx_pad.lua's, for the main menu: nobody's yet, the first A takes the menu)
-- ----------------------------------------------------------------------------
do
    local names = { A = Joypad.AButton, B = Joypad.BButton, X = Joypad.XButton, Y = Joypad.YButton, LB = Joypad.LBumper, RB = Joypad.RBumper }
    for i = 0, 14 do
        local ok, b = pcall(JoypadButton.fromIndex, i)
        if ok and b ~= nil then
            P.n = i + 1
            for name, want in pairs(names) do if want == b then P.index[name] = i end end
        end
    end
end
function P.up() P.held, P.dirs, P.ax = {}, {}, {} end
function P.on()
    if P.was then return true end
    local c, jd = JoypadState.controllers[0], JoypadState.joypads[1]
    if not (c and jd) or c.joypad or P.index.A == nil or P.index.B == nil or P.index.Y == nil then return false end
    P.was = { count = getButtonCount, isDown = JoypadButton.isButtonDown, up = isJoypadUp, down = isJoypadDown, left = isJoypadLeft, right = isJoypadRight,
        axis = getControllerAxisValue, ps = isPlaystationController, connected = c.connected, pressed = c.pressed, wasPressed = c.wasPressed,
        active = jd.isActive, menu = jd.inMainMenu }
    local W = P.was
    getButtonCount = function(id) if id == 0 then return P.n end; return W.count(id) end
    JoypadButton.isButtonDown = function(id, i) if id == 0 then return P.held[i] == true end; return W.isDown(id, i) end
    isJoypadUp = function(id) if id == 0 then return P.dirs.up == true end; return W.up(id) end
    isJoypadDown = function(id) if id == 0 then return P.dirs.down == true end; return W.down(id) end
    isJoypadLeft = function(id) if id == 0 then return P.dirs.left == true end; return W.left(id) end
    isJoypadRight = function(id) if id == 0 then return P.dirs.right == true end; return W.right(id) end
    getControllerAxisValue = function(id, a) if id == 0 then return P.ax[a] or 0 end; return W.axis(id, a) end
    isPlaystationController = function(id) if id == 0 then return false end; return W.ps(id) end
    c.pressed, c.wasPressed = {}, {}
    for i = 0, P.n - 1 do c.pressed[i] = false end
    P.up()
    c.connected = true
    P.c, P.jd = c, jd
    return true
end
function P.off()
    local W = P.was
    if not W then return end
    P.was = nil
    P.up()
    P.c.connected = W.connected
    if P.jd.focus == MainScreen.instance then MainScreen.instance:onLoseJoypadFocus(P.jd) end
    P.jd.focus, P.jd.lastfocus = nil, nil
    P.jd:clearController()
    P.jd.inMainMenu = W.menu
    P.jd:setActive(W.active)
    P.c.pressed, P.c.wasPressed = W.pressed, W.wasPressed
    getButtonCount, JoypadButton.isButtonDown = W.count, W.isDown
    isJoypadUp, isJoypadDown, isJoypadLeft, isJoypadRight = W.up, W.down, W.left, W.right
    getControllerAxisValue, isPlaystationController = W.axis, W.ps
end
-- a button goes down. The game's Java tells Lua of a controller that nobody has yet as its A goes down; so does this
function P.press(name)
    P.held[P.index[name]] = true
    if name == "A" and P.c.joypad == nil then onJoypadActivate(0) end
end
local function tap(name)
    after(80, C(function() P.press(name) end))
    after(110, function() P.up() end)
    after(170, function() end)
end
local function tapDir(d)
    after(80, C(function() P.dirs[d] = true end))
    after(90, function() P.up() end)
    after(170, function() end)
end
-- a direction held until done() (or its time is up)
local function hold(d, done, most)
    waitFor(over(function()
        P.dirs[d] = true
        return done()
    end), most, function() P.up() end)
    after(170, function() end)
end

-- ----------------------------------------------------------------------------
-- Small helpers
-- ----------------------------------------------------------------------------
local function win() return MM.activeWindow() end
function H.up(view) local w = win(); return MM.view == view and w ~= nil and w ~= MM.root.win and w:isVisible() and w._specs ~= nil and #w._specs > 0 end
function H.spec(w, id) for _, s in ipairs((w and w._specs) or {}) do if s.id == id then return s end end return nil end
function H.first(w, start, pred)
    for _, s in ipairs((w and w._specs) or {}) do
        if type(s.id) == "string" and s.id:sub(1, #start) == start and not s.disabled and (not pred or pred(s)) then return s end
    end
    return nil
end
function H.box(w, s)
    if not s then return nil end
    if s.x and s.y and s.w and s.h then return { x = s.x, y = s.y, w = s.w, h = s.h } end
    local L = w._list
    if L and s.ry then return { x = L.x, y = L.y + s.ry - (w.scroll or 0), w = L.w, h = s.rh or 1 } end
    return nil
end
function H.inside(b, r) return b ~= nil and r ~= nil and r.y >= b.y - 1 and r.y + r.h <= b.y + b.h + 1 end
function H.where()
    local w = win()
    return "view " .. tostring(MM.view) .. ", on " .. tostring(w and w.focusId) .. (MM.deskAt and (", the hand is on the " .. tostring(MM.deskAt)) or "")
        .. ", question " .. tostring(w and w.confirm)
end
function H.main()
    if MM.view ~= "main" then MM.leaveRun(function() MM.showView("main") end) end
end
function H.opts() return MainScreen.instance.mainOptions end
-- the controller's keyboard is up on this field
function H.typing(e) local k = ZeD.Keyboard.instance; return ZeD.Keyboard.isVisible() and k ~= nil and e ~= nil and k.textEntryBox == e end
function H.lines(text)
    local n, at = 0, 0
    while true do
        at = string.find(tostring(text or ""), "\n", at + 1, true)
        if not at then return n end
        n = n + 1
    end
end
-- a block of the description editor as it is drawn: how tall, and the room from its foot to the column's (less than 0: past it)
function H.block(w, i)
    local a, b = H.spec(w, "card:" .. i), H.spec(w, "card:" .. (i + 1))
    if not (a and b) then return 0, 0 end
    local foot = b.y - ZeD.T.px(8)
    return foot - a.y, w._cv.y + w._cv.h - foot
end
function H.vsync() return getCore():getOptionVSync() == true end
-- nothing left of the part before
function H.clean()
    P.up()
    if S.mouse then S.mouse = nil; print("ZEDQA MOUSE FREE") end
    MM.ctx.open = nil
    if ZeD.Keyboard.isVisible() then ZeD.Keyboard.hide() end
    local ow = MM.root.optsWin
    if ow and ow.confirm then ow:setConfirm(false) end
    if ow and ow.sub and ow.closeSub then ow:closeSub() end
    for _, k in ipairs({ "loadWin", "modsWin", "notepadWin" }) do
        local w = MM.root[k]
        if w and w.confirm then w:setConfirm(false) end
    end
    if S.vs ~= nil and H.vsync() ~= S.vs then
        getCore():setOptionVSync(S.vs)
        H.opts().gameOptions.changed = false
        H.opts():toUI()
        getCore():saveOptions()
    end
    H.main()
    putBack()
    G.asks = {}
end
-- one part: the menu tidied first, so that a part that failed takes no other down. pad: it wants the controller
local function part(fn, pad)
    after(60, function()
        X = { over = (S.dead or (pad and not S.pad)) and true or false }
        if not S.dead then H.clean() end
    end)
    after(400, function() end)
    fn()
end

-- Enter on the controller's keyboard, n times (in a field of several lines its RT makes a new line), or until it has gone
local function enters(n)
    local did, last = 0, 0
    waitFor(over(function()
        if did >= n or not H.typing(X.typed) then return true end
        local t = getTimestampMs()
        if t - last >= 150 then last, did = t, did + 1; ZeD.Keyboard.instance:enter() end
        return false
    end), 8000)
    after(400, function() end)
end

-- THE D-PAD TO A CONTROL: one press at a time, toward where it is drawn; when a press moved nothing, the other way round
function H.sig(w)
    local t = { tostring(w.focusId), tostring(MM.deskAt) }
    for _, k in ipairs({ "scroll", "detailScroll", "descScroll", "rscroll", "pscroll", "fscroll", "cscroll", "lscroll" }) do t[#t + 1] = tostring(math.floor(tonumber(w[k]) or 0)) end
    return table.concat(t, ":")
end
local BACK = { up = "down", down = "up", left = "right", right = "left" }
function H.toward(w, id, st)
    if MM.deskAt then return BACK[st.last or "up"] end      -- (a press went past the window's edge: back in)
    local a, b = H.box(w, H.spec(w, w.focusId)), H.box(w, H.spec(w, id))
    if not a then return "down" end
    if not b then return st.miss or "right" end
    local across = not (a.x < b.x + b.w and b.x < a.x + a.w)
    local h = (b.x + b.w / 2 > a.x + a.w / 2) and "right" or "left"
    local v = (b.y + b.h / 2 > a.y + a.h / 2) and "down" or "up"
    local sig = H.sig(w)
    if st.sig == sig then st.stuck = (st.stuck or 0) + 1 else st.stuck = 0 end
    st.sig = sig
    local one, two = v, h
    if across then one, two = h, v end
    return (st.stuck % 2 == 1) and two or one
end
-- goTo(what, id, miss): id a control's name, or a function that gives it; miss: the way to go while it is not drawn
local function goTo(what, id, miss)
    local st = { miss = miss }
    waitFor(over(function()
        local w, t = win(), getTimestampMs()
        if st.down then
            if t - st.at >= 90 then P.up(); st.down, st.at = false, t end
            return false
        end
        if st.at and t - st.at < 170 then return false end
        st.id = st.id or (type(id) == "function" and id(w) or id)
        if type(st.id) == "string" and w.focusId == st.id and H.spec(w, st.id) and not MM.deskAt then return true end
        if type(st.id) ~= "string" then return false end
        st.last = H.toward(w, st.id, st)
        P.dirs[st.last] = true
        st.down, st.at = true, t
        return false
    end), 15000, function() P.up() end)
    after(170, C(function()
        need(type(st.id) == "string" and win().focusId == st.id and not MM.deskAt, "the D-pad reaches " .. what, "wanted " .. tostring(st.id) .. "; " .. H.where())
        X.id = st.id
    end))
end

-- A PANE READ WITH THE CONTROLLER: Down held until its end is near, single presses to the end (a held Down goes on out of the
-- pane once it is there; a picture at the end), a step up and down again, then one more Down leaves it
function H.view(id) local s = H.spec(win(), id); return s and s.scrollView or nil end
function H.at(id)
    local v = H.view(id)
    return v and v.off or 0, v and v.span or 0
end
local function downToEnd(id, most)
    for _ = 1, most do
        after(60, C(function()
            local off, span = H.at(id)
            if win().focusId == id and off < span - 1 then P.dirs.down = true end
        end))
        after(90, function() P.up() end)
        after(170, function() end)
    end
end
local function readPane(what, id, name, look)
    after(50, C(function()
        local off, span = H.at(id)
        X.span = span
        need(span > 60 and off < 1, what .. " is longer than its pane and stands at its top", math.floor(off) .. " of " .. math.floor(span) .. "; " .. H.where())
    end))
    hold("down", function()
        local off, span = H.at(id)
        return win().focusId ~= id or span <= 0 or off >= span - 3 * ZeD.T.px(60)
    end, 30000)
    downToEnd(id, 6)
    after(50, C(function()
        local off, span = H.at(id)
        check(win().focusId == id and span > 60 and off >= span - 1, "punch 258 " .. what .. ": Down held on the controller reads it to its end",
            math.floor(off) .. " of " .. math.floor(span) .. " dots; " .. H.where())
        need(win().focusId == id and off >= span - 1, what .. " is at its end")
    end))
    shot(name, look)
    tapDir("up")
    after(50, C(function() X.up = H.at(id) end))
    downToEnd(id, 3)
    after(50, C(function() X.again = H.at(id) end))
    tapDir("down")
    after(50, C(function()
        check(X.up < X.span - 1 and X.again >= X.span - 1 and win().focusId ~= id and not win().confirm,
            "punch 258 " .. what .. ": Up goes back a step, Down comes to the end again, and one more Down leaves the pane",
            "a step up to " .. math.floor(X.up) .. ", down to " .. math.floor(X.again) .. " of " .. math.floor(X.span) .. "; " .. H.where())
    end))
end

-- the pointer and its wheel: real messages, posted to the game's window by key_post.ps1
local function mouse(line) S.mouse = true; print("ZEDQA MOUSE " .. line) end
local function wheelTo(done, at, notches, most)
    local last = 0
    waitFor(over(function()
        if done() then return true end
        local t = getTimestampMs()
        if t - last >= 400 then last = t; mouse("WHEEL " .. notches .. " " .. at.x .. " " .. at.y) end
        return false
    end), most)
    after(300, function() end)
end

-- ----------------------------------------------------------------------------
-- The Workshop page on made-up folders
-- ----------------------------------------------------------------------------
local WS = 40
local function wsText()
    local t = {}
    for i = 1, 60 do t[#t + 1] = "[h2]Part " .. i .. "[/h2]\nA line of made-up words for part " .. i .. "." end
    return table.concat(t, "\n")
end
local function wsItem(i, text, wrong)
    local it = { title = "Made-up mod " .. i, note = "", vis = 0, desc = text, tags = ArrayList.new() }
    function it:getFolderName() return string.format("zqa_ws_%02d", i) end
    function it:getTitle() return self.title end
    function it:setTitle(v) self.title = v end
    function it:getID() if i % 2 == 0 then return "10000000" .. string.format("%02d", i) end; return nil end
    function it:getVisibilityInteger() return self.vis end
    function it:setVisibilityInteger(v) self.vis = v end
    function it:getTags() return self.tags end
    function it:setTags(v) self.tags = v end
    function it:getDescription() return self.desc end
    function it:setDescription(v) self.desc = v end
    function it:getSubmitDescription() return self.desc end
    function it:getChangeNote() return self.note end
    function it:setChangeNote(v) self.note = v end
    function it:getPreviewImage() return "" end
    function it:getContentFolder() return "zqa_ws" end
    function it:getExtendedErrorInfo() return "" end
    function it:validateContents() return wrong end          -- (a long complaint: the form is longer than its pane at any screen size)
    function it:readWorkshopTxt() return true end
    function it:writeWorkshopTxt() S.wrote = (S.wrote or 0) + 1; return true end
    return it
end
local function wsUp()
    after(60, C(function()
        if not MM.hasView("workshop") then X.over = true; note("no Workshop page on this menu: its checks are left out"); return end
        -- (a folder picked is remembered in ZeD_workshop.txt: held in memory here)
        local real = ZeD.Compat.fileWriter
        stand(ZeD.Compat, "fileWriter", function(name, ...)
            if name == "ZeD_workshop.txt" then return nil end
            return real(name, ...)
        end)
        MM.showView("workshop")
    end))
    waitFor(over(function() return H.up("workshop") end), 5000, C(function(met) need(met, "the Workshop page is up", H.where()) end))
    after(1200, C(function()              -- (its own list of folders can come a moment later)
        local w = win()
        local text, wrong, list = wsText(), {}, {}
        for i = 1, 60 do wrong[i] = "Made-up complaint number " .. i .. " about what goes up, long enough to fill the pane." end
        wrong = table.concat(wrong, " ")
        for i = 1, WS do list[i] = wsItem(i, text, wrong) end
        for k, v in pairs({ items = list, unsaved = {}, sel = 1, scroll = 0, fscroll = 0 }) do stand(w, k, v) end
        w:load()
        w.focusId = nil
    end))
    after(400, C(function()
        local w = win()
        local s, b = H.spec(w, "frow:" .. WS), w._folderBox
        need(#w.items == WS and s and b and not H.inside(b, s) and w.scroll == 0, "40 folders are listed, the last one below the foot of the list", "folders " .. #w.items)
    end))
end

-- ----------------------------------------------------------------------------
-- The desk up, what is there now
-- ----------------------------------------------------------------------------
local function deskUp()
    local m = MainScreen.instance
    return m ~= nil and MM.root ~= nil and MM.isUp(m) and not MM.waking and not MM.poweringOn() and not MM.powerOff and (m.delay or 0) <= 0
        and MM.root:isVisible() and not (ZeD.Safe and ZeD.Safe.on and ZeD.Safe.on())
end
waitFor(deskUp, 30000)
after(1500, function() end)             -- (it may only have begun to wake: asked again after a moment)
waitFor(deskUp, 30000, function(met)
    S.errs = getLuaDebuggerErrorCount()
    if not (met and H.opts()) then
        S.dead = true
        check(false, "set-up: the main menu's desk is up", "view " .. tostring(MM.view) .. ", waking " .. tostring(MM.waking))
        return
    end
    S.vs = H.vsync()
    S.nag = not getCore():isModsPopupDone()      -- (the game's note about mods would stand over the Mods window)
    if S.nag then getCore():setModsPopupDone(true) end
    local z = MM._life and MM._life.zap      -- (no lightning over a picture)
    if z then S.zap, z.t0, z.nextAt = z.nextAt or 0, nil, 1e15 end
    local ok, why = pcall(G.try)
    if not check(ok and why == nil, "set-up: the game's request for a reload can be read and taken back", ok and (why or "read, taken back") or why) then
        G.mods, G.ready = nil, false
        note("the display question is left out: its reload would end this script")
    end
    H.main()
end)

-- ----------------------------------------------------------------------------
-- 260 with the mouse: the real wheel over the list, then a real click on the last folder
-- ----------------------------------------------------------------------------
part(function()
    wsUp()
    local at = {}
    after(60, C(function()
        local w = win()
        local b = w._folderBox
        at.x, at.y = math.floor(w:getAbsoluteX() + b.x + b.w / 2), math.floor(w:getAbsoluteY() + b.y + b.h / 2)
        mouse("MOVE " .. at.x .. " " .. at.y)
    end))
    waitFor(over(function() return math.abs(getMouseX() - at.x) < 6 and math.abs(getMouseY() - at.y) < 6 end), 6000, C(function(met)
        need(met, "the posted pointer is over the list of folders (key_post.ps1 has to run beside the game)", getMouseX() .. ", " .. getMouseY() .. ", wanted " .. tostring(at.x) .. ", " .. tostring(at.y))
    end))
    wheelTo(function() return H.inside(win()._folderBox, H.spec(win(), "frow:" .. WS)) end, at, -3, 20000)
    after(60, C(function()
        local w = win()
        local b, s = w._folderBox, H.spec(w, "frow:" .. WS)
        local seen = check(H.inside(b, s), "punch 260 the wheel over Your mods brings the last of 40 folders into sight", "scrolled " .. math.floor(w.scroll) .. ", the row ends "
            .. math.floor(b.y + b.h - s.y - s.h) .. " dots above the list's foot")
        if not seen then X.over = true; return end
        at.x, at.y = math.floor(w:getAbsoluteX() + s.x + s.w / 2), math.floor(w:getAbsoluteY() + s.y + s.h / 2)
        at.held = true
        mouse("DOWN L " .. at.x .. " " .. at.y)
    end))
    after(250, function() if at.held then at.held = nil; mouse("UP L " .. at.x .. " " .. at.y) end end)
    waitFor(over(function() return win().sel == WS end), 4000, C(function()
        check(win().sel == WS and win().titleE:getText() == "Made-up mod " .. WS, "punch 260 a click on that last folder picks it, its title in the form", "picked " .. tostring(win().sel) .. ", " .. tostring(win().titleE:getText()))
    end))
    shot("260_wheel", "the last folder, Made-up mod 40, whole at the list's foot and picked, the list's bar at its end")
end)

-- ----------------------------------------------------------------------------
-- B11 (punch 353): Find belongs to Options' list, not to its two pages (no controller yet)
-- ----------------------------------------------------------------------------
part(function()
    after(60, C(function() MM.openOptions() end))
    waitFor(over(function() return H.up("options") end), 6000, C(function(met)
        need(met and win().openSub ~= nil and not win().sub and not win().confirm and win().find:isReallyVisible(), "Options is up, Find over its list", H.where())
    end))
    after(300, function() end)
    for _, p in ipairs({ { "pad", "the button map" }, { "sounds", "Game sounds" } }) do
        after(60, C(function() win():openSub(p[1]) end))
        after(500, C(function()
            check(win().sub == p[1] and not win().find:isReallyVisible(), "B11 Options, " .. p[2] .. ": the list's Find box is not on the page (look at zqa_ow_353_" .. p[1] .. ".png)",
                "page " .. tostring(win().sub) .. ", Find on the screen: " .. tostring(win().find:isReallyVisible()))
        end))
        shot("353_" .. p[1], p[2] .. " with no empty box over its first line")
        after(60, C(function() local b = H.spec(win(), "back"); if need(b ~= nil and b.fn ~= nil, "Back in the band of " .. p[2]) then b.fn() end end))      -- (as a click on it)
        after(300, C(function()
            check(MM.view == "options" and not win().sub and win().find:isReallyVisible(), "B11 Options: Back goes from " .. p[2] .. " to the list, and Find is there again",
                H.where() .. ", page " .. tostring(win().sub) .. ", Find on the screen: " .. tostring(win().find:isReallyVisible()))
            if win().closeSub and win().sub then win():closeSub() end
        end))
    end
end)

-- ----------------------------------------------------------------------------
-- The controller takes the menu: its first A only wakes it
-- ----------------------------------------------------------------------------
part(function()
    after(60, C(function() need(P.on(), "a stand-in controller (none may be in use)", "controller 0 " .. tostring(JoypadState.controllers[0] ~= nil) .. ", its A is " .. tostring(P.index.A)) end))
    tap("A")
    waitFor(over(function() return MM.gamepad() end), 3000, C(function()
        local w = win()
        S.pad = check(MM.gamepad() and MM.view == "main" and H.spec(w, w.focusId) ~= nil, "set-up: a controller's first A at the main menu takes it and presses nothing", H.where())
    end))
end)

-- ----------------------------------------------------------------------------
-- 258: the World step's maps
-- ----------------------------------------------------------------------------
part(function()
    after(60, C(function()
        local maps = {}
        for i = 1, 60 do maps[i] = { name = "Made-up map " .. i, desc = "What this map says about itself, number " .. i .. " of 60." } end
        stand(MM, "worldCards", function()
            return { { index = 1, key = "world:1", name = "A made-up world of 60 maps", maps = maps },
                     { index = 2, key = "world:2", name = "A small one", maps = { { name = "One map", desc = "Short." } } } }
        end)
        MM.showView("world")
    end))
    waitFor(over(function() return H.up("world") and H.spec(win(), "world:1") ~= nil end), 4000, C(function(met)
        if need(met, "the World step is up with the made-up worlds", H.where()) then win().sel, win().focusId = 1, "world:1" end
    end))
    after(300, function() end)
    goTo("the World step's pane of maps", "world:details:read")
    readPane("the World step's maps", "world:details:read", "258_world", "the pane at the right ends with Made-up map 60 and its words, whole, the controller's mark around the pane")
end, true)

-- ----------------------------------------------------------------------------
-- 258: the Spawn step's words about a town
-- ----------------------------------------------------------------------------
part(function()
    after(60, C(function()
        local w = MM.root.spawnWin
        if not need(w ~= nil, "the Spawn step's window") then return end
        local t = {}
        for i = 1, 45 do t[i] = "Made-up line " .. i .. " of 45 about this town." end
        local list = { { name = "A made-up town", desc = table.concat(t, " <LINE> ") }, { name = "A small one", desc = "Short." } }
        stand(w, "items", function() return list end)
        stand(w, "_descKey", nil)
        stand(w, "_descFor", nil)
        MM.showView("spawn")
    end))
    waitFor(over(function() return H.up("spawn") and H.spec(win(), "town:1") ~= nil end), 4000, C(function(met)
        if need(met, "the Spawn step is up with the made-up town", H.where()) then win().sel, win().focusId = 1, "town:1" end
    end))
    after(300, function() end)
    goTo("the Spawn step's words about the town", "spawn:desc:read")
    readPane("the Spawn step's words about a town", "spawn:desc:read", "258_spawn", "the box under the map ends with Made-up line 45 of 45, whole, the controller's mark around it")
end, true)

-- ----------------------------------------------------------------------------
-- 258: a letter in Mail, picked with A
-- ----------------------------------------------------------------------------
part(function()
    after(60, C(function()
        local w, MS = MM.root.mailWin, ZeD.MailStore
        if not need(w ~= nil and not w.compose, "the Mail window, no letter being written") then return end
        local t = {}
        for i = 1, 120 do t[i] = "Line " .. i .. " of 120 of a made-up letter." end
        local letter = { id = 1, from = "admin", to = "zedqa", subj = "A long letter", text = table.concat(t, "\n"), t = getTimestamp(), read = true }
        local box = { n = 0, t = getTimestamp(), key = "zqa/zedqa", user = "zedqa", server = "Made-up server", data = { inbox = { letter }, outbox = {}, sent = {}, got = {} } }
        stand(MS, "boxes", function() return { box } end)
        stand(MS, "find", function(key) if key == box.key then return box end; return nil end)
        stand(MS, "draft", function() return nil end)
        stand(MS, "save", function() return true end)
        for k, v in pairs({ boxKey = box.key, folder = "inbox", rscroll = 0, lscroll = 0 }) do stand(w, k, v) end
        stand(w, "sel", nil)
        MM.openMail()
    end))
    waitFor(over(function() return H.up("mail") and H.spec(win(), "row:1") ~= nil end), 4000, C(function(met) need(met, "Mail is up with the made-up letter", H.where()) end))
    after(300, function() end)
    goTo("the letter's row", "row:1")
    tap("A")
    after(200, C(function() need(win().sel ~= nil and H.spec(win(), "mail:read:read") ~= nil, "A on the row opens the letter", H.where()) end))
    goTo("the letter's words", "mail:read:read")
    readPane("a long letter in Mail", "mail:read:read", "258_letter", "the letter ends with Line 120 of 120, whole, the controller's mark around its words")
end, true)

-- ----------------------------------------------------------------------------
-- 260, 73j and 258 with the controller: the Workshop page, its form, the description editor's preview
-- ----------------------------------------------------------------------------
part(function()
    wsUp()
    goTo("the first folder", "frow:1", "left")
    hold("down", function() return win().focusId == "frow:" .. WS or MM.deskAt ~= nil end, 20000)
    after(200, C(function()
        local w = win()
        local b, s = w._folderBox, H.spec(w, "frow:" .. WS)
        if not check(w.focusId == "frow:" .. WS and H.inside(b, s), "punch 260 Down held on the controller goes to the last of 40 folders, and the list follows it",
            H.where() .. ", scrolled " .. math.floor(w.scroll)) then X.over = true end
    end))
    tap("A")
    after(200, C(function()
        if not check(win().sel == WS and win().titleE:getText() == "Made-up mod " .. WS, "punch 260 A on the last folder picks it, its title in the form", "picked " .. tostring(win().sel) .. "; " .. H.where()) then X.over = true end
    end))
    shot("260_pad", "the last folder, Made-up mod 40, whole at the list's foot with the controller's mark on it")
    -- 73j: A on the form's controls
    goTo("a tag on the form", function(w) local s = H.first(w, "tag:"); return s and s.id end)
    after(50, C(function() X.tag = X.id:sub(5); X.had = win().tags[X.tag] == true end))
    tap("A")
    after(150, C(function()
        local now = win().tags[X.tag] == true
        check(now ~= X.had and win().focusId == X.id, "punch 73j A on a tag of the Workshop form turns it on or off, the controller stays on it", X.tag .. ": " .. tostring(X.had) .. ", now " .. tostring(now) .. "; " .. H.where())
    end))
    goTo("who can see it", function(w) local s = H.first(w, "vis:", function(b) return not b.on end); return s and s.id end)
    after(50, C(function() X.vis = win().vis end))
    tap("A")
    after(150, C(function()
        check("vis:" .. tostring(win().vis) == X.id and win().vis ~= X.vis, "punch 73j A on another choice of who can see it takes it", "was " .. tostring(X.vis) .. ", now " .. tostring(win().vis) .. ", pressed " .. X.id)
    end))
    goTo("the title", "f:title")
    tap("A")
    after(400, C(function()
        local w = win()
        check(ZeD.Keyboard.isVisible(), "punch 73j A on the title brings the controller's keyboard, as on every other field of the menu",
            "keyboard " .. tostring(ZeD.Keyboard.isVisible()) .. ", the title has the caret: " .. tostring(w.titleE:isFocused()))
    end))
    shot("73j_title", "after A on the title: a keyboard on the screen to type with, or only a caret in the field")
    after(50, C(function()
        if ZeD.Keyboard.isVisible() then ZeD.Keyboard.hide() end
        win().titleE:unfocus()
    end))
    after(300, function() end)
    -- 258: the form's own end
    hold("down", function() return win().focusId == "ws:open" or MM.deskAt ~= nil or (H.spec(win(), win().focusId) or {}).band end, 20000)
    after(200, C(function()
        local w = win()
        check(w.focusId == "ws:open" and H.inside(w._fv, H.spec(w, "ws:open")) and (w.fscroll or 0) > 0, "punch 258 the Workshop's form: Down held on the controller goes to its last button, in sight",
            H.where() .. ", the form scrolled " .. math.floor(w.fscroll or 0))
    end))
    shot("258_form", "the Workshop's form at its end: Open in Steam under the long made-up complaint, whole, with the controller's mark")
    -- 73j and 258: the description editor
    goTo("Edit description", "desc:edit", "up")
    tap("A")
    waitFor(over(function() return H.up("wsdesc") end), 3000, C(function(met)
        check(met, "punch 73j A on Edit description opens the description editor", H.where())
        need(met, "the description editor is up")
    end))
    after(400, function() end)
    goTo("the description's preview", "wsd:preview:read")
    readPane("the description's preview", "wsd:preview:read", "258_preview", "the preview at the right ends with Part 60 and its line, whole, the controller's mark around it")
    tap("B")
    after(300, C(function()
        check(H.up("workshop") and win().sel == WS and #win().items == WS, "punch 73j B in the editor with nothing changed goes back to the Workshop page as it was", H.where())
        check((S.wrote or 0) == 0, "nothing of the made-up folders was written", S.wrote or 0)
    end))
end, true)

-- ----------------------------------------------------------------------------
-- B7 (punch 353): the fields that grow. The change note and a block of the description, typed in with the controller's
-- keyboard until the box is taller than the room under it: the box has to stay in sight, or the keyboard goes with it
-- ----------------------------------------------------------------------------
part(function()
    wsUp()
    after(60, C(function()
        local t = {}
        for i = 1, 240 do t[i] = "Made-up tag " .. i end        -- (they push the change note past the form's foot at any screen size)
        stand(win(), "_allTags", t)
    end))
    after(300, C(function() win().focusId = "f:note" end))      -- (the form follows the hand: the note stands at its foot)
    after(400, C(function()
        local w = win()
        local s = H.spec(w, "f:note")
        if not need(w.focusId == "f:note" and H.inside(w._fv, s) and w.noteE:getText() == "", "the controller is on the empty change note, in sight", H.where()) then return end
        X.h, X.room = s.h, w._fv.y + w._fv.h - s.y - s.h
    end))
    tap("A")
    after(400, C(function()
        X.typed = win().noteE
        if not check(H.typing(X.typed), "B7 the Workshop form: A on the change note brings the controller's keyboard", "keyboard " .. tostring(ZeD.Keyboard.isVisible()) .. "; " .. H.where()) then X.over = true end
    end))
    enters(7)
    after(60, C(function()
        local w = win()
        local s, n = H.spec(w, "f:note"), H.lines(w.noteE:getText())
        local up = H.typing(w.noteE)
        if not need(not up or (n >= 7 and s.h > X.h + X.room), "the note has grown past the room that was under it", n .. " new lines, the box " .. math.floor(s.h) .. " dots, was " .. math.floor(X.h) .. " with " .. math.floor(X.room) .. " under it") then return end
        check(up and w.noteE:isReallyVisible() and H.inside(w._fv, s), "B7 the Workshop form: the change note grows as it is typed and stays in sight, the keyboard stays up (look at zqa_ow_353_note.png)",
            n .. " new lines, keyboard " .. tostring(ZeD.Keyboard.isVisible()) .. ", the box ends " .. math.floor(w._fv.y + w._fv.h - s.y - s.h) .. " dots above the form's foot")
    end))
    shot("353_note", "the change note, eight lines tall, whole above the form's foot (the keyboard may lie over it), and the controller's keyboard up")
    after(50, function()
        if S.dead then return end
        if ZeD.Keyboard.isVisible() then ZeD.Keyboard.hide() end
        if X.typed then X.typed:setText(""); X.typed:unfocus() end
    end)
end, true)
part(function()
    wsUp()
    after(60, C(function() win():openEditor() end))             -- (its button was pressed with A in the part above)
    waitFor(over(function() return H.up("wsdesc") end), 3000, C(function(met) need(met, "the description editor is up", H.where()) end))
    after(500, C(function()
        local w = win()
        for i = 2, #w.blocks - 1 do             -- (the lowest block that stands whole in the middle column)
            local s = H.spec(w, "card:" .. (i + 1))
            if s and s.y <= w._cv.y + w._cv.h then X.i = i end
        end
        if need(X.i ~= nil, "a block at the foot of the editor's column", #w.blocks .. " blocks") then w.focusId = "card:" .. X.i end
    end))
    after(200, function() end)
    tap("A")
    after(500, C(function()
        local w = win()
        if w.sel == X.i then X.typed, X.words = w.edit, w.edit:getText() end
        if not check(w.sel == X.i and H.typing(w.edit), "B7 the description editor: A on a block picks it and brings the controller's keyboard",
            "block " .. X.i .. ", picked " .. tostring(w.sel) .. ", keyboard " .. tostring(ZeD.Keyboard.isVisible())) then X.over = true; return end
        X.h, X.room = H.block(w, X.i)
    end))
    enters(8)
    after(60, C(function()
        local w = win()
        local h, room = H.block(w, X.i)
        local n, up = H.lines(w.edit:getText()) - H.lines(X.words), H.typing(w.edit)
        if not need(not up or (n >= 8 and h > X.h + X.room), "the block has grown past the room that was under it", n .. " new lines, " .. math.floor(h) .. " dots, was " .. math.floor(X.h) .. " with " .. math.floor(X.room) .. " under it") then return end
        check(up and w.edit:isReallyVisible() and room >= -1, "B7 the description editor: the block grows as it is typed and stays in sight, the keyboard stays up (look at zqa_ow_353_block.png)",
            n .. " new lines, keyboard " .. tostring(ZeD.Keyboard.isVisible()) .. ", the block ends " .. math.floor(room) .. " dots above the column's foot")
    end))
    shot("353_block", "a block of the description with empty lines under its words, whole above the foot of the middle column (the keyboard may lie over it), and the controller's keyboard up")
    after(50, function()
        if S.dead then return end
        if ZeD.Keyboard.isVisible() then ZeD.Keyboard.hide() end
        if X.typed then X.typed:setText(X.words); X.typed:unfocus() end
    end)
    after(200, function()
        if S.dead or MM.view ~= "wsdesc" then return end
        win():finish(false)                     -- (as Cancel: nothing goes back to the form)
        check((S.wrote or 0) == 0, "nothing of the made-up folders was written", S.wrote or 0)
    end)
end, true)

-- ----------------------------------------------------------------------------
-- B7: the Mods window. Find on the list, and the name that New folder and Profiles, New ask for
-- ----------------------------------------------------------------------------
local function newName(what, name)
    after(250, C(function()
        local w = win()
        if not need(w.confirm and w.field:isVisible() and w.field:getText() == "", what .. " asks for a name", H.where()) then return end
        if not check(w.focusId == "field:band" and H.spec(w, "field:band") ~= nil, "B7 " .. what .. ": the controller lands on the empty name, not on the list behind it", H.where()) then
            w:setConfirm(false)                 -- (its A would work a row of the list)
            X.over = true
        end
    end))
    tapDir("left")
    after(60, C(function() X.stay = win().focusId end))
    tapDir("right")
    after(60, C(function() X.right = win().focusId end))
    tapDir("left")
    after(60, C(function()
        if not check(X.stay == "field:band" and X.right == "confirm:no" and win().focusId == "field:band" and win().confirm, "B7 " .. what .. ": Left stays on the name, Right goes to Cancel, Left comes back",
            "Left: " .. tostring(X.stay) .. ", Right: " .. tostring(X.right) .. ", Left: " .. tostring(win().focusId)) then X.over = true; win():setConfirm(false) end
    end))
    tap("A")
    after(400, C(function() check(H.typing(win().field), "B7 " .. what .. ": A on the name brings the controller's keyboard", "keyboard " .. tostring(ZeD.Keyboard.isVisible()) .. "; " .. H.where()) end))
    if name then shot(name, "the Mods window's band asks for a name, its empty field with the controller's mark left of Cancel, and the controller's keyboard under it") end
    after(50, C(function() if ZeD.Keyboard.isVisible() then ZeD.Keyboard.hide() end end))
    after(200, function() end)
    tap("B")
    after(200, C(function() check(MM.view == "mods" and not win().confirm and not win().field:isVisible(), "B7 " .. what .. ": B shuts the question", H.where()) end))
end
local function modsUp()
    after(60, C(function() MM.act.mods() end))
    waitFor(over(function() return H.up("mods") and win().page == "list" and H.spec(win(), "accept") ~= nil and H.spec(win(), "find") ~= nil end), 20000,
        C(function(met) need(met, "the Mods window is up", H.where()) end))
    after(500, function() end)
end
part(function()
    modsUp()
    after(60, C(function() win().focusId = "find" end))
    after(200, function() end)
    tap("A")
    after(400, C(function() check(H.typing(win().find), "B7 Mods: A on Find brings the controller's keyboard", "keyboard " .. tostring(ZeD.Keyboard.isVisible()) .. "; " .. H.where()) end))
    after(50, C(function()
        if ZeD.Keyboard.isVisible() then ZeD.Keyboard.hide() end
        win().find:unfocus()
    end))
    after(200, C(function()
        if not H.spec(win(), "fnew") then X.over = true; note("no New folder on this Mods window (its Simple view): left out"); return end
        win().focusId = "fnew"
    end))
    after(200, function() end)
    tap("A")
    newName("Mods, New folder")
end, true)
part(function()
    modsUp()
    tap("Y")
    waitFor(over(function() return win().page == "profiles" and H.spec(win(), "new") ~= nil end), 3000, C(function(met) need(met, "Y on the Mods list opens Profiles", H.where()) end))
    after(300, function() end)
    tap("Y")
    newName("Mods, Profiles, New", "353_new")
end, true)

-- ----------------------------------------------------------------------------
-- B7: a question in the band keeps the controller. Load game's Delete and Rename, the Notepad's Rename
-- ----------------------------------------------------------------------------
-- Rename is asked and the hand is on Cancel: to the name and no further, its keyboard, and out again with nothing changed
local function renameRound(what)
    local function onName(words)
        after(60, C(function()
            local w = win()
            check(w.confirm == "rename" and w.focusId == "field:rename" and w.sel == X.sel, "B7 " .. what .. ": " .. words, H.where())
            if not need(w.confirm == "rename", what .. " still asks") then return end
            w.focusId, X.sel = "field:rename", w.sel      -- (where the next press starts from, whatever this one did)
        end))
    end
    tapDir("left")
    onName("Left from Cancel comes to the name")
    tapDir("left")
    onName("Left on the name stays there, not on what is behind the question")
    tap("A")
    after(400, C(function() check(H.typing(win().renameEntry), "B7 " .. what .. ": A on the name brings the controller's keyboard", "keyboard " .. tostring(ZeD.Keyboard.isVisible()) .. "; " .. H.where()) end))
    after(50, C(function() if ZeD.Keyboard.isVisible() then ZeD.Keyboard.hide() end end))
    after(200, function() end)
    tap("B")
    after(200, C(function()
        check(MM.view == X.view and not win().confirm and win().sel == X.sel and (X.ran or 0) == 0, "B7 " .. what .. ": B shuts the question, nothing was played or deleted", H.where() .. ", ran " .. (X.ran or 0))
    end))
end
part(function()
    after(60, C(function() MM.showView("load") end))
    waitFor(over(function() return H.up("load") and #(win().saves or {}) > 0 and win():selected() ~= nil and H.spec(win(), "more") ~= nil end), 8000, C(function(met)
        if not met and H.up("load") and #(win().saves or {}) == 0 then X.over = true; note("SKIPPED B7 on Load game: the test folder has no save"); return end
        if not need(met, "Load game is up with a save picked", H.where()) then return end
        local w = win()
        for _, k in ipairs({ "play", "delete", "rename" }) do stand(w, k, function() X.ran = (X.ran or 0) + 1 end) end      -- (no press here may come to them)
    end))
    after(800, C(function() X.sel, X.view = win().sel, "load" end))      -- (the game's list can come in once more)
    tap("X")
    after(200, C(function() need(win().confirm == "delete" and win().focusId == "confirm:no", "X on Load game asks before it deletes, the hand on Cancel", H.where()) end))
    tapDir("left")
    after(60, C(function()
        check(win().confirm == "delete" and win().focusId == "confirm:no" and win().sel == X.sel, "B7 Load game, Delete's question: Left on Cancel stays there, not on the save behind it", H.where())
    end))
    tap("A")
    after(300, C(function()
        check(MM.view == "load" and not win().confirm and (X.ran or 0) == 0, "B7 Load game, Delete's question: A there is Cancel, no save is played or deleted", H.where() .. ", ran " .. (X.ran or 0))
        if win().confirm then win():setConfirm(false) end
        X.ran, X.sel = nil, win().sel
    end))
    after(200, function() end)
    tap("Y")
    waitFor(over(function() return MM.ctx.open == "more" end), 2000, C(function(met) need(met, "Y on Load game opens More", H.where()) end))
    after(200, function() end)
    tap("A")                                    -- (its first line is Rename)
    after(300, C(function()
        local w = win()
        if need(w.confirm == "rename" and w.renameEntry:isVisible(), "More, Rename asks for the name", H.where()) then w.focusId = "confirm:no" end
    end))
    renameRound("Load game, Rename")
end, true)
part(function()
    after(60, C(function()
        if not (MM.openNotepad and MM.root.notepadWin) then X.over = true; note("no Notepad on this menu: left out"); return end
        MM.openNotepad()
    end))
    waitFor(over(function() return H.up("notepad") and H.spec(win(), "rename") ~= nil end), 4000, C(function(met) need(met, "the Notepad is up", H.where()) end))
    after(400, C(function() X.view, X.name = "notepad", win().doc.name end))
    goTo("Rename", "rename")
    tap("A")
    after(400, C(function()
        local w = win()
        if not need(w.confirm == "rename", "Rename asks for the name", H.where()) then return end
        check(H.typing(w.renameEntry), "B7 the Notepad: Rename brings the controller's keyboard on the name", "keyboard " .. tostring(ZeD.Keyboard.isVisible()) .. "; " .. H.where())
        if ZeD.Keyboard.isVisible() then ZeD.Keyboard.hide() end
        w.focusId = "confirm:no"
    end))
    after(200, function() end)
    renameRound("the Notepad, Rename")
    after(60, C(function() if win().doc.name ~= X.name then check(false, "put back: the page's name", tostring(win().doc.name)) end end))
end, true)

-- ----------------------------------------------------------------------------
-- 261: B at "Keep these display settings?"
-- ----------------------------------------------------------------------------
part(function()
    after(60, C(function()
        if not G.ready then X.over = true; return end
        MM.openOptions()
    end))
    waitFor(over(function() return H.up("options") end), 6000, C(function(met)
        if not need(met and not win().confirm and not win():anyChanged(), "Options is up with nothing changed", H.where()) then return end
        for _, g in ipairs(H.opts().gameOptions.options) do
            if g.name == "vsync" then g.control:setSelected(1, not S.vs); X.set = true end
        end
        H.opts().gameOptions.changed = true
        need(X.set, "vertical sync is on the game's options screen")
    end))
    after(300, function() end)
    tap("Y")                                -- (Apply)
    waitFor(over(function() return win().confirm == "monitor" end), 4000, C(function(met)
        need(met and H.vsync() ~= S.vs, "Y applies the change and the question about the display comes up", H.where() .. ", vertical sync " .. tostring(H.vsync()) .. ", was " .. tostring(S.vs))
    end))
    shot("261_question", "Options asks about the display settings in its band, the seconds running, the controller's mark on the answer that takes the old settings back")
    after(50, C(function() X.left = math.floor(((win()._monitorUntil or 0) - MM.now()) / 1000); G.asks = {} end))
    tap("B")
    after(400, C(function()
        local w, a = win(), G.asks[1]
        check(MM.view == "options" and w:isVisible() and not w.confirm and H.vsync() == S.vs and X.left >= 5,
            "punch 261 B at the question about the display answers No: the old setting is back at once, Options stays",
            H.where() .. ", vertical sync " .. tostring(H.vsync()) .. ", was " .. tostring(S.vs) .. ", " .. X.left .. " seconds were left")
        check(#G.asks == 1 and a.why == "optionsChangedApplied", "punch 261 the game's own No is the one that ran: it asks for its reload once", #G.asks .. " asked" .. (a and (": " .. a.why) or ""))
    end))
end, true)

-- ----------------------------------------------------------------------------
-- Everything as it was (also when the time ran out)
-- ----------------------------------------------------------------------------
S.tail = #S.stages + 1
after(60, function()
    X = {}
    if not S.dead then
        H.clean()
        if S.nag then getCore():setModsPopupDone(false) end
        getCore():saveOptions()
    end
    local z = MM._life and MM._life.zap
    if z and S.zap then z.nextAt = S.zap end
end)
after(500, function()
    if S.dead then return end
    if G.ready then pcall(G.take) end
    check(H.vsync() == S.vs and MM.view == "main" and #S.stands == 0 and #G.asks == 0 and not (MM.root.optsWin and MM.root.optsWin.confirm),
        "put back: vertical sync, the made-up things and the main window, and no reload is asked for", H.where() .. ", asked " .. #G.asks)
    note("Lua errors while it ran: " .. (getLuaDebuggerErrorCount() - S.errs) .. " lines in the game's list; " .. math.floor((getTimestampMs() - S.start) / 1000) .. " s")
end)

-- ----------------------------------------------------------------------------
-- 315 (S91), last, as the reload ends this script: new server settings with a second mod, Next with the controller
-- ----------------------------------------------------------------------------
local function srv() return MM.root and MM.root.srvWin end
local function choose() return ServerSettingsScreen.instance.pageEdit.chooseModsWindow end
part(function()
    after(60, C(function()
        if S.late then X.over = true; return end
        if not getModInfoByID(SECOND) then
            X.over = true
            note("SKIPPED 315 (S91): the second mod is not here (ow_many_mods.ps1 -Second, and its list as -ModFolders with -ModsOff)")
            return
        end
        MM.showView("host")
    end))
    waitFor(over(function() return H.up("host") end), 5000, C(function(met) need(met, "the Host screen is up", H.where()) end))
    after(1200, C(function() MM.root.hostWin:editSettings() end))
    waitFor(over(function() return H.up("srvset") and srv():mode() == "list" end), 6000, C(function(met) need(met, "the server settings are up", H.where()) end))
    after(500, function() end)
    goTo("New", "new")
    tap("A")
    waitFor(over(function() return srv():mode() == "new" and H.spec(srv(), "next") ~= nil end), 4000, C(function(met)
        if need(met, "New asks for a name", tostring(srv():mode())) then srv().nameEntry:setText(SERVER) end
    end))
    after(500, function() end)
    goTo("Next under the name", "next")
    tap("A")
    waitFor(over(function() return srv():mode() == "mods" and H.spec(srv(), "next") ~= nil end), 6000, C(function(met)
        if not need(met, "Next brings Choose Mods", tostring(srv():mode())) then return end
        choose().settings:getServerOptions():getOptionByName("Mods"):setValue(SECOND)     -- (picked: as the settings hold it, the list shown again)
        choose():aboutToShow()
    end))
    after(500, C(function()
        local it = choose().listbox.items[1]
        need(#choose().listbox.items == 1 and it.item.modID == SECOND, "the second mod is on the list of mods", #choose().listbox.items .. " listed")
    end))
    shot("315_before", "Choose Mods with one mod, A second mod for the check, before Next")
    goTo("Next", "next")
    after(100, C(function()
        local f = getFileWriter(FLAG, true, false)
        for _, l in ipairs({ "go", S.pass, S.fail, SERVER }) do f:write(tostring(l) .. "\n") end
        f:close()
        G.ready = false                     -- (this reload is wanted)
        S.gone = true
        note("Next now: the game loads its Lua again, and the second mod goes on from there")
    end))
    tap("A")
    waitFor(function() return not S.gone end, 60000, C(function()
        local f = getFileWriter(FLAG, true, false)
        f:write("\n")
        f:close()
        check(false, "set-up: Next with a second mod picked makes the game load its Lua again", H.where() .. ", mode " .. tostring(srv() and srv():mode()))
    end))
end, true)
after(60, function()
    P.off()
    say("VERDICT " .. (S.fail > 0 and ("FAIL " .. S.fail) or ("PASS " .. S.pass)))
    say("DONE")
end)

-- ----------------------------------------------------------------------------
-- What runs the stages: the request is looked for first and again after the stage, so none lives to the frame's end
-- ----------------------------------------------------------------------------
local tick
tick = function()
    S.frames = S.frames + 1
    if G.ready then
        local ok, e = pcall(G.take)
        if not ok then pcall(G.drop); G.ready = false; check(false, "set-up: the request for a reload is read on every frame", e) end
    end
    local s = S.stages[S.si]
    if not s then Events.OnFETick.Remove(tick); return end
    local now = getTimestampMs()
    if S.si < S.tail and now - S.start > S.maxMs then
        P.up()
        check(false, "set-up: out of time at stage " .. S.si .. " of " .. #S.stages .. ", on to the put-back", H.where())
        S.si, S.t0, S.late = S.tail, nil, true
        return
    end
    if not S.t0 then S.t0, S.n = now, 0 end
    S.n = S.n + 1
    local go, met = false, false
    if s.cond then
        if S.n >= 2 then
            local ok, r = pcall(s.cond)
            if ok then met = r and true or false
            elseif not s.said then s.said = true; check(false, "stage " .. S.si .. " waits without an error", r) end
        end
        go = met or now - S.t0 >= s.ms
    else
        go = now - S.t0 >= s.ms and S.n >= 3
    end
    if not go then return end
    S.si, S.t0 = S.si + 1, nil
    local ok, e = pcall(s.fn, met)
    if not ok then X.over = true; P.up(); check(false, "stage " .. (S.si - 1) .. " ran without an error", e) end
    if G.ready then pcall(G.take) end
end
Events.OnFETick.Add(tick)
say("start (" .. #S.stages .. " stages)")
