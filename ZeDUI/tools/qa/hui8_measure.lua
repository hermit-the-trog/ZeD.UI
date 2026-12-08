-- ZeDUI/tools/qa/hui8_measure.lua  (Dec 7 2026, QA; tag hui8): the eighth measuring, Build's moving fix (803e58a72: while
-- counts keep changing, the button row waits CT.SIZE_MS 250 after a count-caused build). Pass: moving list frames
-- under 8 ms (hui7: 7 to 13 ms of CC.layout on each count change). hui7_measure.lua (below) unchanged but for the tag.
-- Run: $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/hui_run.ps1 -Manifest hui8.txt -Tag hui8 -Out hidden_ui8
--
-- ZeDUI/tools/qa/hui7_measure.lua  (Dec 7 2026, QA; tag hui7): the seventh measuring, Build's button-row fix (406b79b3e:
-- the container button row's safety beat 3 s, the game's container signal waits for it, one row a frame). Pass: standing,
-- the heavy list frame about every 3 s or gone; moving, list spikes under 14 ms. hui6_measure.lua (below) with the tag
-- and two more SUB pieces: ZeD.ContainerControls.layout and .draw (sprobe: layout 6 to 10 ms a build, draw 13.5 ms/s).
-- Run: $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/hui_run.ps1 -Manifest hui7.txt -Tag hui7 -Out hidden_ui7
--
-- ZeDUI/tools/qa/hui6_measure.lua  (Dec 7 2026, QA; tag hui6): the sixth measuring, Build's list signal fix (798b87a08: the
-- game's container signal rebuilds a list only when its own container changed; else the 3 s beat). Pass: standing,
-- the heavy list frame about every 3 s; moving, list spikes under 14 ms. hui5_measure.lua (below) unchanged but for the tag.
-- Run: $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/hui_run.ps1 -Manifest hui6.txt -Tag hui6 -Out hidden_ui6
--
-- ZeDUI/tools/qa/hui5_measure.lua  (Dec 7 2026, QA; tag hui5): the fifth measuring, Build's list timer (ff0391464: the
-- timed list rebuild every 3 s, each column on its own phase; an item's fixed facts kept between rebuilds). Pass:
-- standing, the heavy list frame about every 3 s (was every 1 s); moving, list spikes under hui4's worst of 14 ms.
-- hui4_measure.lua (below) unchanged but for the tag.
-- Run: $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/hui_run.ps1 -Manifest hui5.txt -Tag hui5 -Out hidden_ui5
--
-- ZeDUI/tools/qa/hui4_measure.lua  (Dec 7 2026, QA; tag hui4): the fourth measuring, Build's windows trim (5df0dd7bb:
-- the item lists rebuild on a 250 ms beat, one list a frame). hui3_measure.lua (below) unchanged but for the tag.
-- Run: $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/hui_run.ps1 -Manifest hui4.txt -Tag hui4 -Out hidden_ui4
--
-- ZeDUI/tools/qa/hui3_measure.lua  (Dec 7 2026, QA; tag hui3): the third measuring, for Build's f6e200bf5 (the
-- thought cloud's shape a row at a time; the hint strip's prompts kept between runs). hui2_measure.lua (below) with:
--   panels   pass B's CHILD lines split ZeD_Panel by the panel's own name (_zedLabel: tab strip, content, container
--            strip, drawer, item drawer, action strip), so each window's cost shows per panel
--   lists    SUB pieces for the item lists the content panels draw: ZeD.InventoryRenderer.renderItemList,
--            .renderMultiColumnContent, ._drawGridCell, ._drawCatRow, .syncColStates, .rebuildColStates,
--            ZeD.InventoryPicked.line, ZeD.Pins.stats, ZeD.Pins.skillNames (each timing includes what it calls)
-- Run: $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/hui_run.ps1 -Manifest hui3.txt -Tag hui3 -Out hidden_ui3
-- Ends "ZEDQA hui3 DONE". What follows is hui2_measure.lua's own head.
--
-- ZeDUI/tools/qa/hui2_measure.lua  (Dec 7 2026, QA; tag hui2): the second measuring, for Build's fixes 1 to 4.
-- hui_measure.lua (below, as it was) with these changes, Build's asks of Dec 7:
--   scenes   ZeD only: shut, stand, move (fix 1: the action bar's render while things move, again)
--   subs     pieces inside the belt and the hint strip, timed by name (SUB: lines in PIECE): ZeD.Belt.slots,
--            ZeD_BeltHUD:_layoutCached, _drawStrap, _drawBuckle, _drawBox, _drawButton, _drawAmmo, _tooltip,
--            ZeD.WatchMini.draw; ZeD.HintStrip.prompts, .teach, .clearOf, ZeD.PadGlyphs.stripW (all PIECE lines
--            with SUB: are printed, not only the top 18)
--   turns    the fair split: windows shut at the same spot, ZeD and the game's own windows taking turns, six
--            blocks of 15 s (zed, game, zed, game, zed, game), a SCENE line each
--   pass B   ZeD only, standing and moving things with the windows up, each ZeD window's children summed by element
--            Type (CHILD lines, top 15 per window) and the tabs open in each window (WIN lines)
-- Run: $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/hui_run.ps1 -Manifest hui2.txt -Tag hui2 -Out hidden_ui2
-- Ends "ZEDQA hui2 DONE". What follows is hui_measure.lua's own head.
--
-- ZeDUI/tools/qa/hui_measure.lua  (Dec 7 2026, QA; tag hui): what the game's hidden windows cost under ZeD, lag first.
-- Measuring only (Build trims afterwards). Hermit, via Build: "Steady FPS is more important than high FPS... the thing
-- I'm looking to cut down on is lag." Run through hui_run.ps1 after hell_kit.lua (the throwaway save ZeD-Shots-Hell
-- only): it stages the hellscape's steps 1 and 2 round the character (cars, zombies, corpses, full crates, piles) and
-- then measures, with ZeD ("zed") and with ZeD in safe mode and the game's own inventory and loot windows ("game"):
--   scenes   shut (ZeD's windows shut / the game's shut), stand (windows up on Loot), walk (a test-moved glide back
--            and forth past the crates, corpses and piles, turning at each end), move (the game's transfer action
--            moving things out of a crate and back), windows (the real Tab key every 1.5 s, wt_drive.ps1)
--   pass A   every frame's length (OnRenderTick, getTimestampMs), and in it the time of: the game's ISInventoryPage
--            and ISInventoryPane pieces (update, prerender, render, refreshBackpacks, refreshContainer and its sort,
--            updateContainerHighlight, dirtyUI, updateWorldObjectHighlight, updateTooltip) and every window in the UI
--            list (its class's update, prerender, render); a frame over 33 ms prints a SPIKE line with what ran in it,
--            and each scene a SCENE line (worst, over 33, over 50, average) and a BEAT line (are the long frames on the
--            100 ms UI update or a once-a-second beat)
--   callers  the first refreshes of each scene and every 25th after print who called them (the Lua call stack)
--   pass B   every UI element in the tree (each window's children too, shown or hidden): ms per second in update,
--            prerender and render, summed per window in the UI list, biggest first (standing, then walking)
--   wraps    which file each of those pieces comes from now (the game's, ZeD's or another mod's)
-- Ends "ZEDQA hui DONE". grep "ZEDQA hui".
local tag = "hui8"
local function say(s) print("ZEDQA " .. tag .. " " .. tostring(s)) end
if not HELL then
    say("FAIL hell_kit.lua is not loaded (or refused this save)")
    local n0 = 0
    local function late() n0 = n0 + 1; if n0 < 5 then return end; Events.OnRenderTick.Remove(late); say("VERDICT FAIL 1"); say("DONE") end
    Events.OnRenderTick.Add(late)
    return
end
local K = HELL
local p = K.p()
local now = getTimestampMs
local REQ = "zedqa_wt_req.txt"
local seq = 0
local function send(op)
    seq = seq + 1
    pcall(function() local w = getFileWriter(REQ, true, false); w:write(tostring(seq) .. "|" .. op .. "\n"); w:close() end)
end
pcall(function() local w = getFileWriter(REQ, true, false); w:write("0|none\n"); w:close() end)
local fails = 0
local function check(ok, what, detail)
    if not ok then fails = fails + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil) and (" | " .. tostring(detail)) or ""))
