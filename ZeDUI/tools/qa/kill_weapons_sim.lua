-- ZeDUI/tools/qa/kill_weapons_sim.lua  (Dec 11 2026, 1.2 extras item 3): each weapon's own kills in the Journal,
-- kept in the save (what KillCount shows, ZeD's own count). Loads the real KillTracker.lua and KillFold.lua (and
-- JournalTab.lua's gatherData) against Lua 5.1 stubs and fires the tracker's two events as kills_sim does:
--   a weapon kill lands in ZeD_Kills.items[group][full type]; a bomb's goes to Explosion alone; a hit-then-burn
--   kill gives its weapon credit back; an old save's rebuilt rows start with no weapons;
--   the fold: each group lists its weapons most first by the game's names, a group's older kills are one
--   "Weapon not noted" line, an empty group has no weapons, the rows add up to the total;
--   the Journal's window data carries that fold without KillCount; the death record's rows stay as they were.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/kill_weapons_sim.lua
-- It prints FAIL lines and a last line "kill_weapons_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]kill_weapons_sim%.lua$", "")

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(s) print("-- " .. s) end

local events = setmetatable({}, { __index = function(self, name)
    local ev = { list = {} }
    function ev.Add(fn) ev.list[#ev.list + 1] = fn end
    function ev.Remove() end
    function ev.fire(...) for _, fn in ipairs(ev.list) do fn(...) end end
    rawset(self, name, ev)
    return ev
end })
Events = events
local clock = 1000000
function getTimestampMs() return clock end
local function wait(ms) clock = clock + ms end
WeaponCategory = { AXE = "AXE", BLUNT = "BLUNT", SPEAR = "SPEAR", LONG_BLADE = "LONG_BLADE",
                   SMALL_BLADE = "SMALL_BLADE", SMALL_BLUNT = "SMALL_BLUNT", UNARMED = "UNARMED" }
function instanceof(o, cls) return type(o) == "table" and o._is and o._is[cls] == true end

local P = { _is = { IsoGameCharacter = true }, md = {}, kills = 0 }
function P:getModData() return self.md end
function P:getZombieKills() return self.kills end
function P:getTimeSurvived() return "3 days" end
function getSpecificPlayer(n) if n == 0 then return P end end

-- the game's item names (getItemNameFromFullType)
local NAMES = { ["Base.Axe"] = "Axe", ["Base.HandAxe"] = "Hatchet", ["Base.BaseballBat"] = "Baseball Bat",
                ["Base.Crowbar"] = "Crowbar", ["Base.BareHands"] = "Bare Hands" }
local asked = {}
function getItemNameFromFullType(t) asked[t] = (asked[t] or 0) + 1; return NAMES[t] end

local function weapon(full, cats, power)
    local w = {}
    function w:getFullType() return full end
    function w:getType() return (string.gsub(full, "^.-%.", "")) end
    function w:getSubCategory() return "" end
    function w:getScriptItem()
        return { containsWeaponCategory = function(_, c)
            for _, n in ipairs(cats or {}) do if n == c then return true end end
            return false
        end }
    end
    function w:getExplosionPower() return power or 0 end
    function w:getExplosionRange() return 0 end
    return w
end
local AXE   = weapon("Base.Axe", { "AXE" })
local HATCH = weapon("Base.HandAxe", { "AXE" })
local BAT   = weapon("Base.BaseballBat", { "BLUNT" })
local BAR   = weapon("Base.Crowbar", { "BLUNT" })
local HANDS = weapon("Base.BareHands", { "UNARMED" })
local PIPE  = weapon("Base.PipeBomb", {}, 90)

local function zombie(id)
    local z = { _is = { IsoZombie = true } }
    function z:getID() return id end
    function z:isOnFire() return self.onFire == true end
    function z:getAttackedBy() return self.attackedBy end
    function z:getActionStateName() return "idle" end
    function z:getTarget() return nil end
    return z
end
local zid = 0
-- one kill with weapon w: the game counts it (hitConsequences) before OnZombieDead
local function kill(w)
    zid = zid + 1
    local z = zombie(zid)
    events.OnHitZombie.fire(z, P, "Head", w); z.attackedBy = P
    wait(300); P.kills = P.kills + 1
    events.OnZombieDead.fire(z)
    wait(300)
    return z
end
local function kd() return P.md.ZeD_Kills end

ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(ROOT .. "42/media/lua/client/ZeD/KillTracker.lua")
events.OnGameStart.fire()
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(ROOT .. "42/media/lua/client/ZeD/KillFold.lua")
check("KillFold loads", ZeD.KillFold ~= nil and ZeD.KillFold.ownView ~= nil)

-- ---------------------------------------------------------------------------
section("each weapon's kills, kept in the save")
kill(AXE); kill(AXE); kill(HATCH); kill(BAT); kill(HANDS)
local it = kd() and kd().items
check("items made under ZeD_Kills", type(it) == "table")
check("two axe kills under Axe, Base.Axe", it and it.Axe and it.Axe["Base.Axe"] == 2, it and it.Axe and it.Axe["Base.Axe"])
check("the hatchet's under Axe too", it and it.Axe and it.Axe["Base.HandAxe"] == 1)
check("the bat under Blunt", it and it.Blunt and it.Blunt["Base.BaseballBat"] == 1)
check("bare hands under Unarmed", it and it.Unarmed and it.Unarmed["Base.BareHands"] == 1)
check("the group rows as before", kd().weapon.Axe == 3 and kd().weapon.Blunt == 1 and kd().weapon.Unarmed == 1)

section("a bomb's kills are the Explosion row's alone")
kill(PIPE)
check("the pipe bomb: explosion 1", kd().explosion == 1, kd().explosion)
local anyBomb = false
for _, g in pairs(kd().items) do if g["Base.PipeBomb"] then anyBomb = true end end
check("the pipe bomb is under no group", not anyBomb)

section("hit, then the burn kills it: the weapon's credit goes back")
zid = zid + 1
local z = zombie(zid)
events.OnHitZombie.fire(z, P, "Head", BAR); z.attackedBy = nil; z.onFire = true
wait(200)
events.OnZombieDead.fire(z)    -- the burn's death (no attacker, not counted by the game)
check("first death: the crowbar credited", kd().items.Blunt["Base.Crowbar"] == 1)
wait(2000)
events.OnZombieDead.fire(z)    -- the body laid down: a fire kill
check("fire kill: the crowbar's credit taken back", kd().items.Blunt["Base.Crowbar"] == nil)
check("fire kill: counted as fire", kd().fire == 1)

-- ---------------------------------------------------------------------------
section("the fold: the Journal's rows")
ZeD.T = { warning = "W", info = "I", danger = "D" }
local WORDS = { UI_ZeD_Journal_KillNotNoted = "Weapon not noted" }
ZeD.tr = function(k) return WORDS[k] or k end
local ORDER = {
    { key = "Blunt", tr = "Long Blunt" }, { key = "SmallBlunt", tr = "Short Blunt" }, { key = "LongBlade", tr = "Long Blade" },
    { key = "SmallBlade", tr = "Short Blade" }, { key = "Axe", tr = "Axe" }, { key = "Spear", tr = "Spear" },
    { key = "Firearm", tr = "Firearm" }, { key = "Unarmed", tr = "Unarmed" }, { key = "Other", tr = "Other" },
}
local function rowBy(v, label) for _, r in ipairs(v.rows) do if r.label == label then return r end end end
local total = ZeD.KillTracker.total(P)
local v = ZeD.KillFold.ownView(ZeD.KillTracker.data(P), total, ORDER)
check("the head total is KillTracker's", v.total == total, v.total)
check("Fire, Vehicle, Explosion lead", v.rows[1].kind == "dot" and v.rows[3].kind == "dot" and v.rows[3].count == 1)
local axe = rowBy(v, "Axe")
check("Axe group: 3 kills, its weapons most first by the game's names",
    axe and axe.count == 3 and axe.items[1].label == "Axe" and axe.items[1].count == 2 and axe.items[2].label == "Hatchet",
    axe and axe.items[1] and axe.items[1].label)
check("no Weapon not noted when the weapons add up", axe and #axe.items == 2)
check("an empty group has no weapons", #rowBy(v, "Spear").items == 0 and rowBy(v, "Spear").count == 0)
local sum = 0
for _, r in ipairs(v.rows) do sum = sum + r.count end
check("the rows add up to the total", sum == total, sum .. " vs " .. total)
local n0 = asked["Base.Axe"]
ZeD.KillFold.ownView(ZeD.KillTracker.data(P), total, ORDER)
check("a weapon's name asked of the game once", asked["Base.Axe"] == n0 and n0 == 1, asked["Base.Axe"])

section("older kills, from before the weapons were kept: one line")
kd().weapon.Axe = kd().weapon.Axe + 6
v = ZeD.KillFold.ownView(kd(), total + 6, ORDER)
axe = rowBy(v, "Axe")
check("Weapon not noted takes the rest, last", axe.items[#axe.items].label == "Weapon not noted" and axe.items[#axe.items].count == 6,
    axe.items[#axe.items].label)
kd().weapon.Axe = kd().weapon.Axe - 6
local oldOnly = ZeD.KillFold.ownView({ weapon = { Other = 26 }, fire = 1, vehicle = 4, explosion = 0 }, 31, ORDER)
check("a group with no weapon known: no weapons, no arrow", #rowBy(oldOnly, "Other").items == 0 and rowBy(oldOnly, "Other").count == 26)

section("an old save's rebuild starts with no weapons")
P.md = { ZeD_Kills = { weapon = { Blunt = 2 }, fire = 0, vehicle = 0, explosion = 3, items = { Blunt = { ["Base.BaseballBat"] = 2 } } } }
P.kills = 5
local d = ZeD.KillTracker.data(P)
check("rebuilt: items empty", d.v == 2 and type(d.items) == "table" and d.items.Blunt == nil)

-- ---------------------------------------------------------------------------
section("the Journal's window data carries the fold")
local realRequire = require
require = function() end
ZeD.Atoms = ZeD.Atoms or {}
ZeD.upper = string.upper
function getText(k) return k end
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(ROOT .. "42/media/lua/client/ZeD/JournalTab.lua")
require = realRequire
P.md, P.kills = {}, 0
kill(AXE)
local data = ZeD.JournalTab.gatherData(P, {})
check("with a window: kc is ZeD's own fold", data.kc ~= nil and data.kc.rows ~= nil and data.kc.picker == nil)
local ax = data.kc and rowBy(data.kc, "IGUI_perks_Axe")
check("its Axe group lists the axe", ax and ax.items[1] and ax.items[1].label == "Axe", ax and ax.items[1] and ax.items[1].label)
local dr = ZeD.JournalTab.gatherData(P)
check("no window (the death record): no fold, the old rows", dr.kc == nil and #dr.weaponCats == 9)

print("kill_weapons_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
