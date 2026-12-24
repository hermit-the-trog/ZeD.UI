-- ZeDUI/tools/qa/mp_queue_chat.lua  (Dec 23 2026, QA; tag mp_qchat): on the admin's client, punch 349: the Chat window's tabs.
-- The window lives on a server only, so look_edges.lua (Build's pictures of the same mend) could not have it. After rt_kit.lua.
-- What was wrong: a tab's width was a fraction of a dot, the window's own surface left out one dot more than the game painted,
-- and at the right side of some tabs a line one dot wide showed what lies behind the window.
-- What it checks: every tab starts and ends on a whole dot, and the next one starts two units on; an admin has three tabs or
-- more (General, Private, Admin). The line itself is for a person to look for, in four pictures: the window solid and at 60%,
-- each with the first tab picked and then the second (a picked tab and the others are painted with different surfaces).
--   zqa_mp_queue_chat_solid_1.png, _solid_2.png, _see60_1.png, _see60_2.png
-- The tabs are pressed with the window's own mouse handlers where they are drawn.
-- What it puts back: how solid the windows are, the tab that was picked, the Chat window shut if it was, both windows as found.
if not RT then error("mp_queue_chat: rt_kit.lua first") end
if not isClient() then error("mp_queue_chat: this one is for the test server") end
local Q = RT.make("mp_qchat")
Q.maySkip = {}
Q.maxMs = 90000
local C = ZeD.Chat
local R = {}
local P = {}
function P.win() return C.win end
-- (rolled up or faded the tabs would not be on the picture)
function P.keep()
    local w = P.win()
    if not w then return end
    if w.windowShaded then w:setWindowShaded(false) end
    w._usedAt = getTimestampMs()
end
do
    local step, waitFor = Q.step, Q.waitFor
    function Q.step(n, fn) step(n, function(ok) P.keep(); return fn(ok) end) end
    function Q.waitFor(n, max, cond, fn) waitFor(n, max, function() P.keep(); return cond() end, fn) end
end
function P.see(v)
    ZeD.surfacePicks[ZeD.currentBase] = v
    ZeD.applyTheme(ZeD.currentBase, ZeD.currentAccent, ZeD.currentSize)
end
function P.whole(n) return math.abs(n - math.floor(n + 0.5)) < 0.001 end
function P.words()
    local out = {}
    for _, t in ipairs(P.win()._tabHits or {}) do out[#out + 1] = string.format("%s %.2f to %.2f", tostring(t.id), t.x, t.x + t.w) end
    return table.concat(out, ", ") .. "; scale " .. tostring(ZeD.T.scale)
end
function P.press(i)
    local t = P.win()._tabHits[i]
    local x, y = t.x + math.floor(t.w / 2), t.y + math.floor(t.h / 2)
    P.win():onMouseDown(x, y)
    P.win():onMouseUp(x, y)
end

Q.step(5, function()
    R.pair = RT.isOpen()
    RT.pairShut()
    R.was = P.win() ~= nil and P.win():getIsVisible() and true or false
    R.tab = C.tab
    R.base, R.see = ZeD.currentBase, ZeD.surfacePicks[ZeD.currentBase]
    if not R.was then C.open(false) end
end)
Q.waitFor(20, 300, function()
    local w = P.win()
    return w ~= nil and w:getIsVisible() and w._tabHits ~= nil and #w._tabHits >= 2
end, function(ok)
    local w = P.win()
    R.ok = Q.check(ok, "set-up: the Chat window is open with more than one tab", w and (#(w._tabHits or {}) .. " tabs at " .. math.floor(w:getX()) .. "," .. math.floor(w:getY())
        .. ", " .. math.floor(w:getWidth()) .. " by " .. math.floor(w:getHeight())) or "no window")
end)
for _, v in ipairs({ { "solid", 1, "solid" }, { "see60", 0.6, "at 60%" } }) do
    Q.step(5, function() if R.ok then P.see(v[2]) end end)
    for i = 1, 2 do
        Q.step(10, function() if R.ok then P.press(i) end end)
        Q.step(30, function()
            if not R.ok then return end
            local hits, bad = P.win()._tabHits, {}
            Q.check(C.tab == hits[i].id, "set-up: a press on tab " .. i .. " picks it, " .. v[3], tostring(C.tab))
            for k, t in ipairs(hits) do
                if not (P.whole(t.x) and P.whole(t.w)) then bad[#bad + 1] = t.id .. " is not on whole dots" end
                local n = hits[k + 1]
                if n and math.abs(n.x - (t.x + t.w + ZeD.T.px(2))) > 0.001 then bad[#bad + 1] = n.id .. " does not start two units after " .. t.id end
            end
            Q.check(#bad == 0, "349: each tab starts and ends on a whole dot, " .. v[3] .. ", tab " .. i .. " picked", P.words() .. ((#bad > 0) and ("; " .. table.concat(bad, ", ")) or ""))
            getCore():TakeFullScreenshot("zqa_mp_queue_chat_" .. v[1] .. "_" .. i .. ".png")
        end)
        Q.waitMs(1500)
    end
end
Q.step(1, function()
    if not R.ok then return end
    local w = P.win()
    Q.say("MANUAL look at zqa_mp_queue_chat_solid_1.png, _solid_2.png, _see60_1.png and _see60_2.png, enlarged at the Chat window's tabs ("
        .. math.floor(w:getX()) .. "," .. math.floor(w:getY()) .. "): no dark or see-through line one dot wide at the right side of a tab")
end)

-- ===================================================================== put back
Q.mark()
Q.step(5, function()
    if R.base and ZeD.currentBase == R.base then P.see(R.see) end
    if R.tab then C.tab = R.tab end
    if P.win() and not R.was then P.win():close() end
    if R.pair then RT.pairOpen() end
end)
Q.step(20, function()
    Q.check(ZeD.surfacePicks[ZeD.currentBase] == R.see and (R.was or not (P.win() and P.win():getIsVisible())), "put back: the windows as solid as they were, the Chat window as it was",
        "solid " .. tostring(ZeD.surfacePicks[ZeD.currentBase]) .. ", was " .. tostring(R.see))
end)
Q.start()
