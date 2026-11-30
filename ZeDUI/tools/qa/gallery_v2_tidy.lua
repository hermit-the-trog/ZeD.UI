-- ZeDUI/tools/qa/gallery_v2_tidy.lua  (Nov 29 2026, QA; tag tdy): defines GAL_TIDY for the 1.0 gallery retake. The
-- director, Nov 29: "There's half a bench in the middle of the pavement or in the parking lot of the gas station where
-- Angel is at. Can you get rid of that?" Large furniture is several tiles (a sprite grid); a piece put down or picked
-- up by a test can leave one tile behind. GAL_TIDY(cx, cy, z, r, say) looks at every square within r of cx,cy on level
-- z, and takes away each furniture tile whose sprite grid is not whole (a tile of the grid missing from its square).
-- Whole pieces, and anything that is not a sprite grid, stay. Called by gallery_story_stage.lua (the Fossoil) and
-- gallery_v1_c2_street.lua (the street in front of it); the run's save is put back after (zedqa_mods_run.ps1).
-- Prints "ZEDQA tdy defined" and DONE. Each call logs what it took away.
GAL_TIDY = function(cx, cy, z, r, say, dry)
    say = say or function(s) print("ZEDQA tdy " .. tostring(s)) end
    local cell = getCell()
    local gone, seen = {}, 0
    local function hasSprite(sq, name)
        if not sq then return false end
        local objs = sq:getObjects()
        for i = 0, objs:size() - 1 do
            local o = objs:get(i)
            local s = o and o:getSprite()
            if s and s:getName() == name then return true end
        end
        return false
    end
    for x = cx - r, cx + r do
        for y = cy - r, cy + r do
            local sq = cell:getGridSquare(x, y, z)
            if sq then
                local objs = sq:getObjects()
                for i = 0, objs:size() - 1 do
                    local o = objs:get(i)
                    local ok, broken, nm = pcall(function()
                        if instanceof(o, "IsoWorldInventoryObject") or instanceof(o, "IsoMovingObject") then return false end
                        local spr = o:getSprite()
                        local grid = spr and spr:getSpriteGrid()
                        if not grid then return false end
                        seen = seen + 1
                        local sx = x - grid:getSpriteGridPosX(spr)
                        local sy = y - grid:getSpriteGridPosY(spr)
                        for gx = 0, grid:getWidth() - 1 do
                            for gy = 0, grid:getHeight() - 1 do
                                local want = grid:getSprite(gx, gy)
                                if want and not hasSprite(cell:getGridSquare(sx + gx, sy + gy, z), want:getName()) then
                                    return true, spr:getName()
                                end
                            end
                        end
                        return false
                    end)
                    if ok and broken then gone[#gone + 1] = { sq = sq, o = o, nm = nm } end
                end
            end
        end
    end
    if dry then return #gone end   -- (Nov 29 2026: GAL_TIDY_COUNT, a count for gallery_v2_world.lua's GAL_CHECK)
    for _, g in ipairs(gone) do
        pcall(function() g.sq:transmitRemoveItemFromSquare(g.o) end)
        pcall(function() g.sq:RemoveTileObject(g.o) end)
        say(string.format("tidy: took away %s at %d,%d (its other tiles are missing)", tostring(g.nm), g.sq:getX(), g.sq:getY()))
    end
    say(string.format("tidy: %d furniture tiles in sprite grids looked at within %d of %d,%d; %d broken pieces taken away", seen, r, cx, cy, #gone))
    return #gone
end
-- the broken pieces within r, counted and left where they are (GAL_CHECK reads it before every picture)
GAL_TIDY_COUNT = function(cx, cy, z, r) return GAL_TIDY(cx, cy, z, r, function() end, true) end
print("ZEDQA tdy defined")
-- (DONE a tick later: the runner counts DONE only after its own "[ZeD.QA] run #N" line, printed when this file returns)
local function done() Events.OnTick.Remove(done); print("ZEDQA tdy DONE") end
Events.OnTick.Add(done)
