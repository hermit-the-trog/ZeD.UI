-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/LifestyleHobbies.lua
-- ============================================================================
-- SUPPORT FOR LIFESTYLE: HOBBIES (mod id LifestyleHobbies, Workshop 3403870858). Client.
--
-- (Hermit, Dec 3 2026: "move on to unstable 1.0.18 ... in that we will be working on support for Lifestyles Hobbies
-- mod"; punch list 283.) QA's side by side (Dec 3 2026, 0.4.0.3 on 42.22.2, f49a4ec85;
-- qa/regression/2026-12-03_lifestyle_side_van.md and _zed.md) found its moodles, beauty icon, right-click rows, the
-- emote wheel's Ambitions slice and its skill group the same with ZeD as without. What differs is done here:
--   * The action bar. ZeD's bar names an action by its class, and every one of the mod's read WORKING; its
--     open-ended ones (practicing, dancing, meditating, the workbench) showed WORKING with the time so far. Each gets
--     words: ZeD's own (translated) where the game has the same kind of action, the rest in English, as the bar names
--     any mod's action that has no words of its own.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "LifestyleHobbies"

-- Is the mod on? An id from getActivatedMods() can carry a leading backslash.
local function modOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        local id = tostring(list:get(i)):gsub("^\\", "")
        if id == MOD_ID then return true end
    end
    return false
end
if not modOn() then return end

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local L = {}
ZeD.ModSupport.Lifestyle = L

-- ---------------------------------------------------------------------------
-- The action bar's words for the mod's actions
-- ---------------------------------------------------------------------------
-- ZeD's words for the game's action of the same kind (UI_ZeD_Act_<vanilla class>, in every language ZeD has)
L.SAME_AS = {
    CleanRoomAction = "ISCleanBlood", LSCleanObject = "ISCleanBlood", LSCRGF = "ISCleanBlood",
    LSFixAction = "ISFixAction", LSFixItemAction = "ISFixAction",
    LSAddFuelAction = "ISAddFuelAction",
    LSAddRemoveBattery = "ISDeviceBatteryAction",
    LSIWAddItems = "ISItemSlotAddAction",
    LSIWScrap = "ISDismantleAction",
    DiscoBallOn = "ISBBQToggle", DiscoBallOff = "ISBBQToggle", JukeboxOn = "ISBBQToggle", JukeboxOff = "ISBBQToggle",
    LSDFConnect = "ISConnectCarBatteryToChargerAction",
    LSCanvasPaintingAction = "ISPaintAction",
    LSCheckYourself = "ISMedicalCheckAction", LSCheckYourselfAP = "ISMedicalCheckAction",
    LSInvHarvesterAction = "ISHarvestPlantAction",
    LSSheetBookAction = "ISReadABook",
    LSInteractObject = "ISOpenCloseDoor", LSInvNeuralHatPress = "ISOpenCloseDoor",
}
-- the mod's own kinds of action, in English
L.WORDS = {
    PlayInstrumentTraining = "PRACTICING",
    PlayInstrumentActionNew = "PLAYING",
    PlayInstrumentVocal = "SINGING",
    PlayDJBoothAction = "DJING",
    PlayerIsDancingToMusic = "DANCING",
    DiscoBallPlay = "PICKING MUSIC", JukeboxPlay = "PICKING MUSIC",
    LSMeditateAction = "MEDITATING",
    LSYogaAction = "DOING YOGA",
    LSUseShower = "SHOWERING",
    LSUseTub = "BATHING",
    LSPrepareBath = "RUNNING A BATH",
    LSUseToilet = "USING THE TOILET", LSUseToiletGround = "RELIEVING YOURSELF",
    LSFlushToilet = "FLUSHING",
    LSUnclogToilet = "UNCLOGGING",
    LSBrushTeeth = "BRUSHING TEETH",
    LSClockWind = "WINDING THE CLOCK",
    LSApplyFrame = "FRAMING",
    LSCanvasAppraiseAction = "APPRAISING",
    LSSculptingAction = "SCULPTING", LSSculptingNewAction = "SCULPTING",
    LSFoodSynthesizer = "SYNTHESIZING",
    LSIWAction = "INVENTING",
    LSPlushiesTalk = "TALKING",
    LSFTAction = "HEARING YOUR FORTUNE",
}

-- the easel: a new canvas set on it, or the finished painting taken off
function L.canvasLabel(a)
    if a and a.savePainting then return "TAKING THE PAINTING" end
    return "SETTING UP THE EASEL"
end

