PlayersData = {}
Lobbies = {}
dirtyPlayers = {}
local cachedLeaderboard = nil
local lastLeaderboardRefresh = 0

RegisterCommand("givexp", function(source, args, rawCommand)
    local targetId = tonumber(args[1])
    local amount = tonumber(args[2])

    if not targetId or not amount then
        print("Usage: givexp [playerId] [amount]")
        return
    end

    local success, newXP, newLevel = ModifyPlayerEXP(targetId, amount)

    if success then
        local msg = string.format("Gave %d EXP to player %d. New XP: %d (Lvl %d)", amount, targetId, newXP, newLevel)
        print(msg)
    else
        local msg = "Failed to give EXP. Player not found or data error."
        print(msg)
    end
end, true)

RegisterCommand("removexp", function(source, args, rawCommand)
    local targetId = tonumber(args[1])
    local amount = tonumber(args[2])

    if not targetId or not amount then
        print("Usage: removexp [playerId] [amount]")
        return
    end

    local success, newXP, newLevel = ModifyPlayerEXP(targetId, -amount)

    if success then
        print(string.format("Removed %d EXP from player %d. New XP: %d (Lvl %d)", amount, targetId, newXP, newLevel))
    else
        print("Failed to remove EXP. Player not found or data error.")
    end
end, true)

function ModifyPlayerEXP(targetId, amount)
    if not modules then return false, 0, 0 end
    local identifier = modules.GetIdentifier(targetId)
    if not identifier then
        return false, 0, 0
    end
    
    local result = PlayersData[identifier]

    if not result then
        return false, 0, 0
    end

    local newXP = result.experience + amount
    if newXP < 0 then newXP = 0 end

    local newLevel, requiredXP = GetLevelInfo(newXP)

    result.experience = newXP
    result.level = newLevel
    result.requiredXP = requiredXP

    PlayersData[identifier] = result
    dirtyPlayers[identifier] = true -- Flag for saving
    
    TriggerClientEvent("aty_jobpack:playerDataUpdated", targetId, result)

    return true, newXP, newLevel
end

function SavePlayer(identifier)
    if not modules or not identifier then return end
    local data = PlayersData[identifier]
    if not data then return end
    modules.ExecuteSql("UPDATE aty_jobpack SET experience = ?, jobStats = ?, missionHistory = ?, totalEarnings = ?, currentStreak = ?, achievements = ?, owned_trucks = ?, dailyEarnings = ? WHERE identifier = ?", {
        data.experience,
        json.encode(data.jobStats),
        json.encode(data.missionHistory),
        data.totalEarnings,
        data.currentStreak,
        json.encode(data.achievements or {}),
        json.encode(data.owned_trucks or {}),
        json.encode(data.dailyEarnings or {}),
        identifier
    })
    dirtyPlayers[identifier] = nil
end

function SaveAllDirtyPlayers()
    if not modules then return end
    for identifier in pairs(dirtyPlayers) do
        SavePlayer(identifier)
    end
end

CreateThread(function()
    while true do
        Wait(60000)
        if next(dirtyPlayers) then
            SaveAllDirtyPlayers()
        end
    end
end)

-- Flush any unsaved progress on resource restart so the last minute isn't lost.
AddEventHandler("onResourceStop", function(resource)
    if resource ~= GetCurrentResourceName() then return end
    SaveAllDirtyPlayers()
end)

