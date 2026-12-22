-- ZeDUI/tools/qa/collections/look_cost.lua  (Dec 22 2026, Build; tag lok): what a redraw of the interface is made of.
--   1. the price of one of each thing the interface's Lua does (a Lua call, a table read, a question to the game, a rectangle,
--      a word, a picture), in millionths of a second: COST <what> <µs>
--   2. with both windows open and nothing happening, and with them shut: how many calls to the game each of ZeD's panels makes
--      in one redraw, by kind: CALLS <panel> <n> (rects, words, pictures, questions, others)
--   3. what each kept drawing (DrawTape.lua) holds: TAPE <panel> <id> <n>
--   py -3 whole_run.py 0 --look look_cost --nodebug --high
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local now, flr = getTimestampMs, math.floor
local p = getPlayer()
pcall(function() p:setGodMod(true); p:setInvisible(true); p:setGhostMode(true) end)
pcall(function() UIManager.getDebugConsole():setVisible(false) end)
local zed = ZeD_CharacterWindow ~= nil and RT ~= nil

-- 1. the prices: a panel of its own, which does N of one thing in each redraw
local font, tex = UIFont.NewSmall, getTexture("media/ui/white.png") or getTexture("white.png")
local icon = p:getInventory():getItems():size() > 0 and p:getInventory():getItems():get(0):getTex() or tex
local T0 = { a = 1, b = { c = 2 } }
local function fn3(a, b, c) return a end
local upv = 0
local tests = {
    { "an empty turn of a loop", function(jo, n) for i = 1, n do end end },
    { "a Lua function called", function(jo, n) for i = 1, n do fn3(i, 1, 2) end end },
    { "a table read by name", function(jo, n) local t, x = T0, 0 for i = 1, n do x = t.a end end },
    { "a small table made", function(jo, n) for i = 1, n do local t = { k = 1, x = i, y = 2, w = 3, h = 4 } end end },
    { "words joined (three)", function(jo, n) for i = 1, n do local s = "a" .. i .. "b" end end },
    { "a pcall of a Lua function", function(jo, n) for i = 1, n do pcall(fn3, i, 1, 2) end end },
    { "a question to the game (getX)", function(jo, n) for i = 1, n do jo:getX() end end },
    { "the clock (getTimestampMs)", function(jo, n) for i = 1, n do getTimestampMs() end end },
    { "a rectangle", function(jo, n) for i = 1, n do jo:DrawTextureScaledColor(nil, 5, 5, 20, 3, 0.1, 0.1, 0.1, 0.02) end end },
    { "a word of 13 letters", function(jo, n) for i = 1, n do jo:DrawText(font, "Kitchen Knife", 5, 5, 0.1, 0.1, 0.1, 0.02) end end },
    { "a word of 4 letters", function(jo, n) for i = 1, n do jo:DrawText(font, "0.30", 5, 5, 0.1, 0.1, 0.1, 0.02) end end },
    { "a picture", function(jo, n) for i = 1, n do jo:DrawTextureScaledAspect(icon, 5, 5, 20, 20, 0.1, 0.1, 0.1, 0.02) end end },
    { "a word measured", function(jo, n) local tm = getTextManager() for i = 1, n do tm:MeasureStringX(font, "Kitchen Knife") end end },
    { "a clip set and cleared", function(jo, n) for i = 1, n do jo:setStencilRect(0, 0, 50, 50); jo:clearStencilRect() end end },
}
local bench = ISPanel:derive("ZQ_CostPanel")
function bench:prerender()
    local t = self.test
    if not t or not self.go then return end
    local a = now()
    t[2](self.javaObject, self.n)
    t.ms, t.n, t.rounds = (t.ms or 0) + (now() - a), (t.n or 0) + self.n, (t.rounds or 0) + 1
end
function bench:render() end

-- 2. calls to the game by panel: each panel's javaObject put behind a counter for one redraw
local RECT = { DrawTextureScaledColor = true }
local WORD = { DrawText = true, DrawTextRight = true, DrawTextCentre = true }
local PIC = { DrawTextureScaledAspect = true, DrawTextureScaled = true, DrawSubTextureRGBA = true, DrawTextureColor = true, DrawTexture = true, DrawTextureScaledUniform = true, DrawTextureAngle = true }
local function counted(panel)
    local real = panel.javaObject
    if not real then return nil end
    local c = { rect = 0, word = 0, pic = 0, ask = 0, clip = 0, other = 0, names = {} }
    local fns = {}
    local px = {}
    setmetatable(px, { __index = function(_, name)
        local f = fns[name]
        if not f then
            f = function(_, ...)
                if RECT[name] then c.rect = c.rect + 1 elseif WORD[name] then c.word = c.word + 1 elseif PIC[name] then c.pic = c.pic + 1
                elseif name == "setStencilRect" or name == "clearStencilRect" then c.clip = c.clip + 1
                elseif name:sub(1, 3) == "get" or name:sub(1, 2) == "is" then c.ask = c.ask + 1 else c.other = c.other + 1 end
                c.names[name] = (c.names[name] or 0) + 1
                return real[name](real, ...)
            end
            fns[name] = f
        end
        return f
    end })
    return px, real, c
