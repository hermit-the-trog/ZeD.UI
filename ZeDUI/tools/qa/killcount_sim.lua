-- ZeDUI/tools/qa/killcount_sim.lua  (Dec 2 2026): KillCount's tree in the Journal's Zombies Killed fold, with no game
-- running. ModSupport/KillCount.lua runs against stubs: the mod's list, the mod's KCShared and KillCountWeaponType
-- (names as the mod gives them), a character with a kill tree, the server's shared rows and the mod's sandbox options.
--   solo: Fire, Vehicle (the car models), Explosion, ZeD's nine groups with the mod's counts and weapons (most first),
--   a modded group of its own, "Not counted by KillCount" so the rows add up to the total, no Player pop-up;
--   multiplayer with shareOnServer: the Player pop-up (own name first, others by name, a dead one only when ticked,
--   unusable rows left out), the Server line (the mod's sum), picking another player shows their rows only;
--   clicks and the pad: a group folds, the box opens the list, a row picks, a click outside shuts it, B lands on the box;
--   without the mod nothing loads.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/killcount_sim.lua
-- It prints FAIL lines and a last line "killcount_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]killcount_sim%.lua$", "")
local FILE = ROOT .. "42/media/lua/client/ZeD/ModSupport/KillCount.lua"
-- (the fold itself, its stops, clicks and the Player list: KillFold.lua, the Journal's, with or without the mod)
local FOLD = ROOT .. "42/media/lua/client/ZeD/KillFold.lua"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(s) print("-- " .. s) end

local WORDS = {
    UI_ZeD_Journal_KillFire = "Fire", UI_ZeD_Journal_KillVehicle = "Vehicle", UI_ZeD_Journal_KillExplosion = "Explosion",
    UI_ZeD_Journal_KillNotCounted = "Not counted by KillCount", UI_ZeD_Journal_KillPlayer = "Player: %1",
    IGUI_perks_Blunt = "Long Blunt", IGUI_perks_SmallBlunt = "Short Blunt", IGUI_perks_LongBlade = "Long Blade",
    IGUI_perks_SmallBlade = "Short Blade", IGUI_perks_Axe = "Axe", IGUI_perks_Spear = "Spear", IGUI_perks_Firearm = "Firearm",
    UI_ZeD_Journal_WeaponUnarmed = "Unarmed", UI_ZeD_Journal_WeaponOther = "Other",
}
local function words(k, ...)
    local s = WORDS[k] or k
    local args = { ... }
    for i = 1, #args do s = string.gsub(s, "%%" .. i, (string.gsub(tostring(args[i]), "%%", "%%%%"))) end
    return s
end
getText = words

local MODS = { "\\KillCount", "ZeD-UI" }
function getActivatedMods() return { size = function() return #MODS end, get = function(_, i) return MODS[i + 1] end } end
local CLIENT = false
function isClient() return CLIENT end

ZeD = { T = { warning = "W", danger = "D" } }
ZeD.tr = words

-- the mod's code, as KillCountShared / WeaponTypeKillCount give it
local ITEMS = { Axe = "Axe", WoodAxe = "Wood Axe", HandAxe = "Hatchet", BaseballBat = "Baseball Bat", Pistol = "M9 Pistol",
                BareHands = "Bare Hands" }
local TREE = nil
local GMD = nil
KCShared = {
    getLocalKills = function() return TREE end,
    getModData = function() return GMD end,
}
KillCountWeaponType = {
    getWpnTypeDisplayName = function(t, cat)
        if cat == "Vehicles" then return ({ CarNormal = "Chevalier Nyala", PickUpTruck = "Chevalier D6" })[t] or t end
        return ITEMS[t] or t
    end,
    getWpnCategoryDisplayName = function(cat)
        if cat == "Katana" then return "Katanas" end
        return cat
    end,
}
SandboxVars = { KillCount = { shareOnServer = true, keepTrackOfDead = true } }
-- the game's items: a pipe bomb explodes, a bat does not (an item asked for its numbers once per type)
local MADE = {}
local BOOM = { PipeBomb = 3, AerosolBomb = 2 }
ScriptManager = { instance = { getItem = function(_, t) return { getFullName = function() return "Base." .. t end } end } }
function instanceItem(full)
    local t = string.gsub(full, "^Base%.", "")
    MADE[t] = (MADE[t] or 0) + 1
    return { getExplosionPower = function() return BOOM[t] or 0 end, getExplosionRange = function() return 0 end }
end

local ORDER = {
    { key = "Blunt", tr = "IGUI_perks_Blunt" }, { key = "SmallBlunt", tr = "IGUI_perks_SmallBlunt" },
    { key = "LongBlade", tr = "IGUI_perks_LongBlade" }, { key = "SmallBlade", tr = "IGUI_perks_SmallBlade" },
    { key = "Axe", tr = "IGUI_perks_Axe" }, { key = "Spear", tr = "IGUI_perks_Spear" },
    { key = "Firearm", tr = "IGUI_perks_Firearm" }, { key = "Unarmed", tr = "UI_ZeD_Journal_WeaponUnarmed" },
    { key = "Other", tr = "UI_ZeD_Journal_WeaponOther" },
}

local PLAYER = { getUsername = function() return "dave" end, getZombieKills = function() return 30 end }

local function load()
    ZeD.KillCount = nil
    local chunk = assert(loadfile(FILE))
    chunk()
    return ZeD.KillCount
end

local function rowBy(v, label)
    for _, r in ipairs(v.rows) do if r.label == label then return r end end
    return nil
end
local function sumRows(v)
    local n = 0
    for _, r in ipairs(v.rows) do n = n + r.count end
    return n
end

-- ---------------------------------------------------------------------------
section("without the mod nothing loads")
MODS = { "ZeD-UI" }
local realPrint = print
print = function() end
check("no mod: ZeD.KillCount stays nil", load() == nil)
print = realPrint
MODS = { "\\KillCount", "ZeD-UI" }
local K = load()
dofile(FOLD)
local F = ZeD.KillFold
check("the mod on: ZeD.KillCount made", K ~= nil)
check("K.on with the mod's code", K and K.on())

-- ---------------------------------------------------------------------------
section("solo: the mod's tree in ZeD's rows")
TREE = { WeaponCategory = {
    Axe = { count = 9, WeaponType = { Axe = 2, WoodAxe = 5, HandAxe = 2 } },
    Blunt = { count = 4, WeaponType = { BaseballBat = 4 } },
    Vehicles = { count = 3, WeaponType = { CarNormal = 1, PickUpTruck = 2 } },
    Katana = { count = 2, WeaponType = { KatanaMod = 2 } },
} }
local win = {}
local zk = { fire = 2, explosion = 1 }
local v = K.view(PLAYER, win, zk, 25, ORDER)
check("solo: no Player pop-up", v.picker == nil)
check("solo: the head total stays KillTracker's", v.total == 25, v.total)
check("solo: Fire first, ZeD's", v.rows[1].label == "Fire" and v.rows[1].count == 2 and v.rows[1].kind == "dot")
check("solo: Vehicle second, the mod's car count", v.rows[2].label == "Vehicle" and v.rows[2].count == 3 and v.rows[2].kind == "group")
check("solo: Vehicle opens to the car models, most first",
    v.rows[2].items[1].label == "Chevalier D6" and v.rows[2].items[1].count == 2 and v.rows[2].items[2].label == "Chevalier Nyala")
check("solo: Explosion third, ZeD's", v.rows[3].label == "Explosion" and v.rows[3].count == 1)
check("solo: ZeD's nine groups follow in ZeD's order", v.rows[4].label == "Long Blunt" and v.rows[12].label == "Other", v.rows[12] and v.rows[12].label)
local axe = rowBy(v, "Axe")
check("solo: Axe has the mod's count", axe and axe.count == 9)
check("solo: Axe's weapons, most first, ties by name", axe and axe.items[1].label == "Wood Axe" and axe.items[2].label == "Axe" and axe.items[3].label == "Hatchet",
    axe and (axe.items[1].label .. "," .. axe.items[2].label .. "," .. axe.items[3].label))
check("solo: an empty group has no weapons", #rowBy(v, "Spear").items == 0 and rowBy(v, "Spear").count == 0)
check("solo: a modded group gets its own row by the mod's name", rowBy(v, "Katanas") and rowBy(v, "Katanas").count == 2)
local rest = rowBy(v, "Not counted by KillCount")
check("solo: Not counted takes the difference", rest and rest.count == 25 - (2 + 3 + 1 + 9 + 4 + 2), rest and rest.count)
check("solo: the rows add up to the total", sumRows(v) == 25, sumRows(v))
check("solo: Not counted is last", v.rows[#v.rows] == rest)
v = K.view(PLAYER, win, zk, 21, ORDER)
check("solo: rows already adding up: no Not counted row", rowBy(v, "Not counted by KillCount") == nil)
TREE = nil
v = K.view(PLAYER, win, { fire = 0, explosion = 0 }, 5, ORDER)
check("solo: no tree yet: every kill is Not counted", rowBy(v, "Not counted by KillCount").count == 5)
TREE = { WeaponCategory = { Axe = { count = 9, WeaponType = { Axe = 2, WoodAxe = 5, HandAxe = 2 } } } }

-- ---------------------------------------------------------------------------
section("a bomb's kills are the Explosion row's, not the mod's Other (QA's kcb, Dec 2)")
TREE = { WeaponCategory = {
    Other = { count = 5, WeaponType = { PipeBomb = 3, Crowbar = 2 } },
    Bombs = { count = 2, WeaponType = { AerosolBomb = 2 } },
    Axe = { count = 9, WeaponType = { Axe = 9 } },
} }
v = K.view(PLAYER, win, { fire = 0, explosion = 3 + 2 }, 16, ORDER)
local other = rowBy(v, "Other")
check("bomb: Other leaves out the pipe bomb's 3", other and other.count == 2, other and other.count)
check("bomb: Other's weapons have no Pipe Bomb", other and #other.items == 1 and other.items[1].label == "Crowbar")
check("bomb: a group of bombs only gets no row", rowBy(v, "Bombs") == nil)
check("bomb: Explosion stays ZeD's 5", rowBy(v, "Explosion").count == 5)
check("bomb: the rows add up to the total with nothing Not counted", sumRows(v) == 16 and rowBy(v, "Not counted by KillCount") == nil, sumRows(v))
K.view(PLAYER, win, { fire = 0, explosion = 5 }, 16, ORDER)
check("bomb: each type's item made once", MADE.PipeBomb == 1 and MADE.Crowbar == 1 and MADE.Axe == 1, tostring(MADE.PipeBomb) .. "," .. tostring(MADE.Axe))
check("bomb: no item made for a car model", MADE.CarNormal == nil)
TREE = { WeaponCategory = { Axe = { count = 9, WeaponType = { Axe = 2, WoodAxe = 5, HandAxe = 2 } } } }

-- ---------------------------------------------------------------------------
section("multiplayer: the Player pop-up and the Server line")
CLIENT = true
GMD = {
    dave = { WeaponCategory = { Axe = { count = 9, WeaponType = {} } } },
    zoe = { WeaponCategory = { Firearm = { count = 7, WeaponType = { Pistol = 7 } }, Vehicles = { count = 1, WeaponType = { CarNormal = 1 } } } },
    bob = { WeaponCategory = { Blunt = { count = 3, WeaponType = { BaseballBat = 3 } } } },
    ["bob.1"] = { WeaponCategory = { Axe = { count = 4, WeaponType = { Axe = 4 } } } },
    broken = { count = 2 },
}
win = {}
v = K.view(PLAYER, win, zk, 25, ORDER)
local pk = v.picker
check("MP: the Player pop-up shows", pk ~= nil)
check("MP: own name first, the others by name, no dead, no unusable row",
    pk and table.concat(pk.names, ",") == "dave,bob,zoe", pk and table.concat(pk.names, ","))
check("MP: the own rows by default", pk and pk.sel == 1 and rowBy(v, "Fire") ~= nil)
check("MP: Server line = own count + every other usable row", pk and pk.server == 30 + 8 + 3 + 4, pk and pk.server)
check("MP: Include dead characters offered with keepTrackOfDead", pk and pk.keepDead == true)
win._kcDead = true
v = K.view(PLAYER, win, zk, 25, ORDER)
check("MP: ticked: the dead name listed", table.concat(v.picker.names, ",") == "dave,bob,bob.1,zoe", table.concat(v.picker.names, ","))
win._kcDead = false
SandboxVars.KillCount.keepTrackOfDead = false
v = K.view(PLAYER, win, zk, 25, ORDER)
check("MP: keepTrackOfDead off: no checkbox", v.picker.keepDead == false)
SandboxVars.KillCount.keepTrackOfDead = true

-- pick zoe
F.pick(win, 3)
check("pick: the name kept", win._kcPick == "zoe")
check("pick: lands back on the box", F.takeLand(win) == "journal:__kcpick" and F.takeLand(win) == nil)
v = K.view(PLAYER, win, zk, 25, ORDER)
check("pick: zoe selected", v.picker.sel == 3)
check("pick: no Fire or Explosion for another player", rowBy(v, "Fire") == nil and rowBy(v, "Explosion") == nil)
check("pick: zoe's Firearm", rowBy(v, "Firearm").count == 7 and rowBy(v, "Firearm").items[1].label == "M9 Pistol")
check("pick: zoe's car", rowBy(v, "Vehicle").count == 1)
check("pick: the head total is zoe's rows", v.total == 8, v.total)
check("pick: no Not counted for another player", rowBy(v, "Not counted by KillCount") == nil)
GMD.zoe = nil
v = K.view(PLAYER, win, zk, 25, ORDER)
check("pick: the one picked gone: back to own", v.picker.sel == 1 and win._kcPick == nil)
F.pick(win, 1)
check("pick own: _kcPick nil", win._kcPick == nil)
GMD = { dave = GMD.dave }
v = K.view(PLAYER, win, zk, 25, ORDER)
check("MP: no one else on the server: no pop-up", v.picker == nil)
SandboxVars.KillCount.shareOnServer = false
GMD = { dave = {}, zoe = { WeaponCategory = {} } }
v = K.view(PLAYER, win, zk, 25, ORDER)
check("MP: shareOnServer off: no pop-up", v.picker == nil)
SandboxVars.KillCount.shareOnServer = true
CLIENT = false
v = K.view(PLAYER, win, zk, 25, ORDER)
check("solo with shared rows: no pop-up", v.picker == nil)

-- ---------------------------------------------------------------------------
section("clicks and the pad")
win = { _kcZones = {
    { x = 10, y = 100, w = 200, h = 15, id = "journal:__kgrp:Axe", kind = "group", key = "Axe" },
    { x = 10, y = 60, w = 80, h = 16, id = "journal:__kcpick", kind = "box" },
    { x = 100, y = 60, w = 90, h = 16, id = "journal:__kcdead", kind = "dead" },
} }
check("click a group: it opens", F.onClick(win, 20, 105) and win._kcOpen.Axe == true)
check("click it again: it folds", F.onClick(win, 20, 105) and not win._kcOpen.Axe)
check("click the tick: ticked", F.onClick(win, 110, 65) and win._kcDead == true)
check("click outside: not taken", F.onClick(win, 400, 400) == false)
check("click the box: the list opens", F.onClick(win, 20, 65) and win._kcListOpen == true)
check("list not listOpen until its rows are drawn", F.listOpen(win) == false)
win._kcPicker = { names = { "dave", "bob", "zoe" }, sel = 1 }
win._kcListZones = {
    { x = 10, y = 76, w = 80, h = 15, idx = 1, id = "journal:__kcrow:1" },
    { x = 10, y = 91, w = 80, h = 15, idx = 2, id = "journal:__kcrow:2" },
    { x = 10, y = 106, w = 80, h = 15, idx = 3, id = "journal:__kcrow:3" },
}
check("list open: listOpen", F.listOpen(win))
local els = F.focusables(win)
check("list open: its rows alone hold the pad", #els == 3 and els._menuRows == true and els[1].id == "journal:__kcrow:1")
check("list open: the focus lands on the current choice", els._focusIdx == 1)
check("list open: a click on the group under it picks the row, not the group", F.onClick(win, 20, 108) and win._kcPick == "zoe" and not F.listOpen(win))
win._kcListOpen = true
win._kcListZones = { { x = 10, y = 76, w = 80, h = 15, idx = 1, id = "journal:__kcrow:1" } }
check("list open: a click outside shuts it", F.onClick(win, 400, 400) and not win._kcListOpen)
win._kcListOpen = true
win._kcListZones = { { x = 10, y = 76, w = 80, h = 15, idx = 1, id = "journal:__kcrow:1" } }
els = F.focusables(win)
els[1].onCancel(win)
check("B in the list: it shuts and the focus lands on the box", not win._kcListOpen and F.takeLand(win) == "journal:__kcpick")
els = F.focusables(win)
check("fold's stops: box, tick, group", #els == 3 and els[1].id == "journal:__kgrp:Axe" and els[1].isDisclosure)
els[1].onActivate(win, els[1])
check("A on a group folds it open", win._kcOpen.Axe == true)

print("killcount_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
