-- ZeDUI/tools/qa/row_marks_sim.lua  (Dec 10 2026, Build; 1.2, the biggest collections)
-- The marks other mods draw on the game's inventory rows, on ZeD's rows (RowMarks.lua), against a stand-in of the
-- game's list (its renderdetails in the same order of calls, its drawItemDetails) and small stand-in mods:
--   NONE      no mod: nothing is read; InventoryRenderer asks RowMarks for its rows and cells
--   PICTURE   a picture on some rows, drawn after the game's and before it; a stack's items; two at most
--   WORD      a word with a color; bare numbers left out; a bar is its percent
--   NAME      the name recolored, words added to it, the category changed, through self.drawText
--   DETAILS   drawItemDetails: a count, a bar of the mod's own, the game's own words and the name left out
--   ICON      a thing's own picture in a mod's color
--   CLEAN     nothing is drawn, the game's own row drawing does not run, a real pane is as before
--   ERROR     a mod that throws: said once, the rows as before, the pane made anew, six and it stops
--   BEAT      a few rows at a time, again after a second, only rows in view, fewer when slow; one player, one
--             container a reading
--   DRAW      what is drawn on a row and in a cell
-- Run from the repo root:  lua51 ZeDUI/tools/qa/row_marks_sim.lua
-- It prints FAIL lines and a last line "row_marks_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]row_marks_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local CDIR = ROOT .. "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end

-- ---------------------------------------------------------------------------
-- The game, as far as its list goes
-- ---------------------------------------------------------------------------
function require() end
table.wipe = function(t) for k in pairs(t) do t[k] = nil end end
instanceof = function(o, cls) return type(o) == "table" and o.cls == cls end
local WORDS = { IGUI_invpanel_Condition = "Condition", IGUI_invpanel_Remaining = "Remaining", IGUI_invpanel_Nutrition = "Nutrition",
    IGUI_ItemCat_Seed = "Seeds", IGUI_ItemCat_Food = "Food" }
getText = function(k) return WORDS[k] or k end
local NOW, COST = 100000, 0
getTimestampMs = function() return NOW end
local DRAWN = {}
local BAG = { name = "bag", isDrawDirty = function() return true end, isLockedToCharacter = function() return false end,
    isInCharacterInventory = function(c) return c.name == "bag" end }
local CRATE = setmetatable({ name = "crate" }, { __index = BAG })
local function player(n)
    return { n = n, getPlayerNum = function() return n end, getInventory = function() return BAG end, isEquipped = function() return false end }
end
local P = { [0] = player(0), [1] = player(1) }
getSpecificPlayer = function(n) return P[n] end
local INV, LOOT = { onCharacter = true }, { onCharacter = false }
getPlayerInventory = function() return INV end
getPlayerLoot = function() return LOOT end
getPlayerHotbar = function() return { isInHotbar = function() return false end } end

ISUIElement = {}
ISUIElement.__index = ISUIElement
function ISUIElement:drawText(s, x, y, r, g, b, a, font) self.javaObject:DrawText(font or "f", s, x, y, r, g, b, a) end
function ISUIElement:drawTexture(t, x, y, a, r, g, b) self.javaObject:DrawTextureColor(t, x, y, r, g, b, a) end
function ISUIElement:drawTextureScaled(t, x, y, w, h, a, r, g, b) self.javaObject:DrawTextureScaledColor(t, x, y, w, h, r, g, b, a) end
function ISUIElement:drawRect(x, y, w, h, a, r, g, b) self.javaObject:DrawTextureScaledColor(nil, x, y, w, h, r, g, b, a) end
function ISUIElement:drawRectStatic(x, y, w, h, a, r, g, b) self:drawRect(x - self.javaObject:getXScroll(), y, w, h, a, r, g, b) end
function ISUIElement:setStencilRect(...) return self.javaObject:setStencilRect(...) end
function ISUIElement:getYScroll() return self.javaObject:getYScroll() end
function ISUIElement:getHeight() return self.javaObject:getHeight() end
function ISUIElement:getMouseY() return -self.javaObject:getYScroll() - self.javaObject:getAbsoluteY() end
function ISUIElement:setScrollHeight(h) self.javaObject:setScrollHeight(h); self:updateScrollbars() end
function ISUIElement:setScrollWidth(w) self:updateScrollbars() end
function ISUIElement:updateScrollbars() self.barred = (self.barred or 0) + 1 end
ISInventoryPane = setmetatable({}, ISUIElement)
ISInventoryPane.__index = ISInventoryPane
local PANES = 0
function ISInventoryPane:new(x, y, w, h, inv, zoom)
    PANES = PANES + 1
    return setmetatable({ x = x, y = y, width = w, height = h, inventory = inv, zoom = zoom, items = {}, selected = {}, font = "font",
        fontHgt = 14, itemHgt = 18, column2 = 30, column3 = 140 }, ISInventoryPane)