end
local function each(list, name, panel)
    if not panel or not panel.javaObject or not panel.getIsVisible then return end
    local ok, vis = pcall(function() return panel:getIsVisible() end)
    if not ok or not vis then return end
    list[#list + 1] = { name, panel }
end
local function panels()
    local l = {}
    for _, w in ipairs({ { "char", RT.cw() }, { "world", RT.ww() } }) do
        local win = w[2]
        if win and win:getIsVisible() then
            each(l, w[1], win)
            local seen = {}
            local n = 0
            for k, v in pairs(win) do
                if type(v) == "table" and v.javaObject and v.parent == win and not seen[v] and v.prerender then
                    seen[v] = true
                    each(l, w[1] .. "/" .. tostring(k), v)
                end
            end
        end
    end
    if ZeD.Belt and ZeD.Belt.get then each(l, "belt", ZeD.Belt.get(0)) end
    if ZeD_BeltHUD then
        local ui = UIManager.getUI()
        for i = 0, ui:size() - 1 do
            local t = ui:get(i):getTable()
            if t and t ~= RT.cw() and t ~= RT.ww() and t.javaObject and t.Type and not (t == bench.one) then each(l, "top " .. tostring(t.Type) .. " " .. i, t) end
        end
    end
    return l
end
local function countAll(what)
    local rows, total = {}, { rect = 0, word = 0, pic = 0, ask = 0, clip = 0, other = 0 }
    local held = {}
    for _, e in ipairs(panels()) do
        local px, real, c = counted(e[2])
        if px then e[2].javaObject = px; held[#held + 1] = { e[2], real, px, c, e[1] } end
    end
    return function()
        for _, h in ipairs(held) do
            if h[1].javaObject == h[3] then h[1].javaObject = h[2] end
            local c = h[4]
            local n = c.rect + c.word + c.pic + c.ask + c.clip + c.other
            if n > 0 then
                local top = {}
                for k, v in pairs(c.names) do top[#top + 1] = { k, v } end
                table.sort(top, function(a, b) return a[2] > b[2] end)
                local w = {}
                for i = 1, math.min(6, #top) do w[#w + 1] = top[i][1] .. " " .. top[i][2] end
                rows[#rows + 1] = { n, string.format("CALLS %s | %s | %d (rects %d, words %d, pictures %d, questions %d, clips %d, others %d) | %s", what, h[5], n, c.rect, c.word, c.pic, c.ask, c.clip, c.other, table.concat(w, ", ")) }
            end
            for k in pairs(total) do total[k] = total[k] + c[k] end
        end
        table.sort(rows, function(a, b) return a[1] > b[1] end)
        for _, r in ipairs(rows) do say(r[2]) end
        say(string.format("CALLS %s | all | rects %d, words %d, pictures %d, questions %d, clips %d, others %d", what, total.rect, total.word, total.pic, total.ask, total.clip, total.other))
    end
end
local function tapes()
    for _, e in ipairs(panels()) do
        local all = e[2]._drawTapes
        if all then
            for key, s in pairs(all.of) do
                local ids = {}
                for id, tp in pairs(s.tapes) do ids[#ids + 1] = tostring(type(id) == "string" and id or type(id)) .. " " .. tp.n end
                say("TAPE " .. e[1] .. " | " .. tostring(key):sub(1, 30) .. " | " .. table.concat(ids, ", "):sub(1, 400))
            end
        end
    end
end

local steps = {}
local function step(ms, f) steps[#steps + 1] = { ms, f } end
bench.one = nil
step(3000, function()
    local b = bench:new(0, 0, 60, 60)
    b:initialise(); b:instantiate(); b:addToUIManager()
    bench.one = b
end)
for _, t in ipairs(tests) do
    step(300, function() bench.one.test, bench.one.n, bench.one.go = t, 2000, true end)
    step(700, function()
        bench.one.go = false
        say(string.format("COST %s | %.2f", t[1], (t.ms or 0) * 1000 / math.max(1, t.n or 1)) .. " | " .. tostring(t.rounds) .. " redraws of " .. tostring(bench.one.n))
    end)
end
step(300, function() bench.one:removeFromUIManager() end)
if zed then
    step(500, function() RT.pairShut() end)
    local fin
    -- (a run of redraws each counted on its own: a kept drawing's frame, and the frame that makes it again)
    for i = 1, 3 do
        step(1500, function() fin = countAll("shut " .. i) end)
        step(17, function() fin() end)
    end
    step(500, function() RT.pairOpen() end)
    step(4000, function() tapes() end)
    for i = 1, 5 do
        step(1100, function() fin = countAll("open " .. i) end)
        step(17, function() fin() end)
    end
end
say("start; ZeD-GUI " .. (zed and "on" or "off"))
local i, at, tick = 1, now(), nil
tick = function()
    local s = steps[i]
    if not s then Events.OnRenderTick.Remove(tick); say("DONE"); return end
    local t = now()
    if t - at < s[1] then return end
    i, at = i + 1, t
    local ok, e = pcall(s[2])
    if not ok then say("step " .. (i - 1) .. " failed: " .. tostring(e)) end
end
Events.OnRenderTick.Add(tick)
