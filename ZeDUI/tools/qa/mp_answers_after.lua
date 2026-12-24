-- ZeDUI/tools/qa/mp_answers_after.lua  (Dec 23 2026, QA; tag mp_ansaf): on the second player's game (bob) once he has come back. Punch 352,
-- point 4, its second half, the director's condition: "Leave to the main menu, close the game, come back and join: the color is
-- still the picked one." The list runs it twice, and it says in every line which of the two it was:
--   after "B leave" and "B join"                                he left to the main menu and joined again, the game stayed open
--   after "B leave", mp_answers_quit.lua and a fresh start      the game was closed too (mp_answers_quit.lua notes that in the file)
-- After rt_kit.lua, mp_ow2_kit.lua and mp_answers_kit.lua. It picks nothing and mends nothing: it reads the color the game holds
-- for him, the color of his words, the tick in the palette, says something and reads the color his name is drawn in.
-- Pictures, in his own Screenshots: zqa_mp_answers_palette_joined.png, _own_joined.png, _palette_started.png, _own_started.png.
if not ANS then error("mp_answers_after: rt_kit.lua, mp_ow2_kit.lua and mp_answers_kit.lua first") end
local K, A = OW2, ANS
local M = K.make("mp_ansaf", 240000)
local Q = M.Q
local C = ZeD.Chat
A.hold(M)
local S = {}
local function want() return S.e end
local function stage() return S.stage end

M.part("352.4 the color once he is back", function()
    M.step(2, function()
        local t = A.read()
        S.e = t and A.entry(t.key)
        S.stage = (t and t.closed) and "started" or "joined"
        S.was = A.before(t)
        M.need(S.e ~= nil, "set-up: the color he picked before he left is noted", A.FILE .. ": " .. tostring(t and t.key))
    end)
    A.chat(M)
    A.palette(M, "352.4")
    M.step(4, function()
        local on = {}
        for _, r in ipairs(K.rows(A.menu(), 2)) do if r.def.checked and r.def.checked() then on[#on + 1] = tostring(r.def.name) end end
        Q.check(#on == 1 and on[1] == A.label(S.e), "352.4 on his own screen, " .. A.WHEN[S.stage] .. ": the palette's tick is on the picked color",
            "ticked: " .. ((#on > 0) and table.concat(on, ", ") or "none") .. "; picked " .. A.label(S.e) .. "; before the pick he had " .. A.rgb(S.was))
    end)
    A.pic(M, function() return "palette_" .. S.stage end)
    M.step(4, function()
        local m = A.menu()
        if m then m:close() end
    end)
    A.own(M, stage, want)
end)
M.finish()
