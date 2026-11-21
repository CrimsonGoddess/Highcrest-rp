while not modules do
    Wait(100)
end

local divingActive = false
local oxygenLevel = 0
local spawnedObjects = {}
local isNearDivingObject = false
local blips = {}
local currentDivingObject = nil
local oldPedComponentId = nil
local oldPedComponent = nil
local oldPedTexture = nil

-- Breath limit the player had before the dive, measured when it starts
local originalBreath = nil
local outOfAir = false
local airLeft = 0

-- The field of sunken items belongs to one zone. Boxes whose seabed was not loaded when they
-- were placed are kept here and dropped onto the bottom once the diver gets close.
local fieldZoneId = nil
local boxBlips = {}
local needsGround = {}

-- Ray-casting point-in-polygon test
local function IsPointInPolygon(x, y, points)
    local inside = false
    local j = #points

    for i = 1, #points do
        local pi, pj = points[i], points[j]
        if ((pi.y > y) ~= (pj.y > y))
            and (x < (pj.x - pi.x) * (y - pi.y) / (pj.y - pi.y) + pi.x) then
            inside = not inside
        end
        j = i
    end

    return inside
end

local function GetRandomPointInZone(zone)
    if not zone or not zone.coordinates or #zone.coordinates == 0 then return nil end
    local randomX, randomY

    if zone.zoneType == 'circle' then
        local center = zone.coordinates[1]
        local radius = tonumber(zone.radius) or 50.0
        local angle = math.random() * 2 * math.pi
        local r = math.sqrt(math.random()) * radius
        randomX = center.x + r * math.cos(angle)
        randomY = center.y + r * math.sin(angle)
    else
        if #zone.coordinates < 3 then return nil end

        local minX, maxX = zone.coordinates[1].x, zone.coordinates[1].x
        local minY, maxY = zone.coordinates[1].y, zone.coordinates[1].y

        for _, p in ipairs(zone.coordinates) do
            if p.x < minX then minX = p.x end
            if p.x > maxX then maxX = p.x end
            if p.y < minY then minY = p.y end
            if p.y > maxY then maxY = p.y end
        end

        -- Rejection sampling: the old code returned the raw bounding box, so on a
        -- concave (L-shaped) zone objects could land completely outside it.
        for _ = 1, 30 do
            local x = minX + math.random() * (maxX - minX)
            local y = minY + math.random() * (maxY - minY)

            if IsPointInPolygon(x, y, zone.coordinates) then
                randomX, randomY = x, y
                break
            end
        end

        if not randomX then return nil end
    end

    -- Cast from above the surface, through the water, down to the seabed. Collision far from
    -- the player is often not loaded yet; such a box gets a temporary height and is put on the
    -- bottom later (see needsGround).
    local surfaceZ = zone.coordinates[1].z
    local success, groundZ = GetGroundZFor_3dCoord(randomX, randomY, surfaceZ + 50.0, false)
    if not success then
        return vector3(randomX, randomY, surfaceZ - 10.0), surfaceZ
    end

    return vector3(randomX, randomY, groundZ), nil
end

local lastSpawnTime = 0
local RESPAWN_DELAY_MS = 120000

