-- ZeDUI/tools/qa/gallery_v2_fogtest.lua  (Nov 29 2026, QA; tag fgt): on West Point's main street in the gallery's new
-- world, the roofs and upper floors Jon has never seen draw black. Takes the street as it is, then with the B42
-- renderer's FBORenderChunk.RenderMustSeeSquares flipped, then flipped back. Pictures fogtest_a / _b / _c. grep "ZEDQA fgt".
local function say(s) print("ZEDQA fgt " .. tostring(s)) end
local o = getDebugOptions()
local was = nil
pcall(function() was = o:getBoolean("FBORenderChunk.RenderMustSeeSquares") end)
say("RenderMustSeeSquares was " .. tostring(was))
pcall(function() if ZeD_CharacterWindow and ZeD_CharacterWindow.isOpen() then ZeD_CharacterWindow.toggleBothPaired(0) end end)
pcall(function() Mouse.setCursorVisible(false) end)
local t = 0
local function tick()
    t = t + 1
    if t == 400 then getCore():TakeFullScreenshot("fogtest_a"); say("a: as it is") end
    if t == 410 then pcall(function() o:setBoolean("FBORenderChunk.RenderMustSeeSquares", not was) end); say("flipped to " .. tostring(not was)) end
    if t == 520 then getCore():TakeFullScreenshot("fogtest_b"); say("b: flipped") end
    if t == 530 then pcall(function() o:setBoolean("FBORenderChunk.RenderMustSeeSquares", was) end) end
    if t == 640 then getCore():TakeFullScreenshot("fogtest_c"); say("c: back"); Events.OnTick.Remove(tick); say("DONE") end
end
Events.OnTick.Add(tick)
