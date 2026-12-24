-- ZeDUI/tools/qa/ow_more.lua  (Dec 24 2026, QA; tag ow_more): in the game, single player, on foot: what ow_items.lua and ow_pad.lua leave out of
-- punch 353. zedqa_prelude.lua, rt_kit.lua and fx_pad.lua first (ow_more.txt). grep "ZEDQA ow_more".
--   C3    the right-click rows named after a piece: a couch, a park bench and a plain wooden chair show themselves and not a bed; a small tent,
--         a big tent, a sleeping bag on the ground and a double bed show the bed
--   C4    a combo washer and dryer, set as a washer and as a dryer: its row shows the machine
--   B5    a pop-out open with the controller on it and the game paused: the D-pad, A, B, and where the controller is after it. The oven's,
--         then the full watch opened with A from the belt's own watch (the list over the belt and the watch's Start are ow_pad's)
--   C10   a name box open in a paused game: A on its field, then the controller's keyboard with the D-pad, A, X and B
-- What fails on 1.1.9 and 1.2.5, read in both codes (and for the rows run in plain Lua on the real ContextMenuRegistry.lua of all four):
--   C3    the couch, the bench and the chair: the row draws ZeD's bed (opensBed: anything with a bed type). The big tent and the sleeping bag draw
--         the paint of "Green", the double bed the bucket of "Double". The small tent is right there too: its check passes on every version.
--   C4    both draw the paint of "Blue".
--   B5    A and B do nothing on either pop-out (only the two windows had the controller in a pause: ZeD_PausedLook.lua padHold), so A, B and
--         where the controller is after it fail for each, three and three; so does the last one, B on the name box.
--   C10   A on the field does nothing in the pause (B5); opened before the pause the keyboard takes no button either, so the script opens it
--         that way then, and A, X and B on its keys fail one by one.
-- The D-pad worked there on 1.1.9 and 1.2.5 too: the game asks for a pause at the buttons alone (ISUI/Gamepad/JoyPadSetup.lua, onPressButton, and
--   not onPressUp and the other three). The three D-pad checks, the two pop-outs' and the keyboard's, pass on every version: they keep it so.
-- One check fails on every version, the frozen pair too, and is not punch 353's: with the game running, B shuts the oven's pop-out and the
--   controller stays with the pop-out that is gone. TwoWayFull.lua close() asks Focus.claimFocus for the World window, and that does nothing
--   while the window still counts as the one with the controller (FocusManager.lua: s.win == w). The same for every face that file pops out of
--   the World window (a radio's from the Radio tab too). The next round starts from the window all the same (Focus.reclaimEngineFocus).
-- The mends, stable / 1.2: 32a014333 / 05e97699a (B10: a row named after a thing, the beds of C3), 7349c5254 / 0e37ebac6 (C3, C4),
-- 4dd4de766 / ac8da76ab (B5), 825763b72 / 8a8fcad65 (C10). Every check but that one must pass from 83b32dc82 / d1001dd45 on.
-- How the controller parts are judged: the same presses twice, first with the game running and then paused; the first round is the measure.
-- Where the pieces come from: media/tile_definitions/newtiledefinitions.tiles.txt (sprite, CustomName, GroupName, BedType, SpriteGridPos);
-- the names in the menu are media/lua/shared/Translate/EN/Moveables.json's for GroupName_CustomName:
--   couch         furniture_seating_indoor_03_130 and 131   "Victorian C5" Couch, averageBed       "Fancy Brown Leather Couch"
--   park bench    furniture_seating_outdoor_01_0 and 1      "Park" Bench, badBed                   "Outdoor Bench"
--   wooden chair  furniture_seating_indoor_02_0             "Dark Wooden" Chair, badChair from shared/Util/CustomTileProps.lua   "Mahogany Chair"
--   small tent    camping_01_2 and 3                        "Small" Tent, badBed; the tent of server/Camping/camping_tent.lua    "Small Tent"
--   big tent      camping_04_96 to 103                      "Green" Tent, only its mouth, 100, has a bed type                    "Green Tent"
--   sleeping bag  camping_02_16 and 17                      "Green" Sleeping Bag, badBed, laid out on the ground                 "Green Sleeping Bag"
--   double bed    furniture_bedding_01_4 to 7               "Large Fancy" Bed, goodBed             "Double Bed with Black Frame"
--   combo         appliances_laundry_01_0                   "Blue" Combo Washer Dryer, IsoCombinationWasherDryer                 "Blue Combo Washer/Dryer"
-- (couch, bench and chair have names with no color in front, so the old fault there is the bed and nothing else.) To the game a tent's and a
-- sleeping bag's row is a bed's row: the game's one doBedMenu makes it (Rest and Sleep under the piece's
-- name), and ZeD goes by the CustomName: Bed, Sleeping Bag, Tent, Shelter.
-- The combo's row needs no water and no power: without them only "Turn on" is grayed. The mode is set by the machine's own call.
-- What stands in: the right button is a real one when key_post.ps1 runs beside the game; without it, or when another thing of the square
-- took the click, the menu is asked for as the game's click handler asks, and the check says "(by its own call)". The controller is
-- fx_pad.lua's stand-in with ow_pad's two more answers. A generator beside the oven gives it power: without power its face has no control.
-- Read: what the list's row draws (the drawing calls themselves), the mark of the pop-out, the watch and the keyboard, the field's text.
-- Pictures (_deck at the end under 1000 lines): zqa_ow_more_couch, _bench, _chair, _tent, _bigtent, _sleepbag, _doublebed, _combo_washer,
-- _combo_dryer, _oven, _watch, _keyboard.
-- It puts back: the pieces, the menu's look, the pointer, the watch he wore and its settings, his hands, the speed, the windows' places.
if not (RT and QAPAD) then error("ow_more: rt_kit.lua and fx_pad.lua first") end
local Q = RT.make("ow_more")
Q.maxMs = 420000
Q.maySkip = {}
local F, D = RT.focus(), ZeD.Input.Detector
local S = { p = RT.p, pn = RT.pn, undo = {}, tiles = {}, held = {}, mx = 0, my = 0, dead = false, mouse = false,
    size = getCore():getScreenHeight() >= 1000 and "" or "_deck" }
local P, H = { ok = true }, {}

