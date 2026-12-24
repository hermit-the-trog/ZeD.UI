-- ZeDUI/tools/qa/mp_ow1_bob_keys2.lua  (Dec 23 2026, QA; tag mp_o1k2): punch 267, the second half of mp_ow1_bob_keys1.lua. He left at
-- the rules screen without agreeing and joins again, so it asks him again. After rt_kit.lua and mp_ow1_kit.lua, both sent anew.
-- Space, a real key posted to his window, with I agree picked: the screen goes and he stays in the game.
if not (RT and OW1) then error("mp_ow1_bob_keys2: rt_kit.lua and mp_ow1_kit.lua first") end
local K = OW1
local H = K.make("mp_o1k2", 100000, false)
local Q = H.Q
local P = {}
function P.join() return (RT.find(function(t) return t.Type == "ZeD_JoinWindow" and not t.done end)) end
H.part("Space on I agree")
H.waitFor(5, 3000, function()
    local w = P.join()
    return w ~= nil and #(ZeD.TicketCards.qaState(w.joinSt).footRects or {}) == 2
end, function(ok) Q.check(ok, "he left without agreeing, so the rules screen asks him again when he comes back"); H.ok = ok end)
H.step(40, function()
    H.need(P.join().pick == "agree", "I agree is picked", "picked " .. tostring(P.join().pick))
    print("ZEDQA KEY 57")
end)
H.waitFor(4, 500, function() return P.join() == nil end, function(ok) P.gone = ok end)
-- (a player the server does not let in is put out: eight seconds say he is not)
H.waitMs(8000)
H.step(5, function()
    local m = MainScreen.instance
    Q.check(P.gone == true and P.join() == nil and isClient() and getPlayer() ~= nil and not (m ~= nil and m.inGame and m:isVisible()),
        "Space presses I agree: the rules screen goes and he plays on", "screen gone " .. tostring(P.gone) .. ", in the game " .. tostring(isClient() and getPlayer() ~= nil))
end)
H.finish(function()
    -- (with no posted key he agrees all the same: the server would put him out after five minutes)
    local w = P.join()
    if w then w:press("agree") end
end)
