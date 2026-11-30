-- ZeDUI/tools/qa/gallery_v2_conetest.lua  (Nov 29 2026, QA; tag cnt): the director, Nov 29: "Is there a setting to turn off
-- view cone? ... I don't want to see black on the screen." On the main street with the rooftop look off: the street at the
-- director's View cone opacity (options.ini viewConeOpacity, 0-5), then at 0, then back. Pictures conetest_a / _b. The
-- setting goes back to what it was before the run ends. grep "ZEDQA cnt".
local function say(s) print("ZEDQA cnt " .. tostring(s)) end
local was = getPerformance():getViewConeOpacity()
say("viewConeOpacity was " .. tostring(was))
pcall(function() if ZeD_CharacterWindow and ZeD_CharacterWindow.isOpen() then ZeD_CharacterWindow.toggleBothPaired(0) end end)
pcall(function() Mouse.setCursorVisible(false) end)
local t = 0
local function tick()
    t = t + 1
    if t == 300 then getCore():TakeFullScreenshot("conetest_a"); say("a: opacity " .. tostring(getPerformance():getViewConeOpacity())) end
    if t == 310 then getPerformance():setViewConeOpacity(0); say("set to 0") end
    if t == 420 then getCore():TakeFullScreenshot("conetest_b"); say("b: opacity " .. tostring(getPerformance():getViewConeOpacity())) end
    if t == 430 then getPerformance():setViewConeOpacity(was); say("back to " .. tostring(was)); Events.OnTick.Remove(tick); say("DONE") end
end
Events.OnTick.Add(tick)
