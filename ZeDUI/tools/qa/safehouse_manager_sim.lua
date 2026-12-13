-- ZeDUI/tools/qa/safehouse_manager_sim.lua  (1.2, Dec 12 2026, Build): Safehouse & Faction Manager's rules on ZeD's
-- safehouse and faction cards (ModSupport/GeneralMod.lua, C.addGuard and C.addWatch), no game running.
--   OFF      without the mod: no guard, the button reads Add player, nothing logged
--   LIMIT    Add Player counts the members and grays at the mod's limit; a press that went stale sends nothing
--   HIDDEN   the mod's hidden admins are not in the safehouse's list
--   LOG      each act goes to the mod's log, once, in its words
--   FACTION  its limit, the lock, the melee tick
--   VIP      the owner's button, the mark, the count, the server's limit, a member's view, and Highlight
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

-- VIP (the mod's own functions and its server are stood in for here: what it keeps, and what it refuses)
do
    while st.card do TC.back(win, st) end
    for i = #GS, 1, -1 do GS[i] = nil end
    local h = newSafe(10, 20, 8, 9, "Aretha")
    h.title, h.players = "Riverside Motel", { "Aretha", "Rosa", "Kade_R", "Mags_77", "tjk" }
    function h.getW(self) return self.w end
    function h.getH(self) return self.h end
    local key = h.x .. ":" .. h.y .. ":" .. h.w .. ":" .. h.h
    local DATA, ASKED, SERVER, HL = { vips = {} }, {}, true, false
    local oldMD = ModData
    ModData = { get = function(k) if k == "GeneralModData" then return DATA end end }
    GeneralMod = {
        setVip = function(who, state)
            ASKED[#ASKED + 1] = { who, state }
            if not SERVER then return true end
            DATA.vips[key] = DATA.vips[key] or {}
            local n = 0
            for _ in pairs(DATA.vips[key]) do n = n + 1 end
            if state and n >= 3 then return true end
            DATA.vips[key][who] = state or nil
            return true
        end,
        Highlight = { isEnabled = function() return HL end, toggle = function() HL = not HL end },
    }
    SandboxVars.GeneralMod = { MaxSafehouseMembers = 9, MaxVip = 5, HighlightEnabled = true, VipLabel = "" }
    K.bump(); settle()
    press("srv:tk:sum:safe"); settle()
    check("the card opens", st.card and st.card.kind == "safe", st.card and st.card.kind)
    check("none yet: the count to the server's own limit", textDrawn("VIP 0/3"))
    check("no button until a row opens", stopOf("tk:vip:Rosa") == nil)
    press("tk:m:Rosa"); draw()
    local e, own = stopOf("tk:vip:Rosa"), stopOf("tk:own:Rosa")
    check("Make VIP left of Change owner, on its line", e and own and (e.y < own.y or e.x < own.x) and textDrawn("Make VIP"), e and e.x)
    press("tk:vip:Rosa"); settle()
    check("asked once, for Rosa", #ASKED == 1 and ASKED[1][1] == "Rosa" and ASKED[1][2] == true)
    check("counted, and said", textDrawn("VIP 1/3") and ZeD.Help.last == ZeD.tr("UI_ZeD_Sfm_NowVip", "Rosa"), ZeD.Help.last)
    check("her button turns", textDrawn("Remove VIP") and not textDrawn("Make VIP"))
    DATA.vips[key].tjk, DATA.vips[key].Mags_77 = true, true
    press("tk:m:Kade_R"); settle()
    e = stopOf("tk:vip:Kade_R")
    check("full: gray, and says why", e and e.tkWhy() == ZeD.tr("UI_ZeD_Sfm_VipFull", 3), e and e.tkWhy())
    if ZEDQA_SVG then writeSvg(panel, "safehouse_vips") end
    ASKED = {}
    press("tk:vip:Kade_R")
    check("a gray one asks nothing", #ASKED == 0)
    press("tk:m:tjk"); settle()
    press("tk:vip:tjk"); settle()
    check("Remove VIP", DATA.vips[key].tjk == nil and textDrawn("VIP 2/3"))
    SERVER = false
    press("tk:vip:tjk"); settle()
    for _ = 1, 12 do tick(1000) end
    draw()
    check("no answer from the server: said", ZeD.Help.last == ZeD.tr("UI_ZeD_Cl_NoAnswer") or textDrawn("no answer") or textDrawn(ZeD.tr("UI_ZeD_Cl_NoAnswer")), ZeD.Help.last)
    SERVER = true
    SandboxVars.GeneralMod.VipLabel = "  Second in command of all  "
    K.bump(); settle()
    check("the server's own word, 20 letters", textDrawn("Second in command of 2/3"))
    SandboxVars.GeneralMod.VipLabel = "VIP"
    SandboxVars.GeneralMod.MaxVip = 2
    K.bump(); settle()
    check("the window's limit when it is the lower", textDrawn("VIP 2/2"))

    -- HIGHLIGHT
    e = stopOf("tk:border")
    local add = stopOf("tk:add")
    check("Highlight at the right of Add player's line", e and add and e.y == add.y and e.x > add.x + add.w, e and (e.x .. "," .. e.y))
    check("off: its words", e.help == ZeD.tr("UI_ZeD_Sfm_HelpHighlight"), e.help)
    press("tk:border"); settle()
    e = stopOf("tk:border")
    check("a press turns it on", HL and e.help == ZeD.tr("UI_ZeD_Sfm_HelpHighlightOn"), e.help)
    SandboxVars.GeneralMod.HighlightEnabled = false
    K.bump(); settle()
    check("a server without it: no button", stopOf("tk:border") == nil and stopOf("tk:add") ~= nil)
    SandboxVars.GeneralMod.HighlightEnabled = true

    -- a member, not the owner
    h.owner = "Rosa"
    K.bump(); settle()
    check("a member sees the VIPs and Highlight, no buttons", stopOf("tk:vip:Kade_R") == nil and stopOf("tk:add") == nil and stopOf("tk:border") ~= nil
        and textDrawn("VIP 2/2"))
    SandboxVars.GeneralMod.MaxVip = 0
    DATA.vips = {}
    K.bump(); settle()
    check("a server with no VIPs: nothing", not textDrawn("VIP"))
    GeneralMod.Highlight.isEnabled = function() error("broken") end
    local said = 0
    local op = print
    print = function(s) if tostring(s):find("GeneralMod", 1, true) then said = said + 1 end end
    K.bump(); settle(); settle()
    print = op
    check("the mod's own error: the card stands, logged once", st.card and st.card.kind == "safe" and stopOf("tk:border") == nil and said == 1, said)
    ModData = oldMD
end

print("safehouse_manager_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed == 0 and 0 or 1)
]==]
arg[0] = (arg[0]:gsub("safehouse_manager_sim%.lua$", "claim_cards_sim.lua"))
local chunk, err = loadstring(base:sub(1, s1 - 1) .. base:sub(s2, s3 - 1) .. body, "@safehouse_manager_sim")
if not chunk then print("FAIL " .. tostring(err)); print("safehouse_manager_sim: 1 checks, 1 failed"); os.exit(1) end
chunk()
