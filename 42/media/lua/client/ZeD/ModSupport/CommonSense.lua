-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/CommonSense.lua
-- ============================================================================
-- SUPPORT FOR COMMON SENSE (mod id BB_CommonSense, Workshop 2875848298; and its rework, mod id VB_CommonSense,
-- Workshop 3750253491, whose gun stats are a panel of their own beside the hand: VB_CS_GunStatsPanel).
-- Client.
--
-- The mod's gun stats (its sandbox option GunStats) are a round's picture and a
-- count on the game's left side panel, by the hand. ZeD's belt has the hand, so
-- with that option on the belt's ammo tab is on, and the mod's two draw nothing
-- and do not keep the empty panel up. In safe mode the panel and they are back.
--
-- (The 42.17 fix, BB_CommonSenseRoy, turns its gun stats off: nothing here; its
-- dash colors are known to ZeD_DashExtras.lua.)
--
-- Its warning colors on the dash are ZeD_DashExtras.lua's; its pry entries are
-- in the menus ZeD draws.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_IDS = { BB_CommonSense = true, VB_CommonSense = true }

local function modOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        local id = tostring(list:get(i)):gsub("^\\", "")
        if MOD_IDS[id] then return true end
    end
    return false
end
if not modOn() then return end

require "ISUI/ISEquippedItem"
require "ZeD/ZeD_Belt"
require "ZeD/SafeMode"

local function statsOn()
    local v = type(SandboxVars) == "table" and SandboxVars.CommonSense or nil
    return type(v) == "table" and v.GunStats == true
end
ZeD.Belt.ammoMod = statsOn

-- one of the mod's two: not there unless the game's panel is the one in use
local function hush(child)
    local seen = child.getIsVisible
    child.getIsVisible = function(self) return ZeD.Safe.on("belt") and seen(self) or false end
    for _, name in ipairs({ "prerender", "render" }) do
        local draw = child[name]
        if draw then
            child[name] = function(self) if ZeD.Safe.on("belt") then return draw(self) end end
        end
    end
end

-- the mod adds them as the panel is made: the picture 48 to the right of the hand's, then the count 40 past that
local addChild = ISEquippedItem.addChild
function ISEquippedItem:addChild(child)
    if child and self.mainHand and statsOn() then
        local x = self.mainHand:getX()
        if (child.Type == "ISImage" and child:getX() == x + 48) or (child.Type == "ISLabel" and child:getX() == x + 88) then
            hush(child)
        end
    end
    return addChild(self, child)
end

-- the rework's panel: hidden unless the game's own panel is the one in use (its update also tints the game's hand)
local function hushPanel()
    local P = VB_CS_GunStatsPanel
    if type(P) ~= "table" or P._zedHushed or type(P.update) ~= "function" then return end
    P._zedHushed = true
    local update = P.update
    function P:update()
        if ZeD.Safe.on("belt") then return update(self) end
        if self:isVisible() then self:setVisible(false) end
    end
    if P.instance then P.instance:update() end
end
hushPanel()
if Events and Events.OnGameStart then Events.OnGameStart.Add(hushPanel) end

print("[ZeD] ModSupport: Common Sense is on; its gun stats are the belt's ammo tab")
