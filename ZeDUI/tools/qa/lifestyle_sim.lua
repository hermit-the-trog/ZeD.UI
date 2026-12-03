-- ZeDUI/tools/qa/lifestyle_sim.lua  (Dec 3 2026, Build; punch list 283, Lifestyle: Hobbies)
-- QA's side by side (f49a4ec85) found the mod's actions reading WORKING on ZeD's action bar. With no game running,
-- AB.label (cut out of the real ZeD_ActionBar.lua) and the real ModSupport/LifestyleHobbies.lua run on stub actions
-- built the way the game derives timed actions. It checks:
--   every action the mod derives in its TimedActions folder that shows a bar has words, none WORKING; the ones named
--   by ZeD's words point at a key ZeD has in English; the easel's two jobs read apart; without the mod on, the file
--   does nothing.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/lifestyle_sim.lua [path to the mod's TimedActions folder]
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]lifestyle_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local MOD_TA = arg and arg[1]
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function read(p)
    local f = assert(io.open(p, "rb")); local s = f:read("*a"):gsub("\r\n", "\n"); f:close(); return s
end

getText = function(k) return k end
ZeD = { tr = function(k) return "TR:" .. k end, upper = function(s) return string.upper(s) end, trDefault = function() end }
ZeD.ActionBar = {}
local AB = ZeD.ActionBar

local src = read(ROOT .. "42/media/lua/client/ZeD/ZeD_ActionBar.lua")
local la = src:find("\nAB.LABELS = {", 1, true)
local lb = src:find("\n}\n", la, true)
local sa = src:find("\nlocal SMALL = ", 1, true)
local sb = src:find("\nfunction AB.label(action)", sa, true)
local nb = src:find("\nend\n", sb + 1, true)
check("the pieces are found", la and lb and sa and sb and nb)
if not (la and lb and sa and sb and nb) then print("lifestyle_sim: " .. checks .. " checks, " .. failed .. " failed"); os.exit(1) end
assert(loadstring("local AB = ...\n" .. src:sub(la + 1, lb + 2) .. src:sub(sa + 1, nb + 4)))(AB)

local Base = { Type = "ISBaseTimedAction" }
Base.__index = Base
function Base:derive(t) local o = {}; setmetatable(o, self); self.__index = self; o.Type = t; return o end
function Base.new(cls, extra)
    local o = {}; setmetatable(o, cls); cls.__index = cls
    for k, v in pairs(extra or {}) do o[k] = v end
    return o
end

