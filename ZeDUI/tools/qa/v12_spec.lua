-- ZeDUI/tools/qa/v12_spec.lua  (Dec 10 2026, QA; 1.2): the checks some sets get besides v12_smoke.lua (v12_run.ps1 puts it
-- after it). "none" (no other mod): leaving Crafting in the middle of its once-a-second refresh and coming straight back
-- keeps every recipe, and the worst frame while it refreshes. "rows", "storage", "guns", "cards": 500 things on him, the
-- frame rate and the worst frame with the list open, the row marks' longest reading 2 ms or less, and opening it.
-- "dash" and "dashvb": Common Sense's fixed copies (the gun, the rework's own panel, safe mode, the bandage row).
-- The rest of wt/v12/ZeDUI/qa/V12_CHECKS.md (drags, pads, riding, a mod's own windows) is by hand or with its own script.
-- grep "ZEDQA vsp".
local Q = RT.make("vsp")
local p = RT.p
local V = ZEDQA_V12 or { set = "none", mods = {} }
local M = { on = false }
local function frame()
    local t = getTimestampMs()
    if M.on and M.last then
        local d = t - M.last
        M.n, M.sum = M.n + 1, M.sum + d
        if d > M.worst then M.worst = d end
        if d > 50 then M.over = M.over + 1 end
    end
    M.last = t
end
Events.OnRenderTick.Add(frame)
local function measure() M.n, M.sum, M.worst, M.over, M.last, M.on = 0, 0, 0, 0, nil, true end
local function told(label)
    M.on = false
    if M.n > 0 then Q.say(string.format("FPS %s: %d, worst %d ms, %d over 50", label, math.floor(M.n * 1000 / math.max(1, M.sum)), M.worst, M.over)) end
end
local function recipes()
    local n = 0
    pcall(function() n = #RT.ww()._craftCache.recipes end)
    return n
end
Q.step(2, function() ZEDQA_FRESH_STOPS = nil; RT.core:setFramerate(1); RT.pairOpen(); RT.charTab("loot"); RT.worldTab("loot") end)

if V.set == "none" then
    Q.step(10, function() RT.worldTab("craft") end)
    Q.waitFor(10, 3000, function() return recipes() > 0 end, function() end)
    Q.waitMs(4000)
    Q.step(1, function()
        Q.first = recipes()
        Q.check(Q.first > 100, "Crafting lists its recipes", Q.first)
        measure()
    end)
    Q.waitMs(6000)
    Q.step(1, function() told("Crafting, six refreshes") end)
    for i = 1, 12 do
        -- (a wait of its own each time, so some leave in the middle of a pass)
        Q.waitMs(900 + i * 37)
        Q.step(1, function() RT.worldTab(i % 2 == 0 and "build" or "loot") end)
        Q.waitMs(i % 3 == 0 and 2500 or 60)
        Q.step(1, function() RT.worldTab("craft") end)
        Q.step(3, function()
            local n = recipes()
            if n ~= Q.first then Q.check(false, "Crafting keeps its list when left and opened again (" .. i .. ")", n .. " of " .. Q.first) end
        end)
        Q.waitMs(1600)
        Q.step(1, function()
            local n = recipes()
            Q.check(n == Q.first, "the list is whole after the refresh (" .. i .. ")", n .. " of " .. Q.first)
        end)
    end
elseif V.set == "rows" or V.set == "storage" or V.set == "guns" or V.set == "cards" then
    local function fill()
        local want = {}
        for _, id in ipairs(V.mods) do want[id] = true end
        local all = getScriptManager():getAllItems()
        local n, i, size = #RT.given, 0, all:size()
        -- the mods' own first, then the game's, every seventh
        while i < size and n < 200 do
            local it = all:get(i)
            local ok = false
            pcall(function() ok = want[it:getModID()] and not it:getObsolete() and not it:isHidden() end)
            if ok and RT.give(it:getFullName()) then n = n + 1 end
            i = i + 1
        end
        i = 0
        while i < size * 7 and n < 500 do
            local it = all:get((i * 7) % size)
            local ok = false
            pcall(function() ok = not it:getObsolete() and not it:isHidden() end)
            if ok and RT.give(it:getFullName()) then n = n + 1 end
            i = i + 1
        end
        return n
    end
    Q.step(5, function()
        pcall(function() p:setUnlimitedCarry(true) end)
        RT.pairShut()
        Q.say("things on him: " .. tostring(fill()))
        if ZeD.RowMarks then ZeD.RowMarks._worst = 0 end
    end)
    Q.waitMs(2500)
    Q.step(1, function() measure(); RT.pairOpen() end)
    Q.waitMs(1500)
    Q.step(1, function() told("500 things, the windows opening"); measure() end)
    Q.waitMs(5000)
    Q.step(1, function()
        told("500 things, the list open")
        local R = ZeD.RowMarks
        if R and R.on() then
            Q.check((R._worst or 0) <= 2, "the row marks' longest reading is 2 ms or less", tostring(R._worst) .. " ms, " .. tostring(R._reads) .. " readings")
        end
        pcall(function() RT.core:TakeFullScreenshot("v12_" .. V.set .. "_500.png") end)
    end)
    Q.waitMs(2000)
elseif V.set == "dash" or V.set == "dashvb" then
    -- Common Sense's fixed copies (Dec 11, Build df75dd197): a gun in hand shows the rounds on ZeD's belt (dashvb: the
    -- mod's own panel stays hidden and the game's hand is not tinted red); safe mode brings the mod's panel back; a dirty
    -- bandage on a part still hurt offers the mod's replace row in ZeD's Health tab.
    local S = ZeD.Safe
    local opt = ZeD.Settings and ZeD.Settings.safeModeOption
    local function panel() return VB_CS_GunStatsPanel and VB_CS_GunStatsPanel.instance or nil end
    local function handRed()
        local h = ISEquippedItem and ISEquippedItem.instance and ISEquippedItem.instance.mainHand
        local c = h and h.background and h.backgroundColor
        return c ~= nil and c.r == 1 and c.g == 0 and c.b == 0
    end
    Q.step(2, function()
        local cs = type(SandboxVars) == "table" and SandboxVars.CommonSense or nil
        Q.say("Common Sense sandbox: " .. (type(cs) == "table" and ("GunStats " .. tostring(cs.GunStats) .. ", ReplaceBandage " .. tostring(cs.ReplaceBandage)) or "none"))
        Q.gun = RT.give("Base.Pistol")
        local mag = RT.give("Base.9mmClip")
        pcall(function() mag:setCurrentAmmoCount(mag:getMaxAmmo()) end)
        pcall(function() Q.gun:setContainsClip(true); Q.gun:setCurrentAmmoCount(Q.gun:getMaxAmmo()) end)
        for _ = 1, 3 do RT.give("Base.Bullets9mmBox") end
        pcall(function() p:setPrimaryHandItem(Q.gun) end)
        RT.charTab("loot")
    end)
    Q.waitMs(2500)
    Q.step(2, function()
        Q.check(p:getPrimaryHandItem() == Q.gun, "the pistol is in his hand", tostring((p:getPrimaryHandItem())))
        local am = ZeD.Belt and ZeD.Belt.ammoMod
        Q.say("the belt's ammo tab from the mod: " .. (am and tostring(am()) or "not set"))
        if V.set == "dashvb" then
            Q.check(am ~= nil and am() == true, "with the rework's GunStats on, ZeD's belt shows the rounds", tostring(am and am()))
            local P = panel()
            Q.check(P == nil or not P:isVisible(), "the rework's own gun panel is hidden", P and tostring(P:isVisible()) or "no panel")
        end
        Q.check(not handRed(), "the game's hand is not tinted red", tostring(handRed()))
        pcall(function() RT.core:TakeFullScreenshot("v12_" .. V.set .. "_gun.png") end)
    end)
    if V.set == "dashvb" then
        Q.step(2, function() Q.safeWas = opt and opt:getValue() or nil; if opt then opt:setValue(2) end end)
        Q.waitMs(2500)
        Q.step(2, function()
            Q.check(S.on("belt") == true, "safe mode is on", tostring(S.on("belt")))
            local P = panel()
            pcall(function() if P then P:update() end end)
            Q.check(P ~= nil and P:isVisible(), "in safe mode the rework's own gun panel is back", P and tostring(P:isVisible()) or "no panel")
            pcall(function() RT.core:TakeFullScreenshot("v12_" .. V.set .. "_gun_safe.png") end)
        end)
        Q.step(2, function() if opt then opt:setValue(Q.safeWas or 1) end end)
        Q.waitMs(1500)
        Q.step(2, function()
            local P = panel()
            pcall(function() if P then P:update() end end)
            Q.check(not S.on("belt") and (P == nil or not P:isVisible()), "out of safe mode the panel is hidden again", P and tostring(P:isVisible()) or "no panel")
        end)
    end
    -- the bandage (the rework's ReplaceBandage; the 42.17 fix has no such option): a scratch on the left forearm
    -- under a dirty bandage, a clean one in the bag. God Mode (the prelude's) heals a scratch at once: off meanwhile.
    if V.set == "dashvb" then
    Q.step(2, function()
        pcall(function() p:setPrimaryHandItem(nil) end)
        pcall(function() p:setGodMod(false) end)
        pcall(function() getPlayerContextMenu(RT.pn):setVisible(false) end)
        RT.give("Base.Bandage")
        local bp = p:getBodyDamage():getBodyPart(BodyPartType.ForeArm_L)
        Q.bp = bp
        pcall(function() bp:setScratched(true, true) end)
        pcall(function() if bp:getScratchTime() <= 0 then bp:setScratchTime(20) end end)
        pcall(function() bp:setBandaged(true, 0, false, "Base.Bandage") end)
        Q.say("forearm: scratched " .. tostring(bp:scratched()) .. ", bandaged " .. tostring(bp:bandaged()) .. ", dirty " .. tostring(bp:isBandageDirty()))
        RT.pairOpen()   -- (safe mode, on and off just before, closes ZeD's windows)
    end)
    Q.waitMs(1500)
    Q.step(2, function()
        RT.charTab("health")
    end)
    Q.waitMs(2000)
    Q.step(2, function()
        local w = RT.cw()
        local anchor = w and (w._healthContentPanel or w)
        Q.say("forearm before the menu: scratch time " .. tostring(Q.bp:getScratchTime()) .. ", dirty " .. tostring(Q.bp:isBandageDirty()))
        local ok, r = pcall(ZeD.HealthTab.treat, p, nil, Q.bp, anchor, 40, 40, nil)
        Q.check(ok and r ~= nil, "ZeD's Health tab opens the forearm's menu", ok and (r and "the game's menu" or "returned early") or tostring(r))
    end)
    Q.waitMs(800)
    Q.step(2, function()
        local ctx = getPlayerContextMenu(RT.pn)
        local names = {}
        pcall(function() for _, o in ipairs(ctx.options) do names[#names + 1] = tostring(o.name) end end)
        Q.say("the forearm's menu: " .. table.concat(names, " | "))
        local want = getText("ContextMenu_CS_Replace_Bandage")
        local found = false
        for _, n in ipairs(names) do if n == want then found = true end end
        Q.check(found, "the menu offers the mod's replace row (" .. want .. ")", #names .. " rows")
        pcall(function() RT.core:TakeFullScreenshot("v12_" .. V.set .. "_bandage.png") end)
    end)
    Q.step(2, function()
        pcall(function() getPlayerContextMenu(RT.pn):setVisible(false) end)
        pcall(function() Q.bp:setBandaged(false, 0, false, nil) end)
        pcall(function() Q.bp:setScratched(false, true) end)
        pcall(function() p:setGodMod(true) end)
        RT.takeBack()
    end)
    end
end
Q.mark()
Q.step(2, function()
    Events.OnRenderTick.Remove(frame)
    ZEDQA_FRESH_STOPS = true
    RT.worldTab("loot")
end)
Q.start()
