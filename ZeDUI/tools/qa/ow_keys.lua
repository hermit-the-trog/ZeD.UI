-- ZeDUI/tools/qa/ow_keys.lua  (Dec 23 2026, QA; tag ow_keys): in a save, with a real mouse and real keys, what the punch list still owes:
--   295d            the belt's bag button, clicked 6 times right after a load; then once on a belt that has faded
--   7, 71e, 73c     the pointer resting on a window's box, its close box and a row of ZeD's own right-click menu: the hint stays
--   295c            Escape with a right-click menu open shuts the menu alone, Escape again is the pause screen; list and strip
--   S91, from 306   the inventory key bound to the middle button and to a side button, pressed in play
--   71a             an object's card over the Craft tab of an oven. ZeD has no card of an oven's own any more, so it is the generator's
--   73h             the Maps header keeps the ink in use in view (a half card on a small screen: run it at 1280 x 800 too)
--   72b             the Lite belt with 1 slot, 4 and the most: the controller walks it, the real mouse drags a thing onto it. 0 can not be:
--                   the game always keeps the slot on the back
--   72a             the game's own screens by their keys with one switch on: windows, dashboard, quick wheels, character page
--   136             Enter, and Shift with Enter, in the Lua console's scratchpad (the game has to run with -debug); B2 of punch
--                   353 is the same: either Shift, also while the suggestions are open
--   164             a flyer read, then a notebook: no gray box of the flyer's over the page, at 1x and 1.75x
-- key_post.ps1, started beside it, sends the keys and the mouse to this game's window. zedqa_prelude.lua, rt_kit.lua and fx_pad.lua first.
-- Puts back what it changes. Pictures: zqa_owk_*.png.
if not (RT and QAPAD) then error("ow_keys: rt_kit.lua and fx_pad.lua first") end
local Q = RT.make("ow_keys")
Q.maxMs = 720000
local P, B, St, Sc, p, pn, core = QAPAD, ZeD.Belt, ZeD.Settings, ZeD.Scale, RT.p, RT.pn, getCore()
local SW, SH = core:getScreenWidth(), core:getScreenHeight()
local S = { ok = true, undo = {}, seen = {}, at = { 0, 0 } }
local H = {}
local BTN = { L = 0, R = 1, M = 2, ["4"] = 3 }
local BARE = { math.floor(SW * 0.5), math.floor(SH * 0.3) }   -- (the open world, with ZeD's windows shut)

-- ===================================================================== the steps
local function step(n, fn) Q.step(n, function() if S.ok then fn() end end) end
local function waitFor(n, max, cond, fn)
    Q.waitFor(n, max, function() return not S.ok or cond() end, function(ok) if S.ok then fn(ok) end end)
end
local function need(ok, what, detail)
    if not ok then S.ok = false; Q.check(false, what, detail) end
    return ok
end
local function undo(fn) S.undo[#S.undo + 1] = fn end
local function shot(name) core:TakeFullScreenshot("zqa_owk_" .. name .. ".png") end
local function post(words) print("ZEDQA MOUSE " .. words) end
local function key(n) print("ZEDQA KEY " .. n) end

function H.pause() local m = MainScreen.instance; return m ~= nil and m.inGame and m:isVisible() and true or false end
function H.menu() local v = getPlayerContextMenu(pn); return v and v._zedMenu or nil end
function H.menuUp() local m = H.menu(); return m ~= nil and m._ctx ~= nil and m._ctx.open == true end
local function tidy()
    for i = #S.undo, 1, -1 do
        local ok, e = pcall(S.undo[i])
        if not ok then Q.say("put back: " .. tostring(e)) end
    end
    S.undo = {}
    if H.menuUp() then H.menu():close() end
    if H.pause() then ToggleEscapeMenu(Keyboard.KEY_ESCAPE) end
end
-- a part starts from everything put back; one that fails leaves the next ones alone
local function part(name, mouse)
    Q.step(5, tidy)
    Q.step(30, function()
        S.ok = true
        if getGameSpeed() == 0 then ZEDQA_SPEED(1) end
        if mouse and not S.mouse then S.ok = false; Q.skip(name, "the pointer that key_post.ps1 posts is not read") end
        if S.ok then Q.say("part: " .. name) end
    end)
end

-- ===================================================================== the pointer
function H.watch() for b = 0, 3 do if isMouseButtonDown(b) then S.seen[b] = true end end end
function H.near() return math.abs(getMouseX() - S.at[1]) <= 2 and math.abs(getMouseY() - S.at[2]) <= 2 end
function H.where() return "the pointer at " .. getMouseX() .. "," .. getMouseY() .. ", asked for " .. S.at[1] .. "," .. S.at[2] end
function H.bare() return BARE[1], BARE[2] end
function H.goTo(what, where)
    step(2, function()
        local x, y = where()
        if not need(x ~= nil, "set-up: " .. what .. ": it is on the screen to point at") then return end
        S.at = { math.floor(x), math.floor(y) }
        post("MOVE " .. S.at[1] .. " " .. S.at[2])
    end)
    waitFor(1, 200, H.near, function(ok) need(ok, "set-up: " .. what .. ": the pointer is there", H.where()) end)
end
function H.click(what, where, button)
    local b = button or "L"
    H.goTo(what, where)
    step(4, function()
        S.seen[BTN[b]] = false
        post("DOWN " .. b .. " " .. S.at[1] .. " " .. S.at[2])
        post("UP " .. b .. " " .. S.at[1] .. " " .. S.at[2])
    end)
    waitFor(1, 200, function() return S.seen[BTN[b]] and not isMouseButtonDown(BTN[b]) end, function(ok)
        need(ok, "set-up: " .. what .. ": the press is read", H.where())
    end)
    step(4, function() end)
end
function H.mid(c, z, fx, fy) return c:getAbsoluteX() + z.x + math.floor(z.w * (fx or 0.5)), c:getAbsoluteY() + z.y + math.floor(z.h * (fy or 0.5)) end
-- one of ZeD's two windows lies over that place
function H.covered(x, y)
    if x == nil then return false end
    for _, w in ipairs({ RT.cw() or false, RT.ww() or false }) do
        local r = w and RT.rectOf(w)
        if r and x >= r.x and x < r.x + r.w and y >= r.y and y < r.y + r.h then return true end
    end
    return false
end
-- a thing's row in the Character window's list, where a press reaches it (nil: scrolled out of sight)
function H.rowAt(item)
    local w = RT.cw()
    local c = w and w._mainContent
    for _, z in ipairs(c and c._hitZones or {}) do
        if z.id == item then
            for _, f in ipairs({ 0.5, 0.3, 0.7 }) do
                local hz = c:hitZoneAt(z.x + math.floor(z.w * 0.4), z.y + math.floor(z.h * f))
                if hz ~= nil and hz.id == item then
                    -- (a row half under the foot still has its zone, and a press there takes hold of the window)
                    local x, y = H.mid(c, z, 0.4, f)
                    if y < w:getAbsoluteY() + w:getHeight() * 0.8 then return x, y end
                end
            end
        end
    end
    return nil
end
-- one of these he has none of: two of a kind share a row, and the row may be the other one's
function H.one(kinds)
    for _, ft in ipairs(kinds) do
        if not p:getInventory():containsTypeRecurse(ft:sub(6)) then return RT.give(ft) end
    end
    return RT.give(kinds[1])
end
function H.seek(item)
    if H.rowAt(item) ~= nil then return true end
    local w = RT.cw()
    local sc = w and w._mainContent and w._mainContent._scroll
    if sc then
        S.seekPos = (S.seekPos or -0.1) + 0.1
        if S.seekPos > 1.001 then S.seekPos = 0 end
        sc:setScrollPos(S.seekPos)
    end
    return false
end
function H.pair(what)
    step(5, function() RT.pairOpen() end)
    waitFor(20, 300, function() return RT.rectOf(RT.cw()) ~= nil and RT.rectOf(RT.ww()) ~= nil end, function(ok) need(ok, "set-up: " .. what .. ": both of ZeD's windows are up") end)
    step(40, function() ZeD.Halves.setPin(RT.cw(), nil, true); ZeD.Halves.setPin(RT.ww(), nil, true) end)   -- (or they roll up when the pointer leaves them)
    step(20, function() end)
end

-- ===================================================================== what is there now, to compare at the end
local SCREENS = { "windows", "dashboard", "wheels", "charinfo" }
local INV = KeybindId.TOGGLE_INVENTORY
function H.found()
    local t = { "inventory key " .. core:getKey(INV), "menu " .. St.contextStyleOption:getValue(), "look " .. St.lookStyleOption:getValue(),
        "scale " .. St.uiScaleOption:getValue(), "belt slots " .. #B.slots(pn) }
    for _, name in ipairs(SCREENS) do t[#t + 1] = name .. " " .. St.screenOptions[name]:getValue() end
    local w, on = p:getWornItems(), {}
    for i = 0, w:size() - 1 do on[#on + 1] = w:get(i):getItem():getType() end
    table.sort(on)
    return table.concat(t, ", ") .. ", " .. table.concat(on, ", ")
end

Q.step(1, function()
    ZEDQA_HOME("ow_keys")
    if getGameSpeed() == 0 then ZEDQA_SPEED(1) end
    S.was, S.before, S.snap = RT.isOpen(), H.found(), ZEDQA_LAYOUT_SNAP()
    RT.pairShut()
    Events.OnPostUIDraw.Add(H.watch)
    S.at = { BARE[1], BARE[2] }
    post("MOVE " .. S.at[1] .. " " .. S.at[2])
end)
Q.waitFor(1, 300, H.near, function(ok)
    S.mouse = Q.check(ok, "set-up: the game reads the pointer that key_post.ps1 posts", H.where())
    if ok then post("DOWN L " .. S.at[1] .. " " .. S.at[2]); post("UP L " .. S.at[1] .. " " .. S.at[2]) end
end)
Q.waitFor(1, 200, function() return not S.mouse or S.seen[0] end, function(ok)
    if S.mouse then S.mouse = Q.check(ok and H.near(), "set-up: and a press of its left button, at the same place", H.where()) end
end)

-- ===================================================================== 295d: the belt's bag button right after a load
function H.bag()
    local h = B.getHUD(pn)
    for _, b in ipairs(h and h._drawn and h._boxes or {}) do if b.kind == "bag" then return H.mid(h, b) end end
    return nil
end
part("295d: the belt's bag button", true)
step(2, function() S.bag, S.bagBad = {}, false end)
for i = 1, 6 do
    -- (an open window over the button takes the click, as it should: then a script shuts the windows and the next click opens them again)
    step(2, function() if RT.isOpen() and H.covered(H.bag()) then RT.pairShut(); S.bag[#S.bag + 1] = "(under a window: shut by the script)" end end)
    step(20, function() S.open0 = RT.isOpen() end)
    H.click("the belt's bag button", H.bag)
    waitFor(1, 90, function() return RT.isOpen() ~= S.open0 end, function(ok)
        S.bag[#S.bag + 1] = ok and (S.open0 and "shut" or "open") or "nothing"
        if not ok then S.bagBad = true end
    end)
end
step(20, function() Q.check(not S.bagBad, "295d: right after a load every one of 6 real clicks on the belt's bag button opens or shuts the windows", table.concat(S.bag, ", ")) end)
-- a belt that faded when he was left alone lets a click at once through to the world, by design, and takes one from a pointer that rested on it
step(5, function() RT.pairShut() end)
H.goTo("the open world", H.bare)
step(30, function()
    undo(function() ZeD.HudFade.hold("qa_rt", true) end)
    ZeD.HudFade.hold("qa_rt", false)
    ZeD.HudFade.debugIdle(pn, 60000)
end)
step(30, function() S.alpha = ZeD.HudFade.alpha(pn) end)
H.click("the faded belt's bag button", H.bag)
step(80, function() S.first = RT.isOpen(); RT.pairShut() end)
step(20, function() end)
H.click("the belt's bag button after a rest on it", H.bag)
step(40, function()
    Q.check(RT.isOpen(), "295d: a belt that has faded takes the click of a pointer that rested on it",
        "it stood at " .. string.format("%.2f", S.alpha or -1) .. "; the click at once " .. (S.first and "opened the windows" or "went through to the world (by design)"))
end)

-- ===================================================================== 7, 71e, 73c: the hints under a resting pointer
part("7, 71e, 73c: the hints of the window box and the close box", true)
H.pair("the hints")
function H.helpRest(get, rect, words, what)
    H.goTo(what, function() local w = get(); return H.mid(w, w[rect](w)) end)
    step(1, function()
        local take, w, want, h = ZeD.Help.take, get(), ZeD.tr(words), { n = 0, bad = 0, t0 = getTimestampMs() }
        S.h = h
        S.takeBack = function() ZeD.Help.take = take; S.takeBack = nil end
        undo(function() if S.takeBack then S.takeBack() end end)
        ZeD.Help.take = function(win)
            local t = take(win)
            if win == w then
                if t == want then h.n = h.n + 1 elseif h.n > 0 then h.bad, h.other = h.bad + 1, t end
            end
            return t
        end
    end)
    waitFor(1, 600, function() return getTimestampMs() - S.h.t0 > 2500 end, function()
        S.takeBack()
        Q.check(S.h.n > 30 and S.h.bad == 0, "7, 73c: a real pointer resting on " .. what .. ": its words come up once and stay",
            S.h.n .. " frames with them, then " .. S.h.bad .. " without" .. (S.h.bad > 0 and (" (" .. tostring(S.h.other) .. ")") or ""))
    end)
end
H.helpRest(RT.cw, "windowBoxRect", "UI_ZeD_WinMenu_Help", "the Character window's box")
H.helpRest(RT.cw, "closeRect", "UI_ZeD_WinMenu_CloseHelp", "the Character window's close box")
H.helpRest(RT.ww, "windowBoxRect", "UI_ZeD_WinMenu_Help", "the World window's box")
H.helpRest(RT.ww, "closeRect", "UI_ZeD_WinMenu_CloseHelp", "the World window's close box")

-- the menu of a tin, opened by a real right click on its row (style 2 the list, 1 the strip). A row of ours with a hint is in it, as
-- another mod would put one there, so there is always one to rest on
local LOOKS = { { 2, "the list" }, { 1, "the strip" } }
function H.fill(_, menu)
    local o = menu:addOption("QA: a row with a hint", nil, function() end)
    local t = ISInventoryPaneContextMenu.addToolTip()
    t.description = "The words of the hint."
    o.toolTip = t
end
function H.menuSetUp()
    step(2, function()
        local style = St.contextStyleOption:getValue()
        undo(function() St.contextStyleOption:setValue(style); Events.OnFillInventoryObjectContextMenu.Remove(H.fill) end)
        Events.OnFillInventoryObjectContextMenu.Add(H.fill)
        S.tin = S.tin or H.one({ "Base.TinnedBeans", "Base.CannedCorn", "Base.CannedPeas" })
        RT.charTab("loot")
    end)
end
function H.openMenu(look)
    step(2, function() St.contextStyleOption:setValue(look[1]) end)
    waitFor(20, 300, function() return H.seek(S.tin) end, function(ok) need(ok, "set-up: the tin's row is in the Character window") end)
    H.click("the tin's row", function() return H.rowAt(S.tin) end, "R")
    waitFor(1, 120, H.menuUp, function(ok) need(ok, "set-up: a right click on the tin's row opens " .. look[2]) end)
    step(15, function() end)
end
-- where to rest: the list's first row with a hint and no submenu; the strip's third cell in sight (every cell has its balloon)
function H.hintAt()
    local m, n, last = H.menu(), 0, nil
    local lv, c = m and m._levels and m._levels[1], m and m._layoutCache
    for _, z in ipairs(m and m._hitZones or {}) do
        local ri = type(z.id) == "string" and z.id:match("^row:1:(%d+)$")
        local r = lv and ri and lv.rows[tonumber(ri)]
        local d = r and r.def
        if d and not d.heading and not (d.children and #d.children > 0) and not d.subOption and ((d.body or "") ~= "" or d.bodyRich) then
            return H.mid(m, z, 0.4)
        end
        if not lv and c and type(z.id) == "string" and z.id:sub(1, 8) == "ctxcell_" and z.x >= c.stripX and z.x + z.w <= c.stripX + c.stripW and n < 3 then
            n, last = n + 1, z
        end
    end
    if last then return H.mid(m, last) end
    return nil
end
part("71e: the hint of ZeD's own right-click menu", true)
H.pair("the menu's hint")
H.menuSetUp()
for _, look in ipairs(LOOKS) do
    H.openMenu(look)
    H.goTo("a row of " .. look[2] .. " with a hint", H.hintAt)
    waitFor(30, 240, function() return ZeD.Balloon.up() and ZeD.Balloon._slot.owner == H.menu() end, function(ok)
        need(ok, "71e: a real pointer resting on a row of " .. look[2] .. ": its hint comes up", H.where())
        S.st = { n = 0, gap = 0, turn = 0, t0 = getTimestampMs(), key = ZeD.Balloon._slot.key, f = -1 }
    end)
    waitFor(1, 600, function()
        local b, t = ZeD.Balloon._slot, S.st
        t.n = t.n + 1
        if b.f == t.f then t.gap = t.gap + 1 end
        if b.key ~= t.key then t.turn, t.key = t.turn + 1, b.key end
        t.f = b.f
        return getTimestampMs() - t.t0 > 2000
    end, function()
        local t = S.st
        Q.check(t.n > 20 and t.gap == 0 and t.turn == 0 and H.menuUp(), "71e: a real pointer resting on a row of " .. look[2] .. ": the hint stays, with no flicker",
            t.n .. " frames, missing on " .. t.gap .. ", changed " .. t.turn .. " times")
        shot("71e_" .. (look[1] == 2 and "list" or "strip"))
    end)
    step(40, function() if H.menuUp() then H.menu():close() end end)
    step(15, function() end)
end

-- ===================================================================== 295c: Escape with a menu open
part("295c: Escape with a right-click menu open", true)
H.pair("Escape")
H.menuSetUp()
for _, look in ipairs(LOOKS) do
    H.openMenu(look)
    step(2, function() key(1) end)
    waitFor(1, 150, function() return not H.menuUp() or H.pause() end, function() end)
    step(40, function()
        Q.check(not H.menuUp() and not H.pause(), "295c: Escape with " .. look[2] .. " open shuts it, and no pause screen comes",
            "menu " .. tostring(H.menuUp()) .. ", pause " .. tostring(H.pause()) .. ", windows " .. tostring(RT.isOpen()))
        key(1)
    end)
    waitFor(1, 200, H.pause, function(ok) Q.check(ok, "295c: Escape again, with no menu, is the pause screen") end)
    step(30, function() if H.pause() then ToggleEscapeMenu(Keyboard.KEY_ESCAPE) end end)
    waitFor(5, 200, function() return not H.pause() end, function() end)
    step(20, function() if getGameSpeed() == 0 then ZEDQA_SPEED(1) end end)
end

-- ===================================================================== S91 from 306: a mouse button that is a key
part("S91: a mouse button bound to the inventory key", true)
step(2, function()
    local k, alt = core:getKey(INV), core:getAltKey(INV)
    undo(function() core:addKeyBinding(INV, k, alt, false, false, false) end)
end)
for _, b in ipairs({ { "M", 10002, "the middle button" }, { "4", 10003, "a side button" } }) do
    step(5, function() RT.pairShut(); core:addKeyBinding(INV, b[2], 0, false, false, false) end)
    H.click("the open world", H.bare, b[1])
    step(40, function() S.o1 = RT.isOpen() end)
    H.click("the open world", H.bare, b[1])
    step(40, function()
        Q.check(S.o1 and not RT.isOpen(), "S91: with the inventory key bound to " .. b[3] .. ", one press opens ZeD's windows and the next shuts them",
            "open after the first " .. tostring(S.o1) .. ", after the second " .. tostring(RT.isOpen()) .. ", key " .. core:getKey(INV))
    end)
end

-- ===================================================================== 71a: a card over the Craft tab of an oven
function H.squares()
    local out, x, y, z = {}, math.floor(p:getX()), math.floor(p:getY()), math.floor(p:getZ())
    for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 1, 1 }, { -1, 1 }, { 1, -1 }, { -1, -1 } }) do
        local sq = getCell():getGridSquare(x + d[1], y + d[2], z)
        if sq and sq:isFree(false) and not sq:HasTree() and sq:getVehicleContainer() == nil then out[#out + 1] = sq end
    end
    return out
end
function H.away(obj)
    local sq = obj:getSquare()
    if sq then
        sq:transmitRemoveItemFromSquare(obj)
        if obj:getObjectIndex() >= 0 then sq:RemoveTileObject(obj) end
    end
end
function H.onOven() local st = ZeD.Stations.current(p); return st ~= nil and st.obj == S.stove and RT.ww()._activeTab == "craft" and RT.ww()._drawerMode == "tab" end
function H.card() local c = ZeD_WorldWindow.getObjectCard(pn); return c and c.entry and RT.rectOf(c) and c or nil end
-- the place among the window's parts: a later one is drawn over an earlier one
function H.layer(panel) return RT.ww().javaObject:getControls():indexOf(panel.javaObject) end
part("71a: a card over the Craft tab of an oven", true)
H.pair("the oven")
step(2, function()
    local sq = H.squares()
    if not need(#sq >= 2, "set-up: two free squares beside him", #sq) then return end
    S.stove = IsoStove.new(getCell(), sq[1], getSprite("appliances_cooking_01_0"))
    undo(function()
        ZeD_WorldWindow.closeObjectCard(pn)
        ZeD.Stations.unbind(p)
        H.away(S.stove)
        if S.gen then H.away(S.gen); S.gen:remove(); S.gen = nil end
        RT.worldTab("loot")
    end)
    S.stove:createContainersFromSpriteProperties()
    sq[1]:AddSpecialObject(S.stove)
    if S.stove:getObjectIndex() < 0 then sq[1]:AddTileObject(S.stove) end
    S.gen = IsoGenerator.new(instanceItem("Base.Generator"), getCell(), sq[2])
    S.gen:setConnected(false)
    S.gen:setFuel(60)
    S.gen:setCondition(90)
end)
step(60, function() ZeD.Stations.open(p, S.stove) end)
waitFor(10, 400, H.onOven, function(ok) need(ok, "set-up: the oven is up in the Craft tab", tostring(RT.ww()._activeTab)) end)
step(40, function() ISWorldObjectContextMenu.onInfoGenerator(nil, S.gen, pn) end)
waitFor(10, 600, function() return H.card() ~= nil end, function(ok) need(ok, "set-up: the generator's card is up") end)
step(50, function()
    local w = RT.ww()
    local over, under = H.layer(w._itemDrawerPanel), H.layer(w._drawerPanel)
    Q.check(H.onOven() and under >= 0 and over > under, "71a: a card opened over the Craft tab of an oven is drawn over the tab, and the tab stays",
        "tab " .. tostring(w._activeTab) .. ", the card is part " .. over .. " of the window, the tab part " .. under)
    shot("71a_card_over_the_oven")
end)
H.click("the card's close key", function()
    local c = H.card()
    for _, z in ipairs(c and c._zones or {}) do if z.fid == "oc:back" then return H.mid(c, z) end end
    return nil
end)
waitFor(1, 150, function() return H.card() == nil end, function(ok)
    Q.check(ok and H.onOven(), "71a: a real click on the card's close key shuts the card, and the oven is still there in the Craft tab", "card " .. tostring(H.card() ~= nil) .. ", tab " .. tostring(RT.ww()._activeTab))
end)

-- ===================================================================== 73h: the ink in use on the Maps header
part("73h: the ink in use on the Maps header", true)
H.pair("the Maps tab")
step(2, function()
    RT.give("Base.GreenPen")
    local w = RT.ww()
    local ink, tool = w._mapActiveColor, w._mapActiveTool
    undo(function() w._mapActiveColor, w._mapActiveTool = ink, tool; RT.worldTab("loot") end)
    w._mapActiveColor, w._mapActiveTool = 5, nil   -- (green, the last of the five: the first to have no room)
    RT.worldTab("maps")
end)
waitFor(30, 900, function() local w = RT.ww(); return w._activeTab == "maps" and #(w._mapToolZones or {}) > 0 and w._mapPopoutZone ~= nil end, function(ok)
    need(ok, "set-up: the Maps tab is up with its tools", tostring(RT.ww()._activeTab))
end)
step(60, function() end)
H.click("a mark on the Maps header", function()
    local w = RT.ww()
    for _, z in ipairs(w._mapToolZones) do if z.id ~= "text" then return H.mid(w._drawerPanel, z) end end
    return nil
end)
waitFor(1, 120, function() return RT.ww()._mapActiveTool ~= nil end, function(ok) need(ok, "set-up: the mark is in his hand") end)
step(20, function()
    local w, z, n = RT.ww(), nil, 0
    local u = w._mapPopoutZone
    for _, c in ipairs(w._mapColorZones or {}) do n = n + 1; if c.idx == w._mapActiveColor then z = c end end
    Q.check(z ~= nil and w._mapActiveColor == 5 and z.x >= 0 and z.x + z.w <= u.x and z.x + z.w <= w._drawerPanel:getWidth(),
        "73h: with a green pen in use its ink is on the Maps header, clear of the button at its end",
        n .. " of 5 inks shown, the drawer " .. math.floor(w._drawerPanel:getWidth()) .. " wide, text " .. tostring(ZeD.currentSize) .. (z and (", the ink at " .. math.floor(z.x) .. ", the button at " .. math.floor(u.x)) or ", the ink is missing"))
    shot("73h_ink")
end)
step(40, function() end)

-- ===================================================================== 72b: the Lite belt
function H.hb() return getPlayerHotbar(pn) end
function H.refresh() triggerEvent("OnClothingUpdated", p); H.hb():refresh() end
function H.wear(ft)
    local it = RT.give(ft)
    local loc = it:IsInventoryContainer() and it:canBeEquipped() or nil
    if loc == nil or loc == "" then loc = it:getBodyLocation() end
    p:setWornItem(loc, it)
    return it
end
-- his own belts and holsters off, these on; put back with what hung on them
function H.dress(kinds)
    local worn, hung, on, hb = {}, {}, {}, H.hb()
    for i, s in ipairs(hb.availableSlot) do if hb.attachedItems[i] then hung[#hung + 1] = { item = hb.attachedItems[i], slot = s.slotType } end end
    local w = p:getWornItems()
    for i = 0, w:size() - 1 do worn[#worn + 1] = { loc = w:get(i):getLocation(), item = w:get(i):getItem() } end
    undo(function()
        for i in ipairs(hb.availableSlot) do if hb.attachedItems[i] and hb.attachedItems[i] == S.tool then hb:removeItem(S.tool, false) end end
        for _, it in ipairs(on) do p:removeWornItem(it) end
        for _, e in ipairs(worn) do if p:getWornItem(e.loc) ~= e.item then p:setWornItem(e.loc, e.item) end end
        H.refresh()
        for _, h in ipairs(hung) do
            for i, s in ipairs(hb.availableSlot) do
                if s.slotType == h.slot and hb.attachedItems[i] == nil then hb:attachItem(h.item, s.def.attachments[h.item:getAttachmentType()], i, s.def, false) end
            end
        end
    end)
    for _, e in ipairs(worn) do
        local a = e.item:getAttachmentsProvided()
        if a and a:size() > 0 then p:removeWornItem(e.item) end
    end
    for i in ipairs(hb.availableSlot) do if hb.attachedItems[i] then hb:removeItem(hb.attachedItems[i], false) end end
    for _, ft in ipairs(kinds) do on[#on + 1] = H.wear(ft) end
    H.refresh()
end
function H.belt() return B.getHUD(pn) end
function H.slotOnScreen(i) for _, b in ipairs(H.belt()._boxes) do if b.kind == "slot" and b.i == i then return H.mid(H.belt(), b) end end return nil end
-- (past its last box the belt lets go of the controller: a direction then would open a quick wheel)
function H.onBelt(n, fn) step(n, function() if P.jd.focus == H.belt() then fn() else P.up() end end) end
local SETS = {
    { name = "1 slot", least = 1, most = 1, tool = { "Base.BaseballBat", "Base.Shovel", "Base.Crowbar" }, kinds = {} },
    { name = "4 slots", least = 4, most = 4, tool = { "Base.HuntingKnife", "Base.MeatCleaver", "Base.HandAxe" }, kinds = { "Base.Belt2", "Base.HolsterSimple" } },
    { name = "the most slots", least = 8, most = 99, tool = { "Base.HuntingKnife", "Base.MeatCleaver", "Base.HandAxe" },
        kinds = { "Base.Bag_ALICE_BeltSus", "Base.HolsterDouble", "Base.HolsterAnkle", "Base.Bag_ALICEpack" } },   -- (the shoulder holster cannot be worn with the webbing)
}
for k, set in ipairs(SETS) do
    part("72b: the Lite belt, " .. set.name, true)
    step(2, function()
        post("FREE")
        RT.pairShut()
        local look = St.lookStyleOption:getValue()
        undo(function() St.lookStyleOption:setValue(look) end)
        St.lookStyleOption:setValue(2)
        H.dress(set.kinds)
        S.tool = H.one(set.tool)
    end)
    waitFor(30, 200, function() return H.belt()._drawn and #B.slots(pn) >= set.least end, function() end)
    step(20, function()
        local n, bad, right, first = 0, 0, nil, nil
        for _, b in ipairs(H.belt()._boxes) do
            if b.kind == "slot" then
                local x, y = H.belt():getAbsoluteX() + b.x, H.belt():getAbsoluteY() + b.y
                n, first = n + 1, first or x
                if (right and x < right) or x < 0 or x + b.w > SW or y < 0 or y + b.h > SH then bad = bad + 1 end
                right = x + b.w
            end
        end
        S.n = n
        need(Q.check(n >= set.least and n <= set.most and n == #B.slots(pn) and bad == 0, "72b: the Lite belt draws " .. set.name .. " in a row, each on the screen and none over another",
            n .. " drawn, the game has " .. #B.slots(pn) .. ", " .. bad .. " out of place; from " .. tostring(first) .. " to " .. tostring(right) .. " of " .. SW) or n > 0, "set-up: a belt to walk")
        shot("72b_lite_" .. k)
    end)
    step(40, function() undo(P.off); need(P.on(), "set-up: the stand-in controller is on") end)
    step(20, function() S.walk, S.walked = {}, 0; need(B.focus(pn), "set-up: the belt takes the controller") end)
    for _ = 1, math.min(set.most, 11) + 1 do
        step(1, function()
            local g = H.belt()._gp
            local b = g and H.belt()._boxes[g.idx]
            if b and b.kind == "slot" and P.jd.focus == H.belt() and not S.walk[b.i] then S.walk[b.i], S.walked = true, S.walked + 1 end
        end)
        P.tapDir(H.onBelt, "right")
    end
    step(5, function()
        Q.check(S.walked == S.n, "72b: the controller walks the Lite belt with " .. set.name .. ", every slot", S.walked .. " of " .. S.n)
        if P.jd.focus == H.belt() then H.belt():_leavePad() end
        P.off()
    end)
    -- the drag, by a real mouse: the button down on the row, its moves, the button up on the slot
    H.pair("the drag")
    step(2, function() RT.charTab("loot") end)
    waitFor(20, 300, function() return H.seek(S.tool) end, function(ok) need(ok, "set-up: the row of the thing to drag is in the Character window") end)
    step(2, function()
        S.slot = nil
        for i in ipairs(H.hb().availableSlot) do if not S.slot and H.hb().attachedItems[i] == nil and B.fits(H.hb(), i, S.tool) then S.slot = i end end
        if not need(S.slot ~= nil, "set-up: a free slot takes it") then return end
        if H.covered(H.slotOnScreen(S.slot)) then S.ok = false; Q.skip("72b: a real drag onto the Lite belt with " .. set.name, "a window lies over that slot at this size") end
    end)
    H.goTo("the row to drag", function() return H.rowAt(S.tool) end)
    step(4, function()
        S.from, S.seen[0] = S.at, false
        undo(function() if isMouseButtonDown(0) then post("UP L " .. S.at[1] .. " " .. S.at[2]) end end)
        post("DOWN L " .. S.at[1] .. " " .. S.at[2])
    end)
    waitFor(1, 200, function() return S.seen[0] end, function(ok) need(ok, "set-up: the drag's press is read", H.where()) end)
    -- (a hand's first move is still on the row; the list starts the drag there)
    H.goTo("the first bit of the drag", function() return S.from[1] + 24, S.from[2] + 8 end)
    for i = 1, 6 do
        H.goTo("the way to the slot", function()
            local x, y = H.slotOnScreen(S.slot)
            return S.from[1] + (x - S.from[1]) * i / 6, S.from[2] + (y - S.from[2]) * i / 6
        end)
    end
    step(15, function() S.carried = ISMouseDrag.dragging ~= nil; shot("72b_drag_" .. k) end)
    step(20, function() post("UP L " .. S.at[1] .. " " .. S.at[2]) end)
    waitFor(5, 500, function() return H.hb().attachedItems[S.slot] == S.tool end, function(ok)
        Q.check(ok, "72b: a real drag from the list puts a thing onto a free slot of the Lite belt with " .. set.name, S.tool:getType() .. " to slot " .. S.slot .. ", " .. tostring(B.slotName(H.hb().availableSlot[S.slot]))
            .. "; carried on the way " .. tostring(S.carried) .. ", the belt awake " .. tostring(ZeD.HudFade.live(pn)))
    end)
end

-- ===================================================================== 72a: the game's own screens by their keys
function H.alone(name)
    part("72a: only the switch of " .. name .. " on")
    step(2, function()
        post("FREE")
        RT.pairShut()
        local o = St.screenOptions[name]
        local was = o:getValue()
        undo(function() o:setValue(was); ZeD.Safe.reread() end)
        o:setValue(2)
        ZeD.Safe.reread()
    end)
    step(30, function() need(ZeD.Safe.on(name) and not ZeD.Safe.on(), "set-up: the switch of " .. name .. " is on and safe mode is not") end)
end
function H.up(w) return w ~= nil and w:getIsVisible() == true end
function H.pages() return H.up(getPlayerInventory(pn)), H.up(getPlayerLoot(pn)) end
H.alone("windows")
step(2, function() S.flips, S.zed, S.words = {}, false, "" end)
for i = 1, 2 do
    step(2, function() S.now = H.pages(); key(core:getKey(INV)) end)
    waitFor(1, 150, function() return H.pages() ~= S.now end, function(ok) S.flips[i] = ok end)
    step(20, function()
        local a, b = H.pages()
        S.zed = S.zed or RT.isOpen()
        S.words = S.words .. " inventory " .. tostring(a) .. " loot " .. tostring(b) .. ";"
        if a then shot("72a_windows") end
    end)
    step(40, function() end)
end
step(1, function()
    Q.check(S.flips[1] and S.flips[2] and not S.zed, "72a: with only the windows switch on, the inventory key shows and hides the game's own inventory and loot, and ZeD's windows stay away", "after each press:" .. S.words)
end)

H.alone("dashboard")
step(2, function()
    S.car, S.carDone, S.carWhy = nil, false, nil
    ZEDQA_CAR_WAIT("Base.CarNormal", "ow_keys", function(v) S.car, S.carDone = v, true end, function(why) S.carWhy, S.carDone = why, true end, 6000)
end)
waitFor(5, 3600, function() return S.carDone end, function()
    if not need(S.car ~= nil, "set-up: a car beside him", tostring(S.carWhy)) then return end
    local v = S.car
    local k = ZEDQA_CAR_PREP(v)
    undo(function() ZEDQA_CAR_AWAY(v, k) end)
    local ok, why = ZEDQA_CAR_ENTER(v, 0)
    need(ok, "set-up: he is at the wheel", tostring(why))
end)
waitFor(20, 200, function() return RT.rectOf(getPlayerVehicleDashboard(pn)) ~= nil end, function(ok)
    Q.check(ok and RT.rectOf(ZeD.Dashboard.getInstance(pn)) == nil, "72a: with only the dashboard switch on, the driver has the game's own dashboard and not ZeD's")
end)
function H.climate() local t = ISVehicleMenu.acui; return RT.rectOf(t and t[pn]) end
step(10, function()
    local k = core:getKey(KeybindId.VEHICLE_HEATER)
    if k == 0 or k >= 256 then S.ok = false; Q.skip("72a: the heater key with the dashboard switch on", "it has no key: " .. k); return end
    undo(function() if H.climate() then ISVehicleMenu.acui[pn]:removeFromUIManager() end end)
    key(k)
end)
waitFor(1, 150, function() return H.climate() ~= nil end, function(ok)
    Q.check(ok, "72a: and the heater key opens the game's own heater window")
    shot("72a_dashboard")
end)
step(40, function() end)

H.alone("wheels")
function H.wheel() local m = getPlayerRadialMenu(pn); return m and m:isReallyVisible() and m or nil end
step(2, function()
    local k = core:getKey(KeybindId.EMOTE)
    if not need(k > 0 and k < 256, "set-up: the emote wheel has a key", k) then return end
    undo(function() print("ZEDQA KEYUP " .. k); if H.wheel() then H.wheel():removeFromUIManager() end end)
    print("ZEDQA KEYDOWN " .. k)
end)
waitFor(1, 250, function() return H.wheel() ~= nil end, function(ok)
    Q.check(ok and not H.wheel()._zed, "72a: with only the quick wheels switch on, the emote key held down brings the game's own wheel",
        ok and ("ZeD's own: " .. tostring(H.wheel()._zed)) or "no wheel")
end)
step(20, function() shot("72a_wheel") end)
step(40, function() end)

H.alone("charinfo")
step(1, function() S.zed, S.words = false, "" end)
for _, k in ipairs({ { "Skills", KeybindId.TOGGLE_SKILL_PANEL }, { "Health", KeybindId.TOGGLE_HEALTH_PANEL }, { "Info", KeybindId.TOGGLE_INFO_PANEL }, { "Protection", KeybindId.TOGGLE_CLOTHING_PROTECTION_PANEL } }) do
    step(5, function() S.k = core:getKey(k[2]); S.k = S.k > 0 and S.k < 256 and S.k or nil; if S.k then key(S.k) end end)
    waitFor(1, 150, function() return not S.k or H.up(getPlayerInfoPanel(pn)) end, function(ok) S.o1 = ok end)
    step(20, function() S.zed = S.zed or RT.isOpen(); if k[1] == "Health" then shot("72a_character") end; if S.k then S.words = S.words .. " " .. k[1] end end)
    step(40, function() if S.k then key(S.k) end end)
    waitFor(1, 150, function() return not S.k or not H.up(getPlayerInfoPanel(pn)) end, function(ok)
        if not S.k then Q.say(k[1] .. ": no key is bound to it"); return end
        Q.check(S.o1 and ok, "72a: with only the character page switch on, the " .. k[1] .. " key opens the game's own page and shuts it again", "opened " .. tostring(S.o1) .. ", shut " .. tostring(ok))
    end)
end
step(5, function() Q.check(S.words ~= "" and not S.zed, "72a: and ZeD's Character window stays away from those keys", "pressed:" .. S.words) end)

-- ===================================================================== 136: Enter in the Lua console's scratchpad
part("136: Enter in the scratchpad")
step(2, function()
    local DC, C = ZeD.DebugConsole, ZeD.ConsoleScratch
    if not (DC and C and DC.debug() and DC.exists()) then S.ok = false; Q.skip("136: Enter in the Lua console's scratchpad", "the game runs without -debug"); return end
    local jc = DC.game()
    local was, runs = DC.up(jc), {}
    C.load()
    for i, r in ipairs(C.history) do runs[i] = r end
    undo(function()
        print("ZEDQA KEYUP 29")
        if DC.win then DC.win:_padSet("", 0); DC.win.pad:unfocus(); DC.win:setMode("line") end
        C.history = runs
        C.rev = C.rev + 1
        C.writeHistory()
        jc:setVisible(was)
    end)
    jc:setVisible(true)
end)
waitFor(10, 200, function() return ZeD.DebugConsole.isOpen() end, function(ok) need(ok, "set-up: ZeD's Lua console is open") end)
function H.pad(words) local w = ZeD.DebugConsole.win; w:setMode("pad"); w:_padSet(words); w.pad:focus() end
function H.padWords() return ZeD.DebugConsole.win:padText() end
step(20, function() H.pad("local zedqa_a = 1") end)
step(10, function() key(28) end)
waitFor(1, 200, function() return H.padWords() == "" end, function(ok) Q.check(ok, "136: Enter alone runs the scratchpad", "left in it: " .. H.padWords()) end)
-- Shift itself cannot be posted (the game's window lets go of a Shift the keyboard does not hold). Ctrl can, and the game answers for both
-- in one way (GameKeyboard.isKeyDown), which is how the scratchpad asks after Shift
step(20, function() print("ZEDQA KEYDOWN 29") end)
waitFor(1, 100, function() return Keyboard.isKeyDown(Keyboard.KEY_LCONTROL) end, function(ok) need(ok, "set-up: the game reads a posted Ctrl") end)
step(5, function() H.pad("local zedqa_b = 2") end)
step(10, function()
    S.typing, S.held = isCtrlKeyDown(), Keyboard.isKeyDown(Keyboard.KEY_LCONTROL)
    ZeD.DebugConsole.win.pad:unfocus()
end)
step(10, function()
    S.away = isCtrlKeyDown()
    print("ZEDQA KEYUP 29")
    Q.say("136 note: a held Ctrl: the keyboard says it is held " .. tostring(S.held) .. "; the game's own question, isCtrlKeyDown, says "
        .. tostring(S.typing) .. " with the scratchpad in use and " .. tostring(S.away) .. " without")
end)
-- the game as it is with Shift held in the scratchpad: the keyboard says yes and isShiftKeyDown no. The keyboard's answer for Shift is stood in for
function H.shiftEnter(code)
    local real = Keyboard.isKeyDown
    S.unshift = function() Keyboard.isKeyDown, S.unshift = real, nil end
    undo(function() if S.unshift then S.unshift() end end)
    Keyboard.isKeyDown = function(k) return k == code or real(k) end
    key(28)
end
step(5, function() H.pad("local zedqa_c = 3") end)
step(10, function() H.shiftEnter(Keyboard.KEY_LSHIFT) end)
waitFor(1, 100, function() return H.padWords() ~= "local zedqa_c = 3" end, function() end)
step(10, function()
    if S.unshift then S.unshift() end
    local w = H.padWords()
    Q.check(w == "local zedqa_c = 3\n", "136: Enter with Shift held makes a new line and does not run the scratchpad (Shift stood in for, as the game answers for it while a box is typed in)",
        "left in it: " .. (w:gsub("\n", "<new line>")))
end)
-- with the suggestions open Enter takes the picked one: with Shift it must not
step(5, function() H.pad("getPla") end)
waitFor(5, 200, function() return ZeD.DebugConsole.win.ac ~= nil end, function(ok)
    if need(ok, "set-up: getPla in the scratchpad brings suggestions", "in it: " .. H.padWords()) then H.shiftEnter(Keyboard.KEY_RSHIFT) end
end)
waitFor(1, 100, function() return H.padWords() ~= "getPla" end, function() end)
step(10, function()
    if S.unshift then S.unshift() end
    local w = H.padWords()
    Q.check(w == "getPla\n", "136, B2: with the suggestions open, Enter with the right Shift held makes a new line and takes none of them (Shift stood in for)",
        "left in it: " .. (w:gsub("\n", "<new line>")))
end)

-- ===================================================================== 164: a flyer, then a notebook
function H.scale(i)
    local o = St.uiScaleOption
    o:setValue(i)
    o.onChangeApply(o, i)
    S.scaleAt = getTimestampMs()
end
function H.scaled()
    if getTimestampMs() - (S.scaleAt or 0) < 600 or Sc._reopenAt ~= nil then return false end
    local a = Sc._appliedRoot
    return a ~= nil and math.abs(a - Sc.compute()) < 0.001 and math.abs(Sc.root() - a) < 0.001
end
function H.reader(mode)
    local r = ZeD.Reader.get(pn)
    return r ~= nil and r:isReallyVisible() and (r.mode == "notebook") == (mode == "notebook") and r or nil
end
for _, v in ipairs({ 1.0, 1.75 }) do
    local at = "at " .. v .. "x"
    part("164: a flyer, then a notebook, " .. at)
    step(2, function()
        local i
        for k, x in ipairs(St.scaleKeys) do if x == v then i = k end end
        if i == nil or St.scaleStepOff(St.uiScaleOption, i) then S.ok = false; Q.skip("164: " .. at, "too big for this screen"); return end
        local was, gt = St.uiScaleOption:getValue(), getGameTime()
        local hour = gt:getTimeOfDay()
        undo(function()
            local r = ZeD.Reader.get(pn)
            if r and r:getIsVisible() then if r.mode == "notebook" then r:endWriting() else r:close() end end
            gt:setTimeOfDay(hour)
            H.scale(was)
        end)
        RT.pairShut()
        gt:setTimeOfDay(12)
        H.scale(i)
        if not S.book then
            S.book, S.flyer = RT.give("Base.Notebook"), RT.give("Base.Flier")
            RT.give("Base.Pencil")
            S.flyer:getModData().printMedia = { id = "ustoreitmuldraugh", title = "Print_Media_UStoreItMuldraugh_title", info = "Print_Media_UStoreItMuldraugh_info", text = "Print_Text_UStoreItMuldraugh_info" }
        end
    end)
    waitFor(40, 900, function() return H.scaled() and not p:tooDarkToRead() end, function(ok) need(ok, "set-up: 164 " .. at .. ": the size is set and there is light to read") end)
    step(5, function() need(ZeD.Reader.openPrint(p, S.flyer), "set-up: 164 " .. at .. ": the flyer opens in the reader") end)
    waitFor(10, 200, function() return H.reader() ~= nil end, function(ok) if need(ok, "set-up: 164 " .. at .. ": the reader is up") then H.reader():setView("paper") end end)
    waitFor(20, 200, function() local r = H.reader(); return r ~= nil and r._vanillaPage == true and r._pageTone ~= nil end, function(ok) need(ok, "set-up: 164 " .. at .. ": the flyer's page is on the paper") end)
    step(30, function() H.reader():close() end)
    step(20, function() ISInventoryPaneContextMenu.onWriteSomething(S.book, true, pn) end)
    waitFor(10, 900, function() return H.reader("notebook") ~= nil end, function(ok) need(ok, "set-up: 164 " .. at .. ": the notebook is open to write in") end)
    step(40, function()
        local r = H.reader("notebook")
        Q.check(r ~= nil and not r._vanillaPage and r._pageTone == nil, "164: after a flyer the notebook has nothing of the flyer's page over it, " .. at, "look at the picture: no gray box over the page")
        shot("164_notebook_" .. (v == 1.0 and "1x" or "175x"))
    end)
    step(50, function() end)
end

-- ===================================================================== put back
Q.mark()
Q.step(5, tidy)
Q.step(5, function()
    post("FREE")
    P.off()
    Events.OnPostUIDraw.Remove(H.watch)
end)
Q.waitFor(40, 900, function() return S.scaleAt == nil or H.scaled() end, function() end)
Q.step(20, function() ZEDQA_LAYOUT_BACK(S.snap); if S.was then RT.pairOpen() else RT.pairShut() end end)
Q.step(40, function()
    local now = H.found()
    Q.check(now == S.before and RT.isOpen() == S.was and not H.pause() and not p:isDead(), "put back: the options, the inventory key, his clothes and the windows are as they were",
        now == S.before and "the same" or ("was " .. S.before .. " | now " .. now))
end)
Q.start()
