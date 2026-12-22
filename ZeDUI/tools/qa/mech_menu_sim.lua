-- ZeDUI/tools/qa/mech_menu_sim.lua  (Dec 10 2026, Build 1.2)
-- What other mods add to the game's mechanics window, in ZeD's Vehicle tab: the real MechanicsTab.lua on Lua 5.1 stubs
-- of the game, with two stand-in mods; the mods' checks fail on the tab as it was (git show BASE).
--   * a mod's whole-car row on a part with no rows of its own (Better Auto Mechanics, Auto Mechanics): the menu opens,
--     by mouse and by controller; no such mod, and a part with nothing to offer opens nothing, as before
--   * armor over a part (Tsar's Common Library): Uninstall greys, its needs name the armor; off again, it lights
--   * a mod's function on the game's window closing (All In One Tool) runs as a look ends; the game's own does not
-- What it can't show: the drawing, the game's own menu, the pad's dispatch.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/mech_menu_sim.lua

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]mech_menu_sim%.lua$", "")
local BASE = "fafa82c40"   -- before this change
local out = print

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        out("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function readFile(path)
    local f = io.open(path, "rb")
    if not f then return nil end
    local s = f:read("*a")
    f:close()
    return s
end
local function gitShow(path)
    local pipe = io.popen('git -C "' .. (ROOT ~= "" and ROOT or ".") .. '" show ' .. BASE .. ':' .. path .. ' 2>NUL')
    local s = pipe and pipe:read("*a") or ""
    if pipe then pipe:close() end
    return s
end

local WORDS = {}
for k, v in (readFile(ROOT .. "42/media/lua/shared/Translate/EN/UI.json") or ""):gmatch('"([%w_]+)"%s*:%s*"(.-)"%s*,?%s*\r?\n') do WORDS[k] = v end
WORDS.IGUI_VehiclePartEngine = "Engine"
WORDS.IGUI_VehiclePartTireFrontLeft = "Front Left Tire"
WORDS.IGUI_VehiclePartArmorTire = "Wheel Armor"
WORDS.Tooltip_vehicle_requireUnistalled = "Needs off"

-- ---------------------------------------------------------------------------
-- THE GAME, as far as these checks ask
-- ---------------------------------------------------------------------------
local W = {}
local function typeList(t)
    return { size = function() return #t end, get = function(_, i) return t[i + 1] end, isEmpty = function() return #t == 0 end }
end
local function partStub(id, f)
    local p = { id = id }
    function p:getId() return self.id end
    function p:getVehicle() return W.v end
    function p:getInventoryItem() return f.item end
    function p:getItemType() return f.itype end
    function p:getTable(k) return f.tables and f.tables[k] or nil end
    function p:getScriptPart() return { isRepairMechanic = function() return f.repairMech == true end } end
    function p:getCondition() return f.cond or 90 end
    function p:getCategory() return f.cat or "Other" end
    function p:getArea() return "Engine" end
    function p:getContainerSeatNumber() return -1 end
    function p:getItemContainer() return nil end
    function p:getWindow() return nil end
    function p:getDoor() return nil end
    function p:getModData() return f.modData or {} end
    function p:isContainer() return false end
    return p
end

local function load(src)
    W = { menus = {}, said = {}, ran = {}, ticks = {} }
    require = function() end
    Events = { OnPlayerUpdate = { Add = function(fn) W.ticks[#W.ticks + 1] = fn end, Remove = function() end } }
    print = function() end
    getText = function(k) return WORDS[k] or k end
    getTextOrNull = function(k) return WORDS[k] end
    getTimestampMs = function() return 1000 end
    getMouseX = function() return 0 end
    getMouseY = function() return 0 end
    getItem = function() return nil end
    getItemName = function(full) return tostring(full) end
    string.split = string.split or function(s, sep)
        local t = {}
        for piece in string.gmatch(s, "[^" .. sep .. "]+") do t[#t + 1] = piece end
        return t
    end
    Perks = { Mechanics = "Mechanics", FromString = function(n) return n end }
    FixingManager = { getFixes = function(item) return typeList(item and item.fixes or {}) end }
    VehicleUtils = {
        getItems = function() return W.byType or {}, {} end,
        RequiredKeyNotFound = function() return false end,
        getItemScripts = function() return {} end,
        calculateInstallationSuccess = function() return 100, 0 end,
        split = function(s, sep) local a, b = string.match(s, "^(.-)" .. sep .. "(.*)$"); return a, b end,
    }
    local tool = { getContainer = function() return nil end }
    ISVehicleMechanics = { getWrench = function() return tool end, getScrewdriver = function() return tool end }
    UIManager = { getSpeedControls = function() return { getCurrentGameSpeed = function() return 1 end } end }
    HaloTextHelper = { addBadText = function(_, text) W.said[#W.said + 1] = tostring(text) end }
    ISVehiclePartMenu = { onUninstallPart = function() W.ran[#W.ran + 1] = "uninstall" end,
                          onInstallPart = function() W.ran[#W.ran + 1] = "install" end }
    -- the game's part menu: a pooled context, hidden again for a part with no rows of its own
    ISContextMenu = {}
    function ISContextMenu:addOption(name) self.numOptions = self.numOptions + 1; self.rows[#self.rows + 1] = name end
    function ISContextMenu:setVisible(on) self.shown = on end
    function ISContextMenu:getIsVisible() return self.shown == true end
    JoypadState = { players = {} }
    setJoypadFocus = function(_, to) W.focus = to end
    local pooled = setmetatable({}, { __index = ISContextMenu })
    function ISVehicleMechanics:getAbsoluteX() return 0 end
    function ISVehicleMechanics:getAbsoluteY() return 0 end
    function ISVehicleMechanics:doPartContextMenu(part)
        pooled.numOptions, pooled.rows, pooled.shown = 1, {}, true
        self.context = pooled
        if part:getInventoryItem() then self.context:addOption("Uninstall") end
        if self.context.numOptions == 1 then self.context:setVisible(false) end
    end
    local ui = setmetatable({}, { __index = ISVehicleMechanics })
    W.ui, W.pooled = ui, pooled
    getPlayerMechanicsUI = function() return ui end
    ZeD = {
        getFixes = function(item) return FixingManager.getFixes(item) end,   -- (Atoms.lua's guard)
        tr = function(k, ...)
            local t, args = WORDS[k] or k, { ... }
            return (string.gsub(t, "%%(%d)", function(n) local v = args[tonumber(n)]; return v ~= nil and tostring(v) or ("%" .. n) end))
        end,
        trBare = function(k) return WORDS[k] or k end,
        textCase = function(s) return s end,
        btnCase = function(s) return s end,
        MechTrailer = { focusTarget = function() return nil end },
        T = { px = function(n) return n end },
        CraftingCore = { PANE_W_SPLIT = 240 },
    }
    -- the hidden-actions sort as Molecules.lua has it, set to "folded"
    ZeD.Disclose = {
        split = function(verbs)
            local shown, hidden = {}, {}
            for _, v in ipairs(verbs or {}) do
                if v.sensible ~= false then
                    if v.canDo then shown[#shown + 1] = v else hidden[#hidden + 1] = v end
                end
            end
            return shown, hidden
        end,
        needsLine = function(v) return v.needsLine or ((v.label or "") .. " needs " .. tostring(v.needs) .. ".") end,
    }
    local f, err = loadstring(src, "@MechanicsTab.lua")
    if not f then return nil, err end
    local ok, e2 = pcall(f)
    if not ok then return nil, e2 end
    return ZeD.MechanicsTab
end

local function chr(seatIn)
    local c = { x = 0, y = 0 }
    function c:getPlayerNum() return 0 end
    function c:getPerkLevel() return 5 end
    function c:getInventory() return { haveThisKeyId = function() return true end, getNumberOfItem = function() return 3 end,
                                       containsTag = function() return true end, getFirstTypeRecurse = function() return nil end } end
    function c:isRecipeActuallyKnown() return true end
    function c:getVehicle() return seatIn end
    function c:getX() return self.x end
    function c:getY() return self.y end
    function c:getZ() return 0 end
    return c
end
local function car(f)
    local v = { parts = {}, x = f.x or 0, y = 0 }
    function v:getId() return f.id or 1 end
    function v:getPartById(id) return self.parts[id] end
    function v:getScript() return { getEngineRepairLevel = function() return 1 end } end
    function v:isEngineStarted() return false end
    function v:isEngineRunning() return false end
    function v:canInstallPart() return f.canInstall == true end
    function v:canUninstallPart() return f.canUninstall == true end
    function v:getKeyId() return 7 end
    function v:isHotwired() return false end
    function v:getX() return self.x end
    function v:getY() return self.y end
    function v:getZ() return 0 end
    function v:getSquare() return {} end
    function v:isRemovedFromWorld() return false end
    function v:setMechanicUIOpen(on) self.mechOpen = on end
    function v:setActiveInBullet() end
    W.v = v
    return v
end
local function verbIn(list, id) for _, sv in ipairs(list or {}) do if sv.id == id then return sv end end return nil end

-- ---------------------------------------------------------------------------
local function standIn()   -- a mod's whole-car row, as such mods add it: after the game's own menu is built
    local was = ISVehicleMechanics.doPartContextMenu
    function ISVehicleMechanics:doPartContextMenu(part, x, y)
        was(self, part, x, y)
        self.context:addOption("Stand-in: work on everything")
    end
end

local function run(src)
    local res, why = {}, {}
    local MT, err = load(src)
    if not MT then return { load = false }, { load = err } end
    res.load = true
    local T = MT._test
    local function try(bug, fn)
        local ok, pass, d = pcall(fn)
        res[bug] = ok and pass == true
        why[bug] = ok and d or pass
    end
    try("close", function()
        local lent, gameClosed = true, 0
        local function game(self) self:setVisible(false); self:removeFromUIManager(); gameClosed = gameClosed + 1 end
        ISVehicleMechanics.close = game
        ZeD.StepAside = { ownerOfFn = function(fn) return fn ~= game and { id = "m" } or nil end }
        MT.modClose()
        if gameClosed ~= 0 then return false, "the game's own close ran" end
        ISVehicleMechanics.close = function(self) lent = false; return game(self) end
        MT.modClose()
        return not lent and gameClosed == 1 and src:find("    MT.modClose%(%)\r?\n    if gone then return end") ~= nil
    end)
    local win = { _mech = {} }
    local v = car({ canUninstall = true })
    local bare, tire = partStub("GloveBox", {}), partStub("TireFrontLeft", { item = {} })
    try("plain", function()
        T.partContextMenu(bare, chr(nil), win, 5, 5)
        local none = W.pooled.shown
        T.partContextMenu(tire, chr(nil), win, 5, 5)
        return none == false and W.pooled.shown == true, tostring(none) .. " " .. tostring(W.pooled.shown)
    end)
    standIn()
    try("broken", function()   -- a menu that fails to build never brings back the last one
        T.partContextMenu(tire, chr(nil), win, 5, 5)
        W.pooled.shown = false
        local was = ISVehicleMechanics.doPartContextMenu
        ISVehicleMechanics.doPartContextMenu = function() error("a mod's error") end
        T.partContextMenu(tire, chr(nil), win, 5, 5)
        ISVehicleMechanics.doPartContextMenu = was
        return W.pooled.shown == false
    end)
    try("mouse", function()
        T.partContextMenu(bare, chr(nil), win, 5, 5)
        return W.pooled.shown == true and #W.pooled.rows == 1 and win._mech.partMenu == W.pooled, tostring(W.pooled.shown)
    end)
    try("pad", function()
        JoypadState.players[1] = {}
        W.focus = nil
        T.partContextMenu(bare, chr(nil), win, 5, 5)
        return W.focus == W.pooled and W.pooled.origin == win and W.pooled.mouseOver == 1, tostring(W.focus)
    end)
    try("armor", function()
        local f = { item = { fixes = {} }, itype = typeList({ "Base.Tire" }), tables = { uninstall = {} },
                    modData = { tuning2 = { protectionRequireUninstalled = { ArmorTire = true } } } }
        local p = partStub("TireFrontLeft", f)
        local plate = { item = {} }
        v.parts.TireFrontLeft, v.parts.ArmorTire = p, partStub("ArmorTire", plate)
        local n = T.needsFor({ pick = 1, fixPick = 1 }, p, "uninstall", chr(nil), v)
        local row
        for _, r in ipairs(n.rows or {}) do if r.label == "Wheel Armor" then row = r end end
        plate.item = nil
        local n2 = T.needsFor({ pick = 1, fixPick = 1 }, p, "uninstall", chr(nil), v)
        return n.ok == false and row ~= nil and row.ok == false and n2.ok == true,
            tostring(n.ok) .. ", row " .. tostring(row ~= nil) .. ", off " .. tostring(n2.ok)
    end)
    return res, why
end

local MTP = "42/media/lua/client/ZeD/MechanicsTab.lua"
local src = readFile(ROOT .. MTP)
check("MechanicsTab.lua is read", src ~= nil)
local res, why = run(src or "")
check("the tab loads on the stubs", res.load, why.load)
-- (a mod's whole-car rows and the armor over a part are 1.2's: the stable line's tab has neither)
local NOW = src and src:find("function MT.heldBy(", 1, true) and { "plain", "broken", "mouse", "pad", "armor", "close" } or { "plain", "broken", "close" }
for _, b in ipairs(NOW) do check(b .. " (the tab now)", res[b] == true, why[b]) end

local old = gitShow(MTP)
if old ~= "" then
    local ro, wo = run(old)
    check("the old tab loads on the stubs", ro.load, wo.load)
    check("plain on the old tab", ro.plain, wo.plain)
    for _, b in ipairs({ "mouse", "pad", "armor" }) do check(b .. " fails on the old tab", ro[b] ~= true, wo[b]) end
else
    out("(no git: the old tab's checks skipped)")
end

print = out
out("mech_menu_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
