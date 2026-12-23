-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/LastOnesStanding1993.lua
-- ============================================================================
-- SUPPORT FOR LAST ONES STANDING, THE 1993 SURVIVORS (mod id
-- LastOnesStanding1993, Workshop 3830310103). Client.
--
-- After the spawn town the mod has a screen of its own: how the world starts
-- (a hunting camp, a hospital visit, a police cruiser and more). It comes up
-- when the game's next screen (Sandbox or Occupation) shows after the town's
-- map. ZeD's desk takes those screens' places, so the mod saw nothing showing
-- and every world began the ordinary way.
--
--   THE SCREENS a screen of the game's whose window of ZeD's is up counts as
--               showing. Since 42.23 the mod looks at the map, the Sandbox and
--               the Occupation screens each time the menu is drawn; before that
--               it wrapped their buttons (both ways work here).
--   THE SCREEN  from ZeD's Spawn, Next lets the game's next screen show the one
--               time; the mod hides it and puts its own up, as without ZeD. Its
--               Next goes on to ZeD's Sandbox or Traits, its Back to ZeD's Spawn;
--               Back from ZeD's Sandbox or Traits brings it up again.
--   THE FAMILY  with "make them by hand" on, the mod has the player make each
--               person on the game's Occupation and character screens, under a
--               line of its own with who it is and an age. Its step is on the
--               game's Play button, which ZeD's Play then presses. Those rounds
--               run on the game's screens, as that line is on them; then ZeD's
--               come back, with the player's own character.
--
-- After a death and on a server the mod leaves the screens alone; so does this.
-- Test: ZeDUI/tools/qa/last_ones_sim.lua
-- ============================================================================

local MOD_ID = "LastOnesStanding1993"

-- Is the mod on? An id from getActivatedMods() can carry a leading backslash.
local function modOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        local id = tostring(list:get(i)):gsub("^\\", "")
        if id == MOD_ID then return true end
    end
    return false
end
if not modOn() then return end

require "ZeD/ZeD_MainMenu"
require "ZeD/ZeD_MainMenuSpawn"

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = {}
ZeD.ModSupport.LastOnesStanding1993 = S
local MM = ZeD.MainMenu

local function scenario() return LastOnesStanding and LastOnesStanding.ScenarioScreen or nil end

-- the mod's line over the character screens: up while a person is being made
local function making(m)
    local hd = m.charCreationMain and m.charCreationMain.losHeader
    return hd ~= nil and hd:getIsVisible()
end

-- A screen of the game's as the mod sees it: showing, or ZeD's window up in its place. (The map also from Spawn's Next until the
-- next screen is asked for: with neither showing in between, the mod would take the map for left.)
local function seen(screen, view)
    if not screen or screen._zedSeen then return end
    screen._zedSeen = true
    local up = screen.getIsVisible
    function screen:getIsVisible()
        if up(self) then return true end
        if MM.respawn or not MM.root or MM.view ~= view then return false end
        if S.fromSpawn then return true end   -- (only ever with Spawn's window)
        local m = MainScreen.instance
        return m ~= nil and not m.inGame and m.bottomPanel:isVisible()
    end
end

-- from the Spawn window's Next until the game's next screen is asked for (in 42.23 the game runs that step a moment later)
local baseNext = ZeD_MMSpawn.next
function ZeD_MMSpawn:next()
    S.fromSpawn = scenario() ~= nil and not MM.respawn
    return baseNext(self)
end

local prevPass = MM.redirectPass
function MM.redirectPass(screen)
    if prevPass and prevPass(screen) then return true end
    local m = MainScreen and MainScreen.instance
    if not (m and scenario()) or MM.respawn then return false end
    if screen ~= m.sandOptions and screen ~= m.charCreationProfession and screen ~= m.charCreationMain then return false end
    local from = S.fromSpawn
    S.fromSpawn = false
    if from and screen ~= m.charCreationMain and MM.view == "spawn" and m.createWorld and not m.inGame and not isClient() then
        S.letBy, S.looks = screen, 0
        return true
    end
    if screen ~= m.sandOptions and making(m) then
        S.making = true
        -- the game's screens take back what ZeD's window has of them (the figure)
        local w = MM.activeWindow()
        if w and w.returnParts then pcall(w.returnParts, w) end
        MM.toVanilla()
        return true
    end
    return false
end

-- Spawn come to from anywhere but the two screens after it is a new start: the mod's screen waits for its Next. (The mod takes
-- the map after a later screen for a step back, the only way there without ZeD's desk, and would come up before a town is picked.)
local showView = MM.showView
function MM.showView(view, joypadData)
    S.fromSpawn = false
    local Ss = view == "spawn" and MM.view ~= "sandbox" and MM.view ~= "traits" and scenario()
    if Ss then Ss.shown = false end
    return showView(view, joypadData)
end

-- people to make by hand: the mod's step is on the game's Play button (the game's own click kept beside it), so ZeD's Play presses that
local handOver = MM.handOver
function MM.handOver(screen, fn, fields)
    local b = screen and screen.playButton
    if b and b.losGameClick and b.onclick and fields and fields.internal == "NEXT" then fn = b.onclick end
    return handOver(screen, fn, fields)
end

-- After the mod's turn, each time the menu is drawn: the game's screen let by comes back as ZeD's window if the mod did not take
-- it, and the character screen does once the last person is made (the mod leaves it up with the player's own character).
local function tidy()
    if not (S.letBy or S.making) then return end
    local m = MainScreen and MainScreen.instance
    if not m or m.inGame then S.letBy, S.making = nil, nil; return end
    local one = S.letBy
    if one then
        local Ss = scenario()
        S.looks = S.looks + 1
        if not one:isVisible() or (Ss and Ss.panel and Ss.panel:isVisible()) then S.letBy = nil
        elseif S.looks > 1 then S.letBy = nil; one:setVisible(true) end
    end
    if S.making and not making(m) then
        S.making = nil
        local c = m.charCreationMain
        if c:isVisible() then
            -- (the clothes the player picked stay on: showing the game's Looks again dresses at random, so only the
            -- figure and the clothing lists are made anew, the end of the game's own randomGenericOutfit. QA's glue-1)
            local was = rawget(c, "randomGenericOutfit")
            c.randomGenericOutfit = function(s)
                s.avatarPanel:setSurvivorDesc(m.desc)
                if s:shouldShowAllOutfits() then s:initClothingDebug() else s:initClothing() end
                s:disableBtn()
            end
            pcall(c.setVisible, c, true)
            c.randomGenericOutfit = was
        end
    end
end

-- (at the menu, as the mod's files and the game's screens may come after ZeD's files)
local function setup()
    local m = MainScreen and MainScreen.instance
    if m then
        seen(MapSpawnSelect and MapSpawnSelect.instance, "spawn")
        seen(m.sandOptions, "sandbox")
        seen(m.charCreationProfession, "traits")
    end
    -- the mod's screen comes up: the desk, up again for the Spawn window, steps aside
    local Ss = scenario()
    if S.wrapped or not (Ss and Ss.show) then return end
    S.wrapped = true
    local show = Ss.show
    function Ss.show(nextScreen)
        show(nextScreen)
        if MM.root and Ss.panel and Ss.panel:getIsVisible() then MM.toVanilla() end
    end
    Events.OnPreUIDraw.Add(tidy)
end
setup()
Events.OnMainMenuEnter.Add(setup)

print("[ZeD] Last Ones Standing support loaded")
return S
