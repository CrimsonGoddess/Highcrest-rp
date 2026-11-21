local modules = nil
local shared = nil

Citizen.CreateThread(function()
    while modules == nil or shared == nil do
        modules = exports["aty_lib"]:getModules()
        shared = exports['aty_lib']:getShared()
        Wait(500)
    end
end)

JobData = JobData or {}
local isMinigameActive = false
local electricTruck = nil
local returnBlip = nil
local targetZones = {}
local spawnCoords = nil
local minigameResult = nil
local minigameShocked = false

-- Repair data from server (coordinate-based)
local repairData = nil

-- Blip system - NO periodic updates needed
local repairBlips = {}

local function ClearRepairBlips()
    for i, blip in pairs(repairBlips) do
        if DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
    end
    repairBlips = {}
end

local function ClearRepairData()
    repairData = nil
end

local function CleanupElectricianResources()
    if electricTruck and DoesEntityExist(electricTruck) then 
        local b = GetBlipFromEntity(electricTruck)
        if DoesBlipExist(b) and not JobData.returning then RemoveBlip(b) end
    end
    if returnBlip and DoesBlipExist(returnBlip) and not JobData.returning then RemoveBlip(returnBlip); returnBlip = nil end
    if not JobData.returning then ClearRepairBlips() end
    
    if not JobData.returning then
        electricTruck = nil
        returnBlip = nil
        isMinigameActive = false
        minigameResult = nil
        
        SetNuiFocus(false, false)
        SendNUIMessage({ action = "closeWiringMinigame" })
        
        SetWaypointOff()
        ClearGpsMultiRoute()
        ClearPedTasks(PlayerPedId())
        
        for k, v in pairs(targetZones or {}) do
            RemoveTargetZone(k)
        end
        targetZones = {}
    end
end

-- Create blips from repairData coordinates (called ONCE at mission start)
local function CreateRepairBlips()
    if not repairData or not repairData.selectedPoints then
        return
    end
    
    ClearRepairBlips()
    
    local firstBlipSet = false
    
    for i, point in ipairs(repairData.selectedPoints) do
        if not point.repaired then
            local coords = point.coords
            local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
            SetBlipSprite(blip, 354) -- Lightning bolt
            SetBlipColour(blip, 5) -- Yellow
            SetBlipScale(blip, 1.0)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString("Repair Point")
            EndTextCommandSetBlipName(blip)
            
            if not firstBlipSet then
                SetBlipRoute(blip, true)
                SetBlipRouteColour(blip, 5) -- Yellow route
                firstBlipSet = true
            end
            
            repairBlips[i] = blip
        end
    end
end

-- Remove a single blip when point is repaired
local function RemoveRepairBlip(pointIndex)
    if repairBlips[pointIndex] and DoesBlipExist(repairBlips[pointIndex]) then
        RemoveBlip(repairBlips[pointIndex])
        repairBlips[pointIndex] = nil
    end
end

local function StopRepairBlipThread()
    ClearRepairBlips()
    ClearRepairData()
end

-- Get closest unrepaired point from repairData (Coordinates only)
local function GetClosestRepairPoint()
    if not repairData or not repairData.selectedPoints then
        return nil, 9999, nil
    end
    
    local ped = PlayerPedId()
    local playerCoords = GetEntityCoords(ped)
    local closestPoint = nil
    local closestDist = 9999
    local closestIndex = nil
    
    for i, point in ipairs(repairData.selectedPoints) do
        if not point.repaired then
            local pCoords = point.coords
            -- Ensure vector3
            local targetCoords = vector3(pCoords.x, pCoords.y, pCoords.z)
            local dist = #(playerCoords - targetCoords)
            
            if dist < closestDist then
                closestDist = dist
                closestPoint = point
                closestIndex = i
            end
        end
    end
    
    return closestPoint, closestDist, closestIndex
end

function ElectricianJob(mission, lobby, isServerOwner)
    local currentLobby = lobby or Lobby
    if not currentLobby or not currentLobby.started then
        JobData.inJob = false
        return
    end
    
    if not JobData.returning then
        CleanupElectricianResources()
    end
    
    JobData.inJob = true
    electricTruck = nil
    repairData = nil
    local lastPhase = nil

    -- Wait for vehicle and data
    local waitEntities = 0
    while (not currentLobby.jobEntities or not currentLobby.jobEntities.vehicleNetId or not currentLobby.jobEntities.repairData) and waitEntities < 20 do 
        Wait(500)
        waitEntities = waitEntities + 1
        currentLobby = Lobby
        if not currentLobby.jobEntities then
            local s = modules.TriggerCallback('aty_jobpack:server:getLobbyState', currentLobby.id or Lobby.id)
            if s and s.entities then
                currentLobby.jobEntities = s.entities
                Lobby.jobEntities = s.entities
            end
        end
    end

    if not currentLobby.jobEntities then
        shared.Notify(_L("electrician_job_failed_to_initialize"), "error")
        JobData.inJob = false
        return
    end

    local truckNetId = currentLobby.jobEntities.vehicleNetId
    if NetworkDoesNetworkIdExist(truckNetId) then
        electricTruck = NetToVeh(truckNetId)
    end

    if electricTruck and DoesEntityExist(electricTruck) then
        local blip = AddBlipForEntity(electricTruck)
        SetBlipSprite(blip, 318); SetBlipColour(blip, 5); SetBlipScale(blip, 1.0)
        BeginTextCommandSetBlipName("STRING"); AddTextComponentString(_L("electrician_truck_blip")); EndTextCommandSetBlipName(blip)
    end

    spawnCoords = currentLobby.jobEntities.spawnCoords
    repairData = currentLobby.jobEntities.repairData
    if electricTruck and DoesEntityExist(electricTruck) then
        shared.KeyExport(electricTruck, GetVehicleNumberPlateText(electricTruck))
        shared.SetFuel(electricTruck, 100.0)
    end

    shared.Notify(_L("electrician_job_started"), 'success')
    SendNUIMessage({ action = "updateProgress", progress = { visible = true, label = "REPAIRS", current = currentLobby.itemsDelivered or 0, max = repairData.spawnedAmount or 5 } })

    local isBusy = false
    CreateRepairBlips()
    local lastPhase = nil

    while JobData.inJob do
        local sleep = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        local phase = Lobby.phase

        -- Phase Transition Handling
        if phase ~= lastPhase then
            if phase == "COMPLETING" then
                ClearRepairBlips()
            end
            
            -- Clear all interaction zones on phase change
            for k, _ in pairs(targetZones or {}) do
                RemoveTargetZone(k)
            end
            targetZones = {}
            lastPhase = phase
        end

        if not JobData.returning then
            -- REPAIR LOGIC
            local currentRepairData = Lobby.jobEntities and Lobby.jobEntities.repairData
            if not currentRepairData then break end

            for i, point in ipairs(currentRepairData.selectedPoints) do
                local pCoords = vector3(point.coords.x, point.coords.y, point.coords.z)
                local dist = #(coords - pCoords)
                local zoneName = "electrician_repair_" .. i

                if not point.repaired then
                    if dist < 20.0 then
                        sleep = 0
                        -- Standardized Yellow Marker
                        if Config.Markers then
                            DrawMarker(0, pCoords.x, pCoords.y, pCoords.z + 1.5, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 255, 255, 0, 200, true, true, 2, false, false, false, false)
                            DrawMarker(1, pCoords.x, pCoords.y, pCoords.z - 1.0, 0, 0, 0, 0, 0, 0, 2.0, 2.0, 1.0, 255, 255, 0, 150, false, false, 2, false, false, false, false)
                        end

                        if Config.Target and not targetZones[zoneName] then
                            AddTargetCircleZone(zoneName, pCoords, 2.0, {
                                label = _L("target_repair") or "Repair", icon = "fas fa-bolt",
                                onSelect = function()
                                    if isBusy or isMinigameActive then return end
                                    if IsPedInAnyVehicle(PlayerPedId(), true) then shared.Notify(_L("exit_vehicle_to_repair"), 'error'); return end
                                    
                                    isBusy = true
                                    Citizen.CreateThread(function()
                                        local locked = modules.TriggerCallback("aty_jobpack:server:lockPoint", { lobbyId = Lobby.id, jobType = "electrician", pointIndex = i })
                                        if not locked then shared.Notify(_L("point_busy"), 'error'); isBusy = false; return end

                                        minigameResult = nil; minigameShocked = false; isMinigameActive = true
                                        SetNuiFocus(true, true); SendNUIMessage({ action = "openWiringMinigame" })
                                        
                                        local timeout = 60000
                                        while minigameResult == nil and timeout > 0 and isMinigameActive do Wait(100); timeout = timeout - 100 end
                                        
                                        SetNuiFocus(false, false); SendNUIMessage({ action = "closeWiringMinigame" })
                                        if minigameResult == true then
                                            TriggerServerEvent("aty_jobpack:server:reportJobAction", { lobbyId = Lobby.id, action = "REPAIR_ELECTRIC", pointIndex = i })
                                        else
                                            TriggerServerEvent("aty_jobpack:server:unlockPoint", { lobbyId = Lobby.id, jobType = "electrician", pointIndex = i })
                                            if minigameResult == false then 
                                                local p = PlayerPedId(); SetEntityHealth(p, GetEntityHealth(p) - 15); shared.Notify(_L("electric_shock"), 'error') 
                                            end
                                        end
                                        isMinigameActive = false; isBusy = false
                                    end)
                                end,
                                canInteract = function() return not currentRepairData.selectedPoints[i].repaired end,
                                distance = 4.0
                            })
                            targetZones[zoneName] = true
                        elseif not Config.Target and dist < 2.5 then
                            modules.DrawText3D(pCoords.x, pCoords.y, pCoords.z + 0.5, _L("repair"))
                            if IsControlJustPressed(0, 38) and not isBusy then
                                if isMinigameActive then return end
                                if IsPedInAnyVehicle(PlayerPedId(), true) then shared.Notify(_L("exit_vehicle_to_repair"), 'error'); return end
                                
                                isBusy = true
                                Citizen.CreateThread(function()
                                    local locked = modules.TriggerCallback("aty_jobpack:server:lockPoint", { lobbyId = Lobby.id, jobType = "electrician", pointIndex = i })
                                    if not locked then shared.Notify(_L("point_busy"), 'error'); isBusy = false; return end

                                    minigameResult = nil; minigameShocked = false; isMinigameActive = true
                                    SetNuiFocus(true, true); SendNUIMessage({ action = "openWiringMinigame" })
                                    
                                    local timeout = 60000
                                    while minigameResult == nil and timeout > 0 and isMinigameActive do Wait(100); timeout = timeout - 100 end
                                    
                                    SetNuiFocus(false, false); SendNUIMessage({ action = "closeWiringMinigame" })
                                    if minigameResult == true then
                                        TriggerServerEvent("aty_jobpack:server:reportJobAction", { lobbyId = Lobby.id, action = "REPAIR_ELECTRIC", pointIndex = i })
                                    else
                                        TriggerServerEvent("aty_jobpack:server:unlockPoint", { lobbyId = Lobby.id, jobType = "electrician", pointIndex = i })
                                        if minigameShocked then
                                            local p = PlayerPedId(); SetEntityHealth(p, GetEntityHealth(p) - 15); shared.Notify(_L("electric_shock"), 'error')
                                        end
                                    end
                                    isMinigameActive = false; isBusy = false
                                end)
                            end
                        end
                    end
                else
                    if targetZones[zoneName] then RemoveTargetZone(zoneName); targetZones[zoneName] = nil end
                    RemoveRepairBlip(i)
                end
            end
        else
            -- Returning phase
            sleep = 2000
        end

        Wait(sleep)
    end

    CleanupElectricianResources()
