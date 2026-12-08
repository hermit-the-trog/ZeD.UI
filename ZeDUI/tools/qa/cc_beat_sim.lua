-- ZeDUI/tools/qa/cc_beat_sim.lua
-- (Dec 7 2026, QA's SUB probe on 798b87a08) the button rows under the lists (ContainerControls.lua's refresh) were the
-- once-a-second heavy frame beside a full crate: each build 6 to 10 ms, both windows' rows on the same frame, on the
-- 1000 ms beat and on the game's container signal, which comes about once a second in a busy world.
--   BEAT     nothing changed: a row rebuilds about every 3 s, not every second
--   SOFT     the game's container signal (softDirty) alone: no rebuild before the beat
--   HARD     ZeD's own move (dirtyModels): rebuilt within EVENT_MS
--   COUNT    a count on either side changed: rebuilt on its frame (or the next, see FRAME)
--   FRAME    two rows due on one frame: one builds, the other the next frame; a frame count that stops never holds
--            a row back
-- Runs the real refresh and the real model numbers, cut from the source, against stubs.
-- Run from the repo root: lua51 ZeDUI/tools/qa/cc_beat_sim.lua

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]cc_beat_sim%.lua$", "")
local Z = ROOT .. "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function read(p)
    local f = io.open(p, "rb"); if not f then return "" end
    local s = f:read("*a"); f:close()
    return (s:gsub("\r\n", "\n"))
