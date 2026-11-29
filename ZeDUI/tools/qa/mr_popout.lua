-- ZeDUI/tools/qa/mr_popout.lua  (Nov 29 2026, QA; tag mrp): Build's fix/popout-map-reuse, the unfolded world map made
-- once and kept between unfolds (the QA memory runs: a fresh map per unfold held about 3 MB of street lookup). Build's
-- checks 2 to 6, in game, through ZeD's own calls:
--   2. unfold, fold, unfold: the same map object, centered on the character at zoom 18 (15 on paper), the character's
--      marks on it (a mark added for the run is there both times), no Lua error
--   3. the drawer's map style changed (Survey / Paper), then unfold: the big map shows the new style; and back
--   4. a paper map read (it opens and closes), then the world map unfolded: the world map (no paper item), the kept one
--   5. the game's ShowWorldMap with a center point (a mod's or the game's own call, as the M key's ToggleWorldMap) still
--      centers the unfolded map there; ToggleWorldMap opens and folds it
--   6. the map extensions' mapMade runs again on the kept map (counted); with POM on, the map's RemotePlayers is off
--      on the second unfold too; with MapSymbolSizeSlider on, the symbol size set before stays after a second unfold
-- What it puts back: the run's mark removed, the style as found, the symbol size as found, the pop-out folded, the
-- windows shut. grep "ZEDQA mrp".
local tag = "mrp"
local function say(s) print("ZEDQA " .. tag .. " " .. tostring(s)) end
local S = { fails = 0, passes = 0, i = 0, at = nil, made = {} }
local function check(ok, what, detail)
    if ok then S.passes = S.passes + 1; say("PASS " .. what .. (detail and (" | " .. tostring(detail)) or ""))
    else S.fails = S.fails + 1; say("FAIL " .. what .. (detail and (" | " .. tostring(detail)) or "")) end
    return ok
end
local function errs() local n = 0; pcall(function() n = getLuaDebuggerErrorCount() end); return n end
local PN = 0
local P = getSpecificPlayer(PN)
local MT = ZeD and ZeD.MapsTab
local function ww() local w = nil; pcall(function() w = ZeD_WorldWindow.getWindow(PN) end); return w end
local function pairOpen() local o = false; pcall(function() o = ZeD_CharacterWindow.isOpen(PN) end); return o end
local function goTab(win, tab)
    local strip = win and win._actionTabStrip
    for _, z in ipairs(strip and strip._hitZones or {}) do
        if z.id == "tab:" .. tab then
            if win._activeTab ~= tab or (tab ~= "loot" and win._drawerOpen == false) then strip:onMouseDown(z.x + 2, z.y + 2) end
            return true
        end
    end
    return false
end
local function big() local w = ww(); return w and w._mapPopout and w._worldMapPanel or nil end
local function near(a, b, tol) return a and b and math.abs(a - b) <= tol end
local function centre(mp)
    local x, y, z = nil, nil, nil
    pcall(function() x = mp.mapAPI:getCenterWorldX(); y = mp.mapAPI:getCenterWorldY(); z = mp.mapAPI:getZoomF() end)
    return x, y, z
end
local function symCount(mp) local n = nil; pcall(function() n = mp.mapAPI:getSymbolsAPI():getSymbolCount() end); return n end
local function hasMark(mp)
    local found = false
    pcall(function()
        local api = mp.mapAPI:getSymbolsAPI()
        for i = 0, api:getSymbolCount() - 1 do
            local s = api:getSymbolByIndex(i)
            if s and math.abs(s:getWorldX() - S.markX) < 1 and math.abs(s:getWorldY() - S.markY) < 1 then found = true end
        end
    end)
    return found
end
local function modOn(id)
    local on = false
    pcall(function() local a = getActivatedMods(); for i = 0, a:size() - 1 do if tostring(a:get(i)) == id then on = true end end end)
    return on
end
-- count each map's mapMade (the extensions' hook) for check 6
if ZeD and ZeD.MapsTabExt and ZeD.MapsTabExt.mapMade and not ZeD.MapsTabExt._qaMrp then
    local orig = ZeD.MapsTabExt.mapMade
    ZeD.MapsTabExt._qaMrp = orig
    ZeD.MapsTabExt.mapMade = function(mp, win)
        S.made[mp] = (S.made[mp] or 0) + 1
        return orig(mp, win)
    end
end

