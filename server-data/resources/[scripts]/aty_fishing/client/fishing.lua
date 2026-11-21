while not modules do
    Wait(100)
end

local fishingActive = false
local fishFound = false
local assemblyProp = nil
local assemblyCam = nil
local currentCastDist = 25.0
local rodObject = nil

local function createRodObject()
    local model = `prop_fishing_rod_01`

    modules.LoadModel(model)
    local ped = PlayerPedId()

    local coords = GetEntityCoords(ped)
    local object = CreateObject(model, coords.x, coords.y, coords.z, true, true, false)
    local boneIndex = GetPedBoneIndex(ped, 18905)

    AttachEntityToEntity(object, ped, boneIndex, 0.1, 0.05, 0.0, 70.0, 120.0, 160.0, true, true, false, true, 1, true)
    SetModelAsNoLongerNeeded(model)

    return object
end

function CheckWaterExists()
    local ped     = PlayerPedId()
    local coords  = GetEntityCoords(ped)
    local heading = math.rad(GetEntityHeading(ped))

    local offsets = {
        { f = 0.0, r = 0.0  },
        { f = 1.5, r = 0.0  },
        { f = 3.0, r = 0.0  },
        { f = 2.0, r = -1.5 },
        { f = 2.0, r =  1.5 },
    }

    for _, off in ipairs(offsets) do
        local px = coords.x - math.sin(heading) * off.f + math.cos(heading) * off.r
        local py = coords.y + math.cos(heading) * off.f + math.sin(heading) * off.r
        local hasWater = GetWaterHeight(px, py, coords.z, 0.0)
        if hasWater then return true end
    end

    return false
end

local function GetRodTipPosition()
    local ped    = PlayerPedId()
    local coords = GetEntityCoords(ped)

    -- We already own the rod handle; the old code ran a 10m object scan on
    -- every single frame to find it again.
    if rodObject and DoesEntityExist(rodObject) then
        return GetOffsetFromEntityInWorldCoords(rodObject, 0.0, 0.0, 2.5)
    end

    local heading = math.rad(GetEntityHeading(ped))
    return vector3(
        coords.x - math.sin(heading) * 2.0,
        coords.y + math.cos(heading) * 2.0,
        coords.z + 4.0
    )
end

local function DrawFishingLine()
    local ped     = PlayerPedId()
    local coords  = GetEntityCoords(ped)
    local heading = math.rad(GetEntityHeading(ped))

    local tipPos = GetRodTipPosition()

    local castDist = currentCastDist
    local landX = coords.x - math.sin(heading) * castDist
    local landY = coords.y + math.cos(heading) * castDist

    local hasWater, waterZ = GetWaterHeight(landX, landY, coords.z, 0.0)
    local landZ = hasWater and waterZ or (coords.z - 2.0)

    local segments = 16
    local sag      = 0.6

    for i = 0, segments - 1 do
        local t1 = i / segments
        local t2 = (i + 1) / segments

        local s1 = -math.sin(t1 * math.pi) * sag
        local s2 = -math.sin(t2 * math.pi) * sag

        local x1 = tipPos.x + (landX - tipPos.x) * t1
        local y1 = tipPos.y + (landY - tipPos.y) * t1
        local z1 = tipPos.z + (landZ - tipPos.z) * t1 + s1

        local x2 = tipPos.x + (landX - tipPos.x) * t2
        local y2 = tipPos.y + (landY - tipPos.y) * t2
        local z2 = tipPos.z + (landZ - tipPos.z) * t2 + s2

        DrawLine(x1, y1, z1, x2, y2, z2, 255, 255, 255, 200)
    end

    if hasWater then
        DrawMarker(1, landX, landY, landZ - 0.05, 0,0,0, 0,0,0, 0.15, 0.15, 0.15, 255, 0, 0, 150, false, false, 2, false, nil, nil, false)
    end
end

RegisterNetEvent("aty_fishing:startFishing", function(metadata)
    StartFishing(metadata)
end)

-- Config.FishAnywhere: the zone used outside every zone. The server decides what it really is.
local OPEN_WATER_ZONE = { id = "__open_water", openWater = true }

