local modules = nil
local shared = nil

Citizen.CreateThread(function()
    while modules == nil or shared == nil do
        modules = exports["aty_lib"]:getModules()
        shared = exports['aty_lib']:getShared()
        Wait(500)
    end
end)

local dumpsterModel = `prop_dumpster_01a`
local targetZones = {}
local spawnedDumpsters = {}
local garbageTruck = nil
local returnBlip = nil
local carryingTrash = nil
local isCollecting = false
local carrying = false
local spawnCoords = nil


-- Collection data from server (coordinate-based, lobby-scoped)
local collectionData = nil  -- { selectedPoints = {...}, zoneId, zoneName, returnArea }

-- Random trash items that can spawn when collecting
local trashItemModels = {
    {
        model = `prop_rub_binbag_01`,
        name = "trash_bag",
        animType = "bag", -- Uses garbage man bag animation
        -- Attach offset for carrying
        offsetX = 0.27751820663218,
        offsetY = -0.27592911604585,
        offsetZ = -0.31368074988041,
        rotX = -20.604345124693,
        rotY = -39.600681600769,
        rotZ = -5.7330215382932,
    },
    {
        model = `prop_cs_cardbox_01`,
        name = "cardboard_box",
        animType = "box", -- Uses box carry animation  
        -- Attach for box carry (from delivery job)
        offsetX = 0.059537469130419,
        offsetY = -0.012364774799491,
        offsetZ = -0.25126484291926,
        rotX = -32.26132628631,
        rotY = 74.513792048082,
        rotZ = -12.944651183171,
    },
    {
        model = `prop_paper_box_01`,
        name = "paper_box",
        animType = "box",
        offsetX = 0.059537469130419,
        offsetY = -0.012364774799491,
        offsetZ = -0.25126484291926,
        rotX = -32.26132628631,
        rotY = 74.513792048082,
        rotZ = -12.944651183171,
    },
    {
        model = `prop_food_bag1`,
        name = "food_waste",
        animType = "bag",
        offsetX = 0.27807419666476,
        offsetY = -0.099037179501248,
        offsetZ = -0.23934929338943,
        rotX = -30.932063568212,
        rotY = -17.632311791756,
        rotZ = 21.386943479797,
    },
}