local function SpawnDivingObjects(zone)
    if #spawnedObjects > 0 then return end

    -- A field that was emptied by collecting does not come straight back. This used to run
    -- from the moment the field was spawned, so a field cleared for any other reason stayed
    -- gone for two minutes.
    if lastSpawnTime > 0 and (GetGameTimer() - lastSpawnTime) < RESPAWN_DELAY_MS then return end
    fieldZoneId = zone.id

    if blips and next(blips) then
        for k, v in pairs(blips) do
            RemoveBlip(v)
        end
        blips = {}
    end

    local amount = math.random(10, 15)
    for i = 1, amount do
        local pos, unsettledAt = GetRandomPointInZone(zone)
        if pos then
            local model = Config.Diving.PropModels[math.random(1, #Config.Diving.PropModels)]

            RequestModel(model)
            local timeout = 0
            while not HasModelLoaded(model) and timeout < 50 do
                Wait(10)
                timeout = timeout + 1
            end

            if HasModelLoaded(model) then
                local obj = CreateObject(model, pos.x, pos.y, pos.z, false, false, false)
                SetModelAsNoLongerNeeded(model)
                PlaceObjectOnGroundProperly(obj)
                FreezeEntityPosition(obj, true)
                table.insert(spawnedObjects, obj)

                local iconBlip = AddBlipForCoord(pos.x, pos.y, pos.z)
                SetBlipSprite(iconBlip, 1)
                SetBlipColour(iconBlip, 1)
                SetBlipScale(iconBlip, 0.5)
                SetBlipAsShortRange(iconBlip, true)
                BeginTextCommandSetBlipName("STRING")
                AddTextComponentString(_L("blip_diving_item"))
                EndTextCommandSetBlipName(iconBlip)

                table.insert(blips, iconBlip)
                boxBlips[obj] = iconBlip
                if unsettledAt then needsGround[obj] = { x = pos.x, y = pos.y, surfaceZ = unsettledAt } end
            else
                print("[aty_fishing] " .. _L("model_not_loaded") .. tostring(model))
            end
        end
    end
end

local function ClearDivingObjects()
    for _, obj in ipairs(spawnedObjects) do
        if DoesEntityExist(obj) then
            DeleteEntity(obj)
        end
    end

    if blips and next(blips) then
        for k, v in pairs(blips) do
            RemoveBlip(v)
        end
    end

    spawnedObjects = {}
    blips = {}
    boxBlips = {}
    needsGround = {}
    fieldZoneId = nil
end

-- Puts a box that was placed in mid-water onto the seabed, once collision there is loaded
local function SettleBox(obj, info, pCoords)
    local fromZ = math.max(pCoords.z, info.surfaceZ) + 50.0
    local ok, groundZ = GetGroundZFor_3dCoord(info.x, info.y, fromZ, false)
    if not ok then return end

    SetEntityCoords(obj, info.x, info.y, groundZ, false, false, false, false)
    PlaceObjectOnGroundProperly(obj)
    if boxBlips[obj] then SetBlipCoords(boxBlips[obj], info.x, info.y, groundZ) end
    needsGround[obj] = nil
end

local function StartDiving()
    if divingActive then
        -- Taking the gear off under water drowns the diver on the spot, same as an empty tank did
        if IsPedSwimmingUnderWater(PlayerPedId()) then
            shared.Notify(_L("diving_surface_first"), "error")
            return
        end
        StopDiving()
        return
    end
    
    local hasEquipment = modules.TriggerCallback("aty_fishing:checkDivingEquipment")
    if not hasEquipment then
        shared.Notify(_L("need_diving_equipment"), "error")
        return
    end

    divingActive = true
    outOfAir = false
    oxygenLevel = Config.Diving.OxygenTime

    -- Measured, not assumed: restored when the dive ends. 10s is only the fallback for a
    -- reading taken while already under water.
    local breath = GetPlayerUnderwaterTimeRemaining(PlayerId())
    if type(breath) == "number" and breath > 0 and not IsPedSwimmingUnderWater(PlayerPedId()) then
        originalBreath = breath
    else
        originalBreath = 10.0
    end
    
    SendNUIMessage({ action = 'setDivingState', state = true })
    SendNUIMessage({ action = 'setDivingOxygen', oxygen = 100 })

    shared.Notify(_L("diving_equipped", oxygenLevel), "success")
    SetEnableScuba(PlayerPedId(), true)
    SetPedMaxTimeUnderwater(PlayerPedId(), 1000.0)
    local pedModel = GetEntityModel(PlayerPedId())
    local comp = Config.Diving.Components.Male
    if pedModel == `mp_f_freemode_01` then
        comp = Config.Diving.Components.Female
    end

    oldPedComponentId = comp.component
    oldPedComponent = GetPedDrawableVariation(PlayerPedId(), oldPedComponentId)
    oldPedTexture = GetPedTextureVariation(PlayerPedId(), oldPedComponentId)

    SetPedComponentVariation(PlayerPedId(), comp.component, comp.drawable, comp.texture, 0)

    CreateThread(function()
        while divingActive do
            if oxygenLevel > 0 then
                oxygenLevel = oxygenLevel - 1

                local percent = (oxygenLevel / Config.Diving.OxygenTime) * 100
                SendNUIMessage({ action = 'setDivingOxygen', oxygen = percent })

                if oxygenLevel % 60 == 0 and oxygenLevel > 0 then
                    shared.Notify(_L("oxygen_remaining", (oxygenLevel / 60)), "info")
                end
                if oxygenLevel == 30 then
                    shared.Notify(_L("low_oxygen"), "error")
                end
            else
                -- Out of air. The dive used to end right here, still under water: the gear came
                -- off with the breath long used up, so the diver drowned on the spot. They get
                -- time to swim up instead, and the dive ends once they surface.
                if not outOfAir then
                    outOfAir = true
                    airLeft = math.floor(tonumber(Config.Diving.OutOfAirGrace) or 15)
                    SetEnableScuba(PlayerPedId(), false)
                    SendNUIMessage({ action = 'setDivingOxygen', oxygen = 0 })
                    shared.Notify(_L("out_of_oxygen_surface", airLeft), "error")
                end

                if not IsPedSwimmingUnderWater(PlayerPedId()) then
                    StopDiving()
                    break
                end

                -- The game keeps a diver in scuba gear breathing until they surface, whatever
                -- the breath limit says, so the grace period is counted here. Once it is over
                -- the diver takes drowning damage every second until they reach the surface.
                airLeft = airLeft - 1
                if airLeft < 0 then
                    ApplyDamageToPed(PlayerPedId(), 10, false)
                end
            end
            Wait(1000)
        end
    end)
end

function StopDiving()
    if not divingActive then return end

    divingActive = false
    oxygenLevel = 0

    SendNUIMessage({ action = 'setDivingState', state = false })
    SetEnableScuba(PlayerPedId(), false)
    -- Back to the breath the player had before the dive, not a one-second limit
    SetPedMaxTimeUnderwater(PlayerPedId(), originalBreath or 10.0)
    outOfAir = false
    shared.Notify(_L("diving_ended"), "info")

    -- Only restore what was actually saved; the old else-branch passed nil
    -- drawable/texture into the native.
    if oldPedComponentId and oldPedComponent and oldPedTexture then
        SetPedComponentVariation(PlayerPedId(), oldPedComponentId, oldPedComponent, oldPedTexture, 0)
    end

    oldPedComponent = nil
    oldPedTexture = nil
    oldPedComponentId = nil

    ClearDivingObjects()
end

-- Death/respawn would otherwise leave the suit on and divingActive stuck true
AddEventHandler('baseevents:onPlayerDied', function()
    if divingActive then StopDiving() end
end)

AddEventHandler('baseevents:onPlayerKilled', function()
    if divingActive then StopDiving() end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        if divingActive then StopDiving() end
        ClearDivingObjects()
    end
end)

CreateThread(function()
    while true do
        local sleep = 1000

        -- Boxes are laid out on entering a diving zone and stay for the whole dive. They used to
        -- be deleted whenever the zone reported the player as outside it - which a poly zone did
        -- below ten metres - and the spawn timer then kept them away for two minutes.
        if inZone and currentZoneData and currentZoneData.isDiving then
            if #spawnedObjects == 0 then SpawnDivingObjects(currentZoneData) end
        elseif #spawnedObjects > 0 and not divingActive then
            ClearDivingObjects()
        end

        if #spawnedObjects > 0 then
            sleep = 500

            local pCoords = GetEntityCoords(PlayerPedId())
            isNearDivingObject = false
            currentDivingObject = nil
            local foundCoords = nil

            for _, obj in ipairs(spawnedObjects) do
                local info = needsGround[obj]
                if info and #(vector2(pCoords.x, pCoords.y) - vector2(info.x, info.y)) < 80.0 then
                    SettleBox(obj, info, pCoords)
                end

                local oCoords = GetEntityCoords(obj)
                local dist = #(pCoords - oCoords)

                if dist < 30.0 then
                    sleep = 0
                    DrawMarker(2, oCoords.x, oCoords.y, oCoords.z + 1.2, 0.0, 0.0, 0.0, 180.0, 0.0, 0.0, 0.3, 0.3, 0.3, 255, 255, 255, 150, true, true, 2, nil, nil, false)
                end

                if dist < 2.5 then
                    isNearDivingObject = true
                    currentDivingObject = obj
                    foundCoords = oCoords
                end
            end
            
            if isNearDivingObject then
                sleep = 0
                modules.DrawText3D(foundCoords.x, foundCoords.y, foundCoords.z + 1.5, _L("collect_sunken_item"))
                if IsControlJustPressed(0, 38) then
                    CollectDivingItem(currentDivingObject)
                end
            end
        end

        Wait(sleep)
    end
end)

function CollectDivingItem(obj)
    TaskStartScenarioInPlace(PlayerPedId(), "WORLD_HUMAN_BUM_WASH", 0, true)
    shared.Notify(_L("searching"), "info")
    Wait(3000)
    ClearPedTasks(PlayerPedId())
    
    -- The field's own zone: the diver may have drifted past the zone edge to reach this box
    local result = modules.TriggerCallback("aty_fishing:collectDivingItem", { zoneId = fieldZoneId })
    if result and result.success then
        shared.Notify(_L("found_item_diving", result.label), "success")
        for i, o in ipairs(spawnedObjects) do
            if o == obj then
                if boxBlips[o] then RemoveBlip(boxBlips[o]) end
                boxBlips[o] = nil
                needsGround[o] = nil
                DeleteEntity(o)
                table.remove(spawnedObjects, i)
                break
            end
        end

        if #spawnedObjects == 0 then
            lastSpawnTime = GetGameTimer()
            fieldZoneId = nil
        end
    else
        shared.Notify(_L("nothing_found"), "error")
    end
end

RegisterNetEvent("aty_fishing:useDivingSuit", function()
    StartDiving()
end)