-- ZeDUI/tools/qa/ow_items.lua  (Dec 23 2026, QA; tag ow_items): IN GAME, single player, on 1.1.9 and on 1.2.5, after zedqa_prelude.lua and
-- rt_kit.lua, with key_post.ps1 beside the game (ow_items.txt says how). The looks of the punch list's "QA's move" that want a real pointer:
--   166   the chips under the pointer while things are dragged: one thing, two kinds, a mixed pick, a whole stack; both windows, list and grid
--   175g  a moodle's note with no window over it, and none once a window is dragged over it, the moodles at the right, the left, the bottom;
--         the Furniture chip above the game's position line at the screen's lower right corner
--   200   the Disassemble rows of a counter, a sink and a coffee table, in the strip and in the list
--   292   the mirrored grip in a window's lower left corner, and a drag from it
--   313   a bed's row, Force with the crowbar on a locked door, a window's and a curtain's rows, and the other new icons on one made-up menu
--   353   B10: the rows of a lamp, an armchair and a dryer whose names begin with a color, and the armchair under Disassemble (with 200)
-- On a screen under 1000 lines (1280x800) only 166 runs; at 4K all of it.
-- The pointer, the buttons and Ctrl are real ones: they are posted to the game's own window. Where a menu is asked for the way the game's
-- click handler asks for it and not by a click, the check says "(by its own call)". Pictures: zqa_ow_*.png, "_deck" at the end on the small screen.
-- It puts back: the pointer, his hands, every thing and tile it made, the grid choices, the moodles' place, his stats, the menu's look, the
-- windows' places. A part whose set-up fails says so in one failing check, and the next part goes on.
if not RT then error("ow_items: rt_kit.lua first") end
local Q = RT.make("ow_items")
Q.maxMs = 1080000
Q.maySkip = {}
local BIG = getCore():getScreenHeight() >= 1000
local S = { p = RT.p, pn = RT.pn, made = {}, grid = {}, tiles = {}, held = {}, keys = {}, mx = 0, my = 0, ok = false, dead = false, part = "set-up",
    size = BIG and "" or "_deck" }
local H, NIL = {}, {}
local IR = ZeD.InventoryRenderer

-- ===================================================================== steps: a part whose set-up failed is passed over
local function run(fn, ok)
    local good, err = pcall(fn, ok)
    if good then return end
    S.ok = false
    error(tostring(err))
end
local function step(n, fn) Q.step(n, function() if not S.dead then run(fn) end end) end
local function on(n, fn) step(n, function() if S.ok then fn() end end) end
local function onWait(n, max, cond, fn)
    Q.waitFor(n, max, function() if S.dead or not S.ok then return true end; return cond() end, function(ok) if not S.dead and S.ok then run(fn, ok) end end)
end
function H.need(ok, what, detail)
    if ok then return true end
    S.ok = false
    Q.check(false, "set-up: " .. S.part .. ": " .. what, detail)
    return false
end
local function part(name, fn)
    step(6, function()
        S.part, S.ok = name, true
        H.letGo()
        H.closeMenu()
        if fn then fn() end
    end)
end
local function shot(name)
    on(30, function() getCore():TakeFullScreenshot("zqa_ow_" .. name .. S.size .. ".png") end)
    on(30, function() end)
end

-- ===================================================================== the posted pointer, its buttons and the keys (key_post.ps1)
function H.post(s) print("ZEDQA MOUSE " .. s) end
function H.move(x, y)
    S.mx, S.my = math.floor(x), math.floor(y)
    H.post("MOVE " .. S.mx .. " " .. S.my)
end
function H.down(b) S.held[b] = true; H.post("DOWN " .. b .. " " .. S.mx .. " " .. S.my) end
function H.up(b) S.held[b] = nil; H.post("UP " .. b .. " " .. S.mx .. " " .. S.my) end
function H.keyDown(k) S.keys[k] = true; print("ZEDQA KEYDOWN " .. k) end
function H.keyUp(k) S.keys[k] = nil; print("ZEDQA KEYUP " .. k) end
function H.letGo()
    for _, b in ipairs({ "R", "L" }) do if S.held[b] then H.up(b) end end
    for _, k in ipairs({ 29 }) do if S.keys[k] then H.keyUp(k) end end
end
function H.there() return math.abs(getMouseX() - S.mx) <= 2 and math.abs(getMouseY() - S.my) <= 2 end
function H.at() return "the pointer at " .. getMouseX() .. "," .. getMouseY() .. ", posted " .. S.mx .. "," .. S.my end
-- the pointer to a spot (a function giving it, asked when its turn comes) and there
local function moveTo(what, spot)
    on(2, function()
        local x, y, why = spot()
        if H.need(x ~= nil, what .. ": a spot to point at", why) then H.move(x, y) end
    end)
    onWait(2, 300, H.there, function(ok) H.need(ok, what .. ": the posted pointer is there", H.at()) end)
end
-- with a button down: seven moves on the way to the spot
local function dragTo(what, spot)
    on(2, function()
        local x, y, why = spot()
        if H.need(x ~= nil, what .. ": a spot to drag to", why) then S.from, S.to = { S.mx, S.my }, { x, y } end
    end)
    for i = 1, 7 do
        on(9, function()
            H.move(S.from[1] + (S.to[1] - S.from[1]) * i / 7, S.from[2] + (S.to[2] - S.from[2]) * i / 7)
        end)
    end
    onWait(6, 300, H.there, function(ok) H.need(ok, what .. ": the dragged pointer is there", H.at()) end)
    on(12, function() end)
end
local function click(b) on(3, function() H.down(b); H.up(b) end) end
-- a spot of the screen under no window of ZeD's
function H.quiet()
    local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
    for _, at in ipairs({ { sw * 0.3, sh * 0.72 }, { sw * 0.5, sh * 0.78 }, { sw * 0.12, sh * 0.6 }, { 8, sh * 0.5 } }) do
        local x, y, free = math.floor(at[1]), math.floor(at[2]), true
        for _, w in ipairs({ RT.cw() or false, RT.ww() or false }) do
            local r = w and RT.rectOf(w)
            if r and x >= r.x - 4 and x < r.x + r.w + 4 and y >= r.y - 4 and y < r.y + r.h + 4 then free = false end
        end
        if free then return x, y end
    end
    return 8, math.floor(sh * 0.5)
end

