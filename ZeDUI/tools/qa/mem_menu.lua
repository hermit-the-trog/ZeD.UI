-- ZeDUI/tools/qa/mem_menu.lua  (Nov 29 2026, QA; tag memm): the main menu's "menu" mark for Build's memory tests
-- (heap_probe.py watch). After 20 s at the main menu it prints "[ZEDMEM] menu" and waits for the probe's answer in
-- Lua/zedmem_ack.txt, then "[ZEDMEM] end" (the probe stops) and DONE. It waits on the menu's own tick (OnFETick):
-- zedmem_census.lua's ZeDMem.mark waits on the game's tick, which the main menu does not run. grep "ZEDQA memm".
local tag = "memm"
local function say(s) print("ZEDQA " .. tag .. " " .. tostring(s)) end
local function readAck()
    local r = getFileReader("zedmem_ack.txt", false)
    if not r then return nil end
    local line = r:readLine()
    r:close()
    return line
end
local t0, state, tm = nil, 0, 0
local function onTick()
    local t = getTimestampMs()
    t0 = t0 or t
    if state == 0 then
        if t - t0 < 20000 then return end
        print("[ZEDMEM] menu"); state = 1; tm = t
    elseif state == 1 then
        if readAck() == "menu" or t - tm > 120000 then
            if t - tm > 120000 then say("NOTE no answer from the probe") end
            print("[ZEDMEM] end"); say("NOTE menu measured"); say("DONE")
            Events.OnFETick.Remove(onTick); state = 2
        end
    end
end
say("start")
Events.OnFETick.Add(onTick)
