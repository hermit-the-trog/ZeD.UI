-- ZeDUI/tools/qa/pz_optimization_sim.lua  (1.1, Dec 10 2026)
-- Support for xD3I's PZ Optimization (ModSupport/PZ_Optimization.lua; a player's ask, the director's go for 1.1).
-- Its Lua sits in the game folder (no mod to switch on), so the support asks its globals. With no game running:
--   ABSENT   no PzoptMainMenu, or its item never made (its Java side did not answer): the desk's Settings menu is
--            ZeD's own, ZeD's Options keep their table
--   MENU     with it: "PZ Optimization..." right under Options in the desk's Settings menu (the other menus as they
--            were; not in a game; "(update available)" while its updater offers one); picking it presses the mod's
--            own item (its click, x and y 0) and shuts ZeD's pull-down; with no item made, its screen's show; an
--            error there is logged, not thrown
--   OPTIONS  its Menu framerate (GameOption pzoptMenuFramerate) is filed right under Framerate in Display, Screen
--            (the real ZeD_MainMenuOptionGroups.lua and its G.build), once only; without the mod's flag, untouched
-- Run from the repo root:  lua51 ZeDUI/tools/qa/pz_optimization_sim.lua
-- It prints FAIL lines and a last line "pz_optimization_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]pz_optimization_sim%.lua$", "")
local CDIR = ROOT .. "42/media/lua/client/ZeD/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(s) print("-- " .. s) end

local WORDS = { UI_ServerSettingGroup_Other = "Other" }
getText = function(k) return WORDS[k] or k end
getTextOrNull = function(k) return WORDS[k] end
getFileReader = function() return nil end
require = function() end

