-- ZeDUI/tools/qa/atmospheric_looting_sim.lua  (Dec 7 2026)
-- Support for bek's Atmospheric Looting (ModSupport/AtmosphericLooting.lua; punch 300, the director Dec 6:
-- "add support for this mod"). Loads the real ContainerGates.lua, StripDecorators.lua and the support file
-- with the game and the mod's SearchAPI faked, and checks:
--   * a searched container (or the mod off, or not ready) has no gate and no "?"
--   * an unsearched one lists nothing, says "Not searched.", leaves out the moves while canTakeAll says no,
--     refuses nothing, offers Search; Search calls the mod's start with no page; then waiting, searching with
--     the action's bar, and no gate once the mod marks it searched
--   * the mod's answer is kept: a "not searched" for 300 ms, a "searched" until revision() changes
--   * the mod's key going down puts the game's loot page on the World window's container; other keys don't
--   * the "?" chip (now shared in StripDecorators) on unsearched buttons only; Immersive Searching uses it too
-- Run: lua.exe ZeDUI/tools/qa/atmospheric_looting_sim.lua (from the repo root)

local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local pass, fail = 0, 0
local function ok(c, name) if c then pass = pass + 1 else fail = fail + 1; print("FAIL " .. name) end end

-- the game, faked
local now = 1000
getTimestampMs = function() return now end
local modsOn = { "\\ZeD-UI", "\\Atmospheric_Looting_by_bek" }
getActivatedMods = function()
    return { size = function() return #modsOn end, get = function(_, i) return modsOn[i + 1] end }
end
require = function() end
local keyDown = {}
Events = {
    OnPreUIDraw = { Add = function() end },
    OnKeyStartPressed = { Add = function(f) keyDown[#keyDown + 1] = f end },
}
getCore = function() return { isKey = function(_, name, key) return name == "AL_bek_2026Search" and key == 44 end } end
local po = { getPlayerNum = function() return 0 end }
getSpecificPlayer = function() return po end
ISTimedActionQueue = { queues = {} }

local words = {
    UI_ZeD_Search_Searching = "Searching...", UI_ZeD_Search_Waiting = "Waiting to search",
    UI_ZeD_Search_NotSearched = "Not searched", UI_ZeD_Search_EmptyNot = "Not searched.",
    UI_ZeD_Search_Search = "Search", UI_ZeD_Search_SearchHelp = "Search: look through this container",
}
local rects = {}
ZeD = {
    ModSupport = {},
    tr = function(k) return words[k] or k end,
    T = { info = "info", warning = "warning", px = function(n) return n end,
          surf2 = { r = 0.1, g = 0.1, b = 0.1 }, borderS = {}, text = { r = 1, g = 1, b = 1, a = 1 } },
    Atoms = { frame = function() rects[#rects + 1] = "frame" end },
}
local leftOut = {}
ZeD.ContainerControls = { leaveOut = function(t) leftOut[t] = true end }
local decorators = {}
ZeD_CharacterWindow = { addStripDecorator = function(id, fn) decorators.char = fn end }
local synced = {}
ZeD_WorldWindow = {
    addStripDecorator = function(id, fn) decorators.world = fn end,
    syncLootPage = function(pn) synced[#synced + 1] = pn; return nil end,
}

assert(loadstring(slurp("42/media/lua/client/ZeD/ContainerGates.lua")))()
assert(loadstring(slurp("42/media/lua/client/ZeD/StripDecorators.lua")))()
local G = ZeD.ContainerGates

-- the mod, faked (loaded after ZeD's file, as it may be)
local searchedSet, searchingSet = {}, {}
local rev = 0
local calls = 0
local startArgs
local enabled, blockAll, startFails = true, true, false
local function support()
    AL_bek_2026 = {
        isContainerSearched = function(c, p) calls = calls + 1; return searchedSet[c] == true end,
        SearchAPI = {
            isEnabled = function() return enabled end,
            revision = function() return rev end,
            isSearching = function(c) return searchingSet[c] == true end,
            canTakeAll = function(p, c) return not blockAll or searchedSet[c] == true end,
            start = function(p, c, page)
                if startFails then error("boom") end
                startArgs = { p = p, c = c, page = page, n = select("#", p, c, page) }
                searchingSet[c] = true
                return true
            end,
        },
    }
end

-- 0. not loaded when the mod is off
modsOn = { "\\ZeD-UI" }
assert(loadstring(slurp("42/media/lua/client/ZeD/ModSupport/AtmosphericLooting.lua")))()
ok(ZeD.ModSupport.AtmosphericLooting == nil and #G.gates == 0, "0: the mod off: the file does nothing")
modsOn = { "\\ZeD-UI", "\\Atmospheric_Looting_by_bek" }
assert(loadstring(slurp("42/media/lua/client/ZeD/ModSupport/AtmosphericLooting.lua")))()
local S = ZeD.ModSupport.AtmosphericLooting
ok(S ~= nil and #G.gates == 1 and decorators.char and decorators.world and #keyDown == 1,
    "0: the mod on: a gate, both strips' decorators and the key")

-- 1. the mod not ready yet: everything lists as usual
local crate = { getItems = function() return { size = function() return 3 end, get = function() return { isHidden = function() return false end } end } end }
ok(G.get(crate, po) == nil, "1: no SearchAPI yet: no gate")
support()

-- 2. searched: no gate
searchedSet[crate] = true
ok(G.get(crate, po) == nil and G.count(crate, po) == 3, "2: searched: no gate, all three listed")
local before = calls
now = now + 5000
G.get(crate, po); G.get(crate, po)
ok(calls == before, "2: a searched answer is kept while the revision stays (" .. (calls - before) .. " asks)")
rev = rev + 1
G.get(crate, po)
ok(calls == before + 1, "2: asked again when the revision changes")

-- 3. unsearched
local box = { getItems = crate.getItems }
local g = G.get(box, po)
ok(g ~= nil and g.mode == "unsearched", "3: unsearched: a gate")
ok(g and g.keep == nil and G.count(box, po) == 0, "3: nothing listed")
ok(G.emptyText(box, po) == "Not searched." and G.status(box, po) == "Not searched", "3: the empty line and the weight line")
ok(g and g.noMoves == true and not G.refuses(box, po), "3: no moves; things may still go in")
ok(g and g.band.color == "warning" and g.band.progress == nil, "3: the band's mark")
local specs = g and g.specs("world", {}, box)
ok(specs and #specs == 1 and specs[1].id == "al:search" and specs[1].primary and specs[1].label == "Search", "3: Search, the main button")
blockAll = false
now = now + 400
g = G.get(box, po)
ok(g.noMoves == false, "3: the mod letting Take all through: the moves stay")
blockAll = true

-- 4. the cache of a "not searched"
before = calls
G.get(box, po); G.get(box, po); G.get(box, po)
ok(calls == before, "4: not asked again within 300 ms")
now = now + 301
G.get(box, po)
ok(calls == before + 1, "4: asked again after")

-- 5. Search
specs[1].run({ _playerObj = po, _inventory = box, _ccSide = "world" })
ok(startArgs and startArgs.p == po and startArgs.c == box and startArgs.page == nil, "5: the mod's start, no page")
ok(S.lastStart.inv == box and S.lastStart.ok and S.lastStart.how == "search", "5: noted for QA")
g = G.get(box, po)
ok(g.mode == "waiting" and g.band.text == "Waiting to search" and g.specs("world", {}, box) == nil, "5: waiting, no Search")
startArgs = nil
ok(S.start(po, box, "search") == false and startArgs == nil, "5: not started twice")
local action = { Type = "AL_bek_2026_SearchContainerAction", container = box, action = {}, getJobDelta = function() return 0.4 end }
ISTimedActionQueue.queues[po] = { queue = { action } }
g = G.get(box, po)
ok(g.mode == "searching" and g.band.progress == 0.4 and g.band.color == "info" and G.status(box, po) == "Searching...",
    "5: searching, with the action's bar")
ISTimedActionQueue.queues[po] = { queue = { { Type = "Walk" }, action } }
ok(G.get(box, po).mode == "waiting", "5: queued behind another action: waiting")
-- the search ends: the mod marks it searched (its session table, no revision change)
ISTimedActionQueue.queues[po] = { queue = {} }
searchedSet[box], searchingSet[box] = true, nil
now = now + 301
ok(G.get(box, po) == nil and G.count(box, po) == 3, "5: done: no gate, everything listed")

-- 6. a start that fails
local bag = { getItems = crate.getItems }
startFails = true
ok(S.start(po, bag, "search") == false and S.lastStart.ok == false, "6: a start that throws is false")
startFails = false

-- 7. the mod switched off by its sandbox
enabled = false
now = now + 301
ok(G.get(bag, po) == nil, "7: switched off: no gate")
enabled = true

-- 8. the key
keyDown[1](44)
ok(#synced == 1 and synced[1] == 0, "8: the mod's key: the loot page put on the World window's container")
keyDown[1](45)
ok(#synced == 1, "8: another key: nothing")

-- 9. the "?" chip
local panel = { drawRect = function() rects[#rects + 1] = "rect" end }
rects = {}
now = now + 301
decorators.world(panel, { inventory = bag }, 0, 0, 40, 40, { _playerObj = po })
ok(#rects == 9 and S.badged[bag] == now, "9: unsearched: the chip (well, frame, 7 glyph bars)")
rects = {}
decorators.world(panel, { inventory = box }, 0, 0, 40, 40, { _playerObj = po })
decorators.world(panel, { inventory = bag, isFloor = true }, 0, 0, 40, 40, { _playerObj = po })
decorators.char(panel, { inventory = bag, locked = true }, 0, 0, 40, 40, { _playerObj = po })
ok(#rects == 0, "9: searched, the floor and a locked one: no chip")
local IS = slurp("42/media/lua/client/ZeD/ModSupport/ImmersiveSearching.lua")
ok(IS:find("ZeD.StripDecorators.questionChip(panel, x, y, w)", 1, true) ~= nil and not IS:find("local GLYPH", 1, true),
    "9: Immersive Searching draws the same shared chip")

-- 10. the mod's own Search on the loot page is not copied into the band (QA Dec 7: two Search buttons)
ok(leftOut.AL_bek_2026_Search == true and leftOut.AL_bek_2026_SearchFloor == true,
    "10: the mod's own Search buttons (its handlers' Types) are left out of the band")
local CCSRC = slurp("42/media/lua/client/ZeD/ContainerControls.lua")
ok(CCSRC:find("function CT.leaveOut(handlerType) OURS[handlerType] = true end", 1, true) ~= nil
    and CCSRC:find("if not OURS[typ] and", 1, true) ~= nil, "10: the band skips a left-out handler as it skips its own moves")

print(("atmospheric_looting_sim: %d pass, %d fail"):format(pass, fail))
if fail > 0 then os.exit(1) end
