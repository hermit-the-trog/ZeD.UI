-- ZeDUI/tools/qa/collections/look_answersmenu.lua  (Dec 23 2026, Build; tag lok): punch 352 at the main menu. An outfit and a
-- sandbox preset saved twice under one name: the second time the band asks, Cancel goes back to the name, Replace writes it.
-- Both are taken off again. Pictures look_answers_<size>_<looks|sandbox>.png.
--   py -3 whole_run.py 0 --look look_answersmenu --menu --wait 15 --gamecam [--mods <The Is Your Life's id>]
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local MM = ZeD.MainMenu
local steps, i, at, fails, X = {}, 1, getTimestampMs(), 0, {}
local size0 = ZeD.currentSize
local function step(ms, fn) steps[#steps + 1] = { ms, fn } end
local function check(ok, name, d) if not ok then fails = fails + 1 end; say((ok and "PASS " or "FAIL ") .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "")) end
local function vwin(view) for _, rv in ipairs(MM.views) do if rv.view == view then return MM.root[rv.field] end end end
local function shot(name) step(300, function() getCore():TakeFullScreenshot("look_answers_" .. name .. ".png") end); step(2500, function() end) end
-- a press on one of the band's answers, as the mouse makes it
local function press(w, id)
    for _, b in ipairs(w._specs or {}) do if b.id == id and b.fn then b.fn(); return true end end
    return false
end
local NAME = "Range day"
local function outfits() return CharacterCreationMain.readSavedOutfitFile() end
local function presets()
    local n, list = 0, getSandboxPresets()
    for k = 1, list:size() do if tostring(list:get(k - 1)) == NAME then n = n + 1 end end
    return n
end
local function twice(tag, w, save, kept, size)
    step(300, function() local v = w(); v:setConfirm("save"); v.field:setText(NAME); save(v) end)
    step(900, function() X.first = kept(); check(X.first and w().confirm == false, tag .. ": a new name is saved with no question", tostring(w().confirm)) end)
    step(300, function() local v = w(); v:setConfirm("save"); v.field:setText(NAME); save(v) end)
    step(900, function() local v = w(); check(v.confirm == "replace" and v.focusId == "confirm:no", tag .. ": the same name asks, on Cancel", tostring(v.confirm) .. " " .. tostring(v.focusId)) end)
    shot(size .. "_" .. tag)
    step(300, function()       -- (Cancel in the small size, a controller's B in the large)
        if size == "small" then check(press(w(), "confirm:no"), tag .. ": Cancel pressed") else w():joyB(); say(tag .. ": B pressed") end
    end)
    step(600, function() local v = w(); check(v.confirm == "save" and v.field:getText() == NAME, tag .. ": back at the name", tostring(v.confirm) .. " " .. tostring(v.field:getText())) end)
    step(300, function()
        local at = nil
        for _, b in ipairs(w()._specs or {}) do if b.id == "field:band" then at = b end end
        check(at ~= nil, tag .. ": a controller reaches the name")
        save(w())
    end)
    step(600, function() check(press(w(), "confirm:yes"), tag .. ": Replace pressed") end)
    step(900, function() local v = w(); check(v.confirm == false and kept(), tag .. ": written, the band shut", tostring(v.confirm)) end)
end
for _, size in ipairs({ "small", "large" }) do
    step(300, function() MM.showView("main"); ZeD.applyTheme(ZeD.currentBase, ZeD.currentAccent, size) end)
    step(900, function() MM.showView("newgame") end)
    step(900, function()
        local nw = MM.root.newWin
        for k, d in ipairs(nw:items()) do if d.mode == "Sandbox" then nw.sel = k end end
        nw:next()
    end)
    step(1500, function() vwin("spawn"):next() end)
    step(1500, function() end)
    twice("sandbox", function() return vwin("sandbox") end, function(v) v:savePreset() end, function() return presets() == 1 end, size)
    step(300, function() pcall(deleteSandboxPreset, NAME); local s = SandboxOptionsScreen.instance; if s then s:loadPresets() end; vwin("sandbox"):next() end)
    step(1500, function() vwin("traits"):next() end)
    step(2500, function() end)
    twice("looks", function() return vwin("looks") end, function(v) v:saveOutfit() end, function() return outfits()[NAME] ~= nil end, size)
    step(300, function() local b = outfits(); b[NAME] = nil; CharacterCreationMain.writeSaveFile(b); vwin("looks"):back() end)
    for _, v in ipairs({ "traits", "sandbox", "spawn" }) do step(900, function() vwin(v):back() end) end
    step(900, function() MM.root.newWin:back(); MM.showView("main") end)
end
step(500, function()
    ZeD.applyTheme(ZeD.currentBase, ZeD.currentAccent, size0)
    check(outfits()[NAME] == nil and presets() == 0, "nothing left behind", presets())
    say("VERDICT " .. (fails == 0 and "PASS" or "FAIL"))
end)
local tick
tick = function()
    local s = steps[i]
    if not s then Events.OnFETick.Remove(tick); say("DONE"); return end
    if getTimestampMs() - at < s[1] then return end
    i = i + 1; at = getTimestampMs()
    local ok, e = pcall(s[2])
    if not ok then fails = fails + 1; say("FAIL step " .. (i - 1) .. ": " .. tostring(e)) end
end
Events.OnFETick.Add(tick)
say("start, scale " .. ZeD.T.scale .. ", " .. #steps .. " steps")
