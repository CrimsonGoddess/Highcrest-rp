

local nuiReady = false

RegisterNUICallback("uiLoaded", function(data, cb)
    -- Daha önce başarıyla işlendiyse tekrar şablonları gönderme, sadece cb çağır
    if nuiReady then
        cb("ok")
        return
    end

    isLoading = false
    local locale = Config.Locale or "en"
    
    SendNUIMessage({
        action = "setTranslations",
        val = LocalesUI[locale] or LocalesUI["en"]
    })
    
    SendNUIMessage({ action = "setTheme", theme = GetThemeVars() })

    SendNUIMessage({
        action = "setMenuData",
        items = Items,
        tasks = Tasks,
        zones = Zones,
        multiplayerMissions = Missions
    })

    nuiReady = true
    cb("ok")
end)

-- NUI veriyi kaybederse yeniden isteyebilir (retry sırasında)
RegisterNUICallback("getMenuData", function(data, cb)
    local locale = Config.Locale or "en"
    SendNUIMessage({
        action = "setTranslations",
        val = LocalesUI[locale] or LocalesUI["en"]
    })
    SendNUIMessage({ action = "setTheme", theme = GetThemeVars() })

    SendNUIMessage({
        action = "setMenuData",
        items = Items,
        tasks = Tasks,
        zones = Zones,
        multiplayerMissions = Missions
    })
    cb("ok")
end)

RegisterNUICallback('closeMenu', function(data, cb)
    cb('ok')
    SetNuiFocus(false, false)
    uiOpen = false
end)

RegisterNUICallback('purchase', function(data, cb)
    local resp = modules.TriggerCallback('aty_fishing:purchaseItems', data)
    cb(resp)
end)

RegisterNUICallback('sellItem', function(data, cb)
    local resp = modules.TriggerCallback('aty_fishing:sellItem', data)
    cb(resp)
end)

RegisterNUICallback('upgradeRod', function(data, cb)
    local resp = modules.TriggerCallback('aty_fishing:upgradeRod', data)
    cb(resp)
end)

RegisterNUICallback("getRodLevelData", function(data, cb)
    local resp = modules.TriggerCallback('aty_fishing:getRodLevelData', true)
    cb(resp)
end)

RegisterNUICallback('startTournament', function(data, cb)
    local resp = modules.TriggerCallback('aty_fishing:startTournament', data)
    cb(resp)
end)

RegisterNUICallback('invitePlayer', function(data, cb)
    local resp = modules.TriggerCallback('aty_fishing:invitePlayer', data)
    cb(resp)
end)

RegisterNUICallback('kickPlayer', function(data, cb)
    local resp = modules.TriggerCallback('aty_fishing:kickPlayer', data)
    cb(resp)
end)

RegisterNUICallback('acceptInvite', function(data, cb)
    local resp = modules.TriggerCallback('aty_fishing:acceptInvite', data)
    cb(resp)
end)

RegisterNUICallback('declineInvite', function(data, cb)
    cb({ success = true })
end)

RegisterNUICallback('startMultiplayerMission', function(data, cb)
    local resp = modules.TriggerCallback('aty_fishing:startMultiplayerMission', data)
    cb(resp)
end)

RegisterNUICallback('leaveLobby', function(data, cb)
    local resp = modules.TriggerCallback('aty_fishing:leaveLobby', data)
    cb(resp)
end)

RegisterNUICallback('getMultiplayerLobby', function(data, cb)
    local resp = modules.TriggerCallback('aty_fishing:getMultiplayerLobby', data)
    cb(resp)
end)

-- toggleRodPart is registered in client/fishing.lua alongside the assembly prop;
-- a second registration here would just shadow it.

RegisterNUICallback('rentBoat', function(data, cb)
    -- Only the model is sent; the server resolves the price from the config
    local resp = modules.TriggerCallback('aty_fishing:rentBoat', { model = data.model })
    if not resp or not resp.success then
        cb({ success = false, error = "Rent rejected" })
        return
    end

    SetNuiFocus(false, false)
    uiOpen = false

    local model = resp.model
    local coords = data.coords

    RequestModel(model)
    local timeout = 0
    while not HasModelLoaded(model) and timeout < 50 do
        Wait(100)
        timeout = timeout + 1
    end

    if not HasModelLoaded(model) then
        shared.Notify(_L("failed_load_model"), "error")
        cb({ success = false, error = "Model failed to load" })
        return
    end

    local vehicle = CreateVehicle(model, coords.x, coords.y, coords.z, coords.w or 0.0, true, false)
    SetModelAsNoLongerNeeded(model)

    local ped = PlayerPedId()
    TaskWarpPedIntoVehicle(ped, vehicle, -1)

    shared.SetFuel(vehicle, 100.0)
    shared.KeyExport(vehicle, GetVehicleNumberPlateText(vehicle))

    activeRentedBoat = vehicle
    activeRentedBoatPrice = resp.price

    local blip = AddBlipForEntity(vehicle)
    SetBlipSprite(blip, 427)
    SetBlipColour(blip, 2)
    SetBlipScale(blip, 0.8)
    SetBlipAsShortRange(blip, true)

    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(_L("blip_boat"))
    EndTextCommandSetBlipName(blip)

    shared.Notify(_L("boat_rented"), "success")
    cb({ success = true })
end)