-- ZeDUI/tools/qa/zedqa_11_mods2.lua  (Dec 10 2026, QA; tag m11b): 1.1 recheck with the five mods
-- (zedqa_11_run.ps1 -Recheck), the pieces zedqa_11_mods.lua checked wrongly:
--   0. the Nearby loot key set to K by ZeD setup's Apply in the last run is still K (the game started again)
--   1. Nutrition Reborn: a can of Pop (a drink with sugar) has the mod's rows after its amount
--   2. Armor Makes Sense: a gas mask's card (Breathing); the police vest's Burden fold: its rows from the mod's
--      view; the fold's Take off armor button, then its Wear armor button (each the button's own function), the
--      vest off and back on
-- Then the key back to none (ModOptions.ini is put back by the runner too). grep "ZEDQA m11b".
local Q = RT.make("m11b")
local S = {}
local SZ = (getCore():getScreenWidth() >= 3000) and "4k" or "deck"
local function errs() local n = nil; pcall(function() n = getLuaDebuggerErrorCount() end); return n end
local function shot(n) pcall(function() getCore():TakeFullScreenshot("m11b_" .. SZ .. "_" .. n .. ".png") end); Q.say("shot m11b_" .. SZ .. "_" .. n) end
local function cardOf(item)
    local win = RT.cw()
    local cnt = win and win._mainContent
    if not (cnt and win._updateDrawer and item) then return false end
    local sel = cnt._selectedItems or {}
    for k in pairs(sel) do sel[k] = nil end
    sel[item] = true
    cnt._selectedItems = sel
    cnt._lastClickedItem = item
    win._updateDrawer(cnt)
    return true
end
local function facts(item)
    local panel = ZeD.ItemFactsPanel.factsFor(item, 0)
    local out = {}
    for _, g in ipairs((panel and panel.groups) or {}) do
        for _, r in ipairs(g.rows or {}) do out[#out + 1] = { label = tostring(r.label), value = tostring(r.value) } end
    end
    return out
end
local function join(rows) local t = {}; for _, r in ipairs(rows) do t[#t + 1] = r.label .. "=" .. r.value end; return table.concat(t, "; ") end
local function zoneOf(id)
    local s = RT.cw()._amsBurden
    for _, z in ipairs((s and s.zones) or {}) do if z.id == id then return z end end
    return nil
end
Q.step(10, function()
    S.e0 = errs()
    S.p = getPlayer()
    local o = ZeD.Settings.nearbyLootKeyOption
    Q.check(o and o:getValue() == Keyboard.KEY_K, "the Nearby loot key is still K after the game started again", tostring(o and o:getValue()))
    RT.pairOpen()
    RT.charTab("loot")
end)
Q.step(10, function()
    S.pop = RT.give("Base.Pop")
    cardOf(S.pop)
end)
Q.step(40, function()
    local rows = facts(S.pop)
    local nr = ZeD.ModSupport.NutritionRebornCard.rows(S.pop, S.p)
    local first = nr and nr[1] and tostring(nr[1].label)
    local iAmt, iNR = nil, nil
    for i, r in ipairs(rows) do
        if not iAmt and r.label == getText("Fluid_Amount") then iAmt = i end
        if not iAmt and r.label:find("Amount") then iAmt = i end
        if first and not iNR and r.label == first then iNR = i end
    end
    Q.check(nr ~= nil and #nr > 0, "Nutrition Reborn: the mod gives a can of Pop its rows", nr and (#nr .. " rows") or "none")
    Q.check(iAmt ~= nil and iNR ~= nil and iNR > iAmt, "Nutrition Reborn: the Pop's card shows them after its amount", join(rows))
    shot("nr_card_drink")
    S.mask = RT.give("Base.Hat_GasMask")
    cardOf(S.mask)
end)
Q.step(40, function()
    local rows = facts(S.mask)
    local breath = false
    for _, r in ipairs(rows) do if r.label:find("Breath") and r.value:find("^%d / %d$") then breath = true end end
    local am = ZeD.ModSupport.ArmorMakesSense.rows(S.mask) or {}
    local t = {}
    for _, r in ipairs(am) do t[#t + 1] = r.label .. " " .. r.value end
    Q.check(breath, "Armor Makes Sense: a gas mask's card shows Breathing as n / 4", "mod: " .. table.concat(t, ", ") .. " | card: " .. join(rows))
    shot("ams_card_mask")
    S.vest = RT.give("Base.Vest_BulletPolice")
    pcall(function() S.p:setWornItem(S.vest:getBodyLocation(), S.vest) end)
    pcall(triggerEvent, "OnClothingUpdated", S.p)
    RT.charTab("equip")
end)
Q.step(40, function()
    local w = RT.cw()
    local B = ZeD.ModSupport.ArmorMakesSenseBurden
    B.openFor[0] = true
    w._amsBurden.force = true
end)
Q.step(40, function()
    local w = RT.cw()
    local B = ZeD.ModSupport.ArmorMakesSenseBurden
    local s = w._amsBurden
    Q.say("NOTE the fold shut reads: " .. tostring(B.summary(s.v)))
    local rows = B.rows(s.v, s.armor, s.busy)
    local t = {}
    for _, r in ipairs(rows) do t[#t + 1] = tostring(r.kind) .. ":" .. tostring(r.label or r.text) .. (r.value and ("=" .. tostring(r.value)) or "") end
    Q.check(#rows >= 4, "Armor Makes Sense: the Burden fold opened shows the mod's rows", table.concat(t, " | "))
    Q.check(zoneOf("off") ~= nil, "Armor Makes Sense: the fold has Take off armor while the vest is worn")
    shot("ams_burden_open")
    local z = zoneOf("off")
    if z and z.fn then z.fn() end
end)
Q.waitFor(10, 1500, function()
    return not S.p:isEquippedClothing(S.vest) and not ZeD.ModSupport.ArmorMakesSenseBurden.busy(S.p) and zoneOf("wear") ~= nil
end, function(ok)
    Q.check(not S.p:isEquippedClothing(S.vest), "Armor Makes Sense: Take off armor took the vest off")
    Q.check(ok, "Armor Makes Sense: then the fold offers Wear armor", "busy " .. tostring(ZeD.ModSupport.ArmorMakesSenseBurden.busy(S.p)))
    shot("ams_burden_off")
    local z = zoneOf("wear")
    if z and z.fn then z.fn() end
end)
Q.waitFor(10, 1500, function() return S.p:isEquippedClothing(S.vest) end, function(ok)
    Q.check(ok, "Armor Makes Sense: Wear armor put the vest back on")
end)
Q.step(40, function()
    shot("ams_burden_on")
    ZeD.ModSupport.ArmorMakesSenseBurden.openFor[0] = nil
end)
Q.mark()
Q.step(5, function()
    pcall(function() ISTimedActionQueue.clear(S.p) end)
    if S.vest then pcall(function() S.p:removeWornItem(S.vest) end) end
    local k = ZeD.Settings.nearbyLootKeyOption
    if k then pcall(function() k:setValue(0) end); pcall(function() PZAPI.ModOptions:save() end) end
    RT.charTab("loot")
    local e1 = errs()
    Q.check(S.e0 ~= nil and e1 == S.e0, "no Lua error in the whole run", tostring(S.e0) .. " -> " .. tostring(e1))
end)
Q.start()