-- Open water has no zone to bound it, so the water itself has to be close: within
-- MaxHeight below the player, a few metres ahead. Without this a cliff top over the sea counted.
local function OpenWaterInReach()
    local ped = PlayerPedId()
    local c = GetEntityCoords(ped)
    local h = math.rad(GetEntityHeading(ped))
    local maxHeight = tonumber(Config.FishAnywhere and Config.FishAnywhere.MaxHeight) or 20.0

    for _, f in ipairs({ 0.0, 1.5, 3.0, 5.0 }) do
        local x, y = c.x - math.sin(h) * f, c.y + math.cos(h) * f
        local hasWater, waterZ = GetWaterHeight(x, y, c.z)
        if hasWater and waterZ and (c.z - waterZ) <= maxHeight then
            return true
        end
    end
    return false
end

function StartFishing(metadata)
    if fishingActive then
        shared.Notify(_L("fishing_already"), "info")
        return
    end
    if uiOpen then return end
    local ped = PlayerPedId()

    if IsPedSwimming(ped) or IsPedDeadOrDying(ped, 1) then
        shared.Notify(_L("cant_fish"), "error")
        return
    end

    local zone = inZone and currentZoneData or nil
    if not zone then
        if not (Config.FishAnywhere and Config.FishAnywhere.Enabled) then
            shared.Notify(_L("cant_fish_here"), "error")
            return
        end
        if not OpenWaterInReach() then
            shared.Notify(_L("no_water"), "error")
            return
        end
        zone = OPEN_WATER_ZONE
    end

    -- Boat access zones require a boat; everywhere else you fish on foot.
    -- The old code blocked every vehicle unconditionally, which made the rented
    -- boats useless for fishing.
    local vehicle = GetVehiclePedIsIn(ped, false)
    local inBoat = vehicle ~= 0 and GetVehicleClass(vehicle) == 14

    if zone.isBoatAccess then
        if not inBoat then
            shared.Notify(_L("need_boat"), "error")
            return
        end
    elseif vehicle ~= 0 and not (zone.openWater and inBoat) then
        shared.Notify(_L("cant_fish"), "error")
        return
    end

    if not CheckWaterExists() then
        shared.Notify(_L("no_water"), "error")
        return
    end

    local canFish = modules.TriggerCallback("aty_fishing:canStartFishing", {
        zoneId = zone.id
    })

    -- nil means the server never answered; that is not the same as "you can't fish here"
    if type(canFish) ~= "table" then
        shared.Notify(_L("server_no_response"), "error")
        return
    end

    if not canFish.ok then
        shared.Notify(_L(canFish.reason or "cant_fish_here", canFish.arg), "error")
        return
    end

    -- Check if all parts are attached
    local meta = metadata or {}
    local allAttached = meta.hasBody and meta.hasHook and meta.hasLine

    if not allAttached then
        SpawnAssemblyProp(metadata)
        return
    end

    fishingActive = true
    currentCastDist = 25.0

    modules.LoadAnimDict('amb@world_human_stand_fishing@idle_a')
    -- Seated in a boat the standing anim can't play as-is: use an upper-body
    -- only variant so the sitting pose survives.
    local animFlag = inBoat and 49 or 11
    TaskPlayAnim(ped, 'amb@world_human_stand_fishing@idle_a', 'idle_c', 3.0, 3.0, -1, animFlag, 0, false, false, false)
    rodObject = createRodObject()

    CreateThread(function()
        Wait(1000)
        while fishingActive do
            if inBoat then
                -- Leaving the boat ends the session; the anim check isn't
                -- reliable for a seated ped.
                if not IsPedInAnyVehicle(ped, false) then
                    StopFishing()
                    break
                end
            elseif not IsEntityPlayingAnim(ped, 'amb@world_human_stand_fishing@idle_a', 'idle_c', 3) then
                StopFishing()
                break
            end
            Wait(1000)
        end
    end)

    CreateThread(function()
        local stop = Config.StopFishingCommand
        local stopKey = stop and stop.active and stop.keyActive and stop.keybind ~= '' and stop.keybind or nil
        while fishingActive do
            DrawFishingLine()
            -- The stop key existed but nothing ever told the player about it
            if stopKey and not uiOpen then
                BeginTextCommandDisplayHelp("STRING")
                AddTextComponentSubstringPlayerName(_L("stop_fishing_hint", stopKey:upper()))
                EndTextCommandDisplayHelp(0, false, false, -1)
            end
            Wait(0)
        end
    end)

    CreateThread(function()
        while fishingActive do
            -- The server checks the rod and bait and decides the bite wait; it will not hand
            -- out a bite before that wait has passed
            local cast = modules.TriggerCallback("aty_fishing:beginCast", {})
            if type(cast) ~= "table" or cast.error or not cast.wait then
                shared.Notify(_L((type(cast) == "table" and cast.error) or "server_no_response"), "error")
                StopFishing()
                break
            end

            Wait(cast.wait)

            if not fishingActive then break end

            -- The player can wander out of the zone during the wait. Open water has no
            -- boundary here; the server holds the player to where they cast.
            if not zone.openWater and (not inZone or not currentZoneData) then
                shared.Notify(_L("cant_fish_here"), "error")
                StopFishing()
                break
            end

            -- The server rolls the catch and holds it until the minigame resolves,
            -- so the fish shown here is guaranteed to be the fish awarded.
            local catch = modules.TriggerCallback("aty_fishing:startCatch", {
                zoneId = zone.openWater and zone.id or currentZoneData.id
            })

            -- A refusal (daily limit, left the zone, out of bait, no fish in the zone) ends
            -- the session, and the player is told which one it was.
            if type(catch) ~= "table" then
                shared.Notify(_L("server_no_response"), "error")
                StopFishing()
                break
            end

            if catch.error then
                shared.Notify(_L(catch.error, catch.arg), "error")
                StopFishing()
                break
            end

            if not catch.item then
                StopFishing()
                break
            end

            SetNuiFocus(true, true)
            uiOpen = true
            local stop = Config.StopFishingCommand
            SendNUIMessage({
                action = "startMinigame",
                item = catch.item,
                rodMetadata = metadata,
                bait = catch.bait,
                minigame = catch.minigame,
                -- Key bindings do not fire while the minigame holds NUI focus, so the
                -- interface listens for the stop key itself
                cancelKey = stop and stop.active and stop.keyActive and stop.keybind ~= '' and stop.keybind or nil,
            })
            break
        end
    end)
