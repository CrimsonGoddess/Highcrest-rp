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
JobData.vehicles = JobData.vehicles or {}

local spawnedCrops = {}
local targetZones = {}
local husbandryBlips = {}
local routeBlip = nil
local returnBlip = nil
local tractorBlip = nil
local currentCheckpoint = 1
local function ClearCrops()
    for _, prop in ipairs(spawnedCrops) do
        if DoesEntityExist(prop) then DeleteEntity(prop) end
    end
    spawnedCrops = {}
end

local function CleanupFarmingResources()
    if routeBlip and DoesBlipExist(routeBlip) then RemoveBlip(routeBlip) end
    if returnBlip and DoesBlipExist(returnBlip) then RemoveBlip(returnBlip) end
    if tractorBlip and DoesBlipExist(tractorBlip) then RemoveBlip(tractorBlip) end
    routeBlip, returnBlip, tractorBlip = nil, nil, nil

    for _, blip in ipairs(husbandryBlips) do
        if DoesBlipExist(blip) then RemoveBlip(blip) end
    end
    husbandryBlips = {}

    ClearCrops()

    if JobData.vehicles then
        for _, v in ipairs(JobData.vehicles) do
            if DoesEntityExist(v) then DeleteEntity(v) end
        end
        JobData.vehicles = {}
    end

    for k, v in pairs(targetZones) do
        RemoveTargetZone(k)
    end
    targetZones = {}
    
    SetWaypointOff()
    ClearGpsMultiRoute()
    SendNUIMessage({ action = "updateProgress", progress = { visible = false } })
end

local function SpawnCrops(amount, visualOnly, targetField)
    ClearCrops()
    
    local fields = Config.Farming.Fields
    if not fields or #fields == 0 then return end
    
    local field = targetField or fields[1]

    local model = "prop_veg_crop_04" -- Or similar crop prop
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(10) end

    local checkpoints = field.checkpoints
    
    for i, cp in ipairs(checkpoints) do
        local x = cp.x
        local y = cp.y
        local z = cp.z 
        
        local foundGround, groundZ = GetGroundZFor_3dCoord(x, y, z + 50.0, false)
        if foundGround then 
            z = groundZ 
        end

        local prop = CreateObject(GetHashKey(model), x, y, z, true, true, false)
        
        if DoesEntityExist(prop) then
             SetEntityCoords(prop, x, y, z, false, false, false, false)
             
             FreezeEntityPosition(prop, true)
             table.insert(spawnedCrops, prop)
        end
    end
end

function HarvestCrop(prop, index)
    if not JobData.inJob then return end
    
    local ped = PlayerPedId()
    TaskStartScenarioInPlace(ped, "world_human_gardener_plant", 0, true)
    
    Wait(3000) -- 3 seconds harvest time
    ClearPedTasks(ped)
    
    if DoesEntityExist(prop) then
        if EnsureControl(prop) then
            DeleteEntity(prop)
        end
        
        if Config.Target then
            RemoveTargetZone("farming_crop_" .. index)
        end
        
        modules.TriggerCallback("farming:harvestedItem", { lobbyId = Lobby.id })
    end
end

