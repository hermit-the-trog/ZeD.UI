-- ZeD-UI/42/media/lua/client/ZeD/ZeD_QuickWheel.lua
-- ============================================================================
-- QUICK USE: THE EVERYDAY "PICK ONE OF THE THINGS I CARRY" ACTIONS. Client;
-- a data module with no UI of its own. The Character wheel on the
-- controller's D-pad Left (ZeD_DpadWheels.lua) reads its lists and its wound
-- test, so an action that needs an item picked has a way in beside the
-- context menu.
--
-- The lists, each shown only when there is something to pick:
--   Eat          food that feeds you (spoiling soonest first; rotten last)
--   Drink        water and drinks (vanilla's thirst-sized sip from water)
--   Smoke        cigarettes and the like (when there is a flame to light them)
--   Take pills   pill bottles
--   Read         books, magazines, comics (not when it is too dark)
-- and the wound test (Q.hurt: bleeding, or an injury with no bandage on it).
-- A list holds one entry per kind (the best of it, "x3" when there are more).
-- Every pick runs vanilla's own context-menu verb (ISInventoryPaneContextMenu:
-- eat / drink / take pill / read), with its rules: items come out of bags
-- first, masks come off, lighters are found.
-- The groups can also go on vanilla's own D-pad Right wheel (Q.addGroups,
-- Q.openGroup: a slice per group, and Treat wounds opening the Health tab when
-- a wound wants seeing to; picking a group fills the same wheel with its items
-- and a Back slice, the way vanilla's emote wheel opens its groups), but that
-- wheel is ZeD's World wheel now and this file adds nothing to it.
-- ============================================================================

require "ISUI/ISDPadWheels"
require "ISUI/ISInventoryPaneContextMenu"
require "ZeD/Tr"

ZeD = ZeD or {}
ZeD.QuickWheel = ZeD.QuickWheel or {}
local Q = ZeD.QuickWheel

local MAX_ITEMS = 8
local BACK_TEX = "media/ui/emotes/back.png"

local function _safe(fn, default) local ok, v = pcall(fn); if ok and v ~= nil then return v end; return default end

