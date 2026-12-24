-- ZeDUI/tools/qa/mp_answers_back.lua  (Dec 23 2026, QA; tag mp_ansbk): on the second player's game (bob), the last of mp_answers.txt: the color he
-- had before mp_answers_color.lua picked one is his again, set the way the palette sets it, so it is also what ZeD and the game keep.
-- His folder outlives the run (and -NewWorld), so a red left in it would make the next run's pick prove less.
-- After rt_kit.lua, mp_ow2_kit.lua and mp_answers_kit.lua.
if not ANS then error("mp_answers_back: rt_kit.lua, mp_ow2_kit.lua and mp_answers_kit.lua first") end
local A = ANS
local M = OW2.make("mp_ansbk", 60000)
local C = ZeD.Chat
M.part("put back", function()
    local S = {}
    M.step(2, function()
        local t = A.read()
        S.was = A.before(t)
        if not M.need(S.was ~= nil, "put back: the color he had before is noted", A.FILE .. ": " .. tostring(t and t.key)) then return end
        C.setMyColor(S.was)
    end)
    M.step(30, function()
        M.Q.check(A.same(C.myColor(), S.was) and A.same(A.speak(getPlayer()), S.was), "put back: he has the color he had before the pick",
            "had " .. A.rgb(S.was) .. ", has " .. A.rgb(C.myColor()))
        A.write({ key = "none" })
    end)
end)
M.finish()
