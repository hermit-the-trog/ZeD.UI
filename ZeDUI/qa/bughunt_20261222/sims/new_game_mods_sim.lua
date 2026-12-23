-- ZeDUI/tools/qa/new_game_mods_sim.lua  (Dec 22 2026, QA): New game always comes with the player's own mods loaded.
-- The real MM.act.newGame out of ZeD_MainMenu.lua with stand-ins. Server settings can leave the server's mods loaded, and
-- the game starts a new world with whatever is loaded.   lua ZeDUI/tools/qa/new_game_mods_sim.lua [ZeD_MainMenu.lua]
local PATH = arg and arg[1] or "42/media/lua/client/ZeD/ZeD_MainMenu.lua"
local f = assert(io.open(PATH, "rb")); local src = f:read("*a"):gsub("\r\n", "\n"); f:close()
local body = assert(src:match("\n    newGame   = (function%(%).-\n    end),\n    load      = function"), "newGame not found")
local passes, fails = 0, 0
local function check(what, ok, d) if ok then passes = passes + 1 else fails = fails + 1 end; print((ok and "PASS " or "FAIL ") .. what .. (d ~= nil and (" | " .. tostring(d)) or "")) end
local lists, loaded, said, asks, views, delay
local function list(id) lists[id] = lists[id] or { id = id }; return lists[id] end
local function key(l) return table.concat(l, ",") end
local function copyFrom(self, o) for i = #self, 1, -1 do self[i] = nil end; for i, v in ipairs(o) do self[i] = v end end
local env = setmetatable({
    ms = function() return { delay = delay } end, clickSound = function() end,
    MM = { ctx = {}, act = {}, view = "srvset", showView = function(v) views[#views + 1] = v end, leaveGuard = function(go, v) asks[#asks + 1] = v; return env_ask end },
    ActiveMods = { getById = function(id) local l = list(id); l.copyFrom = copyFrom; return l end, requiresResetLua = function(l) if loaded == nil then error("no") end; return key(l) ~= loaded end },
    getCore = function() return { DelayResetLua = function(_, id, why) said[#said + 1] = id .. " " .. why end, ResetLua = function(_, id, why) said[#said + 1] = "at once " .. id .. " " .. why end } end,
}, { __index = _G })
local fn = assert(loadstring("return " .. body, "newGame")); setfenv(fn, env); local go = fn(); env.MM.act.newGame = go
local function run(what, l, ask, d) lists = { default = { "ZeD_UI", "Lifestyle" }, currentGame = { "old" } }; loaded, env_ask, delay = l, ask or false, d or 0; said, asks, views = {}, {}, {}; go(); return what end
run("same", "ZeD_UI,Lifestyle")
check("the player's own mods are loaded: New game opens at once", views[1] == "newgame" and #said == 0, tostring(views[1]) .. ", reloads " .. #said)
check("and its list is the player's", key(lists.currentGame) == "ZeD_UI,Lifestyle", key(lists.currentGame))
run("server", "ZeD_UI")
check("the server's mods are loaded: the game loads the player's first", said[1] == "currentGame NewGameMods" and #views == 0, tostring(said[1]) .. ", views " .. #views)
check("with the new game's list as the player's own", key(lists.currentGame) == "ZeD_UI,Lifestyle", key(lists.currentGame))
run("unsaved", "ZeD_UI", true)
check("with edits not saved it asks first and loads nothing yet", #said == 0 and #views == 0 and asks[1] == "newgame", "asked " .. tostring(asks[1]) .. ", reloads " .. #said)
run("throws", nil)
check("a game that can't answer: New game opens as before", views[1] == "newgame" and #said == 0, views[1])
run("fading", "ZeD_UI", false, 5)
check("while the menu is still coming up nothing happens", #views == 0 and #said == 0)
print(string.format("new_game_mods_sim: %d checks, %d failed", passes + fails, fails)); os.exit(fails == 0 and 0 or 1)
