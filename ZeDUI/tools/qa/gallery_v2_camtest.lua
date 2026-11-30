-- ZeDUI/tools/qa/gallery_v2_camtest.lua  (Nov 30 2026, QA; tag cmt): can a script put the player off the screen's centre?
-- Build wants the g1_01 pair with Jon in the left half (x 1100-1500 of 3840); the camera follows the player every frame.
-- Tries: (a) IsoCamera.cameras[...] and its public fields from Lua; (b) the aiming pan, the player held aiming with the
-- pointer at the screen's right edge (PlayerCamera pans toward the pointer while aiming). Pictures camtest_<n>.png, and
-- where the player's feet land on screen. grep "ZEDQA cmt".
local function say(s) print("ZEDQA cmt " .. tostring(s)) end
local p = getPlayer()
local core = getCore()
local function feet()
    local x, y = 0, 0
    pcall(function() x = isoToScreenX(0, p:getX(), p:getY(), p:getZ()); y = isoToScreenY(0, p:getX(), p:getY(), p:getZ()) end)
    return string.format("%d,%d", math.floor(x), math.floor(y))
end
local function shot(n) pcall(function() core:TakeFullScreenshot("camtest_" .. n .. ".png") end); say("shot " .. n .. " | feet on screen " .. feet()) end
pcall(function() if ZeD_CharacterWindow and ZeD_CharacterWindow.isOpen() then ZeD_CharacterWindow.toggleBothPaired(0) end end)
local cams = nil
local ok, e = pcall(function() cams = IsoCamera.cameras end)
say("IsoCamera.cameras: " .. tostring(ok) .. " " .. tostring(cams) .. " " .. tostring(e))
local pc = nil
pcall(function() pc = cams[0] or cams[1] end)
say("camera 0: " .. tostring(pc))
local okF = pcall(function() say("offX field: " .. tostring(pc.offX) .. " deferedX " .. tostring(pc.deferedX)) end)
say("fields readable " .. tostring(okF))
local t = 0
local mode = "rest"
local function tick()
    t = t + 1
    if t == 60 then shot("1_rest") end
    if t == 70 then mode = "aim" end
    if mode == "aim" then
        pcall(function() p:setIsAiming(true) end)
        pcall(function() Mouse.setXY(core:getScreenWidth() - 10, math.floor(core:getScreenHeight() / 2)) end)
    end
    if t == 200 then say("aiming " .. tostring(p:isAiming())); shot("2_aim_right") end
    if t == 210 then
        mode = "field"
        pcall(function() p:setIsAiming(false) end)
    end
    if mode == "field" then pcall(function() pc.rightClickX = 900; pc.rightClickTargetX = 900; pc.deferedX = 900 end) end
    if t == 300 then shot("3_fields") end
    if t == 310 then mode = "rest"; say("DONE"); Events.OnPreUIDraw.Remove(tick) end
end
Events.OnPreUIDraw.Add(tick)
say("start at " .. feet())
