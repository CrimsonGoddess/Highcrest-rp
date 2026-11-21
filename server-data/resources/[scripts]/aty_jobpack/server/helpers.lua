function AddExperience(source, mission)
    if not modules or not source or not mission then return end
    
    local identifier = modules.GetIdentifier(source)
    if not identifier then return end
    
    local result = GetPlayerJobData(source)
    if not result then return end
    
    local xpGained = mission.experience or 100
    local currentXP = result.experience or 0
    local newXP = currentXP + xpGained
    
    -- Check for level up
    local oldLevel = GetLevelFromXP(currentXP)
    local newLevel = GetLevelFromXP(newXP)
    
    dirtyPlayers[identifier] = true

    -- If leveled up, trigger level achievements
    if newLevel > oldLevel then
        for i = oldLevel + 1, newLevel do
            TriggerAchievementByID(source, "global_level_" .. i)
        end
    end

    shared.Notify(_L("xp_gained", xpGained), "success", source)

    PlayersData[identifier].experience = newXP
    
    -- Update per-job XP in jobStats
    local jobType = mission.jobType
    if jobType and PlayersData[identifier].jobStats then
        if not PlayersData[identifier].jobStats[jobType] then
            PlayersData[identifier].jobStats[jobType] = { currentXP = 0 }
        end
        
        local jobCurrentXP = PlayersData[identifier].jobStats[jobType].currentXP or 0
        local jobNewXP = jobCurrentXP + xpGained
        
        PlayersData[identifier].jobStats[jobType].currentXP = jobNewXP
        
        -- Calculate job level and requiredXP
        local jobLevel, jobRequiredXP = GetLevelInfo(jobNewXP)
        PlayersData[identifier].jobStats[jobType].level = jobLevel
        PlayersData[identifier].jobStats[jobType].requiredXP = jobRequiredXP
    end
    
    return newLevel, oldLevel
end

function GetLevelFromXP(xp)
    local level = GetLevelInfo(xp or 0)
    return level
end

-- ── Daily earning limits ─────────────────────────────────────────────────────
-- Counters are kept server-side per player, stamped with the date so they reset
-- on their own, and persisted through the normal save path.

--- Returns today's counters, resetting them when the date has rolled over.
function GetDailyEarnings(identifier)
    local data = identifier and PlayersData[identifier]
    if not data then return nil end

    local today = os.date("%Y-%m-%d")

    if type(data.dailyEarnings) ~= "table" or data.dailyEarnings.date ~= today then
        data.dailyEarnings = { date = today, total = 0, jobs = {} }
    end

    data.dailyEarnings.jobs = data.dailyEarnings.jobs or {}
    return data.dailyEarnings
end

--- How much of `reward` the player is still allowed to earn for `jobType`.
--- Returns the payable amount and, when it was trimmed, the cap that did it.
function ApplyDailyEarningLimit(identifier, jobType, reward)
    local cfg = Config.DailyLimits
    if not cfg or not cfg.Enabled then return reward, nil end
    if not reward or reward <= 0 then return reward, nil end

    local stats = GetDailyEarnings(identifier)
    if not stats then return reward, nil end

    local allowed = reward
    local hitCap = nil

    local jobCap = jobType and cfg.PerJob and tonumber(cfg.PerJob[jobType])
    if jobCap and jobCap > 0 then
        local earned = stats.jobs[jobType] or 0
        local room = math.max(0, jobCap - earned)
        if room < allowed then
            allowed = room
            hitCap = "job"
        end
    end

    local totalCap = tonumber(cfg.TotalPerDay)
    if totalCap and totalCap > 0 then
        local room = math.max(0, totalCap - (stats.total or 0))
        if room < allowed then
            allowed = room
            hitCap = "total"
        end
    end

    return allowed, hitCap
end

--- Books an actually-paid amount against today's counters.
function RecordDailyEarning(identifier, jobType, amount)
    local cfg = Config.DailyLimits
    if not cfg or not cfg.Enabled then return end
    if not amount or amount <= 0 then return end

    local stats = GetDailyEarnings(identifier)
    if not stats then return end

    stats.total = (stats.total or 0) + amount
    if jobType then
        stats.jobs[jobType] = (stats.jobs[jobType] or 0) + amount
    end

    dirtyPlayers[identifier] = true
