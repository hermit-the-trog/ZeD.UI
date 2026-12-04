-- ZeDUI/tools/qa/lifestyle_ambitions.lua  (Dec 3 2026, QA; tag lsa): IN GAME, with ZeD and Lifestyle: Hobbies, ONLY ON
-- THE THROWAWAY SAVE Saves/Sandbox/ZeD-Shots-LsZed (lifestyle_side_run.ps1 -Popups makes and deletes it).
-- Build 4b2a52dc6, punch 284 piece 3 (Hermit, Dec 3: "The ambitions and looks menu"): the mod's Ambitions window
-- becomes a page of ZeD's Journal. Build's eight points:
--   1. the emote wheel's Ambitions slice opens the Character window on the Journal's "Ambitions" page (after
--      Recipes); the mod's own window (LSAmbitionsMenu) does not show
--   2. one list under one scroll: Active first, then the mod's groups as folds; a row's picture, name, state; a
--      hidden one reads "Hidden Ambition" and does not open
--   3. pressing a row opens it in place (its goals listed); pressing it again closes it
--   4. the band: "0/1 in progress | 0/3 total" and Activate; the question "Activate this ambition?" with the hours
--      over the band; Cancel changes nothing; the verb activates it (Active, the count up)
--   5. while it cools down, Deactivate is shut and the help line says the hours; with every slot taken, Activate is
--      shut on another and the help line says why
--   6. the Journal header's search finds ambitions by name
--   7. controller: sections, rows and the band's verb are stops; while the question is up only Cancel and the verb,
--      Cancel first
--   8. ambitions off in the sandbox: the page leaves the strip and the slice opens the mod's own window (put back)
-- A throwaway save: the ambition taken up is not put back. Pictures lsaz_NN_<what>.png. grep "ZEDQA lsa".
local TAG = "lsa"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0, helps = {} }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("lsaz_%02d_%s", S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
-- a step runs after n frames; returning "wait" runs it again next frame
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local p = getPlayer()
local pn = p and p:getPlayerNum() or 0
local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()

local A = ZeD and ZeD.ModSupport and ZeD.ModSupport.LifestyleAmbitions
local J = ZeD and ZeD.JournalTab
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
local function onScreen(t)
    local ok, d = false, "?"
    pcall(function()
        local x, y, w, h = t:getAbsoluteX(), t:getAbsoluteY(), t:getWidth(), t:getHeight()
        d = string.format("%s %d,%d %dx%d visible %s", tostring(t.Type), x, y, w, h, tostring(t:isVisible()))
        ok = t:isVisible() and x >= 0 and y >= 0 and x + w <= sw and y + h <= sh and w > 0 and h > 0
    end)
    return ok, d
end
local function closeAll(names)
    for _, t in ipairs(uiOfType(names)) do
        pcall(function() if t.close then t:close() end end)
        pcall(function() t:setVisible(false); t:removeFromUIManager() end)
    end
end
local MOD_WINS = { LSAmbitionsMenu = true, LSAmbitionsConfMenu = true }
local function errTotal()
    local n = 0
    pcall(function()
        for _, c in pairs(ZeD.ErrorBox.errorsBySource()) do n = n + (tonumber(c) or (type(c) == "table" and #c) or 0) end
    end)
    return n
end

local function cw() local w = nil; pcall(function() w = ZeD_CharacterWindow.getWindow(pn) end); return w end
local function cwOpen() local o = false; pcall(function() o = ZeD_CharacterWindow.isOpen(pn) end); return o end
local function st() local w = cw(); return w and A and A.state(w) or nil end
local function pageIdx() return J and J.pageIndex and J.pageIndex(A and A.PAGE_ID or "lsambitions") or nil end
local function onPage() local w = cw(); return w ~= nil and w._activeTab == "journal" and w._journalSubTab == pageIdx() end
local function stripPages()
    local out = {}
    local w = cw()
    for _, z in ipairs(w and w._journalTabZones or {}) do out[#out + 1] = z.page end
    return out
end
local function has(list, v) for _, x in ipairs(list) do if x == v then return true end end return false end

-- the page's zones this frame (sec:<key>, row:<name>, verb), in draw order
local function zones() local w = cw(); return w and w._lsaZones or {} end
local function zoneById(id) for _, z in ipairs(zones()) do if z.id == id then return z end end return nil end
local function inView(z)
    local s = st()
    if not (z and s) then return false end
    if not z.scrolls then return true end
    local c = s.clip
    return c ~= nil and z.y >= c.y and z.y + z.h <= c.y + c.h
end
local function press(z)
    if not z then return false end
    local w = cw()
    local ok, took = pcall(J.pageClick, w, z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2))
    return ok and took
end
local function idsOf(els) local t = {}; for _, e in ipairs(els or {}) do t[#t + 1] = tostring(e.id) end; return t end

local function amb(name) local all = A and A.all(p); return all and all[name] or nil end
local function wheelSlice()
    local want = getText("IGUI_LSAmbitions_RadialOption")
    local found = nil
    pcall(function()
        local m = ISEmoteRadialMenu:new(p)
        m:fillMenu()
        for _, s in ipairs(getPlayerRadialMenu(pn).slices or {}) do
            if tostring(s.text):gsub("\n", " "):find(want, 1, true) then found = s end
        end
    end)
    return found
end
local function runSlice(s)
    pcall(function() getPlayerRadialMenu(pn):undisplay() end)
    local c = s and s.command
    if not (c and c[1]) then return false end
    return pcall(c[1], c[2], c[3], c[4], c[5], c[6], c[7])
end

-- the help line: what the page asks to show (ZeD.Help.set, watched for the run; put back at the end)
local realHelpSet = ZeD and ZeD.Help and ZeD.Help.set
local function watchHelp(on)
    if not realHelpSet then return end
    if on then
        ZeD.Help.set = function(panel, text)
            if text and text ~= "" then
                S.helps[#S.helps + 1] = tostring(text)
                if #S.helps > 40 then table.remove(S.helps, 1) end
            end
            return realHelpSet(panel, text)
        end
    else
        ZeD.Help.set = realHelpSet
    end
end
local function helpHas(words)
    for i = #S.helps, 1, -1 do if S.helps[i]:find(words, 1, true) then return true, S.helps[i] end end
    return false, S.helps[#S.helps] or "(none)"
end
-- the pad's focus on the page's stop id (lsa:...), its marks showing
local function padTo(id)
    local w = cw()
    if not (Focus and w) then return false end
    pcall(Focus.claimFocus, w)
    pcall(Focus.dispatchJoypadDir, w, "down")   -- (a pad press shows the marks)
    -- the ring's zone holding the stop (its name logged, whichever it is)
    local zn, names = nil, {}
    pcall(function()
        for _, z in ipairs(w._focusRing or {}) do
            names[#names + 1] = tostring(z.zone) .. "(" .. #(z.elements or {}) .. ")"
            for _, e in ipairs(z.elements or {}) do if e.id == id then zn = z.zone end end
        end
    end)
    say("pad ring: " .. table.concat(names, " ") .. "; " .. id .. " in " .. tostring(zn))
    if not zn then return false end
    local ok = false
    pcall(function() ok = Focus.focusWhere(w, zn, function(e) return e.id == id end) ~= nil end)
    return ok
end
-- the open row's part in view (636738ce5): its row in view, and its open part's end in view or its row at the top
local function openShown(name)
    local s, zs, at = st(), zones(), nil
    for i, z in ipairs(zs) do if z.id == "row:" .. name then at = i end end
    local z = at and zs[at]
    if not (s and s.clip and z) then return false, "no row" end
    local nxt = zs[at + 1]
    local endY = (nxt and nxt.scrolls) and nxt.y or (s.clip.y + s.clip.h)
    local bottom = s.clip.y + s.clip.h
    local ok = inView(z) and (endY <= bottom + 2 or z.y <= s.clip.y + z.h)
    return ok, string.format("row at %d, open part to %d, view %d to %d", z.y, endY, s.clip.y, bottom)
end
-- scroll the page so zone z is in view (the page's own scroll)
local function scrollTo(z)
    local s = st()
    if not (s and z and s.clip and s.total) then return end
    local h = s.clip.h
    if s.total <= h then return end
    local off = s.scroll.scrollPos * (s.total - h)
    local newOff = math.max(0, math.min(s.total - h, off + (z.y - s.clip.y) - 10))
    s.scroll:setScrollPos(newOff / (s.total - h))
end
local function liveId()
    local w = cw()
    local e = nil
    pcall(function() e = Focus.liveElement(w) end)
    return e and e.id or nil
end

-- 0. the save, the page's code, the start
step(30, function()
    local w = nil
    pcall(function() w = getWorld():getWorld() end)
    S.ok = (w == "ZeD-Shots-LsZed") and A ~= nil and J ~= nil
    check(S.ok, "the game is the throwaway copy with ZeD and the mod", tostring(w) .. ", page code " .. tostring(A ~= nil))
    if not S.ok then return end
    check(A.on(), "0. ambitions are on in this game's sandbox (LSAmbt.Toggle)", "Toggle " .. tostring(SandboxVars.LSAmbt and SandboxVars.LSAmbt.Toggle))
    local inL, totL, cd = A.limits()
    say("0. limits: " .. inL .. " in progress, " .. totL .. " total, cooldown " .. cd .. " h; ambitions listed " .. #A.sorted(p))
    S.err0 = errTotal()
    closeAll(MOD_WINS)
    pcall(function() if cwOpen() then ZeD_CharacterWindow.toggleBothPaired(pn) end end)
    watchHelp(true)
end)

-- 1. the emote wheel's slice
step(20, function()
    if not S.ok then return end
    S.slice = wheelSlice()
    check(S.slice ~= nil, "1. the emote wheel has the Ambitions slice", S.slice and tostring(S.slice.text) or "not there")
end)
step(20, function()
    if not (S.ok and S.slice) then return end
    local ok, err = runSlice(S.slice)
    if not ok then say("1. the slice's command: " .. tostring(err)) end
end)
step(60, function()
    if not S.ok then return end
    local mods = visibleOfType(MOD_WINS)
    check(#mods == 0, "1. the mod's own Ambitions window does not show", #mods .. " of the mod's windows showing")
    check(cwOpen() and onPage(), "1. the slice opens the Character window on the Journal's Ambitions page",
        "open " .. tostring(cwOpen()) .. ", tab " .. tostring(cw() and cw()._activeTab) .. ", page " .. tostring(cw() and cw()._journalSubTab) .. " of " .. tostring(pageIdx()))
    local idx, rec = pageIdx(), J.pageIndex("recipes")
    local lo = J.pageIndex("loadouts")
    local pages = stripPages()
    check(idx ~= nil and has(pages, idx) and rec ~= nil and idx > rec and (lo == nil or idx > lo),
        "1. the page is in the Journal's strip, after Recipes" .. (lo and " and Loadouts" or ""),
        "strip pages " .. table.concat(pages, ",") .. "; recipes " .. tostring(rec) .. ", loadouts " .. tostring(lo) .. ", ambitions " .. tostring(idx))
    local word = getText("IGUI_LSAmbitions_RadialOption")
    check(word == "Ambitions", "1. its tab reads Ambitions (the slice's own word)", word)
    shot("page")
end)

-- 2. the list
step(10, function()
    if not (S.ok and onPage()) then return end
    local s = st()
    check(s ~= nil and J.pageScroll(cw()) == s.scroll, "2. one scroll for the page (the page's own, the wheel's)", tostring(s and s.scroll))
    local secs, rows = {}, {}
    for _, z in ipairs(zones()) do
        if z.id:sub(1, 4) == "sec:" then secs[#secs + 1] = z.id:sub(5)
        elseif z.id:sub(1, 4) == "row:" then rows[#rows + 1] = z.id:sub(5) end
    end
    say("2. sections: " .. table.concat(secs, ", ") .. "; " .. #rows .. " rows")
    -- Active first, then the mod's groups in the mod's order
    local want, cats = { "active" }, {}
    local byCat = {}
    for _, v in ipairs(A.sorted(p)) do if not v.isActive then byCat[v.cat or "None"] = true end end
    for _, c in ipairs(A.CATS) do if byCat[c] then want[#want + 1] = c end end
    if byCat.None then want[#want + 1] = "None" end
    check(table.concat(secs, ",") == table.concat(want, ","), "2. Active first, then the mod's groups as folds in its order",
        "drawn " .. table.concat(secs, ",") .. " | the mod's " .. table.concat(want, ","))
    local active = 0
    for _, v in ipairs(A.sorted(p)) do if v.isActive then active = active + 1 end end
    S.active0 = active
    say("2. active at the start: " .. active)
    check(#rows == #A.sorted(p), "2. every ambition the mod lists has a row", #rows .. " rows, " .. #A.sorted(p) .. " listed")
    -- the states and the hidden ones
    local n = { Completed = 0, Active = 0, Passive = 0, hidden = 0, plain = 0 }
    S.hidden = nil
    for _, v in ipairs(A.sorted(p)) do
        if v.isHidden then n.hidden = n.hidden + 1; S.hidden = S.hidden or v
        elseif v.completed then n.Completed = n.Completed + 1
        elseif v.isActive then n.Active = n.Active + 1
        elseif v.isPassive then n.Passive = n.Passive + 1
        else n.plain = n.plain + 1 end
    end
    say(string.format("2. states: %d completed, %d active, %d passive, %d hidden, %d with no state", n.Completed, n.Active, n.Passive, n.hidden, n.plain))
    if S.hidden then
        local nm = A.name(S.hidden)
        check(nm == getText("IGUI_LSAmbitions_Text_Hidden") and nm ~= tostring(S.hidden.name), "2. a hidden one reads Hidden Ambition, not its name", nm)
        scrollTo(zoneById("row:" .. tostring(S.hidden.name)))
    else
        say("2. no hidden ambition in this game: the hidden row not checked")
    end
end)
step(10, function()
    if not (S.ok and S.hidden) then return end
    local z = zoneById("row:" .. tostring(S.hidden.name))
    check(z ~= nil and inView(z), "2. the page scrolls to a hidden one", z and ("row at " .. z.y) or "no row")
    if z and inView(z) then press(z); S.hiddenZ = true end
end)
step(10, function()
    if not (S.ok and S.hiddenZ) then return end
    local s = st()
    check(s.sel == nil, "2. pressing a hidden one opens nothing", "open " .. tostring(s.sel))
    shot("hidden")
    s.scroll:setScrollPos(0)
end)

-- 3. a row opens in place and closes again
step(5, function()
    if not (S.ok and onPage()) then return end
    S.X = nil
    for _, v in ipairs(A.sorted(p)) do
        local vb = A.verb(p, v)
        local z = zoneById("row:" .. tostring(v.name))
        if not S.X and vb and vb.on and not vb.why and not v.isActive and not v.completed and z and inView(z) then S.X = v end
    end
    check(S.X ~= nil, "3. an ambition to take up is in view", S.X and (tostring(S.X.name) .. " (" .. tostring(A.name(S.X)) .. ", " .. tostring(S.X.cat) .. ")") or "none")
    if not S.X then return end
    local z = zoneById("row:" .. S.X.name)
    S.rowH = z.h
    check(press(z), "3. the row takes the press", z.id)
end)
step(10, function()
    if not (S.ok and S.X) then return end
    local s = st()
    check(s.sel == S.X.name, "3. pressing the row opens it", "open " .. tostring(s.sel))
    -- opened in place: the next zone sits below the open part, not one row down
    local zs, at = zones(), nil
    for i, z in ipairs(zs) do if z.id == "row:" .. S.X.name then at = i end end
    local z, nxt = at and zs[at], at and zs[at + 1]
    local gap = (z and nxt and nxt.id ~= "verb") and (nxt.y - z.y) or nil
    check(gap ~= nil and gap > z.h * 2, "3. it opens in place, under its row (the rows below move down)",
        "row " .. tostring(z and z.h) .. " high, next zone " .. tostring(nxt and nxt.id) .. " " .. tostring(gap) .. " below")
    local shownOk, shownD = openShown(S.X.name)
    check(shownOk, "3. the view moves to show the open part, its row in sight", shownD)
    local goals = {}
    for _, g in ipairs(A.goals(S.X)) do goals[#goals + 1] = (g.met and "[x] " or "[ ] ") .. g.text end
    say("3. its goals: " .. (#goals > 0 and table.concat(goals, " | ") or "(none)"))
    local desc = getText("IGUI_LSAmbitions_" .. S.X.name .. "_desc")
    say("3. its words: " .. tostring(desc):sub(1, 140))
    shot("open")
    press(zoneById("row:" .. S.X.name))
end)
step(10, function()
    if not (S.ok and S.X) then return end
    check(st().sel == nil, "3. pressing it again closes it", "open " .. tostring(st().sel))
    press(zoneById("row:" .. S.X.name))
end)

-- 4. the band: the counts, Activate, the question, Cancel, the verb
step(10, function()
    if not (S.ok and S.X) then return end
    local s = st()
    local ct = A.countText(p)
    S.count0 = ct
    check(ct:match("^%d+/%d+ .+ | %d+/%d+ .+$") ~= nil, "4. the band counts in progress and total", ct)
    check(s.sel == S.X.name and s.verbRect ~= nil, "4. the open one's Activate is in the band",
        "open " .. tostring(s.sel) .. ", verb " .. tostring(s.verbRect and (s.verbRect.x .. "," .. s.verbRect.y)))
    -- 7. the pad's stops with an open one: sections, rows and the band's verb
    local els, modal = J.pageFocusables(cw())
    local sec, row, verb = 0, 0, 0
    for _, e in ipairs(els) do
        local id = tostring(e.id)
        if id:find("^lsa:sec:") then sec = sec + 1 elseif id:find("^lsa:row:") then row = row + 1 elseif id == "lsa:verb" then verb = verb + 1 end
    end
    check(not modal and sec > 0 and row > 0 and verb == 1, "7. the pad's stops: sections, rows and the band's Activate",
        sec .. " sections, " .. row .. " rows, " .. verb .. " verb, modal " .. tostring(modal))
    press(zoneById("verb"))
end)
step(10, function()
    if not (S.ok and S.X) then return end
    local s = st()
    check(s.ask == S.X.name, "4. Activate asks first, in the band", "asking " .. tostring(s.ask))
    local shownOk, shownD = openShown(S.X.name)
    check(shownOk, "4. while it asks, the open part (the hours at its top) is in view", shownD)
    local q = getText("IGUI_LSAmbitions_Confirm_Activate")
    say("4. the question: " .. tostring(q) .. "; over the band: " .. tostring(getText("IGUI_LSAmbitions_Confirm_Warning")) .. " " .. tostring(A.lockHours(select(3, A.limits()))) .. " hours")
    -- 7. while it asks: only Cancel and the verb, Cancel first
    local els, modal = J.pageFocusables(cw())
    local ids = idsOf(els)
    check(modal and table.concat(ids, ",") == "lsa:ask:cancel,lsa:ask:verb" and els._focusIdx == 1,
        "7. while the question is up the pad has only Cancel and the verb, Cancel first",
        "modal " .. tostring(modal) .. ", stops " .. table.concat(ids, ",") .. ", lands on " .. tostring(els._focusIdx))
    shot("ask")
    local r = s.askRects
    S.askCancel = r and r.cancel
    if r and r.cancel then press({ x = r.cancel.x, y = r.cancel.y, w = r.cancel.w, h = r.cancel.h }) end
end)
step(10, function()
    if not (S.ok and S.X) then return end
    local s, v = st(), amb(S.X.name)
    check(S.askCancel ~= nil and s.ask == nil and not v.isActive and A.cooldown(v) == nil and A.countText(p) == S.count0,
        "4. Cancel changes nothing", "asking " .. tostring(s.ask) .. ", active " .. tostring(v.isActive) .. ", cooldown " .. tostring(v.cd) .. ", " .. A.countText(p))
    press(zoneById("verb"))
end)
step(10, function()
    if not (S.ok and S.X) then return end
    local r = st().askRects
    S.askVerb = r and r.verb
    if r and r.verb then press({ x = r.verb.x, y = r.verb.y, w = r.verb.w, h = r.verb.h }) end
end)
step(15, function()
    if not (S.ok and S.X) then return end
    local s, v = st(), amb(S.X.name)
    local active = A.counts(p)
    local _, _, cd = A.limits()
    check(S.askVerb ~= nil and v.isActive == true and active == S.active0 + 1, "4. the verb activates it and the count goes up",
        "active " .. tostring(v.isActive) .. ", " .. S.count0 .. " -> " .. A.countText(p))
    check(A.cooldown(v) ~= nil and A.cooldown(v) >= cd, "4. its cooldown starts (the sandbox's hours)", "cd " .. tostring(v.cd) .. ", sandbox " .. cd)
    local zs, under = zones(), nil
    local sec = nil
    for _, z in ipairs(zs) do
        if z.id:sub(1, 4) == "sec:" then sec = z.id:sub(5) end
        if z.id == "row:" .. S.X.name then under = sec end
    end
    check(under == "active", "4. it moves to Active", "under " .. tostring(under))
    shot("activated")
end)

-- 5. cooling down: Deactivate shut, the hours on the help line
step(5, function()
    if not (S.ok and S.X) then return end
    local vb = A.verb(p, amb(S.X.name))
    check(vb ~= nil and vb.on == false and vb.why == "wait", "5. while it cools down its Deactivate is shut", vb and ("on " .. tostring(vb.on) .. ", why " .. tostring(vb.why)) or "no verb")
    press(zoneById("verb"))
end)
step(10, function()
    if not (S.ok and S.X) then return end
    check(st().ask == nil, "5. pressing the shut Deactivate asks nothing", "asking " .. tostring(st().ask))
    S.helps = {}
    S.padOk = padTo("lsa:verb")
end)
step(30, function()
    if not (S.ok and S.X) then return end
    say("5. the pad on the verb: " .. tostring(S.padOk) .. ", live " .. tostring(liveId()))
    local want = ZeD.tr("UI_ZeD_Ambt_Wait", tostring(A.cooldown(amb(S.X.name))))
    local ok, line = helpHas(want)
    check(ok, "5. the help line says how many hours", line)
    shot("cooling")
end)
-- with every slot taken: Activate shut on another one
step(5, function()
    if not (S.ok and S.X) then return end
    pcall(Focus.releaseFocus, pn)
    press(zoneById("row:" .. S.X.name))   -- (closed: its open part pushed the rest out of view)
end)
step(10, function()
    if not (S.ok and S.X) then return end
    S.Y = nil
    for _, v in ipairs(A.sorted(p)) do
        if not S.Y and v.name ~= S.X.name and not v.isActive and not v.completed and not v.isPassive and not v.isHidden and zoneById("row:" .. tostring(v.name)) then S.Y = v end
    end
    check(S.Y ~= nil, "5. another one to take up is listed", S.Y and S.Y.name or "none")
    if S.Y then scrollTo(zoneById("row:" .. S.Y.name)) end
end)
step(10, function()
    if not (S.ok and S.Y) then return end
    local z = zoneById("row:" .. S.Y.name)
    if z and inView(z) then press(z) else say("5. " .. S.Y.name .. " not in view after the scroll") end
end)
step(10, function()
    if not (S.ok and S.Y) then return end
    local inL, totL = A.limits()
    local active, inProg = A.counts(p)
    local full = inProg >= inL or active >= totL
    local vb = A.verb(p, amb(S.Y.name))
    say(string.format("5. %d/%d in progress, %d/%d total: every slot taken %s", inProg, inL, active, totL, tostring(full)))
    if full then
        check(st().sel == S.Y.name and vb and vb.on and vb.why == "full", "5. with every slot taken, Activate is shut on another one",
            "open " .. tostring(st().sel) .. ", why " .. tostring(vb and vb.why))
        press(zoneById("verb"))
        S.full = true
    else
        say("5. a slot is still free (the sandbox allows more): the full case not reached")
    end
end)
step(10, function()
    if not (S.ok and S.full) then return end
    check(st().ask == nil, "5. pressing the shut Activate asks nothing", "asking " .. tostring(st().ask))
    S.helps = {}
    S.padOk = padTo("lsa:verb")
end)
step(30, function()
    if not (S.ok and S.full) then return end
    local ok, line = helpHas(ZeD.tr("UI_ZeD_Ambt_Full"))
    check(ok, "5. the help line says why (every slot is taken)", line)
    -- 7. the pad's stops on the page: sections, rows and the band's verb
    local els, modal = J.pageFocusables(cw())
    local sec, row, verb = 0, 0, 0
    for _, e in ipairs(els) do
        local id = tostring(e.id)
        if id:find("^lsa:sec:") then sec = sec + 1 elseif id:find("^lsa:row:") then row = row + 1 elseif id == "lsa:verb" then verb = verb + 1 end
    end
    check(not modal and verb == 1, "7. the shut Activate is a pad stop too (so the pad can show why)",
        sec .. " sections, " .. row .. " rows, " .. verb .. " verb, modal " .. tostring(modal) .. "; live " .. tostring(liveId()))
    shot("full")
    pcall(Focus.releaseFocus, pn)
end)

-- 6. the Journal header's search
step(5, function()
    if not (S.ok and S.X and onPage()) then return end
    local w = cw()
    local f = w._lsaSearch
    check(f ~= nil and f:isVisible(), "6. the Journal header's search is up on the page", f and ("visible " .. tostring(f:isVisible())) or "no field")
    S.word = tostring(A.name(S.X)):match("^(%S+)") or tostring(A.name(S.X))
    if f and f.input then f.input:setText(string.lower(S.word)) end
end)
step(15, function()
    if not (S.ok and S.X and S.word) then return end
    local rows, all = {}, true
    for _, z in ipairs(zones()) do
        if z.id:sub(1, 4) == "row:" then
            local v = amb(z.id:sub(5))
            rows[#rows + 1] = z.id:sub(5)
            if not (v and tostring(A.name(v)):lower():find(string.lower(S.word), 1, true)) then all = false end
        end
    end
    check(#rows > 0 and all and has(rows, S.X.name) and #rows < #A.sorted(p), "6. the search finds ambitions by name",
        "'" .. S.word .. "': " .. table.concat(rows, ", "))
    shot("search")
    local f = cw()._lsaSearch
    if f and f.input then f.input:setText("zzqqxx") end
end)
step(15, function()
    if not (S.ok and S.X) then return end
    local n = 0
    for _, z in ipairs(zones()) do if z.id:sub(1, 4) == "row:" then n = n + 1 end end
    check(n == 0, "6. a search with no match lists no ambition (the page says so)", n .. " rows")
    shot("search_none")
    local f = cw()._lsaSearch
    if f then f:clear(); pcall(function() f.onFilter(f, "") end) end
end)

-- 8. ambitions off in the sandbox (put back after)
step(10, function()
    if not S.ok then return end
    S.toggle0 = SandboxVars.LSAmbt.Toggle
    SandboxVars.LSAmbt.Toggle = false
end)
step(20, function()
    if not S.ok then return end
    local pages = stripPages()
    check(not has(pages, pageIdx()), "8. with ambitions off the page is not in the Journal's strip", "strip pages " .. table.concat(pages, ","))
    shot("off_journal")
    pcall(function() if cwOpen() then ZeD_CharacterWindow.toggleBothPaired(pn) end end)
end)
step(20, function()
    if not S.ok then return end
    local s = wheelSlice()
    if s then runSlice(s) else pcall(function() LSAmbtMng.AmbitionsMenu() end) end
    say("8. the slice with ambitions off: " .. (s and "there" or "not on the wheel (the mod's own call made)"))
end)
step(60, function()
    if not S.ok then return end
    local w = visibleOfType(MOD_WINS)[1]
    local ok, d = false, "not open"
    if w then ok, d = onScreen(w) end
    check(ok and not cwOpen(), "8. with ambitions off the slice opens the mod's own window", d .. ", Character window open " .. tostring(cwOpen()))
    shot("off_mods_window")
    closeAll(MOD_WINS)
    SandboxVars.LSAmbt.Toggle = S.toggle0
end)

-- the end: no new errors, the help line let go
step(20, function()
    watchHelp(false)
    if not S.ok then return end
    check(SandboxVars.LSAmbt.Toggle == S.toggle0, "ambitions put back on", tostring(SandboxVars.LSAmbt.Toggle))
    local e = errTotal()
    check(e == S.err0, "no new errors", S.err0 .. " -> " .. e)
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
