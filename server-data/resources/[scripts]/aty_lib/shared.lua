--- Calls the first export a resource actually provides out of `names`.
---
--- Vehicle-key scripts rename their exports between releases, and calling one that is not
--- there raises "No such export X in resource Y" and takes down whichever script asked for
--- keys - that is how a wrong name here surfaced as a crash inside aty_fishing's boat flow.
--- Trying the documented names in order, and saying so plainly when none of them exist,
--- turns a fatal integration mismatch into one console line.
---@param resource string
---@param names table Candidate export names, most likely first
---@return boolean called
local function callFirstExport(resource, names, ...)
    for _, name in ipairs(names) do
        local args = { ... }
        local ok = pcall(function()
            return exports[resource][name](exports[resource], table.unpack(args))
        end)

        if ok then return true end
    end

    print(("^1[aty_lib] %s is running but provides none of these exports: %s. Vehicle keys were not handed over - the integration in aty_lib/shared.lua needs the name this version uses.^7")
        :format(resource, table.concat(names, ", ")))

    return false
end

shared = {
    SetFuel = function(vehicle, fuel)
		local fuel = type(fuel) == "number" and fuel or tonumber(fuel)

        if GetResourceState("LegacyFuel") == "started" then
            exports["LegacyFuel"]:SetFuel(vehicle, fuel)
        elseif GetResourceState("ox_fuel") == "started" then
            Entity(vehicle).state.fuel = fuel
        elseif GetResourceState("lc_fuel") == "started" then
            exports['lc_fuel']:SetFuel(vehicle, fuel)
        elseif GetResourceState("sna-fuel") == "started" or GetResourceState("esx-sna-fuel") == "started" then
            exports['esx-sna-fuel']:SetFuel(vehicle, fuel)
        elseif GetResourceState("okokGasStation") == "started" then
            exports['okokGasStation']:SetFuel(vehicle, fuel)
        elseif GetResourceState("ti_fuel") == "started" then
            exports['ti_fuel']:setFuel(vehicle, fuel)
        elseif GetResourceState("cdn-fuel") == "started" then
            exports['cdn-fuel']:SetFuel(vehicle, fuel)
        elseif GetResourceState("ps-fuel") == "started" then
            exports['ps-fuel']:SetFuel(vehicle, fuel)
        elseif GetResourceState("qb-fuel") == "started" then
            exports['qb-fuel']:SetFuel(vehicle, fuel)
        elseif GetResourceState("rcore_fuel") == "started" then
            exports['rcore_fuel']:SetVehicleFuel(vehicle, fuel)
        elseif GetResourceState("x-fuel") == "started" then
            exports['x-fuel']:SetFuel(vehicle, fuel)
        elseif GetResourceState("BigDaddy-Fuel") == "started" then
            exports['BigDaddy-Fuel']:SetFuel(vehicle, fuel)
        elseif GetResourceState("myFuel") == "started" then
            exports['myFuel']:SetFuel(vehicle, fuel)
        elseif GetResourceState("Renewed-Fuel") == "started" then
            exports['Renewed-Fuel']:SetFuel(vehicle, fuel)
        else
            SetVehicleFuelLevel(vehicle, fuel)
        end
    end,

    GetFuel = function(vehicle)
        if GetResourceState("LegacyFuel") == "started" then
            return exports["LegacyFuel"]:GetFuel(vehicle)
        elseif GetResourceState("ox_fuel") == "started" then
            return Entity(vehicle).state.fuel
        elseif GetResourceState("lc_fuel") == "started" then
            return exports['lc_fuel']:GetFuel(vehicle)
        elseif GetResourceState("sna-fuel") == "started" or GetResourceState("esx-sna-fuel") == "started" then
            return exports['esx-sna-fuel']:GetFuel(vehicle)
        elseif GetResourceState("okokGasStation") == "started" then
            return exports['okokGasStation']:GetFuel(vehicle)
        elseif GetResourceState("ti_fuel") == "started" then
            return exports['ti_fuel']:getFuel(vehicle)
        elseif GetResourceState("cdn-fuel") == "started" then
            return exports['cdn-fuel']:GetFuel(vehicle)
        elseif GetResourceState("ps-fuel") == "started" then
            return exports['ps-fuel']:GetFuel(vehicle)
        elseif GetResourceState("qb-fuel") == "started" then
            return exports['qb-fuel']:GetFuel(vehicle)
        elseif GetResourceState("rcore_fuel") == "started" then
            return exports['rcore_fuel']:GetVehicleFuelLiters(vehicle)
        elseif GetResourceState("x-fuel") == "started" then
            return exports['x-fuel']:GetFuel(vehicle)
        elseif GetResourceState("BigDaddy-Fuel") == "started" then
            return exports['BigDaddy-Fuel']:GetFuel(vehicle)
        elseif GetResourceState("myFuel") == "started" then
            return exports['myFuel']:GetFuel(vehicle)
        elseif GetResourceState("Renewed-Fuel") == "started" then
            return Entity(vehicle).state.fuel
        else
            return GetVehicleFuelLevel(vehicle)
        end
    end,

	--- Shows a notification. `msg` is a string or a table ({ title, message, type, duration,
	--- icon, ... } — see client/notify.lua). On the server pass the player as `source`.
	Notify = function(msg, kind, source)
        -- aty_lib's own notifications (client/notify.lua, server/notify.lua) unless the
        -- server set Config.Notify.Provider = 'auto' to keep its notification resource.
        if NotifyRoute and NotifyRoute(msg, kind, source) then return end

        -- 'auto': the resources below take plain text
        if type(msg) == 'table' then
            kind = kind or msg.type
            local title = msg.title and tostring(msg.title) or ''
            local body = tostring(msg.message or msg.description or msg.desc or msg.msg or msg.text or '')
            if title ~= '' and body ~= '' then
                msg = title .. ': ' .. body
            else
                msg = title ~= '' and title or body
            end
        end

        -- aty_interface is not in this list any more: since 1.6.0 its Notify hands over to
        -- aty_lib, so routing to it from here would come straight back.
        if GetResourceState("okokNotify") == "started" then
            if not source then
                exports['okokNotify']:Alert('Notification', msg, 6000, kind or 'info')
            else
                TriggerClientEvent('okokNotify:Alert', source, 'Notification', msg, 6000, kind or 'info')
            end
        elseif GetResourceState("infinity-notify") == "started" then
            if not source then
                TriggerEvent('infinity-notify:sendNotify', msg, kind)
            else
                TriggerClientEvent('infinity-notify:sendNotify', source, msg, kind)
            end
        elseif GetResourceState("ox_lib") == "started" then
            if not source then
                exports.ox_lib:notify({description = msg, type = kind or "success"})
            else
                TriggerClientEvent('ox_lib:notify', source, { type = kind or "success", description = msg })
            end
        elseif GetResourceState("t-notify") == "started" then
            if not source then
                exports['t-notify']:Custom({title = 'Notification', style = kind, message = msg, sound = true})
            else
                TriggerClientEvent('t-notify:client:Custom', source, { style = kind, duration = 6000, title = 'Notification', message = msg, sound = true, custom = true})
            end
        elseif GetResourceState("aty_uikitv2") == "started" then
            if not source then
                exports['aty_uikitv2']:AddNotify({type = kind, message = msg})
            else
                TriggerClientEvent('aty_uikitv2:Notify', source, {type = kind, message = msg})
            end
        elseif GetResourceState("qb-core") == "started" then
            if source then
                TriggerClientEvent("QBCore:Notify", source, msg, kind)
            else
                TriggerEvent("QBCore:Notify", msg, kind)
            end
        elseif GetResourceState("es_extended") == "started" then
            if source then
                TriggerClientEvent("esx:showNotification", source, msg)
            else
                TriggerEvent("esx:showNotification", msg)
            end
        else
            print(msg)
        end
	end,

	RemoveKeyExport = function(plate, model)
        if GetResourceState("qb-vehiclekeys") == "started" then
            TriggerEvent("qb-vehiclekeys:client:RemoveKeys", plate)

        elseif GetResourceState("qs-vehiclekeys") == "started" then
            exports['qs-vehiclekeys']:RemoveKeys(plate, model)

        elseif GetResourceState("okokGarage") == "started" then
            TriggerServerEvent("okokGarage:RemoveKeys", plate, GetPlayerServerId(PlayerId()))

        -- Resource is named Renewed-Vehiclekeys, which is what this branch calls and what
        -- KeyExport already gates on. Gating removal on "Renewed" meant the condition
        -- never matched, so keys could be handed out but never taken back.
        elseif GetResourceState("Renewed-Vehiclekeys") == "started" then
            exports['Renewed-Vehiclekeys']:removeKey(plate)

        elseif GetResourceState("wasabi_carlock") == "started" then
            callFirstExport("wasabi_carlock", { "RemoveKey", "DeleteKey" }, plate)

        elseif GetResourceState("MrNewbScripts") == "started" then
            exports.MrNewbVehicleKeys:RemoveKeysByPlate(plate)

        elseif GetResourceState("ak47_vehiclekeys") == "started" then
            exports['ak47_vehiclekeys']:RemoveKey(plate, false)

        elseif GetResourceState("mk_vehiclekeys") == "started" then
            exports['mk_vehiclekeys']:RemoveKey(plate)

        elseif GetResourceState("sna-vehiclekeys") == "started" then
             TriggerServerEvent('qb-vehiclekeys:server:RemoveKey', plate)

        elseif GetResourceState("dusa_vehiclekeys") == "started" then
            exports['dusa_vehiclekeys']:RemoveKey(plate)
            
        elseif GetResourceState("cxa-vehiclekeys") == "started" then
            -- Server-side event: TriggerEvent only raises it locally on the
            -- client, so the key was never actually removed.
            TriggerServerEvent("cxa-vehiclekeys:server:removeKeys", plate)

        elseif GetResourceState("csx_vehiclekeys") == "started" then
            TriggerServerEvent("csx_vehiclekeys:server:removeKeys", plate)
		end
    end,

    KeyExport = function(vehicle, plate)
       if GetResourceState("qb-vehiclekeys") == "started" then
            TriggerEvent("vehiclekeys:client:SetOwner", plate)
            TriggerEvent("qb-vehiclekeys:client:AddKeys", plate)

        elseif GetResourceState("okokGarage") == "started" then
            TriggerServerEvent("okokGarage:KeyExports", plate)

        elseif GetResourceState("tgiann-hotwire") == "started" then
            exports["tgiann-hotwire"]:SetNonRemoveableIgnition(vehicle, true)

        elseif GetResourceState("Renewed-Vehiclekeys") == "started" then
            exports['Renewed-Vehiclekeys']:addKey(plate)

        elseif GetResourceState("wasabi_carlock") == "started" then
            -- KeyExport does not exist on wasabi_carlock; this branch raised
            -- "No such export KeyExport" and killed the calling script (reported through
            -- aty_fishing's boat-key flow). GiveKey is the counterpart to the RemoveKey
            -- already used above.
            callFirstExport("wasabi_carlock", { "GiveKey", "AddKey", "KeyExport" }, plate)

        elseif GetResourceState("MrNewbScripts") == "started" then
            exports.MrNewbVehicleKeys:KeyExportsByPlate(plate)

        elseif GetResourceState("ak47_vehiclekeys") == "started" then
            exports['ak47_vehiclekeys']:KeyExport(plate, false)

        elseif GetResourceState("mk_vehiclekeys") == "started" then
            exports['mk_vehiclekeys']:AddKey(vehicle)

        elseif GetResourceState("sna-vehiclekeys") == "started" then
            TriggerEvent("vehiclekeys:client:SetOwner", plate)

        elseif GetResourceState("dusa_vehiclekeys") == "started" then
            exports['dusa_vehiclekeys']:AddKey(plate)

        elseif GetResourceState("cxa-vehiclekeys") == "started" then
            TriggerEvent("vehiclekeys:client:SetOwner", plate)

        -- Deliberately last. qs-vehiclekeys was missing from this list entirely, so its
        -- users were never granted keys - but adding it near the top let a merely installed
        -- qs resource win over the integration a server was actually using, which is the
        -- likeliest explanation for the "it doesnt give me keys at all now" report after
        -- the last release. At the end it can only ever be a fallback.
        --
        -- Wrapped because GiveKeys is the one export name here with no matching call
        -- elsewhere in this file to confirm it: if a qs build names it differently, say so
        -- instead of taking the caller down.
        elseif GetResourceState("qs-vehiclekeys") == "started" then
            local ok, err = pcall(function()
                exports['qs-vehiclekeys']:GiveKeys(plate, vehicle and GetEntityModel(vehicle) or nil)
            end)

            if not ok then
                print(("^1[aty_lib] qs-vehiclekeys:GiveKeys failed (%s). Adjust the qs-vehiclekeys branch in aty_lib/shared.lua to match your version's export.^7"):format(tostring(err)))
            end
        end
    end
}

function getShared()
    return shared
end
exports('getShared', getShared)