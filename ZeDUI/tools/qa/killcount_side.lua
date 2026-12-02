-- ZeDUI/tools/qa/killcount_side.lua  (Dec 2 2026, QA; tag kcs): IN GAME, KillCount (Workshop 2553809727) for the
-- director's side by side, the mod alone (ZeDQAShim's bridge, ZeD off) or with ZeD. ONLY ON A THROWAWAY SAVE
-- (Saves/Sandbox/ZeD-Shots-KcVan or ZeD-Shots-KcZed, copies of ZeD-QA with the mod added; killcount_side_run.ps1
-- makes and deletes them). Hermit, Dec 2: KillCount is the next mod to support.
-- Both sides get the same kills, put in through the mod's own KillCountWeaponType.addKill (category and weapon, as a
-- real kill adds them) and its fire and explosion counters (md.AKCModData), plus ZeD's own record of the same kills
-- (md.ZeD_Kills) and the game's count, so both pictures show one life:
--   Axe 46 (Axe 30, Hand Axe 12, Wood Axe 4), Blunt 38 (Baseball Bat 25, Crowbar 9, Shovel 4), Long Blade 21
--   (Machete), Short Blade 14 (Hunting Knife 9, Kitchen Knife 5), Short Blunt 9 (Hammer), Spear 11 (Crafted Spear),
--   Firearm 52 (Pistol 30, Shotgun 22), Unarmed 6, Vehicles 6 (two car models), fire 4, explosion 2.
-- The mod alone: the game's character window on the mod's Kills tab, folded, then every category open; the same tab
-- with two made-up players in the mod's shared table (its multiplayer picker and "Include dead characters" box, which
-- solo never shows); the Info tab (the mod's "(wpn) + fire = total" line).
-- With ZeD: the Character window on the Journal tab, Kills folded open (ZeD's own rows; the mod's tab has no place).
-- Pictures kcs<v|z>_NN_<what>.png in Zomboid/Screenshots. grep "ZEDQA kcs".
local TAG = "kcs"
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
    local name = string.format("kcs%s_%02d_%s", SIDE, S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local p = getPlayer()
local pn = p and p:getPlayerNum() or 0
local md = p and p:getModData()

-- the one life both sides show
local KILLS = {
    { cat = "Axe",        w = { Axe = 30, HandAxe = 12, WoodAxe = 4 } },
    { cat = "Blunt",      w = { BaseballBat = 25, Crowbar = 9, Shovel = 4 } },
    { cat = "LongBlade",  w = { Machete = 21 } },
    { cat = "SmallBlade", w = { HuntingKnife = 9, KitchenKnife = 5 } },
    { cat = "SmallBlunt", w = { Hammer = 9 } },
    { cat = "Spear",      w = { SpearCrafted = 11 } },
    { cat = "Firearm",    w = { Pistol = 30, Shotgun = 22 } },
    { cat = "Unarmed",    w = { BareHands = 6 } },
    { cat = "Vehicles",   w = { CarNormal = 4, PickUpTruck = 2 } },
}
local FIRE, EXPLOSION = 4, 2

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
        getGameTime():setTimeOfDay(10.0)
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

local function seed()
    -- the mod's tree, through its own call (one call per kill, as the game's events make them)
    local weaponSum, vehicleSum, n = 0, 0, 0
    for _, c in ipairs(KILLS) do
        for wt, k in pairs(c.w) do
            for _ = 1, k do KillCountWeaponType.addKill(p, c.cat, wt) end
            n = n + k
            if c.cat == "Vehicles" then vehicleSum = vehicleSum + k else weaponSum = weaponSum + k end
        end
    end
    md.AKCModData = md.AKCModData or {}
    md.AKCModData.fk = FIRE
    md.AKCModData.ek = EXPLOSION
    -- ZeD's own record of the same life (read only when ZeD is on), and the game's count (weapon, vehicle and
    -- explosion kills; never fire)
    local zw = {}
    for _, c in ipairs(KILLS) do
        if c.cat ~= "Vehicles" then
            local s = 0
            for _, k in pairs(c.w) do s = s + k end
            zw[c.cat] = s
        end
    end
    md.ZeD_Kills = { weapon = zw, fire = FIRE, vehicle = vehicleSum, explosion = EXPLOSION, v = 2 }
    p:setZombieKills(weaponSum + vehicleSum + EXPLOSION)
    say(string.format("seeded: %d kills through the mod (%d weapon, %d vehicle), fire %d, explosion %d; game count %d",
        n, weaponSum, vehicleSum, FIRE, EXPLOSION, p:getZombieKills()))
    -- which weapon names the game knows (the mod shows a name it doesn't know as the bare type)
    local unknown = {}
    for _, c in ipairs(KILLS) do
        if c.cat ~= "Vehicles" and c.cat ~= "Unarmed" then
            for wt in pairs(c.w) do
                local it = nil
                pcall(function() it = ScriptManager.instance:getItem(wt) end)
                if not it then unknown[#unknown + 1] = wt end
            end
        end
    end
    say("weapon types the game doesn't know: " .. (#unknown == 0 and "none" or table.concat(unknown, " ")))
end

-- ===================================================================== start
step(30, function()
    local w = nil
    pcall(function() w = getWorld():getWorld() end)
    S.ok = (w == "ZeD-Shots-KcVan" or w == "ZeD-Shots-KcZed")
    check(S.ok, "the game is a throwaway copy with the mod", tostring(w) .. ", ZeD " .. tostring(Z))
    check(KillCountWeaponType ~= nil and KCShared ~= nil and ISCharacterKills ~= nil, "KillCount is loaded")
    if not (S.ok and KillCountWeaponType and KCShared and ISCharacterKills) then S.ok = false; return end
    -- the mod's sandbox options at their defaults (a save the mod was added to may not carry them)
    SandboxVars.KillCount = SandboxVars.KillCount or {}
    local sv = SandboxVars.KillCount
    if sv.shareOnServer == nil then sv.shareOnServer = true end
    if sv.keepTrackOfDead == nil then sv.keepTrackOfDead = true end
    if sv.includePostDeathUI == nil then sv.includePostDeathUI = true end
    if sv.MaxUpdateDelay == nil then sv.MaxUpdateDelay = 500 end
    if sv.doExport == nil then sv.doExport = false end
    pcall(function() p:setGodMod(true) end)
    if getGameSpeed() <= 0 then setGameSpeed(1) end
    cleanLook()
    seed()
end)

if not Z then
    -- ================================================================= the mod alone: the game's character window
    local function info() return getPlayerInfoPanel(pn) end
    local function kills() return ISCharacterKills.instances and ISCharacterKills.instances[pn] end
    step(20, function()
        if not S.ok then return end
        local w = info()
        if not w then check(false, "the game's character window is there"); return end
        w:setVisible(true); w:bringToTop()
        local ok = false
        pcall(function() ok = w.panel:activateView(getText("UI_Kills")) end)
        check(ok and w.panel:getActiveView() == kills(), "the mod's Kills tab opens", getText("UI_Kills"))
        local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
        w:setX(math.floor(sw / 2 - w:getWidth() / 2)); w:setY(math.floor(sh / 6))
    end)
    step(90, function() if S.ok then shot("kills_tab_folded") end end)
    step(10, function()
        local k = kills()
        if not k then return end
        k:getCategoryButton(#KILLS)
        for i = 1, #k.categoryButtons do k.categoryButtons[i].displayWeapons = true end
        say("every category open (" .. #k.categoryButtons .. " buttons)")
    end)
    step(90, function()
        if not S.ok then return end
        local w = info()
        say(string.format("window %dx%d at %d,%d", w:getWidth(), w:getHeight(), w:getX(), w:getY()))
        shot("kills_tab_open")
    end)
    -- the multiplayer picker: two made-up players in the mod's shared table (one living, one dead: the mod marks a
    -- dead character's row with a dot in its name), a solo game never fills it
    step(10, function()
        local k = kills()
        if not k then return end
        local ok, err = pcall(function()
            local gmd = ModData.getOrCreate(KCShared.Key)
            gmd["Kate"] = { WeaponCategory = {
                Axe = { count = 112, WeaponType = { Axe = 80, WoodAxe = 32 } },
                Firearm = { count = 64, WeaponType = { HuntingRifle = 64 } } } }
            gmd["Bob.1"] = { WeaponCategory = {
                Blunt = { count = 23, WeaponType = { BaseballBat = 23 } } } }
            gmd[p:getUsername()] = KCShared.getLocalKills(p)
            for i = 1, #k.categoryButtons do k.categoryButtons[i].displayWeapons = false end
            k:onPlayersKillsUpdate()
        end)
        check(ok and k.comboButton ~= nil, "the mod's player picker is built from its shared table", tostring(err or ""))
    end)
    step(90, function() if S.ok then shot("kills_tab_players") end end)
    step(10, function()
        local k = kills()
        if not k or not k.showDeadTickBox then return end
        pcall(function() k.showDeadTickBox:setSelected(1, true) end)
        k.showDead = true
        -- as picking the row does (onComboSelect: the selection, then the old rows' buttons hidden)
        pcall(function() k.comboButton.selected = 3; k:onComboSelect() end)
        say("dead characters shown, picker on " .. tostring(k.playerArray and k.playerArray[3]))
    end)
    step(90, function() if S.ok then shot("kills_tab_dead_player") end end)
    -- the Info tab: the mod's "(wpn) + N(fire) = total" next to the game's Zombies Killed
    step(10, function()
        if not S.ok then return end
        local w = info()
        local name = nil
        for _, v in ipairs(w.panel.viewList) do if v.view == w.charScreen then name = v.name end end
        local ok = false
        pcall(function() ok = w.panel:activateView(name) end)
        check(ok and w.panel:getActiveView() == w.charScreen, "the Info tab opens", tostring(name))
    end)
    step(90, function() if S.ok then shot("info_tab") end end)
    step(10, function() pcall(function() info():setVisible(false) end) end)
else
    -- ================================================================= with ZeD: the Character window's Journal
    local CWm = ZeD_CharacterWindow
    local function CW() return CWm.getWindow() end
    local function goTab(win, strip, tab)
        for _, z in ipairs(strip and strip._hitZones or {}) do
            if z.id == "tab:" .. tab then
                if win._activeTab ~= tab then strip:onMouseDown(z.x + 2, z.y + 2) end
                return true
            end
        end
        return false
    end
    step(10, function()
        if not S.ok then return end
        if not CWm.isOpen() then CWm.toggle(pn) end
        pcall(function() if ZeD_WorldWindow.isOpen() then ZeD_WorldWindow.close() end end)
        -- the game's character window (where the mod's tab lives) is not shown under ZeD
        local vis = false
        pcall(function() local w = getPlayerInfoPanel(pn); vis = w ~= nil and w:isVisible() end)
        say("the game's character window shown: " .. tostring(vis))
    end)
    step(30, function()
        local w = CW()
        if not w then check(false, "ZeD's Character window opens"); return end
        check(goTab(w, w._tabStripPanel, "journal"), "the Journal tab is in the strip")
    end)
    step(2, function()
        local w = CW()
        if not w then return end
        local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
        local nh = math.min(math.floor(w:getHeight() * 1.5), sh - 200)
        w:setHeight(nh)
        w:setX(math.floor((sw - w:getWidth()) / 2))
        w:setY(math.floor((sh - nh) / 3))
        w._anchorRightEdge = w:getX() + w:getWidth()
    end)
    step(20, function()
        local w = CW()
        if not w then return end
        w._journalSubTab = 1
        w._killsExpanded = true
        w._journalCache = nil
        pcall(function() w._journalScroll:setScrollPos(0) end)
        check(w._activeTab == "journal", "the Journal tab shows, Kills open", tostring(w._activeTab))
        say("ZeD total " .. tostring(ZeD.KillTracker.total(p)))
    end)
    step(90, function() if S.ok then shot("journal_kills") end end)
    -- ================================================================= ZeD's KillCount support (Build, acce0bb6a)
    -- the fold's rows against the seeded life: each group's count, its weapons as a set (Build sorts them most
    -- kills first, the mod's own order is pairs order), Vehicle's car models, Fire and Explosion ZeD's own, the
    -- total, no "Not counted" row while the rows add up
    local KC = ZeD.KillCount
    local function rowsOf(kc)
        local by, dots, lines, sum = {}, {}, {}, 0
        for _, r in ipairs(kc and kc.rows or {}) do
            sum = sum + (r.count or 0)
            if r.kind == "group" then by[r.key] = r
            elseif r.kind == "dot" then dots[#dots + 1] = r
            else lines[#lines + 1] = r end
        end
        return by, dots, lines, sum
    end
    step(10, function()
        local w = CW()
        if not (S.ok and w) then return end
        check(KC ~= nil and KC.on(), "ZeD's KillCount support is on")
        if not (KC and KC.on()) then return end
        local data = ZeD.JournalTab.gatherData(p, w)
        local kc = data.kc
        check(kc ~= nil, "the Journal's data carries the mod's tree (data.kc)")
        if not kc then return end
        local by, dots, lines, sum = rowsOf(kc)
        check(kc.total == ZeD.KillTracker.total(p) and kc.total == 209, "the head total stays ZeD's", tostring(kc.total))
        check(sum == kc.total and #lines == 0, "the rows add up to the total with no Not counted row", sum .. " in rows, " .. #lines .. " extra")
        check(#dots == 2 and dots[1].count == FIRE and dots[2].count == EXPLOSION, "Fire and Explosion are ZeD's own (4 and 2)",
            (dots[1] and dots[1].label .. " " .. dots[1].count or "?") .. ", " .. (dots[2] and dots[2].label .. " " .. dots[2].count or "?"))
        for _, c in ipairs(KILLS) do
            local r = by[c.cat]
            local want, n = 0, 0
            for _ in pairs(c.w) do n = n + 1 end
            for _, k in pairs(c.w) do want = want + k end
            local bad = {}
            if r then
                for wt, k in pairs(c.w) do
                    local name = KillCountWeaponType.getWpnTypeDisplayName(wt, c.cat)
                    local hit = false
                    for _, it in ipairs(r.items) do if it.label == name and it.count == k then hit = true end end
                    if not hit then bad[#bad + 1] = name .. " " .. k end
                end
            end
            local shown = {}
            for _, it in ipairs(r and r.items or {}) do shown[#shown + 1] = it.label .. " " .. it.count end
            check(r ~= nil and r.count == want and #r.items == n and #bad == 0,
                "the " .. c.cat .. " row: " .. want .. " with its weapons",
                (r and (r.label .. " " .. r.count .. ": " .. table.concat(shown, ", ")) or "no row") .. (#bad > 0 and (" | missing " .. table.concat(bad, ", ")) or ""))
        end
        local other = by["Other"]
        check(other ~= nil and other.count == 0 and #other.items == 0, "the Other row is there at 0 with nothing to open")
        -- the controller's stops: a group with weapons is one, Other (none) is not
        local ids = {}
        for _, f in ipairs(KC.focusables(w)) do ids[f.id] = true end
        check(ids["journal:__kgrp:Axe"] and ids["journal:__kgrp:Vehicles"] and not ids["journal:__kgrp:Other"],
            "the pad stops on the groups with weapons and skips Other")
    end)
    -- a click on the Axe row opens it (its zone from the last drawing)
    step(10, function()
        local w = CW()
        if not (S.ok and w and KC and KC.on()) then return end
        w._kcOpen = {}
        local z = nil
        for _, zz in ipairs(w._kcZones or {}) do if zz.key == "Axe" then z = zz end end
        local took = z and KC.onClick(w, z.x + 2, z.y + 2)
        check(took and w._kcOpen.Axe == true, "a click on the Axe row opens it", tostring(z and (z.x .. "," .. z.y)))
    end)
    step(60, function() if S.ok then shot("journal_kills_axe_open") end end)
    -- every group open, at the top and scrolled to the foot
    step(10, function()
        local w = CW()
        if not (S.ok and w and KC and KC.on()) then return end
        for _, c in ipairs(KILLS) do w._kcOpen[c.cat] = true end
        w._journalCache = nil
    end)
    step(60, function() if S.ok then shot("journal_kills_all_open") end end)
    step(10, function()
        local w = CW()
        local sc = w and w._journalScroll
        if sc and sc.visible then sc:setScrollPos(0.55); say("scrolled") else say("the page does not scroll") end
    end)
    step(60, function()
        if not S.ok then return end
        shot("journal_kills_all_open_lower")
        -- (Build 9a12e6a5e: the write box past the log's top or foot stays hidden; a child panel can't be cut)
        local w = CW()
        local b = w and w._journalInput
        local vis = b and b:isVisible() or false
        check(not (vis and w._journalInputOut), "the write box is not drawn while it runs past the log",
            "out " .. tostring(w and w._journalInputOut) .. ", shown " .. tostring(vis))
    end)
    -- the mod added partway through a life: ten more kills in the game's count than in the mod's tree
    step(10, function()
        local w = CW()
        if not (S.ok and w and KC and KC.on()) then return end
        pcall(function() w._journalScroll:setScrollPos(0) end)
        w._kcOpen = {}
        p:setZombieKills(p:getZombieKills() + 10)
        w._journalCache = nil
        local kc = ZeD.JournalTab.gatherData(p, w).kc
        local _, _, lines, sum = rowsOf(kc)
        check(kc and kc.total == 219 and #lines == 1 and lines[1].count == 10 and sum == 219,
            "ten kills the mod never saw: a Not counted by KillCount row of 10, the total 219",
            tostring(kc and kc.total) .. ", " .. (lines[1] and (lines[1].label .. " " .. lines[1].count) or "no row"))
    end)
    step(60, function() if S.ok then shot("journal_kills_not_counted") end end)
    step(10, function() p:setZombieKills(p:getZombieKills() - 10); local w = CW(); if w then w._journalCache = nil end end)
    -- the multiplayer picker's data: solo never shows it (the support asks isClient()), so isClient answers yes
    -- for this one call alone, with two made-up players in the mod's shared table
    step(10, function()
        local w = CW()
        if not (S.ok and w and KC and KC.on()) then return end
        local me = p:getUsername()
        pcall(function()
            local gmd = ModData.getOrCreate(KCShared.Key)
            gmd["Kate"] = { WeaponCategory = { Axe = { count = 112, WeaponType = { Axe = 80, WoodAxe = 32 } },
                                               Firearm = { count = 64, WeaponType = { HuntingRifle = 64 } } } }
            gmd["Bob.1"] = { WeaponCategory = { Blunt = { count = 23, WeaponType = { BaseballBat = 23 } } } }
        end)
        local order = { { key = "Axe", tr = "IGUI_perks_Axe" } }
        local realIsClient = isClient
        local function view()
            isClient = function() return true end
            local ok, v = pcall(KC.view, p, w, ZeD.KillTracker.data(p), ZeD.KillTracker.total(p), order)
            isClient = realIsClient
            return ok and v or nil, ok and "" or tostring(v)
        end
        w._kcDead = false
        local a, ea = view()
        w._kcDead = true
        local b, eb = view()
        w._kcPick = "Kate"
        local c, ec = view()
        isClient = realIsClient
        w._kcDead, w._kcPick, w._kcPicker = nil, nil, nil
        w._journalCache = nil
        local na = a and a.picker and table.concat(a.picker.names, ",") or "none"
        local nb = b and b.picker and table.concat(b.picker.names, ",") or "none"
        check(na == me .. ",Kate", "the Player list: own name first, the dead left out", na .. " " .. ea)
        check(nb == me .. ",Bob.1,Kate", "Include dead characters adds Bob.1", nb .. " " .. eb)
        local server = p:getZombieKills() + 112 + 64 + 23
        check(a and a.picker and a.picker.server == server, "the Server line is the mod's sum over everyone", tostring(a and a.picker and a.picker.server) .. " (want " .. server .. ")")
        local cb = c and rowsOf(c) or {}
        check(c and c.total == 176 and cb.Axe and cb.Axe.count == 112 and #cb.Axe.items == 2,
            "Kate picked: her rows, her total 176", tostring(c and c.total) .. " " .. ec)
        check(isClient() == false, "isClient is the game's own again")
    end)
    -- step aside: KillCount's tab must not hand the character info window back to the game
    step(10, function()
        if not S.ok then return end
        local SA = ZeD.StepAside
        if not (SA and SA.detect) then say("no step aside to ask"); return end
        local found = {}
        pcall(function() found = SA.detect() end)
        local parts = {}
        for sc, m in pairs(found or {}) do parts[#parts + 1] = sc .. " -> " .. tostring(m.id) end
        local ci = found and found.charinfo
        check(not (ci and ci.id == "KillCount"), "step aside hands nothing back for KillCount",
            #parts > 0 and table.concat(parts, "; ") or "nothing handed back")
    end)
end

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
        frames = 0
        S.i = S.i + 1
        local ok, err = pcall(st.fn)
        if not ok then check(false, "step " .. (S.i - 1) .. " ran without an error", err) end
    end
end
Events.OnRenderTick.Add(tick)
