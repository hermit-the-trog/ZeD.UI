-- ZeDUI/tools/qa/zedqa_lo_rc3.lua  (Dec 10 2026, QA; tag lorc3): ZeD-GUI: Loadouts, a short run on game build 42.23
-- RC3 with ZeD-GUI 1.1 (Hermit, Dec 10: "yes, run them now"). Run after zedqa_prelude.lua and rt_kit.lua on a
-- throwaway copy of the QA save with ZeD_UI and ZeDLoadouts on (zedqa_addons_rc3_run.ps1). Pictures lorc3_*.png.
--   * the add-on loads (its four modules); the Loadouts switch on
--   * a loadout saved from what is carried, an outfit from what is worn; a loadout made by hand with missing things
--   * the Equip tab's fold and its to-do; the Journal's Loadouts page; the Loadouts ring on the Character wheel
--   * the right-click menu's Save to loadout
--   * Restock (Casual): the missing things in a crate beside the character end up on him
--   * no Lua error in the whole run
local Q = RT.make("lorc3")
local S = {}
local SZ = (getCore():getScreenWidth() >= 3000) and "4k" or "deck"
local function errs() local n = nil; pcall(function() n = getLuaDebuggerErrorCount() end); return n end
local function shot(n) pcall(function() getCore():TakeFullScreenshot("lorc3_" .. SZ .. "_" .. n .. ".png") end); Q.say("shot lorc3_" .. SZ .. "_" .. n) end
local function line(t) t.amount = t.amount or 1; t.unit = t.unit or "n"; t.place = t.place or "inv"; t.rule = t.rule or "any"; return t end
local function has(ft) return S.p:getInventory():getCountTypeRecurse(ft) end

