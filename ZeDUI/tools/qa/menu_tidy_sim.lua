-- ZeDUI/tools/qa/menu_tidy_sim.lua  (Dec 10 2026)
-- Mods that tidy the right-click menu as it is drawn (a wrap of ISContextMenu.prerender: Context Menu Cleanup, More
-- Simple Context Menu Icons, Advanced Lumberjack) on ZeD's menu (Overrides/ContextMenu.lua; 1.2, "Built for the biggest
-- collections!"). The real file on stubs of the game's menu, with small stand-in mods written here.
--   NONE    without such a mod the game's own prerender is never run, and no submenu's
--   BEFORE  a mod that loaded before ZeD: the top menu and every submenu tidied once, before ZeD reads them
--   AFTER   one that loaded after: the same
--   EMPTY   a menu a mod empties opens no ZeD menu
--   ERROR   a mod that throws: the menu opens as it is, the error is said, and after three the mod is left alone
--   SAFE    safe mode: the game's and the mod's own
-- Run from the repo root:  lua51 ZeDUI/tools/qa/menu_tidy_sim.lua

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
require = function() end
local SRC = "42/media/lua/client/ZeD/Overrides/ContextMenu.lua"
local gameRuns, opened, errors, safe, subs, modFn
local function boot()
    gameRuns, opened, errors, safe, subs, modFn = 0, {}, {}, false, {}, nil
    ISContextMenu = {}
    ISContextMenu.__index = ISContextMenu
    function ISContextMenu.get() end
    function ISContextMenu.clear() end
    function ISContextMenu.render() end
    function ISContextMenu:prerender()   -- the game's
        if displayCursorReminder == nil then displayCursorReminder = true end
        gameRuns = gameRuns + 1
        self:addDefaultOptions()
    end
    function ISContextMenu:addDefaultOptions()
        if self.addedDefaultOptions then return end
        self.addedDefaultOptions = true
        if self.parent then table.insert(self.options, 1, { name = "back" }) end
    end
    function ISContextMenu:isEmpty() return #self.options == 0 end
    function ISContextMenu:getSubMenu(n) return subs[n] end
    function ISContextMenu:setX(v) self.x = v end
    function ISContextMenu:setY(v) self.y = v end
    function ISContextMenu:getX() return 10 end
    function ISContextMenu:getY() return 10 end
    ISWorldObjectContextMenu = { createMenu = function() end }
    ISInventoryPaneContextMenu = { createMenu = function() end, onPutItems = function() end }
    local function menu(self, tree) local m = { tree = tree }; function m:initialise() end; function m:open() opened[#opened + 1] = self.tree end; return m end
    ZeD_ContextMenu = {}
    function ZeD_ContextMenu:new(_, _, _, _, _, tree) return menu(self, tree) end
    ZeD_ContextList = nil
    ZeD = { Safe = { on = function() return safe end, register = function() end }, logOnce = function(k, e) errors[#errors + 1] = k .. ": " .. tostring(e) end,
            StepAside = { ownerOfFn = function(f) return f == modFn and { id = "Tidy" } or nil end },
            ContextMenu = { Registry = {
                buildActionsFromVanilla = function(options, _, m)
                    local function names(opts)
                        local t = {}
                        for _, o in ipairs(opts) do
                            local s = o.name
                            local sub = o.subOption and m:getSubMenu(o.subOption)
                            if sub then s = s .. "(" .. names(sub.options) .. ")" end
                            t[#t + 1] = s
                        end
                        return table.concat(t, " ")
                    end
                    return { names(options) }
                end, applyPins = function() end } } }
    displayCursorReminder = nil
end
-- the stand-in: takes away every row called Junk, counts how often it looked at each menu
local looked, breaks
local function tidyMod()
    looked, breaks = {}, false
    local inner = ISContextMenu.prerender
    function ISContextMenu:prerender()
        looked[self] = (looked[self] or 0) + 1
        if breaks then error("stand-in broke") end
        for i = #self.options, 1, -1 do if self.options[i].name == "Junk" then table.remove(self.options, i) end end
        return inner(self)
    end
    modFn = ISContextMenu.prerender
end
local function load() assert(loadfile(SRC))() end
local top, sub, deep
local function menus(onlyJunk)
    top = setmetatable({ options = {}, player = 0, _zedAnchorX = 5, _zedAnchorY = 5 }, ISContextMenu)
    sub = setmetatable({ options = { { name = "Junk" }, { name = "Walk" }, { name = "More", subOption = 2 } }, parent = top }, ISContextMenu)
    deep = setmetatable({ options = { { name = "Deep" }, { name = "Junk" } }, parent = sub }, ISContextMenu)
    subs = { sub, deep }
    top.options = onlyJunk and { { name = "Junk" } } or { { name = "Junk" }, { name = "Eat" }, { name = "Go", subOption = 1 } }
end
local function frames(n) for _ = 1, n or 1 do top:prerender() end return opened[#opened] and opened[#opened][1] end
local WHOLE, TIDY = "Junk Eat Go(Junk Walk More(Deep Junk))", "Eat Go(Walk More(Deep))"

boot(); load(); menus()
check("NONE the menu as the game made it", frames(3) == WHOLE, opened[1] and opened[1][1])
check("NONE the game's own prerender is not run", gameRuns == 0, gameRuns)
check("NONE opened once", #opened == 1)

boot(); tidyMod(); load(); menus()
check("BEFORE tidied, submenus too", frames(3) == TIDY, opened[1] and opened[1][1])
check("BEFORE opened once, each menu looked at once", #opened == 1 and looked[top] == 1 and looked[sub] == 1 and looked[deep] == 1)
check("BEFORE the mouse pointer is left alone", displayCursorReminder == nil)
check("BEFORE the submenus are parked", sub.x == -100000)
menus(); check("BEFORE the next menu too", frames(1) == TIDY and #opened == 2)
menus(true); frames(2)
check("EMPTY no ZeD menu", #opened == 2)

boot(); load(); tidyMod(); menus()
check("AFTER tidied, submenus too", frames(1) == TIDY, opened[1] and opened[1][1])
check("AFTER each submenu looked at once", looked[sub] == 1 and looked[deep] == 1)

boot(); tidyMod(); load(); menus(); breaks = true
check("ERROR the menu opens as it is", frames(1) == WHOLE, opened[1] and opened[1][1])
check("ERROR said", #errors > 0)
for _ = 1, 3 do menus(); frames(1) end
menus(); frames(1)
check("ERROR after three it is left alone", next(looked) ~= nil and looked[top] == nil and looked[sub] == nil)
check("ERROR the menus still open", #opened == 5, #opened)

boot(); tidyMod(); load(); menus(); safe = true
frames(1)
check("SAFE the game's own, with the mod", #opened == 0 and gameRuns == 1 and looked[top] == 1)

print(string.format("menu_tidy_sim: %d checks, %d failed", checks, failed))
os.exit(failed == 0 and 0 or 1)
