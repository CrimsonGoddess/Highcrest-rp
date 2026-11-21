--[[
    Public server API (escrow-free, safe to read and extend).

    exports.aty_mechanic:GetBuild(plate)                 -> build|nil, version|nil   (owner's build; read only)
    exports.aty_mechanic:ApplyBuildToEntity(netIdOrEnt)  -> boolean                  (re-applies the saved build)
    exports.aty_mechanic:ResetBuild(plate, reason)       -> boolean                  (back to stock, ledger 'admin_reset')
    exports.aty_mechanic:IsVehicleLocked(plate)          -> boolean, shopId|nil      (a session is open on it)
    exports.aty_mechanic:GetMechanicLevel(src)           -> level, xp
    exports.aty_mechanic:AddMechanicXP(src, amount)      -> level, xp
    exports.aty_mechanic:GetMileage(plate)               -> meters|nil (what the dash shows: a wound-back odometer too)
    exports.aty_mechanic:GetRealMileage(plate)           -> meters|nil (the ECU's distance)
    exports.aty_mechanic:GetQuote(ref)                   -> quote|nil (open quotes only)
    exports.aty_mechanic:GetInvoices(identifier, limit)  -> invoice[]
    exports.aty_mechanic:GetVehicleReport(netIdOrEnt)    -> report|nil (the OBD report: condition, wear, faults, parts, service book)
    exports.aty_mechanic:RegisterHook(name, fn)          -> boolean (canOpen, vehicleValue, priceModifier, onPurchase, onQuoteAccepted, getMileage)

    Plates (server/plates.lua)
    exports.aty_mechanic:QueryPlate(plate)               -> report|nil  the register + the street for a plate:
        { plate, registered, owner, regModel, impound = { reason, officer, at }, fines = { n, total },
          service = { shop, at }, services = { { ref, shop, total, source, at } },
          disguised = { shows } (its car is out wearing another plate), wornByOther (this plate is on another car) }
    exports.aty_mechanic:QueryVehicle(netIdOrEnt)        -> report|nil  the same for a car: also noPlate, swapped,
        realPlate (the plate it is registered with), wrongCar (the plate it shows is registered to another model),
        chassis = { vin, scratched, registered, plate, owner, model, mismatch } (its VIN, server/vin.lua)
        QueryPlate also gives regVin (the VIN registered with the plate) and seen = { { label, at, flags } } (ANPR)
    exports.aty_mechanic:LookupVin(vin)                  -> { plate, owner, ownerName, model, modelHash } | nil
    exports.aty_mechanic:ReadPlate(netIdOrEnt)           -> { plate, flags, bolo } what an ANPR camera reads (server/anpr.lua)
    exports.aty_mechanic:GetRealPlate(netIdOrEnt)        -> plate|nil   the plate the car is registered with
    exports.aty_mechanic:IsPlateAvailable(text)          -> ok, reason  (rules + register; reason: plate_len | plate_chars |
                                                                          plate_blocked | plate_reserved | plate_taken)
    event (server) 'aty_mechanic:plateChanged' (old, new)              a custom plate was settled

    Manual gearbox (client/gearbox.lua; server side only the kit)
    exports.aty_mechanic:HasManualGearbox(netIdOrEntOrPlate) -> boolean
]]

local function ownerOf(plate)
    local o = ATY.Modules.GetVehicleOwner(plate)
    return o and o.identifier or nil
end

exports('GetBuild', function(plate)
    plate = U.NormPlate(plate)
    local owner = plate and ownerOf(plate)
    if not owner then return nil end
    local row = Persistence.Load(plate, owner)
    if not row then return nil end
    return row.build, row.version
end)

exports('ApplyBuildToEntity', function(target)
    local entity = target
    if type(target) == 'number' and not DoesEntityExist(target) then entity = NetworkGetEntityFromNetworkId(target) end
    if not entity or entity == 0 or not DoesEntityExist(entity) then return false end
    local plate = U.NormPlate(GetVehicleNumberPlateText(entity))
    local owner = plate and ownerOf(plate)
    if not owner then return false end
    local row = Persistence.Load(plate, owner)
    if not row then return false end
    return Persistence.Publish(entity, row.build)
end)

function Mechanic.ResetBuild(plate, reason, actor)
    plate = U.NormPlate(plate)
    local owner = plate and ownerOf(plate)
    if not owner then return false end
    local s = Sessions.byPlate[plate]
    if s then Sessions.Revert(s, 'not_allowed') end
    -- Stock = every mod we own explicitly at -1 (an empty build would leave the old parts on).
    -- Paint is kept: there is no "stock colour" to go back to.
    local row = Persistence.Load(plate, owner)
    local stock = row and U.DeepCopy(row.build) or Schema.Empty()
    for mt in pairs(Schema.MOD_PROPS) do stock.mods[tostring(mt)] = -1 end
    stock.toggles.turbo = false
    local res = DB.raw('UPDATE `aty_mechanic_builds` SET `build` = ?, `owned` = ?, `version` = `version` + 1 WHERE `plate` = ? AND `owner` = ?',
        { json.encode(stock), '[]', plate, owner })
    if DB.affected(res) ~= 1 then return false end
    ATY.Modules.SaveVehicleProps(plate, owner, Schema.ToPropsPatch(stock))
    for _, v in ipairs(GetAllVehicles()) do
        if U.NormPlate(GetVehicleNumberPlateText(v)) == plate then Persistence.Publish(v, stock) end
    end
    Ledger.Insert({ request = Security.NewId('a'), actor = actor or 'export', plate = plate, owner = owner, kind = 'admin_reset', meta = { reason = reason } })
    return true
end
exports('ResetBuild', function(plate, reason) return Mechanic.ResetBuild(plate, reason) end)

exports('IsVehicleLocked', function(plate)
    local s = Sessions.byPlate[U.NormPlate(plate) or '']
    if s and not s.closed then return true, s.shopId end
    local wo = WorkOrders.byPlate[U.NormPlate(plate) or '']
    if wo then return true, wo.shopId end
    return false
end)

local function entityOf(target)
    if type(target) ~= 'number' then return nil end
    local e = DoesEntityExist(target) and target or NetworkGetEntityFromNetworkId(target)
    return (e and e ~= 0 and DoesEntityExist(e) and GetEntityType(e) == 2) and e or nil
end

exports('QueryPlate', function(plate) return Plates.Report(plate) end)
exports('QueryVehicle', function(target)
    local e = entityOf(target)
    return e and Plates.Report(nil, e) or nil
end)
exports('GetRealPlate', function(target)
    local e = entityOf(target)
    if not e then return nil end
    return Entity(e).state['aty_mechanic:realPlate'] or U.NormPlate(GetVehicleNumberPlateText(e))
end)
exports('LookupVin', function(vin)
    local r = Vin.Lookup(vin)
    if not r then return nil end
    return { plate = r.plate, owner = r.owner, ownerName = r.ownerName, model = r.modelName, modelHash = r.modelHash }
end)
exports('ReadPlate', function(target)
    local e = entityOf(target)
    if not e then return nil end
    local r = Anpr.Read(e)
    return { plate = r.plate, flags = r.flags, bolo = r.bolo }
end)
exports('IsPlateAvailable', function(text)
    local ok, why = Plates.Valid(text)
    if not ok then return false, why end
    return Plates.Available(text, nil, true)
end)
exports('HasManualGearbox', function(target)
    local e = entityOf(target)
    if e then
        local bag = Entity(e).state['aty_mechanic:build']
        return type(bag) == 'table' and type(bag.b) == 'table' and (tonumber(bag.b.gearbox) or 0) > 0
    end
    local plate = U.NormPlate(target)
    local owner = plate and ownerOf(plate)
    local row = owner and Persistence.Load(plate, owner)
    return row and (tonumber(row.build.gearbox) or 0) > 0 or false
end)

exports('GetMechanicLevel', function(src) return Levels.Get(ATY.Modules.GetIdentifier(src)) end)
exports('AddMechanicXP', function(src, amount) return Levels.AddXP(ATY.Modules.GetIdentifier(src), tonumber(amount) or 0) end)
exports('GetMileage', function(plate) return Mileage and Mileage.Get(U.NormPlate(plate)) or nil end)

exports('GetQuote', function(ref)
    local q = Quotes.byRef[ref]
    if not q then return nil end
    return { ref = q.ref, status = q.status, plate = q.plate, total = q.total, customer = q.customer, mechanic = q.mechanic, expiresAt = q.expiresAt }
end)

exports('GetInvoices', function(identifier, limit) return Invoices.ForIdentifier(identifier, limit) end)

-- e.g. a used-car dealer showing the car's report before a sale
exports('GetVehicleReport', function(target)
    local entity = target
    if type(target) == 'number' and not DoesEntityExist(target) then entity = NetworkGetEntityFromNetworkId(target) end
    if not entity or entity == 0 or not DoesEntityExist(entity) or GetEntityType(entity) ~= 2 then return nil end
    return Obd.Report(entity, true)
end)
exports('GetRealMileage', function(plate) return Mileage and Mileage.Real(U.NormPlate(plate)) or nil end)

-- Shop stock (e.g. a parts shop or a job script restocking it). n must be a positive integer.
exports('GetStock', function(shopId, item) return Stock.Get(shopId, item) end)
exports('AddStock', function(shopId, item, n)
    if not Access.shops[shopId] or not Config.PartItems[item] or not U.IsInt(n, 1) then return false end
    return Stock.Add(shopId, item, n)
end)
exports('GetWorkOrder', function(ref)
    local wo = WorkOrders.byRef[ref]
    return wo and WorkOrders.Public(wo) or nil
end)

local HOOKS = { canOpen = true, vehicleValue = true, priceModifier = true, onPurchase = true, onQuoteAccepted = true, getMileage = true, onWorkOrderClosed = true }
exports('RegisterHook', function(name, fn)
    if not HOOKS[name] or fn == nil then return false end
    ServerConfig.Hooks[name] = fn
    return true
end)

-- ── admin commands (framework permission, then ACE) ─────────────────────
local function admin(name, fn)
    RegisterCommand(name, function(src, args)
        if src ~= 0 and not Access.IsAdmin(src) then return end
        local ok, err = pcall(fn, src, args)
        if not ok then print(('^1[aty_mechanic] /%s failed: %s^7'):format(name, tostring(err))) end
    end, false)
end

local function reply(src, msg)
    if src == 0 then print('[aty_mechanic] ' .. msg) else TriggerClientEvent('chat:addMessage', src, { args = { 'aty_mechanic', msg } }) end
end

-- ANPR fixed cameras (server/anpr.lua): placed where the admin stands
admin('mechanic_anpr', function(src, args)
    local sub = args[1]
    if sub == 'add' and src ~= 0 then
        local label = table.concat(args, ' ', 2):sub(1, 64)
        if label == '' then return reply(src, 'usage: /mechanic_anpr add <label>') end
        local ok = Anpr.AddCam(label, GetEntityCoords(GetPlayerPed(src)))
        return reply(src, ok and ('camera "%s" placed'):format(label) or 'could not save the camera')
    elseif sub == 'remove' and tonumber(args[2]) then
        Anpr.RemoveCam(tonumber(args[2]))
        return reply(src, 'camera ' .. args[2] .. ' removed')
    elseif sub == 'list' then
        local n = 0
        for _, c in pairs(Anpr.cams) do n = n + 1 reply(src, ('#%d %s (%.0f, %.0f)'):format(c.id, c.label, c.x, c.y)) end
        return reply(src, n .. ' camera(s)')
    end
    reply(src, 'usage: /mechanic_anpr add <label> | list | remove <id>')
end)

admin('mechanic_selftest', function(src, args)
    local plate = U.NormPlate(table.concat(args, ' '))
    if not plate then return reply(src, 'usage: /mechanic_selftest <plate>') end
    local owner = ownerOf(plate)
    local lines = { ('plate %s · owner %s · in plate set: %s'):format(plate, tostring(owner), tostring(Persistence.plates[plate] == true)) }
    local row = owner and Persistence.Load(plate, owner)
    if row then
        lines[#lines + 1] = ('build row #%d version %d · %d mods'):format(row.id, row.version, (function() local n = 0 for _ in pairs(row.build.mods) do n = n + 1 end return n end)())
        local props = ATY.Modules.GetStoredVehicleProps(plate)
        lines[#lines + 1] = 'framework props: ' .. (props == nil and 'no answer' or props == false and 'no row' or (Schema.PropsDiffer(row.build, props) and 'DIFFERENT from build' or 'in sync'))
    else
        lines[#lines + 1] = 'no build row'
    end
    for _, v in ipairs(GetAllVehicles()) do
        if U.NormPlate(GetVehicleNumberPlateText(v)) == plate then
            local bag = ATY.Modules.GetEntityState(v, 'aty_mechanic:build')
            lines[#lines + 1] = ('entity %d net %d · state bag seq %s'):format(v, NetworkGetNetworkIdFromEntity(v), bag and tostring(bag.seq) or 'none')
        end
    end
    if Persistence.plates[plate] and Wear then
        local r = Wear.Ratios(plate) or {}
        local parts = {}
        for _, id in ipairs(Wear.PARTS) do parts[#parts + 1] = ('%s %d%%'):format(id, math.floor((r[id] or 0) * 100 + 0.5)) end
        lines[#lines + 1] = 'wear ' .. table.concat(parts, ' · ')
    end
    if Nitro and Nitro.level[plate] then lines[#lines + 1] = ('nitro %.1f%%'):format(Nitro.level[plate]) end
    local s = Sessions.byPlate[plate]
    lines[#lines + 1] = s and ('session %s by %d (%s) at %s'):format(s.id, s.src, s.role, s.shopId) or 'no session'
    if Quotes.byPlate[plate] then lines[#lines + 1] = 'open quote ' .. Quotes.byPlate[plate].ref end
    local wo = WorkOrders.byPlate[plate]
    if wo then
        local left = 0
        for _, t in ipairs(wo.tasks) do if not t.done then left = left + 1 end end
        lines[#lines + 1] = ('work order %s · %d/%d left · paid %d of %d · %ds to go'):format(wo.ref, left, #wo.tasks, wo.paid, wo.total, wo.expiresAt - os.time())
    end
    for _, l in ipairs(lines) do reply(src, l) end
end)

-- /mechanic_admin [shopId]            edit a workshop in game (no id: the nearest one)
-- /mechanic_admin new <id> [label]    a new workshop where you stand
-- /mechanic_admin reset <id>          drop the in-game changes (back to config/locations.lua)
admin('mechanic_admin', function(src, args)
    if args[1] == 'reset' then
        local ok, why = Locations.Reset(args[2])
        return reply(src, ok and (args[2] .. ': back to the config') or ('reset failed: ' .. tostring(why)))
    end
    if src == 0 then return reply(src, 'in game only (reset works from here: /mechanic_admin reset <id>)') end
    -- newillegal: an underground workshop (Config.Illegal): NPC only, no blip
    local isNew = args[1] == 'new' or args[1] == 'newillegal'
    TriggerClientEvent('aty_mechanic:client:admin', src, {
        id = not isNew and args[1] or nil, new = isNew, newId = isNew and args[2] or nil,
        label = isNew and table.concat(args, ' ', 3) or nil, illegal = args[1] == 'newillegal' or nil,
    })
end)

-- /mechanic_stock <shopId>                 list the shop's stock
-- /mechanic_stock <shopId> <item> <n>      add n (negative takes) — seeding / corrections
admin('mechanic_stock', function(src, args)
    local shop = Access.shops[args[1] or '']
    if not shop then return reply(src, 'usage: /mechanic_stock <shopId> [item n]') end
    if args[2] then
        local n = tonumber(args[3])
        if not Config.PartItems[args[2]] or not n or n == 0 or math.floor(n) ~= n then return reply(src, 'unknown item or bad count') end
        local ok = n > 0 and Stock.Add(shop.id, args[2], n) or Stock.Take(shop.id, args[2], -n)
        Ledger.Insert({ request = Security.NewId('sa'), shop = shop.id, actor = src == 0 and 'console' or (ATY.Modules.GetIdentifier(src) or ''), kind = 'stock_admin', cat = args[2], amount = n })
        return reply(src, ok and ('%s: %s now %d'):format(shop.id, args[2], Stock.Get(shop.id, args[2])) or 'not enough in stock')
    end
    local names = {}
    for name in pairs(Config.PartItems) do names[#names + 1] = name end
    table.sort(names)
    for _, name in ipairs(names) do reply(src, ('%-14s %d'):format(name, Stock.Get(shop.id, name))) end
end)

admin('mechanic_orders', function(src)
    local n = 0
    for ref, wo in pairs(WorkOrders.byRef) do
        local left = 0
        for _, t in ipairs(wo.tasks) do if not t.done then left = left + 1 end end
        reply(src, ('%s · %s · %s -> %s · %d/%d left · %ds'):format(ref, wo.plate, wo.mechanicName or '?', wo.customerName or '?', left, #wo.tasks, wo.expiresAt - os.time()))
        n = n + 1
    end
    if n == 0 then reply(src, 'no open work orders') end
end)

-- /mechanic_tablet [playerId]   opens the tablet for a player (console: id required)
admin('mechanic_tablet', function(src, args)
    local target = tonumber(args[1]) or src
    if target <= 0 then return reply(src, 'usage: /mechanic_tablet <playerId>') end
    TriggerClientEvent('aty_mechanic:client:tablet', target)
end)

admin('mechanic_resetbuild', function(src, args)
    local plate = table.concat(args, ' ')
    local actor = src == 0 and 'console' or ATY.Modules.GetIdentifier(src)
    reply(src, Mechanic.ResetBuild(plate, 'command', actor) and ('build of %s reset'):format(plate) or 'nothing reset (plate not owned?)')
end)

admin('mechanic_unlock', function(src, args)
    local s = Sessions.byPlate[U.NormPlate(table.concat(args, ' ')) or '']
    if not s then return reply(src, 'no session on that plate') end
    Sessions.Revert(s, 'not_allowed')
    reply(src, 'session closed and reverted')
end)

admin('mechanic_setlevel', function(src, args)
    local target, level = tonumber(args[1]), tonumber(args[2])
    local id = target and ATY.Modules.GetIdentifier(target)
    local need = level and Config.Levels.thresholds[level]
    if not id or not need then return reply(src, 'usage: /mechanic_setlevel <serverId> <1-' .. #Config.Levels.thresholds .. '>') end
    DB.raw('INSERT INTO `aty_mechanic_mechanics` (`identifier`, `xp`, `level`) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE `xp` = VALUES(`xp`), `level` = VALUES(`level`)', { id, need, level })
    Levels.Forget(id)
    reply(src, ('level %d set for %s'):format(level, id))
end)

local function entityOf(plate)
    for _, v in ipairs(GetAllVehicles()) do
        if U.NormPlate(GetVehicleNumberPlateText(v)) == plate then return v end
    end
end

-- /mechanic_wear <plate>                    wear of every part (% of its life)
-- /mechanic_wear <plate> <part|all> <km>    add km (negative takes) — for testing the penalties
admin('mechanic_wear', function(src, args)
    local plate = U.NormPlate(args[1] or '')
    if not plate then return reply(src, ('usage: /mechanic_wear <plate> [%s|all km]'):format(table.concat(Wear.PARTS, '|'))) end
    if not Persistence.plates[plate] then return reply(src, plate .. ': no build row (wear is kept for owned cars once they have been in the menu)') end
    if args[2] then
        local km = tonumber(args[3])
        if not km or not (Config.Wear.parts[args[2]] or args[2] == 'all') then return reply(src, 'unknown part or bad km') end
        Wear.AddPart(plate, args[2], math.floor(km * 1000), entityOf(plate))
    end
    local r = Wear.Ratios(plate) or {}
    local out = {}
    for _, id in ipairs(Wear.PARTS) do out[#out + 1] = ('%s %d%%'):format(id, math.floor((r[id] or 0) * 100 + 0.5)) end
    reply(src, plate .. ' wear: ' .. table.concat(out, ' · '))
end)

-- /mechanic_nitro <plate> [0-100]    show / set the nitro fill level
admin('mechanic_nitro', function(src, args)
    local plate = U.NormPlate(args[1] or '')
    if not plate then return reply(src, 'usage: /mechanic_nitro <plate> [0-100]') end
    local level = tonumber(args[2])
    if level then Nitro.Set(plate, level, entityOf(plate)) end
    reply(src, ('%s nitro: %s'):format(plate, tostring(Nitro.level[plate] or (level and level) or '100 (untouched)')))
end)

-- /mechanic_shoplevel <shopId> <level>   set a shop's bought level (no money moves)
admin('mechanic_shoplevel', function(src, args)
    local shop = Access.shops[args[1] or '']
    local level = tonumber(args[2])
    if not shop or not U.IsInt(level, 1, Config.Management.levels.max) then return reply(src, 'usage: /mechanic_shoplevel <shopId> <1-' .. Config.Management.levels.max .. '>') end
    DB.raw('INSERT INTO `aty_mechanic_shops` (`shop_id`, `level`) VALUES (?, ?) ON DUPLICATE KEY UPDATE `level` = VALUES(`level`)', { shop.id, level })
    ShopLevels.byShop[shop.id] = level
    reply(src, ('%s level %d (effective %d)'):format(shop.id, level, ShopLevels.Get(shop)))
end)

admin('mechanic_quotes', function(src)
    local n = 0
    for _, q in pairs(Quotes.byRef) do
        n = n + 1
        reply(src, ('%s · %s · %s -> %s · $%d · %ds left'):format(q.ref, q.plate, q.mechanicName, q.customerName, q.total, q.expiresAt - os.time()))
    end
    if n == 0 then reply(src, 'no open quotes') end
end)
