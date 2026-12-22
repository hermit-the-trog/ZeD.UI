-- ZeDUI/tools/qa/drawtape_sim.lua  (1.2, Dec 14 2026): DrawTape.lua on its own, no game running.
--   SAME    a part drawn while it is written down reaches the Java object as before, and played back gives the same
--           calls, moved with its row
--   KEPT    not past its life, not after a key, a held button, another model, theme or column, not with a call it
--           does not know; what a surface claims is claimed again
--   HEAL    a part that failed half way leaves the panel its own Java object
-- What it can't show: the lists themselves; that is collections/look_tape.lua, in the game, call for call.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/drawtape_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]drawtape_sim%.lua$", "")
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
function require() end
local NOW, DOWN, OVER, KEYS = 1000, false, true, {}
getTimestampMs = function() return NOW end
isMouseButtonDown = function(b) return b == 0 and DOWN end
Events = { OnKeyPressed = { Add = function(f) KEYS[#KEYS + 1] = f end } }
ZeD = { Surface = {} }
local claims = {}
function ZeD.Surface.claim(panel, x, y, w, h)
    if ZeD.Surface.onClaim then ZeD.Surface.onClaim(panel, x, y, w, h) end
    claims[#claims + 1] = x .. "," .. y .. "," .. w .. "," .. h
end
assert(loadfile(ROOT .. "42/media/lua/client/ZeD/DrawTape.lua"))()
local DT = ZeD.DrawTape

local out = {}
local function join(...)
    local t = {}
    for i = 1, select("#", ...) do t[i] = tostring((select(i, ...))) end
    return table.concat(t, " ")
end
local JAVA = setmetatable({}, { __index = function(_, name) return function(_, ...) out[#out + 1] = name .. " " .. join(...); return 7 end end })
local panel = { javaObject = JAVA, isMouseOver = function() return OVER end }
local function part(y)
    local jo = panel.javaObject
    jo:DrawTextureScaledColor(nil, 3, y, 10, 20, .1, .2, .3, .4)
    jo:DrawText("F2", "Axe", 5, y + 4, .5, .6, .7, 1)
    jo:DrawText("F1", "Tool", 50, y + 5, 1.75, .5, .6, .7, .9)
    jo:DrawTextureScaledAspect("icon", 8, y + 2, 16, 16, 1, 1, 1, .5)
    jo:DrawTextureScaled("plain", 9, y + 3, 4, 4, .8)
    jo:DrawSubTextureRGBA("sheet", 1, 2, 3, 4, 70, y + 6, 8, 9, .1, .2, .3, 1)
end
local function drawn(f, ...) out = {}; f(...); return table.concat(out, "\n") end
local M, T = {}, {}
local function sheet(m, t, w) return DT.sheet(panel, "inv", m or M, t or T, 0, w or 300) end

-- SAME
local want100, want140 = drawn(part, 100), drawn(part, 140)
local s = sheet()
check("SAME nothing kept at first", DT.get(s, "row") == nil)
check("SAME the writing starts", DT.start(panel, 100) == true)
check("SAME drawn as before while written down", drawn(part, 100) == want100)
check("SAME a question is answered", panel.javaObject:getAbsoluteX() == 7)
local tp = DT.stop(s, "row")
check("SAME kept", tp ~= nil and tp.n == 6)
check("SAME the panel has its own Java object again", panel.javaObject == JAVA)
check("SAME played back", drawn(DT.play, panel, tp, 100) == want100)
check("SAME played back 40 lower", drawn(DT.play, panel, tp, 140) == want140)
check("SAME found again", DT.get(sheet(), "row") == tp)
panel.isCollapsed = true
check("SAME a folded panel draws nothing", drawn(DT.play, panel, tp, 100) == "")
panel.isCollapsed = nil

-- KEPT
local function make()
    local sh = sheet()
    DT.start(panel, 0); part(0)
    return DT.stop(sh, "row")
end
NOW = NOW + DT.LIFE_MS + DT.SPREAD_MS + 1
check("KEPT not past its life", DT.get(sheet(), "row") == nil)
make()
KEYS[1]()
check("KEPT not after a key", DT.get(sheet(), "row") == nil)
make()
check("KEPT not with another model", DT.get(sheet({}), "row") == nil)
sheet(); make()
check("KEPT not with another theme", DT.get(sheet(M, {}), "row") == nil)
sheet(); make()
check("KEPT not in another width", DT.get(sheet(M, T, 301), "row") == nil)
sheet(); make()
DOWN = true
check("KEPT not played while a button is down over the list", DT.get(sheet(), "row") == nil)
check("KEPT nothing written then", make() == nil)
DOWN = false
check("KEPT nothing of before once it is let go", DT.get(sheet(), "row") == nil)
make(); DOWN, OVER = true, false
check("KEPT a button held elsewhere changes nothing", DT.get(sheet(), "row") ~= nil)
DOWN, OVER = false, true
DT.drop()
local sh = sheet()   -- (a sheet asked for while a part is written down ends the writing: HEAL)
DT.start(panel, 0); part(0)
out = {}
panel.javaObject:DrawSomethingElse(1, 2)
check("KEPT a call it does not know still goes through", out[1] == "DrawSomethingElse 1 2")
check("KEPT ... and the part is not kept", DT.stop(sh, "row") == nil and sh.tapes.row == nil)
DT.start(panel, 10); ZeD.Surface.claim(panel, 1, 12, 30, 8)
tp = DT.stop(sh, "band")
claims = {}
DT.play(panel, tp, 50)
check("KEPT a claim is made again, with its part", claims[1] == "1,52,30,8" and #claims == 1, claims[1])
ZeD.Surface.claim(panel, 0, 0, 1, 1)
check("KEPT nothing listens to claims after", ZeD.Surface.onClaim == nil)
DT.off = true
check("KEPT the switch: no sheet", sheet() == nil)
DT.off = false
local lives = {}
for i = 1, 20 do lives[make().till] = true end
local n = 0
for _ in pairs(lives) do n = n + 1 end
check("KEPT their ends are spread", n >= 15, n)

-- HEAL
DT.start(panel, 0)
check("HEAL half way", panel.javaObject ~= JAVA)
sheet()
check("HEAL the next frame puts it right", panel.javaObject == JAVA)
DT.start(panel, 0); DT.cancel()
check("HEAL cancelled", panel.javaObject == JAVA and DT.stop(sheet(), "row") == nil)
for i = 1, 40 do DT.sheet(panel, "c" .. i, M, T) end
check("HEAL the sheets do not pile up", panel._drawTapes.n <= 12, panel._drawTapes.n)

-- WATCHED (Dec 17 2026): a panel whose own drawText someone hooked (another mod, QA's release test) keeps no tapes
panel.drawText = function() end
check("WATCHED a hooked panel draws for real", sheet() == nil)
panel.drawText = nil
check("WATCHED ... and keeps tapes again once the hook is gone", sheet() ~= nil)

-- WATCHED, as the game reads (Dec 21 2026): the game's rawget goes on to a table's class when the table has no such
-- field. Asked that way, every panel "had its own drawText" (its class's) and no tape had played in the game since
-- Dec 17. A panel of a class keeps tapes; one with a hook of its own does not.
do
    local raw = rawget
    rawget = function(t, k)
        local v = raw(t, k)
        local c = getmetatable(t)
        if v == nil and type(c) == "table" then return rawget(c, k) end
        return v
    end
    local Base = { drawText = function() end, drawTextRight = function() end }
    Base.__index = Base
    local Class = setmetatable({}, Base)
    Class.__index = Class
    local p2 = setmetatable({ javaObject = JAVA, isMouseOver = function() return OVER end }, Class)
    check("WATCHED the game's rawget answers with the class's", rawget(p2, "drawText") == Base.drawText)
    check("WATCHED a panel of a class keeps tapes", DT.sheet(p2, "inv", M, T) ~= nil)
    p2.drawTextRight = function() end
    check("WATCHED ... not with a hook of its own", DT.sheet(p2, "inv", M, T) == nil)
    p2.drawTextRight = nil
    check("WATCHED ... and again once it is gone", DT.sheet(p2, "inv", M, T) ~= nil)
    rawget = raw
end

-- WHOLE (Dec 21 2026): a whole list written down, its parts' tapes with it, its clips and its surfaces' claims in
-- their order, played back in one go
do
    panel.setStencilRect = function(self, x, y, w, h) self.javaObject:setStencilRect(x, y, w, h) end
    panel.clearStencilRect = function(self) self.javaObject:clearStencilRect() end
    -- (as the lists do: the sheet is asked for first, then the whole list's writing starts)
    local function list(sh)
        sh = sh or sheet()
        local jo = panel.javaObject
        jo:DrawTextureScaledColor(nil, 0, 0, 300, 20, 0, 0, 0, 1)          -- (the heading)
        panel:setStencilRect(0, 20, 300, 200)
        for i = 1, 3 do
            local y = 20 + i * 40
            local tp = DT.get(sh, "r" .. i)
            if tp then DT.play(panel, tp, y)
            else
                DT.start(panel, y)
                part(y)
                ZeD.Surface.claim(panel, 5, y, 10, 10)
                DT.stop(sh, "r" .. i)
            end
        end
        panel:clearStencilRect()
        panel.javaObject:DrawTextCentre("F2", "Empty", 150, 230, 1, 1, 1, 1)
        return sh
    end
    NOW = NOW + 5000
    claims = {}
    local want = drawn(list)            -- (the rows written down)
    local wantClaims = table.concat(claims, ";")
    claims = {}
    check("WHOLE the rows' tapes give the same list", drawn(list) == want and table.concat(claims, ";") == wantClaims)
    local sh = sheet()
    claims = {}
    check("WHOLE the writing starts", DT.wholeStart(panel) == true and panel.javaObject == DT._out)
    check("WHOLE drawn as before while written down", drawn(list, sh) == want and table.concat(claims, ";") == wantClaims)
    local tp = DT.wholeStop(sh, "whole list")
    check("WHOLE kept", tp ~= nil and tp.n > 18, tp and tp.n)
    check("WHOLE the panel has its own Java object again", panel.javaObject == JAVA)
    claims = {}
    check("WHOLE played back", drawn(DT.play, panel, tp, 0) == want)
    check("WHOLE the claims too, in their order", table.concat(claims, ";") == wantClaims, table.concat(claims, ";"))
    check("WHOLE found again", DT.get(sheet(), "whole list") == tp)
    -- a row written down inside it (its tape ran out): both kept
    sh = sheet()
    sh.tapes["r2"] = nil
    sh.tapes["whole list"] = nil
    DT.wholeStart(panel)
    claims = {}
    check("WHOLE a row written down inside it draws as before", drawn(list, sh) == want and table.concat(claims, ";") == wantClaims)
    tp = DT.wholeStop(sh, "whole list")
    check("WHOLE ... and both are kept", tp ~= nil and DT.get(sh, "r2") ~= nil)
    claims = {}
    check("WHOLE ... and play the same", drawn(DT.play, panel, tp, 0) == want and table.concat(claims, ";") == wantClaims)
    -- a call it does not know: not kept
    sh = sheet()
    DT.wholeStart(panel)
    panel.javaObject:DrawSomethingElse(1, 2)
    check("WHOLE a call it does not know: not kept", DT.wholeStop(sh, "whole list 2") == nil and DT.wholeBad == "DrawSomethingElse")
    -- too long: not kept
    sh = sheet()
    DT.wholeStart(panel)
    list(sh)
    check("WHOLE too many calls: not kept", DT.wholeStop(sh, "whole list 3", 5) == nil)
    -- left open (the list failed half way): the next sheet ends it
    DT.wholeStart(panel)
    check("WHOLE left open", panel.javaObject == DT._out)
    sheet()
    check("WHOLE ... the next sheet ends it", panel.javaObject == JAVA)
    -- left open with a row open inside it
    DT.wholeStart(panel)
    DT.start(panel, 10)
    sheet()
    check("WHOLE ... with a row open inside it too", panel.javaObject == JAVA)
    check("WHOLE no claim hook left behind", ZeD.Surface.onClaim == nil)
end

print("drawtape_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
