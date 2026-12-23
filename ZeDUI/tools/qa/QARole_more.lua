-- ZeDQAShim/42/media/lua/server/ZeDQAShim/QARole_more.lua   DEV ONLY, never stage, never upload.
-- ============================================================================
-- (Dec 22 2026, QA; for fx_mpa.lua and fx_mpb.lua) What the server itself has, for the checks of today's fixes that only
-- show on a server. The client asks with sendClientCommand(player, "ZeDQA", "<command>", {...}) and is answered with the
-- same command. It stands beside QARole.lua, in the shim on both sides, or the join is refused; every name here begins
-- with fx, and QARole.lua knows none of them. Nothing here is in ZeD: no player's server ever has this.
--   fxping              { ok, srv: ZeD's server part is here, pz: this server has a PZAPI table }
--   fxmap     {id}      the asker's map item sent back to him as the server has it (its marks with it)
--   fxnote    {id,page} { found, text }: a notebook's page
--   fxwatch   {id}      { found, set, h, m }: a watch's alarm
--   fxhair              { hair }: the asker's hair style
--   fxbait    {id}      the bait off the hook of the asker's rod, the way the game does it after a catch
--   fxkeep    {...}     each name = value kept in the world's own data, for fx_mpb;  fxkept: all of it back
--   fxring              the log ring's rule on a stand-in ring (the real log is put aside for that one moment)
--   fxbox               an away player "qabob" with a full mail box: one letter from "qacarol", 49 from the asker
--   fxboxread           { n, carol, mine }: what is in it now;  fxboxoff: "qabob" and his box gone again
-- ============================================================================
if not isServer() then return end

local DO = {}

-- an item the asker carries, by its number, in a bag or not
local function itemById(player, id)
    id = tonumber(id)
    if not id then return nil end
    return player:getInventory():getItemWithIDRecursiv(id)
end

function DO.fxping(player)
    return { ok = true, srv = ZeD ~= nil and ZeD.Srv ~= nil, pz = PZAPI ~= nil }
end

function DO.fxmap(player, a)
    local it = itemById(player, a.id)
    if not it then return { found = false } end
    it:syncItemFields()
    return { found = true }
end

function DO.fxnote(player, a)
    local it = itemById(player, a.id)
    if not (it and it.seePage) then return { found = false } end
    return { found = true, text = tostring(it:seePage(tonumber(a.page) or 1) or "") }
end

function DO.fxwatch(player, a)
    local it = itemById(player, a.id)
    if not (it and it.isAlarmSet) then return { found = false } end
    return { found = true, set = it:isAlarmSet(), h = it:getHour(), m = it:getMinute() }
end

function DO.fxhair(player)
    return { hair = tostring(player:getHumanVisual():getHairModel()) }
end

function DO.fxbait(player, a)
    local it = itemById(player, a.id)
    if not it then return { found = false } end
    -- (the game's own lines after a catch that used the bait: the hook is bare, and the player is told so)
    Fishing.FishingRod.removeLure({ player = player, rodItem = it })
    return { found = true, bare = it:getModData().fishing_Lure == nil }
end

function DO.fxkeep(player, a)
    local t = ModData.getOrCreate("ZeDQA_keep")
    for k, v in pairs(a) do t[k] = v end
    return { ok = true }
end

function DO.fxkept(player)
    local o = {}
    for k, v in pairs(ModData.getOrCreate("ZeDQA_keep")) do o[k] = v end
    return o
end

-- c51-B2: a full ring, one account at its share with the oldest lines, the pointer at the end. That account writes one more
-- line, then somebody else writes one. The first of the two must still be there.
function DO.fxring(player)
    local S = ZeD and ZeD.Srv
    if not (S and S.logTable and S.logFrozen and S.actionStore and ZeD.Adm and ZeD.Adm.L) then return { ok = false, why = "no admin log here" } end
    local md = S.logTable()
    if S.logFrozen() then return { ok = false, why = "the admin table is frozen" } end
    local max, share = ZeD.Adm.L.LOG_MAX, ZeD.Adm.L.LOG_ACTOR_MAX
    local ring = { n = max, at = max, s = max, w = max }
    for i = 1, max do
        local who = "qaA"
        if i > share then who = "qaO" .. tostring(1 + (i - share) % 20) end
        ring[i] = { s = i, w = i, t = 0, day = 0, kind = "admin", who = who, what = "t", text = "" }
    end
    local kept = md.log
    md.log = ring
    local ok, err = pcall(function()
        S.actionStore("admin", "qaA", "t", nil, "marker")
        S.actionStore("admin", "qaO1", "t", nil, "next")
    end)
    md.log = kept
    local out = { ok = ok, why = tostring(err), marker = 0, next = 0, n = ring.n }
    for i = 1, max do
        local l = ring[i]
        if l and l.text == "marker" then out.marker = i end
        if l and l.text == "next" then out.next = i end
    end
    return out
end

local BOB, CAROL = "qabob", "qacarol"

local function boxOff(md)
    local b = md.boxes[BOB]
    if b then
        for i = 1, b.n do md.chars = md.chars - #(b[i].text or "") - #(b[i].subj or "") end
        md.boxes[BOB] = nil
    end
    if md.known[BOB] then
        md.known[BOB] = nil
        md.knownN = md.knownN - 1
    end
end

function DO.fxbox(player)
    local S = ZeD and ZeD.Srv
    if not (S and S.openMail and S.Mail and ZeD.Ml and ZeD.Ml.L) then return { ok = false, why = "no mail part here" } end
    local md = S.openMail()
    if S.Mail.frozen then return { ok = false, why = "the mail table is frozen" } end
    boxOff(md)
    md.known[BOB] = { user = BOB, t = getTimestamp() }
    md.knownN = md.knownN + 1
    local b = { n = 0 }
    for i = 1, ZeD.Ml.L.INBOX_MAX do
        local m = { id = md.nextId, from = (i == 1) and CAROL or player:getUsername(), to = BOB, subj = "qa " .. tostring(i), text = "a letter", t = getTimestamp(), day = 0 }
        md.nextId = md.nextId + 1
        b.n = i
        b[i] = m
        md.chars = md.chars + #m.text + #m.subj
    end
    md.boxes[BOB] = b
    return { ok = true, n = b.n }
end

function DO.fxboxread(player, a)
    local md = ZeD.Srv.openMail()
    local b = md.boxes[BOB]
    local out = { n = b and b.n or 0, carol = 0, mine = 0, new = false }
    for i = 1, out.n do
        if b[i].from == CAROL then out.carol = out.carol + 1 else out.mine = out.mine + 1 end
        if a.subj and b[i].subj == a.subj then out.new = true end
    end
    return out
end

function DO.fxboxoff(player)
    boxOff(ZeD.Srv.openMail())
    return { ok = true }
end

Events.OnClientCommand.Add(function(module, command, player, args)
    if module ~= "ZeDQA" or not player or not DO[command] then return end
    local ok, r = pcall(DO[command], player, args or {})
    if not ok then r = { bad = tostring(r) } end
    print("[ZeDQA] " .. tostring(command) .. " for " .. tostring(player:getUsername()) .. ": " .. (ok and "answered" or tostring(r.bad)))
    sendServerCommand(player, "ZeDQA", command, r)
end)
