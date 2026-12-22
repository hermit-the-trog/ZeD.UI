-- ZeDUI/tools/qa/faults_compat_sim.lua  (Dec 22 2026, QA's hunt): the faults mended in ZeD's support for other mods,
-- with no game running. Each part plays the case the hunt wrote down, then the ordinary case beside it.
--   With a copy from before the fixes beside this one (../base, or the path given) each part runs on its files too: the
--   fault must show there (GONE) and the ordinary case must be as it is now (CHK). With none, only this copy is played.
--   Each file's own sim builds the stand-ins it needs, so they are used here: sim(title, name, extra) runs that sim's text
--   with these lines added before its last ones, its own output put away (as speed_compat_sim.lua does). Traits As Skills
--   and Lifestyle's DJ deck have small stand-ins below. No mod's own code runs.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/faults_compat_sim.lua [the top of an older copy]
-- It prints FAIL lines and a last line "faults_compat_sim: N checks, M failed", and exits 1 if any failed.

local HERE = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]faults_compat_sim%.lua$", "")
if HERE == "" then HERE = "./" end
local OLD = arg and arg[1] or (HERE .. "../base/")
if not OLD:find("[/\\]$") then OLD = OLD .. "/" end
local MS = "42/media/lua/client/ZeD/ModSupport/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function noop() end
local function jlist(t) return { size = function() return #t end, get = function(_, i) return t[i + 1] end } end

local realOpen, realLoadstring = io.open, loadstring
local function slurp(path)
    local f = realOpen(path, "rb")
    if not f then return nil end
    local s = f:read("*a")
    f:close()
    return (s:gsub("\r\n", "\n"))
end
local was = slurp(OLD .. MS .. "traitsAsSkills.lua")
if was and was:find("c49-B2", 1, true) then was = nil end   -- (that copy has the fixes: nothing to show there)
if not was then OLD = nil; print("(no copy from before the fixes: only this one is played)") end

-- A set of globals of its own, its file calls looking under root: the sims' own globals stay out of each other's way.
local function world(root)
    local env = setmetatable({}, { __index = _G })
    for k, v in pairs(_G) do env[k] = v end
    env._G = env
    local function at(p)
        if p:find("^42/") or p:find("^ZeDUI/") then return root .. p end
        return p
    end
    env.loadstring = function(s, n) local f, e = realLoadstring(s, n); if f then setfenv(f, env) end; return f, e end
    env.loadfile = function(p)
        local s = slurp(at(p))
        if not s then return nil, "no file " .. p end
        return env.loadstring(s, "@" .. p)
    end
    env.dofile = function(p) return assert(env.loadfile(p))() end
    env.io = setmetatable({ open = function(p, m) return realOpen(at(p), m) end, write = noop }, { __index = io })
    env.os = setmetatable({ exit = noop }, { __index = os })
    env.print = noop
    return env
end

-- what a part says: CHK is so in both copies, GONE only in this one (the fault shows in the older)
local function tellers(old)
    local tail = old and " (the older copy)" or ""
    return function(n, ok, d) check(n .. tail, ok, d) end,
        function(n, ok, d) if old then check(n .. ": the fault shows in the older copy", not ok, d) else check(n, ok, d) end end
end
local function both(title, run)
    print("-- " .. title)
    run(HERE, false)
    if OLD then run(OLD, true) end
end
-- after: the sim's text up to the line that holds these words (none: up to its closing lines)
local function sim(title, name, extra, after)
    both(title, function(root, old)
        local src = assert(slurp(HERE .. "ZeDUI/tools/qa/" .. name .. ".lua"), name)
        local lines, at = {}, nil
        for l in (src .. "\n"):gmatch("(.-)\n") do lines[#lines + 1] = l end
        for i = #lines, 1, -1 do
            if after then
                if lines[i]:find(after, 1, true) then at = i + 1; break end
            elseif lines[i]:find("^print%(") or lines[i]:find("^say%(") or lines[i]:find("^print = out") then at = i; break end
        end
        assert(at, "the end of " .. name)
        local env = world(root)
        env.arg = { [0] = root .. "ZeDUI/tools/qa/" .. name .. ".lua" }
        env.CHK, env.GONE = tellers(old)
        local fn, e = realLoadstring(table.concat(lines, "\n", 1, at - 1) .. "\ndo\n" .. extra .. "\nend\n", "=" .. name .. " with faults_compat_sim's lines")
        assert(fn, e)
        setfenv(fn, env)
        local ok, err = pcall(fn)
        check(name .. (old and " (the older copy)" or "") .. ": runs", ok, err)
    end)
end

-- ---------------------------------------------------------------------------
both("Traits As Skills' tab: the mod's bad data, the radio buttons, each player's levels (c49-B2, c49-B1, c49-B3)", function(root, old)
    local CHK, GONE = tellers(old)
    local env = world(root)
    local COLOR = { r = 0.5, g = 0.5, b = 0.5, a = 1 }
    local soft = { __index = function() return noop end }
    local A = setmetatable({ wrapText = function(t) return { tostring(t) } end, truncateText = function(t) return t end, radioSize = function() return 12 end,
        fillBarMinW = function() return 10 end, mouseIn = function() return false end }, soft)
    local faults, said = 0, {}
    env.require = noop
    env.print = function(s) said[#said + 1] = tostring(s) end
    env.getActivatedMods = function() return jlist({ "traitsAsSkills" }) end
    env.getText = function(k) return k end
    env.getTextOrNull = function() return nil end
    env.getModInfoByID = function() return nil end
    env.isClient = function() return false end
    env.Events = setmetatable({}, { __index = function() return { Add = noop, Remove = noop } end })
    env.CharacterTraitDefinition = { getCharacterTraitDefinition = function() return nil end }
    env.ZeD_ScrollbarState = { new = function() return { scrollPos = 0, width = 12, setScrollPos = function(s, v) s.scrollPos = v end, setBarSize = noop, draw = noop } end }
    env.ZeD = {
        T = setmetatable({ px = function(n) return n end, sp = setmetatable({ scrollbarW = 16, afterGroove = 4, rowGap = 2 }, { __index = function() return 4 end }),
            fontF1 = 1, fontF2 = 2, fontF3 = 3, fontF4 = 4, fontF5 = 5, fillBarH = 10, inputH = 22, selectionA = 0.3 }, { __index = function() return COLOR end }),
        TM = { getFontHeight = function() return 14 end, MeasureStringX = function(_, _, s) return #tostring(s) * 6 end },
        tr = function(k, ...) local o = { k }; for _, v in ipairs({ ... }) do o[#o + 1] = tostring(v) end; return table.concat(o, ":") end,
        textCase = function(s) return s end, uiSound = noop, Atoms = A,
        logOnce = function() faults = faults + 1 end,        -- (the real one counts each call toward safe mode)
        Molecules = setmetatable({ getTabHeaderH = function() return 30 end }, soft),
        Focus = setmetatable({ mark = function() return false end }, soft),
        Help = { set = noop },
        HairBeard = { hoverCard = noop },
    }
    env.ZeD_CharacterWindow = setmetatable({}, soft)
    env.dofile(MS .. "TraitsTab.lua")
    local registry = {}
    for i = 1, 30 do
        registry["L" .. i] = { id = "L" .. i, source = "xp", cat = "other", name = string.format("Ladder %02d", i),
            bands = { { min = 0, max = 2 }, { min = 3, max = 7 }, { min = 8 } } }
    end
    -- (the mod's: its ClientState.get asks for player one's, its system for the player given)
    env.getSpecificPlayer = function(n) return n == 0 and "one" or nil end
    local LEVEL = { one = 4, two = 9 }
    env.TASSpectrumSystem = { getLevelInfo = function(p) return { base = LEVEL[type(p) == "table" and p.who or p], netXP = 0 } end }
    env.TAS = {
        XP = { actions = {} },
        Spectrum = { registry = registry, getDisplayName = function(d) return d.name end, getCategory = function(d) return d.cat end,
            getXpForLevel = function() return 100 end, getLevelInfo = function(_, base) return base, 50, 100 end },
        ClientState = { request = noop, get = function(id) return env.TASSpectrumSystem.getLevelInfo(env.getSpecificPlayer(0), id) end },
        Trait = { get = function(t) return t end },
    }
    env.dofile(MS .. "traitsAsSkills.lua")
    local S = env.ZeD.ModSupport.traitsAsSkills
    local function person(who, pn)
        local md = {}
        return { who = who, getModData = function() return md end, hasTrait = function() return false end, getPlayerNum = function() return pn end }
    end
    local mouse, texts = { -1, -1 }, {}
    local panel = setmetatable({ drawText = function(_, t) texts[#texts + 1] = tostring(t) end,
        getMouseX = function() return mouse[1] end, getMouseY = function() return mouse[2] end, getWidth = function() return 600 end, getHeight = function() return 500 end }, soft)
    local win = { _playerObj = person("one", 0), playerNum = 0 }
    -- a frame as the window draws it: a tab that throws is a fault of that frame (ZeD_CharacterWindow.lua)
    local function frame()
        texts = {}
        local ok, err = pcall(S.render, panel, win, 0, 0, 600, 500)
        if not ok then env.ZeD.logOnce("tab traits", err) end
        return table.concat(texts, "|")
    end
    local PICK = "UI_ZeD_TAS_Pick"
    local text = frame()
    CHK("ladders: drawn, no row picked", text:find("Ladder 01", 1, true) ~= nil and text:find(PICK, 1, true) ~= nil and faults == 0, faults)
    local st = win._tas
    local function press(id)
        for _, z in ipairs(st.zones) do
            if z.item.row and z.item.row.id == id then S.onClick(win, z.x + 40, z.y + 5); return true end
        end
        return false
    end
    CHK("ladders: a row is pressed", press("L1"))
    text = frame()
    CHK("ladders: its details", st.sel == "L1" and text:find(PICK, 1, true) == nil and text:find("UI_ZeD_TAS_KProgress", 1, true) ~= nil)
    -- c49-B2: an entry the mod's words cannot be made of
    env.TAS.XP.actions.L2 = { good = { { action = "x", min = {}, max = {} } } }
    frame()
    CHK("ladders: the bad row is pressed", press("L2"))
    said = {}
    for _ = 1, 240 do text = frame() end
    GONE("ladders: two seconds on a bad row count nothing toward safe mode", faults == 0, faults)
    GONE("ladders: the bad row's place says to pick one", text:find(PICK, 1, true) ~= nil)
    if not old then CHK("ladders: said once in the console", #said == 1 and said[1]:find("L2", 1, true) ~= nil, #said) end
    CHK("ladders: the rows are still drawn", text:find("Ladder 01", 1, true) ~= nil)
    press("L1")
    text = frame()
    CHK("ladders: and a good row's details come back", text:find("UI_ZeD_TAS_KProgress", 1, true) ~= nil)
    -- the mod's own tables gone under it
    faults = 0
    local keep = env.TAS.ClientState
    env.TAS.ClientState = nil
    for _ = 1, 240 do text = frame() end
    GONE("ladders: the mod's state gone counts nothing", faults == 0, faults)
    GONE("ladders: the last rows stay", text:find("Ladder 01", 1, true) ~= nil)
    env.TAS.ClientState = keep
    local rows = st.rows
    for _ = 1, 80 do frame() end
    CHK("ladders: and are read again once it is back", st.rows ~= rows and #st.rows == 30, #st.rows)
    -- c49-B1: the radio buttons, clicked, then scrolled away and clicked where they were
    st.scroll.scrollPos = 0
    frame()
    local o = st.only[2]
    local ox, oy = o.x + 3, o.y + 3
    S.onClick(win, ox, oy)
    CHK("ladders: With a trait is pressed where it shows", S.only == true)
    S.onClick(win, st.only[1].x + 3, oy)
    CHK("ladders: and All again", S.only == false)
    frame()
    local off = 85
    local maxOff = st.L.h - (500 - 30 - math.min(218, math.floor(470 / 2)))
    st.scroll.scrollPos = (off + 0.5) / maxOff
    frame()
    CHK("ladders: the list is down past the buttons", st.off == off, st.off)
    local under
    for _, z in ipairs(st.zones) do if z.item.row and ox >= z.x and ox < z.x + z.w and oy >= z.y and oy < z.y + z.h then under = z.item.row.id end end
    st.sel = "L9"
    S.onClick(win, ox, oy)
    GONE("ladders: scrolled away they take no click", S.only == false and st.scroll.scrollPos > 0)
    GONE("ladders: the row under the pointer does", under ~= nil and st.sel == under, tostring(st.sel) .. " " .. tostring(under))
    S.only = false
    st.scroll.scrollPos = (15 + 0.5) / maxOff
    frame()
    S.onClick(win, ox, st.sy - 3)
    GONE("ladders: half under the header, that half takes no click", st.off == 15 and S.only == false, st.off)
    S.onClick(win, ox, st.sy + 3)
    CHK("ladders: and the half that shows does", S.only == true)
    S.only = false
    st.scroll.scrollPos = 0
    frame()
    local stops = 0
    for _, e in ipairs(S.buildFocusables(win)) do if e.id == "tas:only" then stops = stops + 1 end end
    CHK("ladders: the controller still has its stop", stops == 1)
    -- c49-B3: the second player's own levels
    CHK("ladders: the first player's level", st.byId.L1.level == 4, st.byId.L1.level)
    win = { _playerObj = person("two", 1), playerNum = 1 }
    frame()
    GONE("ladders: the second player's own level", win._tas.byId.L1.level == 9, win._tas.byId.L1.level)
    env.isClient = function() return true end
    env.TAS.ClientState.get = function() return { base = 6, netXP = 0 } end
    win = { _playerObj = person("one", 0), playerNum = 0 }
    frame()
    CHK("ladders: on a server, what the server sent", win._tas.byId.L1.level == 6, win._tas.byId.L1.level)
    -- c49-B2: another mod's rows on the tab (TraitsTab.lua)
    env.isClient = function() return false end
    local TT = env.ZeD.TraitsTab
    TT.addSource("good", { owns = function(id) return id == "g" end, counts = function() return 1, 0, 1 end, layout = function(_, _, _, y) return y + 7 end,
        drawItem = function() return "g" end, drawDetail = noop })
    TT.addSource("bad", { owns = function(id) return id == "b" end, counts = function() return 1, 0, 1 end, layout = function() error("x") end,
        drawItem = function() error("x") end, drawDetail = function() error("x") end })
    faults, said = 0, {}
    local y, hid, hid2
    for _ = 1, 100 do
        y = TT.layout(win, { items = {} }, 0, 10, 100, "", false)
        hid = TT.drawItem(panel, win, { src = TT.sources[1] }, 0)
        hid2 = TT.drawItem(panel, win, { src = TT.sources[2] }, 0)
        TT.drawDetail(panel, win, "b", 0, 0, 1, 1)
    end
    CHK("other mods' rows: a good one is laid out and drawn", y == 17 and hid == "g" and hid2 == nil)
    GONE("other mods' rows: a bad one counts nothing toward safe mode", faults == 0, faults)
    if not old then CHK("other mods' rows: said once a place", #said == 3, #said) end
end)

-- ---------------------------------------------------------------------------
both("Evolving Traits World's own tab: the same radio buttons (c49-B1's twin)", function(root, old)
    local CHK, GONE = tellers(old)
    local env = world(root)
    local COLOR = { r = 0.5, g = 0.5, b = 0.5, a = 1 }
    local soft = { __index = function() return noop end }
    env.require = noop                                      -- (the mod's own files are not there: the rows are given below)
    env.getActivatedMods = function() return jlist({ "EvolvingTraitsWorld" }) end
    env.getText = function(k) return k end
    env.getTextOrNull = function() return nil end
    env.getModInfoByID = function() return nil end
    env.getTimestampMs = function() return 5000 end
    env.Events = setmetatable({}, { __index = function() return { Add = noop, Remove = noop } end })
    env.ZeD_ScrollbarState = { new = function() return { scrollPos = 0, width = 12, setScrollPos = function(s, v) s.scrollPos = v end, setBarSize = noop, draw = noop } end }
    env.ZeD = {
        T = setmetatable({ px = function(n) return n end, sp = setmetatable({ scrollbarW = 16, afterGroove = 4, rowGap = 2 }, { __index = function() return 4 end }),
            fontF1 = 1, fontF2 = 2, fontF3 = 3, fontF4 = 4, fontF5 = 5, fillBarH = 10, inputH = 22, selectionA = 0.3 }, { __index = function() return COLOR end }),
        TM = { getFontHeight = function() return 14 end, MeasureStringX = function(_, _, s) return #tostring(s) * 6 end },
        tr = function(k) return k end, textCase = function(s) return s end, uiSound = noop,
        Atoms = setmetatable({ wrapText = function(s) return { tostring(s) } end, truncateText = function(s) return s end, radioSize = function() return 12 end,
            fillBarMinW = function() return 10 end, mouseIn = function() return false end }, soft),
        Molecules = setmetatable({ getTabHeaderH = function() return 30 end }, soft),
        Focus = setmetatable({ mark = function() return false end }, soft),
        Help = { set = noop },
    }
    env.ZeD_CharacterWindow = setmetatable({}, soft)
    env.dofile(MS .. "TraitsTab.lua")
    env.dofile(MS .. "EvolvingTraitsWorld.lua")
    local S = env.ZeD.ModSupport.EvolvingTraitsWorld
    local panel = setmetatable({ getMouseX = function() return -1 end, getMouseY = function() return -1 end, getWidth = function() return 600 end, getHeight = function() return 500 end }, soft)
    local win = { _playerObj = {}, playerNum = 0 }
    local function frame() S.render(panel, win, 0, 0, 600, 500) end
    frame()
    local rows, byId = {}, {}
    for i = 1, 30 do
        local r = { id = "etw:" .. i, name = "Row " .. i, cat = "vitals", kind = "chance", note = "1 in 9", now = {}, all = {}, marks = {}, value = 0, fill = 0, desc = "" }
        rows[i] = r; byId[r.id] = r
    end
    win._etw.rows, win._etw.byId, win._etw.broken = rows, byId, false   -- (read at 5000 ms: not read again while the clock stands)
    frame()
    local hs = win._etwHost
    local ox, oy = hs.only[2].x + 3, hs.only[2].y + 3
    S.onClick(win, ox, oy)
    CHK("world: With a trait is pressed where it shows", S.only == true)
    S.onClick(win, hs.only[1].x + 3, oy)
    CHK("world: and All again", S.only == false)
    frame()
    local maxOff = hs.L.h - (500 - 30 - 218)
    hs.scroll.scrollPos = (85 + 0.5) / maxOff
    frame()
    local under
    for _, z in ipairs(hs.zones) do if z.item.row and ox >= z.x and ox < z.x + z.w and oy >= z.y and oy < z.y + z.h then under = z.item.row.id end end
    S.onClick(win, ox, oy)
    GONE("world: scrolled away they take no click", hs.off == 85 and S.only == false and hs.scroll.scrollPos > 0, hs.off)
    GONE("world: the row under the pointer does", under ~= nil and hs.sel == under, tostring(hs.sel) .. " " .. tostring(under))
    S.only = false
    hs.scroll.scrollPos = 0
    frame()
    local stops = 0
    for _, e in ipairs(S.buildFocusables(win)) do if e.id == "etw:only" then stops = stops + 1 end end
    CHK("world: the controller still has its stop", stops == 1)
end)

-- ---------------------------------------------------------------------------
sim("Lifestyle's note with a large font (c46-B2)", "lifestyle_sim", [[
    -- (the mod's own scale stood in for: its attach grows the note about its middle)
    local big = true
    LSUIScale = { active = function() return big end }
    watch._belt = false
    watch.getAbsoluteX = function() return 1080 end
    local function modNote()
        local o = { x = 880, y = 110, width = 300, height = 50, font = "NewSmall" }
        function o:getX() return self.x end
        function o:getY() return self.y end
        function o:getWidth() return self.width end
        function o:setY(v) self.y = v end
        function o:initialise()
            if big then self.lsS = 1.22; self.x, self.y = self.x - 33, self.y - 6; self.width, self.height = 366, 61 end
        end
        return o
    end
    local o = modNote()
    LS.fitNote(o, 880, 110, 300, 50, { nil, "short" })
    o:initialise()
    GONE("note: the mod's own type, which it scales itself", o.font == "NewSmall", o.font)
    GONE("note: clear of the watch once it has its size", o.y == 160, o.y)
    CHK("note: its size is the mod's", o.width == 366 and o.height == 61, o.width)
    watch.getAbsoluteX = function() return 1500 end
    local c = modNote()
    LS.fitNote(c, 880, 110, 300, 50, { nil, "short" })
    c:initialise()
    CHK("note: with no watch over it, where the mod put it", c.y == 104, c.y)
    big = false
    watch.getAbsoluteX = function() return 1080 end
    local n = modNote()
    LS.fitNote(n, 880, 110, 300, 50, { nil, "short" })
    n:initialise()
    CHK("note: at a small font ZeD's type and place, as before", n.font == "F5" and n.y == 160 and n.width == 300, n.y)
    LSUIScale = nil
    local m = modNote()
    LS.fitNote(m, 880, 110, 300, 50, { nil, "short" })
    CHK("note: an older copy of the mod with no scale of its own", m.font == "F5" and m.y == 160)
]], "a watch on the belt is not in the corner")

sim("Lifestyle's folder pictures by the clock (c46-B1)", "lifestyle_menu_sim", [[
    local now, loaded = 5000000, true
    getTimestampMs = function() return now end
    getTexture = function(p) return { path = p, isReady = function() return loaded end } end
    local function count(fps)
        LM.stop()
        LM.sync("music")
        local n, last = 0, LM.P.tex
        for _ = 1, fps * 10 do
            now = now + 1000 / fps
            LM.sync("music")
            if LM.P.tex ~= last then n = n + 1; last = LM.P.tex end
        end
        return n
    end
    local a, b = count(60), count(300)
    GONE("folder: ten seconds at 60 frames a second show three new pictures", a == 3, a)
    GONE("folder: and as many at 300", b == 3, b)
    loaded = false
    LM.stop(); LM.sync("music")
    local was = LM.P.tex
    for _ = 1, 400 do now = now + 10; LM.sync("music") end
    GONE("folder: the last picture stays while the next one loads", LM.P.tex == was)
    loaded = true
    LM.sync("music")
    CHK("folder: and it is there once loaded", LM.P.tex ~= was)
    LM.stop()
]])

both("Lifestyle's DJ deck in safe mode with a large font (c46-B3)", function(root, old)
    local CHK, GONE = tellers(old)
    local env = world(root)
    local safe = false
    env.require = noop
    env.getActivatedMods = function() return jlist({ "LifestyleHobbies" }) end
    env.Events = setmetatable({}, { __index = function() return { Add = noop } end })
    env.JoypadState = { players = {} }
    env.ZeD = { T = { px = function(n) return n end }, Safe = { on = function() return safe end }, ModSupport = { LifestyleDJPx = {} } }
    env.DJSoundboardOverlay = { update = noop, render = noop, prerender = noop }
    env.DJSoundboardOverlay.__index = env.DJSoundboardOverlay
    env.dofile(MS .. "LifestyleHobbies_DJ.lua")
    local DJ = env.ZeD.ModSupport.LifestyleDJ
    DJ.tick = function(d) d._zedInit = true; d.width, d.height = 700, 420 end     -- (ZeD's plate has a size of its own)
    DJ.onTop = noop
    local function deck(scale)
        return setmetatable({ lsS = scale, children = {}, buttons = {}, width = math.floor(860 * (scale or 1) + 0.5), height = math.floor(320 * (scale or 1) + 0.5),
            getChildren = function() return {} end, setWidth = function(s, v) s.width = v end, setHeight = function(s, v) s.height = v end }, env.DJSoundboardOverlay)
    end
    local function after(scale)
        safe = false
        local d = deck(scale)
        d:update()
        CHK("deck: ZeD's plate while ZeD has it", d.width == 700, d.width)
        safe = true
        d:update(); d:update()
        return d.width .. "x" .. d.height
    end
    local s = after(1.22)
    GONE("deck: given back at the size the mod made it", s == "1049x390", s)
    s = after(nil)
    CHK("deck: with a small font its own size, as before", s == "860x320", s)
end)

-- ---------------------------------------------------------------------------
sim("Mask Filter Indicator in split screen (c47-B1)", "belt_mods_sim", [[
    boot(NEW, { "MaskFilterIndicator" })
    frame()
    local M = ZeD.ModSupport.MaskFilterIndicator
    local function who(pn)
        local g = item({ name = "GasMask", display = "Gas Mask", maskCfg = { isTank = false }, fitted = true, delta = 0.64 })
        return setmetatable({}, { __index = function(_, k)
            env.player.worn = { g }
            if k == "getPlayerNum" then return function() return pn end end
            return env.player[k]
        end })
    end
    local a, b = who(0), who(1)
    env.clock = env.clock + 5000
    CHK("mask: the first player's box", M.state(a, 0) ~= nil)
    CHK("mask: the first player's on the dash", M.state(a) ~= nil)
    GONE("mask: no box for the second, whose menu would act on the first", M.state(b, 1) == nil)
    GONE("mask: nor on the second's dash", M.state(b) == nil)
    local got, was = nil, MaskFilterIndicatorHUD.onRightMouseUp
    MaskFilterIndicatorHUD.onRightMouseUp = function(s) got = s.mask end
    local st = M.state(a, 0)
    M.menu(0, st, 5, 5, false)
    MaskFilterIndicatorHUD.onRightMouseUp = was
    CHK("mask: the first player's menu is the mod's, on their mask", got ~= nil and got == st.item)
]])

sim("Summer Car's engine window in split screen (c47-B6)", "summercar_sim", [[
    -- two players side by side on 1920: one's part is 0 to 960, the other's 960 to 1920, the World window 560 wide in it
    local function split(x, w)
        getPlayerScreenLeft, getPlayerScreenWidth = function() return x end, function() return w end
    end
    setup({ sw = 1920, sh = 1080, wx = 20, ww = 560, dw = 140 })
    split(0, 960)
    ms(300)
    GONE("engine: in the first player's part", eng().x >= 0 and eng().x + eng().w <= 960, eng().x .. " " .. eng().w)
    setup({ sw = 1920, sh = 1080, wx = 1340, ww = 560, dw = 140 })
    split(960, 960)
    ms(300)
    GONE("engine: in the other part, not left of it", eng().x >= 960 and eng().x + eng().w <= 1920, eng().x .. " " .. eng().w)
    -- four players on 4K: the first's part is the rows 0 to 1080, the World window 500 down in it; the mod's window is 785 tall
    setup({ sw = 3840, sh = 2160, wx = 20, ww = 560, dw = 140, before = function() P.win.y = 500 end })
    split(0, 1920)
    getPlayerScreenHeight = function() return 1080 end
    ms(300)
    GONE("engine: four players, in the first one's rows", eng().y == 1080 - 785 - 10, eng().y)
    CHK("engine: and beside their World window", eng().x == 590, eng().x)
    -- on 1080 a quarter is lower than the window: it starts at the part's top, where its title bar can be reached
    setup({ sw = 1920, sh = 1080, wx = 20, ww = 420, dw = 140, before = function() P.win.y = 60 end })
    split(0, 960)
    getPlayerScreenHeight = function() return 540 end
    ms(300)
    P.win.w = 480
    ms(600)
    CHK("engine: taller than the part, its top stays in it", eng().y >= 0 and eng().y < 540, eng().y)
    setup({ sw = 1920, sh = 1080, wx = 498, ww = 924 })
    ms(300)
    CHK("engine: one player, the place it had", eng().x == 1432 and eng().w == 478, eng().x .. " " .. eng().w)
]])

-- ---------------------------------------------------------------------------
sim("SPN's Character Customisation (c48-B2 to c48-B5)", "spncc_fold_sim", [[
    -- loaded again with the mod's own window there to hook, 3D figures that can be pointed at and events that run
    local hooks = {}
    Events = setmetatable({}, { __index = function(_, k)
        return { Add = function(f) hooks[k] = hooks[k] or {}; hooks[k][#hooks[k] + 1] = f end,
            Remove = function(f) for i, g in ipairs(hooks[k] or {}) do if g == f then table.remove(hooks[k], i); return end end end }
    end })
    local function run(k) local l = {}; for i, f in ipairs(hooks[k] or {}) do l[i] = f end; for _, f in ipairs(l) do f() end end
    ISUI3DModel = { new = function()
        local m = { vis = false, javaObject = { isVisible = function(s) return s.v end, setVisible = function(s, v) s.v = v end } }
        function m:isVisible() return self.vis end
        function m:setVisible(v) self.vis = v end
        return setmetatable(m, { __index = function() return noop end })
    end }
    local FS = MODS["CharacterCustomisation/FaceManager_Shared"]
    FS.CreateItem = function() return nil end
    local modWindow = 0
    FS.OpenCharacterCustomisationWindow = function() modWindow = modWindow + 1; return "the mod's" end
    SurvivorFactory = { CreateSurvivor = function() return setmetatable({ getHumanVisual = function() return setmetatable({}, { __index = function() return noop end }) end,
        getWornItems = function() return { clear = noop } end }, { __index = function() return noop end }) end }
    UIManager = { getSpeedControls = function() return nil end }
    JoypadState = { players = {} }
    local safe, split, opened = {}, {}, 0
    ZeD.Safe = { on = function(n) return safe.all == true or (n ~= nil and safe[n] == true) end }
    ZeD.windowsFor = function(pn) return pn == 0 or split.on == true end
    ZeD_CharacterWindow.toggle = function() opened = opened + 1 end
    ZeD.ModSupport.SPNCC = nil
    dofile(ROOT .. "42/media/lua/client/ZeD/ModSupport/SPNCC.lua")
    S = ZeD.ModSupport.SPNCC

    -- c48-B2: the mod's Change button
    local function change(pn)
        local p = newPlayer()
        p.getPlayerNum = function() return pn end
        local m, z = modWindow, opened
        local r = FS.OpenCharacterCustomisationWindow(p, false)
        return modWindow - m, opened - z, r
    end
    local m, z, r = change(0)
    CHK("change: ZeD's tab in ZeD's window", m == 0 and z == 1, m .. " " .. z)
    safe.windows = true
    m, z, r = change(0)
    GONE("change: the Windows screen given back, the mod's own window", m == 1 and r == "the mod's", m)
    safe.windows = nil
    m = change(1)
    GONE("change: a second player with none of ZeD's windows, the mod's own", m == 1, m)
    safe.all = true
    m = change(0)
    CHK("change: safe mode, the mod's own", m == 1, m)
    safe.all = nil

    -- c48-B3: Save on a server, whose answer comes later
    local w = newWin()
    local md = w._playerObj:getModData()
    local function press(id) draw(w); local _, at = stops(w); at[id].onActivate(w, at[id]); return draw(w) end
    local sent = {}
    sendClientCommand = function(_, _, _, d) sent[#sent + 1] = d.data end
    isClient = function() return true end
    draw(w)
    press("spn:face:Face02")
    local st = press("spn:save")
    CHK("server: the pick is sent", #sent == 1 and sent[1].face.name == "Face02")
    GONE("server: the tab keeps the look just saved", st.face == "Face02", st.face)
    local _, at = stops(w)
    CHK("server: nothing is left to save", at["spn:save"] == nil)
    md.SPNCharCustom = { face = { name = "Face02" }, bodyDetails = {}, muscleVisuals = true }
    draw(w)
    S.closed.det = false
    press("spn:det:Det01")
    press("spn:save")
    GONE("server: the next Save keeps the first one's face", #sent == 2 and sent[2].face.name == "Face02" and #sent[2].bodyDetails == 1, sent[2] and sent[2].face.name)
    isClient = function() return false end
    w = newWin()
    MODS["CharacterCustomisation/FaceManager/Main"].SetCustomisation = function(p, d) p:getModData().SPNCharCustom = d end
    draw(w)
    press("spn:face:Face03")
    st = press("spn:save")
    _, at = stops(w)
    CHK("alone: saved at once and read again", st.face == "Face03" and at["spn:save"] == nil, st.face)

    -- c48-B4: a shave called off
    w = newWin()
    md = w._playerObj:getModData()
    md.SPNCharCustom.stubbleBeard = true
    ItemTag.RAZOR = "razor"
    w._playerObj.getInventory = function() return { containsEvalRecurse = function(_, f)
        return f({ isBroken = function() return false end, hasTag = function(_, t) return t == "razor" end }) end } end
    local queue = {}
    ISTimedActionQueue = { getTimedActionQueue = function() return { queue = queue } end }
    ISCharacterScreen.onShaveStubble = function(_, beard) queue[#queue + 1] = beard end
    st = draw(w)
    local shaveId
    local ids = stops(w)
    for _, id in ipairs(ids) do if id:find("beard", 1, true) then shaveId = id end end
    CHK("shave: a button for the stubble", shaveId ~= nil)
    if shaveId then
        st = press(shaveId)
        for _ = 1, 5 do draw(w) end
        CHK("shave: under way while its action waits or runs", #queue == 1 and st.shaving == "beard", st.shaving)
        table.remove(queue)
        draw(w)
        GONE("shave: called off, the row is as it was", st.shaving == nil, st.shaving)
        draw(w)
        _, at = stops(w)
        GONE("shave: with its button back", at[shaveId] ~= nil)
        st.shaving = nil
        st = press(shaveId)
        md.SPNCharCustom.stubbleBeard = false
        draw(w)
        CHK("shave: done, the mod's flag ends it", st.shaving == nil)
    end

    -- c48-B5: the pointer on a face's figure, then off it
    w = newWin()
    w.addChild = noop
    w._drawerPanel = { getX = function() return 0 end, getY = function() return 0 end }
    w._playerObj.getHumanVisual = function() return setmetatable({ getSkinTextureIndex = function() return 1 end }, { __index = function() return noop end }) end
    w._playerObj.getWornItem = function() return nil end
    ZeD_CharacterWindow.getWindow = function(pn) return pn == 0 and w or nil end
    S.closed.det, S.closed.face, S.view = true, false, "grid"
    local function whole() st = draw(w); S.onWindowFrame(w, 800); run("OnPreUIDraw") end
    for _ = 1, 8 do whole() end
    local m1, m2 = st.pool[1], st.pool[2]
    CHK("figures: a figure a face", m1 ~= nil and m2 ~= nil and m1._tile ~= nil, #st.pool)
    if m1 and m2 and m1._tile then
        m1:onMouseMove(1, 1)
        CHK("figures: the pointer on one is its close-up", st.hover ~= nil and st.hover.opt.name == m1._tile.opt.name)
        whole(); whole()
        m1:onMouseMoveOutside(1, 1)
        GONE("figures: off it, the close-up ends", st.hover == nil)
        m1:onMouseMove(1, 1)
        whole()
        m2:onMouseMove(1, 1)
        m1:onMouseMoveOutside(1, 1)
        CHK("figures: from one onto the next, the next one's", st.hover ~= nil and st.hover.opt.name == m2._tile.opt.name)
        S.closed.face = true
        whole(); whole()
        GONE("figures: a figure gone from under the pointer takes its close-up along", st.hover == nil)
        S.closed.face = false
    end
]])

-- c48-B1 is lines of ZeD_PausedLook.lua's: played once that file knows the first look
if (slurp(HERE .. "42/media/lua/client/ZeD/ZeD_PausedLook.lua") or ""):find("SPNCC", 1, true) then
    both("The first look under the paused glass (c48-B1)", function(root, old)
        local CHK, GONE = tellers(old)
        local env = world(root)
        env.require = noop
        env.Events = nil
        local E = {}
        env.ISUIElement = E
        E.derive = function(c) local d = setmetatable({}, { __index = c }); d.__index = d; return d end
        E.new = function(cls, x, y, w, h) return setmetatable({ x = x, y = y, width = w, height = h, vis = true }, { __index = cls }) end
        for k, f in pairs({ getX = "x", getY = "y", getWidth = "width", getHeight = "height", isVisible = "vis" }) do E[k] = function(s) return s[f] end end
        for k, f in pairs({ setX = "x", setY = "y", setWidth = "width", setHeight = "height", setVisible = "vis" }) do E[k] = function(s, v) s[f] = v end end
        E.initialise, E.instantiate = noop, noop
        E.javaObject = { setConsumeMouseEvents = noop }
        local function part(x, y, w, h) return E.new(E, x, y, w, h) end
        local kids = {}
        local win = { playerNum = 0, _activeTab = "appearance", _tabStripPanel = part(0, 0, 36, 400), _containerStrip = part(800, 0, 36, 400), _contentPanel = part(500, 0, 300, 400),
            getChildren = function() return kids end, addChild = function(_, c) kids[#kids + 1] = c end,
            removeChild = function(_, c) for i, k in ipairs(kids) do if k == c then table.remove(kids, i); return end end end }
        local speed = 0
        env.getGameSpeed = function() return speed end
        env.getSpecificPlayer = function() return nil end
        env.JoypadState = { players = { { focus = win } } }
        env.ZeD = { ModSupport = { SPNCC = { first = false, firstPn = 0 } } }
        env.ZeD_CharacterWindow = { getWindow = function(pn) return pn == 0 and win or nil end }
        env.ZeD_WorldWindow = { getWindow = function() return nil end }
        env.dofile("42/media/lua/client/ZeD/ZeD_PausedLook.lua")
        local PL, sp = env.ZeD.PausedLook, env.ZeD.ModSupport.SPNCC
        local save, row = { id = "spn:save", spn = true }, { id = "row" }
        local function glass() PL.frame(); return PL._glass ~= nil and PL._glass:isVisible() end
        CHK("paused: the glass is over the page and A waits", glass() and PL.blocks(win, save) == true)
        sp.first = true
        GONE("the first look: no glass over its tab", not glass())
        GONE("the first look: A works on Save", PL.blocks(win, save) == false)
        CHK("the first look: the item list still waits", PL.blocks(win, row) == true and PL._glassList:isVisible())
        CHK("the first look: the controller is heard while paused", env.JoypadState.players[1].activeWhilePaused == true)
        win._activeTab = "health"
        CHK("the first look: another tab stays held", glass() and PL.blocks(win, save) == true)
        win._activeTab, sp.firstPn = "appearance", 1
        CHK("the first look: another player's window stays held", glass())
        speed, sp.first = 1, false
        CHK("playing: no glass", not glass() and PL.blocks(win, save) == false)
    end)
else
    print("-- The first look under the paused glass (c48-B1): waits for its lines in ZeD_PausedLook.lua")
end

-- ---------------------------------------------------------------------------
sim("This Is Your Life's journal: the figure's clothes (c48-B6)", "note_diary_words_sim", [[
    J.closeBook(0)
    local b = J.openBook(0)
    local dressed, m = 0, b.figure
    CHK("journal: the book has a figure", m ~= nil)
    m.setCharacter = function() dressed = dressed + 1 end
    local shown = false
    m.setVisible = function(_, v) shown = v end
    m.getIsVisible = function() return shown end
    m._chr = false
    for _ = 1, 20 do b:prerender() end
    CHK("journal: dressed once while it is open", dressed == 1 and shown, dressed)
    J.closeBook(0)
    b = J.openBook(0)
    for _ = 1, 20 do b:prerender() end
    GONE("journal: opened again, dressed again", dressed == 2, dressed)
    J.closeBook(0)
]])

sim("Wounds Overhaul: one failed look (c49-B4)", "b8r3_sim", [[
    local EXTRA, faults, now = nil, 0, 1000000
    getActivatedMods = function() return { size = function() return 1 end, get = function() return "WoundsOverhaul" end } end
    getTimestampMs = function() return now end
    require = noop
    ZeD = { tr = function(k) return k end, logOnce = function() faults = faults + 1 end, HealthTab = { addExtras = function(_, s) EXTRA = s end } }
    Wounds = { body = { needsExamFirst = function() return true end, keyOfType = function() return "k" end, damage = function() return {} end } }
    local fails, looks, exams = false, 0, 0
    WoundsBodyView = { refresh = function() looks = looks + 1; if fails then error("qa") end end, beginExamine = function() exams = exams + 1 end }
    ISContextMenu = { get = function(num) return getPlayerContextMenu(num) end }
    assert(loadfile(LUA .. "ModSupport/WoundsOverhaul.lua"))()
    local player = { getPlayerNum = function() return 0 end }
    local part = { getType = function() return "Hand_L" end }
    local panel = { getAbsoluteX = function() return 3 end, getAbsoluteY = function() return 4 end }
    local function menu()
        MENUS[0] = newMenu()
        local done = EXTRA.openPart(player, part, panel, 1, 2)
        return done == true and MENUS[0].options[1] and MENUS[0].options[1].name or nil
    end
    CHK("wounds: a held part offers Examine", menu() == "UI_ZeD_Health_Examine")
    now = now + 5000
    fails = true
    EXTRA.holds(player, part)
    local n = looks
    for _ = 1, 100 do now = now + 40; EXTRA.holds(player, part) end
    CHK("wounds: a failed look is not tried on every frame", looks == n and faults == 1, looks - n)
    CHK("wounds: the menu is the mod's own line meanwhile", menu() == nil)
    fails = false
    GONE("wounds: a press on Examine looks for itself", EXTRA.examine(player, part) == true and exams == 1, exams)
    GONE("wounds: and the menu has Examine again at once", menu() == "UI_ZeD_Health_Examine")
    fails = true
    now = now + 5000
    EXTRA.holds(player, part)
    fails = false
    now = now + 5000
    GONE("wounds: with no press, after five seconds", menu() == "UI_ZeD_Health_Examine")
]])

print("faults_compat_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