-- Persist and clean up when a player disconnects mid-job.
AddEventHandler("playerDropped", function()
    local src = source
    if not modules then return end
    local identifier = modules.GetIdentifier(src)
    if not identifier then return end

    if dirtyPlayers[identifier] then
        SavePlayer(identifier)
    end

    -- Remove the player from any lobby they were part of.
    local lobby = FindLobbyById and FindLobbyById(identifier)
    if lobby then
        local mission = GetMissionById(lobby.selectedMissionId)
        if lobby.isCarrying == src then lobby.isCarrying = nil end

        local remaining = {}
        for _, p in pairs(lobby.participants) do
            if p.id ~= identifier and p.source ~= src then
                remaining[#remaining + 1] = p
            end
        end
        lobby.participants = remaining

        if #lobby.participants == 0 then
            CleanupMissionResources(lobby, mission)
            Lobbies[lobby.id] = nil
        else
            UpdateLobbyForClients(lobby.id)
        end
    end

    if PendingInvites and PendingInvites[identifier] then
        PendingInvites[identifier] = nil
    end

    PlayersData[identifier] = nil
end)

Citizen.CreateThread(function()
    while modules == nil do
        modules = exports["aty_lib"]:getModules()
        if modules then
            shared = exports["aty_lib"]:getShared()
        end
        Wait(100)
    end

    modules.RegisterCallback("playerLoaded", function(source)
        local result = GetPlayerJobData(source)
    
        if result then
            local identifier = modules.GetIdentifier(source)
            if not identifier then return false end
    
            -- Calculate player level from experience
            local experience = result.experience or 0
            local level, requiredXP = GetLevelInfo(experience)

            -- Add level and requiredXP to result
            result.level = level
            result.requiredXP = requiredXP
            -- Non-reversible id used for the shared leaderboard (avoids leaking licenses).
            result.leaderboardId = tostring(GetHashKey(identifier))
    
            -- Calculate level and requiredXP for each job in jobStats
            if result.jobStats then
                local jobTypes = {"trucker", "garbage", "delivery", "farming", "electrician", "gasstation"}
                
                for _, jobType in ipairs(jobTypes) do
                    if result.jobStats[jobType] then
                        local jobXP = result.jobStats[jobType].currentXP or 0
                        local jobLevel, jobRequiredXP = GetLevelInfo(jobXP)
                        result.jobStats[jobType].level = jobLevel
                        result.jobStats[jobType].requiredXP = jobRequiredXP
                    end
                end
            end
    
            PlayersData[identifier] = result
            return result
        else
            print("Couldn't load data for player", source)
            return false
        end
    end)
    
    modules.RegisterCallback("getLeaderboard", function(source)
        local now = os.time()
        
        -- Return cached version if still valid (5 minutes)
        if cachedLeaderboard and (now - lastLeaderboardRefresh < 300) then
            return cachedLeaderboard
        end

        -- Get all players from the database
        local allPlayers = modules.ExecuteSql("SELECT * FROM aty_jobpack ORDER BY experience DESC LIMIT 200", {})
        
        if not allPlayers or #allPlayers == 0 then
            cachedLeaderboard = {}
            lastLeaderboardRefresh = now
            return {}
        end
        
        local leaderboard = {}
        
        for i, player in ipairs(allPlayers) do
            -- Decode JSON fields
            local missionHistory = {}
            if player.missionHistory and type(player.missionHistory) == "string" then
                missionHistory = json.decode(player.missionHistory) or {}
            elseif player.missionHistory and type(player.missionHistory) == "table" then
                missionHistory = player.missionHistory
            end
            
            local jobStats = {}
            if player.jobStats and type(player.jobStats) == "string" then
                jobStats = json.decode(player.jobStats) or {}
            elseif player.jobStats and type(player.jobStats) == "table" then
                jobStats = player.jobStats
            end
            
            -- Calculate player level
            local level = GetLevelInfo(player.experience or 0)

            -- Calculate total earnings
            local totalEarnings = player.totalEarnings or 0
            
            -- Get completed missions count
            local completedMissions = type(missionHistory) == "table" and #missionHistory or 0
            
            -- Determine primary job type (the one with highest XP)
            local primaryJobType = "trucker"
            local highestJobXP = 0
            
            if type(jobStats) == "table" then
                for jobType, stats in pairs(jobStats) do
                    local currentXP = stats.currentXP or 0
                    if currentXP > highestJobXP then
                        highestJobXP = currentXP
                        primaryJobType = jobType
                    end
                end
            end
            
            table.insert(leaderboard, {
                id = tostring(GetHashKey(player.identifier)),
                name = player.name or "Unknown",
                totalEarnings = totalEarnings,
                level = level,
                completedMissions = completedMissions,
                rank = i,
                jobType = primaryJobType,
                jobEarnings = totalEarnings
            })
        end
        
        cachedLeaderboard = leaderboard
        lastLeaderboardRefresh = now
        
        return leaderboard
    end)
end)
