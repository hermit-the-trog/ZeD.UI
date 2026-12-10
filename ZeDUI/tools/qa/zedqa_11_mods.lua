-- ZeDUI/tools/qa/zedqa_11_mods.lua  (Dec 10 2026, QA; tag m11): 1.1's check with melixrism's mods on
-- (zedqa_11_run.ps1, "mods": LimberUp, NutritionReborn, ArmorMakesSense, HighlightDeadAnimals, HighlightInteractibles).
-- Run after zedqa_prelude.lua and rt_kit.lua. Pictures m11_*.png. grep "ZEDQA m11".
--   0. the Nearby loot key set to K in the last run is still K (the game was started again)
--   1. Limber Up: the Health tab's exercise list is ZeD's seven, then the mod's four stretches; one picked starts;
--      while it runs the Limber moodle is in ZeD's moodles, at the bottom place too, the mod's own hidden
--   2. Nutrition Reborn: its moodles in ZeD's moodles (one lit by the mod's own record if none is), the mod's own
--      hidden; a tin of beans' card has the mod's rows after Calories; a bottle of water's after its amount
--   3. Armor Makes Sense: a police vest worn; its card has Burden and Breathing as "n / 4" rows; the Equip tab has
--      a Burden fold after Loadouts, opened: its rows; Take off armor takes the vest off, Wear armor puts it on
--   4. Highlight Dead Animals and Highlight Interactibles: the Foraging tab's Highlights rows "Dead animals" and
--      "Things to pick up"; each row turns its mod on and off; the World wheel's Search ring has both slices, and a
--      slice run turns its mod over too
--   Each part: no new Lua error, and none in the console's ZeD lines (the runner reads the console after).
local Q = RT.make("m11")
local S = {}
local SZ = (getCore():getScreenWidth() >= 3000) and "4k" or "deck"
local function errs() local n = nil; pcall(function() n = getLuaDebuggerErrorCount() end); return n end
local function shot(n) pcall(function() getCore():TakeFullScreenshot("m11_" .. SZ .. "_" .. n .. ".png") end); Q.say("shot m11_" .. SZ .. "_" .. n) end
local function modOn(id)
    local l = getActivatedMods()
    for i = 0, l:size() - 1 do if tostring(l:get(i)):gsub("^\\", "") == id then return true end end
    return false
end
local function errCheck(what)
    local e = errs()
    Q.check(S.e ~= nil and e == S.e, what .. ": no new Lua error", tostring(S.e) .. " -> " .. tostring(e))
    S.e = e