end

function SpawnAssemblyProp(rodMetadata)
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)
    local headingRad = math.rad(heading)

    local propHash = GetHashKey('prop_fishing_rod_01')
    RequestModel(propHash)
    local timeout = 0
    while not HasModelLoaded(propHash) do
        Wait(100)
        timeout = timeout + 1
        if timeout > 15 then
            shared.Notify(_L("assembly_failed"), "error")
            return
        end
    end

    local spawnX = coords.x - math.sin(headingRad) * 1.5
    local spawnY = coords.y + math.cos(headingRad) * 1.5
    local spawnZ = coords.z - 0.8

    assemblyProp = CreateObjectNoOffset(propHash, spawnX, spawnY, spawnZ, false, false, false)
    SetEntityHeading(assemblyProp, heading + 180.0)
    FreezeEntityPosition(assemblyProp, true)
    SetEntityInvincible(assemblyProp, true)

    SetEntityAsMissionEntity(assemblyProp, true, true)
    local offsetCoords = GetOffsetFromEntityInWorldCoords(assemblyProp, 0.8, -1.5, 1.2)

    assemblyCam = CreateCamWithParams(
        "DEFAULT_SCRIPTED_CAMERA",
        offsetCoords.x,
        offsetCoords.y,
        offsetCoords.z,
        -10.0, 0.0, heading + 180.0,
        65.0, false, 0
    )
    SetCamActive(assemblyCam, true)
    RenderScriptCams(true, true, 600, true, true)

    local result = modules.TriggerCallback("aty_fishing:getAssemblyData", false)
    local inventory = result and result.inventory or {}

    SetNuiFocus(true, true)
    uiOpen = true
    SendNUIMessage({
        action = "openAssemblyMenu",
        -- What the server has stored, not the copy taken when the rod was used
        metadata = (result and result.metadata) or rodMetadata or {},
        inventory = inventory,
        slot = result and result.slot or nil
    })
