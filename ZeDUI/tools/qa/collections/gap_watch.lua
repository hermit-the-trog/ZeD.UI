-- ZeDUI/tools/qa/collections/gap_watch.lua  (Dec 23 2026, Build; tag gpw): punch 351, lines too close to buttons.
-- Runs beside any other script and presses nothing. A few times a second it writes down one redraw of the interface: every
-- thin line and every thing to press (buttons, icon buttons, chips, tabs, selects, checkboxes, small framed boxes), where
-- they stand on the screen and which code drew them. A line that runs along a button's side with less than MOST design
-- units between them is said once for each pair of places in the code:
--   ZEDQA gpw GAP <line above|below|left|right> <units> | <kind> "<words>" <w>x<h> | <what is open> | <button's code> | <line's code>
--   py -3 whole_run.py 0 --look look_gaps --gaps --wait 15       (and with --rt, --menu)
local MOST, EVERY = 6, 350
local GW = { on = false, depth = 0, last = 0, seen = {}, n = 0, frames = 0 }
ZEDQA_GAPS = GW
local function say(s) print("ZEDQA gpw " .. tostring(s)) end
local A, M, floor = ZeD.Atoms, ZeD.Molecules, math.floor
if ZeD.DrawTape then ZeD.DrawTape.off = true end      -- (everything drawn for real: what is kept draws no lines)

