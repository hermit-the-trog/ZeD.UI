-- ZeDUI/tools/qa/fx_car.lua  (Dec 23 2026, QA; tag fx_car): a car's figure on the Vehicle tab, drawn on a slow computer.
-- Punch 336, car-1 (read_of_fixes.md, section 9). The figure's small pictures load while it draws, for 4 ms of each redraw
-- counted from the redraw's start. Where the drawing itself takes longer than that before it comes to a part, that part's
-- picture never loaded, redraw after redraw. Now each redraw loads one at least.
--   slow     a car whose parts are all whole is on the tab, its figure drawn. Then the drawing is made slow and the parts are
--            worn down: each worn part's picture (loaded only when it shows, not ahead of time as the shapes are) joins the
--            figure, one a redraw. Without the mend not one of them comes.
-- What stands in for the slow computer: 7 ms burned at the start of each redraw of the figure, before its first picture (round
-- ZeD.MechanicsTab.figSpread, which each redraw asks once for the places of the figure's columns). The loading itself is not
-- slowed: a slow load never kept a picture away, as the redraw after it found that one there and went on to the next.
-- That the 4 ms were spent is checked too: no redraw may load more than one of the pictures.
-- zedqa_prelude.lua and rt_kit.lua first, in a game in which no worn car was on the Vehicle tab before.
-- Picture: zqa_fx_car_1_worn.png, the figure with every part worn.
if not RT then error("fx_car: rt_kit.lua first") end
local Q = RT.make("fx_car")
Q.maxMs = 240000
local VT = ZeD.MechanicsTab
local S = { p = RT.p, pn = RT.pn, undo = {}, ok = true, redraws = 0, loads = 0, most = 0, asked = {}, got = {}, drawn = {}, slow = false }
local H = {}
local BURN_MS = 7
local LOW = 5   -- (percent: one lit segment, the heavy wear)
function H.later(fn) S.undo[#S.undo + 1] = fn end
local function step(n, fn)
    Q.step(n, function()
        if not S.ok then return end
        S.ok = false
        fn()
        S.ok = not S.off
    end)
end
local function waitFor(n, max, cond, fn)
    Q.waitFor(n, max, function() return not S.ok or cond() end, function(ok)
        if not S.ok then return end
        S.ok = false
        fn(ok)
        S.ok = not S.off
    end)
end
local function need(ok, what, detail)
    if ok then return true end
    Q.check(false, what, detail)
    S.off = true
    return false
end

-- the pictures of a part on this car's figure, as the tab picks them (MechanicsTab.lua, overlayInfo and partImgs)
function H.pictures(v)
    local OV, FIG = ISCarMechanicsOverlay, ZeD.MechFigs
    local name = v:getScriptName()
    local sc = v:getScript()
    if sc and sc:getCarMechanicsOverlay() then name = sc:getCarMechanicsOverlay() end
    local props = OV and OV.CarList and OV.CarList[name]
    if not (props and props.imgPrefix and FIG and FIG.layers) then return nil, name end
    return function(id)
        local pp = (props.PartList and props.PartList[id]) or (OV.PartList and OV.PartList[id])
        local imgs
        if pp and pp.img then imgs = pp.multipleImg and pp.img or { pp.img }
        else imgs = { FIG.parts and FIG.parts[id] } end
        local out = {}
        for _, img in ipairs(imgs) do
            if FIG.layers[props.imgPrefix .. img] then out[#out + 1] = "media/textures/ZeD/mech/zm_" .. props.imgPrefix .. img .. "_wear2.png" end
        end
        return out
    end, name
end
-- of the worn pictures: how many were asked of the game, how many are in the redraws of the last moment
function H.count()
    local asked, shown, missing = 0, 0, {}
    for _, path in ipairs(S.want) do
        local t = S.got[path]
        if S.asked[path] then asked = asked + 1 end
        if t and S.drawn[t] and S.drawn[t] >= S.redraws - 3 then shown = shown + 1
        else missing[#missing + 1] = path:match("zm_(.+)_wear2") end
    end
    return asked, shown, table.concat(missing, ", ")
end

Q.step(1, function()
    ZEDQA_HOME("fx_car")
    S.pairWas = RT.isOpen()
    S.snap = ZEDQA_LAYOUT_SNAP and ZEDQA_LAYOUT_SNAP() or nil
    if getGameSpeed() == 0 then ZEDQA_SPEED(1) end
    RT.pairOpen()
end)
Q.waitFor(20, 300, function() return RT.ww() ~= nil and RT.isOpen() end, function(ok)
    S.ok = Q.check(ok and VT ~= nil and type(VT.figSpread) == "function" and type(VT.getState) == "function", "set-up: both windows are open, and the Vehicle tab's figure is there to be slowed")
    if S.snap and ok then RT.cw():setPinned(true); RT.ww():setPinned(true) end
end)
step(2, function()
    -- every picture the figure asks the game for from here on, by its path
    local real = Texture.getSharedTexture
    Texture.getSharedTexture = function(...)
        local path = ...
        local t = real(...)
        if type(path) == "string" and path:find("ZeD/mech/zm_", 1, true) then
            S.asked[path] = true
            S.got[path] = t
            if path:find("_wear", 1, true) then S.loads = S.loads + 1 end
        end
        return t
    end
    H.later(function() Texture.getSharedTexture = real end)
    -- each redraw of the figure, counted, and slow while S.slow
    local spread = VT.figSpread
    VT.figSpread = function(...)
        S.redraws = S.redraws + 1
        if S.slow then
            if S.loads > S.most then S.most = S.loads end
            local t = getTimestampMs()
            while getTimestampMs() - t < BURN_MS do end
        end
        S.loads = 0
        return spread(...)
    end
    H.later(function() S.slow = false; VT.figSpread = spread end)
    ZEDQA_CAR_WAIT("Base.CarNormal", "fx_car", function(v)
        S.v, S.done = v, true
        H.later(function() RT.worldTab("loot"); ZEDQA_CAR_AWAY(v) end)
    end, function(why) S.why, S.done = why, true end, 6000)
end)
waitFor(5, 3600, function() return S.done == true end, function()
    if not need(S.v ~= nil, "set-up: a car beside him", tostring(S.why)) then return end
    -- (all whole, so none of the worn pictures is asked for before its time)
    for i = 0, S.v:getPartCount() - 1 do S.v:getPartByIndex(i):setCondition(100) end
    ISVehicleMenu.onMechanic(S.p, S.v)
end)
waitFor(30, 3600, function() return VT.isInspected(S.v) and RT.ww()._activeTab == "vehicle" end, function(ok)
    need(ok, "set-up: the car is inspected, its tab open", "inspected " .. tostring(VT.isInspected(S.v)) .. ", tab " .. tostring(RT.ww()._activeTab))
end)
-- (the shapes load a few at a time first)
waitFor(120, 900, function()
    local n = 0
    for _ in pairs(S.asked) do n = n + 1 end
    if n ~= S.seen then S.seen, S.seenAt = n, S.redraws end
    return S.redraws - S.seenAt >= 90
end, function(ok)
    local st = VT.getState(RT.ww())
    local panel = st and st.panel
    if not need(ok and panel ~= nil and S.redraws > 0, "set-up: the car's figure is drawn on the tab and its shapes are loaded", S.redraws .. " redraws, " .. tostring(S.seen) .. " pictures asked for") then return end
    st.card = nil
    local pics, name = H.pictures(S.v)
    if not need(pics ~= nil, "set-up: the car has a figure", tostring(name)) then return end
    -- the parts to wear down: all that are on the car but its doors and windows (those break, and the figure shows that another way)
    S.want, S.parts = {}, {}
    local have = {}
    for _, m in ipairs(st.partsCache and st.partsCache.list or {}) do
        local pt = m.part
        if not m.missing and not m.smashed and not pt:getWindow() and not pt:getDoor() then
            local any = false
            for _, path in ipairs(pics(m.id)) do
                any = true
                if not have[path] then have[path] = true; S.want[#S.want + 1] = path end
            end
            if any then S.parts[#S.parts + 1] = pt end
        end
    end
    local early = 0
    for _, path in ipairs(S.want) do if S.asked[path] then early = early + 1 end end
    if not need(#S.want >= 10 and early == 0, "set-up: the car has parts to wear down, and none of their worn pictures was asked for yet", #S.parts .. " parts, " .. #S.want .. " pictures, " .. early .. " of them asked for") then return end
    -- what the tab's panel draws
    local own, was = rawget(panel, "drawTextureScaledAspect"), panel.drawTextureScaledAspect
    panel.drawTextureScaledAspect = function(self, t, ...)
        if t ~= nil then S.drawn[t] = S.redraws end
        return was(self, t, ...)
    end
    H.later(function() panel.drawTextureScaledAspect = own end)
    S.from = S.redraws
    S.slow = true
    for _, pt in ipairs(S.parts) do pt:setCondition(LOW) end
end)
-- (the tab reads each part again within a quarter of a second)
waitFor(30, 600, function()
    local _, shown = H.count()
    return shown == #S.want
end, function(ok)
    local asked, shown, missing = H.count()
    local words = shown .. " of " .. #S.want .. " worn parts' pictures on the figure after " .. (S.redraws - S.from) .. " slow redraws, " .. asked .. " loaded, at most " .. S.most .. " in one redraw"
    if not need(S.redraws - S.from >= 25, "set-up: the figure was redrawn while the drawing was slow", words) then return end
    if not need(S.most <= 1, "set-up: the slow drawing had spent the redraw's 4 ms before its first picture", words) then return end
    if not need(not (ok and asked < #S.want), "set-up: no worn car was on the tab earlier in this game", words) then return end
    Q.check(ok, "car-1 each slow redraw of a car's figure still loads one picture, and the figure is whole after some of them", words .. (missing ~= "" and (", still missing: " .. missing) or ""))
    S.slow = false
end)
step(20, function() getCore():TakeFullScreenshot("zqa_fx_car_1_worn.png") end)
step(20, function() end)

Q.mark()
Q.step(5, function()
    while #S.undo > 0 do
        local fn = table.remove(S.undo)
        local ok, err = pcall(fn)
        if not ok then Q.check(false, "put back", err) end
    end
    S.drawn, S.got = {}, {}
end)
Q.step(20, function()
    Q.check(S.p:getVehicle() == nil and not S.slow, "put back: the car is gone, the drawing at its own speed", "")
    if S.snap and ZEDQA_LAYOUT_BACK then ZEDQA_LAYOUT_BACK(S.snap, "fx_car") end
    if not S.pairWas then RT.pairShut() end
end)
Q.start()
