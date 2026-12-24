-- ZeDUI/tools/qa/mp_answers_quit.lua  (Dec 23 2026, QA; tag mp_ansqt): on the second player's game (bob) at its main menu, right after "B leave".
-- He closes the game as a player does: Quit in the main menu's window, then Exit in the question. Nothing is killed. Needs no kit
-- (rt_kit.lua does not load at the main menu).
-- It prints its verdict and DONE first and presses Exit four seconds later: mp_run.ps1 fails a script whose game closes before DONE.
-- A press is a posted mouse with key_post.ps1 on his folder; with none, or when it does nothing, the button's own call.
-- mp_run.ps1 has no step for this. It starts his game again by itself at the next B line once the old one has gone, so the line
-- after this one must be mp_answers_gone.lua on the admin's game, which waits long enough for that.
-- It adds "closed" to the note mp_answers_color.lua made, which is how mp_answers_after.lua knows the game was closed.
local TAG = "mp_ansqt"
local FILE = "zqa_mp_answers.txt"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local function now() return getTimestampMs() end
local pass, fail = 0, 0
local function check(ok, what, detail)
    if ok then pass = pass + 1 else fail = fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. (detail ~= nil and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local MM = ZeD and ZeD.MainMenu
local S = {}
local function win() return MM and MM.root and MM.root.win or nil end
-- a button of the menu's window where it takes the press now
local function button(id)
    local w = win()
    for _, h in ipairs((w and w._hits) or {}) do if h.id == tostring(w.kind) .. ":" .. id and h.fn and not h.disabled then return h end end
    return nil
end
local function atMenu() return MainScreen ~= nil and MainScreen.instance ~= nil and not MainScreen.instance.inGame and getPlayer() == nil end

-- one thing after the other: fn once, then on when till() says so or max milliseconds are over
local L, i = {}, 1
local function add(fn, till, max) L[#L + 1] = { fn = fn, till = till, max = max or 0 } end
local function tick()
    local s = L[i]
    if not s then Events.OnFETick.Remove(tick); return end
    if not s.at then
        s.at = now()
        local ok, err = pcall(s.fn)
        if not ok then check(false, "step " .. i .. " ran without an error", err) end
    end
    if S.stop then Events.OnFETick.Remove(tick); return end
    local done = false
    if s.till then
        local ok, r = pcall(s.till)
        done = ok and r and true or false
    end
    if done or now() - s.at >= s.max then i = i + 1 end
end
local function nothing() end
local function finish()
    say("end: " .. pass .. " pass, " .. fail .. " fail, 0 skipped")
    say("VERDICT " .. ((fail > 0) and ("FAIL " .. fail) or ("PASS " .. pass)))
    say("DONE")
end

-- (the menu looks at the pointer ten times a second: each half of a press is held longer than that)
local function press(id)
    local P = {}
    local function there() return math.abs(getMouseX() - P.x) <= 2 and math.abs(getMouseY() - P.y) <= 2 end
    add(function()
        local h = button(id)
        if not h then return end
        P.fn = h.fn
        P.x, P.y = math.floor(h.x + h.w / 2), math.floor(h.y + h.h / 2)
        print("ZEDQA MOUSE MOVE " .. P.x .. " " .. P.y)
    end, function() return P.x == nil or there() end, 5000)
    add(nothing, nil, 500)
    add(function()
        P.real = P.x ~= nil and there()
        if P.real then print("ZEDQA MOUSE DOWN L " .. P.x .. " " .. P.y) end
    end, function() return not P.real end, 600)
    add(function()
        if P.real then print("ZEDQA MOUSE UP L " .. P.x .. " " .. P.y)
        elseif P.fn then P.fn() end
        S.hand = P.real and "with a posted mouse" or "by the button's own call"
    end, nil, 900)
end

add(nothing, function() return atMenu() and not isQuitCooldown() end, 60000)
add(function()
    if not check(atMenu(), "set-up: his game is at its main menu", "in a game: " .. tostring(getPlayer() ~= nil)) then
        finish()          -- (nothing is closed)
        S.stop = true
    end
end)
add(nothing, function() return button("quit") ~= nil end, 15000)
press("quit")
add(function()
    local w = win()
    if w and not w.confirm and MM.act and MM.act.askQuit then
        S.hand = "by the call its File menu and power button make"
        MM.act.askQuit()
    end
end, function() return win() ~= nil and win().confirm and button("confirm:yes") ~= nil end, 4000)
add(function()
    local w = win()
    S.ask = w ~= nil and w.confirm and button("confirm:yes") ~= nil
    check(S.ask, "Quit on the main menu asks first and has its Exit button", tostring(S.hand) .. ", the question: " .. tostring(w and w._ask))
    local f = ZeD and ZeD.Compat and ZeD.Compat.fileWriter(FILE, true)
    if f then f:write("closed=1\r\n"); f:close() end
    check(f ~= nil, "set-up: the close is noted for the next start", FILE)
    finish()
end, nil, 4000)
press("confirm:yes")
-- (still here: the call the button makes, which is the game's own)
add(nothing, nil, 6000)
add(function()
    say("note: still open 6 seconds after Exit, " .. tostring(S.hand) .. ": the main menu's own quitToDesktop is called")
    MainScreen.instance:quitToDesktop()
end)

Events.OnFETick.Add(tick)
say("start (" .. #L .. " steps)")
