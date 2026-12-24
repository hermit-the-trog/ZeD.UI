-- ZeDUI/tools/qa/collections/look_answers.lua  (Dec 23 2026, Build; tag lok): punch 352 in the game. A cow with six inherited
-- traits, two of them names the game does nothing with: her page lists the other four. The chat window (it stands up in
-- single player for this look alone) with its menu's Name color open; one color picked, set and saved. With a color ZeD
-- kept from an earlier start (ZeD_chatcolor.txt), the game has that one when this start asks.
-- Pictures look_answers_<size>_<animal|chat|chatmenu>.png.
--   py -3 whole_run.py 0 --look look_answers --wait 15 --gamecam
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local steps, i, at, fails, X = {}, 1, getTimestampMs(), 0, {}
local p, C, WM = getPlayer(), ZeD.Chat, ZeD.WindowMenu
local size0 = ZeD.currentSize
local function step(ms, fn) steps[#steps + 1] = { ms, fn } end
local function check(ok, name, d) if not ok then fails = fails + 1 end; say((ok and "PASS " or "FAIL ") .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "")) end
local function shot(name) step(300, function() getCore():TakeFullScreenshot("look_answers_" .. name .. ".png") end); step(2500, function() end) end
local function kept()      -- the color ZeD keeps, as it is in its file
    local r = ZeD.Compat.fileReader("ZeD_chatcolor.txt")
    local s = r and r:readLine() or nil
    if r then r:close() end
    return s
end
local function now() local c = C.myColor(); return string.format("%.4f,%.4f,%.4f", c.r, c.g, c.b) end
do
    local k = kept()
    if k then check(k == now(), "the color kept from an earlier start is the game's again", k .. " / " .. now()) else say("no color kept from an earlier start; the game's is " .. now()) end
    check(MainOptions._zedColorOrig ~= nil and MainScreen.instance.mainOptions.apply == MainOptions.apply, "Options' Apply keeps a color changed there")
end
local TRAITS = { "strong", "fertile", "poorMilk", "blind", "poorLife", "craven" }
step(300, function()
    p:setPerkLevelDebug(Perks.Husbandry, 10)
    local def = AnimalDefinitions.getDef("cow")
    X.cow = addAnimal(getCell(), math.floor(p:getX()) + 2, math.floor(p:getY()) + 2, 0, "cow", def:getBreeds():get(0)); X.cow:addToWorld()
end)
step(1500, function()
    local list, n = X.cow:getFullGenomeList(), 0
    for k = 0, list:size() - 1 do
        local g, t = list:get(k), TRAITS[k + 1]
        for _, al in ipairs({ g:getAllele1(), g:getAllele2() }) do al:setGeneticDisorder(t) end
        if t then n = n + 1 end
    end
    AnimalGene.checkGeneticDisorder(X.cow)
    local has = {}
    local d = X.cow:getGeneticDisorder()
    for k = 0, d:size() - 1 do has[#has + 1] = tostring(d:get(k)) end
    say("genes " .. list:size() .. ", her traits: " .. table.concat(has, ", "))
    local seen = {}
    for _, v in ipairs(ZeD.AnimalsData.getVisibleDisorders(X.cow, p)) do seen[#seen + 1] = tostring(v.label) end
    check(#has == 6 and #seen == 4, "six traits, the four that work are shown", table.concat(seen, ", "))
end)
for _, size in ipairs({ "small", "large" }) do
    step(300, function() RT.pairShut(); ZeD.applyTheme(ZeD.currentBase, ZeD.currentAccent, size) end)
    step(900, function() RT.pairOpen() end)
    step(900, function() check(RT.worldTab("animals"), "the Animals tab opens") end)      -- (its strip is drawn by now)
    step(1500, function() ZeD.AnimalsTab.showAnimal(RT.ww(), X.cow) end)
    step(1200, function() for _ = 1, 60 do ZeD.AnimalsTab.onMouseWheel(RT.ww(), 1) end end)
    step(900, function() end)
    shot(size .. "_animal")
    step(300, function() RT.pairShut() end)
    -- the chat window
    step(300, function()
        X.active = X.active or C.active
        C.active = function() return true end
        local me = p:getUsername()
        C.lines = {
            { text = "Anyone near the farm? The cow is loose again.", author = me, kind = "general", time = "14:02" },
            { text = "On my way, I have the rope.", author = me, kind = "general", time = "14:03" } }
        X.was = X.was or C.myColor()
        X.win = C.open(false)
        X.win._dirty = true
    end)
    step(1200, function() WM.open(X.win) end)
    step(400, function()
        local m = WM.current
        local lv = m._levels[1]
        for ri, r in ipairs(lv.rows) do if r.def and r.def.name == ZeD.tr("UI_ZeD_Chat_NameColor") then lv.sel = ri end end
        check(m:_openSub(1, true) == true and #m._levels[2].items == 9, "Name color opens nine colors", m._levels[2] and #m._levels[2].items)
    end)
    shot(size .. "_chatmenu")
    step(300, function()
        local m = WM.current
        local e = C.PALETTE[size == "small" and 5 or 2]
        for _, it in ipairs(C.menuItems()[1].children) do if it.name == (getTextOrNull(e.name) or ZeD.tr(e.name)) then it.onFire() end end
        if m then m:close() end
        local c = C.myColor()
        check(math.abs(c.r - e.r) < 0.02 and math.abs(c.g - e.g) < 0.02, "the color is set: " .. e.k, string.format("%.2f,%.2f,%.2f", c.r, c.g, c.b))
        check(ZeD.Compat.saveOptions() == true and not ZeD.Compat.refuses("saveOptions"), "the game saves it for a mod")
        check(kept() == now(), "ZeD keeps it for the next start", kept())
        X.win._dirty = true
    end)
    step(1200, function() end)
    shot(size .. "_chat")
    step(300, function() X.win:setVisible(false) end)
end
step(500, function()
    C.active = X.active; C.lines = {}
    ZeD.applyTheme(ZeD.currentBase, ZeD.currentAccent, size0)
    say("the color it had: " .. string.format("%.2f,%.2f,%.2f", X.was.r, X.was.g, X.was.b))
    say("VERDICT " .. (fails == 0 and "PASS" or "FAIL"))
end)
local tick
tick = function()
    local s = steps[i]
    if not s then Events.OnTickEvenPaused.Remove(tick); say("DONE"); return end
    if getTimestampMs() - at < s[1] then return end
    i = i + 1; at = getTimestampMs()
    local ok, e = pcall(s[2])
    if not ok then fails = fails + 1; say("FAIL step " .. (i - 1) .. ": " .. tostring(e)) end
end
Events.OnTickEvenPaused.Add(tick)
say("start, scale " .. ZeD.T.scale .. ", " .. #steps .. " steps")
