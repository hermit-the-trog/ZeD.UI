-- ZeDUI/tools/qa/ow_menu_many.lua  (Dec 23 2026, QA; tag ow_many): MAIN MENU ONLY, with about 1,500 made-up mods on
-- (ow_many_mods.ps1). Punch 37, 41 and 72c (the Mods page and the Load order page with that many, the real drag and the real
-- keys) and 259 (the separator pane scrolled to its last button, by the wheel and by the controller). Both builds, once.
-- How to start it: ow_menu_many.txt. key_post.ps1 has to run beside the game.
--
-- WHAT IT DOES
--   The mods named zqa_f<folder>_m<number> are sorted into 30 folders by that number (folder 00: in none). The folders
--   are kept in a file of this script's own (ZeDQA_ow_folders.cfg in the game's Lua folder), emptied at the end.
--   Frames: the time of every frame on the main window, on the Mods page (at rest, under the wheel) and on the Load order
--   page (flat, with separators, under the wheel), never across a picture. The numbers stand in the lines; a line fails only
--   when a page is slow for a player: at rest under 45 frames a second, under the wheel below 30 (or, on a PC whose main window
--   alone is slow, under three quarters and six tenths of that).
--   Real messages: every click, the wheel, the keys and the drag are posted to the game's window by key_post.ps1.
--   The controller is a stand-in for controller 0 (as in fx_pad.lua; at the main menu it belongs to no player).
-- PUTS BACK: the mods that are on, the folders file, the Load order page left with nothing kept. Accept, Done and Return are
-- never pressed.
local TAG = "ow_many"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local MM = ZeD and ZeD.MainMenu
local F = ZeD and ZeD.ModFolders
if getPlayer() ~= nil or not (MM and MM.showView and MM.leaveRun and MM.openMods and F and F.load and F.writeLines and ZeD_MMMods and ZeD_MMMods.folderView
    and ZeD_MMMods.sepSelect and MainScreen and MainScreen.instance and JoypadState and JoypadButton) then
    say("FAIL set-up: the main menu with ZeD-GUI on"); say("VERDICT FAIL 1"); say("DONE")
    return
end
local S = { pass = 0, fail = 0, frames = 0, stages = {}, si = 1, maxMs = 560000, start = getTimestampMs(), n = 0 }
local X = {}                  -- the part that runs: X.over says it is left out from here on
local H, M = {}, {}
local P = { held = {}, dirs = {}, ax = {}, index = {}, n = 0 }
local FILE = "ZeDQA_ow_folders.cfg"
local TOPICS = { "Vehicles", "Weapons", "Clothes", "Maps", "Farming", "Cooking", "Fishing", "Medical", "Building", "Furniture",
    "Radio", "Zombies", "Animals", "Traits", "Skills", "Books", "Music", "Weather", "Storage", "Tools",
    "Armor", "Backpacks", "Lighting", "Sounds", "Textures", "Hair", "Food", "Electrical", "Translations", "Libraries" }
local KEY = { esc = 1, space = 57, f2 = 60, f10 = 68, shift = 42, pgup = 201, pgdn = 209, del = 211, menu = 221 }

