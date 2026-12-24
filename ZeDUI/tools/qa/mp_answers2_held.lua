-- ZeDUI/tools/qa/mp_answers2_held.lua  (Dec 23 2026, QA; tag mp_ans2he): on the admin's game, after mp_answers2_first.lua (bob has just joined)
-- and after mp_answers2_death.lua (bob has a new character), before bob has said a word: the color this game holds for him. Point A1 of
-- QA's read (punch 352): it was the one the server made up at the join. Which color, and which of the two it is, bob's script says
-- through QA's helper on the server. After the four kits, once each on this game.
-- First what this game has for him where he is, for the log; then he is brought beside the admin and it is read again: that is the check.
-- No picture: nothing of it shows before he speaks. mp_answers2_seen.lua takes one then.
if not AN2 then error("mp_answers2_held: rt_kit.lua, mp_ow2_kit.lua, mp_answers_kit.lua and mp_answers2_kit.lua first") end
local K, A, B = OW2, ANS, AN2
local M = K.make("mp_ans2he", 170000)
local Q = M.Q
local S = {}
local AT = { started = "right after the join", died = "after his character died and he made a new one" }
M.part("A1 on the other player's game", function()
    M.waitFor(5, 700, function()
        local h = K.heard.ans2
        return h ~= nil and h.at ~= B.heardAt
    end, function(ok)
        local h = K.heard.ans2
        if not M.need(ok, "set-up: bob's script said which color he keeps", h and "nothing new since the last look" or "no word from bob's game") then return end
        B.heardAt = h.at
        S.e, S.stage = B.color(h.a), tostring(h.b)
        if not M.need(S.e ~= nil and AT[S.stage] ~= nil, "set-up: it is a color and a stage", tostring(h.a) .. ", " .. S.stage) then return end
        local b = K.bob()
        Q.say("note: before he is brought here this game has " .. (b and ("bob, his words in " .. A.rgb(A.speak(b)) .. (b:isDead() and ", dead" or "")) or "no bob on its map"))
        S.said = A.line(K.BOB, B.HEAD)
    end)
    -- (until this game has the new character a name still gives the old one, who lies there dead)
    M.waitFor(5, 1200, function() local b = K.bob(); return b == nil or not b:isDead() end, function() end)
    M.server("time", { h = 12 }, function(a) return a.h ~= nil end, function() end)
    M.bobHere()
    M.step(1, function() S.t0, S.first = K.now(), A.speak(K.bob()) end)
    M.waitFor(1, 400, function()
        local b = K.bob()
        return (b ~= nil and A.same(A.speak(b), S.e)) or K.now() - S.t0 > 5000
    end, function()
        local b = K.bob()
        if not M.need(b ~= nil and not b:isDead(), "set-up: bob stands here alive") then return end
        local c = A.speak(b)
        Q.check(A.same(c, S.e), "A1 on the other player's game, " .. AT[S.stage] .. ", before he has said anything: the color held for bob's words is the one he keeps",
            "it was " .. A.rgb(S.first) .. ", " .. (K.now() - S.t0) .. " ms later " .. A.rgb(c) .. ", he keeps " .. S.e.k .. " " .. A.rgb(S.e))
        Q.check(A.line(K.BOB, B.HEAD) == S.said, "set-up: he has said nothing meanwhile")
    end)
end)
M.finish()
