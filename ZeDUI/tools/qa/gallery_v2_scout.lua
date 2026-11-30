-- ZeDUI/tools/qa/gallery_v2_scout.lua  (Nov 29 2026, QA; tag sct): a location scout for the 1.0 gallery's new compositions.
-- The director, Nov 29: "composition matters, and they're all shot from the same zoom level. There's nothing interesting
-- going on ... Just vary the composition. Make the shots interesting." The game's camera always centres on the player, so
-- a picture's frame is where Angel stands, which way he faces, the zoom and the hour. After gallery_story_stage.lua has
-- dressed the Fossoil, this walks Angel to each candidate spot round the station (windows shut, pointer hidden) and
-- takes it at three zooms, so QA picks each picture's frame from what really reads well. Pictures: scout_<spot>_<zoom>.
-- The run's world is reset after. grep "ZEDQA sct".
local function say(s) print("ZEDQA sct " .. tostring(s)) end
local ST = STORY
local p = getPlayer()
local core = getCore()
if not (ST and ST.P) then say("ERR no story stage"); say("DONE"); return end
local c = ST.P.centre
-- (name, dx, dy from the store centre 12060,7121; facing)
local SPOTS = {
    { "door",    0,   7, "N" },  { "forecourt", 2, 17, "N" }, { "pumps",  6, 24, "NW" }, { "picnic", 16, 11, "W" },
    { "smoke",  13,   7, "SW" }, { "west",   -11,  3, "E" },  { "back",   0, -7, "S" },  { "road",    4, 34, "N" },
    { "inside",  0,   0, "S" },  { "clerk",   -7,  2, "E" },  { "corner", 12, -6, "SW" }, { "lot",   -8, 16, "NE" },
}
local ZOOMS = { 0.125, 0.25, 0.5 }   -- (Nov 29 2026, second scout: the close zooms, with the 12.5% step of gallery_v2_world.lua)
local jobs = {}
for _, s in ipairs(SPOTS) do for _, z in ipairs(ZOOMS) do jobs[#jobs + 1] = { s = s, z = z } end end
local J = { i = 0, t = 0, phase = "go" }
local function closeAll()
    pcall(function() if ZeD_CharacterWindow and ZeD_CharacterWindow.isOpen() then ZeD_CharacterWindow.toggleBothPaired(0) end end)
    pcall(function() Mouse.setCursorVisible(false) end)
end
local function zoomStep(target)
    local now = core:getZoom(0)
    if math.abs(now - target) < 0.01 then return true end
    core:doZoomScroll(0, (now > target) and -1 or 1)
    return false
end
closeAll()
pcall(function() ST.day(9.5) end)
local function tick()
    J.t = J.t + 1
    if J.phase == "go" then
        J.i = J.i + 1
        local j = jobs[J.i]
        if not j then
            Events.OnTick.Remove(tick)
            say("scout done: " .. #jobs .. " frames")
            say("DONE")
            return
        end
        if J.i == 1 or jobs[J.i - 1].s ~= j.s then
            pcall(function() ST.tpSq({ c[1] + j.s[2], c[2] + j.s[3] }) end)
            ST.face(j.s[4])
        end
        J.phase, J.t = "zoom", 0
    elseif J.phase == "zoom" then
        if J.t % 8 == 0 and zoomStep(jobs[J.i].z) then J.phase, J.t = "settle", 0 end
        if J.t > 400 then J.phase, J.t = "settle", 0 end
    elseif J.phase == "settle" then
        if J.t == 1 then closeAll() end
        if J.t >= 75 then
            local j = jobs[J.i]
            local name = string.format("scout_%s_%03d", j.s[1], math.floor(j.z * 1000 + 0.5))
            if GAL_CHECK then GAL_CHECK(name) end
            core:TakeFullScreenshot(name)
            say(string.format("%s at %d,%d facing %s zoom %.2f", name, math.floor(p:getX()), math.floor(p:getY()), j.s[4], core:getZoom(0)))
            J.phase, J.t = "go", 0
        end
    end
end
Events.OnTick.Add(tick)
say("start: " .. #jobs .. " frames round " .. c[1] .. "," .. c[2])
