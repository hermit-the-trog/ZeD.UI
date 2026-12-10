-- ZeDUI/tools/qa/zedqa_11_mods3.lua  (Dec 10 2026, QA; tag m11c): 1.1 second recheck with the five mods
-- (zedqa_11_run.ps1 -Recheck2). The runner writes keybind|ZeD_UI|nearbyLootKey|37 into ModOptions.ini first, the
-- line ZeD setup's Apply wrote in zedqa_11_key.lua (zedqa_run.ps1 puts the file back after every run, so the line
-- itself is carried over by hand):
--   0. the game reads it at start: the key is K, and K flips Nearby loot
--   1. Nutrition Reborn: a carton of orange juice has the mod's rows after its amount
--   2. Armor Makes Sense: the Burden fold's Take off armor, then Wear armor, with the action queue logged; if the
--      vest is not back on, the mod's own ArmorSet.putOn is called straight, then the game's ISWearClothing, to see
--      whose call does not wear it
-- grep "ZEDQA m11c".
local Q = RT.make("m11c")
local S = {}
local SZ = (getCore():getScreenWidth() >= 3000) and "4k" or "deck"
local function errs() local n = nil; pcall(function() n = getLuaDebuggerErrorCount() end); return n end
local function shot(n) pcall(function() getCore():TakeFullScreenshot("m11c_" .. SZ .. "_" .. n .. ".png") end); Q.say("shot m11c_" .. SZ .. "_" .. n) end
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
local function queue()
    local q = ISTimedActionQueue.getTimedActionQueue(S.p)
    local t = {}
    for _, a in ipairs((q and q.queue) or {}) do t[#t + 1] = tostring(a.Type) end
    return #t .. " [" .. table.concat(t, ", ") .. "]"
end
local function where()
    local c = S.vest and S.vest:getContainer()
    return "worn " .. tostring(S.p:isEquippedClothing(S.vest)) .. ", in " .. tostring(c and c:getType())
end
Q.step(10, function()
    S.e0 = errs()
    S.p = getPlayer()
    local o = ZeD.Settings.nearbyLootKeyOption
    Q.check(o and o:getValue() == Keyboard.KEY_K, "the game reads the saved Nearby loot key at start: K", tostring(o and o:getValue()))
    S.was = ZeD.Settings.nearbyLootList()
    triggerEvent("OnKeyPressed", Keyboard.KEY_K)
end)
Q.step(30, function()
    Q.check(ZeD.Settings.nearbyLootList() ~= S.was, "K flips Nearby loot in this run too")
    triggerEvent("OnKeyPressed", Keyboard.KEY_K)
    RT.pairOpen()
    RT.charTab("loot")
end)
Q.step(10, function()
    for _, ft in ipairs({ "Base.JuiceOrange", "Base.JuiceBox", "Base.Milk" }) do
        if not S.drink then
            local it = RT.give(ft)
            local nr = it and ZeD.ModSupport.NutritionRebornCard.rows(it, S.p)
            Q.say("NOTE " .. ft .. ": " .. tostring(it and it:getDisplayName()) .. ", the mod's rows " .. tostring(nr and #nr))
            if nr and #nr > 0 then S.drink = it end
        end
    end
    if S.drink then cardOf(S.drink) end
end)
Q.step(40, function()
    if not Q.check(S.drink ~= nil, "Nutrition Reborn: a juice or milk gets the mod's rows") then return end
    local rows = facts(S.drink)
    local nr = ZeD.ModSupport.NutritionRebornCard.rows(S.drink, S.p)
    local first = tostring(nr[1].label)
    local iAmt, iNR = nil, nil
    for i, r in ipairs(rows) do
        if not iAmt and r.label:find("Amount") then iAmt = i end
        if not iNR and r.label == first then iNR = i end
    end
    Q.check(iAmt ~= nil and iNR ~= nil and iNR > iAmt, "Nutrition Reborn: the drink's card shows them after its amount", join(rows))
    shot("nr_card_drink")
end)
Q.step(10, function()
    S.vest = RT.give("Base.Vest_BulletPolice")
    pcall(function() S.p:setWornItem(S.vest:getBodyLocation(), S.vest) end)
    pcall(triggerEvent, "OnClothingUpdated", S.p)
    RT.charTab("equip")
end)
Q.step(40, function()
    ZeD.ModSupport.ArmorMakesSenseBurden.openFor[0] = true
    RT.cw()._amsBurden.force = true
end)
Q.step(40, function()
    local z = zoneOf("off")
    Q.check(z ~= nil, "Armor Makes Sense: Take off armor shows", where())
    if z then z.fn() end
    Q.say("NOTE after Take off: queue " .. queue())
end)
Q.waitFor(10, 1500, function()
    local z = zoneOf("wear")
    return not S.p:isEquippedClothing(S.vest) and z ~= nil and z.fn ~= nil   -- (the button live: no longer dim while busy)
end, function(ok)
    Q.check(ok, "Armor Makes Sense: the vest off, Wear armor offered", where())
    local st = ZeD.ModSupport.ArmorMakesSenseBurden.armor(S.p)
    Q.say("NOTE the mod's set: ready " .. tostring(st and #st.ready) .. ", worn " .. tostring(st and #st.worn) .. ", missing " .. tostring(st and st.missing and #st.missing))
    local z = zoneOf("wear")
    if z then S.ret = z.fn() end
    Q.say("NOTE after Wear armor: returned " .. tostring(S.ret) .. ", queue " .. queue())
end)
Q.waitFor(30, 1500, function()
    S.tk = (S.tk or 0) + 1
    if S.tk % 60 == 1 then Q.say("NOTE wearing: queue " .. queue() .. ", " .. where()) end
    return S.p:isEquippedClothing(S.vest)
end, function(ok)
    S.wornByZeD = Q.check(ok, "Armor Makes Sense: Wear armor puts the vest back on", where())
    shot("ams_after_wear")
    if not ok then
        pcall(function() ISTimedActionQueue.clear(S.p) end)
        local AS = ArmorMakesSense and ArmorMakesSense.Core and ArmorMakesSense.Core.ArmorSet
        local okc, n = pcall(AS.putOn, S.p, nil)
        Q.say("NOTE the mod's own ArmorSet.putOn straight: " .. tostring(okc) .. " " .. tostring(n) .. ", queue " .. queue())
    end
end)
Q.waitFor(30, 1500, function() return S.wornByZeD or S.p:isEquippedClothing(S.vest) end, function(ok)
    if S.wornByZeD then return end
    Q.say("NOTE after the mod's own call: " .. where())
    if not ok then
        pcall(function() ISTimedActionQueue.clear(S.p) end)
        ISTimedActionQueue.add(ISWearClothing:new(S.p, S.vest))
        Q.say("NOTE the game's ISWearClothing queued: " .. queue())
    end
end)
Q.waitFor(30, 30, function() return S.wornByZeD or S.p:isEquippedClothing(S.vest) end, function(ok)
    if not S.wornByZeD then Q.say("NOTE at the end: " .. where() .. ", queue " .. queue()) end
end)
Q.mark()
Q.step(5, function()
    pcall(function() ISTimedActionQueue.clear(S.p) end)
    ZeD.ModSupport.ArmorMakesSenseBurden.openFor[0] = nil
    if S.vest then pcall(function() S.p:removeWornItem(S.vest) end) end
    RT.charTab("loot")
    local e1 = errs()
    Q.check(S.e0 ~= nil and e1 == S.e0, "no Lua error in the whole run", tostring(S.e0) .. " -> " .. tostring(e1))
end)
Q.start()
