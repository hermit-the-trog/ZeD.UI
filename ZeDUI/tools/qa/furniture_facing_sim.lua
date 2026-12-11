-- ZeDUI/tools/qa/furniture_facing_sim.lua  (Dec 10 2026; the Furniture tab's facing lasts until the piece is placed)
-- The game's furniture cursor drops its facing when the mouse is over any other UI (isValid with no square) and on the
-- press that places the piece (rotateMouse, the mouse on the piece's own tile). The REAL FurnitureTab.lua runs here on
-- a stub of the game's cursor (its isValid, rotateMouse and create, the lines that read or drop the facing).
--   PLACE   E chosen on the tab, the mouse over another UI for a frame, then the press on the ground: still E, and the
--           piece goes down facing E. The game's info lines still come while the facing is kept.
--   ENDS    placed, another piece picked, the game's rotate key onto another piece, another mode: the facing is not kept
--   DRAG    a drag on the ground that turns the piece wins over the facing chosen on the tab
--   DUMMY   a mannequin (turned by direction) keeps its facing the same way, on the tile it was chosen for
-- Run from the repo root:  lua51 ZeDUI/tools/qa/furniture_facing_sim.lua
-- It prints FAIL lines and a last line "furniture_facing_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]furniture_facing_sim%.lua$", "")

local checks, failed = 0, 0
local function check(name, got, want)
    checks = checks + 1
    if got ~= want then
        failed = failed + 1
        print("FAIL " .. name .. " (" .. tostring(got) .. ", not " .. tostring(want) .. ")")
    end
end

-- the game, as far as the tab needs it
local realRequire = require
require = function() end
local function ev() return { Add = function() end } end
Events = { OnTick = ev(), OnGameBoot = ev(), OnGameStart = ev() }
ISUIElement = { derive = function() return {} end }
function getTimestampMs() return 0 end
function wasMouseActiveMoreRecentlyThanJoypad() return true end
local overUI = true
function getMouseX() return overUI and 5 or 500 end
function getMouseY() return 5 end
local win = { getIsVisible = function() return true end, getAbsoluteX = function() return 0 end,
    getAbsoluteY = function() return 0 end, getWidth = function() return 100 end, getHeight = function() return 100 end }
ZeD_WorldWindow = { getWindow = function() return win end }
ZeD = { T = { px = function(n) return n end }, Molecules = {}, Atoms = {}, ObjectCards = { call = function(o, m, ...) return o[m](o, ...) end }, uiSound = function() end, logOnce = print }

-- the pieces: four faces, or a mannequin
local FACE_OF = { "N", "W", "S", "E" }
local function props(name, face, dir)
    local mp = { spriteName = name .. face, name = name, sprite = {} }
    function mp.hasFaces() return not dir end
    function mp.canRotateDirection() return dir == true end
    function mp.getFaces() return { N = name .. "N", W = name .. "W", S = name .. "S", E = name .. "E" } end
    function mp.at(i) return props(name, FACE_OF[i], dir) end
    return mp
end

-- the game's cursor: ISMoveableCursor.lua's lines about the facing
ISMoveableCursor = { Type = "ISMoveableCursor", mode = { [0] = "place" } }
local C = ISMoveableCursor
local infoShown
function C:setInfoPanel(sq, obj, mp)
    if self.cursorFacing then return nil end
    infoShown = mp and true or false
    return {}
end
function C:isValid(sq)
    self.currentMoveProps, self.origMoveProps, self.canCreate = nil, nil, nil
    if sq ~= self.currentSquare then self.objectListCache = nil end
    self.currentSquare = sq
    if sq == nil then
        self:setInfoPanel(sq, nil, nil)
        self.cursorFacing, self.joypadFacing = nil, nil
        return false
    end
    self.objectListCache = self.objectListCache or self.carried
    local list = self.objectListCache
    if self.objectIndex > #list or self.objectIndex < 1 then self.objectIndex = 1 end
    local e = list[self.objectIndex]
    if e then
        local mp = e.moveProps
        self.origMoveProps = mp
        if mp:hasFaces() and self.cursorFacing then mp = mp.at(self.cursorFacing) end
        self.currentMoveProps, self.canCreate = mp, true
        self:setInfoPanel(sq, e.object, mp)
        return true
    end
    self:setInfoPanel(sq, nil, nil)
    self.cursorFacing, self.joypadFacing = nil, nil
    return false
end
function C:rotateMouse() self.cursorFacing = nil end    -- (pressed on the piece's own tile)
function C:setCursorFacing(f) self.cursorFacing = f end
function C:render() end
function C:create()
    if self:isValid(self.currentSquare) then
        self.placed = self.currentMoveProps.spriteName
        self.placedDir = self.cursorFacing or self.joypadFacing
    end
    self.cursorFacing, self.joypadFacing, self.objectListCache = nil, nil, nil
end
function C:rotateKey()
    if not self.cursorFacing then self.objectIndex = self.objectIndex + 1 end
end

local path = ROOT .. "42/media/lua/client/ZeD/FurnitureTab.lua"
local f = io.open(path, "rb")
local src = f and string.gsub(f:read("*a"), "\r\n", "\n") or ""
if f then f:close() end
src = string.gsub(src, "return FT%s*$", "return FT, setFacing\n")
local chunk, err = loadstring(src, "@FurnitureTab.lua")
check("FurnitureTab.lua compiles", chunk ~= nil, true)
if not chunk then print(err) end
local ok, FT, setFacing = pcall(chunk)
if not ok then print(FT) end
check("FurnitureTab.lua loads", ok and type(setFacing), "function")
FT.state.active = true
require = realRequire

local function newCursor(mode, ...)
    ISMoveableCursor.mode[0] = mode
    local cur = setmetatable({ player = 0, objectIndex = 1, carried = {} }, { __index = C })
    for i, mp in ipairs({ ... }) do cur.carried[i] = { object = {}, moveProps = mp } end
    return cur
end
local tile, other = { "tile" }, { "other" }
-- the piece on the cursor over the ground, then the pointer on the tab
local function upToTab(cur)
    overUI = false
    cur:isValid(tile)
    overUI = true
    cur:isValid(nil)
end
local function face(cur, idx, dir)
    setFacing(cur, ISMoveableCursor.mode[0], { faces = not dir, dir = dir }, idx)
    cur:isValid(nil)
end
-- off the window: one frame over other UI (or the window's own last frame), then the ground
local function leave(cur, sq)
    overUI = false
    cur:isValid(nil)
    cur:isValid(sq)
end
local function shown(cur) return cur.currentMoveProps and cur.currentMoveProps.spriteName end

-- PLACE
local cur = newCursor("place", props("chair", "S"), props("table", "S"))
upToTab(cur)
check("PLACE: before a choice, the piece's own face", shown(cur), "chairS")
face(cur, 4)
check("PLACE: E chosen on the tab", shown(cur), "chairE")
leave(cur, other)
check("PLACE: off the window, on the ground: E", shown(cur), "chairE")
infoShown = false
cur:isValid(other)
check("PLACE: the game's info lines still come", infoShown, true)
check("PLACE: vanilla's own facing is left alone (its rotate key is off while one is set)", cur.cursorFacing, nil)
cur:rotateMouse()
cur:isValid(other)
check("PLACE: the press on the tile: E", shown(cur), "chairE")
cur:create()
check("PLACE: placed facing E", cur.placed, "chairE")

-- ENDS
cur:isValid(tile)
check("ENDS: the next piece faces its own way", shown(cur), "chairS")
upToTab(cur); face(cur, 1); leave(cur, tile)
cur:rotateKey()
cur:isValid(tile); cur:isValid(tile)
check("ENDS: the rotate key still goes to the next piece, which faces its own way", shown(cur), "tableS")
upToTab(cur); face(cur, 1); leave(cur, tile)
ISMoveableCursor.mode[0] = "pickup"
cur:isValid(tile)
ISMoveableCursor.mode[0] = "place"
cur:isValid(tile)
check("ENDS: another mode, the facing is not kept", shown(cur), "tableS")
upToTab(cur); face(cur, 1)
cur = newCursor("place", props("chair", "S"))
overUI = false
cur:isValid(tile)
check("ENDS: a new cursor, the facing is not kept", shown(cur), "chairS")

-- DRAG
upToTab(cur); face(cur, 4); leave(cur, tile)
cur:setCursorFacing(2)
cur:isValid(tile)
check("DRAG: a drag on the ground turns the piece", shown(cur), "chairW")

-- DUMMY
cur = newCursor("place", props("dummy", "S", true))
upToTab(cur); face(cur, 2, true); leave(cur, other)
cur:rotateMouse()
cur:create()
check("DUMMY: placed facing the chosen way", cur.placedDir, 2)
cur:isValid(other)
check("DUMMY: the next one is not turned", cur.joypadFacing, nil)

print("furniture_facing_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