local function StartHusbandryJob(mission, lobby)
    local husbandryType = mission.husbandryType
    local collectedAmount = 0
    local neededAmount = mission.harvestAmount or 20
    local startDelivery = false
    
    SendNUIMessage({ action = "updateProgress", progress = { visible = true, label = _L(husbandryType == "cow" and "ui_milking_cows" or "ui_catching_chickens"), current = 0, max = neededAmount } })
    shared.Notify(_L(husbandryType == "cow" and "go_to_cows" or "go_to_chickens"), 'info')

    local animals = {}
    if husbandryType == "cow" then
        local cfg = Config.Farming.Livestock.Cows
        for i, coord in ipairs(cfg.Coords) do
            local model = GetHashKey(cfg.Model)
            modules.LoadModel(model)
            local cow = CreatePed(28, model, coord.x, coord.y, coord.z - 1.0, coord.w, true, true)
            FreezeEntityPosition(cow, true); table.insert(JobData.vehicles, cow)
            table.insert(animals, {entity = cow, lastAction = 0, coords = coord})
            
            local blip = AddBlipForEntity(cow); SetBlipSprite(blip, 141); SetBlipColour(blip, 2); SetBlipScale(blip, 0.5)
            BeginTextCommandSetBlipName("STRING"); AddTextComponentString(_L("milk_cow")); EndTextCommandSetBlipName(blip)
            table.insert(husbandryBlips, blip)
        end
    elseif husbandryType == "chicken" then
        local cfg = Config.Farming.Livestock.Chickens
        local spawnOneChicken
        spawnOneChicken = function()
            local model = GetHashKey(cfg.Model)
            RequestModel(model)
            local timeout = 0
            while not HasModelLoaded(model) and timeout < 100 do Wait(100); timeout = timeout + 1 end

            local angle = math.random() * 2 * math.pi
            local r = math.sqrt(math.random()) * cfg.Zone.radius
            local x = cfg.Zone.center.x + r * math.cos(angle)
            local y = cfg.Zone.center.y + r * math.sin(angle)
            local baseZ = cfg.Zone.center.z

            local gz = baseZ
            for attempt = 1, 5 do
                local found, groundZ = GetGroundZFor_3dCoord(x, y, baseZ + 100.0, false)
                if found and groundZ ~= 0.0 then
                    gz = groundZ
                    break
                end
                Wait(200)
            end

            local chicken = CreatePed(28, model, x, y, gz + 0.5, math.random(0, 360) * 1.0, true, true)
            local waitTime = 0
            while not DoesEntityExist(chicken) and waitTime < 50 do Wait(100); waitTime = waitTime + 1 end

            if DoesEntityExist(chicken) then
                PlaceObjectOnGroundProperly(chicken)
                TaskWanderStandard(chicken, 10.0, 10)
                table.insert(JobData.vehicles, chicken)
                local blip = AddBlipForEntity(chicken)
                SetBlipSprite(blip, 1); SetBlipColour(blip, 46); SetBlipScale(blip, 0.6)
                table.insert(husbandryBlips, blip)
            end
            return chicken
        end

        for i = 1, cfg.MaxChickens do
            local entity = spawnOneChicken()
            if DoesEntityExist(entity) then
                table.insert(animals, { entity = entity })
            end
        end

        -- Yakalama sonrasi yeni tavuk spawn eden yardimci fonksiyon
        local function respawnChickenAt(index)
            Citizen.CreateThread(function()
                Wait(2000) -- kisa gecikme ile yeniden spawn
                if not JobData.inJob then return end
                local newChicken = spawnOneChicken()
                if DoesEntityExist(newChicken) then
                    animals[index] = { entity = newChicken }
                end
            end)
        end

        -- respawnChickenAt global degil, ama animals scope'u sayesinde erisilebilir
        -- Yakalama kodunda kullanmak icin animals tablosuna referans olarak ekle
        animals._respawn = respawnChickenAt
    end

    while JobData.inJob do
        local sleep = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)

        for i, animal in ipairs(animals) do
            if DoesEntityExist(animal.entity) then
                local aCoords = GetEntityCoords(animal.entity)
                local dist = #(coords - aCoords)
                local zoneName = "farming_husbandry_" .. i

                if dist < 15.0 then
                    sleep = 0
                    if Config.Markers then
                        DrawMarker(2, aCoords.x, aCoords.y, aCoords.z + 1.2, 0, 0, 0, 0, 180.0, 0, 0.4, 0.4, 0.4, 255, 255, 0, 200, true, true, 2, false, nil, nil, false)
                    end
                    
                    if Config.Target and not targetZones[zoneName] then
                        AddTargetCircleZone(zoneName, aCoords, 2.0, {
                            label = _L(husbandryType == "cow" and "target_milk_cow" or "target_catch_chicken"), icon = "fas fa-hand-holding",
                            onSelect = function()
                                if IsPedInAnyVehicle(ped, true) then shared.Notify(_L("exit_vehicle"), 'error'); return end
                                if husbandryType == "cow" then
                                    if GetGameTimer() - (animal.lastAction or 0) < Config.Farming.Livestock.Cows.Cooldown then shared.Notify(_L("cow_tired"), 'error'); return end
                                    modules.LoadAnimDict("random@train_tracks"); TaskPlayAnim(ped, "random@train_tracks", "idle_e", 8.0, -8.0, -1, 1, 0, false, false, false)
                                    if lib.skillCheck({'easy', 'easy', 'medium'}, {'e', 'w', 's', 'd', 'a'}) then
                                        animal.lastAction = GetGameTimer(); collectedAmount = collectedAmount + 1; modules.TriggerCallback("farming:husbandryReward", { type = "cow" })
                                        SendNUIMessage({ action = "updateProgress", progress = { current = collectedAmount } }); shared.Notify(_L("cow_milked", collectedAmount, neededAmount), 'success')
                                    else shared.Notify(_L("milking_failed"), 'error') end
                                    ClearPedTasks(ped)
                                else -- chicken
                                    SetHeadingToCoord(ped, aCoords); TaskPlayAnim(ped, 'move_jump', 'dive_start_run', 8.0, -8.0, -1, 0, 0.0, 0, 0, 0); Wait(1500)
                                    if math.random(1, 100) <= Config.Farming.Livestock.Chickens.CatchChance then
                                        DeleteEntity(animal.entity)
                                        animal.entity = 0  -- gecici olarak gecersiz yap
                                        collectedAmount = collectedAmount + 1
                                        modules.TriggerCallback("farming:husbandryReward", { type = "chicken" })
                                        SendNUIMessage({ action = "updateProgress", progress = { current = collectedAmount } }); shared.Notify(_L("chicken_caught", collectedAmount, neededAmount), 'success')
                                        -- Yeni tavuk spawn et (gorev bitmemisse)
                                        if collectedAmount < neededAmount and animals._respawn then
                                            animals._respawn(i)
                                        end
                                    else shared.Notify(_L("chicken_escaped"), 'error'); TaskSmartFleePed(animal.entity, ped, 100.0, -1, false, false) end
                                end
                                if collectedAmount >= neededAmount then
                                    for _, a in ipairs(animals) do
                                        if DoesEntityExist(a.entity) then DeleteEntity(a.entity) end
                                    end
                                    for _, b in ipairs(husbandryBlips) do
                                        if DoesBlipExist(b) then RemoveBlip(b) end
                                    end
                                    husbandryBlips = {}
                                    SendNUIMessage({ action = "updateProgress", progress = { visible = false } })
                                    -- Defer delivery to after the collection loop exits so it
                                    -- isn't torn down by the loop's cleanup (was deleting the van).
                                    startDelivery = true
                                end
                            end,
                            canInteract = function() return not IsPedInAnyVehicle(PlayerPedId(), true) end
                        })
                        targetZones[zoneName] = true
                    elseif not Config.Target and dist < 2.5 then
                        modules.DrawText3D(aCoords.x, aCoords.y, aCoords.z + 0.5, _L(husbandryType == "cow" and "milk_cow" or "catch_chicken"))
                        if IsControlJustPressed(0, 38) then
                            if IsPedInAnyVehicle(ped, true) then
                                shared.Notify(_L("exit_vehicle"), 'error')
                                goto continueAnimalLoop
                            end

                            if husbandryType == "cow" then
                                if GetGameTimer() - (animal.lastAction or 0) < Config.Farming.Livestock.Cows.Cooldown then
                                    shared.Notify(_L("cow_tired"), 'error')
                                    goto continueAnimalLoop
                                end
                                modules.LoadAnimDict("random@train_tracks")
                                TaskPlayAnim(ped, "random@train_tracks", "idle_e", 8.0, -8.0, -1, 1, 0, false, false, false)
                                if lib.skillCheck({'easy', 'easy', 'medium'}, {'e', 'w', 's', 'd', 'a'}) then
                                    animal.lastAction = GetGameTimer()
                                    collectedAmount = collectedAmount + 1
                                    modules.TriggerCallback("farming:husbandryReward", { type = "cow" })
                                    SendNUIMessage({ action = "updateProgress", progress = { current = collectedAmount } })
                                    shared.Notify(_L("cow_milked", collectedAmount, neededAmount), 'success')
                                else
                                    shared.Notify(_L("milking_failed"), 'error')
                                end
                                ClearPedTasks(ped)
                            else
                                SetHeadingToCoord(ped, aCoords)
                                TaskPlayAnim(ped, 'move_jump', 'dive_start_run', 8.0, -8.0, -1, 0, 0.0, 0, 0, 0)
                                Wait(1500)
                                if math.random(1, 100) <= Config.Farming.Livestock.Chickens.CatchChance then
                                    DeleteEntity(animal.entity)
                                    animal.entity = 0  -- gecici olarak gecersiz yap
                                    collectedAmount = collectedAmount + 1
                                    modules.TriggerCallback("farming:husbandryReward", { type = "chicken" })
                                    SendNUIMessage({ action = "updateProgress", progress = { current = collectedAmount } })
                                    shared.Notify(_L("chicken_caught", collectedAmount, neededAmount), 'success')
                                    -- Yeni tavuk spawn et (gorev bitmemisse)
                                    if collectedAmount < neededAmount and animals._respawn then
                                        animals._respawn(i)
                                    end
                                else
                                    shared.Notify(_L("chicken_escaped"), 'error')
                                    TaskSmartFleePed(animal.entity, ped, 100.0, -1, false, false)
                                end
                            end

                            if collectedAmount >= neededAmount then
                                -- Hayvanları ve blipleri temizle
                                for _, a in ipairs(animals) do
                                    if DoesEntityExist(a.entity) then DeleteEntity(a.entity) end
                                end
                                for _, b in ipairs(husbandryBlips) do
                                    if DoesBlipExist(b) then RemoveBlip(b) end
                                end
                                husbandryBlips = {}
                                SendNUIMessage({ action = "updateProgress", progress = { visible = false } })
                                startDelivery = true
                                break
                            end
                            ::continueAnimalLoop::
                        end
                    end
                elseif targetZones[zoneName] then RemoveTargetZone(zoneName); targetZones[zoneName] = nil end
            end
        end
        if collectedAmount >= neededAmount then break end
        Wait(sleep)
    end
    if startDelivery then
        -- StartHusbandryDelivery owns its own lifecycle and cleanup.
        StartHusbandryDelivery(mission)
    else
        CleanupFarmingResources()
    end
