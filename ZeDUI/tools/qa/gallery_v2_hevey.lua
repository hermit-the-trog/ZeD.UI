-- ZeDUI/tools/qa/gallery_v2_hevey.lua  (Nov 30 2026, QA; tag hvy): the "Hevey Dewis" headshot for the desk's band poster
-- (Build, relaying Hermit: "take a headshot of the character, styled to look like Huey Lewis. I mean, Hevey Dewis").
-- On the gallery world (reset after): Jon restyled 1983, short feathered brown hair (the game's LeftParting, Short, Fresh, Mullet),
-- clean shaven, a light blue collared shirt (the formal shirt tinted), nothing else worn above the waist (no hat, glasses or bags). His own 3D model
-- drawn full screen by the game's ISUI3DModel (as ZeD_HairBeard.lua's preview: zoom 17, y offset -0.86, head and
-- shoulders, not isometric) on a flat light grey ground; nothing else on screen. Pictures hevey_<hair>_<facing>.png:
-- S face on, SW and SE a little turned. grep "ZEDQA hvy".
local function say(s) print("ZEDQA hvy " .. tostring(s)) end
local p = getPlayer()
local core = getCore()
local W, H = core:getScreenWidth(), core:getScreenHeight()
local function shot(n) pcall(function() core:TakeFullScreenshot("hevey_" .. n .. ".png") end); say("shot " .. n) end
-- the look
local function dress(hair)
    local hv = p:getHumanVisual()
    pcall(function() hv:setHairModel(hair) end)
    pcall(function() hv:setBeardModel("") end)
    pcall(function() local c = ImmutableColor.new(0.36, 0.23, 0.13, 1); hv:setHairColor(c); hv:setNaturalHairColor(c) end)
    pcall(function() hv:setBeardColor(ImmutableColor.new(0.36, 0.23, 0.13, 1)) end)
    pcall(function() p:resetModelNextFrame() end)
    pcall(function() triggerEvent("OnClothingUpdated", p) end)
end
local worn = {}
pcall(function()
    local wi = p:getWornItems()
    for i = wi:size() - 1, 0, -1 do worn[#worn + 1] = wi:get(i):getItem() end
end)
for _, it in ipairs(worn) do pcall(function() p:removeWornItem(it, false) end) end
pcall(function() p:setPrimaryHandItem(nil); p:setSecondaryHandItem(nil) end)
pcall(function() p:clearAttachedItems() end)
local shirt = nil
pcall(function()
    -- (Nov 30 2026, Build's brief: a light blue collared shirt) the game's tintable formal shirt, tinted light blue
    shirt = p:getInventory():AddItem("Base.Shirt_FormalTINT")
    pcall(function() shirt:getVisual():setTint(ImmutableColor.new(0.62, 0.76, 0.90, 1)) end)
    pcall(function() shirt:setColor(Color.new(0.62, 0.76, 0.90, 1)) end)
    pcall(function() shirt:synchWithVisual() end)
    p:setWornItem(shirt:getBodyLocation(), shirt)
end)
pcall(function() local j = p:getInventory():AddItem("Base.Trousers_Denim"); p:setWornItem(j:getBodyLocation(), j) end)
say("worn taken off: " .. #worn .. " | shirt " .. tostring(shirt and shirt:getFullType()))
local HAIRS = { "LeftParting", "Short" }   -- (Nov 30: short feathered 80s styles; Donny and Fabian read as a bowl and long hair)
dress(HAIRS[1])
-- the stage: a flat light grey ground and the model over the whole screen, on top of everything
pcall(function() if ZeD_CharacterWindow and ZeD_CharacterWindow.isOpen() then ZeD_CharacterWindow.toggleBothPaired(0) end end)
local bg = ISPanel:new(0, 0, W, H)
bg:initialise()
bg.backgroundColor = { r = 0.74, g = 0.74, b = 0.72, a = 1 }
bg.borderColor = { r = 0, g = 0, b = 0, a = 0 }
bg:addToUIManager()
local m = ISUI3DModel:new(0, 0, W, H)
m:initialise()
m:instantiate()
m:setState("idle")
m:setIsometric(false)
m:setDoRandomExtAnimations(false)
m:setAnimateWhilePaused(true)
m:setZoom(17)
m:setYOffset(-0.86)
m:setXOffset(0)
m:setDirection(IsoDirections.S)
m:addToUIManager()
-- (Nov 30 2026: a HUD button drew over his shirt in every picture: everything else on screen hidden for the run)
local hidden = {}
pcall(function()
    local ui = UIManager.getUI()
    for i = 0, ui:size() - 1 do
        local e = ui:get(i)
        if e ~= bg.javaObject and e ~= m.javaObject and e:isVisible() then hidden[#hidden + 1] = e end
    end
    for _, e in ipairs(hidden) do e:setVisible(false) end
end)
say("other UI hidden: " .. #hidden)
local seenHidden = {}
for _, e in ipairs(hidden) do seenHidden[e] = true end
-- (Nov 30 2026: the belt's Messages note shows itself again each frame: everything but the stage hidden on every frame)
local function hideOthers()
    pcall(function()
        local ui = UIManager.getUI()
        for i = 0, ui:size() - 1 do
            local e = ui:get(i)
            if e ~= bg.javaObject and e ~= m.javaObject and e:isVisible() then
                e:setVisible(false)
                if not seenHidden[e] then seenHidden[e] = true; hidden[#hidden + 1] = e end
            end
        end
    end)
end
local function front()
    hideOthers()
    pcall(function() bg:bringToTop() end)
    pcall(function() m:bringToTop() end)
    pcall(function() Mouse.setCursorVisible(false) end)
end
local Q, qi, wait = {}, 0, 0
local function step(n, fn) Q[#Q + 1] = { n = n, fn = fn } end
step(30, function() m:setCharacter(p) end)
for _, hair in ipairs(HAIRS) do
    step(20, function() dress(hair); m:setCharacter(p) end)
    for _, d in ipairs({ "S", "SW", "SE" }) do
        step(10, function() m:setDirection(IsoDirections[d]) end)
        step(60, function() shot(string.lower(hair) .. "_" .. d) end)
    end
end
step(10, function()
    pcall(function() m:removeFromUIManager() end)
    pcall(function() bg:removeFromUIManager() end)
    pcall(function() Mouse.setCursorVisible(true) end)
    for _, e in ipairs(hidden) do pcall(function() e:setVisible(true) end) end
    say("the stage taken down (the gallery world is reset after the run)")
    say("DONE")
end)
local function tick()
    front()
    if qi == 0 then qi, wait = 1, Q[1].n end
    wait = wait - 1
    if wait > 0 then return end
    local ok, e = pcall(Q[qi].fn)
    if not ok then say("ERR step " .. qi .. ": " .. tostring(e)) end
    qi = qi + 1
    if not Q[qi] then Events.OnPreUIDraw.Remove(tick); return end
    wait = Q[qi].n
end
Events.OnPreUIDraw.Add(tick)
say("start, screen " .. W .. "x" .. H)
