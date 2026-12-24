-- ZeDQA_ManyOptions.lua  (Dec 23 2026, QA; dev only): 48 sets of mod options, as a long list of mods makes them, and the check
-- of the Options window's pages against them. fm_queue.lua asks it at the main menu, fm_queue_pause.lua in play.
-- Each set has two titles and nine settings, one of each kind the game knows, in an order of its own (the first setting of
-- one set is the second of the next), so a page that shows another set's order, or the order of an unsorted list, is caught.
if not (PZAPI and PZAPI.ModOptions and PZAPI.ModOptions.create) then return end
ZEDQA_MANY = { SETS = 48, ids = {} }
local ADD = {
    function(o, n) o:addTickBox("tick", "Switch " .. n, true, "A switch of set " .. n) end,
    function(o, n) local c = o:addComboBox("three", "Choice of three " .. n); for i = 1, 3 do c:addItem("Choice " .. i, i == 2) end end,
    function(o, n) local c = o:addComboBox("six", "Choice of six " .. n); for i = 1, 6 do c:addItem("Pick " .. i, i == 1) end end,
    function(o, n) o:addTextEntry("words", "Words " .. n, "set " .. n) end,
    function(o, n) o:addKeyBind("key", "Key " .. n, 0) end,
    function(o, n) o:addSlider("amount", "Amount " .. n, 0, 10, 1, 5) end,
    function(o, n) local t = o:addMultipleTickBox("many", "Switches " .. n); t:addTickBox("One", true); t:addTickBox("Two", false); t:addTickBox("Three", true) end,
    function(o, n) o:addColorPicker("color", "Color " .. n, 0.2, 0.5, 0.8, 1) end,
    function(o, n) o:addButton("button", "Button " .. n, nil, function() end) end,
}
for i = 1, ZEDQA_MANY.SETS do
    local n = (i < 10 and "0" or "") .. i
    local id = "ZeDQA_Many" .. n
    local o = PZAPI.ModOptions:create(id, "QA set " .. n)
    ZEDQA_MANY.ids[i] = id
    o:addTitle("First part " .. n)
    for k = 1, #ADD do
        if k == 5 then o:addTitle("Second part " .. n) end
        ADD[(i + k - 2) % #ADD + 1](o, n)
    end
end

--- What the window's pages say of the 48 sets: r.pages found, r.inOrder (the pages stand in the order of the mods), r.rows
--- titles and settings compared, r.wrong of them out of their place, r.counts pages whose count is not nine, r.first in words.
function ZEDQA_MANY.check(win)
    local r = { pages = 0, inOrder = true, rows = 0, wrong = 0, counts = 0, first = "" }
    local byId, last = {}, 0
    for at, p in ipairs(win:pages()) do
        if p.sub and p.mod and p.mod.id then byId[p.mod.id] = { p = p, at = at } end
    end
    for _, id in ipairs(ZEDQA_MANY.ids) do
        local f = byId[id]
        if not f then
            if r.first == "" then r.first = "no page for " .. id end
        else
            r.pages = r.pages + 1
            if f.at <= last then r.inOrder = false end
            last = f.at
            if f.p.count ~= #ADD then r.counts = r.counts + 1 end
            local want, got = {}, {}
            for _, opt in ipairs(PZAPI.ModOptions:getOptions(id).data) do
                local el = opt.element
                if opt.type == "keybind" and el then el = el.btn end
                want[#want + 1] = { name = opt.name, el = el }
            end
            for _, row in ipairs(win:rowsFor(f.p)) do
                if row.kind == "header" then got[#got + 1] = { name = row.text }
                elseif row.control or row.entry then got[#got + 1] = { name = row.label, el = row.control } end
            end
            for i = 1, math.max(#want, #got) do
                local a, b = want[i], got[i]
                r.rows = r.rows + 1
                local same
                if not (a and b) then same = false
                elseif a.el or b.el then same = a.el == b.el
                else same = a.name == b.name end
                if not same then
                    r.wrong = r.wrong + 1
                    if r.first == "" then r.first = id .. ", place " .. i .. ": " .. tostring(b and b.name) .. " and not " .. tostring(a and a.name) end
                end
            end
        end
    end
    return r
end
--- r in words, for a check's detail.
function ZEDQA_MANY.words(r)
    return r.pages .. " pages of " .. ZEDQA_MANY.SETS .. ", in the mods' order " .. tostring(r.inOrder) .. ", " .. r.rows .. " titles and settings compared, "
        .. r.wrong .. " out of place, " .. r.counts .. " pages with a wrong count" .. (r.first ~= "" and (", first: " .. r.first) or "")
end
function ZEDQA_MANY.good(r)
    return r.pages == ZEDQA_MANY.SETS and r.inOrder and r.wrong == 0 and r.counts == 0 and r.rows == ZEDQA_MANY.SETS * (#ADD + 2)
end
--- A key no setting of the game or a mod uses, for Nearby loot key.
function ZEDQA_MANY.freeKey()
    local taken = {}
    for _, e in ipairs(MainOptions.keyText or {}) do if e.keyCode then taken[e.keyCode] = true end end
    for _, k in ipairs({ "KEY_F15", "KEY_F14", "KEY_F13", "KEY_NUMPAD9", "KEY_NUMPAD7", "KEY_NUMPAD5", "KEY_APOSTROPHE" }) do
        local v = Keyboard[k]
        if v and not taken[v] then return v, k end
    end
    return nil
end
