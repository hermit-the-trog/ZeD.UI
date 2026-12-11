-- ZeDUI/tools/qa/belt_reorder_sim.lua  (Dec 10 2026)
-- Reorder The Hotbar and Minimal Hotbar on the belt (ModSupport/REORDER_THE_HOTBAR.lua, ModSupport/MinimalHotbar.lua;
-- 1.2, "Built for the biggest collections!"). The real ZeD_Belt.lua and the real support files, on the stubs of
-- belt_row_drag_msgs_sim.lua (its first part, up to its first test), with small stand-in mods written here.
--   OFF    without the mod: a slot dropped on a slot does nothing, an empty slot cannot be dragged, Y does nothing
--   DRAG   a slot dragged onto another moves there, an empty one too; the slot under it is not used; onto itself: nothing
--   PAD    Y picks a slot up, Left / Right carry it and stop at the ends, Y puts it down, B is not "leave" meanwhile
--   ERROR  a mod that throws is said and, after three, left alone; the game's hotbar is left as it was
--   FADE   Minimal Hotbar: the belt's slots fade at its speed until the pointer is near, its options, the controller
-- Run from the repo root:  lua51 ZeDUI/tools/qa/belt_reorder_sim.lua

local here = string.gsub(arg and arg[0] or "", "belt_reorder_sim%.lua$", "")
local f = assert(io.open(here .. "belt_row_drag_msgs_sim.lua", "rb"))
local stubs = f:read("*a"):gsub("\r", "")
f:close()
stubs = stubs:sub(1, stubs:find("%-%-%-[^\n]*\n%-%- BAG\n") - 1):gsub("belt_row_drag_msgs_sim%%.lua%$", "belt_reorder_sim%%.lua$")
local rawPrint = print
local S = assert(loadstring(stubs .. "\n" .. [[
return { boot = boot, frame = frame, find = find, item = item, list = list, installGlobals = installGlobals,
         env = function() return env end, Z = Z }
]], "=belt stubs"))()

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; rawPrint("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end

-- the game's hotbar, with the stand-in for the mod: its release of a drag swaps two slots, after the game's own release,
-- which uses the slot under the pointer
local function hotbar(env, mod)
    local hb = env.hotbars[0]
    hb.availableSlot[3] = { slotType = "Back", name = "Back", def = { attachments = {} } }
    hb.attachedItems = { S.item({ name = "Hammer", id = 11 }), nil, S.item({ name = "Rifle", id = 13 }) }
    hb.used, hb.breaks = {}, false
    local C = {}
    C.__index = C
    function C:getSlotIndexAt() return -1 end
    function C:isAllowedToActivateSlot() return true end
    function C:activateSlot(i) self.used[#self.used + 1] = i end
    function C:onMouseUp(x, y)
        local i = self:getSlotIndexAt(x, y)
        if i ~= -1 and self:isAllowedToActivateSlot() then self.used[#self.used + 1] = i end
        if not mod then return end
        if self.breaks then error("stand-in broke") end
        local j = self.draggingSlotIndex
        if self.isDraggingASlot and i ~= -1 and i ~= j then
            local a, b = self.availableSlot, self.attachedItems
            a[i], a[j] = a[j], a[i]
            b[i], b[j] = b[j], b[i]
        end
        self.isDraggingASlot, self.draggingSlotIndex = false, nil
    end
    function C:update() end
    if mod then function C:reorderTheHotbar() end end
    return setmetatable(hb, C)
end
local function order(hb) local t = {}; for i, s in ipairs(hb.availableSlot) do t[i] = s.name end; return table.concat(t, ",") end
local function drag(hud, from, to)
    local a, b = nil, nil
    for _, x in ipairs(hud._boxes) do if x.kind == "slot" then if x.i == from then a = x end; if x.i == to then b = x end end end
    local env = S.env()
    local function at(x) return x.x + x.w / 2, x.y + x.h / 2 end
    local x1, y1 = at(a)
    local x2, y2 = at(b)
    env.mouseX, env.mouseY = hud.x + x1, hud.y + y1
    isMouseButtonDown = function() return true end
    hud:onMouseDown(x1, y1)
    env.mouseX, env.mouseY = hud.x + x2, hud.y + y2
    hud:onMouseMove(x2 - x1, y2 - y1)
    local _, shown = S.frame()
    hud:onMouseUp(x2, y2)
    isMouseButtonDown = function() return false end
    env.mouseX, env.mouseY = -100, -100
    return shown
end
local function support(id)
    getActivatedMods = function() return S.list({ "\\" .. id }) end
    assert(loadfile(S.Z .. "ModSupport/" .. id .. ".lua"))()
end

-- OFF
do
    local B = S.boot()
    local hb = hotbar(S.env(), false)
    assert(loadfile(S.Z .. "ModSupport/REORDER_THE_HOTBAR.lua"))()
    check("OFF without the mod nothing is set", B._reorder == nil)
    local _, hud = S.frame()
    drag(hud, 1, 2)
    check("OFF a slot dropped on a slot does nothing", order(hb) == "Belt L,Belt R,Back", order(hb))
    local b = S.find(hud, "slot")
    for _, x in ipairs(hud._boxes) do if x.kind == "slot" and x.i == 2 then b = x end end
    hud:onMouseDown(b.x + 2, b.y + 2)
    check("OFF an empty slot cannot be dragged", hud._out == nil)
    hud:onMouseUp(b.x + 2, b.y + 2)
    B.focus(0)
    hud:onJoypadDown(Joypad.YButton)
    check("OFF Y picks nothing up", not (hud._gp and hud._gp.lift))
    check("OFF no errors", #S.env().errors == 0, S.env().errors[1])
end

-- DRAG
do
    S.boot()
    local hb = hotbar(S.env(), true)
    support("REORDER_THE_HOTBAR")
    local _, hud = S.frame()
    drag(hud, 1, 3)
    check("DRAG a slot moves to the one it is dropped on", order(hb) == "Back,Belt R,Belt L", order(hb))
    check("DRAG what is in it goes along", hb.attachedItems[3] and hb.attachedItems[3].name == "Hammer")
    check("DRAG the slot under the drop is not used", #hb.used == 0, #hb.used)
    check("DRAG each slot was told what it holds", hb.availableSlot[3].item == hb.attachedItems[3] or hb.availableSlot[3].item ~= nil)
    S.frame()
    drag(hud, 2, 1)
    check("DRAG an empty slot moves too", order(hb) == "Belt R,Back,Belt L", order(hb))
    S.frame()
    drag(hud, 2, 2)
    check("DRAG onto itself: nothing", order(hb) == "Belt R,Back,Belt L", order(hb))
    check("DRAG the hotbar is left as it was", rawget(hb, "getSlotIndexAt") == nil and rawget(hb, "isAllowedToActivateSlot") == nil)
    check("DRAG no errors", #S.env().errors == 0, S.env().errors[1])
end

-- PAD
do
    local B = S.boot()
    local hb = hotbar(S.env(), true)
    support("REORDER_THE_HOTBAR")
    local _, hud = S.frame()
    B.focus(0)
    check("PAD the belt has the pad", hud._gp ~= nil)
    local at = hud._gp and hud._boxes[hud._gp.idx]
    check("PAD on the first slot", at and at.kind == "slot" and at.i == 1)
    hud:onJoypadDown(Joypad.YButton)
    hud:onJoypadDirRight(); S.frame()
    check("PAD Right carries it", order(hb) == "Belt R,Belt L,Back", order(hb))
    at = hud._boxes[hud._gp.idx]
    check("PAD the mark goes with it", at.kind == "slot" and at.i == 2)
    hud:onJoypadDirRight(); S.frame()
    hud:onJoypadDirRight(); S.frame()
    check("PAD and it stops at the last slot", order(hb) == "Belt R,Back,Belt L" and hud._gp ~= nil, order(hb))
    hud:onJoypadDirUp(); hud:onJoypadDirDown()
    check("PAD Up and Down wait", hud._gp ~= nil and not hud._gp.inList)
    hud:onJoypadDown(Joypad.BButton)
    check("PAD B puts it down and stays on the belt", hud._gp ~= nil and not hud._gp.lift)
    hud:onJoypadDirLeft()
    check("PAD then Left walks again", order(hb) == "Belt R,Back,Belt L" and hud._boxes[hud._gp.idx].i == 2, order(hb))
    check("PAD no slot was used", #hb.used == 0)
    check("PAD no errors", #S.env().errors == 0, S.env().errors[1])
end

-- ERROR
do
    local B = S.boot()
    local hb = hotbar(S.env(), true)
    hb.breaks = true
    support("REORDER_THE_HOTBAR")
    local _, hud = S.frame()
    for _ = 1, 4 do drag(hud, 1, 2); S.frame() end
    check("ERROR said", #S.env().errors > 0)
    check("ERROR left alone after three", B._reorder == nil)
    check("ERROR the hotbar is left as it was", rawget(hb, "getSlotIndexAt") == nil and hb.isDraggingASlot == false)
end

-- FADE
do
    S.boot()
    hotbar(S.env(), false)
    local opts = { enabled = true, fadeSpeed = 3, showSpeed = 3, hoverPad = 2, fadeDelay = 1 }
    PZAPI = { ModOptions = { getOptions = function() return { getOption = function(_, k)
        return { getValue = function() return opts[k] end } end } end } }
    local B = ZeD.Belt
    local got
    local add = B.addAlpha
    B.addAlpha = function(id, spec) got = spec; return add(id, spec) end
    support("MinimalHotbar")
    check("FADE registered", got ~= nil)
    local _, hud = S.frame()
    local env = S.env()
    local function run(n) for _ = 1, n do env.clock = env.clock + 16; got.frame(hud) end return got.alpha(hud, "slot") end
    env.mouseX, env.mouseY = hud.x - 500, hud.y - 500
    run(1)
    local a1 = run(0)
    check("FADE steps by the mod's part of the gap", a1 < 1 and a1 > 0.7, a1)
    check("FADE out when the pointer is away", run(200) == 0)
    check("FADE the strap too, not the hands", got.alpha(hud, "strap") == 0 and got.alpha(hud, "hand") == nil)
    env.mouseX, env.mouseY = hud.x - 20, hud.y + 2
    check("FADE back when it is near", run(200) == 1)
    env.mouseX = hud.x - 500
    opts.fadeDelay = 3; env.clock = env.clock + 1000; run(1)
    check("FADE its wait first", run(60) == 1)
    check("FADE then out", run(400) == 0)
    hud._gp = {}
    check("FADE shown while the controller is on it", run(200) == 1)
    hud._gp = nil; run(600)
    opts.enabled = false
    env.clock = env.clock + 1000
    check("FADE the mod's own switch off: always shown", run(200) == 1)
    PZAPI = nil
end

print(string.format("belt_reorder_sim: %d checks, %d failed", checks, failed))
os.exit(failed == 0 and 0 or 1)
