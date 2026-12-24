-- ZeDUI/tools/qa/mp_answers2_says.lua  (Dec 23 2026, QA; tag mp_ans2sa): on the second player's game (bob), after mp_answers2_first.lua or
-- mp_answers2_death.lua on this game and mp_answers2_held.lua on the admin's, which brings him beside the admin: now he says something,
-- so both screens can show his name. It picks nothing and mends nothing. What came before, the new start or the new character, it has
-- from the script before it. After the four kits.
-- Picture, in his own Screenshots: zqa_mp_answers2_own_started.png, _own_died.png.
if not AN2 then error("mp_answers2_says: rt_kit.lua, mp_ow2_kit.lua, mp_answers_kit.lua and mp_answers2_kit.lua first") end
local A, B = ANS, AN2
local M = OW2.make("mp_ans2sa", 200000)
A.hold(M)
local S = {}
M.part("what he says", function()
    M.step(2, function()
        local e, _, _, key = B.note()
        S.e = e
        if not M.need(e ~= nil, "set-up: the color he picked in Options is noted", A.FILE .. ": " .. key) then return end
        M.need(B.stage ~= nil, "set-up: the script before this one said what he did", "mp_answers2_first.lua or mp_answers2_death.lua came to no end on this game")
    end)
    A.chat(M)
    B.own(M, function() return B.stage end, function() return S.e end)
end)
M.finish()
