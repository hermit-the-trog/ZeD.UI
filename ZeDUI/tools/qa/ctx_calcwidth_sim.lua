--- ZeDUI/tools/qa/ctx_calcwidth_sim.lua  (Dec 21 2026, the hitch hunt)
--- A menu's width while it fills. The game works a menu's width out again after every row it adds and measures all
--- the rows each time; through ZeD's text manager a blow torch's 1,200 recipe rows stopped the game for 1.7 s. ZeD's
--- calcWidth (Overrides/ContextMenu.lua) measures a row once. This runs the real file on a stub of the game's menu:
--- the width is the game's own at every step, whatever is done to the rows, and the measures stay few.
--- Run from the repo root:   lua51 ZeDUI/tools/qa/ctx_calcwidth_sim.lua         (expects "0 failed")
--- Last line: "ctx_calcwidth_sim: N checks, M failed"; exit 1 when any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]ctx_calcwidth_sim%.lua$", "")
local LUA = (os.getenv("ZEDSIM_ZL") or (ROOT .. "42/media/lua/")) .. "client/ZeD/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(s) print("-- " .. s) end
local noop = function() end
require = function() end

-- the text manager: a letter is 7 wide in font "S", 9 in font "L"; every measure counted
local MEASURES = 0
local TM = {}
function TM:MeasureStringX(font, str) MEASURES = MEASURES + 1; return #tostring(str) * (font == "L" and 9 or 7) end
getTextManager = function() return TM end

-- the game's calcWidth (ISContextMenu.lua, 42.23), word for word
local function gameCalcWidth(self)
    local maxWidth = 0
    for _, k in ipairs(self.options) do
        local w = getTextManager():MeasureStringX(self.font, k.name)
        if (w > maxWidth) then
            maxWidth = w
        end
    end
    local iconSize = self.itemHgt - 12
    local iconShiftX = 2
    local textForIconShift = iconSize + iconShiftX * 2 + 2
    return math.max(textForIconShift + maxWidth + 24 + getTextManager():MeasureStringX(self.font, ">") + 4, 100)
end

local safe, epoch = false, 1
local function load(calc)
    ISContextMenu = { get = noop, clear = noop, prerender = noop, render = noop, calcWidth = calc }
    ISContextMenu.__index = ISContextMenu
    ISWorldObjectContextMenu = { createMenu = noop }
    ISInventoryPaneContextMenu = { createMenu = noop }
    ZeD = { Safe = { on = function() return safe end }, Text = { measureEpoch = function() return epoch end } }
    assert(loadfile(LUA .. "Overrides/ContextMenu.lua"))()
end
local function newMenu()
    return setmetatable({ options = {}, numOptions = 1, font = "S", itemHgt = 30 }, ISContextMenu)
end
local function add(m, name)
    local o = { name = name }
    m.options[m.numOptions] = o
    m.numOptions = m.numOptions + 1
    return o
end
-- the width ZeD answers against the game's own for the same rows, and the measures ZeD's took
local function same(m)
    local want = gameCalcWidth(m)
    local before = MEASURES
    local got = m:calcWidth()
    return got == want, MEASURES - before, tostring(got) .. " for " .. tostring(want)
end