-- ===================================================================== things, tiles, lists
function H.make(inv, ft)
    local it = inv:AddItem(ft)
    if it then it:getModData().ZeDQA_spawned = true; S.made[#S.made + 1] = it end
    return it
end
function H.take(it)
    if S.p:getPrimaryHandItem() == it then S.p:setPrimaryHandItem(nil) end
    if S.p:getSecondaryHandItem() == it then S.p:setSecondaryHandItem(nil) end
    local c = it:getContainer()
    if c then c:Remove(it) end
end
-- the first kind of a list he has none of, so that his own things never join the test's
function H.freshKind(list)
    for _, n in ipairs(list) do
        if getScriptManager():FindItem("Base." .. n) and S.p:getInventory():getItemCountRecurse("Base." .. n) == 0 then return "Base." .. n end
    end
    return nil
end
S.RING = { { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 }, { 1, 1 }, { -1, 1 }, { -1, -1 }, { 1, -1 }, { 2, 0 }, { 0, 2 }, { -2, 0 }, { 2, 2 }, { -2, 2 }, { 2, -2 } }
function H.freeSq(far)
    local x, y, z = math.floor(S.p:getX()), math.floor(S.p:getY()), math.floor(S.p:getZ())
    for i, d in ipairs(S.RING) do
        local q = getCell():getGridSquare(x + d[1], y + d[2], z)
        if q and (not far or i > 8) and q:isFree(false) and not q:HasTree() and not q:getVehicleContainer() then
            local taken = false
            for _, t in ipairs(S.tiles) do if t.sq == q then taken = true end end
            if not taken then return q end
        end
    end
    return nil
end
function H.keep(sq, o) S.tiles[#S.tiles + 1] = { o = o, sq = sq }; return o end
function H.tile(sq, name)
    if not (sq and getSprite(name)) then return nil end
    local o = IsoObject.new(getCell(), sq, name)
    o:createContainersFromSpriteProperties()
    sq:AddTileObject(o)
    return H.keep(sq, o)
end
function H.special(sq, o)
    sq:AddSpecialObject(o)
    if o:getObjectIndex() < 0 then sq:AddTileObject(o) end
    return H.keep(sq, o)
end
function H.tilesAway()
    for _, t in ipairs(S.tiles) do
        if t.o:getObjectIndex() >= 0 then
            t.sq:transmitRemoveItemFromSquare(t.o)
            if t.o:getObjectIndex() >= 0 then t.sq:RemoveTileObject(t.o) end
        end
    end
    S.tiles = {}
end
function H.screenOf(sq)
    return math.floor(isoToScreenX(S.pn, sq:getX() + 0.5, sq:getY() + 0.5, sq:getZ())), math.floor(isoToScreenY(S.pn, sq:getX() + 0.5, sq:getY() + 0.5, sq:getZ()))
end
function H.asList(inv, grid)
    local md = S.p:getModData()
    local st = md.ZeD_GridViews or {}
    md.ZeD_GridViews = st
    local key = IR.containerKey(inv, S.p)
    if not key then return end
    if S.grid[key] == nil then S.grid[key] = (st[key] == nil) and NIL or st[key] end
    IR.setGridKey(key, grid == true, S.p)
end
function H.zone(c, id)
    for _, z in ipairs(c and c._hitZones or {}) do if z.id == id then return z end end
    return nil
end
-- where a press lands on a thing's own row or cell, in the screen's pixels; nil while it can't be seen
function H.spotOf(c, items)
    for _, it in ipairs(items) do
        local z = H.zone(c, it)
        if z then
            for _, f in ipairs({ 0.6, 0.5, 0.75 }) do
                local x, y = z.x + math.floor(z.w * f), z.y + math.floor(z.h / 2)
                local hit = y > 0 and y < c:getHeight() and c:hitZoneAt(x, y)
                if hit and hit.id == it then return c:getAbsoluteX() + x, c:getAbsoluteY() + y end
            end
        end
    end
    return nil, nil, "its row is not in view"
end
-- asked once a frame: the row is in view, else the list a step further down
function H.seek(c, items)
    if H.spotOf(c, items) then return true end
    local sc = c._scroll
    if sc and sc.setScrollPos then
        S.seekPos = (S.seekPos or -0.08) + 0.08
        if S.seekPos > 1.001 then S.seekPos = 0 end
        sc:setScrollPos(S.seekPos)
    end
    return false
end
function H.clear(w)
    local c = w and w._mainContent
    if not c then return end
    for _, cs in ipairs(c._colStates or {}) do cs.selectedItems, cs.lastClickedItem = {}, nil end
    c._selectedItems, c._lastClickedItem, c._padMarks, c._deferredSelect = {}, nil, nil, nil
    w._updateDrawer(c)
end

-- ===================================================================== the right-click menu, either look
function H.menu() local v = getPlayerContextMenu(S.pn); return v and v._zedMenu or nil end
function H.isUp() local m = H.menu(); return m ~= nil and m._ctx ~= nil and m._ctx.open == true end
function H.closeMenu() local m = H.menu(); if m and m._ctx and m._ctx.open then m:close() end end
function H.defs()
    local m = H.menu()
    if not m then return {} end
    if m._levels then
        local out = {}
        for _, r in ipairs(m._levels[1] and m._levels[1].rows or {}) do if r.def then out[#out + 1] = r.def end end
        return out
    end
    return m._ctx.actions or {}
end
-- the first row a test says yes to, at the top or under one: the row, and the row it stands under
function H.findDef(yes, defs, up)
    for _, d in ipairs(defs or H.defs()) do if yes(d) then return d, up end end
    for _, d in ipairs(defs or H.defs()) do
        if d.children then
            local got, over = H.findDef(yes, d.children, d)
            if got then return got, over end
        end
    end
    return nil
end
function H.names(defs)
    local t = {}
    for _, d in ipairs(defs or H.defs()) do t[#t + 1] = tostring(d.name) .. (d.children and " >" or "") end
    return table.concat(t, ", ")
end
function H.style(v) ZeD.Settings.contextStyleOption:setValue(v) end
-- the strip turned to a row, as the wheel or a key would, and a submenu gone into (by its own call: the strip shows a few cells at a time)
function H.stripTo(def, into)
    local m = H.menu()
    for i, d in ipairs(m._ctx.items or {}) do
        if d == def then
            m._ctx.selected = i
            m:_rebuildTrack()
            if into then m:confirm() end
            return true
        end
    end
    return false
end
-- a row of the open list, by the list's own rows: its middle on the screen
function H.listSpot(def)
    local m = H.menu()
    for li, lv in ipairs(m and m._levels or {}) do
        for ri, r in ipairs(lv.rows or {}) do
            if r.def == def then
                local z = H.zone(m, "row:" .. li .. ":" .. ri)
                if z then return m:getAbsoluteX() + z.x + math.floor(z.w / 2), m:getAbsoluteY() + z.y + math.floor(z.h / 2) end
            end
        end
    end
    return nil, nil, "no such row in the list: " .. H.names()
end
function H.texName(d) return d and d.iconTexture and tostring(d.iconTexture:getName()) or "none" end
-- a world menu as the game's click handler asks for it (ISObjectClickHandler.doRClick): the object, the list of objects, a spot
function H.worldMenu(o, list)
    local sx, sy = H.screenOf(o:getSquare())
    ISContextManager.getInstance().createWorldMenu(S.pn, o, list, sx, sy)
end

-- ===================================================================== set-up
Q.step(5, function()
    S.pairWas = RT.isOpen()
    if ZEDQA_HOME then ZEDQA_HOME("ow_items") end
    if getGameSpeed() ~= 1 then if ZEDQA_SPEED then ZEDQA_SPEED(1) else setGameSpeed(1) end end
    RT.pairOpen()
    S.styleWas = ZeD.Settings.contextStyleOption:getValue()
    S.placeWas = ZeD.Settings.moodlePlaceOption:getValue()
    S.hands = { S.p:getPrimaryHandItem(), S.p:getSecondaryHandItem() }
    S.started = true
end)
Q.waitFor(40, 900, function()
    local cw, ww = RT.cw(), RT.ww()
    return cw ~= nil and ww ~= nil and RT.isOpen() and cw._mainContent ~= nil and ww._mainContent ~= nil and #(ww._containers or {}) > 0
end, function(ok)
    if not (ok and S.started) then S.dead = true; Q.check(false, "set-up: both windows are open"); return end
    if ZEDQA_LAYOUT_DEFAULT then ZEDQA_LAYOUT_DEFAULT("ow_items") end
    S.snap = ZEDQA_LAYOUT_SNAP and ZEDQA_LAYOUT_SNAP() or nil
    S.tabC, S.tabW = RT.cw()._activeTab, RT.ww()._activeTab
    RT.charTab("loot")
    RT.worldTab("loot")
    H.move(H.quiet())
end)
Q.waitFor(5, 600, H.there, function(ok)
    if S.dead then return end
    Q.check(ok, "set-up: the pointer that is posted is the pointer the game has", H.at())
    if not ok then S.dead = true; Q.say("key_post.ps1 has to run beside the game: nothing else is tried") end
end)

-- ===================================================================== 166: the chips under the pointer while things are dragged
-- what the drag draws, read from the draw itself: each chip's box and its words, in the screen's pixels
function H.spyDrag(c)
    local d = c and c._drag
    if not d or d._owSpied then return end   -- (a mark of its own: the game's rawget goes on to the class)
    d._owSpied = true
    local own = d.drawGhost
    d.drawGhost = function(self, panel)
        local g = { boxes = {}, words = {} }
        local ax, ay = panel:getAbsoluteX(), panel:getAbsoluteY()
        local rect, text = panel.drawRectBorder, panel.drawText
        panel.drawRectBorder = function(pp, x, y, w, h, ...)
            g.boxes[#g.boxes + 1] = { x = ax + x, y = ay + y, w = w, h = h }
            return rect(pp, x, y, w, h, ...)
        end
        panel.drawText = function(pp, s, ...) g.words[#g.words + 1] = tostring(s); return text(pp, s, ...) end
        local ok, err = pcall(own, self, panel)
        panel.drawRectBorder, panel.drawText = nil, nil
        if not ok then error(tostring(err)) end
        if #g.boxes > 0 then S.ghost = g end
    end
    S.spied = S.spied or {}
    S.spied[#S.spied + 1] = d
end
S.SIDES = {
    { key = "char", what = "the Character window", win = RT.cw, inv = function() return S.p:getInventory() end },
    { key = "world", what = "the World window", win = RT.ww, inv = function() return S.crateInv end },
}
part("166")
on(2, function()
    local sq = H.freeSq()
    if not H.need(sq ~= nil, "a free square beside him") then return end
    local o = H.tile(sq, "carpentry_01_16")
    S.crateInv = o and o:getContainer()
    if not H.need(S.crateInv ~= nil, "a crate beside him") then return end
    S.crateInv:setExplored(true)
    local one = H.freshKind({ "Hammer", "Wrench", "HandAxe" })
    local two = H.freshKind({ "Saw", "Screwdriver", "LugWrench", "Pan" })
    local many = H.freshKind({ "RippedSheets", "Twigs", "Button", "Pencil" })
    if not H.need(one and two and many, "three kinds he has none of") then return end
    for _, side in ipairs(S.SIDES) do
        local inv = side.inv()
        side.a, side.b, side.rags = H.make(inv, one), H.make(inv, two), {}
        for i = 1, 6 do side.rags[i] = H.make(inv, many) end
    end
    RT.ww()._containerTimer = 30
    H.spyDrag(RT.cw()._mainContent)
    H.spyDrag(RT.ww()._mainContent)
    S.dragsOk = true
end)
-- the World window on the crate, by a real click on its button (with One list on, its things are in the list already)
onWait(10, 900, function()
    if ZeD.NearbyLoot and ZeD.NearbyLoot.on and ZeD.NearbyLoot.on() then S.oneList = true; return true end
    for i, c in ipairs(RT.ww()._containers or {}) do if c.inventory == S.crateInv then S.crateAt = i; return H.zone(RT.ww()._containerStrip, i) ~= nil end end
    return false
end, function(ok) if not H.need(ok, "the crate has a button in the World window", #(RT.ww()._containers or {}) .. " containers") then S.dragsOk = false end end)
moveTo("the crate's button", function()
    if S.oneList then return H.quiet() end
    local st = RT.ww()._containerStrip
    local z = H.zone(st, S.crateAt)
    if not z then return nil, nil, "no zone" end
    return st:getAbsoluteX() + z.x + math.floor(z.w / 2), st:getAbsoluteY() + z.y + math.floor(z.h / 2)
end)
on(2, function() if not S.oneList then H.down("L"); H.up("L") end end)
onWait(5, 300, function() return S.oneList or RT.ww()._mainContent._inventory == S.crateInv end, function(ok)
    if not H.need(ok, "a click on the crate's button shows the crate") then S.dragsOk = false end
end)
-- picks: things picked with Ctrl held, one after the other; the last is the row the drag starts on. n: the things carried, back: chips behind
S.CASES = {
    { key = "one", what = "one thing", picks = {}, from = "a", n = 1, back = 0 },
    { key = "two", what = "two kinds", picks = { "a", "b" }, from = "b", n = 2, back = 1 },
    { key = "mixed", what = "a mixed pick (two kinds and a stack of six)", picks = { "a", "b", "rags" }, from = "a", n = 8, back = 2 },
    { key = "stack", what = "a whole stack of six", picks = {}, from = "rags", n = 6, back = 2 },
}
function H.dragCase(side, grid, c)
    local name = c.what .. ", " .. side.what .. (grid and ", grid" or ", list")
    local function content() return side.win()._mainContent end
    local function things(k) local v = side[k]; return type(v) == "table" and v[1] ~= nil and v or { v } end
    part("166 " .. name, function()
        if not S.dragsOk then S.ok = false; return end   -- (said once already)
        H.asList(side.inv(), grid)
        content()._expandedStacks = {}
        for _, cs in ipairs(content()._colStates or {}) do cs.expandedStacks = {} end
        H.clear(side.win())
        S.seekPos, S.ghost = nil, nil
    end)
    on(20, function() H.need(content()._inventory == side.inv() or S.oneList, "its list shows the right container") end)
    if #c.picks > 0 then
        on(2, function() H.keyDown(29) end)
        onWait(3, 200, function() return isCtrlKeyDown() end, function(ok) H.need(ok, "the posted Ctrl is held") end)
        for i, k in ipairs(c.picks) do
            onWait(3, 400, function() return H.seek(content(), things(k)) end, function(ok) H.need(ok, "the row of its " .. k .. " is in view") end)
            on(4, function() end)
            moveTo("the row of its " .. k, function() return H.spotOf(content(), things(k)) end)
            click("L")
            onWait(4, 200, function()
                local n = 0
                for _ in pairs(content()._selectedItems or {}) do n = n + 1 end
                S.nSel = n
                return n == i
            end, function(ok) H.need(ok, "Ctrl and a click pick it too", tostring(S.nSel) .. " picked, " .. i .. " wanted") end)
            on(8, function() end)
        end
        on(2, function() H.keyUp(29) end)
        onWait(3, 200, function() return not isCtrlKeyDown() end, function(ok) H.need(ok, "the posted Ctrl is let go") end)
    end
    onWait(3, 400, function() return H.seek(content(), things(c.from)) end, function(ok) H.need(ok, "the row the drag starts on is in view") end)
    on(4, function() end)
    moveTo("the row the drag starts on", function() return H.spotOf(content(), things(c.from)) end)
    on(3, function() H.down("L") end)
    onWait(4, 200, function() return content()._drag:isPending() or content()._drag:isActive() end, function(ok) H.need(ok, "the press takes hold of it") end)
    dragTo("the drag", function()
        local r = RT.rectOf(side.win())
        return r.x + r.w * 0.4, r.y + r.h * 0.62
    end)
    on(6, function()
        local d, g = content()._drag, S.ghost
        if not H.need(d:isActive() and g ~= nil, "the drag is on and a chip is drawn", tostring(d:isActive())) then return end
        local sw, sh, px = getCore():getScreenWidth(), getCore():getScreenHeight(), ZeD.T.px
        local front, mx, my = g.boxes[#g.boxes], getMouseX(), getMouseY()
        local over, off, far = 0, 0, math.abs(front.x - mx - px(12)) + math.abs(my - front.y - px(8))
        local t = {}
        for _, b in ipairs(g.boxes) do
            if mx >= b.x and mx < b.x + b.w and my >= b.y and my < b.y + b.h then over = over + 1 end
            if b.x < 0 or b.y < 0 or b.x + b.w > sw or b.y + b.h > sh then off = off + 1 end
            t[#t + 1] = string.format("%d,%d %dx%d", math.floor(b.x), math.floor(b.y), math.floor(b.w), math.floor(b.h))
        end
        local count = false
        for _, w in ipairs(g.words) do if w == "(" .. c.n .. ")" then count = true end end
        Q.check(#g.boxes == c.back + 1 and count == (c.n > 1) and over == 0 and off == 0 and far <= 6,
            "166 " .. name .. ": " .. (c.back + 1) .. " chips fanned behind each other beside the pointer, none on it"
            .. (c.n > 1 and (", the count (" .. c.n .. ")") or ", no count")
            .. " (look at zqa_ow_drag_" .. side.key .. "_" .. (grid and "grid" or "list") .. "_" .. c.key .. S.size .. ": the front chip whole and readable, the others peeping out up and to the right, icons sharp)",
            "chips " .. table.concat(t, " / ") .. ", words " .. table.concat(g.words, " ") .. ", the pointer " .. mx .. "," .. my .. ", " .. over .. " on it, " .. off .. " off the screen")
    end)
    shot("drag_" .. side.key .. "_" .. (grid and "grid" or "list") .. "_" .. c.key)
    -- the right button calls the drag off, so nothing moves
    on(3, function() H.down("R"); H.up("R") end)
    onWait(4, 300, function() return not content()._drag:isActive() end, function(ok) H.need(ok, "the right button calls the drag off") end)
    on(6, function() H.letGo() end)
    on(20, function()
        local n, all = 0, { side.a, side.b }
        for _, it in ipairs(side.rags) do all[#all + 1] = it end
        for _, it in ipairs(all) do if it:getContainer() == side.inv() then n = n + 1 end end
        if n ~= #all or H.isUp() then Q.check(false, "166 " .. name .. ": called off with the right button, nothing moved and no menu came", n .. " of " .. #all .. " still there, menu " .. tostring(H.isUp())) end
    end)
end
for _, side in ipairs(S.SIDES) do
    for _, grid in ipairs({ false, true }) do
        for _, c in ipairs(S.CASES) do H.dragCase(side, grid, c) end
    end
end

-- ===================================================================== 175g: a moodle's note, and a window dragged over the moodle
S.STATS = { HUNGER = 0.5, THIRST = 0.5, FATIGUE = 0.75, BOREDOM = 0.6, STRESS = 0.6 }   -- (of each one's own range)
function H.feel(back)
    local st = S.p:getStats()
    if back then
        for k, v in pairs(S.statWas or {}) do st:set(CharacterStat[k], v) end
        if S.godWas ~= nil then S.p:setGodMod(S.godWas) end
        S.statWas, S.godWas = nil, nil
        return
    end
    if not S.statWas then
        S.statWas = {}
        for k in pairs(S.STATS) do if CharacterStat[k] then S.statWas[k] = st:get(CharacterStat[k]) end end
        S.godWas = S.p:isGodMod()
    end
    S.p:setGodMod(false)
    for k, v in pairs(S.STATS) do
        local cs = CharacterStat[k]
        if cs then st:set(cs, cs:getMinimumValue() + (cs:getMaximumValue() - cs:getMinimumValue()) * v) end
    end
end
function H.moodles() return ZeD.Moodles.getLayer(S.pn) end
function H.moodleSpot(i)
    local L = H.moodles()
    if not (L and L._show and L._list and L._list[i]) then return nil, nil, "no moodle " .. i end
    local x, y = L:_slotXY(i)
    local s = L._size or 32
    return L:getAbsoluteX() + x + math.floor(s / 2), L:getAbsoluteY() + y + math.floor(s / 2), s
end
-- the note that is up now, "" for none
function H.note()
    if ZeD.Balloon.up() and type(ZeD.Balloon._slot.key) == "string" and string.sub(ZeD.Balloon._slot.key, 1, 7) == "moodle:" then return ZeD.Balloon._slot.key end
    return ""
end
-- a spot on a window's title bar that is no box of it, in the window's own pixels
function H.titleSpot(w)
    local boxes = { w:closeRect() or false, w:pinRect() or false, w:windowBoxRect() or false,
        (w._halves and ZeD.Halves and ZeD.Halves.pinRect(w, "left")) or false }
    local y = math.floor(w:titleBarHeight() / 2)
    for _, f in ipairs({ 0.5, 0.42, 0.58, 0.35, 0.65, 0.28 }) do
        local x, free = math.floor(w:getWidth() * f), true
        for _, b in ipairs(boxes) do if b and x >= b.x - 6 and x < b.x + b.w + 6 then free = false end end
        if free then return x, y end
    end
    return nil
end
if BIG then
    for i, place in ipairs({ "right", "left", "bottom" }) do
        part("175g moodles " .. place, function()
            RT.pairShut()
            ZeD.Settings.moodlePlaceOption:setValue(i)
            H.feel()
        end)
        onWait(30, 900, function()
            local L = H.moodles()
            return L ~= nil and L._show and L._mode == place and #(L._list or {}) >= 3 and L._rect ~= nil
        end, function(ok)
            local L = H.moodles()
            H.need(ok, "three moodles at the " .. place, L and (tostring(L._mode) .. ", " .. #(L._list or {}) .. " moodles") or "no layer")
        end)
        on(30, function() end)
        moveTo("the second moodle", function() return H.moodleSpot(2) end)
        onWait(4, 300, function() return H.note() ~= "" end, function(ok)
            local L = H.moodles()
            local want = "moodle:" .. tostring(L._list[2] and L._list[2].key)
            local c = L._chip
            local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
            local x, y = c and L:getAbsoluteX() + c.x or -1, c and L:getAbsoluteY() + c.y or -1
            H.need(Q.check(ok and H.note() == want and c ~= nil and x >= 0 and y >= 0 and x + c.w <= sw and y + c.h <= sh,
                "175g moodles at the " .. place .. ", no window near: the pointer on one brings its note, whole on the screen (look at zqa_ow_moodle_" .. place .. "_note)",
                "note '" .. H.note() .. "', wanted '" .. want .. "', " .. (c and string.format("%d,%d %dx%d", math.floor(x), math.floor(y), math.floor(c.w), math.floor(c.h)) or "not drawn")) or H.note() ~= "",
                "a note to lose", "none came")
        end)
        shot("moodle_" .. place .. "_note")
        on(5, function() RT.pairOpen(); H.move(H.quiet()) end)
        onWait(30, 300, function() return RT.rectOf(RT.cw()) ~= nil and H.there() end, function(ok) H.need(ok, "the pair is open again") end)
        on(30, function() RT.cw():bringToTop(); RT.cw()._lastTitleClick = nil end)
        moveTo("the Character window's title bar", function()
            local w = RT.cw()
            local x, y = H.titleSpot(w)
            if not x then return nil, nil, "only boxes on it" end
            S.grab = { x, y }
            return w:getAbsoluteX() + x, w:getAbsoluteY() + y
        end)
        on(4, function() H.down("L") end)
        dragTo("the window over the moodle", function()
            local w = RT.cw()
            local mx, my, s = H.moodleSpot(2)
            if not mx then return nil, nil, my end
            local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
            local x = math.max(0, math.min(mx - math.floor(w:getWidth() / 2), sw - w:getWidth()))
            local y = math.max(0, math.min(my - math.floor(w:getHeight() / 2), sh - w:getHeight()))
            return x + S.grab[1], y + S.grab[2]
        end)
        on(4, function() H.letGo() end)
        on(20, function()
            local r = RT.rectOf(RT.cw())
            local mx, my, s = H.moodleSpot(2)
            H.need(mx ~= nil and r ~= nil and mx - s / 2 >= r.x and mx + s / 2 <= r.x + r.w and my - s / 2 >= r.y and my + s / 2 <= r.y + r.h,
                "the dragged window lies over the moodle", r and string.format("window %d,%d %dx%d, moodle %s,%s", math.floor(r.x), math.floor(r.y), math.floor(r.w), math.floor(r.h), tostring(mx), tostring(my)))
        end)
        moveTo("a quiet place", H.quiet)
        onWait(40, 200, function() return H.note() == "" end, function() end)
        moveTo("the same moodle, under the window", function() return H.moodleSpot(2) end)
        on(1, function() S.t, S.saw = getTimestampMs(), nil end)
        onWait(1, 900, function()
            if H.note() ~= "" then S.saw = H.note() end
            return getTimestampMs() - S.t >= 1800
        end, function()
            Q.check(S.saw == nil and ZeD.Moodles.hoveredKey(S.pn) == nil and H.there(),
                "175g moodles at the " .. place .. ", a window dragged over one: the pointer there brings no moodle's note (look at zqa_ow_moodle_" .. place .. "_covered: the window whole, no moodle and no note on it)",
                "note " .. tostring(S.saw) .. " within 1.8 s, " .. H.at())
        end)
        shot("moodle_" .. place .. "_covered")
        step(5, function() H.letGo(); if S.snap then ZEDQA_LAYOUT_BACK(S.snap, nil) end end)
    end
    step(5, function() ZeD.Settings.moodlePlaceOption:setValue(S.placeWas); H.feel(true) end)

    -- ================================================================= 175g: the Furniture chip above the game's position line
    -- the version mark's own lines, read from its draw: the highest pixel they reach and how far they go to the left
    function H.spyMark()
        local w = RT.find(function(t) return t.revButton ~= nil and t.copyRev ~= nil end)
        if not w then return false end
        S.mark = { el = w, top = nil, left = nil, n = 0 }
        w.drawTextRight = function(el, s, x, y, r, g, b, a, font)
            local mk = S.mark
            local ty, tx = el:getAbsoluteY() + y, el:getAbsoluteX() + x - getTextManager():MeasureStringX(font, s)
            if mk.top == nil or ty < mk.top then mk.top = ty end
            if mk.left == nil or tx < mk.left then mk.left = tx end
            mk.n = mk.n + 1
            return ISUIElement.drawTextRight(el, s, x, y, r, g, b, a, font)
        end
        return true
    end
    local FT = ZeD.FurnitureTab
    part("175g the Furniture chip", function()
        S.spied175 = true
        if not H.need(H.spyMark(), "the game's version mark is on the screen") then return end
        H.move(H.quiet())
        if not RT.worldTab("furniture") then ZeD_WorldWindow.openTab(S.pn, "furniture") end
    end)
    onWait(20, 400, function() return FT.active(S.pn) and FT.cursorOf(S.pn) ~= nil and S.mark.n > 0 and S.mark.top ~= nil end, function(ok)
        H.need(ok, "the Furniture tab is at work and the position line is drawn", tostring(FT.active(S.pn)) .. ", lines " .. S.mark.n)
    end)
    on(2, function()
        -- the tile whose chip would lie on the lines: its right corner a little left of them, its top corner level with their top
        local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
        local best, bestD, tx, ty = nil, nil, S.mark.left - 20, S.mark.top + 14
        local ix, iy = math.floor(screenToIsoX(S.pn, tx, ty, 0)), math.floor(screenToIsoY(S.pn, tx, ty, 0))
        for dx = -3, 3 do
            for dy = -3, 3 do
                local sq = getCell():getGridSquare(ix + dx, iy + dy, 0)
                if sq and sq:isFree(false) and not sq:HasTree() then
                    local cx, cy = H.screenOf(sq)
                    local rx, ry = isoToScreenX(S.pn, sq:getX() + 1, sq:getY(), 0), isoToScreenY(S.pn, sq:getX(), sq:getY(), 0)
                    local d = math.abs(rx - tx) + 2 * math.abs(ry - ty)
                    if cx > 10 and cy > 10 and cx < sw - 10 and cy < sh - 6 and (not bestD or d < bestD) then best, bestD = sq, d end
                end
            end
        end
        if not H.need(best ~= nil, "a free tile at the screen's lower right corner") then return end
        S.chipSq = best
        S.chipTile = H.tile(best, "furniture_tables_low_01_3")
        H.need(S.chipTile ~= nil, "a low table on it")
    end)
    on(20, function() end)
    moveTo("the table", function() return H.screenOf(S.chipSq) end)
    onWait(20, 400, function()
        local c = FT.cap[S.pn]
        return FT.chip ~= nil and FT.chip:getWidth() > 2 and c ~= nil and c.sq == S.chipSq
    end, function(ok)
        local c = FT.cap[S.pn]
        H.need(ok, "the chip is up for that table", "chip " .. tostring(FT.chip and FT.chip:getWidth()) .. " wide, tile " .. tostring(c and c.sq and (c.sq:getX() .. "," .. c.sq:getY())))
    end)
    on(20, function()
        local r = RT.rectOf(FT.chip)
        local plain = isoToScreenY(S.pn, S.chipSq:getX(), S.chipSq:getY(), 0) + r.h / 2   -- (its bottom edge had it stayed beside the tile)
        Q.check(r.y + r.h <= S.mark.top and r.y >= 0 and r.x + r.w > S.mark.left and plain > S.mark.top,
            "175g the Furniture chip by the screen's lower right corner stands above the game's position line and its other lines, clear of them (look at zqa_ow_furniture_chip)",
            string.format("chip %d,%d %dx%d; the lines begin at %d and reach %d to the left; beside the tile its foot would be at %d", math.floor(r.x), math.floor(r.y), math.floor(r.w), math.floor(r.h),
                math.floor(S.mark.top), math.floor(S.mark.left), math.floor(plain)))
    end)
    shot("furniture_chip")
    step(5, function()
        if S.mark then S.mark.el.drawTextRight = nil; S.mark = nil end
        RT.worldTab("loot")
        H.tilesAway()
        H.move(H.quiet())
    end)

    -- ================================================================= 200: the Disassemble rows of a counter, a sink and a coffee table
    S.THREE = { { "a counter", { "fixtures_counters_01_39", "fixtures_counters_01_37", "fixtures_counters_01_5" } }, { "a sink", { "fixtures_sinks_01_5", "fixtures_sinks_01_9" } },
        { "a coffee table", { "furniture_tables_low_01_3" } }, { "a blue armchair", { "furniture_seating_indoor_03_24" } } }
    function H.isTakeApart(d) return d.name == getText("ContextMenu_Disassemble") end
    -- the rows under Disassemble: each its own piece's picture, cropped, no letters. The armchair's name begins with a color (punch 353, B10):
    -- a check of its own, 1.1.9 and 1.2.5 draw the paint of "Blue" there
    function H.checkThree(look, pic)
        local d = H.findDef(H.isTakeApart)
        local bad, seen = {}, {}
        for i, t in ipairs(S.three) do
            local row = nil
            for _, ch in ipairs(d and d.children or {}) do
                local v = ch.vanillaRef and ch.vanillaRef.param1
                if type(v) == "table" and v.object == t.o then row = ch end
            end
            local says = row and (tostring(row.name) .. " = " .. (row.pxIcon and ("ZeD's " .. row.pxIcon) or H.texName(row))) or (t.what .. " has no row")
            local own = row and row.iconTexture and row.iconTrim and not row.pxIcon and string.find(H.texName(row), t.sprite, 1, true) and true or false
            if i == 4 then
                Q.check(own, "353 B10 Disassemble in the " .. look .. ": the blue armchair shows its own picture, not the paint of its name's first word (look at " .. pic .. ")", says)
            else
                seen[i] = says
                if not own then bad[#bad + 1] = t.what end
            end
        end
        Q.check(#bad == 0, "200 Disassemble in the " .. look .. ": the counter, the sink and the coffee table each show their own picture, no letters (for the director's eye: "
            .. pic .. ")", table.concat(seen, "; ") .. (#bad > 0 and ("; wrong: " .. table.concat(bad, ", ")) or ""))
    end
    part("200", function()
        S.three = {}
        for _, t in ipairs(S.THREE) do
            local sq, o, name = H.freeSq(), nil, nil
            for _, n in ipairs(t[2]) do if not o then o = H.tile(sq, n); name = n end end
            if o then S.three[#S.three + 1] = { what = t[1], o = o, sprite = name } end
        end
        if not H.need(#S.three == 4, "a counter, a sink, a coffee table and an armchair beside him", #S.three .. " placed") then return end
        RT.pairShut()
        S.saw = H.make(S.p:getInventory(), "Base.Saw")
        S.scr = H.make(S.p:getInventory(), "Base.Screwdriver")
        H.make(S.p:getInventory(), "Base.Hammer")
        H.make(S.p:getInventory(), "Base.PipeWrench")
        H.move(H.quiet())
    end)
    for i, look in ipairs({ "strip", "list" }) do
        on(30, function()
            H.closeMenu()
            H.style(i)
            H.worldMenu(S.three[1].o, { S.three[1].o, S.three[2].o, S.three[3].o, S.three[4].o })
        end)
        onWait(5, 300, H.isUp, function(ok) H.need(ok, "the world menu is up (by its own call)") end)
        on(20, function() H.need(H.findDef(H.isTakeApart) ~= nil, "it has a Disassemble row", H.names()) end)
        if look == "strip" then
            on(2, function() H.need(H.stripTo(H.findDef(H.isTakeApart), true), "the strip goes into Disassemble") end)
        else
            moveTo("Disassemble in the list", function() return H.listSpot(H.findDef(H.isTakeApart)) end)
            onWait(4, 300, function() local m = H.menu(); return m ~= nil and m._levels ~= nil and m._levels[2] ~= nil end, function(ok)
                H.need(ok, "the pointer resting on Disassemble opens its rows")
            end)
        end
        on(20, function() H.checkThree(look, "zqa_ow_disassemble_" .. look) end)
        shot("disassemble_" .. look)
    end
    step(5, function()
        H.closeMenu()
        H.style(S.styleWas)
        H.tilesAway()
        RT.pairOpen()
    end)

    -- ================================================================= 292: the mirrored grip in the lower left corner
    -- the grip's lines, counted as they are drawn on the window's top layer in that corner
    function H.spyGrip()
        if S.dotsWas then return end
        S.dotsWas = ZeD.Atoms.stairDots
        S.dots = 0
        ZeD.Atoms.stairDots = function(panel, ox, oy, u, D, mirror, ...)
            local w = S.gripWin
            if mirror and w and panel == w._zedOverlay and ox < w:resizeWidgetHeight() and oy > w:getHeight() - 2 * w:resizeWidgetHeight() then S.dots = S.dots + 1 end
            return S.dotsWas(panel, ox, oy, u, D, mirror, ...)
        end
    end
    for _, k in ipairs({ { "char", "the Character window", RT.cw }, { "world", "the World window", RT.ww } }) do
        local who, win = k[2], k[3]
        part("292 " .. who, function()
            if S.snap then ZEDQA_LAYOUT_BACK(S.snap, nil) end
            H.spyGrip()
            S.gripWin = win()
            H.move(H.quiet())
        end)
        on(40, function() win():bringToTop(); S.dots = 0 end)
        on(10, function() S.idle = S.dots end)
        moveTo("its lower left corner", function()
            local r = RT.rectOf(win())
            if not r then return nil, nil, "the window is not up" end
            return r.x + ZeD.T.px(4), r.y + r.h - ZeD.T.px(4)
        end)
        onWait(10, 300, function() return win()._rzLit == "sw" end, function(ok)
            H.need(ok, "a rest on the corner lights its grip", tostring(win()._rzLit) .. ", " .. H.at())
        end)
        on(1, function() S.dots = 0 end)
        on(20, function()
            Q.check(S.dots > 0 and S.idle == 0, "292 " .. who .. ": the grip shows in the lower left corner once the pointer rests there (look at zqa_ow_grip_" .. k[1]
                .. ": its ridges run the other way, the mirror of the grip at the lower right, same size, no gap and no dot outside its box)", S.dots .. " lines drawn, " .. S.idle .. " before the pointer came")
        end)
        shot("grip_" .. k[1])
        on(3, function()
            local w = win()
            S.was292 = { x = w:getX(), w = w:getWidth(), h = w:getHeight() }
            local mx = tonumber(w.maximumWidth) or 0
            local room = math.min(mx > 0 and mx - w:getWidth() or 4000, w:getX())
            S.grow = (room >= 120) and 120 or -math.min(120, w:getWidth() - (w.minimumWidth or 0))
            if not H.need(math.abs(S.grow) >= 30, "the window can be made wider or narrower", "at " .. w:getWidth() .. ", least " .. tostring(w.minimumWidth) .. ", most " .. tostring(w.maximumWidth)) then return end
            H.down("L")
        end)
        dragTo("the corner", function() return S.mx - S.grow, S.my + 60 end)
        on(10, function()
            local w, b = win(), S.was292
            local dw, dh = w:getWidth() - b.w, w:getHeight() - b.h
            Q.check(math.abs(dw - S.grow) <= 12 and math.abs(dh - 60) <= 12 and math.abs(w:getX() + w:getWidth() - b.x - b.w) <= 1,
                "292 " .. who .. ": dragged by that grip the corner follows the pointer and the right edge stays",
                "wider by " .. dw .. " (pointer " .. S.grow .. "), taller by " .. dh .. " (pointer 60), right edge moved " .. (w:getX() + w:getWidth() - b.x - b.w))
        end)
        on(3, function() H.letGo() end)
        on(20, function() if win()._resizing then Q.check(false, "292 " .. who .. ": let go, the drag is over") end end)
    end
    step(5, function()
        if S.dotsWas then ZeD.Atoms.stairDots = S.dotsWas; S.dotsWas = nil end
        H.letGo()
        if S.snap then ZEDQA_LAYOUT_BACK(S.snap, nil) end
        RT.pairShut()
    end)

    -- ================================================================= 313: the new right-click icons outside multiplayer
    function H.pxOf(key) return ZeD.ContextPxIcons[ZeD.ContextIcons[key]] end
    -- a menu row's icon against the one punch 313 gave it
    function H.icon(what, yes, want, pic)
        local d, up = H.findDef(yes)
        Q.check(d ~= nil and d.pxIcon == want and want ~= nil, "313 " .. what .. (pic and (" (look at " .. pic .. ")") or ""),
            d and (tostring(d.name) .. ": icon " .. tostring(d.pxIcon) .. ", wanted " .. tostring(want) .. (up and (", under " .. tostring(up.name)) or "")) or ("no such row: " .. H.names()))
        return d, up
    end
    function H.isBedRow(d)
        for _, ch in ipairs(d.children or {}) do
            local o = ch.vanillaRef
            for _, c in ipairs({ o and o.target or false, o and o.param1 or false, o and o.param2 or false, o and o.param3 or false }) do
                if c == (S.bed or S.piece) then return true end
            end
        end
        return false
    end
    part("313 a bed", function()
        local sq = H.freeSq(true)
        for _, n in ipairs({ "furniture_bedding_01_0", "furniture_bedding_01_8" }) do if not S.bed and sq then S.bed = H.tile(sq, n) end end
        if not H.need(S.bed ~= nil and S.bed:getProperties():get("BedType") ~= nil, "a bed two squares off") then return end
        H.style(2)
    end)
    on(20, function() end)
    moveTo("the bed", function() return H.screenOf(S.bed:getSquare()) end)
    click("R")
    Q.waitFor(5, 200, function() return S.dead or not S.ok or H.isUp() end, function(ok)
        if S.dead or not S.ok then return end
        S.bedBy = "the real right button on it"
        if H.isUp() and H.findDef(H.isBedRow) then return end
        H.closeMenu()
        S.bedBy = "the menu asked for as the game's click handler does (by its own call)"
        H.worldMenu(S.bed, { S.bed })
    end)
    onWait(5, 200, H.isUp, function(ok) H.need(ok, "the bed's menu is up") end)
    on(20, function() H.icon("a bed's row has the bed icon, not a cut piece of the bed's picture; " .. S.bedBy, H.isBedRow, ZeD.PxIcon.has("bed") and "bed" or nil, "zqa_ow_bed") end)
    shot("bed")
    -- (punch 353, B10: a row named after a piece of furniture took the icon of its name's first word: "Single" the gun, "Blue" and "White" the
    -- paint. Three pieces whose names begin with a color, each asked for alone; the row is the one whose own rows act on that piece)
    S.PIECES = {
        { "lamp", "a blue lamp", "lighting_indoor_01_12", function(sq, spr) return IsoLightSwitch.new(getCell(), sq, spr, sq:getRoomID()) end, "the lamp" },
        { "armchair", "a blue armchair", "furniture_seating_indoor_03_24", nil, "the armchair, and no bed: one can rest and sleep in it, and a chair stays a chair" },
        { "dryer", "a white clothing dryer", "appliances_laundry_01_12", function(sq, spr)
            local o = IsoClothingDryer.new(getCell(), sq, spr)
            o:createContainersFromSpriteProperties()
            return o
        end, "the dryer, not the paint of its name's first word" },
    }
    for _, t in ipairs(S.PIECES) do
        part("353 " .. t[1], function()
            H.tilesAway()
            S.bed, S.piece = nil, nil
            local sq, spr = H.freeSq(), getSprite(t[3])
            if not H.need(sq ~= nil and spr ~= nil, "a free square and the picture of " .. t[2]) then return end
            S.piece = t[4] and H.special(sq, t[4](sq, spr)) or H.tile(sq, t[3])
            H.need(S.piece ~= nil and S.piece:getObjectIndex() >= 0, t[2] .. " stands beside him")
        end)
        on(20, function() H.style(2); H.worldMenu(S.piece, { S.piece }) end)
        onWait(5, 200, H.isUp, function(ok) H.need(ok, "the menu of " .. t[2] .. " is up (by its own call)") end)
        on(20, function()
            local d = H.findDef(H.isBedRow)
            if not H.need(d ~= nil, "a row of its own with a list", H.names()) then return end
            local paint = H.pxOf("ContextMenu_Blue")
            local good = d.pxIcon == nil and d.iconTexture ~= nil   -- (the dryer's row has no picture from the game: ZeD cuts one from the dryer, C4)
            Q.check(good and paint ~= nil, "353 B10 " .. t[2] .. "'s row shows " .. t[5] .. " (look at zqa_ow_row_" .. t[1] .. ")",
                tostring(d.name) .. ": " .. (d.pxIcon and ("ZeD's icon " .. d.pxIcon) or ("the picture " .. H.texName(d))) .. ", bed type " .. tostring(S.piece:getProperties() and S.piece:getProperties():get("BedType"))
                .. ", the paint is " .. tostring(paint))
        end)
        shot("row_" .. t[1])
    end
    part("313 a locked door", function()
        H.tilesAway()
        S.bed, S.piece = nil, nil
        S.crow = H.make(S.p:getInventory(), "Base.Crowbar")
        S.p:setPrimaryHandItem(S.crow)
        local sq, spr = H.freeSq(), getSprite("fixtures_doors_01_1")
        if not H.need(sq ~= nil and spr ~= nil and S.crow ~= nil, "a free square, a door and a crowbar") then return end
        S.door = H.special(sq, IsoDoor.new(getCell(), sq, spr, true))
        S.door:setLocked(true)
        S.door:setLockedByKey(true)
    end)
    on(20, function() H.worldMenu(S.door, { S.door }) end)
    onWait(5, 200, H.isUp, function(ok) H.need(ok, "the door's menu is up (by its own call)") end)
    on(20, function()
        H.icon("a door's own row has the door icon", function(d) return d.name == getText("ContextMenu_Door_option") end, H.pxOf("ContextMenu_Door_option"))
        local d, up = H.icon("Force, a crowbar in hand by a locked door, has ZeD's crowbar and not the game's picture", function(e) return e.name == getText("ContextMenu_Force") end,
            H.pxOf("ContextMenu_Force"), "zqa_ow_force")
        S.under = up
        H.need(d ~= nil, "a Force row to look at")
    end)
    moveTo("the row Force stands under", function() if not S.under then return H.listSpot(H.findDef(function(d) return d.name == getText("ContextMenu_Force") end)) end; return H.listSpot(S.under) end)
    on(40, function() end)
    shot("force")
    part("313 a window with a curtain", function()
        H.tilesAway()
        local sq, spr = H.freeSq(), getSprite("fixtures_windows_01_1")
        if not H.need(sq ~= nil and spr ~= nil, "a free square and a window") then return end
        S.window = H.special(sq, IsoWindow.new(getCell(), sq, spr, true))
        if getSprite("fixtures_windows_curtains_01_16") then S.curtain = H.special(sq, IsoCurtain.new(getCell(), sq, "fixtures_windows_curtains_01_16", true)) end
    end)
    on(20, function() H.worldMenu(S.window, S.curtain and { S.window, S.curtain } or { S.window }) end)
    onWait(5, 200, H.isUp, function(ok) H.need(ok, "the window's menu is up (by its own call)") end)
    on(20, function()
        H.icon("a window's own row has the window icon", function(d) return d.name == getText("ContextMenu_Window") end, H.pxOf("ContextMenu_Window"), "zqa_ow_window")
        local d = H.findDef(function(e) return e.name == getText("ContextMenu_Curtain") end)
        if d then Q.check(d.pxIcon == H.pxOf("ContextMenu_Curtain"), "313 a curtain's own row has the curtain icon", tostring(d.pxIcon))
        else Q.say("no Curtain row in this menu (the sheet below has it): " .. H.names()) end
    end)
    shot("window")
    -- the rest: the rows that need a trap, a sick plant, a car's lights and so on, by their words on a menu of the game's own kind
    S.ROWS = {
        { "Force_cannotBeForced", "Force_isBarricaded", "Climb_Ladder", "Climb_Down_Ladder", "PlumbItem", "TrapTake", "TrapPlace", "TrapControllerLinkTo", "Write_Note", "Unjam",
          "Create_From_Ingredient", "RefillContainer", "GetCompostItem", "AddCompostItem", "Full", "GetBones", "Animal_CheckZone", "Feed", "TieHair", "TrimBeard_For", "Curtain" },
        { "Farming_Mildew", "Farming_Pest_Flies", "Farming_Slugs", "Farming_Aphids", "IGUI_DeviceOptions", "IGUI_media_readLabel", "IGUI_char_HairStyle", "IGUI_char_BeardStyle",
          "IGUI_InflateTire", "IGUI_HeadlightFocusingUp", "IGUI_HeadlightFocusingDown", "UI_ZeD_Map_ChangeColor", "UI_ZeD_Map_CellGrid", "UI_ZeD_Map_TileGrid", "UI_ZeD_Map_ShowAll",
          "IGUI_Map_Sharing", "UI_ZeD_Espresso_Make", "=Feed", "=Kill" },
    }
    for i = 1, 2 do
        part("313 the other icons, sheet " .. i, function()
            H.tilesAway()
            H.style(2)
            S.want, S.none = {}, {}
            local x, y = math.floor(getCore():getScreenWidth() * 0.4), math.floor(getCore():getScreenHeight() * 0.15)
            local ctx = ISContextMenu.get(S.pn, x, y)
            for _, k in ipairs(S.ROWS[i]) do
                local key = string.sub(k, 1, 1) == "=" and string.sub(k, 2) or ((string.find(k, "^Farming_") or string.find(k, "^IGUI_") or string.find(k, "^UI_")) and k or ("ContextMenu_" .. k))
                local words = nil
                if string.sub(k, 1, 1) == "=" then words = key
                elseif getTextOrNull(key) then words = (string.sub(key, 1, 6) == "UI_ZeD") and ZeD.tr(key) or getText(key, "Test", "5") end
                if words and ZeD.ContextIcons[key] then
                    ctx:addOption(words, nil, function() end)
                    S.want[#S.want + 1] = { words = words, px = H.pxOf(key), key = key }
                else S.none[#S.none + 1] = key end
            end
            ctx:setVisible(true)
        end)
        onWait(5, 200, H.isUp, function(ok) H.need(ok, "the made-up menu is up in ZeD's list") end)
        on(20, function()
            local bad = {}
            for _, w in ipairs(S.want) do
                local d = H.findDef(function(e) return e.name == w.words end)
                if not (d and w.px and d.pxIcon == w.px) then bad[#bad + 1] = w.words .. " (" .. w.key .. "): " .. tostring(d and d.pxIcon) .. ", wanted " .. tostring(w.px) end
            end
            Q.check(#bad == 0 and #S.want >= 15, "313 the other new rows, sheet " .. i .. ", by their words: each has its icon (look at zqa_ow_icons_" .. i
                .. ": a drawing that says what the row does, no letters, none of the game's small pictures)",
                #S.want .. " rows" .. (#bad > 0 and ("; wrong: " .. table.concat(bad, "; ")) or "") .. (#S.none > 0 and ("; not in this build: " .. table.concat(S.none, ", ")) or ""))
        end)
        shot("icons_" .. i)
    end
end

-- ===================================================================== the put-back
Q.mark()
Q.step(5, function() H.letGo(); H.closeMenu(); H.post("FREE") end)
Q.step(10, function()
    if S.dotsWas then ZeD.Atoms.stairDots = S.dotsWas; S.dotsWas = nil end
    if S.mark then S.mark.el.drawTextRight = nil; S.mark = nil end
    for _, d in ipairs(S.spied or {}) do d.drawGhost, d._owSpied = nil, nil end
    if S.styleWas then ZeD.Settings.contextStyleOption:setValue(S.styleWas) end
    if S.placeWas then ZeD.Settings.moodlePlaceOption:setValue(S.placeWas) end
    if S.statWas then H.feel(true) end
end)
Q.step(5, function()
    if not RT.isOpen() then RT.pairOpen() end
    if RT.ww() and RT.ww()._activeTab == "furniture" then RT.worldTab("loot") end
end)
Q.step(20, function()
    for _, w in ipairs({ RT.cw() or false, RT.ww() or false }) do
        local c = w and w._mainContent
        if c and c._drag and (c._drag:isActive() or c._drag:isPending()) then c._drag:cancel(); c:setCapture(false) end
        if w then H.clear(w) end
    end
end)
Q.step(2, function()
    for _, it in ipairs(S.made) do H.take(it) end
    if S.hands then S.p:setPrimaryHandItem(S.hands[1]); S.p:setSecondaryHandItem(S.hands[2]) end
end)
Q.step(2, function() H.tilesAway() end)
Q.step(2, function()
    local md = S.p:getModData()
    for k, v in pairs(S.grid) do
        if md.ZeD_GridViews then if v == NIL then md.ZeD_GridViews[k] = nil else md.ZeD_GridViews[k] = v end end
    end
    if S.snap then ZEDQA_LAYOUT_BACK(S.snap, "ow_items") end
    if RT.ww() then RT.ww()._containerTimer = 30 end
end)
Q.step(5, function()
    if S.tabC then RT.charTab(S.tabC) end
    if S.tabW then RT.worldTab(S.tabW) end
    if S.pairWas == false then RT.pairShut() end
end)
Q.start()
