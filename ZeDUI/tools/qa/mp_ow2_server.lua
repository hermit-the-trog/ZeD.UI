-- ZeDUI/tools/qa/mp_ow2_server.lua  (Dec 23 2026, QA)   For test servers only: never staged, never uploaded.
-- The server's side of the mp_ow2 lists: mp_run.ps1 -ServerLua <this file> puts it beside QARole.lua in QA's shim. It answers
-- the module "ZeDQA" as QARole.lua does, and only the commands below:
--   ow2ping                 { ok }: it is here
--   ow2tell  {word, a, b}   the same words sent to every player who is on, so one game's script can speak with the other's
--   ow2kill                 the asker dies, the server's own way: the kit's admin is in God Mode and has no other way to die
--   ow2members {names}      made-up members, "name,name", put in the asker's own safehouse as the server has it: { n } in it now
-- No player's server ever has this.
if not isServer() then return end

local DO = {}

function DO.ow2ping() return { ok = true } end

function DO.ow2tell(player, a)
    local all = getOnlinePlayers()
    local out = { word = tostring(a.word), a = a.a, b = a.b, from = player:getUsername() }
    for i = 0, all:size() - 1 do sendServerCommand(all:get(i), "ZeDQA", "ow2tell", out) end
    return nil
end

function DO.ow2kill(player)
    player:setGodMod(false)
    player:getBodyDamage():setOverallBodyHealth(0)
    player:Kill(nil)
    return { dead = player:isDead() }
end

function DO.ow2members(player, a)
    local h = SafeHouse.hasSafehouse(player:getUsername())
    if not h then return { n = 0 } end
    for name in string.gmatch(tostring(a.names), "([^,]+)") do h:addPlayer(name) end
    return { n = h:getPlayers():size() }
end

Events.OnClientCommand.Add(function(module, command, player, args)
    if module ~= "ZeDQA" or not player or not DO[command] then return end
    print("[ZeDQA] " .. command .. " from " .. tostring(player:getUsername()))
    local out = DO[command](player, args or {})
    if out then sendServerCommand(player, "ZeDQA", command, out) end
end)
print("[ZeDQA] mp_ow2_server.lua is here")
