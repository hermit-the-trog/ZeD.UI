-- ZeDUI/tools/qa/mp_ow2_end.lua  (Dec 23 2026, QA; tag mp_ow2_end): on the admin's game, the last line of a mp_ow2 list with a second
-- player: his script is told that it is over, three times two seconds apart. Checks nothing ("setup").
if not OW2 then error("mp_ow2_end: rt_kit.lua and mp_ow2_kit.lua first") end
local n, at = 0, 0
local function tick()
    if getTimestampMs() - at < 2000 then return end
    at, n = getTimestampMs(), n + 1
    if n > 3 then
        Events.OnTick.Remove(tick)
        print("ZEDQA mp_ow2_end DONE")
        return
    end
    OW2.tell("end")
end
Events.OnTick.Add(tick)
