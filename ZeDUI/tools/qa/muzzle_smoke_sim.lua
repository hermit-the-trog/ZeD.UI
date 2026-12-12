-- ZeDUI/tools/qa/muzzle_smoke_sim.lua  (1.2, Dec 11 2026): Muzzle Smoke's preview under its slider in ZeD's Options
-- (ModSupport/MuzzleSmoke.lua; ZeD_MainMenuOptions.lua's "custom" row), no game running. A stand-in for the mod's
-- particle functions and its slider option.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/muzzle_smoke_sim.lua
local ROOT = "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function ok(c, name, d)
    checks = checks + 1
    if not c then failed = failed + 1; io.write("FAIL " .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "") .. "\n") end
end
local realPrint, PRINTED = print, {}
print = function(...) PRINTED[#PRINTED + 1] = tostring((...)) end
local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local function jlist(t) return { size = function() return #t end, get = function(_, i) return t[i + 1] end } end

local SLIDER = { getCurrentValue = function(s) return s.v end, v = 40 }
local SPAWNED, DRAWN, STENCIL
local function fresh(active, withMod)
    PRINTED, SPAWNED, DRAWN, STENCIL = {}, nil, {}, nil
    require = function() end
    getActivatedMods = function() return jlist(active) end
    getText = function(k) return k == "UI_MS_Preview" and "Play" or k end
    UIManager = { getMillisSinceLastRender = function() return 100 end }
    ZeD = { T = { px = function(n) return n end, surf1 = { r = 0.1, g = 0.1, b = 0.1 }, borderS = {}, accent = { r = 1, g = 0.5, b = 0 }, buttonH = 22 },
            Atoms = { frame = function() end }, Molecules = { buttonW = function(t) return 10 * #t end },
            MainMenu = { drawBtn = function(_, b) DRAWN.btn = b end, clickSound = function() end,
                         optionRows = function() return { { kind = "header", text = "Muzzle Smoke" }, { kind = "slider", control = SLIDER }, { kind = "tick" } } end } }
    MuzzleSmoke, MuzzleSmokeOptions = nil, nil
    if withMod then withMod() end
    assert(loadfile(ROOT .. "ModSupport/MuzzleSmoke.lua"))()
    return ZeD.MainMenu
end
local function theMod()
    MuzzleSmokeOptions = { smokeAmount = { element = SLIDER } }
    MuzzleSmoke = { initialized = false, textures = { { "t1" } },
        loadTextures = function() return true end,
        spawnBurstInto = function(list, x, y, z, dx, dy, sc, sup, out, amt)
            SPAWNED = amt
            for i = 1, 3 do list[#list + 1] = { x = 0.1 * i, y = 0, z = 0, age = 0, life = 1, family = 1, frame = 1, peakAlpha = 0.5, baseSize = 10 } end
        end,
        updateParticle = function(p, dt) p.age = p.age + dt end,
        particleSize = function(p) return p.baseSize end,
        particleAlpha = function() return 1 end }
end
local win = { drawRect = function() end, drawTextureScaled = function(_, t) DRAWN[#DRAWN + 1] = t end,
              setStencilRect = function(_, x, y, w, h) STENCIL = { x, y, w, h } end }
local clip = { y = 0, h = 1000 }

-- without the mod: rows as they were
local MM = fresh({ "ZeD_UI" })
local rows = MM.optionRows({})
ok(#rows == 3, "no mod: the page's rows untouched", #rows)

-- with the mod: a preview row right under its slider
MM = fresh({ "ZeD_UI", "MuzzleSmoke" }, theMod)
rows = MM.optionRows({})
ok(#rows == 4 and rows[3].kind == "custom", "the preview row follows the slider", rows[3] and rows[3].kind)
local r = rows[3]
ok(type(r.h) == "function" and r.h() > 0, "it is as tall as its box")
local bx, by, bw, bh = r.draw(win, 100, 50, 600, 160, clip)
ok(bx == 100 and bw == 330 and bh == 150, "the box at the control's place", tostring(bx) .. " " .. tostring(bw))
ok(DRAWN.btn and DRAWN.btn.text == "Play", "the mod's own word on the play button")
ok(#DRAWN == 0, "no smoke before a press")
r.activate()
ok(SPAWNED == 0.4, "a press makes a burst at the slider's amount", SPAWNED)
ok(MuzzleSmoke.initialized == true, "the mod's textures loaded at the main menu")
r.draw(win, 100, 50, 600, 160, clip)
ok(#DRAWN == 3, "the burst drawn", #DRAWN)
ok(STENCIL and STENCIL[1] == 101 and STENCIL[3] == 328, "clipped to the box")
for _ = 1, 12 do r.draw(win, 100, 50, 600, 160, clip) end
DRAWN = {}
r.draw(win, 100, 50, 600, 160, clip)
ok(#DRAWN == 0, "the smoke clears when its life is over", #DRAWN)

-- the mod's errors: caught, said once, ZeD's window goes on
MuzzleSmoke.spawnBurstInto = function() error("boom") end
for _ = 1, 4 do r.activate() end
local said = 0
for _, l in ipairs(PRINTED) do if l:find("[ZeD] MuzzleSmoke: ", 1, true) then said = said + 1 end end
ok(said == 1, "an error is said once", said)

-- ZeD's Options window knows the row
local src = slurp(ROOT .. "ZeD_MainMenuOptions.lua")
ok(src:find('r.kind == "custom" then return r.h and r.h()', 1, true) ~= nil, "rowHeight asks the row")
ok(src:find('pcall(r.draw, win, x, y, w, h, clip)', 1, true) ~= nil, "drawControl draws it in pcall")
ok(src:find('elseif r.kind == "custom" then if r.activate then r.activate() end', 1, true) ~= nil, "A on the row runs it")

-- a custom row's stencils can't hide the rest of the page (QA, Dec 11: with the preview on its page the help band and
-- the foot buttons were gone). The game counts stencil levels: the list sets one, and every set a row leaves standing,
-- or a set the window itself made after the row, keeps the level up, so all drawn after fails the test.
do
    local body = src:match("\nlocal function drawCustomRow%(.-\nend\n")
    ok(body ~= nil, "drawControl draws a custom row through drawCustomRow")
    local draw = body and assert(loadstring((body:gsub("\nlocal function drawCustomRow%(", "\nreturn function(", 1))))()
    local level, repainted = 0, {}
    local W = {}
    W.__index = W
    function W:setStencilRect() level = level + 1 end
    function W:clearStencilRect() level = level - 1 end
    function W:repaintStencilRect(x, y, w, h) repainted[#repainted + 1] = { x, y, w, h } end
    function W:drawRect() end
    function W:drawTextureScaled() end
    local page = setmetatable({}, W)
    local function row(fn) return { draw = fn } end
    if draw then
        -- the list's own stencil
        page:setStencilRect()
        -- 1 the preview, playing: sets its clip and leaves it
        MM = fresh({ "ZeD_UI", "MuzzleSmoke" }, theMod)
        local pr = MM.optionRows({})[3]
        pr.activate()
        local okd, bx, _, bw = draw(page, pr, 100, 50, 600, 160, clip)
        ok(okd and bx == 100 and bw == 330, "the preview's box comes back")
        ok(level == 1, "the preview's clip is cleared: back at the list's level", level)
        ok(#repainted == 1 and repainted[1][1] == 101 and repainted[1][3] == 328, "and its rect repainted at that level")
        ok(rawget(page, "setStencilRect") == nil and rawget(page, "clearStencilRect") == nil, "the window's own functions are back")
        -- 2 a row that sets two and errors
        repainted = {}
        okd = draw(page, row(function(w) w:setStencilRect(0, 0, 10, 10); w:setStencilRect(0, 0, 5, 5); error("boom") end), 0, 0, 100, 40, clip)
        ok(okd == false and level == 1, "an error after two sets: both cleared", level)
        -- 3 a row that clears more than it set: the list's stays
        okd = draw(page, row(function(w) w:setStencilRect(0, 0, 10, 10); w:clearStencilRect(); w:clearStencilRect(); w:clearStencilRect() end), 0, 0, 100, 40, clip)
        ok(okd and level == 1, "clears beyond its own: the list's stencil stays", level)
        -- 4 a rect outside the row and the list's band is cut to them
        repainted = {}
        draw(page, row(function(w) w:setStencilRect(-50, -50, 400, 2000) end), 10, 20, 100, 40, { y = 0, h = 500 })
        local q = repainted[1]
        ok(q and q[1] == 10 and q[2] == 0 and q[3] == 100 and q[4] == 500, "the repaint stays in the row and the band", q and table.concat(q, " "))
        -- 5 a row with no stencil: nothing set, nothing cleared
        repainted = {}
        draw(page, row(function() return 1, 2, 3, 4 end), 0, 0, 100, 40, clip)
        ok(level == 1 and #repainted == 0, "a plain row: the stencil untouched")
        page:clearStencilRect()
        ok(level == 0, "the list's clear brings the page back to the bottom: the help band and the foot draw")
    end
end

print = realPrint
print(string.format("muzzle_smoke_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
