-- ZeDUI/tools/qa/mp_answers_seen.lua  (Dec 23 2026, QA; tag mp_anssn): on the admin's game, who is the "second player" of punch 352, point 4
-- here: what he sees of the other one's name color. After each script in which bob says something (mp_answers_color.lua and both
-- times mp_answers_after.lua): his new line says which color he picked and what he did since, so this script needs no word of its own.
-- After rt_kit.lua, mp_ow2_kit.lua and mp_answers_kit.lua, once each on this game, which stays open the whole run.
-- Checked: the color of bob's words over his head on this game, and the color his name is really drawn in in this chat window.
-- Pictures, in the admin's Screenshots: zqa_mp_answers_seen_picked.png, _seen_joined.png, _seen_started.png (bob beside him, his line).
if not ANS then error("mp_answers_seen: rt_kit.lua, mp_ow2_kit.lua and mp_answers_kit.lua first") end
local K, A = OW2, ANS
local M = K.make("mp_anssn", 200000)
local Q = M.Q
A.hold(M)
local S = {}
local function want() return S.e end
local function on(words) return "352.4 on the other player's screen, " .. A.WHEN[S.stage] .. ": " .. words end

M.part("352.4 the other player's screen", function()
    M.server("time", { h = 12 }, function(a) return a.h ~= nil end, function() end)
    M.bobHere()
    A.chat(M)
    M.waitFor(5, 900, function()
        local l = A.line(K.BOB, A.HEAD)
        return l ~= nil and l ~= A.lastLine
    end, function(ok)
        local l = A.line(K.BOB, A.HEAD)
        if not M.need(ok, "set-up: bob has said something new since the last look", l and ("the last: " .. l.text) or (#ZeD.Chat.lines .. " lines, none of them his")) then return end
        A.lastLine = l
        local key, stage = string.match(l.text, A.HEAD .. " (%a+) (%a+)")
        S.e, S.stage = A.entry(key), stage
        M.need(S.e ~= nil and A.WHEN[stage] ~= nil, "set-up: his line names a color and a stage", l.text)
    end)
    M.step(5, function()
        local b = K.bob()
        if not M.need(b ~= nil, on("bob is on this game's map")) then return end
        local c = A.speak(b)
        Q.check(A.same(c, S.e), on("this game holds the picked color for the words over bob's head"), "they are in " .. A.rgb(c) .. ", he picked " .. S.e.k .. " " .. A.rgb(S.e))
    end)
    A.drawn(M, K.BOB, want, function() return on("bob's name in the chat window is drawn in the picked color") end)
    A.pic(M, function() return "seen_" .. S.stage end)
end)
-- (mp_answers_staff.lua put both in God Mode for this run)
M.part("God Mode put back", function()
    M.step(2, function()
        if S.stage ~= "started" then return end
        for _, n in ipairs(A.god or {}) do SendCommandToServer('/godmod "' .. n .. '" -false') end
        A.god = nil
    end)
end)
M.finish()