-- where a call comes from: up to three lines of ZeD's own files, this one left out
local function short(f) f = tostring(f):gsub("\\", "/"); return f:match("([^/]+)%.lua$") or f end
local function site(want)
    local out = {}
    pcall(function()
        local co = getCurrentCoroutine()
        for i = getCallframeTop(co) - 1, 0, -1 do
            local cf = getCoroutineCallframeStack(co, i)
            local f = cf and getFilenameOfCallframe(cf)
            f = f and short(f) or ""
            if f ~= "" and not f:find("zedqa", 1, true) and f ~= "QABridge" and f ~= "ISUIElement" and f ~= "TextScale" then
                out[#out + 1] = f .. ":" .. tostring(getLineNumber(cf))
                if #out >= want then return end
            end
        end
    end)
    return out
end

local lines, things = {}, {}
local function at(p, x, y)
    local ax, ay = x, y
    pcall(function() ax, ay = p:getAbsoluteX() + x + (p:getXScroll() or 0), p:getAbsoluteY() + y + (p:getYScroll() or 0) end)
    return ax, ay
end
local function line(p, x, y, w, h, s)
    local ax, ay = at(p, x, y)
    lines[#lines + 1] = { x = ax, y = ay, w = w, h = h, up = h > w, s = s or site(3), p = p }
end
local function thing(p, kind, x, y, w, h, words)
    if not (x and y and w and h) then return end
    local ax, ay = at(p, x, y)
    things[#things + 1] = { x = ax, y = ay, w = w, h = h, kind = kind, words = tostring(words or ""), s = site(4), p = p }
end
local function thin(w, h) local u = ZeD.T.px(3); return (h <= u and w >= ZeD.T.px(18)) or (w <= u and h >= ZeD.T.px(18)) end

-- the lines: any thin rect, and the edges of a box too large to be a button
-- (ZeD's own classes carry copies of their own of the two calls, ZeD.LeanDraw's: every class is given the watched ones)
local frame0 = A.frame
local function rectOf(rect0) return function(self, x, y, w, h, a, r, g, b)
    if GW.on and GW.depth == 0 and w and h and thin(w, h) and (a or 1) > 0.03 then line(self, x, y, w, h) end
    return rect0(self, x, y, w, h, a, r, g, b)
end end
local function box(p, x, y, w, h, t)
    local T = ZeD.T
    if h <= T.px(46) and h >= T.px(12) and w >= T.px(12) and w <= T.px(420) then thing(p, "box", x, y, w, h)
    elseif w > T.px(18) and h > T.px(18) then
        local s = site(3)
        line(p, x, y, w, t, s); line(p, x, y + h - t, w, t, s); line(p, x, y, t, h, s); line(p, x + w - t, y, t, h, s)
    end
end
local function borderOf(border0) return function(self, x, y, w, h, a, r, g, b)
    if GW.on and GW.depth == 0 and w and h then box(self, x, y, w, h, 1) end
    GW.depth = GW.depth + 1
    local ok, e = pcall(border0, self, x, y, w, h, a, r, g, b)
    GW.depth = GW.depth - 1
    if not ok then error(e) end
end end
do
    local L, UI = ZeD.LeanDraw, ISUIElement
    local r0, b0, r1, b1 = UI.drawRect, UI.drawRectBorder, L and L.drawRect, L and L.drawRectBorder
    local R0, B0, R1, B1 = rectOf(r0), borderOf(b0), r1 and rectOf(r1), b1 and borderOf(b1)
    local n = 0
    for _, c in pairs(_G) do
        if type(c) == "table" and c ~= UI and type(c.derive) == "function" then
            pcall(function()
                local r, b = rawget(c, "drawRect"), rawget(c, "drawRectBorder")
                if r ~= nil and r == r1 then c.drawRect = R1; n = n + 1 elseif r ~= nil and r == r0 then c.drawRect = R0; n = n + 1 end
                if b ~= nil and b == b1 then c.drawRectBorder = B1 elseif b ~= nil and b == b0 then c.drawRectBorder = B0 end
            end)
        end
    end
    if L then L.drawRect, L.drawRectBorder = R1, B1 end
    UI.drawRect, UI.drawRectBorder = R0, B0
    say("the draw calls of " .. n .. " classes are watched")
end
function A.frame(p, x, y, w, h, c, alpha, t)
    if GW.on and GW.depth == 0 and w and h and c then box(p, x, y, w, h, t or ZeD.T.hair) end
    GW.depth = GW.depth + 1
    local ok, e = pcall(frame0, p, x, y, w, h, c, alpha, t)
    GW.depth = GW.depth - 1
    if not ok then error(e) end
end

-- the things to press: the library's own drawers. place(args) says the rect; none: what the drawer returns as its width
local function watch(lib, name, kind, place)
    local f = lib[name]
    if not f then return end
    lib[name] = function(...)
        if not GW.on or GW.depth > 0 then
            GW.depth = GW.depth + 1
            local r = { pcall(f, ...) }
            GW.depth = GW.depth - 1
            if not r[1] then error(r[2]) end
            return r[2], r[3], r[4], r[5], r[6], r[7]
        end
        GW.depth = GW.depth + 1
        local r = { pcall(f, ...) }
        GW.depth = GW.depth - 1
        if not r[1] then error(r[2]) end
        local p, x, y, w, h, words = place(r, ...)
        thing(p, kind, x, y, w, h, words)
        return r[2], r[3], r[4], r[5], r[6], r[7]
    end
end
watch(M, "drawButton", "button", function(r, p, x, y, w, h, text, v, pr, c, o)
    local ch = o and o.compact and (ZeD.T.buttonH - ZeD.T.px(4)) or h
    return p, x, y + (h and h > ch and floor((h - ch) / 2) or 0), w, ch, text
end)
watch(M, "drawIconButton", "icon button", function(r, p, x, y, size, icon, o) size = size or ZeD.T.buttonH; return p, x, y, size, size, o and (o.hint or o.id) end)
watch(M, "drawTab", "tab", function(r, p, x, y, text) return p, x, y, r[2], ZeD.T.tabH, text end)
watch(M, "drawPopupMenu", "select", function(r, p, x, y, w, h, label) return p, x, y, w, h, label end)
watch(A, "drawFlagChip", "chip", function(r, p, x, y, kind, on, g, label) return p, x, y, r[2], ZeD.T.px(A.FLAG_CHIP_H), label or kind end)
watch(A, "drawCheckbox", "checkbox", function(r, p, x, y) return p, x, y, ZeD.T.checkboxSz, ZeD.T.checkboxSz end)
watch(A, "drawRadio", "radio button", function(r, p, x, y) local z = A.radioSize and A.radioSize() or ZeD.T.checkboxSz; return p, x, y, z, z end)

-- what is open
local function open()
    local o = {}
    pcall(function()
        local MM = ZeD.MainMenu
        if MM and MM.view and not getPlayer() then o[#o + 1] = "menu " .. tostring(MM.view) end
        if MM and MM.pauseView and MainScreen.instance and MainScreen.instance:isVisible() then o[#o + 1] = "pause " .. tostring(MM.pauseView) end
    end)
    pcall(function()
        local c, w = ZeD_CharacterWindow.getWindow(0), ZeD_WorldWindow.getWindow(0)
        if c and c:isVisible() then o[#o + 1] = "char " .. tostring(c._activeTab) .. (c._drawerItem and " card " .. tostring(c._drawerItem:getFullType()) or "") end
        if w and w:isVisible() then
            local k = ZeD_WorldWindow.getObjectCard and ZeD_WorldWindow.getObjectCard(0)
            o[#o + 1] = "world " .. tostring(w._activeTab) .. (k and k.entry and " card " .. tostring(k.entry.def.id) or "")
        end
    end)
    if ZEDQA_GAPS_AT then o[#o + 1] = tostring(ZEDQA_GAPS_AT) end
    return table.concat(o, ", ")
end

local function over(a0, a1, b0, b1) return math.min(a1, b1) - math.max(a0, b0) end
local function look()
    local u = ZeD.T.scale or 1
    local most = MOST * u - 0.01
    for _, b in ipairs(things) do
        local best = {}
        for _, l in ipairs(lines) do
            if not l.up then
                if over(b.x, b.x + b.w, l.x, l.x + l.w) >= 0.6 * b.w then
                    local up, dn = b.y - (l.y + l.h), l.y - (b.y + b.h)
                    if up >= -1 and up < most and (not best.above or up < best.above[1]) then best.above = { up, l } end
                    if dn >= -1 and dn < most and (not best.below or dn < best.below[1]) then best.below = { dn, l } end
                end
            elseif over(b.y, b.y + b.h, l.y, l.y + l.h) >= 0.6 * b.h then
                local lf, rt = b.x - (l.x + l.w), l.x - (b.x + b.w)
                if lf >= -1 and lf < most and (not best.left or lf < best.left[1]) then best.left = { lf, l } end
                if rt >= -1 and rt < most and (not best.right or rt < best.right[1]) then best.right = { rt, l } end
            end
        end
        for _, side in ipairs({ "above", "below", "left", "right" }) do
            local g = best[side]
            if g then
                local units = floor(g[1] / u * 10 + 0.5) / 10
                local key = side .. floor(units + 0.5) .. b.kind .. tostring(b.s[1]) .. tostring(b.s[2]) .. tostring(g[2].s[1]) .. tostring(ZeD.currentSize)
                if not GW.seen[key] then
                    GW.seen[key] = true
                    GW.n = GW.n + 1
                    say("GAP line " .. side .. " " .. units .. " | " .. b.kind .. " \"" .. b.words .. "\" " .. floor(b.w / u + 0.5) .. "x" .. floor(b.h / u + 0.5)
                        .. " | " .. open() .. ", " .. tostring(ZeD.currentSize) .. " | " .. table.concat(b.s, " < ") .. " | " .. table.concat(g[2].s, " < ")
                        .. " | at " .. floor(b.x) .. "," .. floor(b.y) .. " " .. floor(b.w) .. "x" .. floor(b.h) .. ", " .. floor(g[1] * 10) / 10 .. " dots")
                end
            end
        end
    end
end
Events.OnPreUIDraw.Add(function()
    local t = getTimestampMs()
    if t - GW.last < EVERY then return end
    GW.last, GW.depth = t, 0
    lines, things = {}, {}
    GW.on = true
end)
Events.OnPostUIDraw.Add(function()
    if not GW.on then return end
    GW.on = false
    GW.frames = GW.frames + 1
    local ok, e = pcall(look)
    if not ok and not GW.bad then GW.bad = true; say("ERR " .. tostring(e)) end
    if GW.frames == 1 then say("the first redraw: " .. #lines .. " lines, " .. #things .. " things to press"); say("DONE") end   -- (the runner counts a DONE only after the script has run)
end)
say("watching, under " .. MOST .. " units")
