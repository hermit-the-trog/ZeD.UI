-- ZeDUI/tools/qa/surface_dots_sim.lua  (Dec 23 2026, Build): punch 349, the dark line one dot wide at the right side of some tabs.
-- The real ZeD_Surface.lua (and ZeD.Molecules.drawTab, ZeD.SubTabs.fit) on a window made of dots, painted as the engine paints:
-- UIElement.DrawTextureScaledCol cuts a rect's place (the panel's, the rect's and the scroll added up) and its size to whole dots
-- each, and setStencilRect does the same. After every frame each dot of the window carries the body or a surface, never neither
-- (the game shows through) and never both (striped at a low opacity), wherever a rect lies and however it is cut.
--   lua ZeDUI/tools/qa/surface_dots_sim.lua     (from the repo's root)
local ROOT = (arg[0]:gsub("\\", "/"):match("^(.*)/ZeDUI/tools/qa/") or ".") .. "/42/media/lua/client/ZeD/"
local n, bad = 0, 0
local function check(what, ok, got) n = n + 1; if not ok then bad = bad + 1; print("FAIL " .. what .. (got ~= nil and ("  got: " .. tostring(got)) or "")) end end
local function src(f) local h = assert(io.open(ROOT .. f, "rb")); local s = h:read("*a"):gsub("\r\n", "\n"); h:close(); return s end
local function fn(s, head, tail) local i = assert(s:find(head, 1, true), head); local _, j = s:find(tail or "\nend\n", i, true); return s:sub(i, j) end
local floor = math.floor

-- the engine: panels, stencils and paint, in dots of the screen
function require() end
local paint, clips = nil, {}
local function cut(x, y, w, h)   -- (a rect on the screen, cut by the stencils set)
    local x0, y0 = floor(x), floor(y)
    local x1, y1 = x0 + floor(w), y0 + floor(h)
    for _, c in ipairs(clips) do x0, y0, x1, y1 = math.max(x0, c[1]), math.max(y0, c[2]), math.min(x1, c[3]), math.min(y1, c[4]) end
    return x0, y0, x1, y1
end
ISUIElement = {}
function ISUIElement:setStencilRect(x, y, w, h) clips[#clips + 1] = { cut(self:getAbsoluteX() + x, self:getAbsoluteY() + y, w, h) } end
function ISUIElement:clearStencilRect() clips[#clips] = nil end
local function panel(parent, x, y, w, h, sx, sy)
    local p = { parent = parent, x = x, y = y, width = w, height = h }
    p.javaObject = { getAbsoluteX = function() return p:getAbsoluteX() end, getAbsoluteY = function() return p:getAbsoluteY() end,
        getXScroll = function() return sx or 0 end, getYScroll = function() return sy or 0 end }
    function p:getAbsoluteX() return (parent and parent:getAbsoluteX() or 0) + (parent and floor(self.x) or self.x) end
    function p:getAbsoluteY() return (parent and parent:getAbsoluteY() or 0) + (parent and floor(self.y) or self.y) end
    function p:getWidth() return self.width end
    function p:getHeight() return self.height end
    function p:drawRect(rx, ry, rw, rh) paint(cut(self:getAbsoluteX() + rx + (sx or 0), self:getAbsoluteY() + ry + (sy or 0), rw, rh)) end
    return setmetatable(p, { __index = ISUIElement })
end

ZeD = { T = { surf1 = { a = 0.6, r = 0, g = 0, b = 0 }, surf2 = { a = 0.6, r = 0, g = 0, b = 0 } } }
assert(loadstring(src("ZeD_Surface.lua")))()
local S = ZeD.Surface

-- two frames of a window: draw() is what its panels draw over the body. What came out of the second, dot by dot
local function frames(win, draw)
    local body, over = {}, {}
    local W, H, wx, wy = win.width, win.height, win:getAbsoluteX(), win:getAbsoluteY()
    local function on(into) return function(x0, y0, x1, y1)
        for y = math.max(y0 - wy, 0), math.min(y1 - wy, H) - 1 do for x = math.max(x0 - wx, 0), math.min(x1 - wx, W) - 1 do into[y * W + x] = true end end
    end end
    for _ = 1, 2 do
        for i = 0, W * H - 1 do body[i], over[i] = nil, nil end
        S.beginFrame(win)
        paint = on(body); S.drawBody(win, 0, 0, W, H)
        paint = on(over); draw()
    end
    local holes, twice, at = 0, 0, nil
    for i = 0, W * H - 1 do
        if body[i] and over[i] then twice = twice + 1 elseif not body[i] and not over[i] then holes = holes + 1; at = at or (i % W .. "," .. floor(i / W)) end
    end
    return holes, twice, at, over
end
local function window(w, h) local win = panel(nil, 137, 91, w, h); win.isZeDWindow = true; return win end

do  -- the tab of QA's pictures: 96.7 dots wide
    local win = window(200, 40)
    local holes, twice, at = frames(win, function() S.fill(win, 20, 5, 96.7, 22) end)
    check("ONE TAB no dot is left bare", holes == 0, holes .. " bare, the first at " .. tostring(at))
    check("ONE TAB no dot is painted twice", twice == 0, twice)
end

do  -- a place added up from font heights, a hair under a whole dot: low on the screen the engine's own sum is the whole dot
    local win = window(200, 160)
    win.x, win.y = 1500, 1000
    local p = panel(win, 6, 4, 180, 150)
    local y = 92 - 2 ^ -45
    local holes, twice, at = frames(win, function() S.fill(p, y, y, 40, 22); S.fill(win, 9 - 2 ^ -49, 3, 40, 22) end)
    check("A HAIR UNDER no dot is left bare", holes == 0, holes .. " bare, the first at " .. tostring(at))
    check("A HAIR UNDER no dot is painted twice", twice == 0, twice)
end

do  -- anywhere: rects at fractions, in panels in panels, scrolled, under stencils, in panels as wide as a fraction
    math.randomseed(349)
    local function r(a, b) local v = a + math.random() * (b - a); return math.random(3) == 1 and floor(v) or v end
    local holes, twice, first = 0, 0, nil
    for k = 1, 400 do
        local win = window(math.random(60, 90), math.random(40, 60))
        local p1 = panel(win, math.random(0, 9), math.random(0, 9), r(30, 50), r(20, 30))
        local p2 = panel(p1, math.random(-3, 9), math.random(-3, 9), r(20, 30), r(12, 20), 0, r(-14, 0))
        local jobs = {}
        for i = 1, math.random(1, 4) do
            local p = ({ win, p1, p2 })[math.random(3)]
            local x, y = r(0, 12), r(0, 12)
            jobs[i] = { p = p, x = x, y = y, w = r(1, p.width - x), h = r(1, p.height - y) }
        end
        local cx, cy = r(0, 5), r(0, 5)
        local clip = { x = cx, y = cy, w = r(8, p1.width - cx), h = r(8, p1.height - cy) }
        local a, b, at = frames(win, function()
            for _, j in ipairs(jobs) do
                if j.p ~= win then p1:setStencilRect(clip.x, clip.y, clip.w, clip.h) end
                if j.p == p2 then p2:setStencilRect(0, 0, p2.width, p2.height) end
                S.fill(j.p, j.x, j.y, j.w, j.h)
                if j.p == p2 then p2:clearStencilRect() end
                if j.p ~= win then p1:clearStencilRect() end
            end
        end)
        holes, twice = holes + a, twice + b
        if a > 0 and not first then first = "window " .. k .. " at " .. at end
    end
    check("ANYWHERE no dot is left bare in 400 windows", holes == 0, holes .. ", the first in " .. tostring(first))
    check("ANYWHERE no dot carries the body and a surface", twice == 0, twice)
end

do  -- a strip of tabs: whole dots wide, each line on its tab's last dot
    local T = ZeD.T
    T.sp, T.tabH, T.borderW, T.fontF2, T.scale = { tabPadX = 14, tabGap = 3 }, 22, 1, "F2", 1
    T.line, T.px = function(v) return v end, function(v) return v end
    for _, k in ipairs({ "borderS", "hover", "textHead", "text", "textDim", "textOnFocus" }) do T[k] = { a = 1, r = 0, g = 0, b = 0 } end
    ZeD.TM = { MeasureStringX = function(_, _, s) return #s * 7.13 end, getFontHeight = function() return 12 end }
    ZeD.Atoms = { textCase = function(s) return s end, surfaceFill = function(...) S.fill(...) end, truncateText = function(s, _, w) return s:sub(1, floor(w / 7.13)) end }
    ZeD.colorAlpha = function(c) return c end
    ZeD.Molecules = {}
    assert(loadstring("local NO_OPTS = {}\n" .. fn(src("Molecules.lua"), "function ZeD.Molecules.drawTab(")))()
    ZeD.SubTabs = {}
    local lib = src("RadioTab.lua")
    local wids, labs = assert(loadstring("local _stTw, _stLab = {}, {}\n" .. fn(lib, "function ZeD.SubTabs.fit(") .. "\nreturn _stTw, _stLab"))()
    local words = { "Options", "Sandbox", "Conflicts", "Files" }
    local win = window(420, 40)
    function win:drawText() end
    local lines, off, whole = {}, 0, true
    local real = win.drawRect
    local holes, twice, at = frames(win, function()
        lines = {}
        local x = 8
        for i, w in ipairs(words) do
            win.drawRect = function(self, rx, ry, rw, rh, ...) if rw == 1 and rx > x then lines[i] = floor(rx) end; return real(self, rx, ry, rw, rh, ...) end
            local tw = ZeD.Molecules.drawTab(win, x, 6, w, i == 2, false, false)
            win.drawRect = real
            if tw ~= floor(tw) then whole = false end
            if lines[i] ~= floor(x) + floor(tw) - 1 then off = off + 1 end
            x = x + tw + 3
        end
    end)
    check("STRIP no dot is left bare", holes == 0, holes .. " bare, the first at " .. tostring(at))
    check("STRIP a tab is whole dots wide", whole)
    check("STRIP each right line is on its tab's last dot", off == 0, off .. " are not")
    local items = {}
    for i, w in ipairs(words) do items[i] = { label = w } end
    for _, avail in ipairs({ 420, 300.4, 200.7, 120.2 }) do
        local first, last, padX = ZeD.SubTabs.fit(items, avail, 2)
        local sum, ok, drawn = 3 * (last - first), true, true
        for i = first, last do sum = sum + wids[i]; ok = ok and wids[i] == floor(wids[i]); drawn = drawn and wids[i] == floor(#labs[i] * 7.13 + padX * 2) end
        check("SUBTABS in " .. avail .. ": whole dots, and they fit", ok and sum <= avail, sum)
        check("SUBTABS in " .. avail .. ": each as wide as drawTab makes it", drawn, table.concat(labs, " "))
    end
end

print("surface_dots_sim: " .. n .. " checks, " .. bad .. " failed")
os.exit(bad == 0 and 0 or 1)
