-- aty_lib bridge (server). Framework / inventory / money / db all go through aty_lib.
Xmas = Xmas or {}

local LIB = 'aty_lib'
local modules
local callbacks = {}

function Xmas.Log(...)
    print(('^2[aty_christmas]^7 %s'):format(table.concat({ ... }, ' ')))
end

function Xmas.Debug(...)
    if Config.Debug then Xmas.Log('^3[debug]^7', ...) end
end

function Xmas.InitBridge()
    local deadline = GetGameTimer() + 30000
    while GetResourceState(LIB) ~= 'started' do
        if GetGameTimer() > deadline then
            Xmas.Log('^1aty_lib is not started - add "ensure aty_lib" before aty_christmas^7')
            return false
        end
        Wait(250)
    end
    modules = exports[LIB]:getModules()
    return modules ~= nil
end

function Xmas.Modules()
    return modules
end

--- Registers an aty_lib callback and remembers it so it can be re-registered
--- when aty_lib restarts (aty_lib:ready).
function Xmas.RegisterCallback(name, fn)
    callbacks[name] = fn
    if modules then modules.RegisterCallback(name, fn) end
end

AddEventHandler('aty_lib:ready', function()
    modules = exports[LIB]:getModules()
    for name, fn in pairs(callbacks) do modules.RegisterCallback(name, fn) end
end)

-- same look as Xmas.Toast (client/nui.lua)
local NOTIFY_ICONS = { success = 'star', info = 'bell' }

function Xmas.Notify(src, text, kind)
    kind = kind or 'info'
    exports[LIB]:Notify(src, { message = text, type = kind, icon = NOTIFY_ICONS[kind], duration = 4800 })
end

--- Character identifier from the framework only (nil during character selection).
function Xmas.CharacterIdentifier(src)
    if modules and modules.GetIdentifier then
        local ok, id = pcall(modules.GetIdentifier, src)
        if ok and id then return tostring(id) end
    end
    -- standalone server (no framework): the license is the only identity there is
    local ok, utils = pcall(function() return exports[LIB]:getUtils() end)
    if ok and type(utils) == 'table' and utils.Framework == nil then
        return GetPlayerIdentifierByType(src, 'license')
    end
    return nil
end

function Xmas.Identifier(src)
    if modules and modules.GetIdentifier then
        local ok, id = pcall(modules.GetIdentifier, src)
        if ok and id then return tostring(id) end
    end
    return GetPlayerIdentifierByType(src, 'license')
end

function Xmas.Name(src)
    if modules and modules.GetPlayerNameBySource then
        local ok, name = pcall(modules.GetPlayerNameBySource, src)
        if ok and type(name) == 'string' and name ~= '' then return name end
    end
    return GetPlayerName(src) or ('#' .. tostring(src))
end

function Xmas.IsAdmin(src)
    if src == 0 then return true end
    if modules and modules.HasPermission then
        local ok, res = pcall(modules.HasPermission, src, Config.Admin.Levels)
        if ok and res == true then return true end
    end
    return IsPlayerAceAllowed(src, Config.Admin.Ace) == true
end

function Xmas.Sql(query, params)
    if not modules then return nil end
    return modules.ExecuteSql(query, params or {})
end

function Xmas.PedCoords(src)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 or not DoesEntityExist(ped) then return nil end
    return GetEntityCoords(ped), ped
end

-- Per-player throttle for net events / callbacks.
local lastHit = {}
function Xmas.Throttle(src, key, ms)
    local k = src .. ':' .. key
    local now = GetGameTimer()
    if lastHit[k] and now - lastHit[k] < ms then return false end
    lastHit[k] = now
    return true
end

AddEventHandler('playerDropped', function()
    local prefix = tostring(source) .. ':'
    for k in pairs(lastHit) do
        if k:sub(1, #prefix) == prefix then lastHit[k] = nil end
    end
end)

--- Sends an event only to players within `range` of `coords` (server-side positions).
--- Sounds and effects are positional: far clients would only receive them to throw them away.
function Xmas.TriggerNearby(coords, range, event, payload)
    local r2 = range * range
    local cx, cy, cz = coords.x, coords.y, coords.z
    for _, s in ipairs(GetPlayers()) do
        local id = tonumber(s)
        local ped = GetPlayerPed(id)
        if ped ~= 0 then
            local p = GetEntityCoords(ped)
            local dx, dy, dz = p.x - cx, p.y - cy, p.z - cz
            if dx * dx + dy * dy + dz * dz <= r2 then
                TriggerClientEvent(event, id, payload)
            end
        end
    end
end

-- Fixed-window rate limit per player: at most `max` hits per `windowMs`.
-- One bucket per (player, key) where key is a constant, so memory stays bounded.
local buckets = {}
function Xmas.Allow(src, key, max, windowMs)
    local k = src .. ':' .. key
    local now = GetGameTimer()
    local b = buckets[k]
    if not b or now >= b.reset then
        buckets[k] = { n = 1, reset = now + windowMs }
        return true
    end
    if b.n >= max then return false end
    b.n = b.n + 1
    return true
end

AddEventHandler('playerDropped', function()
    local prefix = tostring(source) .. ':'
    for k in pairs(buckets) do
        if k:sub(1, #prefix) == prefix then buckets[k] = nil end
    end
end)

function Xmas.Dist2D(a, b)
    local dx, dy = a.x - b.x, a.y - b.y
    return math.sqrt(dx * dx + dy * dy)
end
