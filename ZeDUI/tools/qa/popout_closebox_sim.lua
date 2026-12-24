-- ZeDUI/tools/qa/popout_closebox_sim.lua
-- (Dec 1 2026, the director: "All of our own appliance faces and books. Anything that pops out as its own thing needs
-- a closing box, an X box.") The pop-outs' close box: the shared atom in AtomExtensions.lua (closeBoxRect, inCloseBox,
-- popCloseDraw / popCloseDown / popCloseUp / popCloseLid), ZeD_Window's title bar on the same rect and hit test, and
-- each surface's mouse handlers: a press and release on its box runs the surface's own close path, a release off the
-- box does nothing. The handlers are read out of the real files and run against stub panels (the surfaces' files need
-- the game to load whole).

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]popout_closebox_sim%.lua$", "")
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if ok then print("ok   " .. name) else failed = failed + 1; print("FAIL " .. name .. (detail and (" (" .. tostring(detail) .. ")") or "")) end
end
local function read(p) local f = assert(io.open(ROOT .. p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r\n", "\n")) end
local DIR = "42/media/lua/client/ZeD/"

-- the tokens the atom reads (a 2x UI: the box 26 px)
local function color(r, g, b) return { r = r, g = g, b = b, a = 1 } end
ZeD = { T = { closeBoxSz = 26, hair = 2, px = function(n) return n * 2 end, sp = { sm = 8 },
              surf2 = color(0.8, 0.8, 0.8), hover = { r = 0, g = 0, b = 0, a = 0.1 }, borderS = color(0, 0, 0),
              textDim = color(0.3, 0.3, 0.3) } }
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(ROOT .. DIR .. "AtomExtensions.lua")
local A = ZeD.Atoms
check("the atom loads", type(A.closeBoxRect) == "function" and type(A.inCloseBox) == "function" and type(A.popCloseDraw) == "function"
    and type(A.popCloseDown) == "function" and type(A.popCloseUp) == "function" and type(A.popCloseLid) == "function")

-- ---------------------------------------------------------------------------
-- THE RECT AND THE HIT
-- ---------------------------------------------------------------------------
local r = A.closeBoxRect(10, 20)
check("closeBoxRect: T.closeBoxSz square at (x, y)", r.x == 10 and r.y == 20 and r.w == 26 and r.h == 26)
local same = A.closeBoxRect(3, 4, r)
check("closeBoxRect fills the table it is given", same == r and r.x == 3 and r.y == 4)
ZeD.T.closeBoxSz = 15
A.closeBoxRect(3, 4, r)
check("the size is read fresh (the scale or text size moved)", r.w == 15 and r.h == 15)
ZeD.T.closeBoxSz = 26
A.closeBoxRect(10, 20, r)
check("inCloseBox: inside", A.inCloseBox(r, 23, 33))
check("inCloseBox: the edges count (ZeD_Window's test)", A.inCloseBox(r, 10, 20) and A.inCloseBox(r, 36, 46))
check("inCloseBox: a pixel off is out", not A.inCloseBox(r, 9, 30) and not A.inCloseBox(r, 37, 30) and not A.inCloseBox(r, 20, 47))
check("inCloseBox: no rect, no hit", not A.inCloseBox(nil, 0, 0) and not A.inCloseBox(r, nil, 30))
check("popCloseLid: the box and a 6u gap", A.popCloseLid() == 26 + 12)   -- (3u before punch 351: a pressed thing stands 6 clear of a line)

-- ---------------------------------------------------------------------------
-- DRAW, PRESS, RELEASE on a stub panel
-- ---------------------------------------------------------------------------
local drawn = {}
local realDraw = A.drawCloseBox
A.drawCloseBox = function(panel, x, y, size, hovered) drawn[#drawn + 1] = { x = x, y = y, size = size, hovered = hovered } end
local function panel()
    local p = { mx = -100, my = -100, over = true, closed = 0 }
    p.getMouseX = function(self) return self.mx end
    p.getMouseY = function(self) return self.my end
    p.isMouseOver = function(self) return self.over end
    p.drawRect = function() end
    p.drawRectBorder = function() end
    return p
end
local p = panel()
-- (the box waits three drawn frames after a surface comes up: QA Dec 1, the box drew before its face)
A.popCloseDraw(p, 0, 0)
check("popCloseDraw: nothing drawn on the first frame", drawn[1] == nil)
A.popCloseDraw(p, 0, 0); A.popCloseDraw(p, 0, 0)
check("popCloseDraw keeps the rect on the panel", p._popClose and p._popClose.x == 0 and p._popClose.w == 26)
check("popCloseDraw draws ZeD_Window's box, no wash off it", drawn[1] and drawn[1].size == 26 and drawn[1].hovered == false)
p.mx, p.my = 5, 5
A.popCloseDraw(p, 0, 0)
check("the pointer on it: the hover wash", drawn[2].hovered == true)
p.over = false
A.popCloseDraw(p, 0, 0)
check("a panel over it holds the pointer: no wash", drawn[3].hovered == false)
check("a press off the box is not the box's", A.popCloseDown(p, 40, 40) == false and p._popCloseHeld == nil)
local shut, held = A.popCloseUp(p, 5, 5)
check("a release with no press on the box: nothing", shut == false and held == false)
check("a press on the box is held", A.popCloseDown(p, 5, 5) == true and p._popCloseHeld == true)
shut, held = A.popCloseUp(p, 5, 5)
check("released on the box: it closes", shut == true and held == true and p._popCloseHeld == nil)
A.popCloseDown(p, 5, 5)
shut, held = A.popCloseUp(p, 60, 60)
check("released off the box: held, no close", shut == false and held == true)
A.drawCloseBox = realDraw

-- the real drawing still runs on a stub panel
local okDraw = pcall(realDraw, panel(), 0, 0, 26, true)
check("drawCloseBox draws on a stub panel", okDraw)

-- ---------------------------------------------------------------------------
-- ZeD_Window's title bar on the same rect and test
-- ---------------------------------------------------------------------------
local ORG = read(DIR .. "Organisms.lua")
check("ZeD_Window:closeRect is closeBoxRect", ORG:find("return ZeD.Atoms.closeBoxRect(T.sp.sm, math.floor((self:titleBarHeight() - T.closeBoxSz) / 2), cb)", 1, true) ~= nil)
check("ZeD_Window's title bar hit is inCloseBox", ORG:find("local inside = ZeD.Atoms.inCloseBox(cb, mx, my)", 1, true) ~= nil)
check("ZeD_Window draws drawCloseBox", ORG:find("ZeD.Atoms.drawCloseBox(self, cb.x, cb.y, cb.w, self._closeHover)", 1, true) ~= nil)

-- ---------------------------------------------------------------------------
-- EACH SURFACE: its handlers, out of its file, on a stub
-- ---------------------------------------------------------------------------
-- a top-level function (header line to the first "end" at the line's start; a one-line function is its line)
local function extract(src, header)
    local s = src:find("\n" .. header, 1, true)
    if not s then return nil end
    s = s + 1
    local eol = src:find("\n", s, true) or #src
    local line = src:sub(s, eol - 1)
    if line:match("%send%s*$") then return line end
    local e = src:find("\nend\n", s, true)
    if not e then return nil end
    return src:sub(s, e + 4)
end

-- name, file, class, the close path's global (nil: self:close()), the box's place in a sample frame, where the face starts
local SURF = {
    { name = "machine face pop-out", file = "TwoWayFull.lua", class = "ZeD_TwoWayFull", draw = "A.popCloseDraw(self, 0, 0)",
      lidOk = { "local h = lid + fh + sh + gap + stripH", "D.drawFace(self, 0, lid, k," } },
    { name = "car radio", file = "ZeD_CarRadio.lua", class = "ZeD_CarRadio", draw = "ZeD.Atoms.popCloseDraw(self, 0, 0)",
      lidOk = { "local cv = P.canvas(self, 0, lid, s)", "y = lid + c.y * s", "PF.draw(CB, self, 0, lid + headH, face)" } },
    { name = "siren controller", file = "ZeD_SirenController.lua", class = "ZeD_SirenController", draw = "ZeD.Atoms.popCloseDraw(self, 0, 0)",
      lidOk = { "local cv = P.canvas(self, 0, lid, s)", "y = lid + c.y * s", "local y = lid + pad + fh1 + gap" } },
    { name = "seat pop-out", file = "ZeD_SeatPopout.lua", class = "ZeD_SeatPopout", draw = "ZeD.Atoms.popCloseDraw(self, g.close.x, g.close.y)",
      lidOk = { "local cabY = ZeD.Atoms.popCloseLid()", "g.close = { x = cabX, y = 0 }" } },
    { name = "survival guide book", file = "ZeD_SurvivalGuideBook.lua", class = "ZeD_GuideBook", closer = "B", closeFn = "close",
      draw = "ZeD.Atoms.popCloseDraw(self, bk.x + T.sp.sm, bk.y + T.sp.sm)", lidOk = {} },
    { name = "This Is Your Life journal", file = "ModSupport/TIYL_JournalBook.lua", class = "ZeD_TIYLBook", closer = "J", closeFn = "closeBook",
      draw = "ZeD.Atoms.popCloseDraw(self, math.floor(self:ax(CLOSE_AT.x)), math.floor(self:ay(CLOSE_AT.y)))",
      lidOk = { "local CLOSE_AT = { x = 158, y = 88 }" } },
}

for _, sf in ipairs(SURF) do
    local src = read(DIR .. sf.file)
    check(sf.name .. ": draws its close box each frame", src:find(sf.draw, 1, true) ~= nil)
    for _, s in ipairs(sf.lidOk) do check(sf.name .. ": " .. s, src:find(s, 1, true) ~= nil) end
    -- the class and the close path, stubbed
    local cls = {}
    _G[sf.class] = cls
    local calls = {}
    if sf.closer then
        _G[sf.closer] = { [sf.closeFn] = function(pn) calls[#calls + 1] = pn end }
    end
    local loaded = 0
    for _, h in ipairs({ "onMouseDown", "onMouseUp", "onMouseUpOutside" }) do
        local code = extract(src, "function " .. sf.class .. ":" .. h .. "(")
        if code then
            local fn, err = loadstring(code, "=" .. sf.file .. ":" .. h)
            if fn then fn(); loaded = loaded + 1 else print("   (" .. tostring(err) .. ")") end
        end
    end
    check(sf.name .. ": its mouse handlers read out of the file", loaded == 3 and cls.onMouseDown and cls.onMouseUp and cls.onMouseUpOutside, loaded)
    if cls.onMouseDown and cls.onMouseUp then
        local o = setmetatable(panel(), { __index = cls })
        o.playerNum = 0
        o.getIsVisible = function() return true end
        if not sf.closer then o.close = function(self) calls[#calls + 1] = self end end
        o.mx, o.my = 4, 4
        A.popCloseDraw(o, 0, 0)
        -- a click on the box: the press is the box's, the release closes through the surface's own path
        local okD, rD = pcall(cls.onMouseDown, o, 4, 4)
        check(sf.name .. ": a press on the box is taken", okD and rD == true and o._popCloseHeld == true, rD)
        local okU, eU = pcall(cls.onMouseUp, o, 4, 4)
        check(sf.name .. ": the release on the box runs its close path once", okU and #calls == 1, okU and #calls or eU)
        if sf.closer then check(sf.name .. ": the close path gets the player", calls[1] == 0) end
        -- pressed on the box, let go off it: nothing
        calls = {}
        if not sf.closer then o.close = function(self) calls[#calls + 1] = self end
        else _G[sf.closer] = { [sf.closeFn] = function(pn) calls[#calls + 1] = pn end } end
        pcall(cls.onMouseDown, o, 4, 4)
        local okO = pcall(cls.onMouseUp, o, 400, 400)
        check(sf.name .. ": pressed on the box, released off it: no close", okO and #calls == 0 and o._popCloseHeld == nil, #calls)
        pcall(cls.onMouseDown, o, 4, 4)
        local okX = pcall(cls.onMouseUpOutside, o, -50, -50)
        check(sf.name .. ": released outside the panel: no close, the press let go", okX and #calls == 0 and o._popCloseHeld == nil)
    end
    _G[sf.class] = nil
    if sf.closer then _G[sf.closer] = nil end
end

print("popout_closebox_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
