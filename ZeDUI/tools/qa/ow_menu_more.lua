-- ZeDUI/tools/qa/ow_menu_more.lua  (Dec 24 2026, QA; tag ow_menu_more): MAIN MENU ONLY. What ow_menu.lua leaves of C2 and B7 of punch 353:
-- the controller in Documents, in Load order with its Load after picker, in Duplicate of a mod profile and on the Workshop page.
-- Both builds, once and unattended. No character, no kit, no Steam, no second mod, no key_post.ps1. How to start it: ow_menu_more.txt.
--
-- WHAT IT PRESSES (the D-pad, A, B and Y of a stand-in controller; the letters are pressed on the controller's keyboard too: A types
-- its g, Right and A its h)
--   C2  Documents, Rename: B puts the keyboard away, Left from Cancel comes to the name, Left and Up on the name stay there, A brings
--       the keyboard, the letters come into the name, B and B again: the question is shut and no note has another name.
--   B7  Load order: A on Find brings the keyboard, "gh" stays in the field after B, and only the two mods with these letters are listed.
--   B7  Load order, Load after...: the same on the picker's own Find, then B shuts the picker with the controller on the mod it came from.
--   B7  Profiles, More, Duplicate, with a profile of the offered name there already ("X copy"): the controller lands on the name.
--   B7  The Workshop form: A on the title, the letters stay, down to the change note and up again with the keyboard shut.
--   B7  The Workshop page's question about a form that is not saved: Left on Keep editing stays there.
-- Behind each question it looks where the controller is after B.
-- ON THE LIVE VERSIONS (1.1.9 and 1.2.5, read in both codes; the spots are the same in the two) these nine lines fail:
--   "C2 Documents, Rename: B puts the keyboard away and the question stays ..." and "... B puts the keyboard away, the typed name stays
--       ...": there the menu forgets its mark as the keyboard gives the controller back, so it is on nothing (and A works the first note
--       behind the question). The script puts it back for the next press.
--   "C2 Documents, Rename: Left on the name ...": the open question is left for the desktop's icon at the left of the window (it holds
--       there on a screen with no icon at that side; the next line fails all the same).
--   "C2 Documents, Rename: Up on the name ...": the controller goes to a note behind the question, and A opens it.
--   "B7 Load order: A on Find ...", "B7 Load after: A on the picker's Find ...", "B7 the Workshop form: A on the title ...": only a
--       caret, no keyboard. The lines after it in the same part are left out there.
--   "B7 Duplicate ...: the controller lands on the name ...": Save is off and the name is no stop, so the hand falls to the first row of
--       the list, where A loads No mods. The rest of the part is left out there.
--   "B7 the Workshop page: Left on Keep editing ...": the controller goes to a folder or the form behind the question.
-- The other lines hold on the live versions too: they are here so that the mends take nothing away.
-- FOLDERS AND SEPARATORS have no Duplicate in either build: only a profile is copied, so only a profile is asked here.
-- DOCUMENTS after B: the hand goes to the note's own row and not to the Rename button, on the live versions as well. The line takes
-- either, and a NOTE says which it was.
-- WHAT IS REAL AND WHAT IS NOT. The windows, their drawing and every press are the game's and ZeD's own. The three notes, the twelve
-- mods of the load order, the two profiles and the three Workshop folders are made up in memory. What would rename, delete, load, save,
-- turn on, upload or write is a stand-in that only counts, and nothing may come to it. No made-up folder has a Workshop number, so there
-- is no Open in Steam on the form at all. In Mods the hand is set on two buttons by the script, Load order and More; the presses are
-- the controller's.
-- PUTS BACK: every stand-in, the made-up things, the pages of the Mods window, the note about mods, the main window, the controller.
local TAG = "ow_menu_more"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local MM = ZeD and ZeD.MainMenu
local N = ZeD and ZeD.DeskNotes
local O = ZeD and ZeD.ModOrder
if getPlayer() ~= nil or not (MM and MM.showView and MM.leaveRun and MM.activeWindow and MM.dropLive and N and O and O.copyLo and ZeD_MMMods and ZeD.Compat
    and ZeD.Compat.fileWriter and ZeD.Keyboard and MainScreen and MainScreen.instance and JoypadState and JoypadButton) then
    say("FAIL set-up: the main menu with ZeD-GUI on"); say("VERDICT FAIL 1"); say("DONE")
    return
