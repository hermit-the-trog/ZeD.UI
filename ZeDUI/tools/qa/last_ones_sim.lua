-- ZeDUI/tools/qa/last_ones_sim.lua  (1.2, Dec 12 2026, Build): Last Ones Standing's screen for how the world starts,
-- over ZeD's main menu (ModSupport/LastOnesStanding1993.lua), no game running.
-- MM.redirect, MM.toVanilla and MM.handOver are ZeD_MainMenu.lua's own text; the game's screens and the mod are
-- stand-ins written here to their shape.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/last_ones_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]last_ones_sim%.lua$", "")
local DIR = ROOT .. "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, d)
    checks = checks + 1
    if not ok then failed = failed + 1; io.write("FAIL " .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "") .. "\n") end
end
local realPrint = print
print = function() end
function require() end
local ACTIVE, CLIENT = {}, false
function getActivatedMods() return { size = function() return #ACTIVE end, get = function(_, i) return ACTIVE[i + 1] end } end
function isClient() return CLIENT end
local f = assert(io.open(DIR .. "ZeD_MainMenu.lua", "rb")); local src = f:read("*a"):gsub("\r\n", "\n"); f:close()
local function cut(from) local a = assert(src:find(from, 1, true), from); local b = src:find("\nend\n", a, true); return src:sub(a, b + 4) end

local MENU
local function screen()
    local s = { vis = false }
    function s:setVisible(v) self.vis = v end
    function s:getIsVisible() return self.vis end
    function s:isVisible() return self.vis end
    return s
end
-- one main menu: late = the mod's files come after ZeD's; handmade = people to make by hand
local function fresh(mods, late, handmade)
    ACTIVE, CLIENT, MENU = mods, false, {}
    MENU = { createWorld = true, inGame = false, bottomPanel = screen(), sandOptions = screen(), charCreationProfession = screen(), charCreationMain = screen(), spawn = screen() }
    MENU.bottomPanel.vis = true
    MainScreen = { instance = MENU }
    MapSpawnSelect = { instance = MENU.spawn }
    local entered = {}
    Events = { OnMainMenuEnter = { Add = function(fn) entered[#entered + 1] = fn end } }
    local MM = { ctx = {}, root = {}, view = "spawn", given = 0, shown = {} }
    ZeD = { MainMenu = MM, GameCall = { call = function(t, fn, args, o) fn(t, o and o.fields); if o and o.done then o.done() end end } }
    MM.showView = function(v) MM.view = v; MM.shown[#MM.shown + 1] = v; MENU.bottomPanel.vis = true end
    MM.activeWindow = function() return { returnParts = function() MM.given = MM.given + 1 end } end
    local fn = assert(loadstring(cut("function MM.redirect(") .. cut("function MM.toVanilla(") .. cut("function MM.handOver(")))
    setfenv(fn, setmetatable({ MM = MM, ms = function() return MENU end }, { __index = _G }))
    fn()
    MM.redirect(MENU.sandOptions, "sandbox"); MM.redirect(MENU.charCreationProfession, "traits")
    MM.redirect(MENU.charCreationMain, "looks"); MM.redirect(MENU.spawn, "spawn")
    -- the game's Next: on to the sandbox, or to character creation
    MENU.sandbox = true
    MapSpawnSelect.clickNext = function() (MENU.sandbox and MENU.sandOptions or MENU.charCreationProfession):setVisible(true) end
    ZeD_MMSpawn = { next = function() MM.toVanilla(); ZeD.GameCall.call(MENU.spawn, MapSpawnSelect.clickNext) end }
    local function mod()
        local Ss = { panel = screen() }
        LastOnesStanding = { ScenarioScreen = Ss }
        local orig = MapSpawnSelect.clickNext
        function MapSpawnSelect.clickNext(s)
            orig(s)
            if MENU.inGame or not MENU.createWorld or isClient() then return end
            local nx = MENU.sandOptions:getIsVisible() and MENU.sandOptions or (MENU.charCreationProfession:getIsVisible() and MENU.charCreationProfession) or nil
            if not nx then return end
            nx:setVisible(false)
            Ss.show(nx)
        end
        function Ss.show(nx) Ss.nx, Ss.shown = nx or Ss.nx, true; Ss.panel.vis = true end
        function Ss.onNext() Ss.panel.vis = false; Ss.nx:setVisible(true) end
        function Ss.onBack() Ss.panel.vis = false; Ss.shown = false; MENU.spawn:setVisible(true) end
        local hd = screen()
        MENU.charCreationMain.losHeader = hd
        -- character creation's Play: each person to make first, then the game
        MENU.round = 0
        function MENU.charCreationMain:press()
            if MENU.round < (handmade or 0) then
                MENU.round = MENU.round + 1
                self:setVisible(false); hd.vis = true; MENU.charCreationProfession:setVisible(true)
            else hd.vis = false; self:setVisible(false); MENU.played = true end
        end
        function MENU.charCreationProfession:back() hd.vis = false; MENU.round = 0; self:setVisible(false); MENU.charCreationMain:setVisible(true) end
    end
    LastOnesStanding = nil
    if mods[1] and not late then mod() end
    assert(loadfile(DIR .. "ModSupport/LastOnesStanding1993.lua"))()
    if mods[1] and late then mod() end
    for _, e in ipairs(entered) do e() end
    return MM, LastOnesStanding and LastOnesStanding.ScenarioScreen
end
local function ids() return { "\\LastOnesStanding1993" } end

do
    local MM = fresh({})
    check("no mod: the pass is not touched", MM.redirectPass == nil)
    ZeD_MMSpawn:next()
    check("no mod: on to ZeD's Sandbox", MM.view == "sandbox" and not MENU.sandOptions.vis)
end
for _, late in ipairs({ false, true }) do
    local n = late and "the mod loading after ZeD: " or "the mod loading first: "
    local MM, Ss = fresh(ids(), late)
    ZeD_MMSpawn:next()
    check(n .. "its screen is up, alone", Ss.panel.vis and not MENU.sandOptions.vis and not MENU.bottomPanel.vis and #MM.shown == 0)
    Ss.onNext()
    check(n .. "its Next: ZeD's Sandbox", MM.view == "sandbox" and MENU.bottomPanel.vis and not MENU.sandOptions.vis and not Ss.panel.vis)
    MENU.charCreationProfession:setVisible(true)
    check(n .. "then ZeD's Traits", MM.view == "traits" and not MENU.charCreationProfession.vis)
    -- Traits' Back: the game goes to the spawn list, then the mod puts its screen over it
    MENU.spawn:setVisible(true); MENU.spawn:setVisible(false); Ss.show()
    check(n .. "back to its screen: the desk steps aside", Ss.panel.vis and not MENU.bottomPanel.vis)
    Ss.onBack()
    check(n .. "its Back: ZeD's Spawn", MM.view == "spawn" and MENU.bottomPanel.vis and not Ss.panel.vis)
    MENU.sandbox = false
    ZeD_MMSpawn:next()
    check(n .. "Next again: up again, before the job this time", Ss.panel.vis and not MENU.charCreationProfession.vis)
    Ss.onNext()
    check(n .. "and on to ZeD's Traits", MM.view == "traits")
end
do
    local MM, Ss = fresh(ids(), false, 2)
    ZeD_MMSpawn:next(); Ss.onNext()
    MENU.charCreationMain:setVisible(true)
    check("made by hand: his own character on ZeD's Looks", MM.view == "looks" and not MENU.charCreationMain.vis)
    MM.handOver(MENU.charCreationMain, MENU.charCreationMain.press, { internal = "NEXT" })
    check("the first person: the game's own job screen, the desk aside", MENU.charCreationProfession.vis and not MENU.bottomPanel.vis)
    check("the figure given back to the game's screen", MM.given > 0)
    MENU.charCreationProfession:setVisible(false); MENU.charCreationMain:setVisible(true)
    check("and the game's own looks screen", MENU.charCreationMain.vis and not MENU.bottomPanel.vis)
    MENU.charCreationMain:press()
    check("the second one the same", MENU.charCreationProfession.vis and MENU.round == 2)
    MENU.charCreationProfession:back()
    check("Back out of it: his own character, on ZeD's Looks", MM.view == "looks" and MENU.bottomPanel.vis and not MENU.charCreationMain.vis)
    for _ = 1, 3 do MENU.charCreationMain:press() end
    check("all made: the game starts", MENU.played == true)
end
do
    local MM, Ss = fresh(ids())
    CLIENT = true
    ZeD_MMSpawn:next()
    check("on a server: ZeD's next window, no screen of the mod's", MM.view == "sandbox" and not Ss.panel.vis)
    MM, Ss = fresh(ids())
    MM.respawn = {}
    ZeD_MMSpawn:next()
    check("after a death: left alone", not Ss.panel.vis and MM.view == "sandbox")
    MM, Ss = fresh(ids())
    MM.view = "load"
    MENU.sandOptions:setVisible(true)
    check("the Sandbox asked for from elsewhere: ZeD's", MM.view == "sandbox" and not Ss.panel.vis)
    LastOnesStanding = nil
    MM.view = "spawn"
    MapSpawnSelect.clickNext = function() MENU.sandOptions:setVisible(true) end
    ZeD_MMSpawn:next()
    check("the mod's files failed: ZeD's Sandbox, not an empty screen", MM.view == "sandbox" and not MENU.sandOptions.vis)
end
io.write("last_ones_sim: " .. checks .. " checks, " .. failed .. " failed\n")
os.exit(failed == 0 and 0 or 1)