end

-- ------------------------------------------------------------------ where a function comes from (no user paths)
local function short(f)
    f = tostring(f or "?"):gsub("\\", "/")
    local a = f:find("/media/lua/", 1, true)
    local mod = f:match("/mods/([^/]+)/") or f:match("/workshop/content/108600/%d+/mods/([^/]+)/")
    if a then f = f:sub(a + 11) end
    if mod then return mod .. ":" .. f end
    return "game:" .. f
end
local function fileOf(fn) local f = nil; pcall(function() f = getFilenameOfClosure(fn) end); return short(f) end

-- ------------------------------------------------------------------ the frame record
local A = {
    on = false,        -- recording a scene
    scene = nil, mode = nil,
    t0 = 0, last = 0,
    cur = {},          -- this frame's pieces: name -> { ms, n }
    outer = 0,         -- this frame's outermost measured ms
    flags = {},        -- this frame's marks: uiUpd, zedList
    ticks = 0,         -- game ticks since the last frame
    frames = {},       -- every frame's ms this scene
    spikes = {},       -- { t, ms, upd }
    updFrames = 0,     -- frames with a UI update pass in them
    tot = {},          -- name -> { ms, n } over the scene
}
local depth = 0
local active = {}
local function add(name, ms)
    local c = A.cur[name]
    if not c then c = { 0, 0 }; A.cur[name] = c end
    c[1] = c[1] + ms; c[2] = c[2] + 1
end
local function timed(name, orig, after)
    return function(self, ...)
        if not A.on or active[name] then return orig(self, ...) end
        active[name] = true
        local outer = depth == 0
        depth = depth + 1
        local t = now()
        local r1, r2, r3, r4 = orig(self, ...)
        local d = now() - t
        depth = depth - 1
        active[name] = nil
        add(name, d)
        if outer then A.outer = A.outer + d end
        if after then after(self, d) end
        return r1, r2, r3, r4
    end
end