end

function SetHeadingToCoord(entity, targetCoords)
    local pCoords = GetEntityCoords(entity); local dx = targetCoords.x - pCoords.x; local dy = targetCoords.y - pCoords.y
    -- Lua 5.4 removed math.atan2; the two-argument form of math.atan replaces it.
    SetEntityHeading(entity, -math.deg(math.atan(dx, dy)))
end

function FarmingJob(mission, lobby)
    local currentLobby = lobby or Lobby

    if not currentLobby or not currentLobby.started then
        JobData.inJob = false
        return
    end

    CleanupFarmingResources()
    JobData.inJob = true

    if mission.missionType == "husbandry" then
        StartHusbandryJob(mission, currentLobby)
    else
        StartFarmingMission(mission, currentLobby)
    end
end

function StartFarmingMission(mission, lobby)
    local field = Config.Farming.Fields[mission.fieldId or 1] or Config.Farming.Fields[1]
    local checkpoints = field.checkpoints
    local totalCheckpoints = #checkpoints
    local currentCheckpoint = 1
    local stage = "plow" -- plow, seed, exchange, harvest, return_harvester

    local tractor = SpawnJobVehicle(Config.Farming.TractorModel, Config.Farming.VehicleSpawnCoords)
    if not DoesEntityExist(tractor) then
        shared.Notify(_L("no_parking_space"), 'error')
        modules.TriggerCallback('leaveJob', lobby.id)
        JobData.inJob = false
        return
    end

    table.insert(JobData.vehicles, tractor)
    shared.KeyExport(tractor, GetVehicleNumberPlateText(tractor))
    shared.SetFuel(tractor, 100.0)

    tractorBlip = AddBlipForEntity(tractor)
    SetBlipSprite(tractorBlip, 67); SetBlipColour(tractorBlip, 2)
    BeginTextCommandSetBlipName("STRING"); AddTextComponentString(_L("blip_tractor")); EndTextCommandSetBlipName(tractorBlip)

    local trailer = nil
    if Config.Farming.TrailerModel then
        local trailerModel = GetHashKey(Config.Farming.TrailerModel)
        modules.LoadModel(trailerModel)
        local offset = GetOffsetFromEntityInWorldCoords(tractor, 0.0, -8.0, 0.0)
        trailer = CreateVehicle(trailerModel, offset.x, offset.y, offset.z, GetEntityHeading(tractor) - 90.0, true, true)
        if DoesEntityExist(trailer) then
            table.insert(JobData.vehicles, trailer)
            shared.Notify(_L("attach_trailer_plow"), 'info')
        end
    end

    SendNUIMessage({ action = "updateProgress", progress = { visible = true, label = _L("ui_plowing"), current = 0, max = totalCheckpoints } })

    while JobData.inJob do
        local sleep = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)

        if stage == "plow" or stage == "seed" or stage == "harvest" then
            if currentCheckpoint <= totalCheckpoints then
                local cpCoords = checkpoints[currentCheckpoint]
                local dist = #(coords - cpCoords)
                local markerColor = {r=255, g=255, b=0} -- Standardized Yellow

                if dist < 30.0 then
                    sleep = 0
                    if Config.Markers then
                        DrawMarker(stage == "seed" and 2 or 23, cpCoords.x, cpCoords.y, stage == "seed" and cpCoords.z + 0.5 or cpCoords.z, 0, 0, 0, 0, stage == "seed" and 180.0 or 0, 0, stage == "seed" and 0.5 or 5.0, stage == "seed" and 0.5 or 5.0, stage == "seed" and 0.5 or 1.0, 255, 255, 0, 200, true, true, 2, false, nil, nil, false)
                    end

                    if stage == "seed" and dist < 2.0 and not IsPedInAnyVehicle(ped, false) then
                        local zoneName = "farming_seed_" .. currentCheckpoint
                        if Config.Target and not targetZones[zoneName] then
                            AddTargetCircleZone(zoneName, cpCoords, 2.0, {
                                label = _L("target_drop_seed") or "Drop Seed", icon = "fas fa-leaf",
                                onSelect = function()
                                    TaskStartScenarioInPlace(ped, "world_human_gardener_plant", 0, true); Wait(4000); ClearPedTasks(ped)
                                    currentCheckpoint = currentCheckpoint + 1
                                    SendNUIMessage({ action = "updateProgress", progress = { visible = true, label = _L("ui_seeding"), current = currentCheckpoint - 1, max = totalCheckpoints } })
                                    RemoveTargetZone(zoneName); targetZones[zoneName] = nil
                                end
                            })
                            targetZones[zoneName] = true
                        elseif not Config.Target then
                            modules.DrawText3D(cpCoords.x, cpCoords.y, cpCoords.z + 0.5, "[E] | " .. _L("drop_seed"))
                            if IsControlJustPressed(0, 38) then
                                TaskStartScenarioInPlace(ped, "world_human_gardener_plant", 0, true); Wait(4000); ClearPedTasks(ped)
                                currentCheckpoint = currentCheckpoint + 1
                                SendNUIMessage({ action = "updateProgress", progress = { visible = true, label = _L("ui_seeding"), current = currentCheckpoint - 1, max = totalCheckpoints } })
                            end
                        end
                    end
                end

                if (stage == "plow" or stage == "harvest") and dist < 5.0 then
                    local veh = GetVehiclePedIsIn(ped, false)
                    local isCorrect = (stage == "plow" and veh == tractor) or (stage == "harvest" and veh == JobData.harvester)
                    if isCorrect then
                        if GetEntitySpeed(veh) * 3.6 <= (Config.Farming.MaxSpeed or 15.0) then
                            currentCheckpoint = currentCheckpoint + 1
                            if stage == "harvest" and spawnedCrops[currentCheckpoint-1] then DeleteEntity(spawnedCrops[currentCheckpoint-1]); spawnedCrops[currentCheckpoint-1] = nil end
                            SendNUIMessage({ action = "updateProgress", progress = { visible = true, label = _L("ui_" .. stage .. "ing"), current = currentCheckpoint - 1, max = totalCheckpoints } })
                        else modules.DrawText3D(cpCoords.x, cpCoords.y, cpCoords.z + 2.0, _L("plow_too_fast")) end
                    end
                end

                if not routeBlip then routeBlip = AddBlipForCoord(cpCoords.x, cpCoords.y, cpCoords.z); SetBlipSprite(routeBlip, 1); SetBlipRoute(routeBlip, true); SetBlipRouteColour(routeBlip, 2)
                elseif #(GetBlipCoords(routeBlip) - cpCoords) > 1.0 then RemoveBlip(routeBlip); routeBlip = nil end
            else
                if stage == "plow" then stage = "seed"; currentCheckpoint = 1; shared.Notify(_L("seed_field"), 'info')
                elseif stage == "seed" then
                    stage = "exchange"
                    if routeBlip then RemoveBlip(routeBlip); routeBlip = nil end
                    shared.Notify(_L("seed_complete"), 'success')
                    -- Biçerdöveri almak için geri dönüş noktasına blip ve waypoint ekle
                    if returnBlip and DoesBlipExist(returnBlip) then RemoveBlip(returnBlip) end
                    local ret = Config.Farming.VehicleSpawnCoords[1]
                    returnBlip = AddBlipForCoord(ret.x, ret.y, ret.z)
                    SetBlipSprite(returnBlip, 67); SetBlipColour(returnBlip, 2); SetBlipRoute(returnBlip, true); SetBlipRouteColour(returnBlip, 2)
                    BeginTextCommandSetBlipName("STRING"); AddTextComponentString(_L("return_tractor_for_harvester")); EndTextCommandSetBlipName(returnBlip)
                    SetNewWaypoint(ret.x, ret.y)
                elseif stage == "harvest" then
                    stage = "return_harvester"
                    if routeBlip then RemoveBlip(routeBlip); routeBlip = nil end
                    shared.Notify(_L("harvest_complete"), 'success')
                    -- Biçerdöveri iade etmek için geri dönüş noktasına blip ve waypoint ekle
                    if returnBlip and DoesBlipExist(returnBlip) then RemoveBlip(returnBlip) end
                    local ret = Config.Farming.VehicleSpawnCoords[1]
                    returnBlip = AddBlipForCoord(ret.x, ret.y, ret.z)
                    SetBlipSprite(returnBlip, 67); SetBlipColour(returnBlip, 2); SetBlipRoute(returnBlip, true); SetBlipRouteColour(returnBlip, 2)
                    BeginTextCommandSetBlipName("STRING"); AddTextComponentString(_L("return_harvester")); EndTextCommandSetBlipName(returnBlip)
                    SetNewWaypoint(ret.x, ret.y)
                end
            end
        elseif stage == "exchange" or stage == "return_harvester" then
            local ret = Config.Farming.VehicleSpawnCoords[1]
            local dist = #(coords - vector3(ret.x, ret.y, ret.z))
            if dist < 20.0 then
                sleep = 0
                if Config.Markers then
                    DrawMarker(1, ret.x, ret.y, ret.z - 1.0, 0,0,0, 0,0,0, 3.0, 3.0, 1.0, 255, 255, 0, 200, false, true, 2, false, nil, nil, false)
                end
                local isDriver = (stage == "exchange" and IsPedInVehicle(ped, tractor, false)) or (stage == "return_harvester" and IsPedInVehicle(ped, JobData.harvester, false))
                if dist < 4.0 and isDriver then
                    modules.DrawText3D(ret.x, ret.y, ret.z + 1.0, _L(stage == "exchange" and "return_tractor" or "return_harvester"))
                    if IsControlJustPressed(0, 38) then
                        if stage == "exchange" then
                            -- returnBlip'i temizle (artık biçerdöver blip'i gelecek)
                            if returnBlip and DoesBlipExist(returnBlip) then RemoveBlip(returnBlip); returnBlip = nil end
                            if DoesEntityExist(trailer) then DeleteEntity(trailer) end
                            if DoesEntityExist(tractor) then DeleteEntity(tractor) end
                            JobData.harvester = SpawnJobVehicle(Config.Farming.HarvesterModel, Config.Farming.VehicleSpawnCoords, true)
                            table.insert(JobData.vehicles, JobData.harvester); 
                            shared.KeyExport(JobData.harvester, GetVehicleNumberPlateText(JobData.harvester)); 
                            shared.SetFuel(JobData.harvester, 100.0)
                            if tractorBlip then RemoveBlip(tractorBlip) end
                            tractorBlip = AddBlipForEntity(JobData.harvester); SetBlipSprite(tractorBlip, 67); SetBlipColour(tractorBlip, 2)
                            BeginTextCommandSetBlipName("STRING"); AddTextComponentString(_L("blip_harvester")); EndTextCommandSetBlipName(tractorBlip)
                            SpawnCrops(20, true, field); stage = "harvest"; currentCheckpoint = 1
                            shared.Notify(_L("harvester_spawned"), 'success')
                        else
                            -- returnBlip'i temizle
                            if returnBlip and DoesBlipExist(returnBlip) then RemoveBlip(returnBlip); returnBlip = nil end
                            modules.TriggerCallback('missionFinished', mission); JobData.inJob = false
                        end
                    end
                end
            end
        end
        Wait(sleep)
    end
    CleanupFarmingResources()