end
local S = { pass = 0, fail = 0, stages = {}, si = 1, maxMs = 360000, start = getTimestampMs(), stands = {} }
local X = {}                 -- the part that runs: X.over says it is left out from here on
local H = {}
local P = { held = {}, dirs = {}, ax = {}, index = {}, n = 0 }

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
local function skip(s) X.over = true; note("SKIPPED " .. s) end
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
-- these only count from now on (X.ran), until the part is over
local function count(t, keys)
    for _, k in ipairs(keys) do stand(t, k, function() X.ran = (X.ran or 0) + 1 end) end
end
-- ZeD's files for the notes, the Workshop window and the profiles are not written: a writer that only counts (X.wrote)
local function noFiles()
    local real = ZeD.Compat.fileWriter
    local none = { write = function() end, writeln = function() end, close = function() end }
    stand(ZeD.Compat, "fileWriter", function(name, ...)
        local s = tostring(name)
        if string.find(s, "^ZeD_desk") or string.find(s, "^ZeD_workshop") or string.find(s, "^ZeD_modprofiles") then
            X.wrote = (X.wrote or 0) + 1
            return none
        end
        return real(name, ...)
    end)
end
local function nothing() return (X.ran or 0) == 0 and (X.wrote or 0) == 0 end
local function did() return "did " .. (X.ran or 0) .. ", wrote " .. (X.wrote or 0) end
local function shot(name, look)
    after(600, C(function()
        getCore():TakeFullScreenshot("zqa_ow_menu_more_" .. name .. ".png")
        note("picture zqa_ow_menu_more_" .. name .. ": " .. look)
    end))
    after(2000, function() end)
end