-- the support file: first with the mod off (nothing registered), then on
local supp = ROOT .. "42/media/lua/client/ZeD/ModSupport/LifestyleHobbies.lua"
local MODS = {}
getActivatedMods = function()
    return { size = function() return #MODS end, get = function(_, i) return MODS[i + 1] end }
end
dofile(supp)
check("with the mod off the file registers nothing", next(AB.modLabelKeys or {}) == nil and not ZeD.ModSupport)
MODS = { "\\LifestyleHobbies" }
ZeD.ItemCard = { addSection = function(id, def) ZeD.ItemCard._sec = ZeD.ItemCard._sec or {}; ZeD.ItemCard._sec[id] = def end }
dofile(supp)
local LS = ZeD.ModSupport and ZeD.ModSupport.Lifestyle
check("with the mod on the file loads", LS ~= nil)

-- the keys ZeD's words point at are real (English UI.json)
local ui = read(ROOT .. "42/media/lua/shared/Translate/EN/UI.json")
for t, v in pairs(LS.SAME_AS) do
    check(t .. ": ZeD has words for " .. v, ui:find('"UI_ZeD_Act_' .. v .. '"', 1, true) ~= nil)
    local cls = Base:derive(t)
    check(t .. " reads ZeD's words", AB.label(Base.new(cls)) == "TR:UI_ZeD_Act_" .. v, AB.label(Base.new(cls)))
end
for t, w in pairs(LS.WORDS) do
    local cls = Base:derive(t)
    check(t .. " reads " .. w, AB.label(Base.new(cls)) == w, AB.label(Base.new(cls)))
end
local Canvas = Base:derive("LSCanvasAction")
check("the easel: a new canvas", AB.label(Base.new(Canvas, { newEasel = true })) == "SETTING UP THE EASEL")
check("the easel: the painting taken", AB.label(Base.new(Canvas, { savePainting = true })) == "TAKING THE PAINTING")
check("a mod action from the base class alone still reads its fallback", AB.label(Base.new(Base:derive("ZZFrobnicate"))) ~= "PRACTICING")

-- the Skills tab: a skill switched off in the sandbox is hidden, the rest stay
local function perk(id) return { getType = function() return id end } end
SandboxVars = { Text = { DividerArt = true, DividerHygiene = false, DividerMeditationNew = true, DividerMusicNew = true } }
check("Art stays (its switch on)", not LS.skillOff(perk("Art")))
check("Cleaning is hidden (its switch off)", LS.skillOff(perk("Cleaning")))
check("Dancing is hidden (its switch missing, the mod's rule)", LS.skillOff(perk("Dancing")))
check("a game skill stays", not LS.skillOff(perk("Woodwork")))
check("the hide hook is registered", ZeD.SkillsTab and ZeD.SkillsTab.hideHooks and ZeD.SkillsTab.hideHooks[1] == LS.skillOff)

-- the item card: a gadget's stats
instanceof = function(o, c) return type(o) == "table" and o._class == c end
LSInventionDefs = { Items = { Harvester = true, PowerAxe = true } }
LSInv = { getImprovNum = function(d, t) return 3, 1 end }
LSUtil = { inventionIsFull = function(inv) return inv.full == true end }
local function item(t, md) return { _class = "InventoryItem", getType = function() return t end, getModData = function() return md end,
    getTreeDamage = function() return 40 end } end
check("a plain item has no gadget rows", LS.inventionRows(item("Axe", {})) == nil)
check("a gadget type without the mod's data has none", LS.inventionRows(item("Harvester", {})) == nil)
local rows = LS.inventionRows(item("Harvester", { movableData = { improvementData = {}, inventionData = { sensors = { 5, 12 }, fuelUses = 3, fuelContainer = { 12 } } } }))
local got = {}
for _, r in ipairs(rows or {}) do got[r[1]] = r[2] end
check("the harvester: improvements", got["IGUI_Inventions_Stats_Imp"] == "3 (1)" or got["Improvements (special)"] == "3 (1)", got["Improvements (special)"])
check("the harvester: range", got["Range"] == "5", got["Range"])
check("the harvester: harvest max", got["Harvest Max"] == "12", got["Harvest Max"])
check("the harvester: fuel a quarter", got["Fuel"] == "25%", got["Fuel"])
local axe = LS.inventionRows(item("PowerAxe", { movableData = { inventionData = { fuelUses = 1, full = true } } }))
local ga = {}
for _, r in ipairs(axe or {}) do ga[r[1]] = r[2] end
check("the power axe: tree damage from the item", ga["Tree Dmg"] == "40 / 250", ga["Tree Dmg"])
check("the power axe: a full tank", ga["Fuel"] == "100%", ga["Fuel"])
check("the card section is registered", ZeD.ItemCard and ZeD.ItemCard._sec and ZeD.ItemCard._sec.lifestyle_gadget ~= nil)

-- every action the mod itself derives (its TimedActions folder, when given) that shows a bar has words
if MOD_TA then
    local p = io.popen('dir /b "' .. MOD_TA:gsub("/", "\\") .. '\\*.lua" 2>nul') or io.popen('ls "' .. MOD_TA .. '"')
    local n = 0
    for name in p:lines() do
        local s = read(MOD_TA .. "/" .. name)
        local t = s:match("([%w_]+)%s*=%s*ISBaseTimedAction:derive%(%s*[\"']([%w_]+)")
        t = select(2, s:match("([%w_]+)%s*=%s*ISBaseTimedAction:derive%(%s*[\"']([%w_]+)")) or t
        local nobar = s:find("useProgressBar%s*=%s*false") ~= nil
        if t and not nobar then
            n = n + 1
            local has = LS.SAME_AS[t] or LS.WORDS[t] or t == "LSCanvasAction"
            check(t .. " (the mod's, with a bar) has words", has)
        end
    end
    p:close()
    check("the mod's actions were found", n > 20, n)
end

print("lifestyle_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed == 0 and 0 or 1)
