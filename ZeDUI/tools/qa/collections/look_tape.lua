-- ZeDUI/tools/qa/collections/look_tape.lua  (Dec 14 2026, Build; tag lok): what DrawTape.lua plays back is what the item
-- lists draw for real. Each drawn frame, both lists draw twice on a Java object that writes every call down: once with
-- the tapes off, once on; the calls, the surfaces' claims and the click zones have to be the same, number for number.
-- Scrolled, picked rows, an open stack, the pointer's place as it falls. Then the time of both lists, off against on.
-- (Dec 21 2026: the same scenes again with the pointer parked off both windows, where a whole list plays back in one
-- go (DrawTape.lua's whole list); the view buttons' and the band's rects are compared too; and the time of the rows'
-- tapes alone against the whole lists'.)
--   py -3 whole_run.py 0 --look look_tape --nodebug --wait
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local fails = 0
local function check(ok, what, got) if not ok then fails = fails + 1 end say((ok and "PASS " or "FAIL ") .. what .. " | " .. tostring(got)) end
local DT = ZeD.DrawTape
local mode, frames, whole = nil, 0, 0
local calls, diffs, shown, played, wholes = 0, 0, 0, 0, 0
local play0 = DT.play
DT.play = function(panel, tp, y) played = played + 1; if tp.gv then wholes = wholes + 1 end; return play0(panel, tp, y) end

local LOG, real = nil, nil
local JO = setmetatable({}, { __index = function(_, name)
    return function(_, ...)
        local n = select("#", ...)
        local s = name
        for i = 1, n do s = s .. " " .. tostring((select(i, ...))) end
        if string.sub(name, 1, 4) == "Draw" or string.find(name, "tencil", 1, true) then LOG[#LOG + 1] = s end
        return real[name](real, ...)
    end
end })
local function drawOn(panel, f, off)
    DT.off = off
    LOG, real = {}, panel.javaObject
    local win = ZeD.Surface.windowOf(panel)
    local c0 = win._srfCur and win._srfCur.n or 0
    panel.javaObject = JO
    local ok, e = pcall(f, panel)
    if panel.javaObject ~= JO then say("FAIL the Java object was not put back: " .. tostring(panel.javaObject)); fails = fails + 1 end
    panel.javaObject = real
    if not ok then fails = fails + 1; say("FAIL draw (" .. tostring(off) .. "): " .. tostring(e)) end
    local out = LOG
    for _, z in ipairs(panel._hitZones or {}) do
        out[#out + 1] = "zone " .. tostring(z.id) .. " " .. tostring(z.x) .. " " .. tostring(z.y) .. " " .. tostring(z.w) .. " " .. tostring(z.h)
    end
    -- what the drawing leaves for the clicks: the view buttons' rects, the band's, the rows' places
    for _, r in ipairs(panel._viewToggleRects or {}) do
        out[#out + 1] = "toggle " .. tostring(r.id or r.key or r.kind) .. " " .. tostring(r.x) .. " " .. tostring(r.y) .. " " .. tostring(r.w) .. " " .. tostring(r.h)
    end
    local cc = panel._cc
    out[#out + 1] = "band " .. tostring(cc and cc.hits and #cc.hits) .. " " .. tostring(cc and cc.row and (cc.row.y or cc.row[1])) .. " " .. tostring(cc and cc.strips and #cc.strips)
    out[#out + 1] = "grid " .. tostring(panel._gv and panel._gv.on) .. " " .. tostring(panel._gv and panel._gv.key) .. " " .. tostring(panel._gv and panel._gv.headLevel)
    local ny = 0
    for _ in pairs(panel._itemRenderYMap or {}) do ny = ny + 1 end
    out[#out + 1] = "row places " .. ny
    local c = win._srfCur
    if c then
        for i = c0 * 4 + 1, c.n * 4 do out[#out + 1] = "claim " .. tostring(c[i]) end
        c.n = c0
    end
    return out
end
local function compare(panel, f)
    local a = drawOn(panel, f, true)
    local b = drawOn(panel, f, false)
    calls = calls + #a
    if #a ~= #b then diffs = diffs + 1; if shown < 12 then shown = shown + 1; say("DIFF count " .. #a .. " / " .. #b) end end
    for i = 1, math.min(#a, #b) do
        if a[i] ~= b[i] then
            diffs = diffs + 1
            if shown < 12 then shown = shown + 1; say("DIFF " .. i .. " real " .. a[i] .. " | tape " .. b[i]) end
            break
        end
    end
    f(panel)
end
local wrapped = {}
-- sameOnly: a panel that is only compared (the tab strips), never timed with the lists
local function wrap(panel, sameOnly)
    if not panel or wrapped[panel] then return end
    local f = panel._onPrerender
    wrapped[panel] = f
    panel._onPrerender = function(self)
        if mode == "same" then
            if not sameOnly then frames = frames + 1 end
            return compare(self, f)
        end
        if sameOnly then return f(self) end
        local t = getTimestampMs()
        f(self)
        if mode then whole = whole + getTimestampMs() - t; frames = frames + 1 end
    end
end
local function panels() return RT.cw()._contentPanel, RT.ww()._contentPanel end
local function go(m, off) mode, frames, whole, DT.off = m, 0, 0, off end
local function time(what)
    local n = math.max(1, frames / 2)
    say(what .. "|both lists " .. string.format("%.3f", whole / n) .. " ms a drawn frame, " .. math.floor(n) .. " frames")
end
local function waitN(n) return function() return frames >= n end end
local added = {}
local THINGS = { "Base.Axe", "Base.Hammer", "Base.BaseballBat", "Base.Pistol", "Base.Apple", "Base.Apple", "Base.Apple", "Base.Book",
    "Base.BookCarpentry1", "Base.Magazine", "Base.Newspaper", "Base.WaterBottle", "Base.Bandage", "Base.Bandage", "Base.Nails", "Base.Nails",
    "Base.Screwdriver", "Base.Saw", "Base.Torch", "Base.Battery", "Base.Hat_BaseballCap", "Base.Jacket_Varsity", "Base.Pen", "Base.Candle",
    "Base.Lighter", "Base.KitchenKnife", "Base.Crisps", "Base.Steak", "Base.Plank", "Base.Plank" }
local function scene(what, f)
    return { 300, function()
        check(diffs == 0, "as drawn for real: " .. what, calls .. " calls, " .. diffs .. " frames unlike, " .. played .. " parts played, " .. wholes .. " of them whole lists")
        calls, diffs, shown, played, wholes = 0, 0, 0, 0, 0
        if f then f() end
        go("same", false)
    end, waitN(240) }
end
local function flip()
    local a = panels()
    ZeD.InventoryRenderer.flipGridKey(a._gv.key, a._playerObj)
end
local steps = {
    { 500, function() RT.pairOpen() end },
    { 2500, function()
        local inv = getPlayer():getInventory()
        for _, t in ipairs(THINGS) do local it = inv:AddItem(t); if it then added[#added + 1] = it end end
        say("things added " .. #added)
    end },
    { 3000, function()
        local a, b = panels()
        say("rows " .. tostring(a._flatItems and #a._flatItems) .. " " .. tostring(b._flatItems and #b._flatItems))
        wrap(a); wrap(b); go("same", false)
        -- (Dec 21 2026: the two tab strips too, whose tabs play their own tapes, ZeD_TabPx.lua)
        wrap(RT.cw()._tabStripPanel, true); wrap(RT.ww()._actionTabStrip, true)
    end },
    scene("at rest", function()
        local a = panels()
        a._scroll:setScrollPos(0.37)
    end),
    scene("scrolled", function()
        local a = panels()
        for i = 1, math.min(#a._flatItems, 24), 3 do a._selectedItems[a._flatItems[i]] = true end
    end),
    scene("rows picked", function()
        local a = panels()
        for _, s in pairs(a._stacks or {}) do if s.count > 1 and s.key then a._expandedStacks[s.key] = true end end
        for k in pairs(a._selectedItems) do a._selectedItems[k] = nil end
        a._scroll:setScrollPos(0)
    end),
    scene("stacks open", function() getCore():TakeFullScreenshot("look_tape.png"); flip() end),
    scene("as a grid", function()
        local a = panels()
        for i = 1, math.min(#a._flatItems, 24), 3 do a._selectedItems[a._flatItems[i]] = true end
        a._scroll:setScrollPos(0.4)
    end),
    scene("the grid scrolled, cells picked", function()
        getCore():TakeFullScreenshot("look_tape_grid.png")
        local a = panels()
        for k in pairs(a._selectedItems) do a._selectedItems[k] = nil end
        a._scroll:setScrollPos(0)
    end),
    -- the pointer off both windows and the belt: whole lists play back
    scene("back to the list", function()
        local a = panels()
        local cw, ww = RT.cw(), RT.ww()
        local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
        local function clear(x, y)
            for _, w in ipairs({ cw, ww }) do
                if x >= w:getX() - 8 and x < w:getX() + w:getWidth() + 8 and y >= w:getY() - 8 and y < w:getY() + w:getHeight() + 8 then return false end
            end
            return true
        end
        local px, py = nil, nil
        for _, c in ipairs({ { 0.5, 0.45 }, { 0.5, 0.2 }, { 0.5, 0.7 }, { 0.35, 0.5 }, { 0.65, 0.5 }, { 0.5, 0.08 }, { 0.02, 0.03 }, { 0.98, 0.03 } }) do
            local x, y = math.floor(sw * c[1]), math.floor(sh * c[2])
            if not px and clear(x, y) then px, py = x, y end
        end
        say("pointer parked at " .. tostring(px) .. "," .. tostring(py) .. " (was " .. getMouseX() .. "," .. getMouseY() .. "); windows " .. cw:getX() .. "," .. cw:getY() .. " " .. cw:getWidth() .. "x" .. cw:getHeight()
            .. " and " .. ww:getX() .. "," .. ww:getY() .. " " .. ww:getWidth() .. "x" .. ww:getHeight())
        if px then setMouseXY(px, py) end
    end),
    scene("whole: at rest", function()
        say("pointer now " .. getMouseX() .. "," .. getMouseY() .. ", whole lists kept off by: " .. tostring(DT.wholeBad))
        local a = panels()
        a._scroll:setScrollPos(0.37)
    end),
    scene("whole: scrolled", function()
        local a = panels()
        for i = 1, math.min(#a._flatItems, 24), 3 do a._selectedItems[a._flatItems[i]] = true end
    end),
    scene("whole: rows picked", function()
        local a = panels()
        for _, s in pairs(a._stacks or {}) do if s.count > 1 and s.key then a._expandedStacks[s.key] = true end end
        for k in pairs(a._selectedItems) do a._selectedItems[k] = nil end
        a._scroll:setScrollPos(0)
    end),
    scene("whole: stacks open", function() flip() end),
    scene("whole: as a grid", function()
        local a = panels()
        for i = 1, math.min(#a._flatItems, 24), 3 do a._selectedItems[a._flatItems[i]] = true end
        a._scroll:setScrollPos(0.4)
    end),
    scene("whole: the grid scrolled, cells picked", function()
        local a = panels()
        for k in pairs(a._selectedItems) do a._selectedItems[k] = nil end
        a._scroll:setScrollPos(0)
    end),
    -- the tab strips: another tab lit on each window, then back
    scene("whole: back to the list", function() say("tab Health " .. tostring(RT.charTab("health")) .. ", world Craft " .. tostring(RT.worldTab("craft"))) end),
    scene("tabs: Health and Craft lit", function() say("tab Skills " .. tostring(RT.charTab("skills"))) end),
    scene("tabs: Skills lit", function() say("tab Loot " .. tostring(RT.charTab("loot")) .. ", world Loot " .. tostring(RT.worldTab("loot"))) end),
    { 300, function() check(diffs == 0, "as drawn for real: tabs: back on Loot", diffs .. " frames unlike, whole lists kept off by: " .. tostring(DT.wholeBad)); go("time", true) end, waitN(240) },
    { 300, function() time("grid, off"); go("time", false) end, waitN(6000) },
    { 300, function() time("grid, on"); flip(); go("time", true) end, waitN(6000) },
    { 300, function() time("off"); go("time", false) end, waitN(8000) },
    { 300, function() time("on"); go("time", true) end, waitN(8000) },
    { 300, function() time("off again"); go("time", false); DT.wholeOff = true end, waitN(8000) },
    { 300, function() time("on, the rows' tapes alone"); DT.wholeOff = nil; go("time", false) end, waitN(8000) },
    { 300, function() time("on, whole lists (" .. wholes .. " played)"); DT.wholeOff = true; go("time", false) end, waitN(8000) },
    { 300, function() time("on, the rows' tapes alone, again"); DT.wholeOff = nil; go("time", false) end, waitN(8000) },
    { 300, function() time("on, whole lists, again"); mode = nil end, waitN(8000) },
    { 500, function()
        DT.off, DT.play, DT.wholeOff = false, play0, nil
        for p, f in pairs(wrapped) do p._onPrerender = f end
        local inv = getPlayer():getInventory()
        for _, it in ipairs(added) do inv:Remove(it) end
        say("VERDICT " .. (fails == 0 and "PASS" or "FAIL"))
    end },
}
local at, i, tick = getTimestampMs(), 1, nil
tick = function()
    local s = steps[i]
    if not s then Events.OnTickEvenPaused.Remove(tick); say("DONE"); return end
    if getTimestampMs() - at < s[1] or (s[3] and not s[3]() and getTimestampMs() - at < 110000) then return end
    i = i + 1; at = getTimestampMs()
    local ok, e = pcall(s[2])
    if not ok then fails = fails + 1; say("FAIL step " .. (i - 1) .. ": " .. tostring(e)) end
end
pcall(function() if isGamePaused() then UIManager.getSpeedControls():SetCurrentGameSpeed(1) end end)
Events.OnTickEvenPaused.Add(tick)
