--[[
    Client bridge.

    Callbacks travel over our own event pair (see the rationale in
    server/bridge.lua): aty_lib's client TriggerCallback was silently lost in
    production. Plain net events are not exposed to this kind of export /
    function-reference fragility.

        Lib.Callback → aty_billing:cb  (name, reqId, payload)
        sunucu yanıtı → aty_billing:cbr (reqId, result)

    aty_lib is resolved lazily and only for notifications; the callback path
    does not depend on it, so the menu can open before the bridge is ready.
]]

Lib = { modules = nil, shared = nil }

CreateThread(function()
    -- Calling an export before the resource has started errors; wait for it first.
    while GetResourceState('aty_lib') ~= 'started' do Wait(500) end

    -- On the client getModules can return nil for a while; retry until it does.
    while not Lib.modules do
        local ok, result = pcall(function() return exports['aty_lib']:getModules() end)
        Lib.modules = ok and result or nil
        if not Lib.modules then Wait(2000) end
    end
    Lib.shared = exports['aty_lib']:getShared()
end)

--- @return boolean whether the notification bridge is available
function Lib.Ready()
    return Lib.modules ~= nil
end

-- Callback transport ----------------------------------------------------------

local nextReq = 0
local pending = {} -- reqId -> callback

RegisterNetEvent('aty_billing:cbr', function(reqId, result)
    local cb = pending[reqId]
    if not cb then return end
    pending[reqId] = nil
    cb(result)
end)

--- Calls a server callback. Always sent; the server replies nil for unknown
--- names. Resolves to false if no reply arrives within 10s.
--- @param name string full name with the 'aty_billing:' prefix
--- @param cb fun(result: table|false|nil)
--- @return boolean always true (kept for the signature; older callers rely on it)
function Lib.Callback(name, cb, payload)
    nextReq = nextReq + 1
    local reqId = nextReq
    pending[reqId] = cb

    TriggerServerEvent('aty_billing:cb', name, reqId, payload)

    SetTimeout(10000, function()
        local waiting = pending[reqId]
        if not waiting then return end
        pending[reqId] = nil
        waiting(false)
    end)

    return true
end

-- NPCs ------------------------------------------------------------------------------
-- aty_billing keeps its own list of the peds it spawns and deletes them when it stops.
-- aty_lib is meant to do that too, but a ped whose model had to load first was filed
-- under aty_lib instead of us, so every restart left one more NPC on the same spot.

local ownPeds = {}

local function deletePed(ped)
    if ped and ped ~= 0 and DoesEntityExist(ped) then
        SetEntityAsMissionEntity(ped, true, true)
        DeleteEntity(ped)
    end
end

--- Script NPCs left on this spot by an earlier run (before this fix) are removed
--- first, so the new one does not stand inside them.
local function clearSpot(x, y, z)
    local here = vector3(x, y, z)
    for _, ped in ipairs(GetGamePool('CPed')) do
        if not IsPedAPlayer(ped) and IsEntityAMissionEntity(ped) and #(GetEntityCoords(ped) - here) < 1.2 then
            deletePed(ped)
        end
    end
end

--- Spawn a frozen, invincible NPC through aty_lib and remember it.
--- @return number ped (0 when the model never loaded)
function Lib.SpawnPed(x, y, z, heading, model)
    if not Lib.modules then return 0 end
    clearSpot(x, y, z + 1.0)
    local ped = Lib.modules.CreatePedOnCoord(x, y, z, heading or 0.0, model, false, true, true)
    if ped and ped ~= 0 then ownPeds[#ownPeds + 1] = ped end
    return ped or 0
end

function Lib.DeletePed(ped)
    for i = #ownPeds, 1, -1 do
        if ownPeds[i] == ped then table.remove(ownPeds, i) end
    end
    deletePed(ped)
end

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for _, ped in ipairs(ownPeds) do deletePed(ped) end
    ownPeds = {}
end)

--- Notify. Falls back to the console when aty_lib is not resolved yet, so the message is not silently dropped.
function Lib.Notify(message, kind)
    if Lib.shared then
        Lib.shared.Notify(message, kind or 'error')
    else
        print(('[aty_billing] %s'):format(message))
    end
end

--- Billing toast ({ type, title, desc[, timeout] }) through aty_lib's notification layer,
--- which carries this resource's look. 'accent' toasts keep the receipt icon they had.
function Lib.Toast(t)
    if type(t) ~= 'table' then return end
    local kind = t.type or 'info'
    local ok = pcall(function()
        exports.aty_lib:Notify({
            title = t.title,
            message = t.desc ~= '' and t.desc or nil,
            type = kind,
            icon = kind == 'accent' and 'receipt' or nil,
            duration = tonumber(t.timeout),
        })
    end)
    if not ok then print(('[aty_billing] %s %s'):format(tostring(t.title or ''), tostring(t.desc or ''))) end
end
