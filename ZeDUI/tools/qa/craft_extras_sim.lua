-- ZeDUI/tools/qa/craft_extras_sim.lua  (1.2, Dec 10 2026): what other mods add to the game's crafting window, on ZeD's
-- Craft and Build tabs (ZeD_CraftExtras.lua, ModSupport/ToolPriority.lua), no game running. Runs the real files with
-- ZeD_StepAside.lua's ownerOfFn and RecipeIndex.lua's RI.visible, against stand-in mods written here:
--   Slot    a button added to the recipe header (The Shortcut's kind)
--   Hider   recipes taken out of the game's list after it is set (Practice Crafting Skills', dane's Library's kind)
--   Feeder  the list's feed replaced (Realistic Recipes' kind)
--   Pallet  ingredients from a pallet, with the mod's own start (Useful Pallets' kind)
--   Batch   a batch that reuses its crucible (Break Big Rocks' kind)
--   twisttool  a stand-in for Tool Priority's two globals
-- Run from the repo root:  lua51 ZeDUI/tools/qa/craft_extras_sim.lua
local ROOT = "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function ok(c, name, d)
    checks = checks + 1
    if not c then failed = failed + 1; io.write("FAIL " .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "") .. "\n") end
end
local realPrint, PRINTED = print, {}
print = function(...) PRINTED[#PRINTED + 1] = tostring((...)) end
local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local function between(src, a, b)
    local i = assert(src:find(a, 1, true), a)
    local j = assert(src:find(b, i, true), b)
    return src:sub(i, j - 1)
end
local function count(s) local n = 0; for _, p in ipairs(PRINTED) do if p:find(s, 1, true) then n = n + 1 end end; return n end

local TEX = {}
local function tex(name) local u = newproxy(); TEX[u] = name; return u end
local function jlist(t)
    return { _t = t, size = function(s) return #s._t end, get = function(s, i) return s._t[i + 1] end,
             add = function(s, v) s._t[#s._t + 1] = v end }
end
local function recipe(name, xp, tools)
    return { name = name, getName = function(s) return s.name end, getTranslationName = function(s) return s.name end,
        needToBeLearn = function() return false end, getOnAddToMenu = function() return nil end,
        isAnySurfaceCraft = function() return false end,
        getRequiredSkillCount = function() return 0 end, tools = tools or 0,
        getXPAwardCount = function() return xp and #xp or 0 end,
        getXPAward = function(_, i) local a = xp[i + 1]
            return { getAmount = function() return a[2] end, getPerk = function() return { getName = function() return a[1] end } end } end }
end
local SPEAR, ROPE, AXE = recipe("Spear", { { "Carving", 5 }, { "Maintenance", 1.5 } }), recipe("Rope"), recipe("Axe", nil, 2)
local ALL = jlist({ SPEAR, ROPE, AXE, recipe("A"), recipe("B") })

local function modFn(id, src) return assert(loadstring("return " .. src, "@C:/Z/mods/" .. id .. "/42/media/lua/client/x.lua"))() end
local function gameFn(src) return assert(loadstring("return " .. src, "@E:/Game/media/lua/client/Entity/x.lua"))() end
local ACTIVE, MADE, DRAWN, PL
local function pl(n) return { getPlayerNum = function() return n end, getKnownRecipes = function() return jlist({}) end } end

local function fresh(active, withMod)
    ACTIVE, MADE, DRAWN, PRINTED, PL = active, 0, {}, {}, { pl(0), pl(1) }
    require = function() end
    instanceof = function(v, c) if c == "Texture" then return TEX[v] ~= nil end return c == "LuaClosure" end
    getFilenameOfClosure = function(fn) return (debug.getinfo(fn, "S").source:gsub("^@", "")) end
    getActivatedMods = function() return jlist(ACTIVE) end
    getModInfoByID = function(id)
        id = id:gsub("^\\", "")
        return { getDir = function() return "C:/Z/mods/" .. id end, getName = function() return id .. " name" end, getId = function() return id end }
    end
    getFileReader, getFileWriter = function() end, function() end
    getTimestampMs = function() return 1000 end
    getText, getTextOrNull = function(k) return k end, function(k) return k end
    local gs = {}
    Events = { OnGameStart = { Add = function(f) gs[#gs + 1] = f end, fire = function() for _, f in ipairs(gs) do f() end end },
               OnTick = { Add = function() end, Remove = function() end }, OnMainMenuEnter = { Add = function() end } }
    ScriptManager = { instance = { getAllCraftRecipes = function() return ALL end } }
    CraftRecipeManager = { queryRecipes = function() return ALL end }
    ArrayList = { new = function() return jlist({}) end }
    -- the game's header: its favorite button, then whatever a mod's createChildren adds
    ISWidgetTitleHeader = { createChildren = gameFn("function(self) self.favouritesIcon = { Type = 'ISButton', ID = 1, onclick = function() end }; self.children[1] = self.favouritesIcon; assert(not self.player) end"), n = 0 }
    function ISWidgetTitleHeader:new(x, y, w, h, r, p, logic)
        MADE = MADE + 1
        return setmetatable({ recipe = r, player = p, children = {} }, { __index = ISWidgetTitleHeader })
    end
    function ISWidgetTitleHeader:initialise() end
    function ISWidgetTitleHeader:instantiate() self:createChildren() end
    ISHandCraftPanel = { refreshRecipeList = gameFn([[function(self, force)
        if self:updateContainers(force) then
            if self.recipeQuery then self.logic:setRecipes(CraftRecipeManager.queryRecipes(self.recipeQuery))
            else self.logic:setRecipes(self.craftBench:getRecipes()) end
            if self.seeAllRecipe then self.logic:setRecipes(ScriptManager.instance:getAllCraftRecipes()) end
        end
    end]]) }
    ZeD = { tr = function(k, a, b) if k == "UI_ZeD_Halo_XP" then return a .. " +" .. b .. " XP" end return k end, logOnce = function() error("a mod's error went to ZeD.logOnce (safe mode)") end }
    ZeD.T = { px = function(v) return v end, buttonH = 22, fontF5 = 1, fontF2 = 2, sp = { scrollbarW = 10 }, textSec = { r = 1, g = 1, b = 1, a = 1 } }
    ZeD.TM = { getFontHeight = function() return 10 end }
    ZeD.Atoms = { wrapText = function(s) return { s } end, mouseIn = function() return false end }
    ZeD.Molecules = {
        buttonW = function(s) return #s * 8 end,
        drawButton = function(_, x, y, w, h, label, _, _, _, o) DRAWN[#DRAWN + 1] = { label = label, x = x, y = y, focus = o.focus, help = o.help } end,
        drawIconButton = function(_, x, y, h, icon, o) DRAWN[#DRAWN + 1] = { icon = TEX[icon], x = x, y = y, hint = o.hint, focus = o.focus } end }
    if withMod then withMod() end
    for _, f in ipairs({ "ZeD_StepAside.lua", "ZeD_CraftExtras.lua", "RecipeIndex.lua" }) do assert(loadfile(ROOT .. f))() end
    Events.OnGameStart.fire()
    return ZeD.CraftExtras
end
local PANEL = { drawText = function(_, s, x, y) DRAWN[#DRAWN + 1] = { text = s, x = x, y = y } end }
local function draw(CX, r, prefix, w, st, ro)
    st = st or {}
    st.zones = {}
    DRAWN = {}
    local entry = { recipe = r }
    local config = { prefix = prefix, readOnly = ro }
    local h = CX.cardH(st, config, entry, PL[1], w or 240)
    if h > 0 then CX.drawCard(PANEL, 0, 0, st, config) end
    return h, st
end

-- none
local CX = fresh({ "ZeD_UI", "Other" })
local h, st = draw(CX, SPEAR, "craft")
ok(h == 0 and #st.zones == 0 and MADE == 0 and st._modBtnN == 0, "no mod: the card is as it was, no header made")
ok(ZeD.RecipeIndex.visible(PL[1], ROPE, "craft"), "no mod: nothing hidden")

-- a button on the header
local ADDED
local function slotMod()
    ADDED = {}
    ICON = { add = tex("add"), remove = tex("remove") }
    local old = ISWidgetTitleHeader.createChildren
    local make = modFn("Slot", [[function(old, ICON, ADDED) return function(self)
        old(self)
        self.shortcut = { Type = "ISButton", ID = 2, title = "", onClickArgs = {}, target = self, buttonTexture = ICON.add, joypadTexture = ICON.add }
        self.shortcut.onclick = function(t)
            if t.recipe.name == "Axe" then error("slot broke") end
            ADDED[#ADDED + 1] = t.recipe.name .. tostring(t.player ~= nil)
            t.shortcut.buttonTexture = ICON.remove
        end
        self.children[2] = self.shortcut
        self.children[3] = { Type = "ISLabel", ID = 3 }
    end end]])
    ISWidgetTitleHeader.createChildren = make(old, ICON, ADDED)
end
CX = fresh({ "ZeD_UI", "Slot" }, slotMod)
h, st = draw(CX, SPEAR, "craft")
ok(h > 0 and #st.zones == 1 and st.zones[1].type == "modBtn", "a mod's header button: one on ZeD's card", #st.zones)
ok(DRAWN[1] and DRAWN[1].icon == "add" and DRAWN[1].hint == "Slot name", "its own picture, the mod's name as the hint", DRAWN[1] and DRAWN[1].hint)
ok(st._modBtnN == 1, "the pad's stops are keyed on it")
draw(CX, SPEAR, "craft", 240, st)
ok(MADE == 1, "the header is made once a recipe", MADE)
CX.press(st.zones[1].btn)
ok(ADDED[1] == "Speartrue", "a press presses the mod's own button, the player on its header", ADDED[1])
draw(CX, SPEAR, "craft", 240, st)
ok(DRAWN[1].icon == "remove", "its picture after")
draw(CX, SPEAR, "craft", 240, { _gpFocusedId = "craft:modBtn:1" })
ok(DRAWN[1].focus == true, "the pad's mark")
h, st = draw(CX, ROPE, "build")
ok(#st.zones == 1 and MADE == 2, "the Build tab's card too")
h = draw(CX, SPEAR, "jrecipe", 240, nil, true)
ok(h == 0, "not on the Journal's list")
for _ = 1, 4 do h, st = draw(CX, AXE, "craft"); CX.press(st.zones[1] and st.zones[1].btn) end
ok(count("slot broke") == 1, "a button that errors: said once", count("slot broke"))
h = draw(CX, ROPE, "craft")
ok(h == 0, "after three errors that mod is left alone")

-- a header that cannot be made
CX = fresh({ "ZeD_UI", "Bad" }, function() ISWidgetTitleHeader.createChildren = modFn("Bad", "function() error('header broke') end") end)
for _, r in ipairs({ SPEAR, ROPE, AXE, SPEAR, ROPE }) do h = draw(CX, r, "craft") end
ok(h == 0 and MADE == 3 and count("header broke") == 1, "a header that errors: three tries, said once, the card as it was", MADE)

-- two buttons, titled, on a narrow card
CX = fresh({ "ZeD_UI", "Two" }, function()
    ISWidgetTitleHeader.createChildren = modFn("Two", [[function(self)
        for i = 1, 2 do self.children[i] = { Type = "ISButton", ID = 10 - i, title = i == 1 and "Second one" or "The first one", onclick = function() end, enable = i == 1 } end
    end]])
end)
h, st = draw(CX, SPEAR, "craft", 150)
ok(#DRAWN == 2 and DRAWN[1].label == "The first one" and DRAWN[2].y > DRAWN[1].y, "titled buttons by their words, wrapped on a narrow card, in the mod's order")
local ran = false
st.zones[1].btn.press = function() ran = true end
CX.press(st.zones[1].btn)
ok(not ran, "a grayed button does nothing")

-- XP
CX = fresh({ "ZeD_UI", "\\CraftingXPDisplay" })
h = draw(CX, SPEAR, "craft")
ok(h > 0 and DRAWN[1].text == "Carving +5 XP, Maintenance +1.5 XP", "an XP mod on: the recipe's XP on the card", DRAWN[1] and DRAWN[1].text)
ok(draw(CX, ROPE, "craft") == 0, "none for a recipe that gives none")

-- hidden recipes
local function hider(id, wrap) return function()
    ISHandCraftPanel.refreshRecipeList = modFn(id, wrap)(ISHandCraftPanel.refreshRecipeList)
end end
CX = fresh({ "ZeD_UI", "Hider" }, hider("Hider", [[function(old) return function(self, force)
    old(self, force)
    local out = ArrayList.new()
    local l = self.logic:getRecipeList():getAllRecipes()
    for i = 0, l:size() - 1 do if l:get(i):getName() ~= "Rope" then out:add(l:get(i)) end end
    self.logic:setRecipes(out)
    self:somethingOfItsOwn()
end end]]))
ok(not ZeD.RecipeIndex.visible(PL[1], ROPE, "craft"), "a recipe a mod filters out is not listed")
ok(ZeD.RecipeIndex.visible(PL[1], SPEAR, "craft"), "the rest are")
CX = fresh({ "ZeD_UI", "Feeder" }, hider("Feeder", [[function(old) return function(self, force)
    if not self:updateContainers(force) then return end
    local out, l = ArrayList.new(), self.craftBench:getRecipes()
    for i = 0, l:size() - 1 do if l:get(i):getName() ~= "Axe" then out:add(l:get(i)) end end
    self.logic:setRecipes(out)
end end]]))
ok(not ZeD.RecipeIndex.visible(PL[1], AXE, "craft") and ZeD.RecipeIndex.visible(PL[2], ROPE, "craft"), "and with the list's feed replaced")
CX = fresh({ "ZeD_UI", "Empty" }, hider("Empty", "function(old) return function(self) old(self, true); self.logic:setRecipes(ArrayList.new()) end end"))
ok(ZeD.RecipeIndex.visible(PL[1], ROPE, "craft"), "a hook that empties the list hides nothing")

-- Tool Priority
local OPENED
local function toolMod()
    TWF_ToolPriority = { IsExcludedRecipe = function() return false end, GetToolInputs = function(r) local t = {}; for i = 1, r.tools do t[i] = i end; return t end }
    TWF_ToolPriorityWindow = { open = function(p, l) OPENED = { p, l } end }
end
CX = fresh({ "ZeD_UI", "twisttool" }, toolMod)
ZeD.CraftingCore = { craftSurface = function() end, craftContainers = function() return {} end }
ZeD.CraftingTab = { startCheck = function(p, bench, cont, r) return true, 1, { recipe = r } end }
assert(loadfile(ROOT .. "ModSupport/ToolPriority.lua"))()
h, st = draw(CX, AXE, "craft")
ok(#st.zones == 1 and DRAWN[1].label == "UI_TWF_TP_Button", "Tool Priority's button on a recipe with tools")
CX.press(st.zones[1].btn)
ok(OPENED and OPENED[1] == PL[1] and OPENED[2].recipe == AXE, "it opens the mod's window on that recipe")
ok(draw(CX, SPEAR, "craft") == 0 and draw(CX, AXE, "build") == 0, "none without tools, none for a build")

-- ingredients and the start: CX.containers / most / start, with startCraft's startByMod and CC.countContainers cut out
-- of the real tab
local tabSrc, coreSrc = slurp(ROOT .. "CraftingTab.lua"), slurp(ROOT .. "CraftingCore.lua")
local TAB = between(tabSrc, "local function startByMod(", "--- Craft (the band's button")
local COUNT = between(coreSrc, "function CC.countContainers(", "--- Vanilla's craft window")
local function craftGame()
    ISHandCraftPanel = { updateContainers = gameFn("function(self) return self.logic:setContainers(REAL) end") }
    ISEntityUI = { HandcraftStartMultiple = gameFn("function(p, l, force, qty) local t = {} for i = 1, qty do t[i] = { craftRecipe = l.recipe, kind = 'game' } end return t end"),
        WalkToEntity = function() return WALKS end }
    ISWidgetHandCraftControl = { onButtonClick = gameFn("function(self, b) if self.buttonCraft and b == self.buttonCraft then error('no') end if b == self.buttonMax then self:setCraftQuantity(self.logic:getMost()) end end") }
end
REAL = { "bags" }
local QUEUE, TRACKED, BACK, COUNTED
local function tab(mk)
    QUEUE, TRACKED, BACK, COUNTED, WALKS = {}, nil, nil, 0, true
    local C = { craftContainers = function() return REAL end, moveCraftInputs = function() return { "kept" }, { "kept", "used" } end,
        returnCraftInputs = function(_, l) BACK = #l end, countOnDone = function() COUNTED = COUNTED + 1 end,
        trackCraftActions = function(w, l, n) TRACKED = #l .. " " .. n end }
    assert(loadstring("local CC = ...\n" .. COUNT .. between(coreSrc, "function CC.isFar(", "--- What a batch made after a walk")
        .. between(coreSrc, "function CC.fetchAndWalk(", "-- ------") .. between(coreSrc, "function CC.sayRefused(", "--- The reason in the game's words")))(C)
    ZeD.tr = function(k) return k end
    ISHandcraftAction = { start = function() end }
    ISTimedActionQueue = { add = function(a) QUEUE[#QUEUE + 1] = a.kind end }
    ZeD.CraftingTab = { startCheck = mk }
    return C, assert(loadstring("local CC = ...\n" .. TAB .. "\nreturn startByMod"))(C)
end
local function logic(most) return { recipe = SPEAR, getPlayer = function() return PL[1] end, getMost = function() return most end } end
local entry = { recipe = SPEAR, allowBatch = true }
local function st() return { selected = "Spear", qty = 3 } end

CX = fresh({ "ZeD_UI" }, craftGame)
local C, byMod = tab(function() return true, 5, logic(5) end)
ok(C.countContainers(PL[1], "craft") == REAL and CX.most(logic(9), 2) == 2, "no such mod: the bags, and the most as it was")
ok(byMod({}, st(), PL[1], nil, nil, entry, 1) == false and #QUEUE == 0, "and a refused craft stays refused")

local PALLET = { "bags", "pallet" }
PILE = PALLET
CX = fresh({ "ZeD_UI", "Pallet" }, function()
    craftGame()
    local old = ISHandCraftPanel.updateContainers
    ISHandCraftPanel.updateContainers = modFn("Pallet", "function(self, f) local keep = REAL; REAL = PILE; local ok, r = pcall(OLD, self, f); REAL = keep; if not ok then error(r) end return r end")
    OLD = old
    ISEntityUI.HandcraftStartMultiple = modFn("Pallet", "function(p, l, force, qty) return { { kind = 'take' }, { kind = 'craft', craftRecipe = l.recipe } } end")
end)
local asked
C, byMod = tab(function(_, _, cs) asked = cs; return cs == PALLET, 3, logic(3) end)
ok(C.countContainers(PL[1], "craft") == PALLET and REAL[2] == nil, "the Craft tab counts the pallet")
ok(C.countContainers(PL[1], "build") == REAL, "the Build tab does not")
local state = st()
ok(byMod({}, state, PL[1], nil, nil, entry, 3) == true and asked == PALLET, "a craft the bags cannot make is the mod's to start")
ok(table.concat(QUEUE, ",") == "take,craft" and TRACKED == "2 Spear" and COUNTED == 1 and BACK == 1 and state.qty == 1,
    "its actions are queued and watched, one craft counted, the kept inputs go back", table.concat(QUEUE, ",") .. " " .. tostring(TRACKED))
ok(byMod({}, st(), PL[1], nil, nil, entry, 4) == false, "more than it makes is refused")
C, byMod = tab(function() return true, 3, logic(3) end)
WALKS = false
ok(byMod({}, st(), PL[1], { obj = {} }, nil, entry, 1) == false and #QUEUE == 0 and BACK == 2, "no way to the bench: nothing queued, all go back")
ISHandCraftPanel.updateContainers = modFn("Pallet", "function() error('theirs') end")
ok(C.countContainers(PL[1], "craft") == REAL and C.countContainers(PL[1], "craft") == REAL and count("theirs") == 1, "its error: the bags, said once")

CX = fresh({ "ZeD_UI", "Batch" }, function()
    craftGame()
    OLD = ISWidgetHandCraftControl.onButtonClick
    ISWidgetHandCraftControl.onButtonClick = modFn("Batch", "function(self, b) if b == self.buttonMax and self.logic.crucible then if self.entryBox:getInternalText() ~= '7' then self:setCraftQuantity(7) end return end return OLD(self, b) end")
    OLDM = ISEntityUI.HandcraftStartMultiple
    ISEntityUI.HandcraftStartMultiple = modFn("Batch", "function(...) return OLDM(...) end")
end)
local smelt = logic(1); smelt.crucible = true
ok(CX.most(smelt, 1) == 7 and CX.most(logic(4), 4) == 4, "the mod's Max for its recipe, the game's for another")
C, byMod = tab(function() return true, 1, smelt end)
ok(byMod({}, st(), PL[1], nil, nil, entry, 7) == true and #QUEUE == 7 and COUNTED == 7, "a batch past the game's count is queued", #QUEUE)
ok(tabSrc:find("if startByMod(win, state, playerObj, bench, surface, entry, qty) then return end", 1, true)
    and tabSrc:find("chk.most = CX.most(logic, chk.most)", 1, true), "the tab asks")

-- a mod's own sort (Better Crafting's: CC.addSort, ModSupport/EURY_CRAFTING.lua)
do
    fresh({ "\\EURY_CRAFTING" }, false)
    ZeD = ZeD or {}
    ZeD.tr = function(k) return k end
    getSpecificPlayer = function(n) return PL[n + 1] end
    local C = { showMode = function() return "all" end }
    ZeD.CraftingCore = C
    local whole = slurp(ROOT .. "CraftingCore.lua")
    assert(loadstring("local CC = ...\nlocal SHOW_LABEL = {}\nlocal STATUS_RANK = { craftable = 0, missing = 2, locked = 3 }\n"
        .. between(whole, "local SORT_FULL = {", "-- The label of a choice in a mode list") .. between(whole, "function CC.filterAndSort(", "-- RENDERING"), "=cc"))(C)
    ok(#C.popModes("sort", {}) == 4, "sort: the four without a mod")
    local clock = 1000
    getTimestampMs = function() return clock end
    getTextOrNull = function(k) return k == "IGUI_BetterCrafting_BestXPGain" and "Best XP Gain" or nil end
    local real, mult, asks = require, 1, 0
    require = function(p)
        if p == "EURY_CRAFTING/CraftingXP" then
            return { getRecipeXPAwards = function(r) return r.xp end,
                getEffectiveXP = function(_, perk, n) asks = asks + 1; return n * (perk == "Cooking" and mult or 1) end }
        end
    end
    assert(loadfile(ROOT .. "ModSupport/EURY_CRAFTING.lua"))()
    local m = C.popModes("sort", {})
    ok(#m == 5 and m[5].label == "Best XP Gain", "sort: the mod's is last, in its own words", m[5] and m[5].label)
    ok(#C.popModes("sort", { readOnly = true }) == 3, "sort: not in the Journal's list")
    local function row(n, status, xp) return { status = status, hasSkill = true, learned = true, entry = { name = n, displayName = n, category = "x", inputDefs = {}, outputDefs = {}, recipe = { xp = xp } } } end
    local data = { recipes = { row("a", "craftable", {}), row("b", "missing", { { perk = "Cooking", amount = 90 } }),
        row("c", "craftable", { { perk = "Cooking", amount = 5 } }), row("d", "craftable", { { perk = "Carving", amount = 2 }, { perk = "Cooking", amount = 8 } }), row("e", "locked", {}) } }
    local function names(sort)
        local l, s = C.filterAndSort(data, { sort = sort, pins = {} }, {}), ""
        for _, r in ipairs(l) do s = s .. r.entry.name end
        return s
    end
    ok(names("bestxp") == "dcabe", "sort: the most XP first, what can be made first", names("bestxp"))
    ok(names("craftable") == "acdbe", "sort: the others as ever", names("craftable"))
    local before = asks
    names("bestxp")
    ok(asks == before, "sort: the mod is not asked again at once")
    mult, clock = 0.1, 7000
    ok(names("bestxp") == "dcabe" and asks > before, "sort: and again after five seconds", names("bestxp"))
    ok(names("gone") == "abcde", "sort: one that is gone is the names' order", names("gone"))
    C.addSort("bad", function() return "Bad" end, function() error("mod") end)
    ok(pcall(names, "bad") and pcall(names, "bad") and names("bad") == "abcde", "sort: a mod's that fails", names("bad"))
    require = real
    fresh({}, false)
    local n = #C.popModes("sort", {})
    assert(loadfile(ROOT .. "ModSupport/EURY_CRAFTING.lua"))()
    ok(#C.popModes("sort", {}) == n, "sort: no mod, no file")
end

-- the wiring: the card, the click, the pad
local CC = slurp(ROOT .. "CraftingCore.lua")
local card = between(CC, "function CC.renderCraftCard(", "\nend\n")
ok(card:find("CX.cardH(state, config, entry, playerObj, w)", 1, true) and card:find("CX.drawCard(panel, x, curY + extraY, state, config)", 1, true), "the card asks and draws")
ok(CC:find('elseif zone.type == "modBtn" then\n                ZeD.CraftExtras.press(zone.btn)', 1, true), "the click")
ok(CC:find('id = prefix .. ":modBtn:" .. tostring(z.id)', 1, true), "the pad's stop")
ok(slurp(ROOT .. "ZeD_WorldWindow.lua"):find("tostring(stk._modBtnN)", 1, true), "the pad's stops follow")

print = realPrint
print("craft_extras_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed == 0 and 0 or 1)
