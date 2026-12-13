-- ZeDUI/tools/qa/safehouse_manager_sim.lua  (1.2, Dec 12 2026, Build): Safehouse & Faction Manager's rules on ZeD's
-- safehouse and faction cards (ModSupport/GeneralMod.lua, C.addGuard and C.addWatch), no game running.
--   OFF      without the mod: no guard, the button reads Add player, nothing logged
--   LIMIT    Add Player counts the members and grays at the mod's limit; a press that went stale sends nothing
--   HIDDEN   the mod's hidden admins are not in the safehouse's list
--   LOG      each act goes to the mod's log, once, in its words
--   FACTION  its limit, the lock, the melee tick
-- The cards and the game under them are claim_cards_sim.lua's own (its text up to its first flow, less its drawing sweep).
-- Run from the repo root:  lua51 ZeDUI/tools/qa/safehouse_manager_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]safehouse_manager_sim%.lua$", "")
local f = assert(io.open(ROOT .. "ZeDUI/tools/qa/claim_cards_sim.lua", "rb"))
local base = f:read("*a"):gsub("\r\n", "\n"); f:close()
local function at(s, from) return assert(base:find(s, from or 1, true), "claim_cards_sim.lua: gone: " .. s) end
local s1 = at("for _, prof in ipairs(PROFILES) do")
local s2 = at("FOCUS.pad = false\nZEDQA_ROOT = 1", s1)
local s3 = at("-- no safehouse: the checker in the tab", s2)
local body = [==[
local MOD = false
function getActivatedMods() return jlist(MOD and { "\\GeneralMod" } or {}) end
SandboxVars = { GeneralMod = { MaxSafehouseMembers = 3, MaxFactionMembers = 2, AllowFactionPvp = true } }
local function load() return assert(loadfile(ROOT .. "42/media/lua/client/ZeD/ModSupport/GeneralMod.lua"))() end
local function logged(m, c)
    local n, last = 0, nil
    for _, x in ipairs(CLIENT) do if x.m == m and (not c or x.c == c) then n, last = n + 1, x.a end end
    return n, last
end
-- (the mod's commands come without the player: sendClientCommand(module, command, args))
do
    local old = sendClientCommand
    function sendClientCommand(p, m, c, a)
        if type(p) == "string" then CLIENT[#CLIENT + 1] = { m = p, c = m, a = c } else old(p, m, c, a) end
    end
end
local oldPrint = print
print = function(s) if not tostring(s):find("loaded") then oldPrint(s) end end

-- OFF
load()
check("without the mod: nothing", (ZeD.ModSupport or {}).GeneralMod == nil and next(K.guards) == nil and next(K.watches) == nil)
press("srv:claim"); tick(); tick(); draw()
check("the safehouse opens", st.card and st.card.kind == "safe")
check("no count", not textDrawn("(1 / 3)"))
check("nothing logged", logged("VanillaSafehouse") == 0)

-- LIMIT
MOD = true
load()
check("with it: loaded", ZeD.ModSupport.GeneralMod ~= nil)
K.bump(); settle()
check("Add Player counts", textDrawn("(1 / 3)"))
press("tk:add")
check("under the limit: the list opens", stopOf("tk:pick:Rosa") ~= nil)
GS[1].players = { "Aretha", "Rosa", "Kade_R" }
CALLS = {}
do
    local e = stopOf("tk:pick:Mags_77")
    e.onActivate(win)
end
check("full since the list opened: nothing sent", called("sendSafehouseInvite") == nil and logged("VanillaSafehouse", "addPlayer") == 0)
settle()
do
    local e = stopOf("tk:add")
    check("full: gray, and says why", e and tostring(e.tkWhy()):find("(3 / 3)", 1, true), e and e.tkWhy())
    check("and the list is closed", stopOf("tk:pick:Mags_77") == nil)
    press("tk:add")
    check("a gray button does nothing", stopOf("tk:pick:Mags_77") == nil)
end
SandboxVars.GeneralMod.MaxSafehouseMembers = 5
K.bump(); settle()

-- HIDDEN
SandboxVars.GeneralMod.SafehouseAdminsInvisible, SandboxVars.GeneralMod.SafehouseAdmins = true, "admin, Mags_77 "
K.bump(); settle()
press("tk:add")
check("a hidden admin is not listed", stopOf("tk:pick:Mags_77") == nil)
SandboxVars.GeneralMod.SafehouseAdminsInvisible = false
K.bump(); settle()
check("not hidden: listed", stopOf("tk:pick:Mags_77") ~= nil)

-- LOG
CLIENT, CALLS = {}, {}
press("tk:pick:Mags_77")
local n, a = logged("VanillaSafehouse", "addPlayer")
check("an invitation is logged once", n == 1 and a.target == "Mags_77" and called("sendSafehouseInvite") ~= nil, n)
press("tk:m:Rosa"); press("tk:rem:Rosa"); press("tk:yes"); settle()
n, a = logged("VanillaSafehouse", "removePlayer")
check("a removal is logged", n == 1 and a.target == "Rosa", n)
press("tk:m:Kade_R"); press("tk:own:Kade_R"); press("tk:yes"); settle()
n, a = logged("VanillaSafehouse", "changeOwner")
check("a new owner is logged", n == 1 and a.target == "Kade_R", n)
CLIENT = {}
press("tk:quit"); press("tk:yes"); settle()
check("leaving is not, as in the mod", logged("VanillaSafehouse") == 0)
press("srv:claim"); tick()
check("a claim is logged", logged("VanillaSafehouse", "claim") == 1)
tick(); draw()
press("tk:release"); press("tk:yes"); settle()

-- FACTION
SandboxVars.GeneralMod.SandboxFactionLock = true
K.bump(); settle()
do
    local e = stopOf("srv:faction")
    check("locked: no new faction, the game's words", e and e.help == gt("IGUI_FactionUI_Disabled"), e and e.help)
end
SandboxVars.GeneralMod.SandboxFactionLock = false
K.bump(); settle()
CLIENT = {}
press("srv:faction")
typeIn("newFac", "Riverside")
press("tk:create"); settle()
n, a = logged("FactionLog")
check("a new faction is logged", n == 1 and a.text == "Owner: Aretha creo faccion Riverside", a and a.text)
check("its card opens", st.card and st.card.kind == "faction")
check("Add Player counts the faction, its owner apart", textDrawn("(0 / 2)"))
press("tk:add")
CLIENT = {}
press("tk:pick:Rosa")
n, a = logged("FactionLog")
check("an invitation to it is logged", n == 1 and a.text == "Owner: Aretha agrego a Rosa a Riverside", a and a.text)
GF[1].players = { "Rosa", "Kade_R" }
settle()
check("full: gray", stopOf("tk:add") and stopOf("tk:add").tkWhy() ~= nil and textDrawn("(2 / 2)"))
CLIENT = {}
typeIn("facName", "Riverside Crew"); press("tk:save"); settle()
n, a = logged("FactionLog")
check("a new name is logged", n == 1 and a.text == "Owner: Aretha cambio nombre a Riverside Crew", a and a.text)
PLAYER.pvp = true
K.bump(); settle(); CALLS = {}
check("melee PVP allowed: the tick is the player's", stopOf("tk:pvp").tkWhy() == nil and PLAYER.pvp == true)
SandboxVars.GeneralMod.AllowFactionPvp = false
K.bump(); settle()
check("not allowed: off, the server told, gray", PLAYER.pvp == false and called("sendFactionStatsChange") ~= nil
    and stopOf("tk:pvp").tkWhy() == ZeD.tr("UI_ZeD_Cl_RespawnOff"))
CALLS = {}
press("tk:pvp"); settle()
check("told once", #CALLS == 0, #CALLS)
SandboxVars.GeneralMod.SandboxFactionLock = true
TC.back(win, st); K.bump(); settle()
press("srv:tk:sum:fac")
check("locked: your faction's card stays shut, and it says why", st.card == nil and ZeD.Help.last == gt("IGUI_FactionUI_Disabled"), ZeD.Help.last)
SandboxVars.GeneralMod.SandboxFactionLock = false
press("srv:tk:sum:fac")
CLIENT = {}
press("tk:disband"); press("tk:yes"); settle()
n, a = logged("FactionLog")
check("disbanding is logged", n == 1 and a.text == "Owner: Aretha disolvio faccion Riverside Crew", a and a.text)
SandboxVars.GeneralMod = nil
K.bump(); settle()
check("a server with no settings sent: as the game", K.guard("faction", "fac") == nil and K.guard("add", "safe", nil) == nil)

print("safehouse_manager_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed == 0 and 0 or 1)
]==]
arg[0] = (arg[0]:gsub("safehouse_manager_sim%.lua$", "claim_cards_sim.lua"))
local chunk, err = loadstring(base:sub(1, s1 - 1) .. base:sub(s2, s3 - 1) .. body, "@safehouse_manager_sim")
if not chunk then print("FAIL " .. tostring(err)); print("safehouse_manager_sim: 1 checks, 1 failed"); os.exit(1) end
chunk()
