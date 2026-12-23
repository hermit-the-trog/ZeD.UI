-- ZeDUI/tools/qa/mod_drag_sim.lua  (Dec 10 2026)
-- ZeD's lists, stations and moodles beside other mods' own windows:
--   OUT      a drag let go over a mod's window stays ISMouseDrag until the frame is drawn, then is gone; not over
--            ZeD's own windows, the game's hands column or the world; nothing is dropped on the ground
--   IN       a drag a mod's slot started, let go on a ZeD list, goes into that list; the slot hears its release
--   STATION  a station with its mod's own window class opens that window; the game's classes stay ZeD's
--   MOODLES  a click ZeD has no list for takes the layer out of the way until the next placement
--   DECOHOLIC  the placement card moves a thing as far as that mod lets the game's window
--   CRAFT    What can I craft?'s row opens the Craft tab with the thing in the search; the mod's own in safe mode
-- Functions cut from the real files. Run: lua.exe ZeDUI/tools/qa/mod_drag_sim.lua (from the repo root)
local Z = "42/media/lua/client/ZeD/"
local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local function cut(src, head)
    local a = assert(src:find(head, 1, true), "missing: " .. head)
    local _, b = src:find("\nend\n", a, true)
    return src:sub(a, b)
end
local n, bad = 0, 0
local function ok(c, name) n = n + 1; if not c then bad = bad + 1; print("FAIL " .. name) end end

