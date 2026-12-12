-- ZeDUI/tools/qa/rows_mods_sim.lua  (Dec 10 2026, Build; 1.2, the mods on the inventory windows and the hotbar)
-- The small ModSupport files of that list, on stand-ins of the game, ZeD and each mod:
--   PROX   Proximity Inventory: its key switches ZeD's Nearby loot; its own in safe mode
--   COND   Item Condition Overlay: its number on the belt, but a weapon's and what it has nothing for
--   TICK   Picking Meister: a right-click (or Y) on a menu row ticks it and ZeD's menu stays up
--   HANDS  Hands: its keys and Alt-click put the row pointed at in a hand
--   SADDLE Horse Utility Add-on: its scabbards as boxes on the belt, its panel off the screen
-- Run from the repo root:  lua51 ZeDUI/tools/qa/rows_mods_sim.lua
-- It prints FAIL lines and a last line "rows_mods_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]rows_mods_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local MS = ROOT .. "42/media/lua/client/ZeD/ModSupport/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end

local say = print
print = function(s) if not tostring(s):find("^%[ZeD%]") then say(s) end end
local FILES = {}
function require(p) return FILES[p] end
local function load(id, on)
    getActivatedMods = function()
        return { size = function() return on and 1 or 0 end, get = function() return "\\" .. id end }
    end
    ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
    local f = loadfile(MS .. id .. ".lua")
    if not f then return false end
    return pcall(f)
end

-- PROX
local flips, own, safe = 0, 0, false
ZeD = { Safe = { on = function() return safe end }, Settings = { flipNearbyLoot = function() flips = flips + 1 end } }
local function ownKey() own = own + 1 end
local P = { OnToggleForceSelected = ownKey }
FILES["ProximityInventory/ProximityInventory"] = P
check("PROX the file runs without the mod", load("ProximityInventory", false) and P.OnToggleForceSelected == ownKey)
check("PROX and with it", load("ProximityInventory", true) and P.OnToggleForceSelected ~= ownKey)
P.OnToggleForceSelected()
check("PROX the key is Nearby loot's", flips == 1 and own == 0)
safe = true
P.OnToggleForceSelected()
check("PROX the mod's own in safe mode", flips == 1 and own == 1)
local f = io.open(ROOT .. "42/media/lua/client/ZeD/Settings.lua", "rb")
local src = f:read("*a"); f:close()
check("PROX Settings has the switch, and its own key uses it", src:find("function ZeD.Settings.flipNearbyLoot", 1, true) ~= nil
    and select(2, src:gsub("flipNearbyLoot%(%)", "")) >= 2)
FILES["ProximityInventory/ProximityInventory"] = nil
check("PROX a mod without the function", load("ProximityInventory", true))

-- COND
local meter = nil
ZeD.Belt = { addMeter = function(_, fn) meter = fn end }
check("COND nothing without the mod", load("ItemCondition_KingEJ", false) and meter == nil)
check("COND a meter with it", load("ItemCondition_KingEJ", true) and meter ~= nil)
check("COND the mod not there yet", meter and meter({}) == nil)
local D, asked = nil, nil
ItemConditionOverlay = { getItemRenderData = function(_, hotbar) asked = hotbar; return D end }
local v, k
local function ask(d) D = d; v, k = nil, nil; if meter then v, k = meter({}) end end
ask({ percent = 30, tintR = 0.1, tintG = 0.2, tintB = 1 })
check("COND a bottle: how full, as a liquid", v == 0.3 and k == "fluid" and asked == true)
ask({ percent = 40, isBattery = true })
check("COND a light: its charge, one color", v == 0.4 and k == "flat")
ask({ percent = 50 })
check("COND the rest: by how much is left", v == 0.5 and k == nil)
ask({ percent = 90, weaponCond = { handle = 90 } })
check("COND a weapon keeps ZeD's", v == nil)
ask(nil)
check("COND nothing from the mod", v == nil)
ask({ percent = 250 })
check("COND never past full", v == 1)

