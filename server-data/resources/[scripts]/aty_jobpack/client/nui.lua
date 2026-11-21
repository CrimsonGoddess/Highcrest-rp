RegisterNUICallback('buyTruck', function(data, cb)
    local success, message = modules.TriggerCallback('buyTruck', data.model)
    
    if success then
        -- Frontend automatically updates its local state upon success.
    end
    
    cb({success = success, message = message})
end)

RegisterNUICallback('notify', function(data, cb)
    local message = data.message or ""
    local notifyType = data.type or "error"
    
    if shared.Notify then
        shared.Notify(message, notifyType)
    else
        -- Fallback to native notification
        SetNotificationTextEntry('STRING')
        AddTextComponentString(message)
        DrawNotification(false, true)
    end
    
    cb('ok')
end)

RegisterNUICallback('createLobby', function(data, cb)
    local mission = data.mission
    
    if not mission or not mission.id then
        cb(false)
        return
    end

    local success = modules.TriggerCallback('createLobby', mission)
    cb(success)
end)

RegisterNUICallback("disbandLobby", function(data, cb)
    local lobbyId = data.lobbyId
    local success = modules.TriggerCallback('disbandLobby', lobbyId)
    cb(success)
end)

RegisterNUICallback("selectMission", function(data, cb)
    local missionId = data.missionId
    local lobbyId = data.lobbyId
    local mission = nil

    for k, v in pairs(Missions) do
        if v.id == missionId then
            mission = v
            break
        end
    end

    if not mission then
        cb({success = false, message = "Mission not found"})
        return
    end

    local success, message = modules.TriggerCallback('selectMission', {mission = mission, lobbyId = lobbyId})
    cb({success = success, message = message})
end)

RegisterNUICallback("startMission", function(data, cb)
    local lobbyId = data.lobbyId

    local result = modules.TriggerCallback('startMission', lobbyId)
    if result and result.success then
        SendNUIMessage({ action = "startMission" })
        SetNuiFocus(false, false)
    end
    cb(result or {success = false, message = "Server error"})
end)

-- Start solo mission: create lobby and immediately start
RegisterNUICallback("startSolo", function(data, cb)
    local mission = data.mission
    if not mission or not mission.id then
        cb({success = false, message = "Invalid mission data"})
        return
    end
    
    local result = modules.TriggerCallback('startSolo', mission.id)
    if result and result.success then
        SendNUIMessage({ action = "startMission" })
        SetNuiFocus(false, false)
    end
    cb(result or {success = false, message = "Server error"})
end)

RegisterNUICallback("invitePlayer", function(data, cb)
    local targetId = data.targetId
    
    if not targetId then
        cb({success = false, message = "No target ID provided"})
        return
    end
    
    local result = modules.TriggerCallback('invitePlayer', targetId)
    if type(result) ~= "table" then
        cb({success = false, message = "Server error"})
        return
    end
    cb({success = result[1], message = result[2]})
end)

RegisterNUICallback("leaveLobby", function(data, cb)
    local lobbyId = data.lobbyId
    
    if not lobbyId then
        cb(false)
        return
    end
    
    local success = modules.TriggerCallback('leaveLobby', lobbyId)
    cb(success)
end)

RegisterNUICallback("joinLobby", function(data, cb)
    local lobbyId = data.lobbyId
    
    if not lobbyId then
        cb(false)
        return
    end
    
    local success = modules.TriggerCallback('joinLobby', lobbyId)
    cb(success)
end)

RegisterNUICallback("kickPlayer", function(data, cb)
    local targetId = data.targetId
    
    if not targetId then
        cb(false)
        return
    end
    
    local success = modules.TriggerCallback('kickPlayer', targetId)
    cb(success)
end)

RegisterNUICallback("acceptInvite", function(data, cb)
    local lobbyId = data.lobbyId
    
    if not lobbyId then
        cb(false)
        return
    end
    
    local success = modules.TriggerCallback('acceptInvite', lobbyId)
    if success then TriggerEvent('aty_jobpack:inviteHandled') end
    cb(success)
end)

RegisterNUICallback("declineInvite", function(data, cb)
    local lobbyId = data.lobbyId
    
    if not lobbyId then
        cb(false)
        return
    end
    
    local success = modules.TriggerCallback('declineInvite', lobbyId)
    if success then TriggerEvent('aty_jobpack:inviteHandled') end
    cb(success)
end)

RegisterNUICallback("closeMenu", function(data, cb)
    ToggleMenu(nil, false)
    cb('ok')
end)