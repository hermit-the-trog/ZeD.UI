-- ZeDUI/tools/qa/lifestyle_workbench.lua  (Dec 4 2026, QA; tag lsi): IN GAME, with Lifestyle: Hobbies, ONLY ON A
-- THROWAWAY SAVE (lifestyle_side_run.ps1 -Man lifestyle_hobbies_zed.txt, -Man lifestyle_rerun_zed.txt or -ManVan
-- lifestyle_workbench_van.txt makes and deletes it). Build 6830bf545 (punch 284 piece 7): the mod's invention workbench as one ZeD window.
-- With ZeD (pictures lsiz_NN_<what>):
--   M. The workbench's right-click menu (the game's menu builder, ZeD's menu, the mod's entries): with nothing invented
--      Research and Production are off with the mod's reasons; the mod's own Learn All (a debug entry) teaches every
--      invention; then both are on, and Research from ZeD's menu tells the mod whose menu it was (split screen).
--   W. Research opens ZeD's window, not the mod's two: titled with the workbench's name, Research and Production as
--      tabs, three columns (the inventions, the picked one's improvements with their levels, the details: effects,
--      skills, costs, the time in minutes) and the band (the time, Cancel and Start), whole on the screen. A click on
--      a gadget changes the middle; a locked improvement can be picked and says why; one short of skills says so and
--      Start is off; the Production tab shows the categories, the things to make and their details, on the same
--      gadget; Cancel, Escape (the pause menu stays shut), the character busy and the workbench gone each close it.
--   Q. Start over another project asks the mod's question as ZeD's: the window waits, No keeps it, Yes sets the mod's
--      work up and closes it. Set-up for Inventing over a project asks it too (the mod's panel never shows).
--   P. The pad (Build's hook WB.qaJoy: the controller look and the pad's calls without a controller): it lands on the
--      picked improvement, Down steps and the details follow, the pad's line leads with the reason Start is off (cut
--      to its room, clear of the prompts), Left goes to the inventions and A opens one, Up reaches the tabs and A opens
--      Production, the pad's Start pauses, B cancels.
-- The mod alone (ZeD off, pictures lsiv_NN_<what>): the same workbench, its own Research and Production windows and its
-- own question, for the before pictures.
-- What it places it takes away. grep "ZEDQA lsi".
local TAG = "lsi"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0 }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local ZEDON = ZeD ~= nil and ZeD.ModSupport ~= nil and ZeD.ModSupport.LifestyleWorkbench ~= nil
local PFX = ZEDON and "lsiz" or "lsiv"
local function shot(what)
    S.n = S.n + 1
    local name = string.format("%s_%02d_%s", PFX, S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local function now() return getTimestampMs() end
local p = getPlayer()
local pn = p and p:getPlayerNum() or 0

local WB = ZEDON and ZeD.ModSupport.LifestyleWorkbench or nil
local PR = ZEDON and ZeD.Prompt or nil
local IW = InventionsMenu and InventionsMenu.workbench
local BENCH = "LS_Inventions_5"   -- (the mod's empty invention workbench, facing south)
local LEARN = "(cheat) Learn All"
local function txt(k) return getText(k) end
local function tr(k, ...) return (ZEDON and ZeD.tr) and ZeD.tr(k, ...) or k end
local function px(n) return (ZEDON and ZeD.T and ZeD.T.px) and ZeD.T.px(n) or n end

local function errTotal()
    local n = 0
    pcall(function()
        for _, c in pairs(ZeD.ErrorBox.errorsBySource()) do n = n + (tonumber(c) or (type(c) == "table" and #c) or 0) end
    end)
    return n
end
local function waitFor(pred, ms, name)
    return function()
        if not S.ok then return end
        S.w0 = S.w0 or now()
        local ok, r = pcall(pred)
        if ok and r then S.w0 = nil; S[name] = true; return end
        if now() - S.w0 < ms then return "wait" end
        S.w0 = nil
        S[name] = false
    end
end
local function shown(tp)
    local n = 0
    pcall(function()
        local ui = UIManager.getUI()
        for i = 0, ui:size() - 1 do
            local t = ui:get(i):getTable()
            if t and t.Type == tp and t:isVisible() then n = n + 1 end
        end
    end)
    return n
end
local function instancesOf(tp)
    local out = {}
    pcall(function()
        local ui = UIManager.getUI()
        for i = 0, ui:size() - 1 do
            local t = ui:get(i):getTable()
            if t and t.Type == tp then out[#out + 1] = t end
        end
    end)
    return out
end
local function modWins()
    return shown("LSResearchMenu") + shown("LSProductionMenu") + shown("LSResearchInvPanel") + shown("LSProductionInvPanel")
end
local function rect(e)
    local d = "?"
    pcall(function() d = string.format("%d,%d %dx%d", e:getAbsoluteX(), e:getAbsoluteY(), e:getWidth(), e:getHeight()) end)
    return d
end
local function onScreen(e)
    local ok = false
    pcall(function()
        local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
        ok = e:getAbsoluteX() >= 0 and e:getAbsoluteY() >= 0 and e:getAbsoluteX() + e:getWidth() <= sw and e:getAbsoluteY() + e:getHeight() <= sh
    end)
    return ok
end
local function top()
    local t = nil
    if PR then pcall(function() t = PR.top() end) end
    return t
end
local function pauseUp()
    local up = false
    pcall(function() local ms = MainScreen and MainScreen.instance; up = ms ~= nil and ms.inGame == true and ms:isVisible() end)
    return up and true or false
end
-- the key Escape as the game hands it on (ZeD's hook on the game's pause toggle)
local function escape() pcall(ToggleEscapeMenu, Keyboard.KEY_ESCAPE) end
local function queued()
    local names = {}
    pcall(function()
        local q = ISTimedActionQueue.getTimedActionQueue(p)
        for _, a in ipairs(q and q.queue or {}) do names[#names + 1] = tostring(a.Type) end
    end)
    return names
end
local function clearQueue() pcall(function() ISTimedActionQueue.clear(p) end) end

-- the workbench
local function placeBench()
    local sq = getCell():getGridSquare(math.floor(p:getX()) + 1, math.floor(p:getY()), math.floor(p:getZ()))
    if not sq then return nil end
    local obj = nil
    pcall(function() obj = IsoObject.new(getCell(), sq, BENCH) end)
    if not obj then return nil end
    pcall(function() sq:AddTileObject(obj) end)
    return obj
end
local function unplace(obj)
    if not obj then return end
    pcall(function() local sq = obj:getSquare(); if sq then sq:RemoveTileObject(obj) end end)
end
local function invData()
    local md = p:getModData()
    md.invData = md.invData or {}
    return md.invData
end

-- the right-click menu: the game's own builder, as a right-click on the workbench calls it
local function closeMenus()
    pcall(function() local v = getPlayerContextMenu(pn); local m = v and v._zedMenu; if m then m:close() end end)
    pcall(function() local v = getPlayerContextMenu(pn); if v and v:getIsVisible() then v:closeAll() end end)
end
local function openMenu()
    closeMenus()
    local mx, my = math.floor(getCore():getScreenWidth() * 0.45), math.floor(getCore():getScreenHeight() * 0.4)
    local ok, err = pcall(ISWorldObjectContextMenu.createMenu, pn, { S.bench }, mx, my, false)
    if not ok then say("the menu builder: " .. tostring(err)) end
    return ok
end
local function zedMenu()
    local m = nil
    pcall(function() local v = getPlayerContextMenu(pn); m = v and v._zedMenu end)
    if m then
        local open = false
        pcall(function() open = m._ctx ~= nil and m._ctx.open == true and m:isVisible() end)
        if not open then return nil end
    end
    return m
end
local function vanMenu()
    local v = nil
    pcall(function() v = getPlayerContextMenu(pn); if not (v and v:getIsVisible()) then v = nil end end)
    return v
end
local function zedFind(defs, name)
    for _, d in ipairs(defs or {}) do
        if type(d) == "table" then
            if tostring(d.name) == name then return d end
            local r = zedFind(d.children, name)
            if r then return r end
        end
    end
    return nil
end
local function vanFind(ctx, name)
    for _, o in ipairs(ctx and ctx.options or {}) do
        if tostring(o.name) == name then return o end
        if o.subOption then
            local sub = nil
            pcall(function() sub = ctx:getSubMenu(o.subOption) end)
            local r = sub and vanFind(sub, name)
            if r then return r end
        end
    end
    return nil
end
-- an entry of the workbench's menu: { name, off, why, fire }
local function entry(name)
    if ZEDON then
        local m = zedMenu()
        local d = m and zedFind(m._ctx.actions, name)
        if not d then return nil end
        local kind, why = "ok", ""
        pcall(function() kind = d.stateKind(m._ctx.target) end)
        pcall(function() why = tostring(d.state(m._ctx.target) or "") end)
        return { name = name, off = kind == "bad", why = why, fire = function()
            local ok, err = pcall(d.onFire, m._ctx.target)
            if not ok then say("the entry " .. name .. ": " .. tostring(err)) end
            pcall(function() m:close() end)
            return ok
        end }
    end
    local v = vanMenu()
    local o = v and vanFind(v, name)
    if not o then return nil end
    local why = ""
    pcall(function() why = tostring(o.toolTip and o.toolTip.description or "") end)
    return { name = name, off = o.notAvailable == true, why = why, fire = function()
        ISContextMenu.globalPlayerContext = pn
        local ok, err = pcall(o.onSelect, o.target, o.param1, o.param2, o.param3, o.param4, o.param5, o.param6, o.param7, o.param8, o.param9, o.param10)
        if not ok then say("the entry " .. name .. ": " .. tostring(err)) end
        closeMenus()
        return ok
    end }
end
local function menuUp() if ZEDON then return zedMenu() ~= nil end return vanMenu() ~= nil end

-- ZeD's window and its controls (the window's own hits, made again each frame it draws)
local function win()
    local w = WB and WB.win[pn]
    if w and not w._done then return w end
    return nil
end
local function hitOf(w, pred)
    for _, h in ipairs(w and w._hits or {}) do if pred(h) then return h end end
    return nil
end
local function rowHit(w, list, i) return hitOf(w, function(h) return h.kind == "row" and h.list == list and h.i == i end) end
local function btnHit(w, id) return hitOf(w, function(h) return h.kind == "btn" and h.id == id end) end
local function tabHit(w, tab) return hitOf(w, function(h) return h.kind == "tab" and h.tab == tab end) end
local function click(w, h)
    if not (w and h) then return false end
    local x, y = h.x + math.floor(h.w / 2), h.y + math.floor(h.h / 2)
    w:onMouseDown(x, y)
    w:onMouseUp(x, y)
    return true
end
local function view(w) return WB.view(w.s) end
local function pick(w) return WB.pick(w.s) end
local function count(kind, w)
    local n = 0
    for _, h in ipairs(w and w._hits or {}) do if h.kind == kind then n = n + 1 end end
    return n
end
local function promptsText(w)
    local out = {}
    local ok, list = pcall(function() return w:getFooterPrompts() end)
    for _, pr in ipairs(ok and list or {}) do
        if type(pr) == "string" then out[#out + 1] = "[" .. pr .. "]" else out[#out + 1] = tostring(pr.glyph) .. " " .. tostring(pr.label) end
    end
    return table.concat(out, ", ")
end
-- is a (possibly cut) note the start of the full words?
local function cutOf(note, full)
    if type(note) ~= "string" or type(full) ~= "string" then return false end
    local base = note:gsub("%.%.%.$", "")
    return #base > 0 and full:sub(1, #base) == base
end

-- ============================================================================
-- 0. the workbench by the character
-- ============================================================================
step(30, function()
    S.ok = p ~= nil and IW ~= nil and (WB ~= nil or not ZEDON)
    check(S.ok, "the game with the mod's invention workbench" .. (ZEDON and " and ZeD's window for it" or " (ZeD off: the mod alone)"),
        "the mod's " .. tostring(IW ~= nil) .. ", ZeD's " .. tostring(WB ~= nil))
    if not S.ok then return end
    if ZEDON then
        S.err0 = errTotal()
        check(WB.inZeD(), "ZeD looks after the workbench (not in its safe mode)")
    end
    S.home = { p:getX(), p:getY() }
    pcall(function() p:setSneaking(false) end)
    S.wk0 = invData().lsWkID
    invData().lsWkID = nil
    S.bench = placeBench()
    local props = "?"
    pcall(function()
        local pr = S.bench:getSprite():getProperties()
        props = tostring(pr:has("CustomName") and pr:get("CustomName")) .. " / " .. tostring(pr:has("GroupName") and pr:get("GroupName"))
    end)
    check(S.bench ~= nil, "an empty invention workbench by the character (the mod's " .. BENCH .. ")", "its names " .. props)
    if not S.bench then S.ok = false; return end
    say("the character's Inventing level " .. tostring(WB and WB.skillLevel(p) or "?") .. "; the mod's moods " .. tostring(p:getModData().LSMoodles ~= nil))
    -- the mod's own rests (Eureka, Gloomy, a mental block) shut Research and Production. Another script's leftover
    -- (lifestyle_side.lua turns every mood on) is put away for this one, and back at the end. (Dec 22 2026)
    local md = p:getModData()
    S.moods0, S.cool = {}, md.LSCooldowns
    for _, n in ipairs({ "Eureka", "Gloomy" }) do
        local m = md.LSMoodles and md.LSMoodles[n]
        if m then
            S.moods0[n] = { m.Value, m.Level }
            if (tonumber(m.Level) or 0) > 0 then say("NOTE the character's " .. n .. " was on (level " .. tostring(m.Level) .. "): off for this run") end
            m.Value, m.Level = 0, 0
        end
    end
    if S.cool then S.block0 = S.cool.mentalBlock; S.cool.mentalBlock = S.block0 and 0 or nil end
    openMenu()
end)
step(1, waitFor(menuUp, 3000, "menu1"))

-- ============================================================================
-- M. the menu
-- ============================================================================
step(10, function()
    if not S.ok then return end
    local r, pdn = entry(txt("ContextMenu_Inventions_Research")), entry(txt("ContextMenu_Inventions_Production"))
    check(S.menu1 == true and r ~= nil and pdn ~= nil, "M1. the workbench's menu has the mod's Research and Production",
        "Research " .. tostring(r ~= nil) .. ", Production " .. tostring(pdn ~= nil))
    if not (r and pdn) then S.ok = false; return end
    S.known0 = 0
    for k, v in pairs(invData()) do if type(v) == "table" and v.invName then S.known0 = S.known0 + 1 end end
    say("M1. inventions known at the start: " .. S.known0)
    if S.known0 == 0 then
        local rw = WB and WB.plain(txt("Tooltip_InvWorkbench_Research_NotAvailable")) or txt("Tooltip_InvWorkbench_Research_NotAvailable")
        check(r.off and pdn.off, "M1. with nothing invented both are off", "Research off " .. tostring(r.off) .. ", Production off " .. tostring(pdn.off))
        check(r.why:find(rw:sub(1, 20), 1, true) ~= nil, "M1. Research says why (the mod's words)", r.why)
    end
    shot("menu_nothing_known")
    local l = entry(LEARN)
    check(l ~= nil, "M2. the mod's debug entry Learn All is there (debug game)")
    if not l then S.ok = false; return end
    l.fire()
end)
step(10, function()
    if not S.ok then return end
    local n = 0
    for k, v in pairs(invData()) do if type(v) == "table" and v.invName then n = n + 1 end end
    check(n > S.known0, "M2. Learn All taught the inventions", S.known0 .. " -> " .. n)
    openMenu()
end)
step(1, waitFor(menuUp, 3000, "menu2"))
step(10, function()
    if not S.ok then return end
    local r, pdn = entry(txt("ContextMenu_Inventions_Research")), entry(txt("ContextMenu_Inventions_Production"))
    check(r ~= nil and not r.off and pdn ~= nil and not pdn.off, "M2. then Research and Production are on",
        "Research off " .. tostring(r and r.off) .. ", Production off " .. tostring(pdn and pdn.off))
    shot("menu_known")
    if not r then S.ok = false; return end
    if ZEDON then ISContextMenu.globalPlayerContext = 3 end
    r.fire()
    if ZEDON then
        check(ISContextMenu.globalPlayerContext == pn, "M3. ZeD's menu tells the mod whose menu it was (split screen: set before the entry runs)",
            tostring(ISContextMenu.globalPlayerContext))
    end
end)

-- ============================================================================
-- the mod alone: its own windows, for the before pictures
-- ============================================================================
if not ZEDON then
    step(1, waitFor(function() return shown("LSResearchMenu") > 0 end, 3000, "modR"))
    step(20, function()
        if not S.ok then return end
        check(S.modR == true, "V1. the mod's Research window opens", shown("LSResearchMenu") .. " showing")
        shot("mod_research")
        -- its picker (the gadgets), as its select button opens it
        local m = instancesOf("LSResearchMenu")[1]
        if m and m.onClickInvSelect then pcall(function() m:onClickInvSelect({ internal = "INVSELECT" }) end) end
    end)
    step(20, function()
        if not S.ok then return end
        say("V1. its picker: " .. shown("LSResearchInvPanel") .. " showing")
        if shown("LSResearchInvPanel") > 0 then shot("mod_research_picker") end
        for _, t in ipairs(instancesOf("LSResearchInvPanel")) do pcall(function() t:close() end) end
        for _, t in ipairs(instancesOf("LSResearchMenu")) do pcall(function() t:close() end) end
        openMenu()
    end)
    step(1, waitFor(menuUp, 3000, "menu3"))
    step(10, function()
        if not S.ok then return end
        local e = entry(txt("ContextMenu_Inventions_Production"))
        if e then e.fire() end
    end)
    step(1, waitFor(function() return shown("LSProductionMenu") > 0 end, 3000, "modP"))
    step(20, function()
        if not S.ok then return end
        check(S.modP == true, "V2. the mod's Production window opens", shown("LSProductionMenu") .. " showing")
        shot("mod_production")
        local m = instancesOf("LSProductionMenu")[1]
        if m and m.onClickGroupSelect then pcall(function() m:onClickGroupSelect({ internal = "GROUPSELECT" }) end) end
    end)
    step(20, function()
        if not S.ok then return end
        if shown("LSProductionInvPanel") > 0 then shot("mod_production_picker") end
        for _, t in ipairs(instancesOf("LSProductionInvPanel")) do pcall(function() t:close() end) end
        for _, t in ipairs(instancesOf("LSProductionMenu")) do pcall(function() t:close() end) end
        -- Set-up for Inventing over a project the character is on: the mod's own question panel
        invData().lsWkID = "9-9-9-9"
        openMenu()
    end)
    step(1, waitFor(menuUp, 3000, "menu4"))
    step(10, function()
        if not S.ok then return end
        local inv = nil
        for k, v in pairs(invData()) do if type(v) == "table" and v.invName and v.invType then inv = v; break end end
        closeMenus()
        if inv then pcall(IW.onBeginInventOption, { invLib = { inv }, toysLib = {} }) end
    end)
    step(1, waitFor(function() return shown("LSInvForgetPanel") > 0 end, 3000, "modQ"))
    step(20, function()
        if not S.ok then return end
        check(S.modQ == true, "V3. Set-up for Inventing over a project shows the mod's question panel", shown("LSInvForgetPanel") .. " showing")
        shot("mod_abandon_question")
        for _, t in ipairs(instancesOf("LSInvForgetPanel")) do pcall(function() t:close() end) end
    end)
end

-- ============================================================================
-- W. ZeD's window, the mouse
-- ============================================================================
if ZEDON then
    -- opens the window again through the menu (tab: "research" or "production")
    local function reopen(tab)
        -- (a short wait first: a walk the test cleared stops a few frames later, and a moving character shuts the window)
        step(20, function() if S.ok then openMenu() end end)
        step(1, waitFor(menuUp, 3000, "menuR"))
        step(5, function()
            if not S.ok then return end
            local e = entry(txt(tab == "production" and "ContextMenu_Inventions_Production" or "ContextMenu_Inventions_Research"))
            if e then e.fire() end
        end)
        step(1, waitFor(function() return win() ~= nil end, 3000, "winR"))
        step(3, function() if S.ok and not S.winR then check(false, "the window opened again from the menu"); S.ok = false end end)
    end

    step(1, waitFor(function() return win() ~= nil end, 3000, "win1"))
    step(10, function()
        if not S.ok then return end
        local w = win()
        check(S.win1 == true and w ~= nil, "W1. Research from the menu opens ZeD's workbench window", w and rect(w) or "none")
        check(modWins() == 0, "W1. the mod's own windows do not show", modWins() .. " showing")
        if not w then S.ok = false; return end
        local title = WB.title(S.bench)
        check(w.title == title and title ~= "", "W2. titled with the workbench's name (the mod's)", tostring(w.title))
        check(count("tab", w) == 2 and w.s.tab == "research" and w.s.gates.research and w.s.gates.production,
            "W3. Research and Production as tabs, Research open", count("tab", w) .. " tabs, open " .. tostring(w.s.tab))
        local L = w._L or { box = {} }
        local b = L.box
        local cols = b.left and b.mid and b.info and b.left.x < b.mid.x and b.mid.x < b.info.x and b.left.w > 0 and b.mid.w > 0 and b.info.w > 0
            and b.info.x + b.info.w <= w.width
        check(cols, "W4. three columns side by side inside the window",
            b.left and string.format("left %d+%d, middle %d+%d, details %d+%d; window %d", b.left.x, b.left.w, b.mid.x, b.mid.w, b.info.x, b.info.w, w.width) or "no layout")
        local heads = { tr("UI_ZeD_LSWB_Inventions"), tr("UI_ZeD_LSWB_Improvements"), tr("UI_ZeD_LSWB_Groups"), tr("UI_ZeD_LSWB_Projects") }
        local raw = false
        for _, h in ipairs(heads) do if h:find("UI_ZeD", 1, true) then raw = true end end
        check(not raw, "W4. the columns' heads in words", table.concat(heads, ", "))
        local c = view(w)
        check(#c.left == #w.s.knownInv and #c.left > 0, "W5. the left column lists the inventions", #c.left .. " (known " .. #w.s.knownInv .. ")")
        local lv = true
        for _, row in ipairs(c.mid) do if type(row.cur) ~= "number" or type(row.max) ~= "number" then lv = false end end
        check(#c.mid > 0 and lv, "W5. the middle lists the picked one's improvements, each with its level", #c.mid .. " rows"
            .. (c.mid[1] and (", the first " .. tostring(c.mid[1].text) .. " " .. tostring(c.mid[1].cur) .. "/" .. tostring(c.mid[1].max)) or ""))
        local info = c.info
        local secs = {}
        for _, sc in ipairs(info and info.sections or {}) do secs[#secs + 1] = tostring(sc.head) end
        check(info ~= nil and info.title == (c.mid[pick(w).mid] or {}).text, "W6. the details are the picked improvement's", info and tostring(info.title) or "none")
        say("W6. its details' parts: " .. table.concat(secs, ", ") .. "; time " .. tostring(info and info.time))
        local mins = txt("IGUI_Inventions_GameMinutes")
        check(info ~= nil and info.time ~= nil and tostring(info.time):find(mins, 1, true) ~= nil, "W6. the time in minutes (the mod's word)", tostring(info and info.time))
        check(btnHit(w, "cancel") ~= nil and btnHit(w, "start") ~= nil, "W7. the band has Cancel and Start")
        check(onScreen(w), "W8. the window is whole on the screen", rect(w))
        shot("research")
        S.info0 = info and info.title
        S.left0 = pick(w).left
        click(w, rowHit(w, "left", (#c.left >= 2) and 2 or 1))
    end)
    step(5, function()
        if not S.ok then return end
        local w = win()
        local c = view(w)
        check(#c.left < 2 or (pick(w).left == 2 and pick(w).mid == 1 and c.info ~= nil and c.info.title ~= S.info0),
            "W9. a click on another invention changes the middle and the details", tostring(S.info0) .. " -> " .. tostring(c.info and c.info.title))
        -- a locked or blocked improvement (dim; the mod's reason), and one short of skills
        S.lockAt, S.shortAt = nil, nil
        for gi, inv in ipairs(w.s.knownInv) do
            local rows = WB.improvements(p, w.s.charData, inv)
            for ri, row in ipairs(rows) do
                if not S.lockAt and row.hidden then S.lockAt = { gi, ri } end
                if not S.shortAt and not row.hidden and row.cur < row.max then
                    local d = WB.researchInfo(p, w.s.charData, inv, row, w.s.skill)
                    if d and not d.enable and d.why == tr("UI_ZeD_LSWB_NeedSkills") then S.shortAt = { gi, ri } end
                end
            end
        end
        say("W10. a locked improvement at " .. tostring(S.lockAt and table.concat(S.lockAt, ",")) .. ", one short of skills at "
            .. tostring(S.shortAt and table.concat(S.shortAt, ",")))
        if S.lockAt then WB.pickLeft(w.s, S.lockAt[1]); w._scroll.mid = 0; w:showRow("left", S.lockAt[1], #w.s.knownInv) end
    end)
    step(5, function()
        if not S.ok then return end
        local w = win()
        if not S.lockAt then say("NOTE W10. no locked improvement among these inventions"); return end
        w:showRow("mid", S.lockAt[2], #view(w).mid)
    end)
    step(5, function()
        if not S.ok or not S.lockAt then return end
        local w = win()
        click(w, rowHit(w, "mid", S.lockAt[2]))
    end)
    step(5, function()
        if not S.ok or not S.lockAt then return end
        local w = win()
        local c = view(w)
        local row = c.mid[pick(w).mid]
        check(pick(w).mid == S.lockAt[2] and row ~= nil and row.hidden, "W10. a locked improvement can be picked", row and tostring(row.text) or "none")
        check(c.info ~= nil and c.info.why ~= nil and c.info.why ~= "" and c.info.why == row.tipLine, "W10. its details say why (the mod's words)", c.info and tostring(c.info.why))
        check(w._canStart == false and w._startWhy == c.info.why, "W10. Start is off, for that reason", tostring(w._canStart))
        shot("locked_improvement")
    end)
    step(3, function()
        if not S.ok then return end
        local w = win()
        if not S.shortAt then say("NOTE W11. no improvement short of skills here"); return end
        WB.pickLeft(w.s, S.shortAt[1]); w._scroll.mid = 0
        w:showRow("left", S.shortAt[1], #w.s.knownInv)
    end)
    step(5, function()
        if not S.ok or not S.shortAt then return end
        local w = win()
        w:showRow("mid", S.shortAt[2], #view(w).mid)
    end)
    step(5, function()
        if not S.ok or not S.shortAt then return end
        local w = win()
        click(w, rowHit(w, "mid", S.shortAt[2]))
    end)
    step(5, function()
        if not S.ok or not S.shortAt then return end
        local w = win()
        local c = view(w)
        local skills = nil
        for _, sc in ipairs(c.info and c.info.sections or {}) do
            for _, r in ipairs(sc.rows or {}) do if r.value and tostring(r.value):find("/", 1, true) and r.dot then skills = (skills or 0) + 1 end end
        end
        check(c.info ~= nil and c.info.why == tr("UI_ZeD_LSWB_NeedSkills") and w._canStart == false, "W11. one short of skills: Start is off and says so",
            c.info and tostring(c.info.why))
        check(skills ~= nil, "W11. its skills show have/need with a status square", tostring(skills) .. " short")
        shot("skills_short")
        -- the invention picked now, for the tab switch
        S.gadget = w.s.knownInv[pick(w).left] and w.s.knownInv[pick(w).left].invName
        click(w, tabHit(w, "production"))
    end)
    step(5, function()
        if not S.ok then return end
        local w = win()
        if w.s.tab ~= "production" then click(w, tabHit(w, "production")) end
    end)
    step(10, function()
        if not S.ok then return end
        local w = win()
        local c = view(w)
        check(w.s.tab == "production", "W12. the Production tab opens", tostring(w.s.tab))
        local names = {}
        for _, row in ipairs(c.left) do names[#names + 1] = tostring(row.text) end
        local okNames = #c.left > 0
        for _, row in ipairs(c.left) do if tostring(row.text):find("ContextMenu_", 1, true) then okNames = false end end
        check(okNames, "W12. the categories down the left (the mod's words)", table.concat(names, ", "))
        check(#c.mid > 0 and c.info ~= nil, "W12. the things to make and the picked one's details", #c.mid .. " things; " .. tostring(c.info and c.info.title))
        local prow = c.mid[pick(w).mid]
        if S.gadget and prow and string.sub(tostring(prow.iso or ""), 1, 3) == "inv" then
            check(prow.inv == S.gadget, "W12. on the same invention as Research", tostring(S.gadget) .. " -> " .. tostring(prow.inv))
        else
            say("W12. the invention picked on Research (" .. tostring(S.gadget) .. ") is shown " .. tostring(prow and prow.inv))
        end
        check(w._canStart == true, "W12. Start is on for a thing to make", tostring(w._startWhy))
        local status = c.info and c.info.time and tr("UI_ZeD_LSWB_Time", c.info.time)
        say("W12. the band's time: " .. tostring(status))
        shot("production")
        click(w, tabHit(w, "research"))
    end)
    step(5, function()
        if not S.ok then return end
        local w = win()
        check(w.s.tab == "research", "W13. the Research tab opens again", tostring(w.s.tab))
        click(w, btnHit(w, "cancel"))
    end)
    step(5, function()
        if not S.ok then return end
        check(win() == nil, "W14. Cancel closes it")
    end)
    reopen("research")
    step(5, function()
        if not S.ok then return end
        escape()
    end)
    step(5, function()
        if not S.ok then return end
        check(win() == nil, "W15. Escape closes it")
        check(not pauseUp(), "W15. and the pause menu stays shut")
        if pauseUp() then escape() end
    end)
    reopen("research")
    step(5, function()
        if not S.ok then return end
        pcall(function() p:setSneaking(true) end)
    end)
    step(1, waitFor(function() return win() == nil end, 3000, "busyShut"))
    step(5, function()
        if not S.ok then return end
        pcall(function() p:setSneaking(false) end)
        check(S.busyShut == true, "W16. the character getting busy (sneaking, as the mod counts it) closes it")
    end)
    reopen("research")
    step(5, function()
        if not S.ok then return end
        -- (Dec 4 2026: the first 4K run's W17 failed, the window still up after 15 s; what the window holds and what
        -- the removal did are said, and a removal the square kept is tried the game's other way)
        local w = win()
        local held = w and w.s and w.s.workbench
        S.w17 = { same = (held ~= nil and held == S.bench), held = held }
        local okR, eR = pcall(function()
            local sq = S.bench:getSquare()
            if not sq then error("the bench has no square") end
            sq:RemoveTileObject(S.bench)
        end)
        S.w17.rm = okR and "RemoveTileObject ran" or ("RemoveTileObject threw " .. tostring(eR))
        local kept = false
        pcall(function() local sq = S.bench:getSquare(); kept = sq ~= nil and sq:getObjects():contains(S.bench) end)
        if kept then
            local okT, eT = pcall(function() S.bench:getSquare():transmitRemoveItemFromSquare(S.bench) end)
            S.w17.rm = S.w17.rm .. "; the square kept it, transmitRemoveItemFromSquare " .. (okT and "ran" or ("threw " .. tostring(eT)))
        end
        -- (a window holding another object than the one placed: that one goes too)
        if held ~= nil and held ~= S.bench then
            pcall(function() local sq = held:getSquare(); if sq then sq:RemoveTileObject(held) end end)
        end
    end)
    step(2, function()
        if not S.ok then return end
        local d = S.w17 or {}
        local o = d.held or S.bench
        local onSq, valid, gone, sqHas = "?", "?", "?", "?"
        pcall(function() onSq = tostring(LSUtil.isObjOnSqr(o)) end)
        pcall(function() valid = tostring(LSUtil.isValidObj(o, "workbench")) end)
        pcall(function() gone = tostring(WB.benchGone(o)) end)
        pcall(function() local sq = o:getSquare(); sqHas = sq and tostring(sq:getObjects():contains(o)) or "no square" end)
        say("W17 probe: the window holds the bench the test placed: " .. tostring(d.same) .. "; " .. tostring(d.rm)
            .. "; still on its square: " .. sqHas .. ", the mod's isObjOnSqr " .. onSq .. ", isValidObj " .. valid .. ", ZeD's benchGone " .. gone)
    end)
    -- (Dec 4 2026: the bench is looked for every 300 of the window's updates, as the mod's own menu does
    -- (LSResearchMenu:update, self.count >= 300), and the game runs a window's update every 100 ms: up to 30 s)
    step(1, function() S.t17 = S.t17 or now() end)
    step(1, waitFor(function() return win() == nil end, 35000, "benchShut"))
    step(5, function()
        if not S.ok then return end
        check(S.benchShut == true, "W17. the workbench going closes it (within 30 s: the mod's own count)", S.t17 and ("after " .. tostring(math.floor((now() - S.t17) / 100) / 10) .. " s") or "")
        S.bench = placeBench()
        if not S.bench then check(false, "the workbench placed again"); S.ok = false end
    end)

    -- ========================================================================
    -- Q. the mod's question as ZeD's
    -- ========================================================================
    reopen("production")
    step(5, function()
        if not S.ok then return end
        local w = win()
        check(w.s.tab == "production" and w._canStart == true, "Q0. the window on Production, Start on", tostring(w.s.tab))
        invData().lsWkID = "9-9-9-9"
        clearQueue()
        click(w, btnHit(w, "start"))
    end)
    step(1, waitFor(function() local t = top(); return t ~= nil and t.kind == "question" end, 3000, "q1"))
    step(10, function()
        if not S.ok then return end
        local t, w = top(), win()
        check(S.q1 == true and t ~= nil, "Q1. Start over another project asks ZeD's question", t and rect(t) or "none")
        check(shown("LSInvForgetPanel") == 0, "Q1. the mod's own panel does not show")
        if not t then return end
        local want = WB.plain(txt("IGUI_Inventions_Abandon"))
        check(tostring(t.text or ""):find(want:sub(1, 30), 1, true) ~= nil and want ~= "IGUI_Inventions_Abandon", "Q1. in the mod's words", tostring(t.text))
        check(w ~= nil and w:isAsking(), "Q1. the window waits under it", tostring(w and w:isAsking()))
        check(onScreen(t), "Q1. the question is whole on the screen", rect(t))
        shot("abandon_question")
        t:answerCancel()
    end)
    step(10, function()
        if not S.ok then return end
        local w = win()
        check(top() == nil and w ~= nil and not w:isAsking(), "Q2. No keeps the window", tostring(w ~= nil))
        check(#queued() == 0, "Q2. and starts nothing", table.concat(queued(), ", "))
        if w then click(w, btnHit(w, "start")) end
    end)
    step(1, waitFor(function() local t = top(); return t ~= nil and t.kind == "question" end, 3000, "q2"))
    step(5, function()
        if not S.ok then return end
        local t = top()
        if t then t:pressPrimary() end
    end)
    step(10, function()
        if not S.ok then return end
        local q = queued()
        check(top() == nil and win() == nil, "Q3. Yes closes the window", tostring(win() ~= nil))
        check(#q > 0, "Q3. and sets the mod's work up (the character goes to the workbench)", table.concat(q, ", "))
        clearQueue()
        -- Set-up for Inventing over the project: the mod's panel is ZeD's question
        openMenu()
    end)
    step(1, waitFor(menuUp, 3000, "menuQ"))
    step(10, function()
        if not S.ok then return end
        local e = entry(txt("ContextMenu_Inventions_Invent"))
        say("Q4. Set-up for Inventing in the menu: " .. tostring(e ~= nil) .. ", off " .. tostring(e and e.off) .. " (" .. tostring(e and e.why) .. ")")
        if e and not e.off then
            e.fire()
        else
            -- (nothing new to invent once all is learned: the mod's own call, as its entry makes it)
            local inv = nil
            for k, v in pairs(invData()) do if type(v) == "table" and v.invName and v.invType then inv = v; break end end
            closeMenus()
            if inv then pcall(IW.onBeginInventOption, { invLib = { inv }, toysLib = {} }) end
        end
    end)
    step(1, waitFor(function() local t = top(); return t ~= nil and t.kind == "question" end, 3000, "q3"))
    step(10, function()
        if not S.ok then return end
        local t = top()
        check(S.q3 == true and t ~= nil, "Q4. Set-up for Inventing over a project asks ZeD's question", t and rect(t) or "none")
        check(shown("LSInvForgetPanel") == 0, "Q4. the mod's own panel does not show", shown("LSInvForgetPanel") .. " showing")
        shot("setup_question")
        if t then t:answerCancel() end
    end)
    step(10, function()
        if not S.ok then return end
        check(top() == nil and #queued() == 0, "Q4. No starts nothing", table.concat(queued(), ", "))
        invData().lsWkID = nil
        clearQueue()
    end)

    -- ========================================================================
    -- P. the pad
    -- ========================================================================
    reopen("research")
    step(3, function()
        if not S.ok then return end
        WB.qaJoy = { player = pn, id = -1 }
    end)
    -- (Dec 4 2026: the window lands the pad in its update(), which the game runs every 100 ms: wait for it)
    step(1, waitFor(function() local w = win(); return w ~= nil and w._foc ~= nil end, 1500, "landed"))
    step(2, function()
        if not S.ok then return end
        local w = win()
        local f = w._foc or {}
        check(f.list == "mid" and f.i == pick(w).mid, "P1. the pad lands on the picked improvement", tostring(f.list) .. " " .. tostring(f.i))
        S.info1 = view(w).info and view(w).info.title
        S.mid1 = pick(w).mid
        w:onJoypadDirDown()
    end)
    step(5, function()
        if not S.ok then return end
        local w = win()
        local f = w._foc or {}
        local c = view(w)
        check(f.list == "mid" and f.i == S.mid1 + 1 and pick(w).mid == f.i and c.info ~= nil and c.info.title ~= S.info1,
            "P2. Down steps, and the pick and the details follow", tostring(S.info1) .. " -> " .. tostring(c.info and c.info.title))
        -- the pad's line on a row Start is off for: the reason leads, cut to the room the prompts leave it
        local list = {}
        pcall(function() list = w:getFooterPrompts() or {} end)
        local note = (type(list[1]) == "string") and list[1] or nil
        say("P3. the pad's line: " .. promptsText(w) .. "; Start " .. tostring(w._canStart) .. " (" .. tostring(w._startWhy) .. ")")
        if w._canStart then
            check(note == nil, "P3. Start is on here: the line has no note")
        else
            local rest = {}
            for i = 2, #list do rest[#rest + 1] = list[i] end
            local room = ZeD.footerNoteRoom(w, rest)
            local nw = note and ZeD.TM:MeasureStringX(ZeD.T.fontF2, note) or 0
            check(note ~= nil and cutOf(note, WB.oneLine(w._startWhy)), "P3. where A does nothing, the reason leads the pad's line", tostring(note))
            check(note ~= nil and nw <= room, "P3. cut to its room, clear of the prompts", string.format("note %d px, room %d px", nw, room))
            local last = list[#list]
            check(type(last) == "table" and last.glyph == "B", "P3. B Cancel ends the line", promptsText(w))
        end
        shot("pad_note")
        -- (A where Start is off; where it is on, A is checked on Production at P9, so the window stays for P5-P8)
        S.canA = w._canStart
        clearQueue()
        if not S.canA then w:onJoypadDown(Joypad.AButton, WB.qaJoy) end
    end)
    step(5, function()
        if not S.ok then return end
        local w = win()
        if S.canA then
            local pt = promptsText(w)
            check(pt:find("A " .. txt("IGUI_Inventions_StartRes"), 1, true) == 1, "P4. on an improvement Start is on for, A says Start", pt)
        else
            check(w ~= nil and #queued() == 0, "P4. A on an improvement Start is off for does nothing", tostring(w ~= nil))
        end
    end)
    step(3, function()
        if not S.ok then return end
        if not win() then return end
        local w = win()
        w:onJoypadDirLeft()
    end)
    step(5, function()
        if not S.ok then return end
        local w = win()
        if not w then return end
        local f = w._foc or {}
        check(f.list == "left", "P5. Left goes to the inventions", tostring(f.list) .. " " .. tostring(f.i))
        S.left1 = pick(w).left
        local pt = promptsText(w)
        check(pt == "A " .. tr("UI_ZeD_Prompt_Select") .. ", B " .. txt("UI_Cancel"), "P5. its prompts: A Select, B Cancel", pt)
        if #w.s.knownInv >= 2 then
            if f.i == 1 then w:onJoypadDirDown() else w:onJoypadDirUp() end
        end
    end)
    step(3, function()
        if not S.ok then return end
        local w = win()
        if not w then return end
        S.leftTo = (w._foc or {}).i
        w:onJoypadDown(Joypad.AButton, WB.qaJoy)
    end)
    step(5, function()
        if not S.ok then return end
        local w = win()
        if not w then return end
        check(#w.s.knownInv < 2 or (pick(w).left == S.leftTo and pick(w).left ~= S.left1 and pick(w).mid == 1),
            "P5. A opens another invention", tostring(S.left1) .. " -> " .. tostring(pick(w).left))
        shot("pad_inventions")
        -- up the list and off its top: the tabs
        local guard = 0
        while (w._foc or {}).list == "left" and guard < 40 do w:onJoypadDirUp(); guard = guard + 1 end
    end)
    step(3, function()
        if not S.ok then return end
        local w = win()
        if not w then return end
        local f = w._foc or {}
        check(f.id == "tab1" or f.id == "tab2", "P6. Up off the inventions reaches the tabs", tostring(f.id))
        if f.id == "tab1" then w:onJoypadDirRight() end
    end)
    step(3, function()
        if not S.ok then return end
        local w = win()
        if not w then return end
        check((w._foc or {}).id == "tab2", "P6. the pad on Production", tostring((w._foc or {}).id))
        w:onJoypadDown(Joypad.AButton, WB.qaJoy)
    end)
    step(5, function()
        if not S.ok then return end
        local w = win()
        if not w then return end
        check(w.s.tab == "production", "P6. A opens Production", tostring(w.s.tab))
        shot("pad_production")
        -- the pad's Start: the game's pause (a stand-in pad with the game's pause call)
        S.paused = 0
        local fake = { player = pn, id = -1, controller = { onPauseButtonPressed = function() S.paused = S.paused + 1 end } }
        w:onJoypadDown(Joypad.Start, fake)
    end)
    step(3, function()
        if not S.ok then return end
        local w = win()
        check(S.paused == 1 and w ~= nil, "P7. the pad's Start pauses the game (the pad's own pause), the window stays", "pause calls " .. tostring(S.paused))
        if w then w:onJoypadDown(Joypad.BButton, WB.qaJoy) end
    end)
    step(5, function()
        if not S.ok then return end
        check(win() == nil, "P8. B cancels")
        WB.qaJoy = nil
    end)
    -- P9. A where Start is on (a thing to make): the work is set up and the window closes
    reopen("production")
    step(3, function()
        if not S.ok then return end
        WB.qaJoy = { player = pn, id = -1 }
    end)
    -- (Dec 4 2026: as at P1, the landing comes in the window's update(), every 100 ms; at 1280x800 five frames are
    -- less than that)
    step(1, waitFor(function() local w = win(); return w ~= nil and w._foc ~= nil end, 1500, "landed9"))
    step(2, function()
        if not S.ok then return end
        local w = win()
        local f = w._foc or {}
        local pt = promptsText(w)
        check(f.list == "mid" and w._canStart == true and pt:find("A " .. txt("IGUI_Inventions_StartRes"), 1, true) == 1,
            "P9. on Production the pad lands on the thing picked, A says Start", tostring(f.list) .. "; " .. pt)
        shot("pad_start_on")
        clearQueue()
        w:onJoypadDown(Joypad.AButton, WB.qaJoy)
    end)
    step(5, function()
        if not S.ok then return end
        check(win() == nil and #queued() > 0, "P9. A starts it (the character goes to the workbench) and the window closes",
            table.concat(queued(), ", "))
        clearQueue()
        WB.qaJoy = nil
    end)
end

-- the end (always: the window and the questions shut, the workbench away, the character's project as it was)
step(10, function()
    if WB then WB.qaJoy = nil end
    local w = win()
    if w then pcall(function() w:finish() end) end
    local t = top()
    if t then pcall(function() t:answerCancel() end) end
    for _, tp in ipairs({ "LSResearchMenu", "LSProductionMenu", "LSResearchInvPanel", "LSProductionInvPanel", "LSInvForgetPanel" }) do
        for _, x in ipairs(instancesOf(tp)) do pcall(function() x:close() end) end
    end
    closeMenus()
    clearQueue()
    pcall(function() p:setSneaking(false) end)
    if p then pcall(function() invData().lsWkID = S.wk0 end) end
    for n, v in pairs(S.moods0 or {}) do pcall(function() local m = p:getModData().LSMoodles[n]; m.Value, m.Level = v[1], v[2] end) end
    if S.cool then S.cool.mentalBlock = S.block0 end
    unplace(S.bench)
    if pauseUp() then escape() end
    if not S.err0 then return end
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
