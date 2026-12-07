-- ZeDUI/tools/qa/wt_kit.lua  (Dec 7 2026, QA; tag wtk): the window timings kit. The director, Dec 7: "check timings
-- ... pinning, unpinning, rolling up, rolling down, closing, opening, dragging a window to another part of the
-- screen, dragging the window and expanding it, resizing it ... opening tabs, closing tabs, changing the vertical size
-- while a tab is open, ... while a tab is closed. Clunky could mean that we aren't building it responsive"; "compare
-- these actions to vanilla as well"; and the walk ("You can click walk to").
-- Every move is made with the REAL mouse and keyboard by wt_drive.ps1 (run beside the game by wt_run.ps1): this
-- script writes a request to Zomboid/mod_storage/zed_ui/zedqa_wt_req.txt (where the game puts a mod's files) ("seq|op args", game pixels), the driver does it and
-- answers in zedqa_wt_ack.txt ("seq|ok" or "seq|ERR|why"). A faked click would skip the game's own handling, which is
-- what the test is after. A recorder notes every drawn frame (OnPostUIDraw): the time, the frame's length, the pointer
-- and its buttons, the step's key, the character's place and the watched window's state. Each step prints one line:
--   WT|<world>|<ui>|<step>|react=<ms>|frames=<n>|settle=<ms>|idle=<ms>|avg=<ms>|worst=<ms>|slow=<n>|lag=<px>/<px>|behind=<f>/<f>|<words>
-- react: from the frame the game saw the input (the press, the release, the key, the pointer's arrival, the drag's
-- first move) to the first frame the window changed (0 = the same frame); frames: the same in frames; settle: to the
-- last change; idle: the average frame before the input; avg/worst/slow: the frames from the input to a quarter
-- second after the settle (slow = longer than 33 ms); lag (drags and resizes): how far the window was from where the
-- pointer had put it, px average/worst; behind: how many frames old the pointer place it showed was, average/worst.
-- ui "zed" runs ZeD's Character window; ui "game" runs the game's own windows, in ZeD's safe mode.
-- Defines the global WT; WT.run(world, tag, last) runs the steps (wt_plain.lua, wt_worst.lua).
-- grep "ZEDQA wtk", "ZEDQA wtp", "ZEDQA wtw"; "WT|" lines are the numbers.
local function say0(s) print("ZEDQA wtk " .. tostring(s)) end
local function late(word)
    local n0 = 0
    local function f()
        n0 = n0 + 1
        if n0 < 5 then return end
        Events.OnRenderTick.Remove(f)
        say0("VERDICT " .. word)
        say0("DONE")
    end
    Events.OnRenderTick.Add(f)
end
local okWorld, world = pcall(function() return getWorld():getWorld() end)
if not (okWorld and tostring(world):find("ZeD-Shots-Hell", 1, true)) then
    say0("FAIL the world is " .. tostring(world) .. ", not ZeD-Shots-Hell: this kit only runs on the throwaway save")
    late("FAIL 1")
    return
end

local W = { F = {}, seq = 0 }
WT = W
local CWm = ZeD_CharacterWindow
W.REQ, W.ACK = "zedqa_wt_req.txt", "zedqa_wt_ack.txt"
local function ri(v) return math.floor((v or 0) + 0.5) end
local function at(x, y) return tostring(ri(x)) .. " " .. tostring(ri(y)) end

-- ---------------------------------------------------------------------------- small helpers
function W.say(s) print("ZEDQA " .. (W.tag or "wtk") .. " " .. tostring(s)) end
function W.sw() return getCore():getScreenWidth() end
function W.sh() return getCore():getScreenHeight() end
function W.p() return getPlayer() end
function W.cw() return CWm and CWm.getWindow and CWm.getWindow(0) end
function W.errs()
    local n = 0
    pcall(function() n = getLuaDebuggerErrorCount() end)
    return n or 0
end
function W.write(name, s)
    local w = getFileWriter(name, true, false)
    w:write(s)
    w:close()
end
function W.readLine(name)
    local l = nil
    pcall(function()
        local r = getFileReader(name, false)
        if r then l = r:readLine(); r:close() end
    end)
    return l
end
-- a key binding's code and the name the driver presses ("W", "LSHIFT", "TAB")
function W.bind(name)
    local code, kn = nil, nil
    pcall(function() code = getCore():getKey(name) end)
    pcall(function() kn = Keyboard.getKeyName(code) end)
    if not kn then pcall(function() kn = getKeyName(code) end) end
    return code, kn
end

-- ---------------------------------------------------------------------------- what is watched
function W.snapZed()
    local v = { vis = 0 }
    local cw = W.cw()
    if not cw then return v end
    pcall(function()
        v.vis = CWm.isOpen() and 1 or 0
        v.x, v.y, v.w, v.h = ri(cw:getX()), ri(cw:getY()), ri(cw:getWidth()), ri(cw:getHeight())
        v.shown = ri(cw:shownHeight())
        v.sh = cw.windowShaded and 1 or 0
        v.rl = cw._rolled and 1 or 0
        local s = cw._halves
        v.ir = (s and s.inv.rolled) and 1 or 0
        v.dr = (s and s.drawer.rolled) and 1 or 0
        local H = ZeD.Halves
        v.pin = (H.isPinned(cw, "inv") and 1 or 0) + (H.isPinned(cw, "drawer") and 2 or 0)
        v.tab = tostring(cw._activeTab)
        v.dop = cw._drawerOpen and 1 or 0
        v.ew = ri(cw._drawerEffW or 0)
        local rod = cw._rod
        v.rod = (rod and rod:isVisible()) and ri(rod:getHeight()) or 0
    end)
    return v
end
function W.snapGame()
    local v = { vis = 0, ivis = 0 }
    pcall(function()
        local pg = getPlayerInventory(0)
        v.vis = pg:isVisible() and 1 or 0
        v.x, v.y, v.w, v.h = ri(pg:getX()), ri(pg:getY()), ri(pg:getWidth()), ri(pg:getHeight())
        v.col = pg.isCollapsed and 1 or 0
        v.pin = pg.pin and 1 or 0
    end)
    pcall(function()
        local info = getPlayerInfoPanel(0)
        v.ivis = info:isVisible() and 1 or 0
        local pv = info.panel.activeView
        v.itab = tostring(pv and pv.name)
    end)
    return v
end
-- a right-click menu open: ZeD's list or the game's
function W.menuOpen()
    local n = 0
    pcall(function()
        local ui = UIManager.getUI()
        for i = 0, ui:size() - 1 do
            local e = ui:get(i)
            local t = e and e:getTable()
            if t and e:isVisible() and ((t.Type == "ZeD_ContextList" and t._ctx and t._ctx.open) or t.Type == "ISContextMenu") then n = n + 1 end
        end
    end)
    return n
end

-- ---------------------------------------------------------------------------- the recorder (every drawn frame)
function W.rec()
    local now = getTimestampMs()
    local st = W.cur
    local f = { t = now, dt = W.last and (now - W.last) or 0 }
    W.last = now
    f.mx, f.my = getMouseX(), getMouseY()
    f.l = isMouseButtonDown(0) and 1 or 0
    f.r = isMouseButtonDown(1) and 1 or 0
    f.k = 0
    if st and st.key then f.k = isKeyDown(st.key) and 1 or 0 end
    local p = W.p()
    if p then f.px, f.py = p:getX(), p:getY() end
    if st then
        f.v = (st.ui == "game") and W.snapGame() or W.snapZed()
        if st.menu then f.v.menu = W.menuOpen() end
        if st.cursor then local up = false; pcall(function() up = getCell():getDrag(0) ~= nil end); f.v.cur = up and 1 or 0 end
        if st.player and f.px then f.v.pxr, f.v.pyr = math.floor(f.px * 10), math.floor(f.py * 10) end
        if st.player then pcall(function() f.q = #ISTimedActionQueue.getTimedActionQueue(p).queue end) end
        local prev = W.F[#W.F]
        if prev and prev.v and st.watch then
            for _, k in ipairs(st.watch) do
                if prev.v[k] ~= f.v[k] then W.changeT = now; W.changed = true; break end
            end
        end
    end
    if #W.F < 8000 then W.F[#W.F + 1] = f end
end

-- ---------------------------------------------------------------------------- the analysis
local function firstAfter(from, test)
    for i = math.max(2, from), #W.F do if test(W.F[i], W.F[i - 1], i) then return i end end
    return nil
end
local function differs(a, b, watch)
    if not (a and b and a.v and b.v) then return false end
    for _, k in ipairs(watch) do if a.v[k] ~= b.v[k] then return true end end
    return false
end
local function downAt(from, btn)
    return firstAfter(from, function(f, pf) return f[btn] == 1 and pf[btn] == 0 end)
end
local function upAt(from, btn)
    return firstAfter(from, function(f, pf) return f[btn] == 0 and pf[btn] == 1 end)
end
-- the frame the game saw the input
function W.inputFrame(st, i0)
    local from = st.from or "up"
    if from == "down" then return downAt(i0 + 1, "l")
    elseif from == "down2" then
        local d = downAt(i0 + 1, "l")
        return d and downAt(d + 1, "l")
    elseif from == "up" then
        local d = downAt(i0 + 1, "l")
        return d and upAt(d + 1, "l")
    elseif from == "rdown" then return downAt(i0 + 1, "r")
    elseif from == "key" then return downAt(i0 + 1, "k")
    elseif from == "move" then
        return firstAfter(i0 + 1, function(f) return math.abs(f.mx - st.tx) <= 3 and math.abs(f.my - st.ty) <= 3 end)
    elseif from == "dragmove" then
        local d = downAt(i0 + 1, "l")
        if not d then return nil end
        local f0 = W.F[d]
        return firstAfter(d + 1, function(f) return f.mx ~= f0.mx or f.my ~= f0.my end)
    end
    return nil
end
-- drags and resizes: where the window is against where the pointer put it, from the press to the release
function W.lag(st, d, u)
    if not (d and u and st.lag) then return nil end
    local f0 = W.F[d]
    local sumE, maxE, sumB, maxB, n = 0, 0, 0, 0, 0
    for i = d + 1, u do
        local f = W.F[i]
        for _, L in ipairs(st.lag) do
            local m0, base, a = f0[L.a], f0.v and f0.v[L.f], f.v and f.v[L.f]
            if m0 and base and a then
                local e = math.abs(base + (f[L.a] - m0) - a)
                local behind = 11
                for j = 0, 10 do
                    local g = W.F[i - j]
                    if not g or i - j < d then break end
                    if math.abs(base + (g[L.a] - m0) - a) <= 1.5 then behind = j; break end
                end
                sumE, n = sumE + e, n + 1
                if e > maxE then maxE = e end
                sumB = sumB + behind
                if behind > maxB then maxB = behind end
            end
        end
    end
    if n == 0 then return nil end
    return { e = sumE / n, maxE = maxE, b = sumB / n, maxB = maxB }
end
function W.line(st, t)
    local s = string.format("WT|%s|%s|%s|react=%s|frames=%s|settle=%s|idle=%s|avg=%s|worst=%s|slow=%s|lag=%s|behind=%s|%s",
        W.world, st.ui, st.name, t.react or "-", t.frames or "-", t.settle or "-", t.idle or "-", t.avg or "-",
        t.worst or "-", t.slow or "-", t.lag or "-", t.behind or "-", t.words or "")
    W.say(s)
    W.lines[#W.lines + 1] = s
end
function W.analyze(st)
    local i0 = st.i0 or 1
    local inp = W.inputFrame(st, i0)
    local words = st.words or ""
    if not inp and st.check then
        -- (a step whose pass is that nothing changes reads its check even when no input frame matched)
        local ok, res = pcall(st.check, st)
        res = ok and tostring(res) or ("FAIL the check broke: " .. tostring(res))
        if res:sub(1, 4) == "FAIL" then W.fail = W.fail + 1 end
        W.line(st, { words = words .. " | " .. res })
        return
    end
    if not inp then
        W.line(st, { words = words .. " (the game never saw the input: " .. tostring(st.from) .. ")" })
        W.missed = W.missed + 1
        return
    end
    local base = W.F[inp - 1]
    local react = firstAfter(inp, function(f) return differs(f, base, st.watch) end)
    local settle = nil
    if react then
        for i = #W.F, react + 1, -1 do
            if differs(W.F[i], W.F[i - 1], st.watch) then settle = i; break end
        end
        settle = settle or react
    end
    local t = {}
    local idle, ni = 0, 0
    for i = math.max(2, inp - 30), inp - 1 do idle = idle + W.F[i].dt; ni = ni + 1 end
    t.idle = string.format("%.1f", idle / math.max(1, ni))
    local endT = (settle and W.F[settle].t or W.F[inp].t) + 250
    local sum, n, worst, slow = 0, 0, 0, 0
    for i = inp, #W.F do
        local f = W.F[i]
        if f.t > endT then break end
        sum, n = sum + f.dt, n + 1
        if f.dt > worst then worst = f.dt end
        if f.dt > 33 then slow = slow + 1 end
    end
    t.avg, t.worst, t.slow = string.format("%.1f", sum / math.max(1, n)), tostring(worst), tostring(slow)
    if react then
        t.react = tostring(W.F[react].t - W.F[inp].t)
        t.frames = tostring(react - inp)
        t.settle = tostring(W.F[settle].t - W.F[inp].t)
    else
        words = words .. " (no change seen)"
    end
    if st.lag then
        -- (from the frame before the pointer first moves: a grab a few pixels inside the corner sets the size to the
        -- pointer on the press, a jump that is not lag)
        local d = downAt(i0 + 1, "l")
        local u = d and upAt(d + 1, "l")
        if d and inp > d then d = inp - 1 end
        local L = W.lag(st, d, u)
        if L then
            t.lag = string.format("%.1f/%d", L.e, ri(L.maxE))
            t.behind = string.format("%.2f/%d", L.b, L.maxB)
        end
    end
    if st.speed and react then
        local a, b = W.F[react], W.F[settle]
        local secs = (b.t - a.t) / 1000
        local dist = math.sqrt(((b.px or 0) - (a.px or 0)) ^ 2 + ((b.py or 0) - (a.py or 0)) ^ 2)
        words = words .. string.format(" (%.1f tiles in %.1f s = %.1f tiles a second)", dist, secs, dist / math.max(0.1, secs))
    end
    -- (a step with a pass or fail of its own: Build's checks of the faster roll-down, Dec 7)
    if st.check then
        local ok, res = pcall(st.check, st)
        res = ok and tostring(res) or ("FAIL the check broke: " .. tostring(res))
        if res:sub(1, 4) == "FAIL" then W.fail = W.fail + 1 end
        words = words .. " | " .. res
    end
    t.words = words
    W.line(st, t)
end

-- ---------------------------------------------------------------------------- where things are (game pixels)
local function mid(e) return e:getAbsoluteX() + e:getWidth() / 2, e:getAbsoluteY() + e:getHeight() / 2 end
function W.zedTabs()
    local cw = W.cw()
    local strip = cw and cw._tabStripPanel
    local out = {}
    for _, z in ipairs(strip and strip._hitZones or {}) do
        local id = type(z.id) == "string" and z.id:match("^tab:(.+)$")
        if id and id ~= "loot" then out[#out + 1] = { id = id, z = z } end
    end
    return out, strip
end
function W.tabAt(id)
    local tabs, strip = W.zedTabs()
    for _, t in ipairs(tabs) do
        if t.id == id then return strip:getAbsoluteX() + t.z.x + t.z.w / 2, strip:getAbsoluteY() + t.z.y + t.z.h / 2 end
    end
    return nil
end
function W.pressTab(id)
    local tabs, strip = W.zedTabs()
    for _, t in ipairs(tabs) do
        if t.id == id then strip:onMouseDown(t.z.x + 2, t.z.y + 2); return true end
    end
    return false
end
function W.openDrawer()
    local cw = W.cw()
    local tabs = W.zedTabs()
    if cw and not cw._drawerOpen and tabs[1] then W.pressTab(tabs[1].id) end
end
function W.shutDrawer()
    local cw = W.cw()
    if cw and cw._drawerOpen and cw._activeTab and cw._activeTab ~= "loot" then W.pressTab(cw._activeTab) end
end
-- a drag of dx, dy that keeps the window on the screen (the other way when an edge is near)
function W.room(x, y, w, h, fx, fy)
    local sw, sh = W.sw(), W.sh()
    local dx, dy = ri(sw * fx), ri(sh * fy)
    if x + w + dx > sw - 8 then dx = -dx end
    if x + dx < 8 then dx = 0 end
    if y + h + dy > sh - 8 then dy = -dy end
    if y + dy < 8 then dy = 0 end
    return dx, dy
end
-- where the pointer rests away from every window: open ground in the middle of the screen
function W.park() return ri(W.sw() * 0.5), ri(W.sh() * 0.62) end
function W.underWindow(x, y)
    local hit = false
    pcall(function()
        local ui = UIManager.getUI()
        for i = 0, ui:size() - 1 do
            local e = ui:get(i)
            if e:isVisible() and e:getWidth() < W.sw() * 0.9 and x >= e:getAbsoluteX() and x < e:getAbsoluteX() + e:getWidth()
                and y >= e:getAbsoluteY() and y < e:getAbsoluteY() + e:getHeight() then hit = true end
        end
    end)
    return hit
end
-- a bare square a few tiles from the character, on the screen and clear of every window
function W.walkSquare()
    local p = W.p()
    local px, py = math.floor(p:getX()), math.floor(p:getY())
    for r = 5, 9 do
        for _, d in ipairs({ { r, 0 }, { 0, r }, { r, r }, { -r, 0 }, { 0, -r }, { r, -r }, { -r, r }, { -r, -r } }) do
            local sq = getCell():getGridSquare(px + d[1], py + d[2], 0)
            local ok = false
            pcall(function() ok = sq ~= nil and sq:isFree(false) end)
            if ok then pcall(function() if sq:getDeadBody() then ok = false end end) end
            if ok then pcall(function() if sq:getWorldObjects():size() > 0 then ok = false end end) end
            if ok then
                local sx = isoToScreenX(0, sq:getX() + 0.5, sq:getY() + 0.5, 0)
                local sy = isoToScreenY(0, sq:getX() + 0.5, sq:getY() + 0.5, 0)
                if sx > W.sw() * 0.15 and sx < W.sw() * 0.85 and sy > W.sh() * 0.3 and sy < W.sh() * 0.8 and not W.underWindow(sx, sy) then
                    return sq, sx, sy
                end
            end
        end
    end
    return nil
end
-- the Walk to row of the menu open now (ZeD's list or the game's)
function W.walkRow()
    local want = getText("ContextMenu_Walk_to")
    local x, y = nil, nil
    pcall(function()
        local ui = UIManager.getUI()
        for i = 0, ui:size() - 1 do
            local e = ui:get(i)
            local t = e and e:getTable()
            if t and e:isVisible() and t.Type == "ZeD_ContextList" and t._ctx and t._ctx.open then
                local lv = t._levels and t._levels[1]
                for k, r in ipairs(lv and lv.rows or {}) do
                    if r.def and tostring(r.def.name) == want then
                        for _, z in ipairs(t._hitZones or {}) do
                            if z.id == "row:1:" .. k then x, y = t:getAbsoluteX() + z.x + z.w / 3, t:getAbsoluteY() + z.y + z.h / 2 end
                        end
                    end
                end
            elseif t and e:isVisible() and t.Type == "ISContextMenu" and t.options then
                for k, o in ipairs(t.options) do
                    if tostring(o.name) == want then
                        x = t:getAbsoluteX() + t:getWidth() / 3
                        y = t:getAbsoluteY() + (t.padTopBottom or 0) + (k - 1) * t.itemHgt + t:getYScroll() + t.itemHgt / 2
                    end
                end
            end
        end
    end)
    return x, y
end
-- the open menus' first rows, for a step that missed its row
function W.menuNames()
    local out = {}
    pcall(function()
        local ui = UIManager.getUI()
        for i = 0, ui:size() - 1 do
            local e = ui:get(i)
            local t = e and e:getTable()
            if t and e:isVisible() and t.Type == "ZeD_ContextList" then
                out[#out + 1] = "[zed open=" .. tostring(t._ctx and t._ctx.open) .. "]"
                local lv = t._levels and t._levels[1]
                for _, r in ipairs(lv and lv.rows or {}) do
                    if r.def and #out < 14 then out[#out + 1] = tostring(r.def.name) end
                end
            elseif t and e:isVisible() and t.Type == "ISContextMenu" then
                out[#out + 1] = "[game]"
                for _, o in ipairs(t.options or {}) do if #out < 14 then out[#out + 1] = tostring(o.name) end end
            end
        end
    end)
    return table.concat(out, ", ")
end
function W.closeMenus()
    pcall(function()
        local ui = UIManager.getUI()
        for i = ui:size() - 1, 0, -1 do
            local t = ui:get(i):getTable()
            if t and t.Type == "ZeD_ContextList" and t._ctx and t._ctx.open then t:close() end
        end
    end)
    local m = getPlayerContextMenu(0)
    if m and m.hideAndChildren and m:isVisible() then m:hideAndChildren() end
end
-- the game's info window's tab by its place in the strip
function W.infoTabAt(k)
    local info = getPlayerInfoPanel(0)
    local panel = info and info.panel
    if not panel then return nil end
    local x = 1 + (panel.scrollX or 0)
    local all = panel.getWidthOfAllTabs and panel:getWidthOfAllTabs() or 0
    if panel.centerTabs and all > 0 and panel:getWidth() >= all then x = (panel:getWidth() - all) / 2 end
    for i, v in ipairs(panel.viewList) do
        local tw = panel.equalTabWidth and panel.maxLength or v.tabWidth
        if i == k then return panel:getAbsoluteX() + x + tw / 2, panel:getAbsoluteY() + panel.tabHeight / 2, v.name end
        x = x + tw + 1
    end
    return nil
end

-- ---------------------------------------------------------------------------- getting the windows ready
function W.zedReady(pinned)
    if not CWm.isOpen() then CWm.toggleBothPaired(0) end
    local cw = W.cw()
    if not cw then return end
    pcall(function()
        local s = cw._halves
        s.inv.rolled, s.drawer.rolled, s.inv.hand = false, false, nil
    end)
    if cw.windowShaded then cw:setWindowShaded(false) end
    pcall(function() ZeD.Halves.setPin(cw, nil, pinned and true or false) end)
end
-- both halves rolled up as the pointer would roll them (not by hand), the pointer already off the window
function W.rollBoth()
    W.zedReady(false)
    local cw = W.cw()
    W.w0 = cw:getWidth()
    pcall(function()
        local s = cw._halves
        s.inv.rolled, s.drawer.rolled = true, true
        ZeD.Halves.drive(cw)
    end)
end
function W.px(n) return (ZeD.T and ZeD.T.px) and ZeD.T.px(n) or n end
-- the list's view and the width before the roll-up and now (the Mac saw 723 px become 745 at the first roll-down)
function W.widthNote()
    local cw = W.cw()
    local c = cw and cw._mainContent
    local view = (c and c._hugN) and ("grid, " .. tostring(c._hugN) .. " columns") or "list"
    return "width " .. tostring(W.w0) .. " before the roll-up, " .. tostring(cw and cw:getWidth()) .. " now (" .. view .. ")"
end
function W.safe(on)
    pcall(function()
        if on then
            W.safeWas = ZeD.Settings.safeModeOption:getValue()
            ZeD.Settings.safeModeOption:setValue(2)
        else
            ZeD.Settings.safeModeOption:setValue(W.safeWas or 1)
        end
        ZeD.Safe.reread()
    end)
end
function W.page() return getPlayerInventory(0) end
function W.gameReady(pinned)
    local pg = W.page()
    pcall(function()
        if not pg:isVisible() then pg:setVisible(true) end
        local lt = getPlayerLoot(0)
        if lt and not lt:isVisible() then lt:setVisible(true) end
        if pg.isCollapsed then pg.isCollapsed = false; pg:clearMaxDrawHeight() end
        pg.collapseCounter = 0
        if pinned then pg:setPinned() else pg:collapse() end
    end)
end
-- the window back where it was after a drag or a resize (the next step starts from the same place)
local function keepRect(st, win)
    st.keep = { win:getX(), win:getY(), win:getWidth(), win:getHeight() }
end
local function putRect(st, win)
    local k = st.keep
    if not (k and win) then return end
    win:setX(k[1]); win:setY(k[2]); win:setWidth(k[3]); win:setHeight(k[4])
end

-- ---------------------------------------------------------------------------- the steps
-- name, from (the input the timing starts at), watch (what counts as the window answering), prep (the setup, before
-- the 30 quiet frames), req (the driver's op, worked out just before it is sent; nil skips the step with st.why),
-- after, quiet (ms with no change that ends the step), max (ms after the driver's answer), words.
local DRAG_MS = 900
local function cwTitle(fx)
    local cw = W.cw()
    return cw:getAbsoluteX() + cw:getWidth() * fx, cw:getAbsoluteY() + cw:titleBarHeight() / 2
end
local function zedPin()
    local cw = W.cw()
    local r = ZeD.Halves.pinRect(cw, "right")
    return "click " .. at(cw:getAbsoluteX() + r.x + r.w / 2, cw:getAbsoluteY() + r.y + r.h / 2)
end
local function walkMenuReq(st)
    W.closeMenus()
    local sq, sx, sy = W.walkSquare()
    if not sq then st.why = "no bare square on the screen clear of the windows"; return nil end
    W.walkXY = { sx, sy }
    return "rclick " .. at(sx, sy)
end
-- B42 "Walk to" puts up a pick-a-spot pointer (ISWalkToCursor via getCell():setDrag);
-- a second click on a tile sets the character off. So the walk is two steps.
local function cursorUp()
    local up = false
    pcall(function() up = getCell():getDrag(0) ~= nil end)
    return up
end
local function walkPickReq(st)
    if not W.walkXY then st.why = "no square from the right-click step"; return nil end
    if not cursorUp() then st.why = "the walk-to pointer is not up"; return nil end
    st.where = ri(W.walkXY[1]) .. "," .. ri(W.walkXY[2])
    return "click " .. at(W.walkXY[1], W.walkXY[2])
end
local function walkQueueNote(st)
    local q = 0
    pcall(function() q = #ISTimedActionQueue.getTimedActionQueue(W.p()).queue end)
    local qmax, qt, qend = 0, nil, nil
    for i = st.i0 + 1, #W.F do
        local f = W.F[i]
        if (f.q or 0) > qmax then qmax, qt = f.q, f.t - W.F[st.i0].t end
        if qmax > 0 and (f.q or 0) == 0 and not qend then qend = f.t - W.F[st.i0].t end
    end
    local left = cursorUp()
    if left then pcall(function() getCell():setDrag(nil, 0) end) end
    return "note: clicked " .. tostring(st.where) .. ", actions queued now " .. q .. ", most queued " .. qmax
        .. (qt and (" at " .. qt .. " ms") or "") .. (qend and (", empty again at " .. qend .. " ms") or "")
        .. (left and ", the walk-to pointer was still up (cleared)" or "")
end
local function walkGoReq(st)
    local x, y = W.walkRow()
    st.where = x and (ri(x) .. "," .. ri(y)) or nil
    if not x then
        st.why = "no Walk to row in the open menu (" .. tostring(getText("ContextMenu_Walk_to")) .. "); rows: " .. W.menuNames()
        W.closeMenus()
        return nil
    end
    return "click " .. at(x, y)
end
local MOVE = { "pxr", "pyr" }
local function walkGoStep(menuWords)
    return { name = "walk_go", keepMenu = true, from = "up", watch = { "cur" }, cursor = true, quiet = 400, max = 3000,
        check = function(st)
            return "note: clicked " .. tostring(st.where) .. ", menus open now " .. W.menuOpen() .. ", walk-to pointer up " .. tostring(cursorUp())
        end,
        prep = function() pcall(function() getCore():TakeFullScreenshot("wt_" .. W.world .. "_" .. W.ui .. "_walkmenu.png") end) end,
        req = walkGoReq, words = "a click on Walk to in " .. menuWords .. " puts up the walk-to pointer" }
end
local function walkPickStep()
    return { name = "walk_pick", keepMenu = true, from = "down", watch = MOVE, player = true, speed = true, quiet = 1500, max = 15000,
        check = walkQueueNote, prep = function() end,
        req = walkPickReq, words = "a click on the tile with the walk-to pointer and the character sets off" }
end
local function runReq(st)
    local _, rn = W.bind("Run")
    local fc, fn = W.bind("Forward")
    st.key = fc
    if not (rn and fn) then st.why = "the Run or Forward key has no name"; return nil end
    return "keys " .. rn .. "+" .. fn .. " 2500"
end
local function keyReq(bind)
    return function(st)
        local c, n = W.bind(bind)
        st.key = c
        if not n then st.why = "the key for " .. bind .. " has no name"; return nil end
        return "key " .. n .. " 90"
    end
end
local ROLL = { "sh", "ir", "dr", "rl", "shown" }
local TABW = { "tab", "dop", "ew", "w", "x" }
local function cwRect(fx, fy)
    local cw = W.cw()
    return cw:getAbsoluteX() + cw:getWidth() * fx, cw:getAbsoluteY() + cw:getHeight() * fy
end
local function zedHeightReq(st)
    local cw = W.cw()
    keepRect(st, cw)
    local x, y = cw:getAbsoluteX() + cw:getWidth() / 2, cw:getAbsoluteY() + cw:getHeight() - 2
    local _, dy = W.room(cw:getX(), cw:getY(), cw:getWidth(), cw:getHeight(), 0, 0.12)
    if dy == 0 then st.why = "no room to drag the bottom edge"; return nil end
    return "drag " .. at(x, y) .. " " .. at(x, y + dy) .. " " .. DRAG_MS
end
function W.zedSteps()
    return {
        { name = "unpin", from = "up", watch = { "pin" }, prep = function() W.zedReady(true) end, req = zedPin,
          words = "a click on the pin unpins the window (ZeD acts on the release in its update, 10 a second)" },
        { name = "pin", from = "up", watch = { "pin" }, prep = function() W.zedReady(false) end, req = zedPin,
          words = "a click on the pin pins the window again" },
        { name = "roll_up_hand", from = "down2", watch = ROLL, prep = function() W.zedReady(true) end,
          req = function() return "dclick " .. at(cwTitle(0.42)) end, words = "a double-click on the title bar rolls the window up" },
        { name = "roll_down_hand", from = "down2", watch = ROLL, prep = function() end,
          req = function() return "dclick " .. at(cwTitle(0.42)) end, words = "a double-click on the bar rolls it down" },
        { name = "auto_roll_up", from = "move", watch = ROLL, quiet = 900, max = 7000, prep = function() W.zedReady(false); W.w0 = W.cw():getWidth() end,
          req = function(st) st.tx, st.ty = W.park(); return "wander " .. at(st.tx, st.ty) .. " 4500" end,
          words = "the pointer leaves the unpinned window and rests on the world (ZeD's set time: 2 s)" },
        { name = "auto_roll_down", from = "move", watch = ROLL, quiet = 900, max = 5000, prep = function() end,
          req = function(st)
              local x, y = cwTitle(0.25)
              st.tx, st.ty = ri(x), ri(y)
              return "move " .. at(st.tx, st.ty)
          end, check = function() return "note: " .. W.widthNote() end, words = "the pointer rests on the rolled window's bar (ZeD's set time: 0.12 s since 06b1fbbe6, 0.3 s before)" },
        -- (the Mac pass, Dec 7: a press on a rolled bar held the rest timer; Hermit chose the fix that brings it back
        -- at once on a press, A3. This step is its check: from the press.)
        { name = "click_rolled_bar", from = "down", watch = ROLL, quiet = 900, max = 5000,
          pre = function() return "move " .. at(W.park()) end,
          prep = function() W.rollBoth() end, check = function() return "note: " .. W.widthNote() end,

          req = function()
              local x, y = cwTitle(0.25)
              return "tap " .. at(x, y)
          end, words = "a click on the rolled window's bar, pressed as the pointer arrives (the game's own page: back at once)" },
        { name = "click_rolled_bar_2", from = "down", watch = ROLL, quiet = 900, max = 5000,
          pre = function() return "move " .. at(W.park()) end,
          prep = function() W.rollBoth() end, check = function() return "note: " .. W.widthNote() end,

          req = function()
              local x, y = cwTitle(0.25)
              return "tap " .. at(x, y)
          end, words = "a click on the rolled window's bar, pressed as the pointer arrives (the game's own page: back at once)" },
        { name = "click_rolled_bar_3", from = "down", watch = ROLL, quiet = 900, max = 5000,
          pre = function() return "move " .. at(W.park()) end,
          prep = function() W.rollBoth() end, check = function() return "note: " .. W.widthNote() end,

          req = function()
              local x, y = cwTitle(0.25)
              return "tap " .. at(x, y)
          end, words = "a click on the rolled window's bar, pressed as the pointer arrives (the game's own page: back at once)" },
        { name = "click_rolled_bar_4", from = "down", watch = ROLL, quiet = 900, max = 5000,
          pre = function() return "move " .. at(W.park()) end,
          prep = function() W.rollBoth() end, check = function() return "note: " .. W.widthNote() end,

          req = function()
              local x, y = cwTitle(0.25)
              return "tap " .. at(x, y)
          end, words = "a click on the rolled window's bar, pressed as the pointer arrives (the game's own page: back at once)" },
        { name = "click_rolled_bar_5", from = "down", watch = ROLL, quiet = 900, max = 5000,
          pre = function() return "move " .. at(W.park()) end,
          prep = function() W.rollBoth() end, check = function() return "note: " .. W.widthNote() end,

          req = function()
              local x, y = cwTitle(0.25)
              return "tap " .. at(x, y)
          end, words = "a click on the rolled window's bar, pressed as the pointer arrives (the game's own page: back at once)" },
        -- Build's other checks of the faster roll-down (06b1fbbe6): a sweep across a rolled bar does not unroll it,
        -- a drag by the bar does not unroll it, a pin on the bar does only its own job
        { name = "sweep_rolled_bar", from = "move", watch = ROLL, quiet = 900, max = 1500, pre = function() return "move " .. at(W.park()) end,
          prep = function() W.rollBoth() end,
          req = function(st)
              local x, y = cwTitle(0.25)
              local cw = W.cw()
              local x2, y2 = x, y - W.px(90)
              -- (a window at the top of the screen has no room above its bar: the pointer leaves past its right end)
              if y2 < 5 then x2, y2 = cw:getAbsoluteX() + cw:getWidth() + W.px(60), 5 end
              st.tx, st.ty = ri(x2), ri(y2)
              return "path " .. at(x, y + W.px(90)) .. " " .. at(x2, y2) .. " 200"
          end, check = function(st)
              if W.cw().windowShaded then return "PASS still rolled after the pointer crossed its bar in 0.2 s" end
              -- (every frame from the start of the sweep, for Build: the pointer against the bar and the halves)
              local cw = W.cw()
              local out = {}
              for i = st.i0 + 1, #W.F do
                  local f = W.F[i]
                  if f.v and #out < 40 then out[#out + 1] = (f.t - W.F[st.i0].t) .. ":" .. ri(f.mx) .. "," .. ri(f.my) .. " sh" .. tostring(f.v.sh) .. " i" .. tostring(f.v.ir) .. " d" .. tostring(f.v.dr) end
              end
              W.say("TRACE sweep, window at " .. ri(cw:getAbsoluteX()) .. "," .. ri(cw:getAbsoluteY()) .. " w " .. ri(cw:getWidth()) .. " bar h " .. ri(cw:titleBarHeight()) .. ": " .. table.concat(out, " | "))
              return "FAIL the sweep across the bar unrolled it"
          end, words = "the pointer sweeps across the rolled bar on its way to the world" },
        { name = "drag_rolled_bar", from = "dragmove", watch = { "x", "y", "sh", "shown" }, quiet = 700, max = 3000,
          pre = function() return "move " .. at(W.park()) end,
          prep = function(st) W.rollBoth(); keepRect(st, W.cw()) end,
          req = function()
              local cw = W.cw()
              local x, y = cwTitle(0.42)
              local dx, dy = W.room(cw:getX(), cw:getY(), cw:getWidth(), cw:shownHeight(), 0.12, 0.08)
              return "grab " .. at(x, y) .. " " .. at(x + dx, y + dy) .. " 600"
          end, check = function(st)
              -- (rolled from the press to the release; after the release the pointer rests on the bar, and the
              -- rest rule brings the half back, as a hover does)
              local d = downAt(st.i0 + 1, "l")
              local u = d and upAt(d + 1, "l")
              if not (d and u) then return "FAIL no press and release seen" end
              local f0, fu = W.F[d], W.F[u]
              local moved = math.abs(fu.v.x - f0.v.x) + math.abs(fu.v.y - f0.v.y)
              if moved < 5 then return "FAIL the rolled window did not move" end
              for i = d, u do
                  if W.F[i].v.sh ~= 1 then return "FAIL unrolled during the drag, " .. (W.F[i].t - f0.t) .. " ms after the press" end
              end
              local back = nil
              for i = u + 1, #W.F do if W.F[i].v.sh ~= 1 then back = W.F[i].t - fu.t; break end end
              return "PASS moved " .. ri(moved) .. " px, rolled until the release" .. (back and (", back " .. back .. " ms after it (the pointer resting on the bar)") or ", still rolled")
          end, after = function(st) local cw = W.cw(); cw:setX(st.keep[1]); cw:setY(st.keep[2]) end,
          words = "the rolled window dragged by its bar" },
        { name = "pin_rolled_bar", from = "up", watch = { "pin", "sh", "shown" }, quiet = 700, max = 3000,
          pre = function() return "move " .. at(W.park()) end,
          prep = function(st) W.rollBoth(); st.pin0 = W.snapZed().pin end,
          req = function(st)
              local cw = W.cw()
              local r = ZeD.Halves.pinRect(cw, "right")
              if not r then st.why = "no pin on the rolled bar"; return nil end
              return "tap " .. at(cw:getAbsoluteX() + r.x + r.w / 2, cw:getAbsoluteY() + r.y + r.h / 2)
          end, check = function(st)
              local v = W.snapZed()
              if v.pin == st.pin0 then return "FAIL the pin did not change (" .. tostring(v.pin) .. ")" end
              return "PASS the pin changed (" .. tostring(st.pin0) .. " to " .. tostring(v.pin) .. "), rolled " .. tostring(v.sh == 1)
          end, words = "a click on the pin of a rolled bar (pinning a half brings it back, as it always has)" },
        { name = "close", from = "up", watch = { "vis" }, prep = function() W.zedReady(true) end,
          req = function(st)
              local cw = W.cw()
              local r = cw:closeRect()
              if not r then st.why = "no close box"; return nil end
              return "click " .. at(cw:getAbsoluteX() + r.x + r.w / 2, cw:getAbsoluteY() + r.y + r.h / 2)
          end, words = "a click on the close box closes the window" },
        { name = "open", from = "key", watch = { "vis" }, prep = function() end, req = keyReq("Toggle Inventory"),
          words = "the inventory key opens it" },
        { name = "drag", from = "dragmove", watch = { "x", "y" }, lag = { { a = "mx", f = "x" }, { a = "my", f = "y" } },
          prep = function(st) W.zedReady(true); keepRect(st, W.cw()) end,
          req = function()
              local cw = W.cw()
              local x, y = cwTitle(0.42)
              local dx, dy = W.room(cw:getX(), cw:getY(), cw:getWidth(), cw:getHeight(), 0.2, 0.12)
              return "drag " .. at(x, y) .. " " .. at(x + dx, y + dy) .. " " .. DRAG_MS
          end, after = function(st) putRect(st, W.cw()) end, words = "the title bar dragged across the screen" },
        { name = "grow", from = "dragmove", watch = { "w", "h" }, lag = { { a = "mx", f = "w" }, { a = "my", f = "h" } },
          prep = function(st) W.zedReady(true); W.shutDrawer(); keepRect(st, W.cw()) end,
          req = function()
              local cw = W.cw()
              local x, y = cwRect(1, 1)
              x, y = x - 3, y - 3
              local dx, dy = W.room(cw:getX(), cw:getY(), cw:getWidth(), cw:getHeight(), 0.08, 0.08)
              return "drag " .. at(x, y) .. " " .. at(x + dx, y + dy) .. " " .. DRAG_MS
          end, after = function(st) putRect(st, W.cw()) end, words = "the grow box dragged (the window wider and taller)" },
        { name = "height_tab_shut", from = "dragmove", watch = { "h" }, lag = { { a = "my", f = "h" } },
          prep = function() W.zedReady(true); W.shutDrawer() end, req = zedHeightReq,
          after = function(st) putRect(st, W.cw()) end, words = "the bottom edge dragged, no tab open" },
        { name = "height_tab_open", from = "dragmove", watch = { "h" }, lag = { { a = "my", f = "h" } },
          prep = function() W.zedReady(true); W.openDrawer() end,
          req = function(st)
              if not W.cw()._drawerOpen then st.why = "no tab opened"; return nil end
              return zedHeightReq(st)
          end, after = function(st) putRect(st, W.cw()); W.shutDrawer() end, words = "the bottom edge dragged with a tab open" },
        { name = "tab_open", from = "down", watch = TABW, quiet = 700, max = 4000,
          prep = function() W.zedReady(true); W.shutDrawer() end,
          req = function(st)
              local tabs = W.zedTabs()
              if not tabs[1] then st.why = "no tabs"; return nil end
              return "click " .. at(W.tabAt(tabs[1].id))
          end, words = "a click on a tab opens its drawer (settle = the drawer's slide)" },
        { name = "tab_switch", from = "down", watch = TABW, quiet = 700, max = 4000, prep = function() end,
          req = function(st)
              local tabs = W.zedTabs()
              if not tabs[2] then st.why = "one tab only"; return nil end
              return "click " .. at(W.tabAt(tabs[2].id))
          end, words = "a click on another tab switches the drawer" },
        { name = "tab_close", from = "down", watch = TABW, quiet = 700, max = 4000, prep = function() end,
          req = function(st)
              local x, y = W.tabAt(tostring(W.cw()._activeTab))
              if not x then st.why = "no open tab"; return nil end
              return "click " .. at(x, y)
          end, words = "a click on the open tab closes the drawer" },
        { name = "tab_key_open", from = "key", watch = { "tab", "dop", "ew", "w", "x", "vis" }, quiet = 700, max = 4000,
          prep = function() W.zedReady(true); W.shutDrawer() end, req = keyReq("Toggle Skill Panel"),
          words = "the skills key opens the Skills tab" },
        { name = "tab_key_close", from = "key", watch = { "tab", "dop", "ew", "w", "x", "vis" }, quiet = 700, max = 4000,
          prep = function() end, req = keyReq("Toggle Skill Panel"), words = "the skills key again closes it" },
        { name = "walk_menu", from = "rdown", watch = { "menu" }, menu = true, prep = function() W.zedReady(true); W.shutDrawer() end,
          req = walkMenuReq, words = "a right-click on a bare square opens the menu (from the press)" },
        walkGoStep("the ZeD menu"),
        walkPickStep(),
        { name = "run", from = "key", watch = MOVE, player = true, speed = true, quiet = 700, max = 6000,
          prep = function() end, req = runReq, words = "the run key and forward held 2.5 s" },
    }
end
local function pgBtn(field)
    return function(st)
        local pg = W.page()
        local b = pg and pg[field]
        if not (b and b.getAbsoluteX) then st.why = "the page has no " .. field; return nil end
        return "click " .. at(mid(b))
    end
end
local function pgTitle(fx)
    local pg = W.page()
    return pg:getAbsoluteX() + pg:getWidth() * fx, pg:getAbsoluteY() + pg:titleBarHeight() / 2
end
function W.gameSteps()
    return {
        { name = "unpin", from = "up", watch = { "pin" }, prep = function() W.gameReady(true) end, req = pgBtn("collapseButton"),
          words = "a click on the page's pin unpins it" },
        { name = "pin", from = "up", watch = { "pin" }, prep = function() W.gameReady(false) end, req = pgBtn("pinButton"),
          words = "a click on the pin pins it again" },
        { name = "auto_roll_up", from = "move", watch = { "col" }, quiet = 900, max = 6000, prep = function() W.gameReady(false) end,
          req = function(st) st.tx, st.ty = W.park(); return "wander " .. at(st.tx, st.ty) .. " 20000" end,
          check = function() local pg = W.page(); return "note: the page's count " .. tostring(pg.collapseCounter) .. ", pin " .. tostring(pg.pin) .. ", rolled " .. tostring(pg.isCollapsed) .. ", shown " .. tostring(pg:isVisible()) end,
          words = "the pointer leaves the unpinned page and moves about the world (the game: a count of 120, about 1.6 s)" },
        { name = "auto_roll_down", from = "move", watch = { "col" }, quiet = 900, max = 5000, prep = function() end,
          req = function(st)
              local x, y = pgTitle(0.42)
              st.tx, st.ty = ri(x), ri(y)
              return "move " .. at(st.tx, st.ty)
          end, words = "the pointer on the rolled page's bar (the game: at once)" },
        { name = "close", from = "up", watch = { "vis" }, prep = function() W.gameReady(true) end, req = pgBtn("closeButton"),
          words = "a click on the close box closes the page" },
        { name = "open", from = "key", watch = { "vis" }, prep = function() end, req = keyReq("Toggle Inventory"),
          words = "the inventory key opens it" },
        { name = "drag", from = "dragmove", watch = { "x", "y" }, lag = { { a = "mx", f = "x" }, { a = "my", f = "y" } },
          prep = function(st) W.gameReady(true); keepRect(st, W.page()) end,
          req = function()
              local pg = W.page()
              local x, y = pgTitle(0.42)
              local dx, dy = W.room(pg:getX(), pg:getY(), pg:getWidth(), pg:getHeight(), 0.2, 0.12)
              return "drag " .. at(x, y) .. " " .. at(x + dx, y + dy) .. " " .. DRAG_MS
          end, after = function(st) putRect(st, W.page()) end, words = "the title bar dragged across the screen" },
        { name = "grow", from = "dragmove", watch = { "w", "h" }, lag = { { a = "mx", f = "w" }, { a = "my", f = "h" } },
          prep = function(st) W.gameReady(true); keepRect(st, W.page()) end,
          req = function(st)
              local pg = W.page()
              local b = pg.resizeWidget
              if not (b and b.getAbsoluteX) then st.why = "no grow box"; return nil end
              local x, y = mid(b)
              local dx, dy = W.room(pg:getX(), pg:getY(), pg:getWidth(), pg:getHeight(), 0.08, 0.08)
              return "drag " .. at(x, y) .. " " .. at(x + dx, y + dy) .. " " .. DRAG_MS
          end, after = function(st) putRect(st, W.page()) end, words = "the grow box dragged out" },
        { name = "height", from = "dragmove", watch = { "h" }, lag = { { a = "my", f = "h" } },
          prep = function(st) W.gameReady(true); keepRect(st, W.page()) end,
          req = function(st)
              local pg = W.page()
              local b = pg.resizeWidget2
              if not (b and b.getAbsoluteX) then st.why = "no bottom edge"; return nil end
              local x, y = mid(b)
              local _, dy = W.room(pg:getX(), pg:getY(), pg:getWidth(), pg:getHeight(), 0, 0.12)
              if dy == 0 then st.why = "no room to drag the bottom edge"; return nil end
              return "drag " .. at(x, y) .. " " .. at(x, y + dy) .. " " .. DRAG_MS
          end, after = function(st) putRect(st, W.page()) end, words = "the bottom edge dragged" },
        { name = "info_key_open", from = "key", watch = { "ivis", "itab" }, quiet = 700, max = 4000,
          prep = function() pcall(function() local i = getPlayerInfoPanel(0); if i:isVisible() then i:setVisible(false) end end) end,
          req = keyReq("Toggle Skill Panel"), words = "the skills key opens the character info window on Skills" },
        { name = "info_tab", from = "down", watch = { "itab" }, quiet = 700, max = 4000, prep = function() end,
          req = function(st)
              local x, y = W.infoTabAt(1)
              if not x then st.why = "no tabs in the info window"; return nil end
              return "click " .. at(x, y)
          end, words = "a click on its first tab switches to it" },
        { name = "info_close", from = "up", watch = { "ivis" }, prep = function() end,
          req = function(st)
              local i = getPlayerInfoPanel(0)
              local b = i and i.closeButton
              if not (b and b.getAbsoluteX) then st.why = "no close box"; return nil end
              return "click " .. at(mid(b))
          end, words = "a click on its close box closes it" },
        { name = "walk_menu", from = "rdown", watch = { "menu" }, menu = true, prep = function() W.gameReady(true) end,
          req = walkMenuReq, words = "a right-click on a bare square opens the game's menu (from the press)" },
        walkGoStep("the game's menu"),
        walkPickStep(),
        { name = "run", from = "key", watch = MOVE, player = true, speed = true, quiet = 700, max = 6000,
          prep = function() end, req = runReq, words = "the run key and forward held 2.5 s" },
    }
end

-- ---------------------------------------------------------------------------- the runner (one step at a time, each frame)
function W.send(op)
    W.seq = W.seq + 1
    W.write(W.REQ, tostring(W.seq) .. "|" .. op .. "\n")
    W.askT = getTimestampMs()
end
-- "ok", "ERR|why" or nil while the driver has not answered this request
function W.ack()
    local l = W.readLine(W.ACK)
    if not l then return nil end
    local seq, rest = l:match("^(%d+)|(.*)$")
    if tonumber(seq) ~= W.seq then return nil end
    return rest
end
function W.nextStep()
    W.si = W.si + 1
    W.cur = nil
    if not W.list[W.si] then return false end
    W.phase, W.n = "prep", 0
    return true
end
function W.frame()
    W.rec()
    if W.phase == "done" then return end
    local ok, err = pcall(W.tick)
    if not ok then
        W.say("FAIL the step runner stopped: " .. tostring(err))
        W.fail = W.fail + 1
        W.finish()
    end
end
function W.tick()
    local now = getTimestampMs()
    local ph = W.phase
    if ph == "hello" then
        local a = W.ack()
        if a then
            W.say("PASS the driver answers: " .. tostring(a))
            W.startPart()
        elseif now - W.askT > 30000 then
            W.say("FAIL the driver never answered (wt_drive.ps1 not running, or the game not in front)")
            W.fail = W.fail + 1
            W.finish()
        end
        return
    end
    local st = W.list and W.list[W.si]
    if not st then return end
    if ph == "preack" then
        local a = W.ack()
        if a or now - W.askT > 20000 then st.preDone = true; W.phase = "prep" end
        return
    end
    if ph == "prep" then
        if not st.keepMenu then W.closeMenus() end
        st.ui = W.ui
        W.cur = st
        -- (a move before the setup: the pointer off the window before it is rolled up)
        if st.pre and not st.preDone then
            W.send(st.pre(st))
            W.phase = "preack"
            return
        end
        if st.prep then st.prep(st) end
        W.phase, W.n, W.t0 = "wait", 0, now
    elseif ph == "wait" then
        W.n = W.n + 1
        if W.n >= 30 and now - W.t0 >= 500 then
            local op = st.req and st.req(st)
            if not op then
                W.line(st, { words = "SKIP " .. tostring(st.why) })
                W.phase = "after"
                return
            end
            -- keep the last 40 frames (the idle before the input); the rest of the step is recorded from here
            local keep = {}
            for i = math.max(1, #W.F - 39), #W.F do keep[#keep + 1] = W.F[i] end
            W.F = keep
            st.i0 = #W.F
            W.changed, W.changeT = false, nil
            W.send(op)
            W.phase = "acked"
        end
    elseif ph == "acked" then
        local a = W.ack()
        if a then
            if a:sub(1, 3) == "ERR" then
                W.line(st, { words = "the driver could not: " .. a })
                W.derr = W.derr + 1
                W.phase = "after"
            else
                W.phase, W.ackT = "settle", now
            end
        elseif now - W.askT > 40000 then
            W.say("FAIL the driver stopped answering at " .. st.name)
            W.fail = W.fail + 1
            W.finish()
        end
    elseif ph == "settle" then
        local quiet, max = st.quiet or 600, st.max or 3000
        if (W.changed and now - W.changeT >= quiet) or now - W.ackT >= max then
            W.analyze(st)
            W.phase = "after"
        end
    elseif ph == "after" then
        if st.after then pcall(st.after, st) end
        if not W.nextStep() then W.endPart() end
    end
end
-- the parts: ZeD's windows, then the game's in safe mode
function W.startPart()
    W.part = W.part + 1
    if W.part == 1 then
        W.ui, W.list, W.si = "zed", W.zedSteps(), 0
        W.safe(false)
    elseif W.part == 2 then
        W.ui, W.list, W.si = "game", W.gameSteps(), 0
        W.safe(true)
    else
        W.finish()
        return
    end
    -- (a focused run: W.pick[ui] lists step names, run as a sequence W.reps times, each copy named <name>_r<k>;
    -- W.repHook(k, ui, st), if set, runs before each copy's own prep)
    if W.pick and W.pick[W.ui] then
        local byName = {}
        for _, s in ipairs(W.list) do byName[s.name] = s end
        local out = {}
        for k = 1, (W.reps or 1) do
            for _, n in ipairs(W.pick[W.ui]) do
                local s = byName[n]
                if s then
                    local c = {}
                    for key, v in pairs(s) do c[key] = v end
                    c.name = n .. "_r" .. k
                    local prep = s.prep
                    c.prep = function(st)
                        if W.repHook then pcall(W.repHook, k, W.ui, st) end
                        if prep then return prep(st) end
                    end
                    out[#out + 1] = c
                end
            end
        end
        W.list = out
    end
    W.say("part " .. W.ui .. ": " .. #W.list .. " steps")
    W.nextStep()
end
function W.endPart()
    W.cur = nil
    W.closeMenus()
    if W.part == 2 then W.safe(false) end
    W.startPart()
end
function W.finish()
    if W.phase == "done" then return end
    W.phase = "done"
    Events.OnPostUIDraw.Remove(W.frame)
    W.cur = nil
    W.closeMenus()
    if W.part == 2 then W.safe(false) end
    pcall(function() W.zedReady(true) end)
    if W.last_run then pcall(function() W.send("end") end) end
    local newErr = W.errs() - W.err0
    W.say(string.format("%d lines, %d inputs the game never saw, %d the driver could not do, %d new Lua errors",
        #W.lines, W.missed, W.derr, newErr))
    if newErr > 0 then W.say("FAIL a Lua error while the timings ran | " .. newErr .. " new") end
    local bad = W.fail + ((newErr > 0) and 1 or 0)
    local n0 = 0
    local function f()
        n0 = n0 + 1
        if n0 < 5 then return end
        Events.OnRenderTick.Remove(f)
        W.say("VERDICT " .. ((bad > 0) and "FAIL " or "PASS ") .. tostring(math.max(1, bad)))
        W.say("DONE")
    end
    Events.OnRenderTick.Add(f)
end
function W.run(worldName, tag, last)
    W.world, W.tag, W.last_run = worldName, tag, last
    W.lines, W.missed, W.derr, W.fail, W.part = {}, 0, 0, 0, 0
    W.err0 = W.errs()
    W.F, W.cur, W.last = {}, nil, nil
    W.say("window timings in the " .. worldName .. " world, " .. W.sw() .. "x" .. W.sh() .. "; asking the driver")
    W.phase = "hello"
    W.send("hello")
    Events.OnPostUIDraw.Add(W.frame)
end

-- (an answer left from an earlier game would match this game's first request: start both files clean)
pcall(function() W.write(W.ACK, "0|start\n") end)
pcall(function() W.write(W.REQ, "0|none\n") end)
say0("ready: WT.run(world, tag, last); the driver's files " .. W.REQ .. " and " .. W.ACK)
late("PASS 1")