end

function AddRewards(source, mission, damage, itemsLost)
    if not modules or not source or not mission then return end
    
    local identifier = modules.GetIdentifier(source)
    if not identifier then return end
    
    local reward = mission.fee or 0
    damage = damage or 0
    itemsLost = itemsLost or 0
    
    local penaltyAmount = 0
    
    -- Vehicle Damage Penalty
    if damage > 0 then
        local penaltyMultiplier = (100 - damage) / 100
        if penaltyMultiplier < 0 then penaltyMultiplier = 0 end
        
        local oldReward = reward
        reward = math.floor(reward * penaltyMultiplier)
        penaltyAmount = penaltyAmount + (oldReward - reward)
    end
    
    -- Lost Items Penalty (Garbage Job)
    if itemsLost > 0 and mission.jobType == "garbage" then
        local totalItems = mission.trashesAmount or 20
        -- Deduct 5% of total fee per lost item, capped at 75% total penalty
        local lostPenalty = math.floor(mission.fee * (itemsLost * 0.05))
        local maxLostPenalty = math.floor(mission.fee * 0.75)
        
        if lostPenalty > maxLostPenalty then lostPenalty = maxLostPenalty end
        
        reward = reward - lostPenalty
        penaltyAmount = penaltyAmount + lostPenalty
        
        if reward < 0 then reward = 0 end
    end
    
    -- Trim the payout to whatever the player has left for today. GetPlayerJobData
    -- is called first because the limit reads from the cached record.
    local result = GetPlayerJobData(source)

    local cappedTo = nil
    if result then
        local payable, hitCap = ApplyDailyEarningLimit(identifier, mission.jobType, reward)
        if payable < reward then
            cappedTo = hitCap
            reward = payable
        end
    end

    -- Give money to player (framework-dependent)
    if reward > 0 then
        modules.AddMoney(source, reward)
        RecordDailyEarning(identifier, mission.jobType, reward)
    end

    if cappedTo then
        shared.Notify(
            cappedTo == "job" and _L("daily_job_limit_reached") or _L("daily_total_limit_reached"),
            "error",
            source
        )
    end

    -- Update total earnings and check earning achievements
    if result then
        dirtyPlayers[identifier] = true

        local totalEarnings = (result.totalEarnings or 0) + reward
        PlayersData[identifier].totalEarnings = totalEarnings
        
        -- Check earning achievements
        local earningThresholds = {10000, 50000, 100000, 250000, 500000, 1000000, 2500000, 5000000, 10000000}
        local earningNames = {"10k", "50k", "100k", "250k", "500k", "1m", "2_5m", "5m", "10m"}
        
        for i, threshold in ipairs(earningThresholds) do
            if totalEarnings >= threshold then
                TriggerAchievementByID(source, "global_earnings_" .. earningNames[i])
            end
        end
    end

    -- When the cap trimmed the payout to nothing the limit notice above already
    -- explains it; an "you earned $0" on top of it just reads as a bug.
    if reward > 0 or not cappedTo then
        if penaltyAmount > 0 then
            shared.Notify(_L("earned_with_penalty", reward, penaltyAmount), "warning", source)
        else
            shared.Notify(_L("earned_money", reward), "success", source)
        end
    end
end

function AddMissionHistory(source, mission, success, duration, participantCount, isOwner)
    local identifier = modules.GetIdentifier(source)
    if not identifier then return end
    
    local result = GetPlayerJobData(source)
    if not result then return end
    
    local history = result.missionHistory or {}
    if type(history) == "string" then
        history = json.decode(history) or {}
    end
    
    local missionStatus = success and "Completed" or "Failed"
    
    table.insert(history, 1, {
        id = mission.id,
        name = mission.name, 
        jobType = mission.jobType,
        fee = mission.fee,
        duration = duration,
        participantCount = participantCount,
        isOwner = isOwner,
        timestamp = os.time(),
        status = missionStatus
    })
    
    dirtyPlayers[identifier] = true

    -- Update streak
    UpdateStreak(source, success)
    
    -- Update mission count achievements (only for successful missions)
    if success then
        UpdateAchievementProgress(source, mission.jobType)
        
        if duration then
            CheckSpeedAchievements(source, duration)
        end
        
        if participantCount and participantCount > 1 then
            CheckSocialAchievements(source, participantCount, isOwner)
        end
        
        CheckMasteryAchievements(source)
    end

    PlayersData[identifier].missionHistory = history
