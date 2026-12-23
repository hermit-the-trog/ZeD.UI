-- ZeDUI/tools/qa/collections/look_tape.lua  (Dec 14 2026, made anew Dec 22 2026, Build; tag lok): what DrawTape.lua plays
-- back is what ZeD draws for real. In each redraw both windows' list sides and their strips draw twice on a Java object
-- that writes every call down: once as in play, then with everything kept switched off. The calls, the surfaces' claims,
-- the click zones, the view buttons' and the band's rects, the rows' places and the title's words have to be the same,
-- number for number. The clock stands still in between. What no one tells the kept drawing of (the script changes a list
-- without a press) may be late, LATE at most; the longest is said.
--   at rest, scrolled, rows picked, stacks open, a grid; a pointer of the script's own resting on a row, drawn down the
--   list, on the heading, the column heads, the band and the bar, on the grid's cells; things waiting and moving out of
--   the bag into a crate; two containers side by side; other tabs lit
-- Then the time of both sides: everything for real, the rows kept, whole lists kept, the sides at rest.
--   py -3 whole_run.py 0 --look look_tape --nodebug --wait
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local fails = 0
local function check(ok, what, got) if not ok then fails = fails + 1 end say((ok and "PASS " or "FAIL ") .. what .. " | " .. tostring(got)) end
local DT = ZeD.DrawTape
local clock, flr = getTimestampMs, math.floor
local p = getPlayer()
local mode, frames, whole = nil, 0, 0
local calls, diffs, shown = 0, 0, 0
local N = {}                                   -- (this scene's counts: lists played whole, sides played, rows made anew)
local rows0 = 0
local play0, list0 = DT.play, DT.list
DT.list = function(panel, tp) N.lists = (N.lists or 0) + 1; return list0(panel, tp) end
DT.play = function(panel, tp, y, from, to, x0)
    if panel._stills and tp == panel._stills.list then N.sides = (N.sides or 0) + 1 end
    return play0(panel, tp, y, from, to, x0)
end

-- ------------------------------------------------------------------ the pointer (look_drops.lua's)
local point, sweep, realX, realY, realOver = nil, nil, getMouseX, getMouseY, ISUIElement.isMouseOver
local function pointer(x, y)
    sweep = nil
    if not x then
        if point then getMouseX, getMouseY, ISUIElement.isMouseOver = realX, realY, realOver; point = nil end
        return
    end
    if not point then
        getMouseX = function() return point[1] end
        getMouseY = function() return point[2] end
        ISUIElement.isMouseOver = function(self) return self.javaObject ~= nil and self:isPointOver(point[1], point[2]) == true end
    end
    point = { flr(x), flr(y) }
end

-- ------------------------------------------------------------------ drawing on a Java object that writes down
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
    LOG, real = {}, panel.javaObject
    local win = ZeD.Surface.windowOf(panel)
    local c0 = win._srfCur and win._srfCur.n or 0
    panel.javaObject = JO
    DT.off = off
    local ok, e = pcall(f, panel)
    DT.off = false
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
    local ny, sy = 0, 0
    for _, y in pairs(panel._itemRenderYMap or {}) do ny = ny + 1; if type(y) == "number" then sy = sy + y end end
    out[#out + 1] = "row places " .. ny .. " " .. sy
    out[#out + 1] = "words " .. tostring(win._statusLine) .. " / " .. tostring(win._titleBase) .. " / " .. tostring(win._titleSub) .. " / " .. tostring(win._titleCount)
    for _, st in ipairs(win.titleStats or {}) do out[#out + 1] = "stat " .. tostring(st.text) end
    local c = win._srfCur
    if c then
        for i = c0 * 4 + 1, c.n * 4 do out[#out + 1] = "claim " .. tostring(c[i]) end
        if not off then c.n = c0 end      -- (the second draw's are this redraw's)
    end
    return out
end
local LATE = 1000              -- (ms: a row that came out the same is kept up to 680, waits its turn, and its side is played 240 more. Seen: 485)
local late, since = 0, {}      -- (the longest a panel was unlike, this scene; since when each is)
local function compare(panel, f)
    local t = clock()
    getTimestampMs = function() return t end
    local b = drawOn(panel, f, false)
    local a = drawOn(panel, f, true)
    getTimestampMs = clock
    calls = calls + #a
    local unlike = nil
    for i = 1, math.min(#a, #b) do if a[i] ~= b[i] then unlike = i; break end end
    if not unlike and #a ~= #b then unlike = math.min(#a, #b) + 1 end
    if not unlike then since[panel] = nil; return end
    diffs = diffs + 1
    since[panel] = since[panel] or t
    local ms = t - since[panel]
    if ms > late then late = ms end
    if (ms == 0 and shown < 4) or (ms > LATE and shown < 10) then
        shown = shown + 1
        say("DIFF " .. ms .. " ms " .. tostring(panel == RT.cw()._contentPanel and "char" or panel == RT.ww()._contentPanel and "world" or "strip") .. " call " .. unlike .. " of " .. #a .. "/" .. #b
            .. " | real " .. tostring(a[unlike]) .. " | kept " .. tostring(b[unlike]))
    end
end
local wrapped = {}
-- sameOnly: a panel that is only compared (the strips), never timed with the lists
local function wrap(panel, sameOnly)
    if not panel or wrapped[panel] then return end
    local f = panel._onPrerender
    if not f then return end
    wrapped[panel] = f
    panel._onPrerender = function(self)
        if mode == "same" then
            if not sameOnly then frames = frames + 1 end
            return compare(self, f)
        end
        if sameOnly then return f(self) end
        local t = clock()
        f(self)
        if mode then whole = whole + clock() - t; frames = frames + 1 end
    end
end
local function panels() return RT.cw()._contentPanel, RT.ww()._contentPanel end
local function go(m) mode, frames, whole, N, rows0 = m, 0, 0, {}, DT.rowsMade or 0 end
local function waitN(n) return function() return frames >= n end end

-- ------------------------------------------------------------------ the scenes' things
local added, objs = {}, {}
local THINGS = { "Base.Axe", "Base.Hammer", "Base.BaseballBat", "Base.Pistol", "Base.Apple", "Base.Apple", "Base.Apple", "Base.Book",
    "Base.BookCarpentry1", "Base.Magazine", "Base.Newspaper", "Base.WaterBottle", "Base.Bandage", "Base.Bandage", "Base.Nails", "Base.Nails",
    "Base.Screwdriver", "Base.Saw", "Base.Torch", "Base.Battery", "Base.Hat_BaseballCap", "Base.Jacket_Varsity", "Base.Pen", "Base.Candle",
    "Base.Lighter", "Base.KitchenKnife", "Base.Crisps", "Base.Steak", "Base.Plank", "Base.Plank" }
local function crate(dx, n)
    local o = nil
    pcall(function()
        local sq = getCell():getGridSquare(flr(p:getX() + dx), flr(p:getY()), 0)
        o = IsoObject.new(getCell(), sq, "carpentry_01_16")
        o:createContainersFromSpriteProperties()
        sq:AddTileObject(o)
        o:getContainer():setExplored(true)
        for i = 1, n do o:getContainer():AddItem(THINGS[(i - 1) % #THINGS + 1]) end
    end)
    objs[#objs + 1] = o
    return o and o:getContainer()
end
local function busy()
    local q = nil
    pcall(function() q = ISTimedActionQueue.getTimedActionQueue(p) end)
    return q ~= nil and q.queue ~= nil and #q.queue > 0
end
local big, small
local before, wait = nil, nil
-- a scene: its name, what sets it up, how long it is watched (240 drawn sides, or until done(): the next step waits for it)
local function scene(what, set, done)
    local w = wait
    wait = done or waitN(240)
    return { 300, function()
        if before then
            local n = math.max(1, frames)
            check(late <= LATE, "as drawn for real: " .. before, calls .. " calls, " .. diffs .. " of " .. frames .. " sides unlike, " .. late .. " ms at the longest; kept: whole lists " .. (N.lists or 0) .. ", sides " .. (N.sides or 0)
                .. "; rows worked out anew " .. string.format("%.1f", ((DT.rowsMade or 0) - rows0) / n) .. " a side" .. (DT.wholeBad and ", not kept for " .. tostring(DT.wholeBad) or "") .. (DT.stillBad and ", side " .. tostring(DT.stillBad) or ""))
        end
        calls, diffs, shown, late, since, before, DT.wholeBad, DT.stillBad = 0, 0, 0, 0, {}, what, nil, nil
        mode = nil
        if set then set() end
        go("same")
    end, w }
end
local function flip()
    local a = panels()
    ZeD.InventoryRenderer.flipGridKey(a._gv.key, a._playerObj)
end
local function pick(a, on)
    for k in pairs(a._selectedItems) do a._selectedItems[k] = nil end
    if on then for i = 1, math.min(#a._flatItems, 24), 3 do a._selectedItems[a._flatItems[i]] = true end end
end
-- a place on a panel, as a share of its width and of its rows' part
local function at(c, fx, fy) return c:getAbsoluteX() + c:getWidth() * fx, c:getAbsoluteY() + c._scroll.y + c._scroll.height * fy end
local function off()          -- off both windows
    local cw, ww = RT.cw(), RT.ww()
    local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
    for _, c in ipairs({ { 0.5, 0.45 }, { 0.5, 0.2 }, { 0.5, 0.7 }, { 0.35, 0.5 }, { 0.65, 0.5 }, { 0.5, 0.08 }, { 0.02, 0.03 }, { 0.98, 0.03 } }) do
        local x, y, free = flr(sw * c[1]), flr(sh * c[2]), true
        for _, w in ipairs({ cw, ww }) do
            if x >= w:getX() - 8 and x < w:getX() + w:getWidth() + 8 and y >= w:getY() - 8 and y < w:getY() + w:getHeight() + 8 then free = false end
        end
        if free then return pointer(x, y) end
    end
    say("no place off the windows for the pointer")
end
local function drawn(c, fx, f0, f1)
    local x, y = at(c, fx, f0)
    pointer(x, y)
    local _, y1 = at(c, fx, f1)
    sweep = { t0 = clock(), ms = 6000, y0 = y, y1 = y1 }
end
-- the four ways the sides are drawn, timed
local WAYS = { { "all for real", function() DT.off = true end }, { "the rows kept", function() DT.wholeOff, DT.stillOff = true, true end },
    { "whole lists kept", function() DT.stillOff = true end }, { "the sides at rest", function() end } }
local function timed(name)
    local out = {}
    for i, way in ipairs(WAYS) do
        out[#out + 1] = { 200, function() DT.off, DT.wholeOff, DT.stillOff = false, nil, false; way[2]() end }
        out[#out + 1] = { 600, function() go("time") end }
        out[#out + 1] = { 200, function()
            mode = nil
            say("TIME " .. name .. " | " .. way[1] .. " | both sides " .. string.format("%.3f", whole / math.max(1, frames / 2)) .. " ms a redraw, " .. flr(frames / 2) .. " redraws")
            DT.off, DT.wholeOff, DT.stillOff = false, nil, false
        end, waitN(1800) }
    end
    return out
end

local steps = {
    { 500, function() RT.pairOpen(); off() end },
    { 2500, function()
        local inv = p:getInventory()
        for _, t in ipairs(THINGS) do local it = inv:AddItem(t); if it then added[#added + 1] = it end end
        big, small = crate(1, 120), crate(-1, 0)
        say("things added " .. #added .. ", crates " .. tostring(big ~= nil) .. " " .. tostring(small ~= nil))
    end },
    { 1000, function() pcall(ZeD_WorldWindow.selectContainer, big, 200, 0) end },
    { 3000, function()
        local a, b = panels()
        say("rows " .. tostring(a._flatItems and #a._flatItems) .. " " .. tostring(b._flatItems and #b._flatItems))
        wrap(a); wrap(b)
        wrap(RT.cw()._tabStripPanel, true); wrap(RT.ww()._actionTabStrip, true)
        wrap(RT.cw()._containerStrip, true); wrap(RT.ww()._containerStrip, true)
    end },
    scene("at rest"),
    scene("scrolled", function() local a, b = panels(); a._scroll:setScrollPos(0.37); b._scroll:setScrollPos(0.52) end),
    scene("rows picked", function() local a, b = panels(); pick(a, true); pick(b, true) end),
    scene("stacks open", function()
        local a, b = panels()
        pick(a); pick(b)
        for _, c in ipairs({ a, b }) do
            for _, s in pairs(c._stacks or {}) do if s.count > 1 and s.key then c._expandedStacks[s.key] = true end end
            c._scroll:setScrollPos(0)
        end
    end),
    scene("stacks shut again", function() local a, b = panels(); a._expandedStacks, b._expandedStacks = {}, {} end),
    -- the pointer
    scene("the pointer resting on a row", function() local _, b = panels(); pointer(at(b, 0.4, 0.5)) end),
    scene("the pointer drawn down the World list", function() local _, b = panels(); drawn(b, 0.4, 0.02, 0.98) end, waitN(720)),
    scene("the pointer drawn down the character's", function() local a = panels(); drawn(a, 0.4, 0.02, 0.98) end, waitN(720)),
    scene("the pointer on the column heads", function() local _, b = panels(); local x = at(b, 0.4, 0); pointer(x, b:getAbsoluteY() + b._scroll.y - 6) end),
    scene("the pointer on the heading", function() local _, b = panels(); pointer(b:getAbsoluteX() + 60, b:getAbsoluteY() + 12) end),
    scene("the pointer on the band under the list", function() local _, b = panels(); pointer(b:getAbsoluteX() + 60, b:getAbsoluteY() + b:getHeight() - 14) end),
    scene("the pointer on the scroll bar", function() local _, b = panels(); pointer(b:getAbsoluteX() + b._scroll.x + 5, select(2, at(b, 0, 0.6))) end),
    scene("the pointer off the windows", off),
    scene("a row picked under the pointer", function() local _, b = panels(); pointer(at(b, 0.4, 0.5)); pick(b, true) end),
    scene("the pointer gone from it", function() off(); local _, b = panels(); pick(b) end),
    -- the grid
    scene("as a grid", function() getCore():TakeFullScreenshot("look_tape.png"); flip() end),
    scene("the grid scrolled, cells picked", function() local a, b = panels(); pick(a, true); a._scroll:setScrollPos(0.4) end),
    scene("the pointer drawn over the grid", function() local a = panels(); pick(a); drawn(a, 0.3, 0.02, 0.98) end, waitN(720)),
    scene("the grid, the pointer gone", off),
    scene("back to the list", function() getCore():TakeFullScreenshot("look_tape_grid.png"); flip() end),
    -- what changes with no press to tell of it
    scene("names and favorites changed", function()
        for i = 1, #added, 2 do pcall(function() added[i]:setName("Renamed " .. i); added[i]:setCustomName(true) end) end
        for i = 2, #added, 2 do pcall(function() added[i]:setFavorite(true) end) end
    end),
    scene("things worn down", function()
        for _, it in ipairs(added) do pcall(function() if it:getConditionMax() > 1 then it:setCondition(math.max(1, flr(it:getConditionMax() / 3))) end end) end
    end),
    scene("one in hand, then none", function() pcall(function() p:setPrimaryHandItem(added[1]) end) end),
    scene("... and put away", function()
        p:setPrimaryHandItem(nil)
        for i = 2, #added, 2 do pcall(function() added[i]:setFavorite(false) end) end
    end),
    -- things waiting and moving
    scene("fourteen things put away, one after another", function()
        pcall(ZeD_WorldWindow.selectContainer, small, 200, 0)
        for i = 1, 14 do pcall(function() ISTimedActionQueue.add(ISInventoryTransferAction:new(p, added[i], p:getInventory(), small)) end) end
    end, function() return frames > 120 and not busy() end),
    scene("... and looked at after", function() local n = 0; for i = 1, 14 do if added[i]:getContainer() == small then n = n + 1 end end; say("in the crate now " .. n .. " of 14") end),
    scene("they come back, the pointer drawn over the list", function()
        local a = panels(); drawn(a, 0.4, 0.02, 0.98)
        for i = 1, 14 do pcall(function() ISTimedActionQueue.add(ISInventoryTransferAction:new(p, added[i], small, p:getInventory())) end) end
    end, function() return frames > 120 and not busy() end),
    scene("... all still again", off),
    -- side by side
    scene("two containers side by side", function()
        pcall(ZeD_WorldWindow.selectContainer, big, 200, 0)
        say("second column " .. tostring(ZeD_WorldWindow.toggleColumn(small, 0)) .. ", picked " .. #(RT.ww()._mcSelected or {}))
    end),
    scene("... the second one scrolled", function() local _, b = panels(); say("columns " .. tostring(b._colStates and #b._colStates)); local cs = b._colStates and b._colStates[1]; if cs and cs.scroll then cs.scroll:setScrollPos(0.3) end end),
    scene("... the pointer drawn over them", function() local _, b = panels(); local x, y = b:getAbsoluteX() + b:getWidth() * 0.3, b:getAbsoluteY(); pointer(x, y + 80); sweep = { t0 = clock(), ms = 6000, y0 = y + 20, y1 = y + b:getHeight() - 10 } end, waitN(720)),
    scene("one again", function() off(); ZeD_WorldWindow.toggleColumn(small, 0); pcall(ZeD_WorldWindow.selectContainer, big, 200, 0); say("picked " .. #(RT.ww()._mcSelected or {})) end),
    -- the tab strips
    scene("Health and Craft lit", function() say("tab Health " .. tostring(RT.charTab("health")) .. ", world Craft " .. tostring(RT.worldTab("craft"))) end),
    scene("back on Loot", function() say("tab Loot " .. tostring(RT.charTab("loot")) .. ", world Loot " .. tostring(RT.worldTab("loot"))) end),
    scene("end", function() pcall(ZeD_WorldWindow.selectContainer, big, 200, 0) end),
    { 300, function() mode = nil end, wait },
}
local function add(list) for _, s in ipairs(list) do steps[#steps + 1] = s end end
add(timed("at rest"))
steps[#steps + 1] = { 300, function() local _, b = panels(); pointer(at(b, 0.4, 0.5)) end }
add(timed("the pointer on a row"))
steps[#steps + 1] = { 300, function() local _, b = panels(); drawn(b, 0.4, 0.05, 0.95) end }
add(timed("the pointer drawn along the list"))
steps[#steps + 1] = { 300, function() off(); flip() end }
add(timed("the character's as a grid, at rest"))
steps[#steps + 1] = { 500, function()
    flip()
    pointer(nil)
    DT.off, DT.wholeOff, DT.stillOff, DT.play, DT.list = false, nil, false, play0, list0
    for q, f in pairs(wrapped) do q._onPrerender = f end
    for _, it in ipairs(added) do pcall(function() it:getContainer():Remove(it) end) end
    for _, o in ipairs(objs) do pcall(function() o:getSquare():transmitRemoveItemFromSquare(o) end) end
    say("VERDICT " .. (fails == 0 and "PASS" or "FAIL"))
end }
local since, i, tick = clock(), 1, nil
tick = function()
    if sweep and point then         -- the pointer drawn from one height to another and back
        local f = ((clock() - sweep.t0) % sweep.ms) / sweep.ms
        f = f < 0.5 and f * 2 or 2 - f * 2
        point[2] = flr(sweep.y0 + (sweep.y1 - sweep.y0) * f)
    end
    local s = steps[i]
    if not s then Events.OnTickEvenPaused.Remove(tick); say("DONE"); return end
    if clock() - since < s[1] or (s[3] and not s[3]() and clock() - since < 60000) then return end
    i = i + 1; since = clock()
    local ok, e = pcall(s[2])
    if not ok then fails = fails + 1; say("FAIL step " .. (i - 1) .. ": " .. tostring(e)) end
end
pcall(function() if isGamePaused() then UIManager.getSpeedControls():SetCurrentGameSpeed(1) end end)
Events.OnTickEvenPaused.Add(tick)
say("start")
