-- ZeDUI/tools/qa/balloon_line_sim.lua  (Nov 28 2026): a balloon over a window's structure line (Hermit: "the line is
-- drawing over the bubbles"). The Character and World windows draw the drawer's divider after all their children, so
-- a balloon drawn by a child (the hint layer, the overlay's hover box) used to sit under it. Balloon.lua is loaded on
-- stubs; panels write down every rect.
--   COVER   B.draw keeps the balloon's cover in screen px: the box, its shadow and its tail (above, below, right, left)
--   SKIP    B.lineAround leaves out the cover's rows when the balloon was drawn this frame inside the window, and
--           draws the line whole when the balloon is elsewhere, in another window, off the line or a frame old
-- Run from the repo root: lua51 ZeDUI/tools/qa/balloon_line_sim.lua
local LUA = "42/media/lua/"
local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local pass, fail = 0, 0
local function ok(c, name) if c then pass = pass + 1 else fail = fail + 1; print("FAIL " .. name) end end

local NOW = 100000
function getTimestampMs() return NOW end
function getMouseX() return -1 end
function getMouseY() return -1 end
local CORE = { getScreenWidth = function() return 1920 end, getScreenHeight = function() return 1080 end }
function getCore() return CORE end
require = function() end
UIFont = setmetatable({}, { __index = function(_, k) return k end })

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
ZeD.Atoms = {
    isAncestor = function(anc, p) local n = 0; while p and n < 64 do if p == anc then return true end; p = p.parent; n = n + 1 end; return false end,
    drawHardShadow = function() end, frame = function() end,
}
local okB, errB = pcall(function() assert(loadstring(slurp(LUA .. "client/ZeD/Balloon.lua")))() end)
ok(okB, "Balloon.lua loads: " .. tostring(errB))
local B = ZeD.Balloon

local function panel(x, y, w, h, parent)
    local p = { x = x, y = y, w = w, h = h, parent = parent, rects = {} }
    function p:getAbsoluteX() return (self.parent and self.parent:getAbsoluteX() or 0) + self.x end
    function p:getAbsoluteY() return (self.parent and self.parent:getAbsoluteY() or 0) + self.y end
    function p:getWidth() return self.w end
    function p:getHeight() return self.h end
    function p:drawRect(rx, ry, rw, rh) self.rects[#self.rects + 1] = { rx, ry, rw, rh } end
    function p:drawRectBorder() end
    function p:drawText() end
    function p:drawTextZ() end
    function p:drawTextureScaledAspect() end
    return p
end
local function bbox(p)
    local ax, ay = p:getAbsoluteX(), p:getAbsoluteY()
    local x0, y0, x1, y1 = 1e9, 1e9, -1e9, -1e9
    for _, r in ipairs(p.rects) do
        x0, y0 = math.min(x0, ax + r[1]), math.min(y0, ay + r[2])
        x1, y1 = math.max(x1, ax + r[1] + r[3]), math.max(y1, ay + r[2] + r[4])
    end
    return x0, y0, x1, y1
end

-- COVER: every rect the balloon drew lies inside the cover, on each side
local win = panel(200, 100, 900, 700)
local layer = panel(0, 0, 900, 700, win)
for _, side in ipairs({ "above", "below", "right", "left" }) do
    layer.rects = {}
    local a = { x = 600, y = 500, w = 40, h = 20 }
    NOW = NOW + 1000
    local x = B.draw(layer, { kind = "plain", title = "Transfer all to the floor" }, a, side, { key = "s:" .. side, noClaim = true })
    ok(x ~= nil, "COVER " .. side .. ": the balloon drew")
    local cv = B._cover
    local x0, y0, x1, y1 = bbox(layer)
    ok(cv.p == layer and cv.t == NOW, "COVER " .. side .. ": the cover names the panel and the frame")
    ok(x0 >= cv.x0 and y0 >= cv.y0 and x1 <= cv.x1 and y1 <= cv.y1,
        ("COVER %s: drawn %d,%d-%d,%d inside the cover %d,%d-%d,%d"):format(side, x0, y0, x1, y1, cv.x0, cv.y0, cv.x1, cv.y1))
    ok(cv.y1 - cv.y0 > 16 and cv.x1 - cv.x0 > 20, "COVER " .. side .. ": the cover is the balloon's size, not a point")
end

-- SKIP
local function line(w, x, y0, y1)
    w.rects = {}
    local n = B.lineAround(w, x, y0, y1, 1, 1, 0.5, 0.5, 0.5)
    return n, w.rects
end
local cv = B._cover
cv.p, cv.t, cv.x0, cv.y0, cv.x1, cv.y1 = layer, NOW, 500, 300, 700, 380   -- screen px: the window at 200,100
local n, rs = line(win, 400, 20, 680)    -- screen x 600: through the balloon
ok(n == 2, "SKIP: a balloon across the line splits it in two")
ok(rs[1] and rs[1][2] == 20 and rs[1][2] + rs[1][4] == 200, "SKIP: the top piece stops at the balloon's top (window y 200)")
ok(rs[2] and rs[2][2] == 280 and rs[2][2] + rs[2][4] == 680, "SKIP: the bottom piece starts at the balloon's foot (window y 280)")
for _, r in ipairs(rs) do ok(r[2] + r[4] <= 200 or r[2] >= 280, "SKIP: no piece of the line inside the balloon's rows") end
n, rs = line(win, 100, 20, 680)          -- screen x 300: left of the balloon
ok(n == 1 and rs[1][2] == 20 and rs[1][4] == 660, "SKIP: a balloon off the line leaves it whole")
local other = panel(0, 0, 900, 700)
n = line(other, 400, 20, 680)
ok(n == 1, "SKIP: a balloon in another window leaves this one's line whole")
NOW = NOW + B.COVER_MS + 1
n = line(win, 400, 20, 680)
ok(n == 1, "SKIP: a balloon from a frame before leaves the line whole")
NOW = NOW - B.COVER_MS - 1
cv.y0, cv.y1 = 50, 900                   -- the balloon taller than the line
n = line(win, 400, 20, 680)
ok(n == 0, "SKIP: a balloon over the line's whole run leaves no piece")
cv.p = nil
n = line(win, 400, 20, 680)
ok(n == 1, "SKIP: no balloon, the line whole")

-- the windows use it
for _, f in ipairs({ "ZeD_CharacterWindow.lua", "ZeD_WorldWindow.lua" }) do
    local s = slurp(LUA .. "client/ZeD/" .. f)
    ok(s:find("ZeD.Balloon.lineAround(self, win._dividerX", 1, true) ~= nil, f .. ": the divider draws through B.lineAround")
end

print(("balloon_line_sim: %d passed, %d failed"):format(pass, fail))
if fail > 0 then os.exit(1) end