local steps = {}
local function add(sec, fn) steps[#steps + 1] = { sec = sec, fn = fn } end
local function unfoldCheck(n, label)
    local mp = big()
    -- (not "mp and centre(mp)": an "and" keeps only the first of the three answers)
    local x, y, z = nil, nil, nil
    if mp then x, y, z = centre(mp) end
    local px, py = P:getX(), P:getY()
    local paper = mp and mp.paper
    local wantZ = paper and 15.0 or 18.0
    check(mp ~= nil, label .. ": the unfolded map is there")
    if not mp then return nil end
    check(near(x, px, 3) and near(y, py, 3), label .. ": centered on the character", string.format("center %.0f,%.0f, character %.0f,%.0f", x or -1, y or -1, px, py))
    check(near(z, wantZ, 0.6), label .. ": zoom " .. wantZ .. (paper and " (paper style)" or ""), string.format("%.2f", z or -1))
    check(hasMark(mp), label .. ": the run's mark is on it", "marks " .. tostring(symCount(mp)))
    return mp
end

add(1, function()
    S.e0 = errs()
    check(MT ~= nil and MT.openPopout ~= nil and P ~= nil, "ZeD's Maps tab and a character")
    say("NOTE POM " .. (modOn("POM") and "on" or "off") .. ", MapSymbolSizeSlider " .. (modOn("MapSymbolSizeSlider") and "on" or "off"))
    if not pairOpen() then pcall(ZeD_CharacterWindow.toggleBothPaired, PN) end
end)
add(2, function() check(goTab(ww(), "maps"), "the World window's Maps tab") end)
add(3, function()
    local w = ww()
    S.style0 = w and w._worldMapPanel and w._worldMapPanel.style
    say("NOTE the drawer's map style at the start: " .. tostring(S.style0))
    -- a mark for the run, beside the character (taken off at the end)
    S.markX, S.markY = math.floor(P:getX()) + 7, math.floor(P:getY()) + 5
    local ok = pcall(function() S.mark = w._worldMapPanel.mapAPI:getSymbolsAPI():addTexture("Circle", S.markX, S.markY) end)
    check(ok and S.mark ~= nil, "a mark added beside the character for the run")
    if modOn("MapSymbolSizeSlider") and ISMap then S.scale0 = ISMap.SCALE; say("NOTE symbol size at the start " .. tostring(S.scale0)) end
end)
-- 2. unfold, fold, unfold
add(1, function() pcall(MT.openPopout, ww()) end)
add(3, function()
    S.p1 = unfoldCheck(1, "unfold 1")
    if S.p1 and modOn("POM") then
        local b = nil; pcall(function() b = S.p1.mapAPI:getBoolean("RemotePlayers") end)
        check(b == false, "POM: unfold 1, the game's dots for other players are off", tostring(b))
    end
    -- move the view, so unfold 2 has to center again
    pcall(function() S.p1.mapAPI:centerOn(P:getX() + 400, P:getY() + 300); S.p1.mapAPI:setZoom(14) end)
    if S.scale0 and ISMap then
        -- MapSymbolSizeSlider: a size set while unfolded stays after the next unfold
        S.scaleSet = (S.scale0 or 1) * 1.5
        pcall(function() ISWorldMapSymbols:ChangeGlobalScale(S.scaleSet) end)
        ISMap.SCALE = S.scaleSet
    end
    pcall(MT.closePopout, ww())
end)
add(2, function()
    local w = ww()
    check(w and not w._mapPopout and w._worldMapPanelSpare == S.p1, "folded: the unfolded map is kept aside (not freed)", tostring(w and w._worldMapPanelSpare))
    pcall(MT.openPopout, ww())
end)
add(3, function()
    local mp = unfoldCheck(2, "unfold 2")
    check(mp ~= nil and mp == S.p1, "unfold 2 shows the same map object as unfold 1 (kept, not made again)")
    check((S.made[S.p1] or 0) >= 2, "the map extensions' mapMade ran again on the kept map", tostring(S.made[S.p1]) .. " times")
    if mp and modOn("POM") then
        local b = nil; pcall(function() b = mp.mapAPI:getBoolean("RemotePlayers") end)
        check(b == false, "POM: unfold 2, the game's dots for other players still off", tostring(b))
    end
    if S.scaleSet and ISMap then check(near(ISMap.SCALE, S.scaleSet, 0.001), "MapSymbolSizeSlider: the size set stays after a second unfold", tostring(ISMap.SCALE)) end
    pcall(MT.closePopout, ww())
end)
-- 3. the drawer's style changed, then unfold
add(2, function()
    local w = ww()
    S.styleB = (S.style0 == "paper") and "survey" or "paper"
    local ok, e = pcall(MT.setStyle, w, S.styleB)
    say("NOTE the drawer's map style set to " .. S.styleB .. (ok and "" or (" (threw " .. tostring(e) .. ")")))
end)
add(2, function() pcall(MT.openPopout, ww()) end)
add(3, function()
    local mp = big()
    check(mp ~= nil and mp == S.p1 and mp.style == S.styleB, "after the drawer's style change, the unfolded map shows it (" .. tostring(S.styleB) .. ")", tostring(mp and mp.style))
    if mp then
        local _, _, z = centre(mp)
        local wantZ = (mp.paper and 15.0) or 18.0
        check(near(z, wantZ, 0.6), "and its zoom fits the style (" .. wantZ .. ")", string.format("%.2f", z or -1))
    end
    pcall(MT.closePopout, ww())
end)
add(2, function() pcall(MT.setStyle, ww(), S.style0 or "survey") end)
add(2, function() pcall(MT.openPopout, ww()) end)
add(3, function()
    local mp = big()
    check(mp ~= nil and mp.style == (S.style0 or "survey"), "the style back as found, the unfolded map follows", tostring(mp and mp.style))
    pcall(MT.closePopout, ww())
end)
-- 4. a paper map read, then the world map
add(2, function()
    local ok = pcall(function()
        S.paperItem = instanceItem("Base.MuldraughMap")
        P:getInventory():AddItem(S.paperItem)
    end)
    check(ok and S.paperItem ~= nil, "a paper map (Muldraugh) in the inventory for the run")
    if S.paperItem then pcall(MT.openPopout, ww(), S.paperItem) end
end)
add(3, function()
    local w = ww()
    local mp = big()
    check(mp ~= nil and mp ~= S.p1 and w._mapPaperItem == S.paperItem, "the paper map opens in its own map (not the kept world map)", tostring(mp and mp._paperItem))
    pcall(MT.closePopout, ww())
end)
add(2, function()
    local w = ww()
    check(w and not w._mapPopout and not w._mapPaperItem and w._worldMapPanelSpare == S.p1, "the paper map put away: the kept world map still aside")
    pcall(MT.openPopout, ww())
end)
add(3, function()
    local w = ww()
    local mp = big()
    check(mp ~= nil and mp == S.p1 and not w._mapPaperItem and not mp._paperItem, "unfolded after the paper map: the world map, the kept one", tostring(mp and mp._paperItem))
    if mp then unfoldCheck(4, "after the paper map") end
    pcall(MT.closePopout, ww())
end)
-- 5. the game's calls: ShowWorldMap with a point, ToggleWorldMap (the M key)
add(2, function()
    S.tx, S.ty = math.floor(P:getX()) + 250, math.floor(P:getY()) - 180
    local ok, e = pcall(function() ISWorldMap.ShowWorldMap(PN, S.tx, S.ty, 16) end)
    say("NOTE ShowWorldMap(0, " .. S.tx .. ", " .. S.ty .. ", 16)" .. (ok and "" or (" threw " .. tostring(e))))
end)
add(3, function()
    local mp = big()
    local x, y, z = nil, nil, nil
    if mp then x, y, z = centre(mp) end
    check(mp == S.p1, "ShowWorldMap unfolds the kept map")
    check(near(x, S.tx, 3) and near(y, S.ty, 3) and near(z, 16, 0.6), "ShowWorldMap's point and zoom are where the kept map looks", string.format("%.0f,%.0f zoom %.2f", x or -1, y or -1, z or -1))
    pcall(function() ISWorldMap.ToggleWorldMap(PN) end)
end)
add(2, function()
    local w = ww()
    check(w and not w._mapPopout, "ToggleWorldMap (the M key) folds it")
    pcall(function() ISWorldMap.ToggleWorldMap(PN) end)
end)
add(3, function()
    local mp = big()
    check(mp == S.p1, "ToggleWorldMap again unfolds the kept map")
    if mp then unfoldCheck(5, "the M key's unfold") end
    pcall(function() ISWorldMap.ToggleWorldMap(PN) end)
end)
-- put back
add(2, function()
    local w = ww()
    if w and w._mapPopout then pcall(MT.closePopout, w) end
    pcall(function() w._worldMapPanel.mapAPI:getSymbolsAPI():removeSymbol(S.mark) end)
    local left = false
    pcall(function() left = hasMark(w._worldMapPanel) end)
    check(not left, "put back: the run's mark taken off")
    if S.paperItem then pcall(function() P:getInventory():Remove(S.paperItem) end) end
    if S.scale0 and ISMap then pcall(function() ISWorldMapSymbols:ChangeGlobalScale(S.scale0) end); ISMap.SCALE = S.scale0 end
    goTab(w, "loot")
    if pairOpen() then pcall(ZeD_CharacterWindow.toggleBothPaired, PN) end
    if ZeD.MapsTabExt and ZeD.MapsTabExt._qaMrp then ZeD.MapsTabExt.mapMade = ZeD.MapsTabExt._qaMrp; ZeD.MapsTabExt._qaMrp = nil end
end)
add(1, function()
    check(errs() == S.e0, "no new Lua error over the run", (errs() - (S.e0 or 0)) .. " new")
end)

local function onTick()
    local t = getTimestampMs()
    S.at = S.at or t
    local e = steps[S.i + 1]
    if not e then
        Events.OnTickEvenPaused.Remove(onTick)
        say("end: " .. S.passes .. " pass, " .. S.fails .. " fail")
        say(S.fails == 0 and ("VERDICT PASS " .. S.passes) or ("VERDICT FAIL " .. S.fails))
        say("DONE")
        return
    end
    if t - S.at < e.sec * 1000 then return end
    S.i = S.i + 1; S.at = t
    local ok, err = pcall(e.fn)
    if not ok then check(false, "step " .. S.i .. " ran", tostring(err)) end
end
say("start")
Events.OnTickEvenPaused.Add(onTick)
