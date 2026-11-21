local modules = nil
local shared = nil

Citizen.CreateThread(function()
    while modules == nil or shared == nil do
        modules = exports["aty_lib"]:getModules()
        shared = exports['aty_lib']:getShared()
        Wait(500)
    end
end)

local targetZones = {}
local truckBlip = nil
local destinationBlip = nil
local returnBlip = nil
local truck = nil
local trailer = nil
local boxProps = {}
local carrying = false
local carryingBox = nil
local destinationCoords = nil

local function CleanupTruckerResources()
    if truckBlip and DoesBlipExist(truckBlip) and not JobData.returning then RemoveBlip(truckBlip) end
    if destinationBlip and DoesBlipExist(destinationBlip) then RemoveBlip(destinationBlip) end
    if returnBlip and DoesBlipExist(returnBlip) and not JobData.returning then RemoveBlip(returnBlip); returnBlip = nil end
    
    if not JobData.returning then
        truckBlip = nil
        destinationBlip = nil
        returnBlip = nil
        destinationCoords = nil

        if carryingBox and carryingBox.prop and DoesEntityExist(carryingBox.prop) then DeleteEntity(carryingBox.prop) end
        carrying = false
        carryingBox = nil
        
        SetWaypointOff()
        ClearGpsMultiRoute()
        ClearPedTasks(PlayerPedId())
        
        for k, v in pairs(targetZones) do
            RemoveTargetZone(k)
        end
        targetZones = {}

        if truck and DoesEntityExist(truck) and Config.Target then
            RemoveTargetEntity(truck, {"trucker_load", "trucker_take"})
        end
    end
end

