-- ZeDUI/tools/qa/zq_strip_clear.lua  (Dec 2 2026, QA; tag zq_strip_clear): clears what tests left on the drag strip
-- round the QA character's home (925,13040). Hermit, Dec 1: "we don't do the farming tests here. We do the farming tests
-- at the farm. So why is all this shit here? The only reason we moved to the drag strip was to test cars." Hermit's go
-- to clear it: Dec 2. zq_strip_scan listed it: two wrecked cars, 20 dead zombies, 11 dead animals, 3 live animals,
-- the hutch (location_farm_accesories_01_34 to 49) and the crafted piece beside it (crafted_04_120), blood, and about
-- 300 items on the ground (133 car keys, key rings, bats, books, eggs, wool, logs, twigs, branches, pans, spoons,
-- cans, glass). The area is the open field between the grandstands (x 896 to 962) within 40 squares north and south
-- of him, his floor. The grandstands and the map's bushes, trees, grass and litter are left alone. The first run kept
-- the items within 3 squares of him (zq_tidy's rule); its picture showed them as a pile of wool, eggs, splinters, bats
-- and spoons at his feet, so the second run takes those too (tests spawn their own). It also logs the field's floors
-- that are not grass, the brown dug squares, with their sprite names. A save backup is in zed_backups/ZeD-QA_before_strip_clear_20261202.
-- Pictures zq_strip_clear_before / _after with the windows shut (put back as found after).
-- Checks: no car, no body, no animal, no hutch, no bloody square and no item (beyond 3 squares of him) left in the area.
local Q = RT.make("zq_strip_clear")
local S = { p = getPlayer(), R = 40, X0 = 896, X1 = 962, KEEP = -1 }

function S.each(fn)
    local cell = getCell()
    local px, py, pz = math.floor(S.p:getX()), math.floor(S.p:getY()), math.floor(S.p:getZ())
    for x = S.X0, S.X1 do
        for y = py - S.R, py + S.R do
            local sq = cell:getGridSquare(x, y, pz)
            if sq then fn(sq, math.max(math.abs(x - px), math.abs(y - py))) end
        end
    end
end
function S.inArea(x, y)
    return x >= S.X0 and x <= S.X1 and math.abs(y - S.p:getY()) <= S.R
end
function S.isFarmPiece(o)
    local s = o and o:getSprite()
    local nm = s and s:getName() or ""
    return nm:find("location_farm_accesories_01_", 1, true) == 1 or nm == "crafted_04_120"
end
function S.cars()
    local out, it = {}, getCell():getVehicles():iterator()
    while it:hasNext() do
        local v = it:next()
        if S.inArea(math.floor(v:getX()), math.floor(v:getY())) then out[#out + 1] = v end
    end
    return out
end
function S.count()
    local c = { cars = #S.cars(), bodies = 0, animals = 0, farm = 0, blood = 0, items = 0 }
    S.each(function(sq, d)
        local bs = sq:getDeadBodys()
        c.bodies = c.bodies + (bs and bs:size() or 0)
        local ms = sq:getMovingObjects()
        for i = 0, (ms and ms:size() or 0) - 1 do if instanceof(ms:get(i), "IsoAnimal") then c.animals = c.animals + 1 end end
        local os = sq:getObjects()
        for i = 0, os:size() - 1 do if S.isFarmPiece(os:get(i)) then c.farm = c.farm + 1 end end
        local hb = false
        pcall(function() hb = sq:haveBlood() end)
        if hb then c.blood = c.blood + 1 end
        if d > S.KEEP then
            local wo = sq:getWorldObjects()
            c.items = c.items + (wo and wo:size() or 0)
        end
    end)
    return c
end
function S.text(c)
    return c.cars .. " cars, " .. c.bodies .. " bodies, " .. c.animals .. " live animals, " .. c.farm .. " hutch tiles, "
        .. c.blood .. " bloody squares, " .. c.items .. " ground items"
end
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
    Q.say("NOTE before: " .. S.text(S.c0))
    -- the field's floors that are not grass (east of the road's edge, x 921 on)
    local fl, at = {}, {}
    S.each(function(sq)
        if sq:getX() >= 921 then
            local f = sq:getFloor()
            local nm = f and f:getSprite() and f:getSprite():getName() or "(none)"
            local na = 0
            pcall(function() local a = f:getAttachedAnimSprite(); na = a and a:size() or 0 end)
            if nm:find("blends_natural_01_", 1, true) ~= 1 or na > 0 then
                local k = nm .. (na > 0 and (" +" .. na .. " attached") or "")
                fl[k] = (fl[k] or 0) + 1
                at[k] = at[k] or {}
                if #at[k] < 4 then at[k][#at[k] + 1] = sq:getX() .. "," .. sq:getY() end
            end
        end
    end)
    for k, c in pairs(fl) do Q.say("NOTE field floor " .. k .. " x" .. c .. " at " .. table.concat(at[k], " ")) end
    -- what stays: the items within 3 squares of him (none since the second run)
    S.each(function(sq, d)
        if d <= S.KEEP then
            local wo = sq:getWorldObjects()
            for i = 0, (wo and wo:size() or 0) - 1 do
                local it = wo:get(i):getItem()
                if it then Q.say("NOTE kept beside him: " .. it:getFullType()) end
            end
        end
    end)
end)
Q.waitMs(1500)
S.shot("zq_strip_clear_before", "the drag strip before the clearing")
Q.step(1, function()
    local n = { cars = 0, bodies = 0, animals = 0, farm = 0, blood = 0, items = 0 }
    for _, v in ipairs(S.cars()) do
        Q.say("NOTE removing car " .. tostring(v:getScriptName()) .. " at " .. math.floor(v:getX()) .. "," .. math.floor(v:getY()))
        local ok = pcall(function() v:permanentlyRemove() end)
        if not ok then pcall(function() v:removeFromWorld() end) end
        n.cars = n.cars + 1
    end
    S.each(function(sq, d)
        local bs = sq:getDeadBodys()
        for i = (bs and bs:size() or 0) - 1, 0, -1 do
            local b = bs:get(i)
            local ok = pcall(function() sq:removeCorpse(b, false) end)
            if not ok then pcall(function() b:removeFromWorld(); b:removeFromSquare() end) end
            n.bodies = n.bodies + 1
        end
        local ms = sq:getMovingObjects()
        for i = (ms and ms:size() or 0) - 1, 0, -1 do
            local m = ms:get(i)
            if instanceof(m, "IsoAnimal") then
                pcall(function() m:removeFromWorld(); m:removeFromSquare() end)
                n.animals = n.animals + 1
            end
        end
        local os = sq:getObjects()
        for i = os:size() - 1, 0, -1 do
            local o = os:get(i)
            if S.isFarmPiece(o) then
                pcall(function() sq:transmitRemoveItemFromSquare(o) end)
                pcall(function() if o:getSquare() then sq:RemoveTileObject(o) end end)
                n.farm = n.farm + 1
            end
        end
        local hb = false
        pcall(function() hb = sq:haveBlood() end)
        if hb then pcall(function() sq:removeBlood(false, false) end); n.blood = n.blood + 1 end
        if d > S.KEEP then
            local wo = sq:getWorldObjects()
            for i = (wo and wo:size() or 0) - 1, 0, -1 do
                local w = wo:get(i)
                pcall(function() sq:transmitRemoveItemFromSquare(w) end)
                pcall(function() if w:getSquare() then w:removeFromWorld(); w:removeFromSquare() end end)
                n.items = n.items + 1
            end
        end
    end)
    Q.say("NOTE removed: " .. S.text(n))
end)
Q.waitMs(2000)
Q.step(2, function()
    local c = S.count()
    Q.check(c.cars == 0, "no car left on the strip", S.text(c))
    Q.check(c.bodies == 0, "no dead zombie or animal left on the strip", S.text(c))
    Q.check(c.animals == 0, "no live animal left on the strip (farm tests run at the farm)", S.text(c))
    Q.check(c.farm == 0, "the hutch and the crafted piece beside it are gone", S.text(c))
    Q.check(c.blood == 0, "no bloody square left on the strip", S.text(c))
    Q.check(c.items == 0, "no item left on the ground, beside him included", S.text(c))
end)
S.shot("zq_strip_clear_after", "the drag strip after the clearing")
Q.mark()
Q.step(2, function() if S.pair and RT.pairOpen then RT.pairOpen() end end)
Q.start()
