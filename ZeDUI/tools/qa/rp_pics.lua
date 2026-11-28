-- ZeDUI/tools/qa/rp_pics.lua  (Nov 28 2026, QA; tag rp_pics): in game, on the QA save, built on rt_kit.lua (run it
-- first: rp_pics.txt). The in-game pictures for the director's 1.0 visual report: full-screen shots
-- (getCore():TakeFullScreenshot) saved to Zomboid/Screenshots as rp_<name>.png. Each picture waits for its state, read
-- off the window's, the card's or the game's own model (Q.check), and for ZeD's windows, the object card and the menu
-- to stand still 20 frames; a state that never shows is a FAIL and no picture is taken. Model: rt_cards.lua (the item
-- and object cards, the put-back), with the staging of rt_menus.lua and lv_calls.lua (the menu), ocl_tab.lua (laundry,
-- placement), oca_tab.lua (the hutch), ocp_tab.lua (the fluid card), mz_tab.lua (Read Map) and sk_tab.lua (Info).
--   2  rp_ctx_guess      the smart item menu (ZeD_ContextList, the list look) on a bat, opened on its best guess (the
--                        guessed row selected; ZeD_MenuGuess, Nov 24 2026)
--      rp_ctx_moveto     its Move To submenu: the row that names the crate beside him, drawn with the crate's own
--                        strip picture (ZeD_WorldWindow.containerIcon; Nov 24 2026)
--   3  rp_laundry        the laundry card on a washer holding a dirty, bloody, wet shirt: the clothes in the game's words
--                        (LA2, e187914e1)
--      rp_laundry_busy   Door pressed from 3 tiles: the walk queued, every control waiting on it (LA1's one press, one
--                        chain; LA4's Door walks over)
--      rp_laundry_door   the walk done: the washer's drum shown in the Loot pane (LA4)
--      rp_hutch_bird     the hen house card's Info on a hen: the bird's page in the Animals tab, the pad's focus on it
--                        (HU5); SKIP when the save has no ground for a hen house or the game makes no hen
--      rp_hutch_back     B on the bird's page: back on the hen house card (HU5's way back)
--      rp_placement      the placement card on a hammer, the game's gizmo out (PL1: the gizmo is put away on close,
--                        checked after the picture)
--   4  rp_fluid          the fluid card on a rain collector after a pour into a bottle: From and Into side by side
--                        (db6505b2c), the card still on the collector (the repin, 6c563fe36)
--   5  rp_read_pose      Read Map on a town map: the game's own read action, the read pose (B1, 9427f442f; the action's
--                        length held at 300 ticks for the picture)
--      rp_read_map       ZeD's map on the paper at the action's end, the map still on him (B1, MP53, 4f0c99b82)
--   6  rp_survived       the Info tab's "Survived for" line, read from the digital watch he wears (a141491ee)
-- NEVER: a pick on the menu (it is shut), Keep or a pour past the one shown, Grab, Clean, any power on, a stash map read
-- (the paper's reveal, MapUtils.revealKnownArea, is held back for the run; a town map he has read is used when there
-- is one), a real save change beyond the things below.
-- Put back: the menu shut, the cards closed, the actions stopped, the pad let go and the input lock as found, the pointer
-- (parked off the windows for a card's picture) let go, the Context menu look and Menu guess settings and the guess's
-- remembered moves and picks as found, the instant-actions cheat, the read action's length and the reveal, the paper
-- folded, the watch (his own worn again), the list's stacks, the Animals tab's state, everything placed or built taken
-- away (the crate, the washer, the rain collector, the hen and her hen house, the hammer on the floor), the things given
-- taken back, him where he stood, his hands, both windows on Loot. grep "ZEDQA rp_pics".

if not RT then
    print("ZEDQA rp_pics ERR the kit (rt_kit.lua) did not run first")
    print("ZEDQA rp_pics VERDICT FAIL 1")
    print("ZEDQA rp_pics DONE")
    return
end

local Q = RT.make("rp_pics")
local S = { shots = {}, placed = {}, built = {}, builtAt = {}, used = {}, stackWas = {}, back = {}, said = {},
            m = {}, l = {}, h = {}, pl = {}, fl = {}, rm = {}, sv = {} }
local H = {}
S.p, S.pn = RT.p, RT.pn
S.F = RT.focus()
S.RING1 = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 1, 1 }, { -1, -1 }, { 1, -1 }, { -1, 1 } }
S.RING2 = { { 2, 0 }, { -2, 0 }, { 0, 2 }, { 0, -2 }, { 2, 2 }, { -2, -2 }, { 2, -2 }, { -2, 2 }, { 3, 0 }, { -3, 0 } }
S.YARD = { { 4, -4 }, { -4, -4 }, { 4, 4 }, { -4, 4 }, { 5, 0 }, { -5, 0 }, { 0, 5 }, { 0, -5 }, { 6, -6 }, { -6, 6 } }
S.TOWN_MAPS = { "Base.MuldraughMap", "Base.WestpointMap", "Base.RosewoodMap", "Base.RiversideMap", "Base.MarchRidgeMap" }
S.moveTo = getTextOrNull("ContextMenu_Move_To") or "Move To"

-- ===================================================================== small things
function H.px(n) local v = n; pcall(function() v = ZeD.T.px(n) end); return v end
function H.full(w) return math.abs((w or 0) - H.px(480)) <= 1 end
function H.nm(it)
    if it == nil then return "nil" end
    local n = nil
    pcall(function() n = it:getDisplayName() end)
    return tostring(n or it)
end
function H.optVal(o) local v = nil; if o then pcall(function() v = o:getValue() end) end; return v end
function H.setOpt(o, v) if o and v ~= nil then pcall(function() o:setValue(v) end) end end
function H.queue() local q = nil; pcall(function() q = ISTimedActionQueue.getTimedActionQueue(S.p) end); return (q and q.queue) or {} end
function H.qlen() return #H.queue() end
function H.qfirst(ty) for _, a in ipairs(H.queue()) do if a.Type == ty then return a end end; return nil end
function H.qkinds() local o = {}; for _, a in ipairs(H.queue()) do o[#o + 1] = tostring(a.Type) end; return table.concat(o, ", ") end
function H.stopActions() pcall(function() S.p:StopAllActionQueue() end); pcall(function() ISTimedActionQueue.clear(S.p) end) end
function H.instant(on) pcall(function() S.p:setTimedActionInstantCheat(on and true or false) end) end
function H.goTo(x, y, z)
    pcall(function()
        S.p:setX(x); S.p:setY(y); S.p:setZ(z)
        S.p:setLastX(x); S.p:setLastY(y); S.p:setLastZ(z)
    end)
end
function H.home()
    local h = S.home
    if not h then return end
    H.goTo(h.x, h.y, h.z)
    if h.dir then pcall(function() S.p:setDir(h.dir) end) end
end

-- ===================================================================== the pointer (ocl_tab's): getMouseX / getMouseY
-- answer a place off every window and the cursor is hidden while a card's picture is taken, so no hover shows
function H.park(on)
    if on then
        if S.mouse0 then return end
        S.mouse0 = { mx = getMouseX, my = getMouseY }
        getMouseX = function() return -9000 end
        getMouseY = function() return -9000 end
        pcall(function() Mouse.setCursorVisible(false) end)
        return
    end
    local m0 = S.mouse0
    if not m0 then return end
    getMouseX, getMouseY = m0.mx, m0.my
    S.mouse0 = nil
    pcall(function() Mouse.setCursorVisible(true) end)
end

-- ===================================================================== what a panel draws, for a few frames: its
-- drawText calls and ZeD.Text.draw calls on it
function H.capOn(panel)
    H.capOff()
    if not panel then return end
    local c = { w = panel, list = {}, td = ZeD.Text and ZeD.Text.draw, dt = rawget(panel, "drawText"), orig = panel.drawText }
    S.cap = c
    panel.drawText = function(self, str, ...)
        if #c.list < 4000 then c.list[#c.list + 1] = tostring(str) end
        return c.orig(self, str, ...)
    end
    if c.td then
        ZeD.Text.draw = function(p, f, text, ...)
            if p == c.w and #c.list < 4000 then c.list[#c.list + 1] = tostring(text) end
            return c.td(p, f, text, ...)
        end
    end
end
function H.capOff()
    local c = S.cap
    if not c then return {} end
    S.cap = nil
    pcall(rawset, c.w, "drawText", c.dt)
    if c.td then ZeD.Text.draw = c.td end
    return c.list
end
function H.capHas(list, s)
    s = tostring(s or "")
    if s == "" then return false end
    for _, l in ipairs(list or {}) do if string.find(l, s, 1, true) then return true end end
    return false
end

-- ===================================================================== the windows, the card, the menu
function H.content() local w = RT.cw(); return w and w._mainContent end
function H.rowZone(item)
    local c = H.content()
    for _, z in ipairs((c and c._hitZones) or {}) do if z.id == item then return z end end
    return nil
end
function H.wcontent() local w = RT.ww(); return w and w._mainContent end
function H.inList(inv)
    local w = RT.ww()
    for _, c in ipairs((w and w._containers) or {}) do if c.inventory == inv then return c end end
    return nil
end
function H.shownInv()
    local w = RT.ww()
    local e = w and w._containers and w._containers[w._activeContainer or 0]
    return e and e.inventory or nil
end
function H.ccIdx(key)
    local c = H.wcontent()
    for i, h in ipairs((c and c._cc and c._cc.hits) or {}) do if h.key == key then return i end end
    return nil
end
-- the gears button pressed on the container row through the World window's own mouse handler (rt_cards')
function H.pressGears()
    local idx = H.ccIdx("obj:ZeDLaundry")
    if not idx then return false end
    local c = H.wcontent()
    local z = nil
    for _, hz in ipairs((c and c._hitZones) or {}) do if hz.id == "cc:" .. idx then z = hz end end
    if not z then return false end
    pcall(function()
        c:onMouseDown(z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2))
        c:onMouseUp(z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2))
    end)
    return true