-- TICK (ZeD.ContextMenu.modPress, cut from Overrides/ContextMenu.lua; the menus' own presses from their files)
local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local LUA = ROOT .. "42/media/lua/client/ZeD/"
local function cut(file, head)
    local s = slurp(LUA .. file)
    local a = s:find(head, 1, true)
    if not a then return end
    local _, b = s:find("\nend\n", a, true)
    assert(loadstring(s:sub(a, b)))()
end
local owner, fresh, logs = "mod", 0, 0
ZeD.ContextMenu = { refreshInPlace = function() fresh = fresh + 1 end }
ZeD.StepAside = { ownerOfFn = function() return owner end }
ZeD.logOnce = function() logs = logs + 1 end
cut("Overrides/ContextMenu.lua", "function ZeD.ContextMenu.modPress(")
Joypad = { AButton = 0, BButton = 1, LBumper = 4, RBumper = 5, YButton = 3 }
local function toggle(m) local o = m.options[m.mouseOver]; if o and o.pick then o.checkMark = not o.checkMark end end
ISContextMenu = { onRightMouseUp = toggle, onJoypadDown = function(m, b) if b == Joypad.YButton then toggle(m) end end }
local game = { mouseOver = -1, options = { { pick = true }, { pick = true }, {} } }
local defs = { { isBack = true } }
for i, o in ipairs(game.options) do defs[i + 1] = { vanillaRef = o, _vanillaMenu = game } end
ZeD_ContextMenu = {}
for _, h in ipairs({ "onRightMouseDown", "onJoypadDown" }) do cut("ZeD_ContextMenu.lua", "function ZeD_ContextMenu:" .. h .. "(") end
local shut = 0
local strip = setmetatable({ vanillaMenu = {}, _ctx = { items = defs, selected = 2 }, close = function() shut = shut + 1 end,
    hitZoneAt = function(_, x) return x and { id = x } end }, { __index = ZeD_ContextMenu })
strip:onRightMouseDown("ctxcell_3")
check("TICK the row under a right-click, the menu stays", game.options[2].checkMark == true and shut == 0 and fresh == 1 and game.mouseOver == -1)
strip:onJoypadDown(Joypad.YButton)
check("TICK the selected row with Y", game.options[1].checkMark == true and shut == 0 and fresh == 2)
strip:onRightMouseDown("ctxcell_2")
check("TICK and off again", game.options[1].checkMark == false and shut == 0)
strip:onRightMouseDown("ctxcell_4"); strip:onRightMouseDown("ctxcell_1"); strip:onRightMouseDown(nil)
check("TICK any other row or place: the right-click shuts it", shut == 3)
owner = nil
strip:onRightMouseDown("ctxcell_3")
check("TICK without a mod, as it was", shut == 4 and game.options[2].checkMark == true)
owner = "mod"
ISContextMenu.onRightMouseUp = function() error("broken") end
strip:onRightMouseDown("ctxcell_3")
check("TICK a mod's error: shut as ever, and said", shut == 5 and logs == 1)

-- SADDLE
local boxes = {}
ZeD.Belt = { addBox = function(id, spec) boxes[id] = spec end }
getText = function(k) return k end
getTexture = function(k) return k end
check("SADDLE nothing without the mod", load("HorseUtilityAddon", false) and boxes.HorseUtilityAddon1 == nil)
check("SADDLE nothing without its file", load("HorseUtilityAddon", true) and boxes.HorseUtilityAddon1 == nil)
local hit
local panel = { horse = nil, slots = {}, activateSlot = function(_, i) hit = i end }
FILES["HorseUtilityAddon/SaddleWeaponHotbar"] = { panels = { [0] = panel } }
load("HorseUtilityAddon", true)
local one, two = boxes.HorseUtilityAddon1, boxes.HorseUtilityAddon2
check("SADDLE two boxes", one ~= nil and two ~= nil)
check("SADDLE on foot: none, and its panel stays off the screen", one and one.state({}, 0) == nil and panel.keepOnScreen == false)
local gun = { getDisplayName = function() return "Rifle" end }
panel.horse = {}
panel.slots = { { textKey = "Left", keyIndex = 7, weapon = gun }, { textKey = "Right", keyIndex = 9 } }
local a, b = one and one.state({}, 0), two and two.state({}, 0)
check("SADDLE the gun in it, its key and its words", a and a.item == gun and a.badge == "7" and a.tex == nil and one.hint(a) == "Left | Rifle")
check("SADDLE an empty one, past the last key", b and b.item == nil and b.badge == nil and b.tex ~= nil and two.hint(b) == "Right")
check("SADDLE a press is the mod's own, no menu", b and two.menu(0, b) == nil and hit == 2)
check("SADDLE a player without one", one and one.state({}, 1) == nil)

-- HANDS: Stow, Equip, Place
do
    local clickFn, start, took = nil, nil, {}
    Events = { OnGameStart = { Add = function(fn) start = fn end } }
    local player, alt, prim = { me = true }, false, nil
    local bound = {}
    safe = false
    ZeD.Safe = { on = function() return safe end }
    -- the real asking function of ZeD's lists
    ZeD.InventoryRenderer = {}
    local fr = io.open(ROOT .. "42/media/lua/client/ZeD/InventoryRenderer.lua", "rb")
    local whole = fr:read("*a"):gsub("\r", ""); fr:close()
    local a, b = whole:find("local _rowClicks = {}", 1, true), whole:find("--- A release on a ZeD list of a drag another window started", 1, true)
    assert(loadstring(whole:sub(a, b - 1)))()
    local IR = ZeD.InventoryRenderer
    local content = { _playerObj = { getPlayerNum = function() return 0 end } }
    local axe, saw = { n = "axe" }, { n = "saw" }
    check("HANDS no mod: a click on a row is ZeD's", load("StowInHands", false) and IR.rowClick(content, axe, false) == false)
    ZeD.InvTip = { _frame = 10 }
    check("HANDS the file runs with the mod, before the mod's own", load("StowInHands", true) and IR.rowClick(content, axe, false) == false)
    StowInHands = { PLAYER = 0, player = function() return player end, useAltClick = function() return true end,
        isAltDown = function() return alt end, handForButton = function(l) return l end,
        handItem = function(_, p) return p and prim or nil end,
        equip = function(_, it, p) took[#took + 1] = it.n .. (p and " primary" or " secondary") end,
        bind = function(name, fn) bound[name] = fn end }
    start()
    check("HANDS its two keys are bound", bound["Equip Hovered To Primary"] and bound["Equip Hovered To Secondary"])
    check("HANDS a plain click is ZeD's", IR.rowClick(content, axe, false) == false and #took == 0)
    alt = true
    check("HANDS Alt and a click: the main hand", IR.rowClick(content, axe, false) == true and took[1] == "axe primary")
    check("HANDS Alt and a right click: the other", IR.rowClick(content, axe, true) == true and took[2] == "axe secondary")
    prim = axe
    check("HANDS the thing held there already: ZeD's click", IR.rowClick(content, axe, false) == false and #took == 2)
    check("HANDS a heading or a button is not a row", IR.rowClick(content, "hdr:name", false) == false)
    content._playerObj = { getPlayerNum = function() return 1 end }
    check("HANDS another player's window is not the mod's", IR.rowClick(content, saw, false) == false)
    local press = bound["Equip Hovered To Secondary"]
    press()
    check("HANDS the key with nothing pointed at", #took == 2)
    ZeD.InvTip._want = { item = saw, owner = { _playerObj = { getPlayerNum = function() return 0 end } }, frame = 10 }
    press()
    check("HANDS the key: the row pointed at", took[3] == "saw secondary")
    ZeD.InvTip._frame = 12; press()
    check("HANDS the pointer gone from it", #took == 3)
    ZeD.InvTip._want.frame, ZeD.InvTip._want.pad = 12, true; press()
    check("HANDS the controller's stop is not pointed at", #took == 3)
    safe = true
    ISInventoryPane = { getActualItems = function(l) return l end }
    getPlayerInventory = function() return { getIsVisible = function() return false end } end
    getPlayerLoot = function() return { getIsVisible = function() return true end, inventoryPane = { items = { axe, saw }, mouseOverOption = 2 } } end
    press()
    check("HANDS in safe mode the game's own list", took[4] == "saw secondary")
    safe, player = false, nil
    ZeD.InvTip._want.pad = nil; press()
    check("HANDS paused or dead: nothing", #took == 4)
    IR.addRowClick(function() error("mod") end)
    local good = true
    for _ = 1, 5 do good = good and pcall(IR.rowClick, content, saw, false) end
    check("HANDS a mod's error never reaches ZeD's click", good)
    for _, w in ipairs({ "ZeD_CharacterWindow", "ZeD_WorldWindow" }) do
        local fw = io.open(ROOT .. "42/media/lua/client/ZeD/" .. w .. ".lua", "rb")
        local n = select(2, fw:read("*a"):gsub("InventoryRenderer%.rowClick%(", "")); fw:close()
        check("HANDS " .. w .. " asks on both clicks", n == 2, n)
    end
end

say(string.format("rows_mods_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
