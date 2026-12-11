-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/Viewpoint.lua
-- ============================================================================
-- SUPPORT FOR PROJECT VIEWPOINT (mod id Viewpoint, Workshop 3809306528: a Java mod on ZombieBuddy). Client.
--
-- In Viewpoint's 3D view the mouse turns the camera. Viewpoint hands the pointer back while one of the game's windows
-- from its own list is on the screen (its jar's GamePopups: the Character window, the map, the radio, the prompts and
-- the rest), told by the window's class name (Type). ZeD's windows stand where those were under names of their own,
-- so the mouse went on turning the camera over them. While a ZeD window is open (any ZeD_Window; the chat aside, as
-- the game's chat is not on the list either) a marker carrying a name from that list stands on the screen: no size,
-- nothing drawn, nothing to click. Closing the last one gives the mouse back to the camera, as closing the game's
-- window does. Viewpoint's own pointer key works as before.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- Test: ZeDUI/tools/qa/viewpoint_sim.lua
-- ============================================================================

local MOD_ID = "Viewpoint"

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

require "ISUI/ISUIElement"
require "ZeD/Organisms"

ZeD = ZeD or {}
ZeD.Viewpoint = ZeD.Viewpoint or {}
local V = ZeD.Viewpoint

local EVERY_MS = 100
local FAILS = 3

-- (only the name counts, and only to Viewpoint: no code of the game's or ZeD's looks for one by it)
V.Marker = V.Marker or ISUIElement:derive("ISAlarmClockDialog")

local marker, shown, nextAt, fails = nil, false, 0, 0

-- one of ZeD's windows, by its class
local function zedWindow(t)
    local c = getmetatable(t)
    for _ = 1, 8 do
        if c == nil or c == ZeD_ChatWindow then return false end
        if c == ZeD_Window then return true end
        c = getmetatable(c)
    end
    return false
end

--- Whether a ZeD window is open, read from the screen's own list.
function V.zedWindowUp()
    local uis = UIManager.getUI()
    for i = 0, uis:size() - 1 do
        local el = uis:get(i)
        if el:isVisible() then
            local t = el:getTable()
            if type(t) == "table" and zedWindow(t) then return true end
        end
    end
    return false
end

local function show(up)
    if up == shown then return end
    shown = up
    if up then
        marker = marker or V.Marker:new(0, 0, 0, 0)
        marker:addToUIManager()
        marker:setVisible(true)
    elseif marker then
        marker:removeFromUIManager()
    end
end

function V.tick()
    if fails >= FAILS or Viewpoint == nil then return end
    local now = getTimestampMs()
    if now < nextAt then return end
    nextAt = now + EVERY_MS
    local ok, err = pcall(function() show(V.zedWindowUp()) end)
    if ok then return end
    fails = fails + 1
    if fails == 1 then print("[ZeD] Viewpoint: " .. tostring(err)) end
    if fails >= FAILS then pcall(show, false) end
end

Events.OnTick.Add(V.tick)
