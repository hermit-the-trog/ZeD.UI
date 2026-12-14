-- ZeDUI/tools/qa/collections/look_tape.lua  (Dec 14 2026, Build; tag lok): what DrawTape.lua plays back is what the item
-- lists draw for real. Each drawn frame, both lists draw twice on a Java object that writes every call down: once with
-- the tapes off, once on; the calls, the surfaces' claims and the click zones have to be the same, number for number.
-- Scrolled, picked rows, an open stack, the pointer's place as it falls. Then the time of both lists, off against on.
--   py -3 whole_run.py 0 --mods SkillRecoveryJournal --look look_tape --wait
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local fails = 0
local function check(ok, what, got) if not ok then fails = fails + 1 end say((ok and "PASS " or "FAIL ") .. what .. " | " .. tostring(got)) end
local DT = ZeD.DrawTape
local mode, frames, whole = nil, 0, 0
local calls, diffs, shown, played = 0, 0, 0, 0
local play0 = DT.play
DT.play = function(...) played = played + 1; return play0(...) end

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
local function wrap(panel)
    if not panel or wrapped[panel] then return end
    local f = panel._onPrerender
    wrapped[panel] = f
    panel._onPrerender = function(self)
        if mode == "same" then frames = frames + 1; return compare(self, f) end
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
        check(diffs == 0, "as drawn for real: " .. what, calls .. " calls, " .. diffs .. " frames unlike, " .. played .. " parts played")
        calls, diffs, shown, played = 0, 0, 0, 0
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
    { 300, function() check(diffs == 0, "as drawn for real: again", diffs); go("time", true) end, waitN(240) },
    { 300, function() time("grid, off"); go("time", false) end, waitN(6000) },
    { 300, function() time("grid, on"); flip(); go("time", true) end, waitN(6000) },
    { 300, function() time("off"); go("time", false) end, waitN(8000) },
    { 300, function() time("on"); go("time", true) end, waitN(8000) },
    { 300, function() time("off again"); go("time", false) end, waitN(8000) },
    { 300, function() time("on again"); mode = nil end, waitN(8000) },
    { 500, function()
        DT.off, DT.play = false, play0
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
