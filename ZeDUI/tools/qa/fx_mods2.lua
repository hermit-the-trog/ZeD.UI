-- ZeDUI/tools/qa/fx_mods2.lua  (Dec 22 2026, QA; tag fx_mods2)
--
-- IN GAME, single player, save ZeD-QA, after zedqa_prelude.lua and rt_kit.lua, with the mods of fx_mods_list2.txt on
-- (NeatUI Framework, Neat Crafting, The Shortcut): the finding glue-3 of read_of_fixes.md, and nothing else. Neat
-- Crafting opens its own crafting window in place of the game's and of ZeD's Craft tab, so it cannot be on with the
-- mods of fx_mods_list.txt: there a slot of The Shortcut has to open ZeD's Craft tab (line 68).
--
-- It opens Neat Crafting's window, takes a recipe from the far end of its list, closes the window, right-clicks a slot
-- of The Shortcut that holds the recipe, and looks where the recipe's row stands in the list. The slot is made here
-- and is not on the player's bar. The window is closed again; Neat Crafting then writes its own file (the window's
-- place and size), as it does each time a player closes it.
--
-- Load: zedqa_prelude.lua, rt_kit.lua, then this file. About ten seconds; one picture.

if not RT then error("fx_mods2: rt_kit.lua first") end
local Q = RT.make("fx_mods2")
Q.maxMs = 60000
Q.maySkip = { "glue-3 a recipe's slot with Neat Crafting" }

local p, pn = RT.p, RT.pn
local on, target, far = false, nil, nil

local function modOn(id)
    local list = getActivatedMods()
    for i = 0, list:size() - 1 do
        local m = tostring(list:get(i)):gsub("^\\", "")
        if m == id then return true end
    end
    return false
end

-- Neat Crafting's window while it is up (it stands in the game's own place for the crafting window)
local function window()
    local d = ISEntityUI.players and ISEntityUI.players[pn]
    local h = d and d.windows and d.windows["HandcraftWindow"]
    local w = h and h.instance or nil
    return w and w.HandCraftPanel and w or nil
end
-- its list: the rows and the view they are drawn in, nil before both are there
local function list(w)
    local l = w and w.HandCraftPanel.recipeListPanel
    if not (l and l.currentScrollView and l.filteredRecipes) then return nil end
    return l.filteredRecipes, l.currentScrollView
end
-- where row i stands in the view, the scroll taken off, as the view itself places it (a list, or a grid of pictures)
local function rowTop(v, i)
    if v.axisCount and v.axisCount > 0 then
        local _, y = v:getItemPosition(i)
        return y
    end
    return v.padding + (i - 1) * (v.itemHeight + v.padding) - v.scrollOffset
end
local function inView(v, y) return y >= -2 and y + v.itemHeight <= v.height + 2 end
local function whole(n) return tostring(math.floor((n or 0) + 0.5)) end
local function close()
    local w = window()
    if w then w:close() end
end

-- Neat Crafting's window opened, as the crafting key opens it
Q.step(120, function()
    for _, id in ipairs({ "NeatUI_Framework", "Neat_Crafting", "TheShortcut" }) do
        if not modOn(id) then Q.skip("glue-3 a recipe's slot with Neat Crafting", "the mod " .. id .. " is not on"); return end
    end
    -- (a tick in Neat Crafting's options, on by default. Switched off, the slot opens ZeD's tab and there is no such list)
    local neat = ISEntityUI._NC_new_OpenHandcraftWindow
    if not Q.check(neat ~= nil and ISEntityUI.OpenHandcraftWindow == neat, "glue-3 set-up: Neat Crafting's own window is the one in play",
        "its opener " .. tostring(neat) .. ", the one in play " .. tostring(ISEntityUI.OpenHandcraftWindow)) then return end
    -- (the stable line has no support for The Shortcut: the mod's own way runs there, and finds the row)
    local N = type(TS_MenuNavigation) == "table" and TS_MenuNavigation or nil
    on = Q.check(N ~= nil and ShortcutRecipeSlot ~= nil and not ZeD.Safe.on() and (ZeD.DrawTape == nil or N._zedOpen ~= nil),
        "glue-3 set-up: The Shortcut's slots are there, on 1.2 with ZeD's support",
        tostring(ShortcutRecipeSlot) .. ", support " .. tostring(N and N._zedOpen))
    if on then ISEntityUI.OpenHandcraftWindow(p, nil) end
end)
-- the last recipe of the whole list: its row is thousands of pixels down
Q.waitFor(25, 300, function()
    if not on then return true end
    local rows = list(window())
    return rows ~= nil and #rows > 0
end, function()
    if not on then return end
    local rows, v = list(window())
    local n, y = 0, 0
    if rows then
        for i = #rows, 1, -1 do
            local e = rows[i]
            -- (not one inside a group: a new window opens with its groups closed)
            if type(e) == "table" and e.entryType == "recipe" and e.recipe and (e.depth or 0) == 0 then
                target, n, y = e.recipe, i, rowTop(v, i)
                break
            end
        end
    end
    on = Q.check(target ~= nil and y > v.height * 2, "glue-3 set-up: a recipe far down Neat Crafting's list is found",
        "row " .. n .. " of " .. (rows and #rows or 0) .. ", " .. whole(y) .. " px down, the list is " .. whole(v and v.height) .. " px high")
    far = y
    close()
end)
-- the slot, right-clicked
Q.step(10, function()
    if not on then return end
    on = Q.check(window() == nil, "glue-3 set-up: the window is closed again", nil)
    if not on then return end
    local slot = ShortcutRecipeSlot:new(0, 0, 40, 40, 1)
    slot.recipe = target
    slot:onRightMouseUp(5, 5)
end)
Q.waitFor(30, 300, function()
    if not on then return true end
    local rows = list(window())
    return rows ~= nil and #rows > 0
end, function()
    if not on then return end
    local w = window()
    local rows, v = list(w)
    local got = w and w.HandCraftPanel.logic and w.HandCraftPanel.logic:getRecipe() or nil
    local name = target:getName()
    if not Q.check(rows ~= nil and got ~= nil and got:getName() == name, "glue-3 set-up: the slot opens Neat Crafting's window on its recipe",
        "card " .. tostring(got and got:getName()) .. ", asked " .. tostring(name)) then return end
    local n, y = nil, nil
    for i, e in ipairs(rows) do
        if type(e) == "table" and e.recipe and e.recipe:getName() == name then n, y = i, rowTop(v, i); break end
    end
    local cat = w.HandCraftPanel.categoryPanel and w.HandCraftPanel.categoryPanel.selectedCategory
    -- (open: a finding of the read of today's fixes.) Before today the mod's own way ran: the recipe's own category, the
    -- list scrolled to its row. Since the slots open ZeD's tabs, the list stands at its top with every category in it.
    Q.check(n ~= nil and inView(v, y), "glue-3 a right-click on a recipe's slot shows its row in Neat Crafting's list",
        (n and ("row " .. n .. " of " .. #rows .. ", at " .. whole(y) .. " px in a list " .. whole(v.height) .. " px high")
            or ("not among the " .. #rows .. " rows")) .. ", category " .. ((cat == nil or cat == "") and "all" or tostring(cat))
        .. "; in the whole list it is " .. whole(far) .. " px down")
    getCore():TakeFullScreenshot("zqa_fx_mods2_row.png")
end)

Q.mark()
Q.step(8, function() close() end)
Q.start()