end
function H.lootRefresh()
    pcall(function() local lp = getPlayerLoot(S.pn); if lp and lp.refreshBackpacks then lp:refreshBackpacks() end end)
    pcall(function() local w = RT.ww(); if w then w._containersDirty = true; w._containerTimer = 30 end end)
end
function H.ocard() local c = nil; pcall(function() c = ZeD_WorldWindow.getObjectCard(S.pn) end); return c end
function H.entry() local c = H.ocard(); return c and c.entry end
function H.kind() local e = H.entry(); return e and e.def and e.def.id end
function H.tt() local e = H.entry(); return e and e.t end
function H.closeCard() pcall(function() if H.ocard() then ZeD_WorldWindow.closeObjectCard(S.pn) end end) end
function H.zoneFid(fid)
    local c = H.ocard()
    for _, z in ipairs((c and c._lastZones) or {}) do if z.fid == fid then return z end end
    for _, z in ipairs((c and c._zones) or {}) do if z.fid == fid then return z end end
    return nil
end
function H.verb(id)
    local t = H.tt()
    for _, v in ipairs((t and t.verbs) or {}) do if v.id == id then return v end end
    return nil
end
function H.menu()
    local m = nil
    pcall(function() local v = getPlayerContextMenu(S.pn); m = v and v._zedMenu end)
    return m
end
function H.closeMenu()
    local m = H.menu()
    if m then pcall(function() m:close() end) end
    pcall(function() local v = getPlayerContextMenu(S.pn); if v then v:hideAndChildren() end end)
end
function H.same(a, b) return a == b or string.lower(tostring(a)) == string.lower(tostring(b)) end
function H.rowIdx(lv, name)
    for ri, r in ipairs(lv and lv.rows or {}) do if r.def and H.same(r.def.name, name) then return ri end end
    return nil
