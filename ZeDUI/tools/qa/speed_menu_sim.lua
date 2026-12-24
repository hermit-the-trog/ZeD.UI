-- ZeDUI/tools/qa/speed_menu_sim.lua  (Dec 22 2026, QA's hunt for slow spots, the menu's files): the menus keep what they
-- worked out until something it was made from changes. For each kept answer it checks three things: it is the answer the
-- code gives when it works everything out, nothing is worked out again while nothing changed, and each thing the answer
-- was made from drops it. The functions are cut out of ZeD's own files and run on Lua 5.1 against counting stand-ins.
-- With ZED_OLD set to a copy of the code from before (its repo root), or that copy at ../base, the old functions run
-- beside the new ones on the same cases. What it can't show: the drawing itself and the times in the game.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/speed_menu_sim.lua
-- It prints FAIL lines and a last line "speed_menu_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]speed_menu_sim%.lua$", "")
local DIR = "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end

local function read(root, f)
    local h = io.open(root .. DIR .. f, "rb")
    if not h then return nil end
    local s = h:read("*a"):gsub("\r", "")
    h:close()
    return s
end
local OLD = os.getenv("ZED_OLD") or (ROOT .. "../base")
if not OLD:find("[/\\]$") then OLD = OLD .. "/" end
local oldMenu = read(OLD, "ZeD_MainMenu.lua")
if not oldMenu or oldMenu:find("pauseModsKept", 1, true) then
    OLD = nil
    print("-- no copy from before: the old answers are not compared")
end

-- one function at the left edge, from its first line to its "end" there
local function cut(root, f, head)
    local src = assert(read(root, f), f)
    local a = src:find("\n" .. head, 1, true)
    assert(a, f .. ": no " .. head)
    local b = select(2, src:find("\nend\n", a, true))
    return src:sub(a + 1, b)
end
local function lineOf(root, f, head)
    local src = assert(read(root, f), f)
    local a = src:find("\n" .. head, 1, true)
    assert(a, f .. ": no " .. head)
    return src:sub(a + 1, src:find("\n", a + 1, true))
end
local function run(env, name, ...)
    local fn = assert(loadstring(table.concat({ ... }, "\n"), "=" .. name))
    if not getmetatable(env) then setmetatable(env, { __index = _G }) end
    setfenv(fn, env)
    return fn()
end

-- the game's clock and the measures' number, moved by the checks
local now, EP = 1000000, 1
function getTimestampMs() return now end
local Text = { measureEpoch = function() return EP end, wordsEpoch = function() return EP end,
    height = function(_, z) return 64 * z end, draw = function(p, _, s, x, y, z) p:headline(s, x, y, z) end }