function TruckJob(mission, lobby, isServerOwner)
    if not lobby or not lobby.started then
        JobData.inJob = false
        return
    end

    CleanupTruckerResources()
    truck = nil
    trailer = nil
    boxProps = {}
    
    if mission and next(mission) == nil then return false end

    -- Wait for vehicle and initial entities
    local waitEntities = 0
    while (truck == nil) and waitEntities < 20 do
        Wait(1000)
        waitEntities = waitEntities + 1
        
        local s = modules.TriggerCallback('aty_jobpack:server:getLobbyState', lobby.id)
        if s and s.entities then
            if s.entities.vehicleNetId and not truck then
                if NetworkDoesNetworkIdExist(s.entities.vehicleNetId) then
                    truck = NetToVeh(s.entities.vehicleNetId)
                    if DoesEntityExist(truck) then 
                        shared.SetFuel(truck, 100.0)
                        shared.KeyExport(truck, GetVehicleNumberPlateText(truck))
                    end
                end
            end
            if s.entities.trailerNetId and not trailer then
                if NetworkDoesNetworkIdExist(s.entities.trailerNetId) then
                    trailer = NetToVeh(s.entities.trailerNetId)
                end
            end
            if s.entities.boxesNetIds and #boxProps == 0 then
                for _, nid in ipairs(s.entities.boxesNetIds) do
                    if NetworkDoesNetworkIdExist(nid) then
                        local obj = NetToObj(nid)
                        if DoesEntityExist(obj) then
                            table.insert(boxProps, { prop = obj, netId = nid })
                        end
                    end
                end
            end
        end
    end

    if truck == nil then
        shared.Notify(_L("cannot_find_truck"), 'error')
        JobData.inJob = false
        return
    end

    JobData.inJob = true
    truckBlip = AddBlipForEntity(truck)
    SetBlipSprite(truckBlip, 67)
    SetBlipColour(truckBlip, 3)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Mission Truck")
    EndTextCommandSetBlipName(truckBlip)

    if Config.Target and truck and DoesEntityExist(truck) then
        AddTargetEntity(truck, {
            {
                name = "trucker_load",
                label = _L("target_load_box") or "Load Box",
                icon = "fas fa-truck-loading",
                distance = 15.0,
                onSelect = function()
                    if carrying then
                        if Lobby.phase == "LOADING" and carryingBox and carryingBox.prop then
                            TriggerEvent("aty_jobpack:client:trucker:loadPackage", carryingBox.prop, NetworkGetNetworkIdFromEntity(carryingBox.prop))
                        elseif Lobby.phase == "DELIVERING" then
                            TriggerEvent("aty_jobpack:client:trucker:returnToTruck")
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
                name = "trucker_take",
                label = _L("target_take_box") or "Take Box",
                icon = "fas fa-box",
                distance = 15.0,
                onSelect = function()
                    if not carrying then
                        TriggerEvent("aty_jobpack:client:trucker:takeFromTruck")
                    else
                        shared.Notify(_L("already_carrying_box") or "You are already carrying a box!", "error")
                    end
                end,
                canInteract = function()
                    if Lobby.isCarrying and Lobby.isCarrying ~= GetPlayerServerId(PlayerId()) then return false end
                    local itemsTaken = Lobby.itemsTakenFromTruck or 0
                    local itemsLoaded = Lobby.itemsLoaded or 0
                    return Lobby.phase == "DELIVERING" and (itemsTaken < itemsLoaded) and not IsPedInAnyVehicle(PlayerPedId(), true)
                end
            }
        })
    end

    carrying = false 
    carryingBox = nil
    
    local lastPhase = nil
    local trailerReported = false

    -- Main state-driven loop
    while JobData.inJob do
        local sleep = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        local phase = Lobby.phase

        -- Phase Transition Handling
        if phase ~= lastPhase then
            if lastPhase == "DELIVERING" and destinationBlip then RemoveBlip(destinationBlip); destinationBlip = nil end
            -- Clear all interaction zones on phase change
            for k, _ in pairs(targetZones) do
                RemoveTargetZone(k)
                targetZones[k] = nil
            end
            lastPhase = phase
        end
        
        if Lobby.phase == "LOADING" then
            if not mission.trailer then
                -- BOX LOADING LOGIC
                if not carrying then
                    local closestBox = nil
                    local minDist = 2.0
                    local currentBoxes = (Lobby.jobEntities and Lobby.jobEntities.boxesNetIds) or {}
                    
                    for _, v in pairs(boxProps) do
                        if DoesEntityExist(v.prop) then
                            local netId = v.netId
                            local isAvailable = false
                            for _, nid in ipairs(currentBoxes) do
                                if nid == netId then isAvailable = true; break end
                            end
                            
                            local zoneName = "trucker_box_" .. netId
                            if not isAvailable then
                                if targetZones[zoneName] then
                                    RemoveTargetZone(zoneName)
                                    targetZones[zoneName] = nil
                                end
                            else
                                local bCoords = GetEntityCoords(v.prop)
                                local dist = #(coords - bCoords)
                                
                                if dist < 20.0 then
                                    sleep = 0
                                    if Config.Markers then
                                        DrawMarker(2, bCoords.x, bCoords.y, bCoords.z + 0.5, 0, 0, 0, 0, 180.0, 0, 0.4, 0.4, 0.4, 105, 255, 236, 200, true, true, 2, false, false, false, false)
                                    end
                                    
                                    if Config.Target and not targetZones[zoneName] then
                                        AddTargetCircleZone(zoneName, bCoords, 2.0, {
                                            label = _L("target_pick_up_box") or "Pick up Box",
                                            icon = "fas fa-box",
                                            onSelect = function()
                                                TriggerEvent("aty_jobpack:client:trucker:tryPickUp", v.prop, netId, zoneName)
                                            end,
                                            canInteract = function() 
                                                if Lobby.isCarrying and Lobby.isCarrying ~= GetPlayerServerId(PlayerId()) then return false end
                                                return not carrying and Lobby.phase == "LOADING" 
                                            end,
                                            distance = 4.0
                                        })
                                        targetZones[zoneName] = true
                                    end
                                end

                                if dist < minDist then minDist = dist; closestBox = v end
                            end
                        end
                    end

                    if closestBox and not Config.Target and not IsPedInAnyVehicle(ped, true) then
                        if not (Lobby.isCarrying and Lobby.isCarrying ~= GetPlayerServerId(PlayerId())) then
                            local bCoords = GetEntityCoords(closestBox.prop)
                            sleep = 0
                            modules.DrawText3D(bCoords.x, bCoords.y, bCoords.z, _L("pick_up_box"))
                            if IsControlJustPressed(0, 38) then
                                TriggerEvent("aty_jobpack:client:trucker:tryPickUp", closestBox.prop, closestBox.netId, "trucker_box_" .. closestBox.netId)
                            end
                        end
                    end
                else
                    -- CARRYING TO TRUCK
                    local trunkCoords = GetWorldPositionOfEntityBone(truck, GetEntityBoneIndexByName(truck, "platelight"))
                    local dist = #(coords - trunkCoords)
                    if not Config.Target then
                        if dist < 20.0 then
                            sleep = 0
                            if Config.Markers then
                                DrawMarker(1, trunkCoords.x, trunkCoords.y, trunkCoords.z - 0.95, 0, 0, 0, 0, 0, 0, 2.5, 2.5, 1.0, 105, 255, 236, 200, false, false, 2, false, false, false, false)
                            end
                            if dist < 2.0 then
                                modules.DrawText3D(trunkCoords.x, trunkCoords.y, trunkCoords.z, _L("load_box"))
                                if IsControlJustPressed(0, 38) then
                                    TriggerEvent("aty_jobpack:client:trucker:loadPackage", carryingBox.prop, NetworkGetNetworkIdFromEntity(carryingBox.prop))
                                end
                            end
                        end
                    else
                        if Config.Markers and dist < 20.0 then
                            sleep = 0
                            DrawMarker(1, trunkCoords.x, trunkCoords.y, trunkCoords.z - 0.95, 0, 0, 0, 0, 0, 0, 2.5, 2.5, 1.0, 105, 255, 236, 200, false, false, 2, false, false, false, false)
                        end
                    end
                end
            else
                -- TRAILER ATTACH LOGIC
                if IsVehicleAttachedToTrailer(truck) then
                    sleep = 2000
                    if not trailerReported then
                        trailerReported = true
                        TriggerServerEvent("aty_jobpack:server:reportJobAction", { lobbyId = Lobby.id, action = "LOAD_ITEM" })
                    end
                else
                    local trailerCoords = GetEntityCoords(trailer)
                    local dist = #(coords - trailerCoords)
                    if dist < 20.0 then
                        sleep = 0
                        if Config.Markers then
                            DrawMarker(2, trailerCoords.x, trailerCoords.y, trailerCoords.z + 2.0, 0, 0, 0, 0, 180.0, 0, 1.0, 1.0, 1.0, 105, 255, 236, 200, true, true, 2, false, false, false, false)
                        end
                        if dist < 5.0 then
                            if Config.Target and not targetZones["trucker_attach"] then
                                AddTargetCircleZone("trucker_attach", trailerCoords, 4.0, {
                                    label = _L("target_attach_trailer") or "Attach Trailer", icon = "fas fa-link",
                                    onSelect = function() shared.Notify(_L("align_trailer") or "Align the trailer", "info") end,
                                    canInteract = function() return not IsVehicleAttachedToTrailer(truck) end
                                })
                                targetZones["trucker_attach"] = true
                            elseif not Config.Target then
                                modules.DrawText3D(trailerCoords.x, trailerCoords.y, trailerCoords.z + 1.0, _L("attach_trailer"))
                            end
                        end
                    end
                end
            end

        elseif Lobby.phase == "DELIVERING" then
            if not destinationBlip then
                local destIndex = (Lobby.missionData and Lobby.missionData.destinationIndex) or 1
                local destination = Config.Trucker.Destinations[destIndex]
                local dCoords = vector3(destination.x, destination.y, destination.z)
                destinationBlip = AddBlipForCoord(dCoords.x, dCoords.y, dCoords.z)
                SetBlipSprite(destinationBlip, 1); SetBlipColour(destinationBlip, 3); SetBlipRoute(destinationBlip, true)
                BeginTextCommandSetBlipName("STRING"); AddTextComponentString("Delivery Point"); EndTextCommandSetBlipName(destinationBlip)
                destinationCoords = dCoords -- Cache locally
            end

            local dist = #(coords - destinationCoords)
            if dist < 50.0 then
                sleep = 0
                if Config.Markers then
                    DrawMarker(1, destinationCoords.x, destinationCoords.y, destinationCoords.z - 0.95, 0, 0, 0, 0, 0, 0, 1.5, 1.5, 1.0, 105, 255, 236, 100, false, true, 2, false, false, false, false)
                end
                
                if mission.trailer then
                    if dist < 15.0 and trailer ~= nil then
                        local tCoords = GetEntityCoords(trailer)
                        if #(tCoords - destinationCoords) < 10.0 then
                            if Config.Target and not targetZones["trucker_deliver_trailer"] then
                                AddTargetCircleZone("trucker_deliver_trailer", destinationCoords, 5.0, {
                                    label = _L("target_deliver_cargo") or "Deliver Cargo", icon = "fas fa-check-double",
                                    onSelect = function()
                                        TriggerServerEvent("aty_jobpack:server:reportJobAction", { lobbyId = lobby.id, action = "DELIVER_ITEM" })
                                        DetachVehicleFromTrailer(truck); DeleteEntity(trailer); trailer = nil; RemoveTargetZone("trucker_deliver_trailer"); targetZones["trucker_deliver_trailer"] = nil
                                    end,
                                    distance = 5.0
                                })
                                targetZones["trucker_deliver_trailer"] = true
                            elseif not Config.Target then
                                modules.DrawText3D(destinationCoords.x, destinationCoords.y, destinationCoords.z + 0.5, _L("deliver_cargo"))
                                if IsControlJustPressed(0, 38) then
                                    TriggerServerEvent("aty_jobpack:server:reportJobAction", { lobbyId = lobby.id, action = "DELIVER_ITEM" })
                                    DetachVehicleFromTrailer(truck); DeleteEntity(trailer); trailer = nil; Wait(1000)
                                end
                            end
                        end
                    end
                else
                    -- DELIVER PACKAGE FROM TRUCK
                    if not carrying then
                        local trunkCoords = GetWorldPositionOfEntityBone(truck, GetEntityBoneIndexByName(truck, "platelight"))
                        local itemsTaken = Lobby.itemsTakenFromTruck or 0
                        local itemsLoaded = Lobby.itemsLoaded or 0
                        
                        if itemsTaken < itemsLoaded and #(coords - trunkCoords) < 3.0 and not IsPedInAnyVehicle(ped, true) then
                            sleep = 0
                            if Config.Markers then
                                DrawMarker(2, trunkCoords.x, trunkCoords.y, trunkCoords.z + 1.0, 0, 0, 0, 0, 180.0, 0, 0.5, 0.5, 0.5, 105, 255, 236, 200, true, true, 2, false, false, false, false)
                            end
                            
                            if not Config.Target then
                                modules.DrawText3D(trunkCoords.x, trunkCoords.y, trunkCoords.z, _L("take_box"))
                                if IsControlJustPressed(0, 38) then TriggerEvent("aty_jobpack:client:trucker:takeFromTruck") end
                            end
                        end
                    else
                        -- DROP AT HOUSE
                        if dist < 3.0 then
                            sleep = 0
                            if Config.Target and not targetZones["trucker_drop"] then
                                AddTargetCircleZone("trucker_drop", destinationCoords, 2.0, {
                                    label = _L("target_deliver_package") or "Deliver Package", icon = "fas fa-hand-holding",
                                    onSelect = function()
                                        TriggerServerEvent("aty_jobpack:server:reportJobAction", { lobbyId = lobby.id, action = "DELIVER_ITEM" }); DeleteEntity(carryingBox.prop); carryingBox = nil; carrying = false; ClearPedTasks(PlayerPedId()); RemoveTargetZone("trucker_drop"); targetZones["trucker_drop"] = nil
                                    end,
                                    canInteract = function() 
                                        if Lobby.isCarrying and Lobby.isCarrying ~= GetPlayerServerId(PlayerId()) then return false end
                                        return carrying and Lobby.phase == "DELIVERING" 
                                    end,
                                    distance = 2.0
                                })
                                targetZones["trucker_drop"] = true
                            elseif not Config.Target then
                                modules.DrawText3D(destinationCoords.x, destinationCoords.y, destinationCoords.z + 0.5, _L("deliver_package"))
                                if IsControlJustPressed(0, 38) then
                                    modules.PlayAnimationWithEntity(ped, "random@domestic", "pickup_low", 0, 1200); Wait(800)
                                    TriggerServerEvent("aty_jobpack:server:reportJobAction", { lobbyId = lobby.id, action = "DELIVER_ITEM" }); DeleteEntity(carryingBox.prop); carryingBox = nil; carrying = false; Wait(500)
                                    ClearPedTasks(PlayerPedId())
                                end
                            end
                        end
                    end
                end
            end
        elseif Lobby.phase == "COMPLETING" then
            -- Returning phase
            sleep = 2000
        end

        Wait(sleep)
    end

    CleanupTruckerResources()
