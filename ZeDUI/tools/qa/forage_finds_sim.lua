-- ZeDUI/tools/qa/forage_finds_sim.lua  (Dec 10 2026; the Foraging tab's Recent finds: one row a find, gone once taken)
-- The REAL discovery hook, cut out of ForagingTab.lua, on a stub of the game's search: an icon is found again (the
-- same iconID) each time the search is stopped and started, and a spot picked up is told by the game's onUpdateIcon
-- event (single player) or by the pickup action alone (multiplayer).
--   TWICE   the same spot found again keeps its one row, with the new distance; another spot gets its own row
--   TAKEN   picked up (the event, the action), or a thing lifted off the ground: its row goes, the others stay
--   KEPT    a spot only moved keeps its row, and so does a thing on ground that is not loaded, or one of a pile left
-- Run from the repo root:  lua51 ZeDUI/tools/qa/forage_finds_sim.lua
-- It prints FAIL lines and a last line "forage_finds_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]forage_finds_sim%.lua$", "")

local checks, failed = 0, 0
local function check(name, got, want)
    checks = checks + 1
    if got ~= want then
        failed = failed + 1
        print("FAIL " .. name .. " (" .. tostring(got) .. ", not " .. tostring(want) .. ")")
    end
end

local f = io.open(ROOT .. "42/media/lua/client/ZeD/ForagingTab.lua", "rb")
local src = f and string.gsub(f:read("*a"), "\r\n", "\n") or ""
if f then f:close() end
local a = string.find(src, "local _origSpotIcon = nil", 1, true)
check("the discovery hook is in ForagingTab.lua", a ~= nil, true)

-- the game
local starts, onIcon = {}, {}
Events = { OnGameStart = { Add = function(fn) starts[#starts + 1] = fn end },
    onUpdateIcon = { Add = function(fn) onIcon[#onIcon + 1] = fn end }, OnCreatePlayer = { Add = function() end } }
ISSearchManager = { spotIcon = function() end }
ISForageAction = { perform = function(self) self.done = true end }
ScriptManager = { instance = { FindItem = function(_, t)
    return { getDisplayName = function() return t end, getActualWeight = function() return 0.2 end }
end } }
local loaded = true
function getCell() return { getGridSquare = function() return loaded and {} or nil end } end
ZeD = { tr = function(k) return k end, ForagingTab = { _findQueues = {} } }
local chunk, err = loadstring("local function angleToBearing() return 'N' end\nlocal FINDS_MAX = 20\n" .. string.sub(src, a or 1),
    "=ForagingTab.lua (cut)")
check("the hook compiles", chunk ~= nil, true)
if not chunk then print(err) end
chunk()
for _, fn in ipairs(starts) do fn() end

local px = 0
local man = { player = 0, character = { getX = function() return px end, getY = function() return 0 end } }
local function found(id, x, itemType, extra)
    local icon = { iconID = id, xCoord = x, yCoord = 0, zCoord = 0, itemType = itemType, iconClass = "forageIcon" }
    for k, v in pairs(extra or {}) do icon[k] = v end
    ISSearchManager.spotIcon(man, icon)
end
local function rows()
    local q = ZeD.ForagingTab._findQueues[0] or {}
    if ZeD.ForagingTab.dropTaken then ZeD.ForagingTab.dropTaken(q) end
    local t = {}
    for i, r in ipairs(q) do t[i] = r.name end
    return table.concat(t, ",")
end
local function event(id, icon) for _, fn in ipairs(onIcon) do fn({}, id, icon) end end

-- TWICE
found("a", 10, "Twigs")
found("b", 4, "Berries")
check("TWICE: two spots, two rows, the newest first", rows(), "Berries,Twigs")
px = 4
found("a", 10, "Twigs")
found("b", 4, "Berries")
check("TWICE: found again after the search was stopped and started: still two rows", rows(), "Berries,Twigs")
check("TWICE: the distance is the new one", ZeD.ForagingTab._findQueues[0][2].dist, 6)
found("c", 5, "Twigs")
check("TWICE: another spot of the same thing is its own row", rows(), "Twigs,Berries,Twigs")

-- TAKEN
event("c", nil)
check("TAKEN: single player, picked up: its row goes", rows(), "Berries,Twigs")
local act = setmetatable({ iconID = "b" }, { __index = ISForageAction })
act:perform()
check("TAKEN: multiplayer, picked up: its row goes", rows(), "Twigs")
check("TAKEN: the game's own pickup still runs", act.done, true)
local onGround = true
local item = { getWorldItem = function() return onGround and {} or nil end }
local pile = { [item] = item }
found("w", 8, "Nails", { iconClass = "worldObject", itemObjTable = pile })
check("KEPT: a thing on the ground is listed", rows(), "Nails,Twigs")

-- KEPT
event("a", { itemObj = {} })
check("KEPT: a spot that only changed keeps its row", rows(), "Nails,Twigs")
onGround, loaded = false, false
check("KEPT: ground that is not loaded says nothing", rows(), "Nails,Twigs")
loaded = true
local second = { getWorldItem = function() return {} end }
pile[second] = second
check("KEPT: one of a pile taken, one left", rows(), "Nails,Twigs")
pile[second] = nil
check("TAKEN: lifted off the ground: its row goes", rows(), "Twigs")

print("forage_finds_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
