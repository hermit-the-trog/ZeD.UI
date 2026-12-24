-- ZeD-UI/42/media/lua/client/ZeD/ZeD_ActionBar.lua
-- ============================================================================
-- THE ACTION BAR — the progress bar over the character's head (client; hooks on
-- ISBaseTimedAction, and one HUD layer per local player that draws it).
--
-- Vanilla: every timed action puts a plain bar over the head, drawn by the engine
-- (Options > Action Progress Bar Size, 100-400%), restarting for every item of a
-- queue. ZeD switches the engine's bar off as each action is created and draws its
-- own in the same spot, in one of two ways (Options > Mods > ZeD UI > Action bar,
-- where VERBOSE is called Detailed):
--
--   VERBOSE (default)  two lines in the HUD's pixel faces (ZeD/PixelFonts.lua):
--                      the action in the 5 x 7 face in the accent with the queue
--                      (RIPPING 4/12); under it in the 3 x 5 legend face the item
--                      (SHEET; no percent since Nov 20 2026), the time so far for an action
--                      with no end (0:42), THEN <ACTION> while walking there; a
--                      2-unit bar for the whole job, notched between its items.
--   SIMPLE             ten segments in a frame, no words: one fill for the whole
--                      job, the next segment pulsing; no end = one segment sweeping.
--
-- Shared rules: a queue of the same action is one job; an action with no end
-- (maxTime -1: resting, sitting, chopping, walking there) never shows a percent;
-- finishing shows the positive colour for a moment, stopping goes grey (stopping is
-- nearly always the player's own choice), then the bar fades. Resting, sitting and
-- walking simply vanish when they end.
--
-- Vanilla's own "no bar" stays: an action whose Lua table says useProgressBar =
-- false (hotbar attach / detach, magazines, racking, petting, luring, the info
-- actions...) or that switches it off itself (foraging, exercise) gets none here.
-- Other players' bars in multiplayer stay the engine's.
--
-- Pixel art: drawn in design units on whole multiples (ZeD.Px canvas, k = the root
-- scale as a whole multiple x vanilla's size option), so every pixel stays square.
--
-- VERBOSE is drawn inside a rounded thought bubble with a trail of three small
-- bubbles down to the head, and what the character says over their head is drawn
-- by the same layer as a speech balloon (ZeD/ZeD_Bubbles.lua: the shapes and the
-- speech hook), as are the overhead notes ZeD_HaloText.lua hands over. Speaking
-- while the bar is up puts the balloon beside it.
-- ============================================================================

require "ZeD/Tr"
require "ZeD/ZeD_Panel"
require "ZeD/ZeD_PixelParts"
require "ZeD/ZeD_Bubbles"
require "ZeD/SafeMode"
require "TimedActions/ISBaseTimedAction"

ZeD = ZeD or {}
ZeD.ActionBar = ZeD.ActionBar or {}
local AB = ZeD.ActionBar
local P = ZeD.Px

-- ---------------------------------------------------------------------------
-- tuning
-- ---------------------------------------------------------------------------
AB.HEAD_Z = 0.62          -- the top of the hair above the feet, in floors (measured in game: 119 of 192 px)
AB.GAP = 6                -- design units between the head and the bar
AB.END_HOLD = 450         -- ms the done / stopped state holds before it fades
AB.END_FADE = 350         -- ms of fade after that
AB.QUIET_FADE = 250       -- ms for resting / sitting / walking to vanish

-- actions that end without a flash
local QUIET = { ISRestAction = true, ISSitOnGround = true, ISWalkToTimedAction = true, ISWalkToTimedActionF = true,
                ISPathFindAction = true, ISWaitWhileGettingUp = true }
local WALKS = { ISWalkToTimedAction = true, ISWalkToTimedActionF = true, ISPathFindAction = true }
AB.WALKS = WALKS

-- vanilla actions that switch their own bar off once started (in start(), after create)
local SELF_HIDDEN = { ISForageAction = true, ISFitnessAction = true }

-- quick hops get no bubble at all, neither while they run nor when they end (Nov 15 2026, punch list 247:
-- the director, hopping a short fence "probably needs no bubble at all"; climbing through a window the same)
local NO_BUBBLE = { ISClimbOverFence = true, ISClimbThroughWindow = true }
AB.NO_BUBBLE = NO_BUBBLE

-- ---------------------------------------------------------------------------
-- (Nov 15 2026, the director: "Actions that just have a status bar that spins or just keeps cycling ... That should
-- just not even have a status bar, and that should have that actions icon instead.") An action with no end draws its
-- icon, ZeD's own pixel icon (the wheels' set), in place of the sweeping bar: by its kind here, else the item it is
-- done with, else the wait icon.
-- ---------------------------------------------------------------------------
AB.ICONS = {
    ISRestAction = "bed", ISGetOnBedAction = "bed", ISSitOnGround = "sit_ground", ISWaitWhileGettingUp = "stand",
    ISWalkToTimedAction = "walk", ISWalkToTimedActionF = "walk", ISPathFindAction = "walk",
    ISFishingAction = "rod", ISScything = "scythe", ISRemoveGrass = "scythe", ISRemoveBush = "saw",
    ISChopTreeAction = "saw", ISShovelGround = "shovel", ISShovelAction = "shovel", ISPlowAction = "shovel",
    ISDigStairsAction = "shovel", ISReadABook = "book", ISReadWorldMap = "map", ISWriteSomething = "pencil",
    ISEatFoodAction = "eat", ISDrinkFromBottle = "cup", ISDrinkFluidAction = "cup", ISTakeWaterAction = "cup",
    ISWashClothing = "wash", ISWashYourself = "wash_hands", ISCleanBlood = "broom", ISCleanGraffiti = "spray",
    ISBarricadeAction = "barricade", ISUnbarricadeAction = "hammer", ISBuildAction = "hammer", ISMultiStageBuild = "hammer",
    ISDismantleAction = "wrench", ISDestroyStuffAction = "sledge", ISMedicalCheckAction = "stethoscope",
}
AB.ICON_U = 16   -- the icon's box, design units
-- what an action with no end draws: a ZeD icon id (kind "px"), or an item's own picture (kind "tex")
function AB.iconOf(a)
    local id = a and AB.ICONS[a.Type]
    if id and ZeD.PxIcon and ZeD.PxIcon.has(id) then return { kind = "px", id = id } end
    local it = a and (a.item or a.axe or a.handItem or a.tool)
    local ok, tex = pcall(function() return it and it.getTex and it:getTex() end)
    if ok and tex then return { kind = "tex", tex = tex } end
    return { kind = "px", id = "wait" }
end
-- the icon at (x, y) units, ICON_U square, tinted c (a ZeD icon; an item's picture keeps its own colours)
function AB.drawIcon(cv, ic, x, y, c, a, u)
    if not ic then return end
    local k = cv.k
    local box = (u or AB.ICON_U) * k
    local sx, sy = cv.ox + x * k, cv.oy + y * k
    if ic.kind == "tex" then
        pcall(function() cv.el:drawTextureScaledAspect(ic.tex, sx, sy, box, box, a, 1, 1, 1) end)
        return
    end
    local tex, sz = ZeD.PxIcon.tex(ic.id, box)
    if not tex then return end
    local d = math.min(sz, box)
    local off = math.floor((box - d) / 2)
    pcall(function() cv.el:drawTextureScaled(tex, sx + off, sy + off, d, d, (c.a or 1) * a, c.r, c.g, c.b) end)
end

-- ---------------------------------------------------------------------------
-- labels: what the character is doing, in the 5 x 7 face (capitals, digits)
-- ---------------------------------------------------------------------------
AB.LABELS = {
    ISReadABook = "READING", ISReadWorldMap = "READING", ISResearchRecipe = "RESEARCHING", ISWriteSomething = "WRITING",
    ISEatFoodAction = "EATING", ISDrinkFromBottle = "DRINKING", ISDrinkFluidAction = "DRINKING", ISTakeWaterAction = "DRINKING",
    ISTakePillAction = "TAKING PILLS",
    ISInventoryTransferAction = "MOVING", ISTransferAction = "MOVING", ISDropWorldItemAction = "DROPPING",
    ISDropVehicleItemAction = "DROPPING", ISGrabItemAction = "PICKING UP", ISMoveablesAction = "MOVING",
    ISConsolidateDrainable = "COMBINING", ISDumpContentsAction = "EMPTYING",
    ISCraftAction = "CRAFTING", ISHandcraftAction = "CRAFTING", ISCraftAnimAction = "CRAFTING", ISGenericCraftStart = "CRAFTING",
    ISBuildAction = "BUILDING", ISMultiStageBuild = "BUILDING", ISDismantleAction = "DISMANTLING", ISDestroyStuffAction = "DESTROYING",
    ISBarricadeAction = "BARRICADING", ISUnbarricadeAction = "PRYING OFF",
    ISRepairClothing = "REPAIRING", ISFixAction = "REPAIRING", ISRepairEngine = "REPAIRING", ISRepairLightbar = "REPAIRING",
    ISFixGenerator = "REPAIRING", ISFixVehiclePartAction = "REPAIRING", ISRemovePatch = "REMOVING PATCH",
    ISWearClothing = "PUTTING ON", ISUnequipAction = "TAKING OFF", ISEquipWeaponAction = "EQUIPPING",
    ISEquipHeavyItem = "LIFTING", ISClothingExtraAction = "CHANGING",
    ISWashClothing = "WASHING", ISWashYourself = "WASHING", ISWashVehicle = "WASHING", ISWringClothing = "WRINGING OUT",
    ISDryMyself = "DRYING OFF", ISCleanBlood = "CLEANING", ISCleanGraffiti = "CLEANING", ISCleanBandage = "CLEANING",
    ISApplyBandage = "BANDAGING", ISDisinfect = "DISINFECTING", ISStitch = "STITCHING", ISSplint = "SPLINTING",
    ISRemoveGlass = "REMOVING GLASS", ISRemoveBullet = "EXTRACTING", ISCleanBurn = "CLEANING",
    ISComfreyCataplasm = "APPLYING", ISGarlicCataplasm = "APPLYING", ISPlantainCataplasm = "APPLYING",
    ISMedicalCheckAction = "CHECKING",
    ISReloadWeaponAction = "RELOADING", ISUnloadBulletsFromFirearm = "UNLOADING", ISUnloadBulletsFromMagazine = "UNLOADING",
    ISUpgradeWeapon = "UPGRADING", ISRemoveWeaponUpgrade = "REMOVING",
    ISRestAction = "RESTING", ISSitOnGround = "SITTING", ISGetOnBedAction = "LYING DOWN", ISWaitWhileGettingUp = "GETTING UP",
    ISWalkToTimedAction = "WALKING", ISWalkToTimedActionF = "WALKING", ISPathFindAction = "WALKING",
    ISChopTreeAction = "CHOPPING", ISRemoveBush = "CLEARING", ISRemoveGrass = "CUTTING GRASS", ISScything = "SCYTHING",
    ISPlowAction = "DIGGING", ISDigStairsAction = "DIGGING", ISShovelGround = "SHOVELING", ISShovelAction = "SHOVELING",
    ISSeedActionNew = "SOWING", ISWaterPlantAction = "WATERING", ISHarvestPlantAction = "HARVESTING",
    ISFertilizeAction = "FERTILIZING", ISCurePlantAction = "TREATING", ISAddCompost = "COMPOSTING", ISGetCompost = "TAKING COMPOST",
    ISButcherAnimal = "BUTCHERING", ISCutAnimalOnHook = "BUTCHERING", ISRemoveLeatherFromAnimal = "SKINNING",
    ISRemoveMeatFromAnimal = "TAKING MEAT", ISRemoveHeadFromAnimal = "REMOVING HEAD", ISGatherBloodFromAnimal = "BLEEDING",
    ISGetAnimalBones = "TAKING BONES", ISMilkAnimal = "MILKING", ISShearAnimal = "SHEARING", ISKillAnimal = "KILLING",
    ISFeedAnimalFromHand = "FEEDING", ISGiveWaterToAnimal = "WATERING", ISPickupAnimal = "PICKING UP",
    ISHutchCleanFloor = "CLEANING", ISHutchCleanNest = "CLEANING", ISHutchGrabEgg = "TAKING EGGS", ISPickupDung = "PICKING UP",
    ISFluidTransferAction = "POURING", ISTransferWaterAction = "POURING", ISDumpWaterAction = "POURING OUT",
    ISFluidEmptyAction = "EMPTYING", ISEmptyRainBarrelAction = "EMPTYING", ISAddFluidFromItemAction = "FILLING",
    ISAddFuel = "ADDING FUEL", ISAddFuelAction = "ADDING FUEL", ISBBQAddFuel = "ADDING FUEL", ISTakeFuel = "TAKING FUEL",
    ISRefuelFromGasPump = "REFUELING", ISAddGasolineToVehicle = "REFUELING", ISTakeGasolineFromVehicle = "SIPHONING",
    ISLightFromKindle = "LIGHTING", ISLightFromLiterature = "LIGHTING", ISLightFromPetrol = "LIGHTING",
    ISBBQLightFromKindle = "LIGHTING", ISBBQLightFromLiterature = "LIGHTING", ISBBQLightFromPetrol = "LIGHTING",
    ISPutOutCampfireAction = "PUTTING OUT", ISPutOutFire = "PUTTING OUT", ISBBQExtinguish = "PUTTING OUT",
    ISInstallVehiclePart = "INSTALLING", ISUninstallVehiclePart = "REMOVING", ISHotwireVehicle = "HOTWIRING",
    ISSmashVehicleWindow = "SMASHING", ISSmashWindow = "SMASHING", ISRemoveBrokenGlass = "CLEARING GLASS",
    ISClimbThroughWindow = "CLIMBING", ISClimbOverFence = "CLIMBING", ISClimbSheetRopeAction = "CLIMBING",
    ISEnterVehicle = "GETTING IN", ISExitVehicle = "GETTING OUT", ISSwitchVehicleSeat = "CHANGING SEATS",
    ISPaintAction = "PAINTING", ISPaintSignAction = "PAINTING", ISPlasterAction = "PLASTERING", ISWallpaperAction = "WALLPAPERING",
    ISBuryCorpse = "BURYING", ISFillGrave = "FILLING GRAVE", ISBurnCorpseAction = "BURNING", ISGrabCorpseAction = "LIFTING",
    ISCutHair = "CUTTING HAIR", ISTrimBeard = "TRIMMING", ISDyeHair = "DYEING HAIR", ISApplyMakeUp = "MAKING UP", ISMakeUpUIAction = "MAKING UP",
    ISPlaceTrap = "SETTING TRAP", ISCheckTrapAction = "CHECKING TRAP", ISRemoveTrapAction = "TAKING TRAP",
    ISAddBaitAction = "BAITING", ISRemoveBaitAction = "TAKING BAIT",
    ISTakeGenerator = "PICKING UP", ISPlugGenerator = "PLUGGING IN", ISPlugUnplugAction = "SWITCHING", ISActivateGenerator = "SWITCHING",
    ISDeviceBatteryAction = "CHANGING", ISDeviceMediaAction = "CHANGING MEDIA",
    ISInflateTire = "INFLATING", ISDeflateTire = "DEFLATING", ISTakeEngineParts = "TAKING PARTS", ISTakeBricks = "TAKING BRICKS",
    ISPadlockAction = "LOCKING", ISPadlockByCodeAction = "LOCKING", ISPickAxeGroundCoverItem = "DIGGING UP",
    ISPickUpGroundCoverItem = "PICKING UP",
    -- the rest of vanilla, each named by hand: guessed from the class name (AB.autoLabel), most would
    -- read WORKING and some oddly (ISOpenCloseCurtain: OPENING CLOSE)
    AIAttachLureAction = "ATTACHING LURE", AIRemoveLureAction = "REMOVING LURE", AddChumToWaterAction = "CHUMMING",
    CreateChumFromGroundSandAction = "MAKING CHUM", HealthPanelAction = "TREATING",
    ISActivateCarBatteryChargerAction = "SWITCHING ON", ISAddAnimalInTrailer = "LOADING", ISAddBaitToFishNetAction = "BAITING",
    ISAddItemInRecipe = "ADDING", ISAddSheetAction = "HANGING SHEET", ISAddSheetRope = "TYING ROPE",
    ISAddTakeDispenserBottle = "CHANGING", ISAddWaterToTrough = "FILLING", ISAttachAnimalToPlayer = "LEASHING",
    ISAttachAnimalToTree = "TYING UP", ISAttachItemHotbar = "ATTACHING", ISAttachTrailerToVehicle = "HITCHING",
    ISBBQInfoAction = "CHECKING", ISBBQInsertPropaneTank = "FITTING TANK", ISBBQRemovePropaneTank = "REMOVING TANK",
    ISBBQToggle = "SWITCHING", ISChangeFishingRodEquip = "CHANGING", ISCheckAnimalInsideTrailer = "CHECKING",
    ISCheckFishingNetAction = "CHECKING NET", ISClearAshes = "CLEARING ASHES", ISCloseVehicleDoor = "CLOSING",
    ISConfigHeadlight = "ADJUSTING", ISConnectCarBatteryToChargerAction = "CONNECTING", ISDetachItemHotbar = "DETACHING",
    ISDetachTrailerFromVehicle = "UNHITCHING", ISDropAnimalCorpseAndThen = "DROPPING", ISDropCorpseAction = "DROPPING",
    ISDropCorpseIntoContainer = "DROPPING", ISEjectMagazine = "EJECTING", ISEmptyWaterInTrough = "EMPTYING",
    ISExtendedPlacementAction = "PLACING", ISFitnessAction = "EXERCISING", ISFluidPanelAction = "CHECKING",
    ISForageAction = "FORAGING", ISGeneratorInfoAction = "CHECKING", ISGetHutchInfo = "CHECKING", ISGrabCorpseItem = "LIFTING",
    ISHorn = "HONKING", ISHurricaneLanternExtinguish = "PUTTING OUT", ISHutchGrabAnimal = "GRABBING",
    ISHutchGrabCorpseAction = "GRABBING", ISInsertLightSourceFuelAction = "REFUELING", ISInsertMagazine = "LOADING",
    ISInspectAnimalTrackAction = "TRACKING", ISItemSlotAddAction = "ADDING", ISItemSlotRemoveAction = "REMOVING",
    ISKillAnimalInInventory = "KILLING", ISLightActions = "LIGHTING", ISLightbarUITimedAction = "SWITCHING",
    ISLitCandleExtinguish = "SNUFFING", ISLoadBulletsInMagazine = "LOADING", ISLockDoor = "LOCKING", ISLockDoors = "LOCKING",
    ISLockVehicleDoor = "LOCKING", ISLureAnimal = "LURING", ISOpenAnimalInfo = "CHECKING", ISOpenButcherHookUI = "CHECKING",
    ISOpenCloseCurtain = "USING", ISOpenCloseDoor = "USING", ISOpenCloseLid = "USING", ISOpenCloseVehicleWindow = "WINDING",
    ISOpenCloseWindow = "USING", ISOpenContainerTimedAction = "OPENING", ISOpenMechanicsUIAction = "INSPECTING",
    ISOpenVehicleDoor = "OPENING", ISOvenUITimedAction = "CHECKING", ISPetAnimal = "PETTING", ISPickupBrokenGlass = "PICKING UP",
    ISPickupFishAction = "PICKING UP", ISPlaceCarBatteryChargerAction = "PLACING", ISPlaceFishingNetAction = "SETTING NET",
    ISPlantInfoAction = "CHECKING", ISPlumbItem = "PLUMBING", ISPutAnimalInHutch = "PUTTING IN", ISPutAnimalOnHook = "HANGING",
    ISQueueActionsAction = "PREPARING", ISRackFirearm = "RACKING", ISChamberRound = "CHAMBERING", ISRadioAction = "TUNING",
    ISRemoveAnimalFromHook = "TAKING DOWN", ISRemoveAnimalFromTrailer = "UNLOADING", ISRemoveBurntVehicle = "CLEARING WRECK",
    ISRemoveCampfireAction = "TAKING APART", ISRemoveCarBatteryFromChargerAction = "DISCONNECTING",
    ISRemoveFishingNetAction = "TAKING NET", ISRemoveLightSourceFuelAction = "TAKING FUEL", ISRemoveSheetAction = "TAKING DOWN",
    ISRemoveSheetRope = "UNTYING ROPE", ISSetComboWasherDryerMode = "SWITCHING", ISShutOffVehicleEngine = "SWITCHING OFF",
    ISStartCraftProcessorAction = "STARTING", ISStartVehicleEngine = "STARTING", ISStopAlarmClockAction = "SILENCING",
    ISStopVehicle = "STOPPING", ISTakeCarBatteryChargerAction = "PICKING UP", ISTakeTrap = "TAKING TRAP",
    ISThrowCorpseOverFence = "THROWING", ISThrowCorpseThroughWindow = "THROWING", ISToggleClothingDryer = "SWITCHING",
    ISToggleClothingWasher = "SWITCHING", ISToggleComboWasherDryer = "SWITCHING", ISToggleHutchDoor = "OPENING",
    ISToggleHutchEggHatchDoor = "OPENING", ISToggleLightAction = "SWITCHING", ISToggleLightSourceAction = "SWITCHING",
    ISToggleStoveAction = "SWITCHING", ISUnlockVehicleDoor = "UNLOCKING", ISWakeOtherPlayer = "WAKING",
    IsCampfireInfoAction = "CHECKING",
}
-- The table above is the English; the words the player sees are the keys UI_ZeD_Act_<ActionType> in
-- Translate/<LANG>/UI.json (each at most 14 letters: the 5 x 7 pixel face). AB.label reads them through ZeD.tr;
-- these register the English for them, so a language file that lacks one still shows words.
for actType, english in pairs(AB.LABELS) do ZeD.trDefault("UI_ZeD_Act_" .. actType, english) end
ZeD.trDefaults({
    UI_ZeD_ActionBar_Working = "WORKING",
    UI_ZeD_ActionBar_Stopped = "STOPPED",
    UI_ZeD_ActionBar_Done = "DONE",
    UI_ZeD_ActionBar_Then = "THEN %1",
})

-- any mod's action, from its class name when the name starts with a verb: ISRepairGunAction -> REPAIRING GUN;
-- anything else (a name that starts with a noun) reads WORKING
local DOUBLE = { cut = true, put = true, dig = true, rip = true, plug = true, drop = true, chop = true, grab = true, pet = true,
                 stop = true, trim = true, set = true, sit = true, get = true, shut = true, wrap = true, plan = true, hit = true }
local SMALL = { ["A"] = true, ["AN"] = true, ["THE"] = true, ["FROM"] = true, ["TO"] = true, ["IN"] = true, ["ON"] = true,
                ["OF"] = true, ["INTO"] = true, ["WITH"] = true, ["FOR"] = true, ["AND"] = true, ["THEN"] = true }
function AB.gerund(word)
    local w = string.lower(word)
    if w == "" then return "" end
    if w:sub(-3) == "ing" then return w end
    if w:sub(-2) == "ie" then return w:sub(1, -3) .. "ying" end
    if w:sub(-1) == "e" and w:sub(-2) ~= "ee" and w:sub(-2) ~= "ye" and w:sub(-2) ~= "oe" then return w:sub(1, -2) .. "ing" end
    if DOUBLE[w] then return w .. w:sub(-1) .. "ing" end
    return w .. "ing"
end
local VERBS = {}
for w in ("add apply attach bake bandage barricade boil build burn bury buy carry carve catch change check chop clean clear "
       .. "climb close collect connect cook craft cut destroy detach dig disassemble dismantle drain drink drop dry dump dye eat "
       .. "empty equip extinguish feed fill fish fit fix forage gather get give grab grind harvest heal hunt inspect install "
       .. "kill knit light load lock make melt mend milk mix move open pack paint pick place plant plow plug pour prepare pull "
       .. "put read refuel remove repair research rest rip saw scrap sew sharpen shear shovel sit skin smash smelt smoke "
       .. "sow splint start stitch stop take tan tie toggle transfer treat trim tune unload unlock unpack untie upgrade use "
       .. "wash water wear weave wrap write"):gmatch("%a+") do VERBS[w] = true end
function AB.autoLabel(typeName)
    local s = tostring(typeName or "")
    s = s:gsub("^IS", ""):gsub("^Is", ""):gsub("^AI", "")
    s = s:gsub("TimedAction$", ""):gsub("Action$", ""):gsub("New$", ""):gsub("UI$", "")
    local words = {}
    for w in s:gmatch("[A-Z][a-z0-9]*") do words[#words + 1] = w end
    if #words == 0 or not VERBS[string.lower(words[1])] then return "WORKING" end
    local out = string.upper(AB.gerund(words[1]))
    -- one more word when it is a thing, not a little joining word, and it stays short
    local nxt = words[2] and string.upper(words[2]) or nil
    if nxt and not SMALL[nxt] and #out + 1 + #nxt <= 14 then out = out .. " " .. nxt end
    return out
end
-- A food item with a verb of its own (the game's CustomContextMenu: a cigarette is smoked, a juice
-- box drunk, gum chewed) still goes through the game's eat action; the bar says the item's verb, as
-- the game's own progress bar does, so nobody is seen "eating" a cigarette.
local FOOD_VERBS = { Smoke = "UI_ZeD_Act_FoodSmoke", Drink = "UI_ZeD_Act_FoodDrink", Take = "UI_ZeD_Act_FoodTake",
                     Sniff = "UI_ZeD_Act_FoodSniff", Chew = "UI_ZeD_Act_FoodChew" }
local function foodVerbKey(action)
    if action._zedVerbKey ~= nil then return action._zedVerbKey or nil end
    local it = action.item
    local ok, v = pcall(function() return it and it:getCustomMenuOption() end)
    local key = false
    if ok and v then
        v = tostring(v)
        for raw, k in pairs(FOOD_VERBS) do
            if v == raw or v == getText("ContextMenu_" .. raw) then key = k; break end
        end
    end
    action._zedVerbKey = key   -- (once per action: its item's verb does not change)
    return key or nil
end

-- the key of an action type's label (built once per type, not every frame)
AB._actKeys = AB._actKeys or {}
-- and what a mod's own action is called, worked out once per type: { mt = its class, key = a game action's label key,
-- text = the automatic label } (Dec 22 2026: some twenty string calls ran on every frame of such an action)
AB._auto = AB._auto or {}
function AB.label(action)
    if not action then return ZeD.tr("UI_ZeD_ActionBar_Working") end
    local t = action.Type
    if t == "ISEatFoodAction" then
        local vk = foodVerbKey(action)
        if vk then return ZeD.tr(vk) end
    end
    if AB.LABELS[t] then
        local key = AB._actKeys[t]
        if not key then key = "UI_ZeD_Act_" .. tostring(t); AB._actKeys[t] = key end
        return ZeD.tr(key)
    end
    -- a mod's action with its own label key (ModSupport: e.g. TIYL_Voice.lua): the mod's own words. A function there
    -- gets the action and gives the words itself (ModSupport/RealisticDrivingOverhaul.lua: one action pours or drains)
    local mk = AB.modLabelKeys and AB.modLabelKeys[t]
    if type(mk) == "function" then
        local ok, s = pcall(mk, action)
        if ok and type(s) == "string" and s ~= "" then return s end
    elseif mk then
        local ok, s = pcall(getText, mk)
        if ok and s and s ~= "" and s ~= mk then return s end
    end
    -- (Roadworthy, Dec 2 2026: its "take diesel" is the game's take-fuel action under its own name, and read WORKING)
    -- a mod's action made from one of the game's takes that action's words: the class it was derived from, up the chain
    local mt = getmetatable(action)
    local c = t ~= nil and AB._auto[t] or nil
    if not c or c.mt ~= mt then
        c = { mt = mt }
        local cls = mt
        for _ = 1, 4 do
            cls = cls and getmetatable(cls)
            local pt = type(cls) == "table" and rawget(cls, "Type") or nil
            if not pt or pt == "ISBaseTimedAction" then break end
            if AB.LABELS[pt] then c.key = "UI_ZeD_Act_" .. tostring(pt); break end
        end
        -- a mod's action: the automatic English label by design; only the bare "no verb" fallback is a translated word
        if not c.key then
            local auto = AB.autoLabel(t)
            if auto == "WORKING" then c.key = "UI_ZeD_ActionBar_Working" else c.text = auto end
        end
        if t ~= nil then AB._auto[t] = c end
    end
    return c.key and ZeD.tr(c.key) or c.text
end

-- the item: what the action works with, in the 3 x 5 face's letters
local ITEM_FIELDS = { "item", "book", "food", "clothing", "weapon", "gun", "bandage", "bottle", "fluidContainer", "fuel",
                      "magazine", "seed", "part", "itemToRepair", "repairItem" }
-- The 3 x 5 face spells accented Latin and Cyrillic capitals itself; a word it cannot spell is drawn in
-- the regular face by ZeD.Px.text. So nothing is stripped or turned into plain letters here.
function AB.clean(s)
    s = tostring(s or "")
    -- vanilla's "Book: Far From Home": the title, not the category
    local after = s:match("^[^:]+:%s+(.+)$")
    if after and after ~= "" then s = after end
    s = ZeD.upper(s)
    s = s:gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")
    -- QA's visual audit B13, Nov 20 2026: three dots, as everywhere else (was ".."); one letter fewer keeps the length
    -- (QA's visual noise audit 18, Nov 20 2026: with the percent gone the name has the line: 22 letters, was 16)
    if #s > 22 then s = s:sub(1, 19):gsub(" $", "") .. "..." end
    return s
end
-- The item's name, looked up once per action and kept on it. Only inventory
-- items are asked: a field can hold a VehiclePart (refuelling) or another Java
-- object without getDisplayName, and asking it every frame logged an exception
-- per frame under -debug even inside pcall.
function AB.itemName(action)
    if not action then return "" end
    -- the name is kept per item, not per action: B42's transfer moves a merged run of items in one action, its item
    -- changing at each step (QA's Mac run, Nov 10 2026: "MOVING 8/8 APPLE" while the knife moved)
    local first = nil
    for _, f in ipairs(ITEM_FIELDS) do
        local v = action[f]
        if v ~= nil and instanceof(v, "InventoryItem") then first = v; break end
    end
    if action._zedItemName ~= nil and action._zedItemFor == first then return action._zedItemName end
    local out = ""
    for _, f in ipairs(ITEM_FIELDS) do
        local v = action[f]
        if v ~= nil and instanceof(v, "InventoryItem") then
            local ok, name = pcall(function() return v:getDisplayName() end)
            if ok and name and name ~= "" then out = AB.clean(name); break end
        end
    end
    action._zedItemName, action._zedItemFor = out, first
    return out
end

-- ---------------------------------------------------------------------------
-- the engine's bar off, ours on: hooks on the base timed action
-- ---------------------------------------------------------------------------
-- (hooked once: AB survives a Lua reload, so a reload never wraps the wrapper)
if not AB._hooked then
    AB._hooked = true
    local origCreate = ISBaseTimedAction.create
    ISBaseTimedAction.create = function(self, ...)
        local r = origCreate(self, ...)
        -- vanilla's own choice first: a table field false (or a self-hiding class) means no bar anywhere
        local wanted = self.useProgressBar ~= false and not SELF_HIDDEN[self.Type] and not NO_BUBBLE[self.Type]
        self._zedBar = wanted
        self._zedStartMs = getTimestampMs()
        -- safe mode: the game's own bar stays on, ours is hidden
        if not ZeD.Safe.on() and self.action and self.character and instanceof(self.character, "IsoPlayer") and self.character:isLocalPlayer() then
            pcall(function() self.action:setUseProgressBar(false) end)
        end
        return r
    end
    local origPerform = ISBaseTimedAction.perform
    ISBaseTimedAction.perform = function(self, ...)
        local r = origPerform(self, ...)
        pcall(AB.onEnded, self, "done")
        -- (the turn it made is not a turn of his own: ZeD_WorldWindow.lua)
        if ZeD_WorldWindow and ZeD_WorldWindow._workDone then pcall(ZeD_WorldWindow._workDone, self.character) end
        return r
    end
    local origStop = ISBaseTimedAction.stop
    ISBaseTimedAction.stop = function(self, ...)
        pcall(AB.onEnded, self, "stopped")
        return origStop(self, ...)
    end
end

-- ---------------------------------------------------------------------------
-- the job: what the bar shows for one player, worked out from the queue each frame
-- ---------------------------------------------------------------------------
AB._jobs = AB._jobs or {}     -- playerNum -> job
AB._ends = AB._ends or {}     -- playerNum -> { kind, ms, st }
AB._last = AB._last or {}     -- playerNum -> the last state drawn (for the end snapshot)

local function nowMs() return getTimestampMs() end
local function playerNumOf(chr)
    local ok, n = pcall(function() return chr:getPlayerNum() end)
    return ok and n or nil
end
local function queueOf(chr)
    return ISTimedActionQueue and ISTimedActionQueue.queues and ISTimedActionQueue.queues[chr] or nil
end
local function shows(a) return a and a._zedBar ~= false end
local function noEnd(a) return (tonumber(a.maxTime) or -1) < 0 end
local function delta(a)
    if not a or not a.action then return 0 end
    local ok, d = pcall(function() return a:getJobDelta() end)
    d = ok and tonumber(d) or 0
    return math.max(0, math.min(1, d))
end

-- how many items an action still has to do: B42's item transfer merges the transfers queued after it into
-- one action (queueList: one step per entry, light items of a kind moved up to 20 at a time) and resets its
-- progress for every step (counted as one action, a six-item move would read 1/1)
local function itemsOf(a)
    local ql = a.queueList
    if type(ql) == "table" and #ql > 0 then
        local n = 0
        for _, v in ipairs(ql) do n = n + ((type(v) == "table" and type(v.items) == "table") and #v.items or 1) end
        return n
    end
    return 1
end
-- the items left in the job: the current action's and those of the same kind queued after it (walks skipped)
local function remaining(list, typ)
    local n = 0
    for i = 1, #list do
        local a = list[i]
        if a.Type == typ then n = n + itemsOf(a)
        elseif not WALKS[a.Type] then break end
    end
    return n
end
AB.itemsOf, AB.remaining = itemsOf, remaining

-- the state for one player, or nil when nothing shows
function AB.state(chr, pn)
    local q = queueOf(chr)
    local list = q and q.queue or nil
    local cur = list and list[1] or nil
    local now = nowMs()
    if not cur then
        AB._jobs[pn] = nil
        return nil
    end
    -- walking there first: its own step; the job that follows keeps its count
    if WALKS[cur.Type] then
        local nextA = nil
        for i = 2, #list do if not WALKS[list[i].Type] then nextA = list[i]; break end end
        if not shows(cur) then return nil end
        -- a job already running (looting container after container) keeps its count through the walk
        local job = AB._jobs[pn]
        if job then job.walkFor = cur end
        return { phase = "walk", label = AB.label(cur), next = nextA and AB.label(nextA) or nil, item = "", noend = true,
                 frac = 0, qi = 0, qn = 1, el = 0, icon = AB.iconOf(cur) }
    end
    if not shows(cur) or not cur.action then return nil end
    -- an instant action (maxTime 0 or 1) never shows
    local mt = tonumber(cur.maxTime) or -1
    if mt >= 0 and mt <= 1 then return nil end
    local typ = cur.Type
    -- the job's total is what was left when it began, grown by anything queued since; done = total - left
    local rem = math.max(1, remaining(list, typ))
    local job = AB._jobs[pn]
    if job and job.type == typ and job.total then
        if rem > job.lastRem then job.total = job.total + (rem - job.lastRem) end
        job.walkFor = nil
    else
        job = { type = typ, total = rem, startMs = now }
        AB._jobs[pn] = job
    end
    job.lastRem = rem
    local done = math.max(0, job.total - rem)
    -- (act: the action this state was drawn from, so its end is told apart from another's; punch list 247)
    local st = { phase = "work", label = AB.label(cur), item = AB.itemName(cur), noend = noEnd(cur),
                 frac = delta(cur), qi = done, qn = math.max(1, job.total), el = (now - (cur._zedStartMs or job.startMs)) / 1000,
                 act = cur }
    if st.noend then st.frac = 0; st.qn = 1; st.qi = 0; st.icon = AB.iconOf(cur) end
    return st
end

-- perform / stop: the end of the job (a perform with more of the same queued is not an end)
function AB.onEnded(action, kind)
    local chr = action and action.character
    if not chr or not instanceof(chr, "IsoPlayer") or not chr:isLocalPlayer() then return end
    if not shows(action) then return end
    local pn = playerNumOf(chr)
    if pn == nil then return end
    local last = AB._last[pn]
    if not last then return end
    -- The last state drawn is kept until something else draws, so it can be long stale: an action that never
    -- showed (an instant one) ended and flashed "DONE SMOKING" minutes after the cigarette. The end belongs to
    -- the action the state was drawn from, or to the next one of the same running job (one too quick to be drawn).
    -- (Nov 15 2026, punch list 247)
    local job = AB._jobs[pn]
    if last.act ~= action and not (job and job.type == action.Type and last.act and last.act.Type == action.Type) then
        return
    end
    if kind == "done" then
        local q = queueOf(chr)
        local list = q and q.queue or {}
        -- vanilla has already moved on: the next action of the same kind continues the job
        for i = 1, #list do
            local a = list[i]
            if a ~= action and a.Type == action.Type then return end
            if a ~= action and not WALKS[a.Type] then break end
        end
        if WALKS[action.Type] then return end      -- a walk that arrives is not the job's end
    end
    if kind == "stopped" and not action:isStarted() then return end
    local st = {}
    for k, v in pairs(last) do st[k] = v end
    if QUIET[action.Type] then st.phase = "gone"
    elseif kind == "done" then st.phase = "done"; st.frac = 1; st.qi = math.max(0, (st.qn or 1) - 1)
    else st.phase = "stopped" end
    AB._ends[pn] = { ms = nowMs(), st = st }
    AB._jobs[pn] = nil
end

-- how strongly an end state still shows, 1 -> 0 (nil when it is over)
local function endAlpha(e)
    local t = nowMs() - e.ms
    if e.st.phase == "gone" then
        if t > AB.QUIET_FADE then return nil end
        return 1 - t / AB.QUIET_FADE
    end
    if t <= AB.END_HOLD then return 1 end
    if t > AB.END_HOLD + AB.END_FADE then return nil end
    return 1 - (t - AB.END_HOLD) / AB.END_FADE
end

-- ---------------------------------------------------------------------------
-- the setting
-- ---------------------------------------------------------------------------
function AB.mode()
    local lite = ZeD.Settings and ZeD.Settings.lite and ZeD.Settings.lite()   -- (Lite or Full, beta 21)
    return lite and "simple" or "verbose"
end

-- ---------------------------------------------------------------------------
-- drawing (design units on the canvas; colours from ZeD.T, read fresh every frame)
-- ---------------------------------------------------------------------------
local function R(cv, x, y, w, h, c, a) P.rect(cv, x, y, w, h, c, (c.a or 1) * (a or 1)) end
-- (Nov 17 2026, the director: "Can the status bar background be dark consistently? One consistent dark color.")
-- The bar's track is one fixed dark in every theme and both styles, the Dark theme's base, with the empty Simple
-- segments a step lighter; before, the Detailed track took the theme's base (light in the Light theme) and the
-- Simple bar the light pop-up greys.
AB.TRACK = { r = 0x1A / 255, g = 0x1A / 255, b = 0x1E / 255, a = 1 }
AB.TRACK_SEG = { r = 0x33 / 255, g = 0x33 / 255, b = 0x38 / 255, a = 1 }
AB.TRACK_DIM = { r = 0x8A / 255, g = 0x8A / 255, b = 0x90 / 255, a = 1 }   -- (a stopped or walking action's fill, on the dark track)
-- (Nov 17 2026, QA on the dark track: the Simple bar's icon alone, walking or stopped, drew in the light palette's
-- dimmed near-black straight over the game and could not be seen; it takes a light grey there)
AB.WORLD_DIM = { r = 0xC8 / 255, g = 0xC8 / 255, b = 0xCC / 255, a = 0.85 }
-- the fill on the dark track: the accent's Dark-theme pair whatever the theme (QA, Nov 17 2026: the Light theme's
-- darker accent, made to read on light grey, barely stood off the empty segments)
function AB.trackAccent(T)
    local set = ZeD.AccentColors and T.accentKey and ZeD.AccentColors[T.accentKey]
    local d = set and set.dark
    if d and d.accent then return d.accent, d.bright or d.accent end
    return T.accent, T.accentBright or T.accent
end
-- (1.2 extras #8, what RYG Progress Indicator adds; Hermit, Dec 11 2026) ZeD setup's Action bar fill on Red to green:
-- a running job's fill goes red, then yellow, then green as it goes, f its share done. The Dark theme's status
-- colours (or that theme's colour-blind set), as the fill keeps the Dark accent on the dark track; the top line a
-- quarter lighter, as the accent's bright one. nil while the choice is Accent (the default): the fill as before.
AB._ryg = { r = 0, g = 0, b = 0, a = 1 }
AB._rygB = { r = 0, g = 0, b = 0, a = 1 }
function AB.rygFill(T, f)
    local S = ZeD.Settings
    if type(S) ~= "table" or type(S.barFillRyg) ~= "function" or S.barFillRyg() ~= true then return nil end
    local set = ZeD.statusSet and ZeD.statusSet("dark", T.statusKey)
    if not (set and set.danger and set.warning and set.positive) then return nil end
    local a, b, t
    if f < 0.5 then a, b, t = set.danger, set.warning, f * 2 else a, b, t = set.warning, set.positive, (f - 0.5) * 2 end
    t = math.max(0, math.min(1, t))
    local c, cb = AB._ryg, AB._rygB
    c.r, c.g, c.b = a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t
    cb.r, cb.g, cb.b = c.r + (1 - c.r) * 0.25, c.g + (1 - c.g) * 0.25, c.b + (1 - c.b) * 0.25
    return c, cb
end

-- sizes, so the element can be placed before it draws
function AB.sizeSimple() return 53, 9 end
function AB.verboseText(st)
    local L1 = st.phase == "stopped" and ZeD.tr("UI_ZeD_ActionBar_Stopped") or st.phase == "done" and ZeD.tr("UI_ZeD_ActionBar_Done") or st.label
    local R1 = ""
    if st.qn > 1 and st.phase ~= "walk" then R1 = tostring(st.phase == "done" and st.qn or st.qi + 1) .. "/" .. tostring(st.qn) end
    local L2, R2 = "", ""
    if st.jobLine then L2 = st.jobLine   -- (an add-on's job line in place of the item: AB.addLine)
    elseif st.phase == "walk" then L2 = st.next and ZeD.tr("UI_ZeD_ActionBar_Then", st.next) or "" else L2 = st.item or "" end
    -- (QA's visual noise audit 18, Nov 20 2026: the count, a percent and the bar said the progress three ways and the
    -- percent cut the item's name; the percent goes, the bar says it. An action with no end keeps its time so far.)
    if (st.phase == "work" or st.phase == "stopped") and st.noend then
        R2 = string.format("%d:%02d", math.floor((st.el or 0) / 60), math.floor((st.el or 0) % 60))
    end
    return L1, R1, L2, R2
end
function AB.sizeVerbose(st)
    local L1, R1, L2, R2 = AB.verboseText(st)
    local w1 = P.textWidth(L1, "57t", 1) + (R1 ~= "" and 6 + P.textWidth(R1, "57t", 1) or 0)
    local w2 = P.textWidth(L2, "35t", 1) + (R2 ~= "" and 6 + P.textWidth(R2, "35t", 1) or 0)
    return math.max(60, 4 + math.max(w1, w2) + 4), 24 + AB.BAR_H
end
local function overall(st) return st.qn > 1 and (st.qi + st.frac) / st.qn or st.frac end

function AB.drawSimple(cv, T, st, a, ms)
    local n, sw, sh, gap = 10, 4, 5, 1
    local W, H = AB.sizeSimple()
    if st.noend and st.icon then
        -- (no end: no box and no segments, only the action's icon, the bar's height, centred; the director, Nov 15 2026)
        AB.drawIcon(cv, st.icon, math.floor((W - H) / 2), 0, (st.phase == "walk" or st.phase == "stopped") and AB.WORLD_DIM or (AB.trackAccent(T)), a, H)
        return
    end
    R(cv, 0, 0, W, H, T.borderS, a); R(cv, 1, 1, W - 2, H - 2, AB.TRACK, a)
    local acc, accB = AB.trackAccent(T)
    local function sx(i) return 2 + i * (sw + gap) end
    local function lit(i, c, f)
        R(cv, sx(i), 2, sw, sh, c, a * (f or 1))
        if c == acc then R(cv, sx(i), 2, sw, 1, accB, a * (f or 1))
        elseif c == AB._ryg then R(cv, sx(i), 2, sw, 1, AB._rygB, a * (f or 1)) end
    end
    for i = 0, n - 1 do R(cv, sx(i), 2, sw, sh, AB.TRACK_SEG, a) end
    if st.noend and st.phase ~= "stopped" then
        local c = st.phase == "walk" and AB.TRACK_DIM or acc
        local ph = (ms / 1200) % 2
        local pos = math.floor((ph < 1 and ph or 2 - ph) * (n - 1) + 0.5)
        lit(pos, c); if pos > 0 then lit(pos - 1, c, 0.35) end; if pos < n - 1 then lit(pos + 1, c, 0.35) end
    elseif st.phase == "done" then
        for i = 0, n - 1 do lit(i, T.positive) end
    else
        local f = overall(st)
        local full = math.floor(f * n)
        -- (a stopped bar always shows at least one grey segment, so it never looks like an empty one: QA, Nov 17 2026)
        if st.phase == "stopped" and full < 1 then full = 1 end
        local c = st.phase == "stopped" and AB.TRACK_DIM or acc
        if st.phase == "work" then c = AB.rygFill(T, f) or c end
        for i = 0, full - 1 do lit(i, c) end
        if st.phase == "work" and full < n then
            lit(full, c, 0.25 + 0.35 * (0.5 + 0.5 * math.sin(ms / 1000 * math.pi * 2 * 0.9)))
        end
    end
end

-- the verbose layout's width inside the thought bubble: the wider line, at least 60
function AB.verboseWidth(st)
    local L1, R1, L2, R2 = AB.verboseText(st)
    local w1 = P.textWidth(L1, "57t", 1) + (R1 ~= "" and 6 + P.textWidth(R1, "57t", 1) or 0)
    local w2 = P.textWidth(L2, "35t", 1) + (R2 ~= "" and 6 + P.textWidth(R2, "35t", 1) or 0)
    local iw = (st.noend and st.icon) and (AB.ICON_U + 4) or 0   -- (no end: its icon before the words)
    return math.max(60, iw + math.max(w1, w2))
end

-- ---------------------------------------------------------------------------
-- A JOB'S LINE (an add-on point, ZeD.API 1). An add-on whose job runs many actions in a row puts its step in the
-- thought bubble: ZeD.ActionBar.addLine(id, fn) with fn(pn) -> { head = ..., line = ..., tone = "good" | "dim" | nil }
-- or nil (no job). While an action runs, line takes the bubble's second line (the item's place); while none runs
-- (waiting, between steps), the bubble shows head over line and no bar. tone colours the head: "good" for the job's
-- end, "dim" for a stop. The bubble is the Detailed one while a line is up, whatever the Action bar setting: the
-- line is words. fn runs in pcall; an error is logged once and leaves the line out. The same id again replaces the
-- earlier one. (Hermit, Nov 28 2026: Loadouts' restock to-do no longer pins at the screen's left edge.)
-- ---------------------------------------------------------------------------
AB._lineReg = AB._lineReg or {}
function AB.addLine(id, fn)
    if type(fn) ~= "function" then return end
    for i, e in ipairs(AB._lineReg) do
        if e.id == id then AB._lineReg[i] = { id = id, fn = fn }; return end
    end
    AB._lineReg[#AB._lineReg + 1] = { id = id, fn = fn }
end

AB.LINE_MAX = 40   -- a job's line in the 3 x 5 face: capitals, cut here with three dots
function AB.lineText(s)
    s = ZeD.upper(tostring(s or ""))
    s = (s:gsub("%s+", " "):gsub("^ ", ""):gsub(" $", ""))
    if #s > AB.LINE_MAX then s = (s:sub(1, AB.LINE_MAX - 3):gsub(" $", "")) .. "..." end
    return s
end

--- Drop player pn's action end: the "DONE" (or stopped) bubble the last action leaves for a moment. For an add-on
--- whose job shows its own end (Loadouts' green check: Hermit, Nov 28 2026, "The check says done. It doesn't need to
--- say done, done."). The end lives in AB._ends[pn]; nil means none is drawn.
function AB.clearEnd(pn)
    if pn ~= nil then AB._ends[pn] = nil end
end

--- The first add-on line up for player pn, or nil.
function AB.lineFor(pn)
    for _, e in ipairs(AB._lineReg) do
        local ok, r = pcall(e.fn, pn)
        if not ok then
            if ZeD.logOnce then ZeD.logOnce("actionbar line " .. tostring(e.id), tostring(r)) end
        elseif type(r) == "table" and ((r.line and r.line ~= "") or (r.head and r.head ~= "")) then
            return r, e.id
        end
    end
    return nil
end

-- the plain box, no thought bubble: nothing in the game draws it; ZeDUI/tools/qa/test_actionbar.py
-- renders it outside the game
function AB.drawVerbose(cv, T, st, a, ms)
    local W, H = AB.sizeVerbose(st)
    R(cv, 0, 0, W, H, T.borderS, a); R(cv, 1, 1, W - 2, H - 2, ZeD.Bubbles.solid.surf1, a)
    AB.drawVerboseBody(cv, T, st, a, ms, 4, 3, W - 8)
end

-- the verbose layout with its top-left at (px, py), bw wide: L1 / R1 in the 5 x 7 face ("57t": accented capitals
-- at full height, their marks in the two rows above py, which the box and the bubble leave free), L2 / R2 in the
-- 3 x 5 face 11 below ("35t", the same: its marks in the two rows over it, so the item name reads MAÇÃ, not
-- MAÇA), the bar 18 below. The bar is the same chunky framed strip as the windows' status bars and the belt
-- hands' condition ring: a 1-unit T.borderS frame, the solid base well, a flat fill BAR_H - 2 tall inside the
-- frame; the queue's steps divide it with frame-coloured lines
AB.BAR_H = 6
function AB.drawVerboseBody(cv, T, st, a, ms, px, py, bw)
    local L1, R1, L2, R2 = AB.verboseText(st)
    local c1 = st.phase == "done" and T.positive or ((st.phase == "stopped" or st.phase == "walk") and AB._dim or T.accent)
    -- (a job's line alone: its head in the accent, the positive colour at its end, dimmed when it stopped)
    if st.phase == "job" then c1 = (st.tone == "good" and T.positive) or (st.tone == "dim" and AB._dim) or T.accent end
    local rc = st.phase == "stopped" and AB._dim or T.text
    local lc = st.phase == "stopped" and AB._dim or AB._legend
    -- P.text draws its rects at alpha 1 with the colour's rgb: the colour's own alpha and
    -- the fade go through the layer's drawRect for just these calls
    local function txt(s, x, y, c, font, align)
        if s == "" then return end
        cv.el._zedAlpha = a * (c.a or 1)
        P.text(cv, s, x, y, c, font, 1, align, nil, nil)
        cv.el._zedAlpha = 1
    end
    -- (no end: the action's icon on the left, the words beside it, and no bar)
    local iconed = st.noend and st.icon ~= nil
    local tx = px
    if iconed then
        AB.drawIcon(cv, st.icon, px, py + 1, (st.phase == "walk" or st.phase == "stopped") and AB._dim or T.accent, a)
        tx = px + AB.ICON_U + 4
    end
    txt(L1, tx, py, c1, "57t")
    txt(R1, px + bw, py, rc, "57t", "r")
    txt(L2, tx, py + 11, lc, "35t")
    txt(R2, px + bw, py + 11, lc, "35t", "r")
    if iconed or st.phase == "job" then return end   -- (a job's line alone has no bar: no action runs)
    local bh = AB.BAR_H
    local bx, by = px, py + 18
    local fx, fy, fwid, fh = bx + 1, by + 1, bw - 2, bh - 2      -- inside the frame
    R(cv, bx, by, bw, bh, AB.TRACK, a)
    local acc = AB.trackAccent(T)
    if st.noend and st.phase ~= "stopped" then
        local seg = 12
        local span = fwid + seg
        local p = ((ms / 1000 * 26) % span) - seg
        local x0, x1 = math.max(fx, math.floor(fx + p)), math.min(fx + fwid, math.floor(fx + p) + seg)
        if x1 > x0 then R(cv, x0, fy, x1 - x0, fh, st.phase == "walk" and AB.TRACK_DIM or acc, a) end
    else
        local c = st.phase == "done" and T.positive or (st.phase == "stopped" and AB.TRACK_DIM or acc)
        local f = st.phase == "done" and 1 or overall(st)
        if st.phase == "work" then c = AB.rygFill(T, f) or c end
        local w = math.floor(fwid * f + 0.5)
        if f > 0 then w = math.max(2, w) end                      -- two units at least, as the strip
        if w > 0 then R(cv, fx, fy, w, fh, c, a) end
    end
    if st.qn > 1 and st.qn <= 24 and fwid / st.qn >= 3 then
        for i = 1, st.qn - 1 do R(cv, fx + math.floor(fwid * i / st.qn + 0.5), fy, 1, fh, AB.TRACK_SEG, a) end
    end
    -- the frame, over the fill's ends
    R(cv, bx, by, bw, 1, T.borderS, a); R(cv, bx, by + bh - 1, bw, 1, T.borderS, a)
    R(cv, bx, by + 1, 1, bh - 2, T.borderS, a); R(cv, bx + bw - 1, by + 1, 1, bh - 2, T.borderS, a)
end

-- This player's HUD alpha, 0 to 1, from ZeD_HudFade.lua (the HUD fading when left alone, the director, Dec 3 2026);
-- 1 without the module (a QA sim) or with the setting Off. (type tests, not truth tests: a sim may stand the module
-- in with callable tables)
local function hudAlpha(pn)
    local HF = ZeD.HudFade
    if type(HF) ~= "table" or type(HF.alpha) ~= "function" then return 1 end
    local a = HF.alpha(pn or 0)
    if type(a) ~= "number" then return 1 end
    return a
end

-- ---------------------------------------------------------------------------
-- the layer: one small top-level element per local player, moved to the head
-- every frame; never takes the pointer
-- ---------------------------------------------------------------------------
ZeD_ActionBarLayer = ZeD_ActionBarLayer or ZeD_Panel:derive("ZeD_ActionBarLayer")

function ZeD_ActionBarLayer:new(playerNum)
    local o = ZeD_Panel:new(0, 0, 1, 1)
    setmetatable(o, self)
    self.__index = self
    o.playerNum = playerNum or 0
    o._zedLabel = "Action bar"
    o.anchorBottom, o.anchorRight = false, false
    o.keepOnScreen = false
    o.wantMouseEvents = false
    return o
end

function ZeD_ActionBarLayer:instantiate()
    ZeD_Panel.instantiate(self)
    pcall(function() self.javaObject:setConsumeMouseEvents(false) end)
end

function ZeD_ActionBarLayer:onMouseMove() return false end
function ZeD_ActionBarLayer:onMouseMoveOutside() end
function ZeD_ActionBarLayer:onMouseDown() return false end
function ZeD_ActionBarLayer:onMouseUp() return false end
function ZeD_ActionBarLayer:onRightMouseDown() return false end
function ZeD_ActionBarLayer:onRightMouseUp() return false end
function ZeD_ActionBarLayer:onMouseWheel() return false end

-- P.text draws with alpha 1; route its rects through the bar's fade
function ZeD_ActionBarLayer:drawRect(x, y, w, h, a, r, g, b)
    ISUIElement.drawRect(self, x, y, w, h, a * (self._zedAlpha or 1), r, g, b)
end

--- The multiple: ZeD's root scale as a whole number, times vanilla's size option (1-4).
function AB.k()
    local root = (ZeD.Scale and ZeD.Scale.root and ZeD.Scale.root()) or 1
    local opt = 1
    pcall(function() opt = getCore():getOptionActionProgressBarSize() or 1 end)
    return P.k(root) * math.max(1, math.min(4, opt))
end

--- The top of the head on screen (UI coordinates).
function AB.headScreen(pn, chr)
    local x, y, z = chr:getX(), chr:getY(), chr:getZ()
    local sx = isoToScreenX(pn, x, y, z + AB.HEAD_Z)
    local sy = isoToScreenY(pn, x, y, z + AB.HEAD_Z)
    return sx, sy
end

function ZeD_ActionBarLayer:prerender()
    local T = ZeD.T
    local pn = self.playerNum
    local chr = getSpecificPlayer(pn)
    self._drawSt, self._drawSp, self._drawNotes = nil, nil, nil
    if not T or not chr or chr:isDead() or chr:isAsleep() then return end
    local ms = nowMs()
    -- an add-on's job line first: its job may drop the last action's end this frame (AB.clearEnd)
    local job = (#AB._lineReg > 0) and AB.lineFor(pn) or nil
    local ok, st = pcall(AB.state, chr, pn)
    if not ok then st = nil end
    local a = 1
    if st then
        AB._last[pn] = st
        AB._ends[pn] = nil
    else
        local e = AB._ends[pn]
        if e then
            a = endAlpha(e)
            if a then st = e.st else AB._ends[pn] = nil end
        end
    end
    if not a or a <= 0 then st = nil end
    -- an add-on's job line (AB.addLine): under a running action's name, or the bubble's two lines when none runs
    if job then
        if st then
            st.jobLine = (job.line and job.line ~= "") and AB.lineText(job.line) or nil
        else
            local js = self._jobSt or {}
            self._jobSt = js
            js.phase, js.label, js.item, js.tone = "job", AB.lineText(job.head or ""), AB.lineText(job.line or ""), job.tone
            js.noend, js.frac, js.qi, js.qn, js.el, js.icon, js.jobLine = true, 0, 0, 1, 0, nil, nil
            st, a = js, 1
        end
    elseif st then
        st.jobLine = nil
    end
    -- The HUD fading when left alone takes the bar with it, by the bar's own alpha (the same path as the end's fade):
    -- not the layer's draws, as the speech and the overhead notes on this layer stay. At 0 the bar leaves the layout
    -- and the speech stands alone.
    local hf = hudAlpha(pn)
    if st and hf < 0.999 then
        if hf <= 0.002 then st = nil else a = a * hf end
    end
    -- what the character says over their head (ZeD_Bubbles: read from the engine, drawn here)
    local Bb = ZeD.Bubbles
    pcall(Bb.poll, pn, chr)
    local sp, spA = Bb.current(pn, chr, ms)
    -- the overhead notes (ZeD_HaloText.lua hands them to ZeD_Bubbles)
    local notes = Bb.notes(pn, ms)
    if not st and not sp and not notes then return end
    -- colours that are not tokens of their own, synced in place (no allocation per frame)
    AB._dim = AB._dim or {}; ZeD.colorSync(AB._dim, T.text, (T.text.a or 1) * 0.55)
    AB._legend = AB._legend or {}; ZeD.colorSync(AB._legend, T.text, (T.text.a or 1) * 0.70)
    Bb.syncColours(T)
    local mode = AB.mode()
    local k = AB.k()
    local hx, hy = AB.headScreen(pn, chr)
    if not hx then return end
    local HX, HY = math.floor(hx + 0.5), math.floor(hy + 0.5)
    local screenR = nil
    pcall(function() screenR = getPlayerScreenLeft(pn) + getPlayerScreenWidth(pn) end)
    screenR = screenR or getCore():getScreenWidth()
    -- the parts in head-relative units (ZeD_Bubbles.layout), the simple bar in screen pixels as before
    local L = self._lay or {}
    self._lay = L
    local W, H = AB.sizeSimple()
    -- (a job's line is words: the Detailed bubble while one is up, whatever the setting)
    local bar = st and ((mode == "simple" and not job) and "simple" or "thought") or nil
    Bb.layout(L, bar, st and bar == "thought" and AB.verboseWidth(st) or 0, sp, math.floor((screenR - HX) / k), W, H, AB.GAP)
    Bb.layoutNotes(L, notes, math.floor((screenR - HX) / k))
    local x0, y0, x1, y1 = HX + L.x0 * k, HY + L.y0 * k, HX + L.x1 * k, HY + L.y1 * k
    if bar == "simple" then
        L.px = math.floor(hx - W * k / 2 + 0.5)
        L.py = math.floor(hy - (AB.GAP + H) * k + 0.5)
        if not sp and not notes then x0, y0, x1, y1 = L.px, L.py, L.px + W * k, L.py + H * k end
        x0, y0 = math.min(x0, L.px), math.min(y0, L.py)
        x1, y1 = math.max(x1, L.px + W * k), math.max(y1, L.py + H * k)
    end
    if self:getX() ~= x0 then self:setX(x0) end
    if self:getY() ~= y0 then self:setY(y0) end
    if self:getWidth() ~= x1 - x0 then self:setWidth(x1 - x0) end
    if self:getHeight() ~= y1 - y0 then self:setHeight(y1 - y0) end
    L.ox, L.oy = HX - x0, HY - y0
    self._drawSt, self._drawA, self._drawMode, self._k, self._ms = st, a, mode, k, ms
    self._drawSp, self._drawSpA = sp, spA
    self._drawNotes = notes
end

-- The action bar itself, Simple or Detailed. (Nov 17 2026, the director: the action bars are light, as the tooltips
-- and the moodle's bubble are, whatever the theme. render runs this inside ZeD.Balloon.inLight, so ZeD.T is the
-- tooltips' light palette here; the colors synced from the theme in prerender, the dimmed words and the bubbles'
-- shared fill, are synced again from it first.)
local function drawBar(self, st, L, k, cv)
    local T = ZeD.T
    ZeD.colorSync(AB._dim, T.text, (T.text.a or 1) * 0.55)
    ZeD.colorSync(AB._legend, T.text, (T.text.a or 1) * 0.70)
    ZeD.Bubbles.syncColours(T)
    if L.bar == "simple" then
        AB.drawSimple(P.canvas(self, L.px - self:getX(), L.py - self:getY(), k), T, st, self._drawA, self._ms)
    else
        ZeD.Bubbles.drawThought(cv, T, L, self._drawA)
        AB.drawVerboseBody(cv, T, st, self._drawA, self._ms, L.tx + ZeD.Bubbles.THOUGHT_PAD, L.ty + 5, L.iw)
    end
end

-- Everything over the head in the light palette (render runs it inside ZeD.Balloon.inLight): the bar, the speech, the
-- notes. The shared colors are synced from the palette first (drawBar does it when there is a bar).
local function drawOverhead(self, st, sp, L, k, cv)
    local LT = ZeD.T
    if st then
        drawBar(self, st, L, k, cv)
    else
        ZeD.colorSync(AB._dim, LT.text, (LT.text.a or 1) * 0.55)
        ZeD.colorSync(AB._legend, LT.text, (LT.text.a or 1) * 0.70)
        ZeD.Bubbles.syncColours(LT)
    end
    if sp then ZeD.Bubbles.drawSpeech(cv, LT, L, self._drawSpA) end
    if self._drawNotes then ZeD.Bubbles.drawNotes(cv, LT, L) end
end

function ZeD_ActionBarLayer:render()
    local st, sp = self._drawSt, self._drawSp
    if not st and not sp and not self._drawNotes then return end
    local T = ZeD.T
    local L, k = self._lay, self._k
    local cv = P.canvas(self, L.ox, L.oy, k)
    self._zedAlpha = 1
    -- (the director, the same day: "any tooltips, any bubbles ... need to be light": the speech and the overhead
    -- notes, the speed and pause bubble among them, draw in the light palette too, after the bar)
    local Bl = ZeD.Balloon
    if Bl and Bl.inLight then Bl.inLight(drawOverhead, self, st, sp, L, k, cv) else drawOverhead(self, st, sp, L, k, cv) end
    -- (the theme's own colors back in the shared places for whatever draws from them next)
    ZeD.colorSync(AB._dim, T.text, (T.text.a or 1) * 0.55)
    ZeD.colorSync(AB._legend, T.text, (T.text.a or 1) * 0.70)
    ZeD.Bubbles.syncColours(T)
    self._zedAlpha = 1
end

-- ---------------------------------------------------------------------------
-- lifecycle: one layer per local player, behind the windows
-- ---------------------------------------------------------------------------
AB._layers = AB._layers or {}
function AB.install(playerNum)
    playerNum = playerNum or 0
    if AB._layers[playerNum] then return AB._layers[playerNum] end
    local layer = ZeD_ActionBarLayer:new(playerNum)
    layer:initialise()
    -- (split view: players 2 to 4 draw it in their own theme, PlayerTheme.lua; the first player's is left as it is)
    if ZeD.Theme and ZeD.Theme.adopt then ZeD.Theme.adopt(layer) end
    layer:addToUIManager()
    layer:setVisible(not ZeD.Safe.on())
    pcall(function() layer:backMost() end)
    AB._layers[playerNum] = layer
    print("[ZeD] ActionBar: layer installed for player " .. tostring(playerNum) .. " (" .. AB.mode() .. ")")
    return layer
end

-- Safe mode: the engine's bar comes back (also for the actions already running, which
-- were switched off when they were created) and our layers hide; ZeD back, the reverse.
local function setEngineBars(on)
    for pn, _ in pairs(AB._layers) do
        local chr = getSpecificPlayer(pn)
        local q = chr and queueOf(chr)
        local list = q and q.queue
        for i = 1, list and #list or 0 do
            local a = list[i]
            -- only the ones ZeD took the bar from: vanilla's own "no bar" stays
            if a.action and a._zedBar then
                pcall(function() a.action:setUseProgressBar(on) end)
            end
        end
    end
end
local function setLayersShown(shown)
    for _, layer in pairs(AB._layers) do layer:setVisible(shown) end
end
ZeD.Safe.register("action bar", {
    leave = function() setEngineBars(true); setLayersShown(false) end,
    enter = function() setEngineBars(false); setLayersShown(true) end,
})

Events.OnGameStart.Add(function() AB._layers = {}; AB._jobs = {}; AB._ends = {}; AB._last = {}; AB.install(0) end)
Events.OnCreatePlayer.Add(function(playerNum) if playerNum and playerNum > 0 then AB.install(playerNum) end end)

print("[ZeD] ActionBar: module loaded")
return AB
