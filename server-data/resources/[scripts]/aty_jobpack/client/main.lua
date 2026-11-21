PlayerData = {}
JobData = {}
OwnedTrucks = {}
Lobby = {}

modules = exports["aty_lib"]:getModules()
shared = exports['aty_lib']:getShared()

local spawnedPeds = {}
local spawnedBlips = {}
local spawnedTargetZones = {}
local isMenuOpen = false
local lastMenuClose = 0
local inited = false

local pendingInvite = nil

RegisterNetEvent("QBCore:Client:OnPlayerLoaded", function()
    InitScript()
end)

RegisterNetEvent("esx:playerLoaded", function()
    InitScript()
end)

function ToggleMenu(specificDetails, forceState)
    if forceState ~= nil then
        isMenuOpen = forceState
    else
        isMenuOpen = not isMenuOpen
    end
    
    if isMenuOpen then
        if not PlayerData or next(PlayerData) == nil then
            PlayerData = modules.TriggerCallback('playerLoaded')
            OwnedTrucks = modules.TriggerCallback('getOwnedTrucks')
        end
        
        if PlayerData then
            local leaderboard = modules.TriggerCallback('getLeaderboard')
            SetNuiFocus(true, true)
            local data = {
                missions = Missions,
                achievements = Achievements,
                levels = Levels,
                playerData = PlayerData,
                leaderboard = leaderboard or {},
                truckData = {
                    trucks = Config.Trucks,
                    owned = OwnedTrucks or {}
                },
                locale = GetUILocale(),
                achievementsEnabled = Config.AchievementsEnabled
            }

            if specificDetails then
                for k,v in pairs(specificDetails) do data[k] = v end
            end

            SendNUIMessage({ action = 'openMenu', data = data })

            if pendingInvite then
                SendNUIMessage({
                    action = "showInvite",
                    data = {
                        lobbyId = pendingInvite.lobbyId,
                        hostName = pendingInvite.hostName,
                        missionName = pendingInvite.missionName
                    }
                })
            end
        else
            isMenuOpen = false
            SetNuiFocus(false, false)
        end
    else
        SetNuiFocus(false, false)
        SendNUIMessage({ action = 'closeMenu' })
        lastMenuClose = GetGameTimer()
    end
end

-- Combined Lobby Update and Sync Event
RegisterNetEvent('aty_jobpack:lobby:updateAndSync', function(data)
    if not data then return end
    
    -- 1. Update Lobby Data (for UI)
    if data.lobby then
        Lobby = data.lobby
        SendNUIMessage({ action = 'updateLobby', data = Lobby })
    end

    -- 2. Update Sync Data (for Mission logic/HUD)
    if data.syncData then
        local sData = data.syncData
        
        Lobby.started = sData.started
        Lobby.phase = sData.phase
        Lobby.itemsLoaded = sData.itemsLoaded
        Lobby.itemsDelivered = sData.itemsDelivered
        Lobby.missionData = sData.missionData
        Lobby.isCarrying = sData.isCarrying
        Lobby.repairData = sData.repairData
        Lobby.jobEntities = sData.jobEntities
        
        JobData.itemsLoaded = sData.itemsLoaded
        JobData.itemsDelivered = sData.itemsDelivered

        -- Handle entity deletion if requested
        if sData.entityToDelete then
            local obj = NetToObj(sData.entityToDelete)
            if DoesEntityExist(obj) then
                DeleteEntity(obj)
            end
        end

        -- Update Progress HUD
        local visible = sData.started
        if visible == nil then visible = Lobby.started end
        local label = _L("mission_in_progress")
        local current = 0
        local max = sData.total or 5

        if sData.jobType == "trucker" then
            if sData.phase == "LOADING" then
                label = _L("loading_boxes")
                current = sData.itemsLoaded
            elseif sData.phase == "DELIVERING" then
                label = _L("unloading_boxes")
                current = sData.itemsDelivered
                max = sData.total or 1
            elseif sData.phase == "COMPLETING" then
                visible = false
            end
        elseif sData.jobType == "delivery" then
            if sData.phase == "LOADING" then
                label = _L("loading_packages")
                current = sData.itemsLoaded
            elseif sData.phase == "DELIVERING" then
                label = _L("deliveries")
                current = sData.itemsDelivered
                max = sData.totalDeliveries or 5
            elseif sData.phase == "COMPLETING" then
                visible = false
            end
        elseif sData.jobType == "electrician" then
            label = _L("electrician_repairs")
            current = sData.itemsDelivered or 0
            max = sData.total or 5
            if sData.phase == "COMPLETING" then
                visible = false
            end
        elseif sData.jobType == "garbage" then
            visible = false -- Garbage job uses its own HUD
        end

        SendNUIMessage({
            action = "updateProgress",
            progress = { visible = visible, label = label, current = current, max = max }
        })
    end
end)

