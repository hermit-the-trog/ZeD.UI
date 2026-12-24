-- ZeDUI/tools/qa/mp_answers2_stage.lua  (Dec 23 2026, QA; tag mp_ans2st): on the admin's game, once bob is in: the place for the rest of
-- mp_answers2.txt. Both players on open ground at noon, side by side (what a player says is heard only near him), both in God Mode.
-- It looks at nothing of ZeD's: every line is a set-up. That QA's helper on the server answers is the first of them, because without it
-- (mp_run.ps1 -ServerLua) bob's character can not die later. mp_answers2_seen.lua takes God Mode away again at the end.
-- After rt_kit.lua, mp_ow2_kit.lua, mp_answers_kit.lua and mp_answers2_kit.lua.
if not AN2 then error("mp_answers2_stage: rt_kit.lua, mp_ow2_kit.lua, mp_answers_kit.lua and mp_answers2_kit.lua first") end
local K = OW2
local M = K.make("mp_ans2st", 220000)
M.part("the place", function()
    M.ground(true)
    M.step(2, function()
        AN2.god = { K.me, K.BOB }
        SendCommandToServer('/godmod "' .. K.BOB .. '" -true')
        M.Q.check(K.bob() ~= nil and K.bob():getSpeakColour() ~= nil, "set-up: both stand on open ground at noon, side by side",
            "bob's words are in " .. ANS.rgb(ANS.speak(K.bob())) .. " on this game before he picks a color")
    end)
end)
M.finish()
