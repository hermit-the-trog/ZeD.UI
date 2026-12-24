-- ZeDUI/tools/qa/fm_left.lua  (Dec 23 2026, QA; tag fm_left): MAIN MENU ONLY. What was left to press of punch 345 at the
-- main menu, and menu2-3 in the Lua console's scratchpad. Both builds, once and unattended; no character, no kit.
-- Start it with -Menu, as fm_menu.lua: stage_branch_run.ps1 -Menu -Manifest fm_left.txt.
--
-- PUNCH 345, "Restart the game to apply" in Options (ten rounds, each from Options opened afresh). B, Escape, the close box,
-- a pick from the menu bar and Options picked again are all its OK. In each round the size of vehicle textures is
-- changed (the game answers Apply with the note), in most of them the font size too (the game then has to load its Lua
-- again, and holds that back until the note is answered).
--   Apply under Back's question, then B, the close box, Escape: Options closes, the new value stays, the reload is asked for.
--     Before: the note only went away, Options stayed up and the reload was lost.
--   The band's Apply, then B, the close box, Escape: Options stays up, as Apply leaves it, and the reload is asked for.
--     Before: the reload was lost.
--   The band's Apply, then File > Load Game with the mouse: with the texture size alone Load Game opens (a player saw the same
--     before the mend, with the note left standing behind; it shows that the note's OK does not hold the move up). With the
--     font size too the main window comes and the reload is asked for once the row is let go, not before. Before: Load
--     Game opened and the reload was lost.
--   The band's Apply, then Settings > Options with the mouse: Options stays, the reload is asked for. Before: it was lost.
-- HOW IT IS PRESSED: B and Escape through the game's own MainScreen handlers. The mouse by standing in for its place and
-- its left button only, a third of a second each way; the desk's pointer and the window's close box do the rest.
-- THE RELOAD ITSELF IS STOPPED, as a real one ends this script and the runner's request to quit with it. What ZeD does is
-- real to the last call: the game's options screen asks with getCore():DelayResetLua(which mods, why), which only writes the
-- two words down in the game's core, and the game acts on them at the end of the same frame, after OnFETick. This script
-- reads the two words on OnFETick (with the game's debug functions, as ZeD's console reads its fields), notes them and the
-- frame, and asks again with nothing in place of them, so the game has nothing to act on. Tried first with words of its own: if
-- they cannot be read or taken back, the rounds with the font size are left out and the script says FAIL set-up.
--
-- MENU2-3, one failed run in the scratchpad is one error in the console's log, not two: `local t = nil; t.x = 1` typed and
-- run. The run adds its row at once, the game's own list of errors tells of the same error a moment later. One row and
-- a count of one after the first run, still one row, x2 and a count of two after the second. Before: two rows and a count of
-- two, then of four. The game has no console at the main menu, so ZeD's is opened by stand-ins (as in fm_menu.lua) and
-- fed by this script on every frame, as its own frame does in a game. The error is a real one, and so is the game's list.
--
-- PUTS BACK: the two settings (and saves them), the mouse, the controller flag, the console's files and lists, the main
-- window. ONE PICTURE: zqa_fm_left_1_console_x2 (the log after both runs).
local TAG = "fm_left"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local MM = ZeD and ZeD.MainMenu
if getPlayer() ~= nil or not (MM and MM.act and MM.openItems and ZeD_MMOptions and ZeD.MouseTick and MainScreen and MainScreen.instance) then
    say("FAIL set-up: the main menu with ZeD-GUI on"); say("VERDICT FAIL 1"); say("DONE")
    return
end
local S = { pass = 0, fail = 0, frames = 0, stages = {}, si = 1, maxMs = 220000, start = getTimestampMs(), stands = {} }
local X = {}          -- the round that runs: X.over says it is left out from here on
local H, G, P = {}, { asks = {}, ready = false }, { x = 0, y = 0, down = false }

