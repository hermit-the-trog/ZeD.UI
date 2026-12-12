-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/WithinArmsReach.lua
-- ============================================================================
-- SUPPORT FOR WITHIN ARM'S REACH (mod id WithinArmsReach, Workshop 3783710943). Client.
--
-- The mod lets a player reach through an open or broken window for a thing
-- lying just the other side: it adds those things to the game's Floor as the
-- loot window fills it (OnRefreshInventoryWindowContainers, "beforeFloor"),
-- and taking one has its costs (glass in the frame cuts a bare hand, a zombie
-- on that square can catch the arm). ZeD's World window fills the same Floor
-- with its own scan, which empties it first, so the things through the window
-- never stayed in ZeD's list.
--   * After ZeD's scan the mod's own fill runs again on that Floor
--     (ZeD_WorldWindow.addFloorFill -> WithinArmsReach.injectReachableItems),
--     with its own rules: its sandbox switch, the weight limit, the window
--     open or broken, one square away. Its costs come with the take, from its
--     own wrap of the game's transfer, which ZeD's moves use.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "WithinArmsReach"

-- Is the mod switched on? getActivatedMods() is a Java list of mod ids; a
-- workshop id can carry a leading backslash, which is cut off before comparing.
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

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = {}
ZeD.ModSupport.WithinArmsReach = S

--- The mod's fill on ZeD's Floor (looked up when used: its file can load after ours).
function S.fill(playerObj, floorC)
    local W = WithinArmsReach
    if not (W and type(W.injectReachableItems) == "function" and playerObj) then return end
    -- (its fill takes a loot page: the player's number, not the character side; the Floor it reads is the game's,
    -- the one ZeD fills)
    W.injectReachableItems({ player = playerObj:getPlayerNum(), onCharacter = false })
end

function S.setup()
    if ZeD_WorldWindow and ZeD_WorldWindow.addFloorFill then ZeD_WorldWindow.addFloorFill(MOD_ID, S.fill) end
end
if Events and Events.OnGameStart then Events.OnGameStart.Add(S.setup) end
