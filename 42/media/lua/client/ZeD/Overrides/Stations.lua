-- ZeD-UI/42/media/lua/client/ZeD/Overrides/Stations.lua
-- ============================================================================
-- STATION + CRAFTING WINDOW HOOKS (override, client)
-- Every vanilla way into a crafting surface lands in the World window:
--   * ISEntityUI.OpenWindow        — the station option in the world
--     right-click menu, the controller Interact prompt, clicking a big
--     multi-tile station: Craft tab bound to that bench or drying rack, or
--     any other station in the general view (StationGeneral.lua).
--   * ISOvenUITimedAction:perform  — "Stove settings" on an oven or a
--     microwave: Craft tab bound to the appliance.
--   * ISEntityUI.OpenHandcraftWindow — the crafting key, "craft with this
--     item", recipes in books and magazines: Craft tab, recipe selected.
--   * ISEntityUI.OpenBuildWindow   — the build key and build entries: Build
--     tab, recipe selected.
-- The vanilla windows never show. Vanilla runs only when ZeD declines (no
-- World window, or an entity that is not a station ZeD draws), and every time
-- while safe mode is on (SafeMode.lua). The hooks sit behind _zed*Hooked
-- flags, so a Lua reload never wraps the wrapper.
-- ============================================================================

require "ZeD/SafeMode"
require "ZeD/Stations"

local ST = ZeD.Stations

-- Select a recipe and / or prefill the search in a CraftingCore tab once its
-- state exists (the tab creates it on its first frame). pn: the player whose window opened the tab.
local function focusRecipe(stateKey, searchKey, recipe, itemString, pn)
    local name = nil
    if recipe and recipe.getName then name = recipe:getName() end
    local text = nil
    if itemString and itemString ~= "" then
        local full = string.gsub(itemString, "^!", "")
        local sm = getScriptManager and getScriptManager()
        local sc = sm and sm:FindItem(full)
        text = (sc and sc:getDisplayName()) or full
    end
    if not name and not text then return end
    local function apply()
        local win = ZeD_WorldWindow and ZeD_WorldWindow.getWindow and ZeD_WorldWindow.getWindow(pn)
        local state = win and win[stateKey]
        if not state then return false end
        if text then
            state.activeCat = "all" -- an item's Craft starts from every category, as a recipe open does (QA K1-10)
            local f = win[searchKey]
            if f and f.input then f.input:setText(text) end
            state.search = text
            state.filterDirty = true
        end
        if name then
            -- the card is the list's picked row: the list's category and an old search step aside, so the
            -- recipe's row shows (Show never hides the open card's recipe); a list that left it out closes
            -- the card (CraftingCore.refilter)
            state.activeCat = "all"
            if not text then
                local f = win[searchKey]
                if f and f.input then f.input:setText("") end
                state.search = ""
            end
            ZeD.CraftingCore.openCraft(state, name)
            state.filterDirty = true
        end
        return true
    end
    if not apply() then
        local tries = 0
        local function tick()
            tries = tries + 1
            if apply() or tries >= 30 then Events.OnTick.Remove(tick) end
        end
        Events.OnTick.Add(tick)
    end
end

