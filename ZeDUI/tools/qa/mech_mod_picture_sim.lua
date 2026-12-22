-- ZeDUI/tools/qa/mech_mod_picture_sim.lua  (1.2, Dec 11 2026): a vehicle mod's own service picture on ZeD's
-- Mechanics tab (MechModPicture.lua, MechanicsTab.lua's drawFigure), no game running. Stand-ins: a pack vehicle with
-- its own overlay images (ISCarMechanicsOverlay.CarList), a Bonneville Bobber-like mod that wraps renderCarOverlay.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/mech_mod_picture_sim.lua
local ROOT = "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function ok(c, name, d)
    checks = checks + 1
    if not c then failed = failed + 1; io.write("FAIL " .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "") .. "\n") end
end
local realPrint, PRINTED = print, {}
print = function(...) PRINTED[#PRINTED + 1] = tostring((...)) end
local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end

local CALLS
local panel = {}
for _, m in ipairs({ "drawTextureScaled", "drawTextureScaledAspect", "drawRect", "drawRectBorder", "drawText" }) do
    panel[m] = function(_, ...) CALLS[#CALLS + 1] = { m = m, args = { ... } } end
end
local function tex(w, h) return { getWidth = function() return w end, getHeight = function() return h end } end
local OWNER
local function fresh()
    CALLS, PRINTED, OWNER = {}, {}, nil
    require = function() end
    Events = { OnGameStart = { Add = function() end } }
    ZeD = { StepAside = { ownerOfFn = function(fn) return OWNER and fn == OWNER and { id = "TriumphBobberTest" } or nil end },
            T = { px = function(v) return v end, textDim = { r = 0.5, g = 0.5, b = 0.5 }, fontF3 = "F3", text = { r = 0.9, g = 0.9, b = 0.9, a = 1 },
                  surf2 = { r = 0.1, g = 0.1, b = 0.1, a = 0.9 }, positive = { r = 0, g = 1, b = 0 }, warning = { r = 1, g = 1, b = 0 }, danger = { r = 1, g = 0, b = 0 } },
            Atoms = { drawStatusDot = function(p, x, y, c, d) p:drawRect(x, y, d, d, 1, c.r, c.g, c.b) end },
            TM = { MeasureStringX = function(_, _, s) return #s * 6 end, getFontHeight = function() return 14 end } }
    -- ZeD's condition colors, as Atoms.statusColor gives them
    ZeD.Atoms.statusColor = function(f) local T = ZeD.T; return (f >= 0.8 and T.positive) or (f >= 0.4 and T.warning) or T.danger end
    -- the game's own renderCarOverlay, as it draws a CarList vehicle
    ISCarMechanicsOverlay = { CarList = { ["Base.CarNormal"] = { imgPrefix = "4door_", x = 10, y = 0 } }, PartList = {} }
    ISVehicleMechanics = {}
    function ISVehicleMechanics:renderCarOverlay()
        local props = ISCarMechanicsOverlay.CarList[self.vehicle:getScriptName()]
        if not props then return end
        self:drawTextureScaledUniform(tex(263, 600), props.x, props.y, 1, 1, 1, 1, 1)
        local rgb = self:getConditionRGB(40)
        self:drawTextureScaledUniform(tex(263, 600), props.x, props.y, 1, 0.1, rgb.r, rgb.g, rgb.b)
        if self:renderCarOverlayTooltip({}, nil, "x") then self.hidetooltip = false end
        if self.hidetooltip and self.tooltip then self.tooltip:setVisible(false) end
    end
    assert(loadfile(ROOT .. "MechModPicture.lua"))()
    return ZeD.MechModPicture
end
local function car(name)
    return { getScriptName = function() return name end, getScript = function() return { getCarMechanicsOverlay = function() return nil end } end }
end
local chr = { getPlayerNum = function() return 0 end }

-- the game's vehicle path is not this file's (ZeD's figure draws it); a pack car with no ZeD figure
local MP = fresh()
ISCarMechanicsOverlay.CarList["Pack.Van"] = { imgPrefix = "packvan_", x = 10, y = 0 }
local h = MP.draw(panel, 100, 50, 300, 258, car("Pack.Van"), chr)
ok(h == 420, "a pack car's own images: the box 420 tall (k 0.7)", h)
ok(#CALLS == 2 and CALLS[1].m == "drawTextureScaled", "its base and a part drawn", #CALLS)
local a = CALLS[1].args
ok(math.abs(a[2] - (100 + math.floor((300 - 203) / 2) + 7)) < 1 and math.abs(a[4] - 263 * 0.7) < 0.01, "moved and scaled into ZeD's box", a[2])
ok(a[6] == 0.7 and a[7] == 0.5, "the untinted base in ZeD's dim")
ok(CALLS[2].args[6] == 0.85 and CALLS[2].args[7] == 1 and CALLS[2].args[9] == 0, "a part in ZeD's condition color, its blink held steady", CALLS[2].args[6])

-- a car with no picture of any kind: the empty space as before, and asked no more
CALLS = {}
ok(MP.draw(panel, 0, 0, 300, 258, car("Pack.NoPic"), chr) == nil, "no CarList entry, no mod's overlay: nothing")
ok(#CALLS == 0, "... nothing drawn")

-- a mod that draws its own picture (Bobber-like): words while readable, a border in ZeD's condition color
MP = fresh()
local orig = ISVehicleMechanics.renderCarOverlay
function ISVehicleMechanics:renderCarOverlay()
    if self.vehicle:getScriptName() ~= "Base.TriumphBobber" then return orig(self) end
    self:drawTextCentre("Service diagram", 150, 42, 0.9, 0.9, 0.9, 1, "Small")
    local rgb = self:getConditionRGB(100)
    self:drawRectBorder(18, 90, 126, 96, 0.9, rgb.r, rgb.g, rgb.b)
    if self:isMouseOverPart(1, 1, nil) then error("hover") end
end
OWNER = ISVehicleMechanics.renderCarOverlay
h = MP.draw(panel, 0, 0, 300, 258, car("Base.TriumphBobber"), chr)
ok(h == 420 and #CALLS == 2, "the mod's own drawing in ZeD's box", #CALLS)
ok(CALLS[1].m == "drawText" and CALLS[1].args[8] == "F3", "its words in ZeD's data font")
ok(CALLS[2].m == "drawRectBorder" and CALLS[2].args[7] == 1, "its border in ZeD's condition color (green at 100)")
CALLS = {}
h = MP.draw(panel, 0, 0, 150, 258, car("Base.TriumphBobber"), chr)
ok(h and #CALLS == 1 and CALLS[1].m == "drawRectBorder", "a narrow box: no words (too small to read)", #CALLS)
CALLS = {}
ok(MP.draw(panel, 0, 0, 300, 258, car("Other.Thing"), chr) == nil, "the mod's wrapper, another vehicle that draws nothing: nothing")
ok(MP.draw(panel, 0, 0, 300, 258, car("Other.Thing"), chr) == nil and #CALLS == 0, "... and not asked again")

-- QA, Dec 11: the Bobber's percentages were dim green on its dark gray boxes. Its boxes as it draws them, under every
-- theme, accent and status set of ZeD's (Tokens.lua): the words in ZeD's body text on ZeD's raised surface, 4.5 : 1
-- over a dark and a bright world behind the window; the condition a status pixel before them
do
    UIFont = setmetatable({}, { __index = function(_, k) return k end })
    local keep = ZeD
    ZeD = {}
    dofile("42/media/lua/shared/ZeD/Tokens.lua")
    local Tok = ZeD
    ZeD = keep
    local function lin(v) return (v <= 0.03928) and (v / 12.92) or (((v + 0.055) / 1.055) ^ 2.4) end
    local function lum(c) return 0.2126 * lin(c.r) + 0.7152 * lin(c.g) + 0.0722 * lin(c.b) end
    local function over(top, under, a) return { r = top.r * a + under.r * (1 - a), g = top.g * a + under.g * (1 - a), b = top.b * a + under.b * (1 - a) } end
    local function ratio(f, b) local x, y = lum(f), lum(b); if x < y then x, y = y, x end; return (x + 0.05) / (y + 0.05) end
    local WORLDS = { { r = 0.05, g = 0.05, b = 0.06 }, { r = 0.55, g = 0.60, b = 0.45 } }
    local function bobber(self)
        for _, cond in ipairs({ 100, 50, 10 }) do
            local rgb = self:getConditionRGB(cond)
            self:drawRect(18, 90, 126, 96, 0.55, 0.05, 0.05, 0.05)
            self:drawRectBorder(18, 90, 126, 96, 0.9, rgb.r, rgb.g, rgb.b)
            self:drawTextCentre(cond .. "%", 18 + 126 * 0.68, 110, rgb.r, rgb.g, rgb.b, 1, "Small")
        end
    end
    local accents = {}
    for k in pairs(Tok.AccentColors) do accents[#accents + 1] = k end
    local worst, worstAt, pixels, words = 99, "", 0, 0
    for _, base in ipairs({ "dark", "light", "hicon" }) do
        for _, ac in ipairs(accents) do
            for _, st in ipairs({ "standard", "cb" }) do
                MP = fresh()
                local T = {}
                local cur = ZeD
                ZeD = Tok
                Tok.buildColors(T, base, ac, st, Tok.surfacePicks[base])
                ZeD = cur
                T.px, T.fontF3 = function(v) return v end, "F3"
                ZeD.T = T
                ISVehicleMechanics.renderCarOverlay = bobber
                OWNER = bobber
                MP.draw(panel, 0, 0, 300, 258, car("Base.TriumphBobber"), chr)
                local s1, backing = T.surf1, nil
                for _, c in ipairs(CALLS) do
                    local a = c.args
                    if c.m == "drawRect" and a[3] > 20 then backing = c
                    elseif c.m == "drawRect" then pixels = pixels + 1
                    elseif c.m == "drawText" and backing then
                        words = words + 1
                        local b = backing.args
                        for _, w in ipairs(WORLDS) do
                            local bg = over({ r = b[6], g = b[7], b = b[8] }, over(s1, w, base == "dark" and (s1.a or 1) or 1), b[5])
                            local fg = over({ r = a[4], g = a[5], b = a[6] }, bg, a[7] or 1)
                            local r = ratio(fg, bg)
                            if r < worst then worst, worstAt = r, base .. " " .. ac .. " " .. st end
                        end
                    end
                end
            end
        end
    end
    ok(words > 0 and worst >= 4.5, "the percentages read 4.5 : 1 in every theme", string.format("%.2f %s", worst, worstAt))
    ok(pixels == words, "each with a status pixel in its condition color", pixels .. " " .. words)
end

-- errors: said once, left alone after three
function ISVehicleMechanics:renderCarOverlay() error("boom") end
for _ = 1, 4 do MP.draw(panel, 0, 0, 300, 258, car("Pack.Van2"), chr) end
local said = 0
for _, l in ipairs(PRINTED) do if l:find("[ZeD] MechModPicture: ", 1, true) then said = said + 1 end end
ok(said == 1, "an error is said once", said)
ISCarMechanicsOverlay.CarList["Pack.Van"] = { imgPrefix = "packvan_", x = 10, y = 0 }
ISVehicleMechanics.renderCarOverlay = orig
ok(MP.draw(panel, 0, 0, 300, 258, car("Pack.Van"), chr) == nil, "after three, left alone")

-- the wiring: drawFigure asks only with no ZeD figure and once inspected
local mt = slurp(ROOT .. "MechanicsTab.lua")
ok(mt:find("return (not unknown and MP and MP.draw(panel, fx, fy, fw, fh, v, chr)) or fh", 1, true), "drawFigure asks with no ZeD figure, once inspected")

print = realPrint
print(string.format("mech_mod_picture_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
