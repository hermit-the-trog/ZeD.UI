-- ZeDUI/tools/qa/card_windows_sim.lua  (1.2, Dec 10 2026): what mods add to the game windows ZeD's cards stand in for,
-- no game running. The real ZeD_CardWindows.lua and ModSupport/Horse.lua, and the stove's and the heater's functions cut
-- out of StationAppliance.lua and ZeD_Dashboard.lua, against a stand-in game and stand-in mods written here:
--   NONE     no mod on the window: no window made, nothing drawn, nothing asked again while the card stays open
--   GEN      a generator window's added lines and buttons stand on the card, the game's own lines do not; nothing the
--            window draws reaches the screen; a button's press is the mod's; another generator or a closed card closes it
--   FARM     the pairs a mod's plant window draws, less the game's; a value alone joins the one before
--   ERROR    a mod's error is caught, and after three the window is left out
--   SAFE     safe mode: no window
--   STOVE    a mod's change to the oven window's OK is asked, with the heat and timer; with none ZeD's command as before
--   HEATER   the game's rule, and a mod's, for turning the heater on
--   HORSE    Horse Mod's animation variable on ZeD's figures of a horse, not on a cow
-- Run from the repo root:  lua51 ZeDUI/tools/qa/card_windows_sim.lua
local Z = "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function ok(c, name, d)
    checks = checks + 1
    if not c then failed = failed + 1; io.write("FAIL " .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "") .. "\n") end
end
local function read(f) local h = assert(io.open(f, "rb")); local s = h:read("*a"):gsub("\r\n", "\n"); h:close(); return s end
local say = print
print = function() end
function require() end

-- ---------------------------------------------------------------------------
-- the game
-- ---------------------------------------------------------------------------
local WORDS = { IGUI_Generator_FuelAmount = "Fuel: ", IGUI_Generator_Condition = "Condition: ", IGUI_PowerConsumption = "Power Consumption",
    IGUI_Generator_TypeGas = "Generator", IGUI_Total = "Total", IGUI_Generator_IsToxic = "Toxic fumes", Farming_Compost = "Compost" }
