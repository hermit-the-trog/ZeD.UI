-- ZeDUI/tools/qa/gallery_v2_lf.lua  (Nov 29 2026, QA): the 1.0 gallery's chapter 60 "Lite or Full" (Hermit via Build,
-- Nov 29: "Go with your picks"; chapter 60 was "Immersive or Simple", the per-piece Simple switches are now one Style
-- switch, ZeD.Settings.lookStyleOption: 1 Full, 2 Lite). Pairs of the same screen in each style, taken one right after
-- the other in the same spot, so only the style changes: the West Point Fossoil's forecourt by the pump and the story's
-- station wagon (gallery_v1_c3_b.lua's spot), Dark + PZ Teal, daylight, Angel standing clear.
--   lf_watch_full / lf_watch_lite      the watch on the belt (DigitalBlack), windows shut
--   lf_belt_full / lf_belt_lite        the belt, windows shut
--   lf_radio_full / lf_radio_lite      a RadioBlack in the hand, on, the Character window's Radio tab
--   lf_card_full / lf_card_lite        a thing from his own bag picked in the Character window: its card in the drawer
--   lf_setup_style                     ZeD setup on the pause screen, scrolled to the Style row, the row marked
--   lf_dash_full / lf_dash_lite        in the station wagon, engine running, the dashboard
-- Needs gallery_v1_c3_common.lua (and gallery_story_stage.lua) first. Pictures in Zomboid/Screenshots; landed in
-- Screenshots/gallery_v1_wip. Puts back: the Style switch, the watch place, the watch worn, the radio, the car key and
-- seat, the pause screen, the look, the windows, the place. grep "ZEDQA lf".
if not C3 then print("ZEDQA lf ERR run gallery_v1_c3_common.lua first"); print("ZEDQA lf DONE"); return end
local Q = C3.make("lf", 1500000)
local B = { given = {}, optWas = {} }
B.p, B.pn = C3.p, C3.pn
B.St, B.MM = ZeD.Settings, ZeD.MainMenu
B.D = ZeD.DpadWheels

function B.setOpt(o, v) if o and v then pcall(function() o:setValue(v) end) end end
function B.style(v) B.setOpt(B.St.lookStyleOption, v); pcall(function() ZeD.Safe.reread() end) end
function B.menuUp() return MainScreen and MainScreen.instance and MainScreen.instance:isVisible() end
function B.toggleMenu() ToggleEscapeMenu(getCore():getKey(KeybindId.MAIN_MENU)) end
function B.opts() return B.MM.pauseOpts or (B.MM.root and B.MM.root.optsWin) end
function B.pin(w)
    if not w or w._lfpin then return end
    w._lfpin = true
    w.place = function(self)
        local a, b = ZeD_MMOptions.place(self)
        local x = C3.sideX(self:getWidth(), "left")
        if self.x ~= x then self:setX(x) end
        return a, b
    end
end
function B.unpin(w) if w and w._lfpin then w.place = nil; w._lfpin = nil end end
function B.give(ft) local it = B.p:getInventory():AddItem(ft); if it then B.given[#B.given + 1] = it end; return it end
function B.findKit()
    pcall(function()
        local worn = B.p:getWornItems()
        for i = 0, worn:size() - 1 do
            local wi = worn:get(i)
            if instanceof(wi:getItem(), "AlarmClockClothing") then B.kit, B.kitLoc = wi:getItem(), wi:getLocation() end
        end
    end)
end
function B.wear(name)
    if B.curWatch then pcall(function() B.p:removeWornItem(B.curWatch, false); B.p:getInventory():Remove(B.curWatch) end); B.curWatch = nil end
    if B.kit then pcall(function() B.p:removeWornItem(B.kit, false) end) end
    if not name then
        if B.kit then pcall(function() B.p:setWornItem(B.kitLoc, B.kit) end) end
        return
    end
    pcall(function()
        B.curWatch = B.p:getInventory():AddItem("Base.WristWatch_Left_" .. name)
        B.p:setWornItem(B.curWatch:getBodyLocation(), B.curWatch)
    end)
end
-- the Character window's list on one thing: its card in the drawer (gallery_v1_c1_house.lua's S.select)
function B.select(win, item)
    local c = win and win._mainContent
    if not (c and win._updateDrawer) then return false end
    local sel = c._selectedItems or {}
    for k in pairs(sel) do sel[k] = nil end
    if item then sel[item] = true end
    c._selectedItems, c._lastClickedItem = sel, item
    win._updateDrawer(c)
    return true
end
-- a thing of his own for the card: food first (its card has the most to show), else the first thing not worn or held
function B.cardThing()
    local inv = B.p:getInventory()
    local pick, any = nil, nil
    pcall(function()
        local items = inv:getItems()
        for i = 0, items:size() - 1 do
            local it = items:get(i)
            local worn = false
            pcall(function() worn = it:isEquipped() or B.p:isEquipped(it) end)
            if not worn and not instanceof(it, "InventoryContainer") then
                any = any or it
                local cat = ""
                pcall(function() cat = it:getCategory() end)
                if cat == "Food" and not pick then pick = it end
            end
        end
    end)
    return pick or any
end
-- a pair: set Full, wait, shoot; set Lite, wait, shoot (prep runs once before both; hold keeps the windows aside)
function B.pair(name, prep, extras, reseat)
    Q.step(10, function() B.style(1); if prep then prep() end end)
    Q.step(60, function() C3.park() end)
    Q.still(20, function() Q.shot("lf_" .. name .. "_full", extras and extras()) end)
    Q.step(5, function() B.style(2) end)
    -- (Nov 30 2026, Build: the Lite dash kept its Full face, Style changed with Jon already seated) out of the car and
    -- in again under Lite, the engine started again, so the dashboard is drawn new in the Lite style
    if reseat then
        Q.step(5, function()
            local v = STORY and STORY.car
            pcall(function() v:exit(B.p); triggerEvent("OnExitVehicle", B.p) end)
            Q.say("dash: out of the car under Lite: " .. tostring(B.p:getVehicle() == nil))
        end)
        Q.step(40, function()
            local v = STORY and STORY.car
            local ok, why = false, "no car"
            if v and ZEDQA_CAR_ENTER then ok, why = ZEDQA_CAR_ENTER(v, 0) end
            pcall(function() v:setKeysInIgnition(true) end)
            Q.say("dash: in again " .. tostring(ok) .. " " .. tostring(why))
        end)
        Q.step(20, function() pcall(function() ISVehicleMenu.onStartEngine(B.p) end) end)
        Q.step(150, function() local r = false; pcall(function() r = STORY.car:isEngineRunning() end); Q.say("dash: engine running " .. tostring(r)) end)
    end
    Q.step(60, function() C3.park() end)
    Q.still(20, function() Q.shot("lf_" .. name .. "_lite", extras and extras()) end)
    Q.step(5, function() B.style(1) end)
end

-- ===================================================================== setup
Q.step(10, function()
    B.look = { ZeD.currentBase, ZeD.currentAccent, ZeD.currentSize }
    B.wins = C3.snapWins()
    B.prim, B.sec = B.p:getPrimaryHandItem(), B.p:getSecondaryHandItem()
    B.home = { x = B.p:getX(), y = B.p:getY(), z = B.p:getZ() }
    for _, k in ipairs({ "watchPlaceOption", "lookStyleOption" }) do
        local o = B.St[k]
        if o then B.optWas[k] = o:getValue() end
    end
    B.findKit()
    B.style(1)
    C3.theme((GAL_LOOK and GAL_LOOK[1]) or "dark", (GAL_LOOK and GAL_LOOK[2]) or "teal", B.look[3])
    C3.listView(true)
    -- (Nov 29 2026, the director: vary the composition) by the store's east wall and the picnic table, not under the pump
    -- canopy (its roof is cut away over him and its shadow pools dark); the dash pair still takes him to the car
    C3.go(Q, "smoke", "SW")
    C3.pairShut()
    Q.say("kit watch " .. tostring(B.kit and B.kit:getFullType()) .. " | car " .. tostring(STORY and STORY.car ~= nil) .. " | " .. C3.where())
end)
Q.zoomTo(0.5)
Q.still(60, function() end)

-- ===================================================================== the watch and the belt, windows shut
B.pair("watch", function()
    C3.pairShut()
    B.setOpt(B.St.watchPlaceOption, 2)
    B.wear("DigitalBlack")
end)
Q.step(5, function()
    B.wear(nil)
    B.setOpt(B.St.watchPlaceOption, B.optWas.watchPlaceOption)
end)
B.pair("belt", function() C3.pairShut() end)

-- ===================================================================== the radio, in the hand, on its tab
Q.step(10, function()
    B.radio = B.give("Base.RadioBlack")
    local dd = B.radio and B.radio:getDeviceData()
    if dd then dd:setHasBattery(true); dd:setPower(0.8); dd:setIsTurnedOn(true); dd:setDeviceVolume(0.5); dd:setChannel(98000) end
    B.p:setPrimaryHandItem(nil); B.p:setSecondaryHandItem(nil); B.p:setPrimaryHandItem(B.radio)
    C3.pairOpen()
    Q.hold = C3.pairSide
end)
Q.waitFor(5, 200, function() local w = C3.CW(); local r = w and w._radios and w._radios[1]; return r ~= nil and r.radioInstance == B.radio end,
    function(ok) if not ok then Q.say("ERR the radio tab did not find the radio") end; C3.charTab("radio") end)
B.pair("radio", function() C3.charTab("radio") end)
Q.step(10, function()
    pcall(function() B.radio:getDeviceData():setIsTurnedOn(false) end)
    B.p:setPrimaryHandItem(B.prim); B.p:setSecondaryHandItem(B.sec)
    C3.charTab("loot")
end)

-- ===================================================================== a card from his own bag
Q.step(20, function()
    B.thing = B.cardThing()
    Q.say("card thing: " .. tostring(B.thing and B.thing:getFullType()))
end)
B.pair("card", function()
    C3.charTab("loot")
    if B.thing then B.select(C3.CW(), B.thing) end
end)
Q.step(10, function()
    B.select(C3.CW(), nil)
    Q.hold = nil
    C3.pairShut()
end)

-- ===================================================================== ZeD setup's Style row
Q.step(10, function() if B.D and B.D.H and B.D.H.openSetup then B.D.H.openSetup(B.p, B.pn) end end)
Q.step(60, function()
    local w = B.opts()
    if not w then return end
    B.pin(w)
    for i, pg in ipairs(w:pages()) do if pg.setup then w.pageIdx = i end end
    local y, idx = 0, 0
    for _, r in ipairs(w:rowsFor(w:pages()[w.pageIdx])) do
        if r.kind ~= "header" and r.kind ~= "note" and r.kind ~= "desc" then idx = idx + 1 end
        local hit = false
        pcall(function() hit = r.id == "lookStyle" or r.key == "lookStyle" or (r.opt ~= nil and r.opt == B.St.lookStyleOption)
            or (r.option ~= nil and r.option == B.St.lookStyleOption) end)
        -- (Nov 30 2026, Build: the row is the first of the Look group, labeled "Style" (UI_ZeD_Settings_LookStyle); the rows
        -- G.build makes may carry the option under another field, so the label text is the safe test)
        -- (the rows made from ZeD's own options carry labelKey = the option's name key; Style's row also zedNoReset)
        if not hit then pcall(function() hit = r.labelKey == "UI_ZeD_Settings_LookStyle" or r.zedNoReset == true end) end
        if not hit and r.kind ~= "header" then
            local want = (getTextOrNull and getTextOrNull("UI_ZeD_Settings_LookStyle")) or "Style"
            for _, f in ipairs({ "label", "text", "name", "title" }) do
                local v = nil
                pcall(function() v = r[f] end)
                if type(v) == "string" and (v == want or v == "Style") then hit = true end
            end
            if not B.rowsLogged and idx <= 4 then
                local ks = {}
                for k2, v2 in pairs(r) do if type(v2) == "string" or type(v2) == "number" then ks[#ks + 1] = tostring(k2) .. "=" .. tostring(v2) end end
                Q.say("setup row " .. idx .. ": " .. table.concat(ks, " "))
            end
        end
        if hit and not B.styleRow then B.styleRow = { r = r, y = y, idx = idx } end
        y = y + (r._h or ZeD.T.px(30))
    end
    if B.styleRow then
        w.scroll = math.max(0, B.styleRow.y - ZeD.T.px(60))
        w.focusId = "orow:" .. B.styleRow.idx; w._cellRow = B.styleRow.r
    end
    C3.park()
end)
Q.step(40, function()
    local w = B.opts()
    if w and B.styleRow then Q.shot("lf_setup_style", { { "options", w } })
    else Q.notTaken("lf_setup_style", w and "no Style row found on ZeD setup" or "no ZeD setup window") end
end)
Q.step(10, function()
    local w = B.opts()
    if w then w._cellRow = nil; w.focusId = nil; w.scroll = 0; B.unpin(w); pcall(function() w:close() end) end
end)
Q.step(20, function() if B.menuUp() then B.toggleMenu() end end)

-- ===================================================================== the dashboard, in the story's pickup
-- (Nov 29 2026: the pairs above are by the store's east wall; the car's physics only wake with Jon near it, so first to
-- the pump, then the wait for the car)
Q.step(10, function() C3.go(Q, "pump", "SE") end)
-- (Nov 30 2026: the story's pickup has stood at the pump long enough to fall asleep, so ZEDQA_CAR_READY never saw its
-- physics awake: wake it once)
Q.step(30, function() pcall(function() if STORY and STORY.car then STORY.car:setPhysicsActive(true) end end) end)
Q.waitFor(10, 600, function() return STORY and STORY.car and ZEDQA_CAR_READY and ZEDQA_CAR_READY(STORY.car) end, function(ok)
    local v = STORY and STORY.car
    if not (ok and v and ZEDQA_CAR_ENTER) then B.carWhy = "the story's car is not ready (or no prelude)"; return end
    B.key = ZEDQA_CAR_PREP and ZEDQA_CAR_PREP(v)
    local okE, why = ZEDQA_CAR_ENTER(v, 0)
    if not okE then B.carWhy = why; return end
    B.inside = true
    pcall(function() v:setKeysInIgnition(true) end)
    B.tries, B.t = 0, 0
end)
Q.waitFor(10, 1500, function()
    if not B.inside then return true end
    local run = false
    pcall(function() run = STORY.car:isEngineRunning() end)
    if run then return true end
    B.t = B.t + 1
    local q = ISTimedActionQueue.getTimedActionQueue(B.p)
    if not (q and q.queue and #q.queue > 0) and B.t % 60 == 1 and B.tries < 5 then
        B.tries = B.tries + 1
        pcall(function() ISVehicleMenu.onStartEngine(B.p) end)
    end
    return false
end, function(ok)
    if not B.inside then return end
    local run = false
    pcall(function() run = STORY.car:isEngineRunning() end)
    Q.say("engine running " .. tostring(run) .. " after " .. tostring(B.tries) .. " tries")
end)
Q.step(60, function() C3.park() end)
Q.step(10, function()
    if not B.inside then Q.notTaken("lf_dash_full", B.carWhy or "not in the car"); Q.notTaken("lf_dash_lite", B.carWhy or "not in the car") end
end)
B.pair("dash", function() end, nil, true)
Q.step(10, function()
    if not B.inside then return end
    local v = STORY.car
    pcall(function() v:engineDoShuttingDown() end)
    pcall(function() v:setKeysInIgnition(false) end)
    pcall(function() v:exit(B.p); triggerEvent("OnExitVehicle", B.p) end)
    B.inside = false
    Q.say("out of the car: " .. tostring(B.p:getVehicle() == nil))
end)

-- ===================================================================== put back
Q.mark()
Q.step(20, function()
    Q.hold = nil
    pcall(function() local w = B.opts(); if w then B.unpin(w); if w:isVisible() then w:close() end end end)
    if B.menuUp() then B.toggleMenu() end
    if B.inside and STORY and STORY.car then pcall(function() STORY.car:exit(B.p); triggerEvent("OnExitVehicle", B.p) end) end
    if B.key then pcall(function() local c = B.key:getContainer(); if c then c:Remove(B.key) end end) end
    B.wear(nil)
    for _, it in ipairs(B.given) do
        pcall(function() if B.p:getPrimaryHandItem() == it then B.p:setPrimaryHandItem(nil) end end)
        pcall(function() local c = it:getContainer(); if c then c:Remove(it) end end)
    end
    pcall(function() B.p:setPrimaryHandItem(B.prim); B.p:setSecondaryHandItem(B.sec) end)
    for k, v in pairs(B.optWas) do B.setOpt(B.St[k], v) end
    pcall(function() ZeD.Safe.reread() end)
    C3.listView(false)
    C3.theme(B.look[1], B.look[2], B.look[3])
    pcall(function() STORY.tp(B.home.x, B.home.y, B.home.z) end)
end)
Q.step(20, function()
    C3.backWins(B.wins)
    Q.say("put back: Style " .. tostring(B.St.lookStyleOption and B.St.lookStyleOption:getValue()) .. ", watch, radio, car, pause screen, look, windows, place")
end)
Q.start()