local subs = {}
Events = setmetatable({}, { __index = function(_, ev)
    return { Add = function(f) subs[ev] = subs[ev] or {}; table.insert(subs[ev], f) end,
             Remove = function(f) for i, g in ipairs(subs[ev] or {}) do if g == f then table.remove(subs[ev], i) end end end }
end })
local function fire(ev) local l = {}; for _, f in ipairs(subs[ev] or {}) do l[#l + 1] = f end; for _, f in ipairs(l) do f() end end

-- OUT: handleDrop's own lines down to the ground drop, after the real pointerOverUI and leaveForOthers
local R = slurp(Z .. "InventoryRenderer.lua")
local a = assert(R:find("    if not destContainer then\n        local over, ui = pointerOverUI()", 1, true), "drop branch")
local _, b = R:find("\n    end\n", a, true)
local under = nil
UIManager = { getUI = function() return { size = function() return under and 1 or 0 end, get = function() return under end } end }
getMouseX, getMouseY = function() return 5 end, function() return 5 end
ISMouseDrag = {}
local drop = assert(loadstring(cut(R, "local function pointerOverUI()") .. cut(R, "local function leaveForOthers(") ..
    "return function(items, srcIsFloor) local destContainer = nil\n" .. R:sub(a, b) .. "\nreturn 'ground' end"))()
local function win(cls) return { isPointOver = function() return true end, isVisible = function() return true end, getX = function() return -5 end, getY = function() return -5 end,
    getWidth = function() return 9999 end, getHeight = function() return 9999 end, getMaxDrawHeight = function() return -1 end, isConsumeMouseEvents = function() return true end,
    getTable = function() return { Type = cls } end } end
local items = { {} }
under = win("SomeRackWindow")
ok(drop(items, false) == nil and ISMouseDrag.dragging == items, "OUT a mod's window gets the drag")
fire("OnPreUIDraw")
ok(ISMouseDrag.dragging == nil and #subs.OnPreUIDraw == 0, "OUT the drag is gone when the frame draws")
ok(drop(items, true) == nil and ISMouseDrag.dragging == items, "OUT from the floor too")
ISMouseDrag.dragging = "another"; fire("OnPreUIDraw")
ok(ISMouseDrag.dragging == "another", "OUT a newer drag is left alone")
ISMouseDrag.dragging = nil
for _, cls in ipairs({ "ZeD_Window", "ISEquippedItem" }) do
    under = win(cls)
    ok(drop(items, false) == nil and ISMouseDrag.dragging == nil, "OUT not over " .. cls)
end
under = win("SomeRackWindow"); under.getTable = function() error("no table") end
ok(drop(items, false) == nil and ISMouseDrag.dragging == nil, "OUT a window without a table: nothing")
under = nil
ok(drop(items, false) == "ground" and ISMouseDrag.dragging == nil, "OUT over the world: the ground, as before")
ok(drop(items, true) == nil, "OUT from the floor over the world: nothing")

-- IN
ZeD = { InventoryRenderer = {} }
ISInventoryPane = { getActualItems = function(t) return t end }
local drops = {}
local env = { drops = drops }
local take = assert(loadstring("local getColumnAtX, handleDrop = ...\n" .. cut(R, "function ZeD.InventoryRenderer.takeOthers(") ..
    "return ZeD.InventoryRenderer.takeOthers"))
local cols = nil
take = take(function() return cols and 1, cols end, function(_, it, src, dest) drops[#drops + 1] = { it[1], src, dest } end)
local content = { _inventory = "bag", getMouseX = function() return 1 end, setCapture = function() end }
local gun = { getContainer = function() return "rack" end }
local mine = { getContainer = function() return "bag" end }
local heard = 0
local slot = { onMouseUp = function(s) if ISMouseDrag.draggingFocus == s then heard = heard + 1 end end }
ok(take(content) == false, "IN no drag: not taken")
ISMouseDrag.dragging = { gun }
ok(take(content) == false and #drops == 0, "IN a drag with no slot is not a mod's")
ISMouseDrag.dragging, ISMouseDrag.draggingFocus = { gun, mine }, slot
ok(take(content) == true and #drops == 1 and drops[1][1] == gun and drops[1][2] == "rack" and drops[1][3] == "bag", "IN the gun goes into the bag, the bag's own stays")
ok(heard == 1 and ISMouseDrag.dragging == nil and ISMouseDrag.draggingFocus == nil, "IN the slot hears the release, the drag ends")
cols = { inventory = "col" }
ISMouseDrag.dragging, ISMouseDrag.draggingFocus = { gun }, { onMouseUp = function() error("boom") end }
ok(take(content) == true and drops[2][3] == "col", "IN the column under the pointer; a slot that errors is no matter")
for _, f in ipairs({ "ZeD_WorldWindow.lua", "ZeD_CharacterWindow.lua" }) do
    local s = slurp(Z .. f)
    local i = s:find("content.onMouseUp = function(self, x, y)", 1, true)
    local t, d = s:find("takeOthers(self)", i, true), s:find("self._drag:isActive()", i, true)
    ok(t and d and t < d, "IN " .. f .. " asks before its own drag")
end

-- STATION
ISEntityWindow, ISEntityTabWindow, ISBaseEntityWindow = {}, {}, {}
ISEntityUI = { GetWindowClass = function(e) return e.w end }
local own = assert(loadstring(cut(slurp(Z .. "Overrides/Stations.lua"), "local function modsOwnWindow(") .. "return modsOwnWindow"))()
ok(own({ w = {} }), "STATION a mod's window is the mod's")
ok(not own({ w = ISEntityWindow }) and not own({ w = ISEntityTabWindow }) and not own({}), "STATION the game's are ZeD's")

-- MOODLES
P4MedicalMeister = {}
ZeD_MoodleLayer = {}
local M = slurp(Z .. "ZeD_Moodles.lua")
assert(loadstring(cut(M, "function ZeD_MoodleLayer:_passClick()")))()
assert(loadstring(M:match("function ZeD_MoodleLayer:onMouseDown[^\n]*\n")))()
local vis = true
local lay = setmetatable({ _show = true, javaObject = { setVisible = function(_, v) vis = v end } }, { __index = ZeD_MoodleLayer })
local key = nil
function lay:_clickKey() return key end
ok(lay:onMouseDown(1, 1) == false and vis == false, "MOODLES the layer steps out of the way")
local line = assert(M:match("\r?\n(    if self%._aside then.-\n    end)\r?\n"), "placement lines")
assert(loadstring("local self = ...\n" .. line))(lay)
ok(vis == true and lay._aside == nil, "MOODLES back at the next placement")
key = "hungry"
ok(lay:onMouseDown(1, 1) == true and vis == true, "MOODLES ZeD's own list keeps its click")

-- CRAFT
local safe, got, theirs = false, nil, 0
ZeD = { Safe = { on = function() return safe end } }
getSpecificPlayer = function(i) return "p" .. i end
ISEntityUI = { OpenHandcraftWindow = function(...) got = { select("#", ...), ... } end }
WhatCanICraft = nil
subs = {}
assert(loadfile(Z .. "ModSupport/WhatCanICraft.lua"))()
fire("OnGameStart")
WhatCanICraft = { showRecipes = function() theirs = theirs + 1 end }
fire("OnGameStart"); fire("OnGameStart")
WhatCanICraft.showRecipes({ getFullType = function() return "Base.Plank" end }, 0)
ok(got and got[2] == "p0" and got[7] == "Base.Plank" and theirs == 0, "CRAFT the Craft tab with the plank searched")
safe = true
WhatCanICraft.showRecipes({}, 0)
ok(theirs == 1, "CRAFT the mod's own in safe mode")

-- DECOHOLIC: how far the placement card moves a thing
local lim = assert(loadstring(cut(slurp(Z .. "ObjectCardPlacement.lua"), "local function moveLimits()") .. "return moveLimits"))()
local function is(lo, hi) local a, b = lim(); return a == lo and b == hi end
ok(is(0, 1), "DECOHOLIC without it: the tile")
P4Decoholic = { isMultiplay = false, options = { OffsetRange = { value = 3 } } }
ok(is(-3, 3), "DECOHOLIC its range")
P4Decoholic.isMultiplay = true
ok(is(-1, 1), "DECOHOLIC in multiplayer 1")
P4Decoholic = { }
ok(is(-1, 1), "DECOHOLIC no option yet")

print("mod_drag_sim: " .. n .. " checks, " .. bad .. " failed")
if bad > 0 then os.exit(1) end
