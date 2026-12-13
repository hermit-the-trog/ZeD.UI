-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/LastOnesStanding1993.lua
-- ============================================================================
-- SUPPORT FOR LAST ONES STANDING, THE 1993 SURVIVORS (mod id
-- LastOnesStanding1993, Workshop 3830310103). Client.
--
-- After the spawn town the mod has a screen of its own: how the world starts
-- (a hunting camp, a hospital visit, a police cruiser and more). It comes up
-- when the game's next screen (Sandbox or Occupation) is showing as the town's
-- Next returns. ZeD's desk takes that screen's place, so the mod saw nothing
-- showing and every world began the ordinary way.
--
--   THE SCREEN  from ZeD's Spawn, Next lets the game's next screen show the one
--               time; the mod hides it and puts its own up, as without ZeD. Its
--               Next goes on to ZeD's Sandbox or Traits, its Back to ZeD's Spawn.
--   THE FAMILY  with "make them by hand" on, the mod has the player make each
--               person on the game's Occupation and character screens, under a
--               line of its own with who it is and an age. Those rounds run on
--               the game's screens, as that line is on them; then ZeD's come back.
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
    if from and screen ~= m.charCreationMain and MM.view == "spawn" and m.createWorld and not m.inGame and not isClient() then return true end
    if screen ~= m.sandOptions and making(m) then
        -- the game's screens take back what ZeD's window has of them (the figure)
        local w = MM.activeWindow()
        if w and w.returnParts then pcall(w.returnParts, w) end
        MM.toVanilla()
        return true
    end
    return false
end

-- back to the mod's screen from the next one: the desk, up again for the Spawn window, steps aside
local function wrapShow()
    local Ss = scenario()
    if S.wrapped or not (Ss and Ss.show) then return end
    S.wrapped = true
    local show = Ss.show
    function Ss.show(nextScreen)
        show(nextScreen)
        if MM.root and Ss.panel and Ss.panel:getIsVisible() then MM.toVanilla() end
    end
end
wrapShow()
Events.OnMainMenuEnter.Add(wrapShow)   -- (the mod's files may load after ZeD's)

print("[ZeD] Last Ones Standing support loaded")
return S
