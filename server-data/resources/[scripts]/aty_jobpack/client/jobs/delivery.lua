local modules = nil
local shared = nil

Citizen.CreateThread(function()
    while modules == nil or shared == nil do
        modules = exports["aty_lib"]:getModules()
        shared = exports['aty_lib']:getShared()
        Wait(500)
    end
end)

local vehicle = nil
local boxProps = {}
local returnBlip = nil
local vehicleBlip = nil
local destinationBlip = nil
local cp = nil -- Carried Object (Truck Unloading)
local targetZones = {}
local carrying = false
local carryingBoxData = { entity = nil, netId = nil }
local destinationCoords = nil

local function CleanupDeliveryResources()
    if vehicleBlip and DoesBlipExist(vehicleBlip) and not JobData.returning then RemoveBlip(vehicleBlip); vehicleBlip = nil end
    if destinationBlip and DoesBlipExist(destinationBlip) then RemoveBlip(destinationBlip); destinationBlip = nil end
    if returnBlip and DoesBlipExist(returnBlip) and not JobData.returning then RemoveBlip(returnBlip); returnBlip = nil end
    
    if not JobData.returning then
        for k, _ in pairs(targetZones) do
            RemoveTargetZone(k)
        end
        targetZones = {}

        if cp and DoesEntityExist(cp) then DeleteEntity(cp); cp = nil end
        
        carrying = false
        carryingBoxData = { entity = nil, netId = nil }
        SetWaypointOff()
        ClearGpsMultiRoute()

        vehicleBlip = nil
        destinationBlip = nil
        returnBlip = nil
        destinationCoords = nil
    end
end

