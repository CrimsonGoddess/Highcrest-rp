local SELECTION_RADIUS = 800.0

local function SelectCollectionPointsForMission(requiredAmount)
    requiredAmount = requiredAmount or 10
    local zones = Config.Garbage.Zones
    if not zones then return nil end
    local allPoints = {}
    for zoneId, zone in ipairs(zones) do
        if zone.collectionPoints then
            for pointIndex, coords in ipairs(zone.collectionPoints) do
                table.insert(allPoints, {
                    zoneId = zoneId,
                    zoneName = zone.name,
                    pointIndex = pointIndex,
                    coords = coords
                })
            end
        end
    end
    if #allPoints == 0 then return nil end
    local maxRetries = 10
    local centerPoint = nil
    local centerCoords = nil
    local nearbyPoints = {}
    for attempt = 1, maxRetries do
        local centerIdx = math.random(1, #allPoints)
        centerPoint = allPoints[centerIdx]
        centerCoords = vector3(centerPoint.coords.x, centerPoint.coords.y, centerPoint.coords.z)
        nearbyPoints = {}
        for i, point in ipairs(allPoints) do
            local pointCoords = vector3(point.coords.x, point.coords.y, point.coords.z)
            local dist = #(centerCoords - pointCoords)
            if dist <= SELECTION_RADIUS then
                table.insert(nearbyPoints, {
                    index = point.pointIndex,
                    coords = point.coords,
                    distance = dist,
                    zoneName = point.zoneName
                })
            end
        end
        if #nearbyPoints >= requiredAmount then break end
    end
    table.sort(nearbyPoints, function(a, b) return a.distance < b.distance end)
    local selectedPoints = {}
    local selected = 0
    local totalBagsInMission = 0
    while selected < requiredAmount and #nearbyPoints > 0 do
        local idx = math.random(1, #nearbyPoints)
        local point = nearbyPoints[idx]
        local randomBags = math.random(2, 5)
        totalBagsInMission = totalBagsInMission + randomBags
        table.insert(selectedPoints, {
            index = point.index,
            coords = point.coords,
            cleaned = false,
            collectedCount = 0,
            totalBags = randomBags
        })
        selected = selected + 1
        table.remove(nearbyPoints, idx)
    end
    return {
        selectedPoints = selectedPoints,
        zoneId = centerPoint.zoneId,
        zoneName = centerPoint.zoneName,
        centerCoords = centerCoords,
        totalBagsInMission = totalBagsInMission
    }
end

local function SelectRepairPointsForMission(requiredAmount)
    requiredAmount = requiredAmount or 5
    local repairPoints = Config.Electrician.RepairPoints
    if not repairPoints or #repairPoints == 0 then return nil end
    local maxRetries = 10
    local centerCoords = nil
    local nearbyPoints = {}
    for attempt = 1, maxRetries do
        local centerIdx = math.random(1, #repairPoints)
        centerCoords = repairPoints[centerIdx]
        nearbyPoints = {}
        for i, coords in ipairs(repairPoints) do
            local dist = #(centerCoords - coords)
            if dist <= SELECTION_RADIUS then
                table.insert(nearbyPoints, {
                    index = i,
                    coords = coords,
                    distance = dist
                })
            end
        end
        if #nearbyPoints >= requiredAmount then break end
    end
    local selectedPoints = {}
    local selected = 0
    while selected < requiredAmount and #nearbyPoints > 0 do
        local idx = math.random(1, #nearbyPoints)
        local point = nearbyPoints[idx]
        table.insert(selectedPoints, {
            index = point.index,
            coords = point.coords,
            repaired = false
        })
        selected = selected + 1
        table.remove(nearbyPoints, idx)
    end
    return {
        selectedPoints = selectedPoints,
        centerCoords = centerCoords,
        spawnedAmount = #selectedPoints
    }
end

local function GetFreeSpawnPoint(source, spawnPoints)
    if not spawnPoints or #spawnPoints == 0 then return nil end
    
    if not GetAllVehicles then return spawnPoints[math.random(1, #spawnPoints)] end

    local vehicles = GetAllVehicles()
    if type(vehicles) ~= "table" then return spawnPoints[math.random(1, #spawnPoints)] end

    local startIdx = math.random(1, #spawnPoints)
    local playerPed = GetPlayerPed(source)
    local playerBucket = GetEntityRoutingBucket(playerPed)
    local playerVeh = GetVehiclePedIsIn(playerPed, false)

    for i = 0, #spawnPoints - 1 do
        local idx = ((startIdx + i - 1) % #spawnPoints) + 1
        local point = spawnPoints[idx]
        local isOccupied = false
        
        for _, veh in ipairs(vehicles) do
            if DoesEntityExist(veh) and veh ~= playerVeh then
                local vehBucket = GetEntityRoutingBucket and GetEntityRoutingBucket(veh) or 0
                if vehBucket == playerBucket then
                    local vCoords = GetEntityCoords(veh)
                    local dist = #(vector3(point.x, point.y, point.z) - vCoords)
                    
                    local zDist = math.abs(point.z - vCoords.z)
                    if dist < 2.0 and zDist < 2.0 then
                        isOccupied = true
                        break
                    end
                end
            end
        end
        if not isOccupied then return point end
    end
    -- Fallback: if all points are somehow considered occupied (e.g. ghost vehicles), force spawn anyway.
    return spawnPoints[math.random(1, #spawnPoints)]
end

local function CreateGarbageTruck(source, mission)
    local model = Config.GarbageModel
    local spawnCoords = GetFreeSpawnPoint(source, Config.Garbage.VehicleSpawnCoords)
    local vehicle = CreateVehicle(model, spawnCoords.x, spawnCoords.y, spawnCoords.z, spawnCoords.w, true, true)
    local timeout = 10000
    while not DoesEntityExist(vehicle) and timeout > 0 do Wait(50); timeout = timeout - 50 end
    if not DoesEntityExist(vehicle) then return nil end
    local plate = "GARB" .. math.random(1000, 9999)
    SetVehicleNumberPlateText(vehicle, plate)
    return vehicle, plate, spawnCoords
end

function GetMissionById(missionId)
    for _, m in ipairs(Missions) do
        if m.id == missionId then return m end
    end
    return nil
end

function StartMissionSession(source, lobbyId)
    local lobby = Lobbies[lobbyId]
    if not lobby then return {success = false, message = "Lobby not found"} end
    
    if lobby.started then
        return {success = false, message = "Mission already started"}
    end

    local mission = GetMissionById(lobby.selectedMissionId)
    if not mission then return {success = false, message = "Mission not found"} end
    
    lobby.phase = "LOADING"
    lobby.itemsLoaded = 0
    lobby.itemsDelivered = 0
    lobby.itemsLost = 0
    lobby.total = mission.loadAmount or mission.repairAmount or 5
    lobby.jobEntities = {}
    lobby.missionData = {}
    lobby.busyProps = {}
    lobby.processedProps = {}
    lobby.itemsTakenFromTruck = 0
    lobby.started = true
    lobby.startTime = os.time()
    
    if mission.jobType == "trucker" then
        if Config.Trucker.Destinations and #Config.Trucker.Destinations > 0 then
            lobby.missionData.destinationIndex = math.random(1, #Config.Trucker.Destinations)
        end
    elseif mission.jobType == "delivery" then
        if Config.Delivery.Destinations and #Config.Delivery.Destinations > 0 then
            local count = mission.totalDeliveries or 3
            local indices = {}
            local available = {}
            for i = 1, #Config.Delivery.Destinations do table.insert(available, i) end
            
            -- First destination is random
            if #available > 0 then
                local randIdx = math.random(1, #available)
                local firstIndex = available[randIdx]
                table.insert(indices, firstIndex)
                table.remove(available, randIdx)
            end

            -- Subsequent destinations are chosen by proximity to the last stop
            while #indices < count and #available > 0 do
                local lastIndex = indices[#indices]
                local lastCoords = Config.Delivery.Destinations[lastIndex]
                
                local closestIdxInAvailable = -1
                local minDistance = math.huge
                
                for j, availIdx in ipairs(available) do
                    local currentCoords = Config.Delivery.Destinations[availIdx]
                    local dist = #(lastCoords - currentCoords)
                    if dist < minDistance then
                        minDistance = dist
                        closestIdxInAvailable = j
                    end
                end
                
                if closestIdxInAvailable ~= -1 then
                    table.insert(indices, available[closestIdxInAvailable])
                    table.remove(available, closestIdxInAvailable)
                else
                    break
                end
            end
            
            lobby.missionData.destinationIndices = indices
        end
    end

    CreateThread(function()
        local spawnedSuccessfully = false
        local spawnCoords = nil
        
        if mission.jobType == "trucker" then
            spawnCoords = GetFreeSpawnPoint(source, Config.Trucker.VehicleSpawnCoords)
            if spawnCoords then
                local rad = math.rad(spawnCoords.w)
                local trX = spawnCoords.x - (math.sin(rad) * 4.0)
                local trY = spawnCoords.y + (math.cos(rad) * 4.0)

                local truckHash = type(mission.requiredTruck) == "string" and GetHashKey(mission.requiredTruck) or mission.requiredTruck
                local truck = CreateVehicle(truckHash, trX, trY, spawnCoords.z + 0.2, spawnCoords.w, true, true)
                local timeout = 10000
                while not DoesEntityExist(truck) and timeout > 0 do Wait(100); timeout = timeout - 100 end

                if DoesEntityExist(truck) then
                    local boxCreateZone = Config.Trucker.BoxSpawnCoords[math.random(1, #Config.Trucker.BoxSpawnCoords)]

                    SetVehicleNumberPlateText(truck, "TRUC" .. math.random(1000, 9999))
                    lobby.jobEntities.vehicleNetId = NetworkGetNetworkIdFromEntity(truck)
                    lobby.jobEntities.spawnCoords = spawnCoords
                    if mission.trailer then
                        local tX = trX + (math.sin(rad) * 9.0)
                        local tY = trY - (math.cos(rad) * 9.0)
                        local trailer = CreateVehicle(GetHashKey(mission.trailer), tX, tY, spawnCoords.z, spawnCoords.w, true, true)
                        local t_timeout = 10000
                        while not DoesEntityExist(trailer) and t_timeout > 0 do Wait(100); t_timeout = t_timeout - 100 end
                        if DoesEntityExist(trailer) then
                            lobby.jobEntities.trailerNetId = NetworkGetNetworkIdFromEntity(trailer)
                            spawnedSuccessfully = true
                        end
                    else
                        local boxesNetIds = {}
                        local loadAmount = mission.loadAmount or 5

                        local row = 1
                        local col = 1

                        for i = 1, loadAmount do
                            if row == 5 then
                                row = 1
                                col = col + 1
                            end

                            local x = boxCreateZone.x + (row * 0.7)
                            local y = boxCreateZone.y - (col * 0.5)
                            local z = boxCreateZone.z - 1.0

                            local box = CreateObject(GetHashKey("prop_cs_cardbox_01"), x, y, z, true, true, false)
                            timeout = 1000

                            while not DoesEntityExist(box) and timeout > 0 do Wait(10); timeout = timeout - 50 end

                            if DoesEntityExist(box) then
                                FreezeEntityPosition(box, true)
                                table.insert(boxesNetIds, NetworkGetNetworkIdFromEntity(box))
                            end

                            row = row + 1
                        end

                        lobby.jobEntities.boxesNetIds = boxesNetIds
                        spawnedSuccessfully = true
                    end
                end
            end
        elseif mission.jobType == "delivery" then
            spawnCoords = GetFreeSpawnPoint(source, Config.Delivery.VehicleSpawnCoords)
            
            if spawnCoords then
                local vanHash = type(Config.Delivery.VehicleModel) == "string" and GetHashKey(Config.Delivery.VehicleModel) or Config.Delivery.VehicleModel
                local van = CreateVehicle(vanHash, spawnCoords.x, spawnCoords.y, spawnCoords.z + 0.2, spawnCoords.w, true, true)
                local timeout = 10000
                while not DoesEntityExist(van) and timeout > 0 do Wait(100); timeout = timeout - 100 end

                if DoesEntityExist(van) then
                    local boxCreateZone = Config.Delivery.BoxSpawnCoords[math.random(1, #Config.Delivery.BoxSpawnCoords)]

                    SetVehicleNumberPlateText(van, "DELI" .. math.random(1000, 9999))
                    lobby.jobEntities.vehicleNetId = NetworkGetNetworkIdFromEntity(van)
                    lobby.jobEntities.spawnCoords = spawnCoords

                    local boxesNetIds = {}
                    local loadAmount = mission.loadAmount or 5
                    
                    local row = 1
                    local col = 1

                    for i = 1, loadAmount do
                        if row == 5 then
                            row = 1
                            col = col + 1
                        end

                        local x = boxCreateZone.x + (row * 0.7)
                        local y = boxCreateZone.y - (col * 0.5)
                        local z = boxCreateZone.z - 1.0

                        local box = CreateObject(GetHashKey("prop_cs_cardbox_01"), x, y, z, true, true, false)
                        timeout = 1000

                        while not DoesEntityExist(box) and timeout > 0 do Wait(10); timeout = timeout - 50 end

                        if DoesEntityExist(box) then
                            FreezeEntityPosition(box, true)
                            table.insert(boxesNetIds, NetworkGetNetworkIdFromEntity(box))
                        end

                        row = row + 1
                    end

                    lobby.jobEntities.boxesNetIds = boxesNetIds
                    spawnedSuccessfully = true
                end
            end
        elseif mission.jobType == "garbage" then
            local vehicle, plate, sCoords = CreateGarbageTruck(source, mission)
            spawnCoords = sCoords
            if vehicle then
                local collectionData = SelectCollectionPointsForMission(mission.dumpsterAmount or 10)
                if collectionData then
                    lobby.jobEntities.vehicleNetId = NetworkGetNetworkIdFromEntity(vehicle)
                    lobby.jobEntities.spawnCoords = spawnCoords
                    lobby.jobEntities.collectionData = collectionData
                    lobby.jobEntities.plate = plate
                    spawnedSuccessfully = true
                end
            end
        elseif mission.jobType == "electrician" then
            spawnCoords = GetFreeSpawnPoint(source, Config.Electrician.VehicleSpawnCoords)
            if spawnCoords then
                local model = Config.Electrician.VehicleModel or "utilityvan"
                local elecHash = type(model) == "string" and GetHashKey(model) or model
                local truck = CreateVehicle(elecHash, spawnCoords.x, spawnCoords.y, spawnCoords.z + 0.2, spawnCoords.w, true, true)
                local timeout = 10000
                while not DoesEntityExist(truck) and timeout > 0 do Wait(100); timeout = timeout - 100 end
                if DoesEntityExist(truck) then
                    SetVehicleNumberPlateText(truck, "ELEC" .. math.random(1000, 9999))
                    lobby.jobEntities.vehicleNetId = NetworkGetNetworkIdFromEntity(truck)
                    lobby.jobEntities.spawnCoords = spawnCoords
                    lobby.jobEntities.repairData = SelectRepairPointsForMission(mission.repairAmount or 5)
                    spawnedSuccessfully = true
                end
            end
        elseif mission.jobType == "farming" then
            spawnedSuccessfully = true -- Farming handles its own entity logic usually or is interaction based
        end
        
        if spawnedSuccessfully then
            UpdateLobbyForClients(lobby.id)
            Wait(300) -- Increased sync buffer

            for _, participant in pairs(lobby.participants) do
                local isServerOwner = (participant.id == lobby.ownerId)
                TriggerClientEvent("aty_jobpack:mission:start", participant.source, lobby, isServerOwner)
                
                if mission.jobType == "garbage" then
                    TriggerClientEvent("aty_jobpack:client:setGarbageTruck", participant.source, lobby.jobEntities.vehicleNetId, lobby.jobEntities.spawnCoords, lobby.jobEntities.collectionData, lobby.jobEntities.plate)
                end
                if mission.husbandryType == "cow" then
                    local diff = (mission.harvestAmount or 15) - exports.ox_inventory:GetItemCount(participant.source, "bucket")
                    if diff > 0 then modules.AddItem(participant.source, "bucket", diff) end
                end
            end
        else
            lobby.started = false
            lobby.phase = nil
            
            local errorMsg = _L("no_free_parking_slot")
            if spawnCoords then errorMsg = "Vehicle failed to spawn (Technical Error)" end
            
            shared.Notify(errorMsg, "error", source)
            for _, participant in pairs(lobby.participants) do
                TriggerClientEvent("aty_jobpack:mission:failedToStart", participant.source)
            end
            UpdateLobbyForClients(lobby.id)
        end
    end)
    
    return {success = true}
end

function CleanupMissionResources(lobby, mission)
    if not lobby or not lobby.jobEntities then return end
    
    if lobby.jobEntities.vehicleNetId then
        local veh = NetworkGetEntityFromNetworkId(lobby.jobEntities.vehicleNetId)
        if DoesEntityExist(veh) then DeleteEntity(veh) end
    end
    
    if lobby.jobEntities.trailerNetId then
        local trailer = NetworkGetEntityFromNetworkId(lobby.jobEntities.trailerNetId)
        if DoesEntityExist(trailer) then DeleteEntity(trailer) end
    end
    
    if lobby.jobEntities.boxesNetIds then
        for _, netId in ipairs(lobby.jobEntities.boxesNetIds) do
            local obj = NetworkGetEntityFromNetworkId(netId)
            if DoesEntityExist(obj) then DeleteEntity(obj) end
        end
    end
end

function TriggerClientResets(source, mission)
    if not mission or not mission.jobType then return end
    resetClientJob(source, mission.jobType)
    TriggerClientEvent("aty_jobpack:client:globalReset", source)
end

local function missionFinished(source, _client_mission, damage)
    local identifier = modules.GetIdentifier(source)
    local lobby = FindLobbyById(identifier)
    if lobby then
        local mission = nil
        for k, v in pairs(Missions) do
            if v.id == lobby.selectedMissionId then
                mission = v
                break
            end
        end
        if not mission then return false end
        
        if mission.jobType == "trucker" or mission.jobType == "delivery" or mission.jobType == "garbage" or mission.jobType == "electrician" then
            if lobby.phase ~= "COMPLETING" then
                print("[aty_jobpack] WARNING: Player " .. GetPlayerName(source) .. " attempted to trigger missionFinished for " .. mission.jobType .. " but phase is " .. tostring(lobby.phase))
                return false
            end
        elseif mission.jobType == "farming" then
            local duration = os.time() - (lobby.startTime or os.time())
            if duration < 60 then
                print("[aty_jobpack] WARNING: Player " .. GetPlayerName(source) .. " attempted to trigger missionFinished for farming too quickly! (" .. duration .. "s)")
                return false
            end
        end
        
        CleanupMissionResources(lobby, mission)
        
        local lobbyId = lobby.id
        Lobbies[lobbyId] = nil
        
        local duration = os.time() - (lobby.startTime or os.time())
        local participantCount = 0
        for _ in pairs(lobby.participants) do participantCount = participantCount + 1 end
        
        for k, v in pairs(lobby.participants) do
            local isOwner = (v.id == lobby.ownerId)
            
            pcall(function()
                AddExperience(v.source, mission)
                AddRewards(v.source, mission, damage, lobby.itemsLost)
                AddMissionHistory(v.source, mission, true, duration, participantCount, isOwner)
                
                SetTimeout(1000, function()
                    TriggerClientEvent("aty_jobpack:playerDataUpdated", v.source, PlayersData[v.id])
                end)
            end)
            
            TriggerClientResets(v.source, mission)
            TriggerClientEvent('aty_jobpack:lobby:remove', v.source)
        end
    end
    return true
end

function resetClientJob(source, jobType)
    local events = {
        garbage = "aty_jobpack:garbage:reset",
        electrician = "aty_jobpack:electrician:reset",
        trucker = "aty_jobpack:trucker:reset",
        delivery = "aty_jobpack:delivery:reset",
        farming = "aty_jobpack:farming:reset"
    }
    if events[jobType] then TriggerClientEvent(events[jobType], source) end
end

function FindLobbyById(id)
    if Lobbies[id] then return Lobbies[id] end
    for _, v in pairs(Lobbies) do
        for _, p in pairs(v.participants) do
            if p.id == id or p.source == id then return v end
        end
    end
    return nil
end

AddEventHandler("onResourceStop", function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for _, v in pairs(Lobbies) do
        if v.jobEntities then
            for _, k in pairs({"vehicleNetId", "trailerNetId"}) do
                if v.jobEntities[k] then
                    local ent = NetworkGetEntityFromNetworkId(v.jobEntities[k])
                    if DoesEntityExist(ent) then DeleteEntity(ent) end
                end
            end
            if v.jobEntities.boxesNetIds then
                for _, netId in ipairs(v.jobEntities.boxesNetIds) do
                    local ent = NetworkGetEntityFromNetworkId(netId)
                    if DoesEntityExist(ent) then DeleteEntity(ent) end
                end
            end
        end
    end
end)

Citizen.CreateThread(function()
    while modules == nil do 
        modules = exports["aty_lib"]:getModules()
        if modules then
            shared = exports["aty_lib"]:getShared()
        end
        Wait(100) 
    end

    modules.RegisterCallback("getFreeSpawnPoint", function(source, jobType)
        local spawnPoints = (jobType == "trucker") and Config.Trucker.VehicleSpawnCoords or Config.Delivery.VehicleSpawnCoords
        if not spawnPoints then return nil end
        return GetFreeSpawnPoint(source, spawnPoints)
    end)

    modules.RegisterCallback("startMission", function(source, lobbyId)
        local identifier = modules.GetIdentifier(source)
        if not Lobbies[lobbyId] then return {success = false, message = "Lobby not found"} end
        if Lobbies[lobbyId].ownerId ~= identifier then return {success = false, message = "Not lobby owner"} end
        local mission = GetMissionById(Lobbies[lobbyId].selectedMissionId)
        if not mission then return {success = false, message = "Mission not found"} end

        local result = GetPlayerJobData(source)
        if not result then return {success = false, message = "Player data not found"} end

        if GetLevelInfo(result.experience or 0) < (mission.minLevel or 1) then
            return {success = false, message = "Your level is not high enough"}
        end

        if mission.requiredTruck then
            local hasTruck = false
            for _, owned in ipairs(result.owned_trucks or {}) do
                if owned == mission.requiredTruck then hasTruck = true; break end
            end
            if not hasTruck then return {success = false, message = "You do not own the required truck"} end
        end
        if mission.players and mission.players.min and #Lobbies[lobbyId].participants < mission.players.min then
            return {success = false, message = "Not enough players"}
        end
        return StartMissionSession(source, lobbyId)
    end)

    modules.RegisterCallback("startSolo", function(source, missionId)
        local identifier = modules.GetIdentifier(source)
        if not identifier then return {success = false, message = "Invalid identifier"} end
        local result = GetPlayerJobData(source)
        if not result then return {success = false, message = "Player data not found"} end
        local mission = GetMissionById(missionId)
        if not mission then return {success = false, message = "Mission not found"} end

        -- Don't clobber a mission that's already running (would orphan its entities).
        if Lobbies[identifier] and Lobbies[identifier].started then
            return {success = false, message = "You already have an active mission"}
        end

        if GetLevelInfo(result.experience or 0) < (mission.minLevel or 1) then
            return {success = false, message = "Your level is not high enough"}
        end

        if mission.requiredTruck then
            local hasTruck = false
            for _, owned in ipairs(result.owned_trucks or {}) do
                if owned == mission.requiredTruck then hasTruck = true; break end
            end
            if not hasTruck then return {success = false, message = "You do not own the required truck"} end
        end
        Lobbies[identifier] = {
            id = identifier,
            name = result.name,
            ownerId = identifier,
            participants = {
                { id = identifier, name = result.name, source = source }
            },
            selectedMissionId = mission.id
        }
        return StartMissionSession(source, identifier)
    end)

    modules.RegisterCallback("missionFinished", function(source, mission, damage)
        return missionFinished(source, mission, damage)
    end)

    modules.RegisterCallback("farming:husbandryReward", function(source, data)
        local identifier = modules.GetIdentifier(source)
        local lobby = FindLobbyById(identifier)
        if not lobby then return false end
        
        local mission = GetMissionById(lobby.selectedMissionId)
        if not mission or mission.jobType ~= "farming" or mission.missionType ~= "husbandry" then return false end

        -- Cap collection to what the mission requires (prevents unlimited item/XP farming).
        local needed = mission.harvestAmount or 20
        lobby.husbandryCount = lobby.husbandryCount or 0
        if lobby.husbandryCount >= needed then return false end

        -- Verify the player is actually at the livestock area for this action type.
        local hped = GetPlayerPed(source)
        local pc = (hped and hped ~= 0) and GetEntityCoords(hped) or nil
        if pc then
            local nearArea = false
            if data.type == "cow" then
                for _, c in ipairs(Config.Farming.Livestock.Cows.Coords) do
                    if #(pc - vector3(c.x, c.y, c.z)) < 50.0 then nearArea = true; break end
                end
            elseif data.type == "chicken" then
                local z = Config.Farming.Livestock.Chickens.Zone
                if #(pc - vector3(z.center.x, z.center.y, z.center.z)) < (z.radius + 30.0) then nearArea = true end
            end
            if not nearArea then return false end
        end

        local rewardItem = nil
        local expAmount = 10
        
        if data.type == "chicken" then
            rewardItem = Config.Farming.Livestock.Chickens.RewardItem or "packaged_chicken"
        elseif data.type == "cow" then
            rewardItem = Config.Farming.Livestock.Cows.RewardItem or "milk_bucket"
        end
        
        if rewardItem then
            if data.type == "cow" then
                local hasBucket = exports.ox_inventory:GetItemCount(source, "bucket")
                if hasBucket > 0 then
                    exports.ox_inventory:RemoveItem(source, "bucket", 1)
                else
                    shared.Notify("You don't have a bucket!", "error", source)
                    return false
                end
            end
            
            modules.AddItem(source, rewardItem, 1)
            
            -- Manual XP addition for husbandry actions
            local result = GetPlayerJobData(source)
            if result then
                local currentXP = result.experience or 0
                local newXP = currentXP + expAmount
                PlayersData[identifier].experience = newXP
                dirtyPlayers[identifier] = true
                
                -- Update job specific XP
                if PlayersData[identifier].jobStats and PlayersData[identifier].jobStats.farming then
                    PlayersData[identifier].jobStats.farming.currentXP = (PlayersData[identifier].jobStats.farming.currentXP or 0) + expAmount
                end
                
                TriggerClientEvent("aty_jobpack:playerDataUpdated", source, PlayersData[identifier])
                shared.Notify(_L("xp_gained", expAmount), "success", source)
            end

            lobby.husbandryCount = lobby.husbandryCount + 1
            return true
        end

        return false
    end)

    modules.RegisterCallback("farming:deliverItem", function(source, itemName, amount)
        local identifier = modules.GetIdentifier(source)
        local lobby = FindLobbyById(identifier or "")
        if not lobby then return false end

        local mission = GetMissionById(lobby.selectedMissionId)
        if not (mission and mission.jobType == "farming" and mission.missionType == "husbandry") then return false end

        -- Deliver only once per mission.
        if lobby.husbandryDelivered then return false end

        -- Item and amount are derived server-side; never trusted from the client.
        local serverItem = mission.husbandryType == "cow" and "milk_bucket" or "packaged_chicken"
        local needed = mission.harvestAmount or 10

        local actualAmount = exports.ox_inventory:GetItemCount(source, serverItem)
        if actualAmount >= needed then
            exports.ox_inventory:RemoveItem(source, serverItem, needed)
            lobby.husbandryDelivered = true
            -- Payment/XP is granted once at mission completion (vehicle return) via
            -- missionFinished, matching the plowing missions and avoiding double rewards.
            return true
        else
            shared.Notify(_L("no_items_to_deliver") or "Missing items to deliver!", "error", source)
            return false
        end
    end)

    modules.RegisterCallback("aty_jobpack:server:lockPoint", function(source, data)
        local lobbyId = data.lobbyId
        local jobType = data.jobType
        local pointIndex = tonumber(data.pointIndex)
        local lobby = Lobbies[lobbyId]
        if not lobby then return false end
        
        local repairData = lobby.jobEntities and lobby.jobEntities.repairData
        local collectionData = lobby.jobEntities and lobby.jobEntities.collectionData
        
        local point = nil
        if jobType == "electrician" and repairData then
            point = repairData.selectedPoints[pointIndex]
        elseif jobType == "garbage" and collectionData then
            point = collectionData.selectedPoints[pointIndex]
        end
        
        if not point then return false end
        
        if jobType == "garbage" then return true end
        
        if point.occupiedBy and point.occupiedBy ~= source then
            return false, "Someone is already working here!"
        end
        
        point.occupiedBy = source
        UpdateLobbyForClients(lobbyId) -- Sync busy state to everyone
        return true
    end)


    modules.RegisterCallback("pointCollected", function(source, data)
        local lobbyId = data.lobbyId
        local lobby = Lobbies[lobbyId]
        if not lobby then return false end
        
        local pointIndex = tonumber(data.pointIndex)
        if not lobby.jobEntities or not lobby.jobEntities.collectionData or not lobby.jobEntities.collectionData.selectedPoints then
            return false
        end
        
        local isParticipant = false
        for _, p in pairs(lobby.participants) do
            if p.source == source then isParticipant = true; break end
        end
        if not isParticipant then
            print("[aty_jobpack] WARNING: Player " .. GetPlayerName(source) .. " attempted to collect point for lobby they are not in!")
            return false
        end
        
        local point = lobby.jobEntities.collectionData.selectedPoints[pointIndex]
        if not point or point.cleaned then return false end
        
        local ped = GetPlayerPed(source)
        local coords = GetEntityCoords(ped)
        local pointCoords = vector3(point.coords.x, point.coords.y, point.coords.z)
        if #(coords - pointCoords) > 15.0 then
            print("[aty_jobpack] WARNING: Player " .. GetPlayerName(source) .. " attempted to collect point from too far away! Distance: " .. #(coords - pointCoords))
            return false
        end
        
        -- Increment collection count for this dumpster (requires multiple bags usually)
        point.collectedCount = (point.collectedCount or 0) + 1
        
        lobby.trashCarriers = lobby.trashCarriers or {}
        lobby.trashCarriers[source] = true
        
        -- Check if dumpster is now empty (random bags per dumpster)
        local maxBags = point.totalBags or 1
        if point.collectedCount >= maxBags then
            point.cleaned = true
        end
        
        -- Sync garbage point state back to all lobby members
        for _, participant in pairs(lobby.participants) do
            TriggerClientEvent("aty_jobpack:garbage:syncPointState", participant.source, {
                pointIndex = pointIndex,
                collectedCount = point.collectedCount,
                cleaned = point.cleaned
            })
        end
        
        return true
    end)

    modules.RegisterCallback("trashCollected", function(source, data)
        local lobbyId = data.lobbyId
        local lobby = Lobbies[lobbyId]
        if not lobby then return false end
        
        if not lobby.trashCarriers or not lobby.trashCarriers[source] then
            -- Hacker detected, trying to collect trash without picking it up from a dumpster first!
            return false
        end
        lobby.trashCarriers[source] = nil
        
        local mission = GetMissionById(lobby.selectedMissionId)
        if not mission then return false end
        
        lobby.itemsDelivered = (lobby.itemsDelivered or 0) + 1
        
        local total = (lobby.jobEntities and lobby.jobEntities.collectionData and lobby.jobEntities.collectionData.totalBagsInMission) or mission.trashesAmount or 5
        local deliveredCount = lobby.itemsDelivered or 0

        if deliveredCount >= total then
            lobby.phase = "COMPLETING"
            local spawnCoords = lobby.jobEntities and lobby.jobEntities.spawnCoords
            for _, participant in pairs(lobby.participants) do
                TriggerClientEvent("aty_jobpack:client:garbage:startReturning", participant.source, spawnCoords)
                shared.Notify(_L("garbage_job_returning") or "Returning to base", "success", participant.source)
            end
        end
        
        UpdateLobbyForClients(lobby.id)
        
        return true, {deliveredCount = deliveredCount, total = total}
    end)

    modules.RegisterCallback("trashLost", function(source, data)
        local lobbyId = data.lobbyId
        local lobby = Lobbies[lobbyId]
        if not lobby then return false end
        
        local mission = GetMissionById(lobby.selectedMissionId)
        if not mission then return false end

        local deliveredCount = lobby.itemsDelivered or 0
        local lostCount = lobby.itemsLost or 0

        -- Only lose trash if there is actually trash in the truck
        if lostCount < deliveredCount then
            lobby.itemsLost = lostCount + 1
            UpdateLobbyForClients(lobby.id)
            return true, {lostCount = lobby.itemsLost}
        end
        
        return false
    end)

    modules.RegisterCallback("aty_jobpack:server:tryTakePackage", function(source, data)
        local lobbyId = type(data) == "table" and data.lobbyId or data
        local netId = type(data) == "table" and data.netId or nil
        local lobby = Lobbies[lobbyId]
        if not lobby then return false end

        -- Security: only members of this lobby may pick up its packages.
        local isParticipant = false
        for _, p in pairs(lobby.participants) do
            if p.source == source then isParticipant = true; break end
        end
        if not isParticipant then return false end

        if netId then
            -- Ground Pickup Coordination
            local found = false
            if lobby.jobEntities and lobby.jobEntities.boxesNetIds then
                for i, nid in ipairs(lobby.jobEntities.boxesNetIds) do
                    if nid == netId then
                        table.remove(lobby.jobEntities.boxesNetIds, i)
                        found = true
                        break
                    end
                end
            end
            
            if not found then return false end
            
            lobby.busyProps = lobby.busyProps or {}
            lobby.busyProps[netId] = source
        else
            -- Truck Unloading Coordination (Only one person can carry at a time)
            if lobby.phase ~= "DELIVERING" then return false end
            
            if lobby.isCarrying and lobby.isCarrying ~= source then
                return false
            end
            
            local mission = GetMissionById(lobby.selectedMissionId)
            local totalToTake = 0
            if mission then
                if mission.trailer then totalToTake = 1 else totalToTake = lobby.itemsLoaded or 0 end
            end
            
            lobby.itemsTakenFromTruck = lobby.itemsTakenFromTruck or 0
            if lobby.itemsTakenFromTruck >= totalToTake then
                return false
            end
            
            lobby.itemsTakenFromTruck = lobby.itemsTakenFromTruck + 1
            lobby.isCarrying = source
        end
        
        UpdateLobbyForClients(lobbyId)
        
        return true
    end)

    RegisterNetEvent("aty_jobpack:server:reportJobAction", function(data)
        local source = source
        local lobbyId = data.lobbyId
        local lobby = Lobbies[lobbyId]
        if not lobby or not lobby.started then return end

        -- Security: only members of this lobby may report actions for it.
        local isParticipant = false
        for _, p in pairs(lobby.participants) do
            if p.source == source then isParticipant = true; break end
        end
        if not isParticipant then
            print(("[aty_jobpack] WARNING: %s reported a job action for a lobby they are not in"):format(GetPlayerName(source) or source))
            return
        end

        local mission = GetMissionById(lobby.selectedMissionId)
        if not mission then return end

        local ped = GetPlayerPed(source)
        local pCoords = (ped and ped ~= 0) and GetEntityCoords(ped) or nil

        local needsSync = false
        if data.action == "LOAD_ITEM" then
            if lobby.phase ~= "LOADING" then return end
            -- Loading happens at the mission vehicle; verify the player is near it.
            if pCoords and lobby.jobEntities and lobby.jobEntities.vehicleNetId then
                local veh = NetworkGetEntityFromNetworkId(lobby.jobEntities.vehicleNetId)
                if veh and veh ~= 0 and DoesEntityExist(veh) then
                    local vc = GetEntityCoords(veh)
                    if (vc.x ~= 0.0 or vc.y ~= 0.0) and #(pCoords - vc) > 40.0 then return end
                end
            end

            local netId = data.netId
            if netId then
                lobby.processedProps = lobby.processedProps or {}
                if lobby.processedProps[netId] then return end
                lobby.processedProps[netId] = true
                lobby.busyProps[netId] = nil
                
                local ent = NetworkGetEntityFromNetworkId(netId)
                if DoesEntityExist(ent) then DeleteEntity(ent) end
            end

            lobby.isCarrying = nil

            lobby.itemsLoaded = (lobby.itemsLoaded or 0) + 1
            
            local total = 0
            if mission.jobType == "delivery" then
                total = mission.loadAmount or 5
            elseif mission.jobType == "trucker" then
                if mission.trailer then total = 1 else total = mission.loadAmount or 5 end
            end
    
            if lobby.itemsLoaded >= total then lobby.phase = "DELIVERING" end
            shared.Notify(_L("item_loaded", lobby.itemsLoaded, total), "success", source)
            needsSync = true
        elseif data.action == "RETURN_TO_TRUCK" then
            if lobby.phase ~= "DELIVERING" then return end
            if lobby.isCarrying ~= source then return end
            if lobby.itemsTakenFromTruck and lobby.itemsTakenFromTruck > 0 then
                lobby.itemsTakenFromTruck = lobby.itemsTakenFromTruck - 1
            end
            lobby.isCarrying = nil
            needsSync = true
        elseif data.action == "DELIVER_ITEM" then
            if lobby.phase ~= "DELIVERING" then return end
            -- Verify the player is actually near the current delivery destination.
            if pCoords then
                local dc = nil
                if mission.jobType == "trucker" then
                    local di = lobby.missionData and lobby.missionData.destinationIndex
                    dc = di and Config.Trucker.Destinations[di]
                elseif mission.jobType == "delivery" then
                    local idxs = lobby.missionData and lobby.missionData.destinationIndices
                    local cur = (lobby.itemsDelivered or 0) + 1
                    dc = idxs and idxs[cur] and Config.Delivery.Destinations[idxs[cur]]
                end
                if dc and #(pCoords - vector3(dc.x, dc.y, dc.z)) > 40.0 then return end
            end

            local netId = data.netId
            if netId then
                lobby.processedProps = lobby.processedProps or {}
                if lobby.processedProps[netId] then return end
                lobby.processedProps[netId] = true
                lobby.busyProps[netId] = nil
                
                local ent = NetworkGetEntityFromNetworkId(netId)
                if DoesEntityExist(ent) then DeleteEntity(ent) end
            end

            lobby.itemsDelivered = (lobby.itemsDelivered or 0) + 1
            lobby.isCarrying = nil
            local total = 0
            if mission.jobType == "delivery" then
                total = (lobby.missionData and lobby.missionData.destinationIndices and #lobby.missionData.destinationIndices) or mission.totalDeliveries or 5
            elseif mission.jobType == "trucker" then
                if mission.trailer then total = 1 else total = mission.loadAmount or 5 end
            end
            
            if lobby.itemsDelivered >= total then 
                lobby.phase = "COMPLETING" 
                local returnEvent = mission.jobType .. ":startReturning"
                for _, p in pairs(lobby.participants) do
                    TriggerClientEvent("aty_jobpack:client:" .. returnEvent, p.source, lobby.jobEntities.spawnCoords)
                    shared.Notify(_L("all_packages_delivered"), "success", p.source)
                end
            else
                shared.Notify(_L("item_delivered", lobby.itemsDelivered, total), "success", source)
            end
            needsSync = true
        elseif data.action == "STOP_CARRYING" then
            local netId = data.netId
            if netId then
                lobby.busyProps[netId] = nil
            end
            lobby.isCarrying = nil
            needsSync = true
        elseif data.action == "REPAIR_ELECTRIC" then
            local pointIndex = tonumber(data.pointIndex)
            local repairData = lobby.jobEntities and lobby.jobEntities.repairData
            if repairData and repairData.selectedPoints then
                local point = repairData.selectedPoints[pointIndex]
                if point and point.repaired then return end -- Already repaired, skip

                if point then
                    -- Verify the player is actually near the repair point.
                    if pCoords and #(pCoords - vector3(point.coords.x, point.coords.y, point.coords.z)) > 15.0 then return end
                    point.repaired = true
                    lobby.itemsDelivered = (lobby.itemsDelivered or 0) + 1
                end
            else
                -- Fallback for legacy missions or unexpected data structure
                lobby.itemsDelivered = (lobby.itemsDelivered or 0) + 1
            end
            local total = (repairData and repairData.spawnedAmount) or mission.repairAmount or 5
            if lobby.itemsDelivered >= total then 
                lobby.phase = "COMPLETING"
                local spawnCoords = lobby.jobEntities and lobby.jobEntities.spawnCoords
                for _, p in pairs(lobby.participants) do
                    TriggerClientEvent("aty_jobpack:client:electrician:startReturning", p.source, spawnCoords)
                    shared.Notify(_L("all_repairs_complete"), "success", p.source)
                end
            else
                shared.Notify(_L("repair_successful"), "success", source)
            end
            needsSync = true
        end
        
        if needsSync then
            UpdateLobbyForClients(lobbyId)
        end
    end)

    RegisterNetEvent("aty_jobpack:server:unlockPoint", function(data)
        local source = source
        local lobbyId = data.lobbyId
        local jobType = data.jobType
        local pointIndex = tonumber(data.pointIndex)
        local lobby = Lobbies[lobbyId]
        if not lobby then return end
        
        local repairData = lobby.jobEntities and lobby.jobEntities.repairData
        local collectionData = lobby.jobEntities and lobby.jobEntities.collectionData
        
        local point = nil
        if jobType == "electrician" and repairData then
            point = repairData.selectedPoints[pointIndex]
        elseif jobType == "garbage" and collectionData then
            point = collectionData.selectedPoints[pointIndex]
        end
        
        if not point then return end
        
        -- Only unlock if it's OURS or if we're force unlocking (admin/disband)
        if point.occupiedBy == source then
            point.occupiedBy = nil
            UpdateLobbyForClients(lobbyId)
        end
    end)

    RegisterNetEvent("aty_jobpack:server:finishMission", function(lobbyId)
        local source = source
        local lobby = Lobbies[lobbyId]
        if not lobby then return end
        
        missionFinished(source)
    end)
end)