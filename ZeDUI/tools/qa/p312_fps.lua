-- ZeDUI/tools/qa/p312_fps.lua  (Dec 10 2026, QA): frames a second and the worst frame on every tab of both windows, the
-- frame cap off, 5 s each (after rt_kit.lua). The other window rests on its list. grep "ZEDQA pfps".
local Q = RT.make("pfps")
local M = { on = false }
RT.core:setFramerate(1)
local h = function() local t = getTimestampMs(); if M.on and M.last then local d = t - M.last; M.n = M.n + 1; M.sum = M.sum + d; if d > M.worst then M.worst = d end; if d > 33 then M.o = M.o + 1 end end; M.last = t end
Events.OnRenderTick.Add(h)
local out = {}
local function leg(name, fn)
    Q.step(2, function() fn() end)
    Q.waitMs(2500)
    Q.step(1, function() M.n, M.sum, M.worst, M.o, M.last, M.on = 0, 0, 0, 0, nil, true end)
    Q.waitMs(5000)
    Q.step(1, function() M.on = false; Q.say(string.format("%s: %d fps, %.1f ms, worst %d ms, %d over 33", name, math.floor(M.n * 1000 / M.sum), M.sum / M.n, M.worst, M.o)) end)
end
local ct, wt = RT.tabs(RT.charStrip()), RT.tabs(RT.worldStrip())
leg("both windows shut", function() RT.pairShut() end)
leg("both open, lists only", function() RT.pairOpen(); RT.charTab("loot"); RT.worldTab("loot") end)
for _, t in ipairs(ct) do if t ~= "loot" then leg("Character " .. t, function() RT.worldTab("loot"); RT.charTab(t) end) end end
for _, t in ipairs(wt) do if t ~= "loot" then leg("World " .. t, function() RT.charTab("loot"); RT.worldTab(t) end) end end
leg("only the Character window", function() RT.charTab("loot"); RT.worldTab("loot"); local w = RT.ww(); w:setVisible(false) end)
leg("only the World window", function() RT.ww():setVisible(true); RT.cw():setVisible(false) end)
Q.step(2, function() RT.cw():setVisible(true); Events.OnRenderTick.Remove(h) end)
Q.start()
