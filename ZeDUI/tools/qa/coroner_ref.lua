-- ZeDUI/tools/qa/coroner_ref.lua  (Dec 8 2026, QA; tag cor)
-- Reference pictures for punch 302 (The Coroner: Autopsy, Workshop 3838129476, mod id thecoroner 1.0.11): how its
-- windows and menus look today with ZeD on. Run on a staged copy of the QA save through coroner_ref_run.ps1
-- (stage_branch_run.ps1 with the mod beside ZeD). Builds a morgue table (location_community_medical_01_76/77), a morgue
-- drawer (_66) and two bodies beside the character, then opens each window by the call its menu option makes (the
-- timed actions skipped). Pictures coroner_*.png in the staged folder's Screenshots; grep "ZEDQA cor".
-- Limits: the autopsy tool is drawn under the real pointer (self:getMouseX, which a script cannot move), so the
-- stages are shown through the window's own debug stepping (debugGoTo), not mid-cut.
local TAG = "cor"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local pn = 0
local p = getPlayer()
local S = { used = {} }
local steps, t0 = {}, nil
local function at(sec, fn) steps[#steps + 1] = { at = sec, fn = fn } end

-- ------------------------------------------------------------------ the pointer the game's menus read
local realMX, realMY, swapped = getMouseX, getMouseY, false
local function mouseOn(x, y)
    S.fx, S.fy = x, y
    if swapped then return end
    swapped = true
    getMouseX = function() return S.fx end
    getMouseY = function() return S.fy end
end
local function mouseOff() if swapped then getMouseX, getMouseY = realMX, realMY; swapped = false end end
local function screenOf(x, y, z)
    return math.floor(isoToScreenX(pn, x, y, z or 0)), math.floor(isoToScreenY(pn, x, y, z or 0))
end
local function shot(name) getCore():TakeFullScreenshot("coroner_" .. name .. ".png"); say("SHOT coroner_" .. name .. ".png") end

-- ------------------------------------------------------------------ context menus (ZeD's own, over the game's)
local function vmenu() return getPlayerContextMenu(pn) end
local function zmenu() local v = vmenu(); return v and v._zedMenu or nil end
local function closeMenu()
    local m = zmenu()
    if m then pcall(m.close, m) end
    local v = vmenu()
    if v and not v._zedMenu and v.closeAll and v:isVisible() then v:closeAll() end
    mouseOff()
end
local function rowNames(m)
    local out = {}
    if m and m._levels then
        local lv = m._levels[#m._levels]
        for _, r in ipairs(lv.rows or {}) do if r.def and r.def.name then out[#out + 1] = tostring(r.def.name) end end
    elseif m and m._ctx then
        for _, d in ipairs(m._ctx.items or {}) do if type(d) == "table" and d.name then out[#out + 1] = tostring(d.name) end end
    else
        local v = vmenu()
        for _, o in ipairs(v and v.options or {}) do out[#out + 1] = tostring(o.name) end
    end
    return out
end
-- open the submenu whose row reads `text` (the list form: select the row, D-pad Right; the strip form: confirm)
local function openSub(text)
    local m = zmenu()
    if not m then say("NOTE no ZeD menu up (" .. text .. ")"); return false end
    if m._levels then
        local lv = m._levels[#m._levels]
        for i, r in ipairs(lv.rows or {}) do
            if r.def and tostring(r.def.name) == text then
                lv.sel = i
                pcall(m.onJoypadDirRight, m)
                return #m._levels > 1
            end
        end
    elseif m._ctx then
        local c = m._ctx
        for i, d in ipairs(c.items or {}) do
            if type(d) == "table" and tostring(d.name) == text then
                c.selected = i
                pcall(m.confirm, m)
                return true
            end
        end
    end
    say("NOTE no row '" .. text .. "' in: " .. table.concat(rowNames(m), " | "))
    return false
end
local function worldMenuAt(obj, sx, sy)
    closeMenu()
    mouseOn(sx, sy)
    local ok, err = pcall(function() ISContextManager.getInstance().createWorldMenu(pn, obj, { obj }, sx, sy) end)
    if not ok then say("ERR world menu: " .. tostring(err)) end
end

-- ------------------------------------------------------------------ the scene
local function sqAt(dx, dy) return getCell():getGridSquare(math.floor(p:getX()) + dx, math.floor(p:getY()) + dy, 0) end
local function makeBody(sq)
    local z = createZombie(sq:getX() + 0.5, sq:getY() + 0.5, 0, nil, 0, IsoDirections.S)
    if not z then return nil end
    local ok, b = pcall(function() z:dressInRandomOutfit(); return IsoDeadBody.new(z, false) end)
    pcall(function() z:removeFromWorld() end)
    pcall(function() z:removeFromSquare() end)
    return ok and b or nil
end
local function mkTile(sq, name)
    if not getSprite(name) then say("NOTE no sprite " .. name); return nil end
    local o = IsoObject.new(sq, name, nil, false)
    sq:AddTileObject(o)
    pcall(function() o:createContainersFromSpriteProperties() end)
    return o
end
local function give(ft)
    local ok, it = pcall(function() return p:getInventory():AddItem(ft) end)
    if not (ok and it) then say("NOTE could not give " .. ft) end
    return ok and it or nil
end

at(1, function()
    say("start: TCA " .. tostring(TCA ~= nil) .. ", ExamUI " .. tostring(TCA_ExamUI ~= nil) .. ", AutopsyUI " .. tostring(TCA_AutopsyUI ~= nil) .. ", ReferenceUI " .. tostring(TCA_ReferenceUI ~= nil))
    pcall(function() p:setGodMod(true) end)
    -- (the prelude opens ZeD's window pair; shut for the pictures, opened again for the organ's card)
    pcall(function() if ZeD_CharacterWindow.isOpen(pn) then ZeD_CharacterWindow.toggleBothPaired(pn) end end)
    pcall(function() getGameTime():setTimeOfDay(13) end)
    local okL = pcall(function() p:setPerkLevelDebug(Perks.Doctor, 9) end)
    say("Doctor level " .. tostring(p:getPerkLevel(Perks.Doctor)) .. (okL and "" or " (setPerkLevelDebug failed)"))
    for _, ft in ipairs({ "Base.Scalpel", "Base.Tweezers", "TCA.BoneSaw", "TCA.Thermometer", "TCA.ForensicsBook1", "TCA.Organ_heart", "TCA.Organ_liver" }) do
        local it = give(ft)
        if ft == "TCA.Thermometer" then S.thermo = it end
        if ft == "TCA.Organ_heart" then S.organ = it end
    end
    -- the morgue table, east-facing two tiles (grid 0,0 and 1,0), three squares north-east; the drawer west; the floor body south
    local a, b = sqAt(2, -2), sqAt(3, -2)
    if a and b then S.table = mkTile(a, "location_community_medical_01_76"); S.table2 = mkTile(b, "location_community_medical_01_77") end
    local d = sqAt(-3, 0)
    if d then S.drawer = mkTile(d, "location_community_medical_01_66") end
    local fs = sqAt(0, 2)
    if fs then S.body = makeBody(fs) end
    local ts = sqAt(1, 2)
    if ts then S.body2 = makeBody(ts) end
    say("scene: table " .. tostring(S.table ~= nil) .. " (a table to TCA: " .. tostring(S.table and TCA and TCA.isTableObject and TCA.isTableObject(S.table)) ..
        ", long " .. tostring(S.table and TCA and TCA.isLongTable and TCA.isLongTable(S.table)) .. "), drawer " .. tostring(S.drawer ~= nil) ..
        " (containers " .. tostring(S.drawer and S.drawer:getContainerCount()) .. "), floor body " .. tostring(S.body ~= nil) .. ", second body " .. tostring(S.body2 ~= nil))
end)
at(3, function()
    if not (S.table and S.body2 and TCA and TCA.placeBodyOnTable) then say("NOTE no body put on the table"); return end
    local ok, err = pcall(TCA.placeBodyOnTable, S.body2, S.table, p)
    if not ok then say("ERR placeBodyOnTable: " .. tostring(err)) end
    S.onTable = TCA.findBodyOnTable and TCA.findBodyOnTable(S.table) or nil
    say("a body on the table: " .. tostring(S.onTable ~= nil))
end)

-- 1. the corpse's menu and the examination window
at(5, function()
    if not S.body then return end
    local sx, sy = screenOf(S.body:getX(), S.body:getY(), S.body:getZ())
    local fl = S.body:getSquare():getFloor()
    worldMenuAt(fl, sx, sy)
end)
at(6, function()
    say("corpse menu: " .. table.concat(rowNames(zmenu()), " | "))
    say("corpse submenu opened: " .. tostring(openSub(getText("ContextMenu_TCA_Menu"))))
end)
at(7, function() say("corpse submenu rows: " .. table.concat(rowNames(zmenu()), " | ")); shot("01_menu_corpse") end)
at(10, function()
    closeMenu()
    if not (S.body and TCA_ExamUI) then return end
    local ok, ui = pcall(TCA_ExamUI.open, p, S.body)
    S.exam = ok and ui or nil
    if not ok then say("ERR ExamUI.open: " .. tostring(ui)) end
end)
at(12, function() shot("02_exam") end)
at(15, function() if S.exam then pcall(S.exam.setMode, S.exam, "guide") end end)
at(16, function() shot("03_exam_guide") end)
at(19, function() if S.exam then pcall(S.exam.setMode, S.exam, "wounds") end end)
at(20, function() shot("04_exam_wounds") end)
at(23, function() if S.exam then pcall(S.exam.closeSilently, S.exam) end; S.exam = nil end)

-- 2. the table's menu and the autopsy window, stage by stage, then the report
at(25, function()
    if not S.table then return end
    local sq = S.table:getSquare()
    local sx, sy = screenOf(sq:getX() + 0.5, sq:getY() + 0.5, 0)
    worldMenuAt(S.table, sx, sy)
end)
at(26, function()
    say("table menu: " .. table.concat(rowNames(zmenu()), " | "))
    say("table submenu opened: " .. tostring(openSub(getText("ContextMenu_TCA_Menu"))))
end)
at(27, function() say("table submenu rows: " .. table.concat(rowNames(zmenu()), " | ")); shot("05_menu_table") end)
at(30, function()
    closeMenu()
    if not (S.table and TCA_AutopsyUI) then return end
    local ok, ui = pcall(TCA_AutopsyUI.open, p, S.table)
    S.aut = ok and ui or nil
    if not ok then say("ERR AutopsyUI.open: " .. tostring(ui)) end
    S.last = (TCA and TCA.Autopsy and TCA.Autopsy.getDebugLast) and TCA.Autopsy.getDebugLast() or 0
    say("autopsy window " .. tostring(S.aut ~= nil) .. ", stages 0.." .. tostring(S.last))
end)
at(32, function() shot("06_autopsy_incision") end)
local function stage(sec, pos, name)
    at(sec, function() if S.aut then local ok, e = pcall(S.aut.debugGoTo, S.aut, pos); if not ok then say("ERR debugGoTo " .. pos .. ": " .. tostring(e)) end end end)
    at(sec + 1.5, function() shot(name) end)
end
stage(35, 1, "07_autopsy_open")
stage(38, 2, "08_autopsy_ribs")
stage(41, 3, "09_autopsy_plastron")
stage(44, 4, "10_autopsy_organs")
at(47, function() if S.aut then pcall(S.aut.debugGoTo, S.aut, S.last) end end)
at(48.5, function() shot("11_autopsy_report") end)
at(51, function()
    local u = S.aut
    if u then
        if u.closeSilently then pcall(u.closeSilently, u) elseif u.close then pcall(u.close, u) else pcall(u.removeFromUIManager, u) end
    end
    S.aut = nil
    if TCA_AutopsyUI and TCA_AutopsyUI.instance and TCA_AutopsyUI.instance:isVisible() then pcall(TCA_AutopsyUI.instance.removeFromUIManager, TCA_AutopsyUI.instance) end
end)

-- 3. the reference window (debug only: the table's Debug submenu)
at(53, function()
    if not (S.table and TCA_ReferenceUI) then return end
    local ok, ui = pcall(TCA_ReferenceUI.open, S.table)
    S.ref = ok and ui or nil
    if not ok then say("ERR ReferenceUI.open: " .. tostring(ui)) end
end)
at(55, function() shot("12_reference") end)
at(58, function() if S.ref then pcall(S.ref.onClose, S.ref) end; S.ref = nil end)

-- 4. the morgue drawer's menu, the thermometer's menu
at(60, function()
    if not S.drawer then return end
    local sq = S.drawer:getSquare()
    local sx, sy = screenOf(sq:getX() + 0.5, sq:getY() + 0.5, 0)
    worldMenuAt(S.drawer, sx, sy)
end)
at(61, function() say("drawer menu: " .. table.concat(rowNames(zmenu()), " | ")); shot("13_menu_drawer") end)
at(64, function()
    closeMenu()
    if not S.thermo then return end
    local sx, sy = screenOf(p:getX() + 1, p:getY(), 0)
    mouseOn(sx, sy)
    local ok, err = pcall(ISInventoryPaneContextMenu.createMenu, pn, true, { S.thermo }, sx, sy)
    if not ok then say("ERR thermometer menu: " .. tostring(err)) end
end)
at(65, function() say("thermometer menu: " .. table.concat(rowNames(zmenu()), " | ")); shot("14_menu_thermometer") end)

-- 5. the organ's item card (ZeD has no tooltip; the card in the drawer is where the item's details go)
at(68, function()
    closeMenu()
    if not S.organ then return end
    if not ZeD_CharacterWindow.isOpen(pn) then pcall(ZeD_CharacterWindow.toggleBothPaired, pn) end
end)
at(70, function()
    local win = ZeD_CharacterWindow.getWindow(pn)
    local cnt = win and win._mainContent
    if not (cnt and win._updateDrawer and S.organ) then say("NOTE no card"); return end
    local sel = cnt._selectedItems or {}
    for k in pairs(sel) do sel[k] = nil end
    sel[S.organ] = true
    cnt._selectedItems = sel
    cnt._lastClickedItem = S.organ
    pcall(win._updateDrawer, cnt)
end)
at(72, function() shot("15_organ_card") end)
at(75, function()
    pcall(function() if ZeD_CharacterWindow.isOpen(pn) then ZeD_CharacterWindow.toggleBothPaired(pn) end end)
    mouseOff()
    say("DONE")
end)

local function tick()
    local now = getTimestampMs()
    t0 = t0 or now
    local s = (now - t0) / 1000
    for _, st in ipairs(steps) do
        if not st.done and s >= st.at then
            st.done = true
            local ok, e = pcall(st.fn)
            if not ok then say("ERR at " .. st.at .. " s: " .. tostring(e)) end
        end
    end
    if s > 80 then Events.OnTick.Remove(tick) end
end
Events.OnTick.Add(tick)
say("armed")