local function jl(t) return { size = function() return #t end, get = function(_, i) return t[i + 1] end } end
local function show(v)
    if type(v) == "function" then return "fn" end
    if type(v) ~= "table" then return tostring(v) end
    local ks, o = {}, {}
    for k in pairs(v) do ks[#ks + 1] = k end
    table.sort(ks, function(a, b) return tostring(a) < tostring(b) end)
    for _, k in ipairs(ks) do if not tostring(k):find("^_") then o[#o + 1] = tostring(k) .. "=" .. show(v[k]) end end
    return "{" .. table.concat(o, ",") .. "}"
end

-- ---------------------------------------------------------------------------
-- c30-S4, c42-S3: the description's blocks (ZeD_WorkshopText.lua, the whole file)
-- ---------------------------------------------------------------------------
local function workshopText(root)
    local n = { measures = 0 }
    local wide = 0
    local W = { F1 = 9, F2 = 7, F3 = 6 }
    local c = { r = 1, g = 1, b = 1, a = 1 }
    local T = setmetatable({ px = function(v) return v end, fontF1 = "F1", fontF2 = "F2", fontF3 = "F3", scale = 1 },
        { __index = function(_, k) if tostring(k):find("^font") then return "F2" end return c end })
    local env = { require = function() end }
    env.ZeD = { T = T, Text = Text, Font = { sdf = { head = { face = 64 } } }, tr = function(k) return k end, textCase = function(s) return s end,
        TM = { getFontHeight = function(_, f) return (W[f] or 7) + 4 end,
               MeasureStringX = function(_, f, s) n.measures = n.measures + 1; return #tostring(s) * ((W[f] or 7) + wide) end },
        Atoms = { wrapText = function(s, f, w)
            local out, per = {}, math.max(1, math.floor(w / (W[f] or 7)))
            s = tostring(s)
            repeat out[#out + 1] = s:sub(1, per); s = s:sub(per + 1) until s == ""
            return out
        end, truncateText = function(s) return s end, frame = function() end, fillRounded = function() end } }
    local BB = run(env, "WorkshopText", read(root, "ZeD_WorkshopText.lua")) or env.ZeD.BB
    return BB, n, function(v) wide = v end
end
local function recorder()
    local log = {}
    return setmetatable({ log = log }, { __index = function(_, k)
        return function(_, ...)
            local t = { k }
            for i = 1, select("#", ...) do t[#t + 1] = show((select(i, ...))) end
            log[#log + 1] = table.concat(t, " ")
        end
    end })
end
do
    local BB, n, wide = workshopText(ROOT)
    local old = OLD and workshopText(OLD)
    local SRC = "[h1]Title here[/h1]\nSome [b]bold words[/b] and [i]more[/i] of a paragraph that runs on for a while.\n"
        .. "[list]\n[*]one\n[*][b]two[/b] words\n[/list]\n[hr][/hr]\n[quote]said so[/quote]\n[code]x = 1\ny[/code]\n"
        .. "[url=https://example.com]a link[/url] [img]https://example.com/a.png[/img]\n[H2]Capital[/H2]\n[b]not closed\n"
        .. "[table][tr][th]a[/th][th]b[/th][/tr][tr][td]c[/td][td]d[/td][/tr][/table]"
    local bs = BB.parse(SRC)
    check("text: the description is several blocks", #bs > 4, #bs)
    if old then
        check("text: written back the same", BB.write(bs) == old.write(old.parse(SRC)))
        for _, s in ipairs({ SRC, "", "plain", "[h1]no end", "[HR][/HR][hr]", "a\r\nb\n\nc", "[list][*]a[/list][list][*]b[/list]" }) do
            check("text: the same blocks: " .. s:sub(1, 20), show(BB.parse(s)) == show(old.parse(s)))
        end
    end
    for _, w in ipairs({ 60, 200, 900 }) do
        for i, b in ipairs(bs) do
            local p = recorder()
            local h, h2 = BB.drawBlock(nil, b, 0, 0, w), BB.drawBlock(p, b, 3, 5, w)
            check("text: block " .. i .. " measures as it draws at " .. w, h == h2, h .. " / " .. h2)
            if old then
                local q, ob = recorder(), old.parse(SRC)[i]
                check("text: block " .. i .. " as tall as before at " .. w, h == old.drawBlock(nil, ob, 0, 0, w))
                old.drawBlock(q, ob, 3, 5, w)
                check("text: block " .. i .. " drawn as before at " .. w, table.concat(p.log, "\n") == table.concat(q.log, "\n"))
            end
        end
    end
    local function all() for _, b in ipairs(bs) do BB.drawBlock(nil, b, 0, 0, 200) end end
    all(); n.measures = 0
    local made = BB._runsKept.made
    all()
    check("text: heights asked again measure nothing", n.measures == 0 and BB._runsKept.made == made, n.measures)
    bs[2].text = "Other words, and again as many of them as it takes to run over a few lines of the page"; all()
    check("text: a block with other words is measured again", n.measures > 0
        and BB.drawBlock(nil, bs[2], 0, 0, 200) == BB.drawBlock(recorder(), bs[2], 0, 0, 200))
    n.measures, EP = 0, EP + 1
    wide(4); all()
    check("text: other measures (scale, text size, language): measured again", n.measures > 0)
    local fresh, _, freshWide = workshopText(ROOT)
    freshWide(4)
    for i, b in ipairs(bs) do
        local h = BB.drawBlock(nil, b, 0, 0, 200)
        check("text: and block " .. i .. " is as tall as it draws", h == BB.drawBlock(recorder(), b, 0, 0, 200))
        check("text: and block " .. i .. " as in a window that kept nothing", h == fresh.drawBlock(nil, { kind = b.kind, text = b.text }, 0, 0, 200))
    end
    -- one paragraph made a heading, a note, a list and a paragraph again; and one text in two faces
    local same, kb = true, { kind = "p", text = "the same words in one block after another, long enough to run over a few lines of it" }
    for _, kind in ipairs({ "h1", "quote", "list", "p" }) do
        BB.drawBlock(nil, kb, 0, 0, 200)
        kb.kind = kind
        if BB.drawBlock(nil, kb, 0, 0, 200) ~= fresh.drawBlock(nil, { kind = kind, text = kb.text }, 0, 0, 200) then same = false end
    end
    check("text: a block made another kind", same)
    for _, f in ipairs({ "F1", "F3", "F1" }) do
        if BB.rich(nil, kb.text, 0, 0, 90, f, {}) ~= fresh.rich(nil, kb.text, 0, 0, 90, f, {}) then same = false end
        fresh.rich(nil, kb.text, 0, 0, 90, "F2", {})
    end
    local one = workshopText(ROOT); one.rich(nil, kb.text, 0, 0, 90, "F3", {})
    local two = workshopText(ROOT)
    check("text: the same words in another face", same and one.rich(nil, kb.text, 0, 0, 90, "F1", {}) == two.rich(nil, kb.text, 0, 0, 90, "F1", {}))
    EP = nil; all(); n.measures = 0; all()
    check("text: nothing is kept while the fonts load", n.measures > 0)
    EP = 1; wide(0)
    local function held()
        local texts, words = 0, 0
        for _, half in ipairs({ BB._runsKept.cur, BB._runsKept.old }) do
            for _, e in pairs(half) do texts, words = texts + 1, words + #e.rs end
        end
        return texts, words
    end
    for i = 1, 9000 do BB.rich(nil, "word " .. i, 0, 0, 200, "F2", {}) end
    local texts = held()
    check("text: typing short lines leaves no more than two halves behind", texts <= 4000, texts)
    -- a long paragraph typed a letter at a time: every key is a new text of 1000 words
    local long = string.rep("word ", 1000)
    for i = 1, 60 do BB.rich(nil, long .. string.rep("x", i), 0, 0, 200, "F2", {}) end
    local _, words = held()
    check("text: typing in a long paragraph keeps a few of its versions, not every one", words <= 10100, words)
    -- a description as long as Steam takes, in many blocks: none of it is measured again on the next frame
    local many = {}
    for i = 1, 160 do many[i] = "line " .. i .. string.rep(" five", 9) end
    for _ = 1, 2 do for _, t in ipairs(many) do BB.rich(nil, t, 0, 0, 200, "F2", {}) end end
    local madeBefore = BB._runsKept.made
    for _ = 1, 3 do for _, t in ipairs(many) do BB.rich(nil, t, 0, 0, 200, "F2", {}) end end
    check("text: a whole long description stays kept", BB._runsKept.made == madeBefore, BB._runsKept.made - madeBefore)
end

-- the editor's own text
do
    local writes = 0
    local env = { ZeD_MMDescEdit = {}, BB = { write = function(bs)
        writes = writes + 1
        local t = {}
        for i, b in ipairs(bs) do t[i] = b.kind .. ":" .. b.text end
        return table.concat(t, "|")
    end } }
    run(env, "text", cut(ROOT, "ZeD_MainMenuDescEdit.lua", "function ZeD_MMDescEdit:text()"))
    local e = setmetatable({ blocks = { { kind = "p", text = "a" }, { kind = "h1", text = "b" } } }, { __index = env.ZeD_MMDescEdit })
    local bs = e.blocks
    check("editor: written once", e:text() == "p:a|h1:b" and e:text() == "p:a|h1:b" and writes == 1)
    bs[1].text = "c"; check("editor: other words", e:text() == "p:c|h1:b" and writes == 2)
    bs[2].kind = "h2"; check("editor: another kind", e:text() == "p:c|h2:b" and writes == 3)
    bs[1], bs[2] = bs[2], bs[1]; check("editor: moved", e:text() == "h2:b|p:c" and writes == 4)
    bs[3] = { kind = "p", text = "" }; check("editor: added", e:text() == "h2:b|p:c|p:" and writes == 5)
    table.remove(bs, 1); check("editor: taken out", e:text() == "p:c|p:" and writes == 6)
    e.blocks = { { kind = "p", text = "new" } }; check("editor: another description", e:text() == "p:new" and writes == 7)
end

-- ---------------------------------------------------------------------------
-- c34-S3, c35-S4, c38-S3: Find's hits
-- ---------------------------------------------------------------------------
do
    local hays = 0
    local env = { ZeD_MMSandbox = {} }
    local F = "ZeD_MainMenuSandbox.lua"
    run(env, "findHits", cut(ROOT, F, "function ZeD_MMSandbox:findHits("), cut(ROOT, F, "function ZeD_MMSandbox.rawTip("))
    local SB = env.ZeD_MMSandbox
    local function page(name, rows) return { title = name, raw = name, src = rows } end
    local function row(label, tip) return { kind = "tick", label = label, control = { tooltip = tip } } end
    local pages = {
        page("Time", { { kind = "header", label = "Zed head" }, row("Day length", "How long a DAY is"), row("Start", { defaultTooltip = "The first day" }) }),
        page("Empty", {}), page("Zombies", { row("Speed", nil), row("Holiday", "x") }) }
    local win = setmetatable({ _rows = {} }, { __index = SB })
    function win:rowsFor(p)
        if not self._rows[p.raw] then self._rows[p.raw] = p.src end
        return self._rows[p.raw]
    end
    local function any() return true end
    local function setting(r) return r.kind ~= "header" end
    local function tip(r) return SB.rawTip(r.control) end
    local function hay(r) hays = hays + 1; return tostring(r.label or "") .. " " .. tostring(tip(r) or "") end
    -- the loop each window had
    local function before(q)
        local rows = {}
        for _, p in ipairs(pages) do
            local hits = {}
            for _, r in ipairs(win:rowsFor(p)) do
                if r.kind ~= "header" then
                    local h = string.lower(tostring(r.label or "") .. " " .. tostring(tip(r) or ""))
                    if h:find(q, 1, true) then hits[#hits + 1] = r end
                end
            end
            if #hits > 0 then
                rows[#rows + 1] = { kind = "header", text = p.title }
                for _, r in ipairs(hits) do rows[#rows + 1] = r end
            end
        end
        return rows
    end
    local function find(q) return win:findHits(pages, q, any, setting, tip, hay) end
    local function same(q)
        local a, b = find(q), before(q)
        if #a ~= #b then return false end
        for i = 1, #a do
            if not (a[i] == b[i] or (a[i].kind == "header" and b[i].kind == "header" and a[i].text == b[i].text)) then return false end
        end
        return true
    end
    for _, q in ipairs({ "day", "d", "speed", "zzz", "zed", "how long", "(", "%" }) do check("find: the same rows for " .. q, same(q)) end
    local a = find("day")
    hays = 0
    check("find: the same words again: the kept rows", a == find("day") and hays == 0)
    find("da"); check("find: another letter reads the kept words", hays == 0 and same("da"))
    find("day"); pages[1].title = "Clock"; check("find: a page's other title", find("day")[1].text == "Clock" and same("day"))
    find("speed"); pages[3].src[1].label = "Pace"; win._rows = {}; pages[3].src = { pages[3].src[1], pages[3].src[2] }
    check("find: rows made again with another label", same("speed") and same("pace"))
    pages[3].src = { pages[3].src[1] }; pages[3].src[1].control.tooltip = "day by day"; win._rows = {}
    check("find: another tooltip", same("day") and #find("day") == 5, #find("day"))
    pages[4] = page("Mods", { row("Day mod", "") }); check("find: a page more", same("day"))
    check("find: a page the window leaves out", #win:findHits(pages, "day m", function(p) return p.raw ~= "Mods" end, setting, tip, hay) == 0)
    find("day"); table.remove(pages, 1); check("find: a page less", same("day"))
end

-- the check for changes, every 400 ms
do
    local asked = 0
    local function opts(vals)
        local list = {}
        for i in ipairs(vals) do
            list[i] = { getName = function() asked = asked + 1; return "o" .. i end, getValueAsString = function() asked = asked + 1; return vals[i] end }
        end
        return { v = vals, getNumOptions = function() asked = asked + 1; return #list end,
            getOptionByIndex = function(_, i) asked = asked + 1; return list[i + 1] end,
            getOptionByName = function(_, n) asked = asked + 1; return list[tonumber(n:sub(2))] end }
    end
    local F = "ZeD_MainMenuSandbox.lua"
    local f = run({}, "diffKept", cut(ROOT, F, "local function diffFrom("), cut(ROOT, F, "local function diffKept("), "return { diffFrom, diffKept }")
    local s = { controls = { o1 = 1, o2 = 1, o4 = 1, o5 = 1 } }
    local base, vals, win = opts({ "1", "2", "3", "4" }), opts({ "1", "9", "9", "4", "5" }), {}
    local function both(b, v)
        local d1, n1 = f[1](s, b, v)
        local d2, n2 = f[2](win, s, b, v)
        return show(d1) == show(d2) and n1 == n2, n2
    end
    local ok, n = both(base, vals)
    check("diff: as worked out in full", ok and n == 1, n)
    vals.v[1] = "7"; ok, n = both(base, vals); check("diff: a value changed", ok and n == 2, n)
    vals.v[1], vals.v[2] = "1", "2"; ok, n = both(base, vals); check("diff: and back", ok and n == 0, n)
    asked = 0; f[2](win, s, base, vals)
    check("diff: one question a setting", asked == 3, asked)
    ok, n = both(opts({ "x", "2", "3", "x" }), vals); check("diff: another preset", ok and n == 2, n)
    local far = opts({ "x", "x", "3", "x" })
    ok, n = both(far, vals); check("diff: three settings changed", ok and n == 3, n)
    s.controls = { o1 = 1 }; ok, n = both(far, vals); check("diff: another screen", ok and n == 1, n)
    both(base, vals)
    ok, n = both(base, opts({ "3" })); check("diff: another set of values", ok and n == 1, n)
end

-- c38-S5: a number's value in Sandbox in game
do
    local made, parsed, give = 0, 0, true
    local function sandbox()
        local v
        local o = { isValidString = function(_, t) return tonumber(t) ~= nil end,
            parse = function(_, t) parsed = parsed + 1; v = tostring(tonumber(t)) end, getValueAsString = function() return v end }
        return { getOptionByName = function() return o end }
    end
    local env = { ZeD_MMSandboxIG = {}, ZeD = { Compat = { newSandboxOptions = function() made = made + 1; return give and sandbox() or nil end } } }
    run(env, "rowValue", cut(ROOT, "ZeD_SandboxInGame.lua", "function ZeD_MMSandboxIG:rowValue("))
    local win = setmetatable({}, { __index = env.ZeD_MMSandboxIG })
    local text = "1.50"
    local r = { name = "n", kind = "entry", setting = { type = "double" }, control = { getText = function() return text end } }
    check("value: read through the game", win:rowValue(r) == "1.5" and parsed == 1)
    check("value: the same words are not read again", win:rowValue(r) == "1.5" and parsed == 1)
    text = "2"; check("value: other words", win:rowValue(r) == "2" and parsed == 2)
    text = "abc"; check("value: words that are no number stay as typed", win:rowValue(r) == "abc" and win:rowValue(r) == "abc" and parsed == 2)
    text = "1.50"; check("value: back to the first", win:rowValue(r) == "1.5" and parsed == 3)
    give, made = false, 0
    local w2 = setmetatable({}, { __index = env.ZeD_MMSandboxIG })
    check("value: with no set from the game, as typed, and asked once", w2:rowValue(r) == "1.50" and w2:rowValue(r) == "1.50" and made == 1, made)
end

-- c38-S5's page of past changes, and c31-S2's details of a server
do
    local texts, HIST = 0, {}
    local function rowsOf(root)
        local env = { ZeD_MMSandboxIG = {}, MM = { DOT = " / " }, stampText = function(at) return "at " .. tostring(at) end, count = function(n) return n .. " changes" end,
            history = function() return HIST end, ZeD = { Text = Text, tr = function(k) return k .. tostring(EP) end } }
        run(env, "historyRows", cut(root, "ZeD_SandboxInGame.lua", "function ZeD_MMSandboxIG:historyRows("))
        local w = setmetatable({ ctls = { a = { label = "A" }, b = { label = "B" } } }, { __index = env.ZeD_MMSandboxIG })
        function w:valueText(r, v) texts = texts + 1; return r.label .. "=" .. tostring(v) end
        return w
    end
    local w, o = rowsOf(ROOT), OLD and rowsOf(OLD)
    -- (a row's control points back at its window: shown by its words)
    local function words(rows)
        local t = {}
        for i, r in ipairs(rows) do t[i] = table.concat({ r.kind, tostring(r.text), tostring(r.label), tostring(r.under), tostring(r.histFrom), tostring(r.control and r.control.title) }, "|") end
        return table.concat(t, "\n")
    end
    local function step(what, change)
        change()
        texts = 0
        local a = w:historyRows()
        local k = texts
        local same = a == w:historyRows() and texts == k
        check("past changes: " .. what, same and (not o or words(a) == words(o:historyRows())))
        return a
    end
    local none = step("none yet", function() end)
    check("past changes: none is one line", #none == 1 and none[1].kind == "note")
    local one = step("an apply noted", function() HIST[1] = { at = 1, rows = { { n = "a", from = 1, to = 2 }, { n = "gone", from = 1, to = 2 } } } end)
    check("past changes: its heading and its row", #one == 2 and one[2].histFrom == 1)
    step("another apply", function() HIST[2] = { at = 2, rows = { { n = "b", from = 3, to = 4 } } } end)
    local full = step("the oldest dropped as one is added", function() table.remove(HIST, 1); HIST[2] = { at = 3, rows = { { n = "a", from = 5, to = 6 } } } end)
    check("past changes: the newest first", full[1].text:find("at 3", 1, true) ~= nil)
    step("another language", function() EP = EP + 1 end)
    step("the controls made again", function() local c = { a = { label = "AA" }, b = { label = "BB" } }; w.ctls = c; if o then o.ctls = c end end)
    step("another history", function() HIST = {} end)
    step("a server's", function() w.server = true; if o then o.server = true end end)
end
do
    local F = "ZeD_MainMenuJoin.lua"
    local wraps, widths = 0, 0
    local desc, mods, name, wide = "First <LINE> second line of it<BR>", "a;b, c", "A server with a rather long name", 7
    local col = { r = 1, g = 1, b = 1, a = 1 }
    local function theme() return { px = function(v) return v end, fontF1 = "F1", fontF2 = "F2", fontF3 = "F3", scale = 1, text = col, textHead = col, textDim = { r = 0.5, g = 0.5, b = 0.5 }, accent = col, borderS = col } end
    local T = theme()
    local sv = setmetatable({ getName = function() return name end, getDescription = function() return desc end, getMods = function() return mods end,
        isResponded = function() return true end, isOpen = function() return true end, isPasswordProtected = function() return false end, getLastWipe = function() return 0 end },
        { __index = function() return function() return nil end end })
    local function view(root)
        local env = { ZeD_MMJoin = {}, KV_ROW_H = 20, KV_LABEL_W = 80, mp = function() return { selectedInternetServer = sv } end, s = function(v) return v == nil and "" or tostring(v) end,
            UI = { plain = function(p) return (p:gsub("^%s+", ""):gsub("%s+$", "")) end }, MM = { fontH = function() return 12 end }, getText = function(k) return k end, getTimestamp = function() return 1 end }
        local X = { width = function(_, t, z) widths = widths + 1; return #t * wide * z * 3 end }
        for k, v in pairs(Text) do X[k] = v end
        env.ZeD = setmetatable({ Text = X, Font = { sdf = { head = { face = 64 } } }, tr = function(k) return k .. tostring(EP) end, trBare = function(k) return k end, textCase = function(t) return t end,
            Atoms = { frame = function() end, truncateText = function(t, _, w) return t:sub(1, math.max(1, math.floor(w / wide))) end, wrapText = function(t, _, w)
                wraps = wraps + 1
                local out, per = {}, math.max(1, math.floor(w / wide))
                repeat out[#out + 1] = t:sub(1, per); t = t:sub(per + 1) until t == ""
                return out
            end } }, { __index = function(_, k) if k == "T" then return T end end })
        run(env, "drawDetails", cut(root, F, "function ZeD_MMJoin:drawDetails("))
        return setmetatable({ page = "list", tab = "public", selectedRow = function() return nil end }, { __index = env.ZeD_MMJoin })
    end
    local new, old = view(ROOT), OLD and view(OLD)
    local function draw(v, w)
        local p = recorder()
        v.drawText = p.drawText; v.headline = p.headline
        v:drawDetails(1, 2, w, 900)
        return table.concat(p.log, "\n")
    end
    local function step(what, w, change)
        change()
        wraps, widths = 0, 0
        local a = draw(new, w)
        check("server: " .. what .. ", worked out again", wraps > 0 or widths > 0)
        wraps, widths = 0, 0
        check("server: " .. what .. ", then kept", draw(new, w) == a and wraps == 0 and widths == 0, wraps .. " " .. widths)
        if old then check("server: " .. what .. ", as before", a == draw(old, w)) end
    end
    step("first drawn", 200, function() end)
    step("another name", 200, function() name = "Other" end)
    step("other words", 200, function() desc = "New words, as many as it takes to run over two or three lines of the details at any width drawn here" end)
    step("other mods", 200, function() mods = "" end)
    step("other mods again", 200, function() mods, name = "x;y", "Another server with a name too long for the details" end)
    step("another width", 120, function() end)
    step("other measures", 120, function() EP = EP + 1; wide = 9 end)
    step("another theme", 120, function() T = theme(); T.text = { r = 0, g = 0, b = 0 } end)
end

-- ---------------------------------------------------------------------------
-- c30-S1, c30-S3: the pause window
-- ---------------------------------------------------------------------------
do
    local reads, count = 0, 3
    PauseBuggedModList = { a = true }
    local env = { MM = { modCount = function() return count end, pauseMods = function() reads = reads + 1; return { reads } end } }
    run(env, "pauseModsKept", cut(ROOT, "ZeD_MainMenu.lua", "function MM.pauseModsKept("))
    local win = {}
    local a = env.MM.pauseModsKept(win)
    check("pause mods: read once", env.MM.pauseModsKept(win) == a and reads == 1)
    PauseBuggedModList.b = true; env.MM.pauseModsKept(win); check("pause mods: a mod with a new error", reads == 2)
    count = 4; env.MM.pauseModsKept(win); check("pause mods: another number of mods", reads == 3)
    PauseBuggedModList = nil; env.MM.pauseModsKept(win); check("pause mods: no errors' list", reads == 4)

    local ran, saved, during, shown = 0, 0, nil, false
    local e2 = { MM = { ctx = {}, pointer = function() ran = ran + 1 end }, blocked = function() return false end, ZeD_MMWindow = {},
        ZeD_Window = { update = function() if during then during() end end },
        ZeD = { currentBase = "dark", currentAccent = 1, currentSize = "M" }, PZAPI = { ModOptions = { save = function() saved = saved + 1 end } } }
    run(e2, "update", cut(ROOT, "ZeD_MainMenu.lua", "function ZeD_MMWindow:update("))
    local p = setmetatable({ kind = "pause", isReallyVisible = function() return shown end }, { __index = e2.ZeD_MMWindow })
    p:update(); check("pause: hidden, it rests", ran == 0)
    shown = true; p:update(); check("pause: shown, it runs", ran == 1 and saved == 0)
    during = function() e2.ZeD.currentAccent = 2 end; p:update(); check("pause: another accent is saved", saved == 1)
    during = nil; p:update(); check("pause: nothing changed, nothing saved", saved == 1)
    during = function() e2.ZeD.currentSize = "L" end; p:update()
    during = function() e2.ZeD.currentBase = "light" end; p:update()
    check("pause: another size and theme are saved", saved == 3)
    local m = setmetatable({ kind = "main", isReallyVisible = function() return false end }, { __index = e2.ZeD_MMWindow })
    during = function() saved = 50 end; m:update(); check("main menu: its windows update as before", saved == 50)
end

-- ---------------------------------------------------------------------------
-- c31-S3: a server's Workshop items
-- ---------------------------------------------------------------------------
do
    local asked = 0
    local function rowsOf(root)
        local env = { MM = {}, s = function(v) return v == nil and "" or tostring(v) end }
        run(env, "wsItemRows", cut(root, "ZeD_MainMenuJoinMore.lua", "function MM.wsItemRows("))
        return env.MM.wsItemRows
    end
    local items = {}
    for i = 1, 300 do
        local d = nil
        if i % 7 ~= 0 then
            d = { getTitle = function() asked = asked + 1; return "Mod " .. i end, getFileSize = function() return i * 1024 * 1024 end,
                  getState = function() return "Subscribed" end }
        end
        items[i] = { text = "t" .. i, item = { id = "id" .. i, details = d } }
    end
    local scr = { listbox = { items = items } }
    local new = rowsOf(ROOT)
    local all = new(scr)
    if OLD then check("items: every row as before", show(all) == show(rowsOf(OLD)(scr))) end
    asked = 0
    local some = new(scr, 41, 50)
    check("items: only the rows in view are read", asked <= 10 and asked > 0, asked)
    check("items: every row is there", #some == 300 and some[300].key == all[300].key and some[1].id == "id1")
    local ok = true
    for i = 41, 50 do if show(some[i]) ~= show(all[i]) then ok = false end end
    check("items: the rows in view hold the same words", ok)
    check("items: no list", #new(nil) == 0 and #new({}, 1, 5) == 0)
end

-- ---------------------------------------------------------------------------
-- c34-S4: a save's mods;  c34-S8: its delete;  c38-S6: the list's pictures
-- ---------------------------------------------------------------------------
do
    local asked = 0
    local env = { ZeD_MMLoad = {}, getModInfoByID = function(id)
        asked = asked + 1
        if id == "gone" then return nil end
        return { isAvailable = function() return id ~= "off" end, getName = function() return "Mod " .. id end }
    end }
    run(env, "saveMods", cut(ROOT, "ZeD_MainMenuSaves.lua", "function ZeD_MMLoad:saveMods("))
    local L = env.ZeD_MMLoad
    local s = { activeMods = { getMods = function() return jl({ "a", "gone", "b", "off" }) end } }
    local n, m, t = L:saveMods(s)
    check("save mods: the names and the missing", t == "Mod a, Mod b" and table.concat(m, ",") == "gone,Mod off" and #n == 2, t)
    L:saveMods(s); check("save mods: asked once", asked == 4, asked)
    s.activeMods = { getMods = function() return jl({ "z" }) end }
    check("save mods: another list", select(3, L:saveMods(s)) == "Mod z" and asked == 5)
    s._mods = nil; L:saveMods(s); check("save mods: dropped by Choose mods", asked == 6)
    check("save mods: a save with none", select(3, L:saveMods({})) == "" and #L:saveMods({}) == 0)
end
do
    local loads, order, queue = 0, {}, {}
    local lb = { items = { { text = "Sandbox/one" }, { text = "Sandbox/two" } }, selected = 1 }
    local ls = { listbox = lb, listCache = {}, configPanel = {}, isVisible = function() return false end, setVisible = function() end }
    local env = {
        ZeD = { Compat = { refuses = function() return true end },
                GameCall = { needed = function() return true end, call = function(_, fn, _, o) queue[#queue + 1] = { fn = fn, o = o }; return true end } },
        MainScreen = { instance = { loadScreen = ls } },
        LoadGameScreen = { instance = ls, setSaveGamesList = function() lb.selected = 1; order[#order + 1] = "read" end,
            onDeleteModalClick = function() order[#order + 1] = "delete " .. lb.items[lb.selected].text end },
        require = function() end, print = function() end,
    }
    setmetatable(env, { __index = _G })
    local src = read(ROOT, "ZeD_SaveAccess.lua")
    -- (the game's answer to a mod: every direct call is refused; ZeD.Compat's word is what direct() reads)
    local fn = assert(loadstring(src, "=SaveAccess"))
    setfenv(fn, env)
    local ok, err = pcall(fn)
    check("delete: the file loads", ok, err)
    local SA = env.ZeD.SaveAccess
    local function pass()
        local q = queue
        queue = {}
        for _, c in ipairs(q) do c.fn(); if c.o.done then c.o.done() end end
    end
    local done = 0
    SA.reread()
    SA.delete("Sandbox/two", function(good) done = done + (good and 1 or 100) end)
    pass(); pass(); pass()
    check("delete: it waits for a read already asked for", order[1] == "read" and order[2] == "delete Sandbox/two" and done == 1,
        table.concat(order, ", ") .. " / " .. done)
    order = {}
    SA.delete("Sandbox/two", function() done = done + 1 end); pass()
    check("delete: with no read under way, at once", order[1] == "delete Sandbox/two" and done == 2, table.concat(order, ", "))

    -- six pictures the save has made again (ownPicture alone, its lists handed in)
    local pics, stale = {}, {}
    for i = 1, 6 do pics["p" .. i], stale["p" .. i] = { i = i }, true end
    local e2 = { SA = {}, pics = pics, picStale = stale, missingAt = {}, picPath = function(k) return k end,
        nowMs = function() return now end, Texture = { reload = function() loads = loads + 1 end } }
    run(e2, "ownPicture", "local reloadedAt = nil", cut(ROOT, "ZeD_SaveAccess.lua", "function SA.ownPicture("))
    local kept = true
    for i = 1, 6 do if e2.SA.ownPicture("p" .. i, true) ~= pics["p" .. i] then kept = false end end
    check("pictures: one is read again in a frame, the rest show what they had", loads == 1 and kept, loads)
    for _ = 1, 8 do now = now + 31; for i = 1, 6 do e2.SA.ownPicture("p" .. i, true) end end
    check("pictures: all six in turn, each once", loads == 6, loads)
    stale.p1, stale.p2, loads = true, true, 0
    now = now + 100
    e2.SA.ownPicture("p1", true); e2.SA.ownPicture("p2")
    check("pictures: the picked save's own does not wait", loads == 2, loads)
end

-- ---------------------------------------------------------------------------
-- c34-S5, c34-S6: the bindings' editor, the button map's labels and the sounds
-- ---------------------------------------------------------------------------
do
    local F = "ZeD_MainMenuOptionsSub.lua"
    local walks = 0
    local function view(e) return { find = e } end
    local ed = { gameOptionControllerTab = { controllerTestPanel = "test" } }
    local o = { tabs = { viewList = { { view = view(nil) }, { view = view(ed) } } } }
    local env = { MM = {}, mo = function() return o end, findType = function(v) walks = walks + 1; return v.find end }
    run(env, "padEditor", "local padEd = nil", cut(ROOT, F, "function MM.padEditor("))
    local function same(e, t, p) return e == ed and t == ed.gameOptionControllerTab and p == "test" end
    check("pad editor: found", same(env.MM.padEditor()) and walks == 2)
    check("pad editor: looked for once", same(env.MM.padEditor()) and walks == 2)
    o = { tabs = { viewList = { { view = view(ed) } } } }
    check("pad editor: the screen made anew", same(env.MM.padEditor()) and walks == 3)
    o = { tabs = { viewList = { { view = view(nil) } } } }
    check("pad editor: none, asked again each time", env.MM.padEditor() == nil and env.MM.padEditor() == nil and walks == 5)
    o = nil; check("pad editor: no screen", env.MM.padEditor() == nil)

    local cats, sounds = 0, 0
    local e2 = { MM = { soundCategories = function() cats = cats + 1; return { { id = "a" }, { id = "b" } } end,
                        soundsIn = function(c) sounds = sounds + 1; return { c } end } }
    local f = run(e2, "sounds", cut(ROOT, F, "local function sndKept("), cut(ROOT, F, "local function sndRows("), "return { sndKept, sndRows }")
    local win = {}
    f[1](win); f[1](win); f[2](win, "a"); f[2](win, "a"); f[2](win, "b")
    check("sounds: a category's sounds are read once", cats == 1 and sounds == 2 and f[2](win, "b")[1] == "b")
    check("sounds: no category", #f[2](win, nil) == 0)
    win._sndKept = nil; f[2](win, "a"); check("sounds: each opening reads afresh", cats == 2 and sounds == 3)

    local els, laid, state = 0, 0, { b = {} }
    local e3 = { ZeD = { Text = Text, T = { px = 1 } },
        MM = { now = function() return now end, padElements = function() els = els + 1; return {} end, padState = function() return state end, padLive = function() end },
        ARMS = { "up", "left" }, PAD_PARTS = {}, byRole = function() return {} end,
        PF = { anchors = function() return {} end, layout = function() laid = laid + 1; return { n = laid } end } }
    -- (its helpers of the same file, which measure one label each)
    setmetatable(e3, { __index = function(_, k) if _G[k] ~= nil then return _G[k] end return function() return {} end end })
    local pf = run(e3, "padLabels", lineOf(ROOT, F, "local PAD_KEEP_MS"), cut(ROOT, F, "local function padLabels("), "return padLabels")
    local w3 = {}
    local function again(what, change, w, h, set)
        local n = laid
        change()
        pf(w3, w or 100, h or 100, set or "xbox")
        local made, m = laid > n, laid
        pf(w3, w or 100, h or 100, set or "xbox")
        check("pad map: " .. what, made and laid == m, n .. " " .. m .. " " .. laid)
    end
    local function none() end
    again("laid out once", none)
    again("a binding edited here", function() e3.MM._padRev = 1 end)
    again("a D-pad arm held", function() state.b.left = true end)
    again("and let go", function() state.b.left = nil end)
    again("other measures or words", function() EP = EP + 1 end)
    again("another theme", function() e3.ZeD.T = { px = 1 } end)
    again("a second gone by", function() now = now + 1000 end)
    again("another width", none, 120)
    again("another height", none, 120, 90)
    again("another set of pictures", none, 120, 90, "ps")
end

-- ---------------------------------------------------------------------------
-- the Options window's look at the game's pages every two seconds, one page a call
-- ---------------------------------------------------------------------------
do
    local marks, builds, most, st = 0, 0, 0, ""
    local F = "ZeD_MainMenuOptions.lua"
    local env = { ZeD_MMOptions = {}, ZeD = {}, MM = { now = function() return now end,
        optionPageSig = function(v) marks = marks + 1; return tostring(v.n) end,
        optionGroups = { stateKey = function() return st end, build = function() builds = builds + 1; return { b = builds } end } } }
    run(env, "groupCache", cut(ROOT, F, "function ZeD_MMOptions:groupCache("), cut(ROOT, F, "function ZeD_MMOptions:vpagesSig("))
    local views = {}
    for i = 1, 4 do views[i] = { view = { n = i } } end
    local w = setmetatable({ vpages = function() local t = {}; for i, v in ipairs(views) do t[i] = v end return t end,
                             vrowsFor = function() return {} end }, { __index = env.ZeD_MMOptions })
    w:groupCache(); w:groupCache()
    check("options: built once", builds == 1)
    now = now + 2000
    for _ = 1, 4 do marks = 0; w:groupCache(); most = math.max(most, marks) end
    check("options: one page counted a call", most == 1 and builds == 1, most .. " " .. builds)
    marks = 0; w:groupCache(); check("options: then two seconds' rest", marks == 0)
    now = now + 2000; views[4].view.n = 40
    for _ = 1, 4 do w:groupCache() end
    check("options: a changed page builds again", builds == 2 and w:groupCache().rows.b == 2)
    now = now + 2000; w:groupCache(); st = "x"
    check("options: another state builds at once, in the middle of a look too", w:groupCache().rows.b == 3)
    env.ZeD.Options = { rev = 1 }; w:groupCache(); check("options: an add-on's group builds at once", builds == 4)
    st = "y"; w:groupCache(); check("options: and another state right after a look", builds == 5)
    now = now + 2000; views[5] = { view = { n = 5 } }
    for _ = 1, 5 do w:groupCache() end
    check("options: a page more builds again", builds == 6, builds)
end

-- ---------------------------------------------------------------------------
-- c35-S6, c35-S7: the Workshop window;  c35-S3: a server's files
-- ---------------------------------------------------------------------------
do
    local subs = 0
    local F = "ZeD_MainMenuWorkshop.lua"
    -- (the game remembers a name that was not there: the same name is never found later)
    local pics, missed = {}, {}
    local env = { ZeD_MMWorkshop = {}, BB = { LIMIT = 8000 }, getTexture = function(p)
        if missed[p] then return nil end
        if not pics[p] then missed[p] = true end
        return pics[p]
    end }
    run(env, "descRoom", lineOf(ROOT, F, "local PV_TRIES"), cut(ROOT, F, "function ZeD_MMWorkshop:descRoom("),
        cut(ROOT, F, "function ZeD_MMWorkshop:checkPreview("), cut(ROOT, F, "function ZeD_MMWorkshop:setDescription("))
    local function item(desc, id)
        local it = { d = desc, id = id }
        function it:getSubmitDescription() subs = subs + 1; return self.d .. (self.d ~= "" and "\n\n" or "") .. "Workshop ID: " .. tostring(self.id or "null") end
        function it:getDescription() return self.d end
        function it:setDescription(d) self.d = d end
        function it:getID() return self.id end
        function it:getFolderName() return "f" end
        return it
    end
    local a, b = item("words", "1234567890"), item("", nil)
    local w = setmetatable({ unsaved = {}, item = function(self) return self.it end, it = a }, { __index = env.ZeD_MMWorkshop })
    local function fresh() local k = w._roomKept; w._roomKept = nil; local r = w:descRoom(); w._roomKept = k; return r end
    local r1 = w:descRoom()
    subs = 0
    check("workshop: the room, asked once", w:descRoom() == r1 and subs == 0 and r1 == 8000 - 2 - 23, r1)
    w.it = b; check("workshop: another folder", w:descRoom() == fresh() and subs == 2, subs)
    w.it = a; subs = 0; w:setDescription("other"); w:descRoom(); check("workshop: another description asks again", subs == 1)
    w.it = nil; check("workshop: no folder", w:descRoom() == 8000)
    for _, name in ipairs({ "checkContents", "apply", "onCreated" }) do
        check("workshop: " .. name .. " drops the room", cut(ROOT, F, "function ZeD_MMWorkshop:" .. name .. "("):find("self._roomKept = nil", 1, true) ~= nil)
    end
    -- the preview's tries
    local function pic(path) return { getPreviewImage = function() return path end } end
    local none, other = pic("C:/w/none/preview.png"), pic("C:/w/other/preview.png")
    for _ = 1, 130 do w:checkPreview(none) end
    local function names(dir)
        local n = 0
        for k in pairs(missed) do if k:find(dir, 1, true) then n = n + 1 end end
        return n
    end
    check("workshop: a folder with no picture stops asking under new names", names("/none/") == 121 and w._pvTex == nil, names("/none/"))
    pics["C:/w/other/.\\preview.png"] = "tex"
    w:checkPreview(other); check("workshop: another folder has its own tries", w._pvTex == "tex")
    w:checkPreview(other); check("workshop: and keeps the name that found it", w._pvTex == "tex" and names("/other/") == 1, names("/other/"))
    -- two folders with no picture, looked at in turn; then the first is given one, under any name not asked before
    local p1, p2 = pic("C:/w/p1/preview.png"), pic("C:/w/p2/preview.png")
    for _ = 1, 5 do w:checkPreview(p1) end
    w:checkPreview(p2)
    for i = 1, 40 do pics["C:/w/p1/" .. string.rep(".\\", i) .. "preview.png"] = "late" end
    w:checkPreview(p1); check("workshop: a picture added to a folder come back to is found at once", w._pvTex == "late")
    w:checkPreview(nil); check("workshop: no item", w._pvTex == nil)
end
do
    local F = "ZeD_MainMenuServer.lua"
    local asks, there = 0, { [".ini"] = true, ["_SandboxVars.lua"] = true }
    local function files(root)
        local env = { ZeD_MMServer = {},
            ZeD = { T = { fontF2 = "F2", px = function(v) return v end, text = { r = 1, g = 1, b = 1 } }, Atoms = { truncateText = function(s) return s end } },
            MM = { now = function() return now end, fontH = function() return 10 end },
            getServerSettingsManager = function()
                return { getNameInSettingsFolder = function(_, n) return "S/" .. n end, getSuffixes = function() return jl({ ".ini", "_SandboxVars.lua", "_zombies.ini" }) end }
            end,
            serverFileExists = function(n) asks = asks + 1; return there[n:sub(4)] or false end }
        run(env, "drawFiles", cut(root, F, "function ZeD_MMServer:drawFiles("))
        return setmetatable({ drawText = function(self, s, x, y) self.log[#self.log + 1] = s .. "@" .. x .. "," .. y end }, { __index = env.ZeD_MMServer })
    end
    local function draw(win, name, src)
        win.log = {}
        local y = win:drawFiles(name, 1, 2, 100, src)
        return table.concat(win.log, " ") .. " " .. y
    end
    local w = files(ROOT)
    local o = OLD and files(OLD)
    if o then
        check("files: as before", draw(w, "srv", "srv") == draw(o, "srv", "srv"))
        check("files: a new server's as before", draw(w, "new", nil) == draw(o, "new", nil))
    end
    draw(w, "srv", "srv"); asks = 0
    check("files: the disk is not asked again", draw(w, "srv", "srv"):find("S/srv.ini", 1, true) ~= nil and asks == 0)
    there["_zombies.ini"] = true; now = now + 1000
    check("files: a second later it is", draw(w, "srv", "srv"):find("_zombies", 1, true) ~= nil and asks == 3)
    draw(w, "srv", "abc"); check("files: another server", asks == 6)
    check("files: a press asks again", cut(ROOT, F, "function ZeD_MMServer:act("):find("self._filesKept = nil", 1, true) ~= nil)
end

print(string.format("speed_menu_sim: %d checks, %d failed", checks, failed))
os.exit(failed == 0 and 0 or 1)
