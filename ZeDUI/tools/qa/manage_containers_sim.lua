-- ZeDUI/tools/qa/manage_containers_sim.lua  (Dec 12 2026, Build; 1.2, Manage Containers, Workshop 2650547917)
-- Manage Containers under ZeD:
--   HOOK     ContainerControls' Transfer all hook (cut from the real file): a mod's rule runs first and, when it says
--            it did the move, ZeD's own move does not; a rule that fails or declines leaves ZeD's move
--   XFER     the Character window's Transfer all asks the hooks before its own move
--   MOD      ModSupport/manageContainers.lua: Shift (pad right trigger) on Transfer all hands the container on show to
--            the mod's TransferItemsByMode "current"; with Alt (left trigger) "all"; no key, or no assigned container
--            nearby, leaves ZeD's move; the file does nothing with the mod off
--   PICK     ZeD_WorldWindow.syncLootPage puts the game's loot page's pick (backpackChoice) on the World window's
--            container and restoreLootPage gives it back (the mod's Configure container reads it on a pad)
--   MENU     the world menu syncs the page on a controller before the game builds it
-- Run from the repo root:  lua51 ZeDUI/tools/qa/manage_containers_sim.lua
-- It prints FAIL lines and a last line "manage_containers_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]manage_containers_sim%.lua$", "")
local Z = ROOT .. "42/media/lua/client/ZeD/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function readFile(p)
    local f = io.open(p, "rb")
    if not f then return nil end
    local s = f:read("*a")
    f:close()
    return (s:gsub("\r\n", "\n"))
