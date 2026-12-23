-- ZeDUI/tools/qa/collections/look_hudset.lua  (Dec 22 2026, Build; tag lok; punch 326): the HUD's See-through as it is
-- built: the setting on ZeD setup's HUD group with 60 picked, then the HUD in play at 100, 80 and 60, picked through the
-- option itself. With things to show: a belt, moodles, the action bar at rest. The pick is put back.
--   py -3 whole_run.py 0 --look look_hudset --nodebug --wait
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local p = getPlayer()
local steps, bad = {}, 0
local function step(ms, fn) steps[#steps + 1] = { ms, fn } end
local MM = ZeD.MainMenu
local opt = ZeD.Settings.hudSeeOption
local was = opt:getValue()
local function pick(v)
    for i, k in ipairs(ZeD.Settings.hudSeeKeys) do if k == v then opt:setValue(i) end end
    say("picked " .. v .. ", the HUD shows at " .. tostring(ZeD.Settings.hudSee()) .. ", drawn at " .. string.format("%.2f", ZeD.HudFade.alpha(0)))
    if ZeD.Settings.hudSee() ~= v then bad = bad + 1; say("FAIL the pick did not take") end
end
local function shot(n) getCore():TakeFullScreenshot(n) end
local function win() return MM and (MM.pauseOpts or (MM.root and MM.root.optsWin)) end
local cs0 = {}
step(300, function()
    for k, f in pairs({ HUNGER = 0.5, THIRST = 0.4, FATIGUE = 0.7, STRESS = 0.6, PAIN = 0.5 }) do
        local cs = CharacterStat[k]
        if cs then cs0[k] = p:getStats():get(cs); local lo, hi = cs:getMinimumValue(), cs:getMaximumValue(); p:getStats():set(cs, lo + (hi - lo) * f) end
    end
    local ax = p:getInventory():AddItem("Base.Axe")
    p:setPrimaryHandItem(ax)
end)
step(2500, function() shot("hudset_first") end)     -- (the first picture of a run can come out black, the readout with it: this one is thrown away)
for _, v in ipairs({ 100, 80, 60 }) do
    step(1500, function() pick(v) end)
    step(1500, function() shot("hudset_play_" .. v) end)
end
step(1000, function() ZeD.DpadWheels.H.openSetup(p, 0) end)
step(1500, function()
    local w = win()
    if not (w and w:isVisible()) then bad = bad + 1; say("FAIL no ZeD setup window"); return end
    for i, pg in ipairs(w:pages()) do if pg.setup then w.pageIdx = i end end
    w.scroll = 0
end)
step(800, function()
    local w = win(); if not w then return end
    local y, at, hud = 0, nil, nil
    for _, r in ipairs(w:rowsFor(w:pages()[w.pageIdx])) do
        if r.kind == "header" then hud = string.lower(tostring(r.text)) == string.lower(ZeD.tr("UI_ZeD_Options_ZedHud")); if hud then at = y end; say("header " .. tostring(r.text) .. " at " .. y) end
        y = y + (r._h or ZeD.T.px(30))
    end
    if at then w.scroll = math.max(0, at - ZeD.T.px(6)) else bad = bad + 1; say("FAIL no HUD group") end
end)
step(1000, function() shot("hudset_setup_60") end)
step(1200, function()
    local w = win(); if w then w.scroll = 0; pcall(function() w:close() end) end
end)
step(600, function()
    if MainScreen.instance and MainScreen.instance:isVisible() then pcall(function() ToggleEscapeMenu(getCore():getKey(KeybindId.MAIN_MENU)) end) end
    opt:setValue(was)
    for k, v in pairs(cs0) do p:getStats():set(CharacterStat[k], v) end
    say(bad == 0 and "VERDICT PASS" or "VERDICT FAIL")
    say("DONE")
end)
pcall(function() UIManager.getDebugConsole():setVisible(false) end)
local i, at, tick = 1, getTimestampMs() + 3000, nil
tick = function()
    local s = steps[i]
    if not s then Events.OnRenderTick.Remove(tick); return end
    local t = getTimestampMs()
    if t - at < s[1] then return end
    i, at = i + 1, t
    local ok, e = pcall(s[2])
    if not ok then bad = bad + 1; say("FAIL step " .. (i - 1) .. ": " .. tostring(e)) end
end
Events.OnRenderTick.Add(tick)