RegisterNetEvent('aty_jobpack:lobby:remove', function()
    SendNUIMessage({ action = 'removeLobby' })
    Lobby = {}
    JobData.inJob = false
    JobData.returning = false
    
    -- Hide all HUDs
    SendNUIMessage({ action = "updateProgress", progress = { visible = false } })
    SendNUIMessage({ action = "updateGarbageProgress", data = { visible = false } })
    
    -- Safety: Release focus if it was stuck
    if not isMenuOpen then
        SetNuiFocus(false, false)
    end
end)

RegisterNetEvent("aty_jobpack:client:globalReset", function()
    Lobby = {}
    JobData.inJob = false
    JobData.returning = false
    
    -- Hide all HUDs
    SendNUIMessage({ action = "updateProgress", progress = { visible = false } })
    SendNUIMessage({ action = "updateGarbageProgress", data = { visible = false } })
    
    -- Clear Lobby UI
    SendNUIMessage({ action = 'removeLobby' })
    
    -- Set NUI Focus safety (Only if menu is not open, otherwise we lose mouse control in menu)
    if not isMenuOpen then
        SetNuiFocus(false, false)
    end

    -- Clean map
    SetWaypointOff()
    ClearGpsMultiRoute()
end)

RegisterNetEvent("aty_jobpack:mission:failedToStart", function()
    -- Reset client-side state if needed
    JobData.inJob = false
    -- Re-synchronize lobby with server to ensure UI reflects 'not started'
    SendNUIMessage({ action = 'syncLobby' })
end)

RegisterNetEvent("aty_jobpack:mission:start", function(lobby, isServerOwner)
    if not lobby or not lobby.selectedMissionId then return end
    
    local mission = nil
    for _, m in ipairs(Missions) do
        if m.id == lobby.selectedMissionId then
            mission = m
            break
        end
    end
    
    if not mission then return end

    SendNUIMessage({ action = "startMission" })
    isMenuOpen = false
    SetNuiFocus(false, false)
    
    Lobby = lobby
    Citizen.CreateThread(function()
        StartJob(mission, lobby, isServerOwner)
    end)
end)

function StartJob(mission, lobby, isServerOwner)
    -- CRITICAL: Prevent job initialization until the server confirms the mission has started
    if not lobby or not lobby.started then
        return
    end

    JobData.vehicles = {}
    JobData.props = {}

    if mission.jobType == "trucker" then
        TruckJob(mission, lobby, isServerOwner)
    elseif mission.jobType == "delivery" then
        DeliveryJob(mission, lobby, isServerOwner)
    elseif mission.jobType == "garbage" then
        GarbageJob(mission, lobby, isServerOwner)
    elseif mission.jobType == "electrician" then
        ElectricianJob(mission, lobby, isServerOwner)
    elseif mission.jobType == "farming" then
        FarmingJob(mission, lobby, isServerOwner)
    end
end

RegisterNetEvent("aty_jobpack:playerDataUpdated", function(data)
    if not data or not next(data) then return end
    PlayerData = data
    local level, requiredXP = GetLevelInfo(PlayerData.experience or 0)
    SendNUIMessage({
        action = "updatePlayerData",
        data = {
            playerData = PlayerData,
            level = level,
            requiredXP = requiredXP
        }
    })
end)

function EnsureControl(entity)
    if not DoesEntityExist(entity) then return false end
    if not NetworkHasControlOfEntity(entity) then
        NetworkRequestControlOfEntity(entity)
        local timeout = 0
        while not NetworkHasControlOfEntity(entity) and timeout < 50 do
            Wait(10)
            timeout = timeout + 1
        end
    end
    return NetworkHasControlOfEntity(entity)
end

