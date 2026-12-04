-- ZeDUI/tools/qa/lifestyle_playlist.lua  (Dec 3 2026, QA; tag lsj): IN GAME, with ZeD and Lifestyle: Hobbies, ONLY ON
-- THE THROWAWAY SAVE Saves/Sandbox/ZeD-Shots-LsZed (lifestyle_side_run.ps1 -Man lifestyle_hobbies_zed.txt makes and
-- deletes it). Build 4c2567ca6, punch 284 piece 6, part 2: the mod's playlists as a ZeD window, its import question
-- as ZeD's.
--   W. A powered jukebox's My Playlists > Manage Playlists (the mod's own menu call, JukeboxMenu.onManagePlaylist)
--      opens ZeD's window titled My Playlists, not the mod's: 4 playlist tabs, 13 styles (TM/CUSTOM off without
--      True Music), the style's songs, the playlist's name and songs, the band with Cancel and Save.
--   M. The mouse (the window's own press and release at each control's middle): pick and Add, a double click adds,
--      pick and Remove, a double click removes, Listen and Stop, Find, a style, TM/CUSTOM does nothing, the tabs and
--      the name (20 letters), Save keeps all four, Clear and Reset (the saved songs back), Cancel keeps nothing,
--      Escape and the close box close it.
--   P. The pad (PL.qaJoy, Build's hook: the window's controller look and its pad calls without a controller): lands
--      on the first song, Down steps, A adds, Right goes to the playlist, X listens and stops, A removes there, Left
--      goes back to the songs and on to the styles, Down onto TM/CUSTOM puts its reason on the help line and A does
--      nothing, Up off the styles reaches the tabs (A opens one), Up from the songs reaches Find (A: the pad
--      keyboard), Right from Find reaches the name (A: the pad keyboard), B is Cancel.
--   I. Import Playlist > To <playlist>: over one with songs, ZeD's question with the mod's lines (not the mod's
--      panel); No keeps it, Yes copies the jukebox's songs and the mod's two halo lines say how many. Into an empty
--      playlist, the mod's own (no question).
-- The player's playlists are put back at the end; the jukebox is taken away. Pictures lsjz_NN_<what>.png.
-- grep "ZEDQA lsj".
local TAG = "lsj"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0, helps = {}, halos = {}, osk = {} }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("lsjz_%02d_%s", S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local function now() return getTimestampMs() end
local p = getPlayer()
local pn = p and p:getPlayerNum() or 0

-- the mod's styles and the genre its add-on loader gives each (JukeboxCustomTracksLoader's getAvailableGenres)
local STYLES = { { "Disco", "cdisco" }, { "RB", "crbsoul" }, { "Metal", "cmetal" }, { "Salsa", "csalsa" }, { "Pop", "cpop" },
    { "Beach", "cbeach" }, { "Classical", "cclassical" }, { "Country", "ccountry" }, { "Holiday", "choliday" },
    { "Jazz", "cjazz" }, { "Muzak", "cmuzak" }, { "Rap", "crap" }, { "Reggae", "creggae" }, { "Rock", "crock" },
    { "World", "cworld" } }
local PL = ZeD and ZeD.ModSupport and ZeD.ModSupport.LifestylePlaylist
local PR = ZeD and ZeD.Prompt
local J = JukeboxMenu
local function tr(k, ...) return ZeD.tr(k, ...) end