end
local function cut(src, from, to)
    local a = string.find(src, from, 1, true)
    if not a then return nil end
    local b = string.find(src, to, a + #from, true)
    if not b then return nil end
    return string.sub(src, a, b - 1)
end

local NOW = 1765000000000
local HANDLERS = {}
local env = setmetatable({}, { __index = _G })
env.getTimestampMs = function() return NOW end
env.Events = {
    OnPreUIDraw = { Add = function(f) HANDLERS.draw = (HANDLERS.draw or {}); HANDLERS.draw[#HANDLERS.draw + 1] = f end },
    OnContainerUpdate = { Add = function(f) HANDLERS.container = f end },
    OnClothingUpdated = { Add = function(f) HANDLERS.clothing = f end },
}
env.instanceof = function() return false end
env.ZeD = { ContainerControls = {}, InventoryRenderer = {} }
env.ZeD.InventoryRenderer = {}

-- the model numbers: InventoryRenderer.lua's own block (dirtyModels, softDirty, modelGen, hardGen)
local IR = read(Z .. "InventoryRenderer.lua")
local genBlk = cut(IR, "local _modelGen, _modelPhases = 0, 0", "-- x mod m for m > 0")
check("the model numbers' block is there", genBlk ~= nil)
local f1 = genBlk and loadstring(genBlk .. "\nreturn true", "@InventoryRenderer.lua(gen)")
if f1 then setfenv(f1, env); f1() end
local R = env.ZeD.InventoryRenderer
check("softDirty is the game's signal", HANDLERS.container == R.softDirty)
check("hardGen is there", type(R.hardGen) == "function")

-- the row's refresh: ContainerControls.lua's constants, frame count and refresh, the builders stubbed (each build counted)
local CC = read(Z .. "ContainerControls.lua")
local consts = cut(CC, "CT.REFRESH_MS = ", "\n-- (These were 15 frames")
local frameBlk = cut(CC, "local _frameN, _builtFrame = 0, -1", "\n-- -----")
local refBlk = cut(CC, "local function refresh(content)", "-- a word button's width")
check("the row's beat, frame count and refresh are there", consts ~= nil and frameBlk ~= nil and refBlk ~= nil)
local BUILDS = {}
local src = "local CT = ZeD.ContainerControls\n" .. (consts or "") .. "\n" .. (frameBlk or "") .. "\n" ..
    "local function otherInventory(c) return c._other end\n" ..
    "local function sizeOf(inv) return inv and #inv.things or -1 end\n" ..
    "local function gateMode() return false end\n" ..
    "local function buildChar(c) BUILDS[c] = (BUILDS[c] or 0) + 1; return {}, {} end\n" ..
    "local function buildWorld(c) BUILDS[c] = (BUILDS[c] or 0) + 1; return {}, {} end\n" ..
    "local function applyGates(c, i, o, m, ob) return m, ob end\n" ..
    (refBlk or "") .. "\nreturn refresh"
env.BUILDS = BUILDS
local f2, perr = loadstring(src, "@ContainerControls.lua(refresh)")
check("the cut runs", f2 ~= nil, perr)
if not f2 then print("cc_beat_sim: " .. checks .. " checks, " .. failed .. " failed"); os.exit(1) end
setfenv(f2, env)
local refresh = f2()
local CT = env.ZeD.ContainerControls
check("BEAT: the safety beat is 3 s", CT.REFRESH_MS == 3000, CT.REFRESH_MS)

local function inv(n) local t = { things = {} }; for i = 1, n do t.things[i] = i end; return t end
local crate, main = inv(300), inv(40)
local charC = { _ccSide = "char", _inventory = main, _other = crate, _cc = { frame = -1000 } }
local worldC = { _ccSide = "world", _inventory = crate, _other = main, _cc = { frame = -1000 } }
local function frame()
    NOW = NOW + 16.6667
    for _, f in ipairs(HANDLERS.draw or {}) do f() end
end
local function both()
    local a0, b0 = BUILDS[charC] or 0, BUILDS[worldC] or 0
    refresh(charC); refresh(worldC)
    return (BUILDS[charC] or 0) > a0, (BUILDS[worldC] or 0) > b0
end

-- settle
for _ = 1, 10 do frame(); both() end
-- BEAT and FRAME: ten seconds, nothing changed
local nC, nW, together = 0, 0, 0
for _ = 1, 600 do
    frame()
    local a, b = both()
    if a then nC = nC + 1 end
    if b then nW = nW + 1 end
    if a and b then together = together + 1 end
end
check("BEAT: ten seconds, nothing changed: 3-4 rebuilds a row (10 each before)", nC >= 3 and nC <= 4 and nW >= 3 and nW <= 4, nC .. "/" .. nW)
check("FRAME: the two rows never rebuild on the same frame", together == 0, together)

-- SOFT: the game's signal about once a second for five seconds, nothing changed here
for _ = 1, 200 do frame(); both() end
local soft = 0
local t0 = NOW
for i = 1, 300 do
    frame()
    if i % 60 == 0 then HANDLERS.container() end
    local a, b = both()
    if a then soft = soft + 1 end
    if b then soft = soft + 1 end
end
check("SOFT: the game's signal once a second for 5 s: only the beat rebuilds (at most 2 a row, 4 in all)", soft <= 4, soft)

-- HARD: ZeD's own move: rebuilt within EVENT_MS (250) and a frame
for _ = 1, 20 do frame(); both() end
R.dirtyModels()
local hardAt
for i = 1, 30 do
    frame()
    local a = both()
    if a then hardAt = i; break end
end
check("HARD: ZeD's own move: the row rebuilt within 250 ms", hardAt ~= nil and hardAt * 16.6667 <= 270, hardAt)

-- COUNT: a thing more in the crate: both rows see it; one now, the other the next frame
for _ = 1, 30 do frame(); both() end
crate.things[#crate.things + 1] = 301
frame()
local a1, b1 = both()
frame()
local a2, b2 = both()
check("COUNT: a count changed: one row on its frame, the other the next", (a1 and not b1 and b2) or (b1 and not a1 and a2),
    tostring(a1) .. tostring(b1) .. tostring(a2) .. tostring(b2))

-- FRAME: a frame count that stops (no UI draw event): a row waits one call at most
for _ = 1, 30 do frame(); both() end
crate.things[#crate.things + 1] = 302
NOW = NOW + 16
local s1, s2 = both()
NOW = NOW + 16
local s3, s4 = both()
check("FRAME: with the frame count stopped, each row waits one call at most", (s1 or s3) and (s2 or s4),
    tostring(s1) .. tostring(s2) .. tostring(s3) .. tostring(s4))

-- BATCH: ZeD moves a batch, one item landing every 50 ms for a second (QA's hui7: each landing rebuilt a row, 7 to
-- 13 ms): the first landing rebuilds at once, then at most one a row each SIZE_MS (250), and the last count shows
-- within SIZE_MS and a frame or two after the batch ends
for _ = 1, 60 do frame(); both() end
local bC, bW, firstAt = 0, 0, nil
for i = 1, 60 do
    frame()
    if i % 3 == 1 then
        local t = table.remove(crate.things); if t then main.things[#main.things + 1] = t end
        R.dirtyModels()
    end
    local a, b = both()
    if a then bC = bC + 1 end
    if b then bW = bW + 1 end
    if (a or b) and not firstAt then firstAt = i end
end
check("BATCH: the first landing rebuilds within two frames", firstAt ~= nil and firstAt <= 2, firstAt)
check("BATCH: twenty landings in a second: at most 6 rebuilds a row (20 each before)", bC <= 6 and bW <= 6, bC .. "/" .. bW)
check("BATCH: still rebuilt while the batch lands (at least 3 a row)", bC >= 3 and bW >= 3, bC .. "/" .. bW)
local lastC, lastW
for i = 1, 30 do
    frame()
    local a, b = both()
    if a then lastC = i end
    if b then lastW = i end
    if lastC and lastW then break end
end
check("BATCH: the last count shows within 250 ms and two frames of the batch's end", lastC and lastW and lastC <= 17 and lastW <= 17,
    tostring(lastC) .. "/" .. tostring(lastW))
check("BATCH: the rows show the final counts", charC._cc.sigN1 == #main.things and worldC._cc.sigN1 == #crate.things)

print(string.format("  ten seconds standing: %d / %d row builds (20 before: 10 each, both on the same frames)", nC, nW))
print(string.format("  a one-second batch, 20 landings: %d / %d row builds (20 each before)", bC, bW))
print("cc_beat_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
