-- ZeDUI/tools/qa/lifestyle_side.lua  (Dec 3 2026, QA; tag lss): IN GAME, Lifestyle: Hobbies (Workshop 3403870858, mod
-- id LifestyleHobbies, by Angry) for the director's side by side: the mod alone (ZeDQAShim's bridge, ZeD off) or with
-- ZeD. ONLY ON A THROWAWAY SAVE (Saves/Sandbox/ZeD-Shots-LsVan or ZeD-Shots-LsZed, copies of ZeD-QA with the mod
-- added; lifestyle_side_run.ps1 makes and deletes them). Hermit, Dec 3: Unstable 1.0.18 is support for this mod
-- (punch 283). Both sides walk the same steps, each with a picture:
--   1. the mod's own moodles (hygiene, music, beauty, zen, embarrassed) and its beauty score icon on the HUD
--   2. the inventory with the mod's things (an acoustic guitar, its sheet music book, perfume, a comb, a toothbrush,
--      a Spiffo, its music book)
--   3. right-click menus on the guitar (Practice / Play), the perfume (Apply Fragrance), the Spiffo (Play with toy),
--      the sheet music book (Learn Songs)
--   4. the emote wheel with the mod's Ambitions slice
--   5. the mod's windows: Ambitions, a note popup, the wardrobe question
--   6. the skills page with the mod's Lifestyle skills (Art, Cleaning, Dancing, Meditation, Music)
--   7. practicing the guitar: what the action bar shows for an action the mod runs without a progress bar
-- Pictures lss<v|z>_NN_<what>.png in Zomboid/Screenshots. grep "ZEDQA lss".
local TAG = "lss"
local Z = (ZeD ~= nil and ZeD_CharacterWindow ~= nil)
local SIDE = Z and "z" or "v"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0 }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("lss%s_%02d_%s", SIDE, S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
-- a step runs after n frames; returning "wait" runs it again next frame
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local p = getPlayer()
local pn = p and p:getPlayerNum() or 0
local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()

-- every UI root (and the Lua table behind it) whose Type is one of the names
local function uiOfType(names)
    local out = {}
    pcall(function()
        local ui = UIManager.getUI()
        for i = 0, ui:size() - 1 do
            local e = ui:get(i)
            local t = e:getTable()
            if t and t.Type and names[t.Type] then out[#out + 1] = t end
        end
    end)
    return out
end
local function onScreen(t)
    local ok, d = false, "?"
    pcall(function()
        local x, y, w, h = t:getAbsoluteX(), t:getAbsoluteY(), t:getWidth(), t:getHeight()
        d = string.format("%s %d,%d %dx%d visible %s", tostring(t.Type), x, y, w, h, tostring(t:isVisible()))
        ok = t:isVisible() and x >= 0 and y >= 0 and x + w <= sw and y + h <= sh and w > 0 and h > 0
    end)
    return ok, d
end
local function closeAll(names)
    for _, t in ipairs(uiOfType(names)) do
        pcall(function() if t.close then t:close() end end)
        pcall(function() t:setVisible(false); t:removeFromUIManager() end)
    end
end

-- the debug console hidden, daylight with a clear sky (a throwaway save: nothing put back)
local function cleanLook()
    pcall(function()
        local ui = UIManager.getUI()
        for i = 0, ui:size() - 1 do
            local e = ui:get(i)
            if e:getClass():getSimpleName() == "UIDebugConsole" and e:isVisible() then e:setVisible(false) end
        end
    end)
    pcall(function()
        getGameTime():setTimeOfDay(11.0)
        local cm = getClimateManager()
        for i = 0, cm:getFloatMax() - 1 do
            local v = cm:getClimateFloat(i)
            local l = tostring(v:getName()):lower()
            if l:find("fog", 1, true) or l:find("precip", 1, true) or l:find("cloud", 1, true) then
                v:setEnableAdmin(true); v:setAdminValue(0)
            end
        end
    end)
end

-- the right-click menu's rows, from the game's own menu (ZeD draws from the same options), submenus walked
local function rows(ctx, depth, out, prefix)
    out = out or {}
    depth = depth or 0
    if not ctx or depth > 3 then return out end
    for _, o in ipairs(ctx.options or {}) do
        local name = tostring(o.name)
        out[#out + 1] = { name = (prefix or "") .. name, opt = o, ctx = ctx }
        if o.subOption then
            local sub = nil
            pcall(function() sub = ctx:getSubMenu(o.subOption) end)
            if sub then rows(sub, depth + 1, out, (prefix or "") .. name .. " > ") end
        end
    end
    return out
end
local function names(rs)
    local t = {}
    for _, r in ipairs(rs) do t[#t + 1] = r.name end
    return table.concat(t, " | ")
end
local function findRow(rs, want)
    for _, r in ipairs(rs) do
        if r.name:find(want, 1, true) then return r end
    end
    return nil
end
local function closeMenu()
    pcall(function() local zm = getPlayerContextMenu(pn)._zedMenu; if zm then zm:close() end end)
    pcall(function() getPlayerContextMenu(pn):setVisible(false) end)
    pcall(function() if S.ctx then S.ctx:setVisible(false) end end)
    S.ctx = nil
end
local function itemMenu(item)
    local ctx = nil
    local x, y = math.floor(sw * 0.45), math.floor(sh * 0.30)
    pcall(function() ctx = ISInventoryPaneContextMenu.createMenu(pn, true, { item }, x, y) end)
    S.ctx = ctx
    return ctx
end

local function curAction()
    local cur = nil
    pcall(function()
        local q = ISTimedActionQueue.getTimedActionQueue(p)
        cur = q and q.queue and q.queue[1]
    end)
    return cur
end

-- the inventory open: the game's own window alone, ZeD's Character window with ZeD
local function openInventory()
    if Z then
        pcall(function() if not ZeD_CharacterWindow.isOpen() then ZeD_CharacterWindow.toggleBothPaired(pn) end end)
        pcall(function() ZeD_CharacterWindow.openTab(pn, "equip") end)
    else
        pcall(function() getPlayerInventory(pn):setVisible(true); getPlayerLoot(pn):setVisible(true) end)
    end
end
local function closeInventory()
    if Z then
        pcall(function() if ZeD_CharacterWindow.isOpen() then ZeD_CharacterWindow.toggleBothPaired(pn) end end)
    else
        pcall(function() getPlayerInventory(pn):setVisible(false); getPlayerLoot(pn):setVisible(false) end)
    end
end

local GIVE = {
    "Base.GuitarAcoustic", "Lifestyle.SheetMusicBook", "Base.Perfume", "Base.Comb", "Base.Toothbrush", "Base.Spiffo",
    "Lifestyle.BookMusic1",
}
local MOODLES = { HygieneGood = 0.6, MusicGood = 0.4, BeautyGood = 0.35, Zen = 0.55, Embarrassed = 0.2 }
local LS_TYPES = { LSAmbitionsMenu = true, LSNote = true, WardrobeConfirm = true, LSWarn = true, LSAmbtNote = true }

-- 0. the save, the mod, the look
step(30, function()
    local w = nil
    pcall(function() w = getWorld():getWorld() end)
    S.ok = (w == "ZeD-Shots-LsVan" or w == "ZeD-Shots-LsZed")
    check(S.ok, "the game is a throwaway copy with the mod", tostring(w) .. ", ZeD " .. tostring(Z))
    check(LSMoodleManager ~= nil and LSUtil ~= nil and LSAmbtMng ~= nil, "Lifestyle: Hobbies is loaded",
        "LSMoodleManager " .. tostring(LSMoodleManager ~= nil) .. ", LSUtil " .. tostring(LSUtil ~= nil) .. ", LSAmbtMng " .. tostring(LSAmbtMng ~= nil))
    if not S.ok then return end
    pcall(function() p:setGodMod(true) end)
    pcall(function() p:setZombiesDontAttack(true) end)
    if getGameSpeed() <= 0 then pcall(setGameSpeed, 1) end
    cleanLook()
    pcall(function() if Z and ZeD_CharacterWindow.isOpen() then ZeD_CharacterWindow.toggleBothPaired(pn) end end)
    local sv = {}
    pcall(function()
        sv[#sv + 1] = "Music " .. tostring(SandboxVars.Text.DividerMusicNew)
        sv[#sv + 1] = "Hygiene " .. tostring(SandboxVars.Text.DividerHygiene)
        sv[#sv + 1] = "Art " .. tostring(SandboxVars.Text.DividerArt)
        sv[#sv + 1] = "Ambitions " .. tostring(SandboxVars.LSAmbt.Toggle)
    end)
    say("0. the mod's sandbox switches: " .. table.concat(sv, ", "))
    -- the things both sides carry
    local got, missing = {}, {}
    for _, ft in ipairs(GIVE) do
        local it = nil
        pcall(function() it = p:getInventory():AddItem(ft) end)
        if it then got[ft] = it else missing[#missing + 1] = ft end
    end
    S.items = got
    check(#missing == 0, "0. the mod's things are given", #missing == 0 and (#GIVE .. " items") or ("missing " .. table.concat(missing, ", ")))
    -- a little of each Lifestyle skill, so the skills page has rows to show
    for _, pk in ipairs({ "Music", "Art", "Dancing", "Meditation", "Cleaning" }) do
        pcall(function() p:getXp():AddXP(Perks.FromString(pk), 300) end)
    end
end)

-- 1. the mod's moodles and its beauty score icon
-- (Dec 3 2026, for Build's punch 284 piece 1, the mod's moodles into ZeD's column: every one of the mod's 35 moodles
-- (Properties/MoodleProperties.lua) is lit, at levels 1 to 4 in turn (the mod's rule: 0.15, 0.3, 0.5, 0.7), the five
-- above at their own values. The mod makes one ISMoodles element per moodle, lit or not: "lit" counts level > 0.)
step(10, function()
    if not S.ok then return end
    local names = {}
    pcall(function() for _, v in ipairs(require("Properties/MoodleProperties")) do if v.name then names[#names + 1] = v.name end end end)
    local LV = { 0.2, 0.35, 0.55, 0.8 }
    for i, n in ipairs(names) do pcall(function() LSMoodleManager.setValue(n, MOODLES[n] or LV[(i - 1) % 4 + 1]) end) end
    S.moodleNames = #names
end)
step(90, function()
    if not S.ok then return end
    local seen, off, lit, x0, y0, x1, y1 = 0, {}, 0, nil, nil, nil, nil
    for _, t in ipairs(uiOfType({ ISMoodles = true })) do
        local vis = false
        pcall(function() vis = t:isVisible() end)
        if vis then
            seen = seen + 1
            local ok, d = onScreen(t)
            if not ok then off[#off + 1] = d end
            local lv = 0
            pcall(function() lv = t:level() or 0 end)
            if lv > 0 then
                lit = lit + 1
                pcall(function()
                    local ax, ay = t:getAbsoluteX(), t:getAbsoluteY()
                    x0, y0 = math.min(x0 or ax, ax), math.min(y0 or ay, ay)
                    x1, y1 = math.max(x1 or ax + t:getWidth(), ax + t:getWidth()), math.max(y1 or ay + t:getHeight(), ay + t:getHeight())
                end)
            end
        end
    end
    say(string.format("1. the mod's moodles lit: %d of %d (the mod's own column spans %s)", lit, S.moodleNames or 0,
        x0 and string.format("%d,%d to %d,%d", x0, y0, x1, y1) or "nothing"))
    -- (with ZeD's punch 284 piece 1 the mod's own column is hidden and ZeD's column shows them: checked in 1b)
    local zShows = false
    pcall(function() zShows = Z and ZeD.Moodles and ZeD.Moodles.extrasShown and ZeD.Moodles.extrasShown(pn) == true end)
    S.zMoodles = zShows
    if not zShows then
        check(seen > 0, "1. the mod's moodles show", seen .. " showing")
        check(#off == 0, "1. the mod's moodles are on the screen", #off == 0 and "all inside" or table.concat(off, "; "))
    end
    local icons = uiOfType({ LSBeautyScoreIcon = true })
    local LKz = Z and ZeD.ModSupport and ZeD.ModSupport.LifestyleLooks
    if #icons > 0 and LKz then
        -- (piece 4, 1a858783b: with ZeD's Character window in use, the icon gives way to Identity's Beauty section)
        local v = true
        pcall(function() v = icons[1]:isVisible() end)
        check(not v, "1. with ZeD the mod's beauty score icon is not shown (Identity has Beauty)", "visible " .. tostring(v))
    elseif #icons > 0 then
        local ok, d = onScreen(icons[1])
        check(ok, "1. the mod's beauty score icon is on the screen", d)
    else
        say("1. no beauty score icon (the mod makes it only with its Art switch on)")
    end
    shot("moodles_hud")
end)

-- 1b. (Build 7ed154f38, punch 284 piece 1: the mod's moodles in ZeD's moodle column, after the game's) all 35 in
-- ZeD's list as LS:<name>, the mod's own column hidden, ZeD's stack on the screen (in columns when it has to be),
-- the levels by the mod's rule, the balloon in the mod's words; then the bottom row (the mod's after the game's) and
-- a notice when one rises (ZeD setup's Moodle notices on). Both options are put back.
local function lsLevel(v) if v >= 0.7 then return 4 elseif v >= 0.5 then return 3 elseif v >= 0.3 then return 2 elseif v >= 0.15 then return 1 end return 0 end
local function zLayer() local L; pcall(function() L = ZeD.Moodles.getLayer(pn) end); return L end
local function lsEntries(L)
    local t, firstLS, lastGame = {}, nil, 0
    for i, m in ipairs(L and L._list or {}) do
        if type(m.key) == "string" and m.key:sub(1, 3) == "LS:" then t[#t + 1] = m; firstLS = firstLS or i
        else lastGame = i end
    end
    return t, firstLS, lastGame
end
local function stackOnScreen(L)
    local r = L and L._rect
    if not r then return false, "no stack" end
    local d = string.format("%s at %d,%d %dx%d, %d in it%s", tostring(r.place), r.x, r.y, r.w, r.h, r.n or -1,
        (r.cols and (", " .. r.cols .. " columns of " .. tostring(r.perCol)) or "") .. (r.rows and (", " .. r.rows .. " rows of " .. tostring(r.perRow)) or ""))
    return r.x >= 0 and r.y >= 0 and r.x + r.w <= sw and r.y + r.h <= sh, d
end
step(5, function()
    if not (S.ok and S.zMoodles) then
        if S.ok and Z then say("1b. ZeD does not show the mod's moodles here (before punch 284 piece 1)") end
        return
    end
    local L = zLayer()
    local ls, firstLS, lastGame = lsEntries(L)
    check(#ls == (S.moodleNames or -1), "1b. all the mod's lit moodles are in ZeD's column", #ls .. " of " .. tostring(S.moodleNames) .. " (the game's " .. tostring(L and L._nGame) .. ")")
    check(firstLS == nil or firstLS > lastGame, "1b. the mod's moodles come after the game's", "first LS " .. tostring(firstLS) .. ", last game " .. lastGame)
    local shown = {}
    pcall(function() for n, el in pairs(ZeD.ModSupport.Lifestyle._moodleEls or {}) do if el:isVisible() then shown[#shown + 1] = n end end end)
    check(#shown == 0, "1b. the mod's own column is hidden", #shown == 0 and "none showing" or table.concat(shown, ", "))
    local ok, d = stackOnScreen(L)
    check(ok, "1b. ZeD's moodle stack is on the screen", d)
    local bad, words = {}, {}
    for _, m in ipairs(ls) do
        local n = m.key:sub(4)
        local v = 0
        pcall(function() v = LSMoodleManager.getValue(n) end)
        if m.level ~= lsLevel(v) then bad[#bad + 1] = n .. " " .. tostring(m.level) .. " vs " .. lsLevel(v) end
        if not (type(m.name) == "string" and m.name ~= "" and not m.name:find("^Moodles_")) then words[#words + 1] = n .. " '" .. tostring(m.name) .. "'" end
        if n == "Zen" then say("1b. Zen's balloon: " .. tostring(m.name) .. " | " .. tostring(m.desc)) end
    end
    check(#bad == 0, "1b. each of the mod's moodles shows the level the mod gives it", #bad == 0 and "all match" or table.concat(bad, "; "))
    check(#words == 0, "1b. each balloon has the mod's own words", #words == 0 and "all have" or table.concat(words, "; "))
    -- (Build 9ee1cbcd7: a moodle picture not found at first is asked for again a second later; QA saw one Lifestyle
    -- moodle drawn as its backing alone once at 1280x800) every one of the mod's lit moodles has its picture
    local blank = {}
    for _, m in ipairs(ls) do if m.tex == nil then blank[#blank + 1] = m.key:sub(4) .. " (" .. tostring(m.name) .. ")" end end
    check(#blank == 0, "1b. each of the mod's moodles has its picture (none drawn blank)", #blank == 0 and "all have" or table.concat(blank, ", "))
    shot("moodles_zed_column")
    -- the bottom row
    S.placeWas = nil
    pcall(function() local o = ZeD.Settings.moodlePlaceOption; S.placeWas = o:getValue(); o:setValue(3) end)
end)
step(30, function()
    if not (S.ok and S.zMoodles) then return end
    local L = zLayer()
    local ls, firstLS, lastGame = lsEntries(L)
    check(L and L._rect and L._rect.place == "bottom", "1b. ZeD setup's bottom row takes the moodles", tostring(L and L._rect and L._rect.place))
    check(#ls == (S.moodleNames or -1) and (firstLS == nil or firstLS > lastGame), "1b. in the bottom row the mod's moodles follow the game's", #ls .. " LS, first at " .. tostring(firstLS) .. ", last game " .. lastGame)
    local ok, d = stackOnScreen(L)
    say("1b. the bottom row: " .. d .. (ok and "" or " (runs off the screen)"))
    check(ok, "1b. the bottom row is on the screen", d)
    shot("moodles_bottom_row")
    -- the right-hand column (runs in columns when 36 do not fit one): on the screen, under the watch, above the belt
    pcall(function() ZeD.Settings.moodlePlaceOption:setValue(1) end)
end)
step(30, function()
    if not (S.ok and S.zMoodles) then return end
    local L = zLayer()
    local ok, d = stackOnScreen(L)
    local clear, cd = true, ""
    pcall(function()
        local r = L._rect
        local W = ZeD.Watch and ZeD.Watch.getInstance and ZeD.Watch.getInstance()
        if W and W:isReallyVisible() and not W._belt then
            local wb = W:getAbsoluteY() + W:getHeight()
            local wx = W:getAbsoluteX()
            if r.x + r.w > wx and r.y < wb then clear = false end
            cd = string.format("watch bottom %d", wb)
        end
        local B = ZeD.Belt and ZeD.Belt.getInstance and ZeD.Belt.getInstance(pn)
        if B and B.isReallyVisible and B:isReallyVisible() then
            local bt = B:getAbsoluteY()
            if r.y + r.h > bt then clear = false end
            cd = cd .. string.format(", belt top %d", bt)
        end
    end)
    check(L and L._rect and L._rect.place == "right" and ok, "1b. the right-hand column is on the screen", d)
    check(clear, "1b. the right-hand column is under the watch and above the belt", cd)
    shot("moodles_right_column")
    pcall(function() ZeD.Settings.moodlePlaceOption:setValue(S.placeWas or 1) end)
    -- a notice: Zen down to 1, then up to 3, with Moodle notices on
    pcall(function() local o = ZeD.Settings.moodleNoticesOption; S.noticesWas = o:getValue(); o:setValue(2) end)
    pcall(function() LSMoodleManager.setValue("Zen", 0.2) end)
end)
step(60, function()
    if not (S.ok and S.zMoodles) then return end
    pcall(function() LSMoodleManager.setValue("Zen", 0.55) end)
    S.tn = getTimestampMs()
end)
step(1, function()
    if not (S.ok and S.zMoodles and S.tn) then return end
    local L = zLayer()
    local q = L and L._notices or {}
    local hit = false
    for _, k in ipairs(q) do if k == "LS:Zen" then hit = true end end
    if not hit and getTimestampMs() - S.tn < 4000 then return "wait" end
    check(hit, "1b. Zen rising shows its moodle notice", hit and "LS:Zen in the notices" or ("notices: " .. table.concat(q, ", ")))
    shot("moodle_notice_zen")
    pcall(function() ZeD.Settings.moodleNoticesOption:setValue(S.noticesWas or 1) end)
end)

-- 2. the inventory with the mod's things
step(10, function() if S.ok then openInventory() end end)
step(60, function()
    if not S.ok then return end
    shot("inventory")
end)

-- 3. right-click menus on the mod's things
local MENUS = {
    { ft = "Base.GuitarAcoustic", want = getText("ContextMenu_Play_Practice_GuitarAcoustic"), what = "guitar" },
    { ft = "Base.Perfume", want = getText("ContextMenu_H_PerfumeUse"), what = "perfume" },
    { ft = "Base.Spiffo", want = getText("ContextMenu_Toy_Interact"), what = "spiffo" },
    -- (QA, Dec 3 2026: below Music 2 the mod puts its own refusal row instead of Learn Songs; the step 0 XP gives
    -- Music 1, so either of the mod's rows is its menu showing)
    { ft = "Lifestyle.SheetMusicBook", want = getText("ContextMenu_SheetBook_Read"), alt = getText("ContextMenu_SheetBook_LowSkill"), what = "sheet_music" },
}
for _, m in ipairs(MENUS) do
    step(20, function()
        if not (S.ok and S.items and S.items[m.ft]) then return end
        -- (the guitar's menu needs it in the hands, as a player plays it)
        if m.what == "guitar" then pcall(function() p:setPrimaryHandItem(S.items[m.ft]); p:setSecondaryHandItem(S.items[m.ft]) end) end
        itemMenu(S.items[m.ft])
    end)
    step(45, function()
        if not (S.ok and S.ctx) then
            if S.ok then check(false, "3. the " .. m.what .. "'s right-click menu opens", "no menu") end
            return
        end
        local rs = rows(S.ctx)
        say("3. the " .. m.what .. "'s menu: " .. #rs .. " rows: " .. names(rs))
        local hitRow = findRow(rs, m.want) or (m.alt and findRow(rs, m.alt))
        check(hitRow ~= nil, "3. the " .. m.what .. "'s menu has the mod's " .. m.want .. (m.alt and (" (or " .. m.alt .. ")") or ""), hitRow and hitRow.name or "not there")
        if Z then
            local zr = 0
            pcall(function()
                local zm = getPlayerContextMenu(pn)._zedMenu
                if zm and zm._levels and zm._levels[1] then zr = #(zm._levels[1].rows or {}) end
            end)
            check(zr > 0, "3. ZeD draws the " .. m.what .. "'s menu", zr .. " rows in ZeD's menu")
        end
        shot("menu_" .. m.what)
        if m.what == "guitar" then S.guitarRows = rs end
    end)
    step(5, function() closeMenu() end)
end
step(5, function() if S.ok then closeInventory() end end)

-- 4. the emote wheel with the mod's Ambitions slice
step(20, function()
    if not S.ok then return end
    pcall(function()
        local m = ISEmoteRadialMenu:new(p)
        m:fillMenu()
        S.emote = m
    end)
end)
step(45, function()
    if not S.ok then return end
    local out, want = {}, getText("IGUI_LSAmbitions_RadialOption")
    pcall(function()
        for _, s in ipairs(getPlayerRadialMenu(pn).slices or {}) do out[#out + 1] = tostring(s.text):gsub("\n", " ") end
    end)
    local has = false
    for _, s in ipairs(out) do if s:find(want, 1, true) then has = true end end
    say("4. the emote wheel: " .. #out .. " slices: " .. table.concat(out, " | "))
    check(has, "4. the emote wheel has the mod's " .. want, has and "there" or "not there")
    shot("emote_wheel")
end)
step(5, function() pcall(function() getPlayerRadialMenu(pn):undisplay() end) end)

-- 5. the mod's windows
step(15, function() if S.ok then pcall(function() LSAmbtMng.AmbitionsMenu() end) end end)
step(60, function()
    if not S.ok then return end
    -- with ZeD (Build 4b2a52dc6, punch 284 piece 3): the Character window on the Journal's Ambitions page instead
    local LA = Z and ZeD.ModSupport and ZeD.ModSupport.LifestyleAmbitions
    if LA and LA.on() then
        local mine = false
        for _, t in ipairs(uiOfType({ LSAmbitionsMenu = true })) do pcall(function() if t:isVisible() then mine = true end end) end
        local cw, page = nil, nil
        pcall(function() cw = ZeD_CharacterWindow.getWindow(pn) end)
        pcall(function() page = ZeD.JournalTab.pageIndex(LA.PAGE_ID) end)
        local on = cw ~= nil and ZeD_CharacterWindow.isOpen(pn) and cw._activeTab == "journal" and cw._journalSubTab == page
        check(on and not mine, "5. with ZeD, Ambitions opens on the Journal's Ambitions page (not the mod's window)",
            "page " .. tostring(on) .. ", the mod's window " .. tostring(mine))
        shot("ambitions")
        return
    end
    local w = uiOfType({ LSAmbitionsMenu = true })[1]
    local ok, d = false, "not open"
    if w then ok, d = onScreen(w) end
    check(ok, "5. the mod's Ambitions window opens on the screen", d)
    shot("ambitions")
end)
step(5, function()
    closeAll({ LSAmbitionsMenu = true, LSAmbitionsConfMenu = true })
    if Z then closeInventory() end
end)
step(15, function()
    if not S.ok then return end
    pcall(function() LSUtil.doNote(p, { "QA: a note from Lifestyle: Hobbies, as its tutorials and level-ups show them.", "ZeDQA", nil, 30, nil, "QA info panel text", false }) end)
    S.t5 = getTimestampMs()
end)
step(120, function()
    if not S.ok then return end
    local w = uiOfType({ LSNote = true })[1]
    local ok, d = false, "not shown"
    if w then ok, d = onScreen(w) end
    -- (Build b2175d21d, punch 284 piece 2: with ZeD setup's Messages catch on, the note is ZeD's notice instead, a
    -- balloon and a line in Messages; lifestyle_popups.lua checks that in full)
    local LS = Z and ZeD.ModSupport and ZeD.ModSupport.Lifestyle
    if LS and LS.catching and LS.catching() then
        local s = ZeD.Messages.sources[LS.modName()]
        local kept = false
        for _, it in ipairs(s and s.items or {}) do if tostring(it.text or ""):find("QA: a note from Lifestyle", 1, true) then kept = true end end
        -- (a note waits its turn in the mod's queue: the skill XP of step 0 may have put a level-up note first, ten
        -- seconds, and the next comes on the game minute after)
        if not kept and S.t5 and getTimestampMs() - S.t5 < 40000 then return "wait" end
        say(string.format("5. the note's line came %.1f s after it was made", (getTimestampMs() - (S.t5 or 0)) / 1000))
        check(w == nil and kept, "5. with ZeD's Messages catch on, the mod's note is kept in Messages", "the mod's note " .. (w and "shows" or "does not show") .. ", the line " .. tostring(kept))
        shot("note")
        return
    end
    check(ok, "5. the mod's note shows on the screen", d)
    -- (Build fab1d08c1, Hermit "Fit the note": with ZeD the note takes ZeD's narrow type and keeps its game-alone size,
    -- 560x223 at 4K on Dec 3 (700x378 before); it starts under ZeD's corner watch when the two would touch)
    if Z and w and ZeD.ModSupport and ZeD.ModSupport.Lifestyle and ZeD.ModSupport.Lifestyle.fitNote then
        local nw, nh = w:getWidth(), w:getHeight()
        if getCore():getScreenWidth() >= 3000 then
            check(nw <= 600 and nh <= 280, "5. the mod's note keeps about its game-alone size (560x223)", string.format("%dx%d", nw, nh))
        end
        local W = ZeD.Watch and ZeD.Watch.getInstance and ZeD.Watch.getInstance()
        local clash, wd = false, "no corner watch"
        pcall(function()
            if W and W:isReallyVisible() and not W._belt then
                local ax, ay, aw, ah = w:getAbsoluteX(), w:getAbsoluteY(), nw, nh
                local bx, by, bw, bh = W:getAbsoluteX(), W:getAbsoluteY(), W:getWidth(), W:getHeight()
                clash = ax < bx + bw and bx < ax + aw and ay < by + bh and by < ay + ah
                wd = string.format("note %d,%d %dx%d, watch %d,%d %dx%d", ax, ay, aw, ah, bx, by, bw, bh)
            end
        end)
        check(not clash, "5. the mod's note is clear of ZeD's corner watch", wd)
    end
    shot("note")
end)
step(5, function() closeAll({ LSNote = true }) end)
step(15, function() if S.ok then pcall(function() LSWardrobeContextMenu.onSetAction(p, "Casual") end) end end)
step(45, function()
    if not S.ok then return end
    local w = uiOfType({ WardrobeConfirm = true })[1]
    local ok, d = false, "not open"
    if w then ok, d = onScreen(w) end
    -- (piece 4, 1a858783b: with ZeD the question is the game's, drawn as ZeD's prompt)
    local q = nil
    if Z and ZeD.ModSupport and ZeD.ModSupport.LifestyleLooks then
        for _, o in ipairs(ZeD.Prompt and ZeD.Prompt.open or {}) do
            pcall(function() if o:isVisible() and not o._dead then q = o end end)
        end
        if q then ok, d = onScreen(q) end
        S.wq = q
    end
    check(ok, "5. the mod's wardrobe question opens on the screen" .. (q and " (as ZeD's question)" or ""), d)
    shot("wardrobe_question")
end)
step(5, function()
    closeAll({ WardrobeConfirm = true })
    if S.wq then pcall(function() S.wq:answerCancel() end); S.wq = nil end
end)

-- 6. (Build ea43d2e59) a Lifestyle skill switched off in the sandbox (Art: DividerArt) is left off ZeD's Skills tab,
-- as the mod leaves it off the game's page; the switch is put back at once
step(5, function()
    if not (S.ok and Z and ZeD.SkillsTab and ZeD.SkillsTab.gatherData and SandboxVars and SandboxVars.Text) then return end
    local function hasArt()
        local d = ZeD.SkillsTab.gatherData(p)
        for _, c in ipairs(d and d.categories or {}) do
            for _, sk in ipairs(c.skills or {}) do
                if sk.perk and tostring(sk.perk:getType()) == "Art" then return true end
            end
        end
        return false
    end
    local was = SandboxVars.Text.DividerArt
    local on, off = false, true
    pcall(function() on = hasArt() end)
    SandboxVars.Text.DividerArt = false
    pcall(function() off = hasArt() end)
    SandboxVars.Text.DividerArt = was
    check(on and not off, "6. a Lifestyle skill switched off in the sandbox leaves ZeD's Skills tab", "Art listed: switch on " .. tostring(on) .. ", off " .. tostring(off))
end)
-- 6. the skills page with the mod's Lifestyle skills
step(15, function()
    if not S.ok then return end
    if Z then
        pcall(function() ZeD_CharacterWindow.openTab(pn, "skills") end)
    else
        pcall(function()
            local info = getPlayerInfoPanel(pn)
            info:setVisible(true)
            info.panel:activateView(getText("IGUI_XP_Skills"))
        end)
    end
end)
-- (the Lifestyle group is the game's last skill group: scrolled to the bottom so the picture shows it)
step(20, function()
    if not S.ok then return end
    if Z then
        pcall(function()
            local win = ZeD_CharacterWindow.getWindow(pn)
            local sc = win and win._skillsScroll
            if sc then sc:setScrollPos(1.0) end
        end)
    else
        pcall(function()
            local v = getPlayerInfoPanel(pn).panel:getActiveView()
            v:setYScroll(-(v:getScrollHeight() - v:getHeight()))
        end)
    end
end)
step(60, function()
    if not S.ok then return end
    local lv = {}
    for _, pk in ipairs({ "Music", "Art", "Dancing", "Meditation", "Cleaning" }) do
        pcall(function() lv[#lv + 1] = pk .. " " .. tostring(p:getPerkLevel(Perks.FromString(pk))) end)
    end
    say("6. the Lifestyle skills: " .. table.concat(lv, ", "))
    shot("skills")
end)
step(5, function()
    if Z then pcall(function() if ZeD_CharacterWindow.isOpen() then ZeD_CharacterWindow.toggleBothPaired(pn) end end)
    else pcall(function() getPlayerInfoPanel(pn):setVisible(false) end) end
end)

-- 7. practicing the guitar: the mod's action runs with no progress bar of its own
step(15, function()
    if not (S.ok and S.items and S.items["Base.GuitarAcoustic"]) then return end
    itemMenu(S.items["Base.GuitarAcoustic"])
    local r = findRow(rows(S.ctx), getText("ContextMenu_Play_Practice_GuitarAcoustic"))
    closeMenu()
    if not r then check(false, "7. the guitar's Practice row is there to pick", "not there"); return end
    local o = r.opt
    local ok, err = pcall(function() o.onSelect(o.target, o.param1, o.param2, o.param3, o.param4, o.param5, o.param6, o.param7, o.param8, o.param9, o.param10) end)
    if not ok then say("ERR the Practice row's own action: " .. tostring(err)) end
    S.t7 = getTimestampMs()
end)
step(1, function()
    if not S.ok or not S.t7 then return end
    local cur = curAction()
    if (not cur or cur.Type == "ISPathFindAction" or cur.Type == "ISEquipWeaponAction") and getTimestampMs() - S.t7 < 8000 then return "wait" end
    check(cur ~= nil, "7. practicing the guitar runs", cur and tostring(cur.Type) or "nothing in the queue")
    if cur then
        local useBar = nil
        pcall(function() useBar = cur.useProgressBar end)
        local words, bar = nil, nil
        if Z then
            pcall(function() words = ZeD.ActionBar.label(cur) end)
            pcall(function() local st = ZeD.ActionBar.state(p, pn); bar = st and st.label end)
        end
        say(string.format("7. the action %s: the mod's progress bar %s; ZeD's words %s, ZeD's bar %s",
            tostring(cur.Type), tostring(useBar), tostring(words), tostring(bar)))
        -- (Build ea43d2e59, punch 283: ZeD's bar names the mod's actions; before, each read WORKING)
        if Z and ZeD.ModSupport and ZeD.ModSupport.Lifestyle then
            check(words ~= nil and words ~= "WORKING" and bar ~= "WORKING", "7. ZeD's action bar names the mod's practicing", tostring(words) .. " / " .. tostring(bar))
        end
    end
end)
step(120, function()
    if not S.ok then return end
    shot("practicing_guitar")
end)
step(5, function()
    pcall(function() ISTimedActionQueue.clear(p) end)
    pcall(function() p:StopAllActionQueue() end)
end)

local frames, fin = 0, 0
local function tick()
    if fin > 0 then
        fin = fin + 1
        if fin > 3 then Events.OnRenderTick.Remove(tick); say("DONE") end
        return
    end
    local st = S.steps[S.i]
    if not st then
        say("end: " .. S.pass .. " pass, " .. S.fail .. " fail")
        say((S.fail == 0) and ("VERDICT PASS " .. S.pass) or ("VERDICT FAIL " .. S.fail))
        fin = 1
        return
    end
    frames = frames + 1
    if frames >= st.n then
        local ok, r = pcall(st.fn)
        if not ok then check(false, "step " .. S.i .. " ran without an error", r) end
        if ok and r == "wait" then return end
        frames = 0
        S.i = S.i + 1
    end
end
Events.OnRenderTick.Add(tick)
