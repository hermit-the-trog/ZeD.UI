-- ZeDUI/tools/qa/zedqa_11_nearby.lua  (Dec 10 2026, QA; tag nl11): 1.1's check, ZeD alone (zedqa_11_run.ps1, "plain").
-- Run after zedqa_prelude.lua and rt_kit.lua. Pictures nl11_*.png. grep "ZEDQA nl11".
--   A. Nearby loot (Build's 5429d1f12):
--      1. ZeD setup (in game, the pause screen's Options): the "Nearby loot key" row comes right after "Nearby loot";
--         the key set to K and saved (what Apply writes: ModOptions.ini); the next run checks it is still K after
--         the game is started again (zedqa_11_mods.lua, step 0)
--      2. three crates beside the character; the Character window's menu (three lines) has Nearby loot with
--         Columns and One list, the check beside the one in use; One list picked: the World window shows the
--         round box and has it picked; Columns picked: the round box goes and a crate is picked again
--      3. K pressed (the game's key event): Nearby loot flips, with the halo note over the character, both ways
--      4. the pad: the window box's stop on the bar opens the menu; the D-pad walks to Nearby loot, Right opens it,
--         Down to the other choice, A picks it; then back the same way
--   C. with no other mod on: the Health tab's exercise list (ZeD's seven, nothing after), an item card opens, the
--      Equip and Foraging tabs open, no Lua error in the whole run
-- Everything is put back but the key (K): the runner puts ModOptions.ini back after the last run.
local Q = RT.make("nl11")
local S = { given = {}, crates = {} }
local MM = ZeD and ZeD.MainMenu
local SZ = (getCore():getScreenWidth() >= 3000) and "4k" or "deck"
local function errs() local n = nil; pcall(function() n = getLuaDebuggerErrorCount() end); return n end
local function shot(n) pcall(function() getCore():TakeFullScreenshot("nl11_" .. SZ .. "_" .. n .. ".png") end); Q.say("shot nl11_" .. SZ .. "_" .. n) end
local function menuUp() local up = false; pcall(function() up = MainScreen.instance ~= nil and MainScreen.instance:isVisible() end); return up end
local function toggleMenu() pcall(function() ToggleEscapeMenu(getCore():getKey(KeybindId.MAIN_MENU)) end) end
local function listOn() return ZeD.Settings.nearbyLootList() end
local function ww() return RT.ww() end
local NEAR = ZeD.tr("UI_ZeD_Settings_NearbyLoot")
local COLS, LIST = ZeD.tr("UI_ZeD_Settings_NearbyCols"), ZeD.tr("UI_ZeD_Settings_NearbyList")
-- the halo note: the game's HaloTextHelper.addText watched for the run
S.halo = {}
local haloWas = HaloTextHelper and HaloTextHelper.addText
if haloWas then
    HaloTextHelper.addText = function(pl, text, ...)
        S.halo[#S.halo + 1] = tostring(text)
        return haloWas(pl, text, ...)
    end
end
local function haloBack() if haloWas then HaloTextHelper.addText = haloWas end end

Q.step(10, function()
    S.err0 = errs()
    S.p = getPlayer()
    S.listWas = listOn()
    S.keyWas = ZeD.Settings.nearbyLootKeyOption and ZeD.Settings.nearbyLootKeyOption:getValue()
    Q.say("as found: Nearby loot " .. (S.listWas and "One list" or "Columns") .. ", key " .. tostring(S.keyWas) .. ", Lite " .. tostring(ZeD.Settings.lite and ZeD.Settings.lite()))
    Q.check(ZeD.Settings.setNearbyLoot ~= nil and ZeD.Settings.nearbyLootKeyOption ~= nil, "1.1: the Nearby loot switch and its key option are loaded")
    if S.listWas then ZeD.Settings.setNearbyLoot(false) end
    RT.pairOpen()
end)

-- ===================================================================== A1. ZeD setup: the key's row, K saved
Q.step(5, function()
    S.menuWas = menuUp()
    if not S.menuWas then toggleMenu() end
end)
Q.waitFor(10, 400, function() return menuUp() and MM.pauseOpts ~= nil end, function(ok)
    if ok then pcall(MM.openOptions) end
end)
Q.waitFor(5, 300, function() return MM.pauseOpts ~= nil and MM.pauseOpts:isVisible() end, function(ok)
    S.optsOk = Q.check(ok, "ZeD setup: Options opens from the pause menu")
    if not ok then return end
    local w = MM.pauseOpts
    S.pageWas = w.pageIdx
    for i, pg in ipairs(w:pages()) do if pg.setup then w.pageIdx = i end end
    pcall(function() w.find:setText("nearby") end)
end)
Q.step(20, function()
    if not S.optsOk then return end
    local w = MM.pauseOpts
    local keys = {}
    for _, sp in ipairs(w._specs or {}) do if sp.listRow and sp.rowRef then keys[#keys + 1] = tostring(sp.rowRef.labelKey) end end
    local iN, iK = nil, nil
    for i, k in ipairs(keys) do
        if k == "UI_ZeD_Settings_NearbyLoot" then iN = i end
        if k == "UI_ZeD_Settings_NearbyLootKey" then iK = i end
    end
    Q.check(iN ~= nil and iK == iN + 1, "ZeD setup: the Nearby loot key row comes right after Nearby loot", table.concat(keys, ", "))
    shot("setup_row")
end)
Q.step(5, function()
    local o = ZeD.Settings.nearbyLootKeyOption
    pcall(function() o:setValue(Keyboard.KEY_K) end)
    pcall(saveModOptions)
    local v = o and o:getValue()
    local f = getFileReader and getFileReader("ModOptions.ini", false)
    local line = nil
    if f then
        local l = f:readLine()
        while l do if l:find("nearbyLootKey", 1, true) then line = l end; l = f:readLine() end
        f:close()
    end
    Q.check(v == Keyboard.KEY_K, "ZeD setup: the Nearby loot key set to K", tostring(v) .. ", ModOptions.ini: " .. tostring(line))
end)
Q.step(20, function()
    if not S.optsOk then return end
    shot("setup_row_k")
    local w = MM.pauseOpts
    pcall(function() w.find:setText("") end)
    if S.pageWas then w.pageIdx = S.pageWas end
    pcall(function() w:back() end)
end)
Q.step(10, function() if not S.menuWas and menuUp() then toggleMenu() end end)
Q.waitFor(5, 300, function() return S.menuWas or not menuUp() end, function() RT.pairOpen() end)

-- ===================================================================== A2. three crates; the window menu's switch
Q.step(10, function()
    local x, y, z = math.floor(S.p:getX()), math.floor(S.p:getY()), math.floor(S.p:getZ())
    local stock = { { "Base.TinnedBeans", "Base.Crowbar" }, { "Base.Bandage", "Base.Rope", "Base.Saucepan" }, { "Base.Plank", "Base.WaterBottle" } }
    for _, d in ipairs({ { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 }, { 1, 1 }, { -1, -1 } }) do
        if #S.crates < 3 then
            local sq = getCell():getGridSquare(x + d[1], y + d[2], z)
            local free = sq ~= nil
            if sq then pcall(function() free = sq:isFree(false) end) end
            if free then
                pcall(function()
                    local o = IsoObject.new(getCell(), sq, "carpentry_01_16")
                    o:createContainersFromSpriteProperties()
                    sq:AddTileObject(o)
                    local c = o:getContainer()
                    c:setExplored(true)
                    for _, ft in ipairs(stock[#S.crates + 1]) do c:AddItem(ft) end
                    S.crates[#S.crates + 1] = { sq = sq, o = o }
                end)
            end
        end
    end
    Q.check(#S.crates == 3, "three crates stand beside the character", #S.crates .. " placed")
    local w = ww()
    if w then w._containerTimer = 30; w._containersDirty = true end
end)
Q.waitMs(1500)
local function menuRows()
    local m = ZeD.WindowMenu and ZeD.WindowMenu.current
    return m, (m and m._ctx and m._ctx.actions) or {}
end
local function nearItem()
    local _, acts = menuRows()
    for _, a in ipairs(acts) do if a.name == NEAR then return a end end
    return nil
end
Q.step(5, function()
    local w = ww()
    S.colsActive0 = w and w._activeContainer
    Q.say("columns: picked container " .. tostring(S.colsActive0) .. ", round box " .. tostring(w and w._containers and w._containers[0] ~= nil))
    pcall(function() RT.cw():openWindowMenu() end)
end)
Q.step(10, function()
    local a = nearItem()
    S.menuOk = Q.check(a ~= nil and a.children ~= nil and #a.children == 2, "the window menu has Nearby loot with two choices",
        a and (#(a.children or {}) .. " choices") or "no Nearby loot row")
    if not S.menuOk then return end
    local c1, c2 = a.children[1], a.children[2]
    Q.check(c1.name == COLS and c2.name == LIST, "Nearby loot's choices read Columns and One list", tostring(c1.name) .. " / " .. tostring(c2.name))
    Q.check(c1.checked() == true and c2.checked() == false, "the check is beside Columns, the one in use")
    -- shown open, as a pointer on the row opens it
    local m = ZeD.WindowMenu.current
    for i, r in ipairs(m._levels[1].rows or {}) do if r.def == a then m._levels[1].sel = i end end
    pcall(function() m:_openSub(1, true) end)
end)
Q.step(15, function()
    if not S.menuOk then return end
    shot("menu_columns")
    local a = nearItem()
    pcall(a.children[2].onFire)
    pcall(function() if ZeD.WindowMenu.current then ZeD.WindowMenu.current:close() end end)
end)
Q.waitFor(5, 300, function() local w = ww(); return w and w._containers and w._containers[0] ~= nil and w._activeContainer == 0 end, function(ok)
    local w = ww()
    Q.check(listOn(), "the menu's One list sets Nearby loot to One list")
    Q.check(ok, "One list: the World window shows the round box and has it picked", "picked " .. tostring(w and w._activeContainer))
end)
Q.step(30, function()
    shot("one_list")
    pcall(function() RT.cw():openWindowMenu() end)
end)
Q.step(10, function()
    local a = nearItem()
    if not a then Q.check(false, "the window menu has Nearby loot (second time)"); return end
    Q.check(a.children[2].checked() == true and a.children[1].checked() == false, "the check moved to One list")
    pcall(a.children[1].onFire)
    pcall(function() if ZeD.WindowMenu.current then ZeD.WindowMenu.current:close() end end)
end)
Q.waitFor(5, 300, function() local w = ww(); return w and w._containers and w._containers[0] == nil and w._activeContainer ~= 0 end, function(ok)
    local w = ww()
    Q.check(not listOn(), "the menu's Columns sets Nearby loot back to Columns")
    Q.check(ok, "Columns: the round box goes and a container is picked again", "picked " .. tostring(w and w._activeContainer))
end)
Q.step(30, function() shot("columns_back") end)

-- ===================================================================== A3. the key, with the halo note
Q.step(5, function()
    S.halo = {}
    triggerEvent("OnKeyPressed", Keyboard.KEY_K)
end)
Q.waitFor(5, 300, function() local w = ww(); return listOn() and w and w._activeContainer == 0 end, function(ok)
    Q.check(ok, "K: Nearby loot to One list, the round box picked")
    local want = NEAR .. ": " .. LIST
    local seen = false
    for _, t in ipairs(S.halo) do if t == want then seen = true end end
    Q.check(seen, "K: the halo note says it over the character", table.concat(S.halo, " | "))
end)
Q.step(20, function() shot("key_one_list") end)
Q.step(5, function()
    S.halo = {}
    triggerEvent("OnKeyPressed", Keyboard.KEY_K)
end)
Q.waitFor(5, 300, function() local w = ww(); return not listOn() and w and w._containers and w._containers[0] == nil end, function(ok)
    Q.check(ok, "K again: Nearby loot back to Columns, the round box gone")
    local want = NEAR .. ": " .. COLS
    local seen = false
    for _, t in ipairs(S.halo) do if t == want then seen = true end end
    Q.check(seen, "K again: the halo note says Columns", table.concat(S.halo, " | "))
end)
Q.step(20, function() shot("key_columns") end)

-- ===================================================================== A4. the pad
local function padSel()
    local m = ZeD.WindowMenu and ZeD.WindowMenu.current
    local lv = m and m._levels and m._levels[#m._levels]
    local r = lv and lv.sel and lv.rows[lv.sel]
    return m, r and r.def
end
local function padWalkTo(name)
    Q.waitFor(2, 60, function()
        local m, d = padSel()
        if not m then return true end
        if d and d.name == name then return true end
        m:onJoypadDirDown()
        return false
    end, function() end)
end
Q.step(5, function()
    local H = ZeD.Halves
    local stop = nil
    for _, e in ipairs((H and H.padElements and H.padElements(RT.cw())) or {}) do if e.id == "windowbox" then stop = e end end
    S.padOk = Q.check(stop ~= nil and stop.onActivate ~= nil, "pad: the window box is a stop on the window's bar")
    if stop then pcall(stop.onActivate, RT.cw(), stop) end
end)
Q.waitFor(3, 60, function() return ZeD.WindowMenu.current ~= nil and ZeD.WindowMenu.current._ctx and ZeD.WindowMenu.current._ctx.open end, function(ok)
    Q.check(ok, "pad: A on the window box opens the menu")
end)
padWalkTo(NEAR)
Q.step(3, function()
    local m, d = padSel()
    Q.check(d ~= nil and d.name == NEAR, "pad: Down reaches Nearby loot", d and d.name)
    if m then m:onJoypadDirRight() end
end)
padWalkTo(LIST)
Q.step(10, function()
    local m, d = padSel()
    Q.check(d ~= nil and d.name == LIST, "pad: Right opens it, Down reaches One list", d and d.name)
    shot("pad_menu")
    if m then m:onJoypadDown(Joypad.AButton) end
end)
Q.waitFor(5, 300, function() local w = ww(); return listOn() and w and w._activeContainer == 0 end, function(ok)
    Q.check(ok, "pad: A on One list sets it, the round box picked")
    local m = ZeD.WindowMenu.current
    if m and m._ctx and m._ctx.open then m:close() end
    local H = ZeD.Halves
    for _, e in ipairs((H and H.padElements and H.padElements(RT.cw())) or {}) do if e.id == "windowbox" then pcall(e.onActivate, RT.cw(), e) end end
end)
padWalkTo(NEAR)
Q.step(3, function() local m = padSel(); if m then m:onJoypadDirRight() end end)
padWalkTo(COLS)
Q.step(3, function()
    local m, d = padSel()
    Q.check(d ~= nil and d.name == COLS, "pad: back in, Down reaches Columns", d and d.name)
    if m then m:onJoypadDown(Joypad.AButton) end
end)
Q.waitFor(5, 300, function() local w = ww(); return not listOn() and w and w._containers and w._containers[0] == nil end, function(ok)
    Q.check(ok, "pad: A on Columns sets it back")
    local m = ZeD.WindowMenu.current
    if m and m._ctx and m._ctx.open then m:close() end
end)

-- ===================================================================== C. ZeD alone: exercises, a card, Equip, Foraging
Q.step(5, function() RT.charTab("health") end)
Q.step(30, function()
    local w, HT = RT.cw(), ZeD.HealthTab
    S.exN = HT and HT._coreExercises
    pcall(HT.openMenu, w)
end)
Q.step(20, function()
    local w = RT.cw()
    local zones = w._healthMenuZones or {}
    local ids = {}
    for _, z in ipairs(zones) do ids[#ids + 1] = tostring(z.id) end
    Q.check(#zones > 0 and #zones == (S.exN or -1), "ZeD alone: the exercise list is ZeD's seven, nothing after", #zones .. " rows: " .. table.concat(ids, ", "))
    shot("plain_exercises")
    pcall(ZeD.HealthTab.closeMenu, w)
end)
Q.step(5, function()
    S.food = RT.give("Base.TinnedBeans")
    local win = RT.cw()
    RT.charTab("loot")
end)
Q.step(20, function()
    local win = RT.cw()
    local cnt = win and win._mainContent
    if not (cnt and win._updateDrawer and S.food) then Q.check(false, "ZeD alone: the card's list is there"); return end
    local sel = cnt._selectedItems or {}
    for k in pairs(sel) do sel[k] = nil end
    sel[S.food] = true
    cnt._selectedItems = sel
    cnt._lastClickedItem = S.food
    win._updateDrawer(cnt)
end)
Q.step(30, function()
    local w = RT.cw()
    local c = w and w._itemCard
    Q.check(w._drawerItem == S.food and c ~= nil, "ZeD alone: a food's item card opens", tostring(S.food and S.food:getDisplayName()))
    local panel = ZeD.ItemFactsPanel.factsFor(S.food, 0)
    local labels = {}
    for _, g in ipairs((panel and panel.groups) or {}) do for _, r in ipairs(g.rows or {}) do labels[#labels + 1] = tostring(r.label) end end
    Q.say("NOTE the card's facts: " .. table.concat(labels, ", "))
    shot("plain_card")
end)
Q.step(5, function() RT.charTab("equip") end)
Q.step(40, function()
    local w = RT.cw()
    Q.check(w._activeTab == "equip", "ZeD alone: the Equip tab opens", tostring(w._activeTab))
    shot("plain_equip")
    RT.worldTab("forage")
end)
Q.step(40, function()
    local w = ww()
    Q.check(w and w._activeTab == "forage", "ZeD alone: the Foraging tab opens", tostring(w and w._activeTab))
    Q.check(#(w._forageSwitchZones or {}) == 0, "ZeD alone: the Foraging tab has no Highlights rows", #(w._forageSwitchZones or {}) .. " rows")
    shot("plain_forage")
end)

-- ===================================================================== put back (the key stays K for the next run)
Q.mark()
Q.step(5, function()
    haloBack()
    pcall(function() local m = ZeD.WindowMenu.current; if m and m._ctx and m._ctx.open then m:close() end end)
    if S.listWas ~= listOn() then ZeD.Settings.setNearbyLoot(S.listWas) end
    for _, c in ipairs(S.crates) do pcall(function() c.sq:transmitRemoveItemFromSquare(c.o) end) end
    RT.charTab("loot")
    RT.worldTab("loot")
    local e1 = errs()
    Q.check(S.err0 ~= nil and e1 == S.err0, "no Lua error in the whole run", tostring(S.err0) .. " -> " .. tostring(e1))
end)
Q.start()
