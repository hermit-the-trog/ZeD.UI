-- ZeDUI/tools/qa/zedqa_278_memoriam.lua  (Dec 1 2026, QA; tag q278): IN GAME, punch list 278 (In Memoriam, Build
-- 3b4c25e40). RUN ONLY ON THE THROWAWAY SAVE (zedqa_278_memoriam.ps1 copies ZeD-QA to Saves/Sandbox/ZeD-Shots-Memoriam
-- and deletes it after): the character dies. Before the death: kills with an axe (2), a hammer (1) and a kitchen knife
-- (1) through the game's own hits, two skills raised, a skill book read through, a magazine read, a recipe learned.
-- Then the death, and:
--   * the report the death kept (ZeD.Death.records[0].mem) against the game, read just before: the kills in all and
--     by kind, the skills, recipes, skill books, literature, survivor kills, killed by a fall, hours survived;
--   * the alert's row: Pay your respects leftmost, before Shut down; Restart the default;
--   * the pad: Left walks Restart, Main menu, Shut down, Pay your respects; Right from nothing lands on Restart; A
--     before any walk is Restart (Restart stubbed: counted, never run); A on Pay your respects opens the window and
--     closing it puts the focus back on that button; X and B unchanged (X: Main menu stubbed and counted);
--   * the window: Copy puts the whole story and the Life Facts on the clipboard as plain text (the clipboard kept and
--     put back); Return and Escape close only the window (the alert still up, Restart never run);
--   * the window in Dark, Light and High contrast; the alert's row in German, Russian and French (the four words read
--     from ZeD's own Translate files, ZeD.tr stood in for the picture): every button inside the alert, none over another.
-- Pictures q278_alert, q278_window_<theme>, q278_row_<lang>. Ends with the alert up (the run script takes it to the
-- main menu by its own Main menu, the same game). grep "ZEDQA q278".
if not RT then
    print("ZEDQA q278 FAIL the kit (rt_kit.lua) is not loaded")
    print("ZEDQA q278 VERDICT FAIL 1")
    print("ZEDQA q278 DONE")
    return
end
local Q = RT.make("q278")
Q.maxMs = 600000
local S = { p = RT.p, pn = RT.pn, zs = {} }
local function say(s) print("ZEDQA q278 " .. tostring(s)) end
local function shot(n) local ok = pcall(function() getCore():TakeFullScreenshot(n .. ".png") end); say((ok and "shot " or "ERR shot ") .. n) end
local function opt(id) return ZeD.Settings.opts and ZeD.Settings.opts.dict and ZeD.Settings.opts.dict[id] end
local function setTheme(i) local o = opt("baseTheme"); if o then pcall(function() o:setValue(i) end); pcall(ZeD.Settings.applyThemeNow) end end
local function alert() return ISPostDeathUI and ISPostDeathUI.instance and ISPostDeathUI.instance[S.pn] end
local function rec() return ZeD.Death and ZeD.Death.records and ZeD.Death.records[S.pn] end
local IMW = ZeD.InMemoriamWin

-- the save must be the throwaway one
Q.step(5, function()
    local w = nil
    pcall(function() w = getWorld():getWorld() end)
    S.ok = (w == "ZeD-Shots-Memoriam")
    pcall(function() S.themeWas = opt("baseTheme"):getValue() end)
    Q.check(S.ok, "the game is the throwaway copy (the character will die)", tostring(w))
end)

