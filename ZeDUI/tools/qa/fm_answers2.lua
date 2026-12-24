-- ZeDUI/tools/qa/fm_answers2.lua  (Dec 23 2026, QA; tag fm_answers2): main menu only. The presses that fm_answers.lua leaves open:
-- punch 352 points 1 and 2 (Traits, and all three pages with a controller) and the mended A7, A8 and A9 of QA's read of the pair.
-- Both lines, once at 1280x800 and once at 4K, unattended; no character, no kit. Start it with fm_answers2.txt, which says how:
-- with the made-up mods of fm_queue_mods.txt on (for A9) and with fm_hold_file.ps1 beside the game (for A8).
--
-- What it presses:
--   352.1 New game, Traits, Builds, Save build: "QAfm Build" saved, then again with other traits (Random). The question names it,
--         nothing is written while it stands, Cancel and Escape come back to the name as typed (the page itself would offer another
--         one), Replace writes over it and one stays. One file holds all builds, and the script reads it anew each time.
--   352.1 and 352.2 with a controller, on Traits, Looks and Sandbox options: Y, the D-pad to Save, A, A. From the question B goes back to the
--         name as typed; Left from the buttons comes to the name's field; A there opens ZeD's keyboard on it; B on the keyboard
--         shuts it, the name stays and the hand is on the field. On Traits Replace is pressed with the controller too.
--   A7    Sandbox options, Presets, Save as preset: with ? * < > or a bar in the name Save is off, and neither Return nor a click on
--         it does anything; a good name turns it on again.
--   A8    a preset whose file can not be written: Replace leaves the settings on the screen as they are and says so. The words are
--         not known here: the script writes down every line of text drawn before and after, and takes a new sentence in the window
--         (or on something new on the screen) for the answer. It is in the PASS line and in the picture, to be read by eye. Then the
--         file is given free, and the same Replace writes it.
--   A9    Mods: a file switched off for the mod that wins it, while ZeD picks holds an old copy of it that is not the empty one. ZeD
--         looks at the copy as it reads its list of picks, once a load of its code, so the script has ZeD_ModPicks.lua loaded again
--         after the switch. Neither mod's Files tab, nor the Conflicts card, says that the empty copy runs. Then with the empty copy
--         (stood in for in memory, the code loaded once more), where both tabs have to say it. Only on 42.23; on an older game a SKIP.
--
-- How it is pressed: the mouse by standing in for its place and its left button (as fm_answers.lua), so the desk's own pointer finds
-- and presses what is drawn; Escape through the game's MainScreen. The controller is a stand-in for controller 0 below
-- JoypadControllerData:update (as ow_menu.lua), and its first A takes the menu as a player's does. The names are put in the field
-- by the script. A file is switched off (A9) by the call the Files tab made on 42.22: on 42.23 there is no button for it.
-- From outside: the read only mark on "Sandbox Presets/QAfm Held.cfg" (A8). The script prints "ZEDQA FILE HOLD <n> QAfm Held.cfg", and
-- "ZEDQA FILE FREE ..." after; fm_hold_file.ps1 does it and answers in a file of the test folder. With no answer A8 is a SKIP.
-- Puts back: the preset, the build and the outfit (deleted by ZeD's own Delete, and by the game's calls when that failed), the
-- sandbox settings, ZeD's list of picks, the text size, the mouse, the controller, the note about mods, the lightning, the main window. The
-- occupation, the traits and the look on New game's pages are others than before (Random); the game keeps none of it.
-- Text size: at 1280x800 Large text is taken off; at any other size it stays as the run has it, and a NOTE says which.
-- Eleven pictures, with the screen's size at the end: zqa_fm_answers2_01_bad_name, _02_sandbox_field, _03_sandbox_keyboard,
-- _04_not_written, _05_traits_replace, _06_traits_field, _07_traits_keyboard, _08_looks_field, _09_looks_keyboard, _10_files_loser,
-- _11_files_winner.
local TAG = "fm_answers2"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local MM = ZeD and ZeD.MainMenu
if getPlayer() ~= nil or not (MM and MM.pointer and MM.openItems and MM.dropLive and MM.activeWindow and MM.leaveRun and MM.act and MM.act.mods
    and ZeD.Compat and ZeD.Compat.newSandboxOptions and ZeD.Compat.fileReader and ZeD.applyTheme and ZeD.Keyboard and ISUIElement and BCRC and BCRC.readSaveFile
    and CharacterCreationMain and getSandboxPresets and SandboxOptions and JoypadState and JoypadButton and MainScreen and MainScreen.instance) then
    say("FAIL set-up: the main menu with ZeD-GUI on"); say("VERDICT FAIL 1"); say("DONE")
    return
