-- ZeDUI/tools/qa/zwheel_look.lua  (Dec 6 2026, QA; tag zwl): a look at the pad's Z wheel (the Select wheel) after
-- punch 298 added List columns: fifteen slices in -debug (with the Lua console), Safe mode among them, the wheel on
-- the screen. One picture, zwl_<size>_zwheel.png, for a person to look at (not part of the release test).
-- grep "ZEDQA zwl".
local TAG = "zwl"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local pass, fail = 0, 0
local function check(ok, what, detail)
    if ok then pass = pass + 1 else fail = fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
end
local SW, SH = getCore():getScreenWidth(), getCore():getScreenHeight()
local SZ = (SW >= 3000) and "4k" or "deck"
local D = ZeD and ZeD.DpadWheels
local pn = 0
local n, t = 0, 0
local function tick()
    n = n + 1
    if n == 10 then
        local w = getPlayerBackButtonWheel(pn)
        w:addCommands()
        w:addToUIManager(true)
        w:setVisible(true)
    elseif n == 40 then
        local st = D and D.state[pn]
        local list = st and st.path and st.path[1] and st.path[1].entries or {}
        local names = {}
        local safe = false
        for i, e in ipairs(list) do
            names[#names + 1] = tostring(e.name)
            if tostring(e.name) == ZeD.tr("UI_ZeD_Settings_SafeMode") then safe = i end
        end
        check(#list == 14 or #list == 15, "the Z wheel's slices", #list .. ": " .. table.concat(names, ", "))
        check(safe ~= false, "Safe mode is a slice", "slice " .. tostring(safe))
        local m = st and st.menu
        local x, y, ww, hh = 0, 0, 0, 0
        pcall(function() x, y, ww, hh = m:getAbsoluteX(), m:getAbsoluteY(), m:getWidth(), m:getHeight() end)
        check(m ~= nil and x >= 0 and y >= 0 and x + ww <= SW and y + hh <= SH, "the wheel is all on the screen",
            string.format("%d,%d %dx%d on %dx%d", x, y, ww, hh, SW, SH))
        pcall(function() getCore():TakeFullScreenshot("zwl_" .. SZ .. "_zwheel.png") end)
        say("shot zwl_" .. SZ .. "_zwheel")
    elseif n == 100 then
        local st = D and D.state[pn]
        if st and st.menu and st.menu.undisplay then pcall(st.menu.undisplay, st.menu) end
        if D then D.state[pn] = nil end
        local m = getPlayerBackButtonWheel(pn)
        if m and m:isReallyVisible() then pcall(m.undisplay, m) end
    elseif n == 110 then
        say("end: " .. pass .. " pass, " .. fail .. " fail")
        say((fail == 0) and ("VERDICT PASS " .. pass) or ("VERDICT FAIL " .. fail))
    elseif n == 114 then
        Events.OnRenderTick.Remove(tick)
        say("DONE")
    end
end
Events.OnRenderTick.Add(tick)
