-- ZeDUI/tools/qa/tab_label_click_sim.lua  (Dec 10 2026): a tab's name beside the strip goes when the tab is clicked.
-- The REAL Atoms.lua (the hint layer) and Balloon.lua on stubs; a window with one tab, the pointer on it.
--   SHOWN   the pointer on the tab past the pause: its name shows
--   CLICK   the click: the name goes, and stays gone as the drawer opens and the strip slides from under the pointer
--   STILL   a strip that does not move: the name stays gone while the pointer rests there, and shows again on the
--           pointer's next visit; a click before the pause was over brings no name either; another tab's name shows
--   WIRED   both windows' tab strips say so on a tab's click
-- Run from the repo root:  lua51 ZeDUI/tools/qa/tab_label_click_sim.lua
-- It prints FAIL lines and a last line "tab_label_click_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]tab_label_click_sim%.lua$", "")
local Z = ROOT .. "42/media/lua/client/ZeD/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function noop() end

local NOW, MX, MY = 100000, -1, -1
function getTimestampMs() return NOW end
function getMouseX() return MX end
function getMouseY() return MY end
local CORE = { getScreenWidth = function() return 1920 end, getScreenHeight = function() return 1080 end }
function getCore() return CORE end
require = noop
Events = setmetatable({}, { __index = function(t, k) local e = { Add = noop, Remove = noop }; rawset(t, k, e); return e end })
UIFont = setmetatable({}, { __index = function(_, k) return k end })

local names = {}   -- the words drawn this frame
local function newPanel(x, y, w, h, parent)
    local p = { x = x, y = y, w = w, h = h, parent = parent, javaObject = { setConsumeMouseEvents = noop } }
    for _, f in ipairs({ "initialise", "instantiate", "drawRect", "drawRectBorder", "drawTextureScaledAspect", "drawTextZ" }) do p[f] = noop end
    function p:getAbsoluteX() return (self.parent and self.parent:getAbsoluteX() or 0) + self.x end
    function p:getAbsoluteY() return (self.parent and self.parent:getAbsoluteY() or 0) + self.y end
    function p:getWidth() return self.w end
    function p:getHeight() return self.h end
    function p:setWidth(v) self.w = v end
    function p:setHeight(v) self.h = v end
    function p:drawText(s) names[#names + 1] = s end
    return p
end
ISPanel = { new = function(self, x, y, w, h) return newPanel(x, y, w, h) end }
function ISPanel:derive(name) return setmetatable({ Type = name }, { __index = self }) end
ISUIElement = ISPanel

local GREY = { r = 0.5, g = 0.5, b = 0.5, a = 1 }
ZeD = {}
ZeD.T = setmetatable({ hair = 1, borderW = 1, px = function(n) return n end, line = function(n) return n end },
    { __index = function(t, k) if k:sub(1, 4) == "font" then return { px = 13 } end; return GREY end })
ZeD.TM = {
    MeasureStringX = function(_, f, s) return #tostring(s) * 7 end,
    MeasureStringY = function() return 16 end,
    getFontHeight = function() return 16 end,
}
ZeD.Text = { measureEpoch = function() return 1 end }
for _, f in ipairs({ "Balloon.lua", "Atoms.lua" }) do
    ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
    local ok, err = pcall(dofile, Z .. f)
    check(f .. " loads", ok, err)
end
local A = ZeD.Atoms

-- the World window at 1400: its strip is at its right, the name to the strip's left
local win, layer
local tabY = 60
local function newWindow()
    win = newPanel(1400, 100, 400, 600)
    layer = A.newHintLayer(win, "_tabHintCand")
    layer.parent, layer.w, layer.h = win, 400, 600
    NOW = NOW + 1000
end
-- one frame: the strip says which tab is under the pointer, the layer draws
local function frame(ms)
    NOW = NOW + (ms or 16)
    names = {}
    local sx = win.x + win.w - 30
    for i, id in ipairs({ "maps", "forage" }) do
        local y = win.y + tabY + (i - 1) * 30
        if MX >= sx and MX < sx + 30 and MY >= y and MY < y + 30 then
            win._tabHintCand = { key = "tab:" .. id, text = id, x = win.w - 30, y = y - win.y, w = 30, h = 30, side = "l" }
        end
    end
    layer:render()
    return table.concat(names, ",")
end
local function frames(ms)
    local out
    for _ = 1, math.floor(ms / 16) do out = frame(16) end
    return out
end
local function click(id)
    if A.hushHint then A.hushHint(win, "_tabHintCand", "tab:" .. id) end
end

-- SHOWN, CLICK
newWindow()
MX, MY = win.x + win.w - 25, win.y + tabY + 15
check("SHOWN: nothing at once", frame() == "", names[1])
check("SHOWN: the name after the pause", frames(600) == "maps", names[1])
click("maps")
check("CLICK: the name goes", frame() == "", names[1])
local stray = ""
for _ = 1, 12 do   -- the drawer opens: the window grows to the right, the strip goes with it
    win.w = win.w + 20
    stray = stray .. frame()
end
check("CLICK: gone while the strip slides", stray == "", stray)
check("CLICK: gone with the pointer left where the name was", frames(600) == "", names[1])

-- the click before the pause was over
newWindow()
MX, MY = -1, -1
frames(400)
MX, MY = win.x + win.w - 25, win.y + tabY + 15
frames(380)
click("maps")
check("STILL: a click before the pause was over brings no name", frames(600) == "", names[1])

-- STILL
newWindow()
MX, MY = -1, -1
frames(400)
MX, MY = win.x + win.w - 25, win.y + tabY + 15
frames(600)
click("maps")
check("STILL: gone while the pointer rests on the tab", frames(800) == "", names[1])
MY = MY + 30
check("STILL: another tab's name shows", frames(600) == "forage", names[1])
MY = MY - 30
check("STILL: and the first one's on the next visit", frames(600) == "maps", names[1])

-- WIRED
for _, f in ipairs({ "ZeD_CharacterWindow.lua", "ZeD_WorldWindow.lua" }) do
    local h = io.open(Z .. f, "rb")
    local s = h and h:read("*a") or ""
    if h then h:close() end
    check("WIRED: " .. f, s:find('local tabId = zid:sub%(5%)%s+ZeD%.Atoms%.hushHint%(win, "_tabHintCand", zid%)') ~= nil)
end

print("tab_label_click_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
