Zones = json.decode(LoadResourceFile(GetCurrentResourceName(), 'shared/zones.json') or '[]')

modules = nil
shared = nil
Utils = nil

while not modules or (modules and not next(modules)) do
    modules = exports["aty_lib"]:getModules()
    shared = exports["aty_lib"]:getShared()
    Utils = exports["aty_lib"]:getUtils()
    Wait(10)
end

local polyZones = {}
local zoneBlips = {}
boatPeds = {}
activeRentedBoat = nil
activeRentedBoatPrice = nil

local peds = {}
local Blip = {}
local dockBlips = {}
isLoading = false
uiOpen = false
inZone = false
currentZoneData = nil
local activeMission = nil
ActiveTournaments = {}

local fishMenu = Config.FishingMenu
local levelUpMenu = Config.LevelUpMenu
local tournamentCreatorMenu = Config.TournamentMenu
local multiplayerMenu = Config.MultiplayerMenu

-- Zones the player is inside right now. Zones can overlap, so a single inZone flag was wrong
-- the moment you left one of two: you were still inside the other and were told you were not.
local activeZones = {}

local function UpdateCurrentZone()
    local _, zone = next(activeZones)
    if currentZoneData and activeZones[currentZoneData.id] then return end
    currentZoneData = zone
    inZone = zone ~= nil
end

local function DeleteZoneObject(zoneId)
    activeZones[zoneId] = nil
    if currentZoneData and currentZoneData.id == zoneId then UpdateCurrentZone() end
    if polyZones[zoneId] then
        polyZones[zoneId]:destroy()
        polyZones[zoneId] = nil
    end
    if zoneBlips[zoneId] then
        if type(zoneBlips[zoneId]) == 'table' then
            for _, blip in ipairs(zoneBlips[zoneId]) do
                RemoveBlip(blip)
            end
        else
            RemoveBlip(zoneBlips[zoneId])
        end
        zoneBlips[zoneId] = nil
    end
end

