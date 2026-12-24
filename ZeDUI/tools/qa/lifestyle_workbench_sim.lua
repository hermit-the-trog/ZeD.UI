-- ZeDUI/tools/qa/lifestyle_workbench_sim.lua  (Dec 3 2026, Build; punch list 284 piece 7, Lifestyle: Hobbies)
-- The mod's invention workbench in ZeD: one window, Research and Production as tabs, three columns, the band.
-- With no game running, the real ModSupport/LifestyleHobbies_Workbench.lua runs on stubs. It checks:
--   without the mod on the file does nothing; ZeD's words are in its English file;
--   the mod's facts: the tabs' rules (Eureka, Gloomy, a mental block, nothing known), a gadget's improvements in
--   the mod's order with their levels, a locked or blocked one dim with the mod's reason, a special one's limit and
--   what it cannot go with; an improvement's details (effects, kind, difficulty, level, skills have/need and their
--   squares, the cost estimates by part and their square, the time); the categories and things to make in the
--   mod's order (the newly made on top); a thing's details (description, the category's note, stats, costs, time);
--   the window: its title, size and place, the tabs, the heads, the lists, the details, the band (time, Cancel,
--   Start); clicks pick, a gadget changes the middle list, the tabs swap and keep the gadget; Start is off with the
--   mod's reason (skills short, fully researched, locked, the workbench taken); Start sets the mod's work up and
--   closes, and asks ZeD's question first when the player is on another project (No keeps the window, Yes starts);
--   it closes when the character walks off and when the workbench goes;
--   the controller: it lands on the picked improvement, Down steps and the details follow, A starts, Left goes to
--   the gadgets and A opens one, Up reaches the tabs, A on Production opens it, details that run long scroll, B
--   cancels and the pad goes back;
--   the workbench's menu: Research and Production open ZeD's window (the mod's not made), a busy character gets
--   nothing, safe mode is the mod's; Set-up for Inventing over a project asks ZeD's question (Yes is the mod's
--   start), the menu shutting it closes the question; wrapping twice wraps once.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/lifestyle_workbench_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]lifestyle_workbench_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end

local EN = {
    ContextMenu_Inventions_Research = "Research", ContextMenu_Inventions_Production = "Production",
    ContextMenu_Inventions_Gadgets = "Gadgets", ContextMenu_Inventions_Toys = "Toys", ContextMenu_Inventions_Curios = "Curios",
    IGUI_Inventions_Abandon = "It seems you may have been working on another project. Are you sure you want to abandon it?",
    IGUI_Inventions_CostEst = "Estimated Costs", IGUI_Inventions_SkillReq = "Skills Required",
    IGUI_Inventions_Effects = "Effects: ", IGUI_Inventions_StartRes = "Start", IGUI_Inventions_CostEstFN = "Drainables are counted in uses",
    IGUI_Inventions_Difficulty_0 = "easy", IGUI_Inventions_Difficulty_1 = "normal", IGUI_Inventions_Difficulty_2 = "hard",
    IGUI_Inventions_Difficulty_3 = "hardest",
    IGUI_Inventions_Panel_Gadgets = "A gadget's cost and production time increases with research.",
    IGUI_Inventions_Panel_Toys = "Toys costs are always fixed. <LINE> Production Time modifiers: <LINE> (+) Toy level.",
    IGUI_Inventions_Panel_base = "base", IGUI_Inventions_Panel_parts = "parts", IGUI_Inventions_Panel_connector = "connector",
    IGUI_Inventions_Panel_upgrades = "upgrades",
    IGUI_Inventions_Stats_Level = "Level", IGUI_Inventions_Stats_NumCreated = "Num. Created", IGUI_Inventions_Stats = "Stats",
    IGUI_invpanel_Category = "Category", IGUI_ItemCat_Furniture = "Furniture",
    Tooltip_Eureka = "Need more time to think of new ideas after the last invention.", Tooltip_Gloomy = "Not feeling it right now.",
    Tooltip_MentalBlock = "Still suffering from mental block.",
    Tooltip_InvWorkbench_Research_NotAvailable = "Must invent a complex gadget first.",
    Tooltip_InvWorkbench_Production_NotAvailable = "Once you invent something, you can recreate it here.",
    Tooltip_LSRSM_ResBtn = "Start research on the selected improvement.", Tooltip_LSRSM_ProdBtn = "Start production on the selected item.",
    Tooltip_LSRSM_ResBtnOff_a = "Must select a valid improvement first.", Tooltip_LSRSM_ResBtnOff_b = "Workbench is busy with another project.",
    Tooltip_LSRSM_isHidden = "Research more improvements to unlock.",
    Tooltip_LSRSM_isHidden_reqAny = "- %1 improvement(s) at research level %2 or higher (any)",
    Tooltip_LSRSM_isHidden_req = "(improvement) at research level %1 or higher",
    Tooltip_LSRSM_isBlocked = "Incompatible improvement or reached maximum special improvements for this gadget.",
    Tooltip_LSRSM_common = "<RGB:0.9,0.9,0.9> Common Improvement", Tooltip_LSRSM_isSpecial = "<RGB:0.8,0.8,0.4> Special Improvement",
    Tooltip_LSRSM_costDecrease = "<RGB:0.7,0.9,0.7> Cost Cutting Improvement",
    Tooltip_LSRSM_Improvements_common_desc = "(improvements increase the costs for future research, production and repairs)",
    Tooltip_LSRSM_Improvements_costDecrease_desc = "(reduces the costs for future research, production and repairs)",
    Tooltip_LSRSM_MaxSpecial = "- Special Limit: <RGB:1,1,0><SPACE> %1",
    Tooltip_LSRSM_isExclusiveWith = "- Incompatible with: <RGB:0.9,0.6,0.6><SPACE>",
    IGUI_Inventions_PowerAxe_sharp = "Sharper edge", IGUI_Inventions_light = "Lighter", IGUI_Inventions_grip = "Better grip",
    IGUI_Inventions_fire = "Flame blade", IGUI_Inventions_turbo = "Turbo", IGUI_Inventions_focus = "Focus",
    IGUI_Inventions_PowerAxe_sharp_desc_short = "Cuts deeper.", IGUI_Inventions_PowerAxe_sharp_desc = "Each level adds <LINE> damage.",
    IGUI_perks_Woodwork = "Carpentry", IGUI_perks_Electricity = "Electrical", IGUI_perks_Mechanics = "Mechanics",
    Tooltip_Inventions_PowerAxe_desc = "Chops trees by itself.", Tooltip_Inventions_Toys_desc = "A toy.",
    UI_Cancel = "Cancel",
}
getText = function(k, a, b)
    local v = EN[k] or k
    if a ~= nil then v = v:gsub("%%1", tostring(a)) end
    if b ~= nil then v = v:gsub("%%2", tostring(b)) end
    return v
end
local defaults = {}
ZeD = { tr = function(k, a)
    local v = defaults[k] or k
    if a ~= nil then v = v:gsub("%%1", tostring(a)) end
    return v
end }
ZeD.trDefaults = function(t) for k, v in pairs(t) do defaults[k] = v end end
-- (the plain time as Tr.lua writes it, punch 359)
do
    local f = assert(io.open(ROOT .. "42/media/lua/shared/ZeD/Tr.lua", "rb"))
    local src = f:read("*a"):gsub("\r\n", "\n")
    f:close()
    assert(loadstring(src:match("function ZeD%.hm%(.-\nend\n")))()
end
ZeD.trDefaults({ UI_ZeD_Prompt_Keyboard = "Keyboard", UI_ZeD_Prompt_Select = "Choose", UI_ZeD_Prompt_Press = "Press" })
require = function() end

local supp = ROOT .. "42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_Workbench.lua"
local MODS = {}
getActivatedMods = function()
    return { size = function() return #MODS end, get = function(_, i) return MODS[i + 1] end }
end
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(supp)
check("with the mod off the file does nothing", not ZeD.ModSupport)

do
    local f = io.open(ROOT .. "42/media/lua/shared/Translate/EN/UI.json", "rb")
    local en = f and f:read("*a") or ""
    if f then f:close() end
    local src = io.open(supp, "rb"):read("*a")
    local n, missing = 0, nil
    for k in src:gmatch("(UI_ZeD_LSWB_[%w_]+) = \"") do
        n = n + 1
        if not en:find("\"" .. k .. "\"", 1, true) then missing = k end
    end
    check("ZeD's words are in the English file", n >= 11 and missing == nil, tostring(n) .. " " .. tostring(missing))
end

-- the game's pieces -----------------------------------------------------------------------
local STARTS = {}
local TICKS = {}
Events = { OnGameStart = { Add = function(fn) STARTS[#STARTS + 1] = fn end }, OnTick = { Add = function(fn) TICKS[#TICKS + 1] = fn end } }
UIFont = { Small = "small" }
Keyboard = { KEY_ESCAPE = 1 }
Joypad = { AButton = 0, BButton = 1, XButton = 2, YButton = 3, Start = 9 }
JoypadState = { players = {} }
setJoypadFocus = function(pn, w)
    local jd = JoypadState.players[pn + 1]
    if jd then jd.focus = w end
end
updateJoypadFocus = function() end
getPlayerScreenLeft = function() return 0 end
getPlayerScreenTop = function() return 0 end
getPlayerScreenWidth = function() return 1920 end
getPlayerScreenHeight = function() return 1080 end
getSoundManager = function() return { playUISound = function() return 1 end } end
getSandboxOptions = function() return { getDayLengthMinutes = function() return 60 end } end
local WORLD_HOURS = 50
getGameTime = function() return { getWorldAgeHours = function() return WORLD_HOURS end } end
getTexture = function(p) return { path = p, splitIcon = function(self) return { path = p .. ":icon" } end } end
local ITEMS = {
    ["LS.PowerAxe"] = { name = "Power Axe", cat = "Tool" }, ["Base.ScrapMetal"] = { name = "Scrap Metal" },
    ["Base.Screws"] = { name = "Screws" }, ["LS.Yoyo"] = { name = "Yo-yo", cat = "Toy" }, ["Base.Twine"] = { name = "Twine" },
}
getScriptManager = function() return { FindItem = function(_, t)
    local it = ITEMS[t]
    if not it then return nil end
    return { getDisplayCategory = function() return it.cat end }
end } end
local KEYS_DOWN = {}
getCore = function() return { getKey = function(_, n) return n end } end
isKeyDown = function(k) return KEYS_DOWN[k] == true end
local SAFE = false

-- the classes the window derives
ISPanel = {}
ISPanel.__index = ISPanel
function ISPanel:derive(name) local c = {}; setmetatable(c, self); c.__index = c; c.Type = name; return c end
function ISPanel:new(x, y, w, h)
    local o = { x = x, y = y, width = w, height = h, kids = {}, visible = true }
    setmetatable(o, self)
    self.__index = self
    return o
end
function ISPanel:initialise() end
function ISPanel:instantiate() self.javaObject = {}; if self.createChildren then self:createChildren() end end
function ISPanel:createChildren() end
function ISPanel:addChild(c) self.kids[#self.kids + 1] = c; c.parent = self end
function ISPanel:setVisible(v) self.visible = v end
function ISPanel:isVisible() return self.visible end
function ISPanel:getIsVisible() return self.visible end
function ISPanel:getX() return self.x end
function ISPanel:getY() return self.y end
function ISPanel:setX(v) self.x = v end
function ISPanel:setY(v) self.y = v end
function ISPanel:setWidth(v) self.width = v end
function ISPanel:setHeight(v) self.height = v end
local TEXTS, PICS = {}, {}
function ISPanel:drawRect() end
function ISPanel:drawRectBorder() end
function ISPanel:drawText(t) TEXTS[#TEXTS + 1] = tostring(t) end
function ISPanel:drawTextureScaledAspect(t) PICS[#PICS + 1] = t and t.path end
function ISPanel:addToUIManager() self.inUI = true end
function ISPanel:removeFromUIManager() self.inUI = false end
function ISPanel:setAlwaysOnTop(v) self.onTop = v end
function ISPanel:bringToTop() self.broughtUp = (self.broughtUp or 0) + 1 end
local MX, MY, MOUSE_ON = -1, -1, false
function ISPanel:getMouseX() return MX end
function ISPanel:getMouseY() return MY end
function ISPanel:setStencilRect() self._st = (self._st or 0) + 1 end
function ISPanel:clearStencilRect() self._st = (self._st or 0) - 1 end

ZeD_Window = ISPanel:derive("ZeD_Window")
function ZeD_Window:new(x, y, w, h, title)
    local o = ISPanel.new(self, x, y, w, h)
    o.title = title or ""
    return o
end
function ZeD_Window:titleBarHeight() return 20 end
function ZeD_Window:footerHeight() return 22 end
function ZeD_Window:createChildren() end
function ZeD_Window:prerender() end
function ZeD_Window:render() end
function ZeD_Window:update() end
function ZeD_Window:closeRect() return { x = 4, y = 4, w = 12, h = 12 } end
function ZeD_Window:isMouseOver() return MOUSE_ON end

-- ZeD's library: measures and recorded draws
local C = { r = 1, g = 1, b = 1, a = 1 }
local GREEN, YELLOW, RED = { r = 0, g = 1, b = 0, a = 1, n = "green" }, { r = 1, g = 1, b = 0, a = 1, n = "yellow" }, { r = 1, g = 0, b = 0, a = 1, n = "red" }
ZeD.T = { px = function(n) return n end, tabH = 20, inputH = 22, rowH = 20, buttonH = 22, fontF1 = "f1", fontF2 = "f2", fontF3 = "f3",
    fontF4 = "f4", sp = { tabPadX = 8, scrollbarW = 12 }, borderS = C, base = C, accent = C, hover = C, text = C, textHead = C,
    textDim = C, textSec = C, textOnFocus = C, disabledAlpha = 0.4, selectionA = 0.3, line = function(n) return n end, borderW = 1,
    positive = GREEN, warning = YELLOW, danger = RED }
ZeD.TM = { getFontHeight = function() return 12 end, MeasureStringX = function(_, _, s) return #tostring(s) * 7 end }
-- (the help line's room for a note: Organisms.lua measures it as it draws; prompts_note_room_sim checks that)
ZeD.footerNoteRoom = function(win, prompts) return win.width - 20 - #prompts * 50 end
local DOTS = {}
ZeD.Atoms = {
    truncateText = function(s) return s end, textCase = function(s) return s end,
    wrapText = function(text, font, w)
        local out = {}
        local per = math.max(1, math.floor(w / 7))
        for para in tostring(text):gmatch("[^\n]+") do
            local i = 1
            while i <= #para do out[#out + 1] = para:sub(i, i + per - 1); i = i + per end
        end
        return out
    end,
    drawStatusDot = function(_, x, y, color) DOTS[#DOTS + 1] = color and color.n end,
}
local TABS, BAND, EMPTY, SB, HELP = {}, nil, {}, {}, nil
ZeD.Molecules = {
    bandH = function() return 30 end,
    buttonW = function(t) return #tostring(t) * 8 + 20 end,
    drawTab = function(_, x, y, text, active, hovered, disabled, opts)
        TABS[#TABS + 1] = { text = text, active = active, disabled = disabled, focus = opts and opts.focus ~= nil }
        return #tostring(text) * 7 + 16
    end,
    drawBand = function(_, x, y, w, spec)
        BAND = spec
        local out = { buttons = {} }
        local right = x + w - 8
        for i = #spec.buttons, 1, -1 do
            local bw = #spec.buttons[i].label * 8 + 20
            right = right - bw
            out.buttons[i] = { x = right, y = y + 4, w = bw, h = 22 }
            right = right - 8
        end
        return 30, out
    end,
    drawEmptyLine = function(_, x, y, w, text) EMPTY[#EMPTY + 1] = text; return 12 end,
    scrollBar = function(_, _, key) SB[key] = true end,
}
ZeD.Focus = { mark = function() return false end }
ZeD.Help = { set = function(_, t) HELP = t end }
ZeD.Safe = { on = function(k) return SAFE and k == "windows" end }
-- ZeD's Start-pauses hook (ZeD_Panel.lua), as it is
ZeD.padStart = function(button, jd)
    if button ~= Joypad.Start then return false end
    local c = jd and jd.controller
    if not (c and c.onPauseButtonPressed) then return false end
    c:onPauseButtonPressed()
    return true
end

-- the mod's pieces ---------------------------------------------------------------------------
local QUEUE, WALKS, BUSY, BENCH_OK = {}, 0, false, true
LSUtil = {
    getObjTexAndText = function(s) return { path = s .. ":icon" }, "Obj " .. s end,
    getItemTexAndTextNew = function(t) local it = ITEMS[t]; return { path = "Item_" .. t }, it and it.name or t end,
    getMoveableDisplayName = function(name, obj, a, b, sprite)
        if name == "Invention Workbench" then return "Invention Workbench" end
        if sprite == "LS_Inventions_5" then return "Neural Hat" end
        if sprite == "LS_Inventions_12" then return "Grandfather Clock" end
        return tostring(name)
    end,
    getSkillIcon = function(k) return "<IMAGE:media/ui/" .. k .. "_icon.png,16,16>" end,
    isValidObj = function(o) return BENCH_OK and o ~= nil end,
    isObjOnSqr = function() return BENCH_OK end,
    isCharBusy = function() return BUSY end,
    walkToFront = function() WALKS = WALKS + 1; return true end,
    getObjSpriteName = function() return "LS_Workbench_0" end,
}
LSInventionDefs = { Improvements = {
    PowerAxe = {
        sharp = { defs = "Sharp" }, light = { defs = "LightHard" }, grip = { defs = "Grip" },
        fire = { defs = "Fire", special = { 2, 3 } }, turbo = { defs = "Turbo", special = { 0, 0, nil, nil, "fire" } },
    },
    NeuralHat = { focus = { defs = "Focus" } },
} }
local SKILLS = { sharp = { Woodwork = 2 }, light = { Electricity = 4 }, turbo = { Mechanics = 1 }, focus = { Electricity = 1 }, fire = {}, grip = {} }
LSInv = {
    getResearchLevel = function(data, name) local v = data[name]; return v[1], v[1] + 1 end,
    getInventionDefinitionsMult = function(_, nextLvl, defs, _, flags)
        local name = nil
        for k, v in pairs(LSInventionDefs.Improvements.PowerAxe) do if v.defs == defs then name = k end end
        for k, v in pairs(LSInventionDefs.Improvements.NeuralHat) do if v.defs == defs then name = k end end
        local sk = SKILLS[name] or {}
        if flags[4] then return sk end
        return { reqSkills = sk, reqRes = { ["Base.ScrapMetal"] = nextLvl * 2, ["Base.Screws"] = 3 } }
    end,
    getResearchGroupedItems = function() return { base = { "Base.ScrapMetal" }, parts = { "Base.Screws" } } end,
    getInvStatIcon = function(stat) return "media/ui/" .. stat .. ".png" end,
    getNewID = function() return 77 end,
    getWorkbenchEmptySprite = function() return nil end,
}
HiddenSkills = { getLevel = function() return 3 end }
local ESC = function() for _, take in pairs(ZeD.EscapeTakers or {}) do if take() then return true end end return false end
local PERKS = { Carpentry = "Woodwork", Electrical = "Electricity", Mechanics = "Mechanics" }
PerkFactory = { getPerkFromName = function(n) return PERKS[n] and { id = PERKS[n] } or nil end }
local LEVELS = { Woodwork = 5, Electricity = 1, Mechanics = 3 }
ISTimedActionQueue = { add = function(a) QUEUE[#QUEUE + 1] = a end }
LSIWAddItems = { new = function(_, ch, wb, args) return { ch = ch, wb = wb, args = args } end }
local DIALOGS = {}
ISModalDialog = {}
function ISModalDialog:new(x, y, w, h, text, yesno, target, onclick, pn, p1, p2)
    local d = { text = text, yesno = yesno, target = target, onclick = onclick, pn = pn, p1 = p1, p2 = p2, vis = false }
    function d:initialise() end
    function d:addToUIManager() self.up = true; self.vis = true end
    function d:isVisible() return self.vis end
    function d:update() self.ups = (self.ups or 0) + 1 end
    function d:destroy()
        self.vis = false; self.destroyed = true
        -- (ZeD's question gives the pad back to what it came from)
        local jd = JoypadState.players[(self.pn or 0) + 1]
        if jd and jd.focus == self then jd.focus = self.prevFocus end
    end
    DIALOGS[#DIALOGS + 1] = d
    return d
end
local function answer(d, yes)
    d.vis = false
    -- the game's dialog gives the pad back to what it came from, then answers
    local jd = JoypadState.players[(d.pn or 0) + 1]
    if jd and jd.focus == d then jd.focus = d.prevFocus end
    d.onclick(d.target, { internal = yes and "YES" or "NO" }, d.p1, d.p2)
end

local ORIG = {}
local LIVE_STARTS = {}
InventionsMenu = { workbench = {
    getResearchDuration = function(_, _, args) return 4320 end,
    getProductionDuration = function() return 2880 end,
    doBuildMenu = function(player, context, wo, workbench, spriteName) ORIG[#ORIG + 1] = "build" end,
    onBeginInventOption = function(newInvs, params) LIVE_STARTS[#LIVE_STARTS + 1] = params end,
} }
InventionsMenu.workbench.onResearchUI = function(inv, toys) ORIG[#ORIG + 1] = "research" end
InventionsMenu.workbench.onProductionUI = function(inv, toys) ORIG[#ORIG + 1] = "production" end
LSInvForgetPanel = { new = function(cls, panel, ch, wb, wp) ORIG[#ORIG + 1] = "forget"; return { mod = true } end }

-- the player and the workbench
local MD = {
    LSMoodles = { Eureka = { Level = 0 }, Gloomy = { Level = 0 } }, LSCooldowns = {},
    invData = {
        specialMax = 1,
        PowerAxe = { improvementData = { sharp = { 2, 5 }, light = { 0, 3 }, grip = { 5, 5 }, fire = { 0, 1 }, turbo = { 0, 1 } },
            inventionData = { costPenalty = 1, costDecrease = 1 }, workCost = { ["Base.ScrapMetal"] = 4 }, numCreated = 2, lastCreated = 10 },
        NeuralHat = { improvementData = { focus = { 1, 4 } }, inventionData = { costPenalty = 3, costDecrease = 1 },
            workCost = { ["Base.Screws"] = 6 }, numCreated = 0 },
        Yoyo = { numCreated = 1, workCost = { ["Base.Twine"] = 2 } },
        Clock = { numCreated = 0, workCost = { ["Base.ScrapMetal"] = 9 } },
    },
}
local MOVING, WALKING = false, false
local player = {
    getPlayerNum = function() return 0 end, getModData = function() return MD end,
    getPerkLevel = function(_, p) return LEVELS[p.id] or 0 end,
    isAiming = function() return false end, isPlayerMoving = function() return MOVING end,
    isWalking = function() return WALKING end, IsRunning = function() return false end,
}
getSpecificPlayer = function() return player end
local BENCH_MD = {}
local bench = { getModData = function() return BENCH_MD end }
local KNOWN = {
    { invName = "PowerAxe", invType = "invItem", invResult = "LS.PowerAxe", level = 2 },
    { invName = "NeuralHat", invType = "invObj", invResult = "LS_Inventions_5", level = 1 },
}
local TOYS = {
    { invName = "Yoyo", invType = "item", invResult = "LS.Yoyo", level = 3, group = "Toys" },
    { invName = "Clock", invType = "obj", invResult = "LS_Inventions_12", level = 1, group = "Curios" },
}

MODS = { "\\LifestyleHobbies" }
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(supp)
local WB = ZeD.ModSupport and ZeD.ModSupport.LifestyleWorkbench
check("with the mod on the file loads", WB ~= nil)
if not WB then print(checks .. " checks, " .. failed .. " failed"); os.exit(1) end

-- the mod's facts ---------------------------------------------------------------------------------
check("plain words: tags go, <LINE> breaks", WB.plain("<RGB:1,1,1> Toys <LINE> fixed. <SPACE>") == "Toys\nfixed.", WB.plain("<RGB:1,1,1> Toys <LINE> fixed. <SPACE>"))
local g = WB.gates(player, KNOWN, TOYS)
check("both tabs open with nothing in the way", g.research and g.production)
MD.LSMoodles.Eureka.Level = 1
g = WB.gates(player, KNOWN, TOYS)
check("Eureka under level 7 shuts Research only, with the mod's reason", not g.research and g.production and g.researchWhy == EN.Tooltip_Eureka)
MD.LSMoodles.Eureka.Level = 0
MD.LSMoodles.Gloomy.Level = 2
g = WB.gates(player, KNOWN, TOYS)
check("Gloomy shuts both", not g.research and not g.production and g.productionWhy == EN.Tooltip_Gloomy)
MD.LSMoodles.Gloomy.Level = 0
MD.LSCooldowns.mentalBlock = 5
g = WB.gates(player, KNOWN, TOYS)
check("a mental block shuts both", not g.research and g.productionWhy == EN.Tooltip_MentalBlock)
MD.LSCooldowns.mentalBlock = 0
g = WB.gates(player, {}, TOYS)
check("no gadget yet: Research says so, Production is on for the toys", not g.research and g.production
    and g.researchWhy == EN.Tooltip_InvWorkbench_Research_NotAvailable)
g = WB.gates(player, {}, {})
check("nothing known: both shut", not g.research and not g.production)
check("a player without the mod's moods is no error", pcall(WB.gates, { getModData = function() return {} end }, KNOWN, TOYS))

local imps = WB.improvements(player, MD, KNOWN[1])
local order = {}
for i, r in ipairs(imps) do order[i] = r.name end
check("the improvements in the mod's order (furthest first, short of skill, locked last)",
    table.concat(order, ",") == "grip,sharp,turbo,light,fire", table.concat(order, ","))
check("a gadget's own word for an improvement, else the shared one", imps[2].text == "Sharper edge" and imps[4].text == "Lighter")
check("each row has its level", imps[2].cur == 2 and imps[2].max == 5)
local fire, turbo = imps[5], imps[3]
check("a special one short of the levels is locked", fire.hidden and not turbo.hidden)
check("the locked one's reason is the mod's", fire.tip:find("Research more improvements to unlock.", 1, true)
    and fire.tip:find("- 2 improvement(s) at research level 3 or higher (any)", 1, true), fire.tip)
check("a special one says its limit and what it cannot go with", turbo.tip:find("Special Improvement", 1, true)
    and turbo.tip:find("- Special Limit: 1", 1, true) and turbo.tip:find("- Incompatible with: Flame blade", 1, true), turbo.tip)
check("a common one says its kind", imps[2].tip == "Common Improvement (improvements increase the costs for future research, production and repairs)", imps[2].tip)
check("its picture is the mod's", imps[2].texture == "media/ui/sharp.png")

local d = WB.researchInfo(player, MD, KNOWN[1], imps[2], 3)
check("the details: title and effects", d.title == "Sharper edge" and d.paras[1].text == "Effects: Cuts deeper." and d.paras[2].text == "Each level adds\ndamage.", d.paras[2] and d.paras[2].text)
check("its kind in a dim line", d.paras[3].dim and d.paras[3].text:find("Common Improvement", 1, true))
check("difficulty and level", d.facts[1].value == "easy" and d.facts[2].label == "Level" and d.facts[2].value == "2/5")
local sk = d.sections[1]
check("the skills it needs: have/need, green when there", sk.head == "Skills Required" and sk.rows[1].label == "Carpentry"
    and sk.rows[1].value == "5/2" and sk.rows[1].dot == GREEN and sk.rows[1].tex.path == "media/ui/Woodwork_icon.png")
local cs = d.sections[2]
check("the estimated costs by part, the mod's sums", cs.head == "Estimated Costs" and #cs.rows == 2 and cs.rows[1].label == "base"
    and cs.rows[1].value == "4 ~ 10" and cs.rows[2].label == "parts" and cs.rows[2].value == "2 ~ 5",
    cs.rows[1] and (cs.rows[1].label .. " " .. cs.rows[1].value))
check("an example part's picture", cs.rows[1].tex.path == "Item_Base.ScrapMetal")
check("the cost square (penalty 1: yellow) and the note", cs.rows[1].dot == YELLOW and cs.foot == "*Drainables are counted in uses")
check("the time, the mod's minutes as a plain time", d.time == "~0:24", d.time)
check("it can start", d.enable)
local dl = WB.researchInfo(player, MD, KNOWN[1], imps[4], 3)
check("skills short: off, the skill red, ZeD's reason", not dl.enable and dl.sections[1].rows[1].dot == RED and dl.why == defaults.UI_ZeD_LSWB_NeedSkills)
local dg = WB.researchInfo(player, MD, KNOWN[1], imps[1], 3)
check("fully researched: off, no costs", not dg.enable and #dg.sections == 0 and dg.why == defaults.UI_ZeD_LSWB_Maxed)
local df = WB.researchInfo(player, MD, KNOWN[1], fire, 3)
check("locked: off, the mod's reason, on one line for the band", not df.enable and df.why == fire.tipLine
    and not df.why:find("\n", 1, true) and df.why:find("Research more improvements to unlock. - 2 improvement(s)", 1, true), df.why)
check("the details keep its lines", df.paras[#df.paras].text == fire.tip and fire.tip:find("\n", 1, true))
local dn = WB.researchInfo(player, MD, KNOWN[2], WB.improvements(player, MD, KNOWN[2])[1], 3)
check("a dear gadget's estimates are red", dn.sections[2].rows[1].dot == RED)

local groups = WB.groups(KNOWN, TOYS)
check("the categories: Gadgets, then the toys' in their order", table.concat(groups, ",") == "Gadgets,Toys,Curios", table.concat(groups, ","))
local prods = WB.products(MD, "Gadgets", KNOWN, TOYS)
check("Gadgets: the newly made on top", #prods == 2 and prods[1].text == "Power Axe" and prods[1].isNew and prods[2].text == "Neural Hat")
WORLD_HOURS = 500
prods = WB.products(MD, "Gadgets", KNOWN, TOYS)
check("after three days, the highest level first", prods[1].text == "Power Axe" and not prods[1].isNew)
check("a gadget's cost is its work cost", prods[1].cost["Base.ScrapMetal"] == 4)
local curios = WB.products(MD, "Curios", KNOWN, TOYS)
check("the drinking buddy's picture (the mod's swap)", curios[1].text == "Grandfather Clock" and curios[1].tex.path == "LS_Inventions_32:icon")
local dp = WB.productionInfo(MD, prods[1], 3)
check("a thing's details: description and the category's note", dp.title == "Power Axe" and dp.paras[1].text == "Chops trees by itself."
    and dp.paras[2].dim and dp.paras[2].text == EN.IGUI_Inventions_Panel_Gadgets)
local st = dp.sections[1]
check("its stats: level, how many made, category", st.head == "Stats" and st.rows[1].value == "2" and st.rows[2].value == "2" and st.rows[3].value == "Tool")
check("its costs item by item", dp.sections[2].rows[1].label == "Scrap Metal" and dp.sections[2].rows[1].value == "4")
check("its time", dp.time == "~0:08", dp.time)
local toys = WB.products(MD, "Toys", KNOWN, TOYS)
local dt = WB.productionInfo(MD, toys[1], 3)
check("a toy: its note in plain lines, its category, a furniture one says Furniture",
    dt.paras[2].text == "Toys costs are always fixed.\nProduction Time modifiers:\n(+) Toy level." and dt.sections[1].rows[3].value == "Toy"
    and WB.productionInfo(MD, curios[1], 3).sections[1].rows[3].value == "Furniture", dt.paras[2].text)

-- the window ------------------------------------------------------------------------------------------
local win = WB.open(player, bench, "LS_Workbench_0", KNOWN, TOYS, "research")
check("Research opens the window", win ~= nil and win.inUI and win.onTop and WB.win[0] == win)
check("its title is the workbench's name", win.title == "Invention Workbench")
local function frame()
    TABS, EMPTY, HELP, TEXTS, DOTS = {}, {}, nil, {}, {}
    win:update()
    win:prerender()
end
local function has(t) for _, s in ipairs(TEXTS) do if s == t then return true end end return false end
frame()
check("the window is 920 wide, in the middle of the screen", win.width == 920 and win.x == math.floor((1920 - 920) / 2))
check("two tabs, Research open", #TABS == 2 and TABS[1].text == "Research" and TABS[1].active and TABS[2].text == "Production")
check("the stencils balance", (win._st or 0) == 0, win._st)
check("the heads", has("Inventions") and has("Improvements"))
local function hitsOf(list)
    local out = {}
    for _, h in ipairs(win._hits) do if h.kind == "row" and h.list == list then out[#out + 1] = h end end
    return out
end
check("2 gadgets, 5 improvements", #hitsOf("left") == 2 and #hitsOf("mid") == 5)
check("the improvement rows show their levels", has("2/5") and has("5/5"))
check("the first improvement is picked: its details show", has("Better grip") and win.s.r.mid == 1)
check("the band: Cancel, then Start (the main one)", BAND.buttons[1].label == "Cancel" and BAND.buttons[2].label == "Start" and BAND.buttons[2].variant == "primary")
check("a fully researched one: Start off, with the reason", BAND.buttons[2].disabled and BAND.buttons[2].help == defaults.UI_ZeD_LSWB_Maxed)

local function click(h)
    local cx, cy = h.x + 2, h.y + 2
    MX, MY, MOUSE_ON = cx, cy, true
    win:onMouseDown(cx, cy)
    win:onMouseUp(cx, cy)
    frame()
end
click(hitsOf("mid")[2])
check("a click picks an improvement, its details show", win.s.r.mid == 2 and has("Sharper edge") and has("Effects: Cuts deeper."))
check("the skill and cost squares", DOTS[1] == "green" and DOTS[2] == "yellow")
check("the band says the time; Start is on", BAND.status and BAND.status.text == "Time: ~0:24" and not BAND.buttons[2].disabled
    and BAND.buttons[2].help == EN.Tooltip_LSRSM_ResBtn)
check("the pointer's help line is the row's kind", HELP == imps[2].tip)
click(hitsOf("mid")[5])
check("a locked row can be read: Start off with the mod's reason", win.s.r.mid == 5 and BAND.buttons[2].disabled and BAND.buttons[2].help == fire.tipLine)
check("its reason on the pointer's help line is one line (the line holds one)", HELP == fire.tipLine and not HELP:find("\n", 1, true))
click(hitsOf("left")[2])
check("a gadget opens its improvements", win.s.r.left == 2 and #hitsOf("mid") == 1 and has("Focus"))
-- the tabs keep the gadget
local tabP
for _, h in ipairs(win._hits) do if h.kind == "tab" and h.tab == "production" then tabP = h end end
click(tabP)
check("Production opens on the same gadget", win.s.tab == "production" and TABS[2].active and win.s.p.left == 1
    and WB.view(win.s).mid[win.s.p.mid].text == "Neural Hat")
check("its heads", has("Categories") and has("Things to make"))
check("3 categories, the things in Gadgets", #hitsOf("left") == 3 and #hitsOf("mid") == 2)
check("its details", has("Stats") and has("Num. Created") and BAND.status.text == "Time: ~0:08")
check("Start is on for a thing to make", not BAND.buttons[2].disabled and BAND.buttons[2].help == EN.Tooltip_LSRSM_ProdBtn)
click(hitsOf("left")[2])
check("Toys", #hitsOf("mid") == 1 and has("Yo-yo"))
local tabR
for _, h in ipairs(win._hits) do if h.kind == "tab" and h.tab == "research" then tabR = h end end
click(tabR)
check("back on Research, where it was", win.s.tab == "research" and win.s.r.left == 2)
-- the workbench taken
BENCH_MD.author = "Someone Else"
frame()
check("the workbench taken: Start off, the mod's reason", BAND.buttons[2].disabled and BAND.buttons[2].help == EN.Tooltip_LSRSM_ResBtnOff_b)
BENCH_MD.author = nil
-- Start
click(hitsOf("left")[1])
click(hitsOf("mid")[2])
local startB
for _, h in ipairs(win._hits) do if h.kind == "btn" and h.id == "start" then startB = h end end
click(startB)
check("Start walks to the workbench and sets the mod's research up", WALKS == 1 and #QUEUE == 1)
local a = QUEUE[1].args
check("with the mod's work params", a[1] == 77 and a[2] == BENCH_MD and a[3] == false and a[4] == "LS_Workbench_0"
    and a[6][2] == "Research" and a[6][3] == "PowerAxe" and a[6][4] == "invItem" and a[6][5] == "sharp" and a[6][6] == 2)
check("and the window closes", win._done and not win.inUI and WB.win[0] == nil)
-- on another project: ZeD's question
MD.invData.lsWkID = 9
win = WB.open(player, bench, "LS_Workbench_0", KNOWN, TOYS, "production")
frame()
check("Production opens on Production", win.s.tab == "production")
for _, h in ipairs(win._hits) do if h.kind == "btn" and h.id == "start" then startB = h end end
click(startB)
local dq = DIALOGS[#DIALOGS]
check("on another project Start asks ZeD's question, the mod's words", dq and dq.up and dq.yesno and dq.text == EN.IGUI_Inventions_Abandon and #QUEUE == 1)
for _ = 1, 10 do frame() end
check("the window waits while it asks", not win._done)
local tabR2
for _, h in ipairs(win._hits) do if h.kind == "tab" and h.tab == "research" then tabR2 = h end end
click(tabR2)
click(hitsOf("left")[2])
check("while it asks the window takes no clicks (the mod's menus took none)", win.s.tab == "production" and win.s.p.left == 1)
check("nor Escape (the question answers it first)", not ZeD.EscapeTakers.lsWorkbench() and not win._done)
answer(dq, false)
check("No: nothing starts, the window stays", #QUEUE == 1 and not win._done)
click(startB)
dq = DIALOGS[#DIALOGS]
answer(dq, true)
check("Yes: the mod's production starts with its cost", #QUEUE == 2 and QUEUE[2].args[3]["Base.ScrapMetal"] == 4 and QUEUE[2].args[6][2] == "Production")
check("and the window closes", win._done)
-- the tab is the one Start was pressed on
win = WB.open(player, bench, "LS_Workbench_0", KNOWN, TOYS, "production")
frame()
for _, h in ipairs(win._hits) do if h.kind == "btn" and h.id == "start" then startB = h end end
click(startB)
dq = DIALOGS[#DIALOGS]
win.s.tab = "research"   -- (were the tab to change under the question somehow)
answer(dq, true)
check("Yes starts what Start was pressed on", #QUEUE == 3 and QUEUE[3].args[6][2] == "Production" and QUEUE[3].args[6][3] == "PowerAxe")
-- walking off while it asks shuts both, and nothing starts
win = WB.open(player, bench, "LS_Workbench_0", KNOWN, TOYS, "research")
frame()
click(hitsOf("mid")[2])
for _, h in ipairs(win._hits) do if h.kind == "btn" and h.id == "start" then startB = h end end
click(startB)
dq = DIALOGS[#DIALOGS]
MOVING = true
for _ = 1, 5 do frame() end
MOVING = false
check("walking off while it asks shuts the window and the question (the mod's close took its panel)", win._done and dq.destroyed
    and #QUEUE == 3)
-- moving at the moment of Yes: nothing starts
win = WB.open(player, bench, "LS_Workbench_0", KNOWN, TOYS, "research")
frame()
click(hitsOf("mid")[2])
for _, h in ipairs(win._hits) do if h.kind == "btn" and h.id == "start" then startB = h end end
click(startB)
dq = DIALOGS[#DIALOGS]
MOVING = true
answer(dq, true)
MOVING = false
check("Yes while walking off starts nothing and closes", #QUEUE == 3 and win._done)
MD.invData.lsWkID = nil
-- walking off, the workbench gone, Escape
win = WB.open(player, bench, "LS_Workbench_0", KNOWN, TOYS, "research")
frame()
MOVING = true
for _ = 1, 5 do frame() end
check("walking off closes it", win._done)
MOVING = false
win = WB.open(player, bench, "LS_Workbench_0", KNOWN, TOYS, "research")
BENCH_OK = false
for _ = 1, 299 do win:update() end
check("the workbench gone: not before its check", not win._done)
win:update()
check("the workbench gone closes it", win._done)
BENCH_OK = true
win = WB.open(player, bench, "LS_Workbench_0", KNOWN, TOYS, "research")
frame()
check("Escape cancels (ZeD's Escape hook), the pause menu stays shut", ESC() and win._done and #QUEUE == 3)
check("with nothing open Escape is not taken", not ZeD.EscapeTakers.lsWorkbench())
-- opening again
win = WB.open(player, bench, "LS_Workbench_0", KNOWN, TOYS, "research")
frame()
check("opening it again on the other tab brings it up on that tab", WB.open(player, bench, "x", KNOWN, TOYS, "production") == win
    and win.s.tab == "production" and win.broughtUp == 1)
MD.LSMoodles.Eureka.Level = 1
win:finish()
win = WB.open(player, bench, "LS_Workbench_0", KNOWN, TOYS, "production")
frame()
check("with Eureka the Research tab is shut", TABS[1].disabled and not TABS[2].disabled)
for _, h in ipairs(win._hits) do if h.kind == "tab" and h.tab == "research" then tabR = h end end
click(tabR)
check("and does not open", win.s.tab == "production")
check("its help line is the mod's reason", HELP == EN.Tooltip_Eureka)
-- (the pad: the shut tab says why, and offers no A)
WB.qaJoy = { player = 0 }
win._foc = { id = "tab1" }
frame()
local spr = win:getFooterPrompts()
check("on a pad the shut tab says why in the pad's line, no A", spr[1] == EN.Tooltip_Eureka and spr[2].glyph == "B" and #spr == 2)
win._foc = { id = "tab2" }
frame()
spr = win:getFooterPrompts()
check("the open tab offers no A", #spr == 1 and spr[1].glyph == "B")
WB.qaJoy = nil
MD.LSMoodles.Eureka.Level = 0
win:finish()

-- the controller --------------------------------------------------------------------------------------
MX, MY, MOUSE_ON = -1, -1, false
local JD = { player = 0, focus = "the game" }
JoypadState.players[1] = JD
win = WB.open(player, bench, "LS_Workbench_0", KNOWN, TOYS, "research")
check("a pad player's pad goes to the window", JD.focus == win and win.prevFocus == "the game")
frame()
frame()
check("it lands on the picked improvement", win._foc.list == "mid" and win._foc.i == 1)
win:onJoypadDirDown()
frame()
check("Down steps and the details follow", win._foc.i == 2 and win.s.r.mid == 2 and has("Sharper edge"))
local pr = win:getFooterPrompts()
check("the prompts: A Start, B Cancel", pr[1].glyph == "A" and pr[1].label == "Start" and pr[2].label == "Cancel")
win:onJoypadDirDown()
frame()
win:onJoypadDirDown()
frame()
pr = win:getFooterPrompts()
check("on one that cannot start, no A: the reason leads the pad's line", pr[1] == defaults.UI_ZeD_LSWB_NeedSkills and pr[2].glyph == "B", tostring(pr[1]))
win:onJoypadDirLeft()
frame()
check("Left goes to the gadgets, onto the picked one", win._foc.list == "left" and win._foc.i == win.s.r.left, tostring(win._foc.list) .. " " .. tostring(win._foc.id))
check("the prompts there: A Choose", win:getFooterPrompts()[1].label == "Choose")
win._foc = { list = "left", i = 2 }
frame()
win:onJoypadDown(Joypad.AButton, JD)
frame()
check("A opens a gadget", win.s.r.left == 2 and #hitsOf("mid") == 1)
win._foc = { list = "left", i = 1 }
frame()
win:onJoypadDown(Joypad.AButton, JD)
frame()
win:onJoypadDirUp()
frame()
check("Up off the top of the list reaches the tabs", win._foc.id == "tab1", tostring(win._foc.id))
win:onJoypadDirRight()
frame()
check("Right along the tabs", win._foc.id == "tab2")
win:onJoypadDown(Joypad.AButton, JD)
frame()
check("A on Production opens it", win.s.tab == "production")
win:pressTab("research")
-- coming back into the middle list lands on the pick, which does not change by the way
win.s.r.mid = 3
win._foc = { list = "mid", i = 3 }
frame()
win:onJoypadDirRight()
frame()
check("Right from the middle list reaches the details", win._foc.id == "info" or win._foc.id == "cancel" or win._foc.id == "start", tostring(win._foc.id))
win._foc = { id = "cancel" }
frame()
win:onJoypadDirUp()
frame()
check("Up from the band back into the list lands on the picked row, not the nearest; the pick stays", win._foc.list == "mid"
    and win._foc.i == 3 and win.s.r.mid == 3, tostring(win._foc.list) .. " " .. tostring(win._foc.i))
win:onJoypadDirLeft()
frame()
check("on to the gadgets: the picked one", win._foc.list == "left" and win._foc.i == win.s.r.left)
-- Start pauses the game (punch list 263)
local PAUSED = 0
JD.controller = { onPauseButtonPressed = function() PAUSED = PAUSED + 1 end }
win:onJoypadDown(Joypad.Start, JD)
check("the pad's Start pauses the game; the window keeps the pad", PAUSED == 1 and JD.focus == win and not win._done)
win._foc = { list = "mid", i = 3 }
frame()
win:followFocus()
-- long details scroll under the pad
EN.IGUI_Inventions_turbo_desc_short = "Goes."
EN.IGUI_Inventions_turbo_desc = string.rep("A very long line about the turbo. ", 40)
WB.dirty(win.s)
frame()
frame()
check("long details get a scrollbar and a stop", SB["lswb:info"] and win._infoTotal > 290)
win._foc = { id = "info" }
frame()
win:onJoypadDirDown()
check("Down on the details scrolls them", win._scroll.info > 0)
local far = 0
while win._foc.id == "info" and far < 100 do win:onJoypadDirDown(); frame(); far = far + 1 end
check("and leaves them off their end", win._foc.id ~= "info" and far < 100, tostring(win._foc.id))
check("the stencils still balance", (win._st or 0) == 0)
-- A starts from the list
win._foc = { list = "mid", i = 2 }
frame()
win:followFocus()
frame()
win:onJoypadDown(Joypad.AButton, JD)
check("A on an improvement starts it and the pad goes back", #QUEUE == 4 and win._done and JD.focus == "the game")
-- the question gives the pad back to the window
MD.invData.lsWkID = 9
win = WB.open(player, bench, "LS_Workbench_0", KNOWN, TOYS, "research")
frame()
frame()
win._foc = { list = "mid", i = 2 }
frame()
win:followFocus()
frame()
win:onJoypadDown(Joypad.AButton, JD)
dq = DIALOGS[#DIALOGS]
check("on a pad the question takes the pad and gives it back to the window", JD.focus == dq and dq.prevFocus == win)
win:onJoypadDown(Joypad.BButton, JD)
check("while it asks the window's buttons do nothing", not win._done)
answer(dq, false)
check("No gives the pad back to the window", JD.focus == win)
-- walking off with the question up: both shut, the pad goes back to the game
win:onJoypadDown(Joypad.AButton, JD)
dq = DIALOGS[#DIALOGS]
MOVING = true
for _ = 1, 5 do frame() end
MOVING = false
check("walking off with the question up: both shut and the pad goes back to the game", win._done and dq.destroyed and JD.focus == "the game"
    and #QUEUE == 4, tostring(JD.focus))
win = WB.open(player, bench, "LS_Workbench_0", KNOWN, TOYS, "research")
MD.invData.lsWkID = nil
frame()
win:onJoypadDown(Joypad.BButton, JD)
check("B cancels and the pad goes back", win._done and JD.focus == "the game")
JoypadState.players[1] = nil

-- the workbench's menu ----------------------------------------------------------------------------------
ORIG = {}
InventionsMenu.workbench.doBuildMenu(0, {}, {}, bench, "LS_Workbench_0")
check("the menu is still the mod's (it is only listened to)", ORIG[1] == "build" and WB.ctx[0].workbench == bench)
InventionsMenu.workbench.onResearchUI(KNOWN, TOYS)
check("Research opens ZeD's window, not the mod's", WB.win[0] ~= nil and WB.win[0].s.tab == "research" and #ORIG == 1)
WB.win[0]:finish()
InventionsMenu.workbench.onProductionUI(KNOWN, TOYS)
check("Production opens ZeD's window on Production", WB.win[0] ~= nil and WB.win[0].s.tab == "production" and #ORIG == 1)
WB.win[0]:finish()
-- split screen: the player whose menu was clicked (the game's menu and ZeD's both set it just before the option runs:
-- ctx_reqtip_sim's PLAYER checks ZeD's), not the last one whose menu was built
WB.lastPn = 1
ISContextMenu = { globalPlayerContext = 0 }
InventionsMenu.workbench.onResearchUI(KNOWN, TOYS)
check("split screen: the window opens for the player who clicked", WB.win[0] ~= nil and #ORIG == 1)
WB.win[0]:finish()
-- a number left from a player who never built a workbench menu (an earlier menu of theirs) is passed over
WB.lastPn = 0
ISContextMenu = { globalPlayerContext = 2 }
InventionsMenu.workbench.onResearchUI(KNOWN, TOYS)
check("split screen: a player with no workbench menu is passed over for the one who built it",
    WB.win[0] ~= nil and WB.win[2] == nil and #ORIG == 1)
WB.win[0]:finish()
ISContextMenu = nil
BUSY = true
InventionsMenu.workbench.onResearchUI(KNOWN, TOYS)
check("a busy character gets nothing (the mod's rule)", WB.win[0] == nil and #ORIG == 1)
BUSY = false
SAFE = true
InventionsMenu.workbench.onResearchUI(KNOWN, TOYS)
check("in safe mode it is the mod's", ORIG[2] == "research" and WB.win[0] == nil)
local fp = LSInvForgetPanel:new(InventionsMenu.workbench, player, bench, { 0, "Invention", "Yoyo" })
check("in safe mode Set-up for Inventing's panel is the mod's", fp.mod and ORIG[3] == "forget")
SAFE = false
local nd = #DIALOGS
fp = LSInvForgetPanel:new(InventionsMenu.workbench, player, bench, { 0, "Invention", "Yoyo" })
fp:initialise()
fp:addToUIManager()
dq = DIALOGS[#DIALOGS]
check("Set-up for Inventing over a project asks ZeD's question", #DIALOGS == nd + 1 and dq.text == EN.IGUI_Inventions_Abandon and #ORIG == 3)
answer(dq, true)
check("Yes is the mod's own start, with its params", #LIVE_STARTS == 1 and LIVE_STARTS[1].workParams[3] == "Yoyo"
    and LIVE_STARTS[1].character == player and LIVE_STARTS[1].workbench == bench)
fp = LSInvForgetPanel:new(InventionsMenu.workbench, player, bench, { 0, "Invention", "Yoyo" })
fp:initialise()
fp:addToUIManager()
dq = DIALOGS[#DIALOGS]
check("the stand-in is up while its question is", fp:isVisible())
fp:setVisible(false)
fp:removeFromUIManager()
check("the menu shutting it closes the question", dq.destroyed and not fp:isVisible() and #LIVE_STARTS == 1)
-- the mod's panel shut itself when the character walked on (more than 10 frames) or the workbench went: the question too
local function forget()
    local f = LSInvForgetPanel:new(InventionsMenu.workbench, player, bench, { 0, "Invention", "Yoyo" })
    f:initialise()
    f:addToUIManager()
    return f, DIALOGS[#DIALOGS]
end
fp, dq = forget()
check("its watch rides on the question's own update, not the game's tick (the mod's panel's pace)",
    type(dq.update) == "function" and #TICKS == 0)
WALKING = true
for _ = 1, 11 do dq:update() end
check("a short step leaves the question up", fp:isVisible())
dq:update()
WALKING = false
check("walking on shuts it, and nothing starts", dq.destroyed and not fp:isVisible() and #LIVE_STARTS == 1)
fp, dq = forget()
BENCH_OK = false
for _ = 1, 99 do dq:update() end
check("the workbench gone: not before its check", fp:isVisible())
dq:update()
BENCH_OK = true
check("the workbench gone shuts it", dq.destroyed and #LIVE_STARTS == 1)
fp, dq = forget()
answer(dq, false)
dq:update()
check("No starts nothing", #LIVE_STARTS == 1 and not fp:isVisible())
fp, dq = forget()
dq:update(); dq:update()
check("the question's own update still runs under the watch", dq.ups == 2 and fp:isVisible())
answer(dq, true)
WALKING = true
for _ = 1, 20 do dq:update() end
WALKING = false
check("Yes starts once, and the watch lets go of an answered question", #LIVE_STARTS == 2 and not dq.destroyed)
local w1, w2, w3 = InventionsMenu.workbench.onResearchUI, InventionsMenu.workbench.doBuildMenu, LSInvForgetPanel.new
WB.wrap()
for _, fn in ipairs(STARTS) do fn() end
check("wrapping twice wraps once", InventionsMenu.workbench.onResearchUI == w1 and InventionsMenu.workbench.doBuildMenu == w2
    and LSInvForgetPanel.new == w3)

print(checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