end
local W, H = getCore():getScreenWidth(), getCore():getScreenHeight()
local SIZE = W .. "x" .. H
local SMALL = W == 1280 and H == 800
local P352A, P352B, A7, A8, A9 = "punch 352 point 1, ", "punch 352 point 2, ", "A7, Sandbox options: ", "A8, Sandbox options: ", "A9, Mods: "
local PICS = 11
local ANSWER = "fm_hold_file.txt"              -- (fm_hold_file.ps1 writes it into the test folder, where ZeD's own files are)
local S = { pass = 0, fail = 0, skip = 0, stages = {}, si = 1, maxMs = 420000, start = getTimestampMs(), pics = 0, stands = {}, turn = 0 }
local X = {}                                   -- the part that runs: X.over says it is left out from here on
local P = { x = 0, y = 0, down = false }       -- the mouse that is stood in for
local J = { held = {}, dirs = {}, index = {}, n = 0 }   -- the controller that is stood in for

local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. (detail ~= nil and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function note(s) say("NOTE " .. tostring(s)) end
local function skip(what, why) S.skip = S.skip + 1; say("SKIP " .. what .. " | " .. tostring(why)) end
-- silent when it is so; when it is not, a failing line, and the rest of the part is left out
local function need(ok, what, detail)
    if ok then return true end
    check(false, what, detail)
    X.over = true
    return false
end
-- after(ms, fn): fn once that time has passed and three frames were drawn; waitFor(cond, most, fn): fn(met) as soon as
-- the condition holds, or when its time is up; C: a stage that is left out when the part's set-up failed
local function after(ms, fn) S.stages[#S.stages + 1] = { ms = ms, fn = fn } end
local function waitFor(cond, most, fn) S.stages[#S.stages + 1] = { ms = most, cond = cond, fn = fn } end
local function C(fn) return function(met) if not (S.dead or X.over) then fn(met) end end end
local function over(cond) return function() return S.dead or X.over or cond() end end
local function idle() end
local function find(list, id) for _, h in ipairs(list or {}) do if h.id == id then return h end end return nil end
-- a stand-in: v at t[k] until putBack, which goes newest first
local function stand(t, k, v) S.stands[#S.stands + 1] = { t, k, rawget(t, k) }; t[k] = v end
local function putBack()
    for i = #S.stands, 1, -1 do
        local s = S.stands[i]
        S.stands[i] = nil
        s[1][s[2]] = s[3]
    end
end

-- ----------------------------------------------------------------------------
-- The mouse, and the controller (ow_menu.lua's, for the main menu: nobody's yet, the first A takes the menu)
-- ----------------------------------------------------------------------------
function P.on()
    if P.was then return end
    P.was = { getMouseX, getMouseY, isMouseButtonDown }
    getMouseX = function() return P.x end
    getMouseY = function() return P.y end
    isMouseButtonDown = function(b) return b == 0 and P.down end
end
function P.off()
    P.down = false
    if not P.was then return end
    getMouseX, getMouseY, isMouseButtonDown = P.was[1], P.was[2], P.was[3]
    P.was = nil
end
do
    local names = { A = Joypad.AButton, B = Joypad.BButton, Y = Joypad.YButton }
    for i = 0, 14 do
        local ok, b = pcall(JoypadButton.fromIndex, i)
        if ok and b ~= nil then
            J.n = i + 1
            for name, want in pairs(names) do if want == b then J.index[name] = i end end
        end
    end
end
function J.up() J.held, J.dirs = {}, {} end
function J.on()
    if J.was then return true end
    local c, jd = JoypadState.controllers[0], JoypadState.joypads[1]
    if not (c and jd) or c.joypad or J.index.A == nil or J.index.B == nil or J.index.Y == nil then return false end
    J.was = { count = getButtonCount, isDown = JoypadButton.isButtonDown, up = isJoypadUp, down = isJoypadDown, left = isJoypadLeft, right = isJoypadRight,
        axis = getControllerAxisValue, ps = isPlaystationController, connected = c.connected, pressed = c.pressed, wasPressed = c.wasPressed,
        active = jd.isActive, menu = jd.inMainMenu }
    local was = J.was
    getButtonCount = function(id) if id == 0 then return J.n end; return was.count(id) end
    JoypadButton.isButtonDown = function(id, i) if id == 0 then return J.held[i] == true end; return was.isDown(id, i) end
    isJoypadUp = function(id) if id == 0 then return J.dirs.up == true end; return was.up(id) end
    isJoypadDown = function(id) if id == 0 then return J.dirs.down == true end; return was.down(id) end
    isJoypadLeft = function(id) if id == 0 then return J.dirs.left == true end; return was.left(id) end
    isJoypadRight = function(id) if id == 0 then return J.dirs.right == true end; return was.right(id) end
    getControllerAxisValue = function(id, a) if id == 0 then return 0 end; return was.axis(id, a) end
    isPlaystationController = function(id) if id == 0 then return false end; return was.ps(id) end
    c.pressed, c.wasPressed = {}, {}
    for i = 0, J.n - 1 do c.pressed[i] = false end
    J.up()
    c.connected = true
    J.c, J.jd = c, jd
    return true
end
function J.off()
    J.up()
    if ZeD.Keyboard.isVisible() then ZeD.Keyboard.hide() end
    local was = J.was
    if not was then return end
    J.was = nil
    J.c.connected = was.connected
    if J.jd.focus == MainScreen.instance then MainScreen.instance:onLoseJoypadFocus(J.jd) end
    J.jd.focus, J.jd.lastfocus = nil, nil
    J.jd:clearController()
    J.jd.inMainMenu = was.menu
    J.jd:setActive(was.active)
    J.c.pressed, J.c.wasPressed = was.pressed, was.wasPressed
    getButtonCount, JoypadButton.isButtonDown = was.count, was.isDown
    isJoypadUp, isJoypadDown, isJoypadLeft, isJoypadRight = was.up, was.down, was.left, was.right
    getControllerAxisValue, isPlaystationController = was.axis, was.ps
end
-- a button goes down. The game's Java tells Lua of a controller that nobody has yet as its A goes down; so does this
function J.press(name)
    J.held[J.index[name]] = true
    if name == "A" and J.c.joypad == nil then onJoypadActivate(0) end
end
local function tap(name)
    after(120, C(function() J.press(name) end))
    after(110, function() J.up() end)
    after(190, idle)
end
-- the D-pad that way, a press at a time, until done() or so many presses; then fn(whether it came there)
local function steer(d, done, most, fn)
    local st = { n = 0 }
    waitFor(over(function()
        local now = getTimestampMs()
        if st.down then
            if now - st.at >= 90 then J.up(); st.down, st.at = false, now end
            return false
        end
        if st.at and now - st.at < 180 then return false end
        if done() or st.n >= most then return true end
        J.dirs[d] = true
        st.down, st.at, st.n = true, now, st.n + 1
        return false
    end), most * 450 + 3000, function(met)
        J.up()
        if not (S.dead or X.over) then fn(done() and true or false) end
    end)
    after(120, idle)
end

-- ----------------------------------------------------------------------------
-- The parts, the pictures, the window that is up and ways to press it
-- ----------------------------------------------------------------------------
local function part()
    after(150, function()
        P.down = false
        J.off()
        MM.forceGamepad = S.padWas
        putBack()
        X = { over = S.dead }
        if not S.dead then MM.ctx.open = nil end
    end)
end
local function shoot(name)
    after(300, C(function()
        local z = MM._life and MM._life.zap      -- (no lightning in the picture)
        if z then z.t0, z.nextAt = nil, 1e15 end
    end))
    after(250, C(function() S.pics = S.pics + 1; getCore():TakeFullScreenshot("zqa_fm_answers2_" .. name .. "_" .. SIZE .. ".png") end))
    after(1300, idle)
end
local function win() return MM.activeWindow() end
-- the view is up, drawn, and the desk is not leaning in or out
local function up(view)
    local w = win()
    return MM.view == view and w ~= nil and w:isVisible() and MM._dip == nil and #(w._specs or {}) > 0 and MM.isUp(MainScreen.instance)
end
local function where()
    local w = win()
    return "view " .. tostring(MM.view) .. ", band " .. tostring(w and w.confirm) .. ", the hand on " .. tostring(w and w.focusId) .. (MM.deskAt and (" (it is on the " .. tostring(MM.deskAt) .. ")") or "")
end
local function toMain()
    MM.ctx.open = nil
    if MM.view ~= "main" then MM.leaveRun(function() MM.showView("main") end) end
end
-- a click at the middle of the box at() gives: there, down, up. The interface looks at the mouse ten times a second.
-- dimmed: also on a button that is off; goes: what else to do as the button goes down
local function click(what, at, dimmed, goes)
    after(90, C(function()
        local h, why = at()
        local ok = h ~= nil and (dimmed or not h.disabled)
        if not need(ok, "set-up: " .. what .. " can be pressed", why or (h and "it is dimmed") or "it is not there") then return end
        P.x, P.y, P.id = math.floor(h.x + h.w / 2), math.floor(h.y + h.h / 2), h.id
    end))
    after(260, C(function() P.down = true; if goes then goes() end end))
    after(240, function() P.down = false end)
    after(240, idle)
end
local function button(id) return function() local w = win(); return find(w._hits, w.kind .. ":" .. id) end end
-- a row of the menu that is open, by its words
local function menuRow(words)
    return function()
        if not MM.ctx.open then return nil, "no menu is open" end
        for i, it in ipairs(MM.openItems() or {}) do
            if type(it) == "table" and it.text == words() then return find(MM.root.drop._hits, "drop:" .. MM.ctx.open .. ":" .. i), "its row is not drawn" end
        end
        return nil, "no row " .. words()
    end
end
local function escape() after(200, C(function() MainScreen.instance:onKeyRelease(Keyboard.KEY_ESCAPE) end)); after(200, idle) end
-- the pointer out of the way: the screen's foot, on the left
local function rest() P.x, P.y, P.down = 2, H - 2, false end

-- the band as it stands: every button inside the band, the window and the screen, as wide as its words, on no other, and the
-- name's field clear of them. Gives what is wrong, or nil
local function bandWrong()
    local w = win()
    local ax, ay = w:getAbsoluteX(), w:getAbsoluteY()
    local top, foot, first, bad = w._bandY or 0, (w._bandY or 0) + (w._bandH or 0), w.width, nil
    local list = {}
    for _, b in ipairs(w._specs) do
        if b.band then
            local out = b.x < -0.5 or b.x + b.w > w.width + 0.5 or b.y < top - 0.5 or b.y + b.h > foot + 0.5
                or ax + b.x < -0.5 or ax + b.x + b.w > W + 0.5 or ay + b.y < -0.5 or ay + b.y + b.h > H + 0.5
            if out then bad = tostring(b.text) .. " is not whole in the band" end
            if b.w < ZeD.Molecules.buttonW(b.text) - 0.5 then bad = tostring(b.text) .. " is narrower than its words" end
            for _, o in ipairs(list) do if b.x < o.x + o.w and o.x < b.x + b.w then bad = tostring(b.text) .. " stands on " .. tostring(o.text) end end
            list[#list + 1] = b
            first = math.min(first, b.x)
        end
    end
    if #list == 0 then return "no button at all" end
    local e = w.field
    if e and e:isVisible() and (e.x < 0 or e.x + e.width > first) then bad = "the name's field runs under the buttons" end
    return bad
end
-- the question's words as the band draws them: cut to the room its buttons leave
local function bandWords()
    local T, w = ZeD.T, win()
    local first = w.width
    for _, b in ipairs(w._specs) do if b.band then first = math.min(first, b.x) end end
    return ZeD.Atoms.truncateText(tostring(w._bandAsk or ""), T.fontF2, math.max(0, first - T.px(8) * 2 - T.px(6) * 2))
end

-- ----------------------------------------------------------------------------
-- The desk is up
-- ----------------------------------------------------------------------------
local function deskUp()
    local m = MainScreen.instance
    return m ~= nil and MM.root ~= nil and MM.isUp(m) and not MM.waking and not MM.poweringOn() and not MM.powerOff and (m.delay or 0) <= 0
        and MM.root:isVisible() and not (ZeD.Safe and ZeD.Safe.on and ZeD.Safe.on())
end
waitFor(deskUp, 30000, idle)
after(1500, idle)                       -- (it may only have begun to wake: asked again after a moment)
waitFor(deskUp, 30000, function(met)
    S.errs = getLuaDebuggerErrorCount()
    if not (met and MM.root.newWin and MM.root.modsWin and MM.root.sandWin and MM.root.traitsWin and MM.root.looksWin and MM.root.drop) then
        S.dead = true
        check(false, "set-up: the main menu's desk is up", "view " .. tostring(MM.view) .. ", waking " .. tostring(MM.waking))
        return
    end
    toMain()
    S.nag = not getCore():isModsPopupDone()
    if S.nag then getCore():setModsPopupDone(true) end
    S.size, S.padWas = ZeD.currentSize, MM.forceGamepad
    P.on()
    rest()
    if SMALL and ZeD.currentSize == "large" then ZeD.applyTheme(ZeD.currentBase, ZeD.currentAccent, "small") end
    note("text size " .. tostring(ZeD.currentSize) .. " (it was " .. tostring(S.size) .. "), scale " .. tostring(ZeD.T.scale) .. ", " .. SIZE)
    if not (SMALL or H >= 2000) then note("this size is neither 1280x800 nor 4K: the checks are made all the same") end
end)
after(400, idle)

-- ----------------------------------------------------------------------------
-- The way through New game: playstyle Sandbox, place, Sandbox options, Traits, Looks
-- ----------------------------------------------------------------------------
local STEPS = { newgame = true, spawn = true, world = true, sandbox = true, traits = true, looks = true }
-- one step on (or back) each time a page has settled; asked again after four seconds, in case it was not taken
local function stepper(step)
    local at, t0, t1
    return function()
        local now = getTimestampMs()
        if MM.view ~= at then at, t0, t1 = MM.view, now, nil end
        if MM._dip or now - t0 < 500 or (t1 and now - t1 < 4000) then return end
        t1 = now
        local w = win()
        if w and w.confirm and w.setConfirm then w:setConfirm(false) end
        step(at, w)
    end
end
local function goTo(view, title)
    local go = stepper(function(at, w)
        if at == "newgame" then
            for k, d in ipairs(w:items()) do if d.mode == "Sandbox" then w.sel = k end end
            w:next()
        elseif STEPS[at] and w.next then w:next()
        else MM.showView("newgame") end
    end)
    waitFor(over(function() if up(view) then return true end; go(); return false end), 45000, C(function(met) need(met, "set-up: New game comes to " .. title, "view " .. tostring(MM.view)) end))
    after(700, C(function() need(up(view), "set-up: " .. title .. " stays up", "view " .. tostring(MM.view)) end))
end
local function goHome()
    local go = stepper(function(at, w)
        if STEPS[at] and w and w.back then w:back() else toMain() end
    end)
    waitFor(function() if S.dead or MM.view == "main" then return true end; go(); return false end, 40000, idle)
end

-- ----------------------------------------------------------------------------
-- The three pages: what is saved, where it is kept, how another state comes on the page
-- ----------------------------------------------------------------------------
local function sand() return MainScreen.instance.sandOptions end
local function prof() return MainScreen.instance.charCreationProfession end
local function looks() return MainScreen.instance.charCreationMain end
local function mark(it) return (tostring(it):gsub("%s+" .. string.char(171) .. "$", "")) end      -- (the mark of the one in use, off a menu row's words)

-- typed: the name as the controller's round types it. The page has to offer another one, or coming back to the typed name could
-- not be told from being offered it anew: other capitals on Sandbox options (a preset is a file, and Windows takes both for one),
-- none picked in the list of builds and outfits, where the page then offers a name of its own (offer)
local DS = { pt = P352B .. "Sandbox options", view = "sandbox", menu = "presets", name = "QAfm Held", typed = "qafm held", pics = { "02_sandbox_field", "03_sandbox_keyboard" } }
local DT = { pt = P352A .. "Traits", view = "traits", menu = "builds", name = "QAfm Build", replace = true, pics = { "06_traits_field", "07_traits_keyboard" } }
local DL = { pt = P352A .. "Looks", view = "looks", menu = "outfits", name = "QAfm Coat", pics = { "08_looks_field", "09_looks_keyboard" } }
function DS.save() return ZeD.tr("UI_ZeD_Sandbox_SavePreset") end
function DS.del() return ZeD.tr("UI_ZeD_Sandbox_DeletePreset", DS.name) end
function DS.ask() return ZeD.tr("UI_ZeD_Sandbox_AskReplace", DS.name) end
function DT.save() return ZeD.tr("UI_ZeD_Traits_SaveBuild") end
function DT.del() return ZeD.tr("UI_ZeD_Traits_DeleteBuild", DT.name) end
function DT.ask() return ZeD.tr("UI_ZeD_Traits_AskReplace", DT.name) end
function DL.save() return ZeD.tr("UI_ZeD_Looks_SaveOutfit") end
function DL.del() return ZeD.tr("UI_ZeD_Looks_DeleteOutfit", DL.name) end
function DL.ask() return ZeD.tr("UI_ZeD_Looks_AskReplaceOutfit", DL.name) end
-- those that carry the name (whatever the capitals), and all of them
local function named(all, name)
    local own = {}
    for _, n in ipairs(all) do if string.lower(n) == string.lower(name) then own[#own + 1] = n end end
    return own, all
end
local function keysOf(t)
    local all = {}
    for n, _ in pairs(t) do all[#all + 1] = tostring(n) end
    table.sort(all)
    return all
end
function DS.files()
    local all, l = {}, getSandboxPresets()
    for i = 1, (l and l:size() or 0) do all[#all + 1] = tostring(l:get(i - 1)) end
    return named(all, DS.name)
end
function DT.files() return named(keysOf(BCRC.readSaveFile()), DT.name) end
function DL.files() return named(keysOf(CharacterCreationMain.readSavedOutfitFile()), DL.name) end
-- how often the page's list has it, and the one that is picked there
local function listed(l, name)
    local n = 0
    for _, o in ipairs(l.options) do if string.lower(tostring(o)) == string.lower(name) then n = n + 1 end end
    return n, l.options[l.selected] and tostring(l.options[l.selected]) or nil
end
function DS.listed()
    local n, s = 0, sand()
    for _, p in ipairs(s.presets or {}) do if p.userDefined and string.lower(tostring(p.name)) == string.lower(DS.name) then n = n + 1 end end
    local p = s.presets[s.presetList.selected]
    return n, p and p.userDefined and tostring(p.name) or nil
end
function DT.listed() return listed(prof().savedBuilds, DT.name) end
function DL.listed() return listed(looks().savedBuilds, DL.name) end
-- none picked, so that the page offers a name of its own; and the saved one picked again
function DS.offer() end
function DT.offer() prof().savedBuilds.selected = 0 end
function DL.offer() looks().savedBuilds.selected = 0 end
function DS.pick() end
local function pickIn(l, name) for i, o in ipairs(l.options) do if tostring(o) == name then l.selected = i end end end
function DT.pick() pickIn(prof().savedBuilds, DT.name) end
function DL.pick() pickIn(looks().savedBuilds, DL.name) end
-- what is in the file, read anew
function DS.inside()
    local own = DS.files()
    if #own == 0 then return nil end
    local o = ZeD.Compat.newSandboxOptions()
    if not (o and o:loadPresetFile(own[1])) then return "not to be read" end
    return DS.opt .. " " .. tostring(o:getOptionByName(DS.opt):getValueAsString())
end
function DT.inside() return BCRC.readSaveFile()[DT.name] end
function DL.inside() return CharacterCreationMain.readSavedOutfitFile()[DL.name] end
-- every sandbox setting on the screen, by its name
local function settings()
    local o, t = ZeD.Compat.newSandboxOptions(), {}
    sand():settingsFromUI(o)
    for i = 0, o:getNumOptions() - 1 do
        local one = o:getOptionByIndex(i)
        t[one:getName()] = tostring(one:getValueAsString())
    end
    return t
end
local function apart(a, b)
    local t = {}
    for k, v in pairs(a) do if b[k] ~= v then t[#t + 1] = k .. " " .. tostring(v) .. " to " .. tostring(b[k]) end end
    table.sort(t)
    return t
end
-- the occupation and the traits on the page, as the game writes a build
local function buildNow()
    local p = prof()
    local s = p:getSelectedProf():getType():getName() .. ";"
    for _, it in ipairs(p.listboxTraitSelected.items) do
        if not it.item:isFree() then s = s .. it.item:getType():getName() .. ";" end
    end
    return s
end
-- another state on the page, so that a write shows
function DS.turn()
    local c = sand().controls[DS.opt]
    c.selected = c.selected % #c.options + 1
    if c.onChange then c.onChange(c.target, c, c.onChangeArgs and c.onChangeArgs[1], c.onChangeArgs and c.onChangeArgs[2]) end
    win():refreshDiff(true)
    DS.want = DS.opt .. " " .. tostring(settings()[DS.opt])
end
function DS.change() after(60, C(DS.turn)) end
function DT.change()
    click("Traits: Random", button("random"))
    after(100, C(function()
        for _ = 1, 10 do if buildNow() == DT.v then prof():randomizeTraits() end end      -- (the same one by chance)
        DT.want = buildNow()
        need(DT.want ~= DT.v, "set-up: Random gives other traits than the saved ones", DT.want)
    end))
end
function DL.change() click("Looks: Random", button("random")) end

local function short(s) s = tostring(s); return #s > 70 and (string.sub(s, 1, 70) .. "...") or s end
local function state(D)
    local own, all = D.files()
    local n, picked = D.listed()
    return "band " .. tostring(win().confirm) .. ", in the file: " .. (#own > 0 and table.concat(own, " and ") or "none of the name") .. " (" .. #all .. " in all), in the list " .. n .. ", picked " .. tostring(picked)
end
-- the page is there without a question
local function ready(D)
    after(60, C(function()
        if not need(up(D.view), "set-up: the page is still up", "view " .. tostring(MM.view)) then return end
        if win().confirm then win():setConfirm(false) end
    end))
end
-- the menu's row Save with the mouse, then the band with its field
local function saveRow(D)
    click(D.pt .. ", its menu", button(D.menu))
    after(60, C(function() X.menu = MM.ctx.open end))
    click(D.pt .. ", Save in its menu", menuRow(D.save))
    after(60, C(function()
        need(win().confirm == "save" and win().field:isVisible(), D.pt .. ": the menu's Save asks for a name", "menu " .. tostring(X.menu) .. ", " .. where())
        X.offered = win().field:getText()
    end))
end
local function name(which) after(100, C(function() win().field:setText(which) end)); after(200, idle) end
-- Return in the field, as the game's own text box tells it
local function enterKey() after(150, C(function() win().field.onCommandEntered(win().field) end)); after(350, idle) end
-- the question stands: its words, its answers, and nothing written yet
local function asks(D, how)
    after(250, C(function()
        local w = win()
        if not need(w.confirm == "replace", D.pt .. ", " .. how .. ": a name used already asks first", state(D)) then return end
        local no, yes, words, wrong = find(w._specs, "confirm:no"), find(w._specs, "confirm:yes"), bandWords(), bandWrong()
        check(w._bandAsk == D.ask() and string.find(words, D.name, 1, true) ~= nil and no ~= nil and yes ~= nil and yes.text == ZeD.tr("UI_ZeD_Traits_Replace")
            and no.text == getText("UI_btn_cancel") and wrong == nil,
            D.pt .. ", " .. how .. ": the question names it, with Cancel and Replace whole beside it",
            "as drawn: " .. words .. " [" .. tostring(no and no.text) .. "] [" .. tostring(yes and yes.text) .. "]" .. (wrong and (", " .. wrong) or ""))
        check(w.focusId == "confirm:no" and D.inside() == D.v, D.pt .. ", " .. how .. ": the hand is on Cancel and nothing is written while the question stands", "on " .. tostring(w.focusId) .. ", " .. short(D.inside()))
    end))
end
-- the question again, before the next way out of it
local function again() after(150, C(function() need(win().confirm == "replace", "set-up: the question again", where()) end)) end
-- back at the name as it was typed, nothing written
local function backAt(D, how, typed)
    after(300, C(function()
        local w = win()
        local text = w.field:isVisible() and w.field:getText() or nil
        check(w.confirm == "save" and text == typed, D.pt .. ", " .. how .. " goes back to the name as it was typed", "band " .. tostring(w.confirm) .. ", the field says " .. tostring(text)
            .. ", typed " .. typed .. (X.offered == typed and " (which the page offers by itself)" or (" (the page offered " .. tostring(X.offered) .. ")")))
        check(D.inside() == D.v and #(D.files()) == 1, D.pt .. ", " .. how .. " writes nothing", short(D.inside()))
        -- (on from here also when it did not: the name asked for again by the window's own call)
        if w.confirm ~= "save" then w:setConfirm("save"); note("the band was opened again by the script, to go on") end
        w.field:setText(typed)
    end))
    after(200, idle)
end
local function replaced(D, how)
    after(500, C(function()
        local own = D.files()
        local n, picked = D.listed()
        local now = D.inside()
        check(win().confirm == false and now ~= nil and now ~= D.v and (D.want == nil or now == D.want), D.pt .. ", " .. how .. ": Replace writes over it", short(D.v) .. " before, " .. short(now) .. " now" .. (D.want and (", on the page " .. short(D.want)) or ""))
        check(#own == 1 and own[1] == D.name and n == 1 and picked == D.name, D.pt .. ", " .. how .. ": there is still one", state(D))
        D.v = now
    end))
end
-- a first save asks nothing
local function firstSave(D)
    part()
    ready(D)
    after(60, C(function() need(#(D.files()) == 0, "set-up: no " .. D.name .. " there yet", state(D)) end))
    D.change()
    saveRow(D)
    name(D.name)
    click(D.pt .. ", Save", button("confirm:yes"))
    after(500, C(function()
        D.v = D.inside()
        local n, picked = D.listed()
        D.saved = check(win().confirm == false and #(D.files()) == 1 and n == 1 and picked == D.name and D.v ~= nil and (D.want == nil or D.v == D.want),
            D.pt .. ": a new name is saved with no question", state(D) .. ", " .. short(D.v) .. (D.want and (", on the page " .. short(D.want)) or ""))
    end))
end
-- the saved one goes by ZeD's own Delete
local function deleteIt(D)
    part()
    ready(D)
    after(30, C(function()
        if #(D.files()) == 0 then X.over = true; return end      -- (nothing was saved: said above)
        D.pick()
        local _, picked = D.listed()
        need(picked == D.name, "set-up: the saved one is the picked one", state(D))
    end))
    click(D.pt .. ", its menu", button(D.menu))
    after(100, C(function()
        local n = 0
        for _, it in ipairs(MM.openItems() or {}) do if type(it) == "table" and it.text and string.lower(mark(it.text)) == string.lower(D.name) then n = n + 1 end end
        check(n == 1, D.pt .. ": the menu lists it once", n .. " rows")
    end))
    click(D.pt .. ", Delete in its menu", menuRow(D.del))
    after(100, C(function() need(win().confirm == "delete", "set-up: Delete asks", where()) end))
    click(D.pt .. ", Delete", button("confirm:yes"))
    after(400, C(function() check(#(D.files()) == 0 and (D.listed()) == 0, "put back: " .. D.name .. " is deleted by ZeD's own Delete", state(D)) end))
end

-- the controller's round: Y, the D-pad to Save, A, A; B; Left to the field; A opens the keyboard; B shuts it
local function padRound(D)
    local typed = D.typed or D.name
    part()
    ready(D)
    after(30, C(function() need(D.saved, "set-up: " .. D.pt .. ": the controller's round needs the first save") end))
    D.change()
    after(150, C(function()
        rest()
        D.offer()
        if not J.on() then
            skip(D.pt .. ", controller", "controller 0 can not be stood in for (one is in use): is there " .. tostring(JoypadState.controllers[0] ~= nil) .. ", its A is " .. tostring(J.index.A))
            X.over = true
        end
    end))
    tap("A")
    waitFor(over(function() return MM.gamepad() end), 3000, C(function(met) need(met and not win().confirm and not MM.ctx.open, "set-up: a controller's first A takes the menu and presses nothing", where()) end))
    tap("Y")
    after(100, C(function() need(MM.ctx.open == D.menu, D.pt .. ", controller: Y opens the menu", "menu " .. tostring(MM.ctx.open)) end))
    steer("down", function()
        local it = MM.ctx.open and MM.dropLive()[MM.ctx.dropFocus or 1]
        return it ~= nil and it ~= false and it.text == D.save()
    end, 40, function(there) need(there, D.pt .. ", controller: the D-pad comes to Save in the menu", "menu " .. tostring(MM.ctx.open)) end)
    tap("A")
    after(100, C(function()
        need(win().confirm == "save", D.pt .. ", controller: A on Save asks for a name", where())
        X.offered = win().field:getText()
    end))
    name(typed)
    tap("A")
    asks(D, "controller")
    tap("B")
    backAt(D, "controller, B", typed)
    steer("left", function() return win().focusId == "field:band" and not MM.deskAt end, 4, function(there)
        if not check(there and find(win()._specs, "field:band") ~= nil and win().confirm == "save", D.pt .. ", controller: Left from the buttons comes to the name's field", where()) then X.over = true end
    end)
    shoot(D.pics[1])
    tap("A")
    waitFor(over(function() return ZeD.Keyboard.isVisible() end), 2500, C(function(met)
        local k = ZeD.Keyboard.instance
        X.keys = met and k.textEntryBox == win().field and J.jd.focus == k
        check(X.keys, D.pt .. ", controller: A on the field opens ZeD's keyboard on it", "up " .. tostring(met) .. ", on the name's field " .. tostring(met and k.textEntryBox == win().field)
            .. ", it has the controller " .. tostring(met and J.jd.focus == k))
        if not met then X.over = true end
    end))
    shoot(D.pics[2])
    -- a key of it, for the record: the first one replaces the name, which stands selected
    tap("A")
    after(250, C(function()
        X.after = win().field:getInternalText()
        note(D.pt .. ", controller: A on the keyboard's first key: the field said " .. typed .. ", now " .. tostring(X.after))
    end))
    tap("B")
    waitFor(over(function() return not ZeD.Keyboard.isVisible() end), 2500, idle)
    after(250, C(function()
        local w = win()
        local text = w.field:getText()
        if text ~= X.after and w.field:getInternalText() == X.after then text = X.after end       -- (the box tells its text a moment later)
        check(not ZeD.Keyboard.isVisible() and MM.gamepad() and w.confirm == "save" and w.focusId == "field:band" and text == X.after,
            D.pt .. ", controller: B on the keyboard shuts it, what was typed stays and the hand is on the field", where() .. ", the field says " .. tostring(text) .. ", the menu has the controller " .. tostring(MM.gamepad()))
        check(D.inside() == D.v and #(D.files()) == 1, D.pt .. ", controller: nothing is written by all this", short(D.inside()))
        if not MM.gamepad() then X.over = true end
    end))
    if D.replace then
        name(typed)
        steer("right", function() return win().focusId == "confirm:yes" end, 4, function(there) need(there, D.pt .. ", controller: Right goes from the field to Save", where()) end)
        tap("A")
        again()
        steer("right", function() return win().focusId == "confirm:yes" end, 2, function(there) need(there, D.pt .. ", controller: Right goes from Cancel to Replace", where()) end)
        tap("A")
        replaced(D, "controller")
    else
        tap("B")
        after(200, C(function() check(win().confirm == false and up(D.view) and D.inside() == D.v, D.pt .. ", controller: B on the name shuts the band and stays on the page", where()) end))
    end
end

-- ----------------------------------------------------------------------------
-- Sandbox options: A7, the controller, A8
-- ----------------------------------------------------------------------------
part()
goTo("sandbox", "Sandbox options")
after(100, C(function()
    local s = sand()
    S.sb = { sel = s.presetList.selected, options = ZeD.Compat.newSandboxOptions(), page = win().pageIdx }
    s:settingsFromUI(S.sb.options)
    -- the setting that tells one save from the next: the day's length, or the first list box with three choices. Its page is shown
    local best, at
    for i, p in ipairs(win():pages()) do
        for _, r in ipairs(win():rowsFor(p)) do
            if r.kind == "combo" and r.name and not win():rowDisabled(r) and #(r.control.options or {}) >= 3 and (not best or r.name == "DayLength") then best, at = r.name, i end
        end
    end
    DS.opt = best
    if need(best ~= nil, "set-up: a sandbox setting with three choices") then win().pageIdx, win().scroll = at, 0 end
end))

part()
ready(DS)
after(30, C(function()
    X.on, X.did = {}, {}
    local _, all = DS.files()
    X.were, X.vals = table.concat(all, ", "), settings()
end))
saveRow(DS)
local BAD = { "?", "*", "<", ">", "|" }
for _, c in ipairs(BAD) do
    local bad = "QAfm bad" .. c .. "x"
    name(bad)
    after(100, C(function()
        local b = find(win()._specs, "confirm:yes")
        if not (b and b.disabled) then X.on[#X.on + 1] = c end
    end))
    -- one way to press it: the band has to stay, with the name
    local function stays(how)
        after(150, C(function()
            local w = win()
            if w.confirm == "save" and w.field:getText() == bad then return end
            X.did[#X.did + 1] = c .. " by " .. how .. ": band " .. tostring(w.confirm)
            w:setConfirm(false)
            w:setConfirm("save")
            w.field:setText(bad)
        end))
        after(150, idle)
    end
    enterKey()
    stays("Return")
    click(A7 .. "Save with " .. c, button("confirm:yes"), true)
    stays("a click")
end
after(60, C(function()
    rest()
    local _, all = DS.files()
    local now, moved = table.concat(all, ", "), apart(X.vals, settings())
    check(#X.on == 0, A7 .. "with ? * < > or a bar in the name Save is off", #X.on == 0 and "off for all five" or ("on with " .. table.concat(X.on, " ")))
    check(#X.did == 0 and now == X.were and #moved == 0, A7 .. "Return and a click on Save do nothing with such a name", (#X.did == 0 and "the band stayed with the name each time" or table.concat(X.did, "; "))
        .. ", presets before: " .. (X.were ~= "" and X.were or "none") .. ", now: " .. (now ~= "" and now or "none") .. ", settings changed: " .. #moved)
end))
shoot("01_bad_name")
name("QAfm good name")
after(150, C(function()
    local w = win()
    local b = find(w._specs, "confirm:yes")
    check(w.confirm == "save" and b ~= nil and not b.disabled and bandWrong() == nil, A7 .. "a good name turns Save on again", where() .. ", Save " .. (b and (b.disabled and "off" or "on") or "is not there") .. (bandWrong() and (", " .. bandWrong()) or ""))
end))
click(A7 .. "Cancel", button("confirm:no"))
after(100, C(function() need(win().confirm == false, "set-up: Cancel shuts the band", where()) end))
part()
after(60, C(function() if S.sb and S.sb.options and MM.view == "sandbox" then sand():settingsToUI(S.sb.options); win():refreshDiff(true) end end))

firstSave(DS)
padRound(DS)

-- the read only mark, from outside
local function hold(file)
    S.turn = S.turn + 1
    S.hold, S.want, S.word, S.readAt = file, "held", nil, nil
    print("ZEDQA FILE HOLD " .. S.turn .. " " .. file)
end
local function free()
    if not S.hold then return end
    print("ZEDQA FILE FREE " .. S.turn .. " " .. S.hold)
    S.hold, S.want, S.word, S.readAt = nil, "free", nil, nil
end
-- the helper's answer to the last line, or nil: the word it was asked for ("held", "free"), or "refused ..." (its file's last line,
-- looked at four times a second)
local function answered()
    local now = getTimestampMs()
    if S.word or (S.readAt and now - S.readAt < 250) then return S.word end
    S.readAt = now
    local ok, l = pcall(function()
        local r = ZeD.Compat.fileReader(ANSWER)
        if not r then return nil end
        local last, s = nil, r:readLine()
        while s do last, s = s, r:readLine() end
        r:close()
        return last
    end)
    local n, word = nil, nil
    if ok and l then n, word = string.match(tostring(l), "^(%d+) (.+)$") end
    if n and tonumber(n) == S.turn and (word == S.want or string.find(word, "^refused")) then S.word = word end
    return S.word
end
-- every line of text that is drawn goes to X.ear: known (before) or fresh (after)
local function ears()
    X.known, X.seen, X.told, X.here, X.there = {}, {}, {}, {}, {}
    for _, n in ipairs({ "drawText", "drawTextCentre", "drawTextRight" }) do
        local real = ISUIElement[n]
        stand(ISUIElement, n, function(self, str, ...)
            if X.ear then X.ear(self, tostring(str)) end
            return real(self, str, ...)
        end)
    end
end
local function known(e, s) X.known[s], X.seen[e] = true, true end
local function fresh(e, s)
    if X.known[s] or X.told[s] then return end
    X.told[s] = true
    if #s < 12 or not string.find(s, " ", 1, true) or not string.find(s, "%a") then return end     -- (a sentence, not a number or a name)
    local at, up1 = win(), e
    for _ = 1, 6 do
        if up1 == at or up1 == nil then break end
        up1 = up1.parent
    end
    local t = (up1 == at or not X.seen[e]) and X.here or X.there
    t[#t + 1] = s
end
part()
ready(DS)
after(30, C(function()
    if not need(DS.saved, "set-up: " .. A8 .. "the held file needs the first save") then return end
    -- (the file's own settings on the screen first: what the page says of them is known then, should Replace bring them back)
    sand():onPresetChange()
    win():refreshDiff(true)
    rest()
    ears()
    X.ear = known
end))
after(700, idle)
DS.change()
after(700, C(function() local _, picked = DS.listed(); need(picked == DS.name, "set-up: the saved preset is the picked one", state(DS)) end))
saveRow(DS)
name(DS.name)
click(A8 .. "Save", button("confirm:yes"))
after(200, C(function()
    need(win().confirm == "replace" and DS.inside() == DS.v, "set-up: " .. A8 .. "the question", state(DS))
    if X.over then return end
    hold(DS.name .. ".cfg")
end))
waitFor(over(function() return answered() ~= nil end), 15000, C(function()
    if S.word ~= "held" then
        skip(A8 .. "a preset whose file can not be written", S.word and ("the helper answered: " .. S.word) or "no answer from fm_hold_file.ps1: it has to run beside the game, on this test folder")
        X.over = true
        return
    end
    X.vals = settings()
end))
click(A8 .. "Replace", button("confirm:yes"), false, function() X.ear = nil end)
after(60, C(rest))
after(300, C(function() X.ear = fresh end))
after(1200, C(function()
    X.ear = nil
    local now, moved = DS.inside(), apart(X.vals, settings())
    if not need(now == DS.v, "set-up: " .. A8 .. "the file is held, so Replace can not write it", short(DS.v) .. " before, " .. short(now) .. " now") then return end
    check(#moved == 0, A8 .. "after a Replace that can not write, the settings on the screen stay", #moved == 0 and (DS.want .. " still on the screen, " .. now .. " in the file") or (#moved .. " went to others: " .. short(table.concat(moved, "; "))))
    local words = table.concat(X.here, " / ")
    if #X.here == 0 and #X.there > 0 then
        skip(A8 .. "a Replace that can not write says so", "new words came up outside the window, to be read in the picture: " .. table.concat(X.there, " / "))
    else
        -- (the sentence is known since the first run of Dec 24: it stands in the band at the window's foot, and the picture shows it)
        local said, band = ZeD.tr("UI_ZeD_Sandbox_SaveFailed"), tostring(win()._bandAsk)
        if #X.here == 0 and said ~= "UI_ZeD_Sandbox_SaveFailed" and string.find(band, said, 1, true) then X.here[1] = said; words = said .. " (in the band at the foot)" end
        check(#X.here > 0, A8 .. "a Replace that can not write says so", #X.here > 0 and ("new on the screen: " .. words) or ("no new sentence on the screen; " .. where() .. ", the band says " .. tostring(win()._bandAsk)))
    end
end))
shoot("04_not_written")
after(60, function() free() end)               -- (whatever became of the part)
waitFor(function() return S.dead or S.turn == 0 or answered() ~= nil end, 5000, C(function()
    X.free = S.word == "free"
    -- the question again: still up, or asked for by the window's own calls. The settings changed anew when they went back
    if DS.want ~= DS.opt .. " " .. tostring(settings()[DS.opt]) then DS.turn() end
    local w = win()
    if w.confirm ~= "replace" then
        if w.confirm then w:setConfirm(false) end
        w:setConfirm("save")
        w.field:setText(DS.name)
        w:commitText()
    end
end))
again()
click(A8 .. "Replace, the file free again", button("confirm:yes"))
after(500, C(function()
    local now = DS.inside()
    if now == DS.v and not X.free then skip(A8 .. "once the file can be written again Replace writes it", "the helper did not say that the mark is off"); return end
    check(now == DS.want and win().confirm == false and #(DS.files()) == 1, A8 .. "once the file can be written again Replace writes it", short(DS.v) .. " before, " .. short(now) .. " now; " .. state(DS))
    DS.v = now
end))
deleteIt(DS)
local function sandBack()
    if not S.sb then return end
    local s = sand()
    s.presetList.selected = math.min(S.sb.sel, #s.presets)
    s:onPresetChange()
    if S.sb.options then s:settingsToUI(S.sb.options) end
    local w = MM.root.sandWin
    w.pageIdx, w.scroll = S.sb.page, 0
    w:refreshDiff(true)
    S.sb = nil
end
part()
after(100, function() if not S.dead then sandBack() end end)

-- ----------------------------------------------------------------------------
-- Traits: the mouse and Escape, then the controller
-- ----------------------------------------------------------------------------
part()
goTo("traits", "Traits")
firstSave(DT)
part()
ready(DT)
after(30, C(function() need(DT.saved, "set-up: " .. DT.pt .. ": the second save needs the first") end))
DT.change()
after(60, C(DT.offer))
saveRow(DT)
name(DT.name)
click(DT.pt .. ", Save", button("confirm:yes"))
asks(DT, "the same name")
shoot("05_traits_replace")
click(DT.pt .. ", Cancel", button("confirm:no"))
backAt(DT, "Cancel", DT.name)
enterKey()
again()
escape()
backAt(DT, "Escape", DT.name)
enterKey()
again()
click(DT.pt .. ", Replace", button("confirm:yes"))
replaced(DT, "the mouse")
padRound(DT)
deleteIt(DT)

-- ----------------------------------------------------------------------------
-- Looks: the controller (the mouse's round is in fm_answers.lua)
-- ----------------------------------------------------------------------------
part()
goTo("looks", "Looks")
firstSave(DL)
padRound(DL)
deleteIt(DL)
part()
goHome()

-- ----------------------------------------------------------------------------
-- A9: a file switched off, while ZeD picks holds another mod's old copy of it
-- ----------------------------------------------------------------------------
local E, PK = ZEDQA_HELD, ZeD.ModPicks
local EMPTY = "-- ZeD picks: this file is switched off in the Mods screen (Files tab). The mod's own copy is untouched."      -- (ZeD_ModPicks.lua's own line)
local function heard(text)
    text = string.lower(text)
    for t, _ in pairs(X.lines or {}) do if string.find(string.lower(t), text, 1, true) then return true end end
    return false
end
-- ZeD_ModPicks.lua loaded again, as after a restart: its next question reads ZeD_picks.txt anew (the mend of A9 is in that reading)
local PICKS = "/mods/ZeD-UI/42/media/lua/client/ZeD/ZeD_ModPicks.lua"
local function readAnew()
    local was = PK.setOff
    local ok, e = pcall(reloadLuaFile, getMyDocumentFolder() .. PICKS)
    if ok and ZeD.ModPicks == PK and PK.setOff ~= was then return true, "loaded again" end
    return false, "ZeD_ModPicks.lua was not loaded again: " .. tostring(e or "the same code as before")
end
-- what the card says of the file: which of the three sentences was drawn, and all its sentences. The mended words need not be the
-- old copy's of today: what is asked is that the empty copy is not named, and that something is said
local function told()
    local by = MM.root.modsWin
    local empty = heard(by:emptyWhy(E.B, { X.path })) or heard(ZeD.tr("UI_ZeD_Mods_FileOffNow", X.nameB)) or heard(ZeD.tr("UI_ZeD_Mods_FileOffNow", ZeD.ModScan.modName(E.B)))
    local held = heard(by:heldWhy({ X.path }))
    local t = {}
    for l, _ in pairs(X.lines or {}) do if #l > 40 and string.find(l, " ", 1, true) then t[#t + 1] = l end end
    table.sort(t)
    X.said = #t
    return empty, held, "the empty copy is named: " .. tostring(empty) .. ", the old copy is named: " .. tostring(held) .. "; drawn there: " .. (#t > 0 and table.concat(t, " / ") or "no sentence")
end
local function modTab(id, tab)
    after(600, C(function()
        local w = win()
        w._lastClick, w.fsel, w.msel, w.dscroll, w.fileSel = nil, nil, nil, 0, nil
        local h = find(w._hits, "mods:row:" .. id)
        if h and h.fn then h.fn() else w:clickRow(ModSelector.instance.model.mods[id]) end
    end))
    after(250, C(function()
        local w = win()
        local h = find(w._hits, "mods:dtab:" .. tab)
        if need(w.sel == id and h ~= nil and h.fn ~= nil, "set-up: the tab " .. tab .. " of " .. id .. " takes a press", "picked " .. tostring(w.sel)) then h.fn() end
    end))
    after(250, C(function()
        if tab ~= "files" then return end
        local w, row = win(), nil
        for i, f in ipairs(ZeD.ModFiles.files(id)) do if string.lower(f.path) == string.lower(X.path) then row = i end end
        local h = row and find(w._hits, "mods:mfile:" .. row)
        if need(h ~= nil and h.fn ~= nil, "set-up: the file's row in the Files tab of " .. id .. " takes a press", "row " .. tostring(row)) then h.fn() end
    end))
    after(300, function() X.lines = {} end)
    after(400, idle)
end
part()
after(60, C(function()
    local why
    if not (E and E.A and PK and PK.setOff and PK.heldOld and PK.emptyFor and ZeD.ModScan and ZeD.ModFiles and ZeD.ModSettings and MM.root.modsWin.emptyWhy) then
        why = "the mods of fm_queue_mods.txt are not on (start the run with -ModFolders fm_queue_mods.txt), or this ZeD has no such card"
    elseif PK.canWrite() then
        why = "this game still lets a mod write another's files, so no old copy can be left over (it is a point of 42.23)"
    elseif ZeDQA_HELD_COPY ~= "old" then
        why = "the copy that ran is " .. tostring(ZeDQA_HELD_COPY) .. " and not the old one in ZeD picks: the mods are not in the list's order"
    end
    if why then skip(A9 .. "a file switched off while ZeD picks holds an old copy", why); X.over = true; return end
    MM.act.mods()
end))
waitFor(over(function()
    local w = MM.root.modsWin
    return MM.view == "mods" and w:isVisible() and w.page == "list" and #(ModSelector.instance.model.sortedMods or {}) > 0 and find(w._specs, "accept") ~= nil
end), 20000, C(function(met)
    if not need(met, "set-up: the Mods screen is up", "view " .. tostring(MM.view)) then return end
    local w = win()
    if w:simple() then stand(w, "simple", function() return false end) end
    stand(w, "filter", "all")
    stand(w, "hideInc", false)
    stand(w, "dtab", "about")
    w._view, w._rowsC = nil, nil
    X.lines = {}
    local real = w.paneText
    stand(w, "paneText", function(self, text, ...)
        X.lines[tostring(text)] = true
        return real(self, text, ...)
    end)
end))
waitFor(over(function() return ZeD.ModScan.res ~= nil and ZeD.ModScan.res.done == true end), 20000, C(function(met)
    if not need(met, "set-up: the Mods screen has looked for conflicts") then return end
    for _, e in ipairs(ZeD.ModScan.forMod(E.A)) do
        if e.kind == "file" and e.loser == E.A and e.winner == E.B then X.path = e.things[1] end
    end
    if not need(X.path ~= nil, "set-up: ZeD found the two mods' file as a conflict") then return end
    X.nameB = ModSelector.instance.model.mods[E.B].name
    S.off = { path = X.path, held = PK.held()[X.path] }
    local n = PK.setOff(E.B, { X.path }, true)
    local off = PK.offOf(X.path)
    local again, why = readAnew()
    local copy = table.concat(PK.lines(PK.HELPER, X.path) or {}, " ")
    ZeD.ModScan.dirtyCounts()
    win():dirty()
    need(n == 1 and off == E.B and again and PK.held()[X.path] == true and PK.helperOn() and copy ~= "" and not string.find(copy, EMPTY, 1, true),
        "set-up: the winning mod's file is switched off, ZeD picks is on and holds an old copy, and ZeD has read its list of picks anew",
        "changed " .. tostring(n) .. ", off for " .. tostring(off) .. ", " .. why .. ", now off for " .. tostring(PK.offOf(X.path)) .. ", held " .. tostring(PK.held()[X.path])
            .. ", ZeD picks on " .. tostring(PK.helperOn()) .. ", its copy: " .. short(copy))
end))
modTab(E and E.A or "", "files")
after(60, C(function()
    local empty, held, words = told()
    check(not empty and X.said > 0 and win().fileSel ~= nil, A9 .. "the losing mod's Files tab does not say that the empty copy runs, while ZeD picks holds an old one", words)
    if not held then note("the card does not name the old copy with today's words: read the picture 10_files_loser") end
end))
shoot("10_files_loser")
modTab(E and E.B or "", "files")
after(60, C(function()
    local empty, held, words = told()
    check(not empty and X.said > 0 and win().fileSel ~= nil, A9 .. "the Files tab of the mod whose file is off does not say so either", words)
    if not held then note("the card does not name the old copy with today's words: read the picture 11_files_winner") end
end))
shoot("11_files_winner")
modTab(E and E.A or "", "conflicts")
after(60, C(function()
    local empty, held, words = told()
    check(not empty and X.said > 0, A9 .. "nor does the losing mod's Conflicts card", words)
end))
-- with the empty copy in ZeD picks (in memory only) the same tabs have to say it: the check above can tell the two apart
after(60, C(function()
    local real, want = ZeD.ModSettings.readLines, string.lower(X.path)
    stand(ZeD.ModSettings, "readLines", function(id, path, ...)
        if id == PK.HELPER and string.lower(tostring(path)) == want then return { EMPTY } end
        return real(id, path, ...)
    end)
    local again, why = readAnew()       -- (the switch is still in ZeD_picks.txt, and holds now that the copy is the empty one)
    ZeD.ModScan.dirtyCounts()
    win():dirty()
    need(again and PK.offOf(X.path) == E.B, "set-up: with the empty copy there (stood in for) the file counts as switched off", why .. ", off for " .. tostring(PK.offOf(X.path)))
end))
modTab(E and E.A or "", "files")
after(60, C(function()
    local empty, held, words = told()
    check(empty and not held, A9 .. "with the empty copy there (stood in for) the losing mod's Files tab does say that the empty one runs", words)
end))
modTab(E and E.B or "", "files")
after(60, C(function()
    local empty, held, words = told()
    check(empty and not held, A9 .. "with the empty copy there (stood in for) the Files tab of the mod whose file is off does say so", words)
end))
local function picksBack()
    if not S.off then return end
    local o = S.off
    S.off = nil
    PK.setOff(E.B, { o.path }, false)
    PK.held()[o.path] = o.held
    PK.commit({}, {})
    PK.reset()
    ZeD.ModScan.dirtyCounts()
    if PK.offOf(o.path) ~= nil or PK.held()[o.path] ~= o.held then check(false, "put back: ZeD's list of picks") end
end
part()
after(100, function()
    if S.dead then return end
    picksBack()
    local w = MM.root.modsWin
    w._view, w._rowsC, w.fileSel = nil, nil, nil
    toMain()
end)

-- ----------------------------------------------------------------------------
-- Everything as it was, and the count (also when the time ran out)
-- ----------------------------------------------------------------------------
S.tail = #S.stages + 1
after(100, function()
    P.down = false
    free()
    X = {}
    if S.dead then return end
    J.off()
    putBack()
    picksBack()
    MM.forceGamepad, MM.ctx.open = S.padWas, nil
    local w = win()
    if w and w.confirm and w.setConfirm then w:setConfirm(false) end
end)
after(1500, function()                  -- (time for the helper to take the mark off, when the run ended in the middle of it)
    if S.dead then return end
    -- what is left of the preset, the build and the outfit, by the game's own calls
    local left = {}
    for _, n in ipairs((DS.files())) do deleteSandboxPreset(n); left[#left + 1] = n; if sand() then sand():loadPresets() end end
    for _, one in ipairs({ { DT, BCRC.readSaveFile, BCRC.writeSaveFile, prof() }, { DL, CharacterCreationMain.readSavedOutfitFile, CharacterCreationMain.writeSaveFile, looks() } }) do
        local own = one[1].files()
        if #own > 0 then
            local b = one[2]()
            for _, n in ipairs(own) do b[n] = nil; left[#left + 1] = n end
            one[3](b)
            if one[4] then one[4].savedBuilds.options, one[4].savedBuilds.selected = keysOf(b), 0 end
        end
    end
    if #left > 0 then note("deleted by the game's own calls, as ZeD's Delete did not come to it: " .. table.concat(left, ", ")) end
    sandBack()
end)
goHome()
after(500, function()
    if S.dead then return end
    P.off()
    if S.size and ZeD.currentSize ~= S.size then ZeD.applyTheme(ZeD.currentBase, ZeD.currentAccent, S.size) end
    local z = MM._life and MM._life.zap
    if z then z.nextAt = 0 end
    if S.nag then getCore():setModsPopupDone(false) end
end)
waitFor(function() return S.dead or deskUp() end, 5000, idle)
after(500, function()
    if not S.dead then
        local n = #(DS.files()) + #(DT.files()) + #(DL.files())
        check(MM.view == "main" and deskUp() and n == 0 and ZeD.currentSize == S.size and P.was == nil and J.was == nil and S.hold == nil,
            "put back: the main window, the text size, the mouse and the controller, nothing of the script's left in the lists", "view " .. tostring(MM.view) .. ", text " .. tostring(ZeD.currentSize) .. ", left " .. n)
        note("to look at in the test's own game folder: the folder Sandbox Presets holds no file whose name starts with QAfm")
        note(S.pics .. " pictures of " .. PICS .. ", " .. SIZE .. ", " .. S.skip .. " skipped")
    end
    if S.errs then note("Lua errors while it ran: " .. (getLuaDebuggerErrorCount() - S.errs) .. " lines in the game's list (A8's file that can not be written is one of the game's own, in its console)") end
    note(math.floor((getTimestampMs() - S.start) / 1000) .. " s")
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
        check(false, "set-up: out of time at stage " .. S.si .. " of " .. #S.stages .. ", on to the put-back", "view " .. tostring(MM.view))
        S.si, S.t0 = S.tail, nil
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
    if not ok then X.over = true; check(false, "stage " .. (S.si - 1) .. " ran without an error", e) end
end
Events.OnFETick.Add(tick)
say("start (" .. #S.stages .. " stages, " .. SIZE .. ")")