end

function SpawnJobVehicle(modelName, spawnPoints, isReverse)
    local model = GetHashKey(modelName)
    modules.LoadModel(model)
    local vehicle = nil
    for i=1, 5 do
        local sc = spawnPoints[math.random(1, #spawnPoints)]
        if not IsPositionOccupied(sc.x, sc.y, sc.z, 2.0, false, true, true, false, false, 0, false) then
            vehicle = CreateVehicle(model, sc.x, sc.y, sc.z, sc.w, true, true)
            if isReverse then SetEntityHeading(vehicle, GetEntityHeading(vehicle) + 180.0) end
            break
        end
        Wait(100)
    end
    return vehicle
end


-- Resource Stop Cleanup
AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        if JobData.vehicles then
            for _, v in ipairs(JobData.vehicles) do
                if DoesEntityExist(v) then DeleteEntity(v) end
            end
        end
    end
end)

-- Merged with definition above

function StartHusbandryDelivery(mission)
    local cfg = Config.Farming.Livestock.Delivery
    local spawnCoords = cfg.SpawnCoords
    if not JobData.inJob then return end
    
    local model = GetHashKey(cfg.VehicleModel)
    modules.LoadModel(model)
    local vehicle = CreateVehicle(model, spawnCoords.x, spawnCoords.y, spawnCoords.z, spawnCoords.w, true, true)
    
    local timeout = 0
    while not DoesEntityExist(vehicle) and timeout < 50 do Wait(100); timeout = timeout + 1 end
    if not DoesEntityExist(vehicle) then shared.Notify("Failed to spawn delivery vehicle!", 'error'); return end
    
    shared.SetFuel(vehicle, 100.0)
    shared.KeyExport(vehicle, GetVehicleNumberPlateText(vehicle))

    table.insert(JobData.vehicles, vehicle)
    shared.Notify(_L("get_in_vehicle"), 'success')
    local blip = AddBlipForEntity(vehicle)
    SetBlipSprite(blip, 225)
    SetBlipRoute(blip, true)
    
    while not IsPedInVehicle(PlayerPedId(), vehicle, false) and JobData.inJob do Wait(1000) end
    if not JobData.inJob then CleanupFarmingResources(); return end
    if DoesBlipExist(blip) then RemoveBlip(blip) end

    local destination = cfg.Destinations[math.random(#cfg.Destinations)]
    local dBlip = AddBlipForCoord(destination.x, destination.y, destination.z); SetBlipSprite(dBlip, 1); SetBlipColour(dBlip, 2); SetBlipRoute(dBlip, true)
    shared.Notify(_L("drive_destination"), 'info')
    
    local toDeliver = mission.harvestAmount or 10
    local deliveryItem = mission.husbandryType == "cow" and "milk_bucket" or "packaged_chicken"
    SendNUIMessage({ action = "updateProgress", progress = { visible = true, label = mission.husbandryType == "cow" and _L("deliver_milk") or _L("deliver_chickens"), current = 0, max = toDeliver } })

    local delivered = false
    while JobData.inJob and not delivered do
        local sleep = 1000; local ped = PlayerPedId(); local dist = #(GetEntityCoords(ped) - destination)
        if dist < 20.0 then
            sleep = 0
            if Config.Markers then
                DrawMarker(1, destination.x, destination.y, destination.z - 1.0, 0, 0, 0, 0, 0, 0, 3.0, 3.0, 1.0, 255, 255, 0, 200, false, true, 2, false, false, false, false)
            end
            if Config.Target and not targetZones["husbandry_delivery"] then
                AddTargetCircleZone("husbandry_delivery", destination, 4.0, {
                    label = _L("target_deliver_cargo") or "Deliver Cargo", icon = "fas fa-box-open",
                    onSelect = function()
                        if IsPedInVehicle(ped, vehicle, false) then shared.Notify(_L("exit_vehicle"), 'error'); return end
                        if modules.TriggerCallback("farming:deliverItem", deliveryItem, toDeliver) then
                            SendNUIMessage({ action = "updateProgress", progress = { current = toDeliver } }); shared.Notify(_L("mission_complete"), 'success'); delivered = true
                        end
                    end
                })
                targetZones["husbandry_delivery"] = true
            elseif not Config.Target and dist < 3.0 then
                modules.DrawText3D(destination.x, destination.y, destination.z, _L("deliver_cargo"))
                if IsControlJustPressed(0, 38) then
                    if IsPedInVehicle(ped, vehicle, false) then
                        shared.Notify(_L("exit_vehicle"), 'error')
                    elseif modules.TriggerCallback("farming:deliverItem", deliveryItem, toDeliver) then
                        SendNUIMessage({ action = "updateProgress", progress = { current = toDeliver } }); shared.Notify(_L("mission_complete"), 'success'); delivered = true
                    end
                end
            end
        end
        Wait(sleep)
    end
    
    if DoesBlipExist(dBlip) then RemoveBlip(dBlip) end
    if not JobData.inJob then CleanupFarmingResources(); return end

    local rBlip = AddBlipForCoord(spawnCoords.x, spawnCoords.y, spawnCoords.z); SetBlipSprite(rBlip, 1); SetBlipColour(rBlip, 2); SetBlipRoute(rBlip, true)
    shared.Notify(_L("return_vehicle_notify"), 'info'); SendNUIMessage({ action = "updateProgress", progress = { visible = false } })

    local returned = false
    while JobData.inJob and not returned do
        local sleep = 1000; local ped = PlayerPedId(); local dist = #(GetEntityCoords(ped) - vector3(spawnCoords.x, spawnCoords.y, spawnCoords.z))
        if dist < 15.0 then
            sleep = 0
            if Config.Markers then
                DrawMarker(1, spawnCoords.x, spawnCoords.y, spawnCoords.z - 1.0, 0, 0, 0, 0, 0, 0, 3.0, 3.0, 1.0, 255, 255, 0, 200, false, true, 2, false, false, false, false)
            end
            if Config.Target and not targetZones["husbandry_return"] then
                AddTargetCircleZone("husbandry_return", vector3(spawnCoords.x, spawnCoords.y, spawnCoords.z), 4.0, {
                    label = _L("target_return_vehicle") or "Return Vehicle", icon = "fas fa-check-circle",
                    onSelect = function()
                        if IsPedInVehicle(ped, vehicle, false) and GetPedInVehicleSeat(vehicle, -1) == ped then
                            DeleteEntity(vehicle)
                            modules.TriggerCallback('missionFinished', mission)
                            JobData.inJob = false
                            returned = true
                            SendNUIMessage({ action = 'removeLobby' })
                            RemoveBlip(rBlip)
                        end
                    end
                })
                targetZones["husbandry_return"] = true
            elseif not Config.Target then
                modules.DrawText3D(spawnCoords.x, spawnCoords.y, spawnCoords.z, _L("return_vehicle"))
                if IsControlJustPressed(0, 38) then
                    if IsPedInVehicle(ped, vehicle, false) and GetPedInVehicleSeat(vehicle, -1) == ped then
                        DeleteEntity(vehicle)
                        modules.TriggerCallback('missionFinished', mission)
                        JobData.inJob = false
                        returned = true
                        SendNUIMessage({ action = 'removeLobby' })
                        RemoveBlip(rBlip)
                    end
                end
            end
        end
        Wait(sleep)
    end

    CleanupFarmingResources()
end

RegisterNetEvent("aty_jobpack:farming:reset", function()
    CleanupFarmingResources()
    JobData.inJob = false
end)

