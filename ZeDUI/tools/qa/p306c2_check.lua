-- ZeDUI/tools/qa/p306c2_check.lua  (Dec 9 2026, QA; tag p6c; built on p306_check.lua's helpers)
-- Punch 306c round 2 (Build's 7e6584450): a press off a mouse list menu shuts it (ZeD_ContextList.onAnyPress, heard
-- through ZeD_MouseTick's press listener). The script answers isMouseButtonDown and the pointer's place for a few
-- frames, so the press goes the real way: ZeD_MouseTick.sample (OnPreUIDraw) to its listeners. List style, mouse:
--   a press on the game world, on a ZeD window, a right press elsewhere: each shuts it; a press in its first 150 ms
--   (the opening press) leaves it; a press on its own rows leaves it (the release picks, not run here); the window
--   box's menu opened on a held press stays up past the grace, the release no press; a press off it then shuts it.
-- grep "ZEDQA p6c".
local TAG = "p6c"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local fails, passes = 0, 0
local function check(ok, what, why)
    if ok then passes = passes + 1; say("PASS " .. what)
    else fails = fails + 1; say("FAIL " .. what .. (why and (": " .. tostring(why)) or "")) end
    return ok
end
local pn = 0
local p = getPlayer()
local MM = ZeD.MainMenu
local SIZE = (getCore():getScreenWidth() >= 3000) and "4k" or "deck"
local S = { made = {}, tiles = {} }
local H = {}
local err0 = 0
pcall(function() err0 = getLuaDebuggerErrorCount() end)
local function errs() local n = 0; pcall(function() n = getLuaDebuggerErrorCount() end); return n - err0 end

-- ------------------------------------------------------------------ a step list run one tick at a time
local Q = { list = {}, i = 1 }
local function now() return getTimestampMs() end
local function step(fn) Q.list[#Q.list + 1] = { k = "do", fn = fn } end
local function wait(sec) Q.list[#Q.list + 1] = { k = "wait", sec = sec } end
local function waitFor(fn, sec, label, after) Q.list[#Q.list + 1] = { k = "until", fn = fn, sec = sec, label = label, after = after } end
local function drive(tick, sec) Q.list[#Q.list + 1] = { k = "drive", tick = tick, sec = sec } end

function H.ww() return RT.ww() end
function H.cw() return RT.cw() end
function H.shot(name)
    local f = TAG .. "_" .. SIZE .. "_" .. name .. ".png"
    pcall(function() getCore():TakeFullScreenshot(f) end)
    say("shot " .. f)
end
local function shotStep(name) step(function() H.shot(name) end); wait(SIZE == "4k" and 2.5 or 1) end
function H.refresh() pcall(function() H.ww()._containerTimer = 30 end) end
function H.join(t) local o = {}; for _, v in ipairs(t) do o[#o + 1] = tostring(v) end; return table.concat(o, " ") end

-- ------------------------------------------------------------------ the scene
function H.sqAt(dx, dy) return getCell():getGridSquare(math.floor(p:getX()) + dx, math.floor(p:getY()) + dy, math.floor(p:getZ())) end
function H.itemType(list)
    for _, ft in ipairs(list) do
        local ok, s = pcall(function() return getScriptManager():getItem(ft) end)
        if ok and s then return ft end
    end
    return nil
end
function H.add(c, ft) local it = nil; pcall(function() it = c:AddItem(ft) end); if it then S.made[#S.made + 1] = it end; return it end
function H.unmake(it)
    pcall(function() if it:isEquipped() then p:removeFromHands(it) end end)
    pcall(function() if it:isWorn() then p:removeWornItem(it) end end)
    local wo = nil
    pcall(function() wo = it:getWorldItem() end)
    if wo then
        pcall(function() wo:getSquare():transmitRemoveItemFromSquare(wo) end)
        pcall(function() wo:getSquare():removeWorldObject(wo) end)
        pcall(function() it:setWorldItem(nil) end)
    end
    pcall(function() local c = it:getContainer(); if c then c:Remove(it) end end)
end
function H.mkTile(sq, names)
    for _, name in ipairs(names) do
        if getSprite(name) then
            local o = nil
            pcall(function() o = IsoObject.new(sq, name, nil, false) end)
            if o then
                pcall(function() sq:AddTileObject(o) end)
                pcall(function() o:createContainersFromSpriteProperties() end)
                local c = nil
                pcall(function() c = o:getContainer() end)
                if c then
                    pcall(function() c:setExplored(true) end)
                    local t = { obj = o, inv = c, sq = sq, sprite = name }
                    S.tiles[#S.tiles + 1] = t
                    return t
                end
                pcall(function() sq:RemoveTileObject(o) end)
            end
        end
    end
    return nil
end
function H.mkLocked(sq)
    local t = nil
    pcall(function()
        local spr = "carpentry_01_16"
        local o = IsoThumpable.new(getCell(), sq, spr, false, ISSimpleFurniture:new("Crate", spr, spr))
        o:setIsContainer(true)
        o:getContainer():setType("crate")
        sq:AddTileObject(o)
        o:setCanBeLockByPadlock(true)
        o:setLockedByPadlock(true)
        o:setKeyId(98765)
        pcall(function() o:getContainer():setExplored(true) end)
        t = { obj = o, inv = o:getContainer(), sq = sq }
    end)
    if t then S.tiles[#S.tiles + 1] = t end
    return t
end
function H.rmTile(t)
    if not (t and t.obj) then return end
    pcall(function() t.sq:transmitRemoveItemFromSquare(t.obj) end)
    pcall(function() t.sq:RemoveTileObject(t.obj) end)
    t.obj = nil
end
function H.stand(x, y) p:setX(x); p:setY(y); p:setLastX(x); p:setLastY(y) end

-- ------------------------------------------------------------------ the strip
H.BTN = 36
function H.inSight(win, ci)
    local L = win._stripLay
    if not (L and L.entries and L.listH) then return true, "no layout" end
    local bh = ZeD.T.px(H.BTN)
    for k, c in ipairs(L.entries) do
        if c == ci then
            local top = (k - 1) * bh
            local off = win._stripScrollOffset or 0
            return top >= off - 1 and top + bh <= off + L.listH + 1, "row " .. k .. " at " .. top .. ", list " .. off .. " to " .. (off + L.listH)
        end
    end
    return true, "pinned"
end
function H.overflow(win)
    local L = win._stripLay
    if not (L and L.entries and L.listH) then return "no layout" end
    local bh = ZeD.T.px(H.BTN)
    return #L.entries .. " rows of " .. bh .. " px in a list " .. math.floor(L.listH) .. " px high" .. ((#L.entries * bh > L.listH) and " (it scrolls)" or " (it all fits)")
end
function H.cur(win) return win._viewedContainer or win._activeContainer end
-- the World strip's order: the floor first (pinned), then the list as drawn; locked ones left out
function H.worldOrder(win)
    local cnts = win._containers or {}
    local out, locked = {}, {}
    if cnts[#cnts] and cnts[#cnts].isFloor then out[1] = #cnts end
    for _, ci in ipairs((win._stripLay and win._stripLay.entries) or {}) do
        local c = cnts[ci]
        if c and c.locked then locked[#locked + 1] = ci elseif c and ci ~= out[1] then out[#out + 1] = ci end
    end
    return out, locked
end
function H.charOrder(win)
    local out = { 1 }
    for _, ci in ipairs(win._stripListEntries or {}) do out[#out + 1] = ci end
    return out
end
function H.wheel(win, del) win._containerStrip:onMouseWheel(del) end
-- one pass of the wheel over a strip: down through the list fast, the end stop, the wrap, up
function H.wheelPass(name, win, order, locked, show)
    local n = #order
    if n < 3 then check(false, name .. ": three or more containers to go through", n .. " found"); return end
    show(order[1])
    win._wheelAt = 0
    local seq, outOfSight, lockedHit = {}, {}, false
    for _ = 1, n - 1 do
        H.wheel(win, 1)
        local c = H.cur(win)
        seq[#seq + 1] = c
        local ok, why = H.inSight(win, c)
        if not ok then outOfSight[#outOfSight + 1] = tostring(c) .. " (" .. why .. ")" end
        for _, l in ipairs(locked or {}) do if l == c then lockedHit = true end end
    end
    local want = {}
    for i = 2, n do want[#want + 1] = order[i] end
    check(H.join(seq) == H.join(want), name .. ": the wheel down goes to the next container each notch, in the strip's order", "went " .. H.join(seq) .. ", the strip " .. H.join(want))
    if locked and #locked > 0 then check(not lockedHit, name .. ": the padlocked crate is passed by", "locked " .. H.join(locked)) end
    check(#outOfSight == 0, name .. ": each pick slid into sight in the list", (#outOfSight > 0 and table.concat(outOfSight, "; ") or "") .. "; " .. H.overflow(win))
    H.wheel(win, 1)
    check(H.cur(win) == order[n], name .. ": a fast spin stops at the end (one notch more, no pause: stays on the last)", tostring(H.cur(win)))
    S.wp = { name = name, win = win, order = order, show = show }
end
function H.wheelWrap1()
    local w = S.wp
    if not w then return end
    H.wheel(w.win, 1)
    check(H.cur(w.win) == w.order[1], w.name .. ": after a pause the wheel down goes round to the first", tostring(H.cur(w.win)))
    H.wheel(w.win, -1)
    check(H.cur(w.win) == w.order[1], w.name .. ": up on the first with no pause stays (the end stop going up)", tostring(H.cur(w.win)))
end
function H.wheelWrap2()
    local w = S.wp
    if not w then return end
    local n = #w.order
    H.wheel(w.win, -1)
    local ok, why = H.inSight(w.win, H.cur(w.win))
    check(H.cur(w.win) == w.order[n], w.name .. ": after a pause up goes round to the last", tostring(H.cur(w.win)))
    check(ok, w.name .. ": the last, reached by going round, is in sight", why)
    H.wheel(w.win, -1)
    check(H.cur(w.win) == w.order[n - 1], w.name .. ": up again goes back one", tostring(H.cur(w.win)))
end

-- ------------------------------------------------------------------ the menus
function H.ctxOpt() return ZeD.Settings and ZeD.Settings.contextStyleOption end
function H.vmenu() return getPlayerContextMenu(pn) end
function H.menu() local v = H.vmenu(); return v and v._zedMenu or nil end
function H.isOpen(m) return m ~= nil and m._ctx ~= nil and m._ctx.open == true end
function H.closeMenus()
    local m = H.menu()
    if m then pcall(m.close, m) end
    local v = H.vmenu()
    if v and v.closeAll and v:isVisible() then pcall(function() v:closeAll() end) end
end
function H.openOn(t)
    H.closeMenus()
    local sx, sy = math.floor(getCore():getScreenWidth() / 2), math.floor(getCore():getScreenHeight() / 2)
    pcall(function()
        local sq = t.sq
        sx = math.floor(isoToScreenX(pn, sq:getX() + 0.5, sq:getY() + 0.5, sq:getZ()))
        sy = math.floor(isoToScreenY(pn, sq:getX() + 0.5, sq:getY() + 0.5, sq:getZ()))
    end)
    local ok, err = pcall(function() ISContextManager.getInstance().createWorldMenu(pn, t.obj, { t.obj }, sx, sy) end)
    if not ok then say("NOTE the crate's menu threw: " .. tostring(err)) end
end
-- the character set down a step at a time toward dx, dy (squares) over sec
-- (the start is read when the walk begins, not when the list is built)
function H.walk(dx, dy, sec) H.walkFrom(function() return p:getX(), p:getY() end, dx, dy, sec) end
function H.walkFrom(getStart, dx, dy, sec)
    local t0, x0, y0 = nil, nil, nil
    drive(function()
        if not t0 then t0 = now(); x0, y0 = getStart() end
        local f = math.min(1, (now() - t0) / (sec * 1000))
        H.stand(x0 + dx * f, y0 + dy * f)
        return f >= 1
    end, sec + 2)
end
function H.home() H.stand(S.hx, S.hy) end

-- ------------------------------------------------------------------ Options keys
H.fake = nil
H.btn = {}
function H.btnOn()
    if H.fake then return end
    H.fake = isMouseButtonDown
    isMouseButtonDown = function(b) if H.btn[b] ~= nil then return H.btn[b] end; return H.fake(b) end
end
function H.btnOff() if H.fake then isMouseButtonDown = H.fake; H.fake = nil end; H.btn = {} end
function H.keyPick()
    local avoid = { Aim = true, Run = true, Sprint = true, ManualFloorAtk = true }
    local a, b, mod = nil, nil, nil
    for _, v in ipairs(MainOptions.keyText or {}) do
        if not v.value and v.txt then
            if v.isModBind then mod = mod or v
            elseif not avoid[tostring(v.txt:getName())] then if not a then a = v elseif not b then b = v end end
        end
    end
    return a, b, mod
end
function H.keyName(e) local s = "?"; pcall(function() s = tostring(e.txt:getName()) end); return s end
-- the key the catcher took: the duplicate question (cancelled, as the key it asks about) or the entry itself
function H.took(w, e, code)
    local got = e.keyCode
    if w.confirm == "dup" and w._dup then
        got = w._dup.key
        w._dup = nil
        pcall(function() w:setConfirm(false) end)
    end
    pcall(function() GameKeyboard.setDoLuaKeyPressed(true) end)
    return got == code, "took " .. tostring(got) .. ", wanted " .. tostring(code)
end


-- ================================================================== the press, the real way
H.mfake = nil
function H.ptrOn(x, y)
    if not H.mfake then H.mfake = { getMouseX, getMouseY } end
    getMouseX = function() return x end
    getMouseY = function() return y end
end
function H.ptrOff() if H.mfake then getMouseX, getMouseY = H.mfake[1], H.mfake[2]; H.mfake = nil end end
-- a press at x, y with button b: down for a few frames, then up, the pointer put back after
function H.press(b, x, y)
    step(function() H.btnOn(); H.ptrOn(x(), y()); H.btn[b] = true end)
    wait(0.15)
    step(function() H.btn[b] = false end)
    wait(0.15)
    step(function() H.btnOff(); H.ptrOff() end)
end
function H.list() local m = H.menu(); return (m and m._levels) and m or nil end
-- a spot not on the list's boxes
function H.offList(px, py)
    local l = H.list()
    if not l then return px, py end
    local ax, ay = l:getAbsoluteX(), l:getAbsoluteY()
    if not l:_levelAt(px - ax, py - ay) then return px, py end
    local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
    for _, s in ipairs({ { 0.05, 0.9 }, { 0.95, 0.9 }, { 0.05, 0.1 }, { 0.5, 0.95 } }) do
        local x, y = math.floor(sw * s[1]), math.floor(sh * s[2])
        if not l:_levelAt(x - ax, y - ay) then return x, y end
    end
    return px, py
end
function H.listOpen(label)
    step(function() H.home(); H.ctxOpt():setValue(2); H.openOn(S.crate) end)
    wait(0.5)
    step(function()
        local l = H.list()
        if not (l and H.isOpen(l)) then check(false, label .. ": a mouse list menu opens on the crate"); return end
        S.l = l
        S.world = { H.offList(math.floor(getCore():getScreenWidth() * 0.5), math.floor(getCore():getScreenHeight() * 0.85)) }
    end)
end

-- ================================================================== setup
step(function()
    say("start " .. SIZE .. " " .. getCore():getScreenWidth() .. "x" .. getCore():getScreenHeight() .. ": onAnyPress " .. tostring(ZeD_ContextList.onAnyPress ~= nil)
        .. ", grace " .. tostring(ZeD_ContextList.OPEN_GRACE_MS) .. ", MouseTick " .. tostring(ZeD.MouseTick ~= nil))
    check(ZeD_ContextList.onAnyPress ~= nil, "the game's copy has 306c round 2 (ZeD_ContextList.onAnyPress)")
    pcall(function() p:setGodMod(true); p:setInvisible(true) end)
    S.hx, S.hy = p:getX(), p:getY()
    S.ctx0 = H.ctxOpt():getValue()
    local sq = nil
    for _, d in ipairs({ { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 }, { 1, 1 } }) do
        local s = H.sqAt(d[1], d[2])
        if not sq and s and s:isFree(false) then sq = s end
    end
    S.crate = sq and H.mkTile(sq, { "carpentry_01_16" })
    if S.crate then H.add(S.crate.inv, H.itemType({ "Base.Hammer" })) end
    check(S.crate ~= nil, "a crate set down beside the character")
    RT.pairOpen()
end)
wait(1)
step(function() RT.charTab("loot"); RT.worldTab("loot"); H.refresh() end)
wait(1.5)

-- a press on the game world
H.listOpen("world")
shotStep("list_open")
H.press(0, function() return S.world[1] end, function() return S.world[2] end)
step(function() check(S.l ~= nil and not H.isOpen(S.l), "a left press on the game world shuts the list", "at " .. S.world[1] .. "," .. S.world[2]) end)
-- a press on a ZeD window (the World window's middle, off the list)
H.listOpen("window")
step(function()
    local w = H.ww()
    S.wx, S.wy = H.offList(math.floor(w:getAbsoluteX() + w:getWidth() / 2), math.floor(w:getAbsoluteY() + w:getHeight() / 2))
    S.onWin = S.wx >= w:getAbsoluteX() and S.wx < w:getAbsoluteX() + w:getWidth() and S.wy >= w:getAbsoluteY() and S.wy < w:getAbsoluteY() + w:getHeight()
end)
H.press(0, function() return S.wx end, function() return S.wy end)
step(function() check(S.l ~= nil and not H.isOpen(S.l) and S.onWin, "a left press on the World window shuts the list", "at " .. S.wx .. "," .. S.wy .. ", on the window " .. tostring(S.onWin)) end)
-- a right press elsewhere
H.listOpen("right")
H.press(1, function() return S.world[1] end, function() return S.world[2] end)
wait(0.3)
step(function()
    check(S.l ~= nil and not H.isOpen(S.l), "a right press elsewhere shuts the list")
    -- (a right press on the world may open the game's own menu: shut it)
    H.closeMenus()
end)
wait(0.3)
-- the opening press: a press within the grace leaves it
step(function()
    H.home(); H.ctxOpt():setValue(2)
    H.btnOn(); H.ptrOn(S.world[1], S.world[2]); H.btn[0] = true
    H.openOn(S.crate)
end)
wait(0.05)
step(function() H.btn[0] = false end)
wait(0.1)
step(function() H.btnOff(); H.ptrOff() end)
wait(0.3)
-- (the list is read here, not as it is asked for: ZeD's menu comes up a frame after the game's)
step(function() S.l = H.list(); check(S.l ~= nil and H.isOpen(S.l), "a press held as the list opens (the opening press) leaves it up") end)
-- a press on its own rows leaves it up (its release would pick; not sent)
step(function()
    local l = S.l
    S.rx, S.ry = nil, nil
    local lv = l and l._levels and l._levels[1]
    if lv then S.rx, S.ry = math.floor(l:getAbsoluteX() + lv.x + lv.w / 2), math.floor(l:getAbsoluteY() + lv.y + lv.h / 2) end
end)
H.press(0, function() return S.rx or 0 end, function() return S.ry or 0 end)
step(function()
    check(S.rx ~= nil and S.l ~= nil and H.isOpen(S.l), "a press on the list's own rows leaves it up (the release is the pick)")
    if S.l then pcall(function() S.l:onKeyPress(Keyboard.KEY_ESCAPE) end) end
    H.closeMenus()
end)
wait(0.5)
shotStep("list_shut")
-- the window box's menu (Build's f31840e1f). Opened the real way: a press and release on the World window's box,
-- the box's own poll (ZeD_Window:_watchBoxes) reading the answered buttons and pointer; the window is told the
-- pointer is over it for that click (its isMouseOver is the engine's picking, which a script can't move).
function H.box()
    local w = H.ww()
    local box = nil
    pcall(function() box = w:windowBoxRect() end)
    if not box then return nil end
    return math.floor(w:getAbsoluteX() + box.x + box.w / 2), math.floor(w:getAbsoluteY() + box.y + box.h / 2)
end
function H.wmOpen(label)
    step(function()
        H.closeMenus()
        if ZeD.WindowMenu.current and ZeD.WindowMenu.current._ctx.open then ZeD.WindowMenu.current:close() end
        S.bx, S.by = H.box()
        local w = H.ww()
        w.isMouseOver = function() return true end
    end)
    H.press(0, function() return S.bx or 0 end, function() return S.by or 0 end)
    wait(0.2)
    step(function()
        H.ww().isMouseOver = nil
        S.wm = ZeD.WindowMenu.current
        if not (S.wm and S.wm._ctx.open) then check(false, label .. ": a click on the window box pulls its menu down"); S.wm = nil end
    end)
end
function H.wmShut(what)
    step(function()
        check(S.wm ~= nil and not S.wm._ctx.open, what)
        if S.wm and S.wm._ctx.open then pcall(function() S.wm:close() end) end
        H.closeMenus()
    end)
    wait(0.3)
end
H.wmOpen("world")
step(function() if S.wm then check(true, "a click on the window box pulls its menu down (the box's own poll)") end end)
shotStep("windowmenu")
step(function()
    S.mx, S.my = S.world[1], S.world[2]
    local m = S.wm
    if m and m._levels and m:_levelAt(S.mx - m:getAbsoluteX(), S.my - m:getAbsoluteY()) then S.mx, S.my = 5, getCore():getScreenHeight() - 5 end
end)
H.press(0, function() return S.mx end, function() return S.my end)
H.wmShut("window box menu: a left press on the game world shuts it")
H.wmOpen("another window")
step(function()
    local w = H.cw()
    S.cx, S.cy = math.floor(w:getAbsoluteX() + w:getWidth() / 2), math.floor(w:getAbsoluteY() + w:getHeight() * 0.7)
    local m = S.wm
    S.cOff = not (m and m:_levelAt(S.cx - m:getAbsoluteX(), S.cy - m:getAbsoluteY()))
end)
H.press(0, function() return S.cx end, function() return S.cy end)
step(function() if not S.cOff then say("NOTE the Character window's spot was under the menu") end end)
H.wmShut("window box menu: a left press on the Character window shuts it")
H.wmOpen("right")
H.press(1, function() return S.mx end, function() return S.my end)
H.wmShut("window box menu: a right press elsewhere shuts it")
-- a second click on the box: the press is the menu's (kept), its release over the box shuts it, no pull down again
H.wmOpen("second click")
step(function() S.wm2 = S.wm end)
H.press(0, function() return S.bx or 0 end, function() return S.by or 0 end)
step(function()
    local m = S.wm2
    S.keptOnPress = m ~= nil and m._ctx.open
    -- (the engine's release on the menu, which a script's answered button does not send: its onMouseUp at the box)
    if m then pcall(function() m:onMouseUp(S.bx - m:getAbsoluteX(), S.by - m:getAbsoluteY()) end) end
end)
wait(0.5)
step(function()
    local m, cur = S.wm2, ZeD.WindowMenu.current
    local again = cur ~= nil and cur ~= m and cur._ctx.open
    check(S.keptOnPress and m ~= nil and not m._ctx.open and not again, "window box menu: a second click on the box shuts it and does not pull it down again",
        "kept on the press " .. tostring(S.keptOnPress) .. ", shut " .. tostring(m and not m._ctx.open) .. ", down again " .. tostring(again))
    if cur and cur._ctx.open then pcall(function() cur:close() end) end
end)
wait(0.3)
-- opened on a held press (the press that pulls it down still down): up past the grace and the release
step(function()
    H.closeMenus()
    S.bx, S.by = H.box()
    H.btnOn(); H.ptrOn(S.bx or 0, S.by or 0); H.btn[0] = true
    pcall(function() ZeD.WindowMenu.open(H.ww()) end)
    S.wm = ZeD.WindowMenu.current
end)
wait(0.4)
step(function() H.btn[0] = false end)
wait(0.2)
step(function()
    H.btnOff(); H.ptrOff()
    check(S.wm ~= nil and S.wm._ctx.open, "the window box's menu, opened on a held press, stays up past the grace and the release")
    if S.wm and S.wm._ctx.open then pcall(function() S.wm:close() end) end
end)
wait(0.3)

-- ================================================================== the end: everything as found
step(function()
    H.btnOff(); H.ptrOff()
    pcall(function() H.ww().isMouseOver = nil end)
    H.closeMenus()
    pcall(function() H.ctxOpt():setValue(S.ctx0 or 1) end)
    H.home()
    for _, it in ipairs(S.made) do H.unmake(it) end
    S.made = {}
    for _, t in ipairs(S.tiles) do H.rmTile(t) end
    H.refresh()
    local e = errs()
    check(e == 0, "no Lua error while it ran", e .. " errors")
    say(passes .. " passed, " .. fails .. " failed")
    say("VERDICT " .. (fails == 0 and "PASS" or "FAIL") .. " " .. passes)
    say("DONE")
end)

local function tick()
    local s = Q.list[Q.i]
    if not s then Events.OnRenderTick.Remove(tick); return end
    local t = now()
    if s.k == "do" then
        local ok, e = pcall(s.fn); if not ok then fails = fails + 1; say("FAIL step " .. Q.i .. " threw: " .. tostring(e)) end
        Q.i = Q.i + 1
    elseif s.k == "wait" then
        s.t0 = s.t0 or t
        if t - s.t0 >= s.sec * 1000 then Q.i = Q.i + 1 end
    elseif s.k == "until" then
        s.t0 = s.t0 or t
        local ok, r = pcall(s.fn)
        local done = ok and r
        if done or t - s.t0 >= s.sec * 1000 then
            if s.after then local okA, eA = pcall(s.after, done and true or false); if not okA then fails = fails + 1; say("FAIL step " .. Q.i .. " threw: " .. tostring(eA)) end
            else check(done, s.label, (not done) and ("not within " .. s.sec .. " s") or nil) end
            Q.i = Q.i + 1
        end
    elseif s.k == "drive" then
        s.t0 = s.t0 or t
        local ok, d = pcall(s.tick)
        if not ok then say("NOTE a drive threw: " .. tostring(d)); d = true end
        if d or t - s.t0 >= s.sec * 1000 then
            if not d then say("NOTE a drive ran its " .. s.sec .. " s out") end
            Q.i = Q.i + 1
        end
    end
end
-- (OnRenderTick: the pause menu stops OnTick, and section a works in it)
Events.OnRenderTick.Add(tick)
say("armed")
