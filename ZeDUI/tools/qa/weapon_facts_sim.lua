-- ZeDUI/tools/qa/weapon_facts_sim.lua  (Dec 11 2026; 1.2, the extras list's #7: more weapon facts on the card)
-- With no game running, the real ItemFactsPanel.lua's Combat facts on stand-in weapons:
--   EDGE    a blade's sharpness under Condition in the game's word, else a head's condition; a bat neither
--   NOISE   how far it is heard, in tiles (one tile, many tiles); none for a silent one
--   WEAR    a hit: 1 in (its chance + the character's maintenance bonus); a shot: 1 in its chance, no bonus;
--           trees: only a weapon that hurts trees, the two rolls the game makes (an axe's chance doubled)
-- Run from the repo root:  lua51 ZeDUI/tools/qa/weapon_facts_sim.lua
-- It prints FAIL lines and a last line "weapon_facts_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]weapon_facts_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local CDIR = ROOT .. "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end

function require() end
instanceof = function(o, cls) return type(o) == "table" and o._is ~= nil and o._is[cls] == true end
getText = function(k)
    local w = { Tooltip_weapon_Sharpness = "Sharpness", Tooltip_weapon_HeadCondition = "Head Condition",
                Tooltip_weapon_Condition = "Condition", Tooltip_weapon_Ammo = "Ammo" }
    return w[k] or k
end
local EN = { UI_ZeD_Card_NoiseReach = "Noise reach", UI_ZeD_Card_OneIn = "1 in %1", UI_ZeD_Card_WearHit = "Wear per hit",
             UI_ZeD_Card_WearShot = "Wear per shot", UI_ZeD_Card_WearTree = "Wear on trees",
             UI_ZeD_Animals_TilesOne = "%1 tile", UI_ZeD_Animals_TilesMany = "%1 tiles" }
ZeD = { tr = function(k, a) local s = EN[k] or k; return (string.gsub(s, "%%1", tostring(a))) end }
Perks = { Axe = "Axe", Blunt = "Blunt" }
local chr = { getMaintenanceMod = function() return 3 end }
getSpecificPlayer = function() return chr end
local function weapon(t)
    local o = { _is = { HandWeapon = true } }
    for k, v in pairs(t) do o[k] = function() return v end end
    o.getMaintenanceMod = function(_, flag, c) return (c == chr and flag == false) and (t._bonus or 0) or -99 end
    return o
end
assert(loadfile(CDIR .. "ItemFactsPanel.lua"))()
local M = ZeD.ItemFactsPanel

local function rowsOf(panel)
    local out = {}
    for _, g in ipairs(panel and panel.groups or {}) do
        for _, r in ipairs(g.rows or {}) do out[r.label] = r.value end
    end
    return out
end
local base = { getMinDamage = 1, getMaxDamage = 2, getMinRange = 0.6, getMaxRange = 1.2, getSwingTime = 1.5,
               getPushBackMod = 0.3, getCondition = 8, getConditionMax = 10, getCriticalChance = 20 }
local function mk(extra)
    local t = {}
    for k, v in pairs(base) do t[k] = v end
    for k, v in pairs(extra) do t[k] = v end
    return weapon(t)
end

-- EDGE
local knife = mk({ hasSharpness = true, getSharpness = 0.5, getMaxSharpness = 1, getSoundRadius = 4, getConditionLowerChance = 14,
                   isRanged = false, getTreeDamage = 0, _bonus = 3 })
local r = rowsOf(M.CombatFacts(knife, 0))
check("EDGE a knife: Sharpness 50%", r.Sharpness == "50%", r.Sharpness)
check("EDGE a knife: no head condition", r["Head Condition"] == nil)
local hammer = mk({ hasSharpness = false, hasHeadCondition = true, getHeadCondition = 7, getHeadConditionMax = 10, getSoundRadius = 1,
                    getConditionLowerChance = 20, isRanged = false, getTreeDamage = 0 })
r = rowsOf(M.CombatFacts(hammer, 0))
check("EDGE a hammer: Head Condition 7 / 10", r["Head Condition"] == "7 / 10", r["Head Condition"])
local bat = mk({ hasSharpness = false, hasHeadCondition = false, getSoundRadius = 0, getConditionLowerChance = 0, isRanged = false })
r = rowsOf(M.CombatFacts(bat, 0))
check("EDGE a bat: neither", r.Sharpness == nil and r["Head Condition"] == nil)

-- NOISE
r = rowsOf(M.CombatFacts(knife, 0))
check("NOISE the knife: 4 tiles", r["Noise reach"] == "4 tiles", r["Noise reach"])
r = rowsOf(M.CombatFacts(hammer, 0))
check("NOISE the hammer: 1 tile", r["Noise reach"] == "1 tile", r["Noise reach"])
r = rowsOf(M.CombatFacts(bat, 0))
check("NOISE a silent one: no row", r["Noise reach"] == nil)
check("NOISE nothing to say: no fourth group", #M.CombatFacts(bat, 0).groups == 3)

-- WEAR
r = rowsOf(M.CombatFacts(knife, 0))
check("WEAR a hit: 1 in its chance + the maintenance bonus", r["Wear per hit"] == "1 in 17", r["Wear per hit"])
check("WEAR no tree row for a knife", r["Wear on trees"] == nil)
local axe = mk({ hasSharpness = true, getSharpness = 1, getMaxSharpness = 1, getSoundRadius = 10, getConditionLowerChance = 10,
                 isRanged = false, getTreeDamage = 35, getPerk = "Axe", _bonus = 2 })
r = rowsOf(M.CombatFacts(axe, 0))
check("WEAR an axe on trees: (10 x 2 + 3) x (10 + 2)", r["Wear on trees"] == "1 in 276", r["Wear on trees"])
local hatchetLike = mk({ getSoundRadius = 5, getConditionLowerChance = 10, isRanged = false, getTreeDamage = 5, getPerk = "Blunt", _bonus = 2 })
r = rowsOf(M.CombatFacts(hatchetLike, 0))
check("WEAR a non-axe on trees: (10 + 3) x (10 + 2)", r["Wear on trees"] == "1 in 156", r["Wear on trees"])
local pistol = mk({ getSoundRadius = 50, getConditionLowerChance = 60, isRanged = true, getMaxAmmo = 15, getCurrentAmmoCount = 3, _bonus = 5 })
r = rowsOf(M.CombatFacts(pistol, 0))
check("WEAR a gun: per shot, 1 in its chance, no bonus", r["Wear per shot"] == "1 in 60" and r["Wear per hit"] == nil, r["Wear per shot"])
check("NOISE a gun: 50 tiles", r["Noise reach"] == "50 tiles")
getSpecificPlayer = function() return nil end
r = rowsOf(M.CombatFacts(knife, 0))
check("WEAR no character: no bonus", r["Wear per hit"] == "1 in 14", r["Wear per hit"])

print(string.format("weapon_facts_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
