-- ZeDUI/tools/qa/lifestyle_looks.lua  (Dec 3 2026, QA; tag lsl): IN GAME, with ZeD and Lifestyle: Hobbies, ONLY ON THE
-- THROWAWAY SAVE Saves/Sandbox/ZeD-Shots-LsZed (lifestyle_side_run.ps1 -Popups makes and deletes it).
-- Build 1a858783b, punch 284 piece 4 (Hermit, Dec 3: "The ambitions and looks menu"): Looks in the Character window.
--   B. Beauty: the mod's bottom-right icon is gone while ZeD's Character window is in use (back in its safe mode);
--      Identity has a Beauty section under Hair and beard (the lit beauty moodle, or the None line); Show scores draws
--      the floor numbers while the page is open and reads Hide scores; another tab or closing the window turns it off;
--      How beauty works folds open on the mod's help in six parts; Show scores and the fold are pad stops.
--   H. The pointer on ZeD's Beauty moodle shows the floor numbers (the hover is faked here: ZeD.Moodles.hoveredKey).
--   M. The mirror: the mod's own action (what its Change Appearance runs) with tools given; the mod's window does not
--      show; Identity opens with a Change Appearance section in view: folds, a missing-tools line, rows try a look on
--      and the fold says Changed, Undo this change, Remove, Undo all, Discard and Apply. Apply keeps it and uses the
--      dye once; the make-up kept is worn and in the inventory; Discard puts everything back; closing the window or
--      the action stopping (as walking away does) discards. The first pass by pad, the second by click.
--   W. The wardrobe: Set Casual Clothes asks ZeD's question with the mod's three lines; No leaves it, Yes saves it.
-- A throwaway save: what is applied stays. Pictures lslz_NN_<what>.png. grep "ZEDQA lsl".
local TAG = "lsl"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0, helps = {} }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("lslz_%02d_%s", S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
-- a step runs after n frames; returning "wait" runs it again next frame
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local function now() return getTimestampMs() end
local p = getPlayer()
local pn = p and p:getPlayerNum() or 0

local LK = ZeD and ZeD.ModSupport and ZeD.ModSupport.LifestyleLooks
local IT = ZeD and ZeD.IdentityTab
local Focus = ZeD and ZeD.Input and ZeD.Input.Focus

local function uiOfType(names)
    local out = {}
    pcall(function()
        local ui = UIManager.getUI()
        for i = 0, ui:size() - 1 do
            local t = ui:get(i):getTable()
            if t and t.Type and names[t.Type] then out[#out + 1] = t end
        end
    end)
    return out
end
local function visibleOfType(names)
    local out = {}
    for _, t in ipairs(uiOfType(names)) do
        local v = false
        pcall(function() v = t:isVisible() end)
        if v then out[#out + 1] = t end
    end
    return out
end
local function closeAll(names)
    for _, t in ipairs(uiOfType(names)) do
        pcall(function() if t.close then t:close() end end)
        pcall(function() t:setVisible(false); t:removeFromUIManager() end)
    end
end
local MOD_WINS = { LSMirrorMenu = true, WardrobeConfirm = true }
local SCORES = { LSBeautyScore = true }
local function errTotal()
    local n = 0
    pcall(function()
        for _, c in pairs(ZeD.ErrorBox.errorsBySource()) do n = n + (tonumber(c) or (type(c) == "table" and #c) or 0) end
    end)
    return n
end

local function cw() local w = nil; pcall(function() w = ZeD_CharacterWindow.getWindow(pn) end); return w end
local function cwOpen() local o = false; pcall(function() o = ZeD_CharacterWindow.isOpen(pn) end); return o end
local function openId() pcall(function() ZeD_CharacterWindow.openTab(pn, "identity") end) end
local function closeCW() pcall(function() if cwOpen() then ZeD_CharacterWindow.toggleBothPaired(pn) end end) end
local function onIdentity() local w = cw(); return cwOpen() and w ~= nil and w._activeTab == "identity" end
local function secShown(id)
    local w = cw()
    for _, s in ipairs(w and w._idSecs or {}) do if s.def.id == id then return true end end
    return false
end
local function secIds()
    local t, w = {}, cw()
    for _, s in ipairs(w and w._idSecs or {}) do t[#t + 1] = tostring(s.def.id) .. "(" .. math.floor(s.h) .. ")" end
    return table.concat(t, ",")
end
local function stopIds()
    local w, t = cw(), {}
    local ok, els = pcall(IT.focusables, w)
    for _, e in ipairs(ok and els or {}) do t[#t + 1] = tostring(e.id) end
    return t
end
local function has(list, v) for _, x in ipairs(list) do if x == v then return true end end return false end
local function countPrefix(list, pre)
    local n = 0
    for _, x in ipairs(list) do if x:sub(1, #pre) == pre then n = n + 1 end end
    return n
end
local function scoresUp() return #visibleOfType(SCORES) > 0 or (LSMoodleManager ~= nil and LSMoodleManager.BUIInstance and true or false) end

-- the pad: its focus on the stop id (a pad press first, so the marks show); then A on it (the stop's onActivate)
local function ringElement(id)
    local w = cw()
    for _, z in ipairs(w and w._focusRing or {}) do
        for _, e in ipairs(z.elements or {}) do if e.id == id then return z.zone, e end end
    end
    return nil, nil
end
local function padTo(id)
    local w = cw()
    if not (Focus and w) then return false end
    pcall(Focus.claimFocus, w)
    pcall(Focus.dispatchJoypadDir, w, "down")
    local zn = ringElement(id)
    if not zn then
        local names = {}
        for _, z in ipairs(w._focusRing or {}) do names[#names + 1] = tostring(z.zone) .. "(" .. #(z.elements or {}) .. ")" end
        say("pad ring: " .. table.concat(names, " ") .. "; " .. id .. " not in it")
        return false
    end
    local ok = false
    pcall(function() ok = Focus.focusWhere(w, zn, function(e) return e.id == id end) ~= nil end)
    return ok
end
local function padPress(id)
    if not padTo(id) then return false end
    local _, e = ringElement(id)
    if not (e and e.onActivate) then return false end
    local ok, err = pcall(e.onActivate, cw())
    if not ok then say("A on " .. id .. ": " .. tostring(err)) end
    return ok
end
-- the mouse: a click in the middle of the mirror section's drawn zone for an item id (the page's own onClick)
local function liveId()
    local e = nil
    pcall(function() e = Focus.liveElement(cw()) end)
    return e and e.id or nil
end
local function clickId(id)
    local w = cw()
    local s = w and w._lkm
    for _, z in ipairs(s and s.zones or {}) do
        if z.it and z.it.id == id then
            local ok, took = pcall(IT.onClick, w, z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2))
            return ok and took
        end
    end
    return false
end
-- bring a stop into view by the pad (its focus scrolls the page), then click it
local function clickInView(id)
    if clickId(id) then return true end
    padTo(id)
    return false
end

-- the looks we compare
local function hv() return p:getHumanVisual() end
local function colorOf(c)
    if not c then return "nil" end
    local r, g, b = nil, nil, nil
    pcall(function() r, g, b = c:getRedFloat(), c:getGreenFloat(), c:getBlueFloat() end)
    if not r then return tostring(c) end
    return string.format("%.2f,%.2f,%.2f", r, g, b)
end
local function lipsType()
    local it = LK and LK.wornFor(p, "Lips")
    return it and it:getFullType() or "none"
end
local function look()
    return { hair = tostring(hv():getHairModel()), color = colorOf(hv():getHairColor()), beard = tostring(hv():getBeardModel()),
        lips = lipsType() }
end
local function lookStr(l) return "hair " .. l.hair .. ", color " .. l.color .. ", beard " .. l.beard .. ", lips " .. l.lips end
local function sameLook(a, b) return a.hair == b.hair and a.color == b.color and a.beard == b.beard and a.lips == b.lips end
local function dyeItems()
    local out = {}
    local items = p:getInventory():getItems()
    for i = 0, items:size() - 1 do
        local it = items:get(i)
        local fc = it:getFluidContainer()
        local pf = fc and fc:getPrimaryFluid()
        if pf and tostring(pf:getFluidTypeString()):sub(1, 7) == "HairDye" and fc:getAmount() >= 0.5 then out[#out + 1] = it end
    end
    return out
end
local function dyeAmount()
    local t = 0
    local items = p:getInventory():getItems()
    for i = 0, items:size() - 1 do
        local fc = items:get(i):getFluidContainer()
        local pf = fc and fc:getPrimaryFluid()
        if pf and tostring(pf:getFluidTypeString()):sub(1, 7) == "HairDye" then t = t + fc:getAmount() end
    end
    return t
end
local function findType(t)
    local items = p:getInventory():getItems()
    for i = 0, items:size() - 1 do if items:get(i):getType() == t then return items:get(i) end end
    return false
end
-- the mod's own action, as its Change Appearance queues it (its tools found in the inventory)
local function startMirror()
    local Items = {
        Toothbrush = findType("Toothbrush"), Toothpaste = findType("Toothpaste"), Comb = findType("Comb"),
        Makeup = findType("MakeupFoundation"), MakeupEye = findType("MakeupEyeshadow"), MakeupLipstick = findType("Lipstick"),
        Scissors = findType("Scissors"), Razor = findType("Razor"), Hairgel = findType("Hairgel"),
        MakeupTattooNeedle = findType("FilledTattooNeedle"), MakeupTattooBrush = findType("AcidBrush"),
    }
    local dyes = dyeItems()
    if #dyes == 0 then dyes = false end
    local sq = getCell():getGridSquare(p:getX() + 1, p:getY(), p:getZ()) or p:getCurrentSquare()
    local obj = sq and sq:getFloor()
    if not obj then
        local objs = sq and sq:getObjects()
        obj = objs and objs:size() > 0 and objs:get(0) or nil
    end
    ISTimedActionQueue.clear(p)
    ISTimedActionQueue.add(LSCheckYourselfAP:new(p, obj, Items, dyes))
end
local function mcat(id) for _, c in ipairs(LK.MCATS) do if c.id == id then return c end end return nil end
local function mstate() local w = cw(); return w and w._lkm end
local function changed(id)
    local o, s = LK.mirror, mstate()
    return o ~= nil and LK.mirrorChanged(o, mcat(id), s) and true or false
end
-- the first row of a category whose look differs from now (hair: another style; others: the first)
local function rowFor(id)
    local o = LK.mirror
    if not o then return nil end
    local rows = LK.mirrorRows(o, mcat(id))
    for i, r in ipairs(rows) do
        if id ~= "hair" or (r.name ~= "" and not r.name:find("Bald", 1, true) and r.name ~= tostring(hv():getHairModel())) then return i, r end
    end
    return nil
end
local function waitFor(pred, ms, name)
    return function()
        if not S.ok then return end
        S.w0 = S.w0 or now()
        if pred() then S.w0 = nil; S[name] = true; return end
        if now() - S.w0 < ms then return "wait" end
        S.w0 = nil
        S[name] = false
    end
end

-- ============================================================================
-- 0. the save, the code, the start
-- ============================================================================
step(30, function()
    local w = nil
    pcall(function() w = getWorld():getWorld() end)
    S.ok = (w == "ZeD-Shots-LsZed") and LK ~= nil and IT ~= nil and IT.addSection ~= nil
    check(S.ok, "the game is the throwaway copy with ZeD and the mod's Looks code", tostring(w) .. ", Looks code " .. tostring(LK ~= nil))
    if not S.ok then return end
    S.err0 = errTotal()
    closeAll(MOD_WINS)
    closeCW()
    if not (SandboxVars.Text and SandboxVars.Text.DividerArt) then
        say("0. the sandbox's Art (beauty) was off: turned on for the run")
        SandboxVars.Text.DividerArt = true
    end
    if not LSBeautyScoreIconInit and LSBeautyScoreIcon then
        pcall(function()
            LSBeautyScoreIconInit = LSBeautyScoreIcon:new(p)
            LSBeautyScoreIconInit:initialize()
            LSBeautyScoreIconInit:addToUIManager()
        end)
        say("0. the mod's beauty icon made as the mod makes it at the character's start")
    end
    say("0. tattoos (Ellie's Tattoo Parlor): " .. tostring(LS_AMcache and LS_AMcache['tattoo'] and true or false)
        .. "; the character is " .. (p:isFemale() and "female" or "male"))
    check(LK.beautyOn(), "0. beauty is on (the sandbox's Art and the mod's overlay)", tostring(LK.beautyOn()))
    -- indoors: the mod scores the floors of a room (out on the drag strip it has none to number)
    S.home = { p:getX(), p:getY(), p:getZ() }
    local cx, cy, best, bd = math.floor(p:getX()), math.floor(p:getY()), nil, 1e9
    for dx = -45, 45 do
        for dy = -45, 45 do
            local sq = getCell():getGridSquare(cx + dx, cy + dy, 0)
            if sq and sq:getRoom() and sq:isFree(false) then
                local d = dx * dx + dy * dy
                if d < bd then best, bd = sq, d end
            end
        end
    end
    if best then
        local x, y = best:getX() + 0.5, best:getY() + 0.5
        pcall(function() p:setX(x); p:setY(y); p:setZ(0); p:setLastX(x); p:setLastY(y); p:setLastZ(0) end)
        S.indoors = true
        say(string.format("0. moved indoors to %d,%d (a room's floor)", best:getX(), best:getY()))
    else
        say("0. no room within 45 squares: the floor numbers are checked outdoors")
    end
end)

-- ============================================================================
-- B. Beauty
-- ============================================================================
step(40, function()
    if not S.ok then return end
    local ic = LSBeautyScoreIconInit
    local vis = ic and ic:isVisible()
    check(ic ~= nil and not vis and LK.iconInZeD(), "B1. the mod's bottom-right beauty icon is not shown (ZeD's Character window in use)",
        "icon " .. tostring(ic ~= nil) .. ", visible " .. tostring(vis) .. ", ZeD has it " .. tostring(LK.iconInZeD()))
    openId()
end)
step(40, function()
    if not S.ok then return end
    check(onIdentity(), "B2. the Character window is open on Identity", "tab " .. tostring(cw() and cw()._activeTab))
    check(secShown("lsbeauty"), "B2. Identity has the Beauty section", secIds())
    local w = cw()
    local b = w and w._lkb
    local nw = LK.beautyNow(p)
    local first = b and b.L and b.L.rows and b.L.rows[1] and b.L.rows[1].s or "(none)"
    if nw then
        say("B2. the beauty moodle now: " .. tostring(nw.name) .. " | " .. tostring(nw.desc))
        check(first == nw.name or tostring(nw.name):find(first, 1, true) == 1, "B2. it shows the lit beauty moodle's name", first)
    else
        check(tostring(ZeD.tr("UI_ZeD_Beauty_None")):find(first, 1, true) == 1, "B2. no beauty moodle: it says the surroundings do nothing", first)
    end
    -- under Hair and beard: the section's top below the Hair and beard part, above the traits
    local stops = stopIds()
    check(has(stops, "lsb:show") and has(stops, "lsb:about"), "B6. Show scores and How beauty works are pad stops", table.concat(stops, ","))
    padTo("lsb:show")
end)
step(20, function()
    if not S.ok then return end
    shot("beauty")
    padPress("lsb:show")
end)
step(30, function()
    if not S.ok then return end
    check(LK._show == true, "B3. Show scores (A on it) turns the floor scores on", "show " .. tostring(LK._show))
    check(ZeD.tr(LK._show and "UI_ZeD_Beauty_Hide" or "UI_ZeD_Beauty_Show") == "Hide scores", "B3. the button now reads Hide scores",
        ZeD.tr(LK._show and "UI_ZeD_Beauty_Hide" or "UI_ZeD_Beauty_Show"))
end)
step(1, waitFor(scoresUp, 3000, "scores1"))
step(10, function()
    if not S.ok then return end
    local bi = LSMoodleManager and LSMoodleManager.BUIInstance
    local nf = 0
    if bi and type(bi.floorList) == "table" then for _ in pairs(bi.floorList) do nf = nf + 1 end end
    check(S.scores1 and (nf > 0 or not S.indoors), "B3. the mod's floor numbers are drawn while the page is open",
        "overlay " .. tostring(bi and true or false) .. ", floors numbered " .. nf .. (S.indoors and " (indoors)" or " (outdoors)"))
    shot("scores")
    pcall(function() ZeD_CharacterWindow.openTab(pn, "equip") end)
end)
step(1, waitFor(function() return LK._show == false and not scoresUp() end, 3000, "offTab"))
step(5, function()
    if not S.ok then return end
    check(S.offTab, "B4. another tab turns Show scores off and the numbers go", "show " .. tostring(LK._show) .. ", numbers " .. tostring(scoresUp()))
    openId()
end)
step(30, function()
    if not S.ok then return end
    padPress("lsb:show")
end)
step(20, function()
    if not S.ok then return end
    check(LK._show == true, "B4. Show scores on again", tostring(LK._show))
    closeCW()
end)
step(1, waitFor(function() return LK._show == false and not scoresUp() end, 3000, "offClose"))
step(5, function()
    if not S.ok then return end
    check(S.offClose, "B4. closing the window turns Show scores off and the numbers go", "show " .. tostring(LK._show) .. ", numbers " .. tostring(scoresUp()))
    openId()
end)
step(30, function()
    if not S.ok then return end
    padPress("lsb:about")
end)
step(20, function()
    if not S.ok then return end
    local w = cw()
    local b = w and w._lkb
    local parts = LK.aboutParts()
    check(b and b.open == true, "B5. How beauty works folds open (A on it)", "open " .. tostring(b and b.open))
    local heads = {}
    for _, pt in ipairs(parts) do heads[#heads + 1] = pt.head .. " (" .. #pt.lines .. " lines)" end
    check(#parts == 6, "B5. the mod's help in six parts", #parts .. ": " .. table.concat(heads, "; "))
    local drawn = 0
    for _, pt in ipairs(parts) do
        for _, r in ipairs(b and b.L and b.L.rows or {}) do if r.s == pt.head or pt.head:find(r.s, 1, true) == 1 then drawn = drawn + 1; break end end
    end
    check(drawn == #parts, "B5. each part's head is in the section", drawn .. " of " .. #parts)
    padTo("lsb:about")
end)
step(20, function()
    if not S.ok then return end
    -- (3432f56c2) the opened help comes into view: its end in view, or its head moved up near the view's top
    local w = cw()
    local b, v = w and w._lkb, w and w._idView
    local L = b and b.L
    if L and b.top and v then
        local head, bottom = b.top + L.about.y, b.top + L.h
        local vb = v.y + v.h
        local ok = head >= v.y - 1 and head < vb and (bottom <= vb + 2 or head <= v.y + L.about.h * 3)
        check(ok, "B5. the opened help is brought into view (its end in view, or its head near the top)",
            string.format("head at %d, end at %d, view %d to %d", head, bottom, v.y, vb))
    else
        check(false, "B5. the opened help is brought into view", "no layout")
    end
    shot("about")
    padPress("lsb:about")
end)

-- H. the pointer on ZeD's Beauty moodle (faked: what ZeD's moodle column says is hovered)
step(20, function()
    if not S.ok then return end
    closeCW()
    S.realHover = ZeD.Moodles and ZeD.Moodles.hoveredKey
    if S.realHover then
        ZeD.Moodles.hoveredKey = function(n) if n == 0 then return "LS:BeautyGood" end return S.realHover(n) end
    end
end)
step(1, waitFor(scoresUp, 3000, "hover"))
step(5, function()
    if not S.ok then return end
    check(S.realHover ~= nil and S.hover, "H. the pointer on ZeD's Beauty moodle shows the floor numbers (the hover faked)", tostring(S.hover))
    shot("moodle_hover")
    if S.realHover then ZeD.Moodles.hoveredKey = S.realHover end
end)
step(1, waitFor(function() return not scoresUp() end, 3000, "unhover"))
step(5, function()
    if not S.ok then return end
    check(S.unhover, "H. off the moodle the numbers go", tostring(S.unhover))
    -- B7. ZeD's safe mode for the Character window gives the icon back
    local o = ZeD.Settings and ZeD.Settings.screenOptions and ZeD.Settings.screenOptions.charinfo
    S.safeOpt = o
    if o then
        S.safe0 = o:getValue()
        pcall(function() o:setValue(2) end)
    else
        say("B7. the Character window's own ZeD setup switch not found: not checked")
    end
end)
step(1, waitFor(function() return S.safeOpt ~= nil and LSBeautyScoreIconInit ~= nil and LSBeautyScoreIconInit:isVisible() end, 3000, "iconBack"))
step(5, function()
    if not (S.ok and S.safeOpt) then return end
    local ic = LSBeautyScoreIconInit
    local d = ic and string.format("at %d,%d, visible %s", ic:getAbsoluteX(), ic:getAbsoluteY(), tostring(ic:isVisible())) or "no icon"
    check(S.iconBack, "B7. with the Character window given back (ZeD setup), the mod's icon is back", d)
    shot("safe_icon")
    pcall(function() S.safeOpt:setValue(S.safe0) end)
end)
step(1, waitFor(function() return S.safeOpt == nil or (LSBeautyScoreIconInit and not LSBeautyScoreIconInit:isVisible()) end, 3000, "iconGone"))
step(5, function()
    if not (S.ok and S.safeOpt) then return end
    check(S.iconGone and S.safeOpt:getValue() == S.safe0, "B7. put back: the icon is gone again", "switch " .. tostring(S.safeOpt:getValue()))
end)

-- ============================================================================
-- M. The mirror: the first pass by pad, Apply
-- ============================================================================
step(10, function()
    if not S.ok then return end
    -- the tools, but no eyeshadow (the missing-tools line)
    for _, t in ipairs({ "Base.Scissors", "Base.Razor", "Base.Hairgel", "Base.MakeupFoundation", "Base.Lipstick", "Base.Comb", "Base.HairDyeCommon" }) do
        pcall(function() p:getInventory():AddItem(t) end)
    end
    local e = findType("MakeupEyeshadow")
    if e then pcall(function() p:getInventory():Remove(e) end) end
    S.look0 = look()
    S.dye0 = dyeAmount()
    say("M0. before: " .. lookStr(S.look0) .. "; dye " .. string.format("%.2f", S.dye0) .. " in " .. #dyeItems() .. " bottle(s)")
    startMirror()
end)
step(1, waitFor(function() return LK.mirror ~= nil and onIdentity() end, 6000, "mirror1"))
step(20, function()
    if not S.ok then return end
    local mods = visibleOfType(MOD_WINS)
    check(#mods == 0, "M1. the mod's mirror window does not show", #mods .. " showing")
    check(S.mirror1 and LK.mirror and LK.mirror._zed, "M1. the Character window opens on Identity with the mirror's section",
        "mirror " .. tostring(LK.mirror ~= nil) .. ", tab " .. tostring(cw() and cw()._activeTab) .. ", sections " .. secIds())
    check(p:getModData().LSMirrorMenuOverlayPanel == true, "M1. the mod's action runs (its flag up)", tostring(p:getModData().LSMirrorMenuOverlayPanel))
    local w, s = cw(), mstate()
    local v = w and w._idView
    local inView = v and s and s.top and s.top >= v.y - 1 and s.top < v.y + v.h
    check(inView, "M1. the section is scrolled into view", "top " .. tostring(s and s.top) .. ", view " .. tostring(v and v.y) .. " to " .. tostring(v and (v.y + v.h)))
    local cats = {}
    for _, c in ipairs(LK.mirrorCats(LK.mirror)) do cats[#cats + 1] = LK.catName(c) .. " " .. #LK.mirrorRows(LK.mirror, c) end
    say("M1. folds: " .. table.concat(cats, ", "))
    check(#cats >= 4, "M1. Hairstyle, Beard style (a man), Hair color, the make-up folds", #cats .. " folds")
    local miss = {}
    for _, r in ipairs(s and s.L and s.L.rows or {}) do miss[#miss + 1] = r.s end
    local eye = getScriptManager():FindItem("Base.MakeupEyeshadow")
    local eyeName = eye and eye:getDisplayName() or "Eyeshadow"
    check(table.concat(miss, " "):find(eyeName, 1, true) ~= nil, "M1. the missing-tools line names the eyeshadow left out", table.concat(miss, " "))
    local stops = stopIds()
    check(countPrefix(stops, "lsm:fold:") == #cats and has(stops, "lsm:undoall") and has(stops, "lsm:discard") and has(stops, "lsm:apply"),
        "M7. the folds and the foot's three are pad stops", countPrefix(stops, "lsm:fold:") .. " folds; undoall " .. tostring(has(stops, "lsm:undoall"))
        .. ", discard " .. tostring(has(stops, "lsm:discard")) .. ", apply " .. tostring(has(stops, "lsm:apply")))
    shot("mirror")
    padPress("lsm:fold:hair")
end)
step(15, function()
    if not S.ok then return end
    local s = mstate()
    check(s and s.open.hair == true, "M2. A on Hairstyle opens its fold", tostring(s and s.open.hair))
    local stops = stopIds()
    check(countPrefix(stops, "lsm:row:hair:") > 0, "M7. the open fold's rows are pad stops", countPrefix(stops, "lsm:row:hair:") .. " rows")
    local i, r = rowFor("hair")
    S.hairRow = r
    if i then padPress("lsm:row:hair:" .. i) end
end)
step(15, function()
    if not (S.ok and S.hairRow) then return end
    check(tostring(hv():getHairModel()) == S.hairRow.name and S.hairRow.name ~= S.look0.hair, "M2. a row tries the hairstyle on",
        S.look0.hair .. " -> " .. tostring(hv():getHairModel()) .. " (" .. tostring(S.hairRow.label) .. ")")
    check(changed("hair"), "M2. the fold says Changed", tostring(changed("hair")))
    check(has(stopIds(), "lsm:undo:hair"), "M2. Undo this change is in the fold (a pad stop)", tostring(has(stopIds(), "lsm:undo:hair")))
    shot("hair_tried")
    padPress("lsm:undo:hair")
end)
step(15, function()
    if not (S.ok and S.hairRow) then return end
    check(tostring(hv():getHairModel()) == S.look0.hair and not changed("hair"), "M2. Undo this change puts the hair back",
        tostring(hv():getHairModel()) .. ", changed " .. tostring(changed("hair")))
    local i = rowFor("hair")
    if i then padPress("lsm:row:hair:" .. i) end
    S.hairKept = tostring(hv():getHairModel())
end)
step(15, function()
    if not S.ok then return end
    S.hairKept = tostring(hv():getHairModel())
    padPress("lsm:fold:hairdye")
end)
step(15, function()
    if not S.ok then return end
    local i, r = rowFor("hairdye")
    S.dyeRow = r
    if i then padPress("lsm:row:hairdye:" .. i) else say("M3. no hair color rows") end
end)
step(15, function()
    if not S.ok then return end
    local r = S.dyeRow
    local want = r and r.color and string.format("%.2f,%.2f,%.2f", r.color.r, r.color.g, r.color.b) or "?"
    check(r ~= nil and colorOf(hv():getHairColor()) == want and changed("hairdye"), "M3. a hair color row dyes the hair (tried on), Changed",
        S.look0.color .. " -> " .. colorOf(hv():getHairColor()) .. " (the dye's " .. want .. ")")
    check(math.abs(dyeAmount() - S.dye0) < 0.001, "M3. trying the dye on uses none of it", string.format("%.2f -> %.2f", S.dye0, dyeAmount()))
    S.colorKept = colorOf(hv():getHairColor())
    padPress("lsm:fold:Lips")
end)
step(15, function()
    if not S.ok then return end
    local i, r = rowFor("Lips")
    S.lipsRow = r
    if i then padPress("lsm:row:Lips:" .. i) else say("M3. no lipstick rows") end
end)
step(15, function()
    if not S.ok then return end
    local r = S.lipsRow
    check(r ~= nil and lipsType() == tostring(r.def.item) and changed("Lips"), "M3. a lipstick row puts it on, Changed", "lips " .. lipsType())
    S.lipsKept = lipsType()
    padTo("lsm:apply")
end)
step(20, function()
    if not S.ok then return end
    shot("tried")
    padPress("lsm:apply")
end)
step(1, waitFor(function() return LK.mirror == nil end, 3000, "applied"))
step(20, function()
    if not S.ok then return end
    check(S.applied, "M4. Apply (A on it) closes the mirror's section", "mirror " .. tostring(LK.mirror ~= nil) .. ", sections " .. secIds())
    local l = look()
    check(l.hair == S.hairKept and l.color == S.colorKept, "M4. Apply keeps the hairstyle and the color", lookStr(l))
    local d = dyeAmount()
    say(string.format("M4. the dye: %.3f -> %.3f (%d bottle(s) with 0.5 or more)", S.dye0, d, #dyeItems()))
    check(d < S.dye0 - 0.001, "M4. Apply uses the hair dye", string.format("%.3f -> %.3f", S.dye0, d))
    S.dye1 = d
    local worn = LK.wornFor(p, "Lips")
    local inInv = worn and p:getInventory():contains(worn)
    check(worn ~= nil and worn:getFullType() == S.lipsKept and inInv, "M4. the lipstick kept is worn and in the inventory",
        "worn " .. tostring(worn and worn:getFullType()) .. ", in the inventory " .. tostring(inInv))
    check(not p:getModData().LSMirrorMenuOverlayPanel, "M4. the mod's action ends", tostring(p:getModData().LSMirrorMenuOverlayPanel))
    -- (3432f56c2) the pad lands on Beauty's Show scores
    check(liveId() == "lsb:show", "M4. after Apply by pad the pad lands on Beauty's Show scores", "live " .. tostring(liveId()))
    shot("applied")
end)
step(60, function()
    if not S.ok then return end
    local d = dyeAmount()
    check(math.abs(d - S.dye1) < 0.001, "M4. the dye is used once (no more after a second)", string.format("%.3f -> %.3f", S.dye1, d))
end)

-- ============================================================================
-- M. The second pass by click: Remove, Undo all, Discard
-- ============================================================================
step(10, function()
    if not S.ok then return end
    S.look1 = look()
    S.dye1 = dyeAmount()
    say("M5. before: " .. lookStr(S.look1) .. string.format("; dye %.3f", S.dye1))
    startMirror()
end)
step(1, waitFor(function() return LK.mirror ~= nil and onIdentity() end, 6000, "mirror2"))
step(20, function()
    if not (S.ok and S.mirror2) then check(false, "M5. the mirror opens a second time", tostring(S.mirror2)); return end
    check(clickInView("lsm:fold:hair"), "M5. a click on Hairstyle (the mouse)", "took the click")
end)
step(15, function()
    if not (S.ok and S.mirror2) then return end
    local i = rowFor("hair")
    S.c1 = i and clickInView("lsm:row:hair:" .. i)
end)
step(15, function()
    if not (S.ok and S.mirror2) then return end
    if not S.c1 then local i = rowFor("hair"); S.c1 = i and clickInView("lsm:row:hair:" .. i) end
    check(S.c1 and tostring(hv():getHairModel()) ~= S.look1.hair, "M5. a click on a row tries it on", S.look1.hair .. " -> " .. tostring(hv():getHairModel()))
    S.c2 = clickInView("lsm:fold:Lips")
end)
step(15, function()
    if not (S.ok and S.mirror2) then return end
    if not S.c2 then clickInView("lsm:fold:Lips") end
end)
step(15, function()
    if not (S.ok and S.mirror2) then return end
    S.c3 = clickInView("lsm:remove:Lips")
end)
step(15, function()
    if not (S.ok and S.mirror2) then return end
    if not S.c3 then S.c3 = clickInView("lsm:remove:Lips") end
    check(S.c3 and lipsType() == "none" and changed("Lips"), "M5. Remove takes the lipstick off, Changed", "lips " .. lipsType())
    S.c4 = clickInView("lsm:undoall")
end)
step(15, function()
    if not (S.ok and S.mirror2) then return end
    if not S.c4 then S.c4 = clickInView("lsm:undoall") end
    local l = look()
    check(S.c4 and sameLook(l, S.look1), "M5. Undo all puts everything back", lookStr(l))
    local i = rowFor("hair")
    S.c5 = i and clickInView("lsm:row:hair:" .. i)
end)
step(15, function()
    if not (S.ok and S.mirror2) then return end
    if not S.c5 then local i = rowFor("hair"); S.c5 = i and clickInView("lsm:row:hair:" .. i) end
    S.c6 = clickInView("lsm:remove:Lips")
end)
step(15, function()
    if not (S.ok and S.mirror2) then return end
    if not S.c6 then S.c6 = clickInView("lsm:remove:Lips") end
    local l = look()
    say("M6. tried again: " .. lookStr(l))
    shot("before_discard")
    S.c7 = clickInView("lsm:discard")
end)
step(15, function()
    if not (S.ok and S.mirror2) then return end
    if not S.c7 and LK.mirror then S.c7 = clickInView("lsm:discard") end
end)
step(1, waitFor(function() return LK.mirror == nil end, 3000, "discarded"))
step(10, function()
    if not (S.ok and S.mirror2) then return end
    local l = look()
    check(S.discarded and sameLook(l, S.look1), "M6. Discard (a click) puts everything back", lookStr(l))
    check(math.abs(dyeAmount() - S.dye1) < 0.001, "M6. Discard uses no dye", string.format("%.3f -> %.3f", S.dye1, dyeAmount()))
    check(not p:getModData().LSMirrorMenuOverlayPanel, "M6. the mod's action ends", tostring(p:getModData().LSMirrorMenuOverlayPanel))
end)

-- closing the window discards
step(10, function()
    if not S.ok then return end
    S.look2 = look()
    startMirror()
end)
step(1, waitFor(function() return LK.mirror ~= nil and onIdentity() end, 6000, "mirror3"))
step(20, function()
    if not (S.ok and S.mirror3) then check(false, "M8. the mirror opens a third time", tostring(S.mirror3)); return end
    padPress("lsm:fold:hair")
end)
step(15, function()
    if not (S.ok and S.mirror3) then return end
    local i = rowFor("hair")
    if i then padPress("lsm:row:hair:" .. i) end
end)
step(15, function()
    if not (S.ok and S.mirror3) then return end
    say("M8. tried: " .. tostring(hv():getHairModel()) .. "; closing the window")
    closeCW()
end)
step(1, waitFor(function() return LK.mirror == nil end, 4000, "closedDiscard"))
step(10, function()
    if not (S.ok and S.mirror3) then return end
    local l = look()
    check(S.closedDiscard and sameLook(l, S.look2) and not p:getModData().LSMirrorMenuOverlayPanel,
        "M8. closing the Character window discards (and the action ends)", lookStr(l) .. ", flag " .. tostring(p:getModData().LSMirrorMenuOverlayPanel))
end)

-- the action stopping (as walking away stops it) discards
step(10, function()
    if not S.ok then return end
    startMirror()
end)
step(1, waitFor(function() return LK.mirror ~= nil and onIdentity() end, 6000, "mirror4"))
step(20, function()
    if not (S.ok and S.mirror4) then check(false, "M9. the mirror opens a fourth time", tostring(S.mirror4)); return end
    padPress("lsm:fold:hair")
end)
step(15, function()
    if not (S.ok and S.mirror4) then return end
    local i = rowFor("hair")
    if i then padPress("lsm:row:hair:" .. i) end
end)
step(15, function()
    if not (S.ok and S.mirror4) then return end
    say("M9. tried: " .. tostring(hv():getHairModel()) .. "; the action stopped")
    ISTimedActionQueue.clear(p)
end)
step(1, waitFor(function() return LK.mirror == nil end, 4000, "stopDiscard"))
step(10, function()
    if not (S.ok and S.mirror4) then return end
    local l = look()
    check(S.stopDiscard and sameLook(l, S.look2), "M9. the action stopping (walking away) discards and the section goes",
        lookStr(l) .. ", mirror " .. tostring(LK.mirror ~= nil) .. ", sections " .. secIds())
    shot("after_walk_away")
    closeCW()
end)

-- (3432f56c2) Discard by pad: everything back, the pad lands on Beauty's Show scores
step(20, function()
    if not S.ok then return end
    S.look3 = look()
    startMirror()
end)
step(1, waitFor(function() return LK.mirror ~= nil and onIdentity() end, 6000, "mirror5"))
step(20, function()
    if not (S.ok and S.mirror5) then check(false, "M10. the mirror opens a fifth time", tostring(S.mirror5)); return end
    padPress("lsm:fold:hair")
end)
step(15, function()
    if not (S.ok and S.mirror5) then return end
    local i = rowFor("hair")
    if i then padPress("lsm:row:hair:" .. i) end
end)
step(15, function()
    if not (S.ok and S.mirror5) then return end
    say("M10. tried: " .. tostring(hv():getHairModel()) .. "; Discard by pad")
    padPress("lsm:discard")
end)
step(1, waitFor(function() return LK.mirror == nil end, 3000, "padDiscard"))
step(20, function()
    if not (S.ok and S.mirror5) then return end
    local l = look()
    check(S.padDiscard and sameLook(l, S.look3), "M10. Discard (A on it) puts everything back", lookStr(l))
    check(liveId() == "lsb:show", "M10. after Discard by pad the pad lands on Beauty's Show scores", "live " .. tostring(liveId()))
    shot("pad_discard")
    closeCW()
end)

-- ============================================================================
-- W. The wardrobe's question
-- ============================================================================
local function prompts()
    local out = {}
    for _, o in ipairs(ZeD.Prompt and ZeD.Prompt.open or {}) do
        local v = false
        pcall(function() v = o:isVisible() and not o._dead end)
        if v then out[#out + 1] = o end
    end
    return out
end
local function casual()
    local md = p:getModData()
    local t = md.LSClothes and md.LSClothes.casual
    return type(t) == "table" and #t or 0
end
step(20, function()
    if not S.ok then return end
    local md = p:getModData()
    md.LSClothes = md.LSClothes or {}
    md.LSClothes.casual = nil
    S.pr0 = #prompts()
    LSWardrobeContextMenu.onSetAction(p, "Casual")
end)
step(20, function()
    if not S.ok then return end
    local ps = prompts()
    local q = ps[#ps]
    check(#ps == S.pr0 + 1 and q and q.kind == "question", "W1. Set Casual Clothes asks ZeD's question", #ps .. " prompts, kind " .. tostring(q and q.kind))
    check(#visibleOfType(MOD_WINS) == 0, "W1. the mod's own WardrobeConfirm does not show", #visibleOfType(MOD_WINS) .. " showing")
    local want = LK.wardrobeText()
    local n = select(2, want:gsub("\n", "")) + 1
    check(q and q.text == want and n == 3, "W1. it asks with the mod's three lines", tostring(q and q.text):gsub("\n", " / "))
    S.q = q
    shot("wardrobe")
    if q then q:answerCancel() end
end)
step(20, function()
    if not S.ok then return end
    check(casual() == 0 and #prompts() == S.pr0, "W2. No leaves the set as it was (empty)", casual() .. " items kept, " .. #prompts() .. " prompts")
    LSWardrobeContextMenu.onSetAction(p, "Casual")
end)
step(20, function()
    if not S.ok then return end
    local ps = prompts()
    local q = ps[#ps]
    if q and q.yes then q:press(q.yes) end
end)
step(20, function()
    if not S.ok then return end
    local worn = 0
    pcall(function() worn = p:getWornItems():size() end)
    check(casual() > 0 and #prompts() == S.pr0, "W3. Yes saves what is worn now as the set", casual() .. " items kept (" .. worn .. " worn)")
end)

-- the end: no new errors, back to the drag strip
step(20, function()
    if S.realHover then ZeD.Moodles.hoveredKey = S.realHover end
    if S.home then
        local h = S.home
        pcall(function() p:setX(h[1]); p:setY(h[2]); p:setZ(h[3]); p:setLastX(h[1]); p:setLastY(h[2]); p:setLastZ(h[3]) end)
    end
    if not S.ok then return end
    local e = errTotal()
    check(e == S.err0, "no new errors", tostring(S.err0) .. " -> " .. e)
end)

local frames, fin = 0, 0
local function tick()
    if fin > 0 then
        fin = fin + 1
        if fin > 3 then Events.OnRenderTick.Remove(tick); say("DONE") end
        return
    end
    local st0 = S.steps[S.i]
    if not st0 then
        say("end: " .. S.pass .. " pass, " .. S.fail .. " fail")
        say((S.fail == 0) and ("VERDICT PASS " .. S.pass) or ("VERDICT FAIL " .. S.fail))
        fin = 1
        return
    end
    frames = frames + 1
    if frames >= st0.n then
        local ok, r = pcall(st0.fn)
        if not ok then check(false, "step " .. S.i .. " ran without an error", r) end
        if ok and r == "wait" then return end
        frames = 0
        S.i = S.i + 1
    end
end
Events.OnRenderTick.Add(tick)