--- Keeps a carry animation playing (and disables combat controls) while the predicate
--- returns true. Extracted from the trucker/delivery/garbage jobs which all shared this.
---@param dict string animation dictionary
---@param anim string animation clip
---@param isCarrying fun():boolean predicate; the loop runs until it returns false
function StartCarryAnimLoop(dict, anim, isCarrying)
    Citizen.CreateThread(function()
        local lastCheck = 0
        while isCarrying() do
            Wait(0)
            DisableControlAction(0, 22, true)  -- jump
            DisableControlAction(0, 24, true)  -- attack
            DisableControlAction(0, 25, true)  -- aim
            DisableControlAction(0, 140, true) -- melee light
            DisableControlAction(0, 141, true) -- melee heavy
            DisableControlAction(0, 142, true) -- melee alternate
            DisableControlAction(0, 257, true) -- attack 2
            if GetGameTimer() - lastCheck > 1000 then
                lastCheck = GetGameTimer()
                local ped = PlayerPedId()
                if isCarrying() and not IsEntityPlayingAnim(ped, dict, anim, 3) then
                    modules.PlayAnimationWithEntity(ped, dict, anim, 50, -1)
                end
            end
        end
    end)
end

AddEventHandler('onResourceStart', function(resourceName)
    if (GetCurrentResourceName() ~= resourceName) then return end
    Wait(1000)
    InitScript()
end)

function InitScript()
    if inited then return end
    inited = true

    -- The onResourceStart path only waited a flat second, which on a cold server
    -- boot lands while the client is still loading into the session — peds and
    -- interactions built at that point come out unreliable.
    if modules and modules.WaitForSpawn then
        modules.WaitForSpawn()
    end

    JobData = {
        inJob = false,
        itemsLoaded = 0,
        itemsDelivered = 0
    }

    for _, ped in pairs(spawnedPeds) do if DoesEntityExist(ped) then DeletePed(ped) end end
    for _, blip in pairs(spawnedBlips) do if DoesBlipExist(blip) then RemoveBlip(blip) end end
    
    -- Clear previous Target zones
    for _, zoneName in ipairs(spawnedTargetZones) do
        RemoveTargetZone(zoneName)
    end

    spawnedPeds = {}
    spawnedBlips = {}
    spawnedTargetZones = {}

    for jobName, config in pairs(Config) do
        if type(config) == "table" and config.JobEnabled then
            if config.Ped and config.Ped.enabled then
                Citizen.CreateThread(function()
                    local coords = config.Ped.coords

                    -- modules.LoadModel gives up after 5s and returns false; that
                    -- result was ignored and CreatePed ran anyway, which on a cold
                    -- join produced a broken or missing vendor. CreatePedOnCoord
                    -- carries a 5s + 15s retry and returns 0 when the model truly
                    -- never arrives.
                    local ped = modules.CreatePedOnCoord(
                        coords.x, coords.y, coords.z, coords.w,
                        config.Ped.model,
                        false,  -- network
                        true,   -- freeze
                        true    -- invincible
                    )

                    if not ped or ped == 0 or not DoesEntityExist(ped) then
                        print(("^1[aty_jobpack] '%s' ped could not be created (model: %s); its interaction was skipped.^7"):format(jobName, tostring(config.Ped.model)))
                        return
                    end

                    SetPedCanRagdoll(ped, false)
                    SetPedDiesWhenInjured(ped, false)
                    table.insert(spawnedPeds, ped)

                    if Config.Target then
                        local labelKey = "target_open_" .. string.lower(jobName) .. "_shop"
                        
                        pcall(function()
                            AddTargetEntity(ped, {
                                {
                                    name = "job_ped_shop_" .. jobName,
                                    label = _L(labelKey) or "Open Shop",
                                    icon = "fas fa-briefcase",
                                    distance = 4.0,
                                    onSelect = function()
                                        if not isMenuOpen and (GetGameTimer() - lastMenuClose > 1000) then
                                            ToggleMenu({ menuType = string.lower(jobName) }, true)
                                        end
                                    end,
                                    canInteract = function()
                                        return not JobData.inJob
                                    end
                                },
                                {
                                    name = "job_ped_leave_" .. jobName,
                                    label = _L("target_leave_the_job") or "Leave Job",
                                    icon = "fas fa-door-open",
                                    distance = 4.0,
                                    onSelect = function()
                                        if modules.TriggerCallback('leaveJob', Lobby.id) then
                                            Lobby = {}
                                            JobData.inJob = false
                                            SendNUIMessage({ action = 'removeLobby' })
                                            SendNUIMessage({ action = "updateProgress", progress = { visible = false } })
                                            SendNUIMessage({ action = "updateGarbageProgress", data = { visible = false } })
                                        end
                                    end,
                                    canInteract = function()
                                        return JobData.inJob
                                    end
                                }
                            })
                        end)
                    end
                end)
            end

            if config.Blip and config.Blip.enabled then
                local coords = config.Ped and config.Ped.coords or config.MenuCoords
                local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
                SetBlipSprite(blip, config.Blip.sprite)
                SetBlipColour(blip, config.Blip.color)
                SetBlipScale(blip, config.Blip.scale)
                SetBlipAsShortRange(blip, true)
                BeginTextCommandSetBlipName("STRING")
                AddTextComponentString(_L(config.Blip.name) or config.Blip.name)
                EndTextCommandSetBlipName(blip)
                table.insert(spawnedBlips, blip)
            end
        end
    end

    StartPedWatchdog()
