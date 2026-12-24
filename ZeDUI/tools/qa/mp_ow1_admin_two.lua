-- ZeDUI/tools/qa/mp_ow1_admin_two.lua  (Dec 23 2026, QA; tag mp_o1tw): on the admin's game with bob there too. After rt_kit.lua,
-- fx_pad.lua and mp_ow1_kit.lua.
--   136   the Lua console's Commands page on a server: /players is answered; /removezombies asks before it goes (Cancel sends nothing,
--         Send sends it once); /say goes out as chat; a plain player sees only what his role allows. The page needs the game's debug
--         mode, which only the admin's game has, so the plain player is this client with the server's "user" role on its own
--         character for a few seconds (the server is not told; mp_nonadmin.lua does the same), put back at the end.
--         Pictures: zqa_ow1_commands_ask, zqa_ow1_commands_plain
--   130   bob is online and his role goes from user to moderator and back through his Player card: the badge, the Role box and
--         the Ban button follow at once and stay. Pictures: zqa_ow1_role_moderator, zqa_ow1_role_user
--   258   with the stand-in controller: the Server tab in a short window, Down to the last name of its Players list and back up.
--         Picture: zqa_ow1_players_end
if not (RT and OW1) then error("mp_ow1_admin_two: rt_kit.lua, fx_pad.lua and mp_ow1_kit.lua first") end
local K = OW1
local H = K.make("mp_o1tw", 360000, true)
local Q = H.Q
local TC, C, CC, DC, A = ZeD.TicketCards, ZeD.Chat, ZeD.ConsoleCommands, ZeD.DebugConsole, ZeD.Admin
local P = { sent = {} }
local function tr(k, ...) return ZeD.tr(k, ...) end
local function begins(s, w) return string.sub(tostring(s), 1, #w) == w end

-- ===================================================================== 136: the Commands page
-- every line this game sends to the server's command line, counted at the game's own call
function P.count()
    if P.realSend then return end
    P.realSend = _G.SendCommandToServer
    _G.SendCommandToServer = function(text)
        P.sent[#P.sent + 1] = tostring(text)
        return P.realSend(text)
    end
end
function P.said(words)
    local n = 0
    for _, ln in ipairs(C.lines) do if string.find(string.lower(tostring(ln.text)), string.lower(words), 1, true) then n = n + 1 end end
    return n
end
function P.press(w, r) local x, y = r.x + r.w / 2, r.y + r.h / 2; w:onMouseDown(x, y); w:onMouseUp(x, y) end
function P.band(id) for _, r in ipairs(DC.win and DC.win._bandRects or {}) do if r.id == id then return r end end; return nil end
function P.words() local w = DC.win; return "the line '" .. tostring(w.chat:getText()) .. "', asks " .. tostring(w.cConfirm) .. ", says '" .. tostring(w._cStatus and w._cStatus.text) .. "', sent " .. #P.sent end
function P.names()
    local out, has = {}, {}
    for _, it in ipairs(DC.win._cItems or {}) do if it.t == "cmd" then out[#out + 1] = it.c.name; has[it.c.name] = true end end
    return out, has
end
-- the command found by its name in the search field, then its row clicked
function P.pick(name)
    H.step(4, function() DC.win.cq:setText(name) end)
    H.waitFor(6, 300, function()
        local w = DC.win
        for _, hit in ipairs(w._cHits or {}) do
            local it = w._cItems and w._cItems[hit.i]
            if it and it.t == "cmd" and it.c.name == name then P.hit = hit; return true end
        end
        return false
    end, function(ok)
        if not H.need(ok, "/" .. name .. " is found on the page", table.concat((P.names()), ", ")) then return end
        local r = DC.win._cListRect
        P.press(DC.win, { x = r.x, w = r.w, y = P.hit.y, h = P.hit.h })
    end)
    H.waitFor(4, 100, function() return begins(DC.win.chat:getText(), "/" .. name) end, function(ok)
        H.need(ok, "a click on the row puts /" .. name .. " in the line", P.words())
    end)
end
function P.send(id)
    H.step(6, function()
        local r = P.band(id)
        if H.need(r ~= nil and not r.disabled, "the button " .. id .. " is there", P.words()) then P.press(DC.win, r) end
    end)
end
function P.consoleShut()
    if P.role then getPlayer():setRole(P.role); P.role = nil end
    if P.realSend then _G.SendCommandToServer = P.realSend; P.realSend = nil end
    if DC.win and DC.win.chat then
        DC.win.chat:setText("")
        DC.win.cq:setText("")
        DC.win.cConfirm = nil
        DC.win:setPage("log")
    end
    if DC.isOpen() then DC.close() end
end
H.part("Commands page")
H.step(5, function()
    if not H.need(DC.exists() == true, "ZeD's Lua console is here (the admin's game runs in debug mode)") then return end
    P.count()
    DC.open()
end)
H.step(30, function()
    for _, r in ipairs(DC.win._stripHits or {}) do if r.page == "cmds" then P.press(DC.win, r); break end end
end)
H.waitFor(20, 200, function() return DC.win.page == "cmds" and DC.win._cRole ~= nil and (DC.win._cTotal or 0) > 0 end, function(ok)
    H.need(ok, "a click on Commands opens the page", "page " .. tostring(DC.win.page))
end)
H.step(5, function()
    P.adminN, P.adminRole = DC.win._cTotal, DC.win._cRole
    local _, has = P.names()
    Q.check(P.adminN > 60 and has.kickuser and has.removezombies, "an admin's page holds the staff's commands", P.adminN .. " commands, role " .. tostring(P.adminRole))
    P.n1, P.n2 = P.said("Players connected"), P.said("Unknown command")
end)
P.pick("players")
P.send("csend")
H.waitFor(10, 700, function() return P.said("Players connected") > P.n1 end, function(ok)
    Q.check(ok and #P.sent == 1 and P.sent[1] == "/players", "/players, picked and sent, is answered by the server", table.concat(P.sent, ", ") .. "; " .. P.words())
end)
H.step(5, function() P.m = #P.sent end)
P.pick("removezombies")
P.send("csend")
H.step(10, function()
    Q.check(DC.win.cConfirm ~= nil and P.band("cno") ~= nil and P.band("cyes") ~= nil and P.band("csend") == nil and #P.sent == P.m, "/removezombies asks before it goes", P.words())
    K.pic("commands_ask")
end)
H.step(90, function() end)
P.send("cno")
H.step(10, function()
    Q.check(DC.win.cConfirm == nil and P.band("csend") ~= nil and #P.sent == P.m and begins(DC.win.chat:getText(), "/removezombies"), "Cancel sends nothing and keeps the line", P.words())
end)
P.send("csend")
P.send("cyes")
H.step(10, function()
    Q.check(#P.sent == P.m + 1 and begins(P.sent[#P.sent], "/removezombies") and DC.win.chat:getText() == "", "the question's own Send sends it, once", tostring(P.sent[#P.sent]) .. "; " .. P.words())
    P.m = #P.sent
end)
P.pick("say")
H.step(4, function()
    P.text = "qa ow1 over here " .. tostring(ZombRand(1000, 9999))
    P.chat0 = P.said(P.text)
    DC.win.chat:setText("/say " .. P.text)
end)
P.send("csend")
H.waitFor(10, 700, function() return P.said(P.text) > P.chat0 end, function()
    local ln = nil
    for _, l in ipairs(C.lines) do if string.find(tostring(l.text), P.text, 1, true) then ln = l end end
    Q.check(ln ~= nil and ln.author == K.me and ln.kind == "say" and ln.text == P.text and #P.sent == P.m and P.said("Unknown command") == P.n2,
        "/say goes out as chat, in his own name, and not as a server command", ln and (tostring(ln.author) .. ", " .. tostring(ln.kind) .. ": " .. tostring(ln.text)) or ("no line in the chat; " .. P.words()))
end)
-- the plain player
H.step(5, function()
    DC.win.cq:setText("")
    local roles, low = getRoles(), nil
    for i = 0, roles:size() - 1 do if roles:get(i):getName() == "user" then low = roles:get(i) end end
    if not H.need(low ~= nil, "the server has a role named user") then return end
    P.role = getPlayer():getRole()
    getPlayer():setRole(low)
end)
H.waitFor(20, 400, function() return DC.win._cRole == CC.roleWord("user") end, function(ok) H.need(ok, "the page sees the role", "role " .. tostring(DC.win._cRole)) end)
H.step(20, function()
    local names, has = P.names()
    local bad = {}
    for _, n in ipairs({ "kickuser", "banuser", "removezombies", "remove", "godmode", "invisible", "setaccesslevel", "additem", "quit", "save", "changeoption", "servermsg", "teleport" }) do
        if has[n] then bad[#bad + 1] = n end
    end
    Q.check(#bad == 0 and has.say and has.help and #names == DC.win._cTotal and #names < P.adminN, "a plain player's page holds what his role allows and nothing of the staff's",
        #names .. " of the admin's " .. P.adminN .. ": " .. table.concat(names, ", ") .. (#bad > 0 and ("; the staff's among them: " .. table.concat(bad, ", ")) or ""))
    K.pic("commands_plain")
end)
H.step(90, function() DC.win.cq:setText("kick") end)
H.step(15, function()
    local names = P.names()
    Q.check(#names == 0, "looking for kick finds him nothing", #names .. " found: " .. table.concat(names, ", "))
end)
H.part("Commands page shut", P.consoleShut)
H.waitFor(10, 300, function() return A.can("BanUnbanUser") == true end, function(ok) Q.check(ok, "put back: this player is the admin again") end)

-- ===================================================================== 130: an online player's role
-- the words of the small tags drawn on the card in the last moment (the badge is one), read at the one call that draws them
function P.tags()
    if P.realTag then return end
    P.realTag, P.tag = ZeD.Atoms.drawTag, {}
    ZeD.Atoms.drawTag = function(panel, x, y, text, ...)
        P.tag[tostring(text)] = getTimestampMs()
        return P.realTag(panel, x, y, text, ...)
    end
end
function P.tagsOff()
    if P.realTag then ZeD.Atoms.drawTag = P.realTag; P.realTag = nil end
end
function P.badge(name) local at = P.tag[name]; return at ~= nil and getTimestampMs() - at < 150 end
function P.control(id)
    for _, it in ipairs(K.tk("admin").items or {}) do
        if it.c and it.c.id == id then return it.c end
        for _, c in ipairs(it.ctls or {}) do if c.id == id then return c end end
    end
    return nil
end
function P.line(text) for _, it in ipairs(K.tk("admin").items or {}) do if it.k == "aline" and it.text == text then return true end end; return false end
-- on the server now, as the card reads it
function P.on()
    local v = A.cards[K.BOB]
    if v then return v.on == true end
    return (A.row(K.BOB) or {}).on == true
end
-- everything on the card that tells the role, in one word: is it this one?
function P.follows(name)
    local other = (name == "moderator") and "user" or "moderator"
    local role, ban = P.control("role"), P.control("ban")
    local why = tr("UI_ZeD_Adm_BanProtected", "moderator")
    P.now = "badge " .. (P.badge("moderator") and "moderator " or "") .. (P.badge("user") and "user " or "") .. ", Role box " .. tostring(role and role.text) .. ", Ban "
        .. (ban and (ban.disabled and "grayed" or "open") or "not there") .. ", the protected line " .. tostring(P.line(why)) .. ", online " .. tostring(P.on())
    -- (Dec 24 2026: when each part has the new role, for the words: they do not come together)
    local at, ms = P.at, P.t0 and (K.now() - P.t0)
    if at and ms then
        if not at.badge and P.badge(name) and not P.badge(other) then at.badge = ms end
        if not at.box and role and role.text == name then at.box = ms end
        if not at.ban and ban and (ban.disabled == true) == (name == "moderator") then at.ban = ms end
    end
    if not (P.badge(name) and not P.badge(other) and role and role.text == name and ban) then return false end
    if name == "moderator" then return ban.disabled == true and ban.why == why and P.line(why) end
    return not ban.disabled and not P.line(why)
end
function P.change(to)
    K.tap(H, "admin", "role", "the Role box")
    H.waitFor(4, 200, function() local t = K.tk("admin"); return t.popup ~= nil and #(t.popup.zones or {}) > 1 end, function(ok) H.need(ok, "a press on the Role box opens its list") end)
    K.tap(H, "admin", to, to .. " in the list")
    K.reach(H, "admin", "ryes", "Change role", function(w, st, z)
        P.t0, P.at = K.now(), {}
        K.press(w, z)
    end)
    H.waitFor(1, 900, function() return P.follows(to) end, function(ok)
        local ms = K.now() - P.t0
        Q.check(ok and ms < 3000, "bob, online, is made " .. to .. ": the badge, the Role box and the Ban button follow at once", ms .. " ms after the press: " .. tostring(P.now)
            .. "; the badge after " .. tostring(P.at.badge) .. ", the Role box after " .. tostring(P.at.box) .. ", the Ban button after " .. tostring(P.at.ban))
        P.at = nil
    end)
    -- (the server's rows, the game's own list and the card are each read again in the next seconds: none may bring the old role back)
    H.step(1, function() P.lost = nil end)
    do
        local s = {}
        H.waitFor(5, 6000, function()
            s.t = s.t or K.now()
            if not P.follows(to) then s.bad = (s.bad or 0) + 1; P.lost = P.lost or (tostring(K.now() - s.t) .. " ms later: " .. tostring(P.now)) end
            return K.now() - s.t > 9000
        end, function()
            Q.check(P.lost == nil, "and it stays " .. to .. " for the nine seconds after", P.lost or P.now)
            K.pic("role_" .. to)
        end)
    end
    H.step(90, function() end)
end
H.part("a role changed while he is online", P.consoleShut)
K.open(H, "admin")
K.tap(H, "admin", "p:" .. K.BOB, "bob's row on the Admin tab")
K.waitCard(H, "admin", "player", "bob's Player card")
H.step(5, P.tags)
H.waitFor(20, 900, function() return P.follows("user") and P.on() end, function(ok)
    H.need(ok, "bob is online with the role user", tostring(P.now))
end)
P.change("moderator")
K.open(H, "admin")
K.tap(H, "admin", "p:" .. K.BOB, "bob's row on the Admin tab")
K.waitCard(H, "admin", "player", "bob's Player card, opened again")
H.step(20, function() Q.check(P.follows("moderator"), "his card opened again still says moderator", tostring(P.now)) end)
P.change("user")
H.part("bob's role put back", P.tagsOff)
H.step(3, function()
    local row = A.row(K.BOB) or {}
    if row.role ~= nil and row.role ~= "user" then
        Q.say("NOTE bob's role is set to user by its own call, it was " .. tostring(row.role))
        A.setRole(K.BOB, "user", {})
    end
end)
H.waitFor(30, 600, function() return ((A.row(K.BOB) or {}).role or "user") == "user" end, function(ok) Q.check(ok, "put back: bob is a plain player", tostring((A.row(K.BOB) or {}).role)) end)

-- ===================================================================== 258: the Server tab's Players list
H.part("Players list by controller")
K.open(H, "server")
K.short(H, RT.cw, 0.5)
K.pad(H, RT.cw)
H.waitFor(5, 600, function()
    local n = 0
    for _, it in ipairs(RT.cw()._serverTab.items or {}) do if it.k == "player" then n = n + 1 end end
    P.players = n
    return n >= 2
end, function(ok) H.need(ok, "the Server tab lists both players", P.players .. " names") end)
K.stand(H, RT.cw, function(id) return begins(id, "srv:") end, "the tab's first stop")
H.step(5, function() RT.cw()._serverTab.scroll:setScrollPos(0) end)
do
    local function get() return RT.cw() end
    local function st() local _, s = K.side("server"); return s and not s.card and s or nil end
    H.step(10, function()
        local _, off, max, view = K.scroll(st())
        H.need(max > 60, "the list is longer than its view", "view " .. math.floor(view) .. ", " .. math.floor(max) .. " more below")
    end)
    local down = { get = get, st = st, dir = "down", max = 90, done = function(r) return not begins(r.id, "srv:") end }
    K.walk(H, down)
    H.step(20, function()
        local ok, words = K.covered(down)
        local s, last = st(), nil
        for _, one in ipairs(down.R) do if begins(one.id, "srv:") then P.lastStop = one.id end end
        for _, it in ipairs(s.items) do if it.k == "player" then last = it end end
        Q.check(ok and last ~= nil and last.y >= s.off and last.y + last.h <= s.off + s.sh + 1, "Down goes on past the last button to the last name of the Players list", words
            .. "; the last name is " .. tostring(last and last.text) .. " at " .. tostring(last and math.floor(last.y - s.off)))
        K.pic("players_end")
    end)
    H.step(90, function() end)
    local up = { get = get, st = st, dir = "up", max = 90, done = function(r) return not begins(r.id, "srv:") or r.off <= 1 end }
    K.stand(H, RT.cw, function(id) return begins(id, "srv:") and id == P.lastStop end, "the tab's last stop")
    K.walk(H, up)
    H.step(5, function()
        local ok, words = K.covered(up)
        Q.check(ok, "Up goes back to the tab's top", words)
    end)
end

H.finish(function() P.consoleShut(); P.tagsOff() end)
