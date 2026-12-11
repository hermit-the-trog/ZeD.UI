-- ZeDUI/tools/qa/buildable_roofs_sim.lua  (Dec 10 2026): Buildable Roofs & Garage Doors on the right-click menu
-- (ModSupport/Buildable_Roofs_Garage_Doors.lua), on a stand-in for the mod's own launchers.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/buildable_roofs_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]buildable_roofs_sim%.lua$", "")
local FILE = ROOT .. "42/media/lua/client/ZeD/ModSupport/Buildable_Roofs_Garage_Doors.lua"
local checks, failed = 0, 0
local function check(name, ok) checks = checks + 1; if not ok then failed = failed + 1; print("FAIL " .. name) end end

local mods, fill = {}, nil
getActivatedMods = function() return { size = function() return #mods end, get = function(_, i) return mods[i + 1] end } end
Events = { OnFillWorldObjectContextMenu = { Add = function(f) fill = f end } }
getText = function(k, a) return k .. (a or "") end
getItemNameFromFullType = function(t) return t end
getModInfoByID = function(id) return { getName = function() return "Roofs & Doors" end } end
local car = nil
local player = { getVehicle = function() return car end, getPlayerNum = function() return 1 end }
getSpecificPlayer = function() return player end
local function menu()
    local m = { rows = {} }
    function m:addOption(name, target, fn, p) local o = { name = name, target = target, onSelect = fn, p = p }; self.rows[#self.rows + 1] = o; return o end
    function m:addSubMenu(o, s) o.sub = s end
    return m
end
ISContextMenu = { getNew = function() return menu() end }
ISWorldObjectContextMenu = { addToolTip = function() return { setName = function(s, n) s.name = n end } end }

dofile(FILE)
check("without the mod nothing is added", fill == nil)
mods = { "\\Buildable_Roofs_Garage_Doors" }
dofile(FILE)
check("with it the right-click menu is", fill ~= nil)
local m = menu()
fill(1, m, {}, false)
check("the mod's code not there yet: no row, no error", #m.rows == 0)

local ran, skill = {}, true
CFBE = { hasRequiredBuildSkill = function() return skill end, hasEnoughLightToBuild = function() return true end,
    LuaOnlyBuildMenu = {
        neatEntries = function(cat)
            if cat == "roofs" then return { { name = "High", kind = "automatic", arg1 = "high", skillGroup = "Wood", descriptionKey = "D", minimumMaterials = { { fullType = "Base.Plank", amount = 4 } } },
                { name = "Eaves", kind = "single", arg1 = "eave", arg2 = "Eaves", skillGroup = "Wood" } } end
            return { { name = "Door", kind = "door", arg1 = "CFBEGarageDoor", skillGroup = "Metal" } }
        end,
        canBuildEntryMinimum = function(_, e) return e.name ~= "Door" end,
        entrySkillText = function() return "Carpentry 5" end, availableMaterialCount = function() return 3 end,
        beginAutomaticRoof = function(pn, a) ran[#ran + 1] = "roof " .. pn .. " " .. a end,
        beginSingleTile = function(pn, a, b) ran[#ran + 1] = "tile " .. pn .. " " .. a .. " " .. b end,
        beginGarageDoor = function(pn, a) ran[#ran + 1] = "door " .. pn .. " " .. a end } }
m = menu(); fill(1, m, {}, true)
check("the game's test pass adds nothing", #m.rows == 0)
car = {}; fill(1, m, {}, false)
check("nor does a car", #m.rows == 0)
car = nil; fill(1, m, {}, false)
local top = m.rows[1]
check("one row, under the mod's name", #m.rows == 1 and top.name == "Roofs & Doors" and top.sub and #top.sub.rows == 3)
local r = top.sub.rows
check("what he is short of reads", r[1].toolTip.description == "D <LINE> Carpentry 5 <LINE> Base.Plank 3/4")
check("one he cannot build is grayed", r[3].notAvailable and not r[1].notAvailable)
for _, o in ipairs(r) do o.onSelect(o.target, o.p) end
check("each starts the mod's own building, for that player", table.concat(ran, ", ") == "roof 1 high, tile 1 eave Eaves, door 1 CFBEGarageDoor")
skill, ran = false, {}
r[1].onSelect(r[1].target, r[1].p)
check("not without the skill", #ran == 0)
CFBE.LuaOnlyBuildMenu.neatEntries = function() error("the mod's") end
local said, p = 0, print
print = function(s) said = said + 1 end
for _ = 1, 6 do fill(1, menu(), {}, false) end
print = p
check("its error is caught and said once", said == 1)
print(string.format("buildable_roofs_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