end
function ISInventoryPane:refreshContainer() self.refreshed = true; self.itemslist = self.inventory.list or {} end
local GAMEROWS = 0
function ISInventoryPane:renderdetails(doDragged)
    self:updateScrollbars()
    if doDragged == false then
        table.wipe(self.items)
        if self.inventory:isDrawDirty() then self:refreshContainer() end
    end
    if self.inventory:isLockedToCharacter(getSpecificPlayer(self.player)) then return end
    self:drawRectStatic(0, 0, self.column2, self.height, 0.6, 0, 0, 0)
    local y = 0
    for _, v in ipairs(self.itemslist) do
        for i, item in ipairs(v.items) do
            GAMEROWS = GAMEROWS + 1
            self.items[#self.items + 1] = i == 1 and v or item
            self:drawTexture("game icon", 1, y * self.itemHgt + self.headerHgt, 1, 1, 1, 1)
            self:drawText(item:getName(), self.column2 + 8, y * self.itemHgt + self.headerHgt, 0.7, 0.7, 0.7, 1, self.font)
            y = y + 1
            if self.collapsed[v.name] then break end
        end
    end
    self:setScrollHeight(y * self.itemHgt)
    self:setScrollWidth(0)
    self:drawRectStatic(1, 0, self.width - 2, self.headerHgt, 1, 0, 0, 0)
end
function ISInventoryPane:drawProgressBar(x, y, w, h, f)
    local done = math.floor(w * f)
    self:drawRect(x - 1, y - 1, w + 2, h)
    self:drawRect(x, y, done, h - 2)
    self:drawRect(x + done, y, w - done, h - 2)
end
function ISInventoryPane:drawItemDetails(item, y, xoff, yoff, red)
    if item == nil then return end
    local top = self.headerHgt + y * self.itemHgt + yoff
    if item.cls == "HandWeapon" then
        self:drawText("Condition:", 70, top, 1, 1, 1, 1, self.font)
        self:drawProgressBar(120, top + 8, 200, 5, 0.4)
    else
        self:drawText(item:getName(), 70, top, 1, 1, 1, 1, self.font)
    end
end
local GAME = { renderdetails = ISInventoryPane.renderdetails, drawItemDetails = ISInventoryPane.drawItemDetails }

local ItemIdx = {}
ItemIdx.__index = ItemIdx
function ItemIdx:getName() return self.name end
function ItemIdx:getTex() return "icon " .. self.name end
function ItemIdx:getDisplayCategory() return self.cat end
function ItemIdx:getCategory() return "Item" end
function ItemIdx:getUnequippedWeight() return 1 end
function ItemIdx:getContainer() return self.box end
local function item(name, t)
    t = t or {}
    t.name, t.box = name, t.box or BAG
    return setmetatable(t, ItemIdx)
end

local LOGS = {}
ZeD = { T = { px = function(u) return u end, textDim = { r = 0.5, g = 0.5, b = 0.5 } },
    logOnce = function(k) LOGS[#LOGS + 1] = k end,
    playerNumOf = function(w) return w._pn or 0 end,
    StepAside = { mods = function() return {} end,
        ownerOfFn = function(fn) for _, g in pairs(GAME) do if fn == g then return nil end end return { id = "SomeMod" } end },
    Atoms = { tagW = function(s, m) return #s * 6 + (m and 10 or 0) end,
        drawStatusDot = function(el, x, y, c, s) DRAWN[#DRAWN + 1] = "dot " .. x end },
    Molecules = { drawTag = function(el, x, y, s, m) DRAWN[#DRAWN + 1] = "tag " .. s .. " " .. x .. (m and " dot" or "") end } }

ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
local chunk = loadfile(CDIR .. "RowMarks.lua")
check("RowMarks.lua is there", chunk ~= nil)
if not chunk then
    print(string.format("row_marks_sim: %d checks, %d failed", checks, failed))
    os.exit(1)
end

local R, ONE, TWO
-- a fresh start: the game's own functions, then the mod's around them
local function start(mod)
    for k, f in pairs(GAME) do ISInventoryPane[k] = f end
    ISInventoryPane.drawText = nil
    ZeD.RowMarks = nil
    chunk()
    R = ZeD.RowMarks
    R._batch = 4
    DRAWN, LOGS, GAMEROWS, COST = {}, {}, 0, 0
    ONE, TWO = { _pn = 0 }, { _pn = 1 }
    if mod then mod() end
end
-- the mod's drawing after the game's
local function after(fn)
    return function()
        local orig = ISInventoryPane.renderdetails
        function ISInventoryPane:renderdetails(d)
            orig(self, d)
            if d then return end
            NOW = NOW + COST
            for i, v in ipairs(self.itemslist) do fn(self, v.items[1], (i - 1) * self.itemHgt + self.headerHgt, v, i) end
        end
    end
end
local function frame(ms) NOW = NOW + (ms or 100); R.pump() end
-- an item's marks: asked, read, asked again
local function marks(it, el, stack)
    R.of(it, el or ONE, stack)
    frame()
    return R.of(it, el or ONE, stack)
end

-- NONE
start()
local apple, book = item("Apple", { cat = "Food" }), item("Book")
check("NONE nothing on", R.on() == false)
check("NONE no marks, no pane, no reading", marks(apple) == nil and PANES == 0 and R._reads == 0)
local f = io.open(CDIR .. "InventoryRenderer.lua", "rb")
local src = f:read("*a"); f:close()
check("NONE the list reads a few rows each frame", src:find("RowMarks.pump()", 1, true) ~= nil)
check("NONE a list row asks and draws", src:find("RowMarks.of(item, self", 1, true) ~= nil and src:find("RowMarks.draw(self, marks", 1, true) ~= nil)
check("NONE the category cell takes a mod's words", src:find("(marks and marks.cat) or ZeD.InventoryRenderer.catCell", 1, true) ~= nil)
local cells = 0
for _ in src:gmatch("drawCellMarks%(self, item, stackInfo, ax") do cells = cells + 1 end
check("NONE both kinds of grid cell draw them", cells == 2, cells)

-- PICTURE
local PIC = "unread"
start(after(function(self, it, y) if it.name == "Book" then self:drawTexture(PIC, 12, y + 18, 1, 1, 1, 1) end end))
check("PICTURE a mod's function is seen", R.on() == true)
check("PICTURE not read yet: nil", R.of(book, ONE) == nil and R.of(apple, ONE) == nil)
frame()
local m = R.of(book, ONE)
check("PICTURE the marked row has it", m and m.tex[1] == "unread" and #m.tex == 1 and m.word == nil)
check("PICTURE the other row has none", R.of(apple, ONE) == nil)
check("PICTURE both in one reading", R._reads == 1, R._reads)
-- (Dec 21 2026: marks read again the same keep their table and R.gen stands, so the row's draw tape and a whole list
-- at rest stand; a mark that changed counts R.gen up)
do
    local g0, r0 = R.gen, R._reads
    NOW = NOW + 1500
    R.of(book, ONE); R.of(apple, ONE)
    frame()
    check("SAME read again", R._reads == r0 + 1, R._reads)
    check("SAME the same marks keep their table", R.of(book, ONE) == m)
    check("SAME ... and nothing counts up", R.gen == g0, R.gen - g0)
    check("SAME two marks alike", R._sameMarks({ tex = { "a" }, word = "x", color = { r = 1, g = 0, b = 0 } }, { tex = { "a" }, word = "x", color = { r = 1, g = 0, b = 0 } }))
    check("SAME ... not with another picture, word, color or category",
        not R._sameMarks({ tex = { "a" } }, { tex = { "b" } }) and not R._sameMarks({ tex = {}, word = "x" }, { tex = {}, word = "y" })
        and not R._sameMarks({ tex = {}, color = { r = 1, g = 0, b = 0 } }, { tex = {}, color = { r = 0, g = 0, b = 1 } })
        and not R._sameMarks({ tex = {}, cat = "A" }, { tex = {}, cat = "B" }) and not R._sameMarks(nil, { tex = {} }) and R._sameMarks(nil, nil))
    -- the mod draws another picture: the next reading has new marks
    local g1 = R.gen
    PIC = "read"
    NOW = NOW + 1500
    R.of(book, ONE); R.of(apple, ONE)
    frame()
    local m2 = R.of(book, ONE)
    check("SAME a mark that changed: a new table, and it counts up", m2 ~= m and m2 and m2.tex[1] == "read" and R.gen == g1 + 1, R.gen - g1)
end
start(after(function(self, it, y) if it.name == "Book" then self:drawTexture("watched", 12, y - 3, 1, 1, 1, 1) end end))
R.of(apple, ONE)
R.of(book, ONE)
frame()
check("PICTURE one a little over its row's top is that row's", (R.of(book, ONE) or { tex = {} }).tex[1] == "watched" and R.of(apple, ONE) == nil)
start(function()
    local orig = ISInventoryPane.renderdetails
    function ISInventoryPane:renderdetails(d)   -- (before the game's, stepping over an open stack's rows by its name)
        local y = 0
        for _, v in ipairs(self.itemslist) do
            if self.parent.onCharacter then self:drawTextureScaled("new", 5, y * self.itemHgt + self.headerHgt, 10, 10, 1, 1, 1, 1) end
            y = y + (self.collapsed["equipped:" .. v.name] and 1 or #v.items)
        end
        orig(self, d)
    end
end)
local crateBook = item("Crate book", { box = CRATE })
check("PICTURE drawn before the game's rows", (marks(book) or { tex = {} }).tex[1] == "new")
check("PICTURE a loot row sees the loot window", marks(crateBook) == nil)
start(after(function(self, it, y, v)
    for k = 2, #v.items do if v.items[k].ringing then self:drawTexture("alarm", 1, y, 1, 1, 1, 1) end end
    self:drawTexture(it:getTex(), 1, y, 1, 1, 1, 1)
    if it.name == "Three" then
        for _, t in ipairs({ "a", "a", "b", "c" }) do self:drawTexture(t, 1, y, 1, 1, 1, 1) end
        self:drawText("Word", 500, y, 1, 0, 0, 1)
    end
end))
local w1, w2 = item("Watch"), item("Watch", { ringing = true })
check("PICTURE a shut stack's other items are looked at", (marks(w1, ONE, { w1, w2 }) or { tex = {} }).tex[1] == "alarm")
check("PICTURE the stack opened: the row is one item's", marks(w1) == nil)
m = marks(item("Three"))
check("PICTURE two at most, each once, and no word beside two", m and #m.tex == 2 and m.tex[1] == "a" and m.tex[2] == "b" and m.word == nil)
check("PICTURE the item's own picture is no mark", marks(item("Plain")) == nil)

-- WORD
start(after(function(self, it, y)
    if it.name == "Gun" then self:drawText("Rare", 600, y + 13, 0.2, 0.4, 1, 0.9, self.font) end
    if it.name == "Pan" then self:drawText("0.75", 600, y + 13, 1, 1, 1, 1) end
    if it.name == "Pie" then
        self:drawRect(43, y + 36, 300, 3, 1, 0, 0, 0); self:drawRect(43, y + 36, 189, 3, 1, 0, 1, 0)
        self:drawRect(120, y + 34, 4, 7, 1, 0, 0, 0)
    end
end))
m = marks(item("Gun"))
check("WORD the word and its color", m and m.word == "Rare" and m.color and m.color.b == 1)
check("WORD a bare number is left out", marks(item("Pan")) == nil)
m = marks(item("Pie"))
check("WORD a bar is its percent", m and m.word == "63%", m and m.word)
start(after(function(self, it, y) self:drawText("Plain", 600, y, 0.7, 0.7, 0.7, 1) end))
m = marks(apple)
check("WORD a gray word has no square", m and m.word == "Plain" and m.color == nil)

-- NAME
local function around(fn)
    return function()
        local orig = ISInventoryPane.renderdetails
        function ISInventoryPane:renderdetails(d)
            local draw = self.drawText
            self.drawText = function(this, text, x, y, r, g, b, a, font)
                local row = this.items[math.floor((y - this.headerHgt) / this.itemHgt) + 1]
                text, r, g, b = fn(this, text, x, r, g, b, row and row.items[1])
                return draw(this, text, x, y, r, g, b, a, font)
            end
            orig(self, d)
            self.drawText = draw
        end
    end
end
start(around(function(self, text, x, r, g, b, it)
    if it and it.name == "Box" and text == "Box" then return "Box (24)", r, g, b end
    if it and it.name == "Gun" and text == "Gun" then return text, 1, 0.5, 0 end
    if it and text == "Seeds" and x >= self.column3 then return "Seeds (in season)", r, g, b end
    return text, r, g, b
end))
m = marks(item("Box"))
check("NAME words added to the name are the word", m and m.word == "(24)" and m.color == nil, m and m.word)
m = marks(item("Gun"))
check("NAME a name's color is a square", m and m.word == nil and m.color and m.color.r == 1 and m.cat == nil)
m = marks(item("Corn", { cat = "Seed" }))
check("NAME the category's words", m and m.cat == "Seeds (in season)" and #m.tex == 0 and m.word == nil)
check("NAME a row it leaves alone", marks(apple) == nil)
start(function()
    function ISInventoryPane:drawText(t, ...)
        if t == "Food" then t = "Eatables" end
        ISUIElement.drawText(self, t, ...)
    end
end)
m = marks(apple)
check("NAME a drawText of the pane's own counts as a mod's", m and m.cat == "Eatables")

-- DETAILS
start(function()
    local orig = ISInventoryPane.drawItemDetails
    function ISInventoryPane:drawItemDetails(it, y, xoff, yoff, red)
        local top = self.headerHgt + y * self.itemHgt + yoff
        if it.name == "Rifle" then
            self:drawText("Condition:", 70, top, 1, 1, 1, 1); self:drawProgressBar(150, top, 80, 5, 0.8)
            self:drawText("80%", 240, top, 1, 1, 1, 1); self:drawText("12/15", 300, top, 1, 1, 1, 1)
            self:drawTexture("part", 350, top, 1, 1, 1, 1)
        elseif it.name == "Pie" then
            self:drawText("Freshness: ", 70, top, 1, 1, 1, 1)
            self:drawRect(150, top, 25, 2, 1, 1, 1, 1); self:drawRect(175, top, 75, 2, 1, 1, 1, 1)
        elseif it.name == "Battery" then
            self:drawText("Condition:", 70, top, 1, 1, 1, 1); self:drawProgressBar(150, top, 80, 5, 0.5)
        elseif it.name == "Blanket" then
            self:drawText("Blanket with Stripes", 70, top, 1, 1, 1, 1)
        else
            orig(self, it, y, xoff, yoff, red)
        end
    end
end)
local rifle = item("Rifle", { cls = "HandWeapon" })
m = marks(rifle)
check("DETAILS a count before a percent, no picture", m and m.word == "12/15" and #m.tex == 0, m and m.word)
check("DETAILS a shut stack has none", marks(rifle, ONE, { rifle, rifle }) == nil)
m = marks(item("Pie"))
check("DETAILS the mod's own bar", m and m.word == "25%", m and m.word)
m = marks(item("Battery"))
check("DETAILS a condition the game would not show", m and m.word == "50%", m and m.word)
m = marks(item("Blanket"))
check("DETAILS what the name does not say", m and m.word == "with Stripes", m and m.word)
check("DETAILS the game's own bar is left out", marks(item("Axe", { cls = "HandWeapon" })) == nil)
check("DETAILS the name alone is left out", marks(apple) == nil)
check("DETAILS the rows are not drawn for it", GAMEROWS == 0)

-- CLEAN
start(after(function(self, it, y)
    self:setStencilRect(0, 0, 10, 10)
    self.javaObject:DrawTexture("java", 1, y, 1)
    if self.javaObject:isMouseOver() then error("the pointer is never on it") end
end))
m = marks(apple)
check("CLEAN a draw on the Java object itself is kept too", m and m.tex[1] == "java")
check("CLEAN the game's own rows are not drawn", GAMEROWS == 0, GAMEROWS)
local real = ISInventoryPane:new(0, 0, 100, 100, BAG, 1)
real.headerHgt, real.collapsed = 20, {}
real.javaObject = setmetatable({ DrawTextureColor = function(_, t) DRAWN[#DRAWN + 1] = t end },
    { __index = function(_, k) return function() return 0 end end })
real.itemslist = { { items = { apple, apple }, name = "Apple", count = 2 } }
BAG.list = real.itemslist
real.javaObject.isMouseOver = function() return false end
real:renderdetails(false)
check("CLEAN a real pane draws as before", GAMEROWS == 2 and DRAWN[1] == "game icon" and real.refreshed)
BAG.list = nil

-- ERROR
local breaks = true
start(after(function(self, it, y)
    if breaks then self.drawText = "left behind"; error("broken") end
    self:drawTexture("fine", 1, y, 1, 1, 1, 1); self:drawText("Word", 500, y, 1, 1, 1, 1)
end))
check("ERROR no marks", marks(apple) == nil and #LOGS == 1)
breaks = false
NOW = NOW + 20000
check("ERROR left alone for a while", marks(apple) == nil and R._reads == 1)
m = marks(book)
check("ERROR the next one is read, on a new pane", m and m.word == "Word")
breaks = true
for i = 1, 8 do marks(item("New" .. i)) end
check("ERROR six and it stops", R._dead == true and R.on() == false and R._reads <= 8, R._reads)
start(function() ISInventoryPane.renderdetails = function(self) self:drawTexture("all mine", 1, 25, 1, 1, 1, 1) end end)
check("ERROR a mod's own list, not around the game's, is not read", marks(apple) == nil and #LOGS == 1)

-- BEAT
local shown = {}
for i = 1, 40 do shown[i] = item("Thing" .. i) end
local function look(n) for i = 1, n do R.of(shown[i], ONE) end end
start(after(function(self, it, y) it.times = (it.times or 0) + 1; self:drawTexture("x", 1, y, 1, 1, 1, 1) end))
look(40); R.pump(); R.pump(); R.pump()
check("BEAT one reading, then a pause", R._reads == 1, R._reads)
local t0 = NOW
for _ = 1, 20 do frame(60); look(40) end
local all = true
for i = 1, 40 do if not R.of(shown[i], ONE) then all = false end end
check("BEAT forty rows within a second or so", all and NOW - t0 <= 1200)
check("BEAT more rows a reading while quick, eight at most", R._batch == 8, R._batch)
local before = shown[1].times
for _ = 1, 20 do frame(100); look(40) end
check("BEAT read again about once a second", shown[1].times - before >= 1 and shown[1].times - before <= 2, shown[1].times - before)
local last = shown[40].times
for _ = 1, 30 do frame(100); look(10) end
check("BEAT rows out of view are not read", shown[40].times - last <= 1, shown[40].times - last)
COST = 5
for _ = 1, 10 do frame(400); look(40) end
check("BEAT slow: one row a reading", R._batch == 1 and R._worst >= 5)
local reads = R._reads
for _ = 1, 10 do frame(60); look(40) end
check("BEAT slow: and a longer pause", R._reads - reads <= 4, R._reads - reads)
local counts = {}
start(after(function(self, it, y, v, i) counts[#counts + 1] = self.player .. self.inventory.name; self:drawTexture("x", 1, y, 1, 1, 1, 1) end))
R.of(apple, ONE); R.of(crateBook, ONE); R.of(apple, TWO)
frame()
check("BEAT one player and one container a reading", #counts == 1 and counts[1] == "0bag", table.concat(counts, " "))
frame(); frame()
check("BEAT the others after it", #counts == 3 and counts[2] == "0crate" and counts[3] == "1bag", table.concat(counts, " "))
frame(40000); frame(40000)
check("BEAT rows long gone are forgotten", R.of(apple, ONE) == nil)

-- ICON: a mod that draws a thing's own picture in a color, and a badge on it
function ISUIElement:drawItemIcon(it, x, y, a, w, h) self.javaObject:DrawItemIcon(it, x, y, a, w, h) end
function ISUIElement:drawTextureScaledAspect(t, x, y, w, h, a, r, g, b) self.javaObject:DrawTextureScaledAspect(t, x, y, w, h, r, g, b, a) end
GAME.drawItemIcon = ISUIElement.drawItemIcon
start()
check("ICON the game's own: nothing on", R.on() == false)
start(function()
    function ISInventoryPane:drawItemIcon(it, x, y, a, w, h)
        if it.name ~= "Tape" then return ISUIElement.drawItemIcon(self, it, x, y, a, w, h) end
        self:drawTextureScaledAspect(it:getTex(), x, y, w, h, a, 0.4, 1, 0.4)
        self:drawTextureScaled("star", x, y, 9, 9, a, 0.4, 1, 0.4)
    end
end)
local tape = item("Tape")
R.of(apple, ONE); R.of(tape, ONE); frame()
m = R.of(tape, ONE)
check("ICON the tinted thing's square and badge", m and m.color and m.color.g == 1 and m.color.r == 0.4 and m.tex[1] == "star" and #m.tex == 1)
check("ICON the other has none", R.of(apple, ONE) == nil)
check("ICON nothing is drawn", #DRAWN == 0)
ISInventoryPane.drawItemIcon = nil

-- DRAW
start()
local el = { drawTextureScaledAspect = function(_, t, x, y) DRAWN[#DRAWN + 1] = "pic " .. t .. " " .. x .. " " .. y end }
m = { tex = { "a" }, word = "Rare", color = { r = 1, g = 0, b = 0, a = 1 } }
check("DRAW a picture's room", R.roomOf(m) == 16 and R.roomOf(nil) == 0)
R.draw(el, m, 100, 0, 30, 300)
check("DRAW the picture, then the word with its square", DRAWN[1] == "pic a 100 9" and DRAWN[2] == "tag Rare 116 dot" and #DRAWN == 2, table.concat(DRAWN, ";"))
DRAWN = {}
R.draw(el, m, 100, 0, 30, 130)
check("DRAW no room for the word: the square", DRAWN[2] == "dot 116" and #DRAWN == 2, table.concat(DRAWN, ";"))
DRAWN = {}
R.draw(el, m, 100, 0, 30, 118)
check("DRAW no room for that either", #DRAWN == 1)
DRAWN = {}
R.drawGrid(el, m, 5, 10)
check("DRAW a cell: the picture and the square", DRAWN[1] == "pic a 5 10" and DRAWN[2] == "dot 6" and #DRAWN == 2, table.concat(DRAWN, ";"))

print(string.format("row_marks_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
