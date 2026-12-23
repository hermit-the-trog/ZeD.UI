-- ZeDUI/tools/qa/lifestyle_looks_sim.lua  (Dec 3 2026, Build; punch list 284 piece 4, Lifestyle: Hobbies)
-- The mod's looks in ZeD's Character window. With no game running, the real
-- ModSupport/LifestyleHobbies_Looks.lua runs on a stub player, and the mod's own mirror window code
-- (LSMirrorMenu.lua, from the Workshop copy when it is on disk) runs under it. It checks:
--   without the mod on the file does nothing; ZeD's words are in its English file;
--   Beauty: on with the mod's Art switch only; the moodle lit now, or none; the mod's help read into parts (heads,
--   lines, the gaps); the section's height (none while off or for a second player); it draws its head, the moodle and
--   Show scores; Show scores asks for the mod's overlay while the page draws and goes off once it has not; the
--   pointer on ZeD's Beauty moodle asks for it too; the overlay is handed a panel that says what is wanted; the mod's
--   icon hides while ZeD's Character window is in use and comes back in its safe mode;
--   the Identity page's sections: Beauty and the mirror register, the page calls each part;
--   the mirror: the mod's window is made but not drawn, the Character window opens on Identity and the section
--   asks to be scrolled to; the categories with rows (hair, beard, dye, make-up), the words (the game's hair and
--   make-up names); a row tried on (hair model, dye color and the dye kept, make-up worn), Changed, Undo this change
--   (the mod's reset), Remove and putting it back, Undo all, Apply (the mod's Confirm: the dye used, the flag down,
--   the section gone), Discard (everything back), the Character window closed discards;
--   the wardrobe: Set asks the game's question with the mod's lines; Yes does the mod's setClothes, No nothing.
-- (Dec 22 2026: Lifestyle 0.4.1.1's mirror asks for its own ISUI/LSUIScale.lua, which scales its windows when the game's
-- Medium letters are tall enough. The sim gives it that file.)
-- Run from the repo root:  lua51 ZeDUI/tools/qa/lifestyle_looks_sim.lua [the Medium font's height, 33; 12 is no scaling]
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]lifestyle_looks_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end

local EN = {
    IGUI_PaintingBeauty = "Beauty", IGUI_T_Beauty_Title = "Beauty and Aesthetics",
    IGUI_T_Beauty_Body = "Beauty is a need.",
    IGUI_T_Beauty_Body2 = " <H1> Beauty Scores <LINE><IMAGECENTRE:media/ui/tutorial/Beauty_02.png><LINE><LINE><LEFT><TEXT> Every place has a score: <LINE><LINE> - Clean spaces <LINE> - Art <LINE><LINE> Hover to see.",
    ContextMenu_H_Appearance = "Change Appearance",
    IGUI_Hair_Bald = "Bald", IGUI_Hair_Short = "Short", IGUI_Hair_Long = "Long", IGUI_Beard_None = "Clean Shaven",
    IGUI_Beard_Goatee = "Goatee", MakeUpCategory_Lips = "Lips", MakeUpType_LipsRed = "Red lipstick",
    Tooltip_H_CloseSave = "Close and Apply Changes", Tooltip_H_CloseNoSave = "Close and Discard Changes",
    Tooltip_H_ResetAll = "Reset All Changes", Tooltip_H_ResetSpecific = "Reset Changes (this category)",
    Tooltip_H_RemoveMakeupCat = "Remove Makeup (this category)",
    UI_WardrobeText = "Replace the configuration for this outfit", UI_WardrobeText2 = "This action cannot be undone",
    UI_WardrobeText3 = "Are you sure?",
}
getText = function(k) return EN[k] or k end
local defaults = {}
ZeD = { tr = function(k, a)
    local v = defaults[k] or k
    if a ~= nil then v = v:gsub("%%1", tostring(a)) end
    return v
end }
ZeD.trDefaults = function(t) for k, v in pairs(t) do defaults[k] = v end end