getText = function(k, a) return (WORDS[k] or k) .. (a ~= nil and (a .. "%") or "") end
local NOW = 1000
getTimestampMs = function() return NOW end
local DRAWN = {}
ISUIElement = { prerender = function() end }
for _, k in ipairs({ "drawRect", "drawText", "drawTextRight", "setStencilRect", "clearStencilRect" }) do
    ISUIElement[k] = function(_, a) DRAWN[#DRAWN + 1] = k .. " " .. tostring(a) end
end
local function class(parent) local c = setmetatable({}, { __index = parent }); c.__index = c; return c end
local MADE, GONE = 0, 0
local function freshGame()
    ISGeneratorInfoWindow = class(ISUIElement)
    function ISGeneratorInfoWindow:new(x, y, chr, obj) MADE = MADE + 1; return setmetatable({ character = chr, object = obj, kids = {} }, self) end
    function ISGeneratorInfoWindow:initialise() end
    function ISGeneratorInfoWindow:instantiate() self:createChildren() end
    function ISGeneratorInfoWindow:createChildren()
        self.panel = {}
        self.kids[1] = { Type = "ISButton", title = "", getIsVisible = function() return true end }
    end
    function ISGeneratorInfoWindow:getChildrenInOrder() return self.kids end
    function ISGeneratorInfoWindow:setVisible(v) self.vis = v end
    function ISGeneratorInfoWindow:removeFromUIManager() GONE = GONE + 1 end
    function ISGeneratorInfoWindow:update() self.panel.description = ISGeneratorInfoWindow.getRichText(self.object, true) end
    function ISGeneratorInfoWindow:prerender() self:drawRect(1); self:setStencilRect(2) end
    function ISGeneratorInfoWindow.getRichText()
        return "Fuel: 50% <LINE> Condition: 80% <LINE>  <LINE> Power Consumption: <LINE>  <INDENT:10>    Fridge (0.1 L/h) <LINE> Generator (0.02 L/h) <LINE> Total: 0.12 L/h <LINE>  <LINE> <RED> Toxic fumes"
    end
    ISFarmingInfo = class(ISUIElement)
    function ISFarmingInfo:new(x, y, w, h, chr, plant) MADE = MADE + 1; return setmetatable({ width = w, plant = plant }, self) end
    function ISFarmingInfo.RequiredWidth() return 300 end
    function ISFarmingInfo:render() end
end
local function list(t) return { size = function() return #t end, get = function(_, i) return t[i + 1] end } end
local function gen(name)
    return { name = name, getFuelPercentage = function() return 49.5 end, getCondition = function() return 80 end,
        getItemsPowered = function() return list({ "Fridge (0.1 L/h)" }) end,
        getBasePowerConsumptionString = function() return "0.02 L/h" end, getTotalPowerUsingString = function() return "0.12 L/h" end }
end

-- ---------------------------------------------------------------------------
-- ZeD, as far as the file asks
-- ---------------------------------------------------------------------------
local MODS = {}        -- a function -> the mod that wrote it
local ASKED, SAFE, LOGS, OUT, ZONES = 0, false, {}, {}, {}
ZeD = {
    T = { px = function(n) return n end, buttonH = 20, fontF1 = 1, fontF2 = 2, danger = "red", text = "text", textDim = "dim" },
    TM = { MeasureStringX = function(_, _, s) return #s * 6 end },
    Atoms = { textCase = function(s) return s end, truncateText = function(s) return s end },
    Safe = { on = function() return SAFE end },
    StepAside = { mods = function() return {} end, ownerOfFn = function(fn) ASKED = ASKED + 1; return MODS[fn] end },
    logOnce = function(k, e) LOGS[#LOGS + 1] = e end,
}
local UI = {
    section = function(_, _, _, _, s) OUT[#OUT + 1] = "# " .. s; return 20 end,
    pairWide = function(_, _, _, _, l, v) OUT[#OUT + 1] = l .. " = " .. v; return 20 end,
    para = function(_, _, _, _, s, c) OUT[#OUT + 1] = (c == "dim" and "- " or "") .. s; return 16 end,
    note = function(_, _, _, _, s, c) OUT[#OUT + 1] = "!" .. s .. " " .. c; return 16 end,
    buttonW = function(s) return #s * 8 end,
    button = function(card, x, y, s, o) OUT[#OUT + 1] = "[" .. s .. "]"; ZONES[#ZONES + 1] = o; o.x, o.y = x, y end,
}
local function newCard() return { focusOf = function() end } end
assert(loadfile(Z .. "ZeD_CardWindows.lua"))()
local CW = ZeD.CardWindows
local GENDEF, FARMDEF, FIREDEF = { id = "generator" }, { id = "plant" }, { id = "fire" }
local function draw(card) OUT, ZONES = {}, {}; return CW.draw(card, 10, 100, 300, ZeD.T, UI) end
local function has(s) for _, l in ipairs(OUT) do if l == s then return true end end return false end
local function mod(fn, id, name) MODS[fn] = { id = id, name = name or id } end

-- NONE
freshGame()
local card = newCard()
local g1, g2 = gen("one"), gen("two")
CW.frame(card, GENDEF, { obj = g1 }, "P")
local asked = ASKED
for _ = 1, 50 do NOW = NOW + 16; CW.frame(card, GENDEF, { obj = g1 }, "P") end
ok(MADE == 0, "NONE no window is made")
ok(asked > 0 and ASKED == asked, "NONE the class is looked at once, when the card opens", ASKED)
ok(draw(card) == 0 and #OUT == 0, "NONE nothing on the card")
CW.frame(card, FIREDEF, { obj = {} }, "P")
ok(card._modWinOf == nil and MADE == 0, "NONE another kind of card")

-- GEN: a mod that adds lines, one that adds buttons and work of its own each frame
local FRAMES, PRESSED, TARGET = 0, 0, nil
local oldText, oldKids, oldPre, oldVis = ISGeneratorInfoWindow.getRichText, ISGeneratorInfoWindow.createChildren, ISGeneratorInfoWindow.prerender, ISGeneratorInfoWindow.setVisible
function ISGeneratorInfoWindow.getRichText(o, s)
    local t = oldText(o, s)
    t = t:gsub("Fuel: 50%%", "Fuel: 50%% (1 day, 3 hours)")
    return t .. " <LINE> <RGB:1,1,1> Load: 900 W <LINE> <RGB:0.75,0.75,0.75> <SETX:20> Fridge x1 <LINE> <RGB:1,0.35,0.35> Breaker off"
end
mod(ISGeneratorInfoWindow.getRichText, "Lines", "Lines mod")
function ISGeneratorInfoWindow:createChildren()
    oldKids(self)
    self.kids[2] = { Type = "ISButton", title = "Range", tooltip = "Shows it", vis = true, getIsVisible = function(b) return b.vis end,
        forceClick = function() PRESSED = PRESSED + 1 end }
    self.kids[3] = { Type = "ISButton", title = "Hidden", getIsVisible = function() return false end }
end
mod(ISGeneratorInfoWindow.createChildren, "Range", "Range mod")
function ISGeneratorInfoWindow:prerender() FRAMES = FRAMES + 1; oldPre(self) end
mod(ISGeneratorInfoWindow.prerender, "Range", "Range mod")
function ISGeneratorInfoWindow:setVisible(v) TARGET = v and self.object or nil; oldVis(self, v) end
mod(ISGeneratorInfoWindow.setVisible, "Range", "Range mod")

card, MADE, GONE, DRAWN = newCard(), 0, 0, {}
for _ = 1, 10 do NOW = NOW + 16; CW.frame(card, GENDEF, { obj = g1 }, "P") end
ok(MADE == 1, "GEN one window, made once", MADE)
ok(FRAMES == 10 and TARGET == g1, "GEN the mod's own work runs every frame for this generator", FRAMES)
ok(#DRAWN == 0, "GEN nothing the window draws reaches the screen", DRAWN[1])
local h = draw(card)
ok(OUT[1] == "# Lines mod, Range mod", "GEN the mods' names head it", OUT[1])
ok(has("Fuel = 50% (1 day, 3 hours)"), "GEN a line with more on it", table.concat(OUT, " / "))
ok(has("Load = 900 W"), "GEN a line of the mod's own")
ok(has("- Fridge x1"), "GEN a set-in line")
ok(has("!Breaker off red"), "GEN a red line is marked")
ok(not has("Condition = 80%") and not has("Total = 0.12 L/h") and not has("Fridge = 0.1") and not has("!Toxic fumes red"), "GEN the game's own lines stay out", table.concat(OUT, " / "))
ok(has("[Range]") and #ZONES == 1, "GEN the mod's button, not a hidden one, not the game's", #ZONES)
local z = ZONES[1]
ok(z and z.fid == "oc:mod:1" and z.body and z.help == "Shows it" and z.y + 20 <= 100 + h, "GEN the button is a stop of the card")
if z then z.run() end
ok(PRESSED == 1, "GEN a press is the mod's own")
CW.frame(card, GENDEF, { obj = g2 }, "P")
ok(MADE == 2 and GONE == 1 and TARGET == g2, "GEN the next generator takes over")
CW.close(card)
ok(GONE == 2 and TARGET == nil and card._modWin == nil, "GEN the card closed: the window too")
ok(draw(card) == 0, "GEN and nothing is drawn")

-- FARM
function ISFarmingInfo:render()
    self:drawRect(1)
    self:drawText("Cabbage", 60, 20)
    self:drawText("Compost : ", 13, 70); self:drawTextRight("Yes", 283, 70)
    self:drawText("Cursed : ", 13, 90); self:drawTextRight("No", 283, 90)
    self:drawText("Repels: ", 13, 110); self:drawTextRight("Aphids", 283, 110)
    self:drawTextRight("Flies", 283, 130)
    self:setHeightAndParentHeight(140)
end
card, MADE, DRAWN = newCard(), 0, {}
CW.frame(card, FARMDEF, { obj = { typeOfSeed = "Cabbages" } }, "P")
ok(MADE == 0, "FARM the game's own window: nothing")
mod(ISFarmingInfo.render, "Farm", "Farm mod")
CW.close(card)
CW.frame(card, FARMDEF, { obj = { typeOfSeed = "none" } }, "P")
ok(MADE == 0, "FARM plowed land has no window")
CW.frame(card, FARMDEF, { obj = { typeOfSeed = "Cabbages" } }, "P")
draw(card)
ok(MADE == 1 and #DRAWN == 0, "FARM made, and silent", DRAWN[1])
ok(#OUT == 3 and has("# Farm mod") and has("Cursed = No") and has("Repels = Aphids, Flies"), "FARM the mod's rows alone", table.concat(OUT, " / "))
local rows, drawn = card._modWin.rows, 0
local whole = ISFarmingInfo.render
function ISFarmingInfo:render() drawn = drawn + 1; whole(self) end
mod(ISFarmingInfo.render, "Farm", "Farm mod")
for _ = 1, 30 do NOW = NOW + 16; CW.frame(card, FARMDEF, { obj = card._modWinOf }, "P") end
ok(drawn == 30 and card._modWin.rows == rows, "FARM drawn every frame, read once a second", drawn)
NOW = NOW + 1000; CW.frame(card, FARMDEF, { obj = card._modWinOf }, "P")
ok(card._modWin.rows ~= rows and #card._modWin.rows == #rows, "FARM and read again")
CW.close(card); MADE = 0
local plot = { typeOfSeed = "none" }
CW.frame(card, FARMDEF, { obj = plot }, "P")
plot.typeOfSeed = "Cabbages"
CW.frame(card, FARMDEF, { obj = plot }, "P")
ok(MADE == 1, "FARM sown from its own card")

-- SAFE
CW.close(card); MADE, SAFE = 0, true
CW.frame(card, GENDEF, { obj = g1 }, "P")
ok(MADE == 0, "SAFE no window")
SAFE = false; CW.close(card)

-- ERROR
function ISGeneratorInfoWindow:prerender() error("the mod's") end
mod(ISGeneratorInfoWindow.prerender, "Range", "Range mod")
MADE, GONE, LOGS = 0, 0, {}
for _ = 1, 20 do CW.frame(card, GENDEF, { obj = g1 }, "P") end
ok(#LOGS == 3 and MADE == 1 and GONE == 1, "ERROR three, and the window is put away", #LOGS)
CW.close(card)
for _ = 1, 5 do CW.frame(card, GENDEF, { obj = g2 }, "P") end
ok(#LOGS == 3 and MADE == 1, "ERROR left out from then on", #LOGS)

-- the card itself asks (ObjectCards.lua)
local oc = read(Z .. "ObjectCards.lua")
ok(oc:find("CW.frame(self, def, t, player)", 1, true) and oc:find("pcall(CW.draw, self, pad,", 1, true)
    and oc:find("old ~= entry then CW.close(self) end", 1, true), "the card runs it, draws it and closes it")

-- STOVE
local sa = read(Z .. "StationAppliance.lua")
local cut = sa:match("\n(local function modOK%(.-\nend)\n")
local tog = sa:match("\n(function SA%.toggle%(.-\nend)\n")
ok(cut ~= nil and tog ~= nil, "STOVE the two functions are found")
if cut and tog then
    local SENT, ASK = {}, {}
    sendClientCommand = function(_, m, c, a) SENT[#SENT + 1] = a end
    local SA = assert(loadstring("local call = function(o, m, ...) return o[m](o, ...) end\nlocal function read() return { run = 0, timer = 0, left = 0 } end\nlocal SA = {}\n"
        .. cut .. "\n" .. tog .. "\nreturn SA"))()
    local obj = { getContainer = function() return { isPowered = function() return true end } end, getMaxTemperature = function() return 200 end,
        getX = function() return 1 end, getY = function() return 2 end, getZ = function() return 0 end }
    local who = { getPlayerNum = function() return 0 end }
    ISOvenUI = { onClick = function() error("not asked") end }
    ISMicrowaveUI = { onClick = function(self, b) ASK[#ASK + 1] = { "micro", self, b } end }
    SA.toggle(who, { obj = obj, kind = "oven" }, 600)
    ok(#SENT == 1 and SENT[1].timer == 600 and SENT[1].maxTemperature == 200, "STOVE with no mod ZeD sends the command")
    function ISOvenUI:onClick(b) self.timerKnob:setKnobPosition(10); ASK[#ASK + 1] = { self.oven, b.internal, self.timerKnob:getValue(), self.tempKnob:getValue() } end
    mod(ISOvenUI.onClick, "Stove")
    SA.toggle(who, { obj = obj, kind = "oven" }, 600)
    local a = ASK[1]
    ok(#SENT == 1 and a and a[1] == obj and a[2] == "OK" and a[3] == 10 and a[4] == 200, "STOVE a mod's OK is asked, and ZeD's command is not sent as well")
    mod(ISMicrowaveUI.onClick, "Stove")
    SA.toggle(who, { obj = obj, kind = "micro" }, 60)
    ok(#ASK == 2 and ASK[2][1] == "micro", "STOVE the microwave asks its own window")
    ISOvenUI.onClick = function() error("the mod's") end
    mod(ISOvenUI.onClick, "Stove")
    SA.toggle(who, { obj = obj, kind = "oven" }, 600)
    ok(#SENT == 2, "STOVE a mod's error: ZeD sends the command")
end

-- HEATER
local ds = read(Z .. "ZeD_Dashboard.lua"):match("\n(local function heaterAllowed%(.-\nend)\n")
ok(ds ~= nil, "HEATER the rule is found")
if ds then
    local allowed = assert(loadstring("local function _safe(f, d) local ok, r = pcall(f); if ok then return r end return d end\n" .. ds .. "\nreturn heaterAllowed"))()
    local RUN, KEYS, MOTOR = false, false, false
    local v = { isEngineRunning = function() return RUN end, isKeysInIgnition = function() return KEYS end,
        getPartById = function() return { getModData = function() return {} end } end }
    ISVehicleACUI = {}
    function ISVehicleACUI:updateButtons()
        self.ok:setEnable(self.vehicle:isEngineRunning() or self.vehicle:isKeysInIgnition()); self.ok:setTooltip("x"); self.ok:setTitle("x")
    end
    ok(allowed(v, "P") == false, "HEATER off and no key: no")
    KEYS = true; ok(allowed(v, "P") == true, "HEATER the key: yes"); KEYS = false
    local was = ISVehicleACUI.updateButtons
    function ISVehicleACUI:updateButtons() was(self); if MOTOR then self.ok:setEnable(true) end end
    ok(allowed(v, "P") == false, "HEATER a trailer with its motor off: no")
    MOTOR = true; ok(allowed(v, "P") == true, "HEATER its motor running: yes")
    function ISVehicleACUI:updateButtons() error("x") end
    ok(allowed(v, "P") == false, "HEATER a mod's error: no")
    ISVehicleACUI = nil
    ok(allowed(v, "P") == false, "HEATER no window: no")
end

-- HORSE
local ACTIVE = {}
getActivatedMods = function() return list(ACTIVE) end
local hf = assert(loadfile(Z .. "ModSupport/Horse.lua"))
hf(); ok(ZeD.animalFigure == nil, "HORSE the mod off: nothing")
ACTIVE = { "\\Horse" }; hf()
local VARS = {}
local fig = { setVariable = function(_, k, x) VARS[k] = x end }
local function animal(k) return { getAnimalType = function() return k end } end
ok(type(ZeD.animalFigure) == "function", "HORSE the mod on")
ZeD.animalFigure(fig, animal("cow")); ok(next(VARS) == nil, "HORSE not a cow")
ZeD.animalFigure(fig, animal("mare")); ok(VARS.isHorse == true, "HORSE a mare")
ok(read(Z .. "ObjectCardHook.lua"):find("ZeD.animalFigure(p, a)", 1, true) and read(Z .. "MechTrailer.lua"):find("ZeD.animalFigure(av, a)", 1, true),
    "HORSE the hook card and the trailer hand theirs over")

say("card_windows_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
