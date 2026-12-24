-- ZeDUI/tools/qa/mp_answers2_death.lua  (Dec 23 2026, QA; tag mp_ans2de): on the second player's game (bob): his character dies and he makes
-- a new one, on the test server's own throwaway world alone (the kits load nowhere else). Point A1 of QA's read (punch 352): "The same
-- after a death": the server gives the new character a color made by chance as well, and he has picked nothing since.
-- After the four kits, with mp_ow2_server.lua beside the server (mp_run.ps1 -ServerLua).
-- The death: on a server the character's body is the server's, and a kill made in his own game alone does nothing lasting. So his game
-- asks QA's helper, which sets his body's health to nothing on the server and has the game do the rest: the server tells his game, his
-- character dies there and the death screen comes up, as for any other death.
-- Then a player's own presses: Restart on the death screen, Next, Next and Play on the desk, each where it is drawn. Where one of
-- those four does nothing (they are not what is looked at) the button's own call is made and the log says so. The first town, no
-- occupation, the looks as they come.
-- Checked: the color over the new character's head from the first moment he is there, for 12 seconds: the kept one within five seconds,
-- and still that one at the end. Nothing is opened, picked or said. mp_answers2_held.lua reads the admin's game after it.
-- Pictures, in his own Screenshots: zqa_mp_answers2_dead.png, _new_life.png.
if not AN2 then error("mp_answers2_death: rt_kit.lua, mp_ow2_kit.lua, mp_answers_kit.lua and mp_answers2_kit.lua first") end
local K, A, B = OW2, ANS, AN2
local M = K.make("mp_ans2de", 390000)
local Q = M.Q
local C, MM = ZeD.Chat, ZeD.MainMenu
local W = { pn = RT.pn, log = {} }
local ON = "A1 after his character died and he made a new one, nothing pressed since and nothing said: "

local function dead() return W.old ~= nil and W.old:isDead() end
-- Restart on the death screen: ZeD's own button where it drew it, or the game's (safe mode)
local function restart()
    local d = ISPostDeathUI.instance[W.pn]
    if not (d and d:isVisible()) then return nil, "no death screen" end
    for _, h in ipairs(d._hits or {}) do
        if h.id == "restart" and h.fn then return d:getAbsoluteX() + h.x + h.w / 2, d:getAbsoluteY() + h.y + h.h / 2, d end
    end
    local b = d.buttonRespawn
    if b and b:isVisible() then return b:getAbsoluteX() + b:getWidth() / 2, b:getAbsoluteY() + b:getHeight() / 2, b end
    return nil, "no Restart on the death screen"
end
local function win(view)
    for _, v in ipairs(MM.views or {}) do if v.view == view then return MM.root and MM.root[v.field] end end
    return nil
end
local function up(view)
    local w = win(view)
    return MM.respawn ~= nil and MM.view == view and w ~= nil and w:isVisible()
end
local function where() return "the desk " .. (MM.respawn and "up" or "down") .. ", window " .. tostring(MM.view) end
local function fresh()
    local p = getPlayer()
    if p == nil or p == W.old or p:isDead() then return nil end
    return p
end
-- a button of the desk's window, once the monitor is on
local function desk(what, view, id, own, done)
    M.waitFor(20, 600, function() return up(view) and not MM.waking and not MM.poweringOn() end, function(ok) M.need(ok, what .. ": its window is up", where()) end)
    M.step(30, function() end)
    B.go(M, what, function() return win(view) end, id, own, done)
    M.waitFor(5, 900, done, function(ok) M.need(ok, what .. ": it goes on", where() .. ", " .. M.hand) end)
end

