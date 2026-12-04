-- ZeDUI/tools/qa/lifestyle_hobbies_before.lua  (Dec 4 2026, QA; tag lsb): IN GAME, Lifestyle: Hobbies ALONE (ZeD off,
-- ZeDQAShim's bridge), ONLY ON THE THROWAWAY SAVE Saves/Sandbox/ZeD-Shots-LsVan (lifestyle_side_run.ps1 -ManVan
-- lifestyle_hobbies_van.txt makes and deletes it). The mod's own hobby windows, for the director's report on punch 284
-- piece 6, beside ZeD's (lswz_, lsjz_, lsdz_ from lifestyle_hobbies_zed.txt):
--   1. Artwork Details on a painting: the mod's art review window (LSArtMenu).
--   2. Finishing a piece the mod's way in single player (LSUtil.createArtworkItem: its command, its server side, its
--      OpenArtworkReview back): does its naming window come? If not, its naming step is run as OpenArtworkReview would.
--   3. Manage Playlists: the mod's window (LSPlaylistMenu), its custom song lists filled the add-on way (they are empty
--      without True Music or a track pack).
--   4. Import Playlist over a playlist with songs: the mod's question (PlaylistImportConfirm).
--   5. Playing the DJ booth: the mod's deck (DJSoundboardOverlay) at its own spot, whole on the screen or not.
-- Nothing here is a pass or fail of ZeD; the checks only say the step happened. What it places and makes it takes away.
-- Pictures lsbv_NN_<what>.png. grep "ZEDQA lsb".
local TAG = "lsb"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0 }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("lsbv_%02d_%s", S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local function now() return getTimestampMs() end
local p = getPlayer()
local pn = p and p:getPlayerNum() or 0
local SPR = "LS_Painting_6_2_36"      -- (a large Pop Art piece, the mod's painting library 6E)
local BOOTH = "ls_djbooth_01_1"
local AUTHOR = "Rosa Whitlock"        -- (an invented painter)
local STYLES = { { "Disco", "cdisco" }, { "RB", "crbsoul" }, { "Metal", "cmetal" }, { "Salsa", "csalsa" }, { "Pop", "cpop" },
    { "Beach", "cbeach" }, { "Classical", "cclassical" }, { "Country", "ccountry" }, { "Holiday", "choliday" },
    { "Jazz", "cjazz" }, { "Muzak", "cmuzak" }, { "Rap", "crap" }, { "Reggae", "creggae" }, { "Rock", "crock" },
    { "World", "cworld" } }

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
-- the mod's windows of one type showing now (the newest last)
local function shown(typ)
    local out = {}
    pcall(function()
        local ui = UIManager.getUI()
        for i = 0, ui:size() - 1 do
            local t = ui:get(i):getTable()
            if t and t.Type == typ and t:isVisible() then out[#out + 1] = t end
        end
    end)
    return out
end
local function newest(typ) local l = shown(typ); return l[#l] end
local function rect(e)
    local d = "?"
    pcall(function()
        local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
        local x, y, w, h = e:getAbsoluteX(), e:getAbsoluteY(), e:getWidth(), e:getHeight()
        local whole = x >= 0 and y >= 0 and x + w <= sw and y + h <= sh
        d = string.format("%d,%d %dx%d on %dx%d", x, y, w, h, sw, sh) .. (whole and " (whole on the screen)" or (" (off the screen by " .. math.floor(math.max(0, y + h - sh, x + w - sw, -x, -y)) .. " px)"))
    end)
    return d
end
local function closeAll(typ)
    for _, t in ipairs(shown(typ)) do
        pcall(function() if t.close then t:close() end end)
        pcall(function() t:setVisible(false); t:removeFromUIManager() end)
    end
end
local function placeAt(dx, dy, spr)
    local sq = getCell():getGridSquare(math.floor(p:getX()) + dx, math.floor(p:getY()) + dy, math.floor(p:getZ()))
    if not sq then return nil end
    local obj = nil
    pcall(function() obj = IsoObject.new(getCell(), sq, spr) end)
    if not obj then return nil end
    pcall(function() sq:AddTileObject(obj) end)
    return obj
end
local function unplace(obj)
    if not obj then return end
    pcall(function() local sq = obj:getSquare(); if sq then sq:RemoveTileObject(obj) end end)
end
local function artItem()
    local items = p:getInventory():getItems()
    for i = items:size() - 1, 0, -1 do
        local it = items:get(i)
        local md = it:getModData()
        if md and md.movableData and md.movableData.artBeauty ~= nil and not S.seen[it] then return it end
    end
    return nil
end
local function jukeboxSprite()
    for _, sheet in ipairs({ "recreational_01", "LS_Misc", "LS_Misc_1", "LS_Misc_2", "LS_Disco", "location_entertainment_theatre_01", "furniture_misc_01" }) do
        for i = 0, 63 do
            local name = sheet .. "_" .. i
            local spr = getSprite(name)
            local props = spr and spr:getProperties()
            local cn = nil
            if props then pcall(function() if props:has("CustomName") then cn = props:get("CustomName") end end) end
            if cn == "Jukebox" then return name end
        end
    end
    return SPR
end
local function djAction()
    local a = nil
    pcall(function()
        local q = ISTimedActionQueue.getTimedActionQueue(p)
        local f = q and q.queue and q.queue[1]
        if f and f.Type == "PlayDJBoothAction" then a = f end
    end)
    return a
end
local function djDeck()
    local a = djAction()
    local d = a and a.DJBoothOverlay
    local up = false
    if type(d) == "table" then pcall(function() up = d:isVisible() and d.javaObject ~= nil end) end
    return up and d or nil
end

-- ============================================================================
-- 1. the art review
-- ============================================================================
S.seen = {}
step(30, function()
    S.ok = p ~= nil and ArtCardContextMenu ~= nil and AuthorPainting ~= nil and LSUtil ~= nil and JukeboxMenu ~= nil and PlayDJBoothAction ~= nil
    check(S.ok, "the game with Lifestyle: Hobbies alone", "ZeD " .. tostring(ZeD ~= nil and ZeD.T ~= nil) .. ", the mod's art, jukebox and DJ code " .. tostring(S.ok))
    if not S.ok then return end
    S.a = placeAt(2, 0, SPR)
    if S.a then
        S.a:getModData().movableData = { artBeauty = 7, artQuality = "IGUI_PaintingQuality_Excellent", artStyle = "PopArt", artAuthor = AUTHOR,
            artName = "Sunday at the Strip", artDescription = "Cars lined up under a hard sun, painted from the bleachers while the last heat ran. The blue one won." }
    end
    check(S.a ~= nil, "a painting placed by the character (" .. SPR .. ")")
    if not S.a then S.ok = false; return end
    ArtCardContextMenu.onAction(nil, p, S.a, SPR)
end)
step(1, waitFor(function() return newest("LSArtMenu") ~= nil end, 3000, "art"))
step(20, function()
    if not S.ok then return end
    local w = newest("LSArtMenu")
    check(w ~= nil, "1. Artwork Details opens the mod's art review window", w and rect(w) or "none")
    shot("art_review")
end)
step(10, function()
    closeAll("LSArtMenu")
    unplace(S.a)
    if not S.ok then return end
    -- 2. a new piece, the mod's own way
    S.pieceAt = now()
    local data = { result = SPR, beauty = 5, style = "PopArt", size = "large", quality = "IGUI_PaintingQuality_Good" }
    local ok, err = pcall(function() LSUtil.createArtworkItem(p, { AUTHOR, data }) end)
    if not ok then say("the mod's createArtworkItem: " .. tostring(err)) end
end)
step(1, waitFor(function() return newest("LSArtMenu") ~= nil end, 3000, "chain"))
step(10, function()
    if not S.ok then return end
    local it = artItem()
    S.item1 = it
    if it then S.seen[it] = true end
    say("2. the mod's own chain in single player: the piece made " .. (it and "yes" or "no") .. ", its naming window came " .. (S.chain and "yes" or "no")
        .. " (after " .. math.floor((now() - S.pieceAt) / 100) / 10 .. " s)")
    if not S.chain and it then
        say("2. its naming step run as OpenArtworkReview would: AuthorPainting.createPaintingName(" .. pn .. ", the piece, " .. SPR .. ")")
        pcall(function() AuthorPainting.createPaintingName(pn, it, SPR) end)
    end
end)
step(1, waitFor(function() return newest("LSArtMenu") ~= nil end, 3000, "named"))
step(20, function()
    if not S.ok then return end
    local w = newest("LSArtMenu")
    check(w ~= nil, "2. naming a new piece: the mod's window", w and rect(w) or "none")
    shot("art_name")
end)

-- ============================================================================
-- 3, 4. the playlists and the import
-- ============================================================================
step(10, function()
    closeAll("LSArtMenu")
    if S.item1 then pcall(function() p:getInventory():Remove(S.item1) end) end
    if not S.ok then return end
    S.seeded = {}
    for _, g in ipairs(STYLES) do
        local okC, custom = pcall(require, "JukeboxTracksCustom/" .. g[1])
        local okB, base = pcall(require, "JukeboxTracks/" .. g[1])
        if okC and type(custom) == "table" and #custom == 0 and okB and type(base) == "table" then
            for _, v in ipairs(base) do
                if v and v.sound then custom[#custom + 1] = { genre = g[2], sound = v.sound, length = v.length or 0 } end
            end
            if #custom > 0 then S.seeded[#S.seeded + 1] = custom end
        end
    end
    say("3. the custom song lists filled the add-on way: " .. #S.seeded .. " styles")
    local md = p:getModData()
    S.origLists = md.LSJukeboxCustomPlaylist
    S.listsChanged = true
    local disco = require("JukeboxTracksCustom/Disco") or {}
    local songs = {}
    for i = 1, math.min(4, #disco) do songs[#songs + 1] = disco[i].sound end
    md.LSJukeboxCustomPlaylist = {
        { name = "Road Trip", songs = { songs[1], songs[2] } }, { name = "Playlist2", songs = {} },
        { name = "Playlist3", songs = {} }, { name = "Playlist4", songs = {} } }
    S.jb = placeAt(1, 0, jukeboxSprite())
    check(S.jb ~= nil, "a jukebox by the character")
    if not S.jb then S.ok = false; return end
    local jmd = S.jb:getModData()
    jmd.OnOff = "on"
    jmd.customPlaylist = { songs[1], songs[2], songs[3], songs[4] }
    S.elec = SandboxVars.ElecShutModifier
    local nights = 0
    pcall(function() nights = getGameTime():getNightsSurvived() end)
    SandboxVars.ElecShutModifier = nights + 30
    JukeboxMenu.onManagePlaylist(p, S.jb, "manage")
end)
step(1, waitFor(function() return newest("LSPlaylistMenu") ~= nil end, 3000, "pl"))
step(20, function()
    if not S.ok then return end
    local w = newest("LSPlaylistMenu")
    check(w ~= nil, "3. Manage Playlists opens the mod's window", w and rect(w) or "none")
    shot("playlists")
end)
step(10, function()
    closeAll("LSPlaylistMenu")
    pcall(function() setJoypadFocus(pn, nil) end)
    p:getModData().LSPlaylistMenuOverlayPanel = nil
    if not S.ok then return end
    JukeboxMenu.onManagePlaylist(p, S.jb, "share", 1)
end)
step(1, waitFor(function() return newest("PlaylistImportConfirm") ~= nil end, 3000, "imp"))
step(20, function()
    if not S.ok then return end
    local w = newest("PlaylistImportConfirm")
    check(w ~= nil, "4. Import Playlist over a playlist with songs asks the mod's question", w and rect(w) or "none")
    shot("import_question")
end)

-- ============================================================================
-- 5. the DJ deck
-- ============================================================================
step(10, function()
    closeAll("PlaylistImportConfirm")
    unplace(S.jb); S.jb = nil
    if not S.ok then return end
    S.booth = placeAt(1, 0, BOOTH)
    check(S.booth ~= nil, "a DJ booth by the character (" .. BOOTH .. ")")
    if not S.booth then S.ok = false; return end
    local tracks = require("TimedActions/PlayDJBoothTracks")
    local t = nil
    for _, v in ipairs(tracks or {}) do if v.mode == "slow" then t = v; break end end
    if not t then check(false, "the mod's slow DJ track"); S.ok = false; return end
    ISTimedActionQueue.add(PlayDJBoothAction:new(p, S.booth, t.sound, t.mode, t.length * 48, 0, 0, 0, "Bob_PlayDJDefault", false))
end)
step(1, waitFor(function() return djDeck() ~= nil end, 8000, "dj"))
step(30, function()
    if not S.ok then return end
    local d = djDeck()
    check(d ~= nil, "5. playing the booth puts up the mod's deck", d and rect(d) or "none")
    shot("dj_deck")
end)

-- the end (always: the playing stopped, what was placed and made taken away, the lists and the grid put back)
step(20, function()
    pcall(function() ISTimedActionQueue.clear(p) end)
    closeAll("LSArtMenu"); closeAll("LSPlaylistMenu"); closeAll("PlaylistImportConfirm")
    for _, o in ipairs({ S.a, S.jb, S.booth }) do unplace(o) end
    if S.item1 then pcall(function() p:getInventory():Remove(S.item1) end) end
    if S.listsChanged then p:getModData().LSJukeboxCustomPlaylist = S.origLists end
    if S.elec ~= nil then SandboxVars.ElecShutModifier = S.elec end
    for _, custom in ipairs(S.seeded or {}) do
        for i = #custom, 1, -1 do table.remove(custom, i) end
    end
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
        if not ok then say("FAIL step " .. S.i .. " error: " .. tostring(r)); S.fail = S.fail + 1; r = nil end
        if r ~= "wait" then S.i = S.i + 1; frames = 0 end
    end
end
Events.OnRenderTick.Add(tick)
say("start: " .. #S.steps .. " steps")
