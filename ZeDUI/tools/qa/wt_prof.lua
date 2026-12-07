-- ZeDUI/tools/qa/wt_prof.lua  (Dec 7 2026, QA; tag wtf): Build's follow-up to the window timings. With wt_kit.lua
-- (WT) and wt_drive.ps1, in the plain world: the pins, the close box (296ddc256), Walk to and the right-click menu,
-- each sequence 8 times with ZeD (tries 6 to 8 with the Context menu setting on List) and 8 times on the game's own
-- windows. Around the right-click menu's pieces it keeps getTimestampMs and prints, after each step,
-- "PROF|ui|step|piece=ms/calls ...": a) the world menu's createMenu, the OnFillWorldObjectContextMenu pass, ZeD's
-- Appliances and FurniturePlace fills; b) ISContextMenu's first prerender of a menu (ZeD's spawn), addDefaultOptions,
-- Registry.buildActionsFromVanilla and applyPins, MenuGuess.pick, the menu class's new, initialise and open;
-- c) the ZeD menu's first prerender and render; d) ZeD.Halves.worldPress. (ZeD_HintStrip's right-press handler is a
-- local in Events.OnRightMouseDown: not reachable from here.)
if not WT then
    print("ZEDQA wtf FAIL wt_kit.lua did not load")
    local n0 = 0
    local function f()
        n0 = n0 + 1
        if n0 < 5 then return end
        Events.OnRenderTick.Remove(f)
        print("ZEDQA wtf VERDICT FAIL 1")
        print("ZEDQA wtf DONE")
    end
    Events.OnRenderTick.Add(f)
    return
end
local W = WT
local P = { acc = {}, order = {}, seen = {} }
local function add(name, ms)
    local a = P.acc[name]
    if not a then a = { ms = 0, n = 0 }; P.acc[name] = a; P.order[#P.order + 1] = name end
    a.ms, a.n = a.ms + ms, a.n + 1
end
local function wrap(tbl, key, name)
    local f = tbl and tbl[key]
    if type(f) ~= "function" then print("ZEDQA wtf note: no " .. name .. " to time"); return end
    tbl[key] = function(...)
        local t = getTimestampMs()
        local ok, a, b, c, d = pcall(f, ...)
        add(name, getTimestampMs() - t)
        if not ok then error(a) end
        return a, b, c, d
    end
end
-- the first call per object per step only (a menu's first prerender or render)
local function wrapFirst(tbl, key, name)
    local f = tbl and tbl[key]
    if type(f) ~= "function" then print("ZEDQA wtf note: no " .. name .. " to time"); return end
    tbl[key] = function(self, ...)
        if P.seen[name .. tostring(self)] then return f(self, ...) end
        P.seen[name .. tostring(self)] = true
        local t = getTimestampMs()
        local ok, a, b, c, d = pcall(f, self, ...)
        add(name, getTimestampMs() - t)
        if not ok then error(a) end
        return a, b, c, d
    end
end
wrap(ISWorldObjectContextMenu, "createMenu", "a_createMenu")
local trig = triggerEvent
triggerEvent = function(ev, ...)
    if ev ~= "OnFillWorldObjectContextMenu" then return trig(ev, ...) end
    local t = getTimestampMs()
    local ok, a = pcall(trig, ev, ...)
    add("a_fill_all", getTimestampMs() - t)
    if not ok then error(a) end
    return a
end
wrap(ZeD.Appliances, "onFillWorld", "a_fill_appliances")
wrap(ZeD.FurniturePlace, "onFillWorld", "a_fill_furniture")
wrapFirst(ISContextMenu, "prerender", "b_menu_prerender1")
wrapFirst(ISContextMenu, "render", "b_menu_render1")
wrap(ISContextMenu, "addDefaultOptions", "b_addDefault")
local R = ZeD.ContextMenu and ZeD.ContextMenu.Registry
wrap(R, "buildActionsFromVanilla", "b_build")
wrap(R, "applyPins", "b_pins")
wrap(ZeD.MenuGuess, "pick", "b_guess")
for _, c in ipairs({ { ZeD_ContextMenu, "b_strip" }, { ZeD_ContextList, "b_list" } }) do
    wrap(c[1], "new", c[2] .. "_new")
    wrap(c[1], "initialise", c[2] .. "_init")
    wrap(c[1], "open", c[2] .. "_open")
    wrapFirst(c[1], "prerender", "c" .. c[2]:sub(2) .. "_prerender1")
    wrapFirst(c[1], "render", "c" .. c[2]:sub(2) .. "_render1")
end
wrap(ZeD.Halves, "worldPress", "d_worldPress")

local line0 = W.line
W.line = function(st, t)
    line0(st, t)
    local n = tostring(st.name)
    if n:find("^walk_menu") or n:find("^walk_pick") or n:find("^close") then
        local parts = {}
        for _, k in ipairs(P.order) do
            local a = P.acc[k]
            if a and a.n > 0 then parts[#parts + 1] = k .. "=" .. a.ms .. "/" .. a.n end
        end
        W.say("PROF|" .. tostring(st.ui) .. "|" .. n .. "|" .. table.concat(parts, " "))
    end
    P.acc, P.order, P.seen = {}, {}, {}
end

-- the Context menu setting: the icon strip for tries 1 to 5, the List for 6 to 8; put back at the end
local styleOpt = ZeD.Settings and ZeD.Settings.contextStyleOption
local styleWas
pcall(function() styleWas = styleOpt:getValue() end)
W.repHook = function(k, ui, st)
    if not styleOpt then return end
    local want = (WT_PROF_OPTS and WT_PROF_OPTS.style) or ((k >= 6) and 2 or 1)
    pcall(function() if styleOpt:getValue() ~= want then styleOpt:setValue(want) end end)
end
local fin = W.finish
W.finish = function()
    pcall(function() if styleWas ~= nil then styleOpt:setValue(styleWas) end end)
    return fin()
end
W.pick = {
    zed = { "unpin", "pin", "close", "open", "walk_menu", "walk_go", "walk_pick" },
    game = { "unpin", "pin", "close", "open", "walk_menu", "walk_go", "walk_pick" },
}
W.reps = 8
-- (wt_first.lua sets WT_PROF_OPTS before this script: its own steps, tries and menu style)
if WT_PROF_OPTS then W.pick, W.reps = WT_PROF_OPTS.pick or W.pick, WT_PROF_OPTS.reps or W.reps end
print("ZEDQA wtf the Context menu setting was " .. tostring(styleWas) .. " (1 the icon strip, 2 the List)")
WT.run("plain", "wtf", true)
