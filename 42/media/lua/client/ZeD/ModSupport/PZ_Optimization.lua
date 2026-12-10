-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/PZ_Optimization.lua
-- ============================================================================
-- SUPPORT FOR PZ OPTIMIZATION (mod id PZ_Optimization, Workshop 3805285544, by xD3I) (1.1, Dec 10 2026; a
-- player's ask). Client.
--
-- The mod is class files for the game folder, with Lua of its own that goes into the game's own media/lua/client/pzopt/
-- (loose game Lua: no mod to switch on; the Workshop item is only its installer, switched off again after). So this
-- file asks its Lua, not the mod list: its screen's class (PzoptMainMenu) and the flag its main-menu item sets once its
-- Java side answered (MainScreen.pzoptMenuItem). Without both it does nothing.
--
-- Its Lua puts a PZ OPTIMIZATION item under Options in the game's menu column (settings, the updater, uninstall, the
-- compatibility check: a whole screen over the menu). ZeD keeps that column off the screen behind its desk
-- (Overrides/MainMenu.lua), so the item could not be reached. Now:
--   * the desk's Settings menu has PZ Optimization... right under Options (as the mod put its item), "(update
--     available)" in it while the mod's updater offers one. It presses the mod's own item (its sound, its checks,
--     its UPDATE page when an update waits); its screen hides the game's column, so ZeD's desk steps aside while the
--     screen shows and comes back when it closes (B, Escape, its BACK), as for the game's own screens;
--   * its Menu framerate setting (it adds the row under the game's Framerate, on the Display page ZeD's Options
--     window reads) sits right under Framerate in ZeD's Options (Display, Screen), not under Graphics, Other. The
--     Framerate row's extra choices (500 to 300) are the game's control, so ZeD's row lists them already.
-- In a game the pause window keeps its own buttons: the mod's settings are the main menu's.
-- ZeD stores nothing.
-- ============================================================================

require "ZeD/ZeD_MainMenu"
require "ZeD/ZeD_MainMenuNotes"          -- (its Settings-menu wrap first; this one goes over it)
require "ZeD/ZeD_MainMenuOptionGroups"
require "ZeD/Tr"

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local P = {}
ZeD.ModSupport.PZOptimization = P

local MM = ZeD.MainMenu
if not MM then return end

--- Is the mod's Lua here, its item made (its Java side answered)?
function P.present()
    return type(PzoptMainMenu) == "table" and type(PzoptMainMenu.show) == "function"
        and MainScreen ~= nil and MainScreen.pzoptMenuItem == true
end

--- An update offered (the mod's updater, as its item shows it)?
function P.updateOffered()
    local ok, s = pcall(function() return getPerformance():getPzoptUpdateState() end)
    return ok and s == "available"
end

--- Open the mod's screen: its own item pressed, else its screen shown as the item does.
function P.open()
    if MM.ctx then MM.ctx.open = nil end
    local m = MainScreen and MainScreen.instance
    if not m or m.inGame or not P.present() then return false end
    local item = m.pzoptMenuOption
    local ok, err
    if item and type(item.onMouseDown) == "function" then
        ok, err = pcall(item.onMouseDown, item, 0, 0)
    else
        ok, err = pcall(PzoptMainMenu.show)
    end
    if not ok and ZeD.logOnce then ZeD.logOnce("PZ Optimization open", err) end
    return ok
end

-- The desk's Settings menu: PZ Optimization... after Options (the menu's first item)
local base = MM._pzoptMenuBase or MM.menuItems
MM._pzoptMenuBase = base
function MM.menuItems(key)
    local t = base(key)
    if key ~= "settings" or not P.present() then return t end
    local m = MainScreen and MainScreen.instance
    if m and m.inGame then return t end
    local out = {}
    for i, it in ipairs(t) do
        out[#out + 1] = it
        if i == 1 then
            out[#out + 1] = { text = ZeD.tr(P.updateOffered() and "UI_ZeD_PZOpt_MenuUpdate" or "UI_ZeD_PZOpt_Menu"), fn = P.open }
        end
    end
    return out
end

-- ZeD's Options: the mod's Menu framerate (its GameOption is named pzoptMenuFramerate) right under Framerate. Once
-- every file is in (the mod adds it to the game's Options when its Java side answers: MainOptions.pzoptMenuFramerate).
function P.placeMenuFramerate()
    if not (MainOptions and MainOptions.pzoptMenuFramerate) then return false end
    local G = MM.optionGroups
    for _, g in ipairs(G and G.GROUPS or {}) do
        for _, sec in ipairs(g.sections or {}) do
            local names = sec[2]
            if type(names) == "table" then
                local at, have = nil, false
                for i, n in ipairs(names) do
                    if n == "framerate" then at = i end
                    if n == "pzoptMenuFramerate" then have = true end
                end
                if at and not have then table.insert(names, at + 1, "pzoptMenuFramerate") end
                if at then return true end
            end
        end
    end
    return false
end
if Events and Events.OnGameBoot then Events.OnGameBoot.Add(P.placeMenuFramerate) end
