-- ZeDUI/tools/qa/zq_strip_scan.lua  (Dec 2 2026, QA; tag zq_strip): what stands on the drag strip round the QA
-- character's home (925,13040) before it is cleared. Hermit, Dec 1: "The only reason we moved to the drag strip was to
-- test cars." Changes nothing. Within 40 squares on his floor it logs every car (its script, square, condition), the
-- dead bodies (zombies and animals apart), the live animals, the items on the ground by type, and every object sprite
-- whose name is rare in the area (under 40 squares), with a few positions, so the map's own grandstands, fences and
-- road stay out of the list. A picture zq_strip_before with the windows shut (put back as found after).
local Q = RT.make("zq_strip")
local S = { p = getPlayer(), R = 40 }

function S.each(fn)
    local cell = getCell()
    local px, py, pz = math.floor(S.p:getX()), math.floor(S.p:getY()), math.floor(S.p:getZ())
    for x = px - S.R, px + S.R do
        for y = py - S.R, py + S.R do
            local sq = cell:getGridSquare(x, y, pz)
            if sq then fn(sq, x, y) end
        end
    end
end
function S.sprite(o)
    local s = o and o:getSprite()
    return s and s:getName() or nil
end

Q.step(2, function()
    S.pair = RT.isOpen and RT.isOpen() or false
    if RT.pairShut then RT.pairShut() end
    Q.say("NOTE home: " .. math.floor(S.p:getX()) .. "," .. math.floor(S.p:getY()) .. "," .. math.floor(S.p:getZ()))
end)
Q.waitMs(1500)
Q.step(4, function()
    local ok, e = pcall(function() getCore():TakeFullScreenshot("zq_strip_before.png") end)
    Q.say(ok and "NOTE picture Zomboid/Screenshots/zq_strip_before.png | the drag strip before the clearing" or ("NOTE no picture: " .. tostring(e)))
end)
Q.waitMs(1500)
Q.step(2, function()
    -- cars
    local vs = getCell():getVehicles()
    local it = vs:iterator()
    local nCar = 0
    while it:hasNext() do
        local v = it:next()
        local vx, vy = math.floor(v:getX()), math.floor(v:getY())
        if math.abs(vx - S.p:getX()) <= S.R and math.abs(vy - S.p:getY()) <= S.R then
            nCar = nCar + 1
            local nm = tostring(v:getScriptName())
            local burnt = nm:find("Burnt", 1, true) ~= nil or nm:find("Smashed", 1, true) ~= nil
            local driver = v:getDriver() ~= nil
            Q.say("NOTE car " .. nCar .. ": " .. nm .. " at " .. vx .. "," .. vy .. " id " .. tostring(v:getId())
                .. (burnt and " (wreck)" or "") .. (driver and " (someone in it)" or ""))
        end
    end
    Q.say("NOTE cars: " .. nCar)
    -- bodies, animals, ground items, rare sprites
    local zb, ab, animals, items, keys, at = 0, 0, 0, {}, {}, {}
    S.each(function(sq, x, y)
        local bs = sq:getDeadBodys()
        for i = 0, (bs and bs:size() or 0) - 1 do
            local a = false
            pcall(function() a = bs:get(i):isAnimal() end)
            if a then ab = ab + 1 else zb = zb + 1 end
        end
        local ms = sq:getMovingObjects()
        for i = 0, (ms and ms:size() or 0) - 1 do
            local m = ms:get(i)
            if instanceof(m, "IsoAnimal") then animals = animals + 1 end
        end
        local wo = sq:getWorldObjects()
        for i = 0, (wo and wo:size() or 0) - 1 do
            local itm = wo:get(i):getItem()
            if itm then local t = itm:getFullType(); items[t] = (items[t] or 0) + 1 end
        end
        local os = sq:getObjects()
        for i = 0, os:size() - 1 do
            local o = os:get(i)
            if o ~= sq:getFloor() and not instanceof(o, "IsoWorldInventoryObject") then
                local k = S.sprite(o) or ("(" .. tostring(o:getObjectName()) .. ")")
                keys[k] = (keys[k] or 0) + 1
                at[k] = at[k] or {}
                if #at[k] < 4 then at[k][#at[k] + 1] = x .. "," .. y end
            end
        end
    end)
    Q.say("NOTE bodies: " .. zb .. " zombies, " .. ab .. " animals; live animals: " .. animals)
    local names = {}
    for t in pairs(items) do names[#names + 1] = t end
    table.sort(names)
    for _, t in ipairs(names) do Q.say("NOTE ground item " .. t .. " x" .. items[t]) end
    local ks = {}
    for k, n in pairs(keys) do if n < 40 then ks[#ks + 1] = k end end
    table.sort(ks)
    for _, k in ipairs(ks) do Q.say("NOTE object " .. k .. " x" .. keys[k] .. " at " .. table.concat(at[k], " ")) end
    Q.say("NOTE rare object kinds: " .. #ks)
end)
Q.mark()
Q.step(2, function() if S.pair and RT.pairOpen then RT.pairOpen() end end)
Q.start()