end

-- Puts back any job ped that never spawned or that the engine cleaned up, so a
-- bad boot heals itself instead of needing a manual resource restart.
local pedWatchdogRunning = false

function StartPedWatchdog()
    if pedWatchdogRunning then return end
    pedWatchdogRunning = true

    Citizen.CreateThread(function()
        while true do
            Citizen.Wait(30000)

            local alive = 0
            for _, ped in ipairs(spawnedPeds) do
                if DoesEntityExist(ped) then alive = alive + 1 end
            end

            local expected = 0
            for _, config in pairs(Config) do
                if type(config) == "table" and config.JobEnabled and config.Ped and config.Ped.enabled then
                    expected = expected + 1
                end
            end

            if alive < expected then
                print(("^3[aty_jobpack] %d/%d job ped(s) missing — rebuilding.^7"):format(expected - alive, expected))
                -- Cleared so the rebuild can start a fresh watchdog; otherwise the
                -- guard below would leave the world unmonitored after one repair.
                pedWatchdogRunning = false
                inited = false
                InitScript()
                return
            end
        end
    end)
end

RegisterNUICallback('closeMenu', function(data, cb)
    ToggleMenu(nil, false)
    cb('ok')
end)

Citizen.CreateThread(function()
    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)

        if not Config.Target then
            if not JobData.inJob then
                for jobType, jobData in pairs(Config) do
                    if jobData and type(jobData) == "table" and jobData.JobEnabled and jobData.MenuCoords then
                        local mCoords = jobData.MenuCoords
                        local dist = #(coords - vector3(mCoords.x, mCoords.y, mCoords.z))
                        if dist < 5.0 then
                            sleep = 0
                            local labelKey = "open_" .. string.lower(jobType) .. "_shop"
                            modules.DrawText3D(mCoords.x, mCoords.y, mCoords.z, _L(labelKey) or "Open Shop [E]")
                            if IsControlJustPressed(0, 38) and not isMenuOpen and (GetGameTimer() - lastMenuClose > 1000) then
                                ToggleMenu({ menuType = string.lower(jobType) }, true)
                            end
                        end
                    end
                end
            else
                for jobType, jobData in pairs(Config) do
                    if jobData and type(jobData) == "table" and jobData.JobEnabled and jobData.MenuCoords then
                        local mCoords = jobData.MenuCoords
                        local dist = #(coords - vector3(mCoords.x, mCoords.y, mCoords.z))
                        if dist < 5.0 then
                            sleep = 0
                            modules.DrawText3D(mCoords.x, mCoords.y, mCoords.z, _L("leave_the_job") or "Leave Job [E]")
                            if IsControlJustPressed(0, 38) then
                                if modules.TriggerCallback('leaveJob', Lobby.id) then
                                    Lobby = {}
                                    JobData.inJob = false
                                    SendNUIMessage({ action = 'removeLobby' })
                                    SendNUIMessage({ action = "updateProgress", progress = { visible = false } })
                                    SendNUIMessage({ action = "updateGarbageProgress", data = { visible = false } })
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

AddEventHandler("onResourceStop", function(resource)
    if resource == GetCurrentResourceName() then
        for _, ped in pairs(spawnedPeds) do if DoesEntityExist(ped) then DeletePed(ped) end end
        for _, blip in pairs(spawnedBlips) do if DoesBlipExist(blip) then RemoveBlip(blip) end end
        
        -- Cleanup Target zones on stop
        for _, zoneName in ipairs(spawnedTargetZones) do
            RemoveTargetZone(zoneName)
        end
    end
end)

RegisterNetEvent("aty_jobpack:lobby:invite", function(data)
    pendingInvite = data
    SendNUIMessage({
        action = "showInvite",
        data = {
            lobbyId = data.lobbyId,
            hostName = data.hostName,
            missionName = data.missionName
        }
    })
    
    -- Optional: also show a notification
    shared.Notify(_L("invite_received", data.hostName, data.missionName), "info")
end)

RegisterNetEvent("aty_jobpack:inviteHandled", function()
    pendingInvite = nil
end)