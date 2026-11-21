while not modules do
    Wait(100)
end

local function loadModel(model)
    if not IsModelInCdimage(model) then return false end
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(0)
    end
    return true
end

local function loadAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        RequestAnimDict(dict)
        Wait(0)
    end
end

RegisterNetEvent("aty_fishing:useTreasure", function()
    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped, false) then return end
    
    local coords = GetEntityCoords(ped)
    local forward = GetEntityForwardVector(ped)
    local chestCoords = coords + forward * 0.8
    
    local animDict = "amb@medic@standing@kneel@base"
    local animName = "base"
    
    loadAnimDict(animDict)
    
    local model = `h4_prop_h4_chest_01a`
    if not loadModel(model) then
        model = `prop_box_tea01a`
        loadModel(model)
    end
    
    local chest = CreateObject(model, chestCoords.x, chestCoords.y, chestCoords.z - 1.0, true, true, false)
    PlaceObjectOnGroundProperly(chest)
    SetEntityHeading(chest, GetEntityHeading(ped))
    
    TaskPlayAnim(ped, animDict, animName, 8.0, -8.0, -1, 1, 0, false, false, false)
    
    shared.Notify(_L("opening_treasure"), "info")
    
    Wait(5000)
    
    ClearPedTasks(ped)
    
    local result = modules.TriggerCallback("aty_fishing:openTreasure", true)
    
    Wait(1000)
    DeleteObject(chest)
    SetModelAsNoLongerNeeded(model)
end)