-- ===================================================================== a life to remember
local KILLS = { { "Base.Axe", 2 }, { "Base.Hammer", 1 }, { "Base.KitchenKnife", 1 } }
local function spawnZ()
    local z = nil
    pcall(function()
        local list = addZombiesInOutfit(math.floor(S.p:getX()) + 2, math.floor(S.p:getY()), 0, 1, nil, 0)
        if list and list:size() > 0 then z = list:get(0) end
    end)
    if z then pcall(function() z:setUseless(true) end); S.zs[#S.zs + 1] = z end
    return z
end
local function dead(z) local d = true; pcall(function() d = z:isDead() or z:getHealth() <= 0 end); return d end
Q.step(5, function()
    if not S.ok then return end
    pcall(function() S.p:setGodMod(false) end)
    pcall(function() S.p:setInvisible(false) end)
    S.k0 = nil
    pcall(function() ZeD.KillTracker.settle(S.p); S.k0 = ZeD.KillTracker.total(S.p) end)
    S.kind0 = {}
    pcall(function() local d = ZeD.KillTracker.data(S.p); for k, v in pairs(d.weapon or {}) do S.kind0[k] = v end end)
    pcall(function() S.p:setGodMod(true) end)   -- (until the death: the zombies are useless, but no chances)
    say("before: kills " .. tostring(S.k0))
    S.ki, S.kn = 1, 0
end)
for _ = 1, 4 do
    Q.step(15, function()
        if not S.ok then return end
        local k = KILLS[S.ki]
        if not k then return end
        local wpn = nil
        pcall(function() wpn = S.p:getInventory():AddItem(k[1]) end)
        local z = spawnZ()
        if wpn and z then
            for _ = 1, 40 do
                if dead(z) then break end
                pcall(function() z:Hit(wpn, S.p, 3.0, false, 1.0) end)
            end
        end
        say("killed with " .. k[1] .. ": " .. tostring(z and dead(z)))
        S.kn = S.kn + 1
        if S.kn >= k[2] then S.ki, S.kn = S.ki + 1, 0 end
    end)
end
Q.step(60, function()
    if not S.ok then return end
    pcall(function() S.p:setPerkLevelDebug(Perks.Carpentry, 3) end)
    pcall(function() S.p:setPerkLevelDebug(Perks.Cooking, 2) end)
    local okB = pcall(function() S.p:getAlreadyReadBook():add("Base.BookCarpentry1") end)
    local okL = pcall(function() S.p:getReadLiterature():add("Base.MagazineCrossword1") end)
    if not okL then okL = pcall(function() S.p:addReadLiterature("Base.MagazineCrossword1") end) end
    local okR = pcall(function() S.p:learnRecipe("Make Mildew Cure") end)
    say("staged: skill book " .. tostring(okB) .. ", literature " .. tostring(okL) .. ", recipe " .. tostring(okR))
end)
-- the game's own numbers, read just before the death
Q.step(30, function()
    if not S.ok then return end
    local e = {}
    pcall(function() ZeD.KillTracker.settle(S.p); e.kills = ZeD.KillTracker.total(S.p) end)
    e.kind = {}
    pcall(function() local d = ZeD.KillTracker.data(S.p); for k, v in pairs(d.weapon or {}) do e.kind[k] = v end end)
    pcall(function() e.recipes = S.p:getKnownRecipes():size() end)
    pcall(function() e.books = S.p:getAlreadyReadBook():size() end)
    pcall(function() e.lit = S.p:getReadLiterature():size() end)
    pcall(function() e.survK = S.p:getSurvivorKills() end)
    pcall(function() e.fall = S.p:isKilledByFall() end)
    pcall(function() e.hrs = S.p:getHoursSurvived() end)
    pcall(function() e.carp = S.p:getPerkLevel(Perks.Carpentry); e.cook = S.p:getPerkLevel(Perks.Cooking) end)
    local ks = {}
    for k, v in pairs(e.kind) do ks[#ks + 1] = k .. " " .. v end
    table.sort(ks)
    say("the game before the death: kills " .. tostring(e.kills) .. " (" .. table.concat(ks, ", ") .. "), recipes " .. tostring(e.recipes)
        .. ", skill books " .. tostring(e.books) .. ", literature " .. tostring(e.lit) .. ", survivor kills " .. tostring(e.survK)
        .. ", by a fall " .. tostring(e.fall) .. ", hours " .. tostring(e.hrs) .. ", Carpentry " .. tostring(e.carp) .. ", Cooking " .. tostring(e.cook))
    Q.check(e.kills ~= nil and S.k0 ~= nil and e.kills >= S.k0 + 4, "four kills made (axe 2, hammer 1, knife 1)", tostring(S.k0) .. " -> " .. tostring(e.kills))
    S.e = e
end)
-- the death
Q.step(10, function()
    if not S.ok then return end
    pcall(function() S.p:setGodMod(false) end)
    pcall(function() S.p:setHealth(0) end)
    pcall(function() S.p:getBodyDamage():setOverallBodyHealth(0) end)
    pcall(function() S.p:Kill(nil) end)
    say("the character dies")
end)
Q.waitFor(10, 1800, function()
    if not S.ok then return true end
    local a = alert()
    return a ~= nil and a.waitOver == true and rec() ~= nil
end, function(ok)
    if not S.ok then return end
    local a, r = alert(), rec()
    Q.check(ok and a ~= nil, "the death alert is up and answers", tostring(a ~= nil) .. ", wait over " .. tostring(a and a.waitOver))
    local m = r and r.mem
    Q.check(m ~= nil, "the death kept a report (Pay your respects has one)")
    if not m then return end
    S.m = m
    local e = S.e or {}
    say("the report: " .. tostring(m.name) .. ", kills " .. tostring(m.kills) .. ", recipes " .. tostring(m.recipes) .. ", books " .. tostring(m.books)
        .. ", lit " .. tostring(m.lit) .. ", survK " .. tostring(m.survK) .. ", fall " .. tostring(m.fall) .. ", hrs " .. tostring(m.hrs)
        .. ", town " .. tostring(m.town) .. ", fav " .. tostring(m.fav))
    Q.check(m.kills == e.kills, "report: the kills in all match the game's", tostring(m.kills) .. " = " .. tostring(e.kills))
    local mk = {}
    for _, k in ipairs(m.kinds or {}) do mk[k.k] = k.n end
    local bad = {}
    for k, v in pairs(e.kind or {}) do if mk[k] ~= v then bad[#bad + 1] = k .. " " .. tostring(mk[k]) .. "/" .. v end end
    Q.check(#bad == 0 and (mk.Axe or 0) >= 2, "report: the kills by kind match the game's (axe, hammer, knife among them)", #bad > 0 and table.concat(bad, ", ") or ("Axe " .. tostring(mk.Axe) .. ", SmallBlunt " .. tostring(mk.SmallBlunt) .. ", SmallBlade " .. tostring(mk.SmallBlade)))
    Q.check(m.recipes == e.recipes, "report: recipes known match", tostring(m.recipes) .. " = " .. tostring(e.recipes))
    Q.check(m.books == e.books and (e.books or 0) >= 1, "report: skill books read through match (getAlreadyReadBook, seen live)", tostring(m.books) .. " = " .. tostring(e.books))
    Q.check(m.lit == e.lit, "report: literature read matches (getReadLiterature, seen live)", tostring(m.lit) .. " = " .. tostring(e.lit))
    Q.check((m.survK or 0) == (e.survK or 0), "report: survivor kills match (getSurvivorKills, seen live)", tostring(m.survK) .. " = " .. tostring(e.survK))
    Q.check((m.fall == 1) == (e.fall == true), "report: killed by a fall matches (isKilledByFall, seen live)", tostring(m.fall) .. " / " .. tostring(e.fall))
    Q.check(m.hrs ~= nil and e.hrs ~= nil and math.abs(m.hrs - e.hrs) < 1, "report: hours survived match", tostring(m.hrs) .. " ~ " .. tostring(e.hrs))
    -- every skill the game has above 0 is in the report at its level, and nothing else (Cooking raised to 2 above)
    local game, n = {}, 0
    pcall(function()
        for i = 0, PerkFactory.PerkList:size() - 1 do
            local perk = PerkFactory.PerkList:get(i)
            if perk:getParent() ~= Perks.None then
                local lv = S.p:getPerkLevel(perk:getType())
                if lv and lv > 0 then game[tostring(perk:getName())] = lv; n = n + 1 end
            end
        end
    end)
    local off, got = {}, 0
    for _, s in ipairs(m.skills or {}) do
        got = got + 1
        if game[s.n] ~= s.l then off[#off + 1] = s.n .. " " .. tostring(s.l) .. "/" .. tostring(game[s.n]) end
    end
    Q.check(n > 0 and got == n and #off == 0, "report: every skill above 0 at the game's level", got .. " of " .. n .. (#off > 0 and (": " .. table.concat(off, ", ")) or ""))
    local cook = nil
    for _, s in ipairs(m.skills or {}) do if s.n == tostring(PerkFactory.getPerk(Perks.Cooking):getName()) then cook = s.l end end
    Q.check(cook == e.cook, "report: Cooking raised for the run is in it", "Cooking " .. tostring(cook) .. " = " .. tostring(e.cook))
    -- (Build d7d670cbe) the year: a save holding a small year counts from 1993
    local dl = nil
    pcall(function() dl = ZeD.InMemoriam.datesLine(m) end)
    local dls = tostring(dl)
    Q.check(dl ~= nil and dls:find("1993", 1, true) ~= nil and not dls:find(", -1", 1, true) and not dls:find(", 0 ", 1, true),
        "report: the dates carry a real year (1992 or 1993), not 0 or -1", dls)
    -- the town: the map test and the lookup, on Muldraugh's own label (the death spot itself is past every town's reach)
    local map = nil
    pcall(function() map = tostring(getWorld():getMap()) end)
    local SD, hit = ZeD.MapsSurveyData, nil
    for _, t in ipairs((SD and SD.towns) or {}) do
        if tostring(t.key):find("Muldraugh", 1, true) then hit = t end
    end
    local got = hit and ZeD.InMemoriam.townAt(hit.x, hit.y)
    Q.check(map ~= nil and map:find("Muldraugh, KY", 1, true) ~= nil, "town: the map test holds on 42.23 (the game's map is Muldraugh, KY)", tostring(map))
    Q.check(hit ~= nil and got == hit.key, "town: Muldraugh's own place gives Muldraugh", tostring(hit and hit.key) .. " -> " .. tostring(got))
end)

-- ===================================================================== the alert's row
Q.step(30, function()
    if not S.m then return end
    local a = alert()
    local row = a:zedRow()
    local ids = {}
    for _, b in ipairs(row) do ids[#ids + 1] = b[1] end
    Q.check(ids[1] == "respects" and ids[2] == "quit", "the row: Pay your respects leftmost, before Shut down", table.concat(ids, ", "))
    shot("q278_alert")
    -- the stubs: Restart and Main menu counted, never run
    S.restarts, S.menus = 0, 0
    S.rsWas, S.mnWas = a.zedRestart, a.zedMenu
    a.zedRestart = function() S.restarts = S.restarts + 1 end
    a.zedMenu = function() S.menus = S.menus + 1 end
    -- A before any walk: Restart
    a._joyFocusId = nil
    a:onJoypadDown(Joypad.AButton, {})
    Q.check(S.restarts == 1, "pad: A before any walk presses Restart (the default)", S.restarts .. " restart(s)")
    -- X: Main menu, unchanged
    a:onJoypadDown(Joypad.XButton, {})
    Q.check(S.menus == 1, "pad: X is Main menu, unchanged", S.menus .. " menu press(es)")
    -- B: Shut down's question, unchanged; B again cancels it
    a:onJoypadDown(Joypad.BButton, {})
    Q.check(a._asking == true, "pad: B asks Shut down's question, unchanged")
    a:onJoypadDown(Joypad.BButton, {})
    Q.check(a._asking == false, "pad: B again cancels the question")
    -- Right from nothing lands on Restart; Left walks to Main menu, Shut down, Pay your respects
    a._joyFocusId = nil
    a:onJoypadDirRight({})
    local r1 = a._joyFocusId
    a:onJoypadDirLeft({}); local l1 = a._joyFocusId
    a:onJoypadDirLeft({}); local l2 = a._joyFocusId
    a:onJoypadDirLeft({}); local l3 = a._joyFocusId
    a:onJoypadDirLeft({}); local l4 = a._joyFocusId
    Q.check(r1 == "restart" and l1 == "menu" and l2 == "quit" and l3 == "respects" and l4 == "respects",
        "pad: Right lands on Restart, Left walks Main menu, Shut down, Pay your respects and stops there", table.concat({ tostring(r1), tostring(l1), tostring(l2), tostring(l3), tostring(l4) }, " > "))
    -- A on Pay your respects: the window (as with a pad: the alert's joyfocus set)
    S.jfWas = a.joyfocus
    a.joyfocus = a.joyfocus or {}
    a:onJoypadDown(Joypad.AButton, {})
    Q.check(IMW.win ~= nil and not IMW.win._done, "pad: A on Pay your respects opens the In Memoriam window")
    Q.check(S.restarts == 1, "pad: and Restart did not run", S.restarts .. " restart(s)")
end)
Q.step(40, function()
    if not (S.m and IMW.win) then return end
    setTheme(1); shot("q278_window_dark")
end)
Q.step(40, function() if S.m and IMW.win then setTheme(2) end end)
Q.step(40, function() if S.m and IMW.win then shot("q278_window_light"); setTheme(3) end end)
Q.step(40, function() if S.m and IMW.win then shot("q278_window_hc") end end)
-- Copy: the whole story and the Life Facts as plain text
Q.step(10, function()
    if not (S.m and IMW.win) then return end
    pcall(function() S.clip0 = Clipboard.getClipboard() end)
    pcall(function() Clipboard.setClipboard("zedqa-before") end)
    IMW.win:doCopy()
    local t = nil
    pcall(function() t = Clipboard.getClipboard() end)
    t = tostring(t)
    local lines = 0
    for _ in string.gmatch(t, "\n") do lines = lines + 1 end
    say("copied (" .. #t .. " characters, " .. lines .. " lines):\n" .. t)
    Q.check(t ~= "zedqa-before" and #t > 200, "Copy puts the report on the clipboard", #t .. " characters")
    Q.check(t:find(tostring(S.m.name), 1, true) ~= nil and t:find(tostring(S.m.kills), 1, true) ~= nil, "Copy: the text has the name and the kills")
    Q.check(not t:find("<", 1, true) and not t:find("%[b%]") and not t:find("<RGB", 1, true), "Copy: plain text (no markup)")
    Q.check(IMW.win._copiedAt ~= nil, "Copy shows its check (the copied mark's time is set)")
    if S.clip0 ~= nil then pcall(function() Clipboard.setClipboard(S.clip0) end) end
end)
-- closing by Return: only the window; the focus back on Pay your respects (opened by the pad)
Q.step(10, function()
    if not (S.m and IMW.win) then return end
    IMW.win:onKeyPress(Keyboard.KEY_RETURN)
end)
Q.step(20, function()
    if not S.m then return end
    local a = alert()
    Q.check(IMW.win == nil and a ~= nil and a:isVisible(), "Return closes only the window (the alert still up)")
    Q.check(S.restarts == 1, "Return: Restart did not run", S.restarts .. " restart(s)")
    Q.check(a._joyFocusId == "respects", "closing the window puts the pad's focus back on Pay your respects", tostring(a._joyFocusId))
    a.joyfocus = S.jfWas
    a:zedRespects()
end)
Q.step(20, function()
    if not (S.m and IMW.win) then return end
    IMW.win:onKeyPress(Keyboard.KEY_ESCAPE)
end)
Q.step(20, function()
    if not S.m then return end
    local a = alert()
    Q.check(IMW.win == nil and a ~= nil and a:isVisible() and S.restarts == 1, "Escape closes only the window (the alert up, Restart never run)", S.restarts .. " restart(s)")
    setTheme(S.themeWas or 1)
end)

-- ===================================================================== the row in the longest languages
local function langWords(lang)
    local keys = { "UI_ZeD_Mem_Pay", "UI_ZeD_Death_ShutDown", "UI_ZeD_Death_MainMenu", "UI_ZeD_Death_Restart" }
    local text = nil
    for _, path in ipairs({ "media/lua/shared/Translate/" .. lang .. "/UI.json", "42/media/lua/shared/Translate/" .. lang .. "/UI.json" }) do
        pcall(function()
            local r = getModFileReader("ZeD_UI", path, false)
            if r then
                local parts, l = {}, r:readLine()
                while l do parts[#parts + 1] = l; l = r:readLine() end
                r:close()
                text = table.concat(parts, "\n")
            end
        end)
        if text then break end
    end
    if not text then return nil end
    local out = {}
    for _, k in ipairs(keys) do
        local v = string.match(text, "\"" .. k .. "\"%s*:%s*\"(.-)\"%s*[,}\n]")
        if v then out[k] = v end
    end
    return out
end
for _, lang in ipairs({ "DE", "RU", "FR" }) do
    Q.step(10, function()
        if not S.m then return end
        local words = langWords(lang)
        if not words then Q.skip("the row in " .. lang, "the Translate file could not be read"); return end
        S.trWas = S.trWas or ZeD.tr
        ZeD.tr = function(k, ...) if words[k] then return words[k] end return S.trWas(k, ...) end
        S.lang = lang
    end)
    Q.step(20, function()
        if not (S.m and S.lang == lang) then return end
        local a = alert()
        local W = a:getWidth()
        local bad, n = {}, 0
        local hs = {}
        for _, h in ipairs(a._hits or {}) do
            if h.id == "respects" or h.id == "quit" or h.id == "menu" or h.id == "restart" then
                n = n + 1; hs[#hs + 1] = h
                if h.x < 0 or h.x + h.w > W then bad[#bad + 1] = h.id .. " outside" end
            end
        end
        for i = 1, #hs do for j = i + 1, #hs do
            local p, q = hs[i], hs[j]
            if p.x < q.x + q.w and q.x < p.x + p.w then bad[#bad + 1] = p.id .. " over " .. q.id end
        end end
        Q.check(n == 4 and #bad == 0, "the row in " .. lang .. ": all four buttons inside the alert, none over another", n .. " buttons, alert " .. math.floor(W) .. " px" .. (#bad > 0 and (": " .. table.concat(bad, ", ")) or ""))
        shot("q278_row_" .. string.lower(lang))
    end)
end
Q.step(5, function()
    if S.trWas then ZeD.tr = S.trWas; S.trWas = nil end
    local a = alert()
    if a and S.rsWas then a.zedRestart, a.zedMenu = S.rsWas, S.mnWas end
    say("stubs and words put back; the alert stays up for the run script")
end)
Q.start()