end

function UpdateAchievementProgress(source, jobType)
    local identifier = modules.GetIdentifier(source)
    if not identifier then return end
    
    local result = GetPlayerJobData(source)
    if not result then return end
    
    -- Get mission count by job type
    local history = result.missionHistory or {}
    if type(history) == "string" then
        history = json.decode(history) or {}
    end
    
    -- Count total missions
    local totalMissions = #history
    
    -- Count job-specific missions
    local jobMissionCount = 0
    for _, m in ipairs(history) do
        if m.jobType == jobType then
            jobMissionCount = jobMissionCount + 1
        end
    end
    
    -- Global mission achievements
    local globalThresholds = {1, 10, 25, 50, 100, 250, 500, 1000}
    for _, threshold in ipairs(globalThresholds) do
        if totalMissions >= threshold then
            TriggerAchievementByID(source, "global_mission_" .. threshold)
        end
    end
    
    -- Job-specific achievements  
    if jobType and jobType ~= "" then
        local jobThresholds = {10, 25, 50, 100, 250, 500}
        for _, threshold in ipairs(jobThresholds) do
            if jobMissionCount >= threshold then
                TriggerAchievementByID(source, jobType .. "_" .. threshold)
            end
        end
    end
end

function CheckSpeedAchievements(source, duration)
    -- duration is in seconds
    local durationMinutes = duration / 60
    
    -- Speed Demon: Complete a mission in under 5 minutes
    if durationMinutes < 5 then
        TriggerAchievementByID(source, "global_speed_5min")
    end
    
    -- For speed achievements that count missions under 10 min
    if durationMinutes < 10 then
        AddAchievementProgress(source, "global_speed_10", 1)
        AddAchievementProgress(source, "global_speed_25", 1)
    end
end

function CheckSocialAchievements(source, participantCount, isOwner)
    local identifier = modules.GetIdentifier(source)
    if not identifier then return end
    
    local result = GetPlayerJobData(source)
    if not result then return end
    
    local history = result.missionHistory or {}
    if type(history) == "string" then
        history = json.decode(history) or {}
    end
    
    -- Team Player: Complete 10 missions in a lobby with others
    local teamMissions = 0
    local ownerMissions = 0
    local fullLobbyMissions = 0
    
    for _, m in ipairs(history) do
        if m.participantCount and m.participantCount > 1 then
            teamMissions = teamMissions + 1
            
            if m.isOwner then
                ownerMissions = ownerMissions + 1
            end
            
            if m.participantCount >= 4 then
                fullLobbyMissions = fullLobbyMissions + 1
            end
        end
    end
    
    if teamMissions >= 10 then
        TriggerAchievementByID(source, "team_player")
    end
    
    if ownerMissions >= 25 then
        TriggerAchievementByID(source, "squad_leader")
    end
    
    if fullLobbyMissions >= 50 then
        TriggerAchievementByID(source, "party_starter")
    end
end

function CheckMasteryAchievements(source)
    local identifier = modules.GetIdentifier(source)
    if not identifier then return end
    
    local result = GetPlayerJobData(source)
    if not result then return end
    
    local history = result.missionHistory or {}
    if type(history) == "string" then
        history = json.decode(history) or {}
    end
    
    -- Count missions per job type
    local jobCounts = {
        trucker = 0,
        garbage = 0,
        delivery = 0,
        electrician = 0,
    }
    
    for _, m in ipairs(history) do
        if m.jobType and jobCounts[m.jobType] then
            jobCounts[m.jobType] = jobCounts[m.jobType] + 1
        end
    end
    
    -- Check minimum count across all jobs
    local minCount = 999999
    for _, count in pairs(jobCounts) do
        if count < minCount then
            minCount = count
        end
    end
    
    if minCount >= 10 then
        TriggerAchievementByID(source, "global_mastery_10")
    end
    
    if minCount >= 25 then
        TriggerAchievementByID(source, "global_mastery_25")
    end
    
    if minCount >= 50 then
        TriggerAchievementByID(source, "global_mastery_50")
    end