end
local function cut(src, from, to)
    local a = src and string.find(src, from, 1, true)
    if not a then return nil end
    local b = string.find(src, to, a, true)
    if not b then return nil end
    return string.sub(src, a, b + #to - 1) .. "\n"
end
local function has(src, s) return src ~= nil and string.find(src, s, 1, true) ~= nil end

local CC = readFile(Z .. "ContainerControls.lua") or ""
local WW = readFile(Z .. "ZeD_WorldWindow.lua") or ""
local CM = readFile(Z .. "Overrides/ContextMenu.lua") or ""
local MS = readFile(Z .. "ModSupport/manageContainers.lua") or ""
check("SOURCE: files read", #CC > 0 and #WW > 0 and #CM > 0 and #MS > 0)

-- ---------------------------------------------------------------------------
print("-- HOOK: a mod's Transfer all rule")
ZeD = { ContainerControls = {} }
local CT = ZeD.ContainerControls
local hookSrc = "local CT = ZeD.ContainerControls\n" .. "CT.transferAllHooks = CT.transferAllHooks or {}\n"
    .. (cut(CC, "function CT.addTransferAllHook(id, fn)", "\nend\n") or "")
    .. (cut(CC, "function CT.runTransferAllHooks(content)", "\nend\n") or "")
check("HOOK: both functions found", has(hookSrc, "addTransferAllHook") and has(hookSrc, "runTransferAllHooks"))
local fn, e = loadstring(hookSrc, "hook")
check("HOOK: loads", fn ~= nil, e)
if fn then
    fn()
    local PLAYER = { n = "p" }
    local content = { _playerObj = PLAYER, _inventory = { n = "bag" } }
    check("HOOK: no rules, ZeD moves", CT.runTransferAllHooks(content) == false)
    local seen
    CT.addTransferAllHook("a", function(c, p, inv) seen = { c, p, inv }; return false end)
    check("HOOK: a rule that declines leaves ZeD's move", CT.runTransferAllHooks(content) == false)
    check("HOOK: the rule is handed the row, the player and the container", seen and seen[1] == content and seen[2] == PLAYER
        and seen[3] == content._inventory)
    local prints = 0
    local realPrint = print
    print = function() prints = prints + 1 end
    CT.addTransferAllHook("b", function() error("boom") end)
    local r = CT.runTransferAllHooks(content)
    print = realPrint
    check("HOOK: a rule that fails leaves ZeD's move, and says so", r == false and prints == 1, prints)
    CT.addTransferAllHook("b", function() return true end)
    check("HOOK: registered again, replaced", #CT.transferAllHooks == 2)
    check("HOOK: a rule that did the move stops ZeD's", CT.runTransferAllHooks(content) == true)
    check("HOOK: no player, nothing asked", CT.runTransferAllHooks({}) == false)
end

-- ---------------------------------------------------------------------------
print("-- XFER: Transfer all asks first")
local run = cut(CC, "            run = function(ct)\n                if CT.runTransferAllHooks(ct) then return end", "            end }") or ""
check("XFER: the hooks run before ZeD's move", has(run, "CT.moveItems(playerObj, transferAllItems(playerObj, ct._inventory, d), d)"))

-- ---------------------------------------------------------------------------
print("-- MOD: Shift on Transfer all")
local function loadSupport(modIds)
    ZeD = { ContainerControls = {} }
    local hooks = {}
    ZeD.ContainerControls.addTransferAllHook = function(id, f) hooks[id] = f end
    getActivatedMods = function()
        return { size = function() return #modIds end, get = function(_, i) return modIds[i + 1] end }
    end
    require = function() end
    local f, err = loadstring(MS, "manageContainers")
    check("MOD: loads", f ~= nil, err)
    if f then f() end
    return hooks
end
check("MOD: off, nothing registered", next(loadSupport({ "SomethingElse" })) == nil)
local hooks = loadSupport({ "\\manageContainers" })
local hook = hooks.manageContainers
check("MOD: on, the rule registered", type(hook) == "function")
if hook then
    local shift, alt, near = false, false, true
    isShiftKeyDown = function() return shift end
    isAltKeyDown = function() return alt end
    isJoypadRTPressed = function() return false end
    isJoypadLTPressed = function() return false end
    JoypadState = { players = {} }
    local calls = {}
    ISInventoryPaneContextMenu = {
        ValidNearbyContainers = function() return near end,
        TransferItemsByMode = function(pn, mode, items) calls[#calls + 1] = { pn = pn, mode = mode, items = items } end,
    }
    local A, B = { n = "can" }, { n = "rag" }
    local INV = { getItems = function() local l = { A, B }; return { size = function() return #l end, get = function(_, i) return l[i + 1] end } end }
    local PLAYER = { getPlayerNum = function() return 1 end }
    check("MOD: no Shift, ZeD's move", hook({}, PLAYER, INV) == false and #calls == 0)
    shift = true
    check("MOD: Shift, the mod's move", hook({}, PLAYER, INV) == true and #calls == 1)
    local c = calls[1]
    check("MOD: the container on show, item by item", c and c.pn == 1 and c.mode == "current" and c.items and #c.items == 2
        and c.items[1] == A and c.items[2] == B)
    alt = true
    hook({}, PLAYER, INV)
    check("MOD: Shift and Alt, every bag", calls[2] and calls[2].mode == "all" and calls[2].items == nil)
    alt, near = false, false
    check("MOD: none assigned nearby, ZeD's move", hook({}, PLAYER, INV) == false and #calls == 2)
    near, shift = true, false
    JoypadState.players[2] = { isActive = true, id = 7 }
    local padId
    isJoypadRTPressed = function(id) padId = id; return true end
    check("MOD: the pad's right trigger, the mod's move", hook({}, PLAYER, INV) == true and padId == 7 and calls[3].mode == "current")
    JoypadState.players[2].isActive = false
    check("MOD: a pad not in use is not read", hook({}, PLAYER, INV) == false)
    ISInventoryPaneContextMenu = {}
    shift = true
    check("MOD: the mod's functions missing, ZeD's move", hook({}, PLAYER, INV) == false)
end

-- ---------------------------------------------------------------------------
print("-- PICK: the loot page's pick follows the World window")
local FLOOR, CRATE, BODY = { n = "floor" }, { n = "crate" }, { n = "body" }
local page = { inventory = FLOOR, title = "Floor", backpackChoice = 1,
               backpacks = { { inventory = FLOOR }, { inventory = BODY }, { inventory = CRATE } },
               inventoryPane = { inventory = FLOOR, lastinventory = FLOOR } }
ZeD = { Safe = { on = function() return false end }, windowsFor = function() return true end }
ISInventoryPage = { GetFloorContainer = function() return FLOOR end }
getPlayerLoot = function() return page end
local wins = {}
local src = (cut(WW, "function ZeD_WorldWindow.syncLootPage(pn)", "\nend\n") or "")
    .. (cut(WW, "function ZeD_WorldWindow.restoreLootPage(pn, old)", "\nend\n") or "")
ZeD_WorldWindow = {}
local sfn, se = loadstring("local _worldWins = ...\n" .. src, "sync")
check("PICK: loads", sfn ~= nil, se)
if sfn then
    sfn(wins)
    local W = ZeD_WorldWindow
    wins[0] = { _containers = { { inventory = CRATE, name = "Crate" } }, _activeContainer = 1 }
    local old = W.syncLootPage(0)
    check("PICK: on the crate's button", page.backpackChoice == 3 and page.inventory == CRATE, page.backpackChoice)
    check("PICK: the old pick kept", old and old.choice == 1)
    check("PICK: nothing to do when it already shows it", W.syncLootPage(0) == nil)
    page.backpackChoice = 2   -- (the game's own refresh moved it)
    local o2 = W.syncLootPage(0)
    check("PICK: a pick moved away is put back", o2 ~= nil and page.backpackChoice == 3)
    wins[0] = nil
    local o3 = W.syncLootPage(0)
    check("PICK: window shut, the floor's button", page.backpackChoice == 1 and o3 and o3.open == false)
    W.restoreLootPage(0, o3)
    check("PICK: restore gives it back", page.backpackChoice == 3 and page.inventory == CRATE)
    wins[0] = { _containers = { { inventory = { n = "unlisted" }, name = "Box" } }, _activeContainer = 1 }
    W.syncLootPage(0)
    check("PICK: a container with no button leaves the pick", page.backpackChoice == 3)
end

-- ---------------------------------------------------------------------------
print("-- MENU: the world menu syncs on a controller")
local wm = cut(CM, "function ISWorldObjectContextMenu.createMenu(player, worldobjects, x, y, test)", "\nend\n") or ""
local sA, mA = string.find(wm, "syncLootPage", 1, true), string.find(wm, "local menu = origWorldCreateMenu", 1, true)
check("MENU: synced before the game builds", sA ~= nil and mA ~= nil and sA < mA)
check("MENU: only on a controller", has(wm, "_isGamepadActive(player) and W and W.syncLootPage"))
check("MENU: restored with the window shut", has(wm, "if lootOld and not lootOld.open then W.restoreLootPage(player, lootOld) end"))

print("manage_containers_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
