-- ZeDUI/tools/qa/zq_strip_dug.lua  (Dec 2 2026, QA; tag zq_strip_dug): the brown dug squares left in the field east of
-- the drag strip after zq_strip_clear (its after picture). zq_tidy2 (Nov 23) cleared the dirt sprites attached to the
-- grass there; a few are back (zq_strip_clear logged blends_natural_01_32/37/38/39 floors with dirt attached at
-- 930,13030 940,13008 924,13019 932,13002 and others). This logs, for the field between the road edges (x 924 to 948,
-- 40 squares north and south of him), every grass floor with something attached and every object whose sprite has no
-- name (with its class), then clears the attached sprites on those grass floors the way zq_tidy2 did. The road edges
-- (x 921 to 923 and 949 on, the map's own blends) are left alone. Pictures zq_strip_dug_before / _after.
-- Check: no grass floor in that field still carries an attached sprite.
local Q = RT.make("zq_strip_dug")
local S = { p = getPlayer(), R = 40, X0 = 924, X1 = 948 }

function S.each(fn)
    local cell = getCell()
    local py, pz = math.floor(S.p:getY()), math.floor(S.p:getZ())
    for x = S.X0, S.X1 do
        for y = py - S.R, py + S.R do
            local sq = cell:getGridSquare(x, y, pz)
            if sq then fn(sq) end
        end
    end
end
function S.grassWithDirt(sq)
    local fl = sq:getFloor()
    if not fl then return nil end
    local nm = fl:getSprite() and fl:getSprite():getName() or ""
    if nm:find("blends_natural_01_", 1, true) ~= 1 then return nil end
    local n = 0
    pcall(function() local a = fl:getAttachedAnimSprite(); n = a and a:size() or 0 end)
    if n > 0 then return fl, nm, n end
    return nil
end
function S.count() local c = 0; S.each(function(sq) if S.grassWithDirt(sq) then c = c + 1 end end); return c end
function S.shot(name, what)
    Q.step(4, function()
        local file = name .. ".png"
        local ok, e = pcall(function() getCore():TakeFullScreenshot(file) end)
        if ok then Q.say("NOTE picture Zomboid/Screenshots/" .. file .. " | " .. what)
        else Q.say("NOTE the picture " .. name .. " was not taken: " .. tostring(e)) end
    end)
    Q.waitMs(1500)
end

Q.step(2, function()
    S.pair = RT.isOpen and RT.isOpen() or false
    if RT.pairShut then RT.pairShut() end
    S.c0 = S.count()
    Q.say("NOTE before: " .. S.c0 .. " grass squares with something attached in the field")
    S.each(function(sq)
        local fl, nm, n = S.grassWithDirt(sq)
        if fl then
            local parts = {}
            pcall(function()
                local a = fl:getAttachedAnimSprite()
                for i = 0, a:size() - 1 do
                    local s = "?"
                    pcall(function() s = a:get(i):getParentSprite():getName() end)
                    parts[#parts + 1] = tostring(s)
                end
            end)
            Q.say("NOTE dirt at " .. sq:getX() .. "," .. sq:getY() .. ": " .. nm .. " + " .. table.concat(parts, " "))
        end
        local os = sq:getObjects()
        for i = 0, os:size() - 1 do
            local o = os:get(i)
            local sp = o:getSprite()
            local nm2 = sp and sp:getName() or nil
            if (nm2 == nil or nm2 == "") and o ~= sq:getFloor() then
                local cls = "?"
                pcall(function() cls = o:getClass():getSimpleName() end)
                Q.say("NOTE unnamed object at " .. sq:getX() .. "," .. sq:getY() .. ": " .. tostring(cls) .. " " .. tostring(o:getObjectName()))
            end
        end
    end)
end)
Q.waitMs(1500)
S.shot("zq_strip_dug_before", "the field east of the drag strip before the dug squares are cleared")
Q.step(1, function()
    local n = 0
    S.each(function(sq)
        local fl = S.grassWithDirt(sq)
        if fl then
            pcall(function() fl:clearAttachedAnimSprite() end)
            pcall(function() sq:RecalcAllWithNeighbours(true) end)
            n = n + 1
        end
    end)
    Q.say("NOTE cleared: " .. n .. " squares")
end)
Q.waitMs(1500)
Q.step(2, function()
    local c = S.count()
    Q.check(c == 0, "no grass square in the field still carries dirt", c .. " left of " .. tostring(S.c0))
end)
S.shot("zq_strip_dug_after", "the field east of the drag strip after the dug squares are cleared")
Q.mark()
Q.step(2, function() if S.pair and RT.pairOpen then RT.pairOpen() end end)
Q.start()