end

function UpdateStreak(source, success)
    local identifier = modules.GetIdentifier(source)
    if not identifier then return end
    
    local result = GetPlayerJobData(source)
    if not result then return end
    
    local currentStreak = result.currentStreak or 0

    if success then
        currentStreak = currentStreak + 1
        dirtyPlayers[identifier] = true

        -- Unlock streak achievements when the *consecutive* streak reaches each threshold.
        local streakThresholds = {
            [5] = "global_streak_5",
            [10] = "global_streak_10",
            [25] = "global_streak_25",
            [50] = "global_streak_50",
        }
        local achId = streakThresholds[currentStreak]
        if achId then
            TriggerAchievementByID(source, achId)
        end
    else
        -- Reset streak on failure.
        currentStreak = 0
        dirtyPlayers[identifier] = true
    end

    PlayersData[identifier].currentStreak = currentStreak
end

function TriggerAchievementByID(source, achievementID, progressAmount)
    local identifier = modules.GetIdentifier(source)
    if not identifier then return end
    
    local result = GetPlayerJobData(source)
    if not result then return end
    
    -- Find achievement definition
    local achievementDef = nil
    for _, ach in ipairs(Achievements) do
        if ach.id == achievementID then
            achievementDef = ach
            break
        end
    end
    
    if not achievementDef then return end
    
    -- Get current achievements
    local achievements = result.achievements or {}
    if type(achievements) == "string" then
        achievements = json.decode(achievements) or {}
    end
    
    -- Find existing achievement progress
    local existingAch = nil
    local existingIndex = nil
    for i, ach in ipairs(achievements) do
        if ach.id == achievementID then
            existingAch = ach
            existingIndex = i
            break
        end
    end
    
    -- If already unlocked, skip
    if existingAch and existingAch.unlocked then return end
    
    -- Determine progress to add (default 1 if not specified, or set to requirement for instant unlock)
    progressAmount = progressAmount or achievementDef.requirement  -- Default: instant unlock
    
    if existingAch then
        -- Update existing progress
        existingAch.progress = math.min(existingAch.progress + progressAmount, achievementDef.requirement)
        
        -- Check if unlocked
        if existingAch.progress >= achievementDef.requirement then
            existingAch.unlocked = true
            existingAch.unlockedAt = os.time()
            
            -- Give reward
            if achievementDef.reward and achievementDef.reward > 0 then
                modules.AddMoney(source, achievementDef.reward)
            end
            
            shared.Notify(_L("achievement_unlocked", achievementDef.name), "success", source)
            TriggerClientEvent("aty_jobpack:achievementUnlocked", source, achievementDef)
        end
        
        achievements[existingIndex] = existingAch
    else
        -- Create new achievement entry
        local newProgress = math.min(progressAmount, achievementDef.requirement)
        local newAch = {
            id = achievementID,
            name = achievementDef.name,
            progress = newProgress,
            required = achievementDef.requirement,
            unlocked = newProgress >= achievementDef.requirement,
            unlockedAt = newProgress >= achievementDef.requirement and os.time() or nil,
            reward = achievementDef.reward
        }
        
        table.insert(achievements, newAch)
        
        -- If unlocked on first add
        if newAch.unlocked then
            if achievementDef.reward and achievementDef.reward > 0 then
                modules.AddMoney(source, achievementDef.reward)
            end
            
            shared.Notify(_L("achievement_unlocked", achievementDef.name), "success", source)
            TriggerClientEvent("aty_jobpack:achievementUnlocked", source, achievementDef)
        end
    end
    
    dirtyPlayers[identifier] = true
    PlayersData[identifier].achievements = achievements
end

