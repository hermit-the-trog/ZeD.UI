-- ZeDUI/tools/qa/mp_rules_mouse.lua  (Dec 24 2026, QA; tag mp_rulm): the rules screen a server shows on joining, by the mouse. On bob's
-- game as he joins, after rt_kit.lua and mp_ow1_kit.lua, with key_post.ps1 running on his folder; mp_rate_rules.lua wrote two rules, asked
-- at joining, before he came. The keys and Space are mp_ow1_bob_keys1.lua's and _keys2.lua's; no list had clicked here before this one.
-- 1. The screen as ZeD puts it up: which of its two parts lies in front (the window with the rules, or the cover that hides the game), a
--    picture, and a real click on I agree. The click must answer.
-- 2. Only when it does not: the window is taken off the game's list and put on it again, so that it comes after the cover. A picture and
--    the same click. That shows whether the order is the whole cause. Nothing of ZeD's code is changed.
-- Why the order counts: both parts are "always on top". The game takes such parts off its list every tick and puts them back at the end
-- in the order they had, so bringToTop between two of them changes nothing (UIManager.update).
-- Pictures (bob's folder): zqa_ow1_rules_as_it_is, zqa_ow1_rules_in_front.
if not (RT and OW1) then error("mp_rules_mouse: rt_kit.lua and mp_ow1_kit.lua first") end
local K = OW1
local H = K.make("mp_rulm", 110000, false)
local Q = H.Q
local P = {}
function P.join() return (RT.find(function(t) return t.Type == "ZeD_JoinWindow" and not t.done end)) end
function P.order()
    local w = P.join()
    local a, b = K.place(w), w and K.place(w.cover)
    return a, b, "the window is number " .. tostring(a) .. " on the game's list, the cover number " .. tostring(b) .. " (the higher one is in front)"
end
function P.agree()
    local w = P.join()
    for _, r in ipairs(w and ZeD.TicketCards.qaState(w.joinSt).footRects or {}) do
        if r.b.id == "agree" then return w:getAbsoluteX() + r.x + r.w / 2, w:getAbsoluteY() + r.y + r.h / 2 end
    end
    return nil
end
function P.try(name, words, field)
    H.step(30, function()
        if P.done or not P.join() then return end
        local a, b, says = P.order()
        P[field .. "Front"] = a ~= nil and b ~= nil and a > b
        P.says = says
        K.pic("rules_" .. name)
    end)
    H.step(30, function() end)
    K.click(H, "I agree", function()
        local x, y = P.agree()
        if not x and P.done then return getMouseX(), getMouseY() end
        return x, y
    end)
    H.waitFor(4, 700, function() return P.join() == nil end, function(ok) P[field] = ok end)
end
H.part("as ZeD puts it up")
H.waitFor(5, 3000, function()
    local w = P.join()
    return w ~= nil and #(ZeD.TicketCards.qaState(w.joinSt).footRects or {}) == 2
end, function(ok) H.need(ok, "the rules screen is up as he joins") end)
H.waitMs(4000)
P.try("as_it_is", "as it is", "first")
H.step(5, function()
    Q.check(P.firstFront, "the rules stand in front of the cover", P.says)
    if K.posted then Q.check(P.first, "a real click on I agree answers it", P.says) end
    P.done = P.first == true
end)
H.part("the window put on the game's list again, after the cover")
H.step(5, function() if not P.done then P.win = P.join(); UIManager.RemoveElement(P.win.javaObject) end end)
H.step(20, function() end)
H.step(5, function() if not P.done then UIManager.AddUI(P.win.javaObject) end end)
P.try("in_front", "in front", "second")
H.step(5, function()
    if P.done then return end
    Q.check(P.secondFront, "put on the list after the cover, the rules stand in front", P.says)
    Q.check(P.second, "and the same click on I agree answers it", P.says)
end)
H.finish(function()
    local w = P.join()
    if w then w:press("agree") end
end)
