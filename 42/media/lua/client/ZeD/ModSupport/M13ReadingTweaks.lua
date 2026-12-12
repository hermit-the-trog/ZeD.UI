-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/M13ReadingTweaks.lua
-- ============================================================================
-- SUPPORT FOR M-13'S READING TWEAKS (mod id M13ReadingTweaks, Workshop 2776874515).
-- Client.
--
-- The mod's reading blur, sitting on the ground and getting in a car while
-- reading all work under ZeD as they are. Its Rest does not: picked from the
-- right-click menu while reading, the mod stops the book, walks to the seat,
-- sits and reads on. It catches that pick in the game's own menu's click
-- (ISContextMenu.onMouseUp), and ZeD's menu runs a row itself (def.onFire,
-- ContextMenuRegistry), so under ZeD the game's Rest ran alone and the book
-- just stopped.
--
-- This file wraps the run of a Rest row while a book is being read: it hands
-- the pick to the game's menu click, which the mod has wrapped, as the one row
-- of a menu the pointer is on. The mod then does what it does in the game's
-- own menu (its local request, the stop, the walk, the read after resting).
-- Not reading, or Rest disabled: the row runs as always.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "M13ReadingTweaks"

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

require "ZeD/ContextMenuRegistry"

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = {}
ZeD.ModSupport.M13ReadingTweaks = S

-- True while this player's first queued action is reading a book (the mod's own test).
function S.reading(playerObj)
    local q = playerObj and ISTimedActionQueue and ISTimedActionQueue.getTimedActionQueue(playerObj)
    local cur = q and q.queue and q.queue[1]
    return cur ~= nil and cur.Type == "ISReadABook" and cur.item ~= nil
end

-- The game's menu, as far as the mod's click reads it: one row, the pointer on
-- it, no scrolling, shown. Closing it closes nothing (ZeD's menu closes itself).
local function oneRowMenu(option, playerNum)
    return {
        player = playerNum,
        mouseOver = 1,
        options = { option },
        padTopBottom = 0,
        scrollIndicatorHgt = 0,
        getScrollHeight = function() return 0 end,
        getScrollAreaHeight = function() return 0 end,
        getYScroll = function() return 0 end,
        getIsVisible = function() return true end,
        closeAll = function() end,
    }
end
S._oneRowMenu = oneRowMenu   -- (the sim's way in)

--- The row's touch: a Rest row runs through the mod's click while reading.
function S.decorate(def, option, vanillaMenu)
    if not (option and option.onSelect) then return end
    if option.name ~= getText("ContextMenu_Rest") then return end
    local fire = def.onFire
    if type(fire) ~= "function" then return end
    def.onFire = function(target, ...)
        local pn = vanillaMenu and vanillaMenu.player
        local playerObj = type(pn) == "number" and getSpecificPlayer(pn) or nil
        local click = ISContextMenu and ISContextMenu.onMouseUp
        if not (playerObj and type(click) == "function" and not option.notAvailable and not option.isDisabled
                and S.reading(playerObj)) then
            return fire(target, ...)
        end
        -- (the row handed over is a copy whose run notes that it ran: a click that fails part way is retried with
        -- ZeD's own run only when nothing ran and the book is still open, so Rest is never queued twice)
        local ran = false
        local row = {}
        for k, v in pairs(option) do row[k] = v end
        row.onSelect = function(...) ran = true; return option.onSelect(...) end
        local ok, err = pcall(click, oneRowMenu(row, pn), 0, 0)
        if not ok then
            print("[ZeD] M13ReadingTweaks: the mod's Rest failed: " .. tostring(err))
            if not ran and S.reading(playerObj) then return fire(target, ...) end
        end
    end
end

ZeD.ContextMenu.addDecorator(MOD_ID, S.decorate)
