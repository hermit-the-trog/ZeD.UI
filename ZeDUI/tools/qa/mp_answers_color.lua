-- ZeDUI/tools/qa/mp_answers_color.lua  (Dec 23 2026, QA; tag mp_ansco): on the second player's game (bob, no staff). Punch 352, point 4,
-- its first half: the chat window's menu, Name color opens the palette, a color is picked, he says something, his name has it.
-- After rt_kit.lua, mp_ow2_kit.lua and mp_answers_kit.lua; the admin stands beside him (mp_answers_staff.lua left him there).
-- The color is red, or blue when red is what he has already: the game's own colors for a player who never chose are made by chance
-- and have no channel under 0.47, so neither can ever come from chance. What he had before is kept in a file of his folder;
-- mp_answers_after.lua reads it once he has left and come back, and mp_answers_back.lua, the last of the list, puts it back.
-- Pictures, in his own Screenshots: zqa_mp_answers_palette_picked.png (the palette, before the pick), zqa_mp_answers_own_picked.png.
if not ANS then error("mp_answers_color: rt_kit.lua, mp_ow2_kit.lua and mp_answers_kit.lua first") end
local K, A = OW2, ANS
local M = K.make("mp_ansco", 240000)
local Q = M.Q
local C = ZeD.Chat
A.hold(M)
local S = {}
local function want() return S.e end

M.part("352.4 Name color", function()
    M.step(2, function()
        A.write({ key = "none" })
        S.was = C.myColor()
        S.e = A.entry("red")
        if A.same(S.was, S.e) then S.e = A.entry("blue") end
        M.need(S.e ~= nil and S.was ~= nil, "set-up: the palette has a red, and he has a color", tostring(C.PALETTE and #C.PALETTE))
    end)
    A.chat(M)
    A.palette(M, "352.4")
    M.step(4, function()
        local rows, seen = K.rows(A.menu(), 2), 0
        local W, H = getCore():getScreenWidth(), getCore():getScreenHeight()
        local m = A.menu()
        for _, r in ipairs(rows) do
            local x, y = r.x and m:getAbsoluteX() + r.x, r.y and m:getAbsoluteY() + r.y
            if x and x > 0 and x < W and y > 0 and y < H then seen = seen + 1 end
        end
        Q.check(#rows == #C.PALETTE and seen == #rows, "352.4: Name color opens the palette in the menu, every color on the screen",
            #rows .. " rows, " .. seen .. " on the screen, " .. #C.PALETTE .. " colors: " .. A.names(2) .. ", " .. M.hand)
    end)
    A.pic(M, "palette_picked")
    M.click("352.4: the color's row", A.rowAt(function() return A.label(S.e) end, 2), { n = 4, after = 10 })
    M.waitFor(4, 240, function() return A.same(C.myColor(), S.e) end, function(ok)
        Q.check(ok, "352.4: a press on " .. A.label(S.e) .. " in the palette gives him that color", "he had " .. A.rgb(S.was) .. ", has " .. A.rgb(C.myColor()) .. ", " .. M.hand)
        if not ok then M.P.off = true; return end
        local w = A.write({ key = S.e.k, r = S.was.r, g = S.was.g, b = S.was.b })
        M.need(w, "set-up: the pick is noted for the scripts after this one", A.FILE)
    end)
    M.step(10, function() Q.check(A.menu() == nil, "352.4: the menu shuts after the pick", A.names(1)) end)
    A.own(M, function() return "picked" end, want)
end)
M.finish()
