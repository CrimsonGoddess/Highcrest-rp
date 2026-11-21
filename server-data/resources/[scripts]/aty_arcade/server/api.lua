-- Public server API (spec section 7.1) and the integration hooks (section 7.4). Left readable on purpose
-- (escrow_ignore) so other resources can integrate. Server exports only: nothing here is reachable from a client.
-- Exports that touch the database yield, so call them from a thread, not from a resource's top-level chunk.
--
-- Hook events (server-local, AddEventHandler in your own resource):
--   aty_arcade:hook:sessionStart (src, machineId, machineType)   a session was opened (fee paid)
--   aty_arcade:hook:reward       (src, sessionId, reward)        a reward was granted ({ tickets, items = { { item, count } } })
--   aty_arcade:hook:redeem       (src, key, qty)                 prize-counter redeem (phase 2)
--   aty_arcade:hook:violation    (src, reason)                   a request was refused as suspicious
-- Custom machine types: exports.aty_arcade:RegisterMachineType(key, def) with
--   def = { label, models = { 'model' }, price = { token = 2, cash = 50 }, kitItem?, enabled?, requiresAssets?,
--           server = { onStart(session) -> params|false, onInput(session, data), onAction(session, action, data),
--                      onResolve(session) -> reward, onEnd(session, reason),
--                      boardScore(outcome) -> integer|nil } }   (boardScore: the round's leaderboard score, see Config.Leaderboard.Boards)
-- A handler resolves a round by returning { resolve = { outcome = {..}, reward = { tickets = n, items = {..}, atDoor = bool } } }.
Arcade = Arcade or {}
Arcade.Api = Arcade.Api or {}

---@return boolean
local function ready()
    return Arcade.Ready == true and Arcade.Machines.loaded == true
end

--- External view of a machine (no cache references).
local function describe(m)
    return {
        id = m.id, type = m.type, model = m.model,
        coords = vector4(m.x, m.y, m.z, m.heading), heading = m.heading,
        owner = m.owner, venueId = m.venueId, bucket = m.bucket, source = m.source,
        settings = m.settings, stock = m.stock,
    }
end

exports('GetMachine', function(id)
    if not ready() then return nil end

    local m = Arcade.Machines.Get(tonumber(id))
    return m and describe(m) or nil
end)

exports('GetMachines', function(filter)
    if not ready() then return {} end

    local out = {}
    for _, m in ipairs(Arcade.Machines.All(filter)) do out[#out + 1] = describe(m) end
    return out
end)

exports('CreateMachine', function(def)
    if not ready() or type(def) ~= 'table' then return nil end

    local c = def.coords -- vector4, vector3 or { x, y, z, w }
    local kind = type(c)
    if c == nil or kind == 'number' or kind == 'string' or kind == 'boolean' or kind == 'function' then return nil end

    local id = Arcade.Machines.Create({
        type = def.type, model = def.model,
        x = c.x or c[1], y = c.y or c[2], z = c.z or c[3], heading = c.w or c[4] or def.heading,
        bucket = def.bucket, owner = def.owner, settings = def.settings, -- no venueId: an unowned machine joins the venue it stands in
        source = Arcade.MachineSource.API,
    })

    return id
end)

--- Venues (server/venues.lua): { id, name, society, job, minGrade, coords, radius, bucket, blip }
exports('GetVenues', function()
    if not ready() then return {} end

    local out = {}
    for _, v in ipairs(Arcade.Venues.All()) do
        out[#out + 1] = {
            id = v.id, name = v.name, society = v.society, job = Arcade.Venues.Job(v), minGrade = v.settings.minGrade,
            coords = vector3(v.x, v.y, v.z), radius = v.radius, bucket = v.bucket, blip = v.settings.blip,
        }
    end
    return out
end)

exports('DeleteMachine', function(id)
    if not ready() then return false end
    return Arcade.Machines.Delete(tonumber(id)) == true
end)

exports('IsMachineBusy', function(id)
    return Arcade.Sessions.IsBusy(tonumber(id))
end)

-- Wallet exports work on the database wallet (Config.Currency.*.Mode = 'wallet'). A currency kept as an
-- inventory item needs a player, so these refuse it (false) instead of guessing.
exports('GetWallet', function(identifier)
    if not ready() then return nil end
    return Arcade.Wallet.Get(identifier)
end)

---@param op string 'add' | 'remove'
---@param kind string 'tokens' | 'tickets'
local function adminWallet(op, kind, identifier, amount, reason)
    if not ready() then return false end

    local change = op == 'add' and Arcade.Wallet.Add or Arcade.Wallet.Remove
    local ok = change(identifier, kind, amount, nil)
    if not ok then return false end

    local delta = (op == 'add' and 1 or -1) * (tonumber(amount) or 0)
    Arcade.Wallet.Ledger(identifier, Arcade.LedgerKind.ADMIN, reason or GetInvokingResource() or 'api',
        kind == 'tokens' and delta or 0, kind == 'tickets' and delta or 0, 0)

    return true
end

exports('AddTickets', function(identifier, amount, reason) return adminWallet('add', 'tickets', identifier, amount, reason) end)
exports('RemoveTickets', function(identifier, amount, reason) return adminWallet('remove', 'tickets', identifier, amount, reason) end)
exports('AddTokens', function(identifier, amount, reason) return adminWallet('add', 'tokens', identifier, amount, reason) end)

exports('GiveMachineKit', function(src, machineType)
    if not ready() or not Arcade.Player.IsOnline(src) then return false end

    local def = type(machineType) == 'string' and Arcade.Registry.Get(machineType) or nil
    if not def or not def.kitItem then return false end

    return Arcade.Player.AddItem(src, def.kitItem, 1, { machineType = machineType }) == true
end)

exports('RegisterMachineType', function(key, def)
    if type(def) ~= 'table' then return false end

    local ok, err = Arcade.Registry.Register(key, def)
    if not ok then
        print(('^3[aty_arcade] RegisterMachineType(%s) refused: %s^7'):format(tostring(key), tostring(err)))
        return false
    end

    if type(def.server) == 'table' then Arcade.Registry.SetHandler(key, def.server) end
    if def.kitItem then Arcade.Items.RegisterKit(def.kitItem) end
    if ready() then Arcade.Machines.TouchType(key) end

    return true
end)
