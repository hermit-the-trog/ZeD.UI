-- ZeDUI/tools/qa/item_tip_rows_sim.lua  (Dec 10 2026, Build; 1.2, the biggest collections)
-- Other mods' item tooltip lines as rows on ZeD's item card (ItemTipRows.lua, on ItemFactsPanel.addSource), against a
-- stand-in of the game's tooltip (its Lua render, and "Java" classes with method tables) and small stand-in mods:
--   NONE      no mod: nothing is read, the panel as before
--   TIP       self.tooltip:DrawText lines (label and value on one line, sub lines, right-aligned values, no font)
--   PANEL     self:drawText lines, drawProgressBar and a hand-drawn bar
--   LAYOUT    layout rows through an event (Starlit Library's way): value, bar, signed number; a class's DoTooltip
--             patched for good
--   TEXT      the item's own text line changed while the tooltip draws
--   OWN       the item's own text: a mod's item, a text put on the game's item; the game's own text is not a row
--   TWICE     a label already on the card, the game's own labels, the item's name, another source's rows
--   ERROR     a mod that throws: the card keeps its panel, the mod is left alone after two tries
--   CLEAN     nothing is drawn on the screen, every swapped method is back, other things' draws pass through
--   FRAME     ZeD's own tooltip box: the game's border is passed on unseen, for a mod that measures by it
--   BEAT      read once a second, at once for another item, slower when slow; a right-click menu open; safe mode
-- Run from the repo root:  lua51 ZeDUI/tools/qa/item_tip_rows_sim.lua
-- It prints FAIL lines and a last line "item_tip_rows_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]item_tip_rows_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local CDIR = ROOT .. "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end

-- ---------------------------------------------------------------------------
-- The game, as far as the tooltip goes
-- ---------------------------------------------------------------------------
function require() end
instanceof = function(o, cls) return type(o) == "table" and rawget(o, "_is") ~= nil and o._is[cls] == true end
local WORDS = { Tooltip_weapon_Condition = "Condition", Tooltip_item_Weight = "Weight", Tooltip_container_Capacity = "Capacity", Tooltip_Burn = "Burns 20 min<br>Keep dry", Tooltip_Fishing_TooSmallForSlicing = "Too small" }
getText = function(k) return WORDS[k] or k end
local NOW = 100000
getTimestampMs = function() return NOW end
local PLAYER = { getPlayerNum = function() return 0 end }
getSpecificPlayer = function() return PLAYER end
getPlayerInventory = function() return { inventoryPane = { player = 0 } } end
local LOGS, SAFE = {}, false
ZeD = { T = {}, tr = function(k) return k end, logOnce = function(k) LOGS[#LOGS + 1] = k end,
        Safe = { on = function() return SAFE end } }
ISContextMenu = { instance = { visibleCheck = false } }

local JAVA = {}        -- the functions that stand for Java methods
local DRAWN = {}       -- what reached the screen
local function class(methods)
    for _, f in pairs(methods) do JAVA[f] = true end
    return { __index = methods }
end
local function drawn(what) return function(o, a, b) DRAWN[#DRAWN + 1] = what .. tostring(b or a) end end

local UIElementIdx = { DrawText = drawn("text "), DrawTextRight = drawn("right "), DrawTextureScaledColor = drawn("rect "),
    setStencilRect = drawn("stencil "), getX = function(o) return o.x end }
local UIElement = class(UIElementIdx)

local LayoutItemIdx = { setLabel = function(o, t) o.label = t end, setValue = function(o, t) o.value = t end,
    setValueRight = function(o, v) o.value = v end, setValueRightNoPlus = function(o, v) o.value = v end,
    setProgress = function(o, f) o.frac = f end }
local LayoutItem = class(LayoutItemIdx)
local LayoutIdx = { addItem = function(l) local it = setmetatable({}, LayoutItem); l.items[#l.items + 1] = it; return it end,
    setMinLabelWidth = function() end,
    render = function(l, x, y, tip) return y + #l.items * 14 end }
local Layout = class(LayoutIdx)

local TipIdx = {
    DrawText = function(o, f, t) if not o.measure then DRAWN[#DRAWN + 1] = "tip " .. tostring(t) end end,
    DrawTextRight = function(o, f, t) if not o.measure then DRAWN[#DRAWN + 1] = "tip " .. tostring(t) end end,
    DrawProgressBar = function(o) if not o.measure then DRAWN[#DRAWN + 1] = "tip bar" end end,
    DrawTextureScaledColor = drawn("tip rect "),
    setMeasureOnly = function(o, v) o.measure = v end, isMeasureOnly = function(o) return o.measure end,
    beginLayout = function() return setmetatable({ items = {} }, Layout) end, endLayout = function() end,
    setX = function(o, v) o.x = v end, getX = function(o) return o.x end, setY = function(o, v) o.y = v end,
    getY = function(o) return o.y end, setWidth = function(o, v) o.w = v end, getWidth = function(o) return o.w or 50 end,
    setHeight = function(o, v) o.h = v end, getHeight = function(o) return o.h or 100 end,
    getFont = function() return "font" end, getLineSpacing = function() return 14 end,
    setCharacter = function(o, c) o.chr = c end, getCharacter = function(o) return o.chr end,
}
local Tip = class(TipIdx)
ObjectTooltip = { new = function() return setmetatable({ x = 0, y = 0 }, Tip) end }

ISUIElement = {}
ISUIElement.__index = ISUIElement
function ISUIElement:drawText(s, x, y, r, g, b, a, font) self.javaObject:DrawText(font or "f", s, x, y, r, g, b, a) end
function ISUIElement:drawRect(x, y, w, h, a, r, g, b) self.javaObject:DrawTextureScaledColor(nil, x, y, w, h, r, g, b, a) end
function ISUIElement:drawRectBorder(x, y, w, h) self:drawRect(x, y, 1, h); self:drawRect(x + 1, y, w - 2, 1) end
function ISUIElement:drawProgressBar(x, y, w, h, f)
    local done = math.floor(w * f)
    self:drawRect(x, y, done, h); self:drawRect(x + done, y, w - done, h)
end
function ISUIElement:setX(v) self.x = v; self.javaObject.x = v end
function ISUIElement:setY(v) self.y = v end
function ISUIElement:setWidth(v) self.width = v end
function ISUIElement:setHeight(v) self.height = v end
function ISUIElement:getX() return self.x end
function ISUIElement:getY() return self.y end
function ISUIElement:isVisible() return true end
ISToolTipInv = setmetatable({}, ISUIElement)
ISToolTipInv.__index = ISToolTipInv
function ISToolTipInv:new(item)
    local o = setmetatable({ item = item, x = 0, y = 0, width = 0, height = 0 }, ISToolTipInv)
    o.tooltip = ObjectTooltip.new()
    return o
end
function ISToolTipInv:initialise() end
function ISToolTipInv:instantiate() self.javaObject = setmetatable({ x = 0 }, UIElement) end
function ISToolTipInv:setItem(i) self.item = i end
function ISToolTipInv:setCharacter(c) self.tooltip:setCharacter(c) end
function ISToolTipInv:render()
    if ISContextMenu.instance.visibleCheck then return end
    local t = self.tooltip
    t:setX(self:getX()); t:setY(self:getY()); t:setWidth(50)
    t:setMeasureOnly(true)
    if self.item then self.item:DoTooltip(t) end
    t:setMeasureOnly(false)
    self:setX(t:getX()); self:setY(t:getY()); self:setWidth(t:getWidth()); self:setHeight(t:getHeight())
    self:drawRect(0, 0, self.width, self.height, 1, 0, 0, 0)
    self:drawRectBorder(0, 0, self.width, self.height, 1, 1, 1, 1)
    if self.item then self.item:DoTooltip(t) end
end
local GAME_RENDER, GAME_SETITEM = ISToolTipInv.render, ISToolTipInv.setItem
ISToolTip = {}
local GAME_FILE = "E:\\Project Zomboid\\media\\lua\\client\\ISUI\\ISToolTipInv.lua"
getFilenameOfClosure = function(fn)
    if fn == GAME_RENDER or fn == GAME_SETITEM then return GAME_FILE end
    return "C:/Zomboid/mods/Some/42/media/lua/client/some.lua"
end

-- items: two classes, each with its own method table, whose own lines Java draws (so nothing Lua could record)
local function itemClass()
    local idx = { DoTooltip = function() end, DoTooltipEmbedded = function() end,
        getDisplayName = function(o) return o.name end, getName = function(o) return o.name end,
        getFullType = function(o) return o.ft end, getTooltip = function(o) return o.tip end,
        setTooltip = function(o, v) o.tip = v end, hasModData = function(o) return o.md ~= nil end,
        getModID = function(o) return o.mod or "pz-vanilla" end, getScriptItem = function(o) return o.script end,
        getModData = function(o) if not o.md then o.md = {} end; return o.md end }
    return class(idx), idx
end
local ThingClass, ThingIdx = itemClass()
local GunClass, GunIdx = itemClass()
local function thing(name, ft) return setmetatable({ name = name, ft = ft or ("Base." .. name) }, ThingClass) end
local function gun(name) return setmetatable({ name = name, ft = "Base." .. name }, GunClass) end

ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
assert(loadfile(CDIR .. "ItemFactsPanel.lua"))()
local FP = ZeD.ItemFactsPanel
local PANEL = nil   -- the item's own panel, as the registry would give it
FP._registry = { { key = "own", factory = function() return PANEL and PANEL() or nil end } }
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
assert(loadfile(CDIR .. "ItemTipRows.lua"))()
local R = ZeD.ItemTipRows
R._isLua = function(fn) return fn ~= nil and not JAVA[fn] end

local function facts(item) NOW = NOW + 20000; return FP.factsFor(item, 0) end
local function rowOf(panel, label)
    for _, g in ipairs(panel and panel.groups or {}) do
        for _, r in ipairs(g.rows) do if r.label == label then return r end end
    end
    return nil
end
local function count(panel)
    local n = 0
    for _, g in ipairs(panel and panel.groups or {}) do n = n + #g.rows end
    return n
end
local function mod(render) ISToolTipInv.render = render; DRAWN = {} end
local function noMods() ISToolTipInv.render = GAME_RENDER; DRAWN = {} end
-- the usual wrapper: the render before it, then its own lines
local function after(fn)
    mod(function(self)
        GAME_RENDER(self)
        if ISContextMenu.instance.visibleCheck then return end
        fn(self)
    end)
end

-- NONE
local apple = thing("Apple")
check("NONE no mod: no route", R.routes(apple) == false)
check("NONE the card as before", facts(apple) == nil and R._reads == nil)
PANEL = function() return { title = "Facts", groups = { { rows = { { label = "Calories", value = "90" } } } } } end
check("NONE an item with a panel: as before", count(facts(apple)) == 1 and R._reads == nil)
PANEL = nil
-- ZeD's own render over the game's is no mod
local zedRender = function(self) return GAME_RENDER(self) end
ISToolTip._zedVanilla = { invRender = GAME_RENDER, zedInvRender = zedRender }
mod(zedRender)
check("NONE ZeD's own render is not a mod's", R.routes(apple) == false)
local wrapped = function(self) return GAME_RENDER(self) end
ISToolTip._zedVanilla.invRender = wrapped
mod(function(self) end); R.routes(apple)
mod(zedRender)
check("NONE a mod under ZeD's render is a route", R.routes(apple) == true)
ISToolTip._zedVanilla = nil
ISToolTipInv.setHeight = function(self, h) ISUIElement.setHeight(self, h) end
noMods()
check("NONE a method overridden on the tooltip's class is a route", R.routes(apple) == true)
ISToolTipInv.setHeight = nil
check("NONE and gone again", R.routes(apple) == false)
ISToolTipInv.setItem = function(self, i) return GAME_SETITEM(self, i) end
check("NONE a wrapped setItem is a route", R.routes(apple) == true)
ISToolTipInv.setItem = GAME_SETITEM
check("NONE and the game's again is none", R.routes(apple) == false)

-- TIP
after(function(self)
    local t = self.tooltip
    t:DrawText(t:getFont(), "Range:", 5, 100, 1, 1, 0.8, 1)
    t:DrawText(t:getFont(), "12 m", 80, 100, 1, 1, 1, 1)
    t:DrawText(t:getFont(), "Teaches", 5, 114, 1, 1, 0.8, 1)
    t:DrawText(t:getFont(), "- Cooking +1", 15, 128, 0.2, 0.9, 0.2, 1)
    t:DrawText("Protein", 5, 142, 1, 1, 1, 1)
    t:DrawTextRight(t:getFont(), "14 g", 120, 142, 1, 1, 1, 1)
    t:DrawText(t:getFont(), "Jam chance: 3%", 5, 156, 0.9, 0.2, 0.2, 1)
    t:DrawText(t:getFont(), "Chain", 5, 170, 1, 1, 1, 1)
    t:DrawProgressBar(60, 174, 60, 5, 0.42, 0, 1, 0, 1)
end)
local p = facts(apple)
check("TIP a plain Facts panel is made for them", p and p.title == "UI_ZeD_Card_Facts" and #p.groups == 1)
local r = rowOf(p, "Range")
check("TIP label and value on one line", r and r.value == "12 m" and r.valueClass == nil)
r = rowOf(p, "Cooking +1")
check("TIP a line further in is a sub row, green is good", r and r.isSub == true and r.valueClass == "good")
r = rowOf(p, "Protein")
check("TIP no font, a right-aligned value", r and r.value == "14 g")
r = rowOf(p, "Jam chance")
check("TIP a line with a colon is label and value, red is bad", r and r.value == "3%" and r.valueClass == "bad")
r = rowOf(p, "Chain")
check("TIP a bar is its percent", r and r.value == "42%")
check("TIP in the order drawn, six rows", p and count(p) == 6 and p.groups[1].rows[1].label == "Range")
check("TIP nothing reached the screen", #DRAWN == 0, DRAWN[1])
-- a box for another item beside the tooltip
after(function(self)
    local t = self.tooltip
    t:DrawText("f", "Mine", 5, 100, 1, 1, 1, 1)
    local x = t:getX()
    t:setX(x + 300)
    t:DrawText("f", "Worn now", 5, 100, 1, 1, 1, 1)
    t:setX(x)
end)
p = facts(apple)
check("TIP a box drawn beside it is left out", rowOf(p, "Mine") and not rowOf(p, "Worn now"))
-- a box beside it about this item (Better Clothing Info: Adds, Replaces)
after(function(self)
    local t = self.tooltip
    t:DrawText("f", "Mine", 5, 100, 1, 1, 1, 1)
    local x = t:getX()
    t:setX(x + 300)
    t:DrawText("f", "Adds", 5, 100, 1, 1, 1, 1)
    t:DrawText("f", "Apple", 15, 114, 1, 1, 1, 1)
    t:DrawText("f", "Replaces", 5, 128, 1, 1, 1, 1)
    t:DrawText("f", "Old hat: worn", 15, 142, 1, 0.4, 0, 1)
    t:setX(x)
end)
p = facts(apple)
check("TIP a box beside it that names this item is read", rowOf(p, "Mine") and rowOf(p, "Replaces"))
check("TIP its heading over nothing but the name is left out", not rowOf(p, "Adds") and not rowOf(p, "Apple"))
r = rowOf(p, "Old hat")
check("TIP orange is a warning", r and r.isSub == true and r.valueClass == "warn", r and r.valueClass)

-- PANEL
after(function(self)
    self:drawRect(0, 100, 200, 60, 1, 0, 0, 0)
    self:drawText("Chain condition", 5, 104, 1, 1, 1, 1)
    self:drawRect(90, 110, 100, 5, 1, 0.1, 0.1, 0.1)
    self:drawRect(90, 110, 25, 5, 1, 0.2, 0.8, 0.2)
    self:drawText("Pollen", 5, 118, 1, 1, 1, 1)
    self:drawProgressBar(60, 122, 100, 4, 0.8, {})
    self:drawText("Queen:", 5, 132, 1, 1, 1, 1)
    self:drawText("alive", 70, 132, 1, 1, 1, 1)
    self:drawText("Pack", 5, 170, 1, 1, 1, 1)
    self:drawRect(90, 170, 100, 18, 1, 0.1, 0.1, 0.1)
    self:drawRect(90, 170, 60, 18, 1, 0.2, 0.8, 0.2)
    self:drawText("This is a long sentence a mod writes under the game's own tooltip.", 5, 146, 0.6, 0.6, 0.6, 1)
end)
p = facts(apple)
r = rowOf(p, "Chain condition")
check("PANEL a hand-drawn bar is its percent", r and r.value == "25%", r and r.value)
r = rowOf(p, "Pollen")
check("PANEL drawProgressBar is its percent", r and r.value == "80%", r and r.value)
r = rowOf(p, "Queen")
check("PANEL label and value", r and r.value == "alive")
check("PANEL a long sentence wraps", p and p.groups[1].rows[5] and p.groups[1].rows[5].wrap == true and count(p) == 5)
r = rowOf(p, "Pack")
check("PANEL a tall bar (large text) is its percent", r and r.value == "60%", r and r.value)
check("PANEL nothing reached the screen", #DRAWN == 0, DRAWN[1])

-- LAYOUT: Starlit's way, one layout in both passes, a listener adds rows
local LISTENER = function(tip, layout)
    local it = layout:addItem(); it:setLabel("Remaining:", 1, 1, 0.8, 1); it:setProgress(0.5, 0, 1, 0, 1)
    it = layout:addItem(); it:setLabel("Season:", 1, 1, 0.8, 1); it:setValue("Spring", 0.2, 1, 0.2, 1)
    it = layout:addItem(); it:setLabel("Bulk", 1, 1, 0.8, 1); it:setValueRight(3, false)
    it = layout:addItem(); it:setLabel("Best planted now", 1, 1, 0.8, 1)
    it = layout:addItem(); it:setLabel(" ", 1, 1, 1, 1); it:setProgress(1, 1, 1, 1, 1)
end
local function starlit(self)
    local idx = getmetatable(self.item).__index
    local old, item = idx.DoTooltip, self.item
    idx.DoTooltip = function(it, tip)
        local layout = tip:beginLayout()
        layout:setMinLabelWidth(80)
        item:DoTooltipEmbedded(tip, layout, 0)
        LISTENER(tip, layout)
        layout:render(5, 20, tip)
        tip:endLayout(layout)
    end
    GAME_RENDER(self)
    idx.DoTooltip = old
end
mod(starlit)
p = facts(apple)
check("LAYOUT four rows, once", p and count(p) == 4, p and count(p))
r = rowOf(p, "Remaining"); check("LAYOUT a bar is its percent", r and r.value == "50%")
r = rowOf(p, "Season"); check("LAYOUT a green value", r and r.value == "Spring" and r.valueClass == "good")
r = rowOf(p, "Bulk"); check("LAYOUT a signed number, up is bad", r and r.value == "+3" and r.valueClass == "bad")
check("LAYOUT a label alone", rowOf(p, "Best planted now") ~= nil)
check("LAYOUT the class's DoTooltip is the game's again", JAVA[ThingIdx.DoTooltip] == true)
-- a class's DoTooltip patched for good, no render wrapped
noMods()
local gunTip = GunIdx.DoTooltip
GunIdx.DoTooltip = function(w, tip)
    gunTip(w, tip)
    local layout = tip:beginLayout()
    local it = layout:addItem(); it:setLabel("Chamber open", 1, 0.2, 0.2, 1)
    layout:render(5, tip:getHeight(), tip)
    tip:endLayout(layout)
end
p = facts(gun("Rifle"))
r = rowOf(p, "Chamber open")
check("LAYOUT a patched DoTooltip is found and read", r and r.valueClass == "bad" and count(p) == 1)
check("LAYOUT the other classes are not asked", R.routes(apple) == false)
GunIdx.DoTooltip = gunTip

-- TEXT
mod(function(self)
    local i = self.item
    local was = i:getTooltip()
    i:setTooltip("Tooltip_Burn")
    GAME_RENDER(self)
    i:setTooltip(was)
end)
p = facts(apple)
check("TEXT a text set for the draw, line by line", rowOf(p, "Burns 20 min") and rowOf(p, "Keep dry") and apple.tip == nil)
mod(function(self) self.item:setTooltip("Tooltip_Burn"); GAME_RENDER(self) end)
local flare = thing("Flare"); flare.script = { getTooltip = function() return nil end }
check("TEXT set for good: its lines, once", count(facts(flare)) == 2)

-- OWN
noMods()
local own = thing("Vest", "Mod.Vest"); own.mod = "SomeMod"; own.tip = "Tooltip_Burn"
p = facts(own)
check("OWN a mod's item: its text, line by line", count(p) == 2 and rowOf(p, "Burns 20 min") and rowOf(p, "Keep dry"))
own.tip = "Tooltip_NoWords"
check("OWN a key with no words is not shown", facts(own) == nil)
own.tip = "A long text a mod wrote on its thing: it says more than one line of the card can hold."
p = facts(own)
check("OWN a long text wraps", count(p) == 1 and p.groups[1].rows[1].wrap == true)
own.tip = nil
check("OWN none: the card as before", facts(own) == nil)
local pan = thing("Pan"); pan.tip = "Tooltip_Burn"; pan.script = { getTooltip = function() return "Tooltip_Burn" end }
check("OWN the game's item with the game's text: as before", facts(pan) == nil)
pan.tip = "Written by a mod"
check("OWN the game's item with a mod's text", rowOf(facts(pan), "Written by a mod") ~= nil)
pan.tip = "Tooltip_Fishing_TooSmallForSlicing"
check("OWN the game's small fish: as before", facts(pan) == nil)
own.tip = "Tooltip_Burn"
after(function(self) self.tooltip:DrawText("f", "Keep dry", 5, 100, 1, 1, 1, 1) end)
check("OWN a mod that lists it again: once", count(facts(own)) == 2)
SAFE = true
check("OWN safe mode: off", facts(own) == nil)
SAFE = false

-- TWICE
PANEL = function() return { title = "Facts", groups = { { key = "macros", rows = { { label = "Calories", value = "90" } } } } } end
FP.addSource("late", function() return { { label = "Iron", value = "4" } } end)
check("TWICE the tooltip's rows are asked last", FP._sources.list[#FP._sources.list].id == "tooltip")
after(function(self)
    local t = self.tooltip
    t:DrawText("f", "Pear", 5, 90, 1, 1, 1, 1)
    t:DrawText("f", "Calories: 90", 5, 100, 1, 1, 1, 1)
    t:DrawText("f", "+4  Iron", 5, 110, 1, 1, 1, 1)
    t:DrawText("f", "Condition: 8", 5, 120, 1, 1, 1, 1)
    t:DrawText("f", "Weight:", 5, 130, 1, 1, 1, 1)
    t:DrawText("f", "0.2", 50, 130, 1, 1, 1, 1)
    t:DrawText("f", "+2  Zinc", 5, 140, 1, 1, 1, 1)
    t:DrawText("f", "+2  Zinc", 5, 150, 1, 1, 1, 1)
end)
p = facts(thing("Pear"))
check("TWICE only what the card doesn't say", p and #p.groups == 3 and count(p) == 3, p and count(p))
r = rowOf(p, "Zinc")
check("TWICE the figure before its name", r and r.value == "+2" and p.groups[3].source == "tooltip")
FP._sources.list = { FP._sources.byId.tooltip }
PANEL = nil
-- a mod that draws the whole tooltip over again with a line of its own under a game's word (Plysken's batteries)
after(function(self)
    self.tooltip:DrawText("f", "Weight: 8", 5, 100, 1, 1, 1, 1)
    self.tooltip:DrawText("f", "Condition: 8", 5, 114, 1, 1, 1, 1)
    self.tooltip:DrawText("f", "Capacity: 399 / 400", 5, 128, 1, 1, 1, 1)
end)
local cell = thing("CarBattery")
p = facts(cell)
check("TWICE Capacity of a thing that holds nothing is the mod's own", p and count(p) == 1 and rowOf(p, "Capacity"), p and count(p))
cell._is = { InventoryContainer = true }
check("TWICE a bag's Capacity is the game's", facts(cell) == nil)
-- one game label alone is the mod's own line
after(function(self)
    self.tooltip:DrawText("f", "Condition: 8", 5, 120, 1, 1, 1, 1)
    self.tooltip:DrawText("f", "Pollen: 2", 5, 134, 1, 1, 1, 1)
end)
p = facts(apple)
check("TWICE one game label alone is the mod's own", rowOf(p, "Condition") and rowOf(p, "Pollen"))
local bat = thing("Bat"); bat._is = { HandWeapon = true }
p = facts(bat)
check("TWICE but not a weapon's condition, which the card has", not rowOf(p, "Condition") and rowOf(p, "Pollen"))

-- CLEAN
local ok = true
for name, idx in pairs({ tip = TipIdx, ui = UIElementIdx, layout = LayoutIdx, item = LayoutItemIdx }) do
    for k, f in pairs(idx) do if not JAVA[f] then ok = name .. "." .. k end end
end
check("CLEAN every swapped method is the game's again", ok == true, ok)
local other = ISToolTipInv:new(nil); other:instantiate()
after(function(self)
    other:drawText("elsewhere", 1, 1, 1, 1, 1, 1)
    self:drawText("mine", 5, 100, 1, 1, 1, 1)
end)
p = facts(apple)
check("CLEAN another window's draw passes through, and is no row", #DRAWN == 1 and count(p) == 1, #DRAWN)
-- a mod that patches the class for good during a render (Armor Makes Sense): its patch stays
local amsTip
after(function(self)
    local idx = getmetatable(self.item).__index
    if not amsTip then
        local orig = idx.DoTooltip
        amsTip = function(it, tip) return orig(it, tip) end
        idx.DoTooltip = amsTip
    end
end)
facts(apple)
check("CLEAN a patch a mod puts in for good stays", ThingIdx.DoTooltip == amsTip)
ThingIdx.DoTooltip = function() end; JAVA[ThingIdx.DoTooltip] = true
-- a mod that replaces a drawing method while it is swapped: the mod's stays, and nothing loops
local modDraw
after(function(self)
    local idx = getmetatable(self.javaObject).__index
    if not modDraw then
        local orig = idx.DrawTextRight
        modDraw = function(...) return orig(...) end
        idx.DrawTextRight = modDraw
    end
    self:drawText("still read", 5, 100, 1, 1, 1, 1)
end)
facts(apple)
check("CLEAN a mod's own drawing method stays", UIElementIdx.DrawTextRight == modDraw)
p = facts(apple)
DRAWN = {}
other.javaObject:DrawTextRight("f", "x")
check("CLEAN and still draws, no loop", rowOf(p, "still read") and #DRAWN == 1)

-- BEAT
after(function(self) self:drawText("One", 5, 100, 1, 1, 1, 1) end)
NOW = NOW + 20000
R._reads = 0
for _ = 1, 8 do FP.factsFor(apple, 0); NOW = NOW + 100 end
check("BEAT one reading inside a second", R._reads == 1, R._reads)
NOW = NOW + 300
FP.factsFor(apple, 0)
check("BEAT another after it", R._reads == 2, R._reads)
FP.factsFor(thing("Plum"), 0)
check("BEAT another item at once", R._reads == 3, R._reads)
FP.factsFor(apple, 0)
check("BEAT two open cards: the first one's reading still stands", R._reads == 3, R._reads)
after(function(self) NOW = NOW + 20; self:drawText("Slow", 5, 100, 1, 1, 1, 1) end)
NOW = NOW + 1000   -- (the apple's own reading is kept beside the plum's since Dec 22 2026: past its second)
FP.factsFor(apple, 0)
R._reads = 0
for _ = 1, 30 do FP.factsFor(apple, 0); NOW = NOW + 100 end
check("BEAT a 20 ms reading waits four seconds", R._reads == 0, R._reads)
NOW = NOW + 1200
FP.factsFor(apple, 0)
check("BEAT and is made again after it", R._reads == 1, R._reads)
ISContextMenu.instance.visibleCheck = true
p = facts(apple)
check("BEAT a menu open: the rows stand, nothing read", R._reads == 1 and rowOf(p, "Slow") ~= nil)
check("BEAT a menu open, a new item: no rows yet", FP.factsFor(thing("Fig"), 0) == nil and R._reads == 1)
ISContextMenu.instance.visibleCheck = false
SAFE = true
check("BEAT safe mode: off", facts(apple) == nil)
SAFE = false

-- ERROR (last: it ends the readings)
PANEL = function() return { title = "Facts", groups = { { rows = { { label = "Calories", value = "90" } } } } } end
LISTENER = function(tip, layout)
    local it = layout:addItem(); it:setLabel("Kills", 1, 1, 1, 1); it:setValue("3", 1, 1, 1, 1)
    error("the mod's own mistake")
end
mod(starlit)
local gunTip2 = GunIdx.DoTooltip
p = facts(gun("Pistol"))
check("ERROR the card keeps its panel and what was read before it", rowOf(p, "Calories") and rowOf(p, "Kills"))
check("ERROR said once in the console", #LOGS == 1, #LOGS)
check("ERROR a one-render patch left behind is taken out", GunIdx.DoTooltip == gunTip2)
facts(gun("Pistol"))
R._reads = 0
p = facts(gun("Pistol"))
check("ERROR not tried a third time on that kind of item", R._reads == 0 and count(p) == 1)
for i = 1, 8 do facts(gun("Gun" .. i)) end
check("ERROR six in all and it stops", R._reads == 4, R._reads)
ok = true
for _, idx in pairs({ TipIdx, LayoutIdx, LayoutItemIdx }) do
    for k, f in pairs(idx) do if not JAVA[f] then ok = k end end
end
check("ERROR every swapped method is the game's again", ok == true, ok)

-- FRAME: the tooltip itself, in ZeD's box (Overrides/Tooltip.lua)
do
    local BOOT
    Events = { OnGameBoot = { Add = function(f) BOOT = f end } }
    local ink = { r = 1, g = 1, b = 1, a = 1 }
    ZeD.T = { base = ink, surf1 = ink, borderS = ink, textSec = ink, accentText = ink }
    ZeD.Atoms = { drawHardShadow = function() end, frame = function() end }
    noMods()
    local seenBorder
    local border = ISUIElement.drawRectBorder
    ISUIElement.drawRectBorder = function(self, x, y, w, h, a) DRAWN[#DRAWN + 1] = "border " .. tostring(a) end
    ISToolTipInv.drawRectBorder = function(self, x, y, w, h, a, ...)
        seenBorder = w .. "x" .. h
        ISUIElement.drawRectBorder(self, x, y, w, h, a, ...)
    end
    ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
    assert(loadfile(CDIR .. "Overrides/Tooltip.lua"))()
    BOOT()
    local tip = ISToolTipInv:new(apple)
    tip:instantiate()
    DRAWN = {}
    tip:render()
    check("FRAME a mod that measures by the border hears it", seenBorder == "50x100", seenBorder)
    local n = 0
    for _, d in ipairs(DRAWN) do if string.find(d, "border", 1, true) and d ~= "border 0" then n = n + 1 end end
    check("FRAME and the game's own border is not seen", n == 0, n)
    ISUIElement.drawRectBorder, ISToolTipInv.drawRectBorder = border, nil
end

print("item_tip_rows_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
