-- ZeDUI/tools/qa/p311_probe.lua  (Dec 10 2026, QA; tag p311b, after p311_craft.lua): what Crafting's once-a-second hitch is
-- p311_probe: what the once-a-second hitch in Crafting is, and what an open window costs with and without a full floor
local Q = RT.make("p311b")
local p, CC, CT = RT.p, ZeD.CraftingCore, ZeD.CraftingTab
local home = ZEDQA_P311_HOME
if not home then print("ZEDQA p311b DONE"); return end
local T, und = {}, {}
local function wrap(t, k, nm)
    local o = t[k]
    if type(o) ~= "function" then return end
    t[k] = function(...)
        local s = getTimestampMs()
        local a, b, c, d = o(...)
        local e = getTimestampMs() - s
        local r = T[nm]; if not r then r = { n = 0, sum = 0, worst = 0, big = 0 }; T[nm] = r end
        r.n = r.n + 1; r.sum = r.sum + e; if e > r.worst then r.worst = e end; if e >= 15 then r.big = r.big + 1 end
        return a, b, c, d
    end
    und[#und + 1] = function() t[k] = o end
end
wrap(CT, "gatherData", "gatherData"); wrap(CC, "logicScan", "logicScan"); wrap(CC, "refilter", "refilter"); wrap(CC, "filterAndSort", "filterAndSort")
wrap(CC, "render", "CC.render"); wrap(CC, "backgroundIngredientScan", "quickScan"); wrap(CC, "craftContainers", "craftContainers"); wrap(CC, "gatherDetail", "gatherDetail")
wrap(CC, "buildTypeCache", "buildTypeCache"); wrap(CC, "rowsEnd", "rowsEnd")
RT.pairOpen()
local ww, cw = RT.ww(), RT.cw()
for _, k in ipairs({ "update", "prerender", "render" }) do wrap(ww, k, "World:" .. k); wrap(cw, k, "Char:" .. k) end
local M = { on = false }
local h = function() local t = getTimestampMs(); if M.on and M.last then local d = t - M.last; M.n = M.n + 1; M.sum = M.sum + d; if d > M.worst then M.worst = d end; if d > 33 then M.o = M.o + 1 end end; M.last = t end
Events.OnRenderTick.Add(h)
local function leg(nm, tab, at)
    Q.step(2, function() RT.pairOpen(); RT.worldTab(tab); if home then local x = home[1] + at; p:setX(x); p:setLastX(x); p:setY(home[2]); p:setLastY(home[2]) end end)
    Q.waitMs(4000)
    Q.step(1, function() for k in pairs(T) do T[k] = nil end; M.n, M.sum, M.worst, M.o, M.last, M.on = 0, 0, 0, 0, nil, true end)
    Q.waitMs(10000)
    Q.step(1, function()
        M.on = false
        Q.say(string.format("LEG %s: fps=%d worst=%d over33=%d", nm, math.floor(M.n * 1000 / M.sum), M.worst, M.o))
        local l = {}
        for k, r in pairs(T) do l[#l + 1] = { k, r } end
        table.sort(l, function(a, b) return a[2].sum > b[2].sum end)
        for i = 1, math.min(9, #l) do local r = l[i][2]; Q.say(string.format("   %s calls=%d total=%dms worst=%dms over15=%d", l[i][1], r.n, r.sum, r.worst, r.big)) end
    end)
end
leg("Loot, full floor", "loot", 0)
leg("Loot, bare floor", "loot", 30)
leg("Crafting, full floor", "craft", 0)
leg("Crafting, bare floor", "craft", 30)
Q.step(2, function() Events.OnRenderTick.Remove(h); for _, f in ipairs(und) do f() end end)
Q.start()