-- who called (the Lua stack, our own file left out)
local SELF = nil
pcall(function()
    local co = getCurrentCoroutine()
    local top = getCallframeTop(co)
    for i = top - 1, 0, -1 do
        local cf = getCoroutineCallframeStack(co, i)
        local f = cf and getFilenameOfCallframe(cf)
        if f then SELF = f; return end
    end
end)
local callers = {}   -- piece -> chain -> count
local callN = {}
local function sampleCaller(piece)
    callN[piece] = (callN[piece] or 0) + 1
    local n = callN[piece]
    if n > 3 and (n % 25) ~= 0 then return end
    local parts = {}
    pcall(function()
        local co = getCurrentCoroutine()
        local top = getCallframeTop(co)
        for i = top - 1, math.max(0, top - 14), -1 do
            local cf = getCoroutineCallframeStack(co, i)
            local f = cf and getFilenameOfCallframe(cf)
            if f and f ~= SELF then
                local ln = 0; pcall(function() ln = getLineNumber(cf) end)
                parts[#parts + 1] = short(f) .. ":" .. tostring(ln)
                if #parts >= 5 then break end
            end
        end
    end)
    local chain = (#parts > 0) and table.concat(parts, " < ") or "(no Lua caller: called from the engine)"
    callers[piece] = callers[piece] or {}
    callers[piece][chain] = (callers[piece][chain] or 0) + 1
end

-- ------------------------------------------------------------------ pass A wraps
local undo = {}
local wrapped = {}
local function wrapAt(cls, m, name, after, sample)
    local key = tostring(cls) .. "." .. m
    if wrapped[key] then return end
    local orig = cls[m]
    if type(orig) ~= "function" then return end
    wrapped[key] = true
    local hadRaw = rawget(cls, m)
    undo[#undo + 1] = function() rawset(cls, m, hadRaw) end
    local f = timed(name, orig, after)
    if sample then
        local g = f
        f = function(self, ...) if A.on then sampleCaller(name) end; return g(self, ...) end
    end
    rawset(cls, m, f)
end
-- which file each suspect comes from now (before our wrap)
local SUS = {
    { ISInventoryPage, "ISInventoryPage", { "update", "prerender", "render", "refreshBackpacks", "updateContainerHighlight" } },
    { ISInventoryPane, "ISInventoryPane", { "update", "prerender", "render", "refreshContainer", "updateTooltip", "updateWorldObjectHighlight" } },
}
for _, s in ipairs(SUS) do
    for _, m in ipairs(s[3]) do say("WRAP|" .. s[2] .. "." .. m .. "|" .. fileOf(s[1][m])) end
end
say("WRAP|ISInventoryPage.dirtyUI|" .. fileOf(ISInventoryPage.dirtyUI))
say("WRAP|ISInventoryPage.OnContainerUpdate|" .. fileOf(ISInventoryPage.OnContainerUpdate))
pcall(function()
    local a = getActivatedMods(); local t = {}
    for i = 0, a:size() - 1 do t[#t + 1] = tostring(a:get(i)) end
    say("MODS|" .. table.concat(t, ","))
end)

local function markUpd(self) A.flags.uiUpd = true end
for _, s in ipairs(SUS) do
    for _, m in ipairs(s[3]) do
        local sample = (m == "refreshBackpacks" or m == "refreshContainer" or m == "updateContainerHighlight")
        wrapAt(s[1], m, s[2] .. "." .. m, (m == "update") and markUpd or nil, sample)
    end
end
-- the sort inside refreshContainer
local inRefresh = false
do
    local rc = ISInventoryPane.refreshContainer
    rawset(ISInventoryPane, "refreshContainer", function(self, ...)
        inRefresh = true
        local r1, r2 = rc(self, ...)
        inRefresh = false
        return r1, r2
    end)
    local origSort = table.sort
    table.sort = function(t, f)
        if not (A.on and inRefresh) then return origSort(t, f) end
        local t0 = now()
        origSort(t, f)
        add("ISInventoryPane.refreshContainer.sort", now() - t0)
    end
    undo[#undo + 1] = function() table.sort = origSort end
end
do
    local du = ISInventoryPage.dirtyUI
    ISInventoryPage.dirtyUI = function(...)
        if A.on then sampleCaller("ISInventoryPage.dirtyUI") end
        if not A.on then return du(...) end
        local t0 = now(); local r = du(...); add("ISInventoryPage.dirtyUI", now() - t0); return r
    end
    undo[#undo + 1] = function() ISInventoryPage.dirtyUI = du end
end

-- every window in the UI list: its class's update / prerender / render (ZeD's two windows also mark a list rebuild)
local function classOf(o)
    local mt = getmetatable(o)
    if type(mt) ~= "table" then return nil end
    return mt
end
local function typeOf(o) local c = classOf(o); return tostring((c and rawget(c, "Type")) or (o and o.Type) or "?") end
local function wrapTop()
    local ui = UIManager.getUI()
    for i = 0, ui:size() - 1 do
        local el = ui:get(i)
        local o = nil; pcall(function() o = el:getTable() end)
        local cls = o and classOf(o)
        if cls then
            local ty = typeOf(o)
            for _, m in ipairs({ "update", "prerender", "render" }) do
                local after = nil
                if m == "update" then after = markUpd end
                if (ty == "ZeD_CharacterWindow" or ty == "ZeD_WorldWindow") and m ~= "update" then
                    after = function(self) if self._containerTimer == 0 then A.flags.zedList = (A.flags.zedList or "") .. ty:sub(5, 5) end end
                end
                wrapAt(cls, m, "UI:" .. ty .. ":" .. m, after)
            end
        end
    end
end

-- (hui2) the pieces inside the belt and the hint strip, by name. A table's field is looked up at each call, so a
-- wrap set on the table is the one the callers reach; a name not found says so.
local function wrapField(tbl, key, name)
    if type(tbl) ~= "table" or type(tbl[key]) ~= "function" then say("NOTE no " .. name .. " to time"); return end
    local orig = rawget(tbl, key)
    undo[#undo + 1] = function() rawset(tbl, key, orig) end
    rawset(tbl, key, timed(name, tbl[key]))
end
local function wrapSubs()
    for _, m in ipairs({ "_layoutCached", "_drawStrap", "_drawBuckle", "_drawBox", "_drawButton", "_drawAmmo", "_tooltip" }) do
        if ZeD_BeltHUD and type(ZeD_BeltHUD[m]) == "function" then wrapAt(ZeD_BeltHUD, m, "SUB:ZeD_BeltHUD:" .. m)
        else say("NOTE no ZeD_BeltHUD:" .. m .. " to time") end
    end
    wrapField(ZeD.Belt, "slots", "SUB:ZeD.Belt.slots")
    wrapField(ZeD.WatchMini, "draw", "SUB:ZeD.WatchMini.draw")
    wrapField(ZeD.HintStrip, "prompts", "SUB:ZeD.HintStrip.prompts")
    wrapField(ZeD.HintStrip, "teach", "SUB:ZeD.HintStrip.teach")
    wrapField(ZeD.HintStrip, "clearOf", "SUB:ZeD.HintStrip.clearOf")
    wrapField(ZeD.PadGlyphs, "stripW", "SUB:ZeD.PadGlyphs.stripW")
    -- (hui3) the item lists the content panels draw (the windows fetch ZeD.InventoryRenderer at each call)
    for _, m in ipairs({ "renderItemList", "renderMultiColumnContent", "_drawGridCell", "_drawCatRow", "syncColStates", "rebuildColStates" }) do
        wrapField(ZeD.InventoryRenderer, m, "SUB:ZeD.InventoryRenderer." .. m)
    end
    wrapField(ZeD.InventoryPicked, "line", "SUB:ZeD.InventoryPicked.line")
    wrapField(ZeD.Pins, "stats", "SUB:ZeD.Pins.stats")
    wrapField(ZeD.Pins, "skillNames", "SUB:ZeD.Pins.skillNames")
    wrapField(ZeD.ContainerControls, "layout", "SUB:ZeD.ContainerControls.layout")
    wrapField(ZeD.ContainerControls, "draw", "SUB:ZeD.ContainerControls.draw")
end

-- the frame's end
local function onTickCount() A.ticks = A.ticks + 1 end
Events.OnTick.Add(onTickCount)
local function topOf(t, n)
    local arr = {}
    for k, v in pairs(t) do arr[#arr + 1] = { k, v[1], v[2] } end
    table.sort(arr, function(a, b) return a[2] > b[2] end)
    local out = {}
    for i = 1, math.min(n, #arr) do
        if arr[i][2] > 0 or i <= 3 then out[#out + 1] = arr[i][1] .. "=" .. arr[i][2] .. "ms/" .. arr[i][3] end
    end
    return table.concat(out, ",")
end
local function frameEnd()
    local t = now()
    if A.on and A.last > 0 then
        local d = t - A.last
        A.frames[#A.frames + 1] = d
        if A.flags.uiUpd then A.updFrames = A.updFrames + 1 end
        for k, v in pairs(A.cur) do
            local s = A.tot[k]
            if not s then s = { 0, 0 }; A.tot[k] = s end
            s[1] = s[1] + v[1]; s[2] = s[2] + v[2]
        end
        if d > 33 then
            A.spikes[#A.spikes + 1] = { t - A.t0, d, A.flags.uiUpd and true or false }
            if #A.spikes <= 60 then
                say(string.format("SPIKE|%s|%s|t=%d|ms=%d|ticks=%d|uiUpdate=%s|zedList=%s|measured=%d|other=%d|top=%s",
                    A.mode, A.scene, t - A.t0, d, A.ticks, tostring(A.flags.uiUpd and 1 or 0), A.flags.zedList or "-",
                    A.outer, d - A.outer, topOf(A.cur, 6)))
            end
        end
    end
    A.last = t
    A.cur, A.outer, A.flags, A.ticks = {}, 0, {}, 0
end

-- a scene's numbers
local function circ(times, P)
    if #times < 2 then return 0 end
    local c, s = 0, 0
    for _, t in ipairs(times) do
        local a = (math.fmod(t, P) / P) * 2 * math.pi
        c = c + math.cos(a); s = s + math.sin(a)
    end
    return math.sqrt(c * c + s * s) / #times
end
local function sceneEnd()
    local fr = A.frames
    local n = #fr
    if n < 2 then say("SCENE|" .. A.mode .. "|" .. A.scene .. "|no frames"); return end
    local sum, worst, o33, o50 = 0, 0, 0, 0
    local sorted = {}
    for i, v in ipairs(fr) do
        sum = sum + v; sorted[i] = v
        if v > worst then worst = v end
        if v > 33 then o33 = o33 + 1 end
        if v > 50 then o50 = o50 + 1 end
    end
    table.sort(sorted)
    local function pct(q) return sorted[math.max(1, math.min(n, math.floor(n * q + 0.5)))] end
    local secs = (A.last - A.t0) / 1000
    say(string.format("SCENE|%s|%s|secs=%.0f|frames=%d|avgMs=%.1f|p50=%d|p95=%d|p99=%d|worst=%d|over33=%d|over50=%d",
        A.mode, A.scene, secs, n, sum / n, pct(0.5), pct(0.95), pct(0.99), worst, o33, o50))
    local longest = {}
    for i = math.max(1, n - 4), n do longest[#longest + 1] = sorted[i] end
    say("LONGEST|" .. A.mode .. "|" .. A.scene .. "|" .. table.concat(longest, ","))
    -- the beat: on the 100 ms UI update? once a second? (1 = always at the same point of the beat, 0 = no beat)
    local ts, upd = {}, 0
    for _, s in ipairs(A.spikes) do ts[#ts + 1] = s[1]; if s[3] then upd = upd + 1 end end
    local gaps = {}
    for i = 2, math.min(#ts, 16) do gaps[#gaps + 1] = ts[i] - ts[i - 1] end
    say(string.format("BEAT|%s|%s|spikes=%d|withUIUpdate=%d (frames with one: %.0f%%)|beat100=%.2f|beat500=%.2f|beat1000=%.2f|gaps=%s",
        A.mode, A.scene, #ts, upd, 100 * A.updFrames / n, circ(ts, 100), circ(ts, 500), circ(ts, 1000), table.concat(gaps, ",")))
    -- each piece: calls and ms per second, biggest first
    local arr = {}
    for k, v in pairs(A.tot) do arr[#arr + 1] = { k, v[1], v[2] } end
    table.sort(arr, function(a, b) return a[2] > b[2] end)
    for i = 1, #arr do if i <= 18 or arr[i][1]:sub(1, 4) == "SUB:" then
        local a = arr[i]
        say(string.format("PIECE|%s|%s|%s|ms/s=%.2f|calls/s=%.1f|ms/call=%.2f", A.mode, A.scene, a[1], a[2] / secs, a[3] / secs, a[3] > 0 and a[2] / a[3] or 0))
    end end
    for piece, chains in pairs(callers) do
        for chain, c in pairs(chains) do say("CALLER|" .. A.mode .. "|" .. A.scene .. "|" .. piece .. "|x" .. c .. "|" .. chain) end
    end
    for piece, c in pairs(callN) do say(string.format("CALLS|%s|%s|%s|%d in %.0f s", A.mode, A.scene, piece, c, secs)) end
end
local function sceneStart(mode, name)
    A.mode, A.scene = mode, name
    A.frames, A.spikes, A.tot, A.updFrames = {}, {}, {}, 0
    A.cur, A.outer, A.flags, A.ticks = {}, 0, {}, 0
    callers, callN = {}, {}
    A.t0 = now(); A.last = 0
    A.on = true
end

-- ------------------------------------------------------------------ pass B: the whole tree, per window in the UI list
local B = { on = false, rows = {} }
local bWrapped = {}
local function bAdd(o, m, d)
    local top = o._huiTop or o
    local r = B.rows[top]
    if not r then r = { update = 0, prerender = 0, render = 0 }; B.rows[top] = r end
    r[m] = r[m] + d
    -- (hui2) inside a ZeD window: summed by the element's Type too (each element's own time; the engine draws the
    -- children after the parent's prerender, so a parent's time leaves its children out)
    if B.kidsOf and B.kidsOf[top] then
        local kt = B.kidsOf[top]
        local ty = typeOf(o)
        -- (hui3) a ZeD_Panel by its own name: the panels are plain instances with a draw hook, so the Type alone lumps them
        if ty == "ZeD_Panel" then ty = "ZeD_Panel:" .. tostring(rawget(o, "_zedLabel") or "unnamed") end
        local k = kt[ty]
        if not k then k = { update = 0, prerender = 0, render = 0, els = {}, n = 0 }; kt[ty] = k end
        k[m] = k[m] + d
        if not k.els[o] then k.els[o] = true; k.n = k.n + 1 end
    end
end
-- (hui2) the ZeD windows' children by Type, top 15 each, and which tabs are open
local function kidsReport(mode, scene, secs)
    for _, wk in ipairs({ { "character", K.CW() }, { "world", K.WW() } }) do
        local win = wk[2]
        if win then
            say(string.format("WIN|%s|%s|%s|open=%s|tab=%s|drawerOpen=%s|drawerMode=%s|rolled=%s", mode, scene, wk[1],
                tostring(win:isVisible()), tostring(win._activeTab), tostring(win._drawerOpen), tostring(win._drawerMode), tostring(win._rolled)))
            local arr = {}
            for ty, k in pairs((B.kidsOf and B.kidsOf[win]) or {}) do arr[#arr + 1] = { ty, k, k.update + k.prerender + k.render } end
            table.sort(arr, function(a, b) return a[3] > b[3] end)
            for i = 1, math.min(15, #arr) do
                local a = arr[i]
                say(string.format("CHILD|%s|%s|%s|%s|elements=%d|update=%.2f|prerender=%.2f|render=%.2f|total=%.2f ms/s",
                    mode, scene, wk[1], a[1], a[2].n, a[2].update / secs, a[2].prerender / secs, a[2].render / secs, a[3] / secs))
            end
        end
    end
end
local function bWrap(cls, m)
    local key = tostring(cls) .. "." .. m
    if bWrapped[key] then return end
    local orig = cls[m]
    if type(orig) ~= "function" then return end
    bWrapped[key] = true
    local hadRaw = rawget(cls, m)
    undo[#undo + 1] = function() rawset(cls, m, hadRaw) end
    local busy = false
    rawset(cls, m, function(self, ...)
        if not B.on or busy then return orig(self, ...) end
        busy = true
        local t = now()
        local r1, r2, r3, r4 = orig(self, ...)
        busy = false
        bAdd(self, m, now() - t)
        return r1, r2, r3, r4
    end)
end
local function bWalk(o, top, seen)
    if type(o) ~= "table" or seen[o] then return end
    seen[o] = true
    o._huiTop = top
    local cls = classOf(o)
    if cls then for _, m in ipairs({ "update", "prerender", "render" }) do bWrap(cls, m) end end
    local ch = rawget(o, "children")
    if type(ch) == "table" then for _, c in pairs(ch) do bWalk(c, top, seen) end end
end
local function bSetup()
    local seen = {}
    local ui = UIManager.getUI()
    B.tops = {}
    for i = 0, ui:size() - 1 do
        local o = nil; pcall(function() o = ui:get(i):getTable() end)
        if o then B.tops[#B.tops + 1] = o; bWalk(o, o, seen) end
    end
    -- the game's hidden pages are not always in the UI list's top level under ZeD: walk them too
    for pn0 = 0, 0 do
        local inv, loot = getPlayerInventory(pn0), getPlayerLoot(pn0)
        if inv and not seen[inv] then B.tops[#B.tops + 1] = inv; bWalk(inv, inv, seen) end
        if loot and not seen[loot] then B.tops[#B.tops + 1] = loot; bWalk(loot, loot, seen) end
    end
    local n = 0; for _ in pairs(seen) do n = n + 1 end
    return n
end
local function bReport(mode, scene, secs)
    local arr = {}
    for _, o in ipairs(B.tops) do
        local r = B.rows[o] or { update = 0, prerender = 0, render = 0 }
        local vis = false; pcall(function() vis = o:isVisible() end)
        local inList = false; pcall(function() inList = UIManager.getUI():contains(o.javaObject) end)
        local tot = r.update + r.prerender + r.render
        arr[#arr + 1] = { o, typeOf(o), vis, inList, r, tot }
    end
    table.sort(arr, function(a, b) return a[6] > b[6] end)
    for i, a in ipairs(arr) do
        local vanilla = not a[2]:find("^ZeD")
        if i <= 25 or vanilla then
            say(string.format("TREE|%s|%s|%s|%s|visible=%s|inUIList=%s|update=%.2f|prerender=%.2f|render=%.2f|total=%.2f ms/s",
                mode, scene, a[2], vanilla and "game" or "ZeD", tostring(a[3]), tostring(a[4]), a[5].update / secs, a[5].prerender / secs, a[5].render / secs, a[6] / secs))
        end
    end
end

-- ------------------------------------------------------------------ the glide and the transfers
local GL = nil
local function glideStep(dtMs)
    if not GL then return end
    local v = 3.0 * dtMs / 1000   -- squares a second, about a walk
    local px, py = p:getX(), p:getY()
    local tx, ty = GL.pts[GL.i][1], GL.pts[GL.i][2]
    local dx, dy = tx - px, ty - py
    local d = math.sqrt(dx * dx + dy * dy)
    if d <= v then
        K.moveTo(tx, ty)
        GL.i = GL.i + 1
        if GL.i > #GL.pts then GL.i = 1 end
        local nx, ny = GL.pts[GL.i][1] - tx, GL.pts[GL.i][2] - ty
        pcall(function() p:setDir(IsoDirections.fromAngle(nx, ny)) end)
        return
    end
    K.moveTo(px + dx / d * v, py + dy / d * v)
end
local MV = nil
local function crateInv()
    for _, i in ipairs(K.CRATE_AT or {}) do
        local sq = K.reach(i)
        local o = sq and K.crateOn(sq)
        if o and o:getContainer() and o:getContainer():getItems():size() > 20 then return o:getContainer() end
    end
    -- (hui2) none left: a new crate in reach, filled as step 2 fills them, said so in the report
    for _, i in ipairs(K.CRATE_AT) do
        local sq = K.reach(i)
        local o = sq and (K.crateOn(sq) or K.crate(sq))
        if o and o:getContainer() then
            K.fillInv(o:getContainer(), K.STEPS[2].crate)
            pcall(function() o:setMaxHealth(1000000); o:setHealth(1000000) end)
            say("NOTE the crates were broken: one rebuilt at reach " .. i)
            return o:getContainer()
        end
    end
    return nil
end
local function queueMoves()
    local q = ISTimedActionQueue.queues and ISTimedActionQueue.queues[p]
    if q and q.queue and #q.queue > 0 then return end
    local inv = p:getInventory()
    local src, dst = MV.c, inv
    if MV.back then src, dst = inv, MV.c end
    local list = {}
    if MV.back then for _, it in ipairs(MV.took) do list[#list + 1] = it end; MV.took = {}
    else
        local items = MV.c:getItems()
        for i = 0, math.min(items:size(), 12) - 1 do list[#list + 1] = items:get(i) end
    end
    for _, it in ipairs(list) do
        pcall(function() ISTimedActionQueue.add(ISInventoryTransferAction:new(p, it, src, dst)) end)
        if not MV.back then MV.took[#MV.took + 1] = it end
    end
    MV.batches = MV.batches + 1
    MV.back = not MV.back
end

-- ------------------------------------------------------------------ modes
local function zedMode()
    pcall(function() getPlayerInventory(0):setVisible(false) end)
    pcall(function() getPlayerLoot(0):setVisible(false) end)
    pcall(function() ZeD.Settings.safeModeOption:setValue(K.safeWas or 1); ZeD.Safe.reread() end)
end
local function gameMode()
    K.closePair()
    local o = ZeD.Settings.safeModeOption
    K.safeWas = K.safeWas or o:getValue()
    o:setValue(2)
    ZeD.Safe.reread()
end
local function windowsUp(mode)
    if mode == "zed" then K.openPair(); return K.onTabs("loot", "loot") end
    pcall(function() getPlayerInventory(0):setVisible(true) end)
    pcall(function() getPlayerLoot(0):setVisible(true) end)
    return true
end
local function windowsShut(mode)
    if mode == "zed" then K.closePair(); return true end
    pcall(function() getPlayerInventory(0):setVisible(false) end)
    pcall(function() getPlayerLoot(0):setVisible(false) end)
    return true
end

-- ------------------------------------------------------------------ the phases (OnRenderTick)
local P = {}
local function ph(fn) P[#P + 1] = fn end
local function wait(n) P[#P + 1] = { frames = n } end
local E0 = K.errs()
local st0 = now()
-- the character at the QA home, unhurt and ignored, as the hellscape steps have him (the staging reads K.hx / K.hy)
pcall(function() p:setGodMod(true) end)
pcall(function() p:setInvisible(true) end)
pcall(function() p:setInvincible(true) end)
pcall(function() p:setZombiesDontAttack(true) end)
if ZEDQA_HOME then ZEDQA_HOME(tag) end
K.hx, K.hy = math.floor(p:getX()), math.floor(p:getY())
-- stage steps 1 and 2 (no measuring)
for step = 1, 2 do
    local jobs, ji = nil, 1
    ph(function()
        jobs = jobs or K.jobs(K.STEPS[step])
        local j = jobs[ji]
        if not j then say("staged step " .. step .. " (" .. K.STEPS[step].name .. ") at " .. math.floor((now() - st0) / 100) / 10 .. " s, live zombies " .. K.live()); return true end
        local n = math.min(j.per, j.left)
        local used = j.fn(n)
        j.left = j.left - used
        if j.left <= 0 then ji = ji + 1 end
        return false
    end)
end
-- (hui2) the crates made tough: in the first hui2 run the zombies broke all six before the move scene, leaving
-- nothing to move and their 1200 things in a heap on the floor (a heavier scene than hui's)
ph(function()
    local n = 0
    for _, i in ipairs(K.CRATE_AT) do
        local o = K.crateOn(K.reach(i))
        if o then
            pcall(function() o:setMaxHealth(1000000); o:setHealth(1000000) end)
            n = n + 1
        end
    end
    say("NOTE " .. n .. " crates made tough")
    return true
end)
wait(120)
ph(function() say("shot " .. K.shot("hui_world")); return true end)

local SECS = { shut = 20, stand = 30, walk = 40, move = 40, windows = 30 }
local ONLY = { shut = true, stand = true, move = true }   -- (hui2: ZeD's shut, stand and move only)
local function scenes(mode)
    ph(function() if mode == "zed" then zedMode() else gameMode() end; return true end)
    wait(90)
    ph(function() wrapTop(); wrapSubs(); return true end)   -- (the windows of this mode in the UI list; hui2: the subs)
    local function rec(name, setup, during, teardown)
        if not ONLY[name] then return end
        ph(function() if setup then return setup() ~= false end; return true end)
        wait(60)
        ph(function() sceneStart(mode, name); return true end)
        ph(function()
            if during then during() end
            return now() - A.t0 >= SECS[name] * 1000
        end)
        ph(function() A.on = false; sceneEnd(); if teardown then teardown() end; return true end)
        wait(30)
    end
    rec("shut", function() return windowsShut(mode) end)
    rec("stand", function() return windowsUp(mode) end, nil, function() say("shot " .. K.shot("hui_" .. mode .. "_stand")) end)
    rec("walk", function()
        windowsUp(mode)
        local hx, hy = K.hx + 0.5, K.hy + 0.5
        GL = { i = 1, pts = { { hx - 7, hy - 1 }, { hx + 7, hy - 1 }, { hx + 7, hy + 1 }, { hx - 7, hy + 1 } } }
        return true
    end, nil, function() GL = nil; K.moveTo(K.hx + 0.5, K.hy + 0.5) end)
    rec("move", function()
        windowsUp(mode)
        local c = crateInv()
        if not c then say("NOTE no full crate in reach for the move scene"); return true end
        MV = { c = c, back = false, took = {}, batches = 0 }
        return true
    end, function() if MV then queueMoves() end end, function()
        say("NOTE move: " .. (MV and MV.batches or 0) .. " batches of up to 12 things moved")
        pcall(function() ISTimedActionQueue.clear(p) end)
        if MV then for _, it in ipairs(MV.took) do pcall(function() p:getInventory():DoRemoveItem(it); MV.c:AddItem(it) end) end end
        MV = nil
    end)
    local WK = { at = 0, n = 0 }
    rec("windows", function() windowsShut(mode); WK.at = now(); WK.n = 0; return true end, function()
        if now() - WK.at >= 1500 then WK.at = now(); WK.n = WK.n + 1; send("key TAB 60") end
    end, function() say("NOTE windows: the Tab key pressed " .. WK.n .. " times") end)
end
-- per frame: the frame record, the glide
local lastF = now()
local function perFrame()
    local t = now()
    frameEnd()
    if GL then glideStep(math.min(100, t - lastF)) end
    lastF = t
end

ph(function() K.moveTo(K.hx + 0.5, K.hy + 0.5); return true end)
scenes("zed")
-- (hui2) the fair split: windows shut at the same spot, ZeD and the game's own windows taking turns
ph(function() K.moveTo(K.hx + 0.5, K.hy + 0.5); return true end)
for i = 1, 6 do
    local mode = (i % 2 == 1) and "zed" or "game"
    ph(function() if mode == "zed" then zedMode() else gameMode() end; return true end)
    wait(60)
    ph(function() wrapTop(); windowsShut(mode); return true end)
    wait(60)
    ph(function() sceneStart(mode, "turn" .. i); return true end)
    ph(function() return now() - A.t0 >= 15000 end)
    ph(function() A.on = false; sceneEnd(); return true end)
    wait(30)
end
-- pass B, ZeD only: standing and moving things with the windows up, each window's children by Type
local function passB(mode)
    ph(function() if mode == "zed" then zedMode() else gameMode() end; return true end)
    wait(60)
    ph(function() windowsUp(mode); return true end)
    wait(60)
    for _, sc in ipairs({ "stand", "move" }) do
        local t0 = 0
        ph(function()
            -- the walk again at each scene: elements made since (list rows, a card) are timed too
            local n = bSetup()
            B.kidsOf = {}
            if K.CW() then B.kidsOf[K.CW()] = {} end
            if K.WW() then B.kidsOf[K.WW()] = {} end
            say("NOTE pass B (" .. mode .. ", " .. sc .. "): " .. n .. " UI elements timed, the whole tree")
            if sc == "move" then
                local c = crateInv()
                if c then MV = { c = c, back = false, took = {}, batches = 0 } else say("NOTE no full crate in reach for pass B's move") end
            end
            B.rows = {}; B.on = true; t0 = now()
            return true
        end)
        ph(function() if MV then queueMoves() end; return now() - t0 >= 20000 end)
        ph(function()
            B.on = false
            local secs = (now() - t0) / 1000
            bReport(mode, sc, secs)
            kidsReport(mode, sc, secs)
            if MV then
                say("NOTE pass B move: " .. MV.batches .. " batches")
                pcall(function() ISTimedActionQueue.clear(p) end)
                for _, it in ipairs(MV.took) do pcall(function() p:getInventory():DoRemoveItem(it); MV.c:AddItem(it) end) end
                MV = nil
            end
            return true
        end)
        wait(30)
    end
end
passB("zed")
ph(function()
    zedMode(); K.openPair()
    for i = #undo, 1, -1 do pcall(undo[i]) end
    Events.OnTick.Remove(onTickCount)
    local e = K.errs() - E0
    check(e == 0, "no Lua error while measuring", e .. " new")
    check(ZeD.Safe.on() == false, "ZeD back after safe mode")
    say("RESULT " .. (fails == 0 and "PASS" or ("FAIL " .. fails)))
    pcall(function() local w = getFileWriter(REQ, true, false); w:write(tostring(seq + 1) .. "|end\n"); w:close() end)
    return true
end)

local pi, waitN = 1, nil
local function tick()
    perFrame()
    local f = P[pi]
    if not f then Events.OnRenderTick.Remove(tick); say("DONE"); return end
    if type(f) == "table" then
        waitN = (waitN or f.frames) - 1
        if waitN <= 0 then waitN = nil; pi = pi + 1 end
        return
    end
    local ok, done = pcall(f)
    if not ok then say("FAIL phase " .. pi .. ": " .. tostring(done)); done = true; fails = fails + 1 end
    if done then pi = pi + 1 end
end
say("measuring starts; screen " .. getCore():getScreenWidth() .. "x" .. getCore():getScreenHeight())
Events.OnRenderTick.Add(tick)
