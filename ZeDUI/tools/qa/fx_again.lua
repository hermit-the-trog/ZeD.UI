-- ZeDUI/tools/qa/fx_again.lua  (Dec 23 2026, QA; tag fx_again): MAIN MENU ONLY. Options picked again from the menu while it is up (punch 345):
-- under "restart the game to apply" it answers the note; under "Keep these display settings?" the question stays, its 20 seconds running.
-- Start it with -Menu, as fm_menu.lua. Puts the two settings back.
local tag = "fx_again"
local function say(s) print("ZEDQA " .. tag .. " " .. tostring(s)) end
local MM, fails, passes = ZeD.MainMenu, 0, 0
local S = {}
local function check(ok, what, d)
    if ok then passes = passes + 1 else fails = fails + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. " | " .. tostring(d))
    return ok
end
local function w() return MM.root and MM.root.optsWin end
local function opts() return MainScreen.instance.mainOptions end
local function vsync() return getCore():getOptionVSync() == true end
local function tex() return getCore():getOptionMaxVehicleTextureSize() end
local function words() return "view " .. tostring(MM.view) .. ", question " .. tostring(w() and w().confirm) .. ", counted as changed " .. tostring(w() and w():changedCount()) .. ", vertical sync " .. tostring(vsync()) end
local function set(name, v)
    for _, g in ipairs(opts().gameOptions.options) do
        if g.name == name then
            if type(v) == "number" then g.control.selected = v else g.control:setSelected(1, v) end
            opts().gameOptions.changed = true
        end
    end
end
local steps = {
    { 1500, function() S.vs, S.tex = vsync(), tex(); MM.openOptions() end },
    { 1500, function()
        check(MM.view == "options" and w() ~= nil and not w().confirm, "set-up: Options is up at the main menu", words())
        set("maxVehicleTextureSize", S.tex == 1 and 2 or 1)
        w():apply(false)
    end },
    { 1000, function() check(w().confirm == "restart", "set-up: Apply brings the restart note", words()); MM.openOptions() end },
    { 1000, function()
        check(MM.view == "options" and not w().confirm and w():changedCount() == 0 and tex() ~= S.tex, "punch 345 Options picked again under the restart note answers it, and the window stays with the new value", words())
        getCore():setOptionMaxVehicleTextureSize(S.tex)
        opts():toUI()
        set("vsync", not S.vs)
        w():apply(false)
    end },
    { 1000, function()
        check(w().confirm == "monitor" and vsync() ~= S.vs, "set-up: Apply asks to keep the display settings", words())
        S.till = w()._monitorUntil
        MM.openOptions()
    end },
    { 1500, function()
        check(MM.view == "options" and w().confirm == "monitor" and vsync() ~= S.vs and S.till ~= nil and w()._monitorUntil == S.till,
            "punch 345 Options picked again under the display question: it stays up, its 20 seconds running on", words() .. ", " .. math.floor((S.till - MM.now()) / 1000) .. " seconds left")
    end },
}
local i, since, tick = 1, getTimestampMs(), nil
tick = function()
    local s = steps[i]
    if not s then
        Events.OnFETick.Remove(tick)
        say("VERDICT " .. (fails == 0 and ("PASS " .. passes) or ("FAIL " .. fails)))
        -- (put back by hand and the question left up: an answer reloads the game's Lua, and the runner's request to quit is lost with it)
        getCore():setOptionVSync(S.vs)
        getCore():setOptionMaxVehicleTextureSize(S.tex)
        getCore():saveOptions()
        say("DONE")
        return
    end
    if getTimestampMs() - since < s[1] then return end
    i, since = i + 1, getTimestampMs()
    local ok, e = pcall(s[2])
    if not ok then check(false, "step " .. (i - 1) .. " ran without an error", e) end
end
Events.OnFETick.Add(tick)
say("start")
