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
--   * The Skills tab hides a Lifestyle skill switched off in the sandbox; a gadget's stats go on ZeD's item card.
--   * The mod's note keeps its size from the game alone, and the main menu's bubbles show over ZeD's desk
--     (Hermit's calls, Dec 3 2026).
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

-- ---------------------------------------------------------------------------
-- Moodles: the mod's in ZeD's moodle column (punch 284, piece 1)
-- ---------------------------------------------------------------------------
-- (Hermit, Dec 3 2026: "instead of Moodle showing up with our Moodles".) The mod keeps its 35 moodles in the
-- player's modData (LSMoodles[name] = { Value, Level, Tiers, Icon, Alignment }) and draws each as its own element
-- (LSMoodleManager.newType), stacked under where the game's column would be. ZeD's column moves the game's, so they
-- ended up apart. Here they are handed to ZeD (ZeD.Moodles.addExtra): ZeD draws them after the game's, with its
-- balloon and notices, and the mod's own elements stay hidden while it does. The level, the picture and the words
-- follow the mod's own rules (LSMoodleManager.lua: ISMoodles.level, getMoodleIconText); the level is written back
-- to the modData as the mod's own drawing does, since its other code reads it.
L.MOODLES = {}   -- the mod's order (Properties/MoodleProperties.lua), read once
local function moodleNames()
    if L.MOODLES[1] then return L.MOODLES end
    local ok, props = pcall(require, "Properties/MoodleProperties")
    if ok and type(props) == "table" then
        for _, v in ipairs(props) do if v.name then L.MOODLES[#L.MOODLES + 1] = v.name end end
    end
    return L.MOODLES
end

-- A moodle's level from its value (ISMoodles.level)
function L.moodleLevel(value)
    value = tonumber(value) or 0
    if value >= 0.7 then return 4 elseif value >= 0.5 then return 3
    elseif value >= 0.3 then return 2 elseif value >= 0.15 then return 1 end
    return 0
end

-- A moodle's picture file and its two text keys for a level (getMoodleIconText): Tiers is how many extra pictures
-- it has, Icon how they are used (1: one picture, a text per level; 2: a picture per level, one text; 3: one of each)
function L.moodleArt(name, level, rec)
    local tiers, how = tonumber(rec and rec.Tiers) or 0, tonumber(rec and rec.Icon) or 0
    local icon, text, desc = name .. ".png", "Moodles_" .. name .. "_L1", "Moodles_" .. name .. "_L1_desc"
    if how == 3 then return icon, text, desc end
    if level == 4 and (tiers == 3 or how == 1) then
        icon, text, desc = name .. "3.png", "Moodles_" .. name .. "_L4", "Moodles_" .. name .. "_L4_desc"
    elseif level >= 3 and (tiers >= 2 or how == 1) then
        icon, text, desc = name .. "2.png", "Moodles_" .. name .. "_L3", "Moodles_" .. name .. "_L3_desc"
    elseif level >= 2 and (tiers >= 1 or how == 1) then
        icon, text, desc = name .. "1.png", "Moodles_" .. name .. "_L2", "Moodles_" .. name .. "_L2_desc"
    end
    if how == 1 then icon = name .. ".png"
    elseif how == 2 then text, desc = "Moodles_" .. name .. "_L1", "Moodles_" .. name .. "_L1_desc" end
    return icon, text, desc
end

local moodleTex = {}
local function moodlePicture(file, size)
    local k = tostring(size) .. "/" .. file
    local t = moodleTex[k]
    if t == nil then
        t = getTexture("media/ui/moodles/" .. tostring(size) .. "/" .. file) or getTexture("media/ui/moodles/" .. file) or false
        moodleTex[k] = t
    end
    return t or nil
end

-- ZeD's extras source: the lit ones, in the mod's order, for the player the mod keeps them for (the first)
function L.listMoodles(player, playerNum, size, out)
    if (playerNum or 0) ~= 0 or not player then return end
    local data = player:getModData()
    local all = data and data.LSMoodles
    if type(all) ~= "table" then return end
    for _, name in ipairs(moodleNames()) do
        local rec = all[name]
        if type(rec) == "table" then
            local lvl = L.moodleLevel(rec.Value)
            if rec.Level ~= lvl then rec.Level = lvl end        -- (the mod's drawing writes it back; hidden, ZeD does)
            if lvl > 0 then
                local file, tk, dk = L.moodleArt(name, lvl, rec)
                local title = getText(tk)
                if name == "WasTaughtSkill" and data.WasTaughtLast then
                    title = title .. " (" .. getText("IGUI_perks_" .. tostring(data.WasTaughtLast)) .. ")"
                end
                out[#out + 1] = { key = "LS:" .. name, level = lvl, gbn = (rec.Alignment == "Bad") and 2 or 1,
                    tex = moodlePicture(file, size), name = title, desc = getText(dk) }
            end
        end
    end
end

-- True while ZeD shows them (the mod's own then hide)
function L.moodlesInZeD()
    local M = ZeD.Moodles
    return M and M.extrasShown and M.extrasShown(0) == true or false
end

-- The mod's elements, one per moodle (newest per name): hidden while ZeD shows the moodles, back when it does not
L._moodleEls = {}
local function wrapMoodles()
    if not (LSMoodleManager and LSMoodleManager.newType) or LSMoodleManager._zedWrapped then return end
    local orig = LSMoodleManager.newType
    LSMoodleManager.newType = function(player, name)
        local el = orig(player, name)
        if type(el) == "table" then
            local r, u = el.render, el.update
            el.render = function(self) if L.moodlesInZeD() then return end return r(self) end
            el.update = function(self)
                if L.moodlesInZeD() then if self:isVisible() then self:setVisible(false) end return end
                return u(self)
            end
            L._moodleEls[name] = el
        end
        return el
    end
    LSMoodleManager._zedWrapped = true
end
pcall(require, "LSMoodleManager")
wrapMoodles()

function L.moodleTick()
    local inZeD = L.moodlesInZeD()
    for _, el in pairs(L._moodleEls) do
        if inZeD then
            if el:isVisible() then el:setVisible(false) end
        elseif not el:isVisible() and (ISUIHandler == nil or ISUIHandler.allUIVisible ~= false)
            and not (MainScreen and MainScreen.instance and MainScreen.instance:isVisible()) then
            el:setVisible(true)                                -- (as the mod's own update shows it)
        end
    end
end
if Events and Events.OnTick then Events.OnTick.Add(function() pcall(L.moodleTick) end) end

pcall(require, "ZeD/ZeD_Moodles")
if ZeD.Moodles and ZeD.Moodles.addExtra then
    ZeD.Moodles.addExtra({ id = MOD_ID, list = L.listMoodles })
end

-- ---------------------------------------------------------------------------
-- The mod's note (LSNote, top right): its size as with the game alone
-- ---------------------------------------------------------------------------
-- (Hermit, Dec 3 2026: "Fit the note".) The note measures and draws its words in the game's small type, and ZeD's
-- fonts.txt puts ZeD's wide Fira Mono Bold in that slot, so the note grew to its widest step and wrapped onto more
-- lines (QA, 4K: 700x378 with ZeD, 560x223 alone). Here it takes ZeD's narrowest content type, Fira Sans
-- Condensed (the F5 role, in the player's text size), and is sized again by the mod's own steps with it. It also
-- starts under ZeD's corner watch when the two would touch (QA, 1280x800: its buttons ran into the watch).
L.NOTE_STAGES = {   -- (LSNote.new's: lines the longest line may wrap to, the least text width, the most note width)
    { 1, 260, 360 }, { 2, 300, 460 }, { 3, 340, 560 }, { 4, 380, 700 },
}

local function noteLines(text)
    if LSUtil and LSUtil.splitLiteral then
        local ok, t = pcall(LSUtil.splitLiteral, text, "<LINE>")
        if ok and type(t) == "table" then return t end
    end
    local t = {}
    for line in (text .. "<LINE>"):gmatch("(.-)<LINE>") do t[#t + 1] = line end
    return t
end

-- The note's width, height and how far it moved left, for text in font (LSNote.new's rule, with ZeD's type)
function L.noteSize(font, text, w, h, hasTex, measureX, measureY)
    text = tostring(text or "")
    local spaceW = hasTex and 0 or 35
    local largest = 0
    for _, line in ipairs(noteLines(text)) do
        local lw = measureX(font, line)
        if lw > largest then largest = lw end
    end
    local panelW = w - (62 - spaceW)
    local addW, step = 0, 10
    if largest > panelW then
        for _, st in ipairs(L.NOTE_STAGES) do
            local need = math.ceil(largest / st[1])
            local target = math.max(need, st[2])
            while panelW < target and (w + addW + step) <= st[3] do
                addW = addW + step
                panelW = (w + addW) - (62 - spaceW)
            end
            if panelW >= need then break end
        end
    end
    local textH = measureY(font, text)
    if textH + 10 > h then h = textH + 10 end
    return w + addW, h, addW, textH
end

-- The top of the screen the note may start at: under ZeD's corner watch when it would overlap it, else nil
local function watchBottomOver(x, w)
    local W = ZeD.Watch and ZeD.Watch.getInstance and ZeD.Watch.getInstance()
    if not (W and W:getIsVisible() and W:getHeight() > 0 and not W._belt) then return nil end
    local wx = W:getAbsoluteX()
    if x + w <= wx or x >= wx + W:getWidth() then return nil end
    return math.floor(W:getAbsoluteY() + W:getHeight() + ZeD.T.px(10))
end

function L.fitNote(o, x, y, w, h, args)
    local T = ZeD.T
    local font = T and T.fontF5
    if not (o and font and type(args) == "table") then return end
    local tm = getTextManager()
    local nw, nh, addW, textH = L.noteSize(font, args[2], w, h, o.tileTex,
        function(f, s) return tm:MeasureStringX(f, s) end, function(f, s) return tm:MeasureStringY(f, s) end)
    o.font = font
    o.x, o.width, o.height, o.textH = x - addW, nw, nh, textH
    local top = watchBottomOver(o.x, nw)
    if top and o.y < top then o.y = top end
end

local function wrapNote()
    if not (LSNote and LSNote.new) or LSNote._zedFit then return end
    local orig = LSNote.new
    LSNote.new = function(self, x, y, w, h, args)
        local o = orig(self, x, y, w, h, args)
        local ok, err = pcall(L.fitNote, o, x, y, w, h, args)
        if not ok then print("[ZeD] Lifestyle note: " .. tostring(err)) end
        return o
    end
    LSNote._zedFit = true
end
pcall(require, "ISUI/LSNote")
wrapNote()
if not LSNote and Events and Events.OnGameStart then Events.OnGameStart.Add(wrapNote) end

-- ---------------------------------------------------------------------------
-- The main menu: the mod's bubbles over ZeD's desk
-- ---------------------------------------------------------------------------
-- (Hermit, Dec 3 2026: "Show them over the desk".) The mod puts four bubbles (music, disco, home, art) at the bottom
-- right of the game's menu screen, and a framed picture that shows while one is pointed at. ZeD's desk is a child of
-- the same screen added after them, so it covered them. Once the desk is there they are added again, so they draw
-- after it (a child added last draws last), and they hide while one of the desk's windows is open, as they hide
-- with the game's own screens.
L.MENU_PARTS = { "bubble_music", "bubble_disco", "bubble_home", "bubble_art",
    "LSMenuScreenshotFrame", "LSMenuScreenshot", "LSMenuScreenshot2" }
L.BUBBLES = { "bubble_music", "bubble_disco", "bubble_home", "bubble_art" }

function L.menuFrame()
    local m = MainScreen and MainScreen.instance
    local MM = ZeD.MainMenu
    if not (m and MM and MM.isUp and MM.root and not m.inGame) then return end
    local ok, up = pcall(MM.isUp, m)
    if not (ok and up) then return end
    -- over the desk, once for each desk (in the mod's order: the bubbles, then the picture over them)
    if m._zedLSOver ~= MM.root then
        for _, k in ipairs(L.MENU_PARTS) do
            local e = m[k]
            if e and e.javaObject then m:removeChild(e); m:addChild(e) end
        end
        m._zedLSOver = MM.root
    end
    local main = MM.view == "main" and MM.root:isVisible()
    for _, k in ipairs(L.BUBBLES) do
        local b = m[k]
        if b and b:isVisible() ~= main then b:setVisible(main) end
    end
end
if Events and Events.OnPreUIDraw then Events.OnPreUIDraw.Add(function() pcall(L.menuFrame) end) end