end
local function moodleKeys()
    local L = ZeD.Moodles and ZeD.Moodles._layers and ZeD.Moodles._layers[0]
    local out = {}
    for _, m in ipairs((L and L._list) or {}) do out[#out + 1] = tostring(m.key) end
    return out, L
end
local function hasKey(prefix)
    local ks = moodleKeys()
    for _, k in ipairs(ks) do if k:sub(1, #prefix) == prefix then return k end end
    return nil
end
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
local function factLabels(item)
    local panel = ZeD.ItemFactsPanel.factsFor(item, 0)
    local out = {}
    for _, g in ipairs((panel and panel.groups) or {}) do
        for _, r in ipairs(g.rows or {}) do out[#out + 1] = { label = tostring(r.label), value = tostring(r.value), group = tostring(g.key or g.title or "?") } end
    end
    return out
end
local function joinLabels(rows)
    local t = {}
    for _, r in ipairs(rows) do t[#t + 1] = r.label .. "=" .. r.value end
    return table.concat(t, "; ")
end

Q.step(10, function()
    S.e = errs()
    S.e0 = S.e
    S.p = getPlayer()
    local mods = { "LimberUp", "NutritionReborn", "ArmorMakesSense", "HighlightDeadAnimals", "HighlightInteractibles" }
    local on = {}
    for _, m in ipairs(mods) do on[#on + 1] = m .. " " .. tostring(modOn(m)) end
    Q.check(modOn("LimberUp") and modOn("NutritionReborn") and modOn("ArmorMakesSense") and modOn("HighlightDeadAnimals") and modOn("HighlightInteractibles"),
        "the five mods are on", table.concat(on, ", "))
    local o = ZeD.Settings.nearbyLootKeyOption
    local v = o and o:getValue()
    Q.check(v == Keyboard.KEY_K, "the Nearby loot key is still K after the game was started again", tostring(v))
    S.placeWas = ZeD.Settings.moodlePlaceOption and ZeD.Settings.moodlePlaceOption:getValue()
    RT.pairOpen()
end)

-- ===================================================================== 1. Limber Up
Q.step(5, function() RT.charTab("health") end)
Q.step(30, function() pcall(ZeD.HealthTab.openMenu, RT.cw()) end)
Q.step(20, function()
    local w, HT = RT.cw(), ZeD.HealthTab
    local zones = w._healthMenuZones or {}
    local names = {}
    for _, z in ipairs(zones) do names[#names + 1] = tostring(HT.exerciseLabel(z.id)) .. " (" .. tostring(z.id) .. ")" end
    local core = HT._coreExercises or 7
    local extra = {}
    for i = core + 1, #zones do extra[#extra + 1] = HT.exerciseLabel(zones[i].id) end
    Q.check(#zones == core + 4, "Limber Up: the exercise list is ZeD's seven, then four more", #zones .. " rows: " .. table.concat(names, ", "))
    local want = { "Back Stretch", "Donkey Kicks", "Overhead Stretch", "Toe Touch Stretch" }
    Q.check(table.concat(extra, "|") == table.concat(want, "|"), "Limber Up: the four stretches by name after ZeD's", table.concat(extra, ", "))
    S.stretch = zones[core + 1] and zones[core + 1].id
    shot("limber_list")
    pcall(HT.closeMenu, w)
end)
Q.step(5, function()
    local w, HT = RT.cw(), ZeD.HealthTab
    if not S.stretch then return end
    w._healthExerciseSel = S.stretch
    w._healthExerciseMinutes = 10
    S.started = HT.startSelected(w)
    Q.check(S.started, "Limber Up: a stretch picked starts (ZeD's Start)", tostring(S.stretch) .. ", can start " .. tostring(HT.canStart(w)))
end)
Q.waitFor(10, 600, function()
    local q = ISTimedActionQueue.getTimedActionQueue(S.p)
    return q and q.queue and q.queue[1] and q.queue[1].Type == "ISFitnessAction" and hasKey("LimberUp:") ~= nil
end, function(ok)
    local q = ISTimedActionQueue.getTimedActionQueue(S.p)
    local a = q and q.queue and q.queue[1]
    Q.check(a ~= nil and a.Type == "ISFitnessAction", "Limber Up: the stretch runs (the game's fitness action)", a and tostring(a.Type))
    Q.check(ok, "Limber Up: the Limber moodle is in ZeD's moodles", table.concat(moodleKeys(), ", "))
    local el = LimberUp and LimberUp.moodleInstance
    Q.check(el == nil or not el:isVisible(), "Limber Up: the mod's own moodle is hidden", el and tostring(el:isVisible()) or "none made")
end)
Q.step(60, function()
    shot("limber_moodle")
    local o = ZeD.Settings.moodlePlaceOption
    if o then pcall(function() o:setValue(3) end) end
end)
Q.step(60, function()
    Q.check(ZeD.Moodles.place() == "bottom" and hasKey("LimberUp:") ~= nil, "Limber Up: the Limber moodle shows at the bottom place too",
        ZeD.Moodles.place() .. ": " .. table.concat(moodleKeys(), ", "))
    shot("limber_bottom")
end)

-- ===================================================================== 2. Nutrition Reborn (the bottom place still on)
Q.step(5, function()
    local NR = NutritionReborn
    S.nrKey = hasKey("NR:")
    if not S.nrKey and type(NR) == "table" and type(NR.last) == "table" then
        S.nrPoked = true
        S.nrSugarWas = NR.last.sugar
        NR.last.sugar = "rush"
        Q.say("NOTE no Nutrition Reborn moodle lit on this save: the mod's own record set to a sugar rush for the check")
    end
end)
Q.step(30, function()
    local keys = moodleKeys()
    local nr = {}
    local NRS = ZeD.ModSupport.NutritionReborn
    -- (ZeD's keys for the mod's moodles: whatever the support file's add() names them; any key not ZeD's or Limber's)
    for _, k in ipairs(keys) do if k:sub(1, 3) == "NR:" then nr[#nr + 1] = k end end
    Q.check(#nr > 0, "Nutrition Reborn: its moodles are in ZeD's moodles (bottom place)", table.concat(keys, ", "))
    local el = NutritionReborn and NutritionReborn.moodles
    Q.check(el == nil or not el:isVisible(), "Nutrition Reborn: the mod's own moodles are hidden", el and tostring(el:isVisible()) or "none made")
    shot("nr_moodles_bottom")
    local o = ZeD.Settings.moodlePlaceOption
    if o then pcall(function() o:setValue(S.placeWas or 1) end) end
end)
Q.step(30, function()
    shot("nr_moodles_right")
    if S.nrPoked then NutritionReborn.last.sugar = S.nrSugarWas end
    ISTimedActionQueue.clear(S.p)
    RT.charTab("loot")
    S.beans = RT.give("Base.TinnedBeans")
    S.water = RT.give("Base.WaterBottle")
    pcall(function() S.water:getFluidContainer():addFluid(Fluid.Water, S.water:getFluidContainer():getCapacity()) end)
end)
Q.step(20, function() cardOf(S.beans) end)
Q.step(40, function()
    local rows = factLabels(S.beans)
    local iCal, iNR = nil, nil
    local nrRows = ZeD.ModSupport.NutritionRebornCard and ZeD.ModSupport.NutritionRebornCard.rows(S.beans, S.p)
    local first = nrRows and nrRows[1] and tostring(nrRows[1].label)
    for i, r in ipairs(rows) do
        if not iCal and r.label:lower():find("calor") then iCal = i end
        if first and not iNR and r.label == first then iNR = i end
    end
    Q.check(nrRows ~= nil and #nrRows > 0, "Nutrition Reborn: the mod gives the beans nutrient rows", nrRows and (#nrRows .. " rows") or "none")
    Q.check(iCal ~= nil and iNR ~= nil and iNR > iCal, "Nutrition Reborn: the beans' card shows them after Calories", joinLabels(rows))
    local w = RT.cw()
    Q.check(w._drawerItem == S.beans, "Nutrition Reborn: the beans' card is open")
    shot("nr_card_food")
    cardOf(S.water)
end)
Q.step(40, function()
    local rows = factLabels(S.water)
    local nrRows = ZeD.ModSupport.NutritionRebornCard and ZeD.ModSupport.NutritionRebornCard.rows(S.water, S.p)
    local first = nrRows and nrRows[1] and tostring(nrRows[1].label)
    local iNR = nil
    for i, r in ipairs(rows) do if first and not iNR and r.label == first then iNR = i end end
    Q.check(iNR ~= nil and iNR > 1, "Nutrition Reborn: the water's card shows the mod's rows after its amount", joinLabels(rows))
    shot("nr_card_drink")
    errCheck("Limber Up and Nutrition Reborn")
end)

-- ===================================================================== 3. Armor Makes Sense
Q.step(5, function()
    S.vest = RT.give("Base.Vest_BulletPolice")
    if S.vest then
        pcall(function() S.p:setWornItem(S.vest:getBodyLocation(), S.vest) end)
        pcall(triggerEvent, "OnClothingUpdated", S.p)
    end
    Q.check(S.vest ~= nil and S.p:isEquippedClothing(S.vest), "Armor Makes Sense: a police vest is worn", S.vest and S.vest:getDisplayName())
    cardOf(S.vest)
end)
Q.step(40, function()
    local rows = factLabels(S.vest)
    local AR = ZeD.ModSupport.ArmorMakesSense and ZeD.ModSupport.ArmorMakesSense.rows(S.vest) or {}
    local got = {}
    for _, r in ipairs(AR) do got[#got + 1] = r.label .. " " .. r.value end
    local burden, breath = false, false
    for _, r in ipairs(rows) do
        if r.label:find("Burden") and r.value:find("^%d / %d$") then burden = true end
        if r.label:find("Breath") and r.value:find("^%d / %d$") then breath = true end
    end
    Q.check(burden and breath, "Armor Makes Sense: the vest's card shows Burden and Breathing as n / 4 rows", table.concat(got, ", ") .. " | card: " .. joinLabels(rows))
    shot("ams_card")
    RT.charTab("equip")
end)
Q.step(40, function()
    local w = RT.cw()
    local secs = {}
    for _, d in ipairs(ZeD.EquipmentTab._sections.list or {}) do secs[#secs + 1] = tostring(d.id) .. "@" .. tostring(d.order) end
    local B = ZeD.ModSupport.ArmorMakesSenseBurden
    Q.check(B ~= nil and B.on() and w._amsBurden ~= nil, "Armor Makes Sense: the Equip tab draws the Burden fold", "sections " .. table.concat(secs, ", "))
    S.sum = B and w._amsBurden and B.summary(w._amsBurden.view)
    Q.say("NOTE the fold shut reads: " .. tostring(S.sum))
    if B then B.openFor[0] = true end
    pcall(function() w._amsBurden.force = true end)
end)
Q.step(40, function()
    local w = RT.cw()
    local B = ZeD.ModSupport.ArmorMakesSenseBurden
    local s = w._amsBurden
    local rows = (s and B.rows(s.view, s.armor, s.busy)) or {}
    local kinds = {}
    for _, r in ipairs(rows) do kinds[#kinds + 1] = tostring(r.kind) .. ":" .. tostring(r.label or r.text) end
    Q.check(#rows >= 3, "Armor Makes Sense: the Burden fold opened has its rows (verdict, Load, Endurance...)", table.concat(kinds, " | "))
    local ids = {}
    for _, z in ipairs((s and s.zones) or {}) do ids[#ids + 1] = tostring(z.id) .. (z.fn and "+" or "-") end
    Q.say("NOTE the fold's zones: " .. table.concat(ids, ", "))
    -- the fold in view: the tab scrolled to its end
    pcall(function() local sc = w._drawerScroll or w._equipScroll; if sc and sc.scrollToEnd then sc:scrollToEnd() end end)
    shot("ams_burden_open")
    S.tookOff = B.takeOff(w)
    Q.check(S.tookOff, "Armor Makes Sense: Take off armor runs the mod's own call")
end)
Q.waitFor(10, 1200, function() return not S.p:isEquippedClothing(S.vest) end, function(ok)
    Q.check(ok, "Armor Makes Sense: Take off armor takes the vest off")
end)
Q.step(30, function()
    shot("ams_burden_off")
    S.wore = ZeD.ModSupport.ArmorMakesSenseBurden.wear(RT.cw())
    Q.check(S.wore, "Armor Makes Sense: Wear armor runs the mod's own call")
end)
Q.waitFor(10, 1200, function() return S.p:isEquippedClothing(S.vest) end, function(ok)
    Q.check(ok, "Armor Makes Sense: Wear armor puts the vest back on")
end)
Q.step(30, function()
    shot("ams_burden_on")
    ZeD.ModSupport.ArmorMakesSenseBurden.openFor[0] = nil
    errCheck("Armor Makes Sense")
    RT.worldTab("forage")
end)

-- ===================================================================== 4. the Highlights
local HLK = { { key = "deadAnimals", id = "zed.hl.deadAnimals", word = "Dead animals" }, { key = "interactibles", id = "zed.hl.interactibles", word = "Things to pick up" } }
Q.step(40, function()
    local HL = ZeD.ModSupport.AnnLikkiHighlights
    local w = RT.ww()
    S.hlOk = HL ~= nil
    if not Q.check(S.hlOk, "Highlights: ZeD's support for them is loaded") then return end
    S.hlWas = {}
    for _, h in ipairs(HLK) do
        S.hlWas[h.key] = HL.isOn(h.key)
        Q.check(HL.available(h.key), "Highlights: " .. h.word .. " answers (the mod's icon on the stand-in column)", "on " .. tostring(S.hlWas[h.key]))
    end
    local zs = {}
    for _, z in ipairs(w._forageSwitchZones or {}) do zs[#zs + 1] = tostring(z.id) .. (z.on and " on" or " off") end
    Q.check(#(w._forageSwitchZones or {}) == 2, "Highlights: the Foraging tab has its two rows", table.concat(zs, ", "))
    shot("hl_forage")
end)
for _, h in ipairs(HLK) do
    Q.step(5, function()
        if not S.hlOk then return end
        ZeD.ForagingTab.toggleSwitch(RT.ww(), h.id)
    end)
    Q.step(30, function()
        if not S.hlOk then return end
        local HL = ZeD.ModSupport.AnnLikkiHighlights
        Q.check(HL.isOn(h.key) ~= S.hlWas[h.key], "Highlights: the " .. h.word .. " row turns the mod over", tostring(S.hlWas[h.key]) .. " -> " .. tostring(HL.isOn(h.key)))
    end)
end
Q.step(30, function() if S.hlOk then shot("hl_forage_on") end end)
Q.step(5, function()
    if not S.hlOk then return end
    local D = ZeD.DpadWheels
    local ring = D and D.addonSlices and D.addonSlices("search", {}, S.p, 0) or {}
    local names = {}
    for _, s in ipairs(ring) do names[#names + 1] = tostring(s.name) .. " (" .. tostring(s.detail) .. ")" end
    Q.check(#ring == 2, "Highlights: the World wheel's Search ring has both slices", table.concat(names, ", "))
    S.ring = ring
    for _, s in ipairs(ring) do pcall(s.run, S.p, 0) end
end)
Q.step(30, function()
    if not S.hlOk then return end
    local HL = ZeD.ModSupport.AnnLikkiHighlights
    for _, h in ipairs(HLK) do
        Q.check(HL.isOn(h.key) == S.hlWas[h.key], "Highlights: the Search ring's slice turns " .. h.word .. " back", tostring(HL.isOn(h.key)))
    end
    errCheck("the Highlights")
end)

-- ===================================================================== put back
Q.mark()
Q.step(5, function()
    pcall(function() ISTimedActionQueue.clear(S.p) end)
    local o = ZeD.Settings.moodlePlaceOption
    if o and S.placeWas then pcall(function() o:setValue(S.placeWas) end) end
    if S.vest then pcall(function() S.p:removeWornItem(S.vest) end) end
    local k = ZeD.Settings.nearbyLootKeyOption
    if k then pcall(function() k:setValue(0) end); pcall(saveModOptions) end
    RT.charTab("loot")
    RT.worldTab("loot")
    local e1 = errs()
    Q.check(S.e0 ~= nil and e1 == S.e0, "no Lua error in the whole run", tostring(S.e0) .. " -> " .. tostring(e1))
end)
Q.start()
