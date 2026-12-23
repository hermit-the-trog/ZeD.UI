-- ZeDUI/tools/qa/fx_mods.lua  (Dec 22 2026, QA; tag fx_mods)
--
-- IN GAME, single player, save ZeD-QA, after zedqa_prelude.lua and rt_kit.lua, with the mods of fx_mods_list.txt on:
-- today's fixes in ZeD's support for other mods, pressed the way a player presses them. The ids are the findings' own
-- (lots compat and glue of the bug hunt) and the lines of to_see_in_game.md.
--
-- What it presses: the reader of the mods' options and the palette of a mod's color option (c37-B2, c33-B2), the order
-- of the last draw (line 62, c28-S6), Messages with a long source (line 63, c36-S2), the belt with the two Minimal mods
-- (c47-S4), Moodles in Lua's column (line 60, c37-B1), the capacity bar, Drop and Loot and Better Folders (c45-S1,
-- 4c8e34627, c49-S4), Equip, Skills and the traits page (c45-S3, c45-S2, c49-B1, c49-B3, c49-S5), SPN's Appearance page
-- (c48-B2, c48-B4, c48-B5, c48-S4, lines 49 and 66), the Coroner's card (c48-S1), a gas mask (c47-B1), This Is Your
-- Life's journal (line 50, c48-B6, c48-S3, b6a6c61b0), Lifestyle's playlist and note (c46-S1, c46-B2), Draw On The Map
-- on a paper map (c11-B2, glue-2), Check zone (line 71, c01-B2), The Shortcut's slots (line 68), the seat window with
-- More Car Features (line 58, c39-B1) and the game's left column with Farming Zone's button (line 59, c39-S2).
-- glue-3 needs Neat Crafting and has its own script, fx_mods2.lua.
--
-- A count (the ids with an S) is taken by standing in for one function for some frames; the function is put back right
-- after. What it adds it takes away: things, a folder, two animal zones, a van, a paper map and the marks on it, a fake
-- source in Messages. His clothes, hands, face, moodles and place, ZeD's settings, the windows and the speed are put
-- back as found.
--
-- Load: zedqa_prelude.lua, rt_kit.lua, then this file. About two and a half minutes; four pictures.

if not RT then error("fx_mods: rt_kit.lua first") end
local Q = RT.make("fx_mods")
Q.maxMs = 280000
-- (each of these is left out only when its mod is not on, or when this line of ZeD has no support for that mod: the
-- stable line has none for Minimal Hotbar, The Shortcut, moodle frameworks, More Car Features' presses and a mod's
-- button in the left column. Lifestyle's note: also when the game's font is a small one)
Q.maySkip = { "c37-B2 every sandbox option of", "c47-S4 Minimal Sidebar", "c47-S4 Minimal Hotbar", "c37-B1 one set of moodles",
    "c45-S1 the capacity bar", "4c8e34627 Drop and Loot", "c49-S4 Better Folders", "c45-S3 the burden fold",
    "c45-S2 the skill sheet's tags", "c49 the traits page", "c48 the Appearance tab", "c48-S1 the Coroner's lines",
    "c48-B6 the life journal", "c47-B1 the gas mask's box", "c46-S1 Lifestyle's playlists", "c46-B2 Lifestyle's own note",
    "c11-B2 a line on a paper map", "line 68 The Shortcut's slots", "c39-B1 More Car Features' presses",
    "c39-S2 Farming Zone's button" }

local p, pn = RT.p, RT.pn
local S = { open = {}, things = {} }

-- ===================================================================== small tools

-- is a mod on (its id as in mod.info)
function S.on(id)
    local list = getActivatedMods()
    for i = 0, list:size() - 1 do
        local m = tostring(list:get(i)):gsub("^\\", "")
        if m == id then return true end
    end
    return false
end

-- ZeD's support of a mod, or nil
function S.sup(name) return ZeD.ModSupport and ZeD.ModSupport[name] or nil end

