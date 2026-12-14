-- ZeDUI/tools/qa/collections/look_health_skills.lua  (Dec 14 2026, Build; tag lok): M2 Flamethrower's lung irritation on the
-- Health tab's upper torso and Advanced Lumberjack's bonuses on its skills' cards, with no second Health or Skills tab.
--   py -3 whole_run.py 0 --mods AdvancedLumberjack,GSA_M2FlamethrowerNew --look look_health_skills --wait
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local fails = 0
local function check(ok, what, got) if not ok then fails = fails + 1 end say((ok and "PASS " or "FAIL ") .. what .. " | " .. tostring(got)) end
local p = getPlayer()
local function tabs() return table.concat(RT.tabs(RT.charStrip()), " ") end
local function texts(e, ...)
    local o = {}
    for _, l in ipairs(e(...) or {}) do o[#o + 1] = l.text end
    return table.concat(o, " / ")
end
local function extra(list, id) for _, e in ipairs(list) do if e.id == id then return e end end return {} end
local cough, sev, god
local steps = {
    { 500, function()
        local d = p:getModData()
        cough, sev, god = d.GSA_M2ChemicalCoughUntil, d.GSA_M2ChemicalSeverity, p:isGodMod()
        p:setGodMod(false)
        d.GSA_M2ChemicalCoughUntil = GSA_M2Chemistry.hours() + 2.1
        d.GSA_M2ChemicalSeverity = 2
        RT.pairOpen()
    end },
    { 2500, function()
        local t = tabs()
        check(not t:find("modpage", 1, true), "no second Health or Skills tab", t)
        check(RT.charTab("health"), "the Health tab opens", t)
        local e = extra(ZeD.HealthTab.extras, "GSA_M2FlamethrowerNew")
        check(e.partLines ~= nil and texts(e.partLines, p, p:getBodyDamage():getBodyPart(BodyPartType.Torso_Upper)):find("ung", 1, true) ~= nil, "the line", e.partLines and texts(e.partLines, p, p:getBodyDamage():getBodyPart(BodyPartType.Torso_Upper)))
    end },
    { 2500, function() getCore():TakeFullScreenshot("look_health.png") end },
    { 2500, function() RT.cw()._healthHoveredPart = "Torso_Upper" end },
    { 1500, function() getCore():TakeFullScreenshot("look_torso.png") end },
    { 2500, function()
        check(RT.charTab("skills"), "the Skills tab opens", tabs())
        local e = extra(ZeD.SkillsTab.extras, "AdvancedLumberjack")
        for _, k in ipairs({ "Lumberjack", "Chainsaw" }) do
            local perk = PerkFactory.getPerk(Perks[k])
            local s = e.cardLines and texts(e.cardLines, p, perk, { level = p:getPerkLevel(Perks[k]) }) or ""
            check(s ~= "" and not s:find("IGUI_", 1, true) and not s:find("<", 1, true), k .. "'s card", s)
        end
    end },
    { 2000, function()
        -- the list down to the row, then the pointer on it (the panel answers the spot; the real mouse stays)
        local w = RT.cw()
        local sc = w._skillsScroll
        local function zone() for _, z in ipairs(w._skillRowZones or {}) do if tostring(z.name) == PerkFactory.getPerk(Perks.Lumberjack):getName() then return z end end end
        local z = zone()
        check(z ~= nil, "Lumberjack's row", z and z.y)
        if z and sc then sc.offset = math.max(0, math.min((sc.contentH or 99999), (sc.offset or 0) + z.y - 200)) end
        local d = w._drawerPanel
        d.getMouseX = function() local q = zone(); return q and q.x + 20 or -1 end
        d.getMouseY = function() local q = zone(); return q and q.y + 5 or -1 end
        d.isMouseOver = function() return true end
    end },
    { 4000, function() getCore():TakeFullScreenshot("look_skills.png"); say("card " .. tostring(ZeD.SkillsTab._cardShown)) end },
    { 1500, function() local d = RT.cw()._drawerPanel; d.getMouseX, d.getMouseY, d.isMouseOver = nil, nil, nil end },
    { 2500, function()
        local d = p:getModData()
        d.GSA_M2ChemicalCoughUntil, d.GSA_M2ChemicalSeverity = cough, sev
        p:setGodMod(god)
        say("errors " .. tostring(getLuaDebuggerErrorCount()))
        say("VERDICT " .. (fails == 0 and "PASS" or "FAIL " .. fails))
    end },
}
local at, i, tick = getTimestampMs(), 1, nil
tick = function()
    local s = steps[i]
    if not s then Events.OnTick.Remove(tick); say("DONE"); return end
    if getTimestampMs() - at < s[1] then return end
    i = i + 1; at = getTimestampMs()
    local ok, e = pcall(s[2])
    if not ok then fails = fails + 1; say("FAIL step " .. (i - 1) .. ": " .. tostring(e)) end
end
pcall(function() if isGamePaused() then UIManager.getSpeedControls():SetCurrentGameSpeed(1) end end)
Events.OnTick.Add(tick)
