-- ZeDUI/tools/qa/wmns_sim.lua  (Dec 2 2026): WorldMap Name Symbols with ZeD's map, with no game running.
-- ModSupport/WorldMapNameSymbols.lua runs against stubs: the game's map (Show makes ISWorldMap_instance, close keeps
-- it, as in a game), ZeD's hook in small (Overrides/WorldMap.lua: the game's Show while a vanillaWhen entry says yes,
-- else ZeD's map unfolds) and the mod's calls as the mod writes them (GameStart opens and closes the game's map when
-- there is none; Save_Symbols and WriteSymbols2 read it with no check; the menu rows take the table's functions).
--   the start-up writes its names with no error and ZeD's map stays folded; the game's map is made once;
--   Save before any start-up; the eraser through RequestData; the menu rows; the mod loading after ZeD's file;
--   wrapping twice; a later M press is ZeD's map; a server with no map; without the mod nothing loads.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/wmns_sim.lua
-- It prints FAIL lines and a last line "wmns_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]wmns_sim%.lua$", "")
local FILE = ROOT .. "42/media/lua/client/ZeD/ModSupport/WorldMapNameSymbols.lua"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end

local MODS
function getActivatedMods() return { size = function() return #MODS end, get = function(_, i) return MODS[i + 1] end } end

-- events: OnGameStart handlers kept so the sim can fire them
local starts
local function resetEvents()
    starts = {}
    Events = { OnGameStart = { Add = function(f) table.insert(starts, f) end } }
end
local function gameStart() for _, f in ipairs(starts) do f() end end

-- the game's map and ZeD's hook in small
local made, closes, zedOpens, allowed, store
local function resetMap()
    ISWorldMap_instance = nil
    made, closes, zedOpens, allowed, store = 0, 0, 0, true, {}
    ZeD = { WorldMapHook = { vanillaWhen = {} } }
    ISWorldMap = {}
    local function gameShow(playerNum)
        if not allowed then return end
        if not ISWorldMap_instance then
            made = made + 1
            ISWorldMap_instance = {
                visible = true,
                javaObject = { getAPIv3 = function() return { getSymbolsAPIv2 = function() return store end } end },
                close = function(self) closes = closes + 1; self.visible = false end,   -- (in a game the object stays)
            }
        else
            ISWorldMap_instance.visible = true
        end
    end
    ISWorldMap.ShowWorldMap = function(playerNum)
        for _, e in ipairs(ZeD.WorldMapHook.vanillaWhen) do
            local ok, yes = pcall(e.fn, playerNum)
            if ok and yes then return gameShow(playerNum) end
        end
        if not allowed then return end   -- (ZeD's hook: no world map on this server, nothing opens)
        zedOpens = zedOpens + 1   -- ZeD's map unfolds
    end
end

-- the mod's calls, as "WorldMap Name Symbols.lua" writes them (the parts that touch the map)
local function defineMod()
    WorldMapNameSymbols = {}
    local W = WorldMapNameSymbols
    W.RequestData = function(func) func({ Data = {} }) end   -- (solo: the save's ModData at once)
    W.GameStart = function()
        if not ISWorldMap_instance then
            ISWorldMap.ShowWorldMap(0)
            ISWorldMap_instance:close()
        end
        W.RequestData(function(d) W.Remove_Mod_Symbols2(d); W.RequestData(function(d2) W.GameStart2(d2) end) end)
    end
    W.GameStart2 = function()
        local sym = ISWorldMap_instance.javaObject:getAPIv3():getSymbolsAPIv2()
        for i = 1, 3 do table.insert(sym, "name" .. i) end
    end
    W.Remove_All_Symbols = function()
        if not ISWorldMap_instance then
            ISWorldMap.ShowWorldMap(0)
            ISWorldMap_instance:close()
        end
        local sym = ISWorldMap_instance.javaObject:getAPIv3():getSymbolsAPIv2()
        for k in pairs(sym) do sym[k] = nil end
    end
    W.Remove_Mod_Symbols = function() W.RequestData(W.Remove_Mod_Symbols2) end
    W.Remove_Mod_Symbols2 = function()
        if not ISWorldMap_instance then
            ISWorldMap.ShowWorldMap(0)
            ISWorldMap_instance:close()
        end
        local sym = ISWorldMap_instance.javaObject:getAPIv3():getSymbolsAPIv2()
        for i = #sym, 1, -1 do if string.find(sym[i], "^name") then table.remove(sym, i) end end
    end
    W.Save_Symbols = function()
        local sym = ISWorldMap_instance.javaObject:getAPIv3():getSymbolsAPIv2()
        W.saved = #sym
    end
    W.WriteSymbols2 = function()
        local sym = ISWorldMap_instance.javaObject:getAPIv3():getSymbolsAPIv2()
        table.insert(sym, "near")
    end
    -- the pen's menu: the rows take the table's functions when the menu is built
    W.menu = function() return { add = W.GameStart, save = W.Save_Symbols, erase = W.Remove_Mod_Symbols } end
end

local function load()
    local chunk = assert(loadfile(FILE))
    chunk()
end

-- 1. the start-up, mod loaded before ZeD's file
MODS = { "\\WorldMapNameSymbols", "ZeD_UI" }
resetEvents(); resetMap(); defineMod(); load()
local S = ZeD.ModSupport and ZeD.ModSupport.WorldMapNameSymbols
check("the support loads with the mod on", S ~= nil)
check("Paper keeps the mod's name layer", ZeD.MapsTab and ZeD.MapsTab.paperKeep["text-water-nofade"] == true)
check("one vanillaWhen entry", #ZeD.WorldMapHook.vanillaWhen == 1 and ZeD.WorldMapHook.vanillaWhen[1].id == "WorldMapNameSymbols")
gameStart()
local ok, err = pcall(WorldMapNameSymbols.GameStart)
check("the start-up runs with no error", ok, err)
check("its names are written", #store == 3, #store)
check("ZeD's map stays folded", zedOpens == 0, zedOpens)
check("the game's map is made once and put away", made == 1 and closes == 1 and ISWorldMap_instance and not ISWorldMap_instance.visible,
    made .. " made, " .. closes .. " closed")
check("not asking afterwards", S.asking == false and not S.wantsGameMap())

-- 2. a second start-up (the pen's Add row) makes nothing new
ok, err = pcall(WorldMapNameSymbols.GameStart)
check("Add again: no error, the names written once more after the eraser", ok and #store == 3, err or #store)
check("Add again: no second game map, no extra close", made == 1 and closes == 1, made .. "/" .. closes)

-- 3. the menu rows (built after game start) take the wrapped calls
local m = WorldMapNameSymbols.menu()
ok = pcall(m.save); check("Save row: no error, it counts the names", ok and WorldMapNameSymbols.saved == 3)
ok = pcall(m.erase); check("Remove row: no error, the mod's names go", ok and #store == 0, #store)
ok = pcall(WorldMapNameSymbols.Remove_All_Symbols); check("Remove all: no error", ok)
check("menu rows never unfold ZeD's map", zedOpens == 0)

-- 4. a later M press is ZeD's map
ISWorldMap.ShowWorldMap(0)
check("a later ShowWorldMap unfolds ZeD's map", zedOpens == 1)

-- 5. Save, and WriteSymbols2, before any start-up: the mod reads the map with no check of its own
resetEvents(); resetMap(); defineMod(); load(); gameStart()
ok, err = pcall(WorldMapNameSymbols.Save_Symbols)
check("Save before the start-up: no error", ok, err)
check("Save before the start-up: the game's map made and put away", made == 1 and closes == 1 and zedOpens == 0)
resetEvents(); resetMap(); defineMod(); load(); gameStart()
ok, err = pcall(WorldMapNameSymbols.WriteSymbols2)
check("WriteSymbols2 before the start-up: no error, a name written", ok and #store == 1, err)

-- 6. the mod's file loading after ZeD's: wrapped at game start
resetEvents(); resetMap(); WorldMapNameSymbols = nil; load(); defineMod()
check("before game start the mod's calls are its own", ZeD.ModSupport.WorldMapNameSymbols.wrappers.GameStart == nil)
gameStart()
ok, err = pcall(WorldMapNameSymbols.GameStart)
check("mod after ZeD: the start-up runs with no error", ok and #store == 3 and zedOpens == 0, err)

-- 7. wrapping twice wraps once
S = ZeD.ModSupport.WorldMapNameSymbols
local w1 = WorldMapNameSymbols.GameStart
S.wrap(); S.wrap()
check("wrap again: the same wrapper", WorldMapNameSymbols.GameStart == w1)
local before = closes
ok = pcall(WorldMapNameSymbols.GameStart)
check("wrap again: one call still closes nothing new", ok and closes == before)

-- 8. a server with no world map: the game's Show makes nothing; the mod fails as it does without ZeD, ZeD's map stays
resetEvents(); resetMap(); allowed = false; defineMod(); load(); gameStart()
ok = pcall(WorldMapNameSymbols.GameStart)
check("no map allowed: the mod's own error, as without ZeD", not ok)
check("no map allowed: ZeD's map stays folded, not asking after", zedOpens == 0 and S ~= nil and ZeD.ModSupport.WorldMapNameSymbols.asking == false)

-- 9. without the mod nothing loads
MODS = { "ZeD_UI" }
resetEvents(); resetMap(); defineMod(); local orig = WorldMapNameSymbols.GameStart; load(); gameStart()
check("mod off: nothing loads", ZeD.ModSupport == nil and ZeD.MapsTab == nil and #ZeD.WorldMapHook.vanillaWhen == 0 and WorldMapNameSymbols.GameStart == orig)

print("wmns_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