-- Function to get random trash item
local function GetRandomTrashItem()
    local index = math.random(1, #trashItemModels)
    return trashItemModels[index]
end

-- Get closest uncleaned collection point
local function GetClosestCollectionPoint()
    if not collectionData or not collectionData.selectedPoints then
        return nil, 9999
    end
    
    local ped = PlayerPedId()
    local playerCoords = GetEntityCoords(ped)
    local closestPoint = nil
    local closestDist = 9999
    
    for i, point in ipairs(collectionData.selectedPoints) do
        if not point.cleaned then
            local pointCoords = vector3(point.coords.x, point.coords.y, point.coords.z)
            local dist = #(playerCoords - pointCoords)
            
            if dist < closestDist then
                closestDist = dist
                closestPoint = point
                closestPoint.pointIndex = i
            end
        end
    end
    
    return closestPoint, closestDist
end

-- Count remaining collection points
local function GetRemainingPoints()
    if not collectionData or not collectionData.selectedPoints then
        return 0
    end
    
    local count = 0
    for _, point in ipairs(collectionData.selectedPoints) do
        if not point.cleaned then
            count = count + 1
        end
    end
    return count
end

-- Clear collection data
local function ClearCollectionData()
    collectionData = nil
end

-- Blip system for collection points - NO periodic updates needed
local collectionBlips = {}

local function ClearCollectionBlips()
    for _, blip in pairs(collectionBlips) do
        if DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
    end
    collectionBlips = {}
end

-- Prop Management for Dumpsters
local function ClearAllDumpsterProps()
    for i, prop in pairs(spawnedDumpsters) do
        if DoesEntityExist(prop) then
            DeleteEntity(prop)
        end
    end
    spawnedDumpsters = {}
end

local lastcheck = 0
local function ManageDumpsterProps(playerCoords)
    if not collectionData or not collectionData.selectedPoints then return end

    if lastcheck + 1000 < GetGameTimer() then
        lastcheck = GetGameTimer()
    else
        return
    end

    for i, point in ipairs(collectionData.selectedPoints) do
        local pointCoords = vector3(point.coords.x, point.coords.y, point.coords.z)
        local dist = #(playerCoords - pointCoords)

        if dist < 100.0 then
            -- Within 100m - Spawn if not already spawned
            if not spawnedDumpsters[i] or not DoesEntityExist(spawnedDumpsters[i]) then
                modules.LoadModel(dumpsterModel)
                local prop = CreateObject(dumpsterModel, point.coords.x, point.coords.y, point.coords.z, false, false, false)
                
                if DoesEntityExist(prop) then
                    SetEntityHeading(prop, point.coords.w or 0.0)
                    FreezeEntityPosition(prop, true)
                    PlaceObjectOnGroundProperly(prop)
                    spawnedDumpsters[i] = prop
                end
            end
        else
            -- Outside 100m - Delete if exists
            if spawnedDumpsters[i] and DoesEntityExist(spawnedDumpsters[i]) then
                DeleteEntity(spawnedDumpsters[i])
                spawnedDumpsters[i] = nil
            end
        end
    end
end

-- Create blips from collectionData coordinates (called ONCE at mission start)
local function CreateCollectionBlips()
    if not collectionData or not collectionData.selectedPoints then
        return
    end
    
    ClearCollectionBlips()
    
    local firstBlipSet = false
    
    for i, point in ipairs(collectionData.selectedPoints) do
        if not point.cleaned then
            local coords = point.coords
            local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
            SetBlipSprite(blip, 1)
            SetBlipColour(blip, 2) -- Green
            SetBlipScale(blip, 1.0)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString("Dumpster")
            EndTextCommandSetBlipName(blip)
            
            -- Set waypoint to first point
            if not firstBlipSet then
                SetNewWaypoint(coords.x, coords.y)
                firstBlipSet = true
            end
            
            collectionBlips[i] = blip
        end
    end
end

-- Remove a single blip when point is fully cleaned
local function RemoveCollectionBlip(pointIndex)
    if collectionBlips[pointIndex] and DoesBlipExist(collectionBlips[pointIndex]) then
        RemoveBlip(collectionBlips[pointIndex])
        collectionBlips[pointIndex] = nil
    end
end

local function StopCollectionBlipThread()
    ClearCollectionBlips()
    ClearAllDumpsterProps()
    ClearCollectionData()
end

local function CleanupGarbageResources()
    if garbageTruck and DoesEntityExist(garbageTruck) then 
        local b = GetBlipFromEntity(garbageTruck)
        if DoesBlipExist(b) and not JobData.returning then RemoveBlip(b) end
    end
    if returnBlip and DoesBlipExist(returnBlip) and not JobData.returning then RemoveBlip(returnBlip); returnBlip = nil end
    if not JobData.returning then
        ClearCollectionBlips()
        ClearAllDumpsterProps()
    end
    
    if not JobData.returning then
        garbageTruck = nil
        returnBlip = nil
        carrying = false
        if carryingTrash and DoesEntityExist(carryingTrash) then DeleteEntity(carryingTrash) end
        carryingTrash = nil
        isCollecting = false
        
        SetWaypointOff()
        ClearGpsMultiRoute()
        ClearPedTasks(PlayerPedId())
        
        for k, v in pairs(targetZones) do
            RemoveTargetZone(k)
        end
        targetZones = {}
        
        SendNUIMessage({ action = "updateGarbageProgress", data = { visible = false } })
    end
end

function GarbageJob(mission, lobby, isServerOwner)
    local currentLobby = lobby or Lobby
    if not currentLobby or not currentLobby.started then
        JobData.inJob = false
        return
    end
    
    if not JobData.returning then
        CleanupGarbageResources()
    end
    JobData.inJob = true
    garbageTruck = nil
    collectionData = nil
    local lastPhase = nil

    -- Wait for vehicle and data
    local waitEntities = 0
    while waitEntities < 20 do
        if not DoesEntityExist(garbageTruck) and Lobby.jobEntities and Lobby.jobEntities.vehicleNetId then
            local netId = Lobby.jobEntities.vehicleNetId
            if NetworkDoesNetworkIdExist(netId) then
                garbageTruck = NetToVeh(netId)
            end
        end
        if Lobby.jobEntities and Lobby.jobEntities.collectionData then
            collectionData = Lobby.jobEntities.collectionData
        end
        if garbageTruck and collectionData then break end
        Wait(500)
        waitEntities = waitEntities + 1
    end

    if not garbageTruck or not DoesEntityExist(garbageTruck) or not collectionData or not collectionData.selectedPoints then
        shared.Notify(_L("garbage_truck_not_found") or "Garbage truck not found", "error")
        JobData.inJob = false
        return
    end

    shared.KeyExport(garbageTruck, GetVehicleNumberPlateText(garbageTruck))
    shared.SetFuel(garbageTruck, 100.0)

    local blip = AddBlipForEntity(garbageTruck)
    SetBlipSprite(blip, 318); SetBlipColour(blip, 5); SetBlipScale(blip, 1.0)
    BeginTextCommandSetBlipName("STRING"); AddTextComponentString(_L("garbage_truck_blip") or "Garbage Truck"); EndTextCommandSetBlipName(blip)

    CreateCollectionBlips()
    SendNUIMessage({
        action = "updateGarbageProgress",
        data = {
            visible = true,
            dumpstersCleaned = 0,
            dumpstersTotal = #collectionData.selectedPoints,
            trashCollected = Lobby.itemsDelivered or 0,
            trashTotal = collectionData.totalBagsInMission or 5,
        }
    })

    local throwZoneCoords = nil
    local lastDelivered = -1
    local lastCleanedCount = -1

    while JobData.inJob do
        -- Update Progress UI if values changed
        local currentDelivered = Lobby.itemsDelivered or 0
        local cleanedCount = 0
        if collectionData then
            for _, pt in ipairs(collectionData.selectedPoints) do
                if pt.cleaned then cleanedCount = cleanedCount + 1 end
            end
        end

        if collectionData and (currentDelivered ~= lastDelivered or cleanedCount ~= lastCleanedCount) then
            lastDelivered = currentDelivered
            lastCleanedCount = cleanedCount
            SendNUIMessage({
                action = "updateGarbageProgress",
                data = {
                    visible = true,
                    dumpstersCleaned = cleanedCount,
                    dumpstersTotal = #collectionData.selectedPoints,
                    trashCollected = currentDelivered,
                    trashTotal = collectionData.totalBagsInMission or 5,
                }
            })
        end
        local sleep = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)

        ManageDumpsterProps(coords)

        if not JobData.returning then
            -- COLLECTION LOGIC
            if not carrying then
                for i, point in ipairs(collectionData.selectedPoints) do
                    local pCoords = vector3(point.coords.x, point.coords.y, point.coords.z)
                    local dist = #(coords - pCoords)
                    local zoneName = "garbage_collection_" .. i

                    if not point.cleaned then
                        if dist < 20.0 then
                            sleep = 0
                            -- Standardized Yellow Marker (Above dumpster)
                            if Config.Markers then
                                DrawMarker(2, pCoords.x, pCoords.y, pCoords.z + 1.8, 0, 0, 0, 0, 180.0, 0, 0.4, 0.4, 0.4, 255, 255, 0, 200, true, true, 2, false, false, false, false)
                            end

                            if Config.Target and not targetZones[zoneName] then
                                AddTargetCircleZone(zoneName, pCoords, 2.0, {
                                    label = _L("target_collect_trash") or "Collect Trash", icon = "fas fa-trash",
                                    onSelect = function()
                                        if isCollecting or carrying then return end
                                        isCollecting = true
                                        if not modules.TriggerCallback("pointCollected", { lobbyId = Lobby.id, pointIndex = i }) then
                                            isCollecting = false
                                            return
                                        end

                                        modules.PlayAnimationWithEntity(ped, "missfbi4prepp1", "_bag_pickup_garbage_man", 50, 1000); Wait(1000)
                                        local randomTrash = GetRandomTrashItem()
                                        modules.LoadModel(randomTrash.model)
                                        local trash = CreateObject(randomTrash.model, coords.x, coords.y, coords.z, true, true, true)
                                        if EnsureControl(trash) then
                                            local boneId = randomTrash.bone or GetPedBoneIndex(ped, 0xDEAD)
                                            AttachEntityToEntity(trash, ped, boneId, randomTrash.offsetX, randomTrash.offsetY, randomTrash.offsetZ, randomTrash.rotX, randomTrash.rotY, randomTrash.rotZ, true, true, false, true, 1, true)
                                        end
                                        if randomTrash.animType == "box" then modules.PlayAnimationWithEntity(ped, "anim@heists@box_carry@", "idle", 50, -1)
                                        else modules.PlayAnimationWithEntity(ped, "missfbi4prepp1", "_bag_walk_garbage_man", 50, -1) end
                                        
                                        carrying = true; carryingTrash = trash; isCollecting = false
                                        local dict = randomTrash.animType == "box" and "anim@heists@box_carry@" or "missfbi4prepp1"
                                        local anim = randomTrash.animType == "box" and "idle" or "_bag_walk_garbage_man"
                                        StartCarryAnimLoop(dict, anim, function() return carrying end)
                                        shared.Notify(_L("collected_trash_throw", _L(randomTrash.name)), 'success')
                                    end,
                                    canInteract = function() 
                                        if Lobby.isCarrying and Lobby.isCarrying ~= GetPlayerServerId(PlayerId()) then return false end
                                        return not carrying and not IsPedInAnyVehicle(PlayerPedId(), true) 
                                    end,
                                    distance = 4.0
                                })
                                targetZones[zoneName] = true
                            elseif not Config.Target and dist < 2.5 then
                                if not (Lobby.isCarrying and Lobby.isCarrying ~= GetPlayerServerId(PlayerId())) then
                                    modules.DrawText3D(pCoords.x, pCoords.y, pCoords.z + 1.4, _L("collect_trash"))
                                    if IsControlJustPressed(0, 38) and not isCollecting and not carrying then
                                        isCollecting = true
                                        if not modules.TriggerCallback("pointCollected", { lobbyId = Lobby.id, pointIndex = i }) then isCollecting = false else

                                        modules.PlayAnimationWithEntity(ped, "missfbi4prepp1", "_bag_pickup_garbage_man", 50, 1000); Wait(1000)
                                        local randomTrash = GetRandomTrashItem()
                                        modules.LoadModel(randomTrash.model)
                                        local trash = CreateObject(randomTrash.model, coords.x, coords.y, coords.z, true, true, true)
                                        if EnsureControl(trash) then
                                            local boneId = randomTrash.bone or GetPedBoneIndex(ped, 0xDEAD)
                                            AttachEntityToEntity(trash, ped, boneId, randomTrash.offsetX, randomTrash.offsetY, randomTrash.offsetZ, randomTrash.rotX, randomTrash.rotY, randomTrash.rotZ, true, true, false, true, 1, true)
                                        end
                                        if randomTrash.animType == "box" then modules.PlayAnimationWithEntity(ped, "anim@heists@box_carry@", "idle", 50, -1)
                                        else modules.PlayAnimationWithEntity(ped, "missfbi4prepp1", "_bag_walk_garbage_man", 50, -1) end
                                        
                                        carrying = true; carryingTrash = trash; isCollecting = false
                                        local dict = randomTrash.animType == "box" and "anim@heists@box_carry@" or "missfbi4prepp1"
                                        local anim = randomTrash.animType == "box" and "idle" or "_bag_walk_garbage_man"
                                        StartCarryAnimLoop(dict, anim, function() return carrying end)
                                        shared.Notify(_L("collected_trash_throw", _L(randomTrash.name)), 'success')
                                        end
                                    end
                                end
                            end
                        end
                    else
                        if targetZones[zoneName] then RemoveTargetZone(zoneName); targetZones[zoneName] = nil end
                        RemoveCollectionBlip(i)
                    end
                end
            else
                -- CARRYING TO TRUCK
                local truckCoords = GetEntityCoords(garbageTruck)
                local forward = GetEntityForwardVector(garbageTruck)
                local rearCoords = truckCoords - (forward * 4.0)
                local dist = #(coords - rearCoords)

                if dist < 20.0 then
                    sleep = 0
                    if Config.Markers then
                        DrawMarker(2, rearCoords.x, rearCoords.y, rearCoords.z + 1.5, 0, 0, 0, 0, 180.0, 0, 0.5, 0.5, 0.5, 255, 255, 0, 200, true, true, 2, false, false, false, false)
                    end
                    if Config.Target then
                        -- The truck moves between dumpsters, so recreate the throw zone at
                        -- the current truck rear when it has shifted. Otherwise the zone is
                        -- stranded at the previous dumpster and the trash can't be deposited
                        -- (it stays stuck in the player's hand from the 2nd dumpster onward).
                        if targetZones["garbage_throw"] and throwZoneCoords and #(rearCoords - throwZoneCoords) > 2.5 then
                            RemoveTargetZone("garbage_throw"); targetZones["garbage_throw"] = nil
                        end
                        if not targetZones["garbage_throw"] then
                            AddTargetCircleZone("garbage_throw", rearCoords, 3.0, {
                                label = _L("target_throw_trash") or "Throw Trash", icon = "fas fa-trash-restore",
                                onSelect = function()
                                    if GetVehicleDoorAngleRatio(garbageTruck, 5) > 0.1 or GetVehicleDoorAngleRatio(garbageTruck, 6) > 0.1 then
                                        carrying = false
                                        modules.PlayAnimationWithEntity(ped, "missfbi4prepp1", "_bag_throw_garbage_man", 50, 1000); Wait(1000)
                                        DeleteEntity(carryingTrash)
                                        modules.TriggerCallback("trashCollected", {lobbyId = Lobby.id})
                                        carryingTrash = nil; ClearPedTasks(ped)
                                    else shared.Notify(_L("open_rear_door_first"), 'error') end
                                end,
                                canInteract = function() return carrying end
                            })
                            targetZones["garbage_throw"] = true
                            throwZoneCoords = rearCoords
                        end
                    elseif dist < 3.0 then
                        modules.DrawText3D(rearCoords.x, rearCoords.y, rearCoords.z + 0.5, _L("throw_trash"))
                        if IsControlJustPressed(0, 38) and carrying then
                            if GetVehicleDoorAngleRatio(garbageTruck, 5) > 0.1 or GetVehicleDoorAngleRatio(garbageTruck, 6) > 0.1 then
                                carrying = false
                                modules.PlayAnimationWithEntity(ped, "missfbi4prepp1", "_bag_throw_garbage_man", 50, 1000); Wait(1000)
                                DeleteEntity(carryingTrash)
                                modules.TriggerCallback("trashCollected", {lobbyId = Lobby.id})
                                carryingTrash = nil; ClearPedTasks(ped)
                            else shared.Notify(_L("open_rear_door_first"), 'error') end
                        end
                    end
                else
                    if targetZones["garbage_throw"] then RemoveTargetZone("garbage_throw"); targetZones["garbage_throw"] = nil; throwZoneCoords = nil end
                end
            end
        else
            -- Returning phase
            sleep = 2000
        end

        Wait(sleep)
    end

    CleanupGarbageResources()
end

RegisterNetEvent("aty_jobpack:client:garbage:startReturning", function(sCoords)
    Citizen.CreateThread(function()
        JobData.returning = true
        if sCoords then spawnCoords = sCoords end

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
            local returnZoneName = "garbage_return_zone"
            local returnDone = false
            
            AddTargetCircleZone(returnZoneName, vector3(spawnCoords.x, spawnCoords.y, spawnCoords.z), 5.0, {
                distance = 5.0,
                icon = "fas fa-check",
                label = _L("target_return_vehicle") or "Return Vehicle",
                onSelect = function()
                    local ped = PlayerPedId()
                    if garbageTruck and DoesEntityExist(garbageTruck) then
                        local truckDist = #(GetEntityCoords(garbageTruck) - vector3(spawnCoords.x, spawnCoords.y, spawnCoords.z))
                        
                        if truckDist < 15.0 then
                            DeleteVehicle(garbageTruck)
                            garbageTruck = nil
                            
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
                    return garbageTruck and DoesEntityExist(garbageTruck) and IsPedInVehicle(ped, garbageTruck, false) and GetPedInVehicleSeat(garbageTruck, -1) == ped
                end
            })
            
            while JobData.returning and not returnDone do
                local sleep = 500
                local ped = PlayerPedId()
                local playerDist = #(vector3(spawnCoords.x, spawnCoords.y, spawnCoords.z) - GetEntityCoords(ped))
                
                if playerDist < 5.0 then
                    local isDriver = garbageTruck and DoesEntityExist(garbageTruck) and IsPedInVehicle(ped, garbageTruck, false) and GetPedInVehicleSeat(garbageTruck, -1) == ped
                    
                    if isDriver then
                        sleep = 0
                        modules.DrawText3D(spawnCoords.x, spawnCoords.y, spawnCoords.z + 1.0, _L("finish_mission"))

                        if IsControlJustPressed(0, 38) then
                            DeleteVehicle(garbageTruck)
                            garbageTruck = nil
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
            -- Non-target logic
            while JobData.returning do
                local sleep = 500
                local ped = PlayerPedId()
                
                if spawnCoords then
                    local truckCoords = garbageTruck and DoesEntityExist(garbageTruck) and GetEntityCoords(garbageTruck) or nil
                    local pedCoords = GetEntityCoords(ped)
                    local playerDist = #(vector3(spawnCoords.x, spawnCoords.y, spawnCoords.z) - pedCoords)
                    
                    if playerDist < 30.0 then
                        sleep = 0
                        if Config.Markers then
                            DrawMarker(2, spawnCoords.x, spawnCoords.y, spawnCoords.z + 2.0, 0, 0, 0, 0, 180.0, 0, 1.0, 1.0, 1.0, 255, 0, 0, 100, true, true, 2, false, false, false, false)
                        end
                        
                        local truckDist = truckCoords and #(vector3(spawnCoords.x, spawnCoords.y, spawnCoords.z) - truckCoords) or 100.0
                        
                        if truckDist < 5.0 or (truckCoords == nil) then
                            local isDriver = garbageTruck and DoesEntityExist(garbageTruck) and IsPedInVehicle(ped, garbageTruck, false) and GetPedInVehicleSeat(garbageTruck, -1) == ped
                            
                            if isDriver then
                                modules.DrawText3D(spawnCoords.x, spawnCoords.y, spawnCoords.z + 1.0, _L("finish_mission"))
                                
                                if IsControlJustPressed(0, 38) then
                                    if garbageTruck and DoesEntityExist(garbageTruck) then DeleteVehicle(garbageTruck) end
                                    garbageTruck = nil
                                    modules.TriggerCallback("missionFinished", nil, 0)
                                    JobData.returning = false
                                    if returnBlip then RemoveBlip(returnBlip) end
                                    shared.Notify(_L("vehicle_returned"), "success")
                                    return
                                end
                            end
                        end
                    end
                end
                Wait(sleep)
            end
        end
    end)
end)

RegisterNetEvent("aty_jobpack:client:setGarbageTruck", function(truckNetId, spawnCoord, serverCollectionData, plate)
    -- Convert network ID to local entity
    local timeout = 20000 
    while not NetworkDoesNetworkIdExist(truckNetId) and timeout > 0 do
        Wait(100)
        timeout = timeout - 100
    end
    
    if NetworkDoesNetworkIdExist(truckNetId) then
        local attempt = 0
        while not DoesEntityExist(NetToVeh(truckNetId)) and attempt < 150 do
            Wait(100)
            attempt = attempt + 1
        end

        local veh = NetToVeh(truckNetId)
        if DoesEntityExist(veh) then
            garbageTruck = veh
            
            local blip = AddBlipForEntity(garbageTruck)
            SetBlipSprite(blip, 318)
            SetBlipDisplay(blip, 4)
            SetBlipScale(blip, 1.0)
            SetBlipColour(blip, 5) 
            SetBlipAsShortRange(blip, false)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(_L("trash_truck_blip") or "Trash Truck")
            EndTextCommandSetBlipName(blip)

            shared.SetFuel(garbageTruck, 99.0)
            shared.KeyExport(garbageTruck, plate)
        end

        collectionData = serverCollectionData
        spawnCoords = spawnCoord
    end
end)

-- Sync event from server
RegisterNetEvent("aty_jobpack:garbage:syncPointState", function(data)
    if not collectionData or not collectionData.selectedPoints then return end
    
    local pointIndex = data.pointIndex
    local point = collectionData.selectedPoints[pointIndex]
    
    if point then
        point.collectedCount = data.collectedCount
        point.cleaned = data.cleaned
        
        if point.cleaned then
            RemoveCollectionBlip(pointIndex)
            if Config.Target then
                RemoveTargetZone("garbage_collection_" .. pointIndex)
            end
            
            local cleanedCount = 0
            for _, p in ipairs(collectionData.selectedPoints) do
                if p.cleaned then cleanedCount = cleanedCount + 1 end
            end
            
            SendNUIMessage({
                action = "updateGarbageProgress",
                data = {
                    dumpstersCleaned = cleanedCount
                }
            })
        end
    end
end)

RegisterNetEvent("aty_jobpack:garbage:reset", function()
    JobData.inJob = false
    JobData.returning = false
    CleanupGarbageResources()
    carrying = false
    isCollecting = false
    
    if returnBlip then RemoveBlip(returnBlip) end
    returnBlip = nil
    
    if carryingTrash and DoesEntityExist(carryingTrash) then
        DeleteEntity(carryingTrash)
    end
    carryingTrash = nil
    
    collectionData = nil
    garbageTruck = nil

    -- Thorough Map Cleanup
    SetWaypointOff()
    ClearGpsMultiRoute()
    ClearPedTasks(PlayerPedId())
end)

Citizen.CreateThread(function()
    while true do
        local sleep = 1000
        
        if JobData.inJob then
            local ped = PlayerPedId()
            local vehicle = GetVehiclePedIsIn(ped, false)
            
            -- Only run if player is driving a vehicle and we are in a mission
            if vehicle ~= 0 and GetPedInVehicleSeat(vehicle, -1) == ped then
                -- Broadened check: Check mission truck
                local isMissionTruck = false
                if garbageTruck and vehicle == garbageTruck then
                    isMissionTruck = true
                else
                    -- Fallback: Check model (check against string "trash" and common mods)
                    local model = GetEntityModel(vehicle)
                    if model == GetHashKey("trash") or model == GetHashKey("trash2") or (Config and Config.GarbageModel and model == GetHashKey(Config.GarbageModel)) then
                        isMissionTruck = true
                        garbageTruck = vehicle -- Re-sync
                    end
                end

                if isMissionTruck then
                    local speed = GetEntitySpeed(vehicle)
                    
                    if speed > 3.0 then -- Lowered speed threshold to 10 km/h for easier testing
                        -- Check ALL possible doors (0-7)
                        local isAnyDoorOpen = false
                        for i = 0, 7 do
                            if GetVehicleDoorAngleRatio(vehicle, i) > 0.05 then -- Lowered threshold
                                isAnyDoorOpen = true
                                break
                            end
                        end
                        
                        if isAnyDoorOpen then
                            sleep = 200
                            
                            -- Low chance for balanced gameplay (2%)
                            local itemsDelivered = (Lobby and Lobby.itemsDelivered) or 0
                            local itemsLost = (Lobby and Lobby.itemsLost) or 0
                            
                            if itemsDelivered > itemsLost and math.random(1, 100) <= 2 then
                                if Lobby and Lobby.id then
                                    local success = modules.TriggerCallback("trashLost", {lobbyId = Lobby.id})
                                    
                                    if success then
                                        shared.Notify(_L("trash_falling") or "Trash is falling from the truck!", 'error')
                                        
                                        local truckPos = GetEntityCoords(vehicle)
                                        local truckForward = GetEntityForwardVector(vehicle)
                                        local spawnPos = truckPos - (truckForward * 4.0)
                                        spawnPos = vector3(spawnPos.x, spawnPos.y, spawnPos.z + 1.0)
                                        
                                        local randomTrash = GetRandomTrashItem()
                                        if randomTrash then
                                            modules.LoadModel(randomTrash.model)
                                            local trashProp = CreateObject(randomTrash.model, spawnPos.x, spawnPos.y, spawnPos.z, true, true, true)
                                            
                                            if DoesEntityExist(trashProp) then
                                                SetEntityVelocity(trashProp, -truckForward.x * 2.0, -truckForward.y * 2.0, speed * 0.5)
                                                SetEntityAsNoLongerNeeded(trashProp)
                                                Citizen.SetTimeout(10000, function()
                                                    if DoesEntityExist(trashProp) then
                                                        DeleteEntity(trashProp)
                                                    end
                                                end)
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        
        Wait(sleep)
    end
end)

RegisterCommand("garbage_toggledoor", function()
    if JobData.inJob and garbageTruck and DoesEntityExist(garbageTruck) then
        local ped = PlayerPedId()
        local isDriver = IsPedInVehicle(ped, garbageTruck, false) and GetPedInVehicleSeat(garbageTruck, -1) == ped
        local forward = GetEntityForwardVector(garbageTruck)
        local rearCoords = GetEntityCoords(garbageTruck) - (forward * 4.0)
        local rearDist = #(GetEntityCoords(ped) - rearCoords)
        
        if isDriver or rearDist < 5.0 then
            local door5 = GetVehicleDoorAngleRatio(garbageTruck, 5)
            local door6 = GetVehicleDoorAngleRatio(garbageTruck, 6)
            if door5 > 0.1 or door6 > 0.1 then
                SetVehicleDoorShut(garbageTruck, 5, false)
                SetVehicleDoorShut(garbageTruck, 6, false)
            else
                SetVehicleDoorOpen(garbageTruck, 5, false, false)
                SetVehicleDoorOpen(garbageTruck, 6, false, false)
            end
        end
    end
end, false)
RegisterKeyMapping("garbage_toggledoor", "Toggle Garbage Doors", "keyboard", "G")

AddEventHandler("onResourceStop", function(resource)
    if resource == GetCurrentResourceName() then
        if carryingTrash and DoesEntityExist(carryingTrash) then DeleteEntity(carryingTrash) end
        ClearPedTasksImmediately(PlayerPedId())
    end
end)