-- Pending invites storage
PendingInvites = PendingInvites or {}

Citizen.CreateThread(function()
    while modules == nil do 
        modules = exports["aty_lib"]:getModules()
        if modules then
            shared = exports["aty_lib"]:getShared()
        end
        Wait(100) 
    end

    modules.RegisterCallback("createLobby", function(source, mission)
        local identifier = modules.GetIdentifier(source)
        if not identifier then return false end
        if not mission or not mission.id then return false end

        -- Never trust the mission payload from the client: resolve it server-side.
        local serverMission = GetMissionById(mission.id)
        if not serverMission then return false end

        -- Player can only have one lobby at a time (lobby ID is their identifier)
        if Lobbies[identifier] then
            shared.Notify(_L("already_have_lobby") or "You already have an active lobby", "error", source)
            return false
        end

        local playerResult = GetPlayerJobData(source)
        if not playerResult then return false end

        local level = GetLevelInfo(playerResult.experience or 0)
        if level < (serverMission.minLevel or 1) then
            shared.Notify(_L("ui_level_not_enough") or "Your level is not high enough", "error", source)
            return false
        end

        Lobbies[identifier] = {
            id = identifier,
            ownerId = identifier,
            participants = {
                {
                    id = identifier,
                    name = playerResult.name,
                    level = level,
                    source = source
                }
            },
            selectedMissionId = serverMission.id,
            requiredTruck = serverMission.requiredTruck,
            started = false
        }

        shared.Notify(_L("lobby_created") or "Lobby created successfully", "success", source)
        UpdateLobbyForClients(identifier)

        return true
    end)


    -- Helper to handle the actual joining logic to avoid duplication
    local function PerformPlayerJoin(source, lobbyId)
        local identifier = modules.GetIdentifier(source)
        if not identifier then return false end
        
        local result = GetPlayerJobData(source)
        if not result then return false end
        
        if not Lobbies[lobbyId] then
            shared.Notify(_L("lobby_not_exists"), "error", source)
            return false
        end
        
        if Lobbies[lobbyId].started then
            shared.Notify(_L("mission_already_started"), "error", source)
            return false
        end
        
        -- Check if already in lobby
        for _, v in pairs(Lobbies[lobbyId].participants) do
            if v.id == identifier then
                return false
            end
        end
        
        -- Get mission to check max players
        local mission = nil
        for _, m in pairs(Missions) do
            if m.id == Lobbies[lobbyId].selectedMissionId then
                mission = m
                break
            end
        end
        
        -- Check max players
        if mission and mission.players and mission.players.max then
            if #Lobbies[lobbyId].participants >= mission.players.max then
                shared.Notify(_L("lobby_full"), "error", source)
                return false
            end
        end
    
        -- Calculate level
        local level = GetLevelInfo(result.experience or 0)

        shared.Notify(_L("joined_lobby"), "success", source)
    
        for _, v in pairs(Lobbies[lobbyId].participants) do
            shared.Notify(_L("player_joined_lobby", result.name), "success", v.source)
        end
    
        table.insert(Lobbies[lobbyId].participants, {
            id = identifier,
            name = result.name,
            level = level,
            source = source
        })
        
        UpdateLobbyForClients(lobbyId)
        return true
    end

    modules.RegisterCallback("invitePlayer", function(source, targetServerId)
        local identifier = modules.GetIdentifier(source)
        if not identifier then return {false, "Invalid identifier"} end
        
        -- Find lobby owned by source
        if not Lobbies[identifier] then
            return {false, _L("you_dont_have_lobby") or "You don't have an active lobby"}
        end
        
        local lobby = Lobbies[identifier]
        
        -- Check if lobby already started
        if lobby.started then
            return {false, _L("mission_already_started") or "Cannot invite after mission started"}
        end
        
        -- Get mission to check max players
        local mission = nil
        for _, m in pairs(Missions) do
            if m.id == lobby.selectedMissionId then
                mission = m
                break
            end
        end
        
        -- Check max players
        if mission and mission.players and mission.players.max then
            if #lobby.participants >= mission.players.max then
                return {false, _L("lobby_full") or "Lobby is full"}
            end
        end
        
        -- Validate target player exists
        local targetSource = tonumber(targetServerId)
        if not targetSource or not GetPlayerName(targetSource) then
            return {false, _L("player_not_found") or "Player not found"}
        end
        
        local targetIdentifier = modules.GetIdentifier(targetSource)
        if not targetIdentifier then
            return {false, _L("player_not_found") or "Player not found (Identifier error)"}
        end
        
        -- Check if target is already in this lobby
        for _, p in pairs(lobby.participants) do
            if p.id == targetIdentifier then
                return {false, "Player already in lobby"}
            end
        end
        
        -- Check if target already has a pending invite from this lobby
        if PendingInvites[targetIdentifier] and PendingInvites[targetIdentifier].lobbyId == identifier then
            return {false, "Invite already sent"}
        end
        
        -- Get host name
        local hostData = GetPlayerJobData(source)
        local hostName = hostData and hostData.name or "Unknown"
        
        -- Store pending invite
        PendingInvites[targetIdentifier] = {
            lobbyId = identifier,
            hostName = hostName,
            missionName = mission and mission.name or "Unknown Mission",
            timestamp = os.time()
        }
        
        -- Send invite to target player
        TriggerClientEvent("aty_jobpack:lobby:invite", targetSource, {
            lobbyId = identifier,
            hostName = hostName,
            missionName = mission and mission.name or "Unknown Mission"
        })
        
        shared.Notify(_L("invite_sent"), "success", source)
        
        return {true, "Invite sent"}
    end)

    modules.RegisterCallback("acceptInvite", function(source, lobbyId)
        local identifier = modules.GetIdentifier(source)
        if not identifier then return false end
        
        -- Check pending invite
        if not PendingInvites[identifier] or PendingInvites[identifier].lobbyId ~= lobbyId then
            return false
        end
        
        -- Clear pending invite
        PendingInvites[identifier] = nil
        
        return PerformPlayerJoin(source, lobbyId)
    end)

    modules.RegisterCallback("declineInvite", function(source, lobbyId)
        local identifier = modules.GetIdentifier(source)
        if not identifier then return false end
        
        -- Clear pending invite
        if PendingInvites[identifier] then
            -- Notify host that invite was declined
            if Lobbies[lobbyId] then
                for _, p in pairs(Lobbies[lobbyId].participants) do
                    if p.id == lobbyId then -- Owner
                        shared.Notify(_L("invite_declined"), "error", p.source)
                        break
                    end
                end
            end
            PendingInvites[identifier] = nil
        end
        
        return true
    end)

    modules.RegisterCallback("joinLobby", function(source, lobbyId)
        return PerformPlayerJoin(source, lobbyId)
    end)

    modules.RegisterCallback("leaveLobby", function(source, lobbyId)
        local identifier = modules.GetIdentifier(source)
        if not identifier then return false end
        
        if not Lobbies[lobbyId] then
            return false
        end
        
        -- If owner leaves, delete lobby
        if Lobbies[lobbyId].ownerId == identifier then
            for k, v in pairs(Lobbies[lobbyId].participants) do
                TriggerClientEvent("aty_jobpack:lobby:remove", v.source)
            end
            Lobbies[lobbyId] = nil
            return true
        end
        
        for k, v in pairs(Lobbies[lobbyId].participants) do
            if v.id == identifier then
                table.remove(Lobbies[lobbyId].participants, k)
                UpdateLobbyForClients(lobbyId)
                shared.Notify(_L("left_lobby"), "success", source)
    
                return true
            end
        end
        
        return false
    end)

    modules.RegisterCallback("kickPlayer", function(source, targetId)
        local identifier = modules.GetIdentifier(source)
        if not identifier then return false end
        
        -- Helper to find lobby by owner (source)
        local lobbyId = identifier -- Assuming lobby ID is owner's identifier
        
        if not Lobbies[lobbyId] then
            return false
        end
        
        if Lobbies[lobbyId].ownerId ~= identifier then
            return false
        end
        
        for k, v in pairs(Lobbies[lobbyId].participants) do
            if v.id == targetId then
                -- Notify kicked player
                TriggerClientEvent("aty_jobpack:lobby:remove", v.source)
                shared.Notify(_L("kicked_from_lobby"), "error", v.source)
    
                table.remove(Lobbies[lobbyId].participants, k)
                UpdateLobbyForClients(lobbyId)
                
                shared.Notify(_L("player_kicked"), "success", source)
    
                return true
            end
        end
    
        shared.Notify(_L("player_not_found_lobby"), "error", source)
    
        return false
    end)

    modules.RegisterCallback("disbandLobby", function(source, lobbyId)
        local identifier = modules.GetIdentifier(source)
        if not identifier then return false end
        
        local result = GetPlayerJobData(source)
        if not result then return false end
        
        if not Lobbies[lobbyId] then
            return false
        end
        
        local lobby = Lobbies[lobbyId]
        if lobby.ownerId ~= identifier then
            return false
        end
    
        local mission = nil
        for k, v in pairs(Missions) do
            if v.id == lobby.selectedMissionId then
                mission = v
                break
            end
        end
    
        for k, v in pairs(lobby.participants) do
            TriggerClientResets(v.source, mission)
            shared.Notify(_L("lobby_disbanded"), "error", v.source)
        end
        
        CleanupMissionResources(lobby, mission)
        
        Lobbies[lobbyId] = nil
        
        return true
    end)

    modules.RegisterCallback("selectMission", function(source, data)
        local mission = data.mission
        local lobbyId = data.lobbyId

        local identifier = modules.GetIdentifier(source)
        if not identifier then return false end
        if not mission or not mission.id then return false end

        -- Resolve the mission server-side; the client's copy is untrusted.
        local serverMission = GetMissionById(mission.id)
        if not serverMission then return false end

        local result = GetPlayerJobData(source)
        if not result then return false end

        if not Lobbies[lobbyId] then
            return false
        end

        if Lobbies[lobbyId].ownerId ~= identifier then
            return false
        end

        if GetLevelInfo(result.experience or 0) < (serverMission.minLevel or 1) then
            shared.Notify(_L("ui_level_not_enough") or "Your level is not high enough", "error", source)
            return false
        end

        Lobbies[lobbyId].selectedMissionId = serverMission.id
        Lobbies[lobbyId].requiredTruck = serverMission.requiredTruck

        UpdateLobbyForClients(lobbyId)

        return true
    end)

    modules.RegisterCallback("leaveJob", function(source, lobbyId)
        local identifier = modules.GetIdentifier(source)
        if not identifier then return false end
        
        local result = GetPlayerJobData(source)
        if not result then return false end
        
        if not Lobbies[lobbyId] then
            return false
        end
        
        local lobby = Lobbies[lobbyId]
        
        local mission = nil
        for k, v in pairs(Missions) do
            if v.id == lobby.selectedMissionId then
                mission = v
                break
            end
        end
        
        local playerFound = false
        local playerName = result.name
        for k, v in pairs(lobby.participants) do
            if v.id == identifier then
                TriggerClientResets(v.source, mission)

                table.remove(lobby.participants, k)
                playerFound = true
                break
            end
        end

        if not playerFound then
            return false
        end

        -- Free any carry / point-lock state the leaving player was holding so the
        -- rest of the lobby isn't blocked.
        if lobby.isCarrying == source then lobby.isCarrying = nil end
        if lobby.busyProps then
            for netId, owner in pairs(lobby.busyProps) do
                if owner == source then lobby.busyProps[netId] = nil end
            end
        end
        local rd = lobby.jobEntities and lobby.jobEntities.repairData
        if rd and rd.selectedPoints then
            for _, pt in ipairs(rd.selectedPoints) do
                if pt.occupiedBy == source then pt.occupiedBy = nil end
            end
        end
        
        shared.Notify(_L("left_job"), "error", source)
        
        if #lobby.participants == 0 then
            CleanupMissionResources(lobby, mission)
            Lobbies[lobbyId] = nil
        else
            for k, v in pairs(lobby.participants) do
                shared.Notify(_L("player_left_job", playerName), "info", v.source)
            end
            
            UpdateLobbyForClients(lobbyId)
        end
        
        return true
    end)
    
    modules.RegisterCallback('aty_jobpack:server:getLobbyState', function(source, lobbyId)
        local identifier = modules.GetIdentifier(source)
        local lobby = Lobbies[lobbyId] or FindLobbyById(identifier)
        if lobby then
            return {
                entities = lobby.jobEntities,
                phase = lobby.phase,
                started = lobby.started,
                itemsLoaded = lobby.itemsLoaded,
                itemsDelivered = lobby.itemsDelivered
            }
        end
        return nil
    end)

    -- Automatic cleanup for stale invites
    Citizen.CreateThread(function()
        while true do
            Wait(120000) -- Check every 2 minutes
            local now = os.time()
            for id, invite in pairs(PendingInvites) do
                if now - invite.timestamp > 300 then -- 5 minutes
                    PendingInvites[id] = nil
                end
            end
        end
    end)
end)

