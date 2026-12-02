-- ZeDUI/tools/qa/zedqa_ctxcar.lua  (Dec 1 2026, QA; tag ctxc): IN GAME, on the throwaway save Saves/Sandbox/ZeD-Shots-
-- TiylZed (tiyl_book_run.ps1 -Check zedqa_ctxcar.lua -CheckTag ctxc), with QA at the desktop controls: a car's own
-- right-click menu (the game picks the car from the real pointer, so a script can't open it). A car (Base.CarNormal)
-- is spawned beside the character; its screen middle is written to mod_storage (zedqa_carat.txt) and printed; then
-- for up to three minutes the script waits for ZeD's menu to come up (QA's real right-click on the car body), audits
-- its heading and rows (no blank rows, no code names, the heading names the car or its part), pictures it, opens its
-- first submenu and pictures that. Then the vehicle menu the pad's way (V: ISVehicleMenu.showRadialMenuOutside) is
-- opened and pictured. The car is taken away after. A line every five seconds keeps the run's watchdog quiet.
-- grep "ZEDQA ctxc".
local TAG = "ctxc"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0 }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local SZ = (getCore():getScreenWidth() >= 3000) and "4k" or "deck"
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local function waitFor(max, cond, fn) S.steps[#S.steps + 1] = { n = 1, max = max, cond = cond, fn = fn } end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("ctxc_%s_%02d_%s", SZ, S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
local p = getPlayer()
local pn = 0
local R = ZeD.ContextMenu and ZeD.ContextMenu.Registry
local function menu() local m = nil; pcall(function() local v = getPlayerContextMenu(pn); m = v and v._zedMenu end); return m end
local function blank(s) return s == nil or tostring(s):gsub("%s", "") == "" end
local function codeName(s) s = tostring(s or ""); return s:find("^Iso%u") ~= nil or (s:find(" ", 1, true) == nil and s:find("^%u%l+%u") ~= nil) end
local function writeCarAt(text)
    pcall(function()
        local w = getFileWriter("zedqa_carat.txt", true, false)
        w:write(text)
        w:close()
    end)
end
local beat = 0

step(30, function()
    local w = nil
    pcall(function() w = getWorld():getWorld() end)
    check(w == "ZeD-Shots-TiylZed", "the game is the throwaway copy", tostring(w))
    pcall(function() S.styleWas = ZeD.Settings.contextStyleOption:getValue(); ZeD.Settings.contextStyleOption:setValue(2) end)
    if getGameSpeed() <= 0 then pcall(setGameSpeed, 1) end
    writeCarAt("waiting")
    if not ZEDQA_CAR_WAIT then S.carWhy = "no prelude car helpers"; return end
    ZEDQA_CAR_WAIT("Base.CarNormal", TAG, function(v) S.veh = v; S.carReady = true end, function(why) S.carWhy = why or "no car" end, 6000)
end)
waitFor(3600, function() return S.carReady or S.carWhy ~= nil end, function()
    check(S.veh ~= nil, "a car beside the character", tostring(S.carWhy))
end)
step(60, function()
    local v = S.veh
    if not v then return end
    local sx = isoToScreenX(pn, v:getX(), v:getY(), v:getZ())
    local sy = isoToScreenY(pn, v:getX(), v:getY(), v:getZ())
    S.at = math.floor(sx) .. "," .. math.floor(sy)
    say("CARAT " .. S.at)
    writeCarAt(S.at)
    shot("car_ready")
end)
-- QA right-clicks the car body now
waitFor(1000000, function()
    -- (real time, not frames: three minutes for QA's right-click)
    S.t0 = S.t0 or getTimestampMs()
    if getTimestampMs() - S.t0 > 180000 then return true end
    beat = beat + 1
    if beat % 300 == 0 then say("waiting for the right-click on the car at " .. tostring(S.at)) end
    local m = menu()
    return m ~= nil and m._ctx and m._ctx.open == true
end, function(to)
    local m0 = menu()
    if not check(m0 ~= nil and m0._ctx and m0._ctx.open == true, "a right-click on the car body brings up ZeD's menu") then return end
    S.menuUp = true
end)
step(20, function()
    local m = menu()
    if not m then return end
    local top = m._levels and m._levels[1]
    local nm = nil
    pcall(function() nm = (R.getTargetDisplay(m._ctx.target, m._ctx.actions)) end)
    local names, bad = {}, {}
    for i, r in ipairs((top and top.rows) or {}) do
        if not r.sep then
            local n = r.def and r.def.name
            if blank(n) then bad[#bad + 1] = "row " .. i .. " has no words" end
            if codeName(n) then bad[#bad + 1] = "a code name: " .. tostring(n) end
            names[#names + 1] = tostring(n)
        end
    end
    say("the car's menu: heading '" .. tostring(top and top.head and nm or "") .. "'; " .. #names .. " rows: " .. table.concat(names, ", "))
    check(not (top and top.head) or not blank(nm), "the car's menu: no heading without words", tostring(nm))
    check(not (top and top.head and codeName(nm)), "the car's menu: the heading is words, not a code name", tostring(nm))
    check(#bad == 0, "the car's menu: every row has words, no code names", table.concat(bad, "; "))
    shot("car_menu")
    S.sub = nil
    for i, r in ipairs((top and top.rows) or {}) do
        if not S.sub and r.def and ((r.def.children and #r.def.children > 0) or r.def.subOption) then S.sub = i end
    end
    if S.sub then pcall(function() top.sel = S.sub; m:_openSub(1, false) end) end
end)
step(20, function()
    local m = menu()
    local sub = m and m._levels and m._levels[2]
    if sub then
        local names = {}
        for _, r in ipairs(sub.rows or {}) do if not r.sep then names[#names + 1] = tostring(r.def and r.def.name) end end
        say("its first submenu: " .. table.concat(names, ", "))
        local okRows = true
        for _, n in ipairs(names) do if blank(n) or codeName(n) then okRows = false end end
        check(okRows, "the car menu's first submenu: rows with words")
        shot("car_menu_sub")
    end
    if m then pcall(function() m:close() end) end
end)
-- the pad's way: V (the vehicle menu outside the car)
step(20, function()
    local ok, err = pcall(function() ISVehicleMenu.showRadialMenuOutside(p) end)
    say("V (showRadialMenuOutside): " .. tostring(ok) .. " " .. tostring(err))
end)
step(40, function()
    local m = menu()
    say("after V: ZeD's menu " .. tostring(m and m._ctx and m._ctx.open) .. ", type " .. tostring(m and m.Type))
    shot("car_v_menu")
    pcall(function() ToggleEscapeMenu(Keyboard.KEY_ESCAPE) end)
    if m then pcall(function() m:close() end) end
end)
step(30, function()
    pcall(function() if MainScreen.instance and MainScreen.instance:isVisible() then ToggleEscapeMenu(Keyboard.KEY_ESCAPE) end end)
    if S.veh and ZEDQA_CAR_AWAY then pcall(ZEDQA_CAR_AWAY, S.veh) end
    writeCarAt("done")
    pcall(function() ZeD.Settings.contextStyleOption:setValue(S.styleWas or 2) end)
end)

local frames, fin, waited = 0, 0, 0
local function tick()
    if fin > 0 then
        fin = fin + 1
        if fin > 3 then Events.OnRenderTick.Remove(tick); say("DONE") end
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
Events.OnRenderTick.Add(tick)