local supp = ROOT .. "42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_Looks.lua"
local MODS = {}
getActivatedMods = function()
    return { size = function() return #MODS end, get = function(_, i) return MODS[i + 1] end }
end
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(supp)
check("with the mod off the file does nothing", not ZeD.ModSupport)

-- the game's pieces the file reaches
local TICKS, STARTS = {}, {}
Events = { OnTick = { Add = function(fn) TICKS[#TICKS + 1] = fn end },
           OnGameStart = { Add = function(fn) STARTS[#STARTS + 1] = fn end } }
local NOW = 10000
getTimestampMs = function() return NOW end
local function tick() for _, fn in ipairs(TICKS) do fn() end end
local SOUNDS = {}
getSoundManager = function() return { playUISound = function(_, n) SOUNDS[#SOUNDS + 1] = n end } end
SandboxVars = { Text = { DividerArt = true } }
isClient = function() return false end
sendVisual = function() end
triggerEvent = function() end
ImmutableColor = { new = function(r, g, b, a) return { r = r, g = g, b = b, a = a } end }
instanceof = function(o, cls) return type(o) == "table" and o.isItem == true and cls == "InventoryItem" end
luautils = { haveToBeTransfered = function() return false end }

-- the make-up the game has (two lipsticks, one foundation), worn at a location per category
local LOC = { Lips = "MakeUp_Lips", FullFace = "MakeUp_FullFace" }
MakeUpDefinitions = { makeup = {
    { name = "LipsRed", category = "Lips", item = "Base.MakeUp_LipsRed" },
    { name = "LipsBlack", category = "Lips", item = "Base.MakeUp_LipsBlack" },
    { name = "FullFaceWhite", category = "FullFace", item = "Base.MakeUp_FullFaceWhite" },
} }
local function catOf(full) for _, d in ipairs(MakeUpDefinitions.makeup) do if d.item == full then return d.category end end end
local NAMES = { ["Base.MakeUp_LipsBlack"] = "Black Lipstick", ["Base.MakeUp_FullFaceWhite"] = "White Face Paint" }
local made = 0
instanceItem = function(full)
    made = made + 1
    local cat = catOf(full)
    return { isItem = true, full = full, n = made,
        getBodyLocation = function() return LOC[cat] end, getDisplayName = function() return NAMES[full] or full end,
        getFullType = function() return full end }
end
getScriptManager = function()
    return { FindItem = function(_, t) return { getDisplayName = function() return "NAME:" .. t end } end }
end
getBeardStylesInstance = function() return { FindStyle = function(_, n) return { getLevel = function() return (n ~= "") and 2 or 0 end } end } end

-- the player
local MD = { LSMoodles = {} }
local HV = { hair = "Long", beard = "Goatee", hairColor = { r = 0.1 }, beardColor = { r = 0.2 } }
function HV:getHairModel() return self.hair end
function HV:setHairModel(n) self.hair = n end
function HV:getBeardModel() return self.beard end
function HV:setBeardModel(n) self.beard = n end
function HV:getHairColor() return self.hairColor end
function HV:setHairColor(c) self.hairColor = c end
function HV:getBeardColor() return self.beardColor end
function HV:setBeardColor(c) self.beardColor = c end
local WORN = {}
local INV = {}
local P = {
    getModData = function() return MD end, getPlayerNum = function() return 0 end, isDead = function() return false end,
    isFemale = function() return false end, getHumanVisual = function() return HV end,
    getWornItem = function(_, loc) return WORN[loc] end,
    setWornItem = function(_, loc, it) WORN[loc] = it end,
    removeWornItem = function(_, it) for k, v in pairs(WORN) do if v == it then WORN[k] = nil end end end,
    resetModel = function() end,
    getInventory = function() return {
        AddItem = function(_, it) INV[#INV + 1] = it end,
        contains = function(_, it) for _, v in ipairs(INV) do if v == it then return true end end return false end,
        Remove = function(_, it) for i, v in ipairs(INV) do if v == it then table.remove(INV, i) return end end end,
    } end,
}
getPlayer = function() return P end
getSpecificPlayer = function() return P end

-- ZeD's pieces
local OPENED = {}
local OPEN = true
ZeD_CharacterWindow = { openTab = function(pn, tab) OPENED[#OPENED + 1] = tab; return true end,
    isOpen = function() return OPEN end }
ZeD.windowsFor = function() return true end
local SAFE = false
ZeD.Safe = { on = function(k) return SAFE and k == "charinfo" end }
local SECTIONS = {}
ZeD.IdentityTab = { addSection = function(def) SECTIONS[def.id] = def end }
local HOVERED = nil
ZeD.Moodles = { hoveredKey = function() return HOVERED end }
ZeD.uiSound = function(n) SOUNDS[#SOUNDS + 1] = n end
ZeD.ModSupport = { Lifestyle = { listMoodles = function(p, pn, size, out)
    local r = MD.LSMoodles.BeautyGood
    if r and r.Value > 0 then out[#out + 1] = { key = "LS:BeautyGood", level = 2, name = "Refreshed by Beauty", desc = "Lingers.", tex = { t = 1 } } end
end } }

-- the mod's overlay, and its icon
local OVERLAYS = {}
LSMoodleManager = { BUIInstance = false }
LSBeautyScore = {}
function LSBeautyScore:new(panel, player, fromMoodle)
    local o = { mainPanel = panel, character = player, fromMoodle = fromMoodle, added = false }
    o.initialise = function(self) self.floorList = { {} } end
    o.close = function(self) self.closed = true; LSMoodleManager.BUIInstance = false end
    o.addToUIManager = function(self) self.added = true; OVERLAYS[#OVERLAYS + 1] = self end
    return o
end
local iconUpdates = 0
LSBeautyScoreIcon = { update = function(self) iconUpdates = iconUpdates + 1 end }

-- the wardrobe's functions
local SETS = {}
local origSet = 0
LSWardrobeContextMenu = {
    onSetAction = function(character, optiontype) origSet = origSet + 1 end,
    setClothes = function(character, name) SETS[#SETS + 1] = name end,
}
local DIALOGS = {}
ISModalDialog = { new = function(cls, x, y, w, h, text, yesno, target, onclick, pn, p1, p2)
    local d = { text = text, yesno = yesno, target = target, onclick = onclick, p1 = p1, p2 = p2 }
    d.initialise = function() end
    d.addToUIManager = function(self) DIALOGS[#DIALOGS + 1] = self end
    return d
end }

-- the mod's mirror window: its own file when the Workshop copy is on disk
local MIRROR_FILE = "E:/Project Zomboid/steamapps/workshop/content/108600/3403870858/mods/Lifestyle/common/media/lua/client/ISUI/LSMirrorMenu.lua"
local haveMirror = io.open(MIRROR_FILE, "rb")
if haveMirror then haveMirror:close() end
if haveMirror then
    local MED = tonumber(arg and arg[1]) or 33
    UIFont = { Small = "Small", Medium = "Medium", Large = "Large" }
    getTextManager = function() return { getFontHeight = function(_, f) return f == "Medium" and MED or 12 end } end
    LS_AMcache = {}
    LS_PatchUtils = { hasCompatMod = function() return false end }
    ISPanelJoypad = { new = function() return { noBackground = function() end } end }
    function ISPanelJoypad:derive(name) local c = {}; c.__index = c; return setmetatable(c, { __index = self }) end
    package.preload["ISUI/ISPanelJoypad"] = function() end
    for _, n in ipairs({ "ISUIElement", "ISPanel", "ISButton", "ISImage", "ISRichTextPanel", "ISScrollingListBox", "ISTextEntryBox", "ISComboBox", "ISLabel" }) do
        package.preload["ISUI/" .. n] = package.preload["ISUI/" .. n] or function() end
    end
    package.preload["ISUI/LSUIScale"] = function() dofile((string.gsub(MIRROR_FILE, "LSMirrorMenu", "LSUIScale"))) end
    ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
    dofile(MIRROR_FILE)
end

MODS = { "\\LifestyleHobbies" }
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(supp)
local LK = ZeD.ModSupport and ZeD.ModSupport.LifestyleLooks
check("with the mod on the file loads", LK ~= nil)
if not LK then print("lifestyle_looks_sim: " .. checks .. " checks, " .. failed .. " failed"); os.exit(1) end
for _, fn in ipairs(STARTS) do fn() end

do
    local f = assert(io.open(ROOT .. "42/media/lua/shared/Translate/EN/UI.json", "rb")); local en = f:read("*a"); f:close()
    local n = 0
    for k, v in pairs(defaults) do
        n = n + 1
        local esc = v:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
        check("UI.json has " .. k .. " as the code's English", en:find('"' .. k .. '": "' .. esc .. '"') ~= nil)
    end
    check("ZeD's own words: Beauty's 7 and the mirror's 21", n == 28, n)
end

-- ---------------------------------------------------------------------------
-- Beauty: the data
-- ---------------------------------------------------------------------------
check("Beauty on with the mod's Art switch", LK.beautyOn() == true)
SandboxVars.Text.DividerArt = false
check("Beauty off without it", LK.beautyOn() == false)
SandboxVars.Text.DividerArt = true
check("no beauty moodle lit: none", LK.beautyNow(P) == nil)
MD.LSMoodles.BeautyGood = { Value = 0.4 }
local bn = LK.beautyNow(P)
check("the lit moodle, as ZeD's column has it", bn and bn.name == "Refreshed by Beauty" and bn.good == true and bn.tex ~= nil)
local parts = LK.aboutParts()
check("the help in parts", #parts == 2, #parts)
check("the first part's head is the title", parts[1].head == "Beauty and Aesthetics" and parts[1].lines[1].text == "Beauty is a need.")
check("a part's <H1> words are its head", parts[2].head == "Beauty Scores", parts[2].head)
local l2 = parts[2].lines
check("its lines, the picture left out", #l2 == 4 and l2[1].text == "Every place has a score:" and l2[2].text == "- Clean spaces"
    and l2[3].text == "- Art" and l2[4].text == "Hover to see.", #l2)
check("a blank line is a gap before the next", l2[1].gap == false and l2[2].gap == true and l2[3].gap == false and l2[4].gap == true)

-- ---------------------------------------------------------------------------
-- Beauty: the section
-- ---------------------------------------------------------------------------
check("the Beauty section registers", SECTIONS.lsbeauty ~= nil and SECTIONS.lsbeauty.order == 20)
check("the mirror section registers above it", SECTIONS.lsmirror ~= nil and SECTIONS.lsmirror.order == 10)
local TEXT, BTNS, ROWS = {}, {}, {}
local function c() return { r = 1, g = 1, b = 1, a = 1 } end
local MX, MY = -100, -100
local PANEL = {
    getMouseX = function() return MX end, getMouseY = function() return MY end,
    drawRect = function() end, drawRectBorder = function() end,
    drawText = function(self, s) TEXT[#TEXT + 1] = s end,
}
ZeD.T = { px = function(n) return n end, fontF1 = "f1", fontF2 = "f2", text = c(), textDim = c(), accent = c(), hover = c(),
    buttonH = 20, rowH = 22, sp = { sm = 4, afterGroove = 4 } }
ZeD.TM = { getFontHeight = function() return 12 end, MeasureStringX = function(_, f, s) return #tostring(s) * 6 end }
ZeD.Atoms = { wrapText = function(s) return { s } end, drawIcon = function() TEXT[#TEXT + 1] = "ICON" end,
    truncateText = function(s) return s end, drawTextRight = function(_, s) TEXT[#TEXT + 1] = "R:" .. s end }
ZeD.Molecules = {
    buttonW = function(s) return #s * 6 + 16 end,
    drawCategoryRow = function(_, x, y, w, label, n, open) ROWS[#ROWS + 1] = { label = label, n = n, open = open, y = y } end,
    drawButton = function(_, x, y, w, h, label, variant, pressed, colors, o)
        BTNS[#BTNS + 1] = { label = label, variant = variant, disabled = o and o.disabled, x = x, y = y, w = w, h = h }
    end,
}
local WIN = { playerNum = 0, _playerObj = P }
local B = SECTIONS.lsbeauty
local function bframe()
    TEXT, BTNS, ROWS = {}, {}, {}
    local h = B.height(WIN, 400)
    if h > 0 then B.draw(PANEL, WIN, 0, 100, 408, 0, 2000) end
    return h
end
local function has(s) for _, t in ipairs(TEXT) do if t == s then return true end end return false end
local h1 = bframe()
check("the section has a height", h1 > 0)
check("its head is the mod's word", ROWS[1] and ROWS[1].label == "Beauty")
check("the moodle's picture, name and line", has("ICON") and has("Refreshed by Beauty") and has("Lingers."))
check("Show scores", BTNS[1] and BTNS[1].label == "Show scores")
check("How beauty works, folded", ROWS[2] and ROWS[2].label == "How beauty works" and ROWS[2].open == false)
MD.LSMoodles.BeautyGood.Value = 0
WIN._lkb.nowAt = nil
bframe()
check("none lit: the line for none", has("Your surroundings are doing nothing to you right now."))
WIN._playerObj = { getPlayerNum = function() return 1 end }   -- (the window keeps its player, not the number)
check("a second player: no section", B.height(WIN, 400) == 0)
check("the mirror: no section for another player's window", SECTIONS.lsmirror.height(WIN, 400) == 0)
WIN._playerObj = P
SandboxVars.Text.DividerArt = false
check("Art off: no section", B.height(WIN, 400) == 0)
SandboxVars.Text.DividerArt = true
local fo = B.focusables(WIN)
check("two stops: Show scores and the fold", #fo == 2 and fo[1].id == "lsb:show" and fo[2].id == "lsb:about")
fo[2].onActivate(WIN)
local h2 = bframe()
check("the fold opens: the help's words", h2 > h1 and has("Beauty Scores") and has("- Clean spaces"))
local zs = WIN._lkb.zones
check("the click zones", #zs == 2)
local kb = B.key(WIN)
B.onClick(WIN, zs[2].x + 1, zs[2].y + 1)
bframe()
check("a click on the fold shuts it, the key moves", WIN._lkb.open == false and B.key(WIN) ~= kb)
-- (QA's sighting a: the fold opened below the view) a short view: opened, the page is asked to move down once
local function bshort(top, vh)
    TEXT, BTNS, ROWS = {}, {}, {}
    B.height(WIN, 400)
    B.draw(PANEL, WIN, 0, top, 408, 100, vh)
end
bshort(40, 80)
check("shut: nothing asked", B.takeScroll(WIN) == nil)
fo = B.focusables(WIN)
fo[2].onActivate(WIN)
bshort(40, 80)
local ts = B.takeScroll(WIN)
check("opened below the view: the page moves down, the fold's head kept in sight",
    type(ts) == "number" and ts > 60 and ts <= WIN._lkb.L.about.y, ts)
check("asked once", B.takeScroll(WIN) == nil)
bshort(40, 80)
check("drawn again: not asked again", B.takeScroll(WIN) == nil)
fo[2].onActivate(WIN)
fo[2].onActivate(WIN)
bshort(-2000, 4000)
check("opened in full view: nothing asked", B.takeScroll(WIN) == nil)
fo[2].onActivate(WIN)
bframe()

-- the scores
OVERLAYS = {}
tick()
check("nothing wanted: no overlay", #OVERLAYS == 0)
B.onClick(WIN, WIN._lkb.zones[1].x + 1, WIN._lkb.zones[1].y + 1)
check("Show scores is on", LK._show == true)
bframe()
check("it reads Hide scores", BTNS[1].label == "Hide scores")
tick()
check("the mod's overlay, handed ZeD's panel", #OVERLAYS == 1 and OVERLAYS[1].mainPanel == LK._anchor and OVERLAYS[1].fromMoodle == false)
check("the mod knows it is up", LSMoodleManager.BUIInstance == OVERLAYS[1])
check("the panel says it is wanted", LK._anchor.isMouseOver() == true)
NOW = NOW + 100; tick()
check("only one", #OVERLAYS == 1)
NOW = NOW + 800; tick()
check("the page not drawn: Show goes off", LK._show == false and LK._anchor.isMouseOver() == false)
LSMoodleManager.BUIInstance = false    -- (the overlay closes itself on its next update)
HOVERED = "LS:BeautyNeg"
NOW = NOW + 300; tick()
check("the pointer on ZeD's Beauty moodle: the overlay", #OVERLAYS == 2 and LK._anchor.isMouseOver() == true)
HOVERED = "Hungry"
tick()
check("off the moodle: not wanted", LK._anchor.isMouseOver() == false)
HOVERED = nil

-- the icon
local icon = setmetatable({ vis = true }, { __index = LSBeautyScoreIcon })
icon.getIsVisible = function(self) return self.vis end
icon.setVisible = function(self, v) self.vis = v end
icon:update()
check("the mod's icon hides with ZeD's Character window", icon.vis == false and iconUpdates == 0)
SAFE = true
icon:update()
check("ZeD's safe mode: the mod's icon runs", iconUpdates == 1)
SAFE = false

-- the page calls each part
do
    local f = assert(io.open(ROOT .. "42/media/lua/client/ZeD/IdentityTab.lua", "rb")); local src = f:read("*a"); f:close()
    for _, fn in ipairs({ "height", "draw", "focusables", "onClick", "key", "takeScroll" }) do
        check("the Identity page calls a section's " .. fn, src:find('secCall%(s?%.?d?e?f?,? ?"' .. fn .. '"') ~= nil
            or src:find('"' .. fn .. '"', 1, true) ~= nil)
    end
    check("the traits sit under the sections", src:find("drawY + zoneAH + zoneHH + zoneXH", 1, true) ~= nil)
end

-- ---------------------------------------------------------------------------
-- the mirror
-- ---------------------------------------------------------------------------
if not haveMirror then
    print("lifestyle_looks_sim: the mod's mirror file is not on disk; its checks skipped")
else
    local function dye(name, r)
        local col = { getR = function() return r end, getG = function() return 0.5 end, getB = function() return 0.5 end }
        local used = { n = 0 }
        return { isItem = true, used = used, getDisplayName = function() return name end, getFullType = function() return "Base." .. name end,
            getFluidContainer = function() return { getColor = function() return col end } end,
            Use = function() used.n = used.n + 1 end }
    end
    local DYE = dye("Blonde Dye", 0.9)
    local function hs(n) return { getName = function() return n end } end
    local function openMirror()
        MD.LSMirrorMenuOverlayPanel = true
        local o = LSMirrorMenu:new(0, 0, 450, 600, 0, { Scissors = true, Razor = true }, { DYE }, { hs("Short"), hs("Bald") },
            { "", hs("Goatee") }, { lips = { MakeUpDefinitions.makeup[1], MakeUpDefinitions.makeup[2] } })
        o:initialise()
        o:addToUIManager()
        return o
    end
    local worn0 = instanceItem("Base.MakeUp_LipsRed")
    WORN = { MakeUp_Lips = worn0 }
    OPENED = {}
    local o = openMirror()
    check("the mod's window is ZeD's", o._zed == true and LK.mirror == o)
    check("the Character window opens on Identity", OPENED[1] == "identity")
    check("the section asks once to be scrolled to", SECTIONS.lsmirror.takeScroll(WIN) == true and SECTIONS.lsmirror.takeScroll(WIN) == false)
    check("the mod's snapshot of what is worn", o.mO.L == worn0)
    local MS = SECTIONS.lsmirror
    local function mframe()
        TEXT, BTNS, ROWS = {}, {}, {}
        local h = MS.height(WIN, 400)
        if h > 0 then MS.draw(PANEL, WIN, 0, 100, 408, 0, 4000) end
        return h
    end
    local function rowLabels() local t = {} for _, r in ipairs(ROWS) do t[#t + 1] = r.label end return table.concat(t, ",") end
    check("the section shows", mframe() > 0)
    WIN._playerObj = { getPlayerNum = function() return 1 end }
    check("not in another player's window", MS.height(WIN, 400) == 0)
    WIN._playerObj = P
    mframe()
    check("its head", ROWS[1].label == "Change Appearance")
    check("the categories, folded", rowLabels() == "Change Appearance,Hairstyle,Beard style,Hair color,Beard color,Lips", rowLabels())
    check("what was not found nearby", has("Not found nearby: NAME:Base.Hairgel, NAME:Base.MakeupFoundation, NAME:Base.MakeupEyeshadow, NAME:Base.Lipstick."))
    check("the foot: Undo all (nothing to undo), Discard, Apply",
        #BTNS == 3 and BTNS[1].label == "Undo all" and BTNS[1].disabled == true and BTNS[2].label == "Apply"
        and BTNS[2].variant == "primary" and BTNS[3].label == "Discard")
    local function item(id) for _, z in ipairs(WIN._lkm.zones) do if z.it.id == id then return z end end end
    local function press(id) local z = item(id); if not z then return false end MS.onClick(WIN, z.x + 1, z.y + 1); mframe(); return true end
    press("lsm:fold:hair")
    check("a fold opens: the game's hair words", has("Short") and has("Bald"))
    check("a row tried on: the hair model", press("lsm:row:hair:1") and HV.hair == "Short")
    check("the mod's undo slot keeps the old", o.resetHairChange == "Long")
    check("the fold says Changed", has("R:Changed"))
    check("Undo this change shows", item("lsm:undo:hair") ~= nil)
    check("Undo all can be pressed", BTNS[1].disabled == false)
    press("lsm:undo:hair")
    check("Undo: the mod's reset puts it back", HV.hair == "Long" and o.resetHairChange == false and item("lsm:undo:hair") == nil)
    press("lsm:fold:beard")
    check("the beard's words, shave first", has("Clean Shaven") and has("Goatee"))
    press("lsm:row:beard:1")
    check("a beard tried: shaved", HV.beard == "")
    press("lsm:fold:hairdye")
    check("a dye's name", has("Blonde Dye"))
    press("lsm:row:hairdye:1")
    check("a dye tried: the color, the dye kept", HV.hairColor.r == 0.9 and o.hairDyeItem == DYE)
    press("lsm:fold:Lips")
    check("the game's make-up names, the item's where it has none", has("Red lipstick") and has("Black Lipstick"))
    press("lsm:row:Lips:2")
    check("make-up tried: worn, the old kept", WORN.MakeUp_Lips and WORN.MakeUp_Lips.full == "Base.MakeUp_LipsBlack" and o.resetMakeupLipstick == worn0)
    press("lsm:undo:Lips")
    check("make-up undone: the old worn again", WORN.MakeUp_Lips == worn0 and o.resetMakeupLipstick == 0)
    check("Remove shows while some is worn", item("lsm:remove:Lips") ~= nil)
    press("lsm:remove:Lips")
    check("Remove: none worn", WORN.MakeUp_Lips == nil and WIN._lkm.pick.Lips == "__remove")
    check("Remove counts as a change", item("lsm:undo:Lips") ~= nil)
    press("lsm:undo:Lips")
    check("putting a removal back: the old worn", WORN.MakeUp_Lips == worn0 and WIN._lkm.pick.Lips == nil)
    -- the pad's stops
    local stops = MS.focusables(WIN)
    local ids = {}
    for _, e in ipairs(stops) do ids[e.id] = e end
    check("every fold, row and button is a stop", ids["lsm:fold:hair"] and ids["lsm:row:Lips:1"] and ids["lsm:apply"] and ids["lsm:undoall"])
    ids["lsm:row:Lips:2"].onActivate(WIN)
    check("A tries a row on", WORN.MakeUp_Lips and WORN.MakeUp_Lips.full == "Base.MakeUp_LipsBlack")
    -- Undo all
    mframe()
    press("lsm:undoall")
    check("Undo all: hair, beard, dye and make-up back", HV.beard == "Goatee" and HV.hairColor.r == 0.1 and WORN.MakeUp_Lips == worn0
        and o.hairDyeItem == false)
    -- Apply
    press("lsm:row:hairdye:1")
    press("lsm:row:Lips:2")
    local black = WORN.MakeUp_Lips
    INV = { worn0 }
    press("lsm:apply")
    check("Apply: the mod's Confirm uses the dye", DYE.used.n == 1 and HV.hairColor.r == 0.9)
    check("Apply: the tried make-up is the character's, the old one gone", INV[1] == black and #INV == 1)
    check("Apply: the mod's flag down (its action ends)", MD.LSMirrorMenuOverlayPanel == false)
    check("Apply: the section goes", LK.mirror == nil and MS.height(WIN, 400) == 0)
    -- Discard
    HV.hair = "Long"
    o = openMirror()
    mframe()
    press("lsm:fold:hair")
    press("lsm:row:hair:2")
    check("tried on again", HV.hair == "Bald")
    press("lsm:discard")
    check("Discard: the mod's close puts it back, the flag down", HV.hair == "Long" and MD.LSMirrorMenuOverlayPanel == false and LK.mirror == nil)
    -- the Character window closed
    o = openMirror()
    mframe(); press("lsm:fold:hair"); press("lsm:row:hair:1")
    OPEN = false
    tick()
    check("closed at once: a moment to open", LK.mirror == o)
    NOW = NOW + 2000; tick()
    check("the Character window closed: discarded", LK.mirror == nil and HV.hair == "Long")
    OPEN = true
    -- (QA's sighting b: after Apply by pad it fell to the last trait) the pad lands on Beauty's Show scores
    local LANDS = {}
    ZeD.Input = { Focus = { focusByIdSoon = function(w, zone, id) LANDS[#LANDS + 1] = zone .. ":" .. id end } }
    o = openMirror()
    mframe()
    local stops = {}
    for _, e in ipairs(MS.focusables(WIN)) do stops[e.id] = e end
    stops["lsm:apply"].onActivate(WIN)
    check("Apply by pad: the pad lands on Show scores", LK.mirror == nil and LANDS[1] == "charTabContent:lsb:show", LANDS[1])
    o = openMirror()
    mframe()
    stops = {}
    for _, e in ipairs(MS.focusables(WIN)) do stops[e.id] = e end
    SandboxVars.Text.DividerArt = false
    stops["lsm:discard"].onActivate(WIN)
    check("Discard by pad, no Beauty section: the photo", LK.mirror == nil and LANDS[2] == "charTabContent:identity:photo", LANDS[2])
    SandboxVars.Text.DividerArt = true
    o = openMirror()
    mframe()
    stops = {}
    for _, e in ipairs(MS.focusables(WIN)) do stops[e.id] = e end
    stops["lsm:fold:hair"].onActivate(WIN)
    check("a fold by pad: the pad stays", #LANDS == 2)
    pcall(LK.mirrorDiscard, o)
    ZeD.Input = nil
    -- ZeD's safe mode: the mod's own window
    SAFE = true
    local o2 = LSMirrorMenu:new(0, 0, 450, 600, 0, {}, false, {}, {}, {})
    check("safe mode: the mod's own window", o2._zed == nil)
    SAFE = false
end

-- ---------------------------------------------------------------------------
-- the wardrobe
-- ---------------------------------------------------------------------------
SOUNDS = {}
LSWardrobeContextMenu.onSetAction(P, "Casual")
local d = DIALOGS[1]
check("Set asks the game's question", d ~= nil and d.yesno == true and origSet == 0)
check("the mod's three lines", d and d.text == "Replace the configuration for this outfit\nThis action cannot be undone\nAre you sure?")
check("the mod's sound", SOUNDS[1] == "UI_Button_SELECT")
d.onclick(d.target, { internal = "NO" }, d.p1)
check("No: nothing", #SETS == 0)
d.onclick(d.target, { internal = "YES" }, d.p1)
check("Yes: the mod's setClothes for that set", SETS[1] == "Casual")

print("lifestyle_looks_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