ZeD.ActionBar = ZeD.ActionBar or {}
ZeD.ActionBar.modLabelKeys = ZeD.ActionBar.modLabelKeys or {}
local keys = ZeD.ActionBar.modLabelKeys
-- (each a function: the bar takes a string as the game's own translation key, and ZeD's words are ZeD.tr's)
for t, v in pairs(L.SAME_AS) do
    local key = "UI_ZeD_Act_" .. v
    keys[t] = function() return ZeD.tr(key) end
end
for t, w in pairs(L.WORDS) do keys[t] = function() return w end end
keys.LSCanvasAction = L.canvasLabel

-- ---------------------------------------------------------------------------
-- The Skills tab: a skill switched off in the sandbox is hidden, as the mod hides it in the game's Skills page
-- ---------------------------------------------------------------------------
-- (LSSOSkills.lua: its five skills, each with a sandbox switch on the Lifestyle page, on by default)
L.SKILL_SWITCH = {
    Art = "DividerArt", Cleaning = "DividerHygiene", Meditation = "DividerMeditationNew",
    Music = "DividerMusicNew", Dancing = "DividerDancingNew",
}
function L.skillOff(perk)
    local id = perk and tostring(perk:getType())
    local opt = id and L.SKILL_SWITCH[id]
    if not opt then return false end
    local sv = SandboxVars and SandboxVars.Text
    -- (the mod's rule: off when the option is false or missing)
    return not (sv and sv[opt])
end
-- ---------------------------------------------------------------------------
-- The item card: a gadget's stats, as the mod adds them under the game's tooltip
-- ---------------------------------------------------------------------------
-- (InventionDefs.lua: a gadget made at the mod's workbench keeps its make in movableData.inventionData; the mod's
-- box under the tooltip lists its improvements, the range of its sensors, the harvester's most, the power axe's tree
-- damage and its fuel. ZeD shows the game's tooltip only with Alt held; the card is where ZeD puts an item's facts.)
local function txt(key, fallback)
    local ok, s = pcall(getText, key)
    if ok and type(s) == "string" and s ~= "" and s ~= key then return s end
    return fallback
end

function L.inventionRows(item)
    if not (item and instanceof(item, "InventoryItem")) then return nil end
    local itemType = item:getType()
    if not (LSInventionDefs and LSInventionDefs.Items and LSInventionDefs.Items[itemType]) then return nil end
    local md = item:getModData()
    local data = md and md.movableData
    local inv = data and data.inventionData
    if type(inv) ~= "table" then return nil end
    local rows = {}
    if LSInv and LSInv.getImprovNum then
        local ok, total, special = pcall(LSInv.getImprovNum, data.improvementData, itemType, nil)
        if ok and total then
            rows[#rows + 1] = { txt("IGUI_Inventions_Stats_Imp", "Improvements (special)"),
                tostring(total) .. " (" .. tostring(special or 0) .. ")" }
        end
    end
    if type(inv.sensors) == "table" then
        rows[#rows + 1] = { txt("IGUI_Inventions_Stats_Range", "Range"), tostring(inv.sensors[1] or "-") }
    end
    if itemType == "Harvester" then
        rows[#rows + 1] = { txt("IGUI_Inventions_Stats_Harvest", "Harvest Max"),
            tostring(type(inv.sensors) == "table" and inv.sensors[2] or 0) }
    end
    if itemType == "PowerAxe" then
        local dmg = type(inv.power) == "table" and inv.power[1] or nil
        if not dmg then local ok, d = pcall(function() return item:getTreeDamage() end); dmg = ok and d or 0 end
        rows[#rows + 1] = { txt("IGUI_Inventions_Stats_TreeDmg_Short", "Tree Dmg"), tostring(dmg) .. " / 250" }
    end
    if inv.fuelUses then
        local name = txt("IGUI_Inventions_Fuel", "Fuel")
        if inv.fuelLiquid then name = txt("Fluid_Name_" .. tostring(inv.fuelLiquid), name)
        elseif inv.fuelTag then name = txt("IGUI_ItemTag_" .. tostring(inv.fuelTag), name) end
        local cap = type(inv.fuelContainer) == "table" and tonumber(inv.fuelContainer[1]) or nil
        local full = LSUtil and LSUtil.inventionIsFull and select(2, pcall(LSUtil.inventionIsFull, inv)) == true
        local v
        if full then v = "100%"
        elseif cap and cap > 0 then v = tostring(math.max(0, math.min(100, math.floor((tonumber(inv.fuelUses) or 0) * 100 / cap + 0.5)))) .. "%"
        else v = tostring(inv.fuelUses) end
        rows[#rows + 1] = { name, v }
    end
    if #rows == 0 then return nil end
    return rows
end

function L.drawInventionSection(card, item, x, y, w, compact)
    local rows = L.inventionRows(item)
    if not rows then return 0 end
    local M, T = ZeD.Molecules, ZeD.T
    local cy = y + T.px(4)
    cy = cy + M.drawFactsRuleThin(card, x, cy, w) + T.px(2)
    cy = cy + M.drawFactsRow(card, x, cy, w, txt("Tooltip_Inventions_Stats", "Gadget's Stats"), "", nil, false)
    for _, r in ipairs(rows) do
        cy = cy + M.drawFactsRow(card, x, cy, w, r[1], r[2], nil, true)
    end
    return cy - y
end
pcall(require, "ZeD/ItemCard")
if ZeD.ItemCard and ZeD.ItemCard.addSection then
    ZeD.ItemCard.addSection("lifestyle_gadget", { order = 20, draw = L.drawInventionSection })
end

-- (the tab's file first: it makes ZeD.SkillsTab afresh when it loads)
pcall(require, "ZeD/SkillsTab")
ZeD.SkillsTab = ZeD.SkillsTab or {}
ZeD.SkillsTab.hideHooks = ZeD.SkillsTab.hideHooks or {}
table.insert(ZeD.SkillsTab.hideHooks, L.skillOff)
