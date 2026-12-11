-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/WhatCanICraft.lua
-- ============================================================================
-- SUPPORT FOR WHAT CAN I CRAFT? (mod id WhatCanICraft, Workshop 3390169945).
-- Client.
--
-- The mod's menu row opens the game's crafting window and then reaches into it.
-- ZeD opens its Craft tab in that window's place, so the row errored. It opens
-- the Craft tab with the thing's name in the search instead. In safe mode the
-- game's window is back and the row is the mod's own again.
-- ============================================================================

-- (at the game's start: the mod's file may load after this one; the row asks
-- for WhatCanICraft.showRecipes each time a menu opens)
Events.OnGameStart.Add(function()
    local W = WhatCanICraft
    if type(W) ~= "table" or type(W.showRecipes) ~= "function" or W._zed then return end
    W._zed = true
    local orig = W.showRecipes
    W.showRecipes = function(item, playerIndex)
        if ZeD.Safe.on() then return orig(item, playerIndex) end
        ISEntityUI.OpenHandcraftWindow(getSpecificPlayer(playerIndex), nil, "*", nil, nil, item:getFullType())
    end
end)