local function CreateZoneObject(zone)
    DeleteZoneObject(zone.id)

    local pts = {}
    -- The height band has to span every point, not just the first one. The zone
    -- creator previews a zone that covers all of them, so a zone drawn across a
    -- slope - water at one end, rocks or a dock at the other - looked correct while
    -- being built and then refused to let the player fish anywhere above the first
    -- point, because the band was pinned to that point alone.
    local minZ, maxZ = math.huge, -math.huge
    for _, point in ipairs(zone.coordinates) do
        table.insert(pts, vec2(point.x, point.y))
        if point.z - 10 < minZ then minZ = point.z - 10 end
        if point.z + 10 > maxZ then maxZ = point.z + 10 end
    end

    -- A diving zone is drawn on the surface but used all the way down. With the usual band of
    -- ten metres either side, diving deeper than that counted as leaving the zone.
    if zone.isDiving then minZ = math.min(minZ, -1000.0) end

    local zoneObj = nil
    if zone.zoneType == 'circle' then
        zoneObj = CircleZone:Create(vec3(zone.coordinates[1].x, zone.coordinates[1].y, zone.coordinates[1].z), tonumber(zone.radius) or 50.0, {
            name = 'diving_zone_' .. zone.id,
            useZ = false,
            debugPoly = false
        })
    else
        zoneObj = PolyZone:Create(pts, {
            name = 'diving_zone_' .. zone.id,
            minZ = minZ,
            maxZ = maxZ,
            debugGrid = false,
        })
    end

    polyZones[zone.id] = zoneObj
    polyZones[zone.id]:onPlayerInOut(function(isEnter, _)
        if isEnter then
            activeZones[zone.id] = zone
            inZone = true
            currentZoneData = zone

            if zone.isDiving then
                local ped = PlayerPedId()
                local vehicle = GetVehiclePedIsIn(ped, false)
                if vehicle ~= 0 and GetVehicleClass(vehicle) == 14 then
                    shared.Notify(_L("need_anchor"), 'info')
                end
            end
            
            if ActiveTournaments[zone.id] then
                local t = ActiveTournaments[zone.id]
                local pList = {}
                for _, p in pairs(t.participants) do table.insert(pList, p) end
                table.sort(pList, function(a, b) return a.score > b.score end)
                
                SendNUIMessage({ action = "setTournamentData", data = { startTime = t.startTime, endTime = t.endTime } })
                SendNUIMessage({ action = "setTournamentPlayers", players = pList })
                SendNUIMessage({ action = "setTournamentHUDState", state = true })
            end
        else
            activeZones[zone.id] = nil
            UpdateCurrentZone()
            if not inZone then
                SendNUIMessage({ action = "setTournamentHUDState", state = false })
            end
        end
    end)

    if zone.showBlip then
        local blips = {}
        local color = ActiveTournaments[zone.id] and 1 or 3
        
        local minX, maxX, minY, maxY = math.huge, -math.huge, math.huge, -math.huge
        for _, point in ipairs(zone.coordinates) do
            if point.x < minX then minX = point.x end
            if point.x > maxX then maxX = point.x end
            if point.y < minY then minY = point.y end
            if point.y > maxY then maxY = point.y end
        end
        local centerX = (minX + maxX) / 2
        local centerY = (minY + maxY) / 2
        
        if zone.zoneType == 'circle' then
            local blip = AddBlipForRadius(zone.coordinates[1].x, zone.coordinates[1].y, zone.coordinates[1].z, (tonumber(zone.radius) or 50.0) + 0.1)
            SetBlipRotation(blip, 0)
            SetBlipColour(blip, color)
            SetBlipAlpha(blip, 80)
            SetBlipAsShortRange(blip, true)
            table.insert(blips, blip)
        else
            for i = 1, #zone.coordinates do
                local p1 = zone.coordinates[i]
                local p2 = zone.coordinates[i + 1] or zone.coordinates[1]
                
                local p1v = vec2(p1.x, p1.y)
                local p2v = vec2(p2.x, p2.y)
                local dist = #(p1v - p2v)
                local midX = (p1.x + p2.x) / 2
                local midY = (p1.y + p2.y) / 2
                
                local angle = math.atan2(p2.y - p1.y, p2.x - p1.x)
                local rotation = math.deg(angle) + 90.0
                
                local blip = AddBlipForArea(midX, midY, zone.coordinates[1].z, 2.0, dist)
                SetBlipRotation(blip, math.ceil(rotation))
                SetBlipColour(blip, color)
                SetBlipAlpha(blip, 124)
                SetBlipAsShortRange(blip, true)
                table.insert(blips, blip)
            end
        end

        -- Central Icon Blip
        local iconBlip = AddBlipForCoord(centerX, centerY, zone.coordinates[1].z)
        local sprite = zone.isDiving and 311 or 68
        SetBlipSprite(iconBlip, sprite)
        SetBlipColour(iconBlip, color)
        SetBlipScale(iconBlip, 0.7)
        SetBlipAsShortRange(iconBlip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(zone.name or "Fishing Zone")
        EndTextCommandSetBlipName(iconBlip)
        table.insert(blips, iconBlip)

        zoneBlips[zone.id] = blips
    end
end

exports('CreateZoneObject', CreateZoneObject)
exports('DeleteZoneObject', DeleteZoneObject)

-- Peds are registered here so the watchdog below can put back anything that
-- failed to spawn or got cleaned up by the engine.
local pedRegistry = {}

-- aty_lib gives its zone helpers 10s to find a target resource and returns false
-- when it gives up (success falls through and returns nil). That result was never
-- checked here, so on a slow boot the ped would be standing there with no
-- interaction attached and nothing short of a resource restart would fix it.
local function RegisterTargetZone(opts)
    for attempt = 1, 5 do
        if modules.AddCircleZone(opts) ~= false then return true end

        print(("^3[aty_fishing] Target zone '%s' was not registered (attempt %d/5) — retrying.^7"):format(opts.name, attempt))
        Wait(5000)
    end

    print(("^1[aty_fishing] Gave up registering target zone '%s'; no target resource responded.^7"):format(opts.name))
    return false
end

local function LoadPedModel(model)
    if type(model) ~= 'string' and type(model) ~= 'number' then return false end

    if not IsModelInCdimage(model) or not IsModelValid(model) then
        print("[aty_fishing] " .. _L("model_not_loaded") .. tostring(model))
        return false
    end

    -- The old timeout was 1.5s. On a fresh join, with the world still streaming,
    -- ped models routinely take longer than that; the request was abandoned and
    -- the ped never appeared until someone restarted the resource.
    local deadline = GetGameTimer() + 30000
    RequestModel(model)

    while not HasModelLoaded(model) do
        if GetGameTimer() > deadline then
            print("[aty_fishing] " .. _L("model_not_loaded") .. tostring(model))
            return false
        end
        RequestModel(model)
        Wait(50)
    end

    return true
end

local function SpawnRegisteredPed(entry)
    if not LoadPedModel(entry.model) then return false end

    local c = entry.coords
    local ped = CreatePed(2, entry.model, c.x, c.y, c.z - 1, c.w, false, false)
    SetModelAsNoLongerNeeded(entry.model)

    if not DoesEntityExist(ped) then return false end

    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)

    entry.entity = ped
    peds[#peds + 1] = ped
    return true
end

-- Nothing may spawn before the player is actually in the world. The resource
-- starts while the session is still loading, and entities created then are
-- unreliable.
local function WaitForSpawn()
    while not NetworkIsSessionStarted() do Wait(250) end

    local deadline = GetGameTimer() + 60000
    while GetGameTimer() < deadline do
        local ped = PlayerPedId()
        if ped and ped ~= 0 and DoesEntityExist(ped) and not IsPlayerSwitchInProgress() then
            local c = GetEntityCoords(ped)
            if c.x ~= 0.0 or c.y ~= 0.0 then break end
        end
        Wait(250)
    end

    Wait(500)
end

CreateThread(function()
    WaitForSpawn()

    for _, zone in pairs(Zones) do
        CreateZoneObject(zone)
    end

    local createPed = function(model, coords, active)
        if not active then return nil end

        local entry = { model = model, coords = coords }
        pedRegistry[#pedRegistry + 1] = entry
        SpawnRegisteredPed(entry)

        return entry.entity
    end

    local createBlip = function(label, coords, sprite, color, scale)
        if Blip[label] then return end
        local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
        SetBlipSprite(blip, sprite)
        SetBlipColour(blip, color)
        SetBlipScale(blip, scale)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(label)
        EndTextCommandSetBlipName(blip)
        Blip[label] = blip
    end

    if fishMenu.Ped.active then
        local data = fishMenu.Ped
        createPed(data.model, data.coords, data.active)
        if Config.UseTarget then
            RegisterTargetZone({
                name = "aty_fishing_shop",
                coords = vec3(data.coords.x, data.coords.y, data.coords.z),
                radius = 1.2,
                label = _L("open_shop"):gsub("%b[]%s*", ""),
                icon = "fas fa-shopping-basket",
                distance = 2.0,
                onSelect = function()
                    OpenMenu("main")
                end
            })
        end
    end

    if fishMenu.Blip.active then
        local data = fishMenu.Blip
        createBlip(data.label, data.coords, data.sprite, data.color, data.scale)
    end

    if levelUpMenu.Ped.active then
        local data = levelUpMenu.Ped
        createPed(data.model, data.coords, data.active)
        if Config.UseTarget then
            RegisterTargetZone({
                name = "aty_fishing_levelup",
                coords = vec3(data.coords.x, data.coords.y, data.coords.z),
                radius = 1.2,
                label = _L("open_rod_menu"):gsub("%b[]%s*", ""),
                icon = "fas fa-arrow-up",
                distance = 2.0,
                onSelect = function()
                    OpenMenu("levelup")
                end
            })
        end
    end

    if levelUpMenu.Blip.active then
        local data = levelUpMenu.Blip
        createBlip(data.label, data.coords, data.sprite, data.color, data.scale)
    end

    if tournamentCreatorMenu.Ped.active then
        local data = tournamentCreatorMenu.Ped
        createPed(data.model, data.coords, data.active)
        if Config.UseTarget then
            RegisterTargetZone({
                name = "aty_fishing_tournament",
                coords = vec3(data.coords.x, data.coords.y, data.coords.z),
                radius = 1.2,
                label = _L("open_tournament_menu"):gsub("%b[]%s*", ""),
                icon = "fas fa-trophy",
                distance = 2.0,
                onSelect = function()
                    OpenMenu("tournament")
                end
            })
        end
    end

    if tournamentCreatorMenu.Blip.active then
        local data = tournamentCreatorMenu.Blip
        createBlip(data.label, data.coords, data.sprite, data.color, data.scale)
    end

    if multiplayerMenu.Ped.active then
        local data = multiplayerMenu.Ped
        createPed(data.model, data.coords, data.active)
        if Config.UseTarget then
            RegisterTargetZone({
                name = "aty_fishing_multiplayer",
                coords = vec3(data.coords.x, data.coords.y, data.coords.z),
                radius = 1.2,
                label = _L("open_multiplayer_menu"):gsub("%b[]%s*", ""),
                icon = "fas fa-users",
                distance = 2.0,
                onSelect = function()
                    OpenMenu("multiplayer")
                end
            })
        end
    end

    if multiplayerMenu.Blip.active then
        local data = multiplayerMenu.Blip
        createBlip(data.label, data.coords, data.sprite, data.color, data.scale)
    end

    -- Menu commands and key mappings live in client/commands.lua. They used to be
    -- registered here too; because commands.lua loads later its handler won the
    -- registration and menus opened without any player data.

    if Config.BoatPeds.active then
        for k, v in pairs(Config.BoatPeds.peds) do
            if v.active then
                -- Registered even when the ped itself fails to spawn: the rental
                -- prompt is driven by the config coords, not the entity, so it
                -- must not disappear along with the model.
                local pedHandle = createPed(v.model, v.coords, true)
                table.insert(boatPeds, {
                    ped = v,
                    entity = pedHandle
                })

                if Config.UseTarget then
                    RegisterTargetZone({
                        name = "aty_fishing_boat_" .. k,
                        coords = vec3(v.coords.x, v.coords.y, v.coords.z),
                        radius = 1.2,
                        label = _L("enter_boat"):gsub("%b[]%s*", "") .. " / " .. _L("return_boat"):gsub("%b[]%s*", ""),
                        icon = "fas fa-ship",
                        distance = 2.0,
                        onSelect = function()
                            if activeRentedBoat and DoesEntityExist(activeRentedBoat) then
                                ReturnRentedBoat()
                            else
                                OpenBoatMenu(v)
                            end
                        end
                    })
                end
            end
            
            if v.blip and v.blip.active then
                local blipHandle = AddBlipForCoord(v.coords.x, v.coords.y, v.coords.z)
                SetBlipSprite(blipHandle, v.blip.sprite)
                SetBlipColour(blipHandle, v.blip.color)
                SetBlipScale(blipHandle, v.blip.scale)
                SetBlipAsShortRange(blipHandle, true)
                SetBlipRoute(blipHandle, false)

                BeginTextCommandSetBlipName("STRING")
                AddTextComponentString(v.blip.label)
                EndTextCommandSetBlipName(blipHandle)

                table.insert(dockBlips, blipHandle)
            end
        end
    end
end)

-- Puts back any ped that never spawned or that the engine cleaned up. This is
-- what turns a failed boot into a self-healing one instead of something only a
-- resource restart fixes.
CreateThread(function()
    while true do
        Wait(30000)

        for _, entry in ipairs(pedRegistry) do
            if not entry.entity or not DoesEntityExist(entry.entity) then
                entry.entity = nil
                if SpawnRegisteredPed(entry) then
                    print(("^3[aty_fishing] Respawned a missing ped (%s).^7"):format(tostring(entry.model)))
                end
            end
        end
    end
end)

-- Every exit path has to clear isLoading and uiOpen, otherwise the guards at the
-- top of this function lock every menu shut for the rest of the session.
local function AbortMenu()
    isLoading = false
    uiOpen = false
    SendNUIMessage({ action = "setLoadingState", state = false })
end

-- Menu names the NUI actually renders. Sending anything else still took NUI
-- focus and then showed nothing, leaving the player with a locked screen and a
-- mouse cursor over normal gameplay — the "invisible screen" report.
local RENDERABLE_MENUS = {
    main = true,
    levelup = true,
    tournament = true,
    multiplayer = true,
    zoneCreator = true,
}

function OpenMenu(menuType)
    if isLoading or uiOpen then return end

    if not RENDERABLE_MENUS[menuType] then
        print(("^1[aty_fishing] Refused to open '%s': the interface has no such menu. Focus was not taken.^7"):format(tostring(menuType)))
        return
    end

    if menuType == 'multiplayer' and activeMission then
        shared.Notify(_L("mission_active_error"), "error")
        return
    end

    uiOpen = true

    if not SetPlayerDataOnMenu() then
        AbortMenu()
        return
    end

    if menuType == 'levelup' then
        local data = modules.TriggerCallback('aty_fishing:getRodLevelData', true)
        if not data or data.error then
            shared.Notify((data and data.error) or _L("rod_not_found"), 'error')
            AbortMenu()
            return
        end
        SendNUIMessage({ action = "openLevelupMenu", data = data })
    end

    SendNUIMessage({ action = "setLoadingState", state = true })
    local time = GetGameTimer()

    while isLoading do
        if GetGameTimer() - time > 5000 then
            AbortMenu()
            return
        end

        Wait(250)
    end

    SetNuiFocus(true, true)
    SendNUIMessage({ action = "openMenu", menuType = menuType })
end

function SetPlayerDataOnMenu()
    isLoading = true
    local data = modules.TriggerCallback('aty_fishing:getPlayerData', true)

    if not data or not data.playerData then
        isLoading = false
        return false
    end

    isLoading = false

    SendNUIMessage({ action = "setPlayerData", playerData = data.playerData })
    if Tasks then
        SendNUIMessage({ action = "setTasks", tasks = Tasks })
    end
    SendNUIMessage({ action = "setLoadingState", state = false })

    return true
end

AddEventHandler('onResourceStop', function(resourceName)
    if(resourceName == GetCurrentResourceName()) then
        if activeRentedBoat and DoesEntityExist(activeRentedBoat) then
            DeleteVehicle(activeRentedBoat)
            activeRentedBoat = nil
        end

        if next(peds) then
            for _, ped in pairs(peds) do
                DeletePed(ped)
            end
            peds = {}
        end

        if next(Blip) then
            for _, blip in pairs(Blip) do
                RemoveBlip(blip)
            end
            Blip = {}
        end

        if next(dockBlips) then
            for _, blip in pairs(dockBlips) do
                RemoveBlip(blip)
            end
            dockBlips = {}
        end
    end
end)

RegisterNetEvent('aty_fishing:refreshZones', function(zones)
    for zoneId, _ in pairs(polyZones) do
        DeleteZoneObject(zoneId)
    end

    Zones = zones
    for _, zone in pairs(zones) do
        CreateZoneObject(zone)
    end
end)

-- Built once instead of rebuilding four tables and eight vectors every tick
local menuTargets = {}

CreateThread(function()
    local sources = {
        { menu = 'main',        cfg = fishMenu,               key = "open_shop" },
        { menu = 'levelup',     cfg = levelUpMenu,            key = "open_rod_menu" },
        { menu = 'tournament',  cfg = tournamentCreatorMenu,  key = "open_tournament_menu" },
        { menu = 'multiplayer', cfg = multiplayerMenu,        key = "open_multiplayer_menu" },
    }

    for _, entry in ipairs(sources) do
        if entry.cfg and entry.cfg.Ped and entry.cfg.Ped.active then
            local c = entry.cfg.Ped.coords
            menuTargets[#menuTargets + 1] = {
                menu = entry.menu,
                coords = vec3(c.x, c.y, c.z),
                label = _L(entry.key),
            }
        end
    end

    while true do
        local sleep = 1000

        if not Config.UseTarget and not uiOpen then
            local pedCoords = GetEntityCoords(PlayerPedId())

            for _, target in ipairs(menuTargets) do
                if #(pedCoords - target.coords) <= 1.5 then
                    sleep = 0
                    modules.DrawText3D(target.coords.x, target.coords.y, target.coords.z, target.label)

                    if IsControlJustPressed(0, 38) then
                        OpenMenu(target.menu)
                    end
                end
            end
        end

        Wait(sleep)
    end
end)

CreateThread(function()
    while true do
        -- Declared inside the loop: the old version hoisted this out, so once a
        -- player walked up to a boat ped, sleep stayed 0 for the whole session.
        local sleep = 1000

        if not Config.UseTarget and not uiOpen then
            local pedCoords = GetEntityCoords(PlayerPedId())

            for _, boatPed in pairs(boatPeds) do
                local coords = boatPed.ped.coords
                local dist = #(pedCoords - vec(coords.x, coords.y, coords.z))

                if dist <= 1.5 then
                    sleep = 0
                    local rented = activeRentedBoat and DoesEntityExist(activeRentedBoat)
                    modules.DrawText3D(coords.x, coords.y, coords.z, rented and _L("return_boat") or _L("enter_boat"))

                    if IsControlJustPressed(0, 38) then
                        if rented then
                            ReturnRentedBoat()
                        else
                            OpenBoatMenu(boatPed.ped)
                        end
                    end
                end
            end
        end

        Wait(sleep)
    end
end)

RegisterNetEvent('aty_fishing:syncTournaments', function(data)
    ActiveTournaments = data
    
    for zoneId, blip in pairs(zoneBlips) do
        local color = ActiveTournaments[zoneId] and 1 or 3
        if type(blip) == 'table' then
            for _, b in ipairs(blip) do
                SetBlipColour(b, color)
            end
        else
            SetBlipColour(blip, color)
        end
    end
    
    if inZone and currentZoneData and ActiveTournaments[currentZoneData.id] then
        local t = ActiveTournaments[currentZoneData.id]
        local pList = {}
        for _, p in pairs(t.participants) do table.insert(pList, p) end
        table.sort(pList, function(a, b) return a.score > b.score end)
        
        SendNUIMessage({ action = "setTournamentData", data = { startTime = t.startTime, endTime = t.endTime } })
        SendNUIMessage({ action = "setTournamentPlayers", players = pList })
        SendNUIMessage({ action = "setTournamentHUDState", state = true })
    elseif inZone and currentZoneData and not ActiveTournaments[currentZoneData.id] then
        SendNUIMessage({ action = "setTournamentHUDState", state = false })
    end
end)

RegisterNetEvent('aty_fishing:notifyTournamentEnd', function(winnerName, reward, zoneId)
    if inZone and currentZoneData and currentZoneData.id == zoneId then
        SendNUIMessage({ action = "setTournamentHUDState", state = false })
    end
    shared.Notify(_L("tournament_ended", winnerName, reward), "info")
end)

RegisterNetEvent('aty_fishing:syncLobby', function(lobby)
    activeMission = lobby.activeMission
    SendNUIMessage({ action = "setMultiplayerLobby", lobby = lobby })
end)

RegisterNetEvent('aty_fishing:receiveInvite', function(data)
    SendNUIMessage({ action = "showInvitePopup", data = data })
end)

-- aty_lib owns 'aty_lib:client:notify'. Handling it here as well made every
-- broadcast (e.g. the tournament announcement) show up twice.
RegisterNetEvent('aty_fishing:client:broadcast', function(message, notifyType)
    shared.Notify(message, notifyType)
end)

function OpenBoatMenu(pedData)
    if uiOpen then return end
    uiOpen = true
    
    SendNUIMessage({
        action = "openBoatMenu",
        boats = pedData.boats,
        boatCoords = pedData.boatCoords
    })
    
    SetNuiFocus(true, true)
end

function ReturnRentedBoat()
    if activeRentedBoat and DoesEntityExist(activeRentedBoat) then
        local pedCoords = GetEntityCoords(PlayerPedId())
        local boatCoords = GetEntityCoords(activeRentedBoat)
        local dist = #(pedCoords - boatCoords)
        
        if dist <= 30.0 then
            -- The server owns the rental record and calculates the refund itself
            local resp = modules.TriggerCallback("aty_fishing:returnBoat")
            if not resp or not resp.success then return end

            SetEntityAsMissionEntity(activeRentedBoat, true, true)
            DeleteVehicle(activeRentedBoat)
            activeRentedBoat = nil
            activeRentedBoatPrice = nil

            if resp.refund and resp.refund > 0 then
                shared.Notify(_L("boat_returned_refund", resp.refund), "success")
            else
                shared.Notify(_L("boat_returned"), "success")
            end
        else
            shared.Notify(_L("boat_too_far"), "error")
        end
    else
        activeRentedBoat = nil
        shared.Notify(_L("no_rented_boat"), "error")
    end
end

local isDataLoaded = false

local function LoadFishingData()
    if isDataLoaded then return end
    
    local playerData = modules.GetPlayerData()
    if playerData and next(playerData) then
        isDataLoaded = true
        modules.TriggerCallback("aty_fishing:getPlayerData")
    end
end

-- Fallback for script restarts mid-game
CreateThread(function()
    Wait(2500)
    LoadFishingData()
end)

-- Standard Framework Load Events (Qbox / QBCore / ESX)
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    Wait(1000)
    LoadFishingData()
end)

RegisterNetEvent('esx:playerLoaded', function()
    Wait(1000)
    LoadFishingData()
end)

-- Standard Framework Unload Events
RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    isDataLoaded = false
end)

RegisterNetEvent('qbx_core:client:playerLoggedOut', function()
    isDataLoaded = false
end)

RegisterNetEvent('esx:onPlayerLogout', function()
    isDataLoaded = false
end)