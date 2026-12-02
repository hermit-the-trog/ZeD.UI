-- ZeDUI/tools/qa/tiyl_looks.lua  (Dec 1 2026, QA; tag tiylk): MAIN MENU ONLY, ZeD ON with This Is Your Life
-- (tiyl_looks_run.ps1: 4K and a 1280x800 window). Build 1598b28b9: the Looks clothing row shares a narrow box (the
-- fabric box gives way first; This Is Your Life's ID record gives its clothing box a 30% label column).
--   1 the ID record (the mod's Custom appearance on): every clothing row's boxes inside box 2; the pad's ring walks a
--     row's item, tint and fabric boxes (pictures of each);
--   2 ZeD's own Looks window (Custom appearance off), the same row code: its boxes inside the window, the pad's ring
--     on item, tint and fabric; unchanged where there is room.
-- Play is never pressed. Pictures tiylk_<size>_NN_<what>.png. grep "ZEDQA tiylk".
local TAG = "tiylk"
local MM = ZeD and ZeD.MainMenu
local Z = ZeD and ZeD.TIYL
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0 }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local SW = getCore():getScreenWidth()
local SZ = (SW >= 3000) and "4k" or "deck"
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local function waitFor(max, cond, fn) S.steps[#S.steps + 1] = { n = 1, max = max, cond = cond, fn = fn } end
local function win(view)
    local r = MM.root
    if not r then return nil end
    if view == "newgame" then return r.newWin end
    for _, rv in ipairs(MM.views or {}) do if rv.view == view then return r[rv.field] end end
    return nil
end
local function up(view) local w = win(view); return MM.view == view and w ~= nil and w:isVisible() end
local function ms() return MainScreen and MainScreen.instance end
local function prof() return ms() and ms().charCreationProfession end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("tiylk_%s_%02d_%s", SZ, S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name .. " (view " .. tostring(MM.view) .. ")")
end
local function pad(b) pcall(MM.joyDown, ms(), b) end
local function dir(d) pcall(MM.joyDir, ms(), d) end
local function opt(id) return ZeD.Settings.opts and ZeD.Settings.opts.dict and ZeD.Settings.opts.dict[id] end
local function setTheme(i) local o = opt("baseTheme"); if o then pcall(function() o:setValue(i) end); pcall(ZeD.Settings.applyThemeNow) end end
local function unemployed()
    local def = nil
    pcall(function() for _, e in ipairs(prof().listboxProf.items) do if e.item:getType():getName() == "unemployed" then def = e.item end end end)
    return def
end
-- every clothing row drawn this frame (the specs carry their row), with its fabric box's place
local function clothRows(w)
    local out, seen = {}, {}
    for _, s in ipairs((w and w._specs) or {}) do
        local r = s.rowRef
        if r and r.kind == "cloth" and not seen[r] then seen[r] = true; out[#out + 1] = r end
    end
    return out
end
-- the boxes' right edge against a limit (the ID record's box 2, or the Looks window)
local function fitCheck(w, right, what)
    local rows = clothRows(w)
    local worst, name, n = nil, nil, 0
    for _, r in ipairs(rows) do
        local a = r._texAt
        if a then
            n = n + 1
            local over = (a.x + a.w) - right
            if not worst or over > worst then worst, name = over, tostring(r.label) end
        end
    end
    say(what .. ": " .. #rows .. " clothing rows drawn, " .. n .. " with a fabric box")
    check(n > 0 and worst <= 1, what .. ": every fabric box inside", string.format("worst %s %d px past", tostring(name), worst or 0))
end
-- the pad walks down to a clothing row that shows item, tint and fabric
local function onFullCloth(w)
    local r = w and w:focusedRow()
    if not (r and r.kind == "cloth") then return false end
    local _, _, cols = w:clothCol(r)
    return #cols == 3
end

-- ---------------------------------------------------------------------------
step(60, function()
    check(MM ~= nil and TIYL ~= nil and Z ~= nil, "ZeD, This Is Your Life and ZeD's pages are loaded")
    pcall(function() S.themeWas = opt("baseTheme"):getValue() end)
    setTheme(1)
    SandboxVars.ThisIsYourLife = SandboxVars.ThisIsYourLife or {}
    for _, k in ipairs({ "EnableOriginTraits", "EnableCustomProfession", "EnableCustomAppearance" }) do SandboxVars.ThisIsYourLife[k] = true end
    SandboxVars.ThisIsYourLife.QuickStart = false
    if MM.view ~= "main" then pcall(MM.showView, "main") end
end)
step(40, function() pcall(MM.act.newGame) end)
step(90, function()
    local w = win("newgame")
    local sb = nil
    for i, d in ipairs((w and w:items()) or {}) do if d.mode == GameMode.SANDBOX:toString() then sb = i end end
    if w and sb then w.sel = sb; w.focusId = "icon:" .. sb; w:next() end
end)
step(90, function() if up("world") then pcall(function() win("world"):next() end) end end)
step(60, function()
    local w = win("spawn")
    if not w then return end
    for i, it in ipairs(w:items()) do
        if it.region and it.region.name == TIYL.REGION_NAME then pcall(function() w:pick(i) end); w.sel = i end
    end
    w:next()
end)
step(90, function()
    local w = win("tiyl")
    local c = w and w:cardLayout()[1]
    if c then w:pickCard(c.origin) end
end)
step(30, function() local w = win("tiyl"); if w then w:enter() end end)
step(150, function()
    pcall(function()
        local c = ms().sandOptions.controls
        for _, k in ipairs({ "EnableCustomProfession", "EnableCustomAppearance" }) do
            local b = c["ThisIsYourLife." .. k]
            if b and b.selected then b.selected[1] = true end
        end
    end)
    local w = win("sandbox"); if w then w:next() end
end)
step(150, function() local w = win("tiylJobs"); local d = unemployed(); if w and d then w:open(d, nil) end end)
step(30, function() local w = win("tiylJobs"); if w then w:accept() end end)
step(90, function() local w = win("tiylTraits"); if w then pcall(function() w:clear() end) end end)
step(20, function() local w = win("tiylTraits"); if w then w:continue() end end)

-- a clothing row drawn this frame that shows a fabric box (its spec, for the pad's focus)
local function texRow(w)
    for _, s in ipairs((w and w._specs) or {}) do
        local r = s.rowRef
        -- (Dec 2 2026: only a row whose fabric box was drawn (r._texAt): at 1280x800 the first row with a fabric
        -- choice can sit below the box's fold, and the pad's focus set by hand does not scroll to it)
        if r and r.kind == "cloth" and r._texAt then
            local _, _, cols = w:clothCol(r)
            if cols[#cols] == "tex" then return r, s, cols end
        end
    end
    return nil
end
-- the walk for one window: X (New applicant / Random) until a drawn row has a fabric choice, the pad on it, Right to
-- each box, the ring pictured on each; the fabric box against the limit
local function walk(view, label, limitOf)
    waitFor(400, function()
        local w = win(view)
        if texRow(w) then return true end
        S.tries = (S.tries or 0) + 1
        if S.tries % 40 == 0 and w then pcall(function() w:random() end) end
        return false
    end, function(to)
        local w = win(view)
        local r, s, cols = texRow(w)
        check(not to, label .. ": a clothing row with a fabric choice on screen", r and (tostring(r.label) .. " [" .. table.concat(cols, ",") .. "]") or "none after New applicant x" .. tostring(math.floor((S.tries or 0) / 40)))
        S.tries = 0
        if not s then return end
        fitCheck(w, limitOf(w), label)
        MM.forceGamepad = true
        w.focusId = s.id
        S.cols = cols
        S.ci = 1
    end)
    step(20, function()
        local w = win(view)
        local r = w and w:focusedRow()
        local c = r and w:clothCol(r)
        check(c == "item", label .. " pad: the ring on the item first", tostring(r and r.label) .. " " .. tostring(c))
        shot(label:gsub("[^%w]+", "_"):lower() .. "_pad_item")
        dir("right")
    end)
    for k = 2, 3 do
        step(20, function()
            if not S.cols or k > #S.cols then return end
            local w = win(view)
            local r = w and w:focusedRow()
            local c = r and w:clothCol(r)
            check(c == S.cols[k], label .. " pad: Right, the ring on the " .. tostring(S.cols[k]), tostring(c))
            if c == "tex" then
                local a = r._texAt
                local lim = limitOf(w)
                check(a ~= nil and a.x + a.w <= lim + 1, label .. ": the focused row's fabric box inside", a and string.format("fabric %d..%d (%d wide), limit %d", a.x, a.x + a.w, a.w, lim) or "no box")
            end
            shot(label:gsub("[^%w]+", "_"):lower() .. "_pad_" .. tostring(S.cols[k]))
            dir("right")
        end)
    end
    step(10, function() MM.forceGamepad = nil end)
end

-- 1 THE ID RECORD ------------------------------------------------------------
step(150, function()
    check(up("tiylLooks"), "the ID record is up", tostring(MM.view))
    shot("record")
end)
walk("tiylLooks", "ID record", function(w) local b = w._boxes and w._boxes.b; return b and (b.x + b.w) or 0 end)
-- Shoes, at the foot of box 2: scroll it into sight and picture it
step(10, function()
    local w = win("tiylLooks")
    if w and w.scrolls then w.scrolls.b = 100000 end
end)
step(30, function()
    local w = win("tiylLooks")
    local b = w and w._boxes and w._boxes.b
    if b then fitCheck(w, b.x + b.w, "ID record box 2 scrolled to Shoes") end
    shot("record_shoes")
    pcall(function()
        local c = ms().sandOptions.controls["ThisIsYourLife.EnableCustomAppearance"]
        if c and c.selected then c.selected[1] = false end
    end)
    SandboxVars.ThisIsYourLife.EnableCustomAppearance = false
    pcall(MM.showView, "looks")
end)

-- 2 ZeD'S OWN LOOKS ----------------------------------------------------------
step(150, function()
    check(up("looks"), "ZeD's own Looks window is up (Custom appearance off)", tostring(MM.view))
    shot("zed_looks")
    -- (the clothing rows sit at the list's foot: scrolled into sight, drawRows keeps the scroll in range)
    local w = win("looks")
    if w then w.scroll = 100000 end
end)
step(30, function() shot("zed_looks_clothing") end)
walk("looks", "ZeD Looks", function(w) return w:getAbsoluteX() + w:getWidth() end)
step(20, function()
    MM.forceGamepad = nil
    pcall(TIYL.Flow.abandon)
    pcall(Z.closeModScreens)
    setTheme(S.themeWas or 1)
    pcall(MM.showView, "main")
end)
local frames, fin, waited = 0, 0, 0
local function tick()
    if fin > 0 then
        fin = fin + 1
        if fin > 3 then Events.OnFETick.Remove(tick); say("DONE") end
        return
    end
    local st = S.steps[S.i]
    if not st then
        say("end: " .. S.pass .. " pass, " .. S.fail .. " fail")
        say((S.fail == 0) and ("VERDICT PASS " .. S.pass) or ("VERDICT FAIL " .. S.fail))
        fin = 1
        return
    end
    if st.cond then
        waited = waited + 1
        local okc, done = pcall(st.cond)
        if (okc and done) or waited >= st.max then
            local to = not (okc and done)
            waited = 0
            S.i = S.i + 1
            local ok, err = pcall(st.fn, to)
            if not ok then check(false, "step " .. (S.i - 1) .. " ran without an error", err) end
        end
        return
    end
    frames = frames + 1
    if frames >= st.n then
        frames = 0
        S.i = S.i + 1
        local ok, err = pcall(st.fn)
        if not ok then check(false, "step " .. (S.i - 1) .. " ran without an error", err) end
    end
end
Events.OnFETick.Add(tick)