local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. (detail ~= nil and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function note(s) say("NOTE " .. tostring(s)) end
-- a set-up: silent when it is there; when it is not, a failing line, and the rest of the round is left out
local function need(ok, what, detail)
    if ok then return true end
    check(false, what, detail)
    X.over = true
    return false
end
-- after(ms, fn): fn once that time has passed and three frames were drawn; waitFor(cond, most, fn): fn(met) as soon as
-- the condition holds, or when its time is up; C: a stage that is left out when the round's set-up failed
local function after(ms, fn) S.stages[#S.stages + 1] = { ms = ms, fn = fn } end
local function waitFor(cond, most, fn) S.stages[#S.stages + 1] = { ms = most, cond = cond, fn = fn } end
local function C(fn) return function(met) if not (S.dead or X.over) then fn(met) end end end
local function over(cond) return function() return S.dead or X.over or cond() end end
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
-- The game's request for a reload: its two words, read and taken back before the game acts on them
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
    G.asks[#G.asks + 1] = { mods = tostring(mods), why = tostring(why), frame = S.frames }
end
function G.words()
    if #G.asks == 0 then return "no reload asked for" end
    local t = {}
    for i, a in ipairs(G.asks) do t[i] = a.why .. " (mods " .. a.mods .. ")" end
    return "reload asked for: " .. table.concat(t, ", ")
end
-- tried once with words of its own
function G.try()
    G.drop()                         -- (does the game take nothing for the two words? If not, this fails and none is ever asked for)
    if not G.find() then return "the core's two fields were not found" end
    if getClassFieldVal(getCore(), G.mods) ~= nil then G.mods = nil; return "the first field cannot be read" end
    getCore():DelayResetLua("default", "zqa_fm_left")
    G.asks = {}
    local ok, e = pcall(G.take)
    G.drop()
    local a = G.asks[1]
    G.asks = {}
    if not ok then return tostring(e) end
    if not (a and a.mods == "default" and a.why == "zqa_fm_left") then return "read as " .. (a and (a.mods .. ", " .. a.why) or "nothing") end
    if getClassFieldVal(getCore(), G.mods) ~= nil then return "it was not taken back" end
    G.ready = true
    return nil
end

-- ----------------------------------------------------------------------------
-- The mouse: its place and its left button, stood in for between P.on and P.off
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
-- a click at the place where() gives (nil and why when there is none): there, down, up, a third of a second each, as
-- the interface looks at the mouse ten times a second
local function click(what, where)
    after(80, C(function()
        local x, y = where()
        if not need(x, "set-up: " .. what .. " is there to be clicked", y) then return end
        P.on()
        P.x, P.y, P.down = math.floor(x), math.floor(y), false
    end))
    after(330, C(function() P.down = true end))
    after(330, C(function() P.down = false; X.let = S.frames end))
end

-- ----------------------------------------------------------------------------
-- Small helpers
-- ----------------------------------------------------------------------------
local function ms() return MainScreen.instance end
local function win() return MM.root and MM.root.optsWin end
local function opts() return ms().mainOptions end
function H.tex() return getCore():getOptionMaxVehicleTextureSize() end
function H.font() return getCore():getOptionFontSize() end
function H.set(name, v)
    for _, g in ipairs(opts().gameOptions.options) do
        if g.name == name then
            g.control.selected = v
            opts().gameOptions.changed = true
            return true
        end
    end
    return false
end
function H.spec(w, id) for _, s in ipairs((w and w._specs) or {}) do if s.id == id then return s end end return nil end
function H.press(w, id)
    local s = H.spec(w, id)
    if s and s.fn and not s.disabled then s.fn(); return true end
    return false
end
function H.words()
    local w = win()
    return "view " .. tostring(MM.view) .. ", question " .. tostring(w and w.confirm)
        .. ((w and MM.view == "options") and (", counted as changed " .. tostring(w:changedCount())) or "") .. ", texture size " .. tostring(H.tex()) .. " (was " .. tostring(S.tex) .. "), font size " .. tostring(H.font()) .. " (was " .. tostring(S.font) .. "), " .. G.words()
end
function H.main()
    if MM.view ~= "main" then MM.leaveRun(function() MM.showView("main") end) end
end
-- the two settings as they were, in the game and on its options screen
function H.values()
    if S.tex and H.tex() ~= S.tex then getCore():setOptionMaxVehicleTextureSize(S.tex) end
    if S.font and H.font() ~= S.font then getCore():setOptionFontSize(S.font) end
    local o = opts()
    -- (these two go with the reload that this script stops; ZeD reads the first when Options closes)
    o.resetLua, o.restartRequired = false, false
    o.gameOptions.changed = false
    o:toUI()
end
-- nothing left of the round before
function H.clean()
    P.off()
    MM.forceGamepad = S.pad0
    MM.ctx.open = nil
    local w = win()
    if w and w.confirm then w:setConfirm(false) end
    pcall(G.take)
    if S.tex then H.values() end
    H.main()
    G.asks = {}
end

-- ----------------------------------------------------------------------------
-- The ways to answer the note
-- ----------------------------------------------------------------------------
-- a menu bar title, and the row of its pull-down that runs fn
local function title(key)
    return function()
        for _, h in ipairs((MM.root.bar and MM.root.bar._hits) or {}) do
            if h.id == "menu:" .. key then return h.x + h.w / 2, h.y + h.h / 2 end
        end
        return nil, "no title " .. key
    end
end
local function rowOf(key, fn)
    return function()
        if MM.ctx.open ~= key then return nil, "the menu that is open: " .. tostring(MM.ctx.open) end
        for i, it in ipairs(MM.openItems() or {}) do
            if type(it) == "table" and it.fn == fn and not it.disabled then
                for _, h in ipairs(MM.root.drop._hits or {}) do
                    if h.id == "drop:" .. key .. ":" .. i and not h.disabled then return h.x + h.w / 2, h.y + h.h / 2 end
                end
                return nil, "row " .. i .. " is not drawn"
            end
        end
        return nil, "no such row"
    end
end
local function menu(key, name, fn)
    click("the title over " .. name, title(key))
    after(330, C(function()
        need(MM.ctx.open == key and win().confirm == "restart" and #G.asks == 0, "set-up: the menu is open, the note still up, no reload asked for yet",
            "menu " .. tostring(MM.ctx.open) .. ", " .. H.words())
    end))
    click(name, rowOf(key, fn))
end
local HOW = {
    b = function()
        after(60, C(function() MM.forceGamepad = true end))
        after(150, C(function() X.let = S.frames; ms():onJoypadDown(Joypad.BButton, nil) end))
        after(150, C(function() MM.forceGamepad = S.pad0 end))
    end,
    escape = function() after(150, C(function() X.let = S.frames; ms():onKeyRelease(Keyboard.KEY_ESCAPE) end)) end,
    close = function()
        click("the close box", function()
            local w = win()
            local r = w and w.closeRect and w:closeRect()
            if not r then return nil, "Options has no close box" end
            return w:getAbsoluteX() + r.x + r.w / 2, w:getAbsoluteY() + r.y + r.h / 2
        end)
    end,
    load = function() menu("file", "Load Game", MM.act.load) end,
    again = function() menu("settings", "Options", MM.act.options) end,
}

-- One round. r.how: the way above; r.closes: Apply under Back's question, else the band's Apply; r.font: the font size too;
-- r.view: the view that has to be up after; r.what: the check's words
local function round(r)
    after(60, function()
        X = { over = S.dead or (r.font and not G.ready) }
        if S.dead then return end
        H.clean()
        if not X.over then MM.openOptions() end
    end)
    waitFor(over(function() return MM.view == "options" and win() ~= nil and win():isVisible() and H.spec(win(), "apply") ~= nil end), 6000, C(function(met)
        if not need(met and not win().confirm and win():changedCount() == 0, "set-up: Options is up with nothing changed", H.words()) then return end
        local ok = H.set("maxVehicleTextureSize", S.tex2)
        if r.font then ok = H.set("fontSize", S.font2) and ok end
        need(ok, "set-up: the settings are on the game's options screen")
    end))
    after(250, C(function()
        need(win():changedCount() >= 1 and H.press(win(), r.closes and "back" or "apply"), "set-up: the change is counted and " .. (r.closes and "Back" or "Apply") .. " is pressed", H.words())
    end))
    if r.closes then
        after(250, C(function() need(win().confirm == "back" and H.press(win(), "confirm:apply"), "set-up: Back asks, and Apply is picked there", H.words()) end))
    end
    after(500, C(function()
        need(MM.view == "options" and win().confirm == "restart" and H.tex() == S.tex2 and H.font() == (r.font and S.font2 or S.font) and #G.asks == 0,
            "set-up: the restart note is up, the new value is in, and no reload is asked for yet", H.words())
    end))
    HOW[r.how]()
    waitFor(over(function() return not win().confirm and MM.view == r.view and (not r.font or #G.asks > 0) end), 2500, C(function() end))
    after(400, C(function()
        local a, w = G.asks[1], win()
        -- the reload: only with the font size, once, for the reason the game's own screen gives, and not before the press
        local why = (r.view == "options") and "optionsChangedApplied" or "optionsChangedAccepted"
        local good
        if r.font then good = #G.asks == 1 and a.mods == "default" and a.why == why and X.let ~= nil and a.frame >= X.let else good = #G.asks == 0 end
        check(good and not w.confirm and MM.view == r.view and w:isVisible() == (r.view == "options") and (r.view ~= "options" or w:changedCount() == 0)
            and H.tex() == S.tex2 and H.font() == (r.font and S.font2 or S.font),
            "punch 345 " .. r.what, H.words() .. (a and X.let and (", " .. (a.frame - X.let) .. " frames after the press") or ""))
        P.off()
    end))
end

-- ----------------------------------------------------------------------------
-- The desk up, what is there now, and the try of the request
-- ----------------------------------------------------------------------------
local function deskUp()
    local m = ms()
    return m ~= nil and MM.root ~= nil and MM.isUp(m) and not MM.waking and not MM.poweringOn() and not MM.powerOff and (m.delay or 0) <= 0
        and MM.root:isVisible() and not (ZeD.Safe and ZeD.Safe.on and ZeD.Safe.on())
end
waitFor(deskUp, 30000, function() end)
after(1500, function() end)             -- (it may only have begun to wake: asked again after a moment)
waitFor(deskUp, 30000, function(met)
    S.pad0, S.errs = MM.forceGamepad, getLuaDebuggerErrorCount()
    if not (met and win() and opts() and MM.hasSaves()) then
        S.dead = true
        check(false, "set-up: the main menu's desk is up, and there is a save to load", "view " .. tostring(MM.view) .. ", waking " .. tostring(MM.waking) .. ", saves " .. tostring(MM.hasSaves()))
        return
    end
    S.tex, S.font = H.tex(), H.font()
    S.tex2 = S.tex == 1 and 2 or 1
    S.font2 = S.font == 2 and 3 or 2     -- (19 px and 26 px: ZeD's own scale is the same at both)
    local ok, why = pcall(G.try)
    if not ok then pcall(G.drop) end
    if not check(ok and why == nil, "set-up: the game's request for a reload can be read and taken back", ok and (why or "read, taken back") or why) then
        G.mods, G.ready = nil, false
        note("the rounds with the font size are left out: a reload would end this script")
    end
    H.main()
end)

round({ how = "b", closes = true, view = "main", what = "B at the restart note after Back's Apply closes Options, and the new value stays" })
round({ how = "b", closes = true, font = true, view = "main", what = "the same with a new font size: the reload the note held back is asked for" })
round({ how = "close", closes = true, font = true, view = "main", what = "the close box there closes Options too, the value stays, the reload is asked for" })
round({ how = "escape", closes = true, font = true, view = "main", what = "Escape there closes Options too, the value stays, the reload is asked for" })
round({ how = "b", font = true, view = "options", what = "B at the note after the band's Apply leaves Options up, and the reload is asked for" })
round({ how = "close", font = true, view = "options", what = "the close box at that note leaves Options up, and the reload is asked for" })
round({ how = "escape", font = true, view = "options", what = "Escape at that note leaves Options up, and the reload is asked for" })
round({ how = "load", view = "load", what = "File > Load Game at the note goes on to Load Game, and the new value stays" })
round({ how = "load", font = true, view = "main", what = "File > Load Game at the note with a new font size: the main window, and the reload comes after the move" })
round({ how = "again", font = true, view = "options", what = "Settings > Options at the note leaves Options up, and the reload is asked for" })

-- ----------------------------------------------------------------------------
-- menu2-3: one failed run in the scratchpad is one error
-- ----------------------------------------------------------------------------
local DC, CS, L, cw
-- a press on the key cap or band button of this id, at its middle
function H.tap(list, id)
    for _, r in ipairs(list or {}) do
        if r.id == id then
            local x, y = math.floor(r.x + r.w / 2), math.floor(r.y + r.h / 2)
            cw:onMouseDown(x, y)
            cw:onMouseUp(x, y)
            return true
        end
    end
    return false
end
function H.consoleAway()
    if not S.con then return end
    S.con, S.feed = nil, nil
    if DC.win then DC.win:close(true) end
    putBack()
    L.reset()
    CS.rev = CS.rev + 1
end
-- the error rows: the failed runs' own (told by the run, or by the game under the run's function), and any other
function H.rows()
    local own, other, n, t = {}, 0, 0, {}
    for i = L.first, L.last do
        local r = L.rows[i]
        if r and r.kind == "error" then
            local mine = r.msg == X.msg
            for _, s in ipairs(r.stack or {}) do if string.find(s, ").console(", 1, true) or string.find(s, "function: console ", 1, true) then mine = true end end
            if mine then own[#own + 1] = r; n = n + (r.n or 1) else other = other + (r.n or 1) end
            t[#t + 1] = "'" .. tostring(r.msg) .. "' x" .. tostring(r.n) .. " from " .. tostring(L.modName(r.mod)) .. " " .. L.srcOf(r)
                .. " (told by the run " .. tostring(r.nRun or 0) .. ", by the game's list " .. tostring(r.nF11 or 0) .. ")"
        end
    end
    return own, n, other, #t .. " error rows, count " .. tostring(L.errTotal) .. ": " .. table.concat(t, "; ")
end
-- the script typed and run, and the wait for the game's list to tell of it
local function failRun(nth)
    after(200, C(function()
        local text = "local t = nil; t.x = 1"
        cw.pad:setText(text)
        X.seen = getLuaDebuggerErrorCount()
        S.feed = true
    end))
    after(200, C(function()
        if not need(cw:padText() == "local t = nil; t.x = 1" and H.tap(cw._bandRects, "run"), "menu2-3 set-up: the script is in the box, and Run in the band", cw:padText()) then return end
        for i = L.last, L.first, -1 do
            local r = L.rows[i]
            if not X.msg and r and r.kind == "error" and (r.nRun or 0) > 0 then X.msg = r.msg end
        end
        need(X.msg, "menu2-3 set-up: the failed run leaves an error in the log", tostring(L.last - L.first + 1) .. " rows")
    end))
    waitFor(over(function() return (L._f11Seen or 0) > X.seen end), 4000, C(function(met)
        need(met, "menu2-3 set-up: the game's own list of errors tells of the run too", "the list's count " .. tostring(getLuaDebuggerErrorCount()) .. ", before the run " .. tostring(X.seen))
    end))
    after(1200, C(function()              -- (the list is read twice a second; an error counts as told 0.3 s after its last line)
        local own, n, other, words = H.rows()
        local r = own[1]
        check(#own == 1 and n == nth and (r.nRun or 0) == nth and (r.nF11 or 0) == nth and L.errTotal - other == nth,
            nth == 1 and "menu2-3 one failed run in the scratchpad is one error row and a count of one" or "menu2-3 a second one makes it x2 and a count of two", words)
    end))
end

after(60, function()
    X = { over = S.dead }
    if S.dead then return end
    H.clean()
    DC, CS, L = ZeD.DebugConsole, ZeD.ConsoleScratch, ZeD.ConsoleLog
    if not need(DC and DC.open and DC.P and DC.feed and CS and CS.canRun() and L and L.reset, "menu2-3 set-up: the Lua console and its scratchpad") then return end
    S.con = true
    for _, k in ipairs({ "win", "place", "lastSent" }) do stand(DC, k, nil) end
    stand(DC, "exists", function() return true end)
    stand(DC, "game", function() return nil end)
    stand(DC.P, "jc", nil)
    stand(DC.P, "ok", false)
    stand(L, "fileReader", function() return nil end)
    stand(L, "fileWriter", function() return { write = function() end, close = function() end } end)
    stand(CS, "_loaded", true)
    stand(CS, "snippets", {})
    stand(CS, "history", {})
    CS.rev = CS.rev + 1
    L.reset()
    L._f11Seen = getLuaDebuggerErrorCount()      -- (the errors of before this part are not this part's)
    cw = DC.open()
    need(cw, "menu2-3 set-up: the console's window")
end)
after(500, C(function() need(H.tap(cw._keyHits, "topad"), "menu2-3 set-up: the Scratchpad key cap") end))
after(300, C(function() need(cw.mode == "pad" and cw.pad, "menu2-3 set-up: the scratchpad's box", cw.mode) end))
failRun(1)
failRun(2)
after(200, C(function() getCore():TakeFullScreenshot("zqa_fm_left_1_console_x2.png") end))
after(2000, function() end)

-- ----------------------------------------------------------------------------
-- Everything as it was, and the count (also when the time ran out)
-- ----------------------------------------------------------------------------
S.tail = #S.stages + 1
after(50, function()
    X = {}
    local ok, e = pcall(H.consoleAway)
    putBack()
    if not ok then check(false, "the console put away without an error", e) end
    H.clean()
    getCore():saveOptions()
end)
after(500, function()
    if S.tex then
        pcall(G.take)
        check(H.tex() == S.tex and H.font() == S.font and MM.view == "main" and not win().confirm and P.was == nil and #S.stands == 0 and #G.asks == 0,
            "put back: the texture size, the font size, the mouse and the main window, and no reload is asked for", H.words())
    end
    if S.errs then note("Lua errors while it ran: " .. (getLuaDebuggerErrorCount() - S.errs) .. " lines in the game's list; the two failed runs are on purpose") end
    note(math.floor((getTimestampMs() - S.start) / 1000) .. " s")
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
    if S.feed then pcall(DC.feed) end      -- (as ZeD's console feeds its log on every frame in a game)
    local now = getTimestampMs()
    if S.si < S.tail and now - S.start > S.maxMs then
        check(false, "set-up: out of time at stage " .. S.si .. " of " .. #S.stages .. ", on to the put-back", H.words())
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
    if G.ready then pcall(G.take) end
end
Events.OnFETick.Add(tick)
say("start (" .. #S.stages .. " stages)")
