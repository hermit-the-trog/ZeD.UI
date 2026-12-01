-- ZeDUI/tools/qa/zedqa_heavyload_probe.lua  (Dec 1 2026, QA; tag qhl): IN GAME, a probe for Build: on 42.23 the pointer
-- on the HEAVY_LOAD moodle brings up no balloon (rt_pad, three runs; on 42.22 it always did, 524 px wide). Logs what
-- the game's Moodles gives for it (level, getMoodleDisplayString, getMoodleDescriptionString), the layer's list,
-- and, with the layer's pointer faked onto that moodle's slot (as rt_pad does), every ZeD.Balloon.draw call for it:
-- its content, its answer, and Balloon.up() and the slot's key after. Puts back the layer's pointer functions and
-- Balloon.draw. grep "ZEDQA qhl".
local function say(s) print("ZEDQA qhl " .. tostring(s)) end
local pn = 0
local p = getSpecificPlayer(pn)
local md = p and p:getMoodles()
local L = ZeD.Moodles and ZeD.Moodles.getLayer and ZeD.Moodles.getLayer(pn)
local B = ZeD.Balloon
local function str(v) if v == nil then return "nil" end return "\"" .. tostring(v) .. "\" (" .. #tostring(v) .. " chars)" end
pcall(function() say("inventory weight " .. tostring(p:getInventoryWeight()) .. " of " .. tostring(p:getMaxWeight())) end)
local lv, dsp, dsc = nil, nil, nil
local okL = pcall(function() lv = md:getMoodleLevel(MoodleType.HEAVY_LOAD) end)
local okD = pcall(function() dsp = md:getMoodleDisplayString(MoodleType.HEAVY_LOAD) end)
local okS = pcall(function() dsc = md:getMoodleDescriptionString(MoodleType.HEAVY_LOAD) end)
say("HEAVY_LOAD level " .. tostring(okL) .. " " .. tostring(lv))
say("getMoodleDisplayString " .. tostring(okD) .. " " .. str(dsp))
say("getMoodleDescriptionString " .. tostring(okS) .. " " .. str(dsc))
pcall(function()
    local th = md:getMoodleDisplayString(MoodleType.THIRST)
    say("for comparison THIRST: level " .. tostring(md:getMoodleLevel(MoodleType.THIRST)) .. ", display " .. str(th) .. ", description " .. str(md:getMoodleDescriptionString(MoodleType.THIRST)))
end)
if not (L and B and L._list) then say("no moodle layer or balloon"); local function d() Events.OnRenderTick.Remove(d); say("DONE") end; Events.OnRenderTick.Add(d); return end
local keys, idx = {}, nil
for i, m in ipairs(L._list) do keys[#keys + 1] = tostring(m.key) .. "(" .. tostring(m.type) .. ")"; if m.key == "HEAVY_LOAD" then idx = i end end
say("the layer shows " .. #L._list .. ": " .. table.concat(keys, ", ") .. "; _show " .. tostring(L._show))
if not idx then say("HEAVY_LOAD is not in the layer's list: nothing to point at"); local function d() Events.OnRenderTick.Remove(d); say("DONE") end; Events.OnRenderTick.Add(d); return end
local size = L._size or 32
local sx, sy = L:_slotXY(idx)
local hx, hy = math.floor(sx + size / 2), math.floor(sy + size / 2)
say("HEAVY_LOAD is moodle " .. idx .. ", its slot at " .. tostring(sx) .. "," .. tostring(sy) .. " size " .. size)
local had = { rawget(L, "getMouseX"), rawget(L, "getMouseY"), rawget(L, "isMouseOver") }
L.getMouseX = function() return hx end
L.getMouseY = function() return hy end
L.isMouseOver = function() return true end
local drawWas = B.draw
local calls = 0
B.draw = function(on, c, a, pref, opts)
    local r = { drawWas(on, c, a, pref, opts) }
    if opts and opts.key == "moodle:HEAVY_LOAD" then
        calls = calls + 1
        if calls <= 2 then
            say(string.format("Balloon.draw call %d: kind %s, title %s, lines %s, anchor %s,%s %sx%s, side %s -> %s",
                calls, tostring(c and c.kind), str(c and c.title), tostring(c and c.lines and #c.lines),
                tostring(a and a.x), tostring(a and a.y), tostring(a and a.w), tostring(a and a.h), tostring(pref),
                (#r > 0) and (tostring(r[1]) .. "," .. tostring(r[2]) .. " " .. tostring(r[3]) .. "x" .. tostring(r[4])) or "nothing"))
        end
    end
    return unpack(r)
end
local n = 0
local function tick()
    n = n + 1
    if n == 30 or n == 120 then
        say("after " .. n .. " frames: draw calls for it " .. calls .. ", Balloon.up " .. tostring(B.up()) .. ", slot key " .. tostring(B._slot and B._slot.key)
            .. ", hover index " .. tostring(L:_hoverIndex()) .. ", chip " .. tostring(L._chip and L._chip.key) .. " " .. tostring(L._chip and L._chip.w))
    end
    if n == 125 then
        pcall(function() getCore():TakeFullScreenshot("qhl_hover.png") end)
    end
    if n >= 130 then
        Events.OnRenderTick.Remove(tick)
        B.draw = drawWas
        L.getMouseX, L.getMouseY, L.isMouseOver = had[1], had[2], had[3]
        say("put back")
        say("DONE")
    end
end
Events.OnRenderTick.Add(tick)
