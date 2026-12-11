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
            T = { px = function(v) return v end, textDim = { r = 0.5, g = 0.5, b = 0.5 }, fontF3 = "F3" },
            Atoms = { statusColor = function(f) return { r = 1 - f, g = f, b = 0 } end },
            TM = { MeasureStringX = function(_, _, s) return #s * 6 end } }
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
ok(CALLS[2].args[6] == 0.85 and math.abs(CALLS[2].args[7] - 0.6) < 1e-9, "a part in ZeD's condition color, its blink held steady", CALLS[2].args[6])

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