end

RegisterNetEvent("aty_jobpack:electrician:reset", function()
    JobData.inJob = false
    JobData.returning = false
    CleanupElectricianResources()
end)

RegisterNetEvent("aty_jobpack:client:electrician:startReturning", function(serverSpawnCoords)
    Citizen.CreateThread(function()
        JobData.returning = true
        
        if serverSpawnCoords then
            spawnCoords = serverSpawnCoords
        end

        if spawnCoords then
            if returnBlip then RemoveBlip(returnBlip) end
            returnBlip = AddBlipForCoord(spawnCoords.x, spawnCoords.y, spawnCoords.z)
            SetBlipSprite(returnBlip, 1)
            SetBlipColour(returnBlip, 1) -- Red for return point
            SetBlipRoute(returnBlip, true)
            SetBlipRouteColour(returnBlip, 1)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString("Return Point")
            EndTextCommandSetBlipName(returnBlip)
        end
        
        if Config.Target then
            local returnZoneName = "electrician_return_zone"
            local returnDone = false
            
            AddTargetCircleZone(returnZoneName, vector3(spawnCoords.x, spawnCoords.y, spawnCoords.z), 5.0, {
                distance = 5.0,
                icon = "fas fa-check",
                label = _L("target_return_vehicle") or "Return Vehicle",
                onSelect = function()
                    local ped = PlayerPedId()
                    if electricTruck and DoesEntityExist(electricTruck) then
                        local truckDist = #(GetEntityCoords(electricTruck) - vector3(spawnCoords.x, spawnCoords.y, spawnCoords.z))
                        
                        if truckDist < 15.0 then
                            DeleteVehicle(electricTruck)
                            electricTruck = nil
                            
                            modules.TriggerCallback("missionFinished", nil, 0)
                            JobData.returning = false
                            returnDone = true
                            if returnBlip then RemoveBlip(returnBlip) end
                            shared.Notify(_L("vehicle_returned"), "success")
                        else
                            shared.Notify(_L("bring_truck_closer"), 'error')
                        end
                    else
                        modules.TriggerCallback("missionFinished", nil, 0)
                        JobData.returning = false
                        returnDone = true
                        if returnBlip then RemoveBlip(returnBlip) end
                        shared.Notify(_L("vehicle_returned"), "success")
                    end
                end,
                canInteract = function()
                    local ped = PlayerPedId()
                    return electricTruck and DoesEntityExist(electricTruck) and IsPedInVehicle(ped, electricTruck, false) and GetPedInVehicleSeat(electricTruck, -1) == ped
                end
            })
            
            -- Also allow E-press interaction for better UX when in vehicle
            while JobData.returning and not returnDone do
                local sleep = 500
                local ped = PlayerPedId()
                local playerDist = #(vector3(spawnCoords.x, spawnCoords.y, spawnCoords.z) - GetEntityCoords(ped))
                
                if playerDist < 5.0 then
                    local isDriver = electricTruck and DoesEntityExist(electricTruck) and IsPedInVehicle(ped, electricTruck, false) and GetPedInVehicleSeat(electricTruck, -1) == ped
                    
                    if isDriver then
                        sleep = 0
                        modules.DrawText3D(spawnCoords.x, spawnCoords.y, spawnCoords.z + 1.0, _L("finish_mission"))
                        
                        if IsControlJustPressed(0, 38) then
                            DeleteVehicle(electricTruck)
                            electricTruck = nil
                            modules.TriggerCallback("missionFinished", nil, 0)
                            JobData.returning = false
                            returnDone = true
                            if returnBlip then RemoveBlip(returnBlip) end
                            shared.Notify(_L("vehicle_returned"), "success")
                        end
                    end
                end
                Wait(sleep)
            end
            RemoveTargetZone(returnZoneName)
        else
            while JobData.returning do
                local sleep = 500
                local ped = PlayerPedId()
                
                if not electricTruck or not DoesEntityExist(electricTruck) or not spawnCoords then
                    JobData.returning = false
                    shared.Notify(_L("cannot_find_truck"), 'error')
                    break
                end
                
                local truckCoords = GetEntityCoords(electricTruck)
                local truckDist = #(vector3(spawnCoords.x, spawnCoords.y, spawnCoords.z) - truckCoords)
                local pedCoords = GetEntityCoords(ped)
                local playerDist = #(vector3(spawnCoords.x, spawnCoords.y, spawnCoords.z) - pedCoords)
        
                local isDriver = electricTruck and DoesEntityExist(electricTruck) and IsPedInVehicle(ped, electricTruck, false) and GetPedInVehicleSeat(electricTruck, -1) == ped
                local canReturn = isDriver and truckDist < 15.0

                if playerDist < 30.0 then
                     sleep = 0
                     if Config.Markers then
                         DrawMarker(2, spawnCoords.x, spawnCoords.y, spawnCoords.z + 2.0, 0, 0, 0, 0, 180.0, 0, 1.0, 1.0, 1.0, 255, 0, 0, 100, true, true, 2, false, false, false, false)
                     end
                     
                     if canReturn then
                         modules.DrawText3D(spawnCoords.x, spawnCoords.y, spawnCoords.z + 0.5, _L("return_vehicle"))
                     end
                end
        
                if canReturn then
                    if IsControlJustPressed(0, 38) then
                        if electricTruck and DoesEntityExist(electricTruck) then
                            DeleteVehicle(electricTruck)
                            electricTruck = nil
                        end
                        
                        modules.TriggerCallback("missionFinished", nil, 0)
                        JobData.returning = false
                        if returnBlip then RemoveBlip(returnBlip) end
                    end
                end
                
                Wait(sleep)
            end
        end
    end)
end)

RegisterNUICallback('wiringMinigameResult', function(data, cb)
    if isMinigameActive then
        minigameResult = data.success
        -- Only an actual wrong connection should shock the player; cancelling (ESC)
        -- must not deal damage.
        minigameShocked = data.shocked and true or false
    end
    SetNuiFocus(false, false)
    cb('ok')
end)
