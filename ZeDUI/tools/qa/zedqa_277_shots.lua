-- ZeDUI/tools/qa/zedqa_277_shots.lua  (Dec 1 2026, QA; tag q277s): IN GAME, the pictures of the Worn and held strip
-- (punch list 277) the director asked for again: "I cannot see the bold line and the worn or held because the hammer row
-- is not collapsed, or it is not scrolled, or both. Scroll down, please." The list sorted by name with every stack
-- closed, scrolled to its end so the strip and its line show; then the strip folded by a click, scrolled to the end
-- again. Pictures q277s_open, q277s_folded. Puts back the sort, the open stacks, the scroll and the fold.
if not RT then
    print("ZEDQA q277s FAIL the kit (rt_kit.lua) is not loaded")
    print("ZEDQA q277s VERDICT FAIL 1")
    print("ZEDQA q277s DONE")
    return
end
local Q = RT.make("q277s")
local S = {}
local H = {}
local function say(s) print("ZEDQA q277s " .. tostring(s)) end
function H.shot(name) local ok = pcall(function() getCore():TakeFullScreenshot(name .. ".png") end); say((ok and "shot " or "ERR shot ") .. name) end
function H.cc() local w = RT.cw(); return w and w._mainContent end
function H.zone(c, id) for _, z in ipairs((c and c._hitZones) or {}) do if z.id == id then return z end end return nil end
function H.click(c, z)
    local x, y = z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2)
    c:onMouseDown(x, y); c:onMouseUp(x, y)
end
function H.bottom(c) if c and c._scroll and c._scroll.setScrollPos then pcall(function() c._scroll:setScrollPos(1000000) end) end end
-- (the worn and held things can be taller than the window: scrolled to the very end, the strip itself is above the
-- rows in view) scrolls down a step at a time until the strip's heading is in the upper third of the list
function H.toStrip(c)
    if not (c and c._scroll and c._scroll.setScrollPos) then return false end
    local z = H.zone(c, "cat:zed:worn")
    if z and z.y < c:getHeight() / 3 then return true end
    local pos = c._scroll.scrollPos or 0   -- (0 to 1, the share of the list scrolled: ZeD_ScrollbarState)
    if pos >= 1 then return true end
    pcall(function() c._scroll:setScrollPos(pos + 0.02) end)
    return false
end

Q.step(5, function()
    S.winsWere = RT.isOpen()
    RT.pairOpen()
    RT.worldTab("loot")
    local c = H.cc()
    S.sortWas = c and { c._sortCol, c._sortAsc }
    S.openWas = c and c._expandedStacks
    S.scrollWas = c and c._scroll and c._scroll.scrollPos
    S.wornOptWas = ZeD.Settings.wornListOption and ZeD.Settings.wornListOption:getValue()
    pcall(function() ZeD.Settings.wornListOption:setValue(1) end)
    if c then
        c._sortCol, c._sortAsc = "name", true
        c._expandedStacks = {}   -- every stack closed (the claw hammers' too)
    end
end)
Q.step(20, function() local c = H.cc(); if c and c._scroll and c._scroll.setScrollPos then pcall(function() c._scroll:setScrollPos(0) end) end end)
Q.waitFor(3, 600, function()
    local c = H.cc()
    return c ~= nil and c._wornFold == false and H.toStrip(c)
end, function(ok)
    local c = H.cc()
    Q.check(ok, "277: every stack closed, scrolled down to the Worn and held strip (its heading in the upper third)",
        c and ("from row " .. tostring(c._wornFrom) .. ", " .. tostring(c._wornN) .. " things") or "no list")
    H.shot("q277s_open")
    local z = H.zone(c, "cat:zed:worn")
    if z then H.click(c, z) end
end)
Q.waitFor(3, 120, function() local c = H.cc(); return c ~= nil and c._wornFold == true end, function(ok)
    Q.check(ok, "277: a click on the strip folds it")
end)
Q.step(20, function()
    H.bottom(H.cc())   -- (folded, the list is short: its end shows the strip with what is above it)
end)
Q.step(10, function()
    local c = H.cc()
    Q.check(H.zone(c, "cat:zed:worn") ~= nil, "277: folded, the strip still shows at the end of the list")
    H.shot("q277s_folded")
    local z = H.zone(c, "cat:zed:worn")
    if z then H.click(c, z) end
end)
Q.waitFor(3, 120, function() local c = H.cc(); return c ~= nil and c._wornFold == false end, function(ok)
    Q.check(ok, "277: a second click opens it again")
end)
Q.step(5, function()
    local c = H.cc()
    if c then
        if S.sortWas then c._sortCol, c._sortAsc = S.sortWas[1], S.sortWas[2] end
        c._expandedStacks = S.openWas or {}
        if S.scrollWas and c._scroll and c._scroll.setScrollPos then pcall(function() c._scroll:setScrollPos(S.scrollWas) end) end
    end
    if S.wornOptWas ~= nil then pcall(function() ZeD.Settings.wornListOption:setValue(S.wornOptWas) end) end
    RT.worldTab("loot")
    if not S.winsWere then RT.pairShut() end
end)
Q.start()
