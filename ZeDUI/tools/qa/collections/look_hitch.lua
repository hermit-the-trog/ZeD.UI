-- ZeDUI/tools/qa/collections/look_hitch.lua  (Dec 21 2026, Build; tag lok): the hitch hunt. Hermit: steady frames
-- over high ones, so this counts the SLOW frames (33 ms and over, 50, 100) scene by scene, and says for each what ran
-- in it. Works with ZeD-GUI on or off (whole_run.py --game), so a collection's own hitches can be told from ZeD's.
--   py -3 whole_run.py 0 --look look_hitch --wait          ZeD-GUI alone
--   py -3 whole_run.py 6 --look look_hitch --wait          a collection, the game's 3 GB
--   py -3 whole_run.py 6 --mem 8 --look look_hitch --wait  ... with 8 GB
--   py -3 whole_run.py 6 --game --look look_hitch --wait   ... with the game's own windows
--   py -3 whole_run.py 0 --look look_hitch --arg panels --nodebug   each panel's own drawing, ms a draw
--   py -3 whole_run.py 0 --look look_hitch --arg tabs_named    only the tabs, timed from the first open on (names the first open)
--   py -3 whole_run.py 6 --look look_hitch --arg menus         only right-click menus, twice, and what ZeD's rows cost part by part
--   py -3 whole_run.py 6 --look look_hitch --arg steady        only standing, windows shut and open: where an ordinary frame goes
--   py -3 whole_run.py 0 --look look_hitch --arg tapes         standing, windows shut and open: how often each part's draw tape
--                                                              plays and how often the part is drawn for real (TAPE lines)
--   py -3 whole_run.py 0 --look look_hitch --arg bench --nodebug   what one drawing call costs from Lua, each way of making
--                                                              it (BENCH lines, in a panel's own drawing, nothing shown)
--   py -3 whole_run.py 0 --look look_hitch --arg open60 --jfr  a minute with the windows open under Java's flight recorder
--                                                              (jfr_ui.py <run folder>: what the interface's draw goes to in Java)
--                                                              (HIST every frame's ms, PARTS the frame cut at the game's events,
--                                                              UI the interface's share frame by frame, FN ZeD's functions in NAMED)
-- Two passes over the same scenes: PLAIN (nothing timed but the frame, the truth about how many) and NAMED (ZeD's
-- functions and every window's update / prerender / render timed: slower, but it names what a slow frame went to).
-- A slow frame's line:
--   HIT <scene> | <ms> | at <what was being done> +<ms since> | mem <MB in use> <change in the frame>
--       | gaps: the frame cut at the game's events, each part 3 ms and over (">OnTick 40" = 40 ms up to the end of
--         OnTick's handlers since the mark before)  | ev: events that fired in it  | top: (NAMED) the most costly
-- grep "ZEDQA lok". Ends "ZEDQA lok DONE".
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local now = getTimestampMs
local p = getPlayer()
local zed = ZeD_CharacterWindow ~= nil and RT ~= nil
local SLOW = 33
local T0 = now()                     -- T+ on a slow frame: ms since this, to find it in Java's own record (gc.log, by the clock)
local ARG = ZEDQA_LOOK_ARG or ""     -- (whole_run.py --arg) "tabs_named": only the tabs, timed from the first open on

-- ------------------------------------------------------------------ the frame
local S, last = nil, nil                 -- the scene being counted (nil: between scenes), the last frame's end
local L, Lt, NOTE = "start", now(), nil  -- what is being done, since when, a word from the step for its frame
local marks, mn, ev = {}, 0, {}
local F, named = {}, false
local evAny, fAny = false, false
local memLast = nil
local function memNow()
    local ok, used = pcall(collectgarbage, "count")
    return (ok and type(used) == "number") and used / 1024 or nil
end
local function label(s) L, Lt = s, now() end
local function top()
    local l = {}
    for k, v in pairs(F) do if v >= 2 then l[#l + 1] = { k, v } end end
    table.sort(l, function(a, b) return a[2] > b[2] end)
    local out = {}
    for i = 1, math.min(12, #l) do out[i] = l[i][1] .. " " .. l[i][2] end
    return table.concat(out, ", ")
end
local function frame()
    local t = now()
    local m = memNow()
    if last and S then
        local d = t - last
        S.n, S.sum = S.n + 1, S.sum + d
        local b = d > 300 and 300 or d
        S.h[b] = (S.h[b] or 0) + 1
        if d > S.worst then S.worst = d end
        if m then S.memHi = math.max(S.memHi or 0, m) end
        if m and memLast and m > memLast then S.made = S.made + (m - memLast) end     -- memory taken: what the game must clear again
        if ARG == "steady" then      -- every frame cut at the game's events; the interface's part (OnPreUIDraw to OnPostUIDraw) by itself
            local prev, ui = last, 0
            for i = 1, mn, 2 do
                local gap = marks[i + 1] - prev
                S.part[marks[i]] = (S.part[marks[i]] or 0) + gap
                if marks[i] == "OnPostUIDraw" then ui = ui + gap end
                prev = marks[i + 1]
            end
            S.part["end"] = (S.part["end"] or 0) + (t - prev)
            local u = ui > 60 and 60 or ui
            S.ui[u] = (S.ui[u] or 0) + 1
            if named then for k, v in pairs(F) do S.fn[k] = (S.fn[k] or 0) + v end end
        end
        if d >= SLOW then
            local g, prev = {}, last
            for i = 1, mn, 2 do
                local gap = marks[i + 1] - prev
                if gap >= 3 then g[#g + 1] = ">" .. marks[i] .. " " .. gap end
                prev = marks[i + 1]
            end
            if t - prev >= 3 then g[#g + 1] = ">end " .. (t - prev) end
            local e = {}
            for k, v in pairs(ev) do e[#e + 1] = k .. " " .. v end
            S.hits[#S.hits + 1] = { d = d, t = t, at = L .. " +" .. (last - Lt), gaps = table.concat(g, ", "), ev = table.concat(e, ", "),
                mem = m, dm = (m and memLast) and (m - memLast) or nil, note = NOTE, top = named and top() or nil }
        end
    end
    mn = 0
    if evAny then ev, evAny = {}, false end      -- (flags: Kahlua cannot ask a table whether it is empty)
    if fAny then F, fAny = {}, false end
    NOTE, memLast, last = nil, m, t
end
local MARKS = { "OnTickEvenPaused", "OnTick", "OnPlayerUpdate", "OnPreUIDraw", "OnPostUIDraw", "OnPostRender" }
local COUNTS = { "LoadGridsquare", "ReuseGridsquare", "OnContainerUpdate", "OnRefreshInventoryWindowContainers", "OnClothingUpdated",
    "EveryOneMinute", "EveryTenMinutes", "EveryHours", "OnFillInventoryObjectContextMenu", "OnFillWorldObjectContextMenu",
    "OnObjectAdded", "OnCreateUI", "OnWeatherPeriodStage", "OnPlayerMove" }
local hooks = {}
for _, e in ipairs(MARKS) do
    if Events[e] then
        local f = function() if mn < 60 then marks[mn + 1], marks[mn + 2] = e, now(); mn = mn + 2 end end
        Events[e].Add(f); hooks[#hooks + 1] = { e, f }
    end
end
for _, e in ipairs(COUNTS) do
    if Events[e] then
        local f = function() ev[e] = (ev[e] or 0) + 1; evAny = true end
        Events[e].Add(f); hooks[#hooks + 1] = { e, f }
    end
end

-- ------------------------------------------------------------------ a scene
local PASS = "PLAIN"
local totals = {}
local CN = {}        -- (steady, NAMED) how many times each timed function ran in the scene
local function scene(name)
    S = { name = name, n = 0, sum = 0, worst = 0, h = {}, hits = {}, made = 0, part = {}, ui = {}, fn = {} }
    CN = {}
    last = nil
    label(name)
end
local function over(h, ms) local n = 0; for k, v in pairs(h) do if k >= ms then n = n + v end end return n end
local function pct(h, n, q)
    local want, c = math.ceil(n * q), 0
    for ms = 0, 300 do c = c + (h[ms] or 0); if c >= want then return ms end end
    return 300
end
local function sceneEnd()
    if not S or S.n == 0 then S = nil; return end
    local a, b, c = over(S.h, SLOW), over(S.h, 50), over(S.h, 100)
    say(string.format("SCENE %s | %s | %d frames in %.1f s | %d fps | usual %d ms, 99 in 100 under %d ms, worst %d ms | slow: %d (33 ms+), %d (50+), %d (100+) | mem %d MB, takes %d MB a second",
        PASS, S.name, S.n, S.sum / 1000, math.floor(S.n * 1000 / math.max(1, S.sum)), pct(S.h, S.n, 0.5), pct(S.h, S.n, 0.99), S.worst, a, b, c, math.floor(S.memHi or 0), math.floor(S.made * 1000 / math.max(1, S.sum))))
    totals[#totals + 1] = { PASS, S.name, S.sum / 1000, a, b, c, S.worst }
    if ARG == "steady" then
        local function hist(h, top)
            local o = {}
            for ms = 0, top do if h[ms] then o[#o + 1] = ms .. ":" .. h[ms] end end
            return table.concat(o, " ")
        end
        say("HIST " .. PASS .. " " .. S.name .. " | ms:frames | " .. hist(S.h, 300))
        say("UI " .. PASS .. " " .. S.name .. " | the interface's ms:frames | " .. hist(S.ui, 60))
        local o = {}
        for _, k in ipairs({ "OnTickEvenPaused", "OnTick", "OnPlayerUpdate", "OnPreUIDraw", "OnPostUIDraw", "OnPostRender", "end" }) do
            if S.part[k] then o[#o + 1] = ">" .. k .. " " .. (math.floor(S.part[k] * 100 / S.n) / 100) end
        end
        say("PARTS " .. PASS .. " " .. S.name .. " | ms a frame up to each | " .. table.concat(o, ", "))
        if named then
            local l = {}
            for k, v in pairs(S.fn) do l[#l + 1] = { k, v } end
            table.sort(l, function(x, y) return x[2] > y[2] end)
            -- a draw: a frame in which the interface took 2 ms or more (the game draws it 60 times a second, not every frame)
            local draws = 0
            for ms, c in pairs(S.ui) do if ms >= 2 then draws = draws + c end end
            draws = math.max(1, draws)
            say("DRAWS " .. S.name .. " | " .. draws .. " of " .. S.n .. " frames drew the interface")
            for i = 1, math.min(60, #l) do
                say("FN " .. S.name .. " | " .. (math.floor(l[i][2] * 1000 / draws) / 1000) .. " ms a draw | " .. (math.floor((CN[l[i][1]] or 0) * 10 / draws) / 10) .. " calls a draw | " .. l[i][1])
            end
            local c = {}
            for k, v in pairs(CN) do c[#c + 1] = { k, v } end
            table.sort(c, function(x, y) return x[2] > y[2] end)
            for i = 1, math.min(50, #c) do say("CALLS " .. S.name .. " | " .. (math.floor(c[i][2] * 10 / draws) / 10) .. " a draw | " .. c[i][1]) end
        end
    end
    table.sort(S.hits, function(x, y) return x.d > y.d end)
    for i = 1, math.min(14, #S.hits) do
        local r = S.hits[i]
        say(string.format("HIT %s %s | %d ms | T+%d | at %s | mem %s %s | gaps: %s | ev: %s%s%s", PASS, S.name, r.d, r.t - T0, r.at, r.mem and math.floor(r.mem) or "?",
            r.dm and ((r.dm >= 0 and "+" or "") .. math.floor(r.dm)) or "", r.gaps, r.ev, r.note and (" | note: " .. r.note) or "", r.top and (" | top: " .. r.top) or ""))
    end
    S = nil
end

-- ------------------------------------------------------------------ NAMED: timers on ZeD's functions and every window
local W = { list = {} }
-- (Dec 22 2026: a belt box, button or tab icon with someone's own function over its draw stays off tape, ZeD_Belt.lua
-- and ZeD_TabPx.lua. The timers are such functions: the two files are told here that these are the draws themselves,
-- so NAMED times what PLAIN ran.)
local function ownDraws()
    local B, TP = ZeD and ZeD.Belt, ZeD and ZeD.TabPx
    if B and ZeD_BeltHUD then B._box0, B._button0 = ZeD_BeltHUD._drawBox, ZeD_BeltHUD._drawButton end
    if TP then TP._icon0, TP._panel0 = TP.drawIcon, TP.drawLitPanel end
end
local function timed(t, k, key)
    local f = rawget(t, k)
    local inherited = f == nil
    if inherited then f = t[k] end
    if type(f) ~= "function" then return end
    local function done(t0, ...)
        local d = now() - t0
        if d > 0 then F[key] = (F[key] or 0) + d; fAny = true end
        return ...
    end
    t[k] = function(...) CN[key] = (CN[key] or 0) + 1; return done(now(), f(...)) end
    W.list[#W.list + 1] = { t, k, (not inherited) and f or nil }
end
local SKIP = { getWindow = true, isOpen = true, new = true, derive = true }
local function wrapZeD()
    if not ZeD then return end
    local MODS = {
        { "IR", ZeD.InventoryRenderer }, { "CT", ZeD.ContainerControls }, { "A", ZeD.Atoms }, { "M", ZeD.Molecules },
        { "TP", ZeD.TabPx }, { "Focus", ZeD.Input and ZeD.Input.Focus }, { "Det", ZeD.Input and ZeD.Input.Detector },
        { "Safe", ZeD.Safe }, { "Text", ZeD.Text }, { "Scale", ZeD.Scale }, { "Belt", ZeD.Belt }, { "Curtain", ZeD.Curtain },
        { "Px", ZeD.Px }, { "ZeD", ZeD }, { "CW", ZeD_CharacterWindow }, { "WW", ZeD_WorldWindow }, { "Panel", ZeD_Panel }, { "Window", ZeD_Window },
        { "TM", ZeD.TM }, { "Watch", ZeD.Watch }, { "BeltHUD", ZeD_BeltHUD }, { "Lean", ZeD.LeanDraw }, { "Surface", ZeD.Surface },
        { "Balloon", ZeD.Balloon }, { "MapsTab", ZeD.MapsTab }, { "MapsSurvey", ZeD.MapsSurvey }, { "Stations", ZeD.Stations },
        { "ItemCard", ZeD_ItemCard }, { "Overlay", ZeD_WindowOverlay }, { "Settings", ZeD.Settings }, { "Grid", ZeD.GridLayout },
        { "Craft", ZeD.CraftingCore }, { "Messages", ZeD.Messages }, { "Moodles", ZeD.Moodles }, { "ActionBar", ZeD.ActionBar },
        { "Health", ZeD.HealthTab }, { "Body", ZeD_BodyFigure }, { "BodyMod", ZeD.BodyFigure },
        { "Exercise", ZeD.Exercise }, { "Text2", ZeD.Text2 }, { "Halves", ZeD.Halves }, { "Pins", ZeD.Pins },
        { "Tape", ZeD.DrawTape }, { "Registry", ZeD.ContextMenu and ZeD.ContextMenu.Registry }, { "CtxList", ZeD_ContextList },
        { "RowMarks", ZeD.RowMarks }, { "Refresh", ZeD.Refresh }, { "PxIcon", ZeD.PxIcon }, { "CraftOptions", ZeD.CraftOptions },
        { "Skills", ZeD.SkillsTab }, { "Equip", ZeD.EquipmentTab }, { "Journal", ZeD.JournalTab }, { "Vehicle", ZeD.VehicleTab },
        { "RichTip", ZeD.RichTip }, { "Fishing", ZeD.FishingTab }, { "Farming", ZeD.FarmingTab }, { "Animals", ZeD.AnimalsTab }, { "Thermal", ZeD.ThermalTab },
        { "Build", ZeD.BuildTab }, { "Cooking", ZeD.CookingTab }, { "Nearby", ZeD.Nearby }, { "Tooltip", ZeD.TooltipLines },
    }
    local seen = {}
    for _, m in ipairs(MODS) do
        local tbl = m[2]
        if type(tbl) == "table" and not seen[tbl] then
            seen[tbl] = true
            local names = {}
            for k, v in pairs(tbl) do if type(v) == "function" and type(k) == "string" and not SKIP[k] then names[#names + 1] = k end end
            for _, k in ipairs(names) do timed(tbl, k, m[1] .. "." .. k) end
        end
    end
    ownDraws()
end
local function nameOf(t)
    for _, k in ipairs({ "Type", "name", "title", "_zedName" }) do
        if type(t[k]) == "string" and t[k] ~= "" and t[k] ~= "ISUIElement" and t[k] ~= "ISPanel" then return t[k] end
    end
    return tostring(t.Type or "?")
end
local function wrapUI()
    local l, seen = UIManager.getUI(), {}
    for i = 0, l:size() - 1 do
        local ok, t = pcall(function() return l:get(i):getTable() end)
        if ok and type(t) == "table" and not seen[t] then
            seen[t] = true
            local nm = "ui:" .. nameOf(t)
            for _, k in ipairs({ "update", "prerender", "render" }) do timed(t, k, nm .. "." .. k) end
        end
    end
end
local function unwrap()
    for i = #W.list, 1, -1 do local u = W.list[i]; u[1][u[2]] = u[3] end
    W.list = {}
    ownDraws()
end

-- ------------------------------------------------------------------ the scenes
local steps = {}
local function step(ms, fn) steps[#steps + 1] = { ms, fn } end
local function windows(open)
    if zed then
        if open then RT.pairOpen() else RT.pairShut() end
        return
    end
    for _, w in ipairs({ getPlayerInventory(0), getPlayerLoot(0) }) do
        w:setVisible(open)
        if open then w.isCollapsed = false; w.pin = true; w:clearMaxDrawHeight() end
    end
end
local function speed(n) pcall(function() UIManager.getSpeedControls():SetCurrentGameSpeed(n) end) end
local given = {}
local function give(ft)
    local it = nil
    pcall(function() it = p:getInventory():AddItem(ft) end)
    if it then given[#given + 1] = it end
    return it
end
local function takeBack()
    for _, it in ipairs(given) do pcall(function() local c = it:getContainer(); if c then c:Remove(it) end end) end
    given = {}
end
local x0, y0 = p:getX(), p:getY()
local function walk(dx)
    pcall(function()
        local sq = getCell():getGridSquare(math.floor(x0) + dx, math.floor(y0), p:getZ())
        if sq then ISTimedActionQueue.clear(p); ISTimedActionQueue.add(ISWalkToTimedAction:new(p, sq)) end
    end)
end
local THINGS = { "Base.WeldingMask", "Base.Axe", "Base.Pistol", "Base.TinnedBeans", "Base.Bag_ALICEpack", "Base.Book", "Base.RadioRed",
    "Base.Tshirt_DefaultTEXTURE", "Base.Bandage", "Base.Hammer", "Base.BlowTorch", "Base.Screwdriver", "Base.KitchenKnife", "Base.Crowbar",
    "Base.Plank", "Base.Shotgun", "Base.WaterBottle", "Base.Needle", "Base.Saucepan", "Base.Jacket_Padded" }
local LOOT = { "Base.Nails", "Base.Plank", "Base.TinnedBeans", "Base.Bandage", "Base.Screwdriver", "Base.Hammer", "Base.Book", "Base.Battery",
    "Base.Pen", "Base.Socks_Ankle", "Base.Apple", "Base.Lighter", "Base.RippedSheets", "Base.Wire", "Base.DuctTape" }
do      -- a thing of each of up to 24 mods too
    local per, n = {}, 0
    pcall(function()
        local all = getScriptManager():getAllItems()
        for i = 0, all:size() - 1 do
            local it, id, bad = all:get(i), nil, false
            pcall(function() id = it:getModID() end)
            pcall(function() bad = it:getObsolete() or it:isHidden() end)
            if id and id ~= "pz-vanilla" and not bad and not per[id] and n < 24 then per[id] = true; n = n + 1; THINGS[#THINGS + 1] = it:getFullName() end
        end
    end)
end

local function tabs()
    if not zed then return end
    for round = 1, 2 do
        step(200, function() scene(round == 1 and "every tab, the first time" or "every tab, again") end)
        for _, side in ipairs({ "char", "world" }) do
            for slot = 1, 16 do
                step(650, function()
                    local strip = side == "char" and RT.charStrip() or RT.worldStrip()
                    local id = RT.tabs(strip)[slot]
                    if not id then label(side .. " (no more tabs)"); return end
                    label(side .. " tab " .. id)
                    if side == "char" then RT.charTab(id) else RT.worldTab(id) end
                end)
            end
        end
        step(650, function() sceneEnd(); pcall(RT.charTab, "loot"); pcall(RT.worldTab, "loot") end)
    end
end
local function countRows(m, depth)      -- a menu's rows and those of the menus inside it
    local n = 0
    if not m or depth > 5 then return 0 end
    for i = 1, (m.numOptions or 1) - 1 do
        local o = m.options[i]
        if o then
            n = n + 1
            if o.subOption then n = n + countRows(m:getSubMenu(o.subOption), depth + 1) end
        end
    end
    return n
end
-- (--arg menus) what ZeD's own rows cost for a menu, part by part: each asked of every row, the rows inside too
local function parts(menu, ft)
    local R = ZeD.ContextMenu and ZeD.ContextMenu.Registry
    if not R then return end
    local all = {}
    local function walk(m, depth)
        if not m or depth > 5 then return end
        for i = 1, (m.numOptions or 1) - 1 do
            local o = m.options[i]
            if o then
                all[#all + 1] = o
                if o.subOption then walk(m:getSubMenu(o.subOption), depth + 1) end
            end
        end
    end
    walk(menu, 1)
    local function time(fn) local t0 = now(); for _, o in ipairs(all) do fn(o) end return now() - t0 end
    local tips = 0
    for _, o in ipairs(all) do if o.toolTip and o.toolTip.description then tips = tips + 1 end end
    local cat = time(function(o) R.categorize(o.name) end)
    local icon = time(function(o) R.resolveIconForName(o.name) end)
    local rich = time(function(o) if o.toolTip and o.toolTip.description and ZeD.RichTip then ZeD.RichTip.parse(o.toolTip.description, o.name) end end)
    local t0 = now()
    local tree = R.buildActionsFromVanilla(menu.options, menu._zedTarget, menu)
    local whole = now() - t0
    t0 = now()
    R.applyPins(tree, menu._zedTarget, menu.player)
    say(string.format("PARTS %s | %d rows, %d with a tip | groups %d ms, icons %d ms, tips read %d ms | the whole build %d ms, pins %d ms",
        ft, #all, tips, cat, icon, rich, whole, now() - t0))
end
local function build()
    step(1000, function() windows(false) end)
    step(2000, function() scene("standing, windows shut") end)
    step(15000, function() sceneEnd(); scene("the windows open and shut, six times") end)
    for i = 1, 6 do
        step(100, function() label("open " .. i); windows(true) end)
        step(700, function() label("shut " .. i); windows(false) end)
        step(600, function() end)
    end
    step(100, function() sceneEnd(); windows(true) end)
    step(1500, function() scene("standing, windows open") end)
    step(20000, function() sceneEnd() end)
    tabs()
    step(800, function() scene("item cards and right-click menus") end)
    for _, ft in ipairs(THINGS) do
        local it
        step(120, function() label("give " .. ft); it = give(ft) end)
        step(250, function()
            if not (it and zed) then return end
            label("card " .. ft)
            local w = RT.cw()
            local c = w and w._mainContent
            if not c then return end
            RT.charTab("loot")
            c._selectedItems = { [it] = true }
            local t0 = now()
            pcall(w._updateDrawer, c)
            NOTE = "the card's build " .. (now() - t0) .. " ms"
        end)
        step(450, function()
            if not it then return end
            label("menu " .. ft)
            local t0 = now()
            local ok = pcall(ISInventoryPaneContextMenu.createMenu, 0, true, { it }, 400, 400)
            local dt, rows, all = now() - t0, 0, 0
            pcall(function() local m = getPlayerContextMenu(0); rows = m.numOptions - 1; all = countRows(m, 1) end)
            NOTE = "createMenu " .. dt .. " ms, " .. rows .. " rows, " .. all .. " with the rows inside them" .. (ok and "" or " (threw)")
        end)
        step(450, function()
            label("put away " .. ft)
            pcall(function() getPlayerContextMenu(0):hideAndChildren() end)
            if zed then pcall(function() local w = RT.cw(); w._mainContent._selectedItems = {}; w._updateDrawer(w._mainContent) end) end
        end)
    end
    step(300, function() takeBack(); sceneEnd() end)
    step(800, function() scene("things coming and going") end)
    step(300, function() label("40 things at once"); for i = 1, 40 do give(LOOT[(i - 1) % #LOOT + 1]) end end)
    for i = 1, 20 do step(150, function() label("one more thing"); give(LOOT[(i * 7) % #LOOT + 1]) end) end
    step(800, function() label("all 60 gone at once"); takeBack() end)
    step(1500, function() sceneEnd(); scene("walking, windows open") end)
    step(100, function() label("walking east"); walk(22) end)
    step(14000, function() label("walking back"); walk(0) end)
    step(14000, function() sceneEnd(); say(string.format("walked: now %.1f tiles from the start", math.abs(p:getX() - x0) + math.abs(p:getY() - y0))); windows(false) end)
    step(1000, function() scene("walking, windows shut") end)
    step(100, function() label("walking east"); walk(22) end)
    step(14000, function() label("walking back"); walk(0) end)
    step(14000, function() sceneEnd(); pcall(function() ISTimedActionQueue.clear(p) end); windows(true) end)
    step(1500, function() scene("time fast forward, windows open"); speed(3) end)
    step(15000, function() sceneEnd(); speed(1) end)
end
step(0, function()
    local a = getActivatedMods()
    say(string.format("T0 %d%06d", math.floor(T0 / 1000000), T0 % 1000000))
    say("mods on: " .. a:size() .. ", ZeD-GUI " .. (zed and "on" or "off") .. ", errors while loading: " .. tostring(getLuaDebuggerErrorCount()))
    local ok, used, free, total = pcall(collectgarbage, "count")
    if ok then say(string.format("memory: %d MB in use, %d MB the game may take", math.floor((used or 0) / 1024), math.floor((total or 0) / 1024))) end
    pcall(function() p:setGodMod(true); p:setInvisible(true); p:setGhostMode(true) end)
    getCore():setFramerate(1)
    pcall(function() UIManager.getDebugConsole():setVisible(false) end)
    if ZeD and ZeD.DebugConsole then pcall(function() if ZeD.DebugConsole.isOpen() then ZeD.DebugConsole.close() end end) end
    speed(1)
end)
if ARG == "menus" then
    THINGS = { "Base.WeldingMask", "Base.BlowTorch", "Base.KitchenKnife", "Base.Hammer", "Base.Screwdriver", "Base.Axe" }
    local function menus()
        step(800, function() windows(true) end)
        step(800, function() scene("right-click menus") end)
        for round = 1, 2 do
            for _, ft in ipairs(THINGS) do
                local it
                step(120, function() label("give " .. ft); it = give(ft) end)
                step(450, function()
                    if not it then return end
                    label("menu " .. ft)
                    local t0 = now()
                    local ok = pcall(ISInventoryPaneContextMenu.createMenu, 0, true, { it }, 400, 400)
                    local dt, rows, all = now() - t0, 0, 0
                    pcall(function() local m = getPlayerContextMenu(0); rows = m.numOptions - 1; all = countRows(m, 1) end)
                    NOTE = "createMenu " .. dt .. " ms, " .. rows .. " rows, " .. all .. " with the rows inside them" .. (ok and "" or " (threw)")
                    say("MENU " .. PASS .. " " .. ft .. " | " .. NOTE)
                    if round == 2 and PASS == "PLAIN" and zed then pcall(parts, getPlayerContextMenu(0), ft) end
                end)
                step(600, function() label("put away " .. ft); pcall(function() getPlayerContextMenu(0):hideAndChildren() end) end)
            end
        end
        step(300, function() takeBack(); sceneEnd() end)
    end
    menus()
    step(1000, function()
        PASS, named = "NAMED", true
        wrapZeD(); wrapUI()
        say("NAMED: " .. #W.list .. " timers on")
    end)
    menus()
elseif ARG == "steady" then
    local function steady()
        step(1000, function() windows(false) end)
        step(2000, function() scene("standing, windows shut") end)
        step(10000, function() sceneEnd(); windows(true) end)
        step(2000, function() scene("standing, windows open") end)
        step(15000, function() sceneEnd() end)
    end
    step(100, function()
        local c = getCore()
        local a, b = "?", "?"
        pcall(function() a = tostring(c:getOptionUIRenderFPS()) end)
        pcall(function() b = tostring(c:getOptionUIFBO()) end)
        say("SET the interface drawn " .. a .. " times a second, off screen first: " .. b .. ", screen " .. c:getScreenWidth() .. "x" .. c:getScreenHeight())
    end)
    steady()
    if zed then
        step(1000, function()
            PASS, named = "NAMED", true
            wrapZeD(); wrapUI()
            say("NAMED: " .. #W.list .. " timers on")
        end)
        steady()
    end
elseif ARG == "tapes" then       -- which parts play their tape (DrawTape.lua) and which are drawn for real, a second
    local DT = ZeD and ZeD.DrawTape
    local C, sheet0, get0, play0, stop0 = {}, nil, nil, nil, nil
    local function bump(k, n) C[k] = (C[k] or 0) + (n or 1) end
    local function on()
        C = {}
        sheet0, get0, play0, stop0 = DT.sheet, DT.get, DT.play, DT.stop
        DT.sheet = function(owner, key, ...)
            local kk = type(key) == "string" and key or "list"
            local all = owner._drawTapes
            local was = all and all.of[key] and all.of[key].tapes
            local s = sheet0(owner, key, ...)
            if s == nil then bump("sheet " .. kk .. ": none")
            elseif s.live then bump("sheet " .. kk .. ": live")
            elseif was ~= nil and s.tapes ~= was then bump("sheet " .. kk .. ": started over")
            else bump("sheet " .. kk .. ": kept") end
            if s then s._lokK = kk end
            return s
        end
        DT.get = function(s, id)
            local tp = get0(s, id)
            bump("part " .. tostring(s and s._lokK) .. "/" .. (type(id) == "string" and id or "row") .. (tp and ": played" or ": drawn"))
            return tp
        end
        DT.play = function(panel, tp, y) bump("calls played", tp.n); return play0(panel, tp, y) end
        DT.stop = function(s, id, most)
            local tp = stop0(s, id, most)
            bump("part " .. tostring(s and s._lokK) .. "/" .. (type(id) == "string" and id or "row") .. (tp and ": kept" or ": not kept"))
            if tp then bump("calls written down", tp.n) end
            return tp
        end
    end
    local function off(name, secs)
        DT.sheet, DT.get, DT.play, DT.stop = sheet0, get0, play0, stop0
        local l = {}
        for k, v in pairs(C) do l[#l + 1] = k end
        table.sort(l)
        for _, k in ipairs(l) do say("TAPE " .. name .. " | " .. (math.floor(C[k] * 10 / secs) / 10) .. " a second | " .. k) end
    end
    if DT then
        step(1000, function() windows(false) end)
        step(2000, function() on() end)
        step(8000, function() off("windows shut", 8); windows(true) end)
        step(2000, function()
            -- what keeps a part off its tape: the controller in use, the pointer on the part, the belt put away
            local o = {}
            local function add(k, f) local ok, v = pcall(f); o[#o + 1] = k .. " " .. tostring(ok and v or "?") end
            add("mode", function() return ZeD.Input.Detector.getMode(0) end)
            add("pad focus", function() local j = JoypadState.players[1]; return j and j.focus and (j.focus.Type or j.focus.title or "set") or "none" end)
            add("cw live zone", function() return ZeD.Input.Focus.liveZone(RT.cw()) end)
            add("ww live zone", function() return ZeD.Input.Focus.liveZone(RT.ww()) end)
            add("belt _gp", function() return ZeD.Belt.getHUD(0)._gp ~= nil end)
            add("belt _out", function() return ZeD.Belt.getHUD(0)._out end)
            add("belt _alphaOn", function() return ZeD.Belt.getHUD(0)._alphaOn end)
            add("belt own drawText", function() return rawget(ZeD.Belt.getHUD(0), "drawText") ~= nil end)
            add("cw own drawText", function() return rawget(RT.cw(), "drawText") ~= nil end)
            add("pointer", function() return getMouseX() .. "," .. getMouseY() end)
            add("cw at", function() local w = RT.cw(); return w:getX() .. "," .. w:getY() .. " " .. w:getWidth() .. "x" .. w:getHeight() end)
            add("ww at", function() local w = RT.ww(); return w:getX() .. "," .. w:getY() .. " " .. w:getWidth() .. "x" .. w:getHeight() end)
            add("belt at", function() local w = ZeD.Belt.getHUD(0); return w:getX() .. "," .. w:getY() .. " " .. w:getWidth() .. "x" .. w:getHeight() end)
            add("tapes off", function() return DT.off end)
            say("TAPE state | " .. table.concat(o, " | "))
            on()
        end)
        step(10000, function() off("windows open", 10) end)
    end
elseif ARG == "panels" then      -- each panel of the two windows and the belt: its own drawing's ms a draw (not its children's)
    local W, draws = {}, 0
    local function nameOf(el, parent, depth)
        if parent then
            for k, v in pairs(parent) do
                if v == el and type(k) == "string" and k ~= "parent" and k ~= "_zedOwner" then return k end
            end
        end
        return tostring(el.Type or "?")
    end
    local function wrapEl(el, path, depth, counts)
        if type(el) ~= "table" or W[el] or depth > 6 then return end
        local rec = { path = path, pre = 0, ren = 0, n = 0 }
        W[el] = rec
        local pre, ren = el.prerender, el.render
        -- (its own, when it is other than its class's: put back as it was)
        local cls = getmetatable(el)
        local ownPre = (type(cls) == "table" and pre ~= cls.prerender) and pre or nil
        local ownRen = (type(cls) == "table" and ren ~= cls.render) and ren or nil
        rec.unwrap = function() el.prerender, el.render = ownPre, ownRen end
        if pre then
            el.prerender = function(self, ...)
                local t = now()
                if counts then draws = draws + 1 end
                rec.n = rec.n + 1
                local a = pre(self, ...)
                rec.pre = rec.pre + now() - t
                return a
            end
        end
        if ren then
            el.render = function(self, ...)
                local t = now()
                local a = ren(self, ...)
                rec.ren = rec.ren + now() - t
                return a
            end
        end
        local kids = el.children
        if type(kids) == "table" then
            for _, c in pairs(kids) do wrapEl(c, path .. "/" .. nameOf(c, el), depth + 1, false) end
        end
    end
    step(1000, function() windows(true) end)
    step(3000, function()
        wrapEl(RT.cw(), "char", 0, true)
        wrapEl(RT.ww(), "world", 0, false)
        wrapEl(ZeD.Belt.getHUD(0), "belt", 0, false)
    end)
    step(12000, function()
        local l, sum = {}, 0
        for el, r in pairs(W) do
            r.unwrap()
            if r.n > 0 then l[#l + 1] = r; sum = sum + r.pre + r.ren end
        end
        table.sort(l, function(x, y) return (x.pre + x.ren) > (y.pre + y.ren) end)
        local d = math.max(1, draws)
        say("PANEL draws " .. draws .. " | all of them " .. string.format("%.3f", sum / d) .. " ms a draw | " .. #l .. " panels")
        for i = 1, math.min(40, #l) do
            local r = l[i]
            say("PANEL " .. string.format("%.3f", (r.pre + r.ren) / d) .. " ms a draw | before its children " .. string.format("%.3f", r.pre / d)
                .. ", after " .. string.format("%.3f", r.ren / d) .. " | " .. string.format("%.1f", r.n / d) .. " a draw | " .. r.path)
        end
    end)
elseif ARG == "bench" then       -- one drawing call from Lua, each way of making it: 20,000 a frame, inside a panel's own drawing
    local DT = ZeD and ZeD.DrawTape
    local N, ROUNDS = 20000, 3
    local panel, f0, jobs, at, res = nil, nil, {}, 0, {}
    local function job(name, fn) jobs[#jobs + 1] = { name, fn } end
    local font = UIFont.Small
    job("the loop alone, a table read each turn", function(jo)
        local t = {}
        for i = 1, 64 do t[i] = { k = 1 } end
        local x = 0
        for i = 1, N do local o = t[i % 64 + 1]; x = x + o.k end
    end)
    job("a rect, the numbers in locals (the least it can cost)", function(jo)
        local x, y, w, h, r, g, b, a = 0, 0, 1, 1, 1, 1, 1, 0
        for i = 1, N do jo:DrawTextureScaledColor(nil, x, y, w, h, r, g, b, a) end
    end)
    job("a rect through the panel's own drawRect", function(jo)
        local x, y, w, h, r, g, b, a = 0, 0, 1, 1, 1, 1, 1, 0
        for i = 1, N do panel:drawRect(x, y, w, h, a, r, g, b) end
    end)
    job("a rect off a tape as it is kept now (DrawTape.play)", function(jo)
        local ops = {}
        for i = 1, 64 do ops[i] = { k = 1, x = 0, y = 0, w = 1, h = 1, r = 1, g = 1, b = 1, a = 0 } end
        local tp = { ops = ops, n = 64 }
        for i = 1, math.floor(N / 64) do DT.play(panel, tp, 0) end
    end)
    job("a rect kept as a function of its own", function(jo)
        local ops = {}
        for i = 1, 64 do
            local x, y, w, h, r, g, b, a = 0, 0, 1, 1, 1, 1, 1, 0
            ops[i] = function(j, y0) j:DrawTextureScaledColor(nil, x, y0 + y, w, h, r, g, b, a) end
        end
        for i = 1, math.floor(N / 64) do for k = 1, 64 do ops[k](jo, 0) end end
    end)
    job("a rect kept as a list, unpacked", function(jo)
        local ops = {}
        for i = 1, 64 do ops[i] = { 0, 0, 1, 1, 1, 1, 1, 0 } end
        local f = jo.DrawTextureScaledColor
        for i = 1, math.floor(N / 64) do for k = 1, 64 do f(jo, nil, unpack(ops[k])) end end
    end)
    job("words, the numbers in locals", function(jo)
        local x, y, r, g, b, a = 0, 0, 1, 1, 1, 0
        for i = 1, N do jo:DrawText(font, "Claw Hammer", x, y, r, g, b, a) end
    end)
    job("words off a tape as it is kept now", function(jo)
        local ops = {}
        for i = 1, 64 do ops[i] = { k = 2, t = font, s = "Claw Hammer", x = 0, y = 0, r = 1, g = 1, b = 1, a = 0 } end
        local tp = { ops = ops, n = 64 }
        for i = 1, math.floor(N / 64) do DT.play(panel, tp, 0) end
    end)
    job("a picture, the numbers in locals", function(jo)
        local tex = getTexture("media/ui/ZeD/icons/px/bug_16.png") or getTexture("media/textures/Item_Hammer.png")
        local x, y, w, h, r, g, b, a = 0, 0, 16, 16, 1, 1, 1, 0
        for i = 1, N do jo:DrawTextureScaledAspect(tex, x, y, w, h, r, g, b, a) end
    end)
    job("a Lua function call that does nothing", function(jo)
        local function f(a1, a2, a3, a4, a5, a6, a7, a8, a9) return a1 end
        for i = 1, N do f(jo, 0, 0, 1, 1, 1, 1, 1, 0) end
    end)
    job("nine reads of a table's named fields", function(jo)
        local o = { x = 0, y = 0, w = 1, h = 1, r = 1, g = 1, b = 1, a = 0, t = false }
        local s = 0
        for i = 1, N do s = s + o.x + o.y + o.w + o.h + o.r + o.g + o.b + o.a; local t = o.t end
    end)
    job("nine reads of a table's numbered fields", function(jo)
        local o = { 0, 0, 1, 1, 1, 1, 1, 0, false }
        local s = 0
        for i = 1, N do s = s + o[1] + o[2] + o[3] + o[4] + o[5] + o[6] + o[7] + o[8]; local t = o[9] end
    end)
    step(1000, function() windows(true) end)
    step(3000, function()
        panel = RT.cw()._contentPanel
        f0 = panel._onPrerender
        at = 0
        panel._onPrerender = function(self)
            f0(self)
            at = at + 1
            local j = jobs[(at - 1) % #jobs + 1]
            if at > #jobs * ROUNDS then return end
            local jo = self.javaObject
            local t0 = now()
            local ok, e = pcall(j[2], jo)
            local d = now() - t0
            if not ok then say("BENCH failed | " .. j[1] .. " | " .. tostring(e)) end
            res[j[1]] = math.min(res[j[1]] or 9999, d)
        end
    end)
    step(4000, function()
        panel._onPrerender = f0
        for _, j in ipairs(jobs) do
            say(string.format("BENCH %s | %d ms for %d, %d ns each", j[1], res[j[1]] or -1, N, math.floor((res[j[1]] or 0) * 1000000 / N)))
        end
    end)
elseif ARG == "open60" then      -- (for whole_run.py --jfr: a minute of ordinary frames with the windows open, nothing timed)
    step(1000, function() windows(true) end)
    local w0
    step(3000, function() scene("standing, windows open"); w0 = now() end)
    step(60000, function()
        sceneEnd()
        local w1 = now()     -- the scene by the clock, for jfr_ui.py (in two parts: a big number can print with an exponent)
        say(string.format("WINDOW %d%06d %d%06d", math.floor(w0 / 1000000), w0 % 1000000, math.floor(w1 / 1000000), w1 % 1000000))
    end)
elseif ARG == "tabs_named" then
    step(500, function() windows(true) end)
    step(1500, function()
        PASS, named = "NAMED", true
        wrapZeD(); wrapUI()
        say("NAMED: " .. #W.list .. " timers on")
    end)
    step(1500, function() end)
    tabs()
else
    build()
    step(1500, function()
        PASS, named = "NAMED", true
        wrapZeD(); wrapUI()
        say("NAMED: " .. #W.list .. " timers on")
    end)
    build()
end
step(500, function()
    unwrap(); named = false
    for _, t in ipairs(totals) do say("TOTAL " .. t[1] .. " | " .. t[2] .. " | " .. math.floor(t[3]) .. " s | " .. t[4] .. " | " .. t[5] .. " | " .. t[6] .. " | worst " .. t[7]) end
    say("errors at the end: " .. tostring(getLuaDebuggerErrorCount()))
end)

local at, i, tick = now(), 1, nil
tick = function()
    frame()
    local s = steps[i]
    if not s then
        Events.OnRenderTick.Remove(tick)
        for _, h in ipairs(hooks) do pcall(function() Events[h[1]].Remove(h[2]) end) end
        say("DONE")
        return
    end
    if now() - at < s[1] then return end
    i, at = i + 1, now()
    local ok, e = pcall(s[2])
    if not ok then say("ERR step " .. (i - 1) .. ": " .. tostring(e)) end
end
Events.OnRenderTick.Add(tick)
