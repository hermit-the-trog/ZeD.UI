-- ZeDUI/tools/qa/mp_answers2_seen.lua  (Dec 23 2026, QA; tag mp_ans2sn): on the admin's game, who is the other player here: what he sees of
-- the color bob picked in Options. After each script in which bob says something (mp_answers2_options.lua and both times
-- mp_answers2_says.lua): his new line holds the color's code and what he did since, so this script needs no word of its own.
-- After the four kits, once each on this game, which stays open the whole run.
-- Checked: the color of bob's words over his head on this game, and the color his name is really drawn in in this chat window.
-- After the last of the three God Mode is taken from both again.
-- Pictures, in the admin's Screenshots: zqa_mp_answers2_seen_picked.png, _seen_started.png, _seen_died.png (bob beside him, his line).
if not AN2 then error("mp_answers2_seen: rt_kit.lua, mp_ow2_kit.lua, mp_answers_kit.lua and mp_answers2_kit.lua first") end
local K, A, B = OW2, ANS, AN2
local M = K.make("mp_ans2sn", 200000)
local Q = M.Q
A.hold(M)
local S = {}
local function on(words) return B.POINT[S.stage] .. " on the other player's screen, " .. B.WHEN[S.stage] .. ": " .. words end

M.part("the other player's screen", function()
    M.server("time", { h = 12 }, function(a) return a.h ~= nil end, function() end)
    M.bobHere()
    A.chat(M)
    M.waitFor(5, 900, function()
        local l = A.line(K.BOB, B.HEAD)
        return l ~= nil and l ~= B.lastLine
    end, function(ok)
        local l = A.line(K.BOB, B.HEAD)
        if not M.need(ok, "set-up: bob has said something new since the last look", l and ("the last: " .. l.text) or (#ZeD.Chat.lines .. " lines, none of them his")) then return end
        B.lastLine = l
        local code, stage = string.match(l.text, B.HEAD .. " (%d+) (%a+)")
        S.e, S.stage = B.color(code), stage
        M.need(S.e ~= nil and B.WHEN[stage] ~= nil, "set-up: his line names a color and a stage", l.text)
    end)
    M.step(5, function()
        local b = K.bob()
        if not M.need(b ~= nil, on("bob is on this game's map")) then return end
        local c = A.speak(b)
        Q.check(A.same(c, S.e), on("this game holds the picked color for the words over bob's head"), "they are in " .. A.rgb(c) .. ", he picked " .. S.e.k .. " " .. A.rgb(S.e))
    end)
    A.drawn(M, K.BOB, function() return S.e end, function() return on("bob's name in the chat window is drawn in the picked color") end)
    B.pic(M, function() return "seen_" .. S.stage end)
end)
-- (mp_answers2_stage.lua put both in God Mode; this is the last look of the run)
M.part("God Mode put back", function()
    M.step(2, function()
        if S.stage ~= "died" then return end
        for _, n in ipairs(B.god or {}) do SendCommandToServer('/godmod "' .. n .. '" -false') end
        B.god = nil
    end)
end)
M.finish()
