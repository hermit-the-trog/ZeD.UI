-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/TVRadio_ReInvented.lua
-- ============================================================================
-- SUPPORT FOR TV & RADIO REINVENTED (mod id TVRadio_ReInvented, Workshop
-- 3420581050). Client.
--
-- The mod draws its own TV window with a short clip for each channel (the
-- station's, a tape's, an ad between broadcasts, static once the broadcasts are
-- over), picked by its RWMMergedTV:chooseVideo. ZeD draws its own sets, so the
-- clips never showed. Here the mod's own choice runs on a stand-in for each set
-- and its clip is ZeD's screen while the set is on (ZeD_RadioExtras.lua's
-- RX.addPicture; RtvFace.lua fits it to the screen keeping its shape). Its
-- "no signal" picture shows where the mod has no clip. Its radio pictures stay
-- out: ZeD's sets are ZeD's.
-- ============================================================================

local MOD_ID = "TVRadio_ReInvented"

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

require "ZeD/ZeD_RadioExtras"

-- [device data] = the mod's TV module, as a stand-in for that set. Past eight sets the list starts over: it would keep
-- every set shown for the session (the game's Lua has no weak tables), and no more than a few draw at one time.
local stands, standsN = {}, 0
local noSignal = nil

local function picture(dev, dd)
    local C = RWMMergedTV
    if type(C) ~= "table" or type(C.chooseVideo) ~= "function" then return nil end
    if not (dd and dd:getIsTelevision()) then return nil end
    local s = stands[dd]
    if not s then
        s = setmetatable({ device = dev, deviceData = dd }, { __index = C })
        if standsN >= 8 then stands, standsN = {}, 0 end
        stands[dd], standsN = s, standsN + 1
    end
    s:chooseVideo()
    local v = s.video
    if v then
        v:RenderFrame()
        return v
    end
    if noSignal == nil then noSignal = getTexture("media/ui/TV_and_Radio/noSignal.png") or false end
    return noSignal or nil
end

ZeD.RadioExtras.addPicture(MOD_ID, picture)
print("[ZeD] ModSupport: TV and Radio ReInvented's pictures on ZeD's TVs")