-- a thing given, taken back at the end; nil when the game has no such item
function S.give(ft)
    local it = RT.give(ft)
    if it then S.things[#S.things + 1] = it end
    return it
end

-- Stands in for t[name] and counts its calls. fn(w, ...) is run before the real one with the call's own arguments.
-- inst: the method belongs to the class of t, so nil is put back and not the function
function S.watch(t, name, fn, inst)
    local w = { t = t, name = name, orig = t[name], n = 0, frames = 0, t0 = getTimestampMs(), inst = inst }
    t[name] = function(...)
        w.n = w.n + 1
        if fn then fn(w, ...) end
        return w.orig(...)
    end
    S.open[#S.open + 1] = w
    return w
end
function S.unwatch(w)
    if not w or w.done then return w end
    if w.inst then w.t[w.name] = nil else w.t[w.name] = w.orig end
    w.ms = getTimestampMs() - w.t0
    w.done = true
    return w
end
-- the most reads a reader makes that asks again every so many ms (one at each end of the time is his too)
function S.most(w, every, plus) return math.floor(w.ms / every) + (plus or 2) end
function S.words(w, most) return w.n .. " in " .. w.frames .. " frames (" .. w.ms .. " ms), at most " .. most end

-- Two steps: the calls of one function counted over n drawn frames, then judged. get() gives the table when its turn
-- comes, nil leaves the count out. judge(w): w.n calls, w.frames frames, w.ms time
function S.count(get, name, n, judge, fn, inst)
    local box = {}
    Q.step(1, function()
        local t = get()
        if t and type(t[name]) == "function" then box.w = S.watch(t, name, fn, inst)
        elseif t then Q.check(false, "fx00 set-up: " .. name .. " is there to be counted", tostring(t[name])) end
    end)
    Q.waitFor(1, n + 120, function()
        if not box.w then return true end
        box.w.frames = box.w.frames + 1
        return box.w.frames > n
    end, function()
        if not box.w then return end
        S.unwatch(box.w)
        judge(box.w)
    end)
end

-- true when a part is left out: its mod is not on, or this line of ZeD has no support for it. have: the support
-- (both: it is there on both lines, so without it the part fails)
function S.miss(words, id, have, both)
    if not S.on(id) then Q.skip(words, "the mod " .. id .. " is not on"); return true end
    if have then return false end
    if both or S.v12 then Q.check(false, words .. " set-up: ZeD's support is there", tostring(have))
    else Q.skip(words, "this line of ZeD has no such support") end
    return true
end

-- The Character window on a tab, pressed as the mouse does; the strip is wheeled on while the tab is out of its sight.
-- Asked each drawn frame in a waitFor, true once the tab shows
function S.tab(id)
    local w = RT.cw()
    if not w or not w._tabStripPanel then return false end
    if w._activeTab == id and (id == "loot" or (w._drawerMode == "tab" and w._drawerOpen == true and w._drawerItem == nil)) then
        S.tabAsk = nil
        return true
    end
    if S.tabAsk ~= id then
        S.tabAsk, S.tabN = id, 0
        w._tabScrollOffset = 0
        return false
    end
    S.tabN = S.tabN + 1
    if S.tabN % 4 ~= 0 then return false end
    if not RT.charTab(id) then w._tabStripPanel:onMouseWheel(1) end
    return false
end

-- one of ZeD's screens given back to the game (2) or drawn by ZeD (1), in memory only, as safe mode's page does it
function S.screen(name, v)
    local o = ZeD.Settings and ZeD.Settings.screenOptions and ZeD.Settings.screenOptions[name]
    if not o then return false end
    o:setValue(v)
    ZeD.Safe.reread()
    return true
end

-- the queue of timed actions is empty
function S.idle()
    local q = ISTimedActionQueue.getTimedActionQueue(p)
    return not q or not q.queue or #q.queue == 0
end

-- a picture of the whole screen (an exact file name; the interface is drawn into it by the game)
function S.shot(what) getCore():TakeFullScreenshot("zqa_fx_mods_" .. what .. ".png") end

-- ===================================================================== set-up
local MODS = { "ContainerCapacityIndicator", "KADropnLoot", "Clear_SkillSheet", "ArmorMakesSense", "LifestyleHobbies",
    "MaskFilterIndicator", "MinimalSidebar", "MinimalHotbar", "moodlesinlua", "SPNCC", "ThisIsYourLife", "thecoroner",
    "VIF_DualRender_B42", "traitsAsSkills", "DRAW_ON_MAP", "NeatUI_Framework", "TheShortcut", "WayMoreCars", "FarmingZone" }

function S.pair()
    if RT.isOpen() and ZeD_WorldWindow.isOpen(pn) then return true end
    if RT.isOpen() then RT.pairShut() end
    RT.pairOpen()
    return RT.isOpen() and ZeD_WorldWindow.isOpen(pn)
end

local function partSetUp()
    Q.step(120, function()
        S.v12 = ZeD.DrawTape ~= nil
        local on, off = {}, {}
        for _, id in ipairs(MODS) do if S.on(id) then on[#on + 1] = id else off[#off + 1] = id end end
        Q.say("line " .. (S.v12 and "1.2" or "stable") .. ", " .. #on .. " of " .. #MODS .. " mods on" .. (#off > 0 and (", not on: " .. table.concat(off, " ")) or ""))
        S.god = p:isGodMod()
        -- (Moodles in Lua hands Lifestyle's moodles a number where that mod wants three, so each of them the mod draws
        -- by itself throws on every frame. ZeD draws them itself; for the moments it does not, the three are given here)
        if S.on("moodlesinlua") and type(LSgetMoodleBkg) == "function" then
            local real = LSgetMoodleBkg
            S.lsBkg = real
            LSgetMoodleBkg = function(...)
                S.inLs = true
                local plate, ring, color = real(...)
                S.inLs = false
                if type(color) ~= "table" then color = { 1, 1, 1 } end
                return plate, ring, color
            end
        end
    end)
    -- (SPN's mod makes its data on him some 200 updates into the game, and then asks for a first look with the game
    -- paused: that look is put away here, the Appearance part asks for its own)
    Q.waitFor(1, 600, function() return not S.on("SPNCC") or p:getModData().SPNCharCustom ~= nil end, function(ok) S.spnData = ok end)
    Q.step(12, function()
        local N = S.sup("SPNCC")
        if N and N.first then N.first = false; Q.say("SPN's first look was up: put away") end
        ZEDQA_SPEED(1)
        S.pair()
        -- (default places, and both windows pinned: one that is not rolls up two seconds after the pointer left it)
        S.snap = ZEDQA_LAYOUT_SNAP()
        ZEDQA_LAYOUT_DEFAULT("fx_mods")
    end)
    Q.step(40, function()
        Q.check(S.pair() and not isGamePaused(), "fx00 set-up: both windows are open and the game runs",
            "character " .. tostring(RT.isOpen()) .. ", world " .. tostring(ZeD_WorldWindow.isOpen(pn)) .. ", paused " .. tostring(isGamePaused()))
    end)
end

-- ===================================================================== c37-B2, c33-B2: mods' options
local function partOptions()
    Q.step(2, function()
        local MS = ZeD.ModSettings
        if not (MS and MS.sandbox and MS.reset) then Q.check(false, "c37-B2 set-up: ZeD's reader of the mods' sandbox options is loaded", tostring(MS)); return end
        MS.reset()
        local kinds = { boolean = true, enum = true, integer = true, double = true, string = true }
        -- before: the first "key = value" of a line took the rest of the line for its value, so an option written on one
        -- line had the kind "boolean, default = true, page = ...": 0 of 1, 1 of 33 and 0 of 9 were right in these files
        for _, id in ipairs({ "FarmingZone", "WayMoreCars", "SPNCC" }) do
            local words = "c37-B2 every sandbox option of " .. id .. " is read with its own kind"
            if not S.on(id) then Q.skip(words, "the mod " .. id .. " is not on")
            else
                -- (ZeD asks the game for each option's tip as well. One tip of More Car Features has a lone percent sign
                -- in it, and the game reports a text like that as an exception each time it is asked for: the mod's own
                -- slip, so the game is not asked for tips here. ZeD then takes them from the mod's file)
                local ask = getTextOrNull
                getTextOrNull = function(k, ...)
                    if tostring(k):find("_tooltip", 1, true) then return nil end
                    return ask(k, ...)
                end
                local ok, r = pcall(MS.sandbox, id)
                getTextOrNull = ask
                r = ok and r or nil
                local n, right, odd = 0, 0, nil
                for _, o in ipairs(r and r.list or {}) do
                    n = n + 1
                    if kinds[o.type] then right = right + 1 elseif not odd then odd = tostring(o.name) .. " is " .. tostring(o.type) end
                end
                Q.check(n > 0 and right == n, words, right .. " of " .. n .. (odd and (", " .. odd) or ""))
            end
        end
        -- before: the default stood on the same line and was lost (nil); the mod's file says true
        if S.on("FarmingZone") then
            local r = MS.sandbox("FarmingZone")
            local o = r and r.list and r.list[1]
            Q.check(o ~= nil and o.on == true, "c37-B2 the default on the same line is read", o and (tostring(o.name) .. " on " .. tostring(o.on)) or "no option read")
        end
        MS.reset()
    end)
    Q.step(2, function()
        if not (ZeD_MMMods and ZeD_MMMods.openPalette and ZeD_MMMods.joyDir and ZeD_MMMods.joyA) then
            Q.check(false, "c33-B2 set-up: the Mods window's controller presses are loaded", tostring(ZeD_MMMods))
            return
        end
        -- (the Mods window itself is not opened in a game; its presses run on a bare stand-in with a color option in it)
        local row = { control = { backgroundColor = { r = 1, g = 1, b = 1, a = 1 } } }
        local w = setmetatable({ _specs = {}, _hits = {} }, { __index = ZeD_MMMods })
        w:openPalette(row, { x = 100, y = 100, w = 100, h = 20 })
        local a = w._palette and w._palette.at
        w:joyDir("down")
        local b = w._palette and w._palette.at
        w:joyDir("right")
        local c = w._palette and w._palette.at
        -- before: the palette had no place of the pad, and the D-pad moved the rows under it
        Q.check(a == 1 and b == 15 and c == 16, "c33-B2 the D-pad walks the palette of a mod's color option", "opened on " .. tostring(a) .. ", down " .. tostring(b) .. ", right " .. tostring(c))
        w:joyA()
        local col = row.control.backgroundColor
        -- before: A pressed the row under the palette, which opened it again: no color was taken
        Q.check(w._palette == nil and math.abs(col.r - 0.6) < 0.01 and col.g == 0 and col.b == 0, "c33-B2 A takes the color under the pad and closes the palette",
            string.format("open %s, color %.1f %.1f %.1f", tostring(w._palette ~= nil), col.r, col.g, col.b))
    end)
end

-- ===================================================================== line 62, c28-S6: the last draw of a frame
local function partLastDraw()
    local order, last, frames, t0 = {}, {}, 0, 0
    local E, w, late, zed
    Q.step(1, function()
        E = ZeD.ErrorBox
        if not (E and E.postDraw and E.lastInLine) then Q.check(false, "c28-S6 set-up: the error notice is loaded", tostring(E)); E = nil; return end
        zed = E.postDraw
        E.postDraw = function() order[#order + 1] = "ZeD"; return zed() end
        late = function() order[#order + 1] = "the late one" end
        S.late = late
        S.zedPost = zed
        Events.OnPostUIDraw.Add(late)
        t0 = getTimestampMs()
    end)
    Q.waitFor(1, 400, function()
        if not E then return true end
        -- (asked before the interface draws: the list is the frame's before)
        if #order > 0 then last = order; order = {} end
        frames = frames + 1
        return frames > 70 and getTimestampMs() - t0 > 700
    end, function()
        if not E then return end
        Events.OnPostUIDraw.Remove(late)
        E.postDraw = zed
        S.late, S.zedPost = nil, nil
        -- before: ZeD went to the end of the line at the start of the game only, so a handler added later drew after its
        -- clip and was cut away: the order was ZeD, the late one
        Q.check(last[1] == "the late one" and last[#last] == "ZeD", "c28-S6 a draw handler added in the middle of a game runs before ZeD's clip", "the order in a frame: " .. table.concat(last, ", "))
    end)
end

-- ===================================================================== line 63, c36-S2: Messages with a long source
local function partMessages()
    local NAME = "QA fx mods"
    local win, y1, s1, b1, idx
    local function card() return win and win._g and win._g.cards and win._g.cards[1] end
    local function copyOf(i) for _, b in ipairs(win and win._g and win._g.btns or {}) do if b.copy and b.idx == i then return b end end return nil end
    Q.step(2, function()
        local MS, W = ZeD.Messages, ZeD.MessagesWindow
        if not (MS and MS.sources and W and W.open) then Q.check(false, "c36-S2 set-up: Messages is loaded", tostring(W)); return end
        local texts, whens = {}, {}
        for i = 1, 30 do texts[i] = "QA line " .. i .. ", a kept message of a mod that is not there"; whens[i] = "now" end
        MS.sources[NAME] = { name = NAME, kind = "err", at = MS.seq, items = { { k = "err", count = 0, firsts = {}, texts = texts, whens = whens, when = "now", read = true } } }
        MS.seq = MS.seq + 1
        S.fakeSource = NAME
        win = W.open(pn, NAME)
    end)
    Q.step(20, function()
        local n = win and win._g and win._g.cards and #win._g.cards or 0
        Q.check(n >= 20 and win._g.contentH > win._g.cardsArea.h, "c36-S2 set-up: the long source is on show and has to be scrolled", n .. " cards")
        S.msgOk = n >= 20
    end)
    -- before: the cards were laid out anew on every draw, each word of the source measured and wrapped again
    S.count(function() return S.msgOk and win or nil end, "buildCards", 60, function(w)
        local every = ZeD.Refresh and ZeD.Refresh.ms(250) or 250
        local most = 2 * S.most(w, every)
        Q.check(w.n <= most and most < w.frames * 2, "c36-S2 an open Messages window lays its cards out a few times a second", S.words(w, most))
    end, nil, true)
    Q.step(1, function()
        if not S.msgOk then return end
        y1, s1 = card().y, win.scroll
        local b = copyOf(win._g.btns[2] and win._g.btns[2].idx)
        b1 = b and b.y or nil
        idx = b and b.idx or nil
        win:onMouseWheel(5)
    end)
    Q.step(3, function()
        if not S.msgOk then return end
        local dy, ds = card().y - y1, win.scroll - s1
        local b = copyOf(idx)
        -- (a guard of the kept layout: its cards and their buttons have to move with the wheel all the same)
        Q.check(ds > 0 and dy == -ds and b ~= nil and b.y - b1 == -ds, "c36-S2 the wheel moves the kept cards and their buttons",
            "scrolled " .. tostring(ds) .. ", the first card moved " .. tostring(dy) .. ", a button " .. tostring(b and b1 and b.y - b1))
        -- Copy, pressed with the mouse. (the clipboard is stood in for: what the player has in it stays)
        local ca = win._g.cardsArea
        local hit = nil
        for _, z in ipairs(win._g.btns) do
            if z.copy and z.idx and z.y > ca.y + 2 and z.y + z.h < ca.y + ca.h - 2 then hit = z; break end
        end
        if not hit then Q.check(false, "c36-S2 set-up: a Copy button is in sight", "none"); S.msgOk = false; return end
        idx = hit.idx
        S.copyWord = hit.label
        local real = Clipboard
        Clipboard = { setClipboard = function(t) S.clip = t end }
        local ok, err = pcall(function()
            local x, y = math.floor(hit.x + hit.w / 2), math.floor(hit.y + hit.h / 2)
            win:onMouseDown(x, y)
            win:onMouseUp(x, y)
        end)
        Clipboard = real
        if not ok then Q.check(false, "c36-S2 set-up: Copy can be pressed", tostring(err)) end
    end)
    Q.step(4, function()
        if not S.msgOk then return end
        local b = copyOf(idx)
        S.copied = b and b.label
    end)
    Q.waitMs(1800)
    Q.step(4, function()
        if not S.msgOk then return end
        local b = copyOf(idx)
        -- (a guard of the kept layout too: the word on the button is a part of it)
        Q.check(S.clip ~= nil and S.copied ~= nil and S.copied ~= S.copyWord and b ~= nil and b.label == S.copyWord, "c36-S2 Copied shows on the pressed button and goes away again",
            tostring(S.copyWord) .. ", then " .. tostring(S.copied) .. ", then " .. tostring(b and b.label) .. ", copied " .. tostring(S.clip and #S.clip or 0) .. " letters")
    end)
    Q.step(1, function() S.closeMessages() end)
end
function S.closeMessages()
    local W, MS = ZeD.MessagesWindow, ZeD.Messages
    local win = W and W.get and W.get(pn)
    if win and win:isReallyVisible() then win:close() end
    if S.fakeSource and MS then
        MS.sources[S.fakeSource] = nil
        MS.seq = MS.seq + 1
        S.fakeSource = nil
    end
end

-- ===================================================================== c47-S4: the belt and the two Minimal mods
local function partBelt()
    -- before: the two options were read through the mod's options object on every drawn frame
    S.count(function()
        local M = S.sup("MinimalSidebar")
        if S.miss("c47-S4 Minimal Sidebar", "MinimalSidebar", M, true) then return nil end
        return M
    end, "enabled", 120, function(w)
        local most = S.most(w, 500)
        Q.check(w.n >= math.floor(w.ms / 1000) and w.n <= most, "c47-S4 Minimal Sidebar's options are read twice a second", S.words(w, most))
    end)
    -- before: five options on every drawn frame (the mod's own reads are not counted, only those inside ZeD's frame)
    S.count(function()
        local spec = nil
        for _, h in ipairs(ZeD.Belt and ZeD.Belt._alphas or {}) do if h.id == "MinimalHotbar" then spec = h.spec end end
        if S.miss("c47-S4 Minimal Hotbar", "MinimalHotbar", spec) then return nil end
        local real = spec.frame
        S.mhSpec, S.mhFrame = spec, real
        spec.frame = function(hud) S.inMh = true; real(hud); S.inMh = false end
        return PZAPI and PZAPI.ModOptions
    end, "getOptions", 120, function(w)
        S.mhSpec.frame = S.mhFrame
        S.mhSpec = nil
        local mine = w.mine or 0
        local most = 5 * S.most(w, 500)
        Q.check(mine >= 5 * math.floor(w.ms / 1000) and mine <= most and most < w.frames * 5, "c47-S4 Minimal Hotbar's options are read twice a second",
            mine .. " reads in " .. w.frames .. " frames (" .. w.ms .. " ms), at most " .. most)
    end, function(w) if S.inMh then w.mine = (w.mine or 0) + 1 end end)
end

-- ===================================================================== line 60, c37-B1: one set of moodles
local function partMoodles()
    local h, n = nil, 0
    local ok
    Q.step(1, function()
        local F = ZeD.MoodleFrameworks
        if S.miss("c37-B1 one set of moodles, in Moodles in Lua's pictures", "moodlesinlua", F) then return end
        h = type(ISMoodlesInLuaHandle) == "table" and type(ISMoodlesInLua) == "table" and ISMoodlesInLua.getBorderTexturePath and ISMoodlesInLuaHandle or nil
        if not h then Q.check(false, "c37-B1 set-up: the mod's own column is there", tostring(ISMoodlesInLuaHandle)); return end
        ok = true
        local st = p:getStats()
        S.stats = { th = st:get(CharacterStat.THIRST), hu = st:get(CharacterStat.HUNGER) }
        p:setGodMod(false)
        st:set(CharacterStat.THIRST, 0.45)
        st:set(CharacterStat.HUNGER, 0.45)
        S.mil = h
        h.getBorderTexturePath = function(...)
            if not S.inLs then n = n + 1 end   -- (not for a moodle of Lifestyle's)
            return ISMoodlesInLua.getBorderTexturePath(...)
        end
    end)
    Q.waitFor(5, 360, function()
        if not ok then return true end
        local L = ZeD.Moodles.getLayer(pn)
        return L ~= nil and L._show == true and L._list ~= nil and #L._list > 0
    end, function(lit)
        if not ok then return end
        ok = Q.check(lit, "c37-B1 set-up: a moodle is lit in ZeD's place", tostring(lit))
    end)
    Q.step(40, function() n = 0 end)
    Q.step(30, function()
        if not ok then return end
        -- before: ZeD drew its own look and the mod's column drew all along beside it, a border read for each moodle on
        -- each frame. (now only ZeD reads one, when a level changes)
        Q.check(ZeD.Moodles.lookShown(pn) == true and n <= 6, "c37-B1 one set of moodles, in Moodles in Lua's pictures",
            "ZeD in the mod's look " .. tostring(ZeD.Moodles.lookShown(pn)) .. ", borders read in 30 frames " .. n)
        S.shot("1_moodles")
    end)
    Q.step(12, function()
        if not ok then return end
        S.back2 = S.back2 or {}
        S.back2.moodles = true
        S.screen("moodles", 2)
    end)
    Q.step(10, function() n = 0 end)
    Q.step(30, function()
        if not ok then return end
        -- (the way back: with the moodles given back to the game the mod's own column has to draw again)
        Q.check(ZeD.Moodles.lookShown(pn) ~= true and n > 0, "c37-B1 the mod's own column comes back when the moodles are the game's",
            "ZeD in the mod's look " .. tostring(ZeD.Moodles.lookShown(pn)) .. ", borders read in 30 frames " .. n)
        S.screen("moodles", 1)
        S.back2.moodles = nil
    end)
    Q.step(2, function() S.moodlesBack() end)
end
function S.moodlesBack()
    if S.mil then S.mil.getBorderTexturePath = nil; S.mil = nil end
    if S.stats then
        local st = p:getStats()
        st:set(CharacterStat.THIRST, S.stats.th)
        st:set(CharacterStat.HUNGER, S.stats.hu)
        S.stats = nil
        p:setGodMod(S.god == true)
    end
end

-- ===================================================================== the Loot tab: the capacity bar, Drop and Loot,
-- Better Folders
local function hitOf(content, id)
    for _, z in ipairs(content and content._hitZones or {}) do if z.id == id then return z end end
    return nil
end

local function partCapacity()
    local C, mine = nil, {}
    Q.waitFor(2, 200, function() return S.tab("loot") end, function() end)
    Q.step(2, function()
        C = S.sup("ContainerCapacityIndicator")
        if S.miss("c45-S1 the capacity bar", "ContainerCapacityIndicator", C, true) then C = nil; return end
        -- (300 containers shown one after the other, as a long walk through houses does it: the mod's mark is drawn for
        -- each of them once, in the strip's own draw)
        S.capN = nil
        ZeD_CharacterWindow.addStripDecorator("fx_mods", function(panel, entry, x, y, w, h, win)
            if S.capN then return end
            S.capN = 0
            for i = 1, 300 do
                mine[i] = ItemContainer.new("fxbox", nil, nil)
                C.decorate(panel, { inventory = mine[i] }, x, y, w, h, win)
            end
            S.capN = 300
        end)
    end)
    Q.waitFor(2, 90, function() return C == nil or S.capN == 300 end, function(ok)
        S.capBack()
        if not C then return end
        local n = 0
        for _ in pairs(C.last) do n = n + 1 end
        -- before: a record of every container was kept for good (300 and more here)
        Q.check(ok and C.last[mine[300]] ~= nil and n <= 256, "c45-S1 the capacity bar's records are swept out", n .. " kept after 300 containers, at most 256, the last one's " .. tostring(C.last[mine[300]] ~= nil))
        mine = {}
    end)
end
function S.capBack()
    local reg = ZeD.StripDecorators and ZeD.StripDecorators.char or {}
    for i = #reg, 1, -1 do if reg[i].id == "fx_mods" then table.remove(reg, i) end end
end

local function partDropLoot()
    local K, floor, inv, nails, most, asks
    Q.step(1, function()
        K = S.sup("KADropnLoot")
        if S.miss("4c8e34627 Drop and Loot", "KADropnLoot", K, true) then K = nil end
        inv = p:getInventory()
        nails = {}
        for i = 1, 5 do nails[i] = S.give("Base.Nails") end
        S.nails = nails
        if not K then return end
        local g = p:getCurrentSquare():AddWorldInventoryItem("Base.Nails", 0.5, 0.5, 0)
        if g then RT.given[#RT.given + 1] = g end
        floor = ZeD_WorldWindow.getFloorContainer(pn)
        if floor then ZeD_WorldWindow.selectContainer(floor, 120, pn) end
    end)
    Q.waitFor(20, 240, function()
        if not K then return true end
        local wc = RT.ww()._mainContent
        local cc = RT.cw()._mainContent
        return floor ~= nil and wc ~= nil and wc._inventory == floor and floor:getItems():size() > 0 and cc._cc ~= nil and cc._inventory == inv
    end, function(ok)
        if not K then return end
        if not Q.check(ok and #nails == 5, "4c8e34627 set-up: his things on one side, the floor with one like them on the other",
            #nails .. " given, the floor holds " .. tostring(floor and floor:getItems():size())) then K = nil; return end
        most, asks = 0, 0
        local real = K.plan
        S.planOf, S.plan = K, real
        K.plan = function(a, src, dest, first)
            local out = real(a, src, dest, first)
            if src == inv and dest == floor then
                asks = asks + 1
                if #out > most then most = #out end
            end
            return out
        end
        RT.cw()._mainContent._cc.frame = -1000   -- (the row is made again at its next draw)
    end)
    Q.step(12, function()
        S.planBack()
        if not K then return end
        -- before: every rebuild of the button row listed all the things the mod would move (5 and more), for a gray only
        Q.check(asks > 0 and most == 1, "4c8e34627 the button's gray asks for the first thing that would move",
            asks .. " asked, the longest answer " .. most)
        -- the button pressed. (the move itself is stood in for: nothing leaves his hands; the mod's own function moves
        -- between two containers, and to the floor ZeD's does)
        local c = RT.cw()._mainContent
        local at, on = nil, nil
        for i, h in ipairs(c._cc.hits or {}) do if h.key == "dnl:transfer" then at, on = i, h.enabled end end
        if not at then Q.check(false, "4c8e34627 set-up: the mod's button is in the row", "no"); return end
        local CT = ZeD.ContainerControls
        local real, got = CT.moveItems, nil
        CT.moveItems = function(_, items) got = items end
        local ok, err = pcall(function()
            local z = hitOf(c, "cc:" .. at)
            if z then c:onMouseDown(z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2)) else CT.press(c, at) end
        end)
        CT.moveItems = real
        local have = 0
        for _, it in ipairs(nails) do for _, g in ipairs(got or {}) do if g == it then have = have + 1 end end end
        -- (a guard: the press still takes all of them, not the first one)
        Q.check(ok and have == 5, "4c8e34627 the button moves every thing of a kind the other side holds",
            have .. " of 5 nails, " .. (got and #got or 0) .. " things in all, live " .. tostring(on) .. (ok and "" or (", " .. tostring(err))))
    end)
end
function S.planBack()
    if S.planOf then S.planOf.plan = S.plan; S.planOf, S.plan = nil, nil end
end

local function partFolders()
    local V, labels, searches, inside, w
    Q.step(2, function()
        V = S.sup("VIF_DualRender_B42")
        if S.miss("c49-S4 Better Folders", "VIF_DualRender_B42", V, true) then V = nil; return end
        S.folderOf = V
        S.folder = V.change(p, VIFState.createFolder, "QA shelf")
        if not S.folder then Q.check(false, "c49-S4 set-up: the mod makes a folder", tostring(S.folder)); V = nil; return end
        V.change(p, VIFState.setTypeRule, "Base.Nails", S.folder)
        local c = RT.cw()._mainContent
        S.sort = { col = c._sortCol, asc = c._sortAsc }
        c._sortCol, c._sortAsc = "cat", true
        -- (1.2 plays a resting list back from its tape and asks for nothing: here it draws for real)
        if ZeD.DrawTape then ZeD.DrawTape.off = true end
    end)
    Q.step(40, function()
        if not V then return end
        local G = ZeD.ContainerGroups
        local real = G.label
        labels, searches, inside = 0, 0, false
        S.label = real
        G.label = function(key)
            if type(key) ~= "string" or key:sub(1, 4) ~= "vif:" then return real(key) end
            labels = labels + 1
            inside = true
            local a = real(key)
            inside = false
            return a
        end
        w = S.watch(VIFState, "getController", function() if inside then searches = searches + 1 end end)
    end)
    Q.step(60, function()
        if V then
            S.unwatch(w)
            -- before: each heading of a folder on each frame took the mod's own search for the character (as many
            -- searches as headings)
            Q.check(labels >= 30 and searches <= 3, "c49-S4 a folder's heading is drawn from its kept name", labels .. " headings in 60 frames, " .. searches .. " searches for them")
        end
        S.folderBack()
    end)
end
function S.folderBack()
    if S.label then ZeD.ContainerGroups.label = S.label; S.label = nil end
    if ZeD.DrawTape then ZeD.DrawTape.off = false end
    if S.folder then S.folderOf.change(p, VIFState.deleteFolder, S.folder); S.folder = nil end
    local c = RT.cw() and RT.cw()._mainContent
    if S.sort and c then c._sortCol, c._sortAsc = S.sort.col, S.sort.asc; S.sort = nil end
end

-- ===================================================================== the Equip, Skills and traits tabs
local function partEquip()
    local B
    Q.step(1, function()
        B = S.sup("ArmorMakesSenseBurden")
        if S.miss("c45-S3 the burden fold", "ArmorMakesSense", B, true) then B = nil; return end
        S.burden = B
        S.burdenWas = B.openFor[pn]
        B.openFor[pn] = true
    end)
    Q.waitFor(2, 300, function() return B == nil or S.tab("equip") end, function() end)
    Q.step(40, function()
        if not B then return end
        local w = RT.cw()
        local fold = false
        for _, z in ipairs(w._amsBurden and w._amsBurden.zones or {}) do if z.id == "fold" then fold = true end end
        if not Q.check(fold and B.on(), "c45-S3 set-up: the open burden fold is drawn on the Equip tab", "tab " .. tostring(w._activeTab) .. ", the mod's view " .. tostring(B.on()) .. ", fold " .. tostring(fold)) then S.burdenBack(); B = nil end
    end)
    -- before: the open fold's rows were made anew on every frame (and once more for its height)
    S.count(function() return B end, "rows", 120, function(w)
        local most = S.most(w, 1000)
        Q.check(w.n >= math.floor(w.ms / 2000) and w.n <= most, "c45-S3 the burden fold's rows are made once a second", S.words(w, most))
        S.burdenBack()
    end)
end
function S.burdenBack()
    if S.burden then S.burden.openFor[pn] = S.burdenWas; S.burden = nil end
end

local function partSkills()
    local C, by = nil, {}
    Q.step(1, function()
        C = S.sup("Clear_SkillSheet")
        if S.miss("c45-S2 the skill sheet's tags", "Clear_SkillSheet", C, true) then C = nil end
    end)
    Q.waitFor(2, 300, function() return C == nil or S.tab("skills") end, function(ok)
        if C and not Q.check(ok, "c45-S2 set-up: the Skills tab opens", tostring(RT.cw()._activeTab)) then C = nil end
    end)
    Q.step(20, function() end)
    -- before: every row in view asked for its tag on every frame, some guarded calls into the game each
    S.count(function() return C end, "gain", 90, function(w)
        local most, rows, over, top = S.most(w, 500), 0, 0, 0
        for _, n in pairs(by) do
            rows = rows + 1
            if n > most then over = over + 1 end
            if n > top then top = n end
        end
        -- (one row may ask more often: the one the pointer rests on also has its card)
        Q.check(rows >= 3 and over <= 1, "c45-S2 a skill's tag is worked out twice a second", rows .. " skills asked in " .. w.frames .. " frames (" .. w.ms .. " ms), the most for one " .. top .. ", at most " .. most .. ", over it " .. over)
    end, function(_, _, perk) by[perk] = (by[perk] or 0) + 1 end)
end

local function partTraits()
    local T, st, y0
    local perFrame, frameMost, total, other, wLevel, wState = 0, 0, 0, 0, nil, nil
    Q.step(1, function()
        T = S.sup("traitsAsSkills")
        if S.miss("c49 the traits page", "traitsAsSkills", T, true) then T = nil end
    end)
    Q.waitFor(2, 300, function() return T == nil or S.tab("traits") end, function(ok)
        if T and not Q.check(ok, "c49-B1 set-up: the traits tab opens", tostring(RT.cw()._activeTab)) then T = nil end
    end)
    Q.waitFor(20, 200, function()
        if not T then return true end
        st = RT.cw()._tas
        return st ~= nil and st.visitStart == false and st.rows ~= nil and #st.rows > 0 and st.walk == nil and st.only ~= nil and #st.only == 2
    end, function(ok)
        if not T then return end
        if not Q.check(ok and st.scroll.visible == true, "c49-B1 set-up: the ladders are read and the page scrolls", tostring(st and st.rows and #st.rows) .. " ladders") then T = nil; return end
        S.tas = { sup = T, st = st, only = T.only, sel = st.sel, closed = {} }
        for k, v in pairs(T.closed or {}) do S.tas.closed[k] = v end
        T.only = false
        st.scroll:setScrollPos(0)
    end)
    -- the ladders, counted per frame over two readings (each thirty frames and the walk's own)
    Q.step(10, function()
        if not T then return end
        wLevel = S.watch(TASSpectrumSystem, "getLevelInfo", function(_, who) perFrame = perFrame + 1; if who ~= p then other = other + 1 end end)
        wState = S.watch(TAS.ClientState, "get")
    end)
    Q.waitFor(1, 240, function()
        if not T then return true end
        if perFrame > frameMost then frameMost = perFrame end
        total = total + perFrame
        perFrame = 0
        wLevel.frames = wLevel.frames + 1
        return wLevel.frames > 100
    end, function()
        if not T then return end
        S.unwatch(wLevel)
        S.unwatch(wState)
        -- before: every ladder of the mod (some forty) was read in one frame of each thirty
        local few = math.ceil(#st.rows / 15) + 1
        Q.check(total >= 10 and frameMost <= few and few < #st.rows, "c49-S5 the ladders are read a few a frame", total .. " read in " .. wLevel.frames .. " frames, at most " .. frameMost .. " in one (" .. few .. " may be), " .. #st.rows .. " ladders")
        -- before: the mod's own store was asked, which answers for player one whoever asks (the second half of split view
        -- cannot be seen with one player: here only that ZeD asks for the character of the window)
        Q.check(wState.n == 0 and other == 0 and total > 0, "c49-B3 each ladder is asked for the window's own character", wState.n .. " asked of the mod's store, " .. other .. " for another character")
    end)
    -- the radio pair scrolled out of sight
    Q.step(4, function()
        if not T then return end
        y0 = { x = st.only[2].x + math.floor(st.only[2].w / 2), y = st.only[2].y + math.floor(st.only[2].h / 2), h = st.only[2].h }
        st.scroll:setScrollPos(1)
    end)
    Q.step(5, function()
        if not T then return end
        local gone = st.off > y0.h * 2
        RT.cw()._drawerPanel:onMouseDown(y0.x, y0.y)
        if RT.cw()._drawerPanel.onMouseUp then RT.cw()._drawerPanel:onMouseUp(y0.x, y0.y) end
        -- before: the two buttons kept their last place, and a press there on the row now under the pointer switched the
        -- list to Only yours
        Q.check(gone and T.only == false, "c49-B1 the two buttons scrolled out of sight take no press", "scrolled " .. tostring(st.off) .. ", only yours " .. tostring(T.only))
        T.only = false
        st.scroll:setScrollPos(0)
    end)
    Q.step(5, function()
        if not T then return end
        local b = st.only[2]
        RT.cw()._drawerPanel:onMouseDown(b.x + math.floor(b.w / 2), b.y + math.floor(b.h / 2))
        if RT.cw()._drawerPanel.onMouseUp then RT.cw()._drawerPanel:onMouseUp(b.x + math.floor(b.w / 2), b.y + math.floor(b.h / 2)) end
        -- (a guard: in sight they still answer)
        Q.check(T.only == true, "c49-B1 in sight the second button answers", "only yours " .. tostring(T.only))
        S.traitsBack()
    end)
end
function S.traitsBack()
    local k = S.tas
    if not k then return end
    S.tas = nil
    k.sup.only = k.only
    k.st.sel = k.sel
    if k.sup.closed then
        for c in pairs(k.sup.closed) do k.sup.closed[c] = nil end
        for c, v in pairs(k.closed) do k.sup.closed[c] = v end
    end
    k.st.scroll:setScrollPos(0)
end

-- ===================================================================== SPN's Appearance tab
local function partAppearance()
    local N, FS, D, st
    local wF, wD, tile
    local function mod(name) local ok, m = pcall(require, name); return ok and type(m) == "table" and m or nil end
    Q.step(1, function()
        N = S.sup("SPNCC")
        if S.miss("c48 the Appearance tab", "SPNCC", N, true) then N = nil; return end
        FS, D = mod("CharacterCustomisation/FaceManager_Shared"), mod("CharacterCustomisation/SPNCC_Data")
        if not Q.check(S.spnData and FS ~= nil and D ~= nil and FS._zedHooked == true, "c48-S4 set-up: the mod has its data on him and ZeD has its opener",
            "data " .. tostring(S.spnData) .. ", files " .. tostring(FS ~= nil and D ~= nil) .. ", opener " .. tostring(FS and FS._zedHooked)) then N = nil end
    end)
    Q.waitFor(2, 400, function() return N == nil or S.tab("appearance") end, function(ok)
        if N and not Q.check(ok, "c48-S4 set-up: the Appearance tab opens", tostring(RT.cw()._activeTab)) then N = nil end
    end)
    Q.step(40, function()
        if not N then return end
        st = RT.cw()._spncc
        -- (what Save writes on him is put back at the end)
        S.spn = { sup = N, view = N.view, data = {} }
        for k, v in pairs(p:getModData().SPNCharCustom) do S.spn.data[k] = v end
        N.view = "grid"
    end)
    -- before: the faces and the details were listed anew every half second, a table, its words and a picture for each
    Q.step(12, function()
        if not N then return end
        wF = S.watch(D, "GetFacesForCharacter")
        wD = S.watch(D, "GetBodyDetailsForCharacter")
    end)
    Q.step(130, function()
        if not N then return end
        S.unwatch(wF)
        S.unwatch(wD)
        Q.check(st ~= nil and st.faces ~= nil and #st.faces > 0 and wF.n <= 1 and wD.n <= 1, "c48-S4 the faces and details are listed when the tab opens, not again and again",
            wF.n .. " and " .. wD.n .. " times in 130 frames, " .. tostring(st and st.faces and #st.faces) .. " faces, " .. tostring(st and st.dets and #st.dets) .. " details")
    end)
    -- the pointer over a face's picture and off it again
    Q.step(1, function()
        if not N then return end
        for _, m in ipairs(st.pool or {}) do if m._tile and m:isVisible() then tile = m; break end end
        if not tile then Q.check(false, "c48-B5 set-up: a face's picture is in sight", #(st.pool or {}) .. " pictures"); return end
        tile:onMouseMove(0, 0)
        S.hoverWas = st.hover == tile._tile
    end)
    Q.step(6, function()
        if not (N and tile) then return end
        tile:onMouseMoveOutside(0, 0)
        -- before: the picture it left was looked for by its tile, a new table on every frame: never found, so the big
        -- figure kept that face
        Q.check(S.hoverWas and (st.hover == nil or (st.hoverOn ~= nil and st.hoverOn ~= tile)), "c48-B5 the pointer off a picture lets the big figure go back", "over it " .. tostring(S.hoverWas) .. ", after it " .. tostring(st.hover ~= nil))
    end)
    -- Shave pressed, then called off
    local razor, grown, at
    local function headRow() for _, e in ipairs(st and st.els or {}) do if e.item and e.item.kind == "groom" and e.item.key == "head" then return e end end return nil end
    Q.step(1, function()
        if not N then return end
        razor = S.give("Base.Razor")
        local d = p:getModData().SPNCharCustom
        S.spn.shave = true
        grown = d.stubbleHead
        d.stubbleHead = true
        st.tick = 999   -- (reads the razor at the next draw, not up to half a second on)
        at = 1.1
        S.hands = { p:getPrimaryHandItem(), p:getSecondaryHandItem() }
    end)
    -- (the row is near the foot of the page: scrolled to from the bottom up)
    Q.waitFor(3, 200, function()
        if not N then return true end
        local e, v = headRow(), st.view
        if e and v and st.razor and e.y + e.item.btn.y > v.y + 2 and e.y + e.item.btn.y + e.item.btn.h < v.y + v.h - 2 then return true end
        S.poll = (S.poll or 0) + 1
        if S.poll % 4 == 0 and at > 0.05 then at = at - 0.1; st.scroll:setScrollPos(math.max(0, at)) end
        return false
    end, function(ok)
        if not N then return end
        if not ok then
            Q.check(false, "c48-B4 set-up: the head's Shave button is in sight", "razor " .. tostring(st.razor) .. ", row " .. tostring(headRow() ~= nil))
        else
            local e = headRow()
            RT.cw()._drawerPanel:onMouseDown(e.item.btn.x + 3, e.y + e.item.btn.y + 3)
            S.shaved = st.shaving == "head" and not S.idle()
            ISTimedActionQueue.clear(p)
            Q.check(S.shaved, "c48-B4 set-up: Shave puts the mod's action in his queue", "shaving " .. tostring(st.shaving) .. ", queue empty " .. tostring(S.idle()))
        end
    end)
    Q.step(8, function()
        if not N then return end
        if S.shaved then
            -- before: a shave called off kept the row on "shaving", its button gone, until the stubble was shaved another way
            Q.check(st.shaving == nil and p:getModData().SPNCharCustom.stubbleHead == true and headRow() ~= nil, "c48-B4 a shave called off leaves the Shave button",
                "shaving " .. tostring(st.shaving) .. ", the button there " .. tostring(headRow() ~= nil))
        end
        p:getModData().SPNCharCustom.stubbleHead = grown
        S.spn.shave = nil
        st.shaving = nil
        st.scroll:setScrollPos(0)
        S.handsBack()
    end)
    -- the first look of an old save: paused, on this tab. once with the mouse, once with the controller
    local function saveBtn() for _, b in ipairs(st and st.btns or {}) do if b.act == "save" then return b end end return nil end
    local function firstLook() return N ~= nil and S.lookOk == true end
    for _, by in ipairs({ "mouse", "controller" }) do
        local pad = by == "controller"
        Q.step(6, function()
            if not N then return end
            S.lookOk = nil
            FS.OpenCharacterCustomisationWindow(p, true)
        end)
        Q.waitFor(12, 120, function() return N == nil or (S.tab("appearance") and saveBtn() ~= nil and saveBtn().on == true) end, function(ok)
            if not N then return end
            S.lookOk = Q.check(ok and N.first == true and isGamePaused(), "line 66 set-up: the first look opens the Appearance tab with the game paused (" .. by .. ")",
                "first " .. tostring(N.first) .. ", paused " .. tostring(isGamePaused()) .. ", tab " .. tostring(RT.cw()._activeTab))
        end)
        Q.step(4, function()
            if not firstLook() then return end
            if pad then S.padOn(RT.cw()); return end
            local PL = ZeD.PausedLook
            local page, list = PL and PL._glass, PL and PL._glassList
            S.veil = page ~= nil and page:isVisible()
            S.shot("2_first_look")
            -- before: the veil of a paused game lay over the page too
            Q.check(not S.veil and list ~= nil and list:isVisible(), "line 66 paused, no veil lies over the page, and the item list keeps its own",
                "page " .. tostring(S.veil) .. ", list " .. tostring(list ~= nil and list:isVisible()))
        end)
        Q.step(8, function()
            if not firstLook() then return end
            local w, b = RT.cw(), saveBtn()
            if pad then
                S.landed = RT.focus().focusWhere(w, "charTabContent", function(e) return e.id == "spn:save" end) ~= nil
                RT.pad("A", true)
                RT.padDown(Joypad.AButton, w)
            elseif not S.veil and b then
                -- (the veil lies over the drawer and takes every press while it shows: then none reaches Save)
                local x, y = b.x + math.floor(b.w / 2), b.y + math.floor(b.h / 2)
                w._drawerPanel:onMouseDown(x, y)
                if w._drawerPanel.onMouseUp then w._drawerPanel:onMouseUp(x, y) end
            end
        end)
        if pad then
            Q.step(5, function() if firstLook() then RT.pad("A", false) end end)
            Q.step(5, function() RT.pad("A", nil) end)
        end
        Q.step(5, function()
            if not firstLook() then return end
            if pad then
                -- before: the controller's A was held back on that window while paused
                Q.check(S.landed and N.first == false and not isGamePaused(), "line 49 Save answers under the pause and lets the game run (controller)",
                    "on Save " .. tostring(S.landed) .. ", first " .. tostring(N.first) .. ", paused " .. tostring(isGamePaused()))
                S.padOff()
            else
                -- before: the veil took the press: Save did nothing and the game stayed paused
                Q.check(N.first == false and not isGamePaused(), "line 49 Save answers under the pause and lets the game run (mouse)", "first " .. tostring(N.first) .. ", paused " .. tostring(isGamePaused()))
            end
            N.first = false
            ZEDQA_SPEED(1)
        end)
    end
    Q.step(8, function() S.padAuto() end)
    -- the windows given back to the game: the mod's own window has to come
    Q.step(4, function()
        if not N then return end
        S.back2 = S.back2 or {}
        S.back2.windows = true
        S.screen("windows", 2)
    end)
    Q.step(10, function()
        if not N then return end
        S.spnPanel = FS.OpenCharacterCustomisationWindow(p, false)
    end)
    Q.step(12, function()
        if not N then return end
        local g = S.spnPanel
        -- before: only safe mode as a whole was asked, so with the Windows screen alone given back nothing opened at all
        Q.check(g ~= nil and g:isReallyVisible(), "c48-B2 with the windows given back to the game the mod's own window opens", tostring(g and g:isReallyVisible()))
        S.windowsBack()
    end)
    Q.step(30, function() S.spnBack() end)
end
-- the controller's mode held on (none is plugged in here), then let go of by way of the mouse's
function S.padOn(w)
    local md = p:getModData().ZeD_Gamepad
    S.padLock = { was = md and md.inputModeLock }
    ZeD.Input.Detector.setLockedMode("gamepad")
    RT.focus().claimFocus(w)
end
function S.padOff()
    if not S.padLock then return end
    RT.pad("A", nil)
    RT.focus().releaseFocus(pn)
    ZeD.Input.Detector.setLockedMode("kbm")
end
function S.padAuto()
    if not S.padLock then return end
    local was = S.padLock.was
    S.padLock = nil
    ZeD.Input.Detector.setLockedMode((was == "kbm" or was == "gamepad") and was or nil)
end
function S.handsBack()
    if not S.hands then return end
    p:setPrimaryHandItem(S.hands[1])
    p:setSecondaryHandItem(S.hands[2])
    S.hands = nil
end
function S.windowsBack()
    if S.spnPanel then S.spnPanel:close(); S.spnPanel = nil end
    if S.back2 and S.back2.windows then
        S.screen("windows", 1)
        S.back2.windows = nil
    end
    ZEDQA_SPEED(1)
    S.pair()
end
function S.spnBack()
    local k = S.spn
    if not k then return end
    S.spn = nil
    k.sup.first = false
    k.sup.view = k.view
    local d = p:getModData().SPNCharCustom
    if d then
        for n in pairs(d) do if k.data[n] == nil then d[n] = nil end end
        for n, v in pairs(k.data) do d[n] = v end
    end
    local st = RT.cw() and RT.cw()._spncc
    if st then st.face, st.savedKey, st.previewKey, st.hover = nil, nil, nil, nil end
end

-- ===================================================================== the Coroner's lines on a card
-- one thing picked in the Loot tab, so its card opens; nil puts the card away
function S.card(item)
    local w = RT.cw()
    local c = w and w._mainContent
    if not (c and w._updateDrawer) then return false end
    local sel = {}
    if item then sel[item] = true end
    c._selectedItems = sel
    c._lastClickedItem = item
    w._updateDrawer(c)
    S.carded = item ~= nil
    return true
end

local function partCoroner()
    local K, pills
    Q.waitFor(2, 300, function() return S.tab("loot") end, function() end)
    Q.step(2, function()
        local C = S.sup("Coroner")
        if S.miss("c48-S1 the Coroner's lines", "thecoroner", C and C.Cards, true) then return end
        K = C.Cards
        pills = S.give("Base.PillsBeta")
    end)
    -- before: every open card, of any thing, asked the mod for its lines on each frame
    S.count(function()
        if K then S.card(pills) end
        return K
    end, "lines", 90, function(w)
        local most, win = S.most(w, 500), RT.cw()
        Q.check(win._drawerItem == pills and w.n >= 1 and w.n <= most and most < w.frames, "c48-S1 the Coroner's lines are read twice a second while a card is open",
            S.words(w, most) .. ", card open " .. tostring(win._drawerItem == pills))
        S.card(nil)
    end)
end

-- ===================================================================== a gas mask; This Is Your Life's journal
-- something put on; what it pushes off him comes back with S.unwear
function S.wear(ft)
    local it = S.give(ft)
    if not it then return nil end
    local on = p:getWornItems()
    S.worn = { it = it, list = {} }
    for i = 0, on:size() - 1 do
        local x = on:get(i)
        S.worn.list[#S.worn.list + 1] = { x:getLocation(), x:getItem() }
    end
    p:setWornItem(it:getBodyLocation(), it)
    triggerEvent("OnClothingUpdated", p)
    return it
end
function S.unwear()
    local k = S.worn
    if not k then return end
    S.worn = nil
    p:removeWornItem(k.it)
    for _, x in ipairs(k.list) do
        if p:getWornItem(x[1]) ~= x[2] then p:setWornItem(x[1], x[2]) end
    end
    triggerEvent("OnClothingUpdated", p)
end
function S.journalBack()
    local J = ZeD.TIYLJournal
    if J and J.isBookOpen and J.isBookOpen(pn) then J.closeBook(pn) end
end

local function partJournal()
    local J, M, bk, mask, fig
    local NAMES = { "lifeOf", "milestonesOf", "healthEventsOf", "diaryOf" }
    local reads = {}
    -- the journal opened a first time, bare-faced
    Q.step(4, function()
        J = ZeD.TIYLJournal
        if S.miss("c48-B6 the life journal", "ThisIsYourLife", J and J.openBook and J or nil, true) then J = nil; return end
        J.openBook(pn)
    end)
    Q.step(20, function()
        if not J then return end
        bk = J.books[pn]
        local up = J.isBookOpen(pn)
        local shown = up and bk.page == 1 and bk.figure ~= nil and bk.figure:getIsVisible()
        J.closeBook(pn)
        if not Q.check(shown, "c48-B6 set-up: the life journal opens on its first page with his figure", "open " .. tostring(up) .. ", page " .. tostring(bk and bk.page)) then J = nil end
    end)
    -- a gas mask put on in between
    Q.step(4, function()
        M = S.sup("MaskFilterIndicator")
        if S.miss("c47-B1 the gas mask's box", "MaskFilterIndicator", M, true) then M = nil end
        if J or M then mask = S.wear("Base.Hat_GasMask") end
    end)
    Q.step(50, function()
        if not M then return end
        local one, two = M.state(p, 0), M.state(p, 1)
        -- before: the number was not read, so the second player's belt got a box as well, and its menu took off the first
        -- player's mask. (the box on a second belt itself needs split view)
        Q.check(mask ~= nil and one ~= nil and one.item == mask and two == nil, "c47-B1 the gas mask's box is the first player's only",
            "the first player's " .. tostring(one ~= nil) .. ", the second's " .. tostring(two ~= nil))
    end)
    -- the journal a second time
    Q.step(1, function()
        if not J then return end
        fig = S.watch(bk.figure, "setCharacter", nil, true)
        reads[1] = S.watch(J, NAMES[1])
        J.openBook(pn)
    end)
    for i = 1, 4 do
        Q.waitFor(1, 240, function()
            if not J then return true end
            reads[i].frames = reads[i].frames + 1
            return reads[i].frames > 60
        end, function()
            if not J then return end
            S.unwatch(reads[i])
            reads[i].page = bk.page
            if i == 1 then
                S.unwatch(fig)
                -- before: the figure copied his clothes once, at the first opening of a session, and kept them
                Q.check(fig.n == 1, "c48-B6 the journal's figure is dressed again at each opening", fig.n .. " times at the second opening, now in a gas mask")
                S.shot("3_journal")
            end
        end)
        if i < 4 then
            -- the next page, by its tab
            Q.step(i == 1 and 8 or 1, function()
                if not J then return end
                local t = bk._tabs and bk._tabs[i + 1]
                reads[i + 1] = S.watch(J, NAMES[i + 1])
                if t then
                    local x, y = math.floor(t.x + t.w / 2), math.floor(t.y + t.h / 2)
                    bk:onMouseDown(x, y)
                    bk:onMouseUp(x, y)
                end
            end)
        end
    end
    Q.step(1, function()
        if not J then return end
        local ok, words = true, {}
        for i, r in ipairs(reads) do
            local most = S.most(r, 500)
            if r.page ~= i or r.n < 1 or r.n > most or most >= r.frames then ok = false end
            words[#words + 1] = "page " .. tostring(r.page) .. " " .. r.n .. " of " .. most
        end
        -- before: each page asked the mod for all of it on every frame, the milestones counted again with it
        Q.check(ok, "c48-S3 an open page of the journal reads the mod twice a second", table.concat(words, ", ") .. ", in 61 frames each")
    end)
    Q.step(1, function()
        if not J then return end
        local core, held, asked, let = getCore(), 0, 0, ""
        for _, id in ipairs({ "PAUSE", "NORMAL_SPEED", "FAST_FORWARD_X1", "FAST_FORWARD_X2", "FAST_FORWARD_X3" }) do
            local key = core:getKey(KeybindId[id])
            if key > 0 then
                asked = asked + 1
                if bk:isKeyConsumed(key) then held = held + 1 else let = let .. " " .. id end
            end
        end
        local other = bk:isKeyConsumed(core:getKey(KeybindId.FORWARD))
        -- before: the book held Escape only, so a speed key ran the game on behind the pages. (asked as the game asks it;
        -- a key itself cannot be pressed from here)
        Q.check(asked > 0 and held == asked and not other, "b6a6c61b0 the open journal holds the keys of the game's speed", held .. " of " .. asked .. " held" .. (let ~= "" and (", not" .. let) or "") .. ", the key to walk held " .. tostring(other))
    end)
    Q.step(2, function()
        if not J then return end
        bk:onJoypadDown(Joypad.Start, JoypadState.players and JoypadState.players[pn + 1])
        -- before: Start was given to the game, which answered it with Play while the book stayed open
        Q.check(not J.isBookOpen(pn) and not isGamePaused(), "b6a6c61b0 the controller's Start closes the journal, and the game runs", "open " .. tostring(J.isBookOpen(pn)) .. ", paused " .. tostring(isGamePaused()))
        S.journalBack()
    end)
    Q.step(4, function() S.unwear(); ZEDQA_SPEED(1) end)
end

-- ===================================================================== Lifestyle: Hobbies: the playlists, a note
local function partLifestyle()
    local PL, L, w, note
    Q.step(2, function()
        PL = S.sup("LifestylePlaylist")
        if S.miss("c46-S1 Lifestyle's playlists", "LifestyleHobbies", PL, true) then PL = nil; return end
        w = S.watch(PL, "songs")
        S.playlist = PL.open(p)
    end)
    Q.step(90, function()
        if not PL then return end
        S.unwatch(w)
        local win = S.playlist
        -- before: the list of songs was put together and sorted anew on every frame the window was open
        Q.check(win ~= nil and win:isReallyVisible() and w.n >= 1 and w.n <= 3, "c46-S1 the playlist window puts its songs together once", w.n .. " times in 90 frames, open " .. tostring(win ~= nil and win:isReallyVisible()))
        S.playlistBack()
    end)
    Q.step(6, function()
        L = S.sup("Lifestyle")
        if S.miss("c46-B2 Lifestyle's own note", "LifestyleHobbies", L, true) then L = nil; return end
        if not (LSUIScale and LSUIScale.active and LSUIScale.active()) then
            Q.skip("c46-B2 Lifestyle's own note", "the mod sizes its note only with a large font (the game's font size 3 and up)")
            L = nil
            return
        end
        -- (ZeD keeps the mod's notes in Messages: here the mod's own is let through, as with Messages' pop-ups allowed)
        if LSNoteMng.NotePanel then LSNoteMng.NotePanel:destroy() end
        S.lsCatch = { sup = L, fn = L.catching }
        L.catching = function() return false end
        local core = getCore()
        LSNoteMng.addToQueue(core:getScreenWidth() - 400, math.floor(core:getScreenHeight() / 5) - 50, 300, 50,
            { p, "Your Music skill is now level 3, and this is a note of the mod", false, "media/ui/guitaracoustic_icon.png", 20, false, false, false, { 6, 10, 30 } })
        note = LSNoteMng.NotePanel
        S.lsNote = note
    end)
    Q.step(15, function()
        if not L then return end
        local clear, W = true, ZeD.Watch and ZeD.Watch.getInstance and ZeD.Watch.getInstance()
        if note and W and W:getIsVisible() and W:getHeight() > 0 and not W._belt then
            local wx = W:getAbsoluteX()
            if note:getX() < wx + W:getWidth() and note:getX() + note:getWidth() > wx then clear = note:getY() >= W:getAbsoluteY() + W:getHeight() end
        end
        -- before: ZeD gave the note its own type, which the mod then drew at its full baked size: lines over lines, cut
        -- off by the note's edge, and the note grew back up over ZeD's watch
        Q.check(note ~= nil and note:isReallyVisible() and note.font == UIFont.NewSmall and clear, "c46-B2 with a large font Lifestyle's own note keeps its type and its size",
            "shown " .. tostring(note ~= nil and note:isReallyVisible()) .. ", its type " .. tostring(note and note.font) .. ", clear of the watch " .. tostring(clear))
        S.shot("4_note")
    end)
    Q.step(3, function() S.noteBack() end)
end
function S.playlistBack()
    if S.playlist then S.playlist:cancel(); S.playlist = nil end
end
function S.noteBack()
    if S.lsCatch then S.lsCatch.sup.catching = S.lsCatch.fn; S.lsCatch = nil end
    if S.lsNote then
        if LSNoteMng.NotePanel == S.lsNote then S.lsNote:destroy() end
        S.lsNote = nil
    end
end

-- ===================================================================== Draw On The Map on a paper map
-- fn run with the pointer at at.x, at.y of the map mp and the left button as at.down says (the real pointer cannot be
-- moved); put back in the same frame. True when fn ran without an error, else false and the error
function S.onMap(mp, at, fn)
    local real = isMouseButtonDown
    isMouseButtonDown = function(b)
        if b == 0 then return at.down == true end
        return real(b)
    end
    mp.getMouseX = function() return at.x end
    mp.getMouseY = function() return at.y end
    local ok, err = pcall(fn)
    isMouseButtonDown = real
    mp.getMouseX, mp.getMouseY = nil, nil
    return ok, err
end

local function partPaper()
    local D, paper, win, mp, content, api, w
    local x1, y1, x2, y2   -- the line's two ends on the ground: the map may move under them when its tools' row opens
    local at = { x = 0, y = 0, down = false }
    local function to(k)
        local wx, wy = x1 + (x2 - x1) * k, y1 + (y2 - y1) * k
        at.x, at.y = mp.mapAPI:worldToUIX(wx, wy), mp.mapAPI:worldToUIY(wx, wy)
    end
    local function down() at.down = true; content:onMouseDown(mp:getX() + at.x, mp:getY() + at.y) end
    local function up() at.down = false; content:onMouseUp(mp:getX() + at.x, mp:getY() + at.y) end
    -- the eraser held from one place on the line to another (it rubs on every drawn frame of the map)
    local function rub(a, b)
        to(a)
        down()
        for i = 0, 12 do to(a + (b - a) * i / 12); D.X.drawMap(mp, win) end
    end
    local function err(ok, e) return ok and "" or (", stopped: " .. tostring(e)) end
    Q.step(4, function()
        D = S.sup("DRAW_ON_MAP")
        if S.miss("c11-B2 a line on a paper map", "DRAW_ON_MAP", D, true) then D = nil; return end
        S.give("Base.RedPen")
        S.give("Base.Eraser")
        paper = S.give("Base.MuldraughMap")
        ISInventoryPaneContextMenu.onCheckMap(paper, pn)
    end)
    Q.waitFor(2, 600, function()
        if not D then return true end
        win = RT.ww()
        return win ~= nil and win._mapPopout ~= nil and win._mapPaperItem == paper and win._worldMapPanel ~= nil and win._worldMapPanel._paperViewSet == true
    end, function() end)
    Q.step(45, function()
        if not D then return end
        mp = win and win._worldMapPanel
        content = win and win._mapPopout and win._mapPopout._contentPanel
        api = mp and ZeD.MapNotes.panelAPI(mp)
        local ok = content ~= nil and mp ~= nil and mp._paperItem == paper and api ~= nil and type(ZeD.MapNotes.sync) == "function"
        if not Q.check(ok, "c11-B2 set-up: a paper map lies open in ZeD's window", "window " .. tostring(content ~= nil) .. ", the paper on it " .. tostring(mp ~= nil and mp._paperItem == paper)
            .. ", its marks " .. tostring(api ~= nil) .. ", a way to send them " .. tostring(ZeD.MapNotes.sync ~= nil)) then D = nil; return end
        -- (near enough to rub: the game's hit test passes over any mark under 10 px on the screen, here and in the mod's
        -- own window, and the thinnest line has marks of 16 px at a sixth of their size)
        local z = mp.mapAPI:getZoomF()
        for _ = 1, 40 do
            if mp.mapAPI:getWorldScale() >= 6 then break end
            z = z + 0.25
            mp.mapAPI:setZoom(z)
        end
    end)
    Q.step(30, function()
        if not D then return end
        local mw, mh = mp:getWidth(), mp:getHeight()
        x1, y1 = mp.mapAPI:uiToWorldX(mw * 0.3, mh * 0.4), mp.mapAPI:uiToWorldY(mw * 0.3, mh * 0.4)
        x2, y2 = mp.mapAPI:uiToWorldX(mw * 0.6, mh * 0.5), mp.mapAPI:uiToWorldY(mw * 0.6, mh * 0.5)
        w = S.watch(ZeD.MapNotes, "sync")
        D.arm(win, "line")
    end)
    -- a line: down, pulled, let go over the map
    Q.step(12, function()
        if not D then return end
        local was, now = api:getSymbolCount(), 0
        local ok, e = S.onMap(mp, at, function()
            to(0)
            down()
            to(1)
            content:onMouseMove(1, 1)
            up()
            now = api:getSymbolCount()
        end)
        -- before: a paper map's drawn lines were never sent: on a server they were gone with the next word about the map
        Q.check(ok and now - was >= 10 and w.n == 1, "c11-B2 a line drawn on a paper map is sent once, when it is let go", (now - was) .. " marks laid, sent " .. w.n .. " times" .. err(ok, e))
        D.arm(win, "erase")
    end)
    -- (some frames for the map to lay out the new marks: the eraser asks what lies under it)
    Q.step(12, function()
        if not D then return end
        local was, now, sent = api:getSymbolCount(), 0, w.n
        local ok, e = S.onMap(mp, at, function()
            rub(0, 0.3)
            up()
            now = api:getSymbolCount()
        end)
        -- before: as above
        Q.check(ok and was - now > 0 and w.n - sent == 1, "c11-B2 what the eraser took off a paper map is sent once, when it is let go", (was - now) .. " marks taken, sent " .. (w.n - sent) .. " times" .. err(ok, e))
    end)
    Q.step(12, function()
        if not D then return end
        local was, now, sent = api:getSymbolCount(), 0, w.n
        local ok, e = S.onMap(mp, at, function()
            rub(0.5, 0.8)
            -- let go over a window that lies on the map: the map does not hear it, only its next frame sees the button up;
            -- then the pointer comes back over the map
            at.down = false
            D.X.drawMap(mp, win)
            content:onMouseMove(1, 0)
            now = api:getSymbolCount()
        end)
        -- (open: that frame ends the rubbing without sending. Alone in a game sending does nothing, so the call is counted)
        Q.check(ok and was - now > 0 and w.n - sent >= 1, "glue-2 what the eraser took is sent too when it is let go over another window", (was - now) .. " marks taken, sent " .. (w.n - sent) .. " times" .. err(ok, e))
        S.unwatch(w)
    end)
    Q.step(4, function()
        if D then D.X.putDown(win); D.state(win).open = false end
        S.paperBack()
    end)
end
function S.paperBack()
    local win = RT.ww()
    if win and win._mapPopout then ZeD.MapsTab.closePopout(win, true) end
end

-- ===================================================================== line 71, c01-B2: Check zone, two of one name
local function partZones()
    local AT, AP = ZeD.AnimalsTab, ZeD.AnimalsAlertPoller
    local NAME = "QA pen"
    local z1, z2
    Q.step(4, function()
        if not (AnimalContextMenu and AnimalContextMenu.onCheckZone and AT and AT.getState and AT.navigate and AP and AP.getSummaryOf and AP.refreshCache) then
            Q.check(false, "c01-B2 set-up: Check zone and the Animals tab are there", tostring(AP and AP.getSummaryOf))
            return
        end
        local x, y = math.floor(p:getX()) + 6, math.floor(p:getY()) + 6
        S.zones = { DesignationZoneAnimal.new(NAME, x, y, 0, x + 3, y + 3, true), DesignationZoneAnimal.new(NAME, x + 8, y, 0, x + 11, y + 3, true) }
        z1, z2 = S.zones[1], S.zones[2]
        AnimalContextMenu.onCheckZone(z2, p)
    end)
    Q.step(30, function()
        if not z2 then return end
        local st = AT.getState(RT.ww())
        AP.refreshCache(pn)
        local a, b = AP.getSummaryOf(z1, pn), AP.getSummaryOf(z2, pn)
        if not Q.check(a ~= nil and b ~= nil and a.key ~= b.key, "c01-B2 set-up: ZeD lists both zones, each with a page of its own", tostring(a and a.key) .. ", " .. tostring(b and b.key)) then return end
        -- before: Check zone opened the page by the zone's name, so the second of two alike showed the first one's.
        -- (1.2 only for now: the stable line's Check zone still goes by the name)
        Q.check(RT.ww()._activeTab == "animals" and st.view == "zone" and st.zoneName == b.key, "line 71 c01-B2 Check zone on the second of two zones of one name opens the second's page",
            "tab " .. tostring(RT.ww()._activeTab) .. ", view " .. tostring(st.view) .. ", page " .. tostring(st.zoneName) .. ", the second's is " .. tostring(b.key))
    end)
    Q.step(4, function() S.zonesBack() end)
end
function S.zonesBack()
    if not S.zones then return end
    local w = RT.ww()
    if w then ZeD.AnimalsTab.navigate(w, "overview") end
    for _, z in ipairs(S.zones) do DesignationZoneAnimal.removeZone(z, true) end
    S.zones = nil
    ZeD.AnimalsAlertPoller.refreshCache(pn)
end

-- ===================================================================== line 68: The Shortcut's slots
local function partShortcut()
    local on, craft, build, slot = false, nil, nil, nil
    local function state(kind)
        local w = RT.ww()
        return w and w[kind == "build" and "_buildState" or "_craftState"] or nil
    end
    -- the first and the last recipe of a tab's list, once it stands
    local function ends(kind)
        local st = state(kind)
        local l = st and not st.filterDirty and st.filteredCache or {}
        local a, b = l[1] and l[1].entry, l[#l] and l[#l].entry
        if a and b and a.recipe and b.recipe and a.name ~= b.name then return { a, b, n = #l } end
        return nil
    end
    -- a tab of the World window opened, every recipe of it asked for (as the band's Show list does)
    local function gather(kind, take)
        Q.waitFor(6, 900, function()
            if not on then return true end
            if not RT.worldTab(kind) then return false end
            local st = state(kind)
            if not st then return false end
            if not S.show then S.show = { st = st, show = st.show, all = st.showAll }; ZeD.CraftingCore.setShow(st, "all"); return false end
            return ends(kind) ~= nil
        end, function()
            if not on then return end
            local got = ends(kind)
            take(got)
            S.showBack()
            if not got then on = Q.check(false, "line 68 set-up: the " .. kind .. " tab lists its recipes", tostring(state(kind) and #(state(kind).filteredCache or {}))) end
        end)
    end
    local function seen(kind, name)
        local w, st = RT.ww(), state(kind)
        return w._activeTab == kind and w._drawerOpen == true and st ~= nil and st.selected == name,
            "tab " .. tostring(w._activeTab) .. (w._drawerOpen and "" or " folded") .. ", card " .. tostring(st and st.selected) .. ", asked " .. tostring(name)
    end
    Q.step(4, function()
        local N = type(TS_MenuNavigation) == "table" and TS_MenuNavigation or nil
        if S.miss("line 68 The Shortcut's slots", "TheShortcut", N and N._zedOpen) then return end
        on = Q.check(ShortcutRecipeSlot ~= nil and ShortcutBuildSlot ~= nil and Shortcut ~= nil and Shortcut.getActualSlotSize ~= nil and not ZeD.Safe.on(),
            "line 68 set-up: the mod's slots are there", tostring(ShortcutRecipeSlot) .. ", " .. tostring(ShortcutBuildSlot))
    end)
    gather("build", function(l) build = l end)
    gather("craft", function(l) craft = l end)
    Q.waitFor(4, 60, function() return not on or RT.worldTab("loot") end, function() end)
    Q.step(20, function()
        if not on then return end
        -- (a slot of the mod's own bar, held here and not on it: what is on the player's bar stays)
        slot = ShortcutRecipeSlot:new(0, 0, 40, 40, 1)
        slot.recipe = craft[1].recipe
        slot:onRightMouseUp(5, 5)
    end)
    Q.step(40, function()
        if not on then return end
        local ok, words = seen("craft", craft[1].name)
        -- before: the mod looked for the game's crafting window, found none and stopped: the tab came up with no recipe
        Q.check(ok, "line 68 a right-click on a recipe's slot opens the Craft tab on that recipe", words)
        slot.recipe = craft[2].recipe
        slot:onRightMouseUp(5, 5)
    end)
    Q.step(40, function()
        if not on then return end
        local ok, words = seen("craft", craft[2].name)
        -- before: the mod's press was the plain crafting key's, and on a tab that was up already it folded the tab
        Q.check(ok, "line 68 a second slot with the tab up keeps it open and turns to its recipe", words)
        slot = ShortcutBuildSlot:new(0, 0, 40, 40, 1)
        slot.building = build[2].recipe
        slot:onRightMouseUp(5, 5)
    end)
    Q.step(40, function()
        if not on then return end
        local ok, words = seen("build", build[2].name)
        -- before: as the first
        Q.check(ok, "line 68 a right-click on a building's slot opens the Build tab on it", words)
    end)
    Q.step(4, function()
        S.showBack()
        for _, kind in ipairs({ "craft", "build" }) do
            local st = on and state(kind)
            if st and st.selected then ZeD.CraftingCore.closeCraft(st) end
        end
        if on then RT.worldTab("loot") end
    end)
end
function S.showBack()
    local k = S.show
    if not k then return end
    S.show = nil
    k.st.show, k.st.showAll, k.st.filterDirty = k.show, k.all, true
end

-- ===================================================================== line 58, c39-B1: the seat window and More Car Features
function S.stand(x, y, z)
    p:setX(x); p:setY(y); p:setZ(z)
    p:setLastX(x); p:setLastY(y); p:setLastZ(z)
end
-- the seat window on the screen: the cabin (the Immersive style) or the plain window
function S.seatWin()
    local T = ZeD.Seats
    local a = T and T.getPopout and T.getPopout(pn) or nil
    if a and a:isReallyVisible() then return a end
    a = T and T.get and T.get(pn) or nil
    if a and a:isReallyVisible() then return a end
    return nil
end

local function partSeats()
    local on = false
    Q.step(2, function()
        local T = ZeD.Seats
        if S.miss("c39-B1 More Car Features' presses in the seat window", "WayMoreCars", T and T.modPress) then return end
        on = Q.check(ISVehicleSeatUI ~= nil and MoreCarFeatures ~= nil and MoreCarFeatures.canEnterExitTrunk ~= nil and ISVehicleMenu.onEnterTrunk ~= nil,
            "c39-B1 set-up: the mod's seat window and its way in by the trunk are there", tostring(MoreCarFeatures and MoreCarFeatures.canEnterExitTrunk))
        if not on then return end
        S.home = { p:getX(), p:getY(), p:getZ() }
        ZEDQA_CAR_WAIT("Base.Van", "fx_mods", function(v) S.car = v end, function(why) S.carWhy = tostring(why) end)
    end)
    Q.waitFor(2, 1500, function() return not on or S.car ~= nil or S.carWhy ~= nil end, function()
        if not on then return end
        if not S.car then on = Q.check(false, "c39-B1 set-up: a van stands by", S.carWhy or "none in time"); return end
        -- (beside it: the seat window closes six tiles away)
        S.stand(S.car:getX() + 2.5, S.car:getY(), 0)
    end)
    Q.step(20, function() if on then ZeD.Seats.toggle(p, S.car) end end)
    Q.step(20, function()
        if not on then return end
        local w, T, M = S.seatWin(), ZeD.Seats, MoreCarFeatures.canEnterExitTrunk
        if not Q.check(w ~= nil, "c39-B1 set-up: the seat window is up beside the van", tostring(w)) then return end
        -- (the way in by the trunk is only counted: he stays outside. the mod knows a car's trunk after its first use, so
        -- the van is written on its list for these presses)
        local car = S.car:getScriptName()
        local was, enter, press = M[car], ISVehicleMenu.onEnterTrunk, T.modPress
        local trunk, took = 0, {}
        M[car] = was or { trunkPart = "TruckBed" }
        ISVehicleMenu.onEnterTrunk = function() trunk = trunk + 1 end
        T.modPress = function(self, name, arg)
            local r = press(self, name, arg)
            took[#took + 1] = tostring(r)
            return r
        end
        local byY, byKey = 0, 0
        local ok, err = pcall(function()
            for _ = 1, 3 do w:onJoypadDown(Joypad.YButton) end
            byY = trunk
            w:onKeyRelease(Keyboard.KEY_1 + S.car:getMaxPassengers())
            byKey = trunk - byY
        end)
        M[car], ISVehicleMenu.onEnterTrunk, T.modPress = was, enter, press
        -- before: the game's own part of the press looked in a list ZeD's window did not have and stopped there, so the
        -- mod's part never ran (0 of 3)
        Q.check(ok and byY == 3, "line 58 c39-B1 the controller's Y in the seat window goes to the mod's trunk each time", byY .. " of 3, taken " .. table.concat(took, " ") .. (ok and "" or (", stopped: " .. tostring(err))))
        -- before: after three such presses the window handed the mod nothing more, its number keys neither
        Q.check(ok and byKey == 1, "c39-B1 the number past the last seat still goes to the mod after that", byKey .. " of 1")
    end)
    Q.step(2, function() if on then S.carBack() end end)
end
function S.carBack()
    local w = S.seatWin()
    if w then w:close() end
    if S.car then ZEDQA_CAR_AWAY(S.car); S.car = nil end
    if S.home then S.stand(S.home[1], S.home[2], S.home[3]); S.home = nil end
end

-- ===================================================================== line 59, c39-S2: a mod's button in the left column
local function partColumn()
    local on, eq = false, nil
    local function boxed()
        for _, b in ipairs(eq and eq._zedHiddenBtns or {}) do if b == eq.farmingZoneBtn then return true end end
        return false
    end
    Q.step(4, function()
        if S.miss("c39-S2 Farming Zone's button in the left column", "FarmingZone", ZeD.SideButtons) then return end
        local old = getPlayerData(pn).equipped
        -- (a new character gets a new column; so does a change of the column's size, which is what is asked for here)
        old.sidebarSizeOption = -1
        old:checkSidebarSizeOption()
        eq = getPlayerData(pn).equipped
        on = Q.check(eq ~= nil and eq ~= old and eq.farmingZoneBtn ~= nil and ZeD.SideButtons.on == true, "c39-S2 set-up: a new column with the mod's button on it, looked at by ZeD",
            "new " .. tostring(eq ~= old) .. ", button " .. tostring(eq and eq.farmingZoneBtn ~= nil) .. ", looked at " .. tostring(ZeD.SideButtons.on))
    end)
    Q.waitFor(20, 500, function() return not on or not eq.farmingZoneBtn:getIsVisible() end, function() end)
    Q.step(20, function()
        if not on then return end
        -- before: the belt took the button off the new column before the column's list of what ZeD hid was made, and
        -- left it out of that list
        Q.check(not eq.farmingZoneBtn:getIsVisible() and boxed(), "c39-S2 a mod's button on a new column moves to the belt and is kept for the way back",
            "in the column " .. tostring(eq.farmingZoneBtn:getIsVisible()) .. ", kept " .. tostring(boxed()))
        S.back2 = S.back2 or {}
        S.back2.belt = true
        S.screen("belt", 2)
    end)
    Q.step(15, function()
        if not on then return end
        -- before: with the belt given back to the game the mod's button came back nowhere
        Q.check(eq.farmingZoneBtn:getIsVisible(), "line 59 c39-S2 with the belt given back to the game the mod's button is in the left column again", "shown " .. tostring(eq.farmingZoneBtn:getIsVisible()))
        S.screen("belt", 1)
        S.back2.belt = nil
    end)
    Q.step(20, function() end)
end

-- ===================================================================== in order
partSetUp()
partOptions()
partLastDraw()
partMessages()
partBelt()
partMoodles()
partCapacity()
partDropLoot()
partFolders()
partEquip()
partSkills()
partTraits()
partAppearance()
partCoroner()
partJournal()
partLifestyle()
partPaper()
partZones()
partShortcut()
partSeats()
partColumn()

-- ===================================================================== put back
-- (each part has put its own things back; this is for a run that stopped in the middle of one. a step of its own for
-- each, so one that fails says so and keeps the others from nothing)
Q.mark()
function S.standInsBack()
    for _, w in ipairs(S.open) do S.unwatch(w) end
    if S.late then Events.OnPostUIDraw.Remove(S.late); S.late = nil end
    if S.zedPost then ZeD.ErrorBox.postDraw = S.zedPost; S.zedPost = nil end
    if S.mhSpec then S.mhSpec.frame = S.mhFrame; S.mhSpec = nil end
end
function S.screensBack()
    for name, away in pairs(S.back2 or {}) do if away then S.screen(name, 1) end end
    S.back2 = nil
end
function S.cardBack() if S.carded then S.card(nil) end end
for _, name in ipairs({ "standInsBack", "screensBack", "padOff", "closeMessages", "moodlesBack", "capBack", "planBack", "folderBack",
    "burdenBack", "traitsBack", "handsBack", "windowsBack", "spnBack", "cardBack", "journalBack", "unwear", "playlistBack",
    "noteBack", "showBack", "paperBack", "zonesBack", "carBack" }) do
    Q.step(1, function() S[name]() end)
end
Q.step(10, function()
    S.padAuto()
    ZEDQA_SPEED(1)
    p:setGodMod(S.god ~= false)
    S.pair()
    -- (ZeD draws the moodles again by now: the mod's own function comes back)
    if S.lsBkg then LSgetMoodleBkg = S.lsBkg; S.lsBkg = nil end
end)
Q.step(20, function() if S.snap then ZEDQA_LAYOUT_BACK(S.snap, "fx_mods") end end)
Q.start()