function DeliveryJob(mission, lobby, isServerOwner)
    if not lobby or not lobby.started then
        JobData.inJob = false
        return
    end

    vehicle = nil
    boxProps = {}
    
    if mission and next(mission) == nil then return false end

    local waitEntities = 0
    local boxesFound = false
    while (vehicle == nil or not boxesFound) and waitEntities < 30 do
        Wait(100)
        waitEntities = waitEntities + 1
        
        local s = modules.TriggerCallback('aty_jobpack:server:getLobbyState', lobby.id)
        if s and s.entities then
            if s.entities.vehicleNetId and not vehicle then
                if NetworkDoesNetworkIdExist(s.entities.vehicleNetId) then
                    vehicle = NetToVeh(s.entities.vehicleNetId)
                    if DoesEntityExist(vehicle) then 
                        shared.SetFuel(vehicle, 100.0)
                        shared.KeyExport(vehicle, GetVehicleNumberPlateText(vehicle))
                    end
                end
            end

            if s.entities.boxesNetIds then
                local currentFound = 0
                boxProps = {} -- Build current visible props
                for _, nid in ipairs(s.entities.boxesNetIds) do
                    if NetworkDoesNetworkIdExist(nid) then
                        local obj = NetToObj(nid)
                        if DoesEntityExist(obj) then
                            table.insert(boxProps, { prop = obj })
                            currentFound = currentFound + 1
                        end
                    end
                end
                
                -- If we found some boxes, we can proceed, but we prefer finding all
                if currentFound > 0 and currentFound >= #s.entities.boxesNetIds then
                    boxesFound = true
                    
                    if Config.Target then
                        for _, nid in ipairs(s.entities.boxesNetIds) do
                            local obj = NetToObj(nid)
                            if DoesEntityExist(obj) then
                                local zoneName = "delivery_box_" .. nid
                                local objCoords = GetEntityCoords(obj)
                                AddTargetCircleZone(zoneName, objCoords, 2.0, {
                                    label = _L("target_load_package") or "Load Package",
                                    icon = "fas fa-box",
                                    onSelect = function()
                                        TriggerEvent("aty_jobpack:client:delivery:tryPickUp", obj, nid, zoneName)
                                    end,
                                    canInteract = function()
                                        return not carrying and Lobby.phase == "LOADING"
                                    end,
                                    distance = 4.0
                                })
                                targetZones[zoneName] = true
                            end
                        end
                    end
                end
            end
        end
    end

    if vehicle == nil then
        shared.Notify(_L("cannot_find_truck"), 'error')
        JobData.inJob = false
        return
    end

    JobData.inJob = true
    vehicleBlip = AddBlipForEntity(vehicle)
    SetBlipSprite(vehicleBlip, 67); SetBlipColour(vehicleBlip, 3); BeginTextCommandSetBlipName("STRING"); AddTextComponentString("Delivery Vehicle"); EndTextCommandSetBlipName(vehicleBlip)

    if Config.Target and vehicle and DoesEntityExist(vehicle) then
        AddTargetEntity(vehicle, {
            {
                name = "delivery_load",
                label = _L("target_load_box") or "Load Box",
                icon = "fas fa-truck-loading",
                distance = 15.0,
                onSelect = function()
                    if carrying then
                        if Lobby.phase == "LOADING" and carryingBoxData and carryingBoxData.entity then
                            TriggerEvent("aty_jobpack:client:delivery:loadPackage", carryingBoxData.entity, carryingBoxData.netId)
                        elseif Lobby.phase == "DELIVERING" then
                            TriggerEvent("aty_jobpack:client:delivery:returnToTruck")
                        end
                    else
                        shared.Notify(_L("not_carrying_box") or "You are not carrying a box!", "error")
                    end
                end,
                canInteract = function()
                    return carrying and (Lobby.phase == "LOADING" or Lobby.phase == "DELIVERING") and not IsPedInAnyVehicle(PlayerPedId(), true)
                end
            },
            {
                name = "delivery_take",
                label = _L("target_take_box") or "Take Box",
                icon = "fas fa-box",
                distance = 15.0,
                onSelect = function()
                    if not carrying then
                        TriggerEvent("aty_jobpack:client:delivery:takeFromTruck")
                    else
                        shared.Notify(_L("already_carrying_box") or "You are already carrying a box!", "error")
                    end
                end,
                canInteract = function()
                    if Lobby.isCarrying and Lobby.isCarrying ~= GetPlayerServerId(PlayerId()) then return false end
                    local itemsTaken = Lobby.itemsTakenFromTruck or 0
                    local itemsLoaded = Lobby.itemsLoaded or 0
                    return not carrying and Lobby.phase == "DELIVERING" and (itemsTaken < itemsLoaded) and not IsPedInAnyVehicle(PlayerPedId(), true)
                end
            }
        })
    end

    local lastPhase = nil

    while JobData.inJob do
        local sleep = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        local phase = Lobby.phase

        if phase ~= lastPhase then
            if lastPhase == "DELIVERING" and destinationBlip then RemoveBlip(destinationBlip); destinationBlip = nil end
            for k, _ in pairs(targetZones) do
                if k == "delivery_drop" then
                    RemoveTargetZone(k)
                    targetZones[k] = nil
                end
            end
            lastPhase = phase
        end

        if phase == "LOADING" then
            if not carrying then
                local closestBox = nil
                local minDist = 2.0
                local currentBoxes = (Lobby.jobEntities and Lobby.jobEntities.boxesNetIds) or {}

                for _, v in pairs(boxProps) do
                    if DoesEntityExist(v.prop) then
                        local nid = NetworkGetNetworkIdFromEntity(v.prop)
                        local isAvailable = false
                        for _, availId in ipairs(currentBoxes) do if availId == nid then isAvailable = true; break end end

                        if isAvailable then
                            local bCoords = GetEntityCoords(v.prop)
                            local dist = #(coords - bCoords)
                            
                            -- Drawing Markers for available boxes
                            if dist < 20.0 then
                                sleep = 0
                                if Config.Markers then
                                    DrawMarker(2, bCoords.x, bCoords.y, bCoords.z + 0.5, 0, 0, 0, 0, 180.0, 0, 0.4, 0.4, 0.4, 255, 255, 0, 200, true, true, 2, false, false, false, false)
                                end
                                if dist < minDist then minDist = dist; closestBox = v end
                            end

                            -- Ensure Target zone exists for this box
                            if Config.Target then
                                local zoneName = "delivery_box_" .. nid
                                if not targetZones[zoneName] then
                                    AddTargetCircleZone(zoneName, bCoords, 2.0, {
                                        label = _L("target_load_package") or "Load Package", icon = "fas fa-box",
                                        onSelect = function() TriggerEvent("aty_jobpack:client:delivery:tryPickUp", v.prop, nid, zoneName) end,
                                        canInteract = function() 
                                            if Lobby.isCarrying and Lobby.isCarrying ~= GetPlayerServerId(PlayerId()) then return false end
                                            return not carrying and Lobby.phase == "LOADING" 
                                        end,
                                        distance = 4.0
                                    })
                                    targetZones[zoneName] = true
                                end
                            end
                        else
                            local zoneName = "delivery_box_" .. nid
                            if targetZones[zoneName] then RemoveTargetZone(zoneName); targetZones[zoneName] = nil end
                        end
                    end
                end

                if closestBox and not Config.Target and not IsPedInAnyVehicle(ped, true) then
                    if not (Lobby.isCarrying and Lobby.isCarrying ~= GetPlayerServerId(PlayerId())) then
                        local bCoords = GetEntityCoords(closestBox.prop)
                        sleep = 0
                        modules.DrawText3D(bCoords.x, bCoords.y, bCoords.z, _L("pick_up_package"))
                        if IsControlJustPressed(0, 38) then
                            TriggerEvent("aty_jobpack:client:delivery:tryPickUp", closestBox.prop, NetworkGetNetworkIdFromEntity(closestBox.prop))
                        end
                    end
                end
            else
                local trunkBone = GetEntityBoneIndexByName(vehicle, "platelight")
                local tCoords = (trunkBone ~= -1) and GetWorldPositionOfEntityBone(vehicle, trunkBone) or GetOffsetFromEntityInWorldCoords(vehicle, 0.0, -2.5, 0.0)
                local tDist = #(coords - tCoords)

                if tDist < 20.0 then
                    sleep = 0
                    if Config.Markers then
                        DrawMarker(1, tCoords.x, tCoords.y, tCoords.z - 0.95, 0, 0, 0, 0, 0, 0, 2.5, 2.5, 1.0, 255, 255, 0, 200, false, false, 2, false, false, false, false)
                    end
                    
                    if tDist < 2.5 then
                        if not Config.Target then
                            modules.DrawText3D(tCoords.x, tCoords.y, tCoords.z + 0.5, _L("load_package"))
                            if IsControlJustPressed(0, 38) then TriggerEvent("aty_jobpack:client:delivery:loadPackage", carryingBoxData.entity, carryingBoxData.netId) end
                        end
                    end
                end
            end
        elseif phase == "DELIVERING" then
            local destinationIndices = (Lobby.missionData and Lobby.missionData.destinationIndices) or {}
            local currentIdx = (Lobby.itemsDelivered or 0) + 1
            
            if currentIdx <= #destinationIndices then
                local destData = Config.Delivery.Destinations[destinationIndices[currentIdx]]
                destinationCoords = vector3(destData.x, destData.y, destData.z)
                
                if not destinationBlip or #(GetBlipInfoIdCoord(destinationBlip) - destinationCoords) > 1.0 then
                    if destinationBlip then RemoveBlip(destinationBlip) end
                    destinationBlip = AddBlipForCoord(destinationCoords.x, destinationCoords.y, destinationCoords.z)
                    SetBlipSprite(destinationBlip, 1); SetBlipColour(destinationBlip, 3); SetBlipRoute(destinationBlip, true)
                    
                    -- Clear old destination drop zone to force recreation at new coords
                    if targetZones["delivery_drop"] then
                        RemoveTargetZone("delivery_drop")
                        targetZones["delivery_drop"] = nil
                    end
                end

                local dist = #(coords - destinationCoords)
                if dist < 40.0 then
                    sleep = 0
                    if Config.Markers then
                        DrawMarker(1, destinationCoords.x, destinationCoords.y, destinationCoords.z, 0, 0, 0, 0, 0, 0, 1.5, 1.5, 1.0, 255, 255, 0, 200, false, true, 2, false, false, false, false)
                    end
                    
                    local tCoords = (vehicle and DoesEntityExist(vehicle)) and GetOffsetFromEntityInWorldCoords(vehicle, 0.0, -4.5, 0.0) or nil
                    local tDist = tCoords and #(coords - tCoords) or 999.0

                    if not carrying then
                        if tCoords then
                            if Config.Markers then
                                DrawMarker(1, tCoords.x, tCoords.y, tCoords.z - 1.0, 0, 0, 0, 0, 0, 0, 2.5, 2.5, 1.0, 255, 255, 0, 200, false, false, 2, false, false, false, false)
                            end
                            if tDist < 2.5 then
                                if not Config.Target then
                                    modules.DrawText3D(tCoords.x, tCoords.y, tCoords.z + 0.5, _L("take_package"))
                                    if IsControlJustPressed(0, 38) then TriggerEvent("aty_jobpack:client:delivery:takeFromTruck") end
                                end
                            end
                        end
                    else
                        -- Deliver point at house
                        if dist < 2.5 then
                            if not Config.Target then
                                modules.DrawText3D(destinationCoords.x, destinationCoords.y, destinationCoords.z + 1.2, _L("deliver_package"))
                                if IsControlJustPressed(0, 38) then
                                    TriggerServerEvent("aty_jobpack:server:reportJobAction", { lobbyId = lobby.id, action = "DELIVER_ITEM" })
                                    if cp and DoesEntityExist(cp) then DeleteEntity(cp); cp = nil end
                                    carrying = false; ClearPedTasks(ped); Wait(500)
                                end
                            elseif not targetZones["delivery_drop"] then
                                AddTargetCircleZone("delivery_drop", destinationCoords, 2.0, {
                                    label = _L("target_deliver_package") or "Deliver Package", icon = "fas fa-hand-holding",
                                    onSelect = function()
                                        TriggerServerEvent("aty_jobpack:server:reportJobAction", { lobbyId = lobby.id, action = "DELIVER_ITEM" })
                                        if cp and DoesEntityExist(cp) then DeleteEntity(cp); cp = nil end
                                        carrying = false; ClearPedTasks(PlayerPedId()); RemoveTargetZone("delivery_drop"); targetZones["delivery_drop"] = nil
                                    end,
                                    canInteract = function() 
                                        if Lobby.isCarrying and Lobby.isCarrying ~= GetPlayerServerId(PlayerId()) then return false end
                                        return carrying and Lobby.phase == "DELIVERING" 
                                    end,
                                    distance = 2.5
                                })
                                targetZones["delivery_drop"] = true
                            end
                        end
                    end
                end
            end
        end

        -- Generic Zone cleanups for range
        if targetZones["delivery_load"] and (not carrying or (vehicle and #(coords - GetEntityCoords(vehicle)) > 5.0)) then 
            RemoveTargetZone("delivery_load"); targetZones["delivery_load"] = nil 
        end
        if targetZones["delivery_take"] and (carrying or (vehicle and #(coords - GetEntityCoords(vehicle)) > 10.0)) then 
            RemoveTargetZone("delivery_take"); targetZones["delivery_take"] = nil 
        end
        if targetZones["delivery_drop"] and (not carrying or (destinationCoords and #(coords - destinationCoords) > 5.0)) then 
            RemoveTargetZone("delivery_drop"); targetZones["delivery_drop"] = nil 
        end

        Wait(sleep)
    end
    
    CleanupDeliveryResources()
end


RegisterNetEvent("aty_jobpack:client:delivery:startReturning", function(spawnCoords)
    if JobData.returning then return end
    JobData.returning = true

    local rBlip = nil
    if spawnCoords then
        local sCoords = vector3(spawnCoords.x, spawnCoords.y, spawnCoords.z)
        rBlip = AddBlipForCoord(sCoords.x, sCoords.y, sCoords.z)
        SetBlipSprite(rBlip, 1)
        SetBlipColour(rBlip, 3)
        SetBlipRoute(rBlip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString("Return Point")
        EndTextCommandSetBlipName(rBlip)
        -- redundant notification removed

        Citizen.CreateThread(function()
            local returnZoneName = "delivery_return"
            while JobData.returning and JobData.inJob do
                local sleep = 1000
                local ped = PlayerPedId()
                local coords = GetEntityCoords(ped)
                if #(coords - sCoords) < 20.0 then
                    sleep = 0
                    if not Config.Target then
                        if Config.Markers then
                            DrawMarker(1, sCoords.x, sCoords.y, sCoords.z - 1.0, 0, 0, 0, 0, 0, 0, 5.0, 5.0, 1.0, 255, 255, 255, 100, false, true, 2, false, false, false, false)
                        end
                    end
                    
                if Config.Target then
                    if not targetZones[returnZoneName] then
                        AddTargetCircleZone(returnZoneName, sCoords, 5.0, {
                            label = _L("target_return_truck") or "Return Truck",
                            icon = "fas fa-undo",
                            onSelect = function()
                                local ped = PlayerPedId()
                                local isDriver = IsPedInVehicle(ped, vehicle, false) and GetPedInVehicleSeat(vehicle, -1) == ped
                                if isDriver then
                                    TriggerServerEvent("aty_jobpack:server:finishMission", Lobby.id)
                                    JobData.inJob = false
                                    JobData.returning = false
                                    if rBlip then RemoveBlip(rBlip) end
                                    RemoveTargetZone(returnZoneName)
                                else
                                    shared.Notify(_L("must_be_driver"), 'error')
                                end
                            end
                        })
                        targetZones[returnZoneName] = true
                    end
                end

                -- Also allow E-press interaction for better UX when in vehicle
                if #(coords - sCoords) < 5.0 then
                    local isDriver = IsPedInVehicle(ped, vehicle, false) and GetPedInVehicleSeat(vehicle, -1) == ped
                    
                    if isDriver then
                        modules.DrawText3D(sCoords.x, sCoords.y, sCoords.z + 0.5, _L("finish_mission"))
                        if IsControlJustPressed(0, 38) then
                            TriggerServerEvent("aty_jobpack:server:finishMission", Lobby.id)
                            JobData.inJob = false
                            JobData.returning = false
                            if rBlip then RemoveBlip(rBlip) end
                            if Config.Target and targetZones[returnZoneName] then
                                RemoveTargetZone(returnZoneName)
                                targetZones[returnZoneName] = nil
                            end
                        end
                    end
                end
                end
                Wait(sleep)
            end
            if targetZones[returnZoneName] then 
                RemoveTargetZone(returnZoneName) 
            end
        end)
    end
end)

RegisterNetEvent("aty_jobpack:delivery:reset", function()
    JobData.inJob = false
    JobData.returning = false
    CleanupDeliveryResources()
    vehicle = nil
    boxProps = {}
end)

RegisterNetEvent("aty_jobpack:client:delivery:tryPickUp", function(obj, nid, zoneName)
    local ped = PlayerPedId()
    if modules.TriggerCallback("aty_jobpack:server:tryTakePackage", {
        lobbyId = Lobby.id,
        netId = nid
    }) and EnsureControl(obj) then
        carrying = true
        carryingBoxData = { entity = obj, netId = nid }
        modules.PlayAnimationWithEntity(ped, "random@domestic", "pickup_low", 0, 1500)
        Wait(1000)
        AttachEntityToEntity(obj, ped, 42, 0.0401, 0.0492, 0.2810, 137.06, -77.75, -1.36, true, true, false, true, 1, true)
        modules.PlayAnimationWithEntity(ped, "anim@heists@box_carry@", "idle", 50, -1)
        StartCarryAnimLoop("anim@heists@box_carry@", "idle", function() return carrying end)
        RemoveTargetZone(zoneName)
    end
end)

RegisterNetEvent("aty_jobpack:client:delivery:loadPackage", function(obj, nid)
    local ped = PlayerPedId()
    if EnsureControl(obj) then
        TriggerServerEvent("aty_jobpack:server:reportJobAction", {
            lobbyId = Lobby.id,
            action = "LOAD_ITEM",
            netId = nid
        })
        DetachEntity(obj, true, true)
        DeleteEntity(obj)
        ClearPedTasks(ped)
        carrying = false
        if targetZones["delivery_load"] then
            RemoveTargetZone("delivery_load")
            targetZones["delivery_load"] = nil
        end
    end
end)

RegisterNetEvent("aty_jobpack:client:delivery:takeFromTruck", function()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local itemsTaken = Lobby.itemsTakenFromTruck or 0
    local itemsLoaded = Lobby.itemsLoaded or 0
    
    if Lobby.isCarrying and Lobby.isCarrying ~= GetPlayerServerId(PlayerId()) then
        shared.Notify(_L("someone_already_carrying") or "Someone is already carrying a package!", "error")
        return
    end

    if itemsTaken >= itemsLoaded then
        shared.Notify(_L("no_more_boxes") or "No more boxes in the truck!", "error")
        if targetZones["delivery_take"] then RemoveTargetZone("delivery_take"); targetZones["delivery_take"] = nil end
        return
    end

    if modules.TriggerCallback('aty_jobpack:server:tryTakePackage', Lobby.id) then
        local boxModel = GetHashKey("prop_cs_cardbox_01")
        modules.LoadModel(boxModel)
        cp = CreateObject(boxModel, coords.x, coords.y, coords.z, true, true, true)
        AttachEntityToEntity(cp, ped, 42, 0.0401, 0.0492, 0.2810, 137.06, -77.75, -1.36, true, true, false, true, 1, true)
        modules.PlayAnimationWithEntity(ped, "anim@heists@box_carry@", "idle", 50, -1)
        carrying = true
        StartCarryAnimLoop("anim@heists@box_carry@", "idle", function() return carrying end)
        
        -- Check again if truck is empty after our take
        itemsTaken = Lobby.itemsTakenFromTruck or 0
        if itemsTaken >= itemsLoaded then
            if targetZones["delivery_take"] then RemoveTargetZone("delivery_take"); targetZones["delivery_take"] = nil end
        end
    end
end)

RegisterNetEvent("aty_jobpack:client:delivery:returnToTruck", function()
    if not carrying then return end
    TriggerServerEvent("aty_jobpack:server:reportJobAction", { lobbyId = Lobby.id, action = "RETURN_TO_TRUCK" })
    if cp and DoesEntityExist(cp) then DeleteEntity(cp); cp = nil end
    carrying = false
    ClearPedTasks(PlayerPedId())
    Wait(500)
end)

AddEventHandler("onResourceStop", function(resource)
    if resource == GetCurrentResourceName() then
        if cp and DoesEntityExist(cp) then DeleteEntity(cp) end
        if carryingBoxData and carryingBoxData.entity and DoesEntityExist(carryingBoxData.entity) then DeleteEntity(carryingBoxData.entity) end
        ClearPedTasksImmediately(PlayerPedId())
    end
end)