local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. (detail ~= nil and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function note(s) say("NOTE " .. tostring(s)) end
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
local function shot(name, look)
    after(600, C(function()
        getCore():TakeFullScreenshot("zqa_ow_" .. name .. ".png")
        note("picture zqa_ow_" .. name .. ": " .. look)
    end))
    after(2000, function() end)
end

-- ----------------------------------------------------------------------------
-- The time of every frame, counted by its milliseconds
-- ----------------------------------------------------------------------------
function M.begin() M.h, M.n, M.sum, M.max, M.last = {}, 0, 0, 0, nil end
function M.frame(t)
    if not M.h then return end
    if M.last then
        local d = t - M.last
        M.h[d] = (M.h[d] or 0) + 1
        M.n, M.sum = M.n + 1, M.sum + d
        if d > M.max then M.max = d end
    end
    M.last = t
end
function M.finish()
    local h, n, sum, max = M.h or {}, M.n or 0, M.sum or 0, M.max or 0
    M.h = nil
    local r = { n = n, max = max, avg = (n > 0) and sum / n or 9999, slow = 0 }
    local seen = 0
    for d = 0, max do
        seen = seen + (h[d] or 0)
        if not r.mid and seen * 2 >= n then r.mid = d end
        if not r.p99 and seen * 100 >= n * 99 then r.p99 = d end
        if d >= 50 then r.slow = r.slow + (h[d] or 0) end
    end
    r.fps = 1000 / math.max(0.01, r.avg)
    r.text = string.format("%.1f", r.fps) .. " frames a second, a frame " .. string.format("%.1f", r.avg) .. " ms on average, " .. tostring(r.mid) .. " in the middle, "
        .. "one in a hundred " .. tostring(r.p99) .. " or more, the longest " .. max .. "; " .. r.slow .. " of " .. n .. " frames took 50 ms or more"
    return r
end
-- measure(ms, each, fn): fn(what was measured); each runs on every frame meanwhile
local function measure(ms, each, fn)
    local t0
    after(500, C(function() M.begin(); t0 = getTimestampMs() end))
    waitFor(over(function()
        if each then each() end
        return getTimestampMs() - t0 >= ms
    end), ms + 5000, C(function() fn(M.finish()) end))
end

-- ----------------------------------------------------------------------------
-- The pointer, its buttons and the keys: real messages, posted by key_post.ps1
-- ----------------------------------------------------------------------------
local function mouse(line) S.mouse = true; print("ZEDQA MOUSE " .. line) end
local function key(n) print("ZEDQA KEY " .. n) end
local function near(at) return math.abs(getMouseX() - at.x) < 6 and math.abs(getMouseY() - at.y) < 6 end
local function park(where)                    -- where(): a place in the game's pixels
    local at = {}
    after(60, C(function() local p = where(); at.x, at.y = math.floor(p.x), math.floor(p.y); mouse("MOVE " .. at.x .. " " .. at.y) end))
    waitFor(over(function() return near(at) end), 6000, C(function(met)
        need(met, "the posted pointer is where it was sent (key_post.ps1 has to run beside the game)", getMouseX() .. ", " .. getMouseY() .. ", wanted " .. tostring(at.x) .. ", " .. tostring(at.y))
    end))
    after(150, function() end)
    return at
end
-- a real click there; then done() is waited for
local function click(where, done, most, fn)
    local at = park(where)
    after(30, C(function() X.sent = getTimestampMs(); S.held = at; mouse("DOWN L " .. at.x .. " " .. at.y) end))
    after(250, function() if S.held == at then S.held = nil; mouse("UP L " .. at.x .. " " .. at.y) end end)
    waitFor(over(done), most, C(fn))
end
local function wheel(at, notches)
    local last = 0
    return function()
        local t = getTimestampMs()
        if t - last < 250 then return end
        last = t
        mouse("WHEEL " .. notches .. " " .. at.x .. " " .. at.y)
    end
end

-- ----------------------------------------------------------------------------
-- The stand-in controller (fx_pad.lua's, for the main menu: nobody's yet, the first A takes the menu)
-- ----------------------------------------------------------------------------
do
    local names = { A = Joypad.AButton, B = Joypad.BButton, RB = Joypad.RBumper }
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
    if not (c and jd) or c.joypad or P.index.A == nil or P.index.RB == nil then return false end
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
local function tap(name)
    after(80, C(function()
        P.held[P.index[name]] = true
        if name == "A" and P.c.joypad == nil then onJoypadActivate(0) end
    end))
    after(110, function() P.up() end)
    after(170, function() end)
end

-- ----------------------------------------------------------------------------
-- The page
-- ----------------------------------------------------------------------------
function H.w() return MM.root.modsWin end
function H.spec(id) for _, s in ipairs(H.w()._specs or {}) do if s.id == id then return s end end return nil end
function H.at(id)                                 -- the middle of one of the window's controls, in the game's pixels
    return function()
        local w, s = H.w(), H.spec(id)
        if not s then need(false, "the control " .. id .. " is on the page"); return { x = 0, y = 0 } end
        return { x = w:getAbsoluteX() + s.x + s.w / 2, y = w:getAbsoluteY() + s.y + s.h / 2 }
    end
end
function H.rowAt(e) local w = H.w(); return { x = w:getAbsoluteX() + w._list.x + w._list.w / 2, y = w:getAbsoluteY() + w._list.y + e.y - w.scroll + e.h / 2 } end
function H.listAt() local w = H.w(); return { x = w:getAbsoluteX() + w._list.x + w._list.w / 2, y = w:getAbsoluteY() + w._list.y + w._list.h / 2 } end
function H.paneAt() local w, b = H.w(), H.w()._oDetBox; return { x = w:getAbsoluteX() + b.x + b.w / 2, y = w:getAbsoluteY() + b.y + b.h / 2 } end
function H.ent(sid) local v = H.w():folderView(); return v.ents[v.at[sid] or 0] end
function H.seen(e) local w = H.w(); return e ~= nil and e.y - w.scroll >= -1 and e.y + e.h - w.scroll <= w._list.h + 1 end
function H.where()
    local w = H.w()
    return "view " .. tostring(MM.view) .. ", page " .. tostring(w.page) .. ", on " .. tostring(w.focusId) .. ", question " .. tostring(w.confirm) .. ", menu " .. tostring(MM.ctx.open)
        .. ", scrolled " .. math.floor(w.scroll or 0)
end
function H.model() return ModSelector.instance.model end
function H.active()                               -- how many mods are on now
    local n = 0
    for _, d in pairs(H.model().mods) do if d.isActive then n = n + 1 end end
    return n
end
function H.clean()
    P.up()
    M.h = nil
    print("ZEDQA KEYUP " .. KEY.shift)
    MM.ctx.open = nil
    local w = H.w()
    w._drag = nil                                 -- (a drag that failed half way: dropped, then the button let go)
    if S.held then mouse("UP L " .. S.held.x .. " " .. S.held.y); S.held = nil end
    if w.confirm then w:setConfirm(false) end
end
local function part(fn)
    after(60, function()
        X = { over = S.dead and true or false }
        if not S.dead then H.clean() end
    end)
    after(300, function() end)
    fn()
end

-- ----------------------------------------------------------------------------
-- The desk up; the mods counted; their folders in a file of this script's own
-- ----------------------------------------------------------------------------
local function deskUp()
    local m = MainScreen.instance
    return m ~= nil and MM.root ~= nil and MM.isUp(m) and not MM.waking and not MM.poweringOn() and not MM.powerOff and (m.delay or 0) <= 0
        and MM.root:isVisible() and not (ZeD.Safe and ZeD.Safe.on and ZeD.Safe.on())
end
waitFor(deskUp, 60000)
after(1500, function() end)
waitFor(deskUp, 60000, function(met)
    S.errs = getLuaDebuggerErrorCount()
    local ids = {}
    local on = getActivatedMods()
    for i = 0, on:size() - 1 do
        local id = tostring(on:get(i))
        local f = id:match("^zqa_f(%d+)_m%d+$")
        if f then ids[#ids + 1] = { id = id, f = tonumber(f) } end
    end
    S.n = #ids
    if not (met and ModSelector and ModSelector.instance and H.w()) or S.n < 100 then
        S.dead = true
        check(false, "set-up: the main menu's desk is up with the made-up mods on (ow_many_mods.ps1, its list as -ModFolders)", "view " .. tostring(MM.view) .. ", " .. S.n .. " of them on")
        return
    end
    note(S.n .. " made-up mods are on, " .. on:size() .. " mods in all")
    local z = MM._life and MM._life.zap
    if z then S.zap, z.t0, z.nextAt = z.nextAt or 0, nil, 1e15 end
    local t, max = { "version=2" }, 0
    for _, m in ipairs(ids) do if m.f > max then max = m.f end end
    t[2] = "next=" .. (max + 1)
    for i = 1, max do t[#t + 1] = "folder=" .. i .. "|1|" .. F.encode(TOPICS[i] or ("Folder " .. i)) end
    for _, m in ipairs(ids) do if m.f > 0 then t[#t + 1] = "member=" .. F.encode(m.id) .. "|" .. m.f end end
    S.folders = max
    S.file = F.FILE
    F.FILE = FILE
    local ok = F.writeLines(t, FILE)
    F.load()
    if not (ok and #F.folders() == max and max >= 3) then
        S.dead = true
        check(false, "set-up: the folders are made", #F.folders() .. " folders")
        F.FILE = S.file
        F.load()
    end
end)

-- ----------------------------------------------------------------------------
-- The main window first: what this PC does here without a list
-- ----------------------------------------------------------------------------
part(function()
    after(60, C(function() if MM.view ~= "main" then MM.leaveRun(function() MM.showView("main") end) end end))
    after(1500, function() end)
    measure(4000, nil, function(r)
        S.base = r.fps
        note("the main window alone: " .. r.text)
    end)
end)
function H.rest() return math.min(45, (S.base or 60) * 0.75) end
function H.turning() return math.min(30, (S.base or 60) * 0.6) end

-- ----------------------------------------------------------------------------
-- 37 and 72c: the Mods page, every folder open
-- ----------------------------------------------------------------------------
local function modsUp()
    after(60, C(function()
        if MM.view == "mods" then return end
        if ZeD.Settings.modsSimple and H.w():simple() then S.simple = rawget(ZeD.Settings, "modsSimple"); ZeD.Settings.modsSimple = function() return false end end
        X.t0 = getTimestampMs()
        MM.openMods()
        X.t1 = getTimestampMs()
    end))
    waitFor(over(function() local w = H.w(); return MM.view == "mods" and w:isVisible() and w._list ~= nil and w.page == "list" end), 30000, C(function(met)
        if not need(met, "the Mods page is up", H.where()) then return end
        local w = H.w()
        if X.t0 then note("the Mods page came up " .. (getTimestampMs() - X.t0) .. " ms after it was asked for, " .. (X.t1 - X.t0) .. " of them in one go") end
        w.filter, w.hideInc = "all", false
        w.find:setText("")
        w.scroll = 0
        w:dirty()
        S.on = S.on or H.active()
    end))
    after(1500, C(function()
        local w = H.w()
        need(not w.confirm and w:foldersOn() and #w:folderView().ents >= S.n * 0.9, "the list is grouped, every folder open", #w:folderView().ents .. " rows; " .. H.where())
    end))
end
part(function()
    modsUp()
    local at = park(H.listAt)
    after(1000, function() end)
    measure(5000, nil, function(r)
        check(r.fps >= H.rest(), "punch 37/72c the Mods page with " .. S.n .. " mods in " .. S.folders .. " open folders, at rest", r.text)
    end)
    shot("many_mods", "the Mods page, its folders open with their counts, the first mods under Vehicles with their pictures")
    local s0
    after(300, C(function() s0 = H.w().scroll end))
    measure(8000, wheel(at, -3), function(r)
        local w = H.w()
        check(r.fps >= H.turning() and w.scroll > s0 + w._list.h, "punch 37/72c the Mods page with that many under the turning wheel: it scrolls, and keeps up",
            r.text .. "; scrolled " .. math.floor(w.scroll - s0) .. " of " .. math.floor(w:folderView().total) .. " dots")
    end)
    shot("many_mods_down", "the Mods page well down its list: whole rows, pictures drawn, the folder headings in their places")
end)

-- ----------------------------------------------------------------------------
-- 72c: the real keys on the grouped list
-- ----------------------------------------------------------------------------
local function pressKey(what, n, done, want)
    after(60, C(function() X.k0 = getTimestampMs(); key(n) end))
    waitFor(over(done), 5000, C(function(met) check(met, "punch 72c " .. what, want and want() or H.where()) end))
    after(350, function() end)
end
local realShift = isShiftKeyDown
local function shiftF10(what, done)
    after(60, C(function() isShiftKeyDown = function() return true end; key(KEY.f10) end))
    waitFor(over(done), 5000, function(met)
        isShiftKeyDown = realShift
        C(function() check(met, "punch 72c " .. what .. " (Shift stood in for)", H.where()) end)()
    end)
    after(350, function() end)
end
local function escape(done)
    for _ = 1, 2 do                               -- (the first can leave the question's field, the second the question)
        after(60, C(function() if not done() then key(KEY.esc) end end))
        waitFor(over(done), 1500)
        after(200, function() end)
    end
end
local function noMenu() return MM.ctx.open == nil end
local function noAsk() return not H.w().confirm end
part(function()
    modsUp()
    after(300, C(function() H.w().scroll = 0 end))
    after(300, function() end)
    click(function() return H.rowAt(H.ent("frow:1")) end, function() return H.w().fsel == 1 and H.w().focusId == "frow:1" end, 4000, function(met)
        need(met, "a click picks the first folder", H.where())
    end)
    after(700, function() end)
    pressKey("Page Down goes to the next folder, past all the mods between, and brings it into sight", KEY.pgdn, function() return H.w().focusId == "frow:2" and H.seen(H.ent("frow:2")) end)
    pressKey("Page Down again, the third folder", KEY.pgdn, function() return H.w().focusId == "frow:3" and H.seen(H.ent("frow:3")) end)
    pressKey("Page Up goes back to the second folder", KEY.pgup, function() return H.w().focusId == "frow:2" and H.seen(H.ent("frow:2")) end)
    -- its menu by Shift+F10. A posted Shift can not be held, so the game's answer for Shift is stood in for while F10 is on its way.
    -- (The menu key is not pressed: the game's own table of keys, KeyCodes.toLwjglKey, ends one short of it and passes no number for it.)
    shiftF10("Shift+F10 on a folder opens its menu", function() return MM.ctx.open == "folderRow" end)
    shot("many_menu", "the folder Weapons with its menu open beside its row")
    escape(noMenu)
    after(60, C(function() check(noMenu() and H.w().focusId == "frow:2" and MM.view == "mods", "punch 72c Escape closes that menu, the folder stays picked", H.where()) end))
    -- Space: all its mods off, all on again
    local function onIn() return H.w():folderView().on[2] or 0 end
    after(60, C(function() X.all = H.w():folderView().tot[2]; need(X.all > 10 and onIn() == X.all, "every mod of the second folder is on", onIn() .. " of " .. tostring(X.all)) end))
    pressKey("Space on a folder turns all its mods off", KEY.space, function() return onIn() == 0 end, function() return onIn() .. " of " .. X.all .. " on, " .. (getTimestampMs() - X.k0) .. " ms after the key was sent; " .. H.where() end)
    pressKey("Space again turns them all on", KEY.space, function() return onIn() == X.all end, function() return onIn() .. " of " .. X.all .. " on, " .. (getTimestampMs() - X.k0) .. " ms after the key was sent; " .. H.where() end)
    pressKey("F2 on a folder asks for its new name, the old one in the field", KEY.f2, function() return H.w().confirm == "frename" and H.w().field:getText() == TOPICS[2] end,
        function() return "'" .. tostring(H.w().field and H.w().field:getText()) .. "'; " .. H.where() end)
    escape(noAsk)
    after(60, C(function() check(noAsk() and F.byId(2).name == TOPICS[2], "punch 72c Escape leaves the name as it was", F.byId(2).name .. "; " .. H.where()) end))
    pressKey("Delete on a folder asks before it goes", KEY.del, function() return H.w().confirm == "fdelete" end)
    shot("many_delete", "the band at the foot asks about deleting the folder Weapons, with Cancel and Delete")
    escape(noAsk)
    after(60, C(function() check(noAsk() and F.byId(2) ~= nil and #F.folders() == S.folders, "punch 72c Escape keeps the folder", #F.folders() .. " folders; " .. H.where()) end))
    -- a mod's row
    after(300, function() end)
    click(function()
        local v = H.w():folderView()
        X.row = v.ents[(v.at["frow:2"] or 0) + 2]
        return H.rowAt(X.row)
    end, function() return H.w().sel == X.row.d.modId end, 4000, function(met) need(met, "a click picks a mod in that folder", tostring(H.w().sel) .. "; " .. H.where()) end)
    after(700, function() end)
    shiftF10("Shift+F10 on a mod opens its Move to folder menu", function() return MM.ctx.open == "modFolder" end)
    escape(noMenu)
    pressKey("Page Down from a mod goes to the next folder", KEY.pgdn, function() return H.w().focusId == "frow:3" and H.seen(H.ent("frow:3")) end)
    after(60, C(function() check(not H.w():changed(), "nothing is changed after the keys", H.active() .. " mods on, " .. tostring(S.on) .. " before") end))
end)

-- ----------------------------------------------------------------------------
-- 41: the Load order page with that many on, flat and with separators
-- ----------------------------------------------------------------------------
part(function()
    modsUp()
    after(60, C(function() if H.w():changed() then H.w():revert() end end))
    after(300, function() end)
    click(H.at("order"), function() local w = H.w(); return w.page == "order" and w._oView ~= nil and w._oDetBox ~= nil end, 30000, function(met)
        if need(met, "the Load order button opens the page", H.where()) then S.order = true; note("the Load order page is up with " .. #H.w().order .. " mods, " .. (getTimestampMs() - X.sent) .. " ms after the click was sent") end
    end)
    after(800, function() end)
    local at = park(H.listAt)
    measure(5000, nil, function(r) check(r.fps >= H.rest(), "punch 41 the Load order page with " .. #H.w().order .. " mods on, no separators, at rest", r.text) end)
    after(60, C(function() need(not H.w():sepsOn(), "no separators are there before this script makes them") end))
    click(H.at("sfolders"), function() return H.w():sepsOn() end, 30000, function(met)
        if need(met and #H.w().oLo.seps >= S.folders, "Start separators from folders makes one for each folder", met and #H.w().oLo.seps or "none") then S.seps = true; note("they are there " .. (getTimestampMs() - X.sent) .. " ms after the click was sent") end
    end)
    after(1000, C(function() H.w().scroll = 0 end))
    park(H.listAt)
    measure(5000, nil, function(r) check(r.fps >= H.rest(), "punch 41 the Load order page with that many under " .. #H.w().oLo.seps .. " separators, at rest", r.text) end)
    shot("many_order", "the Load order page: the separators named as the folders, their mods numbered under them, no red rows")
    local s0
    after(300, C(function() s0 = H.w().scroll end))
    measure(8000, wheel(at, -3), function(r)
        local w = H.w()
        check(r.fps >= H.turning() and w.scroll > s0 + w._list.h, "punch 41 the Load order page with that many under the turning wheel: it scrolls, and keeps up",
            r.text .. "; scrolled " .. math.floor(w.scroll - s0) .. " of " .. math.floor(w:orderView().total) .. " dots")
    end)
end)

-- ----------------------------------------------------------------------------
-- 41: a mod dragged across a separator with the real mouse, down and back up
-- ----------------------------------------------------------------------------
-- free: a mod that needs no other (a drag of one that does can be held at the mod it needs)
local function free(id) local i = getModInfoByID(id); local r = i and i:getRequire(); return r == nil or r:size() == 0 end
local function drag(what, name, pick)
    local a, b = {}, {}
    after(300, C(function()
        local w = H.w()
        local sp = w.oLo.seps[math.floor(#w.oLo.seps / 2)]
        X.sep = X.sep or sp.uid
        w:sepSelect(X.sep, true)
    end))
    after(500, C(function()
        local w = H.w()
        local v = w:orderView()
        local k = v.at["osep:" .. X.sep]
        if not need(k ~= nil and H.seen(v.ents[k]), "the separator is in the middle of the list", H.where()) then return end
        local from, to = pick(v, k)
        if not need(from and to and from.k == "row" and to.k == "row" and H.seen(from) and H.seen(to), "a mod on each side of the separator is in sight", H.where()) then return end
        X.id, X.i, X.j, X.was, X.goal = from.id, from.i, to.i, w.oSec[from.id] or 0, w.oSec[to.id] or 0
        X.dragged = X.dragged or X.id
        for t, e in pairs({ [a] = from, [b] = to }) do local p = H.rowAt(e); t.x, t.y = math.floor(p.x), math.floor(p.y) end
        need(X.was ~= X.goal, "the two rows are under different separators", tostring(X.was) .. ", " .. tostring(X.goal))
    end))
    park(function() return a end)
    after(30, C(function() S.held = a; mouse("DOWN L " .. a.x .. " " .. a.y) end))
    waitFor(over(function() return H.w()._drag ~= nil and H.w()._drag.from == X.i end), 4000, C(function(met) need(met, "the press takes hold of the row", H.where()) end))
    for step = 1, 6 do
        after(60, C(function() mouse("MOVE " .. a.x .. " " .. math.floor(a.y + (b.y - a.y) * step / 6)) end))
    end
    waitFor(over(function()
        local w = H.w()
        if not (w._drag and w._drag.on) then return false end
        local e = w:orderDropAt(w._drag.my)
        return e ~= nil and e.i == X.j
    end), 6000, C(function(met) need(met, "the held row is over the row across the separator", H.where()) end))
    shot(name, "a mod held by the mouse across a separator in the Load order list: the line where it lands is drawn on the far side of the separator")
    after(60, C(function() S.held = nil; mouse("UP L " .. a.x .. " " .. b.y) end))
    waitFor(over(function() return H.w()._drag == nil end), 5000)
    after(400, C(function()
        local w = H.w()
        local at
        for i, id in ipairs(w.order) do if id == X.id then at = i end end
        check(w._drag == nil and at == X.j and (w.oSec[X.id] or 0) == X.goal, what,
            X.id .. " from place " .. X.i .. " to " .. tostring(at) .. ", let go on place " .. X.j .. "; its separator was " .. tostring(X.was) .. ", now " .. tostring(w.oSec[X.id]) .. ", wanted " .. tostring(X.goal))
    end))
end
part(function()
    after(60, C(function() need(S.seps and H.w().page == "order", "the Load order page with its separators is up", H.where()) end))
    drag("punch 41 a real drag of a mod down across a separator puts it under that one", "many_drag", function(v, k)
        local from = nil
        for i = k - 1, math.max(1, k - 3), -1 do
            local e = v.ents[i]
            if not from and e.k == "row" and free(e.id) then from = e end
        end
        return from, v.ents[k + 3]
    end)
    drag("punch 41 and dragged back up across it, it is under the one above again", "many_drag_up", function(v, k)
        local from = nil
        for i = k + 1, math.min(#v.ents, k + 5) do if v.ents[i].k == "row" and v.ents[i].id == X.dragged then from = v.ents[i] end end
        return from, v.ents[k - 1]
    end)
end)

-- ----------------------------------------------------------------------------
-- 259: a separator's pane to its last button, by the wheel, then by the controller
-- ----------------------------------------------------------------------------
function H.paneEnd()                              -- the last button whole in the pane, the pane at its end
    local w, b, s = H.w(), H.w()._oDetBox, H.spec("sfrom")
    if not (b and s) then return false, "no last button" end
    local most = math.max(0, (w._oDetH or 0) - b.h)
    return s.y >= b.y - 1 and s.y + s.h <= b.y + b.h + 1 and most > 0, "the pane is scrolled " .. math.floor(w.oDscroll or 0) .. " of " .. math.floor(most)
        .. ", its last button ends " .. math.floor(b.y + b.h - s.y - s.h) .. " dots above the foot"
end
part(function()
    after(60, C(function()
        if not need(S.seps and H.w().page == "order", "the Load order page with its separators is up", H.where()) then return end
        H.w():sepSelect(H.w().oLo.seps[3].uid, true)
    end))
    after(400, C(function()
        local w = H.w()
        local there, d = H.paneEnd()
        need(w.oDscroll == 0 and (w._oDetH or 0) > w._oDetBox.h and not there, "a separator's pane is longer than its box, the last button out of sight", d)
    end))
    local at = park(H.paneAt)
    local turn = wheel(at, -3)
    waitFor(over(function() if H.paneEnd() then return true end; turn(); return false end), 20000)
    after(500, C(function()
        local ok, d = H.paneEnd()
        check(ok, "punch 259 the wheel over a separator's pane scrolls it to its last button, Replace separators with folders", d)
    end))
    shot("259_wheel", "the pane at the right at its end: the last button, for replacing the separators with the folders, whole at its foot")
end)
part(function()
    after(60, C(function()
        if not need(S.seps and H.w().page == "order", "the Load order page with its separators is up", H.where()) then return end
        S.mouse = nil
        print("ZEDQA MOUSE FREE")
        H.w():sepSelect(H.w().oLo.seps[4].uid, true)
        need(P.on(), "a stand-in controller (none may be in use)", "its A is " .. tostring(P.index.A))
    end))
    after(500, function() end)
    tap("A")
    waitFor(over(function() return MM.gamepad() and H.w().focusId ~= nil end), 3000, C(function(met) check(met and H.w().page == "order" and not H.w().confirm, "F7 a controller's first A takes the page: a control is marked, nothing is pressed", H.where()) end))
    -- (F7, known: no control is marked after that A. The first step of the D-pad marks one, and the part goes on)
    after(80, C(function() if H.w().focusId == nil then P.dirs.down = true end end))
    after(90, function() P.up() end)
    after(400, C(function() need(H.w().focusId ~= nil and H.w().page == "order" and not H.w().confirm, "a control of the page is marked", H.where()) end))
    tap("RB")
    after(400, C(function()
        local w = H.w()
        need(type(w.focusId) == "string" and w.focusId:sub(1, 5) == "osep:" and w.oDscroll == 0 and not H.paneEnd(), "RB goes to the next separator, its pane at the top", H.where())
    end))
    -- into the pane
    for _ = 1, 4 do
        after(80, C(function() local s = H.spec(H.w().focusId); if not (s and s.oPane) then P.dirs.right = true end end))
        after(90, function() P.up() end)
        after(170, function() end)
    end
    after(60, C(function() local s = H.spec(H.w().focusId); need(s ~= nil and s.oPane, "Right on the D-pad goes into the pane", H.where()) end))
    waitFor(over(function() P.dirs.down = true; return H.w().focusId == "sfrom" or MM.deskAt ~= nil or (H.spec(H.w().focusId) or {}).band end), 30000, function() P.up() end)
    after(400, C(function()
        local ok, d = H.paneEnd()
        check(H.w().focusId == "sfrom" and ok, "punch 259 Down held on the controller goes through the pane to its last button, in sight", d .. "; " .. H.where())
    end))
    shot("259_pad", "the pane at its end, the controller's mark on the last button, for replacing the separators with the folders")
end)

-- ----------------------------------------------------------------------------
-- Everything as it was (also when the time ran out)
-- ----------------------------------------------------------------------------
S.tail = #S.stages + 1
after(60, function()
    X = {}
    isShiftKeyDown = realShift
    if S.dead then return end
    P.off()
    H.clean()
    S.mouse = nil
    print("ZEDQA MOUSE FREE")
    local w = H.w()
    if w.page ~= "list" then w:leaveOrder(false) end
    if MM.view == "mods" and w:changed() then note("mods were left on or off: put back"); w:revert() end
end)
after(500, function()
    if S.dead then return end
    S.back = H.active()
    MM.leaveRun(function() MM.showView("main") end)
    if S.simple then ZeD.Settings.modsSimple = S.simple end
    F.writeLines({}, FILE)
    F.FILE = S.file
    F.load()
    local z = MM._life and MM._life.zap
    if z and S.zap then z.nextAt = S.zap end
end)
after(500, function()
    if S.dead then return end
    check(MM.view == "main" and H.w().page == "list" and not H.w().confirm and F.FILE == S.file and (S.on == nil or S.back == S.on),
        "put back: the main window, the folders file, the mods that were on", H.where() .. ", " .. tostring(S.back) .. " mods on, " .. tostring(S.on) .. " before")
    note("Lua errors while it ran: " .. (getLuaDebuggerErrorCount() - S.errs) .. " lines in the game's list; " .. math.floor((getTimestampMs() - S.start) / 1000) .. " s")
end)
after(60, function()
    say("VERDICT " .. (S.fail > 0 and ("FAIL " .. S.fail) or ("PASS " .. S.pass)))
    say("DONE")
end)

-- ----------------------------------------------------------------------------
-- What runs the stages, and times the frames
-- ----------------------------------------------------------------------------
local tick
tick = function()
    local now = getTimestampMs()
    M.frame(now)
    S.frames = S.frames + 1
    local s = S.stages[S.si]
    if not s then Events.OnFETick.Remove(tick); return end
    if S.si < S.tail and now - S.start > S.maxMs then
        P.up()
        check(false, "set-up: out of time at stage " .. S.si .. " of " .. #S.stages .. ", on to the put-back", H.where())
        S.si, S.t0 = S.tail, nil
        return
    end
    if not S.t0 then S.t0, S.tn = now, 0 end
    S.tn = S.tn + 1
    local go, met = false, false
    if s.cond then
        if S.tn >= 2 then
            local ok, r = pcall(s.cond)
            if ok then met = r and true or false
            elseif not s.said then s.said = true; check(false, "stage " .. S.si .. " waits without an error", r) end
        end
        go = met or now - S.t0 >= s.ms
    else
        go = now - S.t0 >= s.ms and S.tn >= 3
    end
    if not go then return end
    S.si, S.t0 = S.si + 1, nil
    local ok, e = pcall(s.fn, met)
    if not ok then X.over = true; P.up(); check(false, "stage " .. (S.si - 1) .. " ran without an error", e) end
end
Events.OnFETick.Add(tick)
say("start (" .. #S.stages .. " stages)")
