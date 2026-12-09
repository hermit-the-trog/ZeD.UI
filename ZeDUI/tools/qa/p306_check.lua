-- ZeDUI/tools/qa/p306_check.lua  (Dec 9 2026, QA; tag p06)
-- Punch 306, Ache's four bugs (Build's f2fdf30b8), in game at 4K and in a 1280x800 window. Run after zedqa_prelude.lua
-- and rt_kit.lua (p306_check.txt).
--   a. mouse buttons bind: the pause menu, Options, Controls: a game key asked for, then the middle button (2) goes
--      down: it binds; a side button (3) for a second key; a mod's key with the other side button (4); a button
--      already held when the wait began binds only once let go and pressed again. Discard puts every key back.
--      The catcher reads the buttons with isMouseButtonDown each frame; the script answers that call for the
--      buttons it "presses" (the real buttons can't be pressed by a script). Whether the game then acts on a mouse
--      binding in play is the game's own (Java) side: not checked here.
--   b. the wheel over the World window's container strip (Loot tab, one container shown): down goes to the next,
--      up to the last, past the padlocked crate, the list slid to keep the pick in sight; a fast spin stops at the
--      end; after a pause (750 ms) it goes round. With two columns open, or on another tab, it only slides the
--      list. The same over the Character window's bag column (three bags carried).
--   c. right-click menus while walking, both menu styles (strip and list): a mouse menu on a crate stays up while
--      the character walks 3 squares off (and one opened while already walking); a click elsewhere shuts it;
--      Escape shuts it and the game's pause menu stays shut on the key's release (295c's taker). A pad menu
--      (the menu's pad flag set, as a pad opening sets it) still shuts after 2 squares (punch 220).
--   d. Ache's picture: the World window's loot side rolled with Maps open. Rolled, Maps closed and opened again,
--      every other tab, Loot, each time the window measured against its drawer and tabs: no empty band.
-- The walk is the character set down a step at a time (no Lua call walks him). Pictures p06_<4k|deck>_*.png.
-- grep "ZEDQA p06".
local TAG = "p06"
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

-- ================================================================== setup
step(function()
    say("start " .. SIZE .. " " .. getCore():getScreenWidth() .. "x" .. getCore():getScreenHeight()
        .. ": wheel " .. tostring(ZeD_WorldWindow.wheelContainer ~= nil) .. " " .. tostring(ZeD_CharacterWindow.wheelContainer ~= nil)
        .. ", catcher " .. tostring(ZeD_MMKeyCatcher and ZeD_MMKeyCatcher.armButtons ~= nil))
    check(ZeD_WorldWindow.wheelContainer ~= nil and ZeD_CharacterWindow.wheelContainer ~= nil and ZeD_MMKeyCatcher ~= nil and ZeD_MMKeyCatcher.armButtons ~= nil,
        "the game's copy has punch 306 (the wheel and the button catcher)")
    pcall(function() p:setGodMod(true); p:setInvisible(true) end)
    S.hx, S.hy = p:getX(), p:getY()
    local spots = {}
    for _, d in ipairs({ { 1, 0 }, { 1, -1 }, { 0, -1 }, { -1, -1 }, { -1, 0 }, { -1, 1 }, { 0, 1 }, { 1, 1 } }) do
        local sq = H.sqAt(d[1], d[2])
        if sq and sq:isFree(false) then spots[#spots + 1] = sq end
    end
    say("free squares in reach: " .. #spots)
    -- crates and counters round the character (two on a square where there is room), the padlocked crate third
    local CR = { "carpentry_01_16" }
    local CO = { "fixtures_counters_01_0", "fixtures_counters_01_8", "fixtures_counters_01_16" }
    local things = { H.itemType({ "Base.Hammer" }), H.itemType({ "Base.Spoon" }), H.itemType({ "Base.Bleach" }), H.itemType({ "Base.Pot", "Base.Saucepan" }) }
    local n = 0
    for i, sq in ipairs(spots) do
        if i == 3 then S.L = H.mkLocked(sq); if S.L then H.add(S.L.inv, things[4]) end
        else
            local t = H.mkTile(sq, (i % 2 == 0) and CO or CR)
            if t then n = n + 1; H.add(t.inv, things[(n % 3) + 1]); S.crate = S.crate or ((t.sprite == "carpentry_01_16") and t or nil) end
            if i <= 6 then
                local t2 = H.mkTile(sq, CR)
                if t2 then n = n + 1; H.add(t2.inv, things[(n % 3) + 1]) end
            end
        end
    end
    check(n >= 6 and S.L ~= nil and S.crate ~= nil, "the scene: crates and counters round the character and a padlocked crate", n .. " containers and the padlocked crate " .. tostring(S.L ~= nil))
    -- three bags carried, for the Character window's bag column
    local inv = p:getInventory()
    for _, ft in ipairs({ H.itemType({ "Base.Bag_Schoolbag" }), H.itemType({ "Base.Bag_Satchel", "Base.Purse" }), H.itemType({ "Base.Bag_DuffelBag", "Base.Bag_FannyPackFront" }) }) do
        if ft then H.add(inv, ft) end
    end
    RT.pairOpen()
end)
wait(1)
step(function() RT.charTab("loot"); RT.worldTab("loot"); H.refresh() end)
wait(2)

-- ================================================================== b. the wheel
step(function()
    local w = H.ww()
    local order, locked = H.worldOrder(w)
    S.wOrder, S.wLocked = order, locked
    say("World strip: " .. #order .. " open containers " .. H.join(order) .. ", locked " .. H.join(locked) .. "; " .. H.overflow(w))
    check(#locked >= 1, "the padlocked crate is on the World strip")
    H.wheelPass("World strip", w, order, locked, function(ci) pcall(function() ZeD_WorldWindow._showAlone(w, w._mainContent, ci) end) end)
end)
wait(0.4)
shotStep("wheel_end")
wait(0.6)
step(function() H.wheelWrap1() end)
wait(1)
step(function() H.wheelWrap2() end)
wait(0.4)
shotStep("wheel_round")
-- two columns open: the wheel only slides
step(function()
    local w = H.ww()
    local st = w._containerStrip
    local picked = 0
    for _, ci in ipairs({ S.wOrder[2], S.wOrder[3] }) do
        for _, z in ipairs(st._hitZones or {}) do
            if z.id == ci or z.id == ("cnt:" .. ci) then
                local x, y = z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2)
                local was = isCtrlKeyDown
                isCtrlKeyDown = function() return true end
                pcall(function() st:onMouseDown(x, y); st:onMouseUp(x, y) end)
                isCtrlKeyDown = was
                picked = picked + 1
            end
        end
    end
    say("columns Ctrl-clicked: " .. picked)
end)
wait(1)
step(function()
    local w = H.ww()
    local cols = #(w._mcSelected or {})
    local a0, o0 = w._activeContainer, w._stripScrollOffset or 0
    H.wheel(w, 1)
    check(cols >= 2 and w._activeContainer == a0, "World strip, two columns open: the wheel leaves the containers shown alone", cols .. " columns, active " .. tostring(a0) .. " to " .. tostring(w._activeContainer))
    check((w._stripScrollOffset or 0) ~= o0, "World strip, two columns open: the wheel slides the list", o0 .. " to " .. tostring(w._stripScrollOffset))
    w._stripScrollOffset = o0
    pcall(function() ZeD_WorldWindow._showAlone(w, w._mainContent, S.wOrder[1]) end)
end)
wait(0.6)
step(function()
    local w = H.ww()
    check(#(w._mcSelected or {}) == 0, "World strip: back to one container shown", #(w._mcSelected or {}) .. " columns")
    RT.worldTab("craft")
end)
wait(1.2)
step(function()
    local w = H.ww()
    local a0, o0 = w._activeContainer, w._stripScrollOffset or 0
    H.wheel(w, 1)
    check(w._activeTab ~= "loot" and w._activeContainer == a0, "World strip on another tab (" .. tostring(w._activeTab) .. "): the wheel leaves the container", tostring(a0) .. " to " .. tostring(w._activeContainer))
    say("another tab: the list " .. o0 .. " to " .. tostring(w._stripScrollOffset))
    w._stripScrollOffset = o0
    RT.worldTab("loot")
end)
wait(1)
-- the Character window's bag column
step(function()
    local w = H.cw()
    local order = H.charOrder(w)
    say("bag column: " .. H.join(order) .. "; " .. H.overflow(w))
    H.wheelPass("bag column", w, order, nil, function(ci) pcall(function() ZeD_CharacterWindow._showAlone(w, w._mainContent, ci) end) end)
end)
wait(1)
step(function() H.wheelWrap1() end)
wait(1)
step(function() H.wheelWrap2() end)
wait(0.4)
shotStep("bagwheel")
step(function()
    local w = H.cw()
    local other = nil
    for _, z in ipairs((w._tabStripPanel and w._tabStripPanel._hitZones) or {}) do
        local id = type(z.id) == "string" and z.id:match("^tab:(.+)$")
        if id and id ~= "loot" and not other then other = id end
    end
    S.cOther = other
    if other then RT.charTab(other) end
end)
wait(1.2)
step(function()
    local w = H.cw()
    if not S.cOther then check(false, "bag column on another tab", "no other tab found"); return end
    local a0 = H.cur(w)
    H.wheel(w, 1)
    check(w._activeTab ~= "loot" and H.cur(w) == a0, "bag column on another tab (" .. tostring(w._activeTab) .. "): the wheel leaves the bag", tostring(a0) .. " to " .. tostring(H.cur(w)))
    RT.charTab("loot")
end)
wait(1)

-- ================================================================== c. menus while walking (both styles)
for _, style in ipairs({ 1, 2 }) do
    local sname = (style == 1) and "strip menu" or "list menu"
    step(function()
        S.ctx0 = S.ctx0 or H.ctxOpt():getValue()
        H.ctxOpt():setValue(style)
        H.home()
        H.openOn(S.crate)
    end)
    wait(0.6)
    step(function()
        S.m = H.menu()
        check(H.isOpen(S.m), sname .. ": the crate's menu opens with the mouse", S.m and S.m.Type or "no menu")
        check(S.m == nil or not S.m._joyfocus, sname .. ": it is a mouse menu (no pad flag)")
    end)
    H.walk(0, 3, 1.5)
    wait(0.5)
    step(function()
        check(H.isOpen(S.m) and H.menu() == S.m, sname .. ", mouse: the menu stays up while the character walks 3 squares off")
    end)
    shotStep("walk_" .. style)
    step(function()
        local m = S.m
        if not H.isOpen(m) then return end
        local how = nil
        if m.onMouseDownOutside then how = "the menu's press outside"; pcall(function() m:onMouseDownOutside(-1, -1) end)
        elseif m.onMouseUpOutside then how = "the menu's release outside"; pcall(function() m:onMouseUpOutside(-1, -1) end) end
        if not how or H.isOpen(m) then
            local v = H.vmenu()
            if v and v.onMouseDownOutside then how = (how and (how .. ", then ") or "") .. "the game's menu's press outside"; pcall(function() v:onMouseDownOutside(-1, -1) end) end
        end
        S.how = tostring(how)
    end)
    wait(0.4)
    step(function()
        check(not H.isOpen(S.m), sname .. ", mouse: a click elsewhere shuts it", "by " .. S.how)
        H.home()
    end)
    -- opened while already walking: the walk started, the menu opened mid-walk, the walk goes on
    step(function() S.walk0 = now() end)
    H.walk(0, 1, 0.5)
    step(function() H.openOn(S.crate) end)
    H.walkFrom(function() return p:getX(), p:getY() end, 0, 2.5, 1.2)
    wait(0.4)
    step(function()
        local m = H.menu()
        check(H.isOpen(m), sname .. ", mouse: opened while walking, it stays up as the walk goes on (3.5 squares in all)")
        S.m = m
    end)
    -- Escape: the menu shuts, the pause menu stays shut on the release (295c's taker), the next Escape opens it
    step(function()
        local m = S.m
        if not H.isOpen(m) then return end
        pcall(function() m:onKeyPress(Keyboard.KEY_ESCAPE) end)
        S.escShut = not H.isOpen(m)
        pcall(function() ToggleEscapeMenu(Keyboard.KEY_ESCAPE) end)
    end)
    wait(0.5)
    step(function()
        local up = MainScreen.instance ~= nil and MainScreen.instance:isVisible()
        check(S.escShut == true and not up, sname .. ", mouse: Escape shuts it and the pause menu stays shut on the key's release", "shut " .. tostring(S.escShut) .. ", pause menu " .. tostring(up))
        if up then pcall(function() ToggleEscapeMenu(getCore():getKey(KeybindId.MAIN_MENU)) end) end
        H.home()
    end)
    wait(0.5)
    -- the pad's menu: walking 2 squares still shuts it
    step(function() H.openOn(S.crate) end)
    wait(0.5)
    step(function()
        S.m = H.menu()
        if S.m then S.m._joyfocus = true end
        check(H.isOpen(S.m), sname .. ", pad: the menu opens (its pad flag set, as a pad opening sets it)")
    end)
    H.walk(0, 2.5, 1.2)
    wait(0.5)
    step(function()
        check(not H.isOpen(S.m), sname .. ", pad: walking 2.5 squares off shuts it (punch 220)")
        if S.m then S.m._joyfocus = false end
        H.closeMenus()
        H.home()
    end)
    wait(0.5)
end
step(function() pcall(function() H.ctxOpt():setValue(S.ctx0 or 1) end) end)

-- ================================================================== d. the rolled World window (Ache's picture)
function H.tabPress(id)
    local w = H.ww()
    local st = w and w._actionTabStrip
    for _, z in ipairs((st and st._hitZones) or {}) do
        if z.id == "tab:" .. id then pcall(function() st:onMouseDown(z.x + 2, z.y + 2); st:onMouseUp(z.x + 2, z.y + 2) end); return true end
    end
    return false
end
function H.tabIds()
    local out = {}
    local w = H.ww()
    for _, z in ipairs((w and w._actionTabStrip and w._actionTabStrip._hitZones) or {}) do
        local id = type(z.id) == "string" and z.id:match("^tab:(.+)$")
        if id then out[#out + 1] = id end
    end
    return out
end
S.band = {}
function H.measure(label)
    local w = H.ww()
    local W = math.floor(w:getWidth())
    local D = math.floor(w._drawerEffW or 0)
    local Tb = math.floor(w._actionTabStrip and w._actionTabStrip:getWidth() or ZeD.T.px(36))
    local band = W - D - Tb
    say("rolled: " .. label .. ": tab " .. tostring(w._activeTab) .. ", rolled " .. tostring(w._rolled) .. ", window " .. W .. ", drawer " .. D .. ", tabs " .. Tb .. ", band " .. band)
    if w._rolled then S.band[#S.band + 1] = { label = label, band = band } end
    return band
end
function H.settle(label, sec)
    wait(sec or 1.5)
    step(function() H.measure(label) end)
end
step(function()
    local w = H.ww()
    H.closeMenus()
    S.w0 = { x = w:getX(), y = w:getY(), w = w:getWidth(), h = w:getHeight() }
    say("the World window at " .. math.floor(S.w0.x) .. "," .. math.floor(S.w0.y) .. " " .. math.floor(S.w0.w) .. "x" .. math.floor(S.w0.h) .. "; tabs " .. H.join(H.tabIds()))
    H.tabPress("maps")
end)
H.settle("Maps open, not rolled", 2)
step(function() pcall(function() ZeD.Curtain.roll(H.ww()) end) end)
H.settle("rolled with Maps open", 1.5)
shotStep("rolled_maps")
-- (Dec 9 2026, second pass: a press on the open tab shuts its drawer and unrolls the window, so the tabs are switched
-- first, while it stays rolled, then Maps is shut and opened again)
step(function()
    S.others = {}
    for _, id in ipairs(H.tabIds()) do if id ~= "loot" and id ~= "maps" then S.others[#S.others + 1] = id end end
end)
for i = 1, 8 do
    step(function() local id = S.others[i]; if id then H.tabPress(id) end end)
    wait(1.5)
    step(function() local id = S.others[i]; if id then H.measure("rolled, switched to " .. id) end end)
end
step(function() H.tabPress("maps") end)
H.settle("rolled, back to Maps", 1.5)
shotStep("rolled_maps_again")
step(function() H.tabPress("maps") end)
H.settle("Maps pressed again (its drawer shut)", 1.5)
step(function() H.tabPress("maps") end)
H.settle("Maps opened again from the tabs", 1.5)
-- the same from a window made wider first (a wide window is where a band would show)
step(function()
    local w = H.ww()
    pcall(function() ZeD.Curtain.unroll(w) end)
end)
wait(1.5)
step(function()
    local w = H.ww()
    if w._rolled then pcall(function() ZeD.Curtain.finishUnroll(w) end) end
    H.tabPress("loot")
end)
wait(1.5)
step(function()
    local w = H.ww()
    local sw = getCore():getScreenWidth()
    pcall(function() w:setX(math.max(0, math.floor(sw * 0.15))); w:setWidth(math.floor(sw * 0.7)) end)
    say("the World window made wider: " .. math.floor(w:getWidth()) .. " px")
    H.tabPress("maps")
end)
H.settle("wide, Maps open, not rolled", 2)
step(function() pcall(function() ZeD.Curtain.roll(H.ww()) end) end)
H.settle("wide, rolled with Maps open", 1.5)
step(function() H.tabPress("forage") end)
H.settle("wide, rolled, Forage", 1.5)
step(function() H.tabPress("craft") end)
H.settle("wide, rolled, Craft", 1.5)
step(function() H.tabPress("maps") end)
H.settle("wide, rolled, Maps again", 1.5)
shotStep("rolled_wide")
step(function() H.tabPress("maps") end)
H.settle("wide, Maps shut", 1.5)
step(function() H.tabPress("maps") end)
H.settle("wide, Maps opened again", 1.5)
step(function() H.tabPress("loot") end)
H.settle("wide, Loot pressed", 1.5)
shotStep("rolled_loot")
step(function()
    local bad = {}
    local worst = 0
    for _, b in ipairs(S.band) do
        if b.band > 2 then bad[#bad + 1] = b.label .. " (" .. b.band .. " px)" end
        if b.band > worst then worst = b.band end
    end
    check(#S.band >= 6 and #bad == 0, "rolled: no empty band right of the tabs, " .. #S.band .. " rolled states measured", (#bad > 0 and table.concat(bad, "; ") or ("widest " .. worst .. " px")))
end)
-- the window put back as found
step(function()
    local w = H.ww()
    pcall(function() ZeD.Curtain.unroll(w) end)
end)
wait(1.5)
step(function()
    local w = H.ww()
    if w._rolled then pcall(function() ZeD.Curtain.finishUnroll(w) end) end
    H.tabPress("loot")
end)
wait(1)
step(function()
    local w = H.ww()
    pcall(function() w:setWidth(S.w0.w); w:setX(S.w0.x); w:setY(S.w0.y) end)
    check(not w._rolled, "the World window unrolled again")
end)
wait(1)

-- ================================================================== a. mouse buttons bind (Options, Controls)
step(function()
    S.mu = MainScreen.instance ~= nil and MainScreen.instance:isVisible()
    if not S.mu then pcall(function() ToggleEscapeMenu(getCore():getKey(KeybindId.MAIN_MENU)) end) end
end)
waitFor(function() return MainScreen.instance ~= nil and MainScreen.instance:isVisible() and MM.pauseOpts ~= nil end, 10, "the pause menu opens",
    function(ok) check(ok, "the pause menu opens"); if ok then pcall(MM.openOptions) end end)
waitFor(function() return MM.pauseOpts ~= nil and MM.pauseOpts:isVisible() end, 6, "Options opens from the pause menu", function(ok)
    check(ok, "Options opens from the pause menu")
    if not ok then return end
    local w = MM.pauseOpts
    for i, pg in ipairs(w:pages()) do if pg.raw == "controls" then w.pageIdx = i end end
    w.scroll = 0
    S.kA, S.kB, S.kM = H.keyPick()
    say("keys: " .. H.keyName(S.kA) .. " " .. tostring(S.kA and S.kA.keyCode) .. ", " .. H.keyName(S.kB) .. " " .. tostring(S.kB and S.kB.keyCode)
        .. ", mod key " .. (S.kM and (H.keyName(S.kM) .. " " .. tostring(S.kM.keyCode)) or "none"))
    S.k0 = {}
    for _, e in ipairs({ S.kA, S.kB, S.kM }) do if e then S.k0[e] = { e.keyCode, e.shift, e.ctrl, e.alt } end end
    S.off = Mouse and Mouse.BTN_OFFSET
    check(S.kA ~= nil and S.kB ~= nil and S.off ~= nil, "two game keys to bind and the game's mouse button offset", tostring(S.off))
end)
-- the middle button held as the wait begins: nothing until it is let go and pressed again
step(function()
    local w = MM.pauseOpts
    if not (w and S.kA) then return end
    H.btnOn()
    H.btn[2] = true
    pcall(function() w.find:setText(tostring(getText("UI_optionscreen_binding_" .. H.keyName(S.kA)) or H.keyName(S.kA))) end)
    w:startCapture(S.kA)
end)
wait(0.5)
step(function()
    local w = MM.pauseOpts
    if not (w and S.kA) then return end
    check(w.confirm == "key" and S.kA.keyCode == S.k0[S.kA][1], "a button already down when the wait began does not bind (the band still asks)", tostring(w.confirm))
    H.btn[2] = false
end)
wait(0.3)
step(function() H.btn[2] = true end)
wait(0.5)
step(function()
    local w = MM.pauseOpts
    if not (w and S.kA) then return end
    local ok, why = H.took(w, S.kA, S.off + 2)
    check(ok, "the middle button binds (" .. H.keyName(S.kA) .. ")", why)
    H.btn[2] = false
end)
wait(0.5)
shotStep("bind_middle")
-- a side button for the second key
step(function()
    local w = MM.pauseOpts
    if not (w and S.kB) then return end
    pcall(function() w.find:setText("") end)
    w:startCapture(S.kB)
end)
wait(0.3)
step(function() H.btn[3] = true end)
wait(0.5)
step(function()
    local w = MM.pauseOpts
    if not (w and S.kB) then return end
    local ok, why = H.took(w, S.kB, S.off + 3)
    check(ok, "a side button binds (" .. H.keyName(S.kB) .. ")", why)
    H.btn[3] = false
end)
wait(0.3)
-- a mod's key with the other side button
step(function()
    local w = MM.pauseOpts
    if not (w and S.kM) then say("NOTE no mod key in this game's list: the mod key's bind not checked"); return end
    w:startCapture(S.kM)
end)
wait(0.3)
step(function() H.btn[4] = true end)
wait(0.5)
step(function()
    local w = MM.pauseOpts
    if not (w and S.kM) then return end
    local ok, why = H.took(w, S.kM, S.off + 4)
    check(ok, "the other side button binds a mod's key (" .. H.keyName(S.kM) .. ")", why)
    H.btn[4] = false
end)
wait(0.3)
step(function()
    H.btnOff()
    local w = MM.pauseOpts
    if w then
        pcall(function() w.find:setText("") end)
        if w.confirm then pcall(function() w:setConfirm(false) end) end
        pcall(function() GameKeyboard.setDoLuaKeyPressed(true) end)
        pcall(function() w:discard() end)
    end
end)
wait(0.6)
step(function()
    local bad = {}
    for e, k in pairs(S.k0 or {}) do
        local nowE = e
        for _, v in ipairs(MainOptions.keyText or {}) do if not v.value and v.txt and H.keyName(v) == H.keyName(e) then nowE = v end end
        if nowE.keyCode ~= k[1] then bad[#bad + 1] = H.keyName(e) .. " " .. tostring(nowE.keyCode) .. " (was " .. tostring(k[1]) .. ")" end
    end
    check(#bad == 0, "Discard puts every key back as it was", table.concat(bad, "; "))
    if not S.mu and MainScreen.instance and MainScreen.instance:isVisible() then pcall(function() ToggleEscapeMenu(getCore():getKey(KeybindId.MAIN_MENU)) end) end
end)
wait(1.5)

-- ================================================================== the end: everything as found
step(function()
    H.btnOff()
    H.closeMenus()
    pcall(function() H.ctxOpt():setValue(S.ctx0 or 1) end)
    H.home()
    for _, it in ipairs(S.made) do H.unmake(it) end
    S.made = {}
    for _, t in ipairs(S.tiles) do H.rmTile(t) end
    H.refresh()
    pcall(function() GameKeyboard.setDoLuaKeyPressed(true) end)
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
