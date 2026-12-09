-- ZeDUI/tools/qa/p291_295a_check.lua  (Dec 9 2026, QA; tag p91): punch 291 and 295a in game (Build's 1238e0456).
-- Run after zedqa_prelude.lua and rt_kit.lua (p291_295a_check.txt), at 4K and in a 1280x800 window.
--   291  a door set down in front of the character (its north edge), the character facing it: the hint strip above the
--        belt says "E <the door's word> | Right Click More"; its key words are drawn in the chrome face (G.keyFont is
--        ZeD.T.fontF1, not the micro face); the strip is as wide as its words need and inside the screen, above the
--        belt. Pictures p91_<size>_hint (whole screen) for the words' look; the eye judges "reads".
--   295a ZeD's map unfolded (ZeD.MapsTab.openPopout, the map key's way), the admin right-click menu (openAdminMenu, the
--        game's debug counts as admin) used to turn on Show cell grid and Show the whole map; the map closed as Escape
--        closes it (closePopout) and opened again: both still on, on the map and in the map's own switches
--        (CellGrid, HideUnvisited); then both turned off the same way, and off after another close and open.
-- Not here: 295c (Escape with a menu open) and 295d (the first click on the bar's inventory button) need the real key
-- and the real mouse; a script's stand-in press would not show the bug either way. grep "ZEDQA p91".
local TAG = "p91"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local fails, passes = 0, 0
local function check(ok, what, why)
    if ok then passes = passes + 1; say("PASS " .. what)
    else fails = fails + 1; say("FAIL " .. what .. (why and (": " .. tostring(why)) or "")) end
    return ok
end
local pn, p = 0, getPlayer()
local SIZE = (getCore():getScreenWidth() >= 3000) and "4k" or "deck"
local S = {}
local err0 = 0
pcall(function() err0 = getLuaDebuggerErrorCount() end)
local function errs() local n = 0; pcall(function() n = getLuaDebuggerErrorCount() end); return n - err0 end

local Q = { list = {}, i = 1 }
local function now() return getTimestampMs() end
local function step(fn) Q.list[#Q.list + 1] = { k = "do", fn = fn } end
local function wait(sec) Q.list[#Q.list + 1] = { k = "wait", sec = sec } end
local function waitFor(fn, sec, label) Q.list[#Q.list + 1] = { k = "until", fn = fn, sec = sec, label = label } end
local function shot(name)
    local f = TAG .. "_" .. SIZE .. "_" .. name .. ".png"
    pcall(function() getCore():TakeFullScreenshot(f) end)
    say("shot " .. f)
end
local function shotStep(name) step(function() shot(name) end); wait(SIZE == "4k" and 2.5 or 1) end

-- ================================================================== 291: the hint strip
local H, G = ZeD.HintStrip, ZeD.PadGlyphs
local function hud() return H and H._huds and H._huds[pn] end
step(function()
    RT.pairShut()
    pcall(function() p:setGodMod(true); p:setInvisible(true) end)
    local mode = "?"
    pcall(function() mode = ZeD.Settings.hintStripMode() end)
    say("start " .. SIZE .. " " .. getCore():getScreenWidth() .. "x" .. getCore():getScreenHeight() .. ": hint strip " .. tostring(mode) .. ", key font is chrome F1 " .. tostring(G and G.keyFont and G.keyFont() == ZeD.T.fontF1))
    check(G and G.keyFont and G.keyFont() == ZeD.T.fontF1, "291: the strip's key words use the chrome face (fontF1)")
    -- a door on the north edge of the character's square, the character facing north
    local sq = p:getCurrentSquare()
    local door = nil
    for _, spr in ipairs({ "fixtures_doors_01_0", "fixtures_doors_01_1", "fixtures_doors_01_32" }) do
        if not door and getSprite(spr) then
            pcall(function()
                local d = IsoDoor.new(getCell(), sq, spr, true)
                sq:AddSpecialObject(d)
                door = d
            end)
        end
    end
    S.door, S.sq = door, sq
    pcall(function() p:setDir(IsoDirections.N) end)
    check(door ~= nil, "291: a door set down at the character's north edge")
end)
wait(1.5)
waitFor(function() local ok, t = pcall(H.prompts, pn); return ok and t ~= nil and #t > 0 end, 6, "291: the hint strip has something to say in front of the door")
step(function()
    local ok, t = pcall(H.prompts, pn)
    t = ok and t or {}
    local words = {}
    for _, e in ipairs(t) do words[#words + 1] = tostring(e.glyph) .. " " .. tostring(e.label) end
    say("291: the strip says: " .. table.concat(words, " | "))
    local more = false
    for _, e in ipairs(t) do if e.label == ZeD.tr("UI_ZeD_Hint_More") then more = true end end
    check(#t >= 2 and more, "291: the strip says the interact key's word and Right Click More", table.concat(words, " | "))
    local h = hud()
    if not h then check(false, "291: the strip's panel is up"); return end
    local need = G.stripW(t, pn)
    local sw = getCore():getScreenWidth()
    local x, y, w, hh = h:getX(), h:getY(), h:getWidth(), h:getHeight()
    say(string.format("291: the strip at %d,%d %dx%d; its words need %d; the key font is %d px tall", x, y, w, hh, need, getTextManager():getFontHeight(G.keyFont())))
    check(w >= need, "291: the strip is as wide as its words need (nothing cut)", string.format("%d against %d", w, need))
    check(x >= 0 and x + w <= sw, "291: the strip is inside the screen", string.format("%d to %d of %d", x, x + w, sw))
    local belt = ZeD.Belt and ZeD.Belt.getHUD and ZeD.Belt.getHUD(pn)
    if belt and belt:getIsVisible() then
        check(y + hh <= belt:getY(), "291: the strip stands above the belt", string.format("strip foot %d, belt top %d", y + hh, belt:getY()))
    end
    S.stripRect = { x, y, w, hh }
end)
shotStep("hint")
step(function()
    if S.stripRect then
        local r = S.stripRect
        say(string.format("CROP hint %d %d %d %d", r[1], r[2], r[3], r[4]))
    end
    if S.door then pcall(function() S.sq:transmitRemoveItemFromSquare(S.door) end); pcall(function() S.sq:RemoveTileObject(S.door) end); pcall(function() S.door:removeFromWorld() end) end
end)

-- ================================================================== 295a: the admin map switches
local M = ZeD.MapsTab
local function ww() return RT.ww() end
local function mp() local w = ww(); return w and w._worldMapPanel end
local function menuRun(names)
    local m = mp()
    if not m then return false, "no map" end
    local x, y = math.floor(m:getWidth() / 2), math.floor(m:getHeight() / 2)
    local okM, opened = pcall(M.openAdminMenu, m, x, y, m:getAbsoluteX() + x, m:getAbsoluteY() + y)
    if not (okM and opened) then return false, "the admin menu did not open" end
    local ctx = nil
    pcall(function() ctx = getPlayerContextMenu(pn) end)
    local ran = 0
    for _, o in ipairs((ctx and ctx.options) or {}) do
        for _, n in ipairs(names) do
            if o.name == n and o.onSelect then pcall(o.onSelect, o.target, o.param1, o.param2); ran = ran + 1 end
        end
    end
    pcall(function() ctx:setVisible(false) end)
    pcall(function() ctx:closeAll() end)
    return ran == #names, ran .. " of " .. #names .. " options run"
end
local function state()
    local m = mp()
    if not m then return nil end
    local cg, hu = nil, nil
    pcall(function() cg = m.mapAPI:getBoolean("CellGrid") end)
    pcall(function() hu = m.mapAPI:getBoolean("HideUnvisited") end)
    return { cell = m._adminCellGrid == true, all = m._adminShowAll == true, apiCell = cg, apiHide = hu, map = m }
end
local function stateText(s) if not s then return "no map" end; return string.format("cell %s, whole %s (CellGrid %s, HideUnvisited %s)", tostring(s.cell), tostring(s.all), tostring(s.apiCell), tostring(s.apiHide)) end
local CELL, ALL = ZeD.tr("UI_ZeD_Map_CellGrid"), ZeD.tr("UI_ZeD_Map_ShowAll")
step(function()
    RT.pairOpen()
    check(M.isMapAdmin(), "295a: the game counts this player as a map admin (debug)")
end)
wait(1)
step(function() M.openPopout(ww()) end)
waitFor(function() return mp() ~= nil and mp():isVisible() end, 6, "295a: ZeD's map unfolds")
wait(1)
step(function()
    local ok, why = menuRun({ CELL, ALL })
    check(ok, "295a: Show cell grid and Show the whole map picked from the admin menu", why)
end)
wait(1)
step(function()
    local s = state()
    say("295a: after the picks: " .. stateText(s))
    check(s and s.cell and s.all and s.apiCell == true and s.apiHide == false, "295a: both switches on", stateText(s))
    S.map1 = s and s.map
end)
shotStep("map_on")
for round = 1, 2 do
    step(function() M.closePopout(ww()) end)
    wait(1.2)
    step(function() check(ww()._mapPopout == nil, "295a: the map closes (round " .. round .. ")") end)
    step(function() M.openPopout(ww()) end)
    waitFor(function() return mp() ~= nil and mp():isVisible() end, 6, "295a: ZeD's map opens again (round " .. round .. ")")
    wait(1.5)
    step(function()
        local s = state()
        say("295a: reopened (round " .. round .. ", " .. ((s and s.map == S.map1) and "the kept map" or "a new map") .. "): " .. stateText(s))
        check(s and s.cell and s.all and s.apiCell == true and s.apiHide == false, "295a: after a close and an open, both switches still on (round " .. round .. ")", stateText(s))
    end)
end
shotStep("map_reopened")
-- round 3: the kept map thrown away after the close, so the open makes a new map (the path ZeD.MapsTab.adminKept serves)
step(function() M.closePopout(ww()) end)
wait(1.2)
step(function()
    local w = ww()
    S.oldMap = w._worldMapPanelSpare or S.map1
    if w._worldMapPanelSpare then pcall(function() w._worldMapPanelSpare:removeFromUIManager() end) end
    w._worldMapPanelSpare = nil
    M.openPopout(w)
end)
waitFor(function() return mp() ~= nil and mp():isVisible() end, 6, "295a: ZeD's map opens again (round 3, a new map)")
wait(1.5)
step(function()
    local s = state()
    local fresh = s and s.map ~= S.oldMap
    say("295a: reopened (round 3, " .. (fresh and "a new map" or "the kept map") .. "): " .. stateText(s))
    check(fresh, "295a: round 3 made a new map")
    check(s and s.cell and s.all and s.apiCell == true and s.apiHide == false, "295a: a new map takes both switches (round 3)", stateText(s))
end)
shotStep("map_newmap")
step(function()
    local ok, why = menuRun({ CELL, ALL })
    check(ok, "295a: both picked again to turn them off", why)
end)
wait(0.6)
step(function() M.closePopout(ww()) end)
wait(1.2)
step(function() M.openPopout(ww()) end)
waitFor(function() return mp() ~= nil and mp():isVisible() end, 6, "295a: the map opens a third time")
wait(1.5)
step(function()
    local s = state()
    say("295a: turned off, closed and opened: " .. stateText(s))
    check(s and not s.cell and not s.all and s.apiCell == false and s.apiHide == true, "295a: turned off, they stay off after a close and an open", stateText(s))
end)
step(function() M.closePopout(ww()) end)
wait(1)

step(function()
    local e = errs()
    check(e == 0, "no Lua error while it ran", e .. " errors")
    say(passes .. " passed, " .. fails .. " failed")
    say("VERDICT " .. (fails == 0 and "PASS" or "FAIL") .. " " .. passes)
    say("DONE")
end)

local function tick()
    local s = Q.list[Q.i]
    if not s then Events.OnRenderTick.Remove(tick); return end
    local t = now()
    if s.k == "do" then
        local ok, e = pcall(s.fn); if not ok then fails = fails + 1; say("FAIL step " .. Q.i .. " threw: " .. tostring(e)) end
        Q.i = Q.i + 1
    elseif s.k == "wait" then
        s.t0 = s.t0 or t
        if t - s.t0 >= s.sec * 1000 then Q.i = Q.i + 1 end
    elseif s.k == "until" then
        s.t0 = s.t0 or t
        local ok, r = pcall(s.fn)
        local done = ok and r
        if done or t - s.t0 >= s.sec * 1000 then check(done and true or false, s.label, (not done) and ("not within " .. s.sec .. " s") or nil); Q.i = Q.i + 1 end
    end
end
Events.OnRenderTick.Add(tick)
say("armed")