-- Helper to add incremental progress (use for streak, speed counts etc.)
function AddAchievementProgress(source, achievementID, progressToAdd)
    progressToAdd = progressToAdd or 1
    
    local identifier = modules.GetIdentifier(source)
    if not identifier then return end
    
    local result = GetPlayerJobData(source)
    if not result then return end
    
    -- Find achievement definition
    local achievementDef = nil
    for _, ach in ipairs(Achievements) do
        if ach.id == achievementID then
            achievementDef = ach
            break
        end
    end
    
    if not achievementDef then return end
    
    -- Get current achievements
    local achievements = result.achievements or {}
    if type(achievements) == "string" then
        achievements = json.decode(achievements) or {}
    end
    
    -- Find existing achievement progress
    local existingAch = nil
    local existingIndex = nil
    for i, ach in ipairs(achievements) do
        if ach.id == achievementID then
            existingAch = ach
            existingIndex = i
            break
        end
    end
    
    -- If already unlocked, skip
    if existingAch and existingAch.unlocked then return end
    
    if existingAch then
        existingAch.progress = existingAch.progress + progressToAdd
        
        if existingAch.progress >= achievementDef.requirement then
            existingAch.unlocked = true
            existingAch.unlockedAt = os.time()
            
            if achievementDef.reward and achievementDef.reward > 0 then
                modules.AddMoney(source, achievementDef.reward)
            end
            
            shared.Notify(_L("achievement_unlocked", achievementDef.name), "success", source)
            TriggerClientEvent("aty_jobpack:achievementUnlocked", source, achievementDef)
        end
        
        achievements[existingIndex] = existingAch
    else
        local newAch = {
            id = achievementID,
            name = achievementDef.name,
            progress = progressToAdd,
            required = achievementDef.requirement,
            unlocked = progressToAdd >= achievementDef.requirement,
            unlockedAt = progressToAdd >= achievementDef.requirement and os.time() or nil,
            reward = achievementDef.reward
        }
        
        table.insert(achievements, newAch)
        
        if newAch.unlocked then
            if achievementDef.reward and achievementDef.reward > 0 then
                modules.AddMoney(source, achievementDef.reward)
            end
            
            shared.Notify(_L("achievement_unlocked", achievementDef.name), "success", source)
            TriggerClientEvent("aty_jobpack:achievementUnlocked", source, achievementDef)
        end
    end
    
    dirtyPlayers[identifier] = true
    PlayersData[identifier].achievements = achievements
end

