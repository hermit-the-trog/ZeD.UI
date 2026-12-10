-- ZeDUI/tools/qa/gallery_page_menu.lua  (Dec 10 2026, QA; tag pgm): MAIN MENU ONLY, pushed by zedqa_menu_mods_run.ps1.
-- Docs' captures for the Workshop pages (fix 14): three stills at 4K, then the menu is held open for the Mods clip.
--   pgm_desk_lit, pgm_desk_dim         the painting desktop, the Trash window open, the 1.1 corkboard note
--   pgm_setup_first, pgm_setup_look    Options on ZeD setup, the monitor's screen stretched down the display
-- The corkboard's heading is held on V1.1 (the dev copy's mod.info already says 1.2). The look is Dark and PZ Teal, as
-- the book's pictures. DONE is said when the global PGM_RELEASE is set (Clk-Lua 'PGM_RELEASE = true'), or after 25
-- minutes; the runner then quits the game and puts ModOptions.ini back. grep "ZEDQA pgm".
local MM = ZeD.MainMenu
local function say(s) print("ZEDQA pgm " .. tostring(s)) end
local function shot(n) pcall(function() getCore():TakeFullScreenshot(n .. ".png") end); say("shot " .. n) end
PGM_RELEASE = false
local life = MM._life
local steps, t, T0 = {}, 0, 0
local function at(n, fn) T0 = T0 + n; steps[#steps + 1] = { n = T0, fn = fn } end
local function lampLit() if life then life.lamp = { nextAt = 1e15 } end end
local function lampDim() if life then life.lamp = { beats = { 1e9, 1e9 }, i = 1, beatEnd = 1e15 } end end
local function park() pcall(function() Mouse.setXY(getCore():getScreenWidth() - 4, getCore():getScreenHeight() - 4) end) end
at(2, function()
    if MM.menus and not MM._pgmMenus then
        MM._pgmMenus = MM.menus
        MM.menus = function(...)
            local out = {}
            for _, m in ipairs(MM._pgmMenus(...)) do if m.key ~= "debug" then out[#out + 1] = m end end
            return out
        end
    end
    local ui = UIManager.getUI()
    for i = 0, ui:size() - 1 do local e = ui:get(i); if e:getClass():getSimpleName() == "UIDebugConsole" then e:setVisible(false) end end
    local opts = PZAPI and PZAPI.ModOptions and PZAPI.ModOptions:getOptions("ZeD_UI")
    for id, v in pairs({ baseTheme = 1, accentColor = 6, textSize = 1, charAccent = 10, worldAccent = 10 }) do
        local o = opts and opts:getOption(id); if o then pcall(function() o:setValue(v) end) end
    end
    pcall(function() ZeD.Settings.reapplyFromOptions() end)
    say("look " .. tostring(ZeD.currentBase) .. " " .. tostring(ZeD.currentAccent) .. " | note heading was " .. tostring(MM.noteHeading and MM.noteHeading()))
    MM.noteHeading = function() return "V1.1" end; MM._note = nil
    if MM.desktop() ~= "painting" then MM.setDesktop("painting") end
    MM.ctx.open = nil; MM.showView("trash")
    lampLit()
    pcall(function() if life and life.zap then life.zap.nextAt = 1e15 end end)
    park()
end)
at(240, function() lampLit(); park(); shot("pgm_desk_lit") end)
at(60, function() lampDim() end)
at(60, function() shot("pgm_desk_dim") end)
at(20, function() lampLit(); MM.showView("main") end)
at(30, function()
    local L = MM.layout()
    L.th = getCore():getScreenHeight() - L.ty - math.floor(L.s * 4)
    MM.openOptions()
end)
at(40, function()
    local w = MM.root and MM.root.optsWin
    if not w then say("ERR no Options window"); return end
    for i, pg in ipairs(w:pages()) do if pg.setup then w.pageIdx = i end end
    w.scroll = 0; w.focusId = nil; w._cellRow = nil
    park()
end)
at(60, function()
    local w = MM.root and MM.root.optsWin
    if not w then return end
    shot("pgm_setup_first")
    local L = w._list or {}
    say(string.format("rect options %d %d %d %d list y %d h %d", math.floor(w:getAbsoluteX()), math.floor(w:getAbsoluteY()), math.floor(w:getWidth()), math.floor(w:getHeight()), math.floor((L.y or 0) + w:getAbsoluteY()), math.floor(L.h or 0)))
end)
at(40, function()
    -- the Look section with Performance mode's help in the band
    local w = MM.root and MM.root.optsWin
    if not w then return end
    for _, r in ipairs(w:rowsFor(w:pages()[w.pageIdx])) do if r.labelKey == "UI_ZeD_Settings_PerfMode" then w._cellRow = r end end
    say("Performance mode row " .. tostring(w._cellRow ~= nil))
end)
at(30, function() shot("pgm_setup_look") end)
at(40, function()
    local w = MM.root and MM.root.optsWin
    if w then w._cellRow = nil; w:back() end
    MM._layout = nil
end)
at(30, function() MM._layout = nil; say("STILLS READY, view " .. tostring(MM.view)) end)
local t1 = getTimestampMs()
local function tick()
    t = t + 1
    for _, s in ipairs(steps) do
        if s.n == t then
            local ok, e = pcall(s.fn)
            if not ok then say("ERR " .. s.n .. " " .. tostring(e)) end
        end
    end
    if t > T0 and (PGM_RELEASE or getTimestampMs() - t1 > 1500000) then Events.OnFETick.Remove(tick); say("DONE") end
end
Events.OnFETick.Add(tick)
say("loaded")
