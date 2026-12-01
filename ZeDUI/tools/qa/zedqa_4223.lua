-- ZeDUI/tools/qa/zedqa_4223.lua  (Nov 30 2026, QA; tag q4223): ZeD on the 42.23 Pre-Release (Build, 71cc0d361).
-- Run after zedqa_prelude.lua and rt_kit.lua (zedqa_4223.txt). In game, on the QA save:
--   1. the game: ZeD.Compat says 42.23, the Video Effects option is gone and videoEffectsOn says yes; which file
--      calls the game still has (getModFileWriter gone; getModFileReader, getFileWriter/Reader, getModStorage there)
--   2. saving: ZeD's setup file written and read back (getFileWriter / getFileReader), ModOptions.ini saved
--   3. the Radio tab: a walkie-talkie on the belt, hands empty, is listed and its power works from there
--   4. nutrition: an apple's card shows nutrition with Cooking 10, and with the Nutritionist recipe known; the
--      "Eating Well" magazine (Base.NutritionistMag) is in the game
--   5. Chamber round: an empty gun with its rounds in the bag offers it in ZeD's right-click menu and in the game's
--      gun radial, and the action chambers a round
--   6. Unplug: a fridge on a running generator offers Unplug in ZeD's menu; it unplugs and plugs back in
--   7. the survival guide opens on a topic with a clip (the video path that asked the removed option)
-- Pictures (Zomboid/Screenshots): q4223_radio_belt, q4223_food_cook10, q4223_food_recipe, q4223_chamber_menu,
-- q4223_chamber_radial, q4223_unplug_menu, q4223_unplugged_loot, q4223_guide_clip.
-- Puts back: the cooking level, the recipe (only when it was not known), the hands, the belt, the things given, the
-- fridge and generator placed, the windows as found. The setup file it writes (Lua/ZeD_qa4223_setup.txt) is removed
-- by the run script. grep "ZEDQA q4223".
if not RT then
    print("ZEDQA q4223 FAIL the kit (rt_kit.lua) is not loaded")
    print("ZEDQA q4223 VERDICT FAIL 1")
    print("ZEDQA q4223 DONE")
    return
end
local Q = RT.make("q4223")
Q.maxMs = 780000
local S = { p = RT.p, pn = RT.pn, placed = {} }
local H = {}
local function say(s) print("ZEDQA q4223 " .. tostring(s)) end
function H.shot(name) local ok = pcall(function() getCore():TakeFullScreenshot(name .. ".png") end); say((ok and "shot " or "ERR shot ") .. name) end
function H.sq(dx, dy) return getCell():getGridSquare(math.floor(S.p:getX()) + dx, math.floor(S.p:getY()) + dy, math.floor(S.p:getZ())) end
function H.freeSq(used)
    for _, o in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 1, 1 }, { -1, -1 }, { 1, -1 }, { -1, 1 }, { 2, 0 }, { -2, 0 }, { 0, 2 }, { 0, -2 } }) do
        local sq = H.sq(o[1], o[2])
        local free = false
        if sq and sq ~= used then pcall(function() free = sq:isFree(false) and not sq:HasTree() and sq:getVehicleContainer() == nil end) end
        if free then return sq end
    end
    return nil
end
function H.removeObj(obj)
    if not obj then return end
    local sq = nil
    pcall(function() sq = obj:getSquare() end)
    if sq then
        pcall(function() sq:transmitRemoveItemFromSquare(obj) end)
        pcall(function() if obj:getObjectIndex() >= 0 then sq:RemoveTileObject(obj) end end)
    end
    if instanceof(obj, "IsoGenerator") then pcall(function() obj:remove() end) end
end
function H.menu() local m = nil; pcall(function() local v = getPlayerContextMenu(S.pn); m = v and v._zedMenu end); return m end
function H.closeMenu()
    local m = H.menu()
    if m then pcall(function() m:close() end) end
    pcall(function() local v = getPlayerContextMenu(S.pn); if v and v:isVisible() then v:closeAll() end end)
end
-- a def named name in ZeD's menu, top or one submenu down
function H.find(defs, name)
    for _, d in ipairs(defs or {}) do
        if type(d) == "table" and d.name == name then return d end
        for _, k in ipairs((type(d) == "table" and d.children) or {}) do if type(k) == "table" and k.name == name then return k end end
    end
    return nil
