-- ZeDUI/tools/qa/item_more_sim.lua  (Dec 11 2026; 1.2, the extras list's #2: more facts on belt slots and item rows)
-- With no game running, the real ItemMore.lua and ItemMeter.lua on stand-in items:
--   READ    a blade's sharpness (and the game's word), else a head's condition; a gun's rounds with the chambered
--           one ("12+1") and its jam; a garment's holes; a radio that is on
--   METER   a battery radio's power is its one bar ("uses"); no battery reads empty; a radio on the mains none
--   TAG     the rows' tag: Jammed before the rounds, the rounds, Holes n; nothing for the rest
--   KEPT    answers kept a quarter second per item, then read again
--   WIRED   the belt draws the edge strip over a slot's condition strip and a belt gun's rounds or jam, lights a
--           radio's lamp; the rows draw the edge under the condition strip and the tag after the name
-- Run from the repo root:  lua51 ZeDUI/tools/qa/item_more_sim.lua
-- It prints FAIL lines and a last line "item_more_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]item_more_sim%.lua$", "")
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
    local w = { Tooltip_weapon_Sharpness = "Sharpness", Tooltip_weapon_HeadCondition = "Head Condition", Tooltip_clothing_holes = "Holes" }
    return w[k] or k
end
local NOW = 1000
getTimestampMs = function() return NOW end
ZeD = { T = { info = { n = "info" }, danger = { n = "danger" }, warning = { n = "warning" }, text = { n = "text" },
              px = function(n) return n end },
        tr = function(k) return k == "UI_ZeD_Jammed" and "Jammed" or k end, _trGen = 1 }
local function item(t)
    local o = { _is = t.is or {} }
    for k, v in pairs(t) do if k ~= "is" then o[k] = function() return v end end end
    return o
end
assert(loadfile(CDIR .. "ItemMeter.lua"))()
assert(loadfile(CDIR .. "ItemMore.lua"))()
local M, IM = ZeD.ItemMore, ZeD.ItemMeter

-- READ
local knife = item({ is = { HandWeapon = true }, hasSharpness = true, getSharpness = 0.35, getMaxSharpness = 1,
                     hasHeadCondition = false, isRanged = false })
local f, w = M.edge(knife)
check("READ a knife: its sharpness and the game's word", f and math.abs(f - 0.35) < 1e-6 and w == "Sharpness", tostring(f) .. " " .. tostring(w))
local hammer = item({ is = { HandWeapon = true }, hasSharpness = false, hasHeadCondition = true, getHeadCondition = 7,
                      getHeadConditionMax = 10, isRanged = false })
f, w = M.edge(hammer)
check("READ a hammer: its head's condition", f and math.abs(f - 0.7) < 1e-6 and w == "Head Condition", f)
local bat = item({ is = { HandWeapon = true }, hasSharpness = false, hasHeadCondition = false, isRanged = false })
check("READ a bat: no edge", M.edge(bat) == nil)
local pistol = item({ is = { HandWeapon = true }, hasSharpness = false, hasHeadCondition = false, isRanged = true,
                      getMaxAmmo = 15, getCurrentAmmoCount = 12, isRoundChambered = true, isJammed = false })
local r, j = M.gun(pistol)
check("READ a pistol: 12 and 1 chambered", r == "12+1" and j == false, r)
local revolver = item({ is = { HandWeapon = true }, isRanged = true, getMaxAmmo = 6, getCurrentAmmoCount = 4,
                        isRoundChambered = false, isJammed = true })
r, j = M.gun(revolver)
check("READ a jammed gun: its rounds and the jam", r == "4" and j == true, r)
check("READ a knife has no rounds", M.gun(knife) == nil)
local jacket = item({ is = { Clothing = true }, getHolesNumber = 2 })
check("READ a jacket: its holes", M.holes(jacket) == 2)
check("READ a knife: no holes", M.holes(knife) == 0)
local walkie = item({ is = { Radio = true }, getDeviceData = item({ getIsTurnedOn = true, getIsBatteryPowered = true,
                      getHasBattery = true, getPower = 0.6 }) })
check("READ a walkie that is on", M.radioOn(walkie) == true)
check("READ a jacket is no radio that is on", M.radioOn(jacket) == false)

-- METER
local k, v = IM.of(walkie)
check("METER a walkie: its battery's power as a use-up", k == "uses" and math.abs(v - 0.6) < 1e-6, k)
k, v = IM.of(item({ is = { Radio = true }, getDeviceData = item({ getIsBatteryPowered = true, getHasBattery = false, getPower = 0.9 }) }))
check("METER a walkie with no battery: empty", k == "uses" and v == 0, tostring(k) .. " " .. tostring(v))
k = IM.of(item({ is = { Radio = true }, getDeviceData = item({ getIsBatteryPowered = false }), getConditionMax = 10, getCondition = 10 }))
check("METER a radio on the mains: no bar", k == nil, k)

-- TAG
local t = M.rowTag(revolver)
check("TAG a jammed gun says Jammed in the danger color", t and t.text == "Jammed" and t.mark.n == "danger", t and t.text)
t = M.rowTag(pistol)
check("TAG a gun: its rounds", t and t.text == "12+1" and t.mark.n == "info", t and t.text)
t = M.rowTag(jacket)
check("TAG a jacket: Holes 2 in the warning color", t and t.text == "Holes 2" and t.mark.n == "warning", t and t.text)
check("TAG a knife: none", M.rowTag(knife) == nil)
check("TAG a whole jacket: none", M.rowTag(item({ is = { Clothing = true }, getHolesNumber = 0 })) == nil)

-- KEPT
local sharp = 0.35
local k2 = { _is = { HandWeapon = true } }
k2.hasSharpness = function() return true end
k2.getSharpness = function() return sharp end
k2.getMaxSharpness = function() return 1 end
k2.isRanged = function() return false end
M.edge(k2)
sharp = 0.1
check("KEPT within a quarter second: the kept answer", math.abs(M.edge(k2) - 0.35) < 1e-6)
NOW = NOW + 300
check("KEPT after it: read again", math.abs(M.edge(k2) - 0.1) < 1e-6)

-- WIRED
local function src(n) local fh = assert(io.open(CDIR .. n, "rb")); local s = fh:read("*a"); fh:close(); return s end
local belt, inv = src("ZeD_Belt.lua"), src("InventoryRenderer.lua")
check("WIRED the belt asks for the edge and draws it over the condition strip",
      belt:find("IMo.edge(o.item)", 1, true) and belt:find("edgeF, true, nil, edgeH, edgeWord", 1, true) ~= nil)
check("WIRED the belt draws a belt gun's rounds or jam", belt:find("B.drawRounds(self, b, o.item", 1, true) ~= nil
      and belt:find('"unjam"', 1, true) ~= nil)
check("WIRED the belt lights a radio's lamp (slots and hands)", select(2, belt:gsub("B%.radioOn%(", "")) >= 3)
check("WIRED the rows draw the edge under the condition strip", inv:find("IMo.edge(item)", 1, true) ~= nil
      and inv:find("top + ch + gap, w, ef, true, nil, eh, ew", 1, true) ~= nil)
check("WIRED the rows draw the tag after the name", inv:find("ZeD.ItemMore.rowTag(item)", 1, true) ~= nil
      and inv:find("rowTag(self, xOff + afterName, y, rowH, moreText, focusTxt, moreMark)", 1, true) ~= nil)

print(string.format("item_more_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