function GetPlayerJobData(source)
    local identifier = modules.GetIdentifier(source)
    
    if identifier == nil then
        return false
    end

    if PlayersData[identifier] then
        return PlayersData[identifier]
    end

    local result = modules.ExecuteSql("SELECT * FROM aty_jobpack WHERE identifier = ?", {identifier})
    
    -- Check if we got results and extract the first row
    if result and type(result) == "table" and #result > 0 then
        local playerData = result[1]
        
        -- Decode JSON fields if they are strings
        if type(playerData.missionHistory) == "string" then
            playerData.missionHistory = json.decode(playerData.missionHistory) or {}
        end
        
        if type(playerData.achievements) == "string" then
            playerData.achievements = json.decode(playerData.achievements) or {}
        end

        if type(playerData.dailyEarnings) == "string" then
            playerData.dailyEarnings = json.decode(playerData.dailyEarnings) or nil
        end

        if type(playerData.jobStats) == "string" then
            playerData.jobStats = json.decode(playerData.jobStats) or {
                trucker = { currentXP = 0 },
                garbage = { currentXP = 0 },
                delivery = { currentXP = 0 },
                farming = { currentXP = 0 },
                electrician = { currentXP = 0 },
                gasstation = { currentXP = 0 },
            }
        end

        -- Ensure all job types exist (backfill for existing players)
        if not playerData.jobStats.trucker then playerData.jobStats.trucker = { currentXP = 0 } end
        if not playerData.jobStats.garbage then playerData.jobStats.garbage = { currentXP = 0 } end
        if not playerData.jobStats.delivery then playerData.jobStats.delivery = { currentXP = 0 } end
        if not playerData.jobStats.farming then playerData.jobStats.farming = { currentXP = 0 } end
        if not playerData.jobStats.electrician then playerData.jobStats.electrician = { currentXP = 0 } end
        if not playerData.jobStats.gasstation then playerData.jobStats.gasstation = { currentXP = 0 } end

        if type(playerData.owned_trucks) == "string" then
            playerData.owned_trucks = json.decode(playerData.owned_trucks) or {}
        else
            playerData.owned_trucks = {}
        end

        -- Check if player has no trucks, give default
        if #playerData.owned_trucks == 0 and Config.Trucks and Config.Trucks[1] then
            table.insert(playerData.owned_trucks, Config.Trucks[1].model)
            modules.ExecuteSql("UPDATE aty_jobpack SET owned_trucks = ? WHERE identifier = ?", {json.encode(playerData.owned_trucks), identifier})
        end

        PlayersData[identifier] = playerData
        return playerData
    else
        -- No data found, create new player entry
        local playerName = modules.GetPlayerNameBySource(source)
        
        if playerName == nil then
            return false
        end

        local defaultTrucks = {}
        if Config.Trucks and Config.Trucks[1] then
            table.insert(defaultTrucks, Config.Trucks[1].model)
        end

        local data = {
            identifier = identifier,
            name = playerName,
            experience = 0,
            missionHistory = {},
            achievements = {},
            owned_trucks = defaultTrucks,
            jobStats = {
                trucker = { currentXP = 0 },
                garbage = { currentXP = 0 },
                delivery = { currentXP = 0 },
                farming = { currentXP = 0 },
                electrician = { currentXP = 0 },
                gasstation = { currentXP = 0 },
            }

        }

        modules.ExecuteSql("INSERT INTO aty_jobpack (identifier, name, experience, missionHistory, achievements, owned_trucks, jobStats) VALUES (?, ?, ?, ?, ?, ?, ?)", {
            identifier, 
            playerName, 
            0, 
            json.encode({}), 
            json.encode({}), 
            json.encode(defaultTrucks),
            json.encode(data.jobStats)
        })
        
        PlayersData[identifier] = data
        return data
    end
end

function UpdateLobbyForClients(lobbyId)
    local lobby = Lobbies[lobbyId]
    if not lobby then return end

    local mission = GetMissionById(lobby.selectedMissionId)
    local jobType = mission and mission.jobType or "unknown"

    for _, v in pairs(lobby.participants) do
        local total = 0
        if jobType == "delivery" then
            if lobby.phase == "LOADING" then
                total = mission.loadAmount or 5
            else
                total = mission.totalDeliveries or (lobby.missionData and lobby.missionData.destinationIndices and #lobby.missionData.destinationIndices) or 3
            end
        elseif jobType == "trucker" then
            if lobby.phase == "LOADING" then
                total = mission.loadAmount or 5
            else
                if mission.trailer then total = 1 else total = mission.loadAmount or 5 end
            end
        elseif jobType == "electrician" then
            total = mission.repairAmount or 5
        elseif jobType == "garbage" then
            total = (lobby.jobEntities and lobby.jobEntities.collectionData and lobby.jobEntities.collectionData.totalBagsInMission) or mission.trashesAmount or 5
        end

        TriggerClientEvent("aty_jobpack:lobby:updateAndSync", v.source, {
            lobby = lobby,
            syncData = {
                started = lobby.started,
                phase = lobby.phase,
                itemsLoaded = lobby.itemsLoaded,
                itemsDelivered = lobby.itemsDelivered,
                missionData = lobby.missionData,
                jobType = jobType,
                isCarrying = lobby.isCarrying,
                itemsTakenFromTruck = lobby.itemsTakenFromTruck,
                jobEntities = lobby.jobEntities,
                repairData = lobby.jobEntities and lobby.jobEntities.repairData,
                total = total
            }
        })
    end
end

Citizen.CreateThread(function()
    while modules == nil do 
        modules = exports["aty_lib"]:getModules()
        if modules then
            shared = exports["aty_lib"]:getShared()
        end
        Wait(100) 
    end
end)
