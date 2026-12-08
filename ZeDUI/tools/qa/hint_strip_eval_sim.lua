-- ZeDUI/tools/qa/hint_strip_eval_sim.lua  (Dec 7 2026, Build): the keyboard hint strip's prompt reads (ZeD_HintStrip.lua
-- keyPrompts), after QA's lag measuring: the game's prompt rules cost 1 to 3 ms a run at five runs a second, and the hints
-- were made again every frame. Runs the real file against a stand-in game:
--   * standing where he was: the rules run once a second, not five times; the hints are the same every frame between
--   * a step to another square or a turn: read again at the 200 ms beat, as before
--   * the Interact key: read again on the next frame (a door's Open turns to Close at once), whatever the strip's mode
--   * a right-click: read again on the next frame
--   * the words: the key's prompt and the right-click's More, as before
-- Run from the repo root:  lua51 ZeDUI/tools/qa/hint_strip_eval_sim.lua

local pass, fail = 0, 0
local function ok(c, name) if c then pass = pass + 1 else fail = fail + 1; io.write("FAIL " .. name .. "\n") end end
print = function() end

local NOW = 100000   -- (the game's clock is far past 0)
function getTimestampMs() return NOW end
local RUNS = 0
local SQ1, SQ2 = { name = "sq1" }, { name = "sq2" }
local N, E = { name = "N" }, { name = "E" }
local PLAYER = { sq = SQ1, dir = N }
function PLAYER:getCurrentSquare() return self.sq end
function PLAYER:getDir() return self.dir end
function PLAYER:isDead() return false end
function PLAYER:isAsleep() return false end
function getSpecificPlayer() return PLAYER end
local PROMPT = "Open door"
ISButtonPrompt = {}
ISButtonPrompt.openDoor = function() end
ISButtonPrompt.closeDoor = function() end
function ISButtonPrompt:new(pn) return setmetatable({}, { __index = self }) end
function ISButtonPrompt:clearButtonBindings() self.aPrompt, self.aFunc = nil, nil end
function ISButtonPrompt:getBestInteractButtonAction()
    RUNS = RUNS + 1
    self.aPrompt = PROMPT
    self.aFunc = (PROMPT == "Open door") and ISButtonPrompt.openDoor or ISButtonPrompt.closeDoor
end
local KEY_E = 18
function getCore() return { getKey = function(_, b) return b == "Interact" and KEY_E or 0 end } end
function getKeyName(code) return code == KEY_E and "E" or "?" end
function getText(k) return k == "IGUI_mouse_btn_1" and "Right-click" or k end
UIManager = { getSpeedControls = function() return { getCurrentGameSpeed = function() return 1 end } end }
function getFocusForPlayer() return nil end
JoypadState = { players = {} }
local HANDLERS = {}
Events = setmetatable({}, { __index = function(t, k) local e = { Add = function(f) HANDLERS[k] = f end }; rawset(t, k, e); return e end })
ZeD = { tr = function(k) return k == "UI_ZeD_Hint_More" and "More" or k end, Settings = { hintStripMode = function() return "always" end } }
ZeD_Panel = { derive = function() return setmetatable({}, { __index = function() return function() end end }) end }
function getFileReader() return nil end
function getFileWriter() return nil end

dofile("42/media/lua/client/ZeD/ZeD_HintStrip.lua")
local H = ZeD.HintStrip

local function frame(ms) NOW = NOW + (ms or 16); return H.prompts(0) end

-- the first frame reads the rules
local p = frame()
ok(RUNS == 1, "1: the first frame reads the game's rules")
ok(p and #p == 2 and p[1].glyph == "E" and p[1].label == "Open door" and p[2].label == "More", "1: the hints: E Open door, Right-click More")

-- standing: 2 seconds at 60 frames
local before = RUNS
local same = true
for i = 1, 130 do   -- (2.08 s)
    local q = frame()
    if i < 60 and not (q and q[1] == p[1] and q[2] == p[2]) then same = false end   -- (inside the first second: the kept hints)
    if not (q and q[1].label == "Open door" and q[2].label == "More") then same = false end
end
ok(RUNS - before == 2, "2: standing two seconds: the rules run twice, not ten times (ran " .. (RUNS - before) .. ")")
ok(same, "2: the same hints every frame between runs (kept, not made again)")

-- a step: read at the next 200 ms beat
before = RUNS
PLAYER.sq = SQ2
for i = 1, 13 do frame() end    -- 208 ms
ok(RUNS - before == 1, "3: a step to another square: read again within 200 ms")
before = RUNS
PLAYER.dir = E
for i = 1, 13 do frame() end
ok(RUNS - before == 1, "3: a turn: read again within 200 ms")

-- the Interact key: next frame
for i = 1, 20 do frame() end
before = RUNS
PROMPT = "Close door"
HANDLERS.OnKeyPressed(KEY_E)
NOW = NOW + 200   -- (the 200 ms floor still holds between runs)
local q = frame()
ok(RUNS - before == 1 and q[1].label == "Close door", "4: the Interact key: read again at once, Close door shows")
before = RUNS
HANDLERS.OnKeyPressed(99)
frame(); frame()
ok(RUNS - before == 0, "4: another key: no extra read")

-- a right-click: next frame
before = RUNS
HANDLERS.OnRightMouseDown()
NOW = NOW + 200
frame()
ok(RUNS - before == 1, "5: a right-click: read again at once")

-- the wiring in the file
local SRC = io.open("42/media/lua/client/ZeD/ZeD_HintStrip.lua", "rb"):read("*a")
ok(SRC:find("EVAL_IDLE_MS = 1000", 1, true) ~= nil and SRC:find("EVAL_MS = 200", 1, true) ~= nil, "6: 200 ms moving, 1000 ms standing")

io.write(string.format("hint_strip_eval: %d checks passed, %d failed\n", pass, fail))
