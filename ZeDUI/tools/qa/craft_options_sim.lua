-- ZeDUI/tools/qa/craft_options_sim.lua  (Dec 13 2026, Build)
-- A mod's crafting choices at the foot of the Craft tab's recipe: the real ZeD_CraftOptions.lua with ModSupport/CraftOutputDestination.lua
-- and ModSupport/ZoneCrafting.lua, against stand-ins for the two mods, and the pieces of CraftingCore.lua they use
-- (the start guards, the starters, the card's scroll), cut from the real file.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/craft_options_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]craft_options_sim%.lua$", "")
local Z = ROOT .. "42/media/lua/client/ZeD/"
local checks, failed_ = 0, 0
local function ok(c, name, d)
    checks = checks + 1
    if not c then failed_ = failed_ + 1; io.write("FAIL " .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "") .. "\n") end
end
local realPrint, PRINTED = print, {}
print = function(...) PRINTED[#PRINTED + 1] = tostring((...)) end
local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local CCS = slurp(Z .. "CraftingCore.lua")
local function cut(a, b)
    local i = assert(CCS:find(a, 1, true), a)
    return CCS:sub(i, assert(CCS:find(b, i, true), b) - 1)
end

require = function() end
local ACTIVE, NOW = {}, 1000
getActivatedMods = function() return { size = function() return #ACTIVE end, get = function(_, i) return ACTIVE[i + 1] end } end
getModInfoByID = function() return { getName = function() return "Zone Crafting" end } end
getTimestampMs = function() return NOW end
local EN = { UI_CraftOutput_Label = "Output", UI_CraftOutput_Character = "Character", UI_CraftOutput_Ground = "Ground", UI_CraftOutput_Tip = "Where finished craft items are placed.",
    UI_ZoneCrafting_Enable = "Enable", UI_ZoneCrafting_OutputLocation = "Output location:", UI_ZoneCrafting_OutputInventory = "Inventory",
    UI_ZoneCrafting_OutputFloor = "Floor", UI_ZoneCrafting_DropWhenFull = "Drop output if inventory is full", UI_ZoneCrafting_ShowStatusMessages = "Show activity messages" }
getText = function(k) return EN[k] or k end

local DRAWN, MOUSE = {}, { -1, -1 }
local INK = { r = 1, g = 1, b = 1, a = 1 }
local CH = 7
ZeD = { uiSound = function() end, Help = { set = function(_, t) DRAWN.help = t end },
    TM = { MeasureStringX = function(_, _, s) return #s * CH end },
    Focus = { mark = function(_, x, y) DRAWN.mark = y; return true end },
    Popups = { opts = function(_, k) return { key = k } end, shownAt = function(k, _, closer) DRAWN.popup = { k, closer } end } }
ZeD.T = setmetatable({ px = function(v) return v end, fontF2 = "f2", fontF2H = 16, checkboxSz = 12, selectionA = 0.3, disabledAlpha = 0.4, sp = { scrollbarW = 10 } }, { __index = function() return INK end })
ZeD.Atoms = {
    wrapText = function(s, _, w)
        local out, line = {}, ""
        for word in s:gmatch("%S+") do
            local t = line == "" and word or (line .. " " .. word)
            if #t * CH > w and line ~= "" then out[#out + 1] = line; line = word else line = t end
        end
        out[#out + 1] = line
        return out
    end,
    truncateText = function(s, _, w) if #s * CH <= w then return s end return s:sub(1, math.max(0, math.floor(w / CH) - 3)) .. "..." end,
    mouseIn = function(_, x, y, w, h) return MOUSE[1] >= x and MOUSE[1] < x + w and MOUSE[2] >= y and MOUSE[2] < y + h end,
    drawHardShadow = function() end, drawTriangleUp = function() DRAWN.up = true end, drawTriangleDown = function() DRAWN.down = true end,
    drawCheckbox = function(_, x, y, on, _, dis) DRAWN[#DRAWN + 1] = { k = "check", x = x, y = y, on = on, dis = dis or false } end,
}
ZeD.Molecules = { drawCategoryRow = function(_, x, y, w, label, n, open, o) DRAWN[#DRAWN + 1] = { k = "head", s = label, y = y, open = open, focus = o.focus } end }
ZeD.Stations = { drawSelect = function(_, x, y, w, h, l, v, _, f, _, dis) DRAWN[#DRAWN + 1] = { k = "select", s = v, x = x, y = y, w = w, h = h, focus = f, dis = dis or false } end }
local PANEL = { drawText = function(_, s, x, y) DRAWN[#DRAWN + 1] = { k = "text", s = s, x = x, y = y } end, drawRect = function() end,
    drawRectBorder = function() end, setStencilRect = function() end, clearStencilRect = function() end }
local function find(k, s) for _, d in ipairs(DRAWN) do if d.k == k and (s == nil or d.s == s) then return d end end end
local function countK(k) local n = 0; for _, d in ipairs(DRAWN) do if d.k == k then n = n + 1 end end return n end

-- the pieces of CraftingCore
local prepped = {}
ZeD.CraftingCore = { ROW_H = 24, countOnDone = function(a) a.counted = true end,
    trackCraftActions = function(win, list) win.tracked = win.tracked or {}; for _, a in ipairs(list) do win.tracked[#win.tracked + 1] = a end end,
    prepCraftAction = function(a) prepped[#prepped + 1] = a end }
local CC = ZeD.CraftingCore
assert(loadstring("local CC = ZeD.CraftingCore\n" .. cut("CC.startGuards = CC.startGuards or {}", "--- Queues the kept inputs CC.moveCraftInputs moved")
    .. cut("function CC.cardFollow(state, el)", "-- The craft card's progress band (the director's call 2"), "@CraftingCore pieces"))()

dofile(Z .. "ZeD_CraftOptions.lua")
local CO = ZeD.CraftOptions
local CFG = { prefix = "craft" }
local inv = { name = "inventory" }
local PL = { getPlayerNum = function() return 0 end, getInventory = function() return inv end }
local function state() return { zones = {} } end
local S = state()
local function draw(st, w)
    DRAWN = {}
    st.zones = {}
    local h = CO.height(st, CFG, PL, w or 240)
    local y = h > 0 and CO.draw(PANEL, 0, 100, w or 240, st, MOUSE[1], MOUSE[2]) or 100
    if st._optOpen then CO.drawList(PANEL, { playerNum = 0 }, st, 0, st.bottom or 500) end
    return h, y - 100
end
local function zone(st, id) for _, z in ipairs(st.zones) do if z.id == id then return z end end end

ok(draw(S) == 0 and #S.zones == 0, "no mod: nothing on the card")
dofile(Z .. "ModSupport/CraftOutputDestination.lua")
dofile(Z .. "ModSupport/ZoneCrafting.lua")
ok(#CO.sources == 0 and #CC.startGuards == 0 and #CC.starters == 0, "the mods off: nothing added")

-- ---------------------------------------------------------------- Craft Output Destination
local REACH = { { kind = "inventory", label = "Character", container = inv }, { kind = "ground", label = "Ground" },
    { kind = "container", label = "Duffel Bag", itemId = 7, ref = { type = "bag", itemId = 7 }, container = { 1 } },
    { kind = "container", label = "Wooden Crate", ref = { type = "world", x = 1, y = 2, z = 0, index = 0 }, container = { 2 } } }
local sel, sets, builds = { kind = "inventory" }, 0, 0
CraftOutputDestination = { buildDestinationList = function() builds = builds + 1; local t = {}; for i, d in ipairs(REACH) do t[i] = d end return t end,
    getSelection = function() return sel end,
    setSelection = function(_, kind, container, itemId, label, ref) sets = sets + 1; sel = { kind = kind, container = container, itemId = itemId, label = label, ref = ref } end,
    stampAction = function(a) a.codKind = sel.kind end }
ACTIVE = { "\\CraftOutputDestination" }
dofile(Z .. "ModSupport/CraftOutputDestination.lua")
local h, drew = draw(S)
ok(h > 0 and h == drew, "the height asked is the height drawn", h .. "/" .. drew)
ok(find("text", "Output") and find("select", "Character"), "Output: Character")
local b = find("select")
ok(b.x + b.w <= 240 and b.x > 24 + 6 * CH, "the box is right of its words, inside the card")
draw(S); draw(S)
ok(builds == 1, "the places are read once a second, not each frame", builds)
CO.press(S, zone(S, "CraftOutputDestination:output"))
draw(S)
local g = S._optGeo
ok(g and g.y == b.y + b.h and g.vis == 4 and find("text", "Wooden Crate"), "a press opens the list under its box")
ok(DRAWN.popup and DRAWN.popup[1] == "craft:opt", "the pop-up guard knows it")
ok(CO.listClick(S, g.x + 5, g.y + 3 * g.rowH + 2) and sel.label == "Wooden Crate" and sel.ref.x == 1 and not S._optOpen, "a choice is the mod's, and the list shuts", sel.label)
ok(S._gpReturnTo == "opt:CraftOutputDestination:output", "the controller goes back to the box")
draw(S)
ok(find("select", "Wooden Crate"), "the box says it")
CO.press(S, zone(S, "CraftOutputDestination:output")); draw(S)
ok(CO.listClick(S, 1, 1) == true and not S._optOpen and sel.label == "Wooden Crate", "a press outside shuts it, taken, nothing chosen")
S.bottom = 150
CO.press(S, zone(S, "CraftOutputDestination:output")); draw(S)
ok(S._optGeo.y + S._optGeo.h == b.y, "no room under: the list opens over the box")
S.bottom = nil
CO.close(S)
-- the controller
CO.press(S, zone(S, "CraftOutputDestination:output")); draw(S)
local els = CO.listStops(S)
ok(#els == 4 and els._focusIdx == 4 and els._menuRows, "the controller lands on the choice")
els[3].onActivate()
ok(sel.itemId == 7 and not S._optOpen, "A picks")
CO.press(S, zone(S, "CraftOutputDestination:output")); draw(S)
ok(CO.listStops(S)[1].onCancel() == true and not S._optOpen and sel.itemId == 7, "B shuts it")
-- the bag left behind
table.remove(REACH, 3)
NOW = NOW + 2000
draw(S)
ok(find("select", "Character") and sel.itemId == 7, "a bag left behind reads Character, the mod's choice kept till the craft")
CC.guardRefuses(PL, { getRecipeData = function() return nil end })
ok(sel.kind == "inventory", "the craft then goes to the character, as in the mod's window", sel.kind)
sel = { kind = "container", label = "Wooden Crate", ref = { type = "world", x = 1, y = 2, z = 0, index = 0 }, container = { "old" } }
ok(not CC.guardRefuses(PL, { getRecipeData = function() return nil end }) and sel.container == REACH[3].container, "a place in reach is set afresh, nothing refused")
local a = {}
CC.prepCraftAction(a, PL, "x", "y")
ok(prepped[#prepped] == a and a.codKind == "container", "each queued craft is stamped with the place")
-- a long list
for i = 1, 30 do REACH[#REACH + 1] = { kind = "container", label = "Shelf " .. i, ref = { type = "world", x = 9, y = i, z = 0, index = 0 }, container = { i } } end
NOW = NOW + 2000; draw(S)
CO.press(S, zone(S, "CraftOutputDestination:output")); draw(S)
ok(S._optGeo.vis == 10 and DRAWN.down and not DRAWN.up, "33 places: ten rows and the arrow down")
CO.wheel(S, 1); CO.wheel(S, 1); draw(S)
ok(S._optOff == 2 and DRAWN.up, "the wheel scrolls it")
els = CO.listStops(S)
els[33].onFocus(); draw(S)
ok(S._optOff == 23 and find("text", "Shelf 30"), "the controller scrolls to the last", S._optOff)
S.selectedGone = true
S._modOpts = nil; S._optBox = nil
CO.drawList(PANEL, {}, S, 0, 500)
ok(not S._optOpen, "the recipe shut: the list shuts")
while #REACH > 3 do table.remove(REACH) end
-- the mod breaks
local keepBuild = CraftOutputDestination.buildDestinationList
CraftOutputDestination.buildDestinationList = function() error("broken") end
for i = 1, 5 do NOW = NOW + 2000; draw(S) end
local said = 0
for _, p in ipairs(PRINTED) do if p:find("broken", 1, true) then said = said + 1 end end
ok(said == 1 and draw(S) == 0, "a mod that breaks: said once, its choices left off", said)
CraftOutputDestination.buildDestinationList = keepBuild

-- ---------------------------------------------------------------- Zone Crafting
local SET = { enabled = true, outputLocation = "inventory", dropOutputWhenFull = true, showStatusMessages = true }
HomeInventoryZoneCrafting = { Settings = { get = function() return SET end, set = function(_, _, v) for k, x in pairs(v) do SET[k] = x end end } }
local ZONE = nil
HomeInventory = { Manager = { getZonePlayerIsIn = function() return ZONE end } }
local QUEUE, STARTED = {}, nil
ISTimedActionQueue = { getTimedActionQueue = function() return { queue = QUEUE } end }
ISWidgetHandCraftControl = { startHandcraft = function(self)
    STARTED = self
    QUEUE = { { transfer = 1 }, { transfer = 2 }, { startCraft = function() QUEUE[#QUEUE + 1] = { craftRecipe = "r" }; QUEUE[#QUEUE + 1] = { craftRecipe = "r" } end } }
end }
CO.sources = {}
ACTIVE = { "home_inventory_zone_crafting" }
dofile(Z .. "ModSupport/ZoneCrafting.lua")
S = state()
h, drew = draw(S)
ok(h == drew and find("head", "Zone Crafting"), "its section, named for the mod", h .. "/" .. drew)
ok(countK("check") == 3 and find("text", "Output location") and find("select", "Inventory"), "its four options, without the colon")
local ZID = "home_inventory_zone_crafting"
CO.press(S, zone(S, ZID .. ":says"))
ok(SET.showStatusMessages == false and SET.enabled and SET.dropOutputWhenFull, "a check changes one setting and leaves the rest")
draw(S); CO.press(S, zone(S, ZID .. ":where")); draw(S)
CO.listClick(S, S._optGeo.x + 2, S._optGeo.y + S._optGeo.rowH + 2); draw(S)
ok(SET.outputLocation == "floor" and find("select", "Floor"), "Output location: Floor")
ok(not zone(S, ZID .. ":drop"), "on the floor nothing is dropped: that one is gray")
CO.press(S, zone(S, ZID .. ":enable")); draw(S)
ok(not SET.enabled and find("select").dis and not zone(S, ZID .. ":where") and zone(S, ZID .. ":enable"), "off: the rest is gray, Enable is not")
CO.press(S, zone(S, ZID .. ":enable"))
CO.fold(S, ZID)
h, drew = draw(S)
ok(h == drew and countK("check") == 0 and zone(S, ZID).type == "modOptHead", "folded: the head alone")
CO.fold(S, ZID)
local narrow = draw(S, 160)
ok(narrow > draw(S, 240), "a narrow card wraps the long words")
local before = CO.key(S)
CO.press(S, zone(S, ZID .. ":where"))
ok(CO.key(S) ~= before, "the controller's stops are laid out again when the list opens")
CO.close(S)

-- the start
local shelf = { isInCharacterInventory = function() return false end }
local bag = { isInCharacterInventory = function() return true end }
local IN = { bag, bag }
local MANUAL = {}
local LOGIC = { setManualSelectInputs = function(_, v) MANUAL.on = v end, autoPopulateInputs = function() MANUAL.filled = MANUAL.on end, getRecipeData = function() return { getAllInputItems = function() return { size = function() return #IN end, get = function(_, i) return { getContainer = function() return IN[i + 1] end } end } end } end }
local win = {}
ok(not CC.startedByMod(win, PL, LOGIC, 2, "r", "k"), "outside a zone: ZeD's own start")
ZONE = { name = "Home" }
ok(not CC.startedByMod(win, PL, LOGIC, 2, "r", "k"), "everything on the character: ZeD's own start")
IN[2] = shelf
SET.enabled = false
ok(not CC.startedByMod(win, PL, LOGIC, 2, "r", "k"), "switched off: ZeD's own start")
SET.enabled = true
ok(CC.startedByMod(win, PL, LOGIC, 2, "r", "k") and STARTED.craftTimes == 2 and STARTED.logic == LOGIC, "something on a shelf: the mod's start, with the amount")
ok(MANUAL.on == true and MANUAL.filled == true, "the logic is in manual select with its slots filled, as the game's craft window hands it on (QA, Dec 14)")
ok(#win.tracked == 1 and win.tracked[1].startCraft, "its last step is followed (the moves are not crafts)", #win.tracked)
win.tracked[1].startCraft()
ok(#win.tracked == 3 and win.tracked[2].counted and win.tracked[3].craftRecipe, "then the two crafts it makes", #win.tracked)
ISWidgetHandCraftControl.startHandcraft = function() error("no") end
ok(not CC.startedByMod(win, PL, LOGIC, 1, "r", "k"), "the mod's start breaks: ZeD's own")

-- ---------------------------------------------------------------- the card's scroll and the wiring
local pos
local st = { _cardGeo = { y = 100, h = 200, total = 500 }, cardScroll = { scrollPos = 0, setScrollPos = function(s, v) pos = v; s.scrollPos = v end } }
CC.cardFollow(st, { y = 150, h = 20 }); ok(pos == nil, "a stop in view: no scroll")
CC.cardFollow(st, { y = 400, h = 20 }); ok(math.floor(pos * 300) == 120, "a stop below: just into view", pos and pos * 300)
CC.cardFollow(st, { y = 60, h = 20 }); ok(math.floor(pos * 300) == 80, "a stop above: back up", pos and pos * 300)
local card = cut("function CC.renderCraftCard(", "--- Scrolls the recipe card just enough")
ok(card:find("CO.height(state, config, playerObj, w)", 1, true) and card:find("+ optsH +", 1, true) and card:find("CO.draw(panel, x, curY, contentW, state, mx, my)", 1, true), "the card asks, measures and draws")
local TAB = slurp(Z .. "CraftingTab.lua")
local at = TAB:find("CC.startedByMod(win, playerObj, checkLogic, qty", 1, true)
ok(at and TAB:find("then back, moved = CC.moveCraftInputs", at, true), "the Craft tab asks the mods before it moves anything")

print = realPrint
print(string.format("craft_options_sim: %d checks, %d failed", checks, failed_))
os.exit(failed_ == 0 and 0 or 1)
