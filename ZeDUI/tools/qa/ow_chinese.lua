-- ZeDUI/tools/qa/ow_chinese.lua  (Dec 23 2026, QA; tag ow_chinese): IN GAME with the game set to Simplified Chinese (-Language CN), single
-- player, after zedqa_prelude.lua and rt_kit.lua, with key_post.ps1 beside it. Row 158 of the punch list: a Chinese line the game itself
-- speaks, in ZeD's bubble. The line is the shout: a tap of its key (Q) makes the character say one of three, by chance. Two of them have
-- the letter U+8FD9, which the game's own Chinese face lacks (it is a traditional set), so the key is tapped until one of those comes.
-- Two pictures to read by eye. Nothing is changed but the pointer's place and the windows, which are shut for the pictures and put back.
if not RT then error("ow_chinese: rt_kit.lua first") end
local Q = RT.make("ow_chinese")
Q.maxMs = 150000
local S = { p = RT.p, pn = RT.pn, heard = {}, drawn = {}, taps = 0 }
local KEYS = { "IGUI_PlayerText_Callout1New", "IGUI_PlayerText_Callout2New", "IGUI_PlayerText_Callout3New" }
local SIMPLE = 0x8FD9
local B, X = ZeD.Bubbles, ZeD.Text

-- a line's letters as numbers, for the console (it can't be trusted with the letters themselves)
local function codes(s)
    local o = {}
    for i = 1, #s do o[#o + 1] = tostring(string.byte(s, i)) end
    return table.concat(o, " ")
end
local function has(s, c)
    for i = 1, #s do if string.byte(s, i) == c then return true end end
    return false
end
-- how many of a line's letters past ASCII a face has, and how many there are
local function letters(face, s)
    local n, got = 0, 0
    for i = 1, #s do
        if string.byte(s, i) >= 128 then
            n = n + 1
            if X.realTM():MeasureStringX(face, string.sub(s, i, i)) > 0 then got = got + 1 end
        end
    end
    return got, n
end

Q.step(1, function()
    ZEDQA_HOME("ow_chinese")
    ZEDQA_SPEED(1)
    S.pairWas = RT.isOpen()
    RT.pairShut()
end)
Q.step(60, function()
    local lang = tostring(Translator.getLanguage():name())
    S.lines = {}
    for _, k in ipairs(KEYS) do S.lines[B.clean(getText(k))] = k end
    S.dead = not (string.find(lang, "CN", 1, true) and has(getText(KEYS[2]), SIMPLE))
    Q.check(not S.dead, "set-up: the game speaks Simplified Chinese (start with -Language CN)", "language " .. lang .. ", its second shout is " .. codes(getText(KEYS[2])))
    if ZeD.Safe and ZeD.Safe.on() then S.dead = true; Q.check(false, "set-up: safe mode is off", "it is on: the game draws its own line") end
    if S.dead then return end
    S.realDraw = X.draw
    X.draw = function(el, f, str, ...)
        S.drawn[str] = (S.drawn[str] or 0) + 1
        return S.realDraw(el, f, str, ...)
    end
    print("ZEDQA MOUSE MOVE 40 40")
end)

for i = 1, 9 do
    Q.step(30, function()
        if S.dead or S.got then return end
        S.before = B._sp[S.pn]
        S.taps = S.taps + 1
        print("ZEDQA KEY " .. getCore():getKey("Shout"))
    end)
    Q.waitFor(2, 300, function() return S.dead or S.got or (B._sp[S.pn] ~= nil and B._sp[S.pn] ~= S.before) end, function(ok)
        if S.dead or S.got then return end
        local sp = B._sp[S.pn]
        if not ok then
            if i == 1 then
                S.dead = true
                Q.check(false, "a tap of the shout's key puts a bubble over his head (is key_post.ps1 running?)", "none in five seconds")
            end
            return
        end
        S.heard[#S.heard + 1] = tostring(S.lines[sp.text] or codes(sp.text))
        if S.lines[sp.text] == nil then S.other = sp.text end
        if has(sp.text, SIMPLE) then S.got = sp; S.gotText = sp.text end
    end)
    -- (its bubble is up and still: the picture, with the line it shows)
    Q.step(12, function()
        if S.dead or not S.got or S.pic then return end
        S.pic = true
        S.times = S.drawn[S.got.lines[1]] or 0
        getCore():TakeFullScreenshot("zqa_ow_cn_shout.png")
    end)
    -- (the bubble of a line without the letter leaves before the next tap)
    Q.waitFor(5, 600, function() return S.dead or S.got or B._sp[S.pn] == nil end, function() end)
end

Q.step(20, function()
    if S.dead then return end
    if not Q.check(S.got ~= nil, "one of the shouts with a simplified letter came", S.taps .. " taps: " .. table.concat(S.heard, ", ")) then S.dead = true; return end
    Q.check(S.other == nil, "each shout in the bubble is the game's own line, letter for letter", S.other and codes(S.other) or table.concat(S.heard, ", "))
    local face = X.faceFor(ZeD.Font.sdf.stat, S.gotText, 1)
    local got, n = letters(face, S.gotText)
    local small = letters(UIFont.Small, S.gotText)
    Q.check(n >= 3 and got == n, "the face the bubble draws the line in has every letter of it", got .. " of " .. n .. " letters (the game's own Chinese face has " .. small .. ")")
    Q.check(S.times > 0 and B.textW(S.got.lines[1]) > 0, "the bubble was drawn with that line: read zqa_ow_cn_shout.png, a white bubble over his head with "
        .. (S.lines[S.gotText] == KEYS[2] and "four signs, 'look here' (kan zhe li), and" or "six signs, the first alone, then five, and") .. " no gap or box in it",
        S.times .. " times, " .. B.textW(S.got.lines[1]) .. " units wide")
end)

Q.mark()
Q.step(2, function()
    if S.realDraw then X.draw = S.realDraw end
    print("ZEDQA MOUSE FREE")
    if S.pairWas then RT.pairOpen() end
end)
Q.start()
