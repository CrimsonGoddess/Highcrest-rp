local function resolveTargetSystem()
    if GetResourceState("ox_target") == "started" then
        return "ox"
    elseif GetResourceState("qb-target") == "started" then
        return "qb"
    end
    return nil
end

TargetSystem = resolveTargetSystem()

-- Registrations that arrived before a target resource was running.
--
-- Re-resolving TargetSystem on its own was not enough: every zone requested
-- before that point had already been dropped on the floor, so the job peds stood
-- there with no interaction until someone restarted this resource. They are held
-- here instead and replayed once a target script is up.
local pendingTargets = {}

local function queueTarget(entry)
    pendingTargets[#pendingTargets + 1] = entry
end

local function flushPendingTargets()
    if #pendingTargets == 0 or not TargetSystem then return end

    local queued = pendingTargets
    pendingTargets = {}

    local replayed = 0
    for _, e in ipairs(queued) do
        if e.kind == "circle" then
            AddTargetCircleZone(e.name, e.coords, e.radius, e.options)
            replayed = replayed + 1
        elseif e.kind == "entity" then
            if DoesEntityExist(e.entity) then
                AddTargetEntity(e.entity, e.optionsArray, e.distance)
                replayed = replayed + 1
            end
        elseif e.kind == "model" then
            AddTargetModel(e.models, e.optionsArray, e.distance)
            replayed = replayed + 1
        end
    end

    if replayed > 0 then
        print(("^2[aty_jobpack] %d interaction(s) dropped at boot were registered now that the target script is up.^7"):format(replayed))
    end
end

-- The target resource may start after this one; re-resolve and replay whatever
-- was dropped in the meantime.
AddEventHandler("onResourceStart", function(resource)
    if resource == "ox_target" or resource == "qb-target" then
        TargetSystem = resolveTargetSystem()
        flushPendingTargets()
    end
end)

-- Covers the case where the target resource was already running but had not been
-- picked up yet when this file was first evaluated.
CreateThread(function()
    for _ = 1, 40 do
        if TargetSystem then break end
        Wait(500)
        TargetSystem = resolveTargetSystem()
    end

    flushPendingTargets()
end)

function AddTargetCircleZone(name, coords, radius, options)
    if not TargetSystem then
        queueTarget({ kind = "circle", name = name, coords = coords, radius = radius, options = options })
        return
    end
    
    if TargetSystem == "ox" then
        exports.ox_target:addSphereZone({
            name = name,
            coords = coords,
            radius = radius,
            debug = false,
            options = {
                {
                    name = options.name or name,
                    label = options.label,
                    icon = options.icon,
                    distance = options.distance or 2.0,
                    onSelect = options.onSelect,
                    canInteract = options.canInteract,
                }
            }
        })
    elseif TargetSystem == "qb" then
        exports['qb-target']:AddCircleZone(
            name, 
            coords, 
            radius, 
            { 
                name = name, 
                debugPoly = false, 
                useZ = true 
            }, 
            {
                options = {
                    {
                        name = options.name or name,
                        label = options.label,
                        targeticon = options.icon,
                        action = options.onSelect,
                        canInteract = options.canInteract,
                    }
                },
                distance = options.distance or 2.0,
            }
        )
    end
end

function RemoveTargetZone(name)
    if not TargetSystem then return end
    if TargetSystem == "ox" then
        exports.ox_target:removeZone(name)
    elseif TargetSystem == "qb" then
        exports['qb-target']:RemoveZone(name)
    end
end

function AddTargetEntity(entity, optionsArray, distance)
    if not TargetSystem then
        queueTarget({ kind = "entity", entity = entity, optionsArray = optionsArray, distance = distance })
        return
    end
    
    if TargetSystem == "ox" then
        local oxOptions = {}
        for _, opt in ipairs(optionsArray) do
            table.insert(oxOptions, {
                name = opt.name,
                label = opt.label,
                icon = opt.icon,
                distance = opt.distance or distance or 2.0,
                onSelect = opt.onSelect,
                canInteract = opt.canInteract
            })
        end
        exports.ox_target:addLocalEntity(entity, oxOptions)
    elseif TargetSystem == "qb" then
        local qbOptions = {}
        for _, opt in ipairs(optionsArray) do
            table.insert(qbOptions, {
                name = opt.name,
                label = opt.label,
                targeticon = opt.icon,
                action = opt.onSelect,
                canInteract = opt.canInteract
            })
        end
        exports['qb-target']:AddTargetEntity(entity, {
            options = qbOptions,
            distance = distance or 2.0
        })
    end
end

function RemoveTargetEntity(entity, optionNames)
    if not TargetSystem then return end
    if TargetSystem == "ox" then
        exports.ox_target:removeLocalEntity(entity, optionNames)
    elseif TargetSystem == "qb" then
        exports['qb-target']:RemoveTargetEntity(entity, optionNames)
    end
end

function AddTargetModel(models, optionsArray, distance)
    if not TargetSystem then
        queueTarget({ kind = "model", models = models, optionsArray = optionsArray, distance = distance })
        return
    end
    
    if TargetSystem == "ox" then
        local oxOptions = {}
        for _, opt in ipairs(optionsArray) do
            table.insert(oxOptions, {
                name = opt.name,
                label = opt.label,
                icon = opt.icon,
                distance = opt.distance or distance or 2.0,
                onSelect = opt.onSelect,
                canInteract = opt.canInteract
            })
        end
        exports.ox_target:addModel(models, oxOptions)
    elseif TargetSystem == "qb" then
        local qbOptions = {}
        for _, opt in ipairs(optionsArray) do
            table.insert(qbOptions, {
                name = opt.name,
                label = opt.label,
                targeticon = opt.icon,
                action = opt.onSelect,
                canInteract = opt.canInteract
            })
        end
        exports['qb-target']:AddTargetModel(models, {
            options = qbOptions,
            distance = distance or 2.0
        })
    end
end

function RemoveTargetModel(models, optionNames)
    if not TargetSystem then return end
    if TargetSystem == "ox" then
        exports.ox_target:removeModel(models, optionNames)
    elseif TargetSystem == "qb" then
        exports['qb-target']:RemoveTargetModel(models, optionNames)
    end
end