-- ---------------------------------------------------------------------------
section("a menu filling: the game's width at every row, each row measured once")
-- ---------------------------------------------------------------------------
load(gameCalcWidth)
check("ZeD's calcWidth is in place", ISContextMenu.calcWidth ~= gameCalcWidth)
do
    local m = newMenu()
    local ok0, _, d0 = same(m)
    check("an empty menu: the game's least width", ok0 and m:calcWidth() == 100, d0)
    local allSame, total, worst = true, 0, 0
    for i = 1, 1200 do
        add(m, string.rep("x", (i * 37) % 61 + 1) .. i)
        local ok, n, d = same(m)
        if not ok and allSame then allSame = false; check("row " .. i .. ": the game's width", false, d) end
        total = total + n
        if n > worst then worst = n end
    end
    check("1,200 rows added one by one: the game's width after each", allSame)
    check("1,200 rows: a few measures a row, not all the rows again", worst <= 3 and total <= 1200 * 3, worst .. " at most, " .. total .. " in all")

    -- ---------------------------------------------------------------------------
    section("anything but a row at the end: the game's width still")
    -- ---------------------------------------------------------------------------
    table.insert(m.options, 1, { name = string.rep("W", 90) }); m.numOptions = m.numOptions + 1
    local ok, n, d = same(m)
    check("a row put on top (the widest now)", ok, d)
    check("  ... every row measured again", n >= 1201, n)
    table.remove(m.options, 1); m.numOptions = m.numOptions - 1
    ok, n, d = same(m)
    check("that row taken out again", ok, d)
    table.insert(m.options, 600, { name = string.rep("M", 80) }); m.numOptions = m.numOptions + 1
    ok, n, d = same(m)
    check("a row put in the middle", ok, d)
    table.remove(m.options, 600); m.numOptions = m.numOptions - 1
    ok, n, d = same(m)
    check("a row taken out of the middle", ok, d)
    m.options[#m.options] = nil; m.numOptions = m.numOptions - 1
    add(m, string.rep("Z", 70))
    ok, n, d = same(m)
    check("the last row swapped for another", ok, d)
    m.options[#m.options] = nil; m.numOptions = m.numOptions - 1
    ok, n, d = same(m)
    check("the last row (the widest) taken off", ok, d)
    m.font = "L"
    ok, n, d = same(m)
    check("another font", ok, d)
    epoch = 2
    ok, n, d = same(m)
    check("the kept measures started over (a theme, a text size)", ok and n >= 1200, d .. ", " .. n .. " measures")
    add(m, "after")
    ok, n, d = same(m)
    check("  ... and a row after that is one row again", ok and n <= 3, d .. ", " .. n .. " measures")
    -- the game's removeOptionByName works no width out, and its next row is the table of the one taken out
    local gone = m.options[#m.options]
    m.options[#m.options] = nil; m.numOptions = m.numOptions - 1
    gone.name = string.rep("Q", 95)
    m.options[m.numOptions] = gone; m.numOptions = m.numOptions + 1
    ok, n, d = same(m)
    check("the last row taken out by name and its table back under a wider name", ok, d)
    local firstRow = m.options[1]
    firstRow.name = string.rep("F", 99)
    m.options[#m.options] = nil; m.numOptions = m.numOptions - 1
    ok, n, d = same(m)
    check("the first row renamed, a row taken off", ok, d)
    m.options, m.numOptions = {}, 1
    add(m, "fresh")
    ok, n, d = same(m)
    check("the menu cleared (a new options table) and one row", ok, d)
    for i = #m.options, 1, -1 do m.options[i] = nil end
    m.numOptions = 1
    ok, n, d = same(m)
    check("the menu emptied in place", ok, d)
    add(m, "one"); add(m, "two, the wider")
    ok, n, d = same(m)
    check("two rows added between two calls", ok, d)

    -- ---------------------------------------------------------------------------
    section("where ZeD's does not run")
    -- ---------------------------------------------------------------------------
    epoch = nil
    add(m, "while the fonts load")
    ok, n, d = same(m)
    check("the measures not kept yet (fonts loading): the game's, every row", ok and n == #m.options + 1, d .. ", " .. tostring(n))
    epoch = 3
    safe = true
    add(m, "safe mode")
    ok, n, d = same(m)
    check("safe mode: the game's, every row", ok and n == #m.options + 1, d .. ", " .. tostring(n))
    safe = false
    local two = newMenu()
    add(two, "a"); add(m, "one more, wider than a")
    local okA = same(two)
    local okB = same(m)
    check("two menus keep their own widest", okA and okB)
end

-- ---------------------------------------------------------------------------
section("a mod's own calcWidth")
-- ---------------------------------------------------------------------------
do
    -- a mod that makes every menu 40 wider, wrapped around the game's before ZeD loaded
    load(function(self) return gameCalcWidth(self) + 40 end)
    local m = newMenu()
    local all = true
    for i = 1, 50 do
        add(m, string.rep("y", (i * 13) % 29 + 1))
        local want = gameCalcWidth(m) + 40
        if m:calcWidth() ~= want then all = false end
    end
    check("the mod's wider menu is kept at every row", all)
    -- a mod whose calcWidth counts on numOptions (ZeD's one-row view of the menu makes it throw): its own answer
    load(function(self)
        local w = 0
        for i = 1, self.numOptions - 1 do w = math.max(w, #self.options[i].name) end
        return w
    end)
    local m2 = newMenu()
    add(m2, "abc"); add(m2, "abcdefgh"); add(m2, "ab")
    local ok, w = pcall(m2.calcWidth, m2)
    check("a mod's calcWidth that cannot read the one-row view: asked the whole menu instead", ok and w == 8, w)
end

-- ---------------------------------------------------------------------------
section("the file loads where the game's menu has no calcWidth (older sims' stubs)")
-- ---------------------------------------------------------------------------
do
    local ok, err = pcall(load, nil)
    check("no calcWidth: nothing put in its place, nothing thrown", ok and ISContextMenu.calcWidth == nil, err)
end

print(string.format("ctx_calcwidth_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
