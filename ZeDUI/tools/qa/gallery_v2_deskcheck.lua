-- ZeDUI/tools/qa/gallery_v2_deskcheck.lua  (Nov 30 2026, QA; tag dkc): MAIN MENU ONLY, pushed by zedqa_menu_mods_run.ps1.
-- Build's check of the new desk pictures (merge ad8fece8e: desk.png and desk_lampdim.png, the pixelized Project Zomboid
-- poster, the soda can's wrap, the Hevey Dewis poster). On the painting desktop, every window shut: the desk lit; the
-- lamp held on a dim beat (MM._life.lamp, odd beats are dim); a lightning strike (MM._life.zap.nextAt = 0, the bridge's
-- own hook) taken at three moments of the flash; the Settings menu open over the desk; the Trash window open over it.
-- Pictures deskchk_<size>_<state>.png, <size> from the screen width. Puts back the desktop, the lamp, the windows.
-- grep "ZEDQA dkc".
local MM = ZeD.MainMenu
local function say(s) print("ZEDQA dkc " .. tostring(s)) end
local size = tostring(getCore():getScreenWidth()) .. "x" .. tostring(getCore():getScreenHeight())
local function shot(n)
    local name = "deskchk_" .. size .. "_" .. n
    local ok, e = pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name .. " " .. (ok and "ok" or ("ERR " .. tostring(e))))
end
local was = MM.desktop()
local life = MM._life
local steps, t = {}, 0
local function at(n, fn) steps[#steps + 1] = { n = n, fn = fn } end
local function settle() MM.ctx.open = nil; MM.showView("main") end
local function lampLit() if life then life.lamp = { nextAt = 1e15 } end end
local function lampDim() if life then life.lamp = { beats = { 1e9, 1e9 }, i = 1, beatEnd = 1e15 } end end

at(2, function()
    say("start at " .. size .. " | desktop was " .. tostring(was) .. " | life " .. tostring(life ~= nil))
    if MM.desktop() ~= "painting" then MM.setDesktop("painting") end
    settle()
    lampLit()
    pcall(function() if life and life.zap then life.zap.nextAt = 1e15 end end)
    pcall(function() Mouse.setCursorVisible(false) end)
end)
at(240, function() lampLit(); shot("1_lit") end)
at(250, function() lampDim() end)
at(290, function() shot("2_dim") end)
at(300, function() lampLit(); pcall(function() life.zap.nextAt = 0 end); say("lightning started") end)
at(304, function() shot("3_flash_a") end)
at(310, function() shot("3_flash_b") end)
at(320, function() shot("3_flash_c") end)
at(420, function() pcall(function() life.zap.nextAt = 1e15 end); MM.ctx.open = "settings" end)
at(470, function() shot("4_settings_open") end)
at(480, function() MM.ctx.open = nil; MM.showView("trash") end)
at(560, function() shot("5_trash_open") end)
at(570, function() MM.showView("main"); lampDim() end)
at(620, function() shot("6_dim_main") end)
at(630, function()
    if life then life.lamp = nil end
    pcall(function() if life and life.zap then life.zap.nextAt = 0 end end)
    if was ~= MM.desktop() then MM.setDesktop(was) end
    settle()
    pcall(function() Mouse.setCursorVisible(true) end)
    say("put back: desktop " .. tostring(MM.desktop()) .. ", the lamp and the lightning let go")
    say("DONE")
end)

local function tick()
    t = t + 1
    for _, s in ipairs(steps) do
        if s.n == t then
            local ok, e = pcall(s.fn)
            if not ok then say("ERR " .. s.n .. " " .. tostring(e)) end
        end
    end
    if t > 640 then Events.OnFETick.Remove(tick) end
end
Events.OnFETick.Add(tick)
say("loaded")
