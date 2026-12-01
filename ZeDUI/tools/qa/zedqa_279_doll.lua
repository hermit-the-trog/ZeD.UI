-- ZeDUI/tools/qa/zedqa_279_doll.lua  (Dec 1 2026, QA; tag q279): IN GAME, punch list 279 (the director: "can the doll's
-- frame, the avatar's frame, be wider without affecting the icons that draw? The left and right side of the avatar clip
-- in certain animated positions"; Build 9d0eb2d64, option b: the frame takes the free space between the big slot
-- columns, 4 px clear of each). The Character window's Equip tab in doll view: the figure's frame
-- (win._equipDollPhoto) is wider than the old 140 units, lies over no slot box (win._dollZones) and no slot label
-- below a box (the label band under each box), and the 3D model fills the frame at the same height (its size kept).
-- Pictures q279_doll_1..3 a second apart (the idle animation moves the arms) and the frame's place printed for the
-- crop. Puts back the Equip view option, the Character tab and the windows. grep "ZEDQA q279".
if not RT then
    print("ZEDQA q279 FAIL the kit (rt_kit.lua) is not loaded")
    print("ZEDQA q279 VERDICT FAIL 1")
    print("ZEDQA q279 DONE")
    return
end
local Q = RT.make("q279")
local S = {}
local D = ZeD.EquipDoll
local function say(s) print("ZEDQA q279 " .. tostring(s)) end
local function shot(name) local ok = pcall(function() getCore():TakeFullScreenshot(name .. ".png") end); say((ok and "shot " or "ERR shot ") .. name) end
local function overlap(a, b) return a.x < b.x + b.w and b.x < a.x + a.w and a.y < b.y + b.h and b.y < a.y + a.h end

Q.step(5, function()
    S.winsWere = RT.isOpen()
    RT.pairOpen()
    S.viewWas = D and D.view()
    pcall(function() D.setView("doll") end)
    RT.charTab("equip")
end)
Q.waitFor(5, 300, function()
    local w = RT.cw()
    return w ~= nil and w._activeTab == "equip" and w._equipDollPhoto ~= nil and w._equipDollShown
end, function(ok)
    local w = RT.cw()
    local ph = w and w._equipDollPhoto
    Q.check(ok and ph ~= nil, "279: the Equip tab shows the doll (its figure's frame)", ph and ("frame " .. ph.x .. "," .. ph.y .. " " .. ph.w .. "x" .. ph.h) or "none")
    if not ph then return end
    S.ph = ph
    local bands = w._equipDollBands
    say("bands " .. tostring(bands))
    -- the old frame was 140 units of the doll's scale; the doll's scale k = the frame's height / 528 units
    local k = ph.h / 526   -- (528 units less the 1 px inset at each end, near enough)
    local old = 140 * k
    Q.check(ph.w > old + ZeD.T.px(4), "279: the frame is wider than the old 140 units", string.format("%d px, was about %d", ph.w, math.floor(old)))
    -- no slot box and no label band under it within the frame (the label sits under the box, about a box's
    -- third high: 18 units)
    local hits, n = {}, 0
    for _, z in ipairs(w._dollZones or {}) do
        n = n + 1
        local lab = { x = z.x - ZeD.T.px(4), y = z.y, w = z.w + ZeD.T.px(8), h = z.h + math.floor(18 * k) }
        if overlap(ph, z) or overlap(ph, lab) then hits[#hits + 1] = tostring(z.key or z.view or z.dir or "?") end
    end
    Q.check(n > 0 and #hits == 0, "279: the frame lies over no slot box and no slot's label", n .. " slot box(es), over: " .. (#hits > 0 and table.concat(hits, ", ") or "none"))
    local m = w._identityModel
    local mx, my, mw, mh = nil, nil, nil, nil
    pcall(function() mx, my, mw, mh = m:getX(), m:getY(), m:getWidth(), m:getHeight() end)
    say("model element " .. tostring(mx) .. "," .. tostring(my) .. " " .. tostring(mw) .. "x" .. tostring(mh))
    Q.check(mw ~= nil and math.abs(mw - ph.w) <= ZeD.T.px(4) and math.abs(mh - ph.h) <= ZeD.T.px(4), "279: the 3D model fills the wider frame (its element the frame's size)", tostring(mw) .. "x" .. tostring(mh))
    local ax, ay = 0, 0
    pcall(function() ax, ay = w:getAbsoluteX(), w:getAbsoluteY() end)
    say(string.format("CROP %d %d %d %d", math.floor(ax + ph.x - ZeD.T.px(80)), math.floor(ay + ph.y - ZeD.T.px(10)), math.floor(ph.w + ZeD.T.px(160)), math.floor(ph.h + ZeD.T.px(20))))
end)
Q.step(30, function() shot("q279_doll_1") end)
Q.step(60, function() shot("q279_doll_2") end)
Q.step(60, function() shot("q279_doll_3") end)
Q.step(10, function()
    if S.viewWas then pcall(function() D.setView(S.viewWas) end) end
    RT.charTab("loot")
    if not S.winsWere then RT.pairShut() end
end)
Q.start()