Q.step(10, function()
    S.err0 = errs(); S.p = getPlayer(); S.pn = S.p:getPlayerNum()
    S.L, S.R, S.EL, S.JL, S.LO = ZeD.Lists, ZeD.Restock, ZeD.EquipLoadout, ZeD.JournalLists, ZeDLoadouts
    Q.say("NOTE game " .. tostring(getCore():getVersion()) .. ", speed " .. tostring(getGameSpeed()))
    S.ok = Q.check(S.L and S.R and S.EL and S.JL and S.LO and true or false, "Loadouts is loaded (lists, Restock, the Equip fold, the Journal page)")
    if not S.ok then return end
    if getGameSpeed() ~= 1 then setGameSpeed(1) end
    S.LO.loadoutsOption:setValue(2)
    Q.check(S.L.on() == true, "the Loadouts switch turns on")
    S.LO.restockOption:setValue(2)
    Q.say("NOTE Restock mode " .. tostring(S.R.mode()))
    S.p:getModData().ZeD_Lists = nil
    RT.pairOpen()
end)
Q.step(10, function()
    if not S.ok then return end
    S.axe = S.p:getInventory():AddItem("Base.Axe")
    S.p:setPrimaryHandItem(S.axe); S.p:setSecondaryHandItem(S.axe)
    local lo = S.L.saveCarry(S.p, "QA carry")
    Q.check(lo ~= nil and #lo.lines > 0, "Save what I carry makes a loadout with lines", lo and #lo.lines)
    local of = S.L.saveWear(S.p, "QA wear")
    Q.check(of ~= nil and #of.lines > 0, "Save what I wear makes an outfit with lines", of and #of.lines)
    local t = S.L.create(S.p, "loadout", "QA trip")
    S.id = t.id
    S.L.addLine(S.p, S.id, line({ sec = "gear", place = "hand:main", type = "Base.Axe", name = "Axe" }))
    S.L.addLine(S.p, S.id, line({ sec = "gear", type = "Base.Screwdriver", name = "Screwdriver" }))
    S.L.addLine(S.p, S.id, line({ sec = "supply", per = "fixed", type = "Base.Bandage", name = "Bandage", amount = 3 }))
    local inv = S.p:getInventory()
    for _, ft in ipairs({ "Base.Screwdriver", "Base.Bandage" }) do
        local l = inv:getAllTypeRecurse(ft)
        for i = l:size() - 1, 0, -1 do local it = l:get(i); it:getContainer():Remove(it) end
    end
    S.R.setLoadout(S.p, S.id); S.R.setDays(S.p, 1)
    Q.check(S.L.get(S.p, S.id) ~= nil and #S.L.all(S.p, "loadout") >= 2, "the lists are kept with the character", #S.L.all(S.p))
    -- a crate beside him with the missing things
    local x, y, z = math.floor(S.p:getX()), math.floor(S.p:getY()), math.floor(S.p:getZ())
    for _, d in ipairs({ { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 } }) do
        if not S.crate then
            local sq = getCell():getGridSquare(x + d[1], y + d[2], z)
            if sq and sq:isFree(false) then
                local o = IsoObject.new(getCell(), sq, "carpentry_01_16")
                o:createContainersFromSpriteProperties(); sq:AddTileObject(o)
                local c = o:getContainer(); c:setExplored(true)
                c:AddItem("Base.Screwdriver")
                for _ = 1, 3 do c:AddItem("Base.Bandage") end
                S.crate = c
            end
        end
    end
    Q.check(S.crate ~= nil, "a crate with the missing things stands beside the character")
end)
-- the Equip tab's fold and the to-do
Q.step(20, function()
    if not S.ok then return end
    RT.charTab("equip")
    S.EL.openFor[S.pn] = true
end)
Q.step(40, function()
    if not S.ok then return end
    local w = RT.cw()
    S.EL.plan(w, true)
    local h = 0; pcall(function() h = S.EL.sectionH(w, 400) end)
    Q.check(w._activeTab == "equip" and h > 0, "the Equip tab has the Loadouts fold, open", "height " .. tostring(h))
    shot("equip_fold")
    S.EL.openTodo(w)
end)
Q.step(40, function()
    if not S.ok then return end
    local w = RT.cw()
    Q.check(S.EL.todoOpen(w) == true, "the to-do opens")
    Q.say("NOTE status: " .. tostring(S.EL.statusText(w)))
    shot("todo")
end)
Q.step(30, function()
    if not S.ok then return end
    local w = RT.cw()
    S.EL.closeTodo(w); S.EL.openJournal(w, S.id)
end)
Q.step(40, function()
    if not S.ok then return end
    Q.check(RT.cw()._activeTab == "journal", "the Journal opens on the Loadouts page", tostring(RT.cw()._activeTab))
    shot("journal")
    local ring = nil
    pcall(function() ring = S.EL.wheelRing(S.p, S.pn) end)
    Q.check(type(ring) == "table" and #ring > 0, "the Loadouts ring of the Character wheel has slices", ring and #ring)
    RT.charTab("loot")
end)
-- the right-click menu
Q.step(20, function()
    if not S.ok then return end
    S.ctxWas = ZeD.Settings.contextStyleOption:getValue()
    ISInventoryPaneContextMenu.createMenu(S.pn, true, { S.axe }, 1200, 300)
    local m = getPlayerContextMenu(S.pn)
    local names = {}
    for _, o in ipairs(m and m.options or {}) do names[#names + 1] = tostring(o.name) end
    local all = table.concat(names, "; ")
    Q.check(all:find(ZeD.tr("UI_ZeD_Lists_SaveToLoadout"), 1, true) ~= nil, "right-click: Save to loadout is on the menu", all)
end)
Q.step(40, function()
    if not S.ok then return end
    shot("menu")
    pcall(function() getPlayerContextMenu(S.pn):hideAndChildren() end)
    pcall(function() getPlayerContextMenu(S.pn):closeAll() end)
    local t = RT.find(function(x) return x.Type == "ZeD_ContextList" end)
    if t and t.close then pcall(t.close, t) end
end)
-- Restock
Q.step(30, function()
    if not S.ok then return end
    RT.charTab("equip")
    -- (the QA character carries far over the limit, and god mode reads the load as 0: what isn't worn or held set
    -- aside, and god mode off, so the game's own weight check and Restock's agree)
    pcall(function() S.p:setGodMod(false); S.p:setUnlimitedCarry(false) end)
    local inv = S.p:getInventory(); local its = inv:getItems(); local out = 0
    for i = its:size() - 1, 0, -1 do
        local it = its:get(i)
        if not S.p:isEquipped(it) and not it:isEquipped() then inv:Remove(it); out = out + 1 end
    end
    Q.say("NOTE set aside " .. out .. " items; carried " .. tostring(S.p:getInventoryWeight()) .. " of " .. tostring(S.p:getMaxWeight()))
    S.R.scan(S.p, true)
    S.run = S.R.start(S.p, "restock")
    Q.check(S.run ~= nil and (S.run.jobs0 or 0) >= 2, "Restock starts with the missing things as jobs", S.run and S.run.jobs0)
end)
Q.waitFor(60, 5400, function()
    if not S.ok then return true end
    return (S.run and S.run.done) or (has("Base.Screwdriver") >= 1 and has("Base.Bandage") >= 3)
end, function()
    if not S.ok then return end
    Q.check(has("Base.Screwdriver") >= 1 and has("Base.Bandage") >= 3, "Restock brings the screwdriver and the bandages onto him", "screwdriver " .. has("Base.Screwdriver") .. ", bandages " .. has("Base.Bandage") .. " | stopped " .. tostring(S.run and S.run.stopped) .. ", done " .. tostring(S.run and S.run.done) .. ", carried " .. tostring(S.p:getInventoryWeight()) .. " of " .. tostring(S.p:getMaxWeight()) .. ", queue " .. tostring(#(ISTimedActionQueue.getTimedActionQueue(S.p).queue or {})))
    shot("restocked")
end)
Q.mark()
Q.step(20, function()
    if S.run then pcall(function() S.R.stop(S.p, "user") end) end
    local e1 = errs()
    Q.check(S.err0 ~= nil and e1 == S.err0, "no Lua error in the whole run", tostring(S.err0) .. " -> " .. tostring(e1))
end)
Q.start()