-- ===================================================================== steps: a part whose set-up failed is passed over (ow_pad's)
function H.later(name, fn) S.undo[#S.undo + 1] = { name = name, fn = fn } end
function H.back(name)
    for i = #S.undo, 1, -1 do
        local u = S.undo[i]
        if u.name == name then
            table.remove(S.undo, i)
            local ok, err = pcall(u.fn)
            if not ok then Q.check(false, "put back: " .. name, err) end
            return
        end
    end
end
function H.backAll() while #S.undo > 0 do H.back(S.undo[#S.undo].name) end end
local function part(fn)
    Q.step(2, function() QAPAD.up(); H.backAll(); P = { ok = not S.dead } end)
    fn()
end
local function run(fn, arg)
    local t = P
    t.ok, t.off = false, false
    fn(arg)
    t.ok = not t.off
end
local function step(n, fn) Q.step(n, function() if P.ok then run(fn) end end) end
local function waitFor(n, max, cond, fn)
    Q.waitFor(n, max, function() return not P.ok or cond() end, function(ok) if P.ok then run(fn, ok) end end)
end
local function need(ok, what, detail)
    if ok then return true end
    Q.check(false, "set-up: " .. what, detail)
    P.off = true
    return false
end
local function nothing() end
local function shot(n) step(20, function() getCore():TakeFullScreenshot("zqa_ow_more_" .. n .. S.size .. ".png") end); step(30, nothing) end
function H.pic(n) return " (look at zqa_ow_more_" .. n .. S.size .. ")" end
local function tap(name) QAPAD.tap(step, name) end
local function dir(d) QAPAD.tapDir(step, d) end
-- a press made only when cond() says so (always let go again)
local function tapIf(cond, name)
    step(2, function() if cond() then QAPAD.down(name) end end)
    step(5, function() QAPAD.up() end)
    step(8, nothing)
end

-- ===================================================================== the posted pointer (key_post.ps1) and the pieces of furniture (ow_items')
function H.post(s) print("ZEDQA MOUSE " .. s) end
function H.move(x, y)
    S.mx, S.my = math.floor(x), math.floor(y)
    H.post("MOVE " .. S.mx .. " " .. S.my)
end
function H.down(b) S.held[b] = true; H.post("DOWN " .. b .. " " .. S.mx .. " " .. S.my) end
function H.up(b) S.held[b] = nil; H.post("UP " .. b .. " " .. S.mx .. " " .. S.my) end
-- a place over neither window, where the pointer opens nothing
function H.quiet()
    local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
    for _, at in ipairs({ { sw * 0.3, sh * 0.72 }, { sw * 0.5, sh * 0.78 }, { sw * 0.12, sh * 0.6 } }) do
        local free = true
        for _, w in ipairs({ RT.cw() or false, RT.ww() or false }) do
            local r = w and RT.rectOf(w)
            if r and at[1] >= r.x - 4 and at[1] < r.x + r.w + 4 and at[2] >= r.y - 4 and at[2] < r.y + r.h + 4 then free = false end
        end
        if free then return at[1], at[2] end
    end
    return 8, sh * 0.5
end
function H.there() return math.abs(getMouseX() - S.mx) <= 2 and math.abs(getMouseY() - S.my) <= 2 end
function H.screenOf(sq)
    return math.floor(isoToScreenX(S.pn, sq:getX() + 0.5, sq:getY() + 0.5, sq:getZ())), math.floor(isoToScreenY(S.pn, sq:getX() + 0.5, sq:getY() + 0.5, sq:getZ()))
end
function H.sqAt(x, y) return getCell():getGridSquare(math.floor(S.p:getX()) + x, math.floor(S.p:getY()) + y, math.floor(S.p:getZ())) end
function H.isOpenSq(sq)
    return sq ~= nil and sq:getFloor() ~= nil and sq ~= S.p:getSquare() and sq:isFree(false) and not sq:HasTree() and not sq:getVehicleContainer()
        and sq:getSpecialObjects():size() == 0 and sq:getWorldObjects():size() == 0
end
-- the squares for a piece of several tiles, the one that is clicked two to four squares off him: { square, square, ... } or nil
S.OFF = {}
for r = 2, 4 do
    for _, d in ipairs({ { r, 0 }, { 0, r }, { -r, 0 }, { 0, -r }, { r, 1 }, { 1, r }, { -r, 1 }, { 1, -r }, { r, -1 }, { -1, r }, { -r, -1 }, { -1, -r }, { r, r }, { -r, r }, { r, -r }, { -r, -r } }) do
        S.OFF[#S.OFF + 1] = d
    end
end
function H.spots(cells)
    local main = cells[1]
    for _, c in ipairs(cells) do if c.main then main = c end end
    for _, d in ipairs(S.OFF) do
        local out, all = {}, true
        for i, c in ipairs(cells) do
            local sq = H.sqAt(d[1] + c[2] - main[2], d[2] + c[3] - main[3])
            if not H.isOpenSq(sq) or (c == main and not sq:isCanSee(S.pn)) then all = false; break end
            out[i] = sq
        end
        if all then return out, main end
    end
    return nil
end
function H.keep(sq, o) S.tiles[#S.tiles + 1] = { o = o, sq = sq }; return o end
function H.tile(sq, name)
    local o = IsoObject.new(getCell(), sq, name)
    o:createContainersFromSpriteProperties()
    sq:AddTileObject(o)
    return H.keep(sq, o)
end
function H.special(sq, o)
    o:createContainersFromSpriteProperties()
    sq:AddSpecialObject(o)
    if o:getObjectIndex() < 0 then sq:AddTileObject(o) end
    return H.keep(sq, o)
end
function H.tilesAway()
    for _, t in ipairs(S.tiles) do
        for i = 0, t.o:getContainerCount() - 1 do t.o:getContainerByIndex(i):removeAllItems() end
        if t.o:getObjectIndex() >= 0 then
            t.sq:transmitRemoveItemFromSquare(t.o)
            if t.o:getObjectIndex() >= 0 then t.sq:RemoveTileObject(t.o) end
        end
    end
    S.tiles, S.piece = {}, nil
end
function H.prop(o, k) local pr = o and o:getProperties(); return pr and pr:get(k) end

-- ===================================================================== the right-click menu in ZeD's list
function H.menu() local v = getPlayerContextMenu(S.pn); return v and v._zedMenu or nil end
function H.isUp() local m = H.menu(); return m ~= nil and m._ctx ~= nil and m._ctx.open == true and m._levels ~= nil end
function H.closeMenu() local m = H.menu(); if m and m._ctx and m._ctx.open then m:close() end end
function H.rows() local m = H.menu(); return m and m._levels and m._levels[1] and m._levels[1].rows or {} end
function H.names()
    local t = {}
    for _, r in ipairs(H.rows()) do if r.def then t[#t + 1] = tostring(r.def.name) .. (r.def.children and " >" or "") end end
    return #t > 0 and table.concat(t, ", ") or "no rows"
end
-- which piece of the test's a row stands for: a row of its own list acts on it
function H.actsOn(d)
    for _, ch in ipairs(d.children or {}) do
        local o = ch.vanillaRef
        for _, c in ipairs({ o and o.target or false, o and o.param1 or false, o and o.param2 or false, o and o.param3 or false }) do
            for _, t in ipairs(S.tiles) do if c == t.o then return t.o end end
        end
    end
    return nil
end
-- the piece's own row: the row, its number in the list, the piece. The one with the game's name for the piece, so no other list that acts on
-- it too is taken for it
function H.itsRow()
    for i, r in ipairs(H.rows()) do
        local o = r.def and H.actsOn(r.def)
        if o and r.def.name == o:getTileName() then return r.def, i, o end
    end
    return nil
end
function H.zone(id)
    for _, z in ipairs((H.menu() or {})._hitZones or {}) do if z.id == id then return z end end
    return nil
end
-- the pictures the list draws, caught at the drawing itself: each with its place in the list and what it is
function H.spy(on)
    local A = ZeD.Atoms
    if on and not S.spied then
        local was = { drawPxIcon = A.drawPxIcon, drawIcon = A.drawIcon, drawIconTrim = A.drawIconTrim }
        S.spied, S.drawn = was, {}
        local function note(panel, x, y, px, tex)
            if panel == H.menu() then S.drawn[#S.drawn + 1] = { x = x, y = y, px = px, tex = tex and tostring(tex:getName()) or nil } end
        end
        A.drawPxIcon = function(panel, id, x, y, ...) note(panel, x, y, id, nil); return was.drawPxIcon(panel, id, x, y, ...) end
        A.drawIcon = function(panel, tex, x, y, ...) note(panel, x, y, nil, tex); return was.drawIcon(panel, tex, x, y, ...) end
        A.drawIconTrim = function(panel, tex, x, y, ...) note(panel, x, y, nil, tex); return was.drawIconTrim(panel, tex, x, y, ...) end
        H.later("spy", function() H.spy(false) end)
    elseif not on and S.spied then
        for k, fn in pairs(S.spied) do A[k] = fn end
        S.spied = nil
    end
end
-- the last picture drawn on row i of the first list
function H.drawnOn(i)
    local z = H.zone("row:1:" .. i)
    if not z then return nil end
    for n = #(S.drawn or {}), 1, -1 do
        local d = S.drawn[n]
        if d.y >= z.y and d.y < z.y + z.h and d.x >= z.x and d.x < z.x + z.w then return d end
    end
    return nil
end

-- ===================================================================== set-up
Q.step(5, function()
    S.pairWas = RT.isOpen()
    ZEDQA_HOME("ow_more")
    if getGameSpeed() ~= 1 then ZEDQA_SPEED(1) end
    RT.pairOpen()
    S.styleWas = ZeD.Settings.contextStyleOption:getValue()
    S.hand1, S.hand2 = S.p:getPrimaryHandItem(), S.p:getSecondaryHandItem()
    S.started = true
end)
Q.waitFor(40, 900, function()
    local cw, ww = RT.cw(), RT.ww()
    return cw ~= nil and ww ~= nil and RT.isOpen() and cw._mainContent ~= nil and ww._mainContent ~= nil
end, function(ok)
    S.dead = not Q.check(ok and S.started and ZeD.PxIcon.has("bed"), "set-up: both windows are open and ZeD has its picture of a bed", "windows " .. tostring(ok))
    if S.dead then return end
    if ZEDQA_LAYOUT_DEFAULT then ZEDQA_LAYOUT_DEFAULT("ow_more") end
    S.snap = ZEDQA_LAYOUT_SNAP and ZEDQA_LAYOUT_SNAP() or nil
    S.tabC, S.tabW = RT.cw()._activeTab, RT.ww()._activeTab
    RT.charTab("loot")
    RT.worldTab("loot")
    H.move(H.quiet())
end)
Q.waitFor(5, 500, function() return S.dead or H.there() end, function(ok)
    if S.dead then return end
    S.mouse = ok
    Q.say(ok and "the pointer is a posted one: the pieces get a real right button" or "no key_post.ps1 beside the game: every menu is asked for by its own call")
end)

-- ===================================================================== C3 and C4: the rows named after a piece
-- { picture, what it is, bed: its row shows the bed, else the piece itself, the cells { sprite, x, y } }
S.PIECES = {
    { "couch", "a couch", false, { { "furniture_seating_indoor_03_130", 0, 0 }, { "furniture_seating_indoor_03_131", 1, 0 } } },
    { "bench", "a park bench", false, { { "furniture_seating_outdoor_01_0", 0, 0 }, { "furniture_seating_outdoor_01_1", 1, 0 } } },
    { "chair", "a plain wooden chair", false, { { "furniture_seating_indoor_02_0", 0, 0 } } },
    { "tent", "a small tent", true, { { "camping_01_2", 0, 0 }, { "camping_01_3", 1, 0 } } },
    { "bigtent", "a big green tent", true, { { "camping_04_99", 0, 0 }, { "camping_04_103", 1, 0 }, { "camping_04_98", 0, 1 }, { "camping_04_102", 1, 1 }, { "camping_04_97", 0, 2 },
        { "camping_04_101", 1, 2 }, { "camping_04_96", 0, 3 }, { "camping_04_100", 1, 3, main = true } } },
    { "sleepbag", "a sleeping bag laid out on the ground", true, { { "camping_02_16", 0, 0 }, { "camping_02_17", 1, 0 } } },
    { "doublebed", "a double bed", true, { { "furniture_bedding_01_5", 0, 0 }, { "furniture_bedding_01_7", 1, 0 }, { "furniture_bedding_01_4", 0, 1 }, { "furniture_bedding_01_6", 1, 1 } } },
}
-- the menu of the piece that stands there, its own row, and what the row draws. id: the check's, what: the piece, bed: the bed is right,
-- else the piece's own picture
function H.rowPart(id, pic, what, bed)
    local whose = id .. " " .. what
    step(2, function()
        H.later("menu", function() if S.held.R then H.up("R") end; H.closeMenu() end)
        ZeD.Settings.contextStyleOption:setValue(2)   -- (the list: a row with its picture and its name)
        if S.mouse then H.move(H.screenOf(S.piece:getSquare())) end
    end)
    waitFor(2, 200, function() return not S.mouse or H.there() end, function(ok) P.click = S.mouse and ok end)
    step(3, function() if P.click then H.down("R"); H.up("R") end end)
    waitFor(5, 150, function() return not P.click or (H.isUp() and H.itsRow() ~= nil) end, function(ok)
        P.asked = not (P.click and ok)
        P.by = P.asked and "by its own call" or "the real right button on it"
        if P.asked then H.closeMenu() end
    end)
    step(10, function()
        if not P.asked then return end
        local sx, sy = H.screenOf(S.piece:getSquare())
        ISContextManager.getInstance().createWorldMenu(S.pn, S.piece, { S.piece }, sx, sy)
    end)
    waitFor(5, 200, function() return H.isUp() and H.itsRow() ~= nil end, function(ok)
        if need(ok, whose .. ": its right-click menu has a row of its own with a list under it", P.by .. "; the game calls it " .. tostring(S.piece:getTileName()) .. "; " .. H.names()) then H.spy(true) end
    end)
    step(15, function()
        H.spy(false)
        local d, i, o = H.itsRow()
        if not need(d ~= nil, whose .. ": its menu is still up") then return end
        local got = H.drawnOn(i)
        if not need(got ~= nil, whose .. ": a picture is drawn on its row", tostring(d.name) .. ", ZeD has " .. tostring(d.pxIcon) .. " for it") then return end
        local good = got.px == "bed"
        if not bed then good = got.px == nil and got.tex ~= nil and string.find(got.tex, o:getSpriteName(), 1, true) ~= nil end
        Q.check(good, whose .. ": its row in the right-click menu shows " .. (bed and "the bed" or (id == "C4" and "the machine itself" or "the piece itself and not a bed")) .. H.pic(pic) .. " (" .. P.by .. ")",
            tostring(d.name) .. ": drawn " .. (got.px and ("ZeD's picture " .. got.px) or ("the picture " .. tostring(got.tex))) .. ", the piece " .. tostring(o:getSpriteName())
            .. ", bed type " .. tostring(H.prop(o, "BedType")))
    end)
    shot(pic)
end
for _, t in ipairs(S.PIECES) do
    part(function()
        step(8, function()
            H.later("tiles", H.tilesAway)
            local sqs, main = H.spots(t[4])
            local miss = {}
            for _, c in ipairs(t[4]) do if not getSprite(c[1]) then miss[#miss + 1] = c[1] end end
            if not need(sqs ~= nil and #miss == 0, "C3 " .. t[2] .. ": free squares near him and its pictures", #miss > 0 and ("no " .. table.concat(miss, ", ")) or "no room") then return end
            for i, c in ipairs(t[4]) do
                local o = H.tile(sqs[i], c[1])
                if c == main then S.piece = o end
            end
            need(S.piece:getObjectIndex() >= 0 and H.prop(S.piece, "BedType") ~= nil, "C3 " .. t[2] .. " stands there and can be slept in", "bed type " .. tostring(H.prop(S.piece, "BedType")))
        end)
        step(20, nothing)
        H.rowPart("C3", t[1], t[2], t[3])
    end)
end
for _, mode in ipairs({ "washer", "dryer" }) do
    part(function()
        step(8, function()
            H.later("tiles", H.tilesAway)
            local name = "appliances_laundry_01_0"
            local sqs, spr = H.spots({ { name, 0, 0 } }), getSprite(name)
            if not need(sqs ~= nil and spr ~= nil, "C4 a combo washer and dryer: a free square near him and its picture") then return end
            local o = H.special(sqs[1], IsoCombinationWasherDryer.new(getCell(), sqs[1], spr))
            if mode == "washer" then o:setModeWasher() else o:setModeDryer() end
            S.piece = o
            need(o:getObjectIndex() >= 0 and o:getContainer() ~= nil and o:isModeWasher() == (mode == "washer"), "C4 a combo washer and dryer stands there, set as a " .. mode,
                "a place for the clothes " .. tostring(o:getContainer() ~= nil) .. ", a washer " .. tostring(o:isModeWasher()))
        end)
        step(20, nothing)
        H.rowPart("C4", "combo_" .. mode, "a combo washer and dryer set as a " .. mode, false)
    end)
end
part(function()   -- (the last piece goes, the pointer is the player's again)
    step(5, function()
        H.post("FREE")
        S.mouse = false
        ZeD.Settings.contextStyleOption:setValue(S.styleWas)
    end)
end)

-- ===================================================================== the controller, on and off (ow_pad's)
function H.padOn()
    if not QAPAD.on() then return false end
    local g = { count = getControllerCount, there = isControllerConnected, button = JoypadButton, mouse = wasMouseActiveMoreRecentlyThanJoypad,
        paused = QAPAD.jd.activeWhilePaused, fresh = ZEDQA_FRESH_STOPS }
    S.g = g
    QAPAD.jd.activeWhilePaused = nil   -- (as it is for one who has just joined)
    ZEDQA_FRESH_STOPS = nil            -- (the controller's stops built as they are for a player)
    getControllerCount = function() return math.max(1, g.count() or 0) end
    isControllerConnected = function(i) if i == 0 then return true end; return g.there(i) end
    wasMouseActiveMoreRecentlyThanJoypad = function() return false end
    local names = { A = "A", B = "B", X = "X", Y = "Y", LeftBump = "LB", RightBump = "RB", Back = "Back", Start = "Start" }
    local dirs = { DPadUp = "up", DPadDown = "down", DPadLeft = "left", DPadRight = "right" }
    local t = {}
    for name, short in pairs(names) do
        local real = g.button[name]
        t[name] = { isDown = function(_, id) if id == 0 then return QAPAD.held[QAPAD.index[short] or -1] == true end; return real:isDown(id) end }
    end
    for name, d in pairs(dirs) do
        local real = g.button[name]
        t[name] = { isDown = function(_, id) if id == 0 then return QAPAD.dirs[d] == true end; return real:isDown(id) end }
    end
    JoypadButton = setmetatable(t, { __index = g.button })
    D.setLockedMode("gamepad")
    return true
end
function H.padOff()
    local g = S.g
    if not g then return end
    S.g = nil
    QAPAD.up()
    F.releaseFocus(S.pn)
    D.setLockedMode(nil)
    JoypadButton = g.button
    getControllerCount, isControllerConnected, wasMouseActiveMoreRecentlyThanJoypad = g.count, g.there, g.mouse
    ZEDQA_FRESH_STOPS = g.fresh
    QAPAD.jd.activeWhilePaused = g.paused
    QAPAD.off()
end

-- ===================================================================== where the controller is
function H.who(f)
    if f == nil then return "the game" end
    if f == RT.cw() then return "the Character window" end
    if f == RT.ww() then return "the World window" end
    if ZeD.Keyboard and f == ZeD.Keyboard.instance then return "the keyboard" end
    return tostring(f.Type or "something else") .. (f:isReallyVisible() and "" or " (shut, not on the screen)")
end
function H.where()
    local w = F.getFocusedWindow(S.pn)
    local e, z = w and F.getFocusedElement(w) or nil, w and F.getFocusedZone(w) or nil
    local id = "nothing"
    if e then id = (type(e.id) == "string" or type(e.id) == "number") and tostring(e.id) or (e.item and "a row" or "no name") end
    return "the controller is with " .. H.who(QAPAD.jd.focus) .. ", on " .. id .. " in " .. tostring(z and z.zone or nil)
end
function H.speed() local sc = UIManager.getSpeedControls(); return sc and sc:getCurrentGameSpeed() or -1 end
function H.pauseLater() H.later("pause", function() if H.speed() == 0 then ZEDQA_SPEED(1) end end) end
-- the first of these he carries none of, so it is a row of its own
function H.fresh(list)
    for _, ft in ipairs(list) do
        if S.p:getInventory():getCountTypeRecurse(ft) == 0 then
            local it = RT.give(ft)
            if it then return it end
        end
    end
    return nil
end
-- both windows open on Loot, pinned, the controller on the Character window
function H.pair(what)
    step(2, function() if getGameSpeed() == 0 then ZEDQA_SPEED(1) end; if not RT.isOpen() then RT.pairOpen() end end)
    waitFor(5, 300, function() return RT.cw() ~= nil and RT.ww() ~= nil and RT.ww()._mainContent ~= nil and RT.worldTab("loot") end, function(ok)
        if not need(ok, what .. ": both windows are open, the World window on Loot") then return end
        for _, w in ipairs({ RT.cw(), RT.ww() }) do w:setPinned(true); F.showWin(w) end
        if QAPAD.jd.focus ~= RT.cw() then F.releaseFocus(S.pn) end
        F.claimFocus(RT.cw())
    end)
    waitFor(5, 120, function() return QAPAD.jd.focus == RT.cw() end, function(ok) need(ok, what .. ": the Character window has the controller", H.where()) end)
end
function H.cardShut()
    local w = RT.cw()
    local c = w and w._mainContent
    if not (c and w._drawerItem) then return end
    c._selectedItems, c._lastClickedItem = {}, nil
    w._updateDrawer(c)
end

-- the D-pad walked from where it is to a place, a press at a time as a player would (ow_pad's): at() and to() give the spots
-- ({ id, x, y, w, h }), fn(there, the presses made)
S.OPP = { up = "down", down = "up", left = "right", right = "left" }
function H.walk(at, to, fn)
    local st = { n = 0, left = 0, tried = {}, path = {}, miss = 0 }
    waitFor(2, 1200, function()
        if st.left > 0 then
            st.left = st.left - 1
            if st.left == 8 then QAPAD.up() end
            return false
        end
        local a, b = at(), to()
        -- (the path says where each press came out, so a walk that fails can be read)
        if st.last and not st.last.said then st.last.said = true; st.path[#st.path] = st.path[#st.path] .. ">" .. (a and tostring(a.id) or "?") end
        -- (the last press left the spots this walk is about, off a card into the list beside it: back the way it came, and not there again)
        if not a and b and st.last and not st.last.back then
            st.last.back = true
            st.last.t[st.last.d] = 9
            st.path[#st.path + 1] = "(back)"
            QAPAD.dir(S.OPP[st.last.d])
            st.left = 12
            return false
        end
        if not (a and b) then
            st.miss = st.miss + 1
            st.why = (a and "" or "the controller is on none of these spots") .. (b and "" or "the spot is not there")
            return st.miss > 60
        end
        if a.id == b.id then st.there = true; return true end
        local dx, dy = (b.x + b.w / 2) - (a.x + a.w / 2), (b.y + b.h / 2) - (a.y + a.h / 2)
        local h, v = dx > 0 and "right" or "left", dy > 0 and "down" or "up"
        local want = math.abs(dx) > math.abs(dy) and { h, v, S.OPP[v], S.OPP[h] } or { v, h, S.OPP[h], S.OPP[v] }
        local t = st.tried[a.id] or {}
        st.tried[a.id] = t
        local d = nil
        for i, x in ipairs(want) do if not d and (t[x] or 0) < (i == 1 and 3 or 1) then d = x end end
        if st.n >= 18 or not d then return true end
        t[d] = (t[d] or 0) + 1
        st.n = st.n + 1
        st.path[#st.path + 1] = d
        st.last = { d = d, t = t }
        QAPAD.dir(d)
        st.left = 12
        return false
    end, function() fn(st.there == true, "pressed " .. (#st.path > 0 and table.concat(st.path, " ") or "nothing") .. (st.why and (", " .. st.why) or "")) end)
end

-- ===================================================================== the same presses with the game running and then paused
function H.said(list) return table.concat(list or {}, " > ") end
function H.kinds(list)
    local seen, n = {}, 0
    for _, x in ipairs(list) do if not seen[x] then seen[x] = true; n = n + 1 end end
    return n
end
-- the D-pad pressed the ways of the list, the mark read before the first and after each: R.path. now(): the mark, asked anew each time
function H.press(R, ways, now)
    step(2, function() R.path = { now() } end)
    for _, d in ipairs(ways) do
        dir(d)
        step(3, function() R.path[#R.path + 1] = now() end)
    end
end
-- the game paused as the pause key does it, with holder() still having the controller
function H.pause(what, holder)
    step(4, function() ZEDQA_SPEED(0) end)
    step(10, function() need(H.speed() == 0 and QAPAD.jd.focus == holder(), what .. ": the game is paused and the controller still there", "speed " .. H.speed() .. ", " .. H.where()) end)
end
-- one pop-out in both rounds. t: what (its name), pic, ways, open() (steps that open it with the controller), up() (it is on the screen),
-- holder() (the pop-out itself), mark() (the control its mark is on), held() (A has taken hold of that one: a knob, the watch's speed key; the
-- ways end on it), after() (where the controller is, in words), home() (it is back where it belongs), place (that place's name)
function H.popRounds(t)
    local R1, R2 = {}, {}
    local function hold(R)
        for i = 1, 2 do
            tap("A")
            step(3, function() R.hold = (R.hold and R.hold .. " > " or "") .. (t.held() and "held" or "free") end)
        end
    end
    local function shut(R)
        tap("B")
        waitFor(2, 90, function() return not t.up() end, function(ok) R.shut = ok end)
        step(15, function() R.after, R.home = t.after(), t.home() end)
    end
    t.open()
    H.press(R1, t.ways, t.mark)
    step(2, function() need(H.kinds(R1.path) >= 2, "B5 " .. t.what .. ": with the game running the D-pad takes its mark to other controls", H.said(R1.path)) end)
    hold(R1)
    step(2, function() need(R1.hold == "held > free", "B5 " .. t.what .. ": with the game running A takes hold of the control its mark is on, and A lets it go", t.mark() .. ": " .. R1.hold) end)
    shut(R1)
    step(2, function()
        if need(R1.shut, "B5 " .. t.what .. ": with the game running B shuts it", R1.after) then
            Q.check(R1.home, "B5 the game running, B shuts " .. t.what .. ": " .. t.place .. " has the controller again", R1.after)
        end
    end)

    t.open()
    H.pause("B5 " .. t.what, t.holder)
    H.press(R2, t.ways, t.mark)
    step(2, function()
        Q.check(H.speed() == 0 and H.said(R2.path) == H.said(R1.path), "B5 the game paused with " .. t.what .. " open: the D-pad takes its mark from control to control as with the game running" .. H.pic(t.pic),
            "paused " .. H.said(R2.path) .. "; running " .. H.said(R1.path) .. "; the game takes this controller's presses while paused: " .. tostring(QAPAD.jd.activeWhilePaused == true))
    end)
    shot(t.pic)
    hold(R2)
    step(2, function()
        Q.check(R2.hold == R1.hold and H.speed() == 0, "B5 the game paused with " .. t.what .. " open: A takes hold of the control its mark is on, and A lets it go",
            "speed " .. H.speed() .. ", " .. t.mark() .. ": paused " .. R2.hold .. "; running " .. R1.hold)
    end)
    shut(R2)
    step(2, function()
        Q.check(R2.shut and H.speed() == 0, "B5 the game still paused, B shuts " .. t.what, "speed " .. H.speed() .. ", " .. R2.after)
        Q.check(R2.shut and R2.after == R1.after, "B5 with " .. t.what .. " shut in the pause the controller is where it is with the game running", "shut " .. tostring(R2.shut) .. ", paused: " .. R2.after .. "; running: " .. R1.after)
        ZEDQA_SPEED(1)
    end)
end

part(function()
    step(2, function()
        if not need(H.padOn(), "the stand-in controller took the place of controller 0") then S.dead = true end
    end)
end)

-- ===================================================================== B5: the oven's pop-out
S.NEAR = { { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 }, { 1, 1 }, { -1, 1 }, { 1, -1 }, { -1, -1 } }
function H.near(taken)
    for _, o in ipairs(S.NEAR) do
        local sq = H.sqAt(o[1], o[2])
        if H.isOpenSq(sq) and sq ~= taken then return sq end
    end
    return nil
end
part(function()
    local function view() return ZeD.TwoWayFull.get(S.pn) end
    local function isUp() local v = view(); return v ~= nil and v:isReallyVisible() end
    -- (the mark is drawn on focusId's control while the pop-out has the controller)
    local function mark()
        local v = view()
        local h = isUp() and QAPAD.jd.focus == v and v.joyfocus ~= nil and v:focused() or nil
        return h and string.gsub(tostring(h.id), "^craft:a:", "") or "nothing"
    end
    local function held() local v = view(); return isUp() and v:knobGrabbed() end
    local function toButton()
        if QAPAD.jd.focus ~= RT.ww() then
            F.claimFocus(RT.ww())
            if QAPAD.jd.focus ~= RT.ww() then F.reclaimEngineFocus(S.pn) end   -- (a shut pop-out still has it: the head)
        end
        return QAPAD.jd.focus == RT.ww() and F.focusWhere(RT.ww(), "worldTabContent", function(e) return e.id == "craft:a:popout" end) ~= nil
    end
    H.pair("B5 the oven's pop-out")
    step(2, function()
        local spr, gsq = getSprite("appliances_cooking_01_0"), H.near(nil)
        local sq = H.near(gsq)
        if not need(spr and gsq and sq, "B5 the oven's pop-out: two free squares beside him and the oven's picture") then return end
        local g = IsoGenerator.new(instanceItem("Base.Generator"), getCell(), gsq)
        H.later("generator", function()
            g:setActivated(false); g:setConnected(false)
            gsq:transmitRemoveItemFromSquare(g)
            if g:getObjectIndex() >= 0 then gsq:RemoveTileObject(g) end
            g:remove()
        end)
        g:setFuel(60); g:setCondition(100); g:setConnected(true); g:setActivated(true)
        local o = IsoStove.new(getCell(), sq, spr)
        H.special(sq, o)
        P.oven = o
        H.later("oven", function()
            if isUp() then ZeD.TwoWayFull.close(S.pn) end
            ZeD.StationPopout.close(S.p)
            ZeD.Stations.unbind(S.p)
            H.tilesAway()
            RT.worldTab("loot")
        end)
        H.pauseLater()
    end)
    waitFor(10, 700, function() local c = P.oven:getContainer(); return c ~= nil and c:isPowered() end, function(ok)
        if need(ok, "B5 the oven's pop-out: the generator gives the oven power (its face has no control without)") then ZeD.Stations.open(S.p, P.oven) end
    end)
    waitFor(10, 600, function() return RT.ww()._activeTab == "craft" and toButton() end, function(ok)
        need(ok, "B5 the oven's pop-out: the oven is in the Craft tab, the controller on its pop-out button", H.where())
    end)
    H.popRounds({ what = "the oven's pop-out", pic = "oven", ways = { "right", "down", "left", "up", "right", "left" }, up = isUp, holder = view, mark = mark, held = held, after = H.where,
        home = function() return QAPAD.jd.focus == RT.ww() end, place = "the World window",
        open = function()
            waitFor(5, 300, toButton, function(ok) need(ok, "B5 the oven's pop-out: the controller is on its button in the Craft tab", H.where()) end)
            tap("A")
            waitFor(2, 200, function() return mark() ~= "nothing" end, function(ok) need(ok, "B5 the oven's pop-out: A opens it with the controller on one of its controls", H.where()) end)
        end })
end)

-- ===================================================================== B5: the full watch, from the belt's own watch
part(function()
    local W, B = ZeD.Watch, ZeD.Belt
    local function w() return W.getInstance() end
    local function hud() return B.getHUD(S.pn) end
    local function spot(b) return b and { id = b.kind .. tostring(b.n or b.i or b.which or ""), x = b.x, y = b.y, w = b.w, h = b.h } or nil end
    local function at() local h = hud(); return h ~= nil and QAPAD.jd.focus == h and spot(h:_gpBox()) or nil end
    local function theWatch() for _, b in ipairs((hud() or {})._boxes or {}) do if b.kind == "watch" then return spot(b) end end; return nil end
    local function isUp() local i = w(); return i ~= nil and (i._popped == true or i:padOn()) end
    local function mark() local i = w(); local h = i ~= nil and i:padOn() and i:_padHit() or nil; return h and tostring(h.id) or "nothing" end
    local function held() local i = w(); return i ~= nil and i:padOn() and i:padGrabbed() end
    local function after() local b = at(); return "the controller is with " .. H.who(QAPAD.jd.focus) .. ", the belt's mark on " .. (b and b.id or "nothing") end
    step(2, function()
        RT.pairShut()
        F.releaseFocus(S.pn)
        P.wore = {}
        local l = S.p:getWornItems()
        for i = 0, l:size() - 1 do
            local x = l:get(i)
            if instanceof(x:getItem(), "AlarmClockClothing") then P.wore[#P.wore + 1] = { it = x:getItem(), loc = x:getLocation() } end
        end
        local wore, look, place = P.wore, ZeD.Settings.lookStyleOption, ZeD.Settings.watchPlaceOption
        local lookWas, placeWas = look:getValue(), place:getValue()
        for _, x in ipairs(wore) do S.p:removeWornItem(x.it) end
        P.it = RT.give("Base.WristWatch_Left_ClassicBlack")
        local it = P.it
        H.later("watch", function()
            W.togglePop(false)
            F.releaseFocus(S.pn)
            if hud() then hud():_leavePad() end
            if it then S.p:removeWornItem(it) end
            for _, x in ipairs(wore) do S.p:setWornItem(x.loc, x.it) end
            if look:getValue() ~= lookWas then look:setValue(lookWas) end
            if place:getValue() ~= placeWas then place:setValue(placeWas) end
        end)
        H.pauseLater()
        if not need(it ~= nil, "B5 the full watch: a watch with hands") then return end
        if lookWas ~= 1 then look:setValue(1) end   -- (Full, the watch on the belt: how the game starts)
        if placeWas ~= 1 then place:setValue(1) end
        it:setHour(6); it:setMinute(0); it:setAlarmSet(false)
        S.p:setWornItem(it:getBodyLocation(), it)
    end)
    H.popRounds({ what = "the full watch", pic = "watch", ways = { "right", "down", "left", "up", "down" }, up = isUp, holder = w, mark = mark, held = held, after = after,
        home = function() local b, there = at(), theWatch(); return b ~= nil and there ~= nil and b.id == there.id end, place = "the watch on the belt",
        open = function()
            waitFor(5, 400, function() local h = hud(); return not RT.isOpen() and h ~= nil and h._drawn and h:wanted() and w() ~= nil and w()._item == P.it and theWatch() ~= nil end, function(ok)
                if need(ok, "B5 the full watch: the windows are shut and the watch on his wrist is on the belt") and at() == nil then B.focus(S.pn) end   -- (what the Character wheel's Belt runs)
            end)
            step(5, function() need(at() ~= nil, "B5 the full watch: the belt (by its own call) has the controller", after()) end)
            H.walk(at, theWatch, function(there, path) need(there, "B5 the full watch: the D-pad reaches the belt's watch", path .. "; " .. after()) end)
            tap("A")
            waitFor(2, 200, function() return mark() ~= "nothing" end, function(ok) need(ok, "B5 the full watch: A on the belt's watch opens it with the controller on it", after()) end)
        end })
end)

-- ===================================================================== C10: a name box and the controller's keyboard in a paused game
part(function()
    local R1, R2 = {}, {}
    local function box() return ZeD.Prompt.top() end
    local function text() local e = P.box and P.box.entry; return e and e:getInternalText() or "no field" end
    local function up() return ZeD.Keyboard.isVisible() end
    -- (the key the keyboard draws the controller's mark on: a letter, or the name of one of its other keys)
    local function key()
        local k = ZeD.Keyboard.instance
        if not (up() and QAPAD.jd.focus == k and k.joyfocus ~= nil) then return "nothing" end
        local row = k._g and k._g.keys[k._focus[1]]
        local c = row and row[k._focus[2]]
        return c and tostring(c.k.lo or c.k.id) or "nothing"
    end
    local function says() return H.where() .. ", the keyboard up " .. tostring(up()) .. ", its mark on " .. key() .. ", in the field \"" .. text() .. "\"" end
    -- A types what the mark is on, one key to the right and A again, X takes a letter back, B shuts the keyboard, B shuts the box
    local function type2(R)
        step(2, function() R.k1 = key() end)
        tap("A")
        step(15, function() R.t1 = text() end)
        dir("right")
        step(3, function() R.k2 = key() end)
        tap("A")
        step(15, function() R.t2 = text() end)
    end
    local function rest(R)
        tap("X")
        step(15, function() R.t3 = text() end)
        tap("B")
        waitFor(2, 60, function() return not up() end, function(ok) R.gone = ok end)
        step(6, function() R.held, R.t4 = QAPAD.jd.focus == P.box, text() end)
    end
    local function boxShut(R)
        tap("B")
        waitFor(2, 60, function() return box() == nil end, function(ok) R.boxGone = ok end)
        step(10, function() R.after = H.where() end)
    end
    local function openBox()
        waitFor(5, 200, function() return F.focusWhere(RT.cw(), "charItemCard", function(x) return x.id == "name_row" end) ~= nil end, function(ok) need(ok, "C10 the controller is on the name on the item's card", H.where()) end)
        tap("A")
        waitFor(2, 120, function() local b = box(); return b ~= nil and QAPAD.jd.focus == b end, function(ok)
            if not need(ok, "C10 A on the card's name opens the name box, with the controller", H.where()) then return end
            local b = box()
            P.box = b
            H.later("namebox", function() if not b._dead then b:answerCancel() end end)
            H.later("keyboard", function() if up() then ZeD.Keyboard.hide() end end)
            H.pauseLater()
            need(b:focusId() == "field", "C10 the controller is on the box's field", tostring(b:focusId()))
        end)
    end
    local WAYS = { "right", "down", "left", "up", "up", "down" }

    H.pair("C10")
    step(2, function()
        P.it = H.fresh({ "Base.Spoon", "Base.Fork", "Base.Pencil", "Base.Pen", "Base.Comb" })
        need(P.it ~= nil, "C10 a small thing to name")
    end)
    waitFor(5, 400, function() return F.focusWhere(RT.cw(), "charMainInv", function(x) return x.item == P.it and not x.isCatHead end) ~= nil end, function(ok)
        H.later("card", H.cardShut)
        need(ok, "C10 the controller is on its row in the Character window", H.where())
    end)
    tap("A")
    waitFor(2, 200, function() return RT.cw()._drawerItem == P.it end, function(ok) need(ok, "C10 a tap of A on the row opens its card", H.where()) end)

    -- the game running: what each press gives
    openBox()
    tap("A")
    waitFor(2, 120, function() return key() ~= "nothing" end, function(ok) need(ok, "C10 with the game running A on the field opens the controller's keyboard", says()) end)
    H.press(R1, WAYS, key)
    type2(R1)
    rest(R1)
    step(2, function()
        need(H.kinds(R1.path) >= 4 and #R1.k1 == 1 and #R1.k2 == 1 and string.sub(R1.t1, -1) == R1.k1 and R1.t2 == R1.t1 .. R1.k2 and R1.t3 == R1.t1 and R1.gone and R1.held,
            "C10 with the game running the D-pad moves its mark, A types, X deletes and B gives the controller back to the box",
            H.said(R1.path) .. "; " .. R1.k1 .. " gives \"" .. R1.t1 .. "\", " .. R1.k2 .. " gives \"" .. R1.t2 .. "\", X \"" .. R1.t3 .. "\", shut " .. tostring(R1.gone) .. ", " .. says())
    end)
    boxShut(R1)
    step(2, function() need(R1.boxGone, "C10 with the game running B shuts the name box", says()) end)

    -- the game paused before A on the field
    openBox()
    H.pause("C10 the name box", function() return P.box end)
    tap("A")
    waitFor(2, 60, function() return key() ~= "nothing" end, function(ok)
        P.late = not Q.check(ok and H.speed() == 0, "C10 the game paused with a name box open, A on its field opens the controller's keyboard with its mark on a letter", says())
    end)
    -- (where that does nothing: opened with the game running and paused then, so that the keys are pressed all the same)
    step(2, function() if P.late then ZEDQA_SPEED(1) end end)
    step(5, nothing)
    tapIf(function() return P.late and not up() end, "A")
    waitFor(2, 120, function() return key() ~= "nothing" end, function(ok) need(ok, "C10 the keyboard is up on the name box", says()); ZEDQA_SPEED(0) end)
    step(10, function() need(H.speed() == 0, "C10 the game is paused with the keyboard up", "speed " .. H.speed()) end)
    H.press(R2, WAYS, key)
    step(2, function()
        Q.check(H.said(R2.path) == H.said(R1.path), "C10 the game paused, the D-pad moves the keyboard's mark from key to key as with the game running", "paused " .. H.said(R2.path) .. "; running " .. H.said(R1.path))
    end)
    type2(R2)
    step(2, function()
        Q.check(R2.t1 == R1.t1 and R2.t2 == R1.t2, "C10 the game paused, A types the letter the mark is on into the field" .. H.pic("keyboard"),
            R2.k1 .. " gives \"" .. R2.t1 .. "\", " .. R2.k2 .. " gives \"" .. R2.t2 .. "\"; running \"" .. R1.t1 .. "\" and \"" .. R1.t2 .. "\"")
    end)
    shot("keyboard")
    rest(R2)
    step(2, function()
        Q.check(R2.t3 == R1.t3 and R2.t3 ~= R2.t2, "C10 the game paused, X deletes the last letter", "\"" .. R2.t2 .. "\", after X \"" .. R2.t3 .. "\"; running \"" .. R1.t3 .. "\"")
        Q.check(R2.gone and R2.held and R2.t4 == R1.t4 and H.speed() == 0, "C10 the game still paused, B shuts the keyboard, the text stays and the name box has the controller again",
            "speed " .. H.speed() .. ", " .. says())
    end)
    boxShut(R2)
    step(2, function()
        Q.check(R2.boxGone and R2.after == R1.after and H.speed() == 0, "B5 the game still paused, B shuts the name box and the controller is where it is without a pause",
            "speed " .. H.speed() .. ", paused: " .. R2.after .. "; running: " .. R1.after)
    end)
end)

-- ===================================================================== put back
Q.mark()
Q.step(2, function()
    QAPAD.up()
    H.backAll()
    H.spy(false)
    if S.held.R then H.up("R") end
    H.closeMenu()
    H.tilesAway()
    if S.mouse then H.post("FREE") end
    if S.styleWas and ZeD.Settings.contextStyleOption:getValue() ~= S.styleWas then ZeD.Settings.contextStyleOption:setValue(S.styleWas) end
    H.cardShut()
    H.padOff()
    ISTimedActionQueue.clear(S.p)
    if S.started then   -- (what he held is known)
        S.p:setPrimaryHandItem(S.hand1)
        S.p:setSecondaryHandItem(S.hand2)
    end
    if getGameSpeed() ~= 1 then ZEDQA_SPEED(1) end
end)
Q.step(20, function() if not RT.isOpen() then RT.pairOpen() end end)
Q.step(20, function()
    if ZEDQA_LAYOUT_BACK and S.snap then ZEDQA_LAYOUT_BACK(S.snap, "ow_more") end
    if RT.ww() then RT.ww()._containerTimer = 30 end
end)
Q.step(10, function()
    if S.tabC then RT.charTab(S.tabC) end
    if S.tabW then RT.worldTab(S.tabW) end
    if S.pairWas == false then RT.pairShut() end
end)
Q.start()