-- A station whose script names a window its mod wrote (3D Gun Racks' slots, a beehive's frames and queen): what it
-- does is in that window, so it opens as the mod has it.
-- (or names the function that opens it, which the game asks for first: QA's hunt c50-B7, Dec 22 2026)
local function modsOwnWindow(entity)
    local f = ISEntityUI.GetCustomOpenWindowFunc and ISEntityUI.GetCustomOpenWindowFunc(entity)
    if f and f ~= ISEntityUI.OpenWindow then return true end
    if not ISEntityUI.GetWindowClass then return false end
    local w = ISEntityUI.GetWindowClass(entity)
    return w ~= nil and w ~= ISEntityWindow and w ~= ISEntityTabWindow and w ~= ISBaseEntityWindow
end

local function apply()
    if not ISEntityUI then return end

    -- Station windows (benches, drying racks)
    if not ISEntityUI._zedStationsHooked then
        ISEntityUI._zedStationsHooked = true

        local origOpenWindow = ISEntityUI.OpenWindow
        ISEntityUI.OpenWindow = function(player, entity)
            if ZeD.Safe.on() then return origOpenWindow(player, entity) end   -- safe mode: vanilla's window
            local ok, handled = pcall(function()
                if not (player and entity) then return false end
                if not ISEntityUI.CanOpenWindowFor(player, entity) then return false end
                if modsOwnWindow(entity) then return false end
                -- (a station ZeD has no view of its own for opens the general one)
                local kind = ST.classify(ST.call(entity, "getMasterObject") or entity, true)
                if not ST.isEntityKind(kind) then return false end
                return ST.open(player, entity, true)
            end)
            if ok and handled then return end
            if not ok then print("[ZeD] Stations: OpenWindow route failed: " .. tostring(handled)) end
            return origOpenWindow(player, entity)
        end

        -- The crafting key, the controller wheel, "craft" entries in item menus
        -- and recipe books. A plain open (no recipe, no item) toggles like the
        -- vanilla key does.
        -- (Nov 14 2026, punch list 233: a station opened from the world on a controller (the A prompt "Coffee Machine",
        -- a menu's open option) showed its tab but left the pad outside the window. The World window takes the pad,
        -- on the tab's first stop, when the tab is up and nothing else holds the pad.)
        local function padTake(pn, plain)
            if not (JoypadState and JoypadState.players and JoypadState.players[pn + 1]) then return end
            local F = ZeD.Input and ZeD.Input.Focus
            local win = ZeD_WorldWindow.getWindow and ZeD_WorldWindow.getWindow(pn)
            if not (F and win and win:isVisible()) then return end
            if F.modalUp and F.modalUp(pn) then return end
            if F.getFocusedWindow(pn) ~= win then F.claimFocus(win) end
            if plain and F.focusSoon then F.focusSoon(win, "worldTabContent", function() return true end, 1) end   -- (a recipe asked for: focusRecipe lands on it)
        end
        local origHandcraft = ISEntityUI.OpenHandcraftWindow
        ISEntityUI.OpenHandcraftWindow = function(player, isoObject, queryOverride, ignoreFindSurface, recipe, itemString)
            if ZeD.Safe.on() then return origHandcraft(player, isoObject, queryOverride, ignoreFindSurface, recipe, itemString) end
            local ok, handled = pcall(function()
                if not player then return false end
                local cur = ST.current(player)
                if recipe and cur and not (cur.kind == "bench" and ST.recipeSet(cur)[recipe:getName()]) then
                    ST.unbind(player)
                end
                local plain = (recipe == nil) and (itemString == nil or itemString == "")
                if not (ZeD_WorldWindow and ZeD_WorldWindow.openTab) then return false end
                if not ZeD_WorldWindow.openTab(player:getPlayerNum(), "craft", plain) then return false end
                padTake(player:getPlayerNum(), plain)
                focusRecipe("_craftState", "_craftSearch", recipe, itemString, player:getPlayerNum())
                return true
            end)
            if ok and handled then return end
            if not ok then print("[ZeD] Stations: OpenHandcraftWindow route failed: " .. tostring(handled)) end
            return origHandcraft(player, isoObject, queryOverride, ignoreFindSurface, recipe, itemString)
        end

        local origBuild = ISEntityUI.OpenBuildWindow
        ISEntityUI.OpenBuildWindow = function(player, isoObject, queryOverride, ignoreFindSurface, recipe, itemString)
            if ZeD.Safe.on() then return origBuild(player, isoObject, queryOverride, ignoreFindSurface, recipe, itemString) end
            local ok, handled = pcall(function()
                if not player then return false end
                local plain = (recipe == nil) and (itemString == nil or itemString == "")
                if not (ZeD_WorldWindow and ZeD_WorldWindow.openTab) then return false end
                if not ZeD_WorldWindow.openTab(player:getPlayerNum(), "build", plain) then return false end
                -- (a mod that looks for the game's window afterwards finds none, rather than an error: Functional Gutters)
                if ISEntityUI.EnsurePlayers then ISEntityUI.EnsurePlayers() end
                padTake(player:getPlayerNum(), plain)
                focusRecipe("_buildState", "_buildSearch", recipe, itemString, player:getPlayerNum())
                return true
            end)
            if ok and handled then return end
            if not ok then print("[ZeD] Stations: OpenBuildWindow route failed: " .. tostring(handled)) end
            return origBuild(player, isoObject, queryOverride, ignoreFindSurface, recipe, itemString)
        end
    end

    -- Oven and microwave settings
    if ISOvenUITimedAction and not ISOvenUITimedAction._zedHooked then
        ISOvenUITimedAction._zedHooked = true
        local origPerform = ISOvenUITimedAction.perform
        function ISOvenUITimedAction:perform()
            if ZeD.Safe.on() then return origPerform(self) end
            local obj = self.mcwave or self.stove
            -- (Nov 15 2026, pop-outs: with faces on, Stove settings pops the face out beside the player (FacePop.lua);
            -- faces off: the Craft tab, as before)
            local ok, handled = pcall(function()
                if ZeD.FacePop and ZeD.FacePop.open(self.character, obj) then return true end
                return ST.open(self.character, obj)
            end)
            if ok and handled then
                ISBaseTimedAction.perform(self)
                return
            end
            if not ok then print("[ZeD] Stations: oven route failed: " .. tostring(handled)) end
            return origPerform(self)
        end
    end


    -- (KISS #58: Turn on only turns the stove on; the panel opens from Stove settings (above) and the gears picture. Punch list 208 hooks removed.)
    print("[ZeD] Overrides/Stations: station, oven, crafting and build windows routed to the World window")
end

if Events and Events.OnGameBoot then Events.OnGameBoot.Add(apply) end
apply()
