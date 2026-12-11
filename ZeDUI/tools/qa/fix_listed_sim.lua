-- ZeDUI/tools/qa/fix_listed_sim.lua  (Dec 11 2026, 1.2): repairs a mod leaves off the game's repair menu
-- Vehicle Repair Overhaul (2757712197) hides the game's repairs it replaces with its own, by wrapping
-- ISInventoryPaneContextMenu.buildFixingMenu and returning before any row is added. ZeD's Vehicle tab and item card
-- listed every repair FixingManager.getFixes gives, so a hidden one could still be done there. This sim cuts
-- ZeD.fixListed and ZeD.anyFixListed out of the real Atoms.lua and runs them against stand-in menus:
--   GAME   the game's own buildFixingMenu (its file): every repair listed, the menu's function never run
--   HIDDEN a mod's wrap that drops one repair by name: that one is not listed, the other is
--   CLEAN  the stub on addFixerSubOption is the game's again, the tooltip taken goes back to the pool
--   ERROR  a wrap that throws keeps the repair
--   USED   the Vehicle tab's verbs and repair rows and the item card's repair ask it (in their source)
-- Run from the repo root:  lua51 ZeDUI/tools/qa/fix_listed_sim.lua
-- It prints FAIL lines and a last line "fix_listed_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]fix_listed_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function done()
    print("fix_listed_sim: " .. checks .. " checks, " .. failed .. " failed")
    os.exit(failed == 0 and 0 or 1)
end
local function read(p)
    local f = io.open(ROOT .. p, "rb")
    if not f then return "" end
    local s = f:read("*a"); f:close(); return s
end

local src = read("42/media/lua/client/ZeD/Atoms.lua")
local a = src:find("-- Has a mod wrapped the game's repair menu", 1, true)
local b = a and src:find("function ZeD.anyFixListed", a, true)
local c = b and src:find("\nend", b, true)
check("ZeD.fixListed and ZeD.anyFixListed are in Atoms.lua", a and b and c)
if not (a and b and c) then done() end

-- the game's pieces
local files = {}
function getFilenameOfClosure(fn) return files[fn] end
local clock = 0
function getTimestampMs() return clock end
ISInventoryPaneContextMenu = { tooltipPool = {}, tooltipsUsed = {} }
local M = ISInventoryPaneContextMenu
function M.addToolTip()
    local t = table.remove(M.tooltipPool) or { tip = true }
    M.tooltipsUsed[#M.tooltipsUsed + 1] = t
    return t
end
local rowsAdded = 0
function M.addFixerSubOption() rowsAdded = rowsAdded + 1; return {} end
local gameSub = M.addFixerSubOption
local menuRuns = 0
-- the game's: a tooltip, then a row per fixer
local function gameBuild(broken, player, fixing, fixingNum, fixOption, subMenuFix, part)
    menuRuns = menuRuns + 1
    M.addToolTip()
    for i = 1, fixing.fixers do
        local o = M.addFixerSubOption(broken, player, fixing, fixingNum, i, subMenuFix, part)
        o.notAvailable = true
    end
end
files[gameBuild] = "media/lua/client/ISUI/ISInventoryPaneContextMenu.lua"
M.buildFixingMenu = gameBuild

ZeD = {}
local fn, err = loadstring(src:sub(a, c + 4), "fixListed")
check("the cut compiles", fn, err)
if not fn then done() end
fn()

local function fixing(name, n) return { fixers = n or 2, getName = function() return name end } end
local item = { getFullType = function() return "Base.EngineDoor1" end }
local hood, door = fixing("Fix Hood Welding"), fixing("Fix Door")
local list = { size = function() return 2 end, get = function(_, i) return i == 0 and hood or door end }

-- GAME
check("GAME: the game's menu lists every repair", ZeD.fixListed(item, hood, 0, 0, nil) and ZeD.fixListed(item, door, 1, 0, nil))
check("GAME: and is not run to know it", menuRuns == 0, menuRuns)

-- HIDDEN
local function modWrap(broken, player, fx, ...)
    if fx:getName() == "Fix Hood Welding" then return end
    return gameBuild(broken, player, fx, ...)
end
files[modWrap] = "C:/steamcmd/steamapps/workshop/content/108600/2757712197/mods/VRO/42/media/lua/client/VRO_HideVanillaFixings.lua"
M.buildFixingMenu = modWrap
clock = clock + 5000
check("HIDDEN: the repair the mod drops is not listed", ZeD.fixListed(item, hood, 0, 0, nil) == false)
check("HIDDEN: the other is", ZeD.fixListed(item, door, 1, 0, nil) == true)
check("HIDDEN: some repair of the list is listed", ZeD.anyFixListed(item, list, 0, nil) == true)
local onlyHood = { size = function() return 1 end, get = function() return hood end }
check("HIDDEN: none when the mod drops them all", ZeD.anyFixListed(item, onlyHood, 0, nil) == false)
check("HIDDEN: none for no list", ZeD.anyFixListed(item, nil, 0, nil) == false)

-- CLEAN
check("CLEAN: no row reached the game's own addFixerSubOption", rowsAdded == 0, rowsAdded)
check("CLEAN: addFixerSubOption is the game's again", M.addFixerSubOption == gameSub)
check("CLEAN: the tooltips went back to the pool", #M.tooltipsUsed == 0 and #M.tooltipPool == 1, #M.tooltipsUsed .. "/" .. #M.tooltipPool)
local runs = menuRuns
ZeD.fixListed(item, door, 1, 0, nil)
check("CLEAN: an answer is kept (the cards ask from their render)", menuRuns == runs)
clock = clock + 2500
ZeD.fixListed(item, door, 1, 0, nil)
check("CLEAN: and asked again after two seconds", menuRuns == runs + 1)

-- ERROR
local function badWrap() error("boom") end
files[badWrap] = "C:/mods/Broken/media/lua/client/x.lua"
M.buildFixingMenu = badWrap
check("ERROR: a wrap that throws keeps the repair", ZeD.fixListed(item, hood, 0, 0, nil) == true)
check("ERROR: addFixerSubOption is the game's again", M.addFixerSubOption == gameSub)

-- USED
local mt, card = read("42/media/lua/client/ZeD/MechanicsTab.lua"), read("42/media/lua/client/ZeD/ItemCard.lua")
check("USED: the Vehicle tab's Repair verb", mt:find("isRepairMechanic() and ZeD.anyFixListed(", 1, true) ~= nil)
check("USED: the Vehicle tab's repair rows", mt:find("if ZeD.fixListed(item, fixing, fi, chr:getPlayerNum(), part) then", 1, true) ~= nil)
check("USED: the item card's repair", select(2, card:gsub("ZeD%.fixListed%(", "")) >= 2 and card:find("ZeD.anyFixListed(", 1, true) ~= nil)

done()