end
function H.names(defs) local t = {}; for _, d in ipairs(defs or {}) do t[#t + 1] = tostring(type(d) == "table" and d.name) end; return table.concat(t, ", ") end
function H.cc() local w = RT.cw(); return w and w._mainContent end
-- the card for one thing in the Character window's list (its selection, as a click makes it)
function H.cardFor(item)
    local w, c = RT.cw(), H.cc()
    if not (w and c and w._updateDrawer) then return false end
    c._selectedItems = {}
    c._lastClickedItem = nil
    pcall(w._updateDrawer, c)
    if item then
        c._selectedItems = { [item] = true }
        c._lastClickedItem = item
        pcall(w._updateDrawer, c)
    end
    return true
end
function H.cardOn(item) local w = RT.cw(); local k = w and w._itemCard; return item ~= nil and w ~= nil and w._drawerItem == item and k ~= nil and k.item == item end
-- the guide shut: the book (ZeD.GuideBook.close), or the window version's own close
function H.guideShut()
    local B = ZeD.GuideBook
    if B and B.isOpen and B.close and B.isOpen(S.pn) then pcall(B.close, S.pn) end
    local w = RT.find(function(t) return t.Type == "ZeD_GuideWindow" end)
    if w and w.close then pcall(function() w:close() end) end
end
function H.queue() local q = nil; pcall(function() q = ISTimedActionQueue.getTimedActionQueue(S.p) end); return (q and q.queue) or {} end
function H.cur() return H.queue()[1] end
function H.curType() local a = H.cur(); return a and a.Type end
-- the World window's container names (its Loot list), joined
function H.wnames() local w = RT.ww(); local t = {}; for _, c in ipairs((w and w._containers) or {}) do t[#t + 1] = tostring(c.name) end; return table.concat(t, " | ") end
function H.hold(it)
    pcall(function() S.p:setPrimaryHandItem(nil); S.p:setSecondaryHandItem(nil) end)
    if it then pcall(function() S.p:setPrimaryHandItem(it) end) end
end

-- ===================================================================== 0. setup, 1. the game
Q.step(5, function()
    S.prim, S.sec = S.p:getPrimaryHandItem(), S.p:getSecondaryHandItem()
    S.winsWere = RT.isOpen()
    S.cook0 = S.p:getPerkLevel(Perks.Cooking)
    S.knew = false
    pcall(function() S.knew = S.p:isRecipeActuallyKnown("Nutritionist") == true end)
    local ver = "?"
    local core0 = getCore()
    if core0.getVersion then pcall(function() ver = tostring(core0:getVersion()) end) end
    say("game " .. ver .. ", cooking " .. tostring(S.cook0) .. ", knows Nutritionist " .. tostring(S.knew))
    local C = ZeD.Compat
    Q.check(C ~= nil and C.atLeast and C.atLeast(42, 23), "the game: ZeD.Compat says 42.23 or later")
    Q.check(C ~= nil and C.beltRadios and C.beltRadios() == true, "the game: ZeD.Compat.beltRadios says yes")
    local core = getCore()
    Q.check(core.getOptionDoVideoEffects == nil, "the game: the Video Effects option is gone (Core.getOptionDoVideoEffects)")
    Q.check(C ~= nil and C.videoEffectsOn and C.videoEffectsOn() == true, "the game: ZeD.Compat.videoEffectsOn says yes with the option gone")
    Q.check(getModFileWriter == nil, "the game: getModFileWriter is gone (the known break: file picks cannot save)")
    Q.check(getModFileReader ~= nil, "the game: getModFileReader is still there (the Files tab, mod settings, step aside read with it)")
    Q.check(getFileWriter ~= nil and getFileReader ~= nil, "the game: getFileWriter and getFileReader are still there")
    say("getModStorage " .. tostring(getModStorage ~= nil))
    -- the guide's start-up box (Build 037e9183b): set the other way through ZeD.Compat.saveOptions, which on 42.23
    -- keeps it on Core for the quit to write. The run script reads options.ini after the quit and puts it back.
    local sg0 = core:getOptionShowSurvivalGuide() == true
    local okSO, how = false, "ZeD.Compat.saveOptions"
    if C and C.setShowSurvivalGuide then   -- (2d4d0f93d: the box ZeD's guide draws, through the game's own handler)
        how = "ZeD.Compat.setShowSurvivalGuide"
        okSO = pcall(C.setShowSurvivalGuide, not sg0)
    else
        core:setOptionShowSurvivalGuide(not sg0)
        okSO = C ~= nil and C.saveOptions ~= nil and pcall(C.saveOptions)
    end
    Q.check(okSO and core:getOptionShowSurvivalGuide() == (not sg0), "options: the guide's start-up box set to " .. tostring(not sg0) .. " through " .. how)
    say("STARTUPBOX " .. tostring(not sg0) .. " (was " .. tostring(sg0) .. ")")
    Q.check(ZeD.ModPicks == nil or ZeD.ModPicks.canWrite == nil or ZeD.ModPicks.canWrite() == false,
        "file picks: ZeD.ModPicks.canWrite says no on 42.23", tostring(ZeD.ModPicks and ZeD.ModPicks.canWrite))
end)

-- ===================================================================== 2. saving
Q.step(5, function()
    local f = "ZeD_qa4223_setup.txt"
    local wrote = ZeD.Settings and ZeD.Settings.saveSetup and ZeD.Settings.saveSetup(f)
    Q.check(wrote == true, "saving: ZeD's setup file written (getFileWriter)", f)
    local first, n = nil, 0
    local ok, r = pcall(function() return getFileReader(f, false) end)
    if ok and r then
        pcall(function()
            local l = r:readLine()
            first = l
            while l do n = n + 1; l = r:readLine() end
        end)
        pcall(function() r:close() end)
    end
    Q.check(first ~= nil and first:sub(1, 13) == "ZeD-GUI setup" and n > 20, "saving: read back (getFileReader)",
        tostring(first) .. ", " .. n .. " lines")
    say("FILE Lua/" .. f)
    local okS = pcall(function() ZeD.Settings.saveNow() end)
    Q.check(okS, "saving: ModOptions.ini saved (ZeD.Settings.saveNow)")
end)

-- ===================================================================== 3. a walkie-talkie on the belt
Q.step(5, function()
    H.hold(nil)
    S.walkie = RT.give("Base.WalkieTalkie2")
    local d = nil
    pcall(function() d = S.walkie:getDeviceData() end)
    if d then
        pcall(function() if d:getIsBatteryPowered() then d:setHasBattery(true); d:setPower(0.6) end end)
        pcall(function() d:setIsTurnedOn(false) end)
        pcall(function() d:setMicIsMuted(true) end)
    end
    S.wd = d
    local hb = getPlayerHotbar(S.pn)
    S.hb = hb
    local at = S.walkie and S.walkie:getAttachmentType()
    if hb and at then
        pcall(function() hb:refresh() end)
        for i, slot in pairs(hb.availableSlot or {}) do
            local model = slot.def and slot.def.attachments and slot.def.attachments[at]
            if model and not S.slot and not (hb.attachedItems and hb.attachedItems[i]) then
                pcall(function() hb:attachItem(S.walkie, model, i, slot.def, false) end)
                S.slot = i
                S.slotName = slot.def.type
            end
        end
    end
    local on = false
    pcall(function() on = hb:isInHotbar(S.walkie) end)
    Q.check(S.walkie ~= nil and on and S.p:getPrimaryHandItem() == nil and S.p:getSecondaryHandItem() == nil,
        "radio: a walkie-talkie on the belt, hands empty", "attachment " .. tostring(at) .. ", slot " .. tostring(S.slotName))
end)
Q.step(5, function()
    local list = ZeD.RadioTab.buildEquippedRadios(S.p) or {}
    local e = nil
    for _, x in ipairs(list) do if x.radioInstance == S.walkie then e = x end end
    S.wtag = e and e.locationTag
    Q.check(e ~= nil and type(S.wtag) == "string" and S.wtag:sub(1, 5) == "Belt:", "radio: the Radio tab lists it from the belt",
        "tag " .. tostring(S.wtag) .. ", named " .. tostring(S.wtag and ZeD.RadioTab.locationName(S.wtag)))
    RT.pairOpen()
    -- (Build, Nov 30 2026: a card or another drawer view left open by a step before keeps the Radio tab's face from
    -- drawing; the list's selection is cleared first, so the tab opens as a player's click on it does)
    H.cardFor(nil)
    RT.charTab("radio")
end)
Q.waitFor(5, 300, function()
    local w = RT.cw()
    -- (Nov 30 2026: the strip adds its Radio tab on the window's half-second rebuild, so the first press can come
    -- before the tab is there and the window stays on Loot; pressed again, as a player would once it shows. The
    -- presses are counted in the result line.)
    if w and w._activeTab ~= "radio" then S.radioPress = (S.radioPress or 1) + 1; RT.charTab("radio") end
    local i = w and w._radios and ZeD.RadioTab.indexOf(w._radios, S.walkie)
    if i and w._radioIdx ~= i then ZeD.RadioTab.selectRadio(w, i) end
    local t = w and w._radioTw
    return S.walkie == nil or (t ~= nil and t.dev == S.walkie)
end, function(ok)
    local w = RT.cw()
    local t = w and w._radioTw
    -- (on a miss, what the window had: its tab, its radio list, the pick and the face it drew; Build asked for it)
    local why = tostring(t and t.pid)
    if not ok then
        local idx = w and w._radios and ZeD.RadioTab.indexOf(w._radios, S.walkie)
        local tab = nil
        pcall(function() tab = tostring(w._activeTab) .. "/" .. tostring(w._drawerMode) end)
        why = "face " .. tostring(t and t.pid) .. " on " .. tostring(t and t.dev) .. "; tab " .. tostring(tab)
            .. "; radios " .. tostring(w and w._radios and #w._radios) .. ", the walkie at " .. tostring(idx)
            .. ", picked " .. tostring(w and w._radioIdx) .. "; window open " .. tostring(RT.isOpen())
    end
    Q.check(ok and S.walkie ~= nil, "radio: its face draws in the Character window's Radio tab", why .. "; Radio tab pressed " .. tostring(S.radioPress or 1) .. " time(s)")
    S.wface = ok and t
    local h = nil
    for _, x in ipairs((t and t.hits) or {}) do if x.id == "vol" or x.id == "power" then h = h or x end end
    if h then ZeD.RadioTab.onClick(w, h.x + h.w - 3, h.y + math.floor(h.h / 2)) end
    S.wpow = h and h.id
end)
Q.step(15, function()
    local on = false
    pcall(function() on = S.wd:getIsTurnedOn() end)
    Q.check(on, "radio: its " .. tostring(S.wpow) .. " control turns it on from the belt (the game's device data)")
    H.shot("q4223_radio_belt")
end)
Q.step(5, function()
    pcall(function() S.wd:setIsTurnedOn(false) end)
    if S.hb and S.walkie then pcall(function() S.hb:removeItem(S.walkie, false) end) end
end)

-- ===================================================================== 4. nutrition
Q.step(5, function()
    RT.worldTab("loot")
    S.apple = RT.give("Base.Apple")
    S.nut0 = ZeD.seesNutrition(S.apple, S.p) == true
    say("nutrition before: " .. tostring(S.nut0))
    local mag = nil
    pcall(function() mag = getScriptManager():FindItem("Base.NutritionistMag") end)
    Q.check(mag ~= nil, "nutrition: the Eating Well magazine is in the game (Base.NutritionistMag)", tostring(mag and mag:getDisplayName()))
    pcall(function() S.p:setPerkLevelDebug(Perks.Cooking, 10) end)
end)
Q.step(5, function()
    Q.check(S.p:getPerkLevel(Perks.Cooking) == 10 and ZeD.seesNutrition(S.apple, S.p) == true, "nutrition: shown with Cooking 10")
    H.cardFor(S.apple)
end)
Q.waitFor(5, 120, function() return H.cardOn(S.apple) end, function(ok)
    Q.check(ok, "nutrition: the apple's card is up")
    H.shot("q4223_food_cook10")
    pcall(function() S.p:setPerkLevelDebug(Perks.Cooking, S.cook0) end)
    H.cardFor(nil)
end)
Q.step(5, function()
    Q.check(S.p:getPerkLevel(Perks.Cooking) == S.cook0 and (ZeD.seesNutrition(S.apple, S.p) == true) == S.nut0,
        "nutrition: back to before with the cooking level put back", "cooking " .. tostring(S.p:getPerkLevel(Perks.Cooking)))
    if not S.knew then pcall(function() S.p:learnRecipe("Nutritionist") end) end
end)
Q.step(5, function()
    local knows = false
    pcall(function() knows = S.p:isRecipeActuallyKnown("Nutritionist") == true end)
    Q.check(knows and ZeD.seesNutrition(S.apple, S.p) == true, "nutrition: shown with the Nutritionist recipe known")
    H.cardFor(S.apple)
end)
Q.waitFor(5, 120, function() return H.cardOn(S.apple) end, function(ok)
    H.shot("q4223_food_recipe")
    if not S.knew then pcall(function() S.p:getKnownRecipes():remove("Nutritionist") end) end
    H.cardFor(nil)
end)
Q.step(5, function()
    local knows = false
    pcall(function() knows = S.p:isRecipeActuallyKnown("Nutritionist") == true end)
    Q.check(knows == S.knew, "nutrition: the recipe put back as found", tostring(knows))
end)

-- ===================================================================== 5. Chamber round
Q.step(5, function()
    for _, ft in ipairs({ "Base.Pistol", "Base.Pistol2", "Base.Revolver", "Base.HuntingRifle", "Base.Shotgun", "Base.AssaultRifle" }) do
        if not S.gun then
            local g = RT.give(ft)
            if g then
                pcall(function() g:setCurrentAmmoCount(0) end)
                pcall(function() g:setRoundChambered(false) end)
                pcall(function() g:setContainsClip(false) end)
                pcall(function() g:setJammed(false) end)
                local key = nil
                pcall(function() key = g:getAmmoType():getItemKey() end)
                if key then for _ = 1, 5 do RT.give(key) end end
                local can = false
                if g.canChamberRound then pcall(function() can = g:canChamberRound() == true end) end
                say(ft .. ": can chamber a round " .. tostring(can) .. ", ammo " .. tostring(key))
                if can then S.gun, S.ammo = g, key end
            end
        end
    end
    Q.check(S.gun ~= nil, "chamber: an empty gun with its rounds in the bag can chamber a round", tostring(S.gun and S.gun:getFullType()))
    if S.gun then
        H.hold(S.gun)
        local name = S.ammo
        pcall(function() name = getScriptManager():FindItem(S.ammo):getDisplayName() end)
        S.chText = getText("IGUI_FirearmRadial_ChamberRound", name)
        RT.charTab("inventory")
    end
end)
-- the game's own item menu on the gun (what a right-click on its row opens), with ZeD's menu drawn over it
Q.step(10, function()
    if not S.gun then return end
    H.closeMenu()
    local ok, err = pcall(function() ISInventoryPaneContextMenu.createMenu(S.pn, true, { S.gun }, 600, 400) end)
    Q.check(ok, "chamber: the game's item menu opens on the gun", err)
end)
Q.waitFor(3, 120, function() return not S.gun or H.menu() ~= nil end, function(ok)
    if not S.gun then return end
    local m = H.menu()
    local d = m and m._ctx and H.find(m._ctx.actions, S.chText)
    Q.check(d ~= nil, "chamber: ZeD's right-click menu on the gun offers " .. tostring(S.chText), m and H.names(m._ctx.actions))
    Q.check(d ~= nil and (d.pxIcon ~= nil or d.iconTexture ~= nil), "chamber: its row has an icon (ContextIcons)", tostring(d and (d.pxIcon or d.iconTexture)))
    H.shot("q4223_chamber_menu")
    H.closeMenu()
end)
Q.step(5, function()
    if not S.gun then return end
    local frm = ISFirearmRadialMenu:new(S.p)
    pcall(function() frm:fillMenu() end)
    local menu = getPlayerRadialMenu(S.pn)
    local found = false
    for _, sl in ipairs((menu and menu.slices) or {}) do
        local t = tostring(sl.text or "")
        if t:sub(1, #S.chText) == S.chText then found = true end
    end
    Q.check(found, "chamber: the game's gun radial offers " .. S.chText)
    pcall(function() frm:display() end)
    S.frm = frm
end)
Q.step(20, function()
    if not S.gun then return end
    H.shot("q4223_chamber_radial")
    pcall(function() local menu = getPlayerRadialMenu(S.pn); menu:removeFromUIManager() end)
    ISInventoryPaneContextMenu.onChamberRound(S.p, S.gun)
end)
Q.waitFor(1, 600, function() return not S.gun or H.curType() == "ISChamberRound" or S.gun:isRoundChambered() end, function(ok)
    if not S.gun then return end
    local a = H.cur()
    local lab = a and ZeD.ActionBar and ZeD.ActionBar.label(a)
    Q.check(a ~= nil and a.Type == "ISChamberRound" and lab == "CHAMBERING", "chamber: the action bar says CHAMBERING", tostring(a and a.Type) .. ": " .. tostring(lab))
end)
Q.waitFor(5, 900, function()
    if not S.gun then return true end
    local ch = false
    pcall(function() ch = S.gun:isRoundChambered() end)
    return ch
end, function(ok)
    if not S.gun then return end
    Q.check(ok, "chamber: Chamber round puts a round in the chamber (ISChamberRound)")
    H.hold(nil)
end)

-- ===================================================================== 6. Unplug on a fridge powered by a generator
Q.step(5, function()
    local sq = H.freeSq(nil)
    if sq then
        for _, name in ipairs({ "appliances_refrigeration_01_0", "appliances_refrigeration_01_4" }) do
            if not S.fridge and getSprite(name) then
                local o = IsoObject.new(sq, name, nil, false)
                sq:AddTileObject(o)
                pcall(function() o:createContainersFromSpriteProperties() end)
                if o:getContainer() then S.fridge = o else pcall(function() sq:transmitRemoveItemFromSquare(o) end) end
            end
        end
    end
    if S.fridge then S.placed[#S.placed + 1] = S.fridge end
    local gsq = H.freeSq(sq)
    if gsq then
        pcall(function()
            S.gen = IsoGenerator.new(instanceItem("Base.Generator"), getCell(), gsq)
            S.gen:setConnected(true); S.gen:setFuel(60); S.gen:setCondition(90); S.gen:setActivated(true)
        end)
        if S.gen then S.placed[#S.placed + 1] = S.gen end
    end
    Q.check(S.fridge ~= nil and S.gen ~= nil, "unplug: a fridge and a running generator beside the character")
end)
Q.waitFor(5, 600, function()
    if not S.fridge then return true end
    local pw = false
    pcall(function() pw = S.fridge:getContainer():isPowered() end)
    return pw
end, function(ok)
    if not S.fridge then return end
    local can = nil
    if S.fridge.canUnplug then pcall(function() can = S.fridge:canUnplug() end) end
    Q.check(ok and can == true, "unplug: the fridge has power and the game says it can be unplugged", "powered " .. tostring(ok) .. ", canUnplug " .. tostring(can))
    local sx, sy = 0, 0
    pcall(function()
        sx = isoToScreenX(S.pn, S.fridge:getX() + 0.5, S.fridge:getY() + 0.5, S.fridge:getZ())
        sy = isoToScreenY(S.pn, S.fridge:getX() + 0.5, S.fridge:getY() + 0.5, S.fridge:getZ())
    end)
    -- (Build 1ad198f9b) an item dropped on the fridge's square: the menu's heading names it or the fridge, never the
    -- placeholder "WorldInventoryItem"
    pcall(function()
        local it = instanceItem("Base.Apple")
        S.dropped = S.fridge:getSquare():AddWorldInventoryItem(it, 0.3, 0.3, 0)   -- (the item; its world object is getWorldItem)
    end)
    local objs = {}
    pcall(function() local os = S.fridge:getSquare():getObjects(); for i = 0, os:size() - 1 do objs[#objs + 1] = os:get(i) end end)
    pcall(function() local wo = S.fridge:getSquare():getWorldObjects(); for i = 0, wo:size() - 1 do objs[#objs + 1] = wo:get(i) end end)
    S.unText = getText("ContextMenu_Unplug")
    pcall(function() ISWorldObjectContextMenu.createMenu(S.pn, objs, sx, sy) end)
end)
Q.waitFor(3, 120, function() return not S.fridge or H.menu() ~= nil end, function(ok)
    if not S.fridge then return end
    local m = H.menu()
    local d = m and m._ctx and H.find(m._ctx.actions, S.unText)
    Q.check(d ~= nil, "unplug: ZeD's right-click menu on the fridge offers " .. tostring(S.unText), m and H.names(m._ctx.actions))
    Q.check(d ~= nil and (d.pxIcon ~= nil or d.iconTexture ~= nil), "unplug: its row has an icon (ContextIcons)", tostring(d and (d.pxIcon or d.iconTexture)))
    local head = nil
    pcall(function() head = ZeD.ContextMenu.Registry.getTargetDisplay(m._ctx.target) end)
    Q.check(type(head) == "string" and head ~= "" and head ~= "WorldInventoryItem",
        "unplug: the menu's heading names the dropped item or the fridge, not the placeholder WorldInventoryItem", tostring(head))
    H.shot("q4223_unplug_menu")
    H.closeMenu()
    pcall(function() ISWorldObjectContextMenu.onPlugUnplug(nil, S.fridge, S.pn) end)
end)
Q.waitFor(1, 600, function()
    if not S.fridge then return true end
    local u = false
    pcall(function() u = S.fridge:isUnplugged() end)
    return H.curType() == "ISPlugUnplugAction" or u
end, function(ok)
    if not S.fridge then return end
    local a = H.cur()
    local lab = a and ZeD.ActionBar and ZeD.ActionBar.label(a)
    Q.check(a ~= nil and a.Type == "ISPlugUnplugAction" and lab == "SWITCHING", "unplug: the action bar says SWITCHING", tostring(a and a.Type) .. ": " .. tostring(lab))
end)
Q.waitFor(5, 900, function()
    if not S.fridge then return true end
    local u = false
    pcall(function() u = S.fridge:isUnplugged() end)
    return u
end, function(ok)
    if not S.fridge then return end
    Q.check(ok, "unplug: Unplug unplugs it (ISPlugUnplugAction)")
    RT.pairOpen()
    RT.worldTab("loot")
end)
Q.step(30, function()
    if not S.fridge then return end
    S.unW = getTextOrNull("ContextMenu_Unplugged") or "(Unplugged)"
    local names = H.wnames()
    Q.check(names:find(S.unW, 1, true) ~= nil, "unplug: the World window's Loot list names it " .. S.unW, names)
    H.shot("q4223_unplugged_loot")
    pcall(function() ISWorldObjectContextMenu.onPlugUnplug(nil, S.fridge, S.pn) end)
end)
Q.waitFor(5, 900, function()
    if not S.fridge then return true end
    local u = true
    pcall(function() u = S.fridge:isUnplugged() end)
    return not u
end, function(ok)
    if not S.fridge then return end
    Q.check(ok, "unplug: Plug In plugs it back in")
end)
Q.step(30, function()
    if not S.fridge then return end
    local names = H.wnames()
    Q.check(names:find(S.unW or "(Unplugged)", 1, true) == nil, "unplug: plugged in, the Loot list's name has no " .. tostring(S.unW), names)
end)

-- ===================================================================== 6b. a car part fixed from the Mechanics route walks there first
-- (MechanicsTab.lua's fix verb calls ISInventoryPaneContextMenu.onFix with the part; 42.23's onFix paths to the part's
-- area before ISFixVehiclePartAction)
Q.step(5, function()
    if not (ZEDQA_CAR_WAIT and ZEDQA_CAR_PREP and ZEDQA_CAR_AWAY) then Q.skip("fix: walks to the part", "the prelude's car helpers are not loaded"); return end
    S.carAsked = true
    ZEDQA_CAR_WAIT("Base.CarLightsPolice", "q4223", function(v) S.car = v; S.carKey = ZEDQA_CAR_PREP(v) end, function(why) S.carWhy = tostring(why) end)
end)
Q.waitFor(5, 2400, function() return not S.carAsked or S.car ~= nil or S.carWhy ~= nil end, function(ok)
    if not S.carAsked then return end
    if not S.car then Q.check(false, "fix: a car beside the character", tostring(S.carWhy)); return end
    S.skillsWas = {}
    local v = S.car
    for i = 0, v:getPartCount() - 1 do
        local part = v:getPartByIndex(i)
        local item = part and part:getInventoryItem()
        local fixes = item and FixingManager.getFixes(item)
        if not S.fix and fixes and fixes:size() > 0 then
            for fi = 0, fixes:size() - 1 do
                local fixing = fixes:get(fi)
                for xi = 0, fixing:getFixers():size() - 1 do
                    if not S.fix then
                        local fixer = fixing:getFixers():get(xi)
                        local mod = fixing:getModule():getName()
                        for _ = 1, fixer:getNumberOfUse() do RT.give(mod .. "." .. fixer:getFixerName()) end
                        local g = fixing:getGlobalItem()
                        if g then for _ = 1, g:getNumberOfUse() + 1 do RT.give(mod .. "." .. g:getFixerName()) end end
                        local sks = fixer:getFixerSkills()
                        for k = 0, (sks and sks:size() or 0) - 1 do
                            local perk = Perks.FromString(sks:get(k):getSkillName())
                            if perk and S.skillsWas[perk] == nil then S.skillsWas[perk] = S.p:getPerkLevel(perk); pcall(function() S.p:setPerkLevelDebug(perk, 10) end) end
                        end
                        local items = nil
                        pcall(function() items = fixing:getRequiredItems(S.p, fixer, item) end)
                        if items then S.fix = { part = part, item = item, fi = fi, xi = xi, name = tostring(part:getId()) .. " with " .. fixer:getFixerName() } end
                    end
                end
            end
        end
    end
    Q.check(S.fix ~= nil, "fix: a car part the character can fix (items given, skills raised)", S.fix and S.fix.name)
    if not S.fix then return end
    pcall(function() S.fix.part:setCondition(50) end)
    pcall(function() ISTimedActionQueue.clear(S.p) end)
    S.cheatWas = ISVehicleMechanics.cheat
    ISVehicleMechanics.cheat = false
    ISInventoryPaneContextMenu.onFix(S.fix.item, S.pn, S.fix.fi, S.fix.xi, S.fix.part)
    local q = H.queue()
    local t = {}
    for _, a in ipairs(q) do t[#t + 1] = tostring(a.Type) end
    Q.check(q[1] ~= nil and q[1].Type == "ISPathFindAction" and q[#q] ~= nil and q[#q].Type == "ISFixVehiclePartAction",
        "fix: the game's onFix (the Mechanics tab's call) walks to the part first, then fixes", table.concat(t, ", "))
    pcall(function() ISTimedActionQueue.clear(S.p) end)
    ISVehicleMechanics.cheat = S.cheatWas
end)

-- ===================================================================== 6c. the map's own labels (2d4d0f93d)
-- the World window's Maps tab in each style, color and paper first, then survey, then color and paper again (the
-- labels may come only once the survey map has set them up); pictures to look at, and no Lua error from MapNotes
Q.step(5, function()
    H.closeMenu()
    RT.pairOpen()
    S.mapsOk = RT.worldTab("maps")
    Q.check(S.mapsOk, "maps: the World window's Maps tab opens")
    local w = RT.ww()
    S.mapStyle0 = w and w._worldMapPanel and w._worldMapPanel.style
    say("maps: style at the start " .. tostring(S.mapStyle0))
end)
for i, st in ipairs({ "color", "paper", "survey", "color", "paper" }) do
    Q.step(10, function() if S.mapsOk then pcall(ZeD.MapsTab.setStyle, RT.ww(), st) end end)
    Q.step(90, function()
        if not S.mapsOk then return end
        local w = RT.ww()
        local now = w and w._worldMapPanel and w._worldMapPanel.style
        say("maps: " .. st .. " asked, " .. tostring(now) .. " shown")
        H.shot("q4223_map_" .. i .. "_" .. st)
    end)
end
Q.step(10, function()
    if S.mapsOk and S.mapStyle0 then pcall(ZeD.MapsTab.setStyle, RT.ww(), S.mapStyle0) end
    RT.worldTab("loot")
end)

-- ===================================================================== 7. the guide on a topic with a clip
Q.step(5, function()
    local ok = pcall(function() ZeD.Guide.open(S.pn, "SurvivalGuide_aiming_title") end)
    Q.check(ok, "guide: opens on Aiming (a topic with a clip)")
end)
Q.step(90, function()
    H.shot("q4223_guide_clip")
    H.guideShut()
end)

-- ===================================================================== put back
Q.mark()
Q.step(5, function()
    H.closeMenu()
    pcall(function() if S.p:getPerkLevel(Perks.Cooking) ~= S.cook0 then S.p:setPerkLevelDebug(Perks.Cooking, S.cook0) end end)
    if not S.knew then pcall(function() S.p:getKnownRecipes():remove("Nutritionist") end) end
    if S.hb and S.walkie then pcall(function() if S.hb:isInHotbar(S.walkie) then S.hb:removeItem(S.walkie, false) end end) end
    pcall(function() if S.gen and S.gen:isActivated() then S.gen:setActivated(false) end end)
    pcall(function()
        local wi = S.dropped and S.dropped:getWorldItem()
        if wi then
            local sq = wi:getSquare()
            if sq then sq:transmitRemoveItemFromSquare(wi) end
            pcall(function() wi:removeFromSquare() end)
            pcall(function() wi:removeFromWorld() end)
        end
    end)
    for _, o in ipairs(S.placed) do H.removeObj(o) end
    pcall(function() ISTimedActionQueue.clear(S.p) end)
    for perk, lv in pairs(S.skillsWas or {}) do pcall(function() S.p:setPerkLevelDebug(perk, lv) end) end
    if S.cheatWas ~= nil then ISVehicleMechanics.cheat = S.cheatWas end
    if S.car then pcall(function() S.car:repair() end); ZEDQA_CAR_AWAY(S.car, S.carKey) end
    H.cardFor(nil)
    RT.takeBack()
    pcall(function() S.p:setPrimaryHandItem(S.prim); S.p:setSecondaryHandItem(S.sec) end)
    RT.worldTab("loot")
    if not S.winsWere then RT.pairShut() end
end)
Q.start()