end
-- what the open item menu guessed and shows (lv_calls' guessRead): the guessed row, its rule, the selection on it
function H.guess()
    local g = {}
    local c = nil
    pcall(function() c = getPlayerContextMenu(S.pn) end)
    if c then g.idx, g.rule = c._zedGuessIdx, c._zedGuessRule end
    local m = H.menu()
    local acts = m and m._ctx and m._ctx.actions
    if g.idx and acts then g.def = acts[g.idx] end
    g.name = g.def and g.def.name
    local lv = m and m._levels and m._levels[1]
    local r = (lv and lv.sel and lv.rows) and lv.rows[lv.sel] or nil
    g.selName = r and r.def and r.def.name
    g.selOk = g.def ~= nil and r ~= nil and r.def == g.def
    g.list = m ~= nil and m._levels ~= nil
    return g
end
function H.rectOf(e)
    if not e then return "-" end
    local s = "?"
    pcall(function()
        if not e:isVisible() then s = "hidden"; return end
        s = math.floor(e:getAbsoluteX()) .. "," .. math.floor(e:getAbsoluteY()) .. "," .. math.floor(e:getWidth()) .. "," .. math.floor(e:getHeight())
    end)
    return s
end
-- the windows, the card, the paper and the menu's levels as they stand this frame (a picture waits for no change)
function H.sig()
    local t = { H.rectOf(RT.cw()), H.rectOf(RT.ww()), H.rectOf(H.ocard()) }
    local w = RT.ww()
    t[#t + 1] = H.rectOf(w and w._mapPopout)
    t[#t + 1] = tostring(w and w._activeTab)
    local m = H.menu()
    for i, lv in ipairs((m and m._levels) or {}) do
        t[#t + 1] = "l" .. i .. ":" .. math.floor(lv.x or 0) .. "," .. math.floor(lv.y or 0) .. "," .. math.floor(lv.w or 0) .. "," .. math.floor(lv.h or 0)
    end
    return table.concat(t, ";")
end

-- ===================================================================== the picture
-- queue: want() holds and the windows stand still for 20 frames, then Zomboid/Screenshots/rp_<name>.png; proof() is the
-- detail line read off the model; park: the pointer off the windows for the picture
-- (H.OFF[name]() true: the part was skipped or failed already, its own line said why: no picture, no second line)
function H.shot(name, what, want, proof, park)
    local st = { n = 0 }
    local gone = function() local g = false; local f = H.OFF[name]; if f then pcall(function() g = f() and true or false end) end; return g end
    Q.step(1, function() st.n, st.sig = 0, nil; if park and not gone() then H.park(true) end end)
    Q.waitFor(1, 900, function()
        if gone() then return true end
        local ok = false
        pcall(function() ok = want() and true or false end)
        local sig = H.sig()
        if ok and sig == st.sig then st.n = st.n + 1 else st.n = 0 end
        st.sig = sig
        return st.n >= 20
    end, function(ok)
        if gone() then st.skipped = true; return end
        local detail = ""
        pcall(function() detail = proof and tostring(proof()) or "" end)
        if Q.check(ok, "picture rp_" .. name .. ": " .. what .. " (on screen, still for 20 frames)", detail) then
            local file = "rp_" .. name .. ".png"
            local okS, e = pcall(function() getCore():TakeFullScreenshot(file) end)
            if okS then
                S.shots[#S.shots + 1] = file
                Q.say("PICTURE Zomboid/Screenshots/" .. file .. " | " .. what)
            else
                Q.check(false, "picture " .. file .. " taken", tostring(e))
            end
        end
    end)
    Q.waitFor(1, 900, function()
        -- (a 4K picture stalls the frames about 1.5 s; none taken, no wait)
        if st.skipped then return true end
        st.t = st.t or getTimestampMs()
        return getTimestampMs() - st.t >= 1500
    end, function() end)
    Q.step(1, function() if park then H.park(false) end end)
end
-- each picture's part skipped or failed already
H.OFF = {
    ctx_guess = function() return S.m.off end,
    ctx_moveto = function() return S.m.off or S.m.noMove or S.crate == nil end,
    laundry = function() return S.l.off end,
    laundry_busy = function() return S.l.off or S.l.noBusy end,
    laundry_door = function() return S.l.off or S.l.noBusy end,
    hutch_bird = function() return S.h.off end,
    hutch_back = function() return S.h.off end,
    placement = function() return S.pl.off end,
    fluid = function() return S.fl.off end,
    read_pose = function() return S.rm.off end,
    read_map = function() return S.rm.off end,
    survived = function() return S.sv.off end,
}

-- ===================================================================== the pad on the World window (ocl_tab's)
function H.lockFound()
    local key = nil
    pcall(function()
        local zo = PZAPI.ModOptions:getOptions("ZeD_UI")
        local o = zo and zo.dict and zo.dict.inputModeLock
        local keys = ZeD.Settings.inputLockKeys
        if o and keys then key = keys[o:getValue() or 1] end
    end)
    if key == nil then pcall(function() local md = S.p:getModData().ZeD_Gamepad; key = md and md.inputModeLock end) end
    return key or "auto"
end
function H.padOn()
    local Det = ZeD.Input and ZeD.Input.Detector
    if not (Det and Det.setLockedMode and S.F) then return false end
    if S.lockWas == nil then S.lockWas = H.lockFound() end
    pcall(Det.setLockedMode, "gamepad")
    S.back.pad = true
    local w = RT.ww()
    if w and S.F.claimFocus then pcall(S.F.claimFocus, w) end
    return true
end
function H.padOff()
    if not S.back.pad then return end
    S.back.pad = nil
    for _, b in ipairs({ "A", "B", "X", "Y" }) do RT.pad(b, nil) end
    pcall(function() S.F.releaseFocus(S.pn) end)
    local Det = ZeD.Input and ZeD.Input.Detector
    pcall(function()
        Det.setLockedMode(nil)
        if S.lockWas == "kbm" or S.lockWas == "gamepad" then Det.setLockedMode(S.lockWas) end
    end)
end
function H.focusCard(fid)
    local w = RT.ww()
    if not (w and S.F and S.F.focusWhere and fid) then return false end
    pcall(S.F.claimFocus, w)
    local e = nil
    pcall(function() e = S.F.focusWhere(w, "worldItemCard", function(el) return el.id == fid end) end)
    return e ~= nil
end
function H.focusedId()
    local id = nil
    pcall(function()
        local w = RT.ww()
        local el = S.F.liveElement and S.F.liveElement(w) or S.F.getFocusedElement(w)
        id = el and el.id or nil
    end)
    return id
end
-- queue: a tap on the World window, down through the QA hook and FocusManager's dispatch, up 4 frames later, then let go
function H.tap(name, joy, gate)
    local st = {}
    Q.step(1, function()
        local w = RT.ww()
        if not w or (gate and not gate()) then return end
        st.on = true
        RT.pad(name, true)
        RT.padDown(Joypad[joy], w)
    end)
    Q.step(4, function() if st.on then RT.pad(name, false) end end)
    Q.step(4, function() if st.on then RT.pad(name, nil) end end)
end

-- ===================================================================== the world (rt_cards' and ocl_tab's)
function H.sq(dx, dy)
    local h = S.home
    if not h then return nil end
    return getCell():getGridSquare(math.floor(h.x) + dx, math.floor(h.y) + dy, math.floor(h.z))
end
function H.sqKey(sq) return sq:getX() .. "," .. sq:getY() .. "," .. sq:getZ() end
function H.useSq(sq) if sq then S.used[H.sqKey(sq)] = true end end
function H.isFree(sq)
    local good = false
    pcall(function()
        good = sq ~= nil and sq:getFloor() ~= nil and sq:isFree(false) and not sq:HasTree()
            and sq:getObjects():size() <= 1 and sq:getWorldObjects():size() == 0 and sq:getVehicleContainer() == nil
    end)
    return good
end
function H.freeSq(offsets)
    for _, o in ipairs(offsets) do
        local sq = H.sq(o[1], o[2])
        if sq and not S.used[H.sqKey(sq)] and H.isFree(sq) then return sq end
    end
    return nil
end
function H.removeObj(obj)
    if not obj then return end
    local sq = nil
    pcall(function() sq = obj:getSquare() end)
    pcall(function() local ct = obj:getContainer(); if ct then ct:removeAllItems() end end)
    if sq then
        pcall(function() sq:transmitRemoveItemFromSquare(obj) end)
        pcall(function() if obj:getObjectIndex() >= 0 then sq:RemoveTileObject(obj) end end)
        pcall(function() sq:getSpecialObjects():remove(obj) end)
        pcall(function() sq:RecalcProperties() end)
    end
    pcall(function() if instanceof(obj, "IsoGenerator") then obj:remove() end end)
end
function H.objLeft(obj)
    local idx = -1
    if obj then pcall(function() idx = obj:getObjectIndex() end) end
    return idx >= 0
end
-- a thing off the floor (its world object) and out of any container
function H.removeItem(it)
    if not it then return end
    pcall(function()
        local wo = it:getWorldItem()
        if wo then
            local sq = wo:getSquare()
            if sq then pcall(function() sq:transmitRemoveItemFromSquare(wo) end) end
            pcall(function() wo:removeFromWorld() end)
            pcall(function() wo:removeFromSquare() end)
            pcall(function() it:setWorldItem(nil) end)
        end
    end)
    pcall(function() local c = it:getContainer(); if c then c:Remove(it) end end)
end
function H.laundryTile(cls)
    for i = 0, 47 do
        local name = "appliances_laundry_01_" .. i
        local spr = getSprite(name)
        local props = spr and spr:getProperties()
        if props and props:has("IsoType") and props:get("IsoType") == cls then return name end
    end
    return nil
end
function H.mkCrate(sq)
    local c = nil
    pcall(function()
        local o = IsoObject.new(getCell(), sq, "carpentry_01_16")
        o:createContainersFromSpriteProperties()
        sq:AddTileObject(o)
        local inv = o:getContainer()
        if inv then
            pcall(function() inv:setExplored(true) end)
            c = { obj = o, inv = inv, sq = sq }
        end
    end)
    if c then S.placed[#S.placed + 1] = c.obj; H.useSq(sq) end
    return c
end
function H.findInfo(full)
    local infos = SpriteConfigManager.GetObjectInfoList()
    for i = 0, infos:size() - 1 do
        local info = infos:get(i)
        local parent = info:getScript() and info:getScript():getParent()
        if parent and tostring(parent:getScriptObjectFullType()) == full then return info end
    end
    return nil
end
function H.snapshot(cx, cy, cz, r)
    local set = {}
    for y = cy - r, cy + r do
        for x = cx - r, cx + r do
            local sq = getCell():getGridSquare(x, y, cz)
            if sq then
                local objs = sq:getObjects()
                for i = 0, objs:size() - 1 do set[objs:get(i)] = true end
            end
        end
    end
    return set
end
-- an entity built with the game's build code (the build cheat, rt_cards' H.build); returns the new objects. The
-- squares it took are kept with what stood there before, so an object the game rebuilds there later goes too.
function H.build(full, offsets)
    local info = H.findInfo(full)
    if not info then return nil, "no entity info for " .. full end
    local pz = math.floor(S.home.z)
    for _, o in ipairs(offsets) do
        local sq = H.sq(o[1], o[2])
        if sq and not S.used[H.sqKey(sq)] and H.isFree(sq) then
            local x, y = sq:getX(), sq:getY()
            local before = H.snapshot(x, y, pz, 2)
            local cheatWas = false
            pcall(function() cheatWas = S.p:isBuildCheat() end)
            pcall(function() S.p:setBuildCheat(true) end)
            local okB = pcall(function()
                local b = ISBuildIsoEntity:new(S.p, info, 1, ISInventoryPaneContextMenu.getContainers(S.p))
                b.buildCheat = true
                b.player = S.pn
                b.sq = sq
                if b:isValid(sq) then b:create(x, y, pz, false, nil) end
            end)
            pcall(function() S.p:setBuildCheat(cheatWas and true or false) end)
            if okB then
                local new = {}
                for obj in pairs(H.snapshot(x, y, pz, 2)) do
                    if not before[obj] then new[#new + 1] = obj; S.built[#S.built + 1] = obj end
                end
                if #new > 0 then
                    H.useSq(sq)
                    for _, obj in ipairs(new) do
                        local osq = nil
                        pcall(function() osq = obj:getSquare() end)
                        if osq then S.builtAt[#S.builtAt + 1] = { sq = osq, before = before } end
                    end
                    return new
                end
            end
        end
    end
    return nil, "no room to build " .. full
end
-- the built squares cleared of what the build (or the game's rebuild of it) left there
function H.unbuild()
    for _, o in ipairs(S.built) do H.removeObj(o) end
    for _, b in ipairs(S.builtAt) do
        pcall(function()
            local objs = b.sq:getObjects()
            local gone = {}
            for i = 0, objs:size() - 1 do
                local o = objs:get(i)
                if not b.before[o] and not instanceof(o, "IsoWorldInventoryObject") and not instanceof(o, "IsoMovingObject") then gone[#gone + 1] = o end
            end
            for _, o in ipairs(gone) do H.removeObj(o) end
        end)
    end
    S.built, S.builtAt = {}, {}
end
function H.fcOf(x) local fc = nil; if x ~= nil then pcall(function() fc = x:getFluidContainer() end) end; return fc end
function H.amt(fc) local a = -1; if fc then pcall(function() a = fc:getAmount() end) end; return a end
function H.objOn(sq, cls)
    if not sq then return nil end
    local o = nil
    pcall(function()
        local objs = sq:getObjects()
        for k = 0, objs:size() - 1 do
            local x = objs:get(k)
            if not o and instanceof(x, cls) then o = x end
        end
    end)
    return o
end
-- the gizmo of the game's Extended Placement shown (ocl_tab's)
function H.gizmoUp()
    local up = nil
    pcall(function()
        local G = Gizmos.getInstance()
        local a, b = G:getTranslateGizmo(S.pn), G:getRotateGizmo(S.pn)
        up = ((a ~= nil and a:isVisible()) or (b ~= nil and b:isVisible())) and true or false
    end)
    return up
end
function H.doing(it) local d = nil; pcall(function() d = it:isDoingExtendedPlacement() and true or false end); return d end

-- ===================================================================== the hen house (oca_tab's)
function H.breed(kind) local b = nil; pcall(function() b = AnimalDefinitions.getDef(kind):getBreeds():get(0) end); return b end
function H.spawnHen()
    local a = nil
    pcall(function() a = addAnimal(getCell(), 0, 0, 0, "hen", H.breed("hen")) end)
    if not a then return nil end
    pcall(function() a:getModData().ZeDQA_spawned = true end)
    pcall(function() a:setDebugStress(0) end)
    pcall(function() local b = a:getBehavior(); if b then b:setBlockMovement(true) end end)
    return a
end
function H.yardFree(sq)
    if not sq then return false end
    for dy = -2, 2 do
        for dx = -2, 2 do
            local s = getCell():getGridSquare(sq:getX() + dx, sq:getY() + dy, sq:getZ())
            if not (s and H.isFree(s) and not S.used[H.sqKey(s)]) then return false end
            local out = false
            pcall(function() out = s:isOutside() end)
            if not out then return false end
        end
    end
    return true
end
function H.mkHutch()
    local def = nil
    pcall(function() def = HutchDefinitions.hutchs.hutchhen end)
    if not def then return nil, "no hen house definition (HutchDefinitions.hutchs.hutchhen)" end
    for _, o in ipairs(S.YARD) do
        local sq = H.sq(o[1], o[2])
        if H.yardFree(sq) then
            pcall(function() local h = IsoHutch.new(sq, true, def.baseSprite, def, nil); h:transmitCompleteItemToClients() end)
            local h = H.objOn(sq, "IsoHutch")
            pcall(function() h = h and (h:getHutch() or h) end)
            if h then
                pcall(function() if h:isOpen() then h:toggleDoor() end end)
                pcall(function() if h:isEggHatchDoorOpen() then h:toggleEggHatchDoor() end end)
                pcall(function() h:setHutchDirt(0) end)
                for dy = -2, 2 do for dx = -2, 2 do H.useSq(getCell():getGridSquare(sq:getX() + dx, sq:getY() + dy, sq:getZ())) end end
                return h
            end
        end
    end
    return nil, "no 5 x 5 of open ground outdoors within 6 tiles of him"
end
function H.henAway(h, a)
    if not a then return end
    pcall(function() local hh = a:getHutch() or h; if hh then hh:tryFindAndRemoveAnimalFromNestBox(a); hh:removeAnimal(a) end end)
    pcall(function() if getCell():getAnimals():contains(a) then a:removeFromWorld(); a:removeFromSquare() end end)
end
function H.hutchAway(h)
    if not h then return end
    pcall(function()
        for b = 0, h:getMaxNestBox() do
            local nb = h:getNestBox(b)
            for _ = 1, 14 do if not nb or nb:getEggsNb() <= 0 then break end; nb:removeEgg(0) end
        end
    end)
    pcall(function() h:removeHutch() end)
end
function H.atState() local w = RT.ww(); local st = nil; pcall(function() st = ZeD.AnimalsTab.getState(w) end); return st end

-- ===================================================================== Read Map (mz_tab's)
function H.paperUp(item)
    local w = RT.ww()
    if not (w and w._mapPopout and w._mapPaperItem) then return false end
    local mp = w._worldMapPanel
    local vis = false
    pcall(function() vis = w._mapPopout:isReallyVisible() and mp ~= nil and mp:isReallyVisible() and mp._isPopoutMap == true end)
    return vis and (item == nil or w._mapPaperItem == item)
end
-- a town map to read: one he has read before when there is one (the game keeps no way to unread one)
function H.townMap()
    local first = nil
    for _, ft in ipairs(S.TOWN_MAPS) do
        local known = false
        pcall(function() known = getScriptManager():FindItem(ft) ~= nil end)
        if known then
            local it = RT.give(ft)
            local read = false
            pcall(function() read = S.p:hasReadMap(it) and true or false end)
            if it and read then
                if first then H.removeItem(first) end
                return it, true
            end
            if it then if first then H.removeItem(it) else first = it end end
        end
    end
    return first, false
end
function H.paperBack()
    local w = RT.ww()
    pcall(function() if w and w._mapPopout then ZeD.MapsTab.closePopout(w, true) end end)
    if not RT.ww() then pcall(ZeD_WorldWindow.open, S.pn) end
end
function H.readBack()
    if S.rm.durSet then pcall(rawset, ISReadMapItem, "getDuration", S.rm.dur); S.rm.durSet = nil end
    if S.rm.rkaSet then MapUtils.revealKnownArea = S.rm.rka; S.rm.rkaSet = nil end
end

-- ===================================================================== setup
Q.step(2, function()
    if getGameSpeed() <= 0 then pcall(ZEDQA_SPEED or setGameSpeed, 1) end
    S.home = { x = S.p:getX(), y = S.p:getY(), z = S.p:getZ() }
    pcall(function() S.home.dir = S.p:getDir() end)
    S.pairWas = RT.isOpen()
    RT.pairOpen()
    S.handWas = { S.p:getPrimaryHandItem(), S.p:getSecondaryHandItem() }
    H.stopActions()
    pcall(function() S.instWas = S.p:isTimedActionInstantCheat() and true or false end)
    S.ctxWas = H.optVal(ZeD.Settings and ZeD.Settings.contextStyleOption)
    S.guessWas = H.optVal(ZeD.Settings and ZeD.Settings.menuGuessOption)
    local G = ZeD.MenuGuess
    if G then S.gMove, S.gPicks, S.gLast = G._moves[S.pn], G._picks[S.pn], G.last and G.last[S.pn] end
    local st = H.atState()
    if st then S.at0 = { submode = st.submode, view = st.view, zoneName = st.zoneName, animalRef = st.animalRef, prevView = st.prevView } end
    Q.say("as found: at " .. math.floor(S.home.x) .. "," .. math.floor(S.home.y) .. "," .. math.floor(S.home.z) .. ", screen " .. RT.core:getScreenWidth() .. "x" .. RT.core:getScreenHeight()
        .. ", Context menu look " .. tostring(S.ctxWas) .. ", Menu guess " .. tostring(S.guessWas) .. ", Lite " .. tostring(ZeD.Settings and ZeD.Settings.lite and ZeD.Settings.lite()))
end)
Q.step(20, function()
    RT.charTab("loot")
    RT.worldTab("loot")
    H.closeCard()
    Q.check(RT.cw() ~= nil and RT.ww() ~= nil and H.content() ~= nil, "the Character and World windows are open on Loot")
end)

-- ===================================================================== 2. the smart item menu (ZeD_ContextList)
Q.step(4, function()
    local Se = ZeD.Settings
    if not (ZeD.MenuGuess and Se and Se.menuGuessOption and Se.contextStyleOption) then S.m.off = true; Q.skip("2: the smart menu's pictures", "ZeD_MenuGuess or its settings are not loaded"); return end
    if Se.lite and Se.lite() then S.m.off = true; Q.skip("2: the smart menu's pictures", "Style is Lite: the item menu opens on its first row (no guess) and in the strip look"); return end
    H.setOpt(Se.contextStyleOption, 2)   -- (the list look)
    H.setOpt(Se.menuGuessOption, 2)      -- (On)
    local G = ZeD.MenuGuess
    G._moves[S.pn], G._picks[S.pn] = nil, nil   -- (the bat's main use is the guess: no remembered move or pick)
    S.bat = RT.give("Base.BaseballBat")
    if not S.bat then S.m.off = true; Q.check(false, "2: a bat is given"); return end
    local c = H.content()
    if c then
        c._expandedStacks = c._expandedStacks or {}
        local ft = S.bat:getFullType()
        if S.stackWas[ft] == nil then S.stackWas[ft] = c._expandedStacks[ft] or false end
        c._expandedStacks[ft] = true
    end
    local sq = H.freeSq(S.RING1)
    S.crate = sq and H.mkCrate(sq) or nil
    if S.crate then
        pcall(function() S.crate.inv:AddItem("Base.Plank") end)
        H.lootRefresh()
    else
        Q.skip("2: the crate beside him (Move To's container row)", "no free square beside him")
    end
end)
Q.waitFor(5, 600, function() return S.m.off or S.crate == nil or H.inList(S.crate.inv) ~= nil end, function(ok)
    if S.m.off or not S.crate then return end
    Q.check(ok, "2: the crate is in the World window's container list")
    pcall(ZeD_WorldWindow.selectContainer, S.crate.inv, 60, S.pn)
end)
Q.waitFor(5, 600, function() return S.m.off or S.crate == nil or H.shownInv() == S.crate.inv end, function(ok)
    if S.m.off or not S.crate then return end
    Q.check(ok, "2: the World window shows the crate (Move To's loot row names it)", "shown " .. tostring(H.shownInv()))
end)
Q.step(4, function()
    if S.m.off then return end
    H.closeMenu()
    -- the menu at the bat's row (its place in the Character window's list), as a right-click there makes it (the
    -- game's createMenu, lv_calls' openMenu); the screen's middle when the row is not drawn
    local x, y = math.floor(RT.core:getScreenWidth() / 2), math.floor(RT.core:getScreenHeight() / 2)
    local c, z = H.content(), H.rowZone(S.bat)
    if c and z then
        x = math.floor(c:getAbsoluteX() + z.x + z.w / 2)
        y = math.floor(c:getAbsoluteY() + z.y + z.h / 2)
        S.m.at = "the bat's row"
    else
        S.m.at = "the screen's middle (the bat's row was not drawn)"
    end
    local ok, e = pcall(function() ISInventoryPaneContextMenu.createMenu(S.pn, true, { S.bat }, x, y) end)
    if not ok then S.m.off = true; Q.check(false, "2: the game's item menu is built on the bat", tostring(e)) end
end)
Q.waitFor(2, 180, function() return S.m.off or H.menu() ~= nil end, function(ok)
    if S.m.off then return end
    local m = H.menu()
    if not Q.check(ok and m ~= nil and m.Type == "ZeD_ContextList", "2: the item menu opens as ZeD's list (ZeD_ContextList) on the bat", "menu " .. tostring(m and m.Type) .. " at " .. tostring(S.m.at)) then S.m.off = true end
end)
H.shot("ctx_guess", "the smart item menu on a bat, opened on its best guess (the guessed row selected)", function()
    local g = H.guess()
    return not S.m.off and g.list and g.idx ~= nil and g.selOk
end, function()
    local g = H.guess()
    return "guess " .. tostring(g.rule) .. " on row " .. tostring(g.idx) .. " \"" .. tostring(g.name) .. "\", the selection \"" .. tostring(g.selName) .. "\" on it " .. tostring(g.selOk)
        .. "; opened at " .. tostring(S.m.at)
end)
Q.step(2, function()
    if S.m.off then return end
    local m = H.menu()
    local lv = m and m._levels and m._levels[1]
    local ri = H.rowIdx(lv, S.moveTo)
    if not ri then S.m.noMove = true; Q.check(false, "2: the item menu has " .. S.moveTo, "no such row"); return end
    lv.sel = ri
    m:confirm(1)   -- (a row with a submenu: the menu's confirm opens it, as a click or the pad's Right does)
end)
Q.step(4, function()
    if S.m.off or S.m.noMove then return end
    local m = H.menu()
    local sub = m and m._levels and m._levels[2]
    local want = S.crate and S.crate.inv
    for k, r in ipairs((sub and sub.rows) or {}) do
        local o = r.def and r.def.vanillaRef
        local inv = nil
        if o then
            pcall(function()
                if o.onSelect == ISInventoryPaneContextMenu.onPutItems then inv = getPlayerLoot(S.pn).inventory
                elseif o.param1 ~= nil and instanceof(o.param1, "ItemContainer") then inv = o.param1 end
            end)
        end
        if want and inv == want and not S.m.ri then S.m.ri, S.m.def = k, r.def end
    end
    if S.m.ri then sub.sel = S.m.ri end
    if want then pcall(function() S.m.icon = ZeD_WorldWindow.containerIcon(want, S.pn) end) end
end)
H.shot("ctx_moveto", "the item menu's Move To submenu: the crate's row drawn with the crate's strip picture", function()
    local m = H.menu()
    local sub = m and m._levels and m._levels[2]
    return not (S.m.off or S.m.noMove) and S.crate ~= nil and sub ~= nil and S.m.def ~= nil and S.m.def.iconTexture ~= nil and S.m.def.iconTexture == S.m.icon
end, function()
    local m = H.menu()
    local sub = m and m._levels and m._levels[2]
    local tex = nil
    pcall(function() tex = S.m.def and S.m.def.iconTexture and S.m.def.iconTexture:getName() end)
    return tostring(sub and #(sub.rows or {})) .. " rows under " .. S.moveTo .. "; the crate's row " .. tostring(S.m.ri) .. " \"" .. tostring(S.m.def and S.m.def.name) .. "\", its picture "
        .. tostring(tex) .. " (the strip's own " .. tostring(S.m.icon ~= nil and S.m.def ~= nil and S.m.def.iconTexture == S.m.icon) .. ")"
end)
Q.step(2, function()
    H.closeMenu()
    -- (the crate goes now, so the later pictures show the ground as he found it; checked gone at the end)
    if S.crate then H.removeObj(S.crate.obj); H.lootRefresh() end
    if not S.m.off then
        local Se = ZeD.Settings
        H.setOpt(Se.contextStyleOption, S.ctxWas)
        H.setOpt(Se.menuGuessOption, S.guessWas)
        Q.check(H.menu() == nil, "2: the item menu is shut, nothing picked")
    end
end)

-- ===================================================================== 3. the laundry card (LA1, LA2, LA4)
Q.step(10, function()
    H.closeCard()
    H.home()
    RT.worldTab("loot")
    local tile = H.laundryTile("IsoClothingWasher")
    local sq = H.freeSq(S.RING1)
    if not (tile and sq) then S.l.off = true; Q.skip("3: the laundry pictures", "no washer tile (" .. tostring(tile) .. ") or no free square beside him"); return end
    local ok = pcall(function()
        S.washer = IsoClothingWasher.new(getCell(), sq, getSprite(tile))
        pcall(function() S.washer:createContainersFromSpriteProperties() end)
        pcall(function() S.washer:createFluidContainersFromSpriteProperties() end)
        sq:AddSpecialObject(S.washer)
        if S.washer:getObjectIndex() < 0 then sq:AddTileObject(S.washer) end
    end)
    if S.washer then S.placed[#S.placed + 1] = S.washer; H.useSq(sq); S.l.sq = sq end
    local inv = S.washer and S.washer:getContainer()
    if not (ok and inv) then S.l.off = true; Q.check(false, "3: a washer placed beside him", tile); return end
    pcall(function() inv:setExplored(true) end)
    for _, ft in ipairs({ "Base.Shirt_FormalWhite", "Base.Tshirt_DefaultTEXTURE_TINT", "Base.Tshirt_WhiteTINT" }) do
        if not S.shirt then pcall(function() S.shirt = inv:AddItem(ft) end) end
    end
    if S.shirt then
        -- (Clothing's own setters; a dirty, bloody, wet shirt: the card names each state in the game's words)
        pcall(function() S.shirt:setDirtiness(60) end)
        pcall(function() S.shirt:setBloodLevel(40) end)
        pcall(function() S.shirt:setWetness(30) end)
    end
    Q.check(S.shirt ~= nil, "3: a washer beside him with a dirty, bloody, wet shirt in it", tile .. ", " .. H.nm(S.shirt))
    H.lootRefresh()
end)
Q.waitFor(5, 600, function() return S.l.off or H.inList(S.washer:getContainer()) ~= nil end, function(ok)
    if S.l.off then return end
    Q.check(ok, "3: the washer is in the World window's container list")
    pcall(ZeD_WorldWindow.selectContainer, S.washer:getContainer(), 60, S.pn)
end)
Q.waitFor(5, 600, function() return S.l.off or H.ccIdx("obj:ZeDLaundry") ~= nil end, function(ok)
    if S.l.off then return end
    if not (ok and H.pressGears()) then
        Q.say("NOTE 3: no gears button on the washer's row this frame: the card opened by ZeD.ObjectCardLaundry.open")
        pcall(function() ZeD.ObjectCardLaundry.open(S.p, S.washer) end)
    end
end)
Q.waitFor(2, 600, function()
    local e = H.entry()
    return S.l.off or (e ~= nil and e.def.id == "laundry" and e.t and e.t.obj == S.washer and e.t.d ~= nil)
end, function(ok)
    if S.l.off then return end
    if not Q.check(ok, "3: ZeD's laundry card opens on the washer", tostring(H.kind())) then S.l.off = true; return end
    H.capOn(H.ocard())
end)
Q.step(4, function()
    local list = H.capOff()
    if S.l.off then return end
    local d = H.tt().d
    S.l.words, S.l.missing = {}, {}
    for _, s in ipairs(d.states or {}) do
        local wd = ZeD.tr(s.key)
        S.l.words[#S.l.words + 1] = wd
        if not H.capHas(list, wd) then S.l.missing[#S.l.missing + 1] = wd end
    end
end)
H.shot("laundry", "the laundry card, the clothes inside in the game's words (LA2)", function()
    return not S.l.off and H.kind() == "laundry" and #(S.l.words or {}) > 0 and #(S.l.missing or {}) == 0
end, function()
    local d = H.tt() and H.tt().d
    return "the card names " .. table.concat(S.l.words or {}, ", ") .. " (not drawn: " .. table.concat(S.l.missing or {}, ", ") .. "); the game: dirt " .. tostring(d and d.dirt)
        .. ", blood " .. tostring(d and d.blood) .. ", wet " .. tostring(d and d.wet) .. "; on " .. tostring(d and d.on)
end, true)
-- LA1 / LA4: Door from 3 tiles: the walk over is queued and every control waits on it
Q.step(2, function()
    if S.l.off then return end
    local sq = S.l.sq
    H.goTo(sq:getX() - 2.5, sq:getY() + 0.5, sq:getZ())
end)
Q.waitMs(700)
Q.step(2, function()
    if S.l.off then return end
    local z = H.zoneFid("ldy:door")
    if not (H.kind() == "laundry" and z and z.run) then
        S.l.noBusy = true
        Q.check(false, "3: the card's Door is live from 3 tiles", "card " .. tostring(H.kind()) .. ", the Door's zone " .. tostring(z ~= nil))
        return
    end
    pcall(z.run, H.ocard(), S.p)
end)
H.shot("laundry_busy", "the laundry card while the Door's walk is under way: every control waits (LA1, LA4)", function()
    if S.l.off or S.l.noBusy or H.kind() ~= "laundry" then return false end
    local busy = false
    pcall(function() busy = ZeD.ObjectCardLaundry.chainBusy(H.tt(), S.p) and true or false end)
    local z = H.zoneFid("ldy:door")
    return busy and z ~= nil and z.run == nil and H.qlen() > 0
end, function()
    local z = H.zoneFid("ldy:door")
    return "the queue " .. H.qkinds() .. "; the Door's zone live " .. tostring(z and z.run ~= nil) .. ", its help \"" .. tostring(z and z.help) .. "\""
end, true)
Q.waitFor(2, 900, function() return S.l.off or S.l.noBusy or H.qlen() == 0 end, function(ok)
    if S.l.off or S.l.noBusy then return end
    if not ok then Q.say("NOTE 3: the Door's walk did not end in time (" .. H.qkinds() .. "): stopped"); H.stopActions() end
end)
H.shot("laundry_door", "the Door walked over: the washer's drum shown in the Loot pane (LA4)", function()
    return not (S.l.off or S.l.noBusy) and H.shownInv() == S.washer:getContainer()
end, function()
    return "the Loot pane shows the washer " .. tostring(H.shownInv() == (S.washer and S.washer:getContainer())) .. ", the card " .. tostring(H.kind())
end, true)
Q.step(2, function()
    H.stopActions()
    H.closeCard()
    H.home()
    -- (the washer and the shirt go now; checked gone at the end)
    if S.washer then H.removeObj(S.washer); H.lootRefresh() end
end)

-- ===================================================================== 3. the hen house card's way back (HU5)
Q.step(10, function()
    RT.worldTab("loot")
    if not (IsoHutch and HutchDefinitions and addAnimal and ISHutchMenu and ISHutchMenu.onInfo and ZeD.AnimalsTab) then
        S.h.off = true
        Q.skip("3: the hen house pictures (HU5)", "this game has no hen house or animal spawn to stage (IsoHutch, addAnimal, ISHutchMenu, ZeD.AnimalsTab)")
        return
    end
    local h, why = H.mkHutch()
    if not h then S.h.off = true; Q.skip("3: the hen house pictures (HU5)", tostring(why)); return end
    S.hutch = h
    S.hen = H.spawnHen()
    if not S.hen then S.h.off = true; Q.skip("3: the hen house pictures (HU5)", "the game's addAnimal made no hen here"); return end
    pcall(function() S.hen:getData():setPreferredHutchPosition(0); S.hutch:addAnimalInside(S.hen) end)
    local e = nil
    pcall(function() e = S.hutch:getEntrySq() end)
    if e then H.goTo(e:getX() + 0.5, e:getY() + 0.5, e:getZ()) end
end)
Q.step(10, function()
    if S.h.off then return end
    pcall(function() ISHutchMenu.onInfo(S.hutch, S.p) end)
end)
Q.waitFor(2, 600, function()
    if S.h.off then return true end
    local t = H.tt()
    return H.kind() == "hutch" and t ~= nil and t.d ~= nil and #(t.d.birds or {}) > 0
end, function(ok)
    if S.h.off then return end
    if not ok then
        local t = H.tt()
        if H.kind() == "hutch" and t and t.d and #(t.d.birds or {}) == 0 then
            S.h.off = true
            Q.skip("3: the hen house pictures (HU5)", "the hen house card opened with no bird in it (the hen did not go inside)")
        else
            S.h.off = true
            Q.check(false, "3: the game's Info opens the hen house card", "card " .. tostring(H.kind()))
        end
    end
end)
-- (Nov 28 2026, QA: the card shows its birds only with the roost door open (d.roostShown); a hen house built for the
-- picture starts shut. The game's own door toggle; the hen house is taken away in the put back.)
Q.step(2, function()
    if S.h.off then return end
    pcall(function() if not S.hutch:isOpen() then S.hutch:toggleDoor() end end)
end)
Q.waitFor(2, 300, function()
    if S.h.off then return true end
    local t = H.tt()
    -- (with the door open a hen walks out by day: she is put back on her perch until the card lists her)
    if t and t.d and t.d.roostShown == true and #(t.d.birds or {}) == 0 and S.hen then
        pcall(function() S.hen:getData():setPreferredHutchPosition(0); S.hutch:addAnimalInside(S.hen) end)
    end
    return t ~= nil and t.d ~= nil and t.d.roostShown == true and #(t.d.birds or {}) > 0
end, function(ok)
    if S.h.off then return end
    if not Q.check(ok, "3: the hen house's door is open, so the card lists its birds") then S.h.off = true end
end)
Q.step(4, function()
    if S.h.off then return end
    H.padOn()
    local t = H.tt()
    local b = t and t.d and t.d.birds and t.d.birds[1]
    if not b then S.h.off = true; Q.skip("3: the hen house pictures (HU5)", "the hen left the hen house once its door opened"); return end
    S.h.fid = "hutch:bird:" .. tostring(b.i) .. ":info"
end)
-- (Nov 28 2026, QA: the first run missed this stop; the wait is longer and a miss names the card's stops)
function H.cardStops()
    local w, o = RT.ww(), {}
    for _, z in ipairs((w and w._focusRing) or {}) do
        if z.zone == "worldItemCard" then for _, e in ipairs(z.elements or {}) do o[#o + 1] = tostring(e.id) end end
    end
    return table.concat(o, " ")
end
Q.waitFor(2, 400, function() return S.h.off or H.focusCard(S.h.fid) end, function(ok)
    if S.h.off then return end
    if not Q.check(ok, "3: the pad's focus lands on the hen's Info", S.h.fid .. "; the card's stops: " .. H.cardStops() .. "; card " .. tostring(H.kind())) then S.h.off = true end
end)
H.tap("A", "AButton", function() return not S.h.off end)
Q.waitMs(900)
H.shot("hutch_bird", "the hen house card's Info on a hen: her page in the Animals tab, the pad's focus on it (HU5)", function()
    local w, st = RT.ww(), H.atState()
    return not S.h.off and w ~= nil and w._activeTab == "animals" and st ~= nil and st.view == "animal" and st.animalRef == S.hen
end, function()
    local w, st = RT.ww(), H.atState()
    return "the World window's tab " .. tostring(w and w._activeTab) .. ", the page " .. tostring(st and st.view) .. " on the hen " .. tostring(st and st.animalRef == S.hen)
        .. ", the pad on " .. tostring(H.focusedId()) .. ", the way back kept " .. tostring(w and w._animalsReturnCard ~= nil)
end, true)
H.tap("B", "BButton", function() return not S.h.off end)
Q.waitMs(900)
H.shot("hutch_back", "B on the hen's page: back on the hen house card (HU5's way back)", function()
    local t = H.tt()
    return not S.h.off and H.kind() == "hutch" and t ~= nil and t.obj == S.hutch
end, function()
    local w = RT.ww()
    return "the card " .. tostring(H.kind()) .. " on the hen house " .. tostring(H.tt() and H.tt().obj == S.hutch) .. ", the tab " .. tostring(w and w._activeTab) .. ", the pad on " .. tostring(H.focusedId())
end, true)
Q.step(2, function()
    H.padOff()
    H.closeCard()
    local w = RT.ww()
    pcall(function() if w then w._animalsReturnCard = nil end end)
    RT.worldTab("loot")
    H.home()
end)

-- ===================================================================== 3. the placement card and its gizmo (PL1)
Q.step(10, function()
    RT.worldTab("loot")
    if not (ISExtendedPlacementAction and ISExtendedPlacementAction._zedHooked and ISWorldObjectContextMenu.onExtendedPlacement) then
        S.pl.off = true
        Q.skip("3: the placement picture (PL1)", "the game's Extended Placement is not routed to the placement card here")
        return
    end
    local sq = H.freeSq(S.RING1)
    if not sq then S.pl.off = true; Q.skip("3: the placement picture (PL1)", "no free square beside him"); return end
    pcall(function() S.pl.it = sq:AddWorldInventoryItem("Base.Hammer", 0.5, 0.5, 0) end)
    pcall(function() S.pl.wi = S.pl.it:getWorldItem() end)
    if not S.pl.wi then S.pl.off = true; Q.check(false, "3: a hammer laid beside him", tostring(S.pl.it)); return end
    pcall(function() S.pl.it:getModData().ZeDQA_spawned = true end)
    H.useSq(sq)
    H.instant(true)
    pcall(function() ISWorldObjectContextMenu.onExtendedPlacement(S.pl.wi, S.p) end)
end)
Q.waitFor(2, 900, function() return S.pl.off or H.kind() == "place3d" end, function(ok)
    if S.pl.off then return end
    if not Q.check(ok, "3: the game's Extended Placement opens the placement card on the hammer", "card " .. tostring(H.kind()) .. ", queue " .. H.qkinds()) then S.pl.off = true end
end)
H.shot("placement", "the placement card on a hammer, the game's gizmo out (PL1)", function()
    return not S.pl.off and H.kind() == "place3d" and H.gizmoUp() == true
end, function()
    return "the card " .. tostring(H.kind()) .. ", the gizmo shown " .. tostring(H.gizmoUp()) .. ", the game's isDoingExtendedPlacement " .. tostring(H.doing(S.pl.it))
end, true)
Q.step(2, function() if not S.pl.off then H.closeCard() end end)
Q.waitMs(500)
Q.step(2, function()
    if not S.pl.off then
        local doing, gz = H.doing(S.pl.it), H.gizmoUp()
        Q.check(doing == false and gz ~= true, "3 (PL1): the card closed: the placement ended and the gizmo put away", "isDoingExtendedPlacement " .. tostring(doing) .. ", the gizmo shown " .. tostring(gz))
        pcall(function() if doing then S.pl.it:setDoingExtendedPlacement(false) end end)
        pcall(function() if gz then Gizmos.getInstance():setGizmo(S.pn, nil) end end)
    end
    H.instant(S.instWas)
    H.removeItem(S.pl.it)
    H.stopActions()
    H.home()
end)

-- ===================================================================== 4. the fluid card after a pour (the repin)
Q.step(10, function()
    H.closeCard()
    RT.worldTab("loot")
    if not (ISBuildIsoEntity and SpriteConfigManager and ISWorldObjectContextMenu.onFluidTransfer) then S.fl.off = true; Q.skip("4: the fluid picture", "the game's build code or Transfer is not loaded"); return end
    local new, why = H.build("Base.RainCollector", S.RING1)
    if not new then new, why = H.build("Base.RainCollector", S.RING2) end
    if not new then S.fl.off = true; Q.skip("4: the fluid picture", "no rain collector could be built (" .. tostring(why) .. ")"); return end
    for _, o in ipairs(new) do
        if not S.fl.fc then
            local m = o
            pcall(function() m = o:getMasterObject() or o end)
            local fc = H.fcOf(m)
            if fc then S.fl.fc, S.fl.obj = fc, m end
        end
    end
    if not S.fl.fc then S.fl.off = true; Q.skip("4: the fluid picture", "the built rain collector has no fluid container"); return end
    local water = nil
    pcall(function() water = Fluid.Water end)
    if not water then pcall(function() water = Fluid.Get("Water") end) end
    pcall(function() S.fl.fc:Empty(); S.fl.fc:addFluid(water, 40) end)
    Q.check(H.amt(S.fl.fc) > 0, "4: a rain collector built beside him, water in it", tostring(H.amt(S.fl.fc)) .. " L")
    S.fl.b = RT.give("Base.WaterBottle")
    pcall(function() H.fcOf(S.fl.b):Empty() end)
    if not S.fl.b then S.fl.off = true; Q.check(false, "4: a water bottle is given"); return end
    H.instant(true)
    pcall(function() ISWorldObjectContextMenu.onFluidTransfer(S.pn, S.fl.fc) end)
end)
Q.waitFor(2, 600, function()
    local t = H.tt()
    return S.fl.off or (H.kind() == "fluid" and t ~= nil and t.d ~= nil and t.pinned ~= nil)
end, function(ok)
    if S.fl.off then return end
    if not Q.check(ok, "4: the game's Transfer on the rain collector opens the fluid card, pinned to it", "card " .. tostring(H.kind())) then S.fl.off = true end
end)
Q.step(6, function()
    if S.fl.off then return end
    local id = nil
    pcall(function() id = S.fl.b:getID() end)
    local z = H.zoneFid("fl:into:i" .. tostring(id))
    if z and z.run then pcall(z.run, H.ocard(), S.p) else Q.say("NOTE 4: the bottle's Into button had no zone this frame") end
end)
Q.step(6, function()
    if S.fl.off then return end
    local t = H.tt()
    S.fl.pin0 = t and t.pinned
    S.fl.a0 = H.amt(H.fcOf(S.fl.b))
    local v = H.verb("pour")
    if v and v.enabled and v.run then
        pcall(v.run, S.p, t, H.ocard())
        S.fl.poured = true
    else
        Q.say("NOTE 4: Pour is not offered now (" .. tostring(v and v.needs) .. "): the card shown as it stands, no repin to see")
    end
end)
Q.waitFor(5, 900, function() return S.fl.off or not S.fl.poured or H.qlen() == 0 end, function(ok)
    if S.fl.off or not S.fl.poured then return end
    if not ok then Q.say("NOTE 4: the pour did not end in time (" .. H.qkinds() .. ")") end
end)
Q.waitMs(600)
H.shot("fluid", "the fluid card after a pour: From and Into side by side, the card still on the rain collector (the repin)", function()
    local t, c = H.tt(), H.ocard()
    return not S.fl.off and H.kind() == "fluid" and t ~= nil and t.from ~= nil and t.into ~= nil and t.pinned ~= nil and c ~= nil and c:getWidth() >= H.px(360)
end, function()
    local t, c = H.tt(), H.ocard()
    return "the card " .. tostring(H.kind()) .. ", " .. math.floor((c and c:getWidth()) or 0) .. " px wide (side by side from 360 units: " .. math.floor(H.px(360)) .. " px); poured "
        .. tostring(S.fl.poured) .. ", the bottle " .. tostring(S.fl.a0) .. " -> " .. tostring(H.amt(H.fcOf(S.fl.b))) .. " L; the pinned container found again (a new object) "
        .. tostring(t ~= nil and S.fl.pin0 ~= nil and t.pinned ~= S.fl.pin0)
end, true)
Q.step(2, function()
    H.closeCard()
    H.stopActions()
    H.instant(S.instWas)
    H.unbuild()
    H.home()
end)

-- ===================================================================== 5. Read Map: the read pose, then ZeD's map on the paper
Q.step(10, function()
    RT.worldTab("loot")
    if not (ISInventoryPaneContextMenu.onCheckMap and ISReadMapItem and ISReadMapItem.showUI) then
        S.rm.off = true
        Q.skip("5: the Read Map pictures", "this build has no ISReadMapItem (the game's read action)")
        return
    end
    S.rm.item, S.rm.wasRead = H.townMap()
    if not S.rm.item then S.rm.off = true; Q.skip("5: the Read Map pictures", "no town map is known to this game"); return end
    if not S.rm.wasRead then Q.say("NOTE 5: he has read no town map before: " .. H.nm(S.rm.item) .. " is now read (the game keeps no way to unread a map; its reveal is held back)") end
    -- the paper's reveal held back (the areas he has seen stay as found)
    if MapUtils and MapUtils.revealKnownArea then
        S.rm.rka = MapUtils.revealKnownArea
        S.rm.rkaSet = true
        S.rm.reveals = 0
        MapUtils.revealKnownArea = function() S.rm.reveals = S.rm.reveals + 1 end
    end
    -- the read action held at 300 ticks for its picture (the game's is 30), put back once the action is made
    S.rm.dur = rawget(ISReadMapItem, "getDuration")
    S.rm.durSet = true
    rawset(ISReadMapItem, "getDuration", function(self) return 300 end)
    H.instant(false)
    pcall(function() ISInventoryPaneContextMenu.onCheckMap(S.rm.item, S.pn) end)
end)
Q.waitFor(2, 300, function()
    if S.rm.off then return true end
    local a = H.qfirst("ISReadMapItem")
    return a ~= nil and a.action ~= nil
end, function(ok)
    if S.rm.off then return end
    if S.rm.durSet then pcall(rawset, ISReadMapItem, "getDuration", S.rm.dur); S.rm.durSet = nil end
    if not Q.check(ok, "5: Read Map queues the game's own read action (ISReadMapItem) and it starts", "queue " .. H.qkinds()) then S.rm.off = true end
end)
H.shot("read_pose", "Read Map: the game's read action under way, the read pose (B1)", function()
    local a = H.qfirst("ISReadMapItem")
    return not S.rm.off and a ~= nil and a.action ~= nil and not H.paperUp(nil)
end, function()
    local a = H.qfirst("ISReadMapItem")
    local rt, delta = nil, nil
    pcall(function() rt = S.p:getVariableString("ReadType") end)
    pcall(function() delta = a.action:getJobDelta() end)
    return "the queue " .. H.qkinds() .. ", its length " .. tostring(a and a.maxTime) .. " ticks, done " .. tostring(delta) .. ", the anim's ReadType " .. tostring(rt) .. ", the paper up " .. tostring(H.paperUp(nil))
end)
Q.waitFor(2, 1800, function() return S.rm.off or H.paperUp(S.rm.item) end, function(ok)
    if S.rm.off then return end
    if not Q.check(ok, "5: ZeD's map opens on the paper at the read action's end (B1)", "queue " .. H.qkinds()) then S.rm.off = true end
end)
H.shot("read_map", "ZeD's map on the paper at the read's end, the map still on him (B1, MP53)", function()
    local inv = false
    pcall(function() inv = S.p:getInventory():contains(S.rm.item) end)
    return not S.rm.off and H.paperUp(S.rm.item) and inv
end, function()
    local w = RT.ww()
    local title, inv = nil, false
    pcall(function() title = w._mapPopout.title end)
    pcall(function() inv = S.p:getInventory():contains(S.rm.item) end)
    return "the paper " .. H.nm(S.rm.item) .. " up (\"" .. tostring(title) .. "\"), in his main inventory " .. tostring(inv) .. ", the reveal held back " .. tostring(S.rm.reveals) .. " times"
end)
Q.step(2, function()
    H.readBack()
    H.paperBack()
    H.instant(S.instWas)
    H.stopActions()
end)

-- ===================================================================== 6. the Info tab's "Survived for" from the worn watch
Q.step(10, function()
    RT.pairOpen()
    local Wt = ZeD.Watch
    if not (Wt and Wt.dateVisible and Wt._wornWatch) then S.sv.off = true; Q.skip("6: the Survived for picture", "ZeD.Watch.dateVisible is not loaded"); return end
    local worn, wloc = Wt._wornWatch(S.p)
    local dig = false
    pcall(function() dig = worn ~= nil and worn:isDigital() == true end)
    if worn and dig then
        S.sv.how = "his own digital watch (" .. H.nm(worn) .. ")"
    else
        local it = RT.give("Base.WristWatch_Left_DigitalBlack")
        if not it then S.sv.off = true; Q.check(false, "6: a digital watch is given"); return end
        local loc = nil
        pcall(function() loc = it:getBodyLocation() end)
        pcall(function() S.sv.prev = S.p:getWornItem(loc) end)
        if pcall(function() S.p:setWornItem(loc, it) end) then S.sv.given, S.sv.loc = it, loc end
        S.sv.how = "a digital watch worn for the picture"
        -- (his own watch, not digital, worn elsewhere and still the one read: off for the picture, worn again after)
        if worn and Wt._wornWatch(S.p) == worn then
            S.sv.own, S.sv.ownLoc = worn, wloc
            pcall(function() S.p:removeWornItem(worn) end)
            S.sv.how = S.sv.how .. " (his own " .. H.nm(worn) .. " off for it)"
        end
    end
    local w = RT.cw()
    S.sv.tab0 = w and w._activeTab
    if not RT.charTab("identity") then pcall(ZeD_CharacterWindow.openTab, S.pn, "identity") end
    pcall(function() RT.cw()._identityCache = nil end)
end)
Q.waitFor(4, 900, function()
    if S.sv.off then return true end
    local w = RT.cw()
    local d = w and w._identityCache
    return w ~= nil and w._activeTab == "identity" and d ~= nil and d.timeSurv ~= nil and d.timeSurv ~= "--"
end, function(ok)
    if S.sv.off then return end
    local w = RT.cw()
    if not Q.check(ok, "6: the Info tab is up and reads the time survived", "tab " .. tostring(w and w._activeTab) .. ", survived " .. tostring(w and w._identityCache and w._identityCache.timeSurv)) then S.sv.off = true end
end)
H.shot("survived", "the Info tab's Survived for line, read from the digital watch he wears", function()
    if S.sv.off then return false end
    local w = RT.cw()
    local d = w and w._identityCache
    local game = nil
    pcall(function() game = tostring(S.p:getTimeSurvived()) end)
    return w ~= nil and w._activeTab == "identity" and d ~= nil and ZeD.Watch.dateVisible(S.p) == true and d.timeSurv == game
end, function()
    local w = RT.cw()
    local d = w and w._identityCache
    local game = nil
    pcall(function() game = tostring(S.p:getTimeSurvived()) end)
    return tostring(S.sv.how) .. "; the date shows by the watch " .. tostring(ZeD.Watch.dateVisible(S.p)) .. "; the tab says \"" .. tostring(d and d.timeSurv) .. "\", the game \"" .. tostring(game) .. "\""
end, true)
Q.step(2, function()
    if S.sv.given then
        pcall(function() S.p:removeWornItem(S.sv.given) end)
        if S.sv.prev then pcall(function() S.p:setWornItem(S.sv.loc, S.sv.prev) end) end
        S.sv.given = nil
    end
    if S.sv.own then pcall(function() S.p:setWornItem(S.sv.ownLoc, S.sv.own) end); S.sv.own = nil end
    RT.charTab("loot")
end)

-- ===================================================================== 7. a balloon across the drawer's line (Hermit, Nov 28 2026)
-- (QA, by hand: each window's own hint layer (win._tabHintLayer, the click-through layer above everything that draws
-- the tab hints) draws a hint anchored on the drawer's line; ZeD.Balloon.lineAround is wrapped only to read what it
-- returns. The picture waits for 2 or 0 pieces at both windows: the balloon over the line, not under it.)
S.bl = { got = {}, on = false }
function H.blHook(w)
    local L = w and w._tabHintLayer
    if not L or L._qaBl then return false end
    L._qaBl = L.render
    L.render = function(self, ...)
        self._qaBl(self, ...)
        if not S.bl.on or not w._dividerX then return end
        local ax = w:getAbsoluteX() + w._dividerX - self:getAbsoluteX()
        local ay = math.floor(w:getAbsoluteY() + w:getHeight() * 0.45 - self:getAbsoluteY())
        pcall(ZeD.Atoms.drawHintBox, self, "Balloon Help draws over the drawer's line", ax, ay, nil, "above", "qa:rp_balloonline")
    end
    return true
end
function H.blOff()
    S.bl.on = false
    for _, w in ipairs({ RT.cw(), RT.ww() }) do
        local L = w and w._tabHintLayer
        if L and L._qaBl then L.render = L._qaBl; L._qaBl = nil end
    end
    if S.bl.orig then ZeD.Balloon.lineAround = S.bl.orig; S.bl.orig = nil end
    for _, e in ipairs(S.bl.pins or {}) do
        pcall(ZeD.Halves.setPin, e.w, "inv", e.inv == true); pcall(ZeD.Halves.setPin, e.w, "drawer", e.drawer == true)
    end
    S.bl.pins = nil
end
H.OFF.balloon_line = function() return S.bl.off end
Q.step(5, function()
    if not (ZeD.Balloon and ZeD.Balloon.lineAround and ZeD.Atoms.drawHintBox) then
        S.bl.off = true; Q.skip("7: the balloon line picture", "ZeD.Balloon.lineAround is not loaded"); return
    end
    RT.pairOpen()
    -- (both halves pinned out, so the list and the drawer show side by side and the line is drawn: the pointer is
    -- parked off the windows, which rolls the list side; the pins as they were come back in H.blOff)
    S.bl.pins = {}
    for _, w in ipairs({ RT.cw(), RT.ww() }) do
        if w and w._halves and ZeD.Halves then
            S.bl.pins[#S.bl.pins + 1] = { w = w, inv = ZeD.Halves.isPinned(w, "inv"), drawer = ZeD.Halves.isPinned(w, "drawer") }
            pcall(ZeD.Halves.setPin, w, nil, true)
        end
    end
    RT.charTab("health")
    RT.worldTab("craft")
    S.bl.orig = ZeD.Balloon.lineAround
    ZeD.Balloon.lineAround = function(win, ...)
        local n = S.bl.orig(win, ...)
        S.bl.got[win] = n
        return n
    end
end)
Q.waitFor(10, 300, function()
    if S.bl.off then return true end
    local c, w = RT.cw(), RT.ww()
    return c ~= nil and w ~= nil and c._dividerX ~= nil and w._dividerX ~= nil
end, function(ok)
    if S.bl.off then return end
    if not Q.check(ok and H.blHook(RT.cw()) and H.blHook(RT.ww()), "7: both windows show a drawer beside the list and take the staged hint") then
        S.bl.off = true; H.blOff(); return
    end
    S.bl.on = true
end)
H.shot("balloon_line", "a hint balloon across each window's drawer line: the balloon over the line", function()
    if S.bl.off then return false end
    local c, w = RT.cw(), RT.ww()
    local a, b = c and S.bl.got[c], w and S.bl.got[w]
    return a ~= nil and a ~= 1 and b ~= nil and b ~= 1
end, function()
    local c, w = RT.cw(), RT.ww()
    return "pieces: Character " .. tostring(c and S.bl.got[c]) .. ", World " .. tostring(w and S.bl.got[w])
end, true)
Q.step(2, function()
    H.blOff()
    RT.charTab("loot")
    RT.worldTab("loot")
end)

-- ===================================================================== put back
Q.mark()
Q.step(5, function()
    pcall(H.blOff)
    H.capOff()
    H.park(false)
    H.closeMenu()
    H.padOff()
    H.closeCard()
    H.stopActions()
    H.instant(S.instWas)
    H.readBack()
    H.paperBack()
    -- the settings and the guess's memory as found
    pcall(function()
        local Se = ZeD.Settings
        if S.ctxWas ~= nil and H.optVal(Se.contextStyleOption) ~= S.ctxWas then H.setOpt(Se.contextStyleOption, S.ctxWas) end
        if S.guessWas ~= nil and H.optVal(Se.menuGuessOption) ~= S.guessWas then H.setOpt(Se.menuGuessOption, S.guessWas) end
    end)
    pcall(function()
        local G = ZeD.MenuGuess
        G._moves[S.pn], G._picks[S.pn] = S.gMove, S.gPicks
        if G.last then G.last[S.pn] = S.gLast end
    end)
    -- the watch (a run cut short)
    pcall(function() if S.sv.given then S.p:removeWornItem(S.sv.given); if S.sv.prev then S.p:setWornItem(S.sv.loc, S.sv.prev) end end end)
    pcall(function() if S.sv.own then S.p:setWornItem(S.sv.ownLoc, S.sv.own) end end)
    -- the placement (a run cut short)
    pcall(function() if S.pl.it and H.doing(S.pl.it) then S.pl.it:setDoingExtendedPlacement(false) end end)
    pcall(function() if H.gizmoUp() then Gizmos.getInstance():setGizmo(S.pn, nil) end end)
    H.removeItem(S.pl.it)
    -- the Animals tab's state as found
    pcall(function()
        local w = RT.ww()
        local st = H.atState()
        if st then
            local a = S.at0 or { submode = "ranch", view = "overview" }
            st.submode, st.view, st.zoneName, st.animalRef, st.prevView = a.submode, a.view, a.zoneName, a.animalRef, a.prevView
        end
        if w then w._animalsReturnCard = nil end
    end)
    -- the list's stacks as they were, nothing selected
    local c = H.content()
    if c and c._expandedStacks then
        for k, v in pairs(S.stackWas) do c._expandedStacks[k] = (v ~= false) and v or nil end
    end
    -- what was placed and built, the hen and her house
    H.henAway(S.hutch, S.hen)
    H.hutchAway(S.hutch)
    for _, o in ipairs(S.placed) do H.removeObj(o) end
    H.unbuild()
    H.lootRefresh()
end)
Q.step(5, function()
    RT.takeBack()
    pcall(function()
        if S.handWas then
            S.p:setPrimaryHandItem(S.handWas[1])
            S.p:setSecondaryHandItem(S.handWas[2])
        end
    end)
    H.home()
    RT.charTab("loot")
    RT.worldTab("loot")
    if S.pairWas == false then RT.pairShut() end
    local left = 0
    for _, it in ipairs({ S.bat, S.fl.b, S.rm.item, S.sv.given }) do
        if it and S.p:getInventory():containsRecursive(it) then left = left + 1 end
    end
    Q.check(left == 0, "put back: the things given are taken back", left .. " left")
end)
Q.step(10, function()
    local left = {}
    for _, o in ipairs(S.placed) do if H.objLeft(o) then left[#left + 1] = tostring(o) end end
    if S.hutch and H.objLeft(S.hutch) then left[#left + 1] = "the hen house" end
    if S.pl.it then
        local wi = nil
        pcall(function() wi = S.pl.it:getWorldItem() end)
        if wi then left[#left + 1] = "the hammer on the floor" end
    end
    Q.check(#left == 0, "put back: everything placed or built is taken away (the crate, the washer, the rain collector, the hen house, the hammer)", (#left == 0) and "none left" or table.concat(left, ", "))
    local dx, dy = 99, 99
    pcall(function() dx, dy = math.abs(S.p:getX() - S.home.x), math.abs(S.p:getY() - S.home.y) end)
    Q.check(dx < 0.6 and dy < 0.6, "put back: he stands where he stood", math.floor(S.p:getX()) .. "," .. math.floor(S.p:getY()))
    local w, cw = RT.ww(), RT.cw()
    Q.check(H.menu() == nil and H.ocard() == nil and S.mouse0 == nil and not S.back.pad and (w == nil or w._activeTab == "loot") and (cw == nil or cw._activeTab == "loot"),
        "put back: no menu or card open, the pointer and the pad let go, both windows on Loot", "World " .. tostring(w and w._activeTab) .. ", Character " .. tostring(cw and cw._activeTab))
    Q.say("pictures: " .. #S.shots .. " in Zomboid/Screenshots: " .. table.concat(S.shots, " "))
end)
Q.start()
