-- ZeDUI/tools/qa/lifestyle_art.lua  (Dec 3 2026, QA; tag lsw): IN GAME, with ZeD and Lifestyle: Hobbies, ONLY ON THE
-- THROWAWAY SAVE Saves/Sandbox/ZeD-Shots-LsZed (lifestyle_side_run.ps1 -Man lifestyle_hobbies_zed.txt makes and deletes it).
-- Build 4c2567ca6, punch 284 piece 6, part 1 (Hermit, Dec 3: "Card and question"): the mod's art review in ZeD.
--   C. Artwork Details (the mod's own menu action, ArtCardContextMenu.onAction) on a painting in the world opens its
--      card in the World window, not the mod's window: the title in the header, Made as only when it differs, Beauty,
--      Quality with its dot (green good, red poor), Style, Author, then the description. Past the mod's 4 tiles the
--      card closes.
--   N. Finishing a painting (the mod's own chain: LSUtil.createArtworkItem, its server command, its OpenArtworkReview)
--      asks ZeD's question for the title (the made name filled in, 35 letters), then the description (160 letters,
--      4 lines, may be empty). OK and OK names the piece; Cancel on the title leaves it as made; an empty description
--      names it with no description. (Dec 4, cdadf0d9c, Hermit's call 1: in single player the question comes by
--      itself, once a piece; a sculpture asks too.)
-- What it places and makes it takes away. Pictures lswz_NN_<what>.png. grep "ZEDQA lsw".
local TAG = "lsw"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0 }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("lswz_%02d_%s", S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local function now() return getTimestampMs() end
local p = getPlayer()
local pn = p and p:getPlayerNum() or 0

local LA = ZeD and ZeD.ModSupport and ZeD.ModSupport.LifestyleArt
local OC = ZeD and ZeD.ObjectCards
local PR = ZeD and ZeD.Prompt
local SPR = "LS_Painting_6_2_36"     -- (a large Pop Art piece, the mod's painting library 6E)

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
local function modWins()
    local n = 0
    pcall(function()
        local ui = UIManager.getUI()
        for i = 0, ui:size() - 1 do
            local t = ui:get(i):getTable()
            if t and t.Type == "LSArtMenu" and t:isVisible() then n = n + 1 end
        end
    end)
    return n
end
local function card()
    local e = nil
    pcall(function() e = OC.current(p) end)
    if e and e.def and e.def.id == "lsart" then return e end
    return nil
end
local function top()
    local t = nil
    pcall(function() t = PR.top() end)
    return t
end
local function entryText(pr)
    local s = nil
    pcall(function() s = pr.entry:getText() end)
    return s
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
local function moveTo(x, y)
    pcall(function() p:setX(x); p:setY(y); p:setLastX(x); p:setLastY(y) end)
end

-- a painting on the floor (the mod's sprite and its movableData)
local function place(dx, dy, data)
    local sq = getCell():getGridSquare(math.floor(p:getX()) + dx, math.floor(p:getY()) + dy, math.floor(p:getZ()))
    if not sq then return nil end
    local obj = nil
    pcall(function() obj = IsoObject.new(getCell(), sq, SPR) end)
    if not obj then pcall(function() obj = IsoObject.getNew(sq, SPR, nil, false) end) end
    if not obj then return nil end
    pcall(function() sq:AddTileObject(obj) end)
    obj:getModData().movableData = data
    return obj
end
local function unplace(obj)
    if not obj then return end
    pcall(function() local sq = obj:getSquare(); if sq then sq:RemoveTileObject(obj) end end)
end
local function closeCard()
    pcall(function() ZeD_WorldWindow.closeObjectCard(pn) end)
end
local AUTHOR = "Rosa Whitlock"   -- (an invented painter)

-- ============================================================================
-- C. the card
-- ============================================================================
step(30, function()
    S.ok = p ~= nil and LA ~= nil and OC ~= nil and PR ~= nil and ArtCardContextMenu ~= nil and AuthorPainting ~= nil
    check(S.ok, "the game with ZeD's Lifestyle art support and the mod's art code",
        "ZeD art " .. tostring(LA ~= nil) .. ", cards " .. tostring(OC ~= nil) .. ", the mod's " .. tostring(ArtCardContextMenu ~= nil and AuthorPainting ~= nil))
    if not S.ok then return end
    S.err0 = errTotal()
    S.home = { p:getX(), p:getY() }
    check(LA.inZeD(), "ZeD shows the art (not in its safe mode)")
    check(ArtCardContextMenu._zedWrapped == true and AuthorPainting._zedWrapped == true, "ZeD has the mod's two openers (Artwork Details, a new piece's name)")
    S.a = place(2, 0, { artBeauty = 7, artQuality = "IGUI_PaintingQuality_Excellent", artStyle = "PopArt", artAuthor = AUTHOR,
        artName = "Sunday at the Strip", artDescription = "Cars lined up under a hard sun, painted from the bleachers while the last heat ran. The blue one won." })
    S.b = place(0, 2, { artBeauty = 1, artQuality = "IGUI_PaintingQuality_Poor", artStyle = "PopArt", artAuthor = AUTHOR })
    check(S.a ~= nil and S.b ~= nil, "two paintings placed by the character (the mod's sprite " .. SPR .. ")", tostring(S.a) .. ", " .. tostring(S.b))
    if not (S.a and S.b) then S.ok = false; return end
    -- Artwork Details, as the mod's menu runs it
    ArtCardContextMenu.onAction(nil, p, S.a, SPR)
end)
step(1, waitFor(function() return card() ~= nil end, 3000, "cardA"))
step(20, function()
    if not S.ok then return end
    local e = card()
    check(e ~= nil, "C1. Artwork Details opens the piece's card in the World window", e and ("open, World window " .. tostring(ZeD_WorldWindow.isOpen(pn))) or "no card")
    check(modWins() == 0, "C1. the mod's own Artwork Review window does not show", modWins() .. " showing")
    if not e then return end
    local d = e.t.d or {}
    say("C. the card's facts: title " .. tostring(d.title) .. "; made " .. tostring(d.made) .. "; beauty " .. tostring(d.beauty) .. "; quality " .. tostring(d.quality)
        .. "; style " .. tostring(d.style) .. "; author " .. tostring(d.author) .. "; description " .. tostring(d.description and #d.description) .. " letters")
    check(d.title == "Sunday at the Strip" and e.def.title(e.t) == d.title, "C2. its title is the piece's name, in the header", tostring(e.def.title(e.t)))
    check(d.made ~= nil and d.made ~= "" and d.made ~= d.title, "C2. Made as shows the made name, as it differs from the title", tostring(d.made))
    check(d.beauty == "7", "C2. Beauty", tostring(d.beauty))
    local q, qc = e.def.pill(e.t)
    check(q ~= nil and q ~= "" and not tostring(q):find("IGUI_", 1, true) and q == d.quality and qc == ZeD.T.positive and LA.qualityTone(d.qualityKey) == "positive",
        "C2. Quality in the mod's words, a good one with the green dot (the header's tag too)", tostring(q) .. ", " .. tostring(LA.qualityTone(d.qualityKey)))
    check(d.style ~= nil and d.style ~= "" and not tostring(d.style):find("IGUI_", 1, true), "C2. Style in the mod's words", tostring(d.style))
    check(d.author == AUTHOR, "C2. Author", tostring(d.author))
    check(d.description ~= nil and d.description:find("blue one won", 1, true) ~= nil, "C2. the description under the facts", tostring(d.description))
    local w = nil
    pcall(function() w = ZeD_WorldWindow.getWindow(pn) end)
    check(w ~= nil and onScreen(w), "C2. the World window is whole on the screen", w and rect(w) or "no window")
    shot("card_named")
    -- the other piece: no name, no description, a poor one
    ArtCardContextMenu.onAction(nil, p, S.b, SPR)
end)
step(1, waitFor(function() local e = card(); return e ~= nil and e.t.obj == S.b end, 3000, "cardB"))
step(20, function()
    if not S.ok then return end
    local e = card()
    check(e ~= nil and e.t.obj == S.b, "C3. Artwork Details on another piece opens its card", e and tostring(e.t.obj == S.b) or "no card")
    if not e then return end
    local d = e.t.d or {}
    check(d.title == d.made and d.made ~= "", "C3. a piece with no name is titled by its made name, and Made as is left out", "title " .. tostring(d.title) .. ", made " .. tostring(d.made))
    check(d.description == nil, "C3. no description, none shown", tostring(d.description))
    check(LA.qualityTone(d.qualityKey) == "danger", "C3. a poor one has the red dot", tostring(d.quality) .. ", " .. tostring(LA.qualityTone(d.qualityKey)))
    shot("card_plain")
    -- the leash: 6 tiles away
    S.away = { p:getX(), p:getY() }
    moveTo(p:getX() - 6, p:getY())
end)
step(1, waitFor(function() return card() == nil end, 4000, "leash"))
step(10, function()
    if not S.ok then return end
    check(S.leash == true, "C4. past the mod's 4 tiles the card closes", tostring(ZeD_WorldWindow._closeWhy))
    moveTo(S.away[1], S.away[2])
    closeCard()
    unplace(S.a); unplace(S.b)
end)

-- ============================================================================
-- N. naming a new piece
-- ============================================================================
-- the piece the mod's chain hands to its name question (ZeD's wrap is under this one; put back at the end)
S.caught = nil
local origCPN = AuthorPainting and AuthorPainting.createPaintingName
if origCPN then
    AuthorPainting.createPaintingName = function(pnum, item, spr)
        S.caught = item
        return origCPN(pnum, item, spr)
    end
end
local function newPiece(beauty)
    local data = { result = SPR, beauty = beauty, style = "PopArt", size = "large", quality = "IGUI_PaintingQuality_Good" }
    S.caught = nil
    S.pieceAt = getTimestampMs()
    S.fellBack = false
    local ok, err = pcall(function() LSUtil.createArtworkItem(p, { AUTHOR, data }) end)
    if not ok then say("the mod's createArtworkItem: " .. tostring(err)) end
end
local function newest()
    if S.caught and not S.seen[S.caught] then return S.caught end
    local items = p:getInventory():getItems()
    for i = items:size() - 1, 0, -1 do
        local it = items:get(i)
        local md = it:getModData()
        if md and md.movableData and md.movableData.artBeauty ~= nil and not S.seen[it] then return it end
    end
    return nil
end
-- The mod's chain: createArtworkItem sends its CreateArtworkItem command, the mod's server side makes the piece and
-- sends OpenArtworkReview back, and that runs its name step, AuthorPainting.createPaintingName, which ZeD's question
-- hangs on. When the name step isn't reached in 1.5 s, the test says how far the chain got and runs the name step
-- itself with the piece the server side made, as OpenArtworkReview would.
S.chains = {}
local function askedOrNameStep()
    local t = top()
    if t ~= nil and t.kind == "text" then
        if not S.fellBack then S.chains[#S.chains + 1] = "whole" end
        return true
    end
    if not S.fellBack and S.pieceAt and getTimestampMs() - S.pieceAt > 1500 then
        S.fellBack = true
        local it = newest()
        local how = "the piece made " .. (it and "yes" or "no") .. ", its name step reached " .. (S.caught and "yes" or "no")
        S.chains[#S.chains + 1] = how
        say("the mod's chain stopped before its name step (" .. how .. "): the test runs the name step with the piece, as OpenArtworkReview does")
        if it and not S.caught then pcall(function() AuthorPainting.createPaintingName(p:getPlayerNum(), it, SPR) end) end
    end
    return false
end
S.seen = {}
step(30, function()
    if not S.ok then return end
    newPiece(5)
end)
step(1, waitFor(askedOrNameStep, 5000, "q1"))
step(15, function()
    if not S.ok then return end
    local t = top()
    S.item1 = newest()
    if S.item1 then S.seen[S.item1] = true end
    say("N0. the mod's own chain in single player (create, its server side, OpenArtworkReview, the name step): " .. tostring(S.chains[1]))
    -- (Dec 4, cdadf0d9c, Hermit's call 1: in single player ZeD asks anyway, right after the piece is made)
    check(S.chains[1] == "whole", "N0. in single player the question comes by itself right after the piece is made (no help from the test)", tostring(S.chains[1]))
    check(S.q1 == true and t ~= nil, "N1. a new piece's name step (the mod's AuthorPainting.createPaintingName) asks ZeD's question", t and ("a " .. tostring(t.kind) .. " question at " .. rect(t)) or "no question")
    check(modWins() == 0, "N1. the mod's own review window does not show", modWins() .. " showing")
    if not t then S.ok = false; return end
    local made = S.item1 and S.item1:getName() or "?"
    check(entryText(t) == made, "N1. the title question has the made name filled in", tostring(entryText(t)) .. " (the item: " .. made .. ")")
    check(t.maxChars == LA.TITLE_MAX and LA.TITLE_MAX == 35, "N1. 35 letters at most", tostring(t.maxChars))
    local ask = getText("IGUI_PaintingAddName")
    check(t.text ~= nil and ask ~= "IGUI_PaintingAddName" and tostring(t.text):find(ask, 1, true) == 1, "N1. in the mod's own words", tostring(t.text))
    check(onScreen(t), "N1. the question is whole on the screen", rect(t))
    shot("q_title")
    pcall(function() t.entry:setText("Night Swim at Rosewood") end)
    S.qt = t
    t:pressPrimary()
end)
step(1, waitFor(function() local t = top(); return t ~= nil and t ~= S.qt and t.kind == "text" end, 3000, "q2"))
step(15, function()
    if not S.ok then return end
    local t = top()
    check(S.q2 == true and t ~= nil, "N2. OK goes on to the description question", t and rect(t) or "none")
    if not t then return end
    local multi = false
    pcall(function() multi = t.entry:isMultipleLine() end)
    check(t.maxChars == 160 and multi and t.numLines == 4 and t.maxLines == 4, "N2. 160 letters on 4 lines",
        "max " .. tostring(t.maxChars) .. ", several lines " .. tostring(multi) .. ", lines " .. tostring(t.numLines) .. "/" .. tostring(t.maxLines))
    check(entryText(t) == "", "N2. it starts empty", tostring(entryText(t)))
    check(t.text ~= nil and not tostring(t.text):find("UI_ZeD", 1, true), "N2. it says the description may be left empty", tostring(t.text))
    check(onScreen(t), "N2. the question is whole on the screen", rect(t))
    pcall(function() t.entry:setText("Painted the night the pool was still full. The water came out green.") end)
    shot("q_description")
    t:pressPrimary()
end)
step(20, function()
    if not S.ok then return end
    local it = S.item1
    local mv = it and it:getModData().movableData or {}
    check(mv.artName == "Night Swim at Rosewood" and it:getModData().name == "Night Swim at Rosewood", "N3. OK and OK name the piece the mod's way", tostring(mv.artName))
    check(mv.artDescription == "Painted the night the pool was still full. The water came out green.", "N3. with its description", tostring(mv.artDescription))
    check(top() == nil, "N3. no question left on the screen", tostring(top()))
    -- once a piece: the mod's name step again for the same piece (as its multiplayer message would come) and ZeD's
    -- own ask again ask nothing
    if it then
        pcall(function() AuthorPainting.createPaintingName(pn, it, SPR) end)
        pcall(function() LA.askName(pn, it, SPR) end)
    end
end)
step(15, function()
    if not S.ok then return end
    check(top() == nil, "N3. once a piece: the name step again for the same piece asks nothing", tostring(top()))
    local t = top()
    if t and t.kind == "text" then pcall(function() t:answerCancel() end) end
    newPiece(4)
end)
step(1, waitFor(askedOrNameStep, 5000, "q3"))
step(15, function()
    if not S.ok then return end
    local t = top()
    S.item2 = newest()
    if S.item2 then S.seen[S.item2] = true end
    check(t ~= nil, "N4. a second piece asks again", t and rect(t) or "none")
    if not t then return end
    S.made2 = S.item2 and S.item2:getName()
    t:answerCancel()
end)
step(30, function()
    if not S.ok then return end
    local mv = S.item2 and S.item2:getModData().movableData or {}
    check(top() == nil, "N4. Cancel on the title asks nothing more", tostring(top()))
    check(S.item2 ~= nil and mv.artName == nil and mv.artDescription == nil and S.item2:getName() == S.made2, "N4. and leaves the piece as made", tostring(S.item2 and S.item2:getName()))
    newPiece(6)
end)
step(1, waitFor(askedOrNameStep, 5000, "q5"))
step(10, function()
    if not S.ok then return end
    local t = top()
    S.item3 = newest()
    if S.item3 then S.seen[S.item3] = true end
    if not t then return end
    pcall(function() t.entry:setText("Kingsmouth Pier") end)
    S.qt = t
    t:pressPrimary()
end)
step(1, waitFor(function() local t = top(); return t ~= nil and t ~= S.qt and t.kind == "text" end, 3000, "q6"))
step(10, function()
    if not S.ok then return end
    local t = top()
    if t then t:pressPrimary() end
end)
step(20, function()
    if not S.ok then return end
    local mv = S.item3 and S.item3:getModData().movableData or {}
    check(mv.artName == "Kingsmouth Pier" and (mv.artDescription == nil or mv.artDescription == ""), "N5. a title with the description left empty names it with no description",
        tostring(mv.artName) .. ", " .. tostring(mv.artDescription))
    -- the named piece's card in the world: a painting placed from the named item's data
    local mv1 = S.item1 and S.item1:getModData().movableData
    if mv1 then
        local data = {}
        for k, v in pairs(mv1) do data[k] = v end
        S.c = place(1, 1, data)
        if S.c then ArtCardContextMenu.onAction(nil, p, S.c, SPR) end
    end
end)
step(1, waitFor(function() local e = card(); return e ~= nil and e.t.obj == S.c end, 3000, "cardC"))
step(20, function()
    if not S.ok then return end
    local e = card()
    local d = e and e.t.d or {}
    check(e ~= nil and d.title == "Night Swim at Rosewood" and d.description ~= nil, "N6. the piece named here shows its name and description on its card", tostring(d.title))
    shot("card_new")
    closeCard()
    unplace(S.c)
    for _, it in ipairs({ S.item1, S.item2, S.item3 }) do pcall(function() p:getInventory():Remove(it) end) end
    -- a sculpture (the mod's chain is the same: LSSculptingNewAction saves it with createArtworkItem): the hedge
    -- Garden Giraffe
    S.caught = nil
    S.pieceAt = getTimestampMs()
    S.fellBack = false
    local data = { result = "LS_Sculptures_10", size = "medium", style = "Hedge", beauty = 5, quality = "IGUI_PaintingQuality_Good" }
    local ok, err = pcall(function() LSUtil.createArtworkItem(p, { AUTHOR, data }) end)
    if not ok then say("the mod's createArtworkItem (a sculpture): " .. tostring(err)) end
end)
step(1, waitFor(askedOrNameStep, 5000, "q7"))
step(15, function()
    if not S.ok then return end
    local t = top()
    S.item4 = newest()
    if S.item4 then S.seen[S.item4] = true end
    local made = S.item4 and S.item4:getName() or "?"
    check(S.q7 == true and t ~= nil and t.kind == "text", "S1. a new sculpture asks ZeD's title question too", t and rect(t) or "none")
    if not t then return end
    check(entryText(t) == made, "S1. its made name filled in", tostring(entryText(t)) .. " (the item: " .. made .. ")")
    shot("q_title_sculpture")
    pcall(function() t.entry:setText("Tall Order") end)
    S.qt = t
    t:pressPrimary()
end)
step(1, waitFor(function() local t = top(); return t ~= nil and t ~= S.qt and t.kind == "text" end, 3000, "q8"))
step(10, function()
    if not S.ok then return end
    local t = top()
    check(S.q8 == true and t ~= nil, "S2. then its description question", t and rect(t) or "none")
    if not t then return end
    pcall(function() t.entry:setText("Clipped from the hedge by the mailbox.") end)
    t:pressPrimary()
end)
step(20, function()
    if not S.ok then return end
    local mv = S.item4 and S.item4:getModData().movableData or {}
    check(mv.artName == "Tall Order" and mv.artDescription == "Clipped from the hedge by the mailbox.", "S3. OK and OK name the sculpture",
        tostring(mv.artName) .. ", " .. tostring(mv.artDescription))
    check(top() == nil, "S3. no question left on the screen", tostring(top()))
    local whole = 0
    for _, c in ipairs(S.chains) do if c == "whole" then whole = whole + 1 end end
    check(#S.chains == 4 and whole == 4, "N7. every piece asked by itself in single player (four pieces)", table.concat(S.chains, "; "))
    pcall(function() p:getInventory():Remove(S.item4) end)
end)

-- the end (always: the mod's opener back, the character home, what was made taken away)
step(20, function()
    if #S.chains > 0 then say("N. the mod's chain, piece by piece: " .. table.concat(S.chains, "; ")) end
    if origCPN then AuthorPainting.createPaintingName = origCPN end
    if S.home then moveTo(S.home[1], S.home[2]) end
    local t = top()
    if t and t.kind == "text" then pcall(function() t:close() end) end
    closeCard()
    for _, o in ipairs({ S.a, S.b, S.c }) do unplace(o) end
    for _, it in ipairs({ S.item1, S.item2, S.item3, S.item4 }) do pcall(function() p:getInventory():Remove(it) end) end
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
