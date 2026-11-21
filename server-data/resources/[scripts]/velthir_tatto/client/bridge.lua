-- Framework bridge (client): notifications via aty_lib (Shared.Notify) + character loaded events
Bridge = {}

local Shared

local function started(name) return GetResourceState(name) == 'started' end

-- getShared does not wait (no framework needed); nil without aty_lib
local function shared()
    if not Shared and started('aty_lib') then Shared = exports['aty_lib']:getShared() end
    return Shared
end

function Bridge.Notify(msg, kind)
    if not msg then return end
    local s = shared()
    if s then
        s.Notify(msg, (kind == nil or kind == 'inform') and 'info' or kind)
        return
    end
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(msg)
    EndTextCommandThefeedPostTicker(false, false)
end

RegisterNetEvent('velthir_tatto:notify', function(msg, kind) Bridge.Notify(msg, kind) end)

-- Tell the server when the character is loaded (aty_lib has no loaded event: framework events are used)
local function ready()
    CreateThread(function()
        Wait(1500)
        TriggerServerEvent('velthir_tatto:ready')
    end)
end

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', ready)
RegisterNetEvent('qbx_core:client:playerLoaded', ready)
RegisterNetEvent('esx:playerLoaded', ready)
AddEventHandler('playerSpawned', function()
    if GetResourceState('qb-core') ~= 'started' and GetResourceState('es_extended') ~= 'started' and GetResourceState('qbx_core') ~= 'started' then
        ready()
    end
end)

RegisterNetEvent('velthir_tatto:retry', function()
    SetTimeout(5000, function() TriggerServerEvent('velthir_tatto:ready') end)
end)

AddEventHandler('onClientResourceStart', function(res)
    if res == GetCurrentResourceName() and NetworkIsPlayerActive(PlayerId()) then ready() end
end)

-- Callback client (own system: large tattoo data goes as latent events, multiple return values, 60 s timeout)
local pending, reqId = {}, 0

function ServerCall(name, ...)
    reqId = reqId + 1
    local id = reqId
    local p = promise.new()
    pending[id] = p
    local args = table.pack(...)
    local size = 0
    for i = 1, args.n do if type(args[i]) == 'string' then size = size + #args[i] end end
    if size > 32 * 1024 then
        TriggerLatentServerEvent('velthir_tatto:cb', Config.Ink.TransferBps, name, id, table.unpack(args, 1, args.n))
    else
        TriggerServerEvent('velthir_tatto:cb', name, id, table.unpack(args, 1, args.n))
    end
    SetTimeout(60000, function()
        if pending[id] then pending[id] = nil; p:resolve({ false, 'timeout' }) end
    end)
    local res = Citizen.Await(p)
    return table.unpack(res, 1, 3)
end

RegisterNetEvent('velthir_tatto:cbr', function(id, ...)
    local p = pending[id]
    if p then pending[id] = nil; p:resolve({ ... }) end
end)