end

RegisterNetEvent("aty_jobpack:client:trucker:startReturning", function(spawnCoords)
    if JobData.returning then return end
    JobData.returning = true
    if spawnCoords then
        local sCoords = vector3(spawnCoords.x, spawnCoords.y, spawnCoords.z)
        returnBlip = AddBlipForCoord(sCoords.x, sCoords.y, sCoords.z); SetBlipSprite(returnBlip, 1); SetBlipColour(returnBlip, 3); SetBlipRoute(returnBlip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString("Return Point")
        EndTextCommandSetBlipName(returnBlip)
        
        Citizen.CreateThread(function()
            while JobData.returning and JobData.inJob do
                local sleep = 1000
                local ped = PlayerPedId()
                local coords = GetEntityCoords(ped)
                
                if #(coords - sCoords) < 5.0 then
                    sleep = 0
                    if Config.Markers then
                        DrawMarker(1, sCoords.x, sCoords.y, sCoords.z - 0.95, 0, 0, 0, 0, 0, 0, 5.0, 5.0, 1.0, 255, 255, 255, 100, false, true, 2, false, false, false, false)
                    end
                    
                    local isDriver = IsPedInVehicle(ped, truck, false) and GetPedInVehicleSeat(truck, -1) == ped
                    
                    if isDriver then
                        modules.DrawText3D(sCoords.x, sCoords.y, sCoords.z, _L("finish_mission"))
                        
                        if IsControlJustPressed(0, 38) then
                            TriggerServerEvent("aty_jobpack:server:finishMission", Lobby.id); JobData.inJob = false; JobData.returning = false
                            if returnBlip then RemoveBlip(returnBlip) end
                            if Config.Target and targetZones["trucker_return"] then
                                RemoveTargetZone("trucker_return"); targetZones["trucker_return"] = nil
                            end
                        end
                        
                        -- Target Fallback
                        if Config.Target and not targetZones["trucker_return"] then
                            AddTargetCircleZone("trucker_return", sCoords, 5.0, {
                                label = _L("target_return_truck") or "Return Truck", icon = "fas fa-undo",
                                onSelect = function()
                                    if IsPedInVehicle(PlayerPedId(), truck, false) and GetPedInVehicleSeat(truck, -1) == PlayerPedId() then
                                        TriggerServerEvent("aty_jobpack:server:finishMission", Lobby.id); JobData.inJob = false; JobData.returning = false
                                        if returnBlip then RemoveBlip(returnBlip) end; RemoveTargetZone("trucker_return"); targetZones["trucker_return"] = nil
                                    else shared.Notify(_L("must_be_driver"), 'error') end
                                end
                            }); targetZones["trucker_return"] = true
                        end
                    end
                end

                Wait(sleep)
            end
        end)
    end
end)

RegisterNetEvent("aty_jobpack:trucker:reset", function()
    JobData.inJob = false
    JobData.returning = false
    CleanupTruckerResources()
    truck = nil
    trailer = nil
    boxProps = {}
end)

RegisterNetEvent("aty_jobpack:client:trucker:tryPickUp", function(obj, nid, zoneName)
    local ped = PlayerPedId()
    if modules.TriggerCallback("aty_jobpack:server:tryTakePackage", { lobbyId = Lobby.id, netId = nid }) and EnsureControl(obj) then
        carrying = true; carryingBox = { prop = obj }; modules.PlayAnimationWithEntity(ped, "random@domestic", "pickup_low", 0, 1500); Wait(1000)
        AttachEntityToEntity(obj, ped, 42, 0.0401, 0.0492, 0.2810, 137.06, -77.75, -1.36, true, true, false, true, 1, true)
        modules.PlayAnimationWithEntity(ped, "anim@heists@box_carry@", "idle", 50, -1); RemoveTargetZone(zoneName)
        StartCarryAnimLoop("anim@heists@box_carry@", "idle", function() return carrying end)
    end
end)

RegisterNetEvent("aty_jobpack:client:trucker:loadPackage", function(obj, nid)
    local ped = PlayerPedId()
    if EnsureControl(obj) then
        TriggerServerEvent("aty_jobpack:server:reportJobAction", { lobbyId = Lobby.id, action = "LOAD_ITEM", netId = nid })
        DetachEntity(obj, true, true)
        DeleteEntity(obj); ClearPedTasks(ped); carrying = false; carryingBox = nil
        if targetZones["trucker_load"] then RemoveTargetZone("trucker_load"); targetZones["trucker_load"] = nil end
    end
end)

RegisterNetEvent("aty_jobpack:client:trucker:takeFromTruck", function()
    local ped = PlayerPedId(); local coords = GetEntityCoords(ped)
    local itemsTaken = Lobby.itemsTakenFromTruck or 0
    local itemsLoaded = Lobby.itemsLoaded or 0
    
    if Lobby.isCarrying and Lobby.isCarrying ~= GetPlayerServerId(PlayerId()) then
        shared.Notify(_L("someone_already_carrying") or "Someone is already carrying a package!", "error")
        return
    end

    if itemsTaken >= itemsLoaded then
        shared.Notify(_L("no_more_boxes") or "No more boxes in the truck!", "error")
        if targetZones["trucker_take"] then RemoveTargetZone("trucker_take"); targetZones["trucker_take"] = nil end
        return
    end

    if modules.TriggerCallback('aty_jobpack:server:tryTakePackage', Lobby.id) then
        carrying = true; local boxModel = GetHashKey("prop_cs_cardbox_01"); modules.LoadModel(boxModel)
        local spawnedBox = CreateObject(boxModel, coords.x, coords.y, coords.z, true, true, true); carryingBox = { prop = spawnedBox }
        AttachEntityToEntity(spawnedBox, ped, 42, 0.0401, 0.0492, 0.2810, 137.06, -77.75, -1.36, true, true, false, true, 1, true)
        modules.PlayAnimationWithEntity(ped, "anim@heists@box_carry@", "idle", 50, -1)
        StartCarryAnimLoop("anim@heists@box_carry@", "idle", function() return carrying end)
        
        -- Check again if truck is empty after our take
        itemsTaken = Lobby.itemsTakenFromTruck or 0
        if itemsTaken >= itemsLoaded then
            if targetZones["trucker_take"] then RemoveTargetZone("trucker_take"); targetZones["trucker_take"] = nil end
        end
    end
end)

RegisterNetEvent("aty_jobpack:client:trucker:returnToTruck", function()
    if not carrying then return end
    TriggerServerEvent("aty_jobpack:server:reportJobAction", { lobbyId = Lobby.id, action = "RETURN_TO_TRUCK" })
    if carryingBox and carryingBox.prop and DoesEntityExist(carryingBox.prop) then DeleteEntity(carryingBox.prop); carryingBox = nil end
    carrying = false
    ClearPedTasks(PlayerPedId())
    Wait(500)
end)

AddEventHandler("onResourceStop", function(resource)
    if resource == GetCurrentResourceName() then
        if carryingBox and carryingBox.prop and DoesEntityExist(carryingBox.prop) then DeleteEntity(carryingBox.prop) end
        ClearPedTasksImmediately(PlayerPedId())
    end
end)