-- ZeDUI/tools/qa/v12_three_mods_sim.lua  (Dec 12 2026, Build; 1.2: three mods' gaps under ZeD)
--   READ     ModSupport/M13ReadingTweaks.lua: a Rest row picked while reading goes through the game's menu click
--            (which the mod wraps) as a one-row menu; not reading, another row, or a disabled one runs as always;
--            a click that fails before anything ran falls back to ZeD's run, never twice
--   DECO     ContextMenuRegistry: ZeD.ContextMenu.addDecorator keeps one per id, and makeActionDef runs them all
--   CAR      ModSupport/twistdwimc.lua: the mod's map flush runs with a stand-in game map whose symbols are ZeD's
--            store, taken away after (also when the flush fails); a real game map is left alone
--   INSPECT  ModSupport/ItemInspectionUI.lua: O opens the mod's window on ZeD's pointed row, else the open card,
--            else the mod's own handler runs; the mod's handler is swapped off the key event
-- Run from the repo root:  lua51 ZeDUI/tools/qa/v12_three_mods_sim.lua
-- It prints FAIL lines and a last line "v12_three_mods_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]v12_three_mods_sim%.lua$", "")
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

local function modList(ids)
    return function() return { size = function() return #ids end, get = function(_, i) return ids[i + 1] end } end
end
require = function() end
local realPrint = print
local function quiet(f) local n = 0; print = function() n = n + 1 end; local ok, e = pcall(f); print = realPrint; return n, ok, e end

-- ---------------------------------------------------------------------------
realPrint("-- DECO: more than one mod touches the rows")
local REG = readFile(Z .. "ContextMenuRegistry.lua") or ""
ZeD = { ContextMenu = {} }
local dsrc = cut(REG, "ZeD.ContextMenu.decorators = ZeD.ContextMenu.decorators or {}", "\nend\n") or ""
local dfn = loadstring(dsrc, "deco")
check("DECO: found and loads", dfn ~= nil)
if dfn then
    dfn()
    ZeD.ContextMenu.addDecorator("a", function() return 1 end)
    ZeD.ContextMenu.addDecorator("b", function() return 2 end)
    ZeD.ContextMenu.addDecorator("a", function() return 3 end)
    check("DECO: one per id, replaced again", #ZeD.ContextMenu.decorators == 2 and ZeD.ContextMenu.decorators[1].fn() == 3)
end
check("DECO: every row runs them", has(REG, "for _, d in ipairs((ZeD.ContextMenu and ZeD.ContextMenu.decorators) or {}) do pcall(d.fn, def, option, vanillaMenu) end"))
check("DECO: Responsive UI's one still runs", has(REG, "if deco then pcall(deco, def, option, vanillaMenu) end"))

-- ---------------------------------------------------------------------------
realPrint("-- READ: Rest while reading")
local M13 = readFile(Z .. "ModSupport/M13ReadingTweaks.lua") or ""
local decos = {}
local function loadM13(ids)
    decos = {}
    ZeD = { ContextMenu = { addDecorator = function(id, fn) decos[id] = fn end } }
    getActivatedMods = modList(ids)
    local f, e = loadstring(M13, "m13")
    check("READ: loads", f ~= nil, e)
    if f then f() end
end
loadM13({ "Other" })
check("READ: off, nothing added", next(decos) == nil)
loadM13({ "M13ReadingTweaks" })
local deco = decos.M13ReadingTweaks
check("READ: on, the touch added", type(deco) == "function")
if deco then
    getText = function(k) return k == "ContextMenu_Rest" and "Rest" or k end
    local PLAYER = {}
    getSpecificPlayer = function(pn) return pn == 0 and PLAYER or nil end
    local reading = true
    ISTimedActionQueue = { getTimedActionQueue = function() return { queue = reading and { { Type = "ISReadABook", item = {} } } or {} } end }
    local clicks, clickErr, clickRuns = {}, nil, false
    ISContextMenu = { onMouseUp = function(self, x, y)
        clicks[#clicks + 1] = self
        if clickRuns then local o = self.options[self.mouseOver]; o.onSelect(o.target) end
        if clickErr then error(clickErr) end
    end }
    local selected = 0
    local option = { name = "Rest", onSelect = function() selected = selected + 1 end, target = "bed" }
    local fired = 0
    local def = { onFire = function() fired = fired + 1 end }
    deco(def, option, { player = 0 })
    def.onFire()
    local m = clicks[1]
    check("READ: reading, the mod's click gets it", #clicks == 1 and fired == 0)
    check("READ: as a one-row menu, the pointer on it, no scroll", m and m.mouseOver == 1 and m.options[1].name == "Rest"
        and m.player == 0 and m:getScrollHeight() <= m:getScrollAreaHeight() and m:getIsVisible() == true)
    check("READ: the row handed over runs the real row", (function() m.options[1].onSelect(); return selected == 1 end)())
    reading = false
    def.onFire()
    check("READ: not reading, ZeD's run", fired == 1 and #clicks == 1)
    reading = true
    option.isDisabled = true
    def.onFire()
    check("READ: a disabled Rest is not handed over", fired == 2 and #clicks == 1)
    option.isDisabled = nil
    clickErr = "boom"
    local n = quiet(function() def.onFire() end)
    check("READ: a click that fails before anything ran: ZeD's run, and it says so", fired == 3 and n == 1)
    clickRuns = true
    quiet(function() def.onFire() end)
    check("READ: a click that fails after the row ran: no second Rest", fired == 3 and selected == 2, selected)
    clickErr, clickRuns = nil, false
    local other = { name = "Sit", onSelect = function() end }
    local def2 = { onFire = function() fired = fired + 1 end }
    local f2 = def2.onFire
    deco(def2, other, { player = 0 })
    check("READ: another row untouched", def2.onFire == f2)
end

-- ---------------------------------------------------------------------------
realPrint("-- CAR: the mark's map")
local CAR = readFile(Z .. "ModSupport/twistdwimc.lua") or ""
check("CAR: no rawset or rawget (42.23 RC3 refused rawset to mods)", not has(CAR, "rawset(") and not has(CAR, "rawget("))
local STORE = { n = "store" }
local seenApi, flushes, flushErr = nil, 0, nil
DWIMC = { flushPendingMapOps = function(p)
    flushes = flushes + 1
    local wm = ISWorldMap_instance
    seenApi = wm and wm.mapAPI and wm.mapAPI:getSymbolsAPIv2() or false
    if flushErr then error(flushErr) end
end }
ZeD = { MapNotes = { api = function() return STORE end } }
ISWorldMap_instance = nil
getActivatedMods = modList({ "twistdwimc" })
Events = nil
local cf, ce = loadstring(CAR, "car")
check("CAR: loads", cf ~= nil, ce)
if cf then
    cf()
    DWIMC.flushPendingMapOps("p")
    check("CAR: the flush sees ZeD's store", flushes == 1 and seenApi == STORE)
    check("CAR: the stand-in is gone after", ISWorldMap_instance == nil)
    flushErr = "boom"
    quiet(function() DWIMC.flushPendingMapOps("p") end)
    check("CAR: gone after a failed flush too", flushes == 2 and ISWorldMap_instance == nil)
    flushErr = nil
    local REAL = { mapAPI = { getSymbolsAPIv2 = function() return "game" end } }
    ISWorldMap_instance = REAL
    DWIMC.flushPendingMapOps("p")
    check("CAR: the game's own map left alone", seenApi == "game" and ISWorldMap_instance == REAL)
    ISWorldMap_instance = nil
    ZeD.ModSupport.twistdwimc._wrap()
    DWIMC.flushPendingMapOps("p")
    check("CAR: wrapped once only", flushes == 4)
end

-- ---------------------------------------------------------------------------
realPrint("-- INSPECT: the O key")
local INS = readFile(Z .. "ModSupport/ItemInspectionUI.lua") or ""
local handlers = {}
Events = { OnKeyPressed = {
    Add = function(f) handlers[#handlers + 1] = f end,
    Remove = function(f) for i = #handlers, 1, -1 do if handlers[i] == f then table.remove(handlers, i) end end end,
} }
local origKeys = {}
local function origHandler(key) origKeys[#origKeys + 1] = key end
InspectUI_Context = { onKeyPressed = origHandler }
Events.OnKeyPressed.Add(origHandler)
local opened = {}
InspectUI_VanillaPlus = { open = function(it) opened[#opened + 1] = it end }
Keyboard = { KEY_O = 24, KEY_P = 25 }
local safeOn = false
ZeD = { Safe = { on = function() return safeOn end }, InvTip = { _frame = 10, _want = nil } }
local CARD = { n = "card" }
local cardWin = { _drawerItem = nil }
ZeD_CharacterWindow = { getWindow = function() return cardWin end }
getActivatedMods = modList({ "\\ItemInspectionUI" })
local inf, ine = loadstring(INS, "inspect")
check("INSPECT: loads", inf ~= nil, ine)
if inf then
    inf()
    local S = ZeD.ModSupport.ItemInspectionUI
    check("INSPECT: the mod's handler off the key, ZeD's on", #handlers == 1 and handlers[1] == S.onKey and S.orig == origHandler)
    local ROW = { n = "row" }
    ZeD.InvTip._want = { item = ROW, frame = 10 }
    S.onKey(24)
    check("INSPECT: O on the pointed row", opened[1] == ROW and #origKeys == 0)
    ZeD.InvTip._frame = 14
    cardWin._drawerItem = CARD
    S.onKey(24)
    check("INSPECT: a row pointed at long ago is not used; the open card is", opened[2] == CARD)
    cardWin._drawerItem = nil
    S.onKey(24)
    check("INSPECT: nothing of ZeD's, the mod's own handler", #opened == 2 and origKeys[1] == 24)
    S.onKey(25)
    check("INSPECT: another key, the mod's handler", origKeys[2] == 25 and #opened == 2)
    safeOn = true
    ZeD.InvTip._want = { item = ROW, frame = 14 }
    S.onKey(24)
    check("INSPECT: ZeD's windows off, the mod's handler", #opened == 2 and origKeys[3] == 24)
    S._swap()
    check("INSPECT: swapped once only", #handlers == 1)
end

realPrint("v12_three_mods_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
