-- ZeDUI/tools/qa/lists_at_rest_sim.lua  (Dec 22 2026, QA): a list side at rest (fe024bd3f) and who leans on its real draws.
-- Runs list_rows_sim.lua's own stand-ins up to its first check: the code under test is the real DrawTape.lua,
-- InventoryRenderer.lua, ContainerGates.lua and LootTrackerB42.lua.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/lists_at_rest_sim.lua
local function readAll(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"):gsub("\r\n", "\n"); f:close(); return s end
local HERE = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]lists_at_rest_sim%.lua$", "")
local src = readAll(HERE .. "ZeDUI/tools/qa/list_rows_sim.lua")
local cut = assert(src:find("-- ---------------------------------------------------------------------------\n-- SAME and COST", 1, true), "list_rows_sim's stand-ins")
src = src:sub(1, cut - 1)
local function rep(from, to)
    local a, b = src:find(from, 1, true)
    assert(a, "not in list_rows_sim: " .. from); assert(not src:find(from, b + 1, true), "twice: " .. from)
    src = src:sub(1, a - 1) .. to .. src:sub(b + 1)
end
rep([[string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]list_rows_sim%.lua$", "")]], '"' .. HERE .. '"')
-- (a band at the list's foot whose button lights the rows it would move, as Same type does; the containers told of, as
-- renderItemList does it)
rep("    local visibleH = h - contentTop\n", "    local visibleH = h - contentTop - 20\n    self._ccMarks = nil\n")
rep("    if listTaped(self, scroll) then return end\n    if not self.plain", [[    if listTaped(self, scroll) then return end
    do local bx, by = self:getMouseX(), self:getMouseY()
        local lit = by >= h - 20 and by < h and bx >= 0 and bx < 50
        self:drawRect(0, h - 20, 50, 20, lit and .9 or .4, 1, 1, 1)
        if lit then self._ccMarks = G.marks end end
    if not self.plain]])
rep("elseif pointed then dR(0, y, scrollX, rowH, .3, 1, 1, 0) end\n        if gpFocusedItem(item)",
    "elseif pointed or (self._ccMarks and ccMarked(self, item)) then dR(0, y, scrollX, rowH, .3, 1, 1, 0) end\n        if gpFocusedItem(item)")
rep("local function renderItemList(self)\n", "local function renderItemList(self)\n    if ZeD.ContainerGates and self == A then ZeD.ContainerGates.seen(self, self.list, self._playerObj) end\n")

local TEST = [==[
local nchecks, nfail = 0, 0
local function check(ok, what, d) nchecks = nchecks + 1; if not ok then nfail = nfail + 1; print("FAIL " .. what .. (d ~= nil and " (" .. tostring(d) .. ")" or "")) end end
local function side(p) renderItemList(p); p:drawText("side", 1, 1, 1, 1, 1, 1, "F1") end
draw = function(p) if p == B then side(p) else renderItemList(p) end end          -- (B is the plain twin: always for real)
local function rested(p) ZeD.InventoryRenderer.rested(p, WIN, side) end
local function show(l) A.list, B.list, A._inventory, B._inventory = l, l, l, l; WIN._containers = { { inventory = l } } end
local function other(n) newList(n); local l = LIST; for _, it in ipairs(l.items) do it.name = "Other " .. it.name end; return l end

-- THE WHEEL: another container for some redraws and back. A press takes the row that is drawn there (rows-1)
local function zoneAt(p, x, y)
    for _, z in ipairs(p._hitZones) do if x >= z.x and x < z.x + z.w and y >= z.y and y < z.y + z.h then return z.id end end
end
newPanels(20)
local one = LIST
local two, wrong = other(20), 0
for _, away in ipairs({ 16, 96, 192, 240 }) do
    for wait = 0, 330, 30 do
        show(one); MX, MY = -1, -1; redraws(40 + math.floor(wait / 16), 16, rested)
        show(two); redraws(away / 16, 16, rested)
        show(one); MX, MY = 20, 75
        for _ = 1, 40 do redraw(16, rested); if zoneAt(A, MX, MY) ~= zoneAt(B, MX, MY) then wrong = wrong + 1 end end
    end
end
check(wrong == 0, "a container passed with the wheel leaves none of its click places behind", wrong .. " redraws")

-- SAME TYPE: the pointer crosses the button; the rows it lit are not lit after it (rows-2)
newPanels(20); G.marks = {}
for i = 1, 8, 2 do G.marks[LIST.items[i]] = true end
wrong = 0
for on = 1, 30, 3 do for wait = 0, 20, 4 do
    MX, MY = -1, -1; redraws(40 + wait, 16, rested)
    MX, MY = 20, A.h - 10; redraws(on, 16, rested)
    MX, MY = -1, -1
    for _ = 1, 40 do if not redraw(16, rested) then wrong = wrong + 1 end end
end end
bad = nil
check(wrong == 0, "the rows Same type lit go dark with the pointer", wrong .. " redraws")

-- ON SHOW AGAIN after a second or more: not what its things were then (rows-4)
newPanels(20); one = LIST; two = other(20)
show(one); redraws(60, 16, rested); show(two); redraws(120, 16, rested)
for _, it in ipairs(one.items) do it.name = it.name .. " (Rotten)" end
show(one); wrong = 0
for _ = 1, 60 do if not redraw(16, rested) then wrong = wrong + 1 end end
bad = nil
check(wrong == 0, "a container on show again says what its things are now", wrong .. " redraws")

-- WHO COUNTS REDRAWS: Immersive Searching's pick hook, Loot Tracker's second and a half on show (press-1)
assert(loadfile(CL .. "ContainerGates.lua"))()
local CG, calls = ZeD.ContainerGates, 0
local function frame(ms) NOW = NOW + ms; fire("OnPreUIDraw"); rested(A); fire("OnPostUIDraw") end
CG.addChosen("sim", function() calls = calls + 1 end)
for _, fps in ipairs({ 20, 60, 144 }) do
    local ms = 1000 / fps
    newPanels(20); A._ccSide = "world"; one = LIST; two = other(12)
    show(one); for _ = 1, 100 do frame(ms) end
    calls = 0
    for i = 1, 20 do
        show(i % 2 == 1 and two or one); DOWN[0] = true
        for _ = 1, math.max(1, math.floor(90 / ms)) do frame(ms) end
        DOWN[0] = nil
        for _ = 1, math.floor((900 + i * 37) / ms) do frame(ms) end
    end
    check(calls == 20, "each container picked is told to the mods that ask, " .. fps .. " redraws a second", calls .. " of 20")
end
CG.chosen = {}
local ticks, marked = {}, 0
Events.OnTickEvenPaused = { Add = function(f) ticks[#ticks + 1] = f end }
getActivatedMods = function() return { size = function() return 1 end, get = function() return "\\LootTrackerB42" end } end
ZeD.MapsTab = { addExtension = function() end }
ZeD_WorldWindow = { chosenByWindow = function() return false end }
ISWorldMap = { prerender = function() end, onRightMouseUp = function() end }
LootTracker = { sandbox = function(_, d) return d end, shouldCount = function() return true end, markOpened = function() marked = marked + 1; return true end,
    updateSeen = function() end, data = function() return {} end }
assert(loadfile(CL .. "ModSupport/LootTrackerB42.lua"))()
for _ = 1, 10 do
    newPanels(20); A._ccSide = "world"; DOWN[0] = true
    local t = 0
    while t < 8000 do
        if t >= 90 then DOWN[0] = nil end
        t = t + 16; NOW = NOW + 16
        for _, f in ipairs(ticks) do f() end
        fire("OnPreUIDraw"); rested(A); fire("OnPostUIDraw")
    end
end
check(marked == 10, "a container left on show counts as searched for Loot Tracker", marked .. " of 10")
print("lists_at_rest_sim: " .. nchecks .. " checks, " .. nfail .. " failed")
os.exit(nfail == 0 and 0 or 1)
]==]
local f, e = loadstring(src .. "\n" .. TEST, "@lists_at_rest_sim")
if not f then error(e) end
f()