-- ----------------------------------------------------------------------------
-- The stand-in controller (ow_menu.lua's: at the main menu nobody has it yet, and its first A takes the menu)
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
-- came: the press has to be seen by the menu (X.dir, see part), so that "it stays there" is never said of a press that got lost
local function tapDir(d, came)
    after(80, C(function() X.dir = nil; P.dirs[d] = true end))
    after(90, function() P.up() end)
    after(170, C(function() if came then need(X.dir == d, "a press of the D-pad (" .. d .. ") comes to the menu", H.where()) end end))
end

-- ----------------------------------------------------------------------------
-- Small helpers
-- ----------------------------------------------------------------------------
local function win() return MM.activeWindow() end
function H.up(view) local w = win(); return MM.view == view and w ~= nil and w ~= MM.root.win and w:isVisible() and w._specs ~= nil and #w._specs > 0 end
function H.spec(w, id) for _, s in ipairs((w and w._specs) or {}) do if s.id == id then return s end end return nil end
function H.box(w, s)
    if not s then return nil end
    if s.x and s.y and s.w and s.h then return { x = s.x, y = s.y, w = s.w, h = s.h } end
    local L = w._list
    if L and s.ry then return { x = L.x, y = L.y + s.ry - (w.scroll or 0), w = L.w, h = s.rh or 1 } end
    return nil
end
function H.where()
    local w = win()
    return "view " .. tostring(MM.view) .. ", on " .. tostring(w and w.focusId) .. (MM.deskAt and (", the hand is on the " .. tostring(MM.deskAt)) or "")
        .. ", question " .. tostring(w and w.confirm) .. ", keyboard " .. tostring(ZeD.Keyboard.isVisible())
end
-- the controller is on this control of the window, and the control is there
function H.on(id) local w = win(); return w.focusId == id and MM.deskAt == nil and H.spec(w, id) ~= nil end
function H.main() if MM.view ~= "main" then MM.leaveRun(function() MM.showView("main") end) end end
-- the controller's keyboard is up on this field
function H.typing(e) local k = ZeD.Keyboard.instance; return ZeD.Keyboard.isVisible() and k ~= nil and e ~= nil and k.textEntryBox == e end
function H.text(e) return tostring(e:getText() or "") end
function H.has(e, s) return string.find(H.text(e), s, 1, true) ~= nil end
-- the mods listed now, by name (pre: the start of the rows' names)
function H.listed(w, pre)
    local t, at = {}, {}
    for _, s in ipairs(w._specs or {}) do
        local id = type(s.id) == "string" and s.id or ""
        local i = (id:sub(1, #pre) == pre) and tonumber(id:sub(#pre + 1)) or nil
        if i then at[i] = true end
    end
    for i, id in ipairs(w.order) do if at[i] and w.oInfo[id] then t[#t + 1] = w.oInfo[id].name end end
    return table.concat(t, ", ")
end
-- nothing left of the part before. The windows first; what they were lent goes back also when one of them throws
function H.tidy()
    MM.ctx.open = nil
    if ZeD.Keyboard.isVisible() then ZeD.Keyboard.hide() end
    for _, k in ipairs({ "docsWin", "workshopWin", "modsWin" }) do
        local w = MM.root[k]
        if w and w.confirm then w:setConfirm(false) end
        for _, f in ipairs({ "renameEntry", "titleE", "noteE", "find", "pfind", "field" }) do
            local e = w and w[f]
            if type(e) == "table" and e.isFocused and e:isFocused() then e:unfocus() end
        end
    end
    local m = MM.root.modsWin
    if m and MM.view == "mods" then
        if m.page == "order" or m.page == "maps" then m:leaveOrder(false) elseif m.page == "profiles" then m:leaveProfiles() end
    end
    H.main()
end
function H.clean()
    P.up()
    local ok, e = pcall(H.tidy)
    if not ok then pcall(H.main) end
    putBack()
    local m = MM.root.modsWin
    if m and m.forgetPresets then m:forgetPresets() end      -- (what it keeps of the made-up profiles)
    if not ok then check(false, "set-up: the windows of the part before shut without an error", e) end
end
-- one part: the menu tidied first, so that a part that failed takes no other down. pad: it wants the controller
local function part(fn, pad)
    after(60, function()
        X = { over = (S.dead or (pad and not S.pad)) and true or false }
        if S.dead then return end
        H.clean()
        X.ran, X.wrote = nil, nil            -- (nothing of the part before counts in this one)
        if pad then
            local real = MM.joyDir
            stand(MM, "joyDir", function(m, d) X.dir = d; return real(m, d) end)
        end
    end)
    after(400, function() end)
    fn()
end

-- THE D-PAD TO A CONTROL: one press at a time, toward where it is drawn; when a press moved nothing, the other way round
function H.sig(w)
    local t = { tostring(w.focusId), tostring(MM.deskAt) }
    for _, k in ipairs({ "scroll", "dscroll", "oDscroll", "fscroll" }) do t[#t + 1] = tostring(math.floor(tonumber(w[k]) or 0)) end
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
        if type(st.id) ~= "string" then return false end
        if H.on(st.id) then return true end
        st.last = H.toward(w, st.id, st)
        P.dirs[st.last] = true
        st.down, st.at = true, t
        return false
    end), 15000, function() P.up() end)
    after(170, C(function()
        need(type(st.id) == "string" and H.on(st.id), "the D-pad reaches " .. what, "wanted " .. tostring(st.id) .. "; " .. H.where())
        X.id = st.id
    end))
end
-- a line of the menu that is open: Down until the controller is on it, then A. words(): the line as the menu writes it
local function pickLine(menu, words)
    local st = {}
    local function here()
        local it = MM.ctx.open == menu and MM.dropLive()[MM.ctx.dropFocus or 1] or nil
        return it and tostring(it.text) or nil
    end
    waitFor(over(function() return MM.ctx.open == menu end), 2000, C(function(met) need(met, "A opens the menu (" .. menu .. ")", H.where() .. ", open " .. tostring(MM.ctx.open)) end))
    after(200, function() end)
    waitFor(over(function()
        local t = getTimestampMs()
        if st.down then
            if t - st.at >= 90 then P.up(); st.down, st.at = false, t end
            return false
        end
        if st.at and t - st.at < 170 then return false end
        if here() == nil or here() == words() then return true end
        P.dirs.down = true
        st.down, st.at = true, t
        return false
    end), 8000, function() P.up() end)
    after(170, C(function() need(here() == words(), "the D-pad reaches the line " .. words(), "it is on " .. tostring(here())) end))
    tap("A")
end
-- "gh" on the controller's keyboard: it opens with its mark on g, and h is the key at its right
local function letters()
    after(150, function() end)
    tap("A")
    tapDir("right")
    tap("A")
    after(300, function() end)
end
-- B on the keyboard
local function keysAway()
    tap("B")
    after(300, function() end)
end

-- ----------------------------------------------------------------------------
-- The desk up, then the controller takes the menu: its first A only wakes it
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
    if not met then
        S.dead = true
        check(false, "set-up: the main menu's desk is up", "view " .. tostring(MM.view) .. ", waking " .. tostring(MM.waking))
        return
    end
    S.nag = not getCore():isModsPopupDone()      -- (the game's note about mods would stand over the Mods window)
    if S.nag then getCore():setModsPopupDone(true) end
    local z = MM._life and MM._life.zap      -- (no lightning over a picture)
    if z then S.zap, z.t0, z.nextAt = z.nextAt or 0, nil, 1e15 end
    H.main()
end)
part(function()
    after(60, C(function() need(P.on(), "a stand-in controller (none may be in use)", "controller 0 " .. tostring(JoypadState.controllers[0] ~= nil) .. ", its A is " .. tostring(P.index.A)) end))
    tap("A")
    waitFor(over(function() return MM.gamepad() end), 3000, C(function()
        local w = win()
        S.pad = MM.gamepad() and MM.view == "main" and H.spec(w, w.focusId) ~= nil
        need(S.pad, "a controller's first A at the main menu takes it and presses nothing", H.where())
    end))
end)

-- ----------------------------------------------------------------------------
-- C2: Documents, Rename
-- ----------------------------------------------------------------------------
local function noteNames()
    local t = {}
    for _, n in ipairs(N.list()) do t[#t + 1] = tostring(n.id) .. " " .. tostring(n.name) end
    return table.concat(t, ", ")
end
part(function()
    -- the controller on the name after a press; then it is put there, whatever the press did, for the next one
    local function onName(words)
        after(60, C(function()
            local w = win()
            check(w.confirm == "rename" and H.on("field:rename") and w.sel == 1, "C2 Documents, Rename: " .. words, H.where() .. ", note " .. tostring(w.sel))
            if not need(w.confirm == "rename", "Rename in Documents still asks", H.where()) then return end
            MM.deskAt, MM.deskBack = nil, nil
            w.focusId = "field:rename"
        end))
    end
    after(60, C(function()
        local w = MM.root.docsWin
        if not (MM.openDocs and w and w.renameEntry) then skip("C2 in Documents: this menu has no Documents"); return end
        noFiles()
        local t = getTimestamp()
        stand(N, "_list", { { id = 1, name = "Boat parts", t = t - 60 }, { id = 2, name = "Letters", t = t - 3600 }, { id = 3, name = "Wood for winter", t = t - 7200 } })
        stand(N, "_unread", nil)
        stand(w, "sel", nil)
        count(w, { "rename", "delete", "open" })
        X.names = noteNames()
        MM.openDocs()
    end))
    waitFor(over(function() return H.up("docs") and H.spec(win(), "rename") ~= nil end), 4000, C(function(met)
        need(met and win().sel == 1 and N.count() == 3, "Documents is up with three made-up notes, the newest picked", H.where() .. ", " .. noteNames())
    end))
    after(300, function() end)
    goTo("Rename in Documents", "rename")
    tap("A")
    after(400, C(function()
        local w = win()
        if not need(w.confirm == "rename" and w.sel == 1, "Rename in Documents asks for the name", H.where()) then return end
        check(H.typing(w.renameEntry), "C2 Documents: A on Rename asks for the name and brings the controller's keyboard on it", H.where())
    end))
    keysAway()
    after(60, C(function()
        local w = win()
        check(w.confirm == "rename" and not ZeD.Keyboard.isVisible() and H.on("confirm:no"), "C2 Documents, Rename: B puts the keyboard away and the question stays, the controller on Cancel", H.where())
        if ZeD.Keyboard.isVisible() then ZeD.Keyboard.hide() end
        if need(w.confirm == "rename", "Rename in Documents still asks", H.where()) then w.focusId = "confirm:no" end
    end))
    tapDir("left", true)
    onName("Left from Cancel comes to the name")
    tapDir("left", true)
    onName("Left on the name stays there and does not leave the question")
    tapDir("up", true)
    onName("Up on the name stays there and does not go to a note behind the question")
    tap("A")
    after(400, C(function()
        if not check(H.typing(win().renameEntry), "C2 Documents, Rename: A on the name brings the controller's keyboard", H.where()) then
            X.over = true
            win():setConfirm(false)
        end
    end))
    letters()
    after(60, C(function()
        check(H.typing(win().renameEntry) and H.has(win().renameEntry, "gh"), "C2 Documents, Rename: the letters pressed on the keyboard come into the name", H.text(win().renameEntry) .. "; " .. H.where())
    end))
    shot("docs", "Documents asks for the name in its band, the letters gh in the field, the controller's keyboard up and the three notes behind it as they were")
    keysAway()
    after(60, C(function()
        local w = win()
        check(w.confirm == "rename" and not ZeD.Keyboard.isVisible() and H.on("field:rename") and H.has(w.renameEntry, "gh"),
            "C2 Documents, Rename: B puts the keyboard away, the typed name stays and the controller is on it", H.text(w.renameEntry) .. "; " .. H.where())
        need(w.confirm == "rename", "Rename in Documents still asks", H.where())
    end))
    tap("B")
    after(300, C(function()
        local w = win()
        check(MM.view == "docs" and not w.confirm and not w.renameEntry:isVisible() and noteNames() == X.names and nothing(),
            "C2 Documents, Rename: B shuts the question, and no note was renamed, opened, deleted or written", noteNames() .. "; " .. did() .. "; " .. H.where())
        check(H.on("rename") or H.on("row:1"), "C2 Documents, Rename: after B the controller is on the note that was asked about, or on Rename", H.where())
        if not H.on("rename") then note("Documents: after B the controller is on " .. tostring(w.focusId) .. ", not on the Rename button that opened the question (the live versions do the same)") end
    end))
end, true)

-- ----------------------------------------------------------------------------
-- B7: Load order's Find, and the Find of its Load after picker. Twelve made-up mods, two of them with "gh" in their names
-- ----------------------------------------------------------------------------
local NAMES = { "Barn doors", "Canoe trips", "Deeper wells", "Farm radio", "Highway signs", "Kettle corn", "Long winter", "More mailboxes", "Night market",
    "Old maps", "Paper lanterns", "Quiet rain" }
local FOUND = "Highway signs, Night market"
local ACTS = { "accept", "discard", "revert", "setAll", "loadProfile", "savePreset", "updateProfile", "renameProfile", "duplicateProfile", "deletePreset", "pastePreset",
    "saveOrder", "orderDone", "pickerConfirm", "autoSort", "toggle" }
local function modsUp()
    after(60, C(function() MM.act.mods() end))
    waitFor(over(function() return H.up("mods") and win().page == "list" and H.spec(win(), "accept") ~= nil and H.spec(win(), "find") ~= nil end), 20000,
        C(function(met) need(met, "the Mods window is up", H.where()) end))
    after(500, C(function()
        local m = ModSelector and ModSelector.instance and ModSelector.instance.model
        if not need(m ~= nil and type(m.presets) == "table", "the game's own list of mods is there") then return end
        noFiles()
        count(win(), ACTS)
        count(m, { "saveModDataToFile", "correctAndSaveModOrder" })
        count(O, { "save" })
        X.model = m
    end))
end
local function orderUp()
    modsUp()
    after(60, C(function()
        if not H.spec(win(), "order") then skip("B7 in Load order: this Mods window has no Load order button (its Simple view)"); return end
        win().focusId = "order"
    end))
    after(200, function() end)
    tap("A")
    waitFor(over(function() return win().page == "order" end), 3000, C(function(met)
        local w = win()
        if not need(met, "A on Load order opens the page", H.where()) then return end
        local ids, info, zone = {}, {}, {}
        for i, name in ipairs(NAMES) do
            local id = string.format("zqa_ow_m%02d", i)
            ids[i], zone[id] = id, 2
            info[id] = { name = name, req = {}, after = {}, before = {}, installed = true, hay = string.lower(name .. " " .. id) }
        end
        local lo = O.copyLo(nil)
        X.order = table.concat(ids, ";")
        for k, v in pairs({ order = ids, oInfo = info, oZone = zone, oLo = lo, oCarried = {}, oSec = {}, _orderStart = X.order, _orderStartLo = ZeD_MMMods.orderLoSig(lo) }) do stand(w, k, v) end
        stand(w, "_oActive0", nil)          -- (leaving the page puts back which mods are on: none were touched)
        w.oSel, w.scroll, w.focusId = 1, 0, "orow:1"
        w:orderChanged()
    end))
    after(400, C(function()
        need(H.on("orow:1") and string.find(H.listed(win(), "orow:"), "Barn doors, Canoe trips", 1, true) == 1, "Load order lists the made-up mods", H.listed(win(), "orow:") .. "; " .. H.where())
    end))
end
-- a Find field with the controller on it: A, the letters, B; then what the field holds and what is listed under it
local function findRound(what, id, field, pre, page, keys, found)
    tap("A")
    after(400, C(function()
        if not check(H.typing(win()[field]), "B7 " .. what .. " brings the controller's keyboard", H.where() .. ", a caret in the field: " .. tostring(win()[field]:isFocused())) then X.over = true end
    end))
    letters()
    if keys then shot(keys[1], keys[2]) end
    keysAway()
    after(60, C(function()
        local w = win()
        check(not ZeD.Keyboard.isVisible() and H.text(w[field]) == "gh" and H.on(id) and not w[field]:isFocused(), "B7 " .. page .. ": after B the typed letters stay in Find and the controller is on it again",
            "Find holds '" .. H.text(w[field]) .. "'; " .. H.where())
        check(H.listed(w, pre) == FOUND, "B7 " .. page .. ": the list shows only the mods with the typed letters, Highway signs and Night market", "listed: " .. H.listed(w, pre))
    end))
    shot(found[1], found[2])
end
part(function()
    orderUp()
    goTo("Find over the load order", "find", "up")
    findRound("Load order: A on Find", "find", "find", "orow:", "Load order", nil,
        { "order_find", "Load order with gh in Find, the controller's mark on the field, the count of what was found beside it, and only Highway signs (5) and Night market (9) in the list" })
    tapDir("down")
    after(60, C(function()
        check(H.on("orow:5") and nothing(), "B7 Load order: Down from Find goes to the first mod found", H.where() .. "; " .. did())
    end))
end, true)
part(function()
    orderUp()
    tapDir("down")
    after(60, C(function() need(H.on("orow:2") and win().oSel == 2, "Down in Load order picks the second mod", H.where()) end))
    tap("A")
    pickLine("orderRow", function() return ZeD.tr("UI_ZeD_Order_LoadAfter") end)
    waitFor(over(function() return win().pick ~= nil and string.find(tostring(win().focusId), "^lp:%d") ~= nil end), 3000, C(function(met)
        need(met and win().pick.id == "zqa_ow_m02", "Load after... opens its list of the other mods, the controller on the first", H.where())
    end))
    after(200, function() end)
    goTo("Find in the list of Load after", "lpfind", "up")
    findRound("Load after: A on the picker's Find", "lpfind", "pfind", "lp:", "Load after",
        { "after_keys", "Load after: gh in the Find of the list over the load order, the controller's keyboard up" },
        { "after_find", "the list of Load after with gh in its Find, the controller's mark on the field, and only Highway signs and Night market under it" })
    tap("B")
    after(300, C(function()
        local w = win()
        check(w.pick == nil and w.page == "order" and not w.confirm and H.on("orow:2"), "B7 Load after: B shuts the list of mods, and the controller is on the mod it was opened from", H.where())
        check(table.concat(w.order, ";") == X.order and nothing(), "B7 Load after: the order is as it was, nothing was written", did())
    end))
end, true)

-- ----------------------------------------------------------------------------
-- B7: Profiles, More, Duplicate, when a profile of the offered name is there already
-- ----------------------------------------------------------------------------
part(function()
    local LIST = "zqa list"
    local function saveOff() local b = H.spec(win(), "confirm:yes"); return b == nil or b.disabled == true end
    modsUp()
    after(60, C(function()
        local w = win()
        if not H.spec(w, "profiles") then skip("B7 Duplicate: this Mods window has no Profiles (its Simple view)"); return end
        X.copy = ZeD.tr("UI_ZeD_Mods_CopyName", LIST)
        stand(X.model, "presets", { [LIST] = { ZeD_UI = "" }, [X.copy] = { ZeD_UI = "" } })
        stand(w, "psel", w.psel)
        w:forgetPresets()
        w:dirty()
    end))
    tap("Y")
    waitFor(over(function() return win().page == "profiles" and H.spec(win(), "more") ~= nil end), 3000, C(function(met) need(met, "Y on the Mods list opens Profiles", H.where()) end))
    after(300, function() end)
    goTo("the made-up profile", function(w) for _, s in ipairs(w._specs) do if s.pname == LIST then return s.id end end return nil end, "down")
    after(60, C(function()              -- (Down to More goes over the copy's row and would pick that one: the hand is set there)
        if need(win().psel == LIST and H.spec(win(), "more") ~= nil, "the made-up profile is the picked one", tostring(win().psel)) then win().focusId = "more" end
    end))
    after(200, function() end)
    tap("A")
    pickLine("profilesMore", function() return ZeD.tr("UI_ZeD_Mods_MoreDuplicate", LIST) end)
    after(300, C(function()
        local w = win()
        if not need(w.confirm == "dup" and w.field:isVisible() and H.text(w.field) == X.copy and saveOff(), "Duplicate asks for a name and offers one that is taken, so Save is off", H.text(w.field) .. "; " .. H.where()) then return end
        if not check(H.on("field:band"), "B7 Duplicate, with a profile of the offered name there already: the controller lands on the name, not on the list behind the question", H.where()) then
            w:setConfirm(false)                 -- (its A would load a profile)
            X.over = true
        end
    end))
    tapDir("left", true)
    after(60, C(function() X.stay = win().focusId end))
    tapDir("right", true)
    after(60, C(function() X.right = win().focusId end))
    tapDir("left", true)
    after(60, C(function()
        if not check(X.stay == "field:band" and X.right == "confirm:no" and H.on("field:band") and win().confirm == "dup", "B7 Duplicate: Left stays on the name, Right goes to Cancel, Left comes back",
            "Left: " .. tostring(X.stay) .. ", Right: " .. tostring(X.right) .. ", Left: " .. tostring(win().focusId)) then X.over = true; win():setConfirm(false) end
    end))
    tap("A")
    after(400, C(function()
        if not check(H.typing(win().field), "B7 Duplicate: A on the name brings the controller's keyboard", H.where()) then X.over = true; win():setConfirm(false) end
    end))
    letters()
    shot("duplicate", "Profiles asks for the copy's name in its band, the letters gh in the field, Save lit now, the controller's keyboard up")
    keysAway()
    after(60, C(function()
        local w = win()
        check(w.confirm == "dup" and not ZeD.Keyboard.isVisible() and H.has(w.field, "gh") and H.on("field:band") and not saveOff(),
            "B7 Duplicate: after B the typed name stays, the controller is on it and Save can be pressed", H.text(w.field) .. ", Save off: " .. tostring(saveOff()) .. "; " .. H.where())
        need(w.confirm == "dup", "Duplicate still asks", H.where())
    end))
    tap("B")
    after(300, C(function()
        local w = win()
        local n = 0
        for _ in pairs(X.model.presets) do n = n + 1 end
        check(w.page == "profiles" and not w.confirm and not w.field:isVisible() and H.on("more"), "B7 Duplicate: B shuts the question, and the controller is on More again, the button it came from", H.where())
        check(n == 2 and nothing(), "B7 Duplicate: no profile was made, loaded or written", n .. " profiles; " .. did())
    end))
end, true)

-- ----------------------------------------------------------------------------
-- B7: the Workshop page, on three made-up folders that are on nobody's disk and have no Workshop number
-- ----------------------------------------------------------------------------
local FIRST = "Boat motor"
local function wsItem(i)
    local it = { title = ({ FIRST, "Camp stove", "Door bell" })[i], note = "", vis = 0, desc = "A line of made-up words.", tags = ArrayList.new() }
    function it:getFolderName() return "zqa_ws_0" .. i end
    function it:getTitle() return self.title end
    function it:setTitle(v) self.title = v end
    function it:getID() return nil end
    function it:setID() X.ran = (X.ran or 0) + 1 end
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
    function it:validateContents() return "Made-up: nothing of this folder goes up." end      -- (Upload is off)
    function it:readWorkshopTxt() X.ran = (X.ran or 0) + 1; return true end
    function it:writeWorkshopTxt() X.wrote = (X.wrote or 0) + 1; return true end
    function it:create() X.ran = (X.ran or 0) + 1; return false end
    function it:submitUpdate() X.ran = (X.ran or 0) + 1; return false end
    return it
end
local function wsUp()
    after(60, C(function()
        if not MM.hasView("workshop") then skip("B7 on the Workshop page: this menu has none"); return end
        noFiles()
        MM.showView("workshop")
    end))
    waitFor(over(function() return H.up("workshop") end), 5000, C(function(met) need(met, "the Workshop page is up", H.where()) end))
    after(1200, C(function()              -- (its own list of folders can come a moment later)
        local w = win()
        for k, v in pairs({ items = { wsItem(1), wsItem(2), wsItem(3) }, unsaved = {}, sel = 1, scroll = 0, fscroll = 0 }) do stand(w, k, v) end
        count(w, { "save", "upload", "send" })
        w:load()
        w.focusId = nil
    end))
    after(400, C(function()
        local w = win()
        need(#w.items == 3 and H.text(w.titleE) == FIRST and H.spec(w, "f:title") ~= nil and H.spec(w, "f:note") ~= nil and not w:anyUnsaved(), "the Workshop form shows the made-up folder",
            H.text(w.titleE) .. ", folders " .. #w.items)
    end))
end
part(function()
    wsUp()
    goTo("the title of the Workshop form", "f:title")
    tap("A")
    after(400, C(function()
        if not check(H.typing(win().titleE), "B7 the Workshop form: A on the title brings the controller's keyboard", H.where() .. ", a caret in the field: " .. tostring(win().titleE:isFocused())) then X.over = true end
    end))
    letters()
    shot("title", "the Workshop form with the letters gh in the title, the controller's keyboard up")
    keysAway()
    after(60, C(function()
        local w = win()
        X.title = H.text(w.titleE)
        check(not ZeD.Keyboard.isVisible() and H.has(w.titleE, "gh") and #X.title == #FIRST + 2 and H.on("f:title") and not w.titleE:isFocused(),
            "B7 the Workshop form: after B the typed letters stay in the title and the controller is on it again", X.title .. "; " .. H.where())
        X.each = function() if ZeD.Keyboard.isVisible() or w.titleE:isFocused() or w.noteE:isFocused() then X.woke = true end end      -- (looked at on every frame on the way)
    end))
    goTo("the change note", "f:note", "down")
    goTo("the title again", "f:title", "up")
    after(60, C(function()
        local w = win()
        X.each = nil
        check(not X.woke and H.text(w.titleE) == X.title and H.text(w.noteE) == "", "B7 the Workshop form: down to the change note and up to the title again with the keyboard shut, the title as it was typed",
            X.title .. ", now " .. H.text(w.titleE) .. ", a field or the keyboard woke on the way: " .. tostring(X.woke == true))
    end))
    tap("B")
    after(300, C(function() need(win().confirm == "leave" and H.on("confirm:cancel"), "B with a title that is not saved asks first, the controller on Keep editing", H.where()) end))
    tap("B")
    after(300, C(function()
        local w = win()
        check(MM.view == "workshop" and not w.confirm and H.on("f:title") and H.text(w.titleE) == X.title, "B7 the Workshop form: B shuts the question about saving, and the controller is on the title it came from",
            H.text(w.titleE) .. "; " .. H.where())
        check(nothing(), "B7 the Workshop form: nothing was saved, dropped or sent", did())
    end))
end, true)
part(function()
    wsUp()
    goTo("another choice of who can see it", function(w)
        for _, s in ipairs(w._specs) do if type(s.id) == "string" and s.id:sub(1, 4) == "vis:" and not s.on and not s.disabled then return s.id end end
        return nil
    end)
    after(50, C(function() X.from = X.id end))
    tap("A")
    after(200, C(function() need(win():anyUnsaved() and H.on(X.from), "A on another choice of who can see it changes the form", H.where()) end))
    tap("B")
    after(300, C(function() need(win().confirm == "leave" and H.on("confirm:cancel"), "B with a form that is not saved asks first, the controller on Keep editing", H.where()) end))
    tapDir("left", true)
    after(60, C(function()
        local w = win()
        check(w.confirm == "leave" and H.on("confirm:cancel"), "B7 the Workshop page: Left on Keep editing stays there, not on a folder or the form behind the question", H.where())
        MM.deskAt, MM.deskBack = nil, nil
        if w.confirm then w.focusId = "confirm:cancel" end
    end))
    tap("B")
    after(300, C(function()
        check(MM.view == "workshop" and not win().confirm and H.on(X.from), "B7 the Workshop page: B shuts the question, and the controller is on the choice it came from", "came from " .. tostring(X.from) .. "; " .. H.where())
        check(nothing(), "B7 the Workshop page: nothing was saved, dropped or sent", did())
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
    end
    local z = MM._life and MM._life.zap
    if z and S.zap then z.nextAt = S.zap end
end)
after(500, function()
    if S.dead then return end
    local open = nil
    for _, k in ipairs({ "docsWin", "workshopWin", "modsWin" }) do if MM.root[k] and MM.root[k].confirm then open = k end end
    local m = MM.root.modsWin
    check(MM.view == "main" and #S.stands == 0 and not open and not ZeD.Keyboard.isVisible() and (not m or m.page == "list"), "put back: the made-up things, the open questions and the main window",
        H.where() .. ", question left in " .. tostring(open) .. ", the Mods window's page " .. tostring(m and m.page))
    note("Lua errors while it ran: " .. (getLuaDebuggerErrorCount() - S.errs) .. " lines in the game's list; " .. math.floor((getTimestampMs() - S.start) / 1000) .. " s")
end)
after(60, function()
    P.off()
    say("VERDICT " .. (S.fail > 0 and ("FAIL " .. S.fail) or ("PASS " .. S.pass)))
    say("DONE")
end)

-- ----------------------------------------------------------------------------
-- What runs the stages
-- ----------------------------------------------------------------------------
local tick
tick = function()
    local s = S.stages[S.si]
    if not s then Events.OnFETick.Remove(tick); return end
    local now = getTimestampMs()
    if S.si < S.tail and now - S.start > S.maxMs then
        P.up()
        check(false, "set-up: out of time at stage " .. S.si .. " of " .. #S.stages .. ", on to the put-back", H.where())
        S.si, S.t0 = S.tail, nil
        return
    end
    if X.each and not X.over then pcall(X.each) end
    if not S.t0 then S.t0, S.n = now, 0 end
    S.n = S.n + 1
    local go, met = false, false
    if s.cond then
        if S.n >= 2 then
            local ok, r = pcall(s.cond)
            if ok then met = r and true or false
            elseif not s.said then s.said = true; check(false, "set-up: stage " .. S.si .. " waits without an error", r) end
        end
        go = met or now - S.t0 >= s.ms
    else
        go = now - S.t0 >= s.ms and S.n >= 3
    end
    if not go then return end
    S.si, S.t0 = S.si + 1, nil
    local ok, e = pcall(s.fn, met)
    if not ok then X.over = true; P.up(); check(false, "set-up: stage " .. (S.si - 1) .. " ran without an error", e) end
end
Events.OnFETick.Add(tick)
say("start (" .. #S.stages .. " stages)")