M.part("A1 after a death", function()
    M.step(2, function()
        local e, _, _, key = B.note()
        W.e, W.old = e, getPlayer()
        if not M.need(e ~= nil, "set-up: the color he picked in Options is noted", A.FILE .. ": " .. key) then return end
        if not M.need(A.same(C.myColor(), e), "set-up: his game still holds that color before he dies", "picked " .. A.rgb(e) .. "; " .. B.lost()) then return end
        if RT.isOpen() then RT.pairShut() end
        if C.win and C.win:getIsVisible() then C.win:close() end
        W.old:setGodMod(false)
    end)
    M.rest(1000)
    -- (asked for once and then waited for, because his own game hears of it from the server; asked again only when nothing came)
    M.waitFor(5, 2400, function()
        if dead() then return true end
        if W.askAt and K.now() - W.askAt < 9000 then return false end
        if W.asked == 3 then return true end
        W.asked, W.askAt = (W.asked or 0) + 1, K.now()
        sendClientCommand(W.old, "ZeDQA", "ow2kill", {})
        return false
    end, function() Q.say("note: dead " .. tostring(dead()) .. " after " .. tostring(W.asked) .. " asked for, the server answered " .. (K.ans.ow2kill and "dead " .. tostring(K.ans.ow2kill.dead) or "nothing")) end)
    M.waitFor(5, 1500, function() return dead() and restart() ~= nil end, function(ok)
        local _, why = restart()
        M.need(ok, "set-up: his character died and the death screen has its Restart", "dead " .. tostring(dead()) .. ", " .. tostring(why or "Restart is there"))
    end)
    B.pic(M, "dead")

    M.click("set-up: Restart on the death screen", restart, { n = 8, after = 14 })
    M.waitFor(10, 400, function() return MM.respawn ~= nil end, function(ok)
        if ok then return end
        Q.say("note: Restart: the press did nothing, " .. M.hand .. "; the button's own call is made")
        local d = ISPostDeathUI.instance[W.pn]
        if d then d:onRespawn() end
    end)
    M.waitFor(10, 900, function() return up("spawn") or up("traits") end, function(ok)
        M.need(ok, "set-up: Restart opens ZeD's desk for a new character", where())
        W.towns = up("spawn")
    end)
    -- (a server with one place to start goes straight to the occupation)
    M.waitFor(20, 600, function() return not W.towns or (not MM.waking and not MM.poweringOn()) end, function() end)
    M.step(30, function()
        if W.towns then Q.say("note: the towns come first; its Next is the window's own call") win("spawn"):next() end
    end)
    desk("set-up: Next under the occupation and traits", "traits", "next", function() win("traits"):next() end, function() return up("looks") end)
    desk("set-up: Play under the looks", "looks", "play", function() win("looks"):play() end, function() return MM.powerOff ~= nil or MM.respawn == nil end)

    -- the new character, from the first moment this game has him
    M.waitFor(1, 6000, function()
        local p = fresh()
        if not p then return false end
        W.t0 = W.t0 or K.now()
        local ms, c = K.now() - W.t0, A.speak(p)
        if c and not (W.last and A.same(c, W.last)) then
            W.last = c
            if #W.log < 12 then W.log[#W.log + 1] = ms .. " ms: " .. A.rgb(c) end
        end
        if A.same(c, W.e) then W.at = W.at or ms end
        return ms > 12000 and MM.respawn == nil and p:getCurrentSquare() ~= nil
    end, function(ok)
        local p = fresh()
        if not M.need(ok and p ~= nil, "set-up: a new character stands in the world", where() .. ", " .. table.concat(W.log, ", ")) then return end
        RT.p = p
        local c = A.speak(p)
        Q.check(A.same(C.myColor(), W.e), ON .. "the game holds the kept color for him", "kept " .. A.rgb(W.e) .. "; " .. B.lost())
        Q.check(W.at ~= nil and W.at <= 5000, ON .. "the game holds the kept color for the words over his head within five seconds",
            "kept " .. A.rgb(W.e) .. "; from the moment he was there: " .. table.concat(W.log, ", ") .. "; " .. B.lost())
        Q.check(A.same(c, W.e), ON .. "and still are 12 seconds later", "they are in " .. A.rgb(c) .. "; " .. B.lost())
        B.stage = "died"
        sendClientCommand(p, "ZeDQA", "god", {})
        K.tell("ans2", W.e.k, "died")
    end)
    B.pic(M, "new_life")
end)
M.finish()
