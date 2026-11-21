-- [server/open.lua]
-- Exposed functions for server owners to integrate their specific framework features or custom phone APIs.

ServerIntegration = {}

-- Example: Phone API to send a delivery order to couriers
function ServerIntegration.SendDeliveryToPhone(courierId, data)
    -- TriggerEvent("qs-smartphone:server:addDelivery", courierId, data)
    -- TriggerEvent("lb-phone:server:addDelivery", courierId, data)
    print("Delivery request sent to phone logic for courier:", courierId, "Data:", json.encode(data))
end

-- Validate if player has enough money from their bank or cash
function ServerIntegration.RemoveMoney(source, amount, paymentType)
    -- This relies on `aty_lib` to handle money removal universally,
    -- but server owners can override it here if they use custom banking.
    -- return exports.aty_lib:RemoveMoney(source, amount, paymentType)
    return true -- Mock implementation
end

function ServerIntegration.AddMoney(source, amount, paymentType)
    -- return exports.aty_lib:AddMoney(source, amount, paymentType)
    return true
end

-- ============================================================================
-- JOB INTEGRATION
--
-- Optional: a restaurant created with a `requiredJob` only sells to players who
-- already hold that job, and everyone hired into it is given the same job —
-- owner at Config.JobGrades.Owner, staff at Config.JobGrades.Employee.
--
-- These live here, outside escrow, precisely because job systems differ. Override
-- them if you use a custom job resource; the rest of the script only ever calls
-- these three functions.
-- ============================================================================

--- The player's current job name, or nil when it cannot be determined.
function ServerIntegration.GetPlayerJob(source)
    local player = AtyLib and AtyLib.GetPlayer and AtyLib.GetPlayer(source)
    if not player then return nil end

    -- qb-core
    if player.PlayerData and player.PlayerData.job then
        return player.PlayerData.job.name
    end
    -- es_extended
    if player.job then return player.job.name end
    if player.getJob then
        local job = player.getJob()
        return job and job.name
    end
    return nil
end

--- Give a player a job at a grade. Returns true when it was actually applied, so
--- callers can tell "job set" apart from "no job system available" instead of
--- assuming success.
function ServerIntegration.SetPlayerJob(source, jobName, grade)
    if not jobName or jobName == "" then return false end
    grade = tonumber(grade) or 0

    local player = AtyLib and AtyLib.GetPlayer and AtyLib.GetPlayer(source)
    if not player then return false end

    -- qb-core
    if player.Functions and player.Functions.SetJob then
        return player.Functions.SetJob(jobName, grade) ~= false
    end
    -- es_extended
    if player.setJob then
        player.setJob(jobName, grade)
        return true
    end
    return false
end

--- Put a player back on the framework's default/unemployed job. Called when
--- someone is fired or an owner is detached, so a restaurant job does not outlive
--- the employment that granted it.
function ServerIntegration.ClearPlayerJob(source)
    return ServerIntegration.SetPlayerJob(source, Config.UnemployedJob or "unemployed", 0)
end

--- The player's job grade. Used to decide who counts as the boss of a job-owned
--- restaurant, so the job's own hierarchy drives it rather than a second one here.
function ServerIntegration.GetPlayerJobGrade(source)
    local player = AtyLib and AtyLib.GetPlayer and AtyLib.GetPlayer(source)
    if not player then return 0 end

    -- qb-core
    if player.PlayerData and player.PlayerData.job and player.PlayerData.job.grade then
        return tonumber(player.PlayerData.job.grade.level) or 0
    end
    -- es_extended
    if player.job then return tonumber(player.job.grade) or 0 end
    if player.getJob then
        local job = player.getJob()
        return job and tonumber(job.grade) or 0
    end
    return 0
end

--- Is this player a server admin? Used to let admins open any restaurant's management
--- panel and edit its recipes regardless of the per-restaurant rules. Kept here with the
--- other integration hooks so a server using its own permission system can override it.
function ServerIntegration.IsAdmin(source)
    return ATY_FrameworkAdmin ~= nil and ATY_FrameworkAdmin(source) or false
end

-- ============================================================================
-- GARAGE SCRIPT HOOKS
--
-- A server that runs a garage script has two things tracking the same delivery van,
-- and neither knows about the other: the garage can hand out a second copy of a van
-- this script already put on the road. These two hooks close that gap by telling the
-- garage what this script did.
--
-- JG Advanced Garages is wired up below because it publishes exactly the two server
-- exports needed for this, and nothing here touches its database or its internals —
-- only its documented public surface. Any other garage script can be wired the same
-- way by replacing the bodies.
-- ============================================================================

--- Called right after this script spawns a restaurant's delivery vehicle.
--- `plate` is the van's plate (always "ATY" followed by the restaurant id) and `netId`
--- its network id. Tell the garage the vehicle is out, so it refuses to spawn another.
function ServerIntegration.OnDeliveryVehicleSpawned(plate, netId)
    if not plate or not netId then return end

    if GetResourceState("jg-advancedgarages") == "started" then
        -- registerVehicleOutside(plate, netId) — documented server export, v3.2.5+.
        pcall(function()
            exports["jg-advancedgarages"]:registerVehicleOutside(plate, netId)
        end)
    end
end

--- Called when the vehicle goes back — stored from the panel, recalled, or sold.
--- Releases the garage's hold so the van can be taken out again from its side.
function ServerIntegration.OnDeliveryVehicleReturned(plate)
    if not plate then return end

    if GetResourceState("jg-advancedgarages") == "started" then
        -- deleteOutsideVehicle(plate) — documented server export, v3.2.5+.
        pcall(function()
            exports["jg-advancedgarages"]:deleteOutsideVehicle(plate)
        end)
    end
end

-- ============================================================================
-- NEEDS / STATUS HOOK
-- ============================================================================

--- Raise a player's hunger or thirst. `kind` is "hunger" or "thirst"; `amount` is on
--- the 0..100 scale every item and recipe in this script uses.
---
--- This is the only place the script touches the needs system, and it is here rather
--- than in escrowed code on purpose: qb-core keeps needs in player metadata and
--- es_extended in esx_status, but plenty of servers run something else (a custom HUD,
--- a standalone status resource) and then eating played the animation while the bar
--- never moved. Replace the body with a call to whatever your server uses.
function ServerIntegration.AddStatus(source, kind, amount)
    amount = tonumber(amount) or 0
    if amount <= 0 then return end

    if GetResourceState("qb-core") == "started" then
        local QBCore = exports["qb-core"]:GetCoreObject()
        local Player = QBCore.Functions.GetPlayer(source)
        if not Player then return end

        local hunger = Player.PlayerData.metadata["hunger"] or 0
        local thirst = Player.PlayerData.metadata["thirst"] or 0
        if kind == "thirst" then
            thirst = math.min(100, thirst + amount)
        else
            hunger = math.min(100, hunger + amount)
        end
        Player.Functions.SetMetaData(kind == "thirst" and "thirst" or "hunger", kind == "thirst" and thirst or hunger)
        TriggerClientEvent("hud:client:UpdateNeeds", source, hunger, thirst)

    elseif GetResourceState("es_extended") == "started" then
        -- esx_status works in a 0..1,000,000 range while QB uses 0..100, so the same
        -- per-item value drives both.
        local esxAmount = math.floor(amount * (Config.ESXStatusScale or 10000))
        TriggerClientEvent("esx_status:add", source, kind == "thirst" and "thirst" or "hunger", esxAmount)
    end
end