local logged = {}
local boots = {}
local function freshZeD()
    ZeD = { tr = function(k) return k end, btnCase = function(s) return s end,
            logOnce = function(k, m) logged[k] = tostring(m) end }
    boots = {}
    Events = { OnGameBoot = { Add = function(f) boots[#boots + 1] = f end } }
    ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
    local f = assert(loadfile(CDIR .. "ZeD_MainMenuOptionGroups.lua"))
    f()
    local MM = ZeD.MainMenu
    MM.ctx = { open = "settings" }
    MM.menuItems = function(key)
        if key == "settings" then return { { text = "Options", fn = "A.options" }, { text = "Mods", fn = "A.mods" }, "-", { text = "Desktop..." } } end
        if key == "file" then return { { text = "Continue" } } end
        return {}
    end
    return MM
end
local function loadSupport()
    ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
    local f, err = loadfile(CDIR .. "ModSupport/PZ_Optimization.lua")
    check("the support file parses", f ~= nil, err)
    local ok, e = pcall(f)
    check("the support file loads", ok, e)
    for _, b in ipairs(boots) do b() end
    return ZeD.ModSupport and ZeD.ModSupport.PZOptimization
end
local function texts(t)
    local out = {}
    for _, it in ipairs(t) do out[#out + 1] = type(it) == "table" and tostring(it.text) or tostring(it) end
    return table.concat(out, "|")
end
local function screenNames(MM)
    for _, g in ipairs(MM.optionGroups.GROUPS) do
        if g.id == "display" then return table.concat(g.sections[1][2], ",") end
    end
end

-- ============================================================================
section("ABSENT")
-- ============================================================================
PzoptMainMenu, MainOptions = nil, {}
MainScreen = { instance = { inGame = false } }
local MM = freshZeD()
local namesBefore = screenNames(MM)
local P = loadSupport()
check("the Settings menu is ZeD's own", texts(MM.menuItems("settings")) == "Options|Mods|-|Desktop...", texts(MM.menuItems("settings")))
check("Options untouched", screenNames(MM) == namesBefore)
check("open does nothing", P and P.open() == false)
-- its Lua there but its item not made (the build did not match: its Java side did not answer)
PzoptMainMenu = { show = function() end }
check("no item made: still ZeD's own", texts(MM.menuItems("settings")) == "Options|Mods|-|Desktop...")

-- ============================================================================
section("MENU")
-- ============================================================================
local clicks, shows = {}, 0
local updState = "idle"
getPerformance = function() return { getPzoptUpdateState = function() return updState end } end
PzoptMainMenu = { show = function() shows = shows + 1; return {} end }
local item = { onMouseDown = function(self, x, y) clicks[#clicks + 1] = { self = self, x = x, y = y } end }
MainScreen = { pzoptMenuItem = true, instance = { inGame = false, pzoptMenuOption = item } }
MainOptions = { pzoptMenuFramerate = true }
MM = freshZeD()
P = loadSupport()
check("present", P.present())
local t = MM.menuItems("settings")
check("PZ Optimization... right under Options", texts(t) == "Options|UI_ZeD_PZOpt_Menu|Mods|-|Desktop...", texts(t))
check("the other menus as they were", texts(MM.menuItems("file")) == "Continue")
check("its own words, a ZeD key", t[2].text == "UI_ZeD_PZOpt_Menu")
t[2].fn()
check("picking it presses the mod's own item", #clicks == 1 and clicks[1].self == item and clicks[1].x == 0 and clicks[1].y == 0)
check("and shuts ZeD's pull-down", MM.ctx.open == nil)
check("not its screen a second time", shows == 0)
updState = "available"
check("an update offered: said in the item", MM.menuItems("settings")[2].text == "UI_ZeD_PZOpt_MenuUpdate")
updState = "idle"
-- no item made yet (the menu built before it): its screen's show, as the item does
MainScreen.instance.pzoptMenuOption = nil
MM.menuItems("settings")[2].fn()
check("no item: its screen's show", shows == 1)
-- an error in the mod's click: logged, not thrown
MainScreen.instance.pzoptMenuOption = { onMouseDown = function() error("boom") end }
local okE = pcall(MM.menuItems("settings")[2].fn)
check("an error is not thrown", okE)
check("and logged", logged["PZ Optimization open"] ~= nil)
-- in a game: the pause window keeps its own
MainScreen.instance.inGame = true
check("not in a game", texts(MM.menuItems("settings")) == "Options|Mods|-|Desktop...")
MainScreen.instance.inGame = false
-- a reload of the file does not wrap the wrapper
P = loadSupport()
check("loaded twice: one item", texts(MM.menuItems("settings")) == "Options|UI_ZeD_PZOpt_Menu|Mods|-|Desktop...", texts(MM.menuItems("settings")))

-- ============================================================================
section("OPTIONS")
-- ============================================================================
local names = screenNames(MM)
check("Menu framerate right under Framerate", names:find("framerate,pzoptMenuFramerate,vsync", 1, true) ~= nil, names)
P.placeMenuFramerate()
local _, n = screenNames(MM):gsub("pzoptMenuFramerate", "")
check("once only", n == 1, n)
-- the real build files the row there (a Display page with the game's rows and the mod's)
local G = MM.optionGroups
local fr = { kind = "combo", label = "Framerate", opt = { name = "framerate" } }
local mf = { kind = "combo", label = "Menu framerate", opt = { name = "pzoptMenuFramerate" } }
local vs = { kind = "tick", label = "VSync", opt = { name = "vsync" } }
local okB, out = pcall(G.build, { { raw = "UI_optionscreen_display" } }, function() return { fr, mf, vs } end)
check("the grouping builds", okB, out)
if okB then
    local rows = out.display or {}
    local at = {}
    for i, r in ipairs(rows) do at[r] = i end
    check("in Display: Framerate, Menu framerate, VSync in a row", at[fr] and at[mf] == at[fr] + 1 and at[vs] == at[mf] + 1)
    local inOther = false
    for _, r in ipairs(out.graphics or {}) do if r == mf then inOther = true end end
    check("not under Graphics, Other", not inOther)
end
-- without the mod's flag: untouched
MainOptions = {}
MM = freshZeD()
P = loadSupport()
check("without the mod's flag: no name added", not screenNames(MM):find("pzopt", 1, true))

print(string.format("pz_optimization_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