-- everything the character carries: the main inventory and the bags in it / worn
local function carried(playerObj)
    local out = {}
    local function scan(container, depth)
        local items = container and _safe(function() return container:getItems() end, nil)
        if not items then return end
        for i = 0, items:size() - 1 do
            local it = items:get(i)
            out[#out + 1] = it
            if depth < 2 and instanceof(it, "InventoryContainer") then scan(_safe(function() return it:getInventory() end, nil), depth + 1) end
        end
    end
    scan(playerObj:getInventory(), 0)
    return out
end

-- ---------------------------------------------------------------------------
-- what counts (vanilla's own tests, ISInventoryPaneContextMenu.createMenu)
-- ---------------------------------------------------------------------------
local DRINK = nil
local function drinkWord() DRINK = DRINK or getText("ContextMenu_Drink"); return DRINK end

local function isSmokable(it) return _safe(function() return it:hasTag(ItemTag.SMOKABLE) end, false) end
-- what the Smoke action can take: a smokable that is food, as the game's own Smoke row is
-- (another smokable thing would go to the game's eat action and break its duration)
local function isSmoke(it)
    return isSmokable(it) and _safe(function() return instanceof(it, "Food") end, false)
end

-- the game's double-click test for food (vanilla ISInventoryPane 990-995): never burnt food, food the
-- character knows is poison, or raw food the game marks dangerous uncooked (raw chicken) (QA K1-3)
local function unsafeFood(it, playerObj)
    if _safe(function() return it:isBurnt() end, false) then return true end
    if playerObj and _safe(function() return playerObj:isKnownPoison(it) end, false) then return true end
    return _safe(function() return it:isbDangerousUncooked() and not it:isCooked() end, false)
end

-- fluid the character knows is tainted (the game's own word for it: bleach, or tainted water when the
-- sandbox shows it); the game's double-click never drinks it (vanilla ISInventoryPane 1039, 1063) (QA K1-3)
local function knownTainted(it)
    -- (QA K1 review: most things have no fluid container; the bare call threw for every food, pill or book in a
    -- quick list, and the game logs a throw inside pcall under -debug)
    return _safe(function()
        local fc = it.getFluidContainer and it:getFluidContainer()
        return fc ~= nil and fc:isTaintedStatusKnown() == true
    end, false)
end

local function isFood(it, playerObj)
    if _safe(function() return it:getCategory() end, "") ~= "Food" then return false end
    if unsafeFood(it, playerObj) then return false end   -- (QA K1-3)
    if isSmokable(it) then return false end
    if _safe(function() return it:getScriptItem():isCantEat() and not it:getScriptItem():getOpeningRecipe() end, false) then return false end
    local opt = _safe(function() return it:getCustomMenuOption() end, nil)
    if opt and opt ~= getText("ContextMenu_Eat") then return false end   -- (a drink in a carton says Drink)
    return _safe(function() return it:getHungChange() < 0 end, false) or _safe(function() return it:getOpeningRecipe() ~= nil end, false)
end

local function isFoodDrink(it, playerObj)
    return _safe(function() return it:getCategory() end, "") == "Food" and not isSmokable(it)
        and not unsafeFood(it, playerObj)   -- (QA K1-3)
        and _safe(function() return it:getCustomMenuOption() end, nil) == drinkWord()
end

local function isWater(it) return _safe(function() return it:isWaterSource() and it:getFluidContainer():getAmount() > 0 end, false) end

local function isBeverage(it)
    if isWater(it) then return false end
    return _safe(function()
        local fc = it:getFluidContainer()
        if not fc or fc:isEmpty() or fc:isMultiTileMoveable() then return false end
        local fl = fc:getPrimaryFluid()
        return fl ~= nil and fl:isCategory(FluidCategory.Beverage)
    end, false)
end

local function isPills(it)
    return _safe(function() return it:hasTag(ItemTag.CONSUMABLE) end, false) and instanceof(it, "DrainableComboItem")
end

local function isReadable(it)
    if _safe(function() return it:getCategory() end, "") ~= "Literature" then return false end
    if _safe(function() return it:canBeWrite() end, false) then return false end
    if _safe(function() return it:getModData().printMedia end, nil) then return false end
    return true
end

-- a flame for a smoke (vanilla's test in doEatOption)
local function notEmpty(item) return not instanceof(item, "DrainableComboItem") or item:getCurrentUsesFloat() > 0 end   -- (vanilla's predicateNotEmpty is local to its file)
local function canLight(playerObj, it)
    if _safe(function() return playerObj:getVehicle() and playerObj:getVehicle():canLightSmoke(playerObj) end, false) then return true end
    if _safe(function() return ISInventoryPaneContextMenu.hasOpenFlame(playerObj) end, false) then return true end
    local list = _safe(function() return it:getRequireInHandOrInventory() end, nil)
    if not list then return true end
    for i = 0, list:size() - 1 do
        local ft = moduleDotType(it:getModule(), list:get(i))
        if _safe(function() return playerObj:getInventory():getFirstTypeEvalRecurse(ft, notEmpty) end, nil) then return true end
    end
    return false
end

-- one entry per kind of item: the best instance and how many there are
local function byKind(list, better)
    local kinds, order = {}, {}
    for _, it in ipairs(list) do
        local ft = _safe(function() return it:getFullType() end, tostring(it))
        if knownTainted(it) then ft = ft .. "|tainted" end   -- (a known-tainted bottle never folds into clean ones, QA K1-3)
        local k = kinds[ft]
        if not k then k = { item = it, n = 0 }; kinds[ft] = k; order[#order + 1] = k end
        k.n = k.n + 1
        if better and better(it, k.item) then k.item = it end
    end
    return order
end

-- food: fresh before rotten, then whatever spoils soonest
local function spoilRank(it)
    if _safe(function() return it:isRotten() end, false) then return 1e9 end
    local off = _safe(function() return it:getOffAge() end, 1e8)
    local age = _safe(function() return it:getAge() end, 0)
    if off >= 1e6 then return 1e8 end
    return off - age
end

-- ---------------------------------------------------------------------------
-- the actions (vanilla's verbs)
-- ---------------------------------------------------------------------------
local function eat(playerObj, it)
    local pn = playerObj:getPlayerNum()
    local opening = nil
    local name = _safe(function() return it:getOpeningRecipe() end, nil)
    if name then
        opening = _safe(function() return getScriptManager():getCraftRecipe(name) end, nil)
        if opening then
            local ok = _safe(function()
                local logic = HandcraftLogic.new(playerObj, nil, nil)
                logic:setContainers(ISInventoryPaneContextMenu.getContainers(playerObj))
                logic:setRecipeFromContextClick(opening, it)
                return logic:canPerformCurrentRecipe()
            end, false)
            if not ok then opening = nil end
        end
    end
    ISInventoryPaneContextMenu.onEatItems({ it }, 1, pn, opening, opening and 100 or nil)
end

local function drink(playerObj, it)
    if isWater(it) then
        local thirst = _safe(function() return playerObj:getStats():get(CharacterStat.THIRST) end, 0.5)
        local amount = _safe(function() return it:getFluidContainer():getAmount() end, 1)
        local units = math.min(thirst * 2, amount)
        local percent = amount > 0 and math.max(0.05, units / amount) or 1
        -- vanilla's onDrinkForThirst, line for line, without its last line: on 42.21 that one hands
        -- ReturnItemToOriginalContainer an `item` the function never had, an error every time;
        -- putting the bottle back is ZeD_PutBack's when the player wants it
        ISInventoryPaneContextMenu.transferIfNeeded(playerObj, it)
        local mask = ISInventoryPaneContextMenu.getEatingMask(playerObj, true)
        ISTimedActionQueue.add(ISDrinkFromBottle:new(playerObj, it, percent))
        if mask then ISTimedActionQueue.add(ISWearClothing:new(playerObj, mask, 50)) end
    elseif isBeverage(it) then
        ISInventoryPaneContextMenu.onDrinkFluid(it, 1, playerObj)
    else
        ISInventoryPaneContextMenu.onEatItems({ it }, 1, playerObj:getPlayerNum())
    end
end

local function smoke(playerObj, it) ISInventoryPaneContextMenu.onEatItems({ it }, 1, playerObj:getPlayerNum()) end
local function pills(playerObj, it) ISInventoryPaneContextMenu.takePill(it, playerObj:getPlayerNum()) end
local function read(playerObj, it) ISInventoryPaneContextMenu.readItem(it, playerObj:getPlayerNum()) end

-- a wound that wants seeing to (bleeding, or an injury with no bandage on it)
local function hurt(playerObj)
    local bd = _safe(function() return playerObj:getBodyDamage() end, nil)
    local parts = bd and _safe(function() return bd:getBodyParts() end, nil)
    if not parts then return false end
    local KINDS = { "bleeding", "scratched", "deepWounded", "isCut", "bitten", "haveBullet", "haveGlass" }
    for i = 0, parts:size() - 1 do
        local p = parts:get(i)
        local wound = false
        for _, m in ipairs(KINDS) do   -- each asked on its own: one the build lacks must not hide the rest
            if _safe(function() return p[m](p) end, false) then wound = true; break end
        end
        if wound and not _safe(function() return p:bandaged() end, false) then return true end
    end
    return false
end

-- the Health tab in the Character window (the pair opens for the controller)
local function treat(playerObj)
    local pn = playerObj:getPlayerNum()
    if not ZeD.windowsFor(pn) then return end   -- (split-screen: ZeD's windows are the first player's)
    if not (ZeD_CharacterWindow and ZeD_CharacterWindow.ensureBothOpenForGamepad) then return end
    pcall(ZeD_CharacterWindow.ensureBothOpenForGamepad, pn)
    local tries = 0
    local function tick()
        tries = tries + 1
        local win = ZeD_CharacterWindow.getWindow and ZeD_CharacterWindow.getWindow(pn)   -- (this wheel's player's window)
        local strip = win and win._tabStripPanel
        local done = false
        if win and win._activeTab == "health" and win._drawerOpen then done = true
        elseif strip and strip._hitZones then
            for _, z in ipairs(strip._hitZones) do
                if z.id == "tab:health" then
                    -- (inside pcall, as the D-pad wheels' H.charTab: an error here would leave this running on every tick)
                    local ok, err = pcall(strip.onMouseDown, strip, z.x + 2, z.y + 2)
                    if not ok then ZeD.logOnce("wheel tab", err) end
                    done = true
                    break
                end
            end
        end
        if done or tries >= 30 then Events.OnTick.Remove(tick) end
    end
    Events.OnTick.Add(tick)
end

-- ---------------------------------------------------------------------------
-- the groups
-- ---------------------------------------------------------------------------
--- Is the character stuffed (the Well Fed moodle at level 3 or more)? Then the game lets nothing more be
--- eaten (its tooltip: Tooltip_CantEatMore).
function Q.tooFull(p) return _safe(function() return p:getMoodles():getMoodleLevel(MoodleType.FOOD_EATEN) >= 3 end, false) end
local GROUPS = {
    { id = "eat", label = "ContextMenu_Eat", test = isFood, act = eat,
      better = function(a, b) return spoilRank(a) < spoilRank(b) end, order = function(x, y) return spoilRank(x.item) < spoilRank(y.item) end,
      off = function(p) return Q.tooFull(p) end },
    { id = "drink", label = "ContextMenu_Drink", act = drink,
      test = function(it, p) return (isWater(it) or isBeverage(it) or isFoodDrink(it, p)) and not knownTainted(it) end,   -- (QA K1-3)
      order = function(x, y) return (isWater(x.item) and 0 or 1) < (isWater(y.item) and 0 or 1) end },
    { id = "smoke", label = "ContextMenu_Smoke", test = isSmoke, act = smoke, usable = canLight },
    { id = "pills", label = "ContextMenu_Take_pills", test = isPills, act = pills },
    { id = "read", label = "ContextMenu_Read", test = isReadable, act = read,
      off = function(p) return _safe(function() return p:tooDarkToRead() end, false) end },
}

--- A group's list for the player: { { item, n } }, one entry per kind (its best instance and how many), in the
--- group's order; empty while the group is off (too full to eat, too dark to read).
function Q.collect(playerObj, g)
    if g.off and g.off(playerObj) then return {} end
    local list = {}
    for _, it in ipairs(carried(playerObj)) do
        if g.test(it, playerObj) and (not g.usable or g.usable(playerObj, it)) then list[#list + 1] = it end
    end
    local kinds = byKind(list, g.better)
    if g.order then table.sort(kinds, g.order) end
    return kinds
end

--- Is there anything in the group for the player (the same answer as #Q.collect > 0)? It stops at the first one.
--- list: what he carries, when the caller has read it already (Q.carried). (Dec 22 2026: opening the Character wheel
--- sorted whole lists of food, drink and medicine out of everything carried only to ask whether they were empty)
function Q.any(playerObj, g, list)
    if g.off and g.off(playerObj) then return false end
    for _, it in ipairs(list or carried(playerObj)) do
        if g.test(it, playerObj) and (not g.usable or g.usable(playerObj, it)) then return true end
    end
    return false
end
Q.carried = carried

local function centre(menu, pn)
    menu:setX(getPlayerScreenLeft(pn) + getPlayerScreenWidth(pn) / 2 - menu:getWidth() / 2)
    menu:setY(getPlayerScreenTop(pn) + getPlayerScreenHeight(pn) / 2 - menu:getHeight() / 2)
end

-- a group's items on the wheel (vanilla's emote-group pattern: refill, show again)
function Q.openGroup(playerObj, gid)
    local pn = playerObj:getPlayerNum()
    local g
    for _, x in ipairs(GROUPS) do if x.id == gid then g = x end end
    if not g then return end
    local menu = getPlayerRadialMenu(pn)
    menu:clear()
    for i, k in ipairs(Q.collect(playerObj, g)) do
        if i > MAX_ITEMS then break end
        local name = _safe(function() return k.item:getDisplayName() end, "?")
        if k.n > 1 then name = name .. " (" .. k.n .. ")" end
        menu:addSlice(name, _safe(function() return k.item:getTex() end, nil), g.act, playerObj, k.item)
    end
    local jd = JoypadState.players[pn + 1]
    menu:addSlice(getText("IGUI_Emote_Back"), getTexture(BACK_TEX), ISDPadWheels.onDisplayRight, { player = pn, id = jd and jd.id or nil })
    centre(menu, pn)
    -- (split view: the wheel of player 2 to 4 draws in that player's own theme, PlayerTheme.lua)
    if ZeD.Theme and ZeD.Theme.adopt then ZeD.Theme.adopt(menu, pn or 0) end
    menu:addToUIManager()
    if JoypadState.players[pn + 1] then
        menu:setHideWhenButtonReleased(Joypad.DPadRight)
        setJoypadFocus(pn, menu)
        playerObj:setJoypadIgnoreAimUntilCentered(true)
    end
end

-- the groups that have something in them, added to vanilla's D-pad Right wheel
function Q.addGroups(menu, playerObj)
    for _, g in ipairs(GROUPS) do
        local kinds = Q.collect(playerObj, g)
        if #kinds > 0 then
            menu:addSlice(ZeD.tr(g.label), _safe(function() return kinds[1].item:getTex() end, nil), Q.openGroup, playerObj, g.id)
            local s = menu.slices and menu.slices[#menu.slices]
            if s then s._zedSub = true end   -- (the wheel marks it as opening more)
        end
    end
    if hurt(playerObj) then
        menu:addSlice(ZeD.tr("UI_ZeD_Wheel_TreatWounds"), getTexture("media/ui/Heart2_On.png"), treat, playerObj)
    end
end

--- A group by id ("eat", "drink", "smoke", "pills", "read"), for the Character wheel on D-pad Left
--- (ZeD_DpadWheels.lua); it reads the wound test, Q.hurt, beside them.
function Q.group(id)
    for _, g in ipairs(GROUPS) do if g.id == id then return g end end
    return nil
end
Q.hurt = hurt
Q.isWater = isWater
-- the eat and drink verbs, for the item card's Eat and Drink and the controller's held A (QA K1-2):
-- eat runs the opening recipe first (a sealed can opened, then eaten); drink sips water by thirst
Q.eat = eat
Q.drink = drink

-- ---------------------------------------------------------------------------
-- QUICK EAT, DRINK AND TREAT BY MOUSE (KISS #49): a click on the Hungry, Thirsty or a wound moodle (Bleeding,
-- Injured) opens the short list the pad's Character wheel shows for Eat, Drink or Medicine, the best pick first, as a
-- right-click menu at the pointer. The lists are the wheel's own (ZeD_DpadWheels: H.quick, C.medicine), so they keep
-- its safe rules: no raw meat or known poison, no tainted water, never a good bandage off (QA K1-1 to K1-3).
-- ZeD_Moodles.lua asks on a click; nil means not one of these, and the click goes on to the world.
-- ---------------------------------------------------------------------------
Q.MOODLE_LIST = { HUNGRY = "eat", THIRST = "drink", BLEEDING = "medicine", INJURED = "medicine" }

--- The list for a moodle key ("HUNGRY" ...): entries { name, detail, run, off }, the best first; nil: not one of these.
function Q.moodleList(playerObj, key)
    local D = ZeD.DpadWheels
    local what = Q.MOODLE_LIST[key]
    if not (what and D and D.H) then return nil end
    local pn = playerObj:getPlayerNum()
    if what ~= "medicine" then
        local list = D.H.quick(playerObj, what) or {}
        if #list == 0 then
            -- (the wheel's own reasons: "Can't eat more" when full, else nothing to eat or drink)
            local why = (what == "eat" and Q.tooFull and Q.tooFull(playerObj)) and getText("Tooltip_CantEatMore")
                or ZeD.tr(what == "eat" and "UI_ZeD_Wheel_NothingToEat" or "UI_ZeD_Wheel_NothingToDrink")
            return {}, why
        end
        return list
    end
    local list = (D.C and D.C.medicine and D.C.medicine(playerObj, pn)) or {}
    -- the pad's quick pick for Medicine first (the worst wound's treatment), as its chord takes it
    local best = D.C and D.C.medicinePick and D.C.medicinePick(playerObj, pn)
    if best then
        local out = { best }
        for _, e in ipairs(list) do if e ~= best and not (best.key and e.key == best.key and e.name == best.name) then out[#out + 1] = e end end
        list = out
    end
    return list
end

--- A click on moodle `key` for player pn at screen x, y: the menu, true when it was one of these moodles.
function Q.moodleMenu(pn, key, x, y)
    if not Q.MOODLE_LIST[key] then return false end
    local p = getSpecificPlayer(pn)
    if not p or p:isDead() then return false end
    if getGameSpeed and getGameSpeed() <= 0 then return false end   -- (paused: as the windows, nothing done)
    local list, why = Q.moodleList(p, key)
    if not list then return false end
    if #list == 0 then
        if why and HaloTextHelper then pcall(HaloTextHelper.addBadText, p, why) end
        return true
    end
    local ctx = ISContextMenu.get(pn, x, y)
    for _, e in ipairs(list) do
        local label = e.name or "?"
        if e.detail and e.detail ~= "" then label = label .. " | " .. tostring(e.detail) end
        local opt = ctx:addOption(label, p, function(pl) if e.run then e.run(pl, pn) end end)
        if e.off or not e.run then
            opt.notAvailable = true
            if e.off then
                local tip = ISToolTip:new()
                tip:initialise()
                tip.description = tostring(e.off)
                opt.toolTip = tip
            end
        end
    end
    return true
end