local function errTotal()
    local n = 0
    pcall(function()
        for _, c in pairs(ZeD.ErrorBox.errorsBySource()) do n = n + (tonumber(c) or (type(c) == "table" and #c) or 0) end
    end)
    return n
end
local function waitFor(pred, ms, name)
    return function()
        if not S.ok then return end
        S.w0 = S.w0 or now()
        local ok, r = pcall(pred)
        if ok and r then S.w0 = nil; S[name] = true; return end
        if now() - S.w0 < ms then return "wait" end
        S.w0 = nil
        S[name] = false
    end
end
local function shown(tp)
    local n = 0
    pcall(function()
        local ui = UIManager.getUI()
        for i = 0, ui:size() - 1 do
            local t = ui:get(i):getTable()
            if t and t.Type == tp and t:isVisible() then n = n + 1 end
        end
    end)
    return n
end
local function rect(e)
    local d = "?"
    pcall(function() d = string.format("%d,%d %dx%d", e:getAbsoluteX(), e:getAbsoluteY(), e:getWidth(), e:getHeight()) end)
    return d
end
local function onScreen(e)
    local ok = false
    pcall(function()
        local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
        ok = e:getAbsoluteX() >= 0 and e:getAbsoluteY() >= 0 and e:getAbsoluteX() + e:getWidth() <= sw and e:getAbsoluteY() + e:getHeight() <= sh
    end)
    return ok
end
local function top()
    local t = nil
    pcall(function() t = PR.top() end)
    return t
end
local function pauseUp()
    local up = false
    pcall(function() local ms = MainScreen and MainScreen.instance; up = ms ~= nil and ms.inGame == true and ms:isVisible() end)
    return up and true or false
end
-- the key Escape as the game hands it on (ZeD's hook on the game's pause toggle; Dec 4: the window's own key release
-- is gone, 496e185ef)
local function escape() pcall(ToggleEscapeMenu, Keyboard.KEY_ESCAPE) end
local function focused(box)
    local f = false
    pcall(function() f = box:isFocused() end)
    return f and true or false
end

-- the window and its controls (the window's own hits, rebuilt each frame it draws)
local function win()
    local w = PL and PL.win[pn]
    if w and not w._done then return w end
    return nil
end
local function hitOf(w, pred)
    for _, h in ipairs(w and w._hits or {}) do if pred(h) then return h end end
    return nil
end
local function rowHit(w, list, i) return hitOf(w, function(h) return h.kind == "row" and h.list == list and h.i == i end) end
local function btnHit(w, id) return hitOf(w, function(h) return h.kind == "btn" and h.id == id end) end
local function tabHit(w, n) return hitOf(w, function(h) return h.kind == "tab" and h.n == n end) end
local function click(w, h)
    if not (w and h) then return false end
    local x, y = h.x + math.floor(h.w / 2), h.y + math.floor(h.h / 2)
    w:onMouseDown(x, y)
    w:onMouseUp(x, y)
    return true
end
local function songs(w) return PL.left(w.s) end
local function plist(w) return PL.cur(w.s).songs end
local function has(list, x)
    for _, v in ipairs(list or {}) do if v == x then return true end end
    return false
end
local function same(a, b)
    a, b = a or {}, b or {}
    if #a ~= #b then return false end
    for i = 1, #a do if a[i] ~= b[i] then return false end end
    return true
end
local function copy(list)
    local out = {}
    for i = 1, #(list or {}) do out[i] = list[i] end
    return out
end
local function copyLists(data)
    if type(data) ~= "table" then return nil end
    local out = {}
    for n = 1, 4 do
        local d = data[n] or {}
        out[n] = { name = d.name, songs = copy(d.songs) }
    end
    return out
end
local function freshLists()
    local out = {}
    for n = 1, 4 do out[n] = { name = "Playlist" .. n, songs = {} } end
    return out
end
local function promptsText(w)
    local out = {}
    local ok, list = pcall(function() return w:getFooterPrompts() end)
    for _, pr in ipairs(ok and list or {}) do
        if type(pr) == "string" then out[#out + 1] = "[" .. pr .. "]" else out[#out + 1] = tostring(pr.glyph) .. " " .. tostring(pr.label) end
    end
    return table.concat(out, ", ")
end
local function md() return p:getModData() end
local function data() return md().LSJukeboxCustomPlaylist end

-- the help line's words (ZeD.Help.set, watched), the mod's halo lines, the pad keyboard (a stand-in that records)
local realHelpSet = ZeD and ZeD.Help and ZeD.Help.set
local function watchHelp(on)
    if not realHelpSet then return end
    if on then
        ZeD.Help.set = function(panel, text)
            if text and text ~= "" then
                S.helps[#S.helps + 1] = tostring(text)
                if #S.helps > 60 then table.remove(S.helps, 1) end
            end
            return realHelpSet(panel, text)
        end
    else
        ZeD.Help.set = realHelpSet
    end
end
local function helpHas(words)
    for i = #S.helps, 1, -1 do if S.helps[i]:find(words, 1, true) then return true, S.helps[i] end end
    return false, S.helps[#S.helps] or "(none)"
end
local realHalo = HaloTextHelper and HaloTextHelper.addGoodText
local function watchHalo(on)
    if not realHalo then return end
    if on then
        HaloTextHelper.addGoodText = function(pl, text, ...)
            S.halos[#S.halos + 1] = tostring(text)
            return realHalo(pl, text, ...)
        end
    else
        HaloTextHelper.addGoodText = realHalo
    end
end
local realOSK = OnScreenKeyboard and OnScreenKeyboard.Show
local function stubOSK(on)
    if not realOSK then return end
    if on then
        OnScreenKeyboard.Show = function(pnum, entry, jd)
            S.osk[#S.osk + 1] = entry
            return nil
        end
    else
        OnScreenKeyboard.Show = realOSK
    end
end

-- a jukebox by the character: the mod's tile when one is found (CustomName Jukebox), else a stand-in picture
local SPR_FALLBACK = "LS_Painting_6_2_36"
local function jukeboxSprite()
    for _, sheet in ipairs({ "recreational_01", "LS_Misc", "LS_Misc_1", "LS_Misc_2", "LS_Disco", "location_entertainment_theatre_01", "furniture_misc_01" }) do
        for i = 0, 63 do
            local name = sheet .. "_" .. i
            local spr = getSprite(name)
            local props = spr and spr:getProperties()
            local cn = nil
            if props then pcall(function() if props:has("CustomName") then cn = props:get("CustomName") end end) end
            if cn == "Jukebox" then return name, true end
        end
    end
    return SPR_FALLBACK, false
end
local function placeJukebox()
    local sq = getCell():getGridSquare(math.floor(p:getX()) + 1, math.floor(p:getY()), math.floor(p:getZ()))
    if not sq then return nil end
    local name, real = jukeboxSprite()
    local obj = nil
    pcall(function() obj = IsoObject.new(getCell(), sq, name) end)
    if not obj then return nil end
    pcall(function() sq:AddTileObject(obj) end)
    S.jbSprite, S.jbReal = name, real
    return obj
end
local function unplace(obj)
    if not obj then return end
    pcall(function() local sq = obj:getSquare(); if sq then sq:RemoveTileObject(obj) end end)
end
local function manage() J.onManagePlaylist(p, S.jb, "manage") end

-- ============================================================================
-- W. the window
-- ============================================================================
step(30, function()
    S.ok = p ~= nil and PL ~= nil and PR ~= nil and J ~= nil and J.onManagePlaylist ~= nil
    check(S.ok, "the game with ZeD's Lifestyle playlists and the mod's jukebox menu",
        "ZeD playlists " .. tostring(PL ~= nil) .. ", the mod's menu " .. tostring(J ~= nil))
    if not S.ok then return end
    S.err0 = errTotal()
    check(PL.inZeD(), "ZeD shows the playlists (not in its safe mode)")
    check(J._zedPlaylist ~= nil, "ZeD has the mod's Manage Playlists and Import")
    -- the player's playlists: kept to put back, four empty ones for the test (the mod's own shape)
    S.origLists = copyLists(md().LSJukeboxCustomPlaylist)
    md().LSJukeboxCustomPlaylist = freshLists()
    -- the playlists' songs are the mod's custom lists (JukeboxTracksCustom/<style>), which only a music add-on fills
    -- (True Music's cassettes, or a track pack through PlayJukeboxCustomTracks); with none they are empty in the
    -- mod's own window too. An empty list is filled here the add-on way, from the mod's own jukebox tracks, and
    -- emptied again at the end.
    S.seeded = {}
    local seeded = {}
    for _, g in ipairs(STYLES) do
        local okC, custom = pcall(require, "JukeboxTracksCustom/" .. g[1])
        local okB, base = pcall(require, "JukeboxTracks/" .. g[1])
        if okC and type(custom) == "table" and #custom == 0 and okB and type(base) == "table" then
            for _, v in ipairs(base) do
                if v and v.sound then custom[#custom + 1] = { genre = g[2], sound = v.sound, length = v.length or 0 } end
            end
            if #custom > 0 then S.seeded[#S.seeded + 1] = custom; seeded[#seeded + 1] = g[1] .. " " .. #custom end
        end
    end
    say("the custom song lists filled the add-on way: " .. (#seeded > 0 and table.concat(seeded, ", ") or "none (an add-on filled them)"))
    S.disco = PL.songs("Disco", {}, "")
    check(#S.disco >= 8, "the mod's Disco songs are there", #S.disco .. " songs")
    if #S.disco < 8 then S.ok = false; return end
    S.jb = placeJukebox()
    check(S.jb ~= nil, "a jukebox by the character", tostring(S.jbSprite) .. (S.jbReal and " (the mod's jukebox)" or " (a stand-in picture: no jukebox tile found)"))
    if not S.jb then S.ok = false; return end
    local jmd = S.jb:getModData()
    jmd.OnOff = "on"
    jmd.customPlaylist = { S.disco[1], S.disco[2], S.disco[3] }
    if not PL.jukeboxOK(S.jb) then
        -- no power on this square: the mod's own rule lets the grid run until its shut-off day (Lua only, put back)
        S.elec = SandboxVars.ElecShutModifier
        local nights = 0
        pcall(function() nights = getGameTime():getNightsSurvived() end)
        SandboxVars.ElecShutModifier = nights + 30
        say("no power on the square: the grid's shut-off moved to night " .. (nights + 30) .. " for the test")
    end
    check(PL.jukeboxOK(S.jb), "the jukebox is on and powered, as the mod asks")
    watchHelp(true)
    watchHalo(true)
    manage()
end)
step(1, waitFor(function() return win() ~= nil end, 3000, "open"))
step(10, function()
    if not S.ok then return end
    local w = win()
    check(w ~= nil, "W1. Manage Playlists opens ZeD's window", w and rect(w) or "none")
    check(shown("LSPlaylistMenu") == 0, "W1. the mod's own playlists window does not show", shown("LSPlaylistMenu") .. " showing")
    if not w then S.ok = false; return end
    check(w.title == getText("ContextMenu_PlayerPlaylist_Main") and w.title ~= "ContextMenu_PlayerPlaylist_Main", "W1. titled My Playlists, the mod's words", tostring(w.title))
    check(onScreen(w), "W1. whole on the screen", rect(w))
    local tabs = 0
    for _, h in ipairs(w._hits or {}) do if h.kind == "tab" then tabs = tabs + 1 end end
    check(tabs == 4, "W2. four playlist tabs", tabs)
    local st = w._lists and w._lists.styles or {}
    local names = {}
    local raw = false
    for _, k in ipairs(st) do
        local nm = PL.styleName(k)
        names[#names + 1] = nm
        if nm:find("UI_LSPM_", 1, true) then raw = true end
    end
    check(#st == 13 and not raw, "W2. the 13 styles in the mod's words", table.concat(names, ", "))
    local tm = rowHit(w, "styles", 12)
    local hasTM = PL.hasTM()
    say("W2. True Music: " .. tostring(hasTM))
    check(tm ~= nil and tm.item == "tm" and (tm.disabled == true) == (not hasTM), "W2. TM/CUSTOM is shut off without True Music", tm and ("disabled " .. tostring(tm.disabled)) or "no row")
    check(w.s.style == "Disco" and #songs(w) == #S.disco, "W2. it opens on Disco with its songs", w.s.style .. ", " .. #songs(w))
    check(#plist(w) == 0 and w.s.idx == 1, "W2. on the first playlist, empty")
    check(btnHit(w, "cancel") ~= nil and btnHit(w, "save") ~= nil and w._btns.save.variant == "primary", "W2. Cancel and Save in the band, Save the main one")
    S.pick = songs(w)[1]
    click(w, rowHit(w, "songs", 1))
end)

-- ============================================================================
-- M. the mouse
-- ============================================================================
step(3, function()
    if not S.ok then return end
    local w = win()
    check(w.s.songSel == S.pick and not w._btns.add.disabled, "M1. a click picks a song and Add comes on", PL.display(S.pick))
    click(w, btnHit(w, "add"))
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    check(has(plist(w), S.pick) and not has(songs(w), S.pick), "M2. Add puts it in the playlist and out of the songs", #plist(w) .. " in the playlist")
    S.pick2 = songs(w)[1]
    local h = rowHit(w, "songs", 1)
    click(w, h); click(w, h)
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    check(has(plist(w), S.pick2) and #plist(w) == 2, "M3. a double click adds", #plist(w) .. " in the playlist")
    S.rm = plist(w)[1]
    click(w, rowHit(w, "pl", 1))
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    check(w.s.plSel == S.rm and not w._btns.remove.disabled, "M4. a click picks a playlist song and Remove comes on", PL.display(S.rm))
    click(w, btnHit(w, "remove"))
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    check(not has(plist(w), S.rm) and has(songs(w), S.rm) and #plist(w) == 1, "M4. Remove takes it out and back to the songs", #plist(w) .. " in the playlist")
    local h = rowHit(w, "pl", 1)
    click(w, h); click(w, h)
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    check(#plist(w) == 0, "M5. a double click removes", #plist(w) .. " in the playlist")
    local h = rowHit(w, "songs", 1)
    click(w, h); click(w, h)
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    local h = rowHit(w, "songs", 1)
    click(w, h); click(w, h)
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    local h = rowHit(w, "songs", 1)
    click(w, h); click(w, h)
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    check(#plist(w) == 3, "M6. three songs in the playlist", #plist(w))
    S.three = copy(plist(w))
    S.listen = songs(w)[1]
    click(w, rowHit(w, "songs", 1))
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    click(w, btnHit(w, "listen"))
end)
step(20, function()
    if not S.ok then return end
    local w = win()
    local s = w.s
    local on = false
    pcall(function() on = s.playing ~= nil and getSoundManager():isPlayingUISound(s.playing) end)
    check(on and s.playingSong == S.listen, "M7. Listen plays the picked song", PL.display(S.listen) .. ", playing " .. tostring(on))
    check(w._btns.listen.text == tr("UI_ZeD_LSPL_Stop"), "M7. and the button turns into Stop", tostring(w._btns.listen.text))
    shot("mouse_listening")
    click(w, btnHit(w, "listen"))
end)
step(5, function()
    if not S.ok then return end
    local w = win()
    check(w.s.playing == nil and w._btns.listen.text == tr("UI_ZeD_LSPL_Listen"), "M7. Stop stops it and turns back into Listen", tostring(w._btns.listen.text))
    -- Find: the second song's name
    S.word = string.lower(PL.display(songs(w)[2] or ""))
    S.full = #songs(w)
    pcall(function() w._find.input:setText(S.word) end)
end)
step(5, function()
    if not S.ok then return end
    local w = win()
    local all = songs(w)
    local fits = #all > 0
    for _, s in ipairs(all) do if not string.find(string.lower(s), S.word, 1, true) then fits = false end end
    check(w.s.find == S.word and fits and #all < S.full, "M8. Find keeps the songs with those letters", "'" .. S.word .. "': " .. #all .. " of " .. S.full)
    pcall(function() w._find.input:setText("") end)
end)
step(5, function()
    if not S.ok then return end
    local w = win()
    check(w.s.find == "" and #songs(w) == S.full, "M8. emptied, all the songs are back", #songs(w))
    click(w, rowHit(w, "styles", 10))
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    local rock = PL.songs("Rock", plist(w), "")
    check(w.s.style == "Rock" and same(songs(w), rock), "M9. a style shows its songs", w.s.style .. ", " .. #songs(w))
    if not PL.hasTM() then click(w, rowHit(w, "styles", 12)) end
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    if not PL.hasTM() then check(w.s.style == "Rock", "M9. TM/CUSTOM does nothing without True Music", w.s.style) end
    click(w, rowHit(w, "styles", 3))
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    check(w.s.style == "Disco", "M9. back to Disco", w.s.style)
    click(w, tabHit(w, 2))
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    local nm = ""
    pcall(function() nm = w._name:getText() end)
    check(w.s.idx == 2 and nm == "Playlist2" and #plist(w) == 0, "M10. the second tab: its name in the box, its songs (none yet)", nm)
    pcall(function() w._name:setText("Road Trip Mixtape For You") end)
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    local want = ("Road Trip Mixtape For You"):sub(1, 20)
    check(w.s.pl[2].name == want, "M10. the name keeps 20 letters", "'" .. tostring(w.s.pl[2].name) .. "'")
    local h = rowHit(w, "songs", 1)
    click(w, h); click(w, h)
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    local h = rowHit(w, "songs", 1)
    click(w, h); click(w, h)
end)
step(5, function()
    if not S.ok then return end
    local w = win()
    check(#plist(w) == 2, "M10. two songs in the second playlist", #plist(w))
    shot("mouse_second_tab")
    click(w, tabHit(w, 1))
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    local nm = ""
    pcall(function() nm = w._name:getText() end)
    check(w.s.idx == 1 and nm == "Playlist1" and same(plist(w), S.three), "M10. back on the first: its name and its three songs", nm)
    click(w, btnHit(w, "save"))
end)
step(5, function()
    if not S.ok then return end
    local d = data()
    check(win() == nil, "M11. Save closes the window")
    check(d and same(d[1].songs, S.three) and d[2].name == ("Road Trip Mixtape For You"):sub(1, 20) and #d[2].songs == 2,
        "M11. Save keeps all four, names and songs (the player's own)", d and (d[2].name .. ", " .. #d[1].songs .. " and " .. #d[2].songs .. " songs") or "no lists")
    manage()
end)
step(1, waitFor(function() return win() ~= nil end, 3000, "reopen"))
step(5, function()
    if not S.ok then return end
    local w = win()
    check(w ~= nil and same(plist(w), S.three) and w.s.pl[2].name == data()[2].name, "M12. opened again: the saved playlists")
    if not w then S.ok = false; return end
    check(w._btns.reset.disabled == true, "M12. Reset is off while nothing changed")
    click(w, btnHit(w, "clear"))
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    check(#plist(w) == 0 and not w._btns.reset.disabled, "M12. Clear empties it and Reset comes on", #plist(w))
    click(w, btnHit(w, "reset"))
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    check(same(plist(w), S.three), "M12. Reset brings the saved songs back", #plist(w))
    click(w, btnHit(w, "clear"))
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    click(w, btnHit(w, "cancel"))
end)
step(5, function()
    if not S.ok then return end
    check(win() == nil and same(data()[1].songs, S.three), "M13. Cancel closes it and keeps nothing", #data()[1].songs .. " songs kept")
    manage()
end)
step(1, waitFor(function() return win() ~= nil end, 3000, "reopen2"))
step(3, function()
    if not S.ok then return end
    escape()
end)
step(3, function()
    if not S.ok then return end
    check(win() == nil, "M13. Escape closes it")
    check(not pauseUp(), "M13. and the pause menu stays shut")
    if pauseUp() then escape() end
    manage()
end)
-- E. Escape while typing (496e185ef): the game hands a typing box's Escape to the box alone (its onOtherKey), then
-- the release reaches ZeD's key hook: the box lets go and the window stays; a second Escape closes it.
for _, which in ipairs({ "name", "find" }) do
    local label = (which == "name") and "the name box" or "Find"
    local function box(w) return (which == "name") and w._name or (w._find and w._find.input) end
    step(1, waitFor(function() return win() ~= nil end, 3000, "reopenE" .. which))
    step(5, function()
        if not S.ok then return end
        local b = box(win())
        pcall(function() b:focus() end)
    end)
    step(3, function()
        if not S.ok then return end
        local w = win()
        local b = box(w)
        check(focused(b), "E. " .. label .. " takes the typing")
        if which == "name" then shot("escape_typing_name") end
        pcall(function() b:onOtherKey(Keyboard.KEY_ESCAPE) end)
        escape()
    end)
    step(5, function()
        if not S.ok then return end
        local w = win()
        check(w ~= nil, "E. Escape in " .. label .. " keeps the window open")
        check(w ~= nil and not focused(box(w)), "E. and lets go of the box")
        check(not pauseUp(), "E. the pause menu stays shut")
        if pauseUp() then escape() end
        if w then shot("escape_" .. which .. "_let_go") end
    end)
    -- (past the 250 ms the press that let go of the box is given)
    step(30, function()
        if not S.ok then return end
        escape()
    end)
    step(5, function()
        if not S.ok then return end
        check(win() == nil, "E. a second Escape closes it (" .. label .. ")")
        check(not pauseUp(), "E. the pause menu stays shut (" .. label .. ")")
        if pauseUp() then escape() end
        manage()
    end)
end
step(1, waitFor(function() return win() ~= nil end, 3000, "reopen3"))
step(3, function()
    if not S.ok then return end
    win():close()
end)
step(3, function()
    if not S.ok then return end
    check(win() == nil, "M13. the close box closes it")
    manage()
end)

-- ============================================================================
-- P. the pad (Build's hook PL.qaJoy: the controller look and the pad's calls, no controller here)
-- ============================================================================
step(1, waitFor(function() return win() ~= nil end, 3000, "reopen4"))
step(3, function()
    if not S.ok then return end
    PL.qaJoy = { player = pn, id = -1 }
    stubOSK(true)
end)
step(5, function()
    if not S.ok then return end
    local w = win()
    local f = w._foc or {}
    check(f.list == "songs" and f.i == 1 and w.s.songSel == songs(w)[1], "P1. the pad lands on the first song", tostring(f.list) .. " " .. tostring(f.i))
    local pt = promptsText(w)
    check(pt == "A " .. tr("UI_ZeD_LSPL_Add") .. ", X " .. tr("UI_ZeD_LSPL_Listen") .. ", B " .. getText("UI_Cancel"), "P1. its prompts: A Add, X Listen, B Cancel", pt)
    shot("pad_first_song")
    -- the pad's Start: the game's pause (a stand-in pad with the game's pause call, 496e185ef)
    S.paused = 0
    local fake = { player = pn, id = -1, controller = { onPauseButtonPressed = function() S.paused = S.paused + 1 end } }
    w:onJoypadDown(Joypad.Start, fake)
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    check(S.paused == 1 and w ~= nil, "P1. the pad's Start pauses the game (the pad's own pause), the window stays", "pause calls " .. tostring(S.paused))
    w:onJoypadDirDown()
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    local f = w._foc or {}
    check(f.list == "songs" and f.i == 2 and w.s.songSel == songs(w)[2], "P2. Down steps to the next song", tostring(f.i))
    S.padPick = songs(w)[2]
    S.n0 = #plist(w)
    w:onJoypadDown(Joypad.AButton, PL.qaJoy)
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    check(has(plist(w), S.padPick) and #plist(w) == S.n0 + 1, "P3. A adds it", PL.display(S.padPick))
    w:onJoypadDirRight()
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    local f = w._foc or {}
    check(f.list == "pl" and w.s.plSel ~= nil, "P4. Right goes to the playlist's songs", tostring(f.list) .. " " .. tostring(f.i))
    local pt = promptsText(w)
    check(pt:find("A " .. tr("UI_ZeD_LSPL_Remove"), 1, true) == 1, "P4. A Remove there", pt)
    S.padRm = w.s.plSel
    w:onJoypadDown(Joypad.XButton, PL.qaJoy)
end)
step(15, function()
    if not S.ok then return end
    local w = win()
    check(w.s.playing ~= nil and w.s.playingSong == S.padRm, "P5. X listens to it", PL.display(S.padRm))
    shot("pad_playlist_listening")
    w:onJoypadDown(Joypad.XButton, PL.qaJoy)
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    check(w.s.playing == nil, "P5. X again stops it")
    S.n0 = #plist(w)
    w:onJoypadDown(Joypad.AButton, PL.qaJoy)
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    check(not has(plist(w), S.padRm) and #plist(w) == S.n0 - 1, "P6. A takes it out of the playlist", #plist(w) .. " left")
    w:onJoypadDirLeft()
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    local f = w._foc or {}
    check(f.list == "songs", "P7. Left goes back to the songs", tostring(f.list))
    w:onJoypadDirLeft()
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    local f = w._foc or {}
    check(f.list == "styles", "P7. Left again goes to the styles", tostring(f.list) .. " " .. tostring(f.i))
    -- (a jump to Salsa, the style over TM/CUSTOM)
    w._foc = { list = "styles", i = 11 }
    S.helps = {}
    S.style0 = w.s.style
    w:onJoypadDirDown()
end)
step(5, function()
    if not S.ok then return end
    local w = win()
    local f = w._foc or {}
    check(f.list == "styles" and f.i == 12, "P8. Down along the styles reaches TM/CUSTOM", tostring(f.i))
    if not PL.hasTM() then
        local reason = getText("Tooltip_LSPM_TMCat")
        local ok, hl = helpHas(reason)
        check(ok and reason ~= "Tooltip_LSPM_TMCat", "P8. its reason on the help line (the mod's words)", hl)
        -- the pad's line: the reason leads (A does nothing there), cut to the room the prompts leave it
        local list = {}
        pcall(function() list = w:getFooterPrompts() or {} end)
        local note = (type(list[1]) == "string") and list[1] or nil
        local rest = {}
        for i = 2, #list do rest[#rest + 1] = list[i] end
        local room = ZeD.footerNoteRoom(w, rest)
        local nw = note and ZeD.TM:MeasureStringX(ZeD.T.fontF2, note) or 0
        local base = note and note:gsub("%.%.%.$", "") or ""
        check(note ~= nil and #base > 0 and reason:sub(1, #base) == base, "P8. the reason leads the pad's line", tostring(note))
        check(note ~= nil and nw <= room, "P8. cut to its room, clear of the prompts", string.format("note %d px, room %d px", nw, room))
        check(promptsText(w):find("A ", 1, true) == nil, "P8. no A there (it does nothing)", promptsText(w))
        shot("pad_tm_reason")
        w:onJoypadDown(Joypad.AButton, PL.qaJoy)
    end
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    if not PL.hasTM() then check(w.s.style == S.style0, "P8. A on it does nothing without True Music", w.s.style) end
    -- up the styles and off the top
    w._foc = { list = "styles", i = 1 }
    w:onJoypadDirUp()
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    local f = w._foc or {}
    local isTab = f.id ~= nil and tostring(f.id):sub(1, 3) == "tab"
    check(isTab, "P9. Up off the styles reaches the tabs", tostring(f.id or f.list))
    S.tabTo = isTab and tonumber(tostring(f.id):sub(4)) or nil
    if isTab and S.tabTo == w.s.idx then
        w:onJoypadDirRight()
        f = w._foc or {}
        S.tabTo = f.id and tonumber(tostring(f.id):sub(4)) or nil
    end
    local pt = promptsText(w)
    check(pt:find("A " .. tr("UI_ZeD_Prompt_Select"), 1, true) == 1, "P9. A Select on a tab", pt)
    w:onJoypadDown(Joypad.AButton, PL.qaJoy)
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    check(S.tabTo ~= nil and w.s.idx == S.tabTo, "P9. A opens that playlist", tostring(w.s.idx))
    w:pressTab(1)
    w._foc = { list = "songs", i = 1 }
    w:onJoypadDirUp()
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    local f = w._foc or {}
    check(f.id == "find", "P10. Up from the first song reaches Find", tostring(f.id or f.list))
    local pt = promptsText(w)
    check(pt:find("A " .. tr("UI_ZeD_Prompt_Keyboard"), 1, true) == 1, "P10. A Keyboard on it", pt)
    S.osk = {}
    w:onJoypadDown(Joypad.AButton, PL.qaJoy)
    check(S.osk[1] ~= nil and S.osk[1] == w._find.input, "P10. A brings the pad keyboard to Find", tostring(#S.osk))
    w:onJoypadDirRight()
end)
step(3, function()
    if not S.ok then return end
    local w = win()
    local f = w._foc or {}
    check(f.id == "name", "P11. Right from Find reaches the name", tostring(f.id or f.list))
    S.osk = {}
    w:onJoypadDown(Joypad.AButton, PL.qaJoy)
    check(S.osk[1] ~= nil and S.osk[1] == w._name, "P11. A brings the pad keyboard to the name", tostring(#S.osk))
    shot("pad_name")
    w:onJoypadDown(Joypad.BButton, PL.qaJoy)
end)
step(5, function()
    if not S.ok then return end
    check(win() == nil and same(data()[1].songs, S.three), "P12. B is Cancel: closed, nothing kept", #data()[1].songs .. " songs kept")
    PL.qaJoy = nil
    stubOSK(false)
    -- I. the import: the jukebox's four other songs over the first playlist
    S.jb:getModData().customPlaylist = { S.disco[4], S.disco[5], S.disco[6], S.disco[7] }
    S.halos = {}
    J.onManagePlaylist(p, S.jb, "share", 1)
end)

-- ============================================================================
-- I. the import question
-- ============================================================================
step(1, waitFor(function() local t = top(); return t ~= nil and t.kind == "question" end, 3000, "q1"))
step(10, function()
    if not S.ok then return end
    local t = top()
    check(S.q1 == true and t ~= nil, "I1. Import over a playlist with songs asks ZeD's question", t and rect(t) or "none")
    check(shown("PlaylistImportConfirm") == 0, "I1. the mod's own panel does not show", shown("PlaylistImportConfirm") .. " showing")
    if not t then return end
    local text = tostring(t.text or "")
    local l1 = getText("UI_PlaylistText")
    check(text:find(l1, 1, true) ~= nil and text:find(data()[1].name, 1, true) ~= nil and l1 ~= "UI_PlaylistText", "I1. with the mod's lines and the playlist's name",
        (text:gsub("\n", " / ")))
    check(onScreen(t), "I1. whole on the screen", rect(t))
    shot("import_question")
    t:answerCancel()
end)
step(10, function()
    if not S.ok then return end
    check(top() == nil and same(data()[1].songs, S.three) and #S.halos == 0, "I2. No keeps the playlist as it was", #data()[1].songs .. " songs, " .. #S.halos .. " halo lines")
    J.onManagePlaylist(p, S.jb, "share", 1)
end)
step(1, waitFor(function() local t = top(); return t ~= nil and t.kind == "question" end, 3000, "q2"))
step(10, function()
    if not S.ok then return end
    local t = top()
    if t then t:pressPrimary() end
end)
step(10, function()
    if not S.ok then return end
    local want = S.jb:getModData().customPlaylist
    check(same(data()[1].songs, want), "I3. Yes copies the jukebox's songs", #data()[1].songs .. " songs")
    local h1, h2 = S.halos[1], S.halos[2]
    check(#S.halos == 2 and h1 == getText("IGUI_HaloNote_PlaylistGet") and h2 ~= nil and h2:find(tostring(#want), 1, true) == 1,
        "I3. the mod's two halo lines say how many", tostring(h1) .. " / " .. tostring(h2))
    S.halos = {}
    data()[3].songs = {}
    J.onManagePlaylist(p, S.jb, "share", 3)
end)
step(15, function()
    if not S.ok then return end
    local t = top()
    check(t == nil, "I4. into an empty playlist: no question (the mod's own)", t and tostring(t.kind) or "")
    check(#data()[3].songs == 4 and #S.halos == 2, "I4. the songs copied and the halo lines", #data()[3].songs .. " songs, " .. #S.halos .. " halo lines")
end)

-- the end (always: the player's playlists back, the jukebox away, the watchers off)
step(10, function()
    PL.qaJoy = nil
    stubOSK(false)
    watchHelp(false)
    watchHalo(false)
    local w = win()
    if w then pcall(function() w:cancel() end) end
    local t = top()
    if t then pcall(function() t:answerCancel() end) end
    if S.origLists then md().LSJukeboxCustomPlaylist = S.origLists elseif S.err0 then md().LSJukeboxCustomPlaylist = nil end
    unplace(S.jb)
    if S.elec ~= nil then SandboxVars.ElecShutModifier = S.elec end
    for _, custom in ipairs(S.seeded or {}) do
        for i = #custom, 1, -1 do table.remove(custom, i) end
    end
    if not S.err0 then return end
    local e = errTotal()
    check(e == S.err0, "no new errors", tostring(S.err0) .. " -> " .. e)
end)

local frames, fin = 0, 0
local function tick()
    if fin > 0 then
        fin = fin + 1
        if fin > 3 then Events.OnRenderTick.Remove(tick); say("DONE") end
        return
    end
    local st0 = S.steps[S.i]
    if not st0 then
        say("end: " .. S.pass .. " pass, " .. S.fail .. " fail")
        say((S.fail == 0) and ("VERDICT PASS " .. S.pass) or ("VERDICT FAIL " .. S.fail))
        fin = 1
        return
    end
    frames = frames + 1
    if frames >= st0.n then
        local ok, r = pcall(st0.fn)
        if not ok then check(false, "step " .. S.i .. " ran without an error", r) end
        if ok and r == "wait" then return end
        frames = 0
        S.i = S.i + 1
    end
end
Events.OnRenderTick.Add(tick)
