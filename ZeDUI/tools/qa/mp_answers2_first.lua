-- ZeDUI/tools/qa/mp_answers2_first.lua  (Dec 23 2026, QA; tag mp_ans2fi): on the second player's game (bob), right after his game was closed,
-- started again and brought back onto the server: the first thing that looks at him, before anything is pressed, opened or said.
-- Point A1 of QA's read (punch 352): the server gives a character a color of its own at every join and tells everybody, so the words over
-- his head were in that one until he picked again. Now ZeD tells the server the kept one by itself; it looks once a second.
-- After the four kits. It opens nothing and mends nothing. The color is read as it is when the script starts and again until it is the
-- kept one, ten seconds at most; both go into the line. mp_answers2_held.lua on the admin's game reads the other half, and is told here
-- which color to look for. No picture: the color shows on his words only, and he has said none (mp_answers2_says.lua has him speak).
if not AN2 then error("mp_answers2_first: rt_kit.lua, mp_ow2_kit.lua, mp_answers_kit.lua and mp_answers2_kit.lua first") end
local K, A, B = OW2, ANS, AN2
local M = K.make("mp_ans2fi", 90000)
local Q = M.Q
local C = ZeD.Chat
local S = { n = 0 }
local ON = "A1 right after the join, nothing pressed and nothing said: "
M.part("A1 after a join", function()
    M.step(1, function()
        S.t0, S.first = K.now(), A.speak(getPlayer())
        local e, was, closed, key = B.note()
        S.e, S.was = e, was
        if not M.need(e ~= nil, "set-up: the color he picked in Options is noted", A.FILE .. ": " .. key) then return end
        M.need(closed, "set-up: his game was closed between the pick and this join", "mp_answers_quit.lua left no word of it")
    end)
    M.waitFor(1, 700, function() return A.same(A.speak(getPlayer()), S.e) or K.now() - S.t0 > 10000 end, function()
        local p = getPlayer()
        local c = A.speak(p)
        S.ms = K.now() - S.t0
        Q.check(A.same(C.myColor(), S.e), ON .. "the game holds the kept color for him", "picked in Options " .. A.rgb(S.e) .. ", before it " .. A.rgb(S.was) .. "; " .. B.lost())
        Q.check(A.same(c, S.e), ON .. "the game holds the kept color for the words over his head",
            "at the script's start " .. A.rgb(S.first) .. ", " .. S.ms .. " ms later " .. A.rgb(c) .. ", kept " .. A.rgb(S.e) .. "; " .. B.lost())
        B.stage = "started"
        sendClientCommand(p, "ZeDQA", "god", {})
        K.tell("ans2", S.e.k, "started")
    end)
    M.rest(1500)
end)
M.finish()
