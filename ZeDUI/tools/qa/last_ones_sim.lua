-- ZeDUI/tools/qa/last_ones_sim.lua  (1.2, Dec 12 2026, Build): Last Ones Standing's screen for how the world starts,
-- over ZeD's main menu (ModSupport/LastOnesStanding1993.lua), no game running.
-- (Dec 22 2026: the mod's version for 42.23 too, which looks at the game's screens each time the menu is drawn and puts its
-- step for the hand-made people on the game's Play button.)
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
local FRAMES, QUEUE, DRAWN, RAN = {}, {}, {}, {}
-- (one picture of the menu: what the game was asked to run runs every third one, then what looks at the screens, then the drawing)
local tick = 0
local function frame(n)
    for _ = 1, n or 1 do
        tick = tick + 1
        if tick % 3 == 0 then local q = QUEUE; QUEUE = {}; for _, go in ipairs(q) do go() end end
        for _, fn in ipairs(FRAMES) do fn() end
        for name, s in pairs({ map = MENU.spawn, sandbox = MENU.sandOptions, prof = MENU.charCreationProfession, looks = MENU.charCreationMain }) do
            if s.vis then DRAWN[name] = (DRAWN[name] or 0) + 1 end
        end
    end
end
local function fresh(mods, late, handmade, now)
    ACTIVE, CLIENT, MENU = mods, false, {}
    FRAMES, QUEUE, DRAWN, RAN = {}, {}, {}, {}
    MENU = { createWorld = true, inGame = false, bottomPanel = screen(), sandOptions = screen(), charCreationProfession = screen(), charCreationMain = screen(), spawn = screen() }
    MENU.bottomPanel.vis = true
    MainScreen = { instance = MENU }
    MapSpawnSelect = { instance = MENU.spawn }
    local entered = {}
    Events = { OnMainMenuEnter = { Add = function(fn) entered[#entered + 1] = fn end }, OnPreUIDraw = { Add = function(fn) FRAMES[#FRAMES + 1] = fn end } }
    local MM = { ctx = {}, root = {}, view = "spawn", given = 0, shown = {} }
    ZeD = { MainMenu = MM, GameCall = { call = function(t, fn, args, o)
        local function go() RAN[#RAN + 1] = fn; fn(t, o and o.fields); if o and o.done then o.done() end end
        if now then QUEUE[#QUEUE + 1] = go else go() end
    end } }
    MM.showView = function(v) MM.view = v; MM.shown[#MM.shown + 1] = v; MENU.bottomPanel.vis = true end
    MM.activeWindow = function() return { returnParts = function() MM.given = MM.given + 1 end } end
    local fn = assert(loadstring(cut("function MM.redirect(") .. cut("function MM.toVanilla(") .. cut("function MM.handOver(")))
    setfenv(fn, setmetatable({ MM = MM, ms = function() return MENU end }, { __index = _G }))
    fn()
    MM.redirect(MENU.sandOptions, "sandbox"); MM.redirect(MENU.charCreationProfession, "traits")
    MM.redirect(MENU.charCreationMain, "looks"); MM.redirect(MENU.spawn, "spawn")
    -- the game's Next: on to the sandbox, or to character creation
    MENU.sandbox = true
    MapSpawnSelect.clickNext = function()
        local s = MENU.sandbox and MENU.sandOptions or MENU.charCreationProfession
        MENU.spawn:setVisible(false)
        s.previousScreen = "MapSpawnSelect"
        s:setVisible(true)
    end
    -- the game's steps on from there and back (its own buttons' clicks)
    function MENU.back(s)
        s:setVisible(false)
        if s.previousScreen == "SandboxOptionsScreen" then MENU.sandOptions:setVisible(true)
        elseif s.previousScreen == "MapSpawnSelect" then MENU.spawn:setVisible(true) end
    end
    function MENU.sandNext() MENU.sandOptions:setVisible(false); MENU.charCreationProfession.previousScreen = "SandboxOptionsScreen"; MENU.charCreationProfession:setVisible(true) end
    function MENU.profNext() MENU.charCreationProfession:setVisible(false); MENU.charCreationMain:setVisible(true) end
    function MENU.play(s) s:setVisible(false); MENU.played = true end
    MENU.charCreationMain.playButton = { title = "Play", onclick = MENU.play }
    MENU.charCreationProfession.backButton = { title = "Back", onclick = MENU.back }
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
    -- the same mod since 42.23
    local function modNow()
        local Ss = {}
        LastOnesStanding = { ScenarioScreen = Ss }
        local looks, prof = MENU.charCreationMain, MENU.charCreationProfession
        local was, toMake, making, at = nil, 0, false, 0
        looks.losHeader = screen()
        local function point(b, fn) if b.onclick ~= fn then b.losGameClick = b.onclick; b.onclick = fn end end
        local function back(b) if b.losGameClick then b.onclick = b.losGameClick; b.losGameClick = nil end end
        local function own() back(prof.backButton); looks.losHeader.vis = false; looks.playButton.title = toMake > 0 and "Next" or "Play"; making = false end
        local function drop(s) own(); s:setVisible(false); looks:setVisible(true) end
        local function round()
            looks.losHeader.vis = true
            looks.playButton.title = "Next"
            point(prof.backButton, drop)
            looks:setVisible(false); prof:setVisible(true)
        end
        local function step(s)
            if not making then making, at = true, 1; s:setVisible(false); round(); return end
            at = at + 1
            if at <= toMake then s:setVisible(false); round(); return end
            toMake = 0; own(); back(looks.playButton); MENU.made = at - 1
        end
        function Ss.show(to)
            Ss.panel = Ss.panel or screen()
            Ss.to, Ss.shown, Ss.panel.vis = to or Ss.to, true, true
        end
        function Ss.onNext()
            Ss.panel.vis = false
            toMake, making = handmade or 0, false
            if toMake > 0 then point(looks.playButton, step); looks.playButton.title = "Next" else back(looks.playButton); looks.playButton.title = "Play" end
            local s = Ss.to == "sandbox" and MENU.sandOptions or prof
            s.previousScreen = "MapSpawnSelect"; s:setVisible(true)
        end
        function Ss.onBack() Ss.panel.vis = false; Ss.shown = false; MapSpawnSelect.instance:setVisible(true) end
        Events.OnPreUIDraw.Add(function()
            local map = MapSpawnSelect.instance
            if MENU.inGame or not MENU.createWorld or isClient() or MENU.deaf then was = nil; return end
            if map:getIsVisible() then
                if was == "next" and Ss.shown then map:setVisible(false); Ss.show(); was = "ours" else was = "map" end
                return
            end
            if Ss.panel and Ss.panel:getIsVisible() then was = "ours"; return end
            local to
            if MENU.sandOptions:getIsVisible() and MENU.sandOptions.previousScreen == "MapSpawnSelect" then to = "sandbox"
            elseif prof:getIsVisible() and prof.previousScreen == "MapSpawnSelect" then to = "prof" end
            if was ~= "map" then if to then was = "next" end; return end
            was = nil
            if not to then return end
            (to == "sandbox" and MENU.sandOptions or prof):setVisible(false)
            toMake, making = 0, false
            back(looks.playButton); looks.playButton.title = "Play"
            Ss.show(to)
            was = "ours"
        end)
    end
    if now then mod = modNow end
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
-- THE MOD SINCE 42.23 ----------------------------------------------------------------------
local function up(MM) return MENU.bottomPanel.vis and MM.view or "aside" end
for _, late in ipairs({ false, true }) do
    local n = late and "42.23, the mod loading after ZeD: " or "42.23, the mod loading first: "
    local MM, Ss = fresh(ids(), late, 0, true)
    frame(5)
    ZeD_MMSpawn:next()
    frame(7)
    check(n .. "its screen is up, alone", Ss.panel and Ss.panel.vis and up(MM) == "aside" and #MM.shown == 0)
    Ss.onNext(); frame(5)
    check(n .. "its Next: ZeD's Sandbox", up(MM) == "sandbox" and not Ss.panel.vis)
    MENU.sandNext(); frame(4)
    check(n .. "then ZeD's Traits", up(MM) == "traits" and not Ss.panel.vis)
    MENU.back(MENU.charCreationProfession); frame(4)
    check(n .. "Back: ZeD's Sandbox", up(MM) == "sandbox" and not Ss.panel.vis)
    MENU.back(MENU.sandOptions); frame(4)
    check(n .. "Back again: its screen, the desk aside", Ss.panel.vis and up(MM) == "aside")
    Ss.onBack(); frame(5)
    check(n .. "its Back: ZeD's Spawn, and it stays", up(MM) == "spawn" and not Ss.panel.vis)
    MENU.sandbox = false
    ZeD_MMSpawn:next(); frame(7)
    check(n .. "Next again: up again, before the job this time", Ss.panel.vis and up(MM) == "aside")
    Ss.onNext(); frame(4)
    check(n .. "and on to ZeD's Traits", up(MM) == "traits" and not Ss.panel.vis)
    MENU.back(MENU.charCreationProfession); frame(4)
    check(n .. "Back from there: its screen", Ss.panel.vis and up(MM) == "aside")
    check(n .. "none of the game's own screens was ever drawn", next(DRAWN) == nil, next(DRAWN))
    -- the player leaves the Sandbox for the desk and starts another world: the town's map comes first
    Ss.onNext(); frame(4)
    MM.showView("newgame"); frame(3)
    MENU.spawn:setVisible(true); frame(6)
    check(n .. "another world from the desk: the town's map, not its screen", up(MM) == "spawn" and not Ss.panel.vis)
    ZeD_MMSpawn:next(); frame(7)
    check(n .. "and its screen after that town's Next", Ss.panel.vis and up(MM) == "aside")
end
do
    local MM, Ss = fresh(ids(), true, 2, true)
    local looks, prof = MENU.charCreationMain, MENU.charCreationProfession
    local function press() MM.handOver(looks, MENU.play, { internal = "NEXT" }); frame(4) end   -- (ZeD's Play: ZeD_MMLooks:play)
    frame(3); ZeD_MMSpawn:next(); frame(7); Ss.onNext(); MENU.sandNext(); MENU.profNext(); frame(3)
    check("42.23, by hand: his own character on ZeD's Looks", up(MM) == "looks" and not looks.vis)
    check("ZeD's Play has the button's word to show", looks.playButton.title == "Next")
    DRAWN = {}
    press()
    check("Play: the first person, on the game's own screens", prof.vis and up(MM) == "aside" and not MENU.played and MM.given > 0)
    MENU.profNext(); frame(3)
    check("the looks of the first person: the game's screen too", looks.vis and up(MM) == "aside")
    prof:setVisible(true); looks:setVisible(false); frame(2)
    prof.backButton.onclick(prof); frame(3)
    check("Back out of the round: his own character on ZeD's Looks", up(MM) == "looks" and not looks.vis and not prof.vis and not MENU.played)
    press(); MENU.profNext(); looks.playButton.onclick(looks); frame(2)
    check("the second person", prof.vis and up(MM) == "aside")
    MENU.profNext(); looks.playButton.onclick(looks); frame(3)
    check("all made: his own character, on ZeD's Looks again", MENU.made == 2 and up(MM) == "looks" and not looks.vis and not prof.vis)
    check("and Play says Play", looks.playButton.title == "Play" and not looks.playButton.losGameClick)
    RAN = {}
    press()
    check("Play starts the game by the game's own click alone", MENU.played == true and RAN[1] == MENU.play and #RAN == 1)
end
do
    local MM, Ss = fresh(ids(), true, 0, true)
    CLIENT = true
    ZeD_MMSpawn:next(); frame(7)
    check("42.23, on a server: ZeD's next window, no screen of the mod's", up(MM) == "sandbox" and not Ss.panel)
    MM, Ss = fresh(ids(), true, 0, true)
    MM.respawn = {}
    ZeD_MMSpawn:next(); frame(7)
    check("42.23, after a death: left alone", not Ss.panel and MM.view == "sandbox" and not MENU.spawn:getIsVisible() and not MENU.sandOptions:getIsVisible())
    MM, Ss = fresh(ids(), true, 0, true)
    frame(3); MENU.deaf = true   -- (the mod's own look at the screens is off: the game's screen that was let by)
    ZeD_MMSpawn:next(); frame(8)
    check("42.23, the mod does not take its turn: ZeD's Sandbox, not the game's", up(MM) == "sandbox" and not MENU.sandOptions.vis)
    MM, Ss = fresh(ids(), true, 0, true)
    MM.view = "load"; frame(3)
    check("42.23, another window up: none of the three counts as showing", not MENU.spawn:getIsVisible() and not MENU.sandOptions:getIsVisible() and not MENU.charCreationProfession:getIsVisible())
    MENU.inGame = true; MM.view = "spawn"
    check("42.23, in the game: none counts as showing", not MENU.spawn:getIsVisible())
end
io.write("last_ones_sim: " .. checks .. " checks, " .. failed .. " failed\n")
os.exit(failed == 0 and 0 or 1)
