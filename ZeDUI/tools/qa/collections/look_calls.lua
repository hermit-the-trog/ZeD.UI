-- ZeDUI/tools/qa/collections/look_calls.lua  (Dec 22 2026, Build; tag lok): how many drawing calls each panel at rest
-- plays back (DrawTape.lua's DT.still and the lists' tapes), by kind, and what one redraw of the whole interface asks of
-- the game: every drawing call any of ZeD's panels makes in it, by panel. Scenes: the windows shut, both open.
--   py -3 whole_run.py 0 --look look_calls --nodebug --wait
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local KIND = { "rect", "text", "text zoomed", "aspect", "sub picture", "picture", "tex colored", "tex", "uniform", "text right", "text centered",
    "clip", "clip off", "claim", "claim placed", "a row", "a list" }
local seen = {}
local function rests()
    local all = {}
    local function look(q, path)
        if type(q) ~= "table" or seen[q] then return end
        seen[q] = true
        if q._stills then
            for id, r in pairs(q._stills) do
                local k = {}
                for i = 1, r.n do local o = r.ops[i]; k[o.k] = (k[o.k] or 0) + 1 end
                local s = ""
                for i = 1, #KIND do if k[i] then s = s .. ", " .. k[i] .. " " .. KIND[i] end end
                all[#all + 1] = path .. " '" .. tostring(id) .. "' " .. r.n .. " calls" .. s .. " | step " .. r.step .. " miss " .. r.miss
            end
        end
        for key, s in pairs(q._drawTapes and q._drawTapes.of or {}) do
            if getTimestampMs() - (s.was or 0) < 1000 then
                for id, tp in pairs(s.tapes) do all[#all + 1] = path .. " sheet " .. tostring(key):sub(1, 30) .. " '" .. tostring(id) .. "' " .. tostring(tp.n) .. " calls" end
                local n, c = 0, 0
                for _, tp in pairs(s.rows) do n = n + 1; c = c + tp.n end
                all[#all + 1] = path .. " rows kept " .. n .. ", " .. (n > 0 and string.format("%.1f", c / n) or "0") .. " calls each"
            end
        end
    end
    local function walk(q, path, depth)
        look(q, path)
        if depth > 4 then return end
        for _, c in pairs(q.children or {}) do walk(c, path .. "/" .. tostring(c._name or c.Type), depth + 1) end
    end
    seen = {}
    local cw, ww = RT.cw(), RT.ww()
    if cw then walk(cw, "char", 0) end
    if ww then walk(ww, "world", 0) end
    for _, w in ipairs({ { cw, "char" }, { ww, "world" } }) do
        if w[1] then for k, v in pairs(w[1]) do if type(v) == "table" and (v._stills or v._drawTapes) then look(v, w[2] .. "." .. tostring(k)) end end end
    end
    for k, v in pairs(ZeD.Belt or {}) do if type(v) == "table" and v._stills then look(v, "Belt." .. tostring(k)) end end
    local ui = UIManager.getUI()
    for i = 0, ui:size() - 1 do local t = ui:get(i):getTable(); if t then walk(t, tostring(t.Type or t._name), 0) end end
    table.sort(all)
    for _, s in ipairs(all) do say(s) end
end
-- one redraw's calls, panel by panel: every panel's Java object stood in for a moment
local steps = {
    { 2500, function() say("SHUT"); rests() end },
    { 500, function() RT.pairOpen() end },
    { 4000, function() say("OPEN"); rests() end },
    { 500, function() say("VERDICT PASS") end },
}
local since, i, tick = getTimestampMs(), 1, nil
tick = function()
    local s = steps[i]
    if not s then Events.OnTickEvenPaused.Remove(tick); say("DONE"); return end
    if getTimestampMs() - since < s[1] then return end
    i = i + 1; since = getTimestampMs()
    local ok, e = pcall(s[2])
    if not ok then say("FAIL step " .. (i - 1) .. ": " .. tostring(e)) end
end
Events.OnTickEvenPaused.Add(tick)
say("start")