end

function CloseAssemblyProp()
    if DoesEntityExist(assemblyProp) then
        SetEntityAsMissionEntity(assemblyProp, true, true)
        DeleteEntity(assemblyProp)
        assemblyProp = nil
    end
    if assemblyCam then
        RenderScriptCams(false, true, 600, true, true)
        DestroyCam(assemblyCam, false)
        assemblyCam = nil
    end
end

RegisterNUICallback("closeAssemblyMenu", function(data, cb)
    SetNuiFocus(false, false)
    uiOpen = false
    CloseAssemblyProp()
    cb('ok')
end)

RegisterNUICallback("toggleRodPart", function(data, cb)
    -- metaKey is resolved from partId server-side
    local result = modules.TriggerCallback("aty_fishing:toggleRodPart", {
        partId = data.partId,
        action = data.action
    })
    cb(result or {})
end)

RegisterNUICallback("minigameWin", function(data, cb)
    SetNuiFocus(false, false)
    uiOpen = false
    -- item/bait/zone all come from the server's pending catch now
    local result = modules.TriggerCallback("aty_fishing:fishingResult", {
        success = true,
        rodMetadata = data.rodMetadata
    })


    if result then
        SendNUIMessage({
            action = "setCongratsMenu",
            data = {
                active = true,
                itemName = result.label,
                itemImage = result.image,
                exp = result.exp,
                updatedData = result.updatedData
            }
        })
    end
    
    StopFishing()
    cb('ok')
end)

RegisterNUICallback("minigameLose", function(data, cb)
    SetNuiFocus(false, false)
    uiOpen = false
    modules.TriggerCallback("aty_fishing:fishingResult", {
        success = false,
        rodMetadata = data.rodMetadata
    })
    shared.Notify(_L("fish_got_away"), "error")
    StopFishing()
    cb('ok')
end)

-- Stop key pressed during the minigame. No result is sent: the bait is kept, and the server
-- holds on to the rolled fish, so cancelling and casting again in the same spot cannot reroll it.
RegisterNUICallback("cancelFishing", function(_, cb)
    SetNuiFocus(false, false)
    uiOpen = false
    StopFishing()
    shared.Notify(_L("fishing_cancelled"), "info")
    cb('ok')
end)

RegisterNUICallback("updateDistance", function(data, cb)
    if data and data.distance then
        currentCastDist = data.distance
    end
    cb('ok')
end)

function StopFishing()
    -- Nothing to stop. Without this guard every press of the keybind cleared the
    -- player's ped tasks even when they had never cast a line, which cancelled
    -- hands-up and any other emote sharing that key.
    if not fishingActive and not rodObject and not assemblyProp and not assemblyCam then
        return
    end

    if rodObject and DoesEntityExist(rodObject) then
        SetEntityAsMissionEntity(rodObject, true, true)
        DeleteEntity(rodObject)
        rodObject = nil
    end

    -- Stop only our own animation rather than wiping every task on the ped:
    -- ClearPedTasks also kills emotes, hands-up and anything else running.
    local ped = PlayerPedId()
    StopAnimTask(ped, 'amb@world_human_stand_fishing@idle_a', 'idle_c', 1.0)
    ClearPedSecondaryTask(ped)

    CloseAssemblyProp()

    if uiOpen then
        SendNUIMessage({action = "closeMenu", menuName = "minigame"})
        SendNUIMessage({action = "closeMenu", menuName = "assemblyMenu"})
        SetNuiFocus(false, false)
        uiOpen = false
    end

    fishingActive = false
end

function getIsFishing()
    return fishingActive
end

-- RegisterCommand("fish", function()
--     if not fishingActive then
--         StartFishing()
--     else
--         StopFishing()
--     end
-- end, false)

local stopCmd = Config.StopFishingCommand
if stopCmd and stopCmd.active then
    RegisterCommand(stopCmd.command, function()
        StopFishing()
    end, false)

    if stopCmd.keyActive and stopCmd.keybind and stopCmd.keybind ~= '' then
        RegisterKeyMapping(stopCmd.command, "Stop Fishing", "keyboard", stopCmd.keybind)
    end
end