while not modules do
    Wait(100)
end

local ZoneCreator = {
    active   = false,
    fromMenu = false,
    points   = {},
    debugZone = nil,
    zoneType = 'poly'
}

local function GetGroundPointFromCamera()
    local camCoords  = GetGameplayCamCoord()
    local camForward = GetGameplayCamRot(2)
    local x = math.rad(camForward.x)
    local z = math.rad(camForward.z)
    local direction = vector3(
        -math.sin(z) * math.abs(math.cos(x)),
         math.cos(z) * math.abs(math.cos(x)),
         math.sin(x)
    )
    local dest = camCoords + direction * 50.0
    local rayHandle = StartShapeTestRay(
        camCoords.x, camCoords.y, camCoords.z,
        dest.x, dest.y, dest.z,
        1 + 16, PlayerPedId(), 4
    )
    local _, hit, endCoords = GetShapeTestResult(rayHandle)

    local hasWater, waterZ = GetWaterHeight(dest.x, dest.y, dest.z)
    if not hasWater then
        hasWater, waterZ = GetWaterHeight(camCoords.x + direction.x * 10.0, camCoords.y + direction.y * 10.0, camCoords.z)
    end

    if hasWater then
        if hit == 1 then
            if waterZ > endCoords.z then
                return vector3(endCoords.x, endCoords.y, waterZ)
            else
                return endCoords
            end
        else
            return vector3(camCoords.x + direction.x * 10.0, camCoords.y + direction.y * 10.0, waterZ)
        end
    end

    if hit == 1 then return endCoords end
    return nil
end

local function RefreshDebugZone()
    if ZoneCreator.debugZone then
        ZoneCreator.debugZone:destroy()
        ZoneCreator.debugZone = nil
    end
    if ZoneCreator.zoneType == 'circle' then
        if #ZoneCreator.points < 1 then return end
        ZoneCreator.debugZone = CircleZone:Create(vector2(ZoneCreator.points[1].x, ZoneCreator.points[1].y), tonumber(ZoneCreator.radius) or 50.0, {
            name = "zone_creator_preview",
            useZ = false,
            debugPoly = true
        })
    else
        if #ZoneCreator.points < 3 then return end
        local pts = {}
        for _, p in ipairs(ZoneCreator.points) do
            table.insert(pts, vector2(p.x, p.y))
        end
        local minZ = ZoneCreator.points[1].z - 5.0
        local maxZ = ZoneCreator.points[1].z + 8.0
        for _, p in ipairs(ZoneCreator.points) do
            if p.z - 5.0 < minZ then minZ = p.z - 5.0 end
            if p.z + 8.0 > maxZ then maxZ = p.z + 8.0 end
        end
        ZoneCreator.debugZone = PolyZone:Create(pts, {
            name        = "zone_creator_preview",
            minZ        = minZ,
            maxZ        = maxZ,
            debugColors = { walls = {0,255,200}, outline = {0,200,255}, grid = {200,100,255} },
            debug       = true,
        })
    end
end

local function SerializePoints()
    local pts = {}
    for _, p in ipairs(ZoneCreator.points) do
        table.insert(pts, {
            x = math.floor(p.x * 10) / 10,
            y = math.floor(p.y * 10) / 10,
            z = math.floor(p.z * 10) / 10,
        })
    end
    return pts
end

local function BroadcastUpdate()
    SendNUIMessage({ action = 'zoneHUDUpdate', count = #ZoneCreator.points })
    if ZoneCreator.fromMenu then
        SendNUIMessage({ action = 'zonePointsUpdate', points = SerializePoints() })
    end
end

local function DrawWorldMarkers()
    local currentPos = GetGroundPointFromCamera()
    
    for idx, p in ipairs(ZoneCreator.points) do
        DrawMarker(28, p.x, p.y, p.z, 0,0,0,0,0,0,0.3,0.3,0.3, 0,200,255,200, false,false,2,false,nil,nil,false)
        
        if idx > 1 then
            local prev = ZoneCreator.points[idx-1]
            DrawLine(prev.x, prev.y, prev.z, p.x, p.y, p.z, 0, 200, 255, 255)
        end
    end

    -- Where the next click lands. It used to be drawn only after the first point, so the
    -- first point could not be aimed at all.
    if currentPos then
        if #ZoneCreator.points > 0 then
            local last = ZoneCreator.points[#ZoneCreator.points]
            DrawLine(last.x, last.y, last.z, currentPos.x, currentPos.y, currentPos.z, 255, 255, 255, 150)
        end
        DrawMarker(28, currentPos.x, currentPos.y, currentPos.z, 0,0,0,0,0,0,0.3,0.3,0.3, 255,255,255,180, false,false,2,false,nil,nil,false)
        DrawMarker(2, currentPos.x, currentPos.y, currentPos.z + 1.2, 0,0,0, 180.0,0,0, 0.4,0.4,0.4, 0,200,255,200, true,false,2,false,nil,nil,false)

        -- A round zone with no centre yet: show the area it will cover
        if ZoneCreator.zoneType == 'circle' and #ZoneCreator.points == 0 then
            local d = (tonumber(ZoneCreator.radius) or 50.0) * 2.0
            DrawMarker(1, currentPos.x, currentPos.y, currentPos.z - 1.0, 0,0,0,0,0,0, d, d, 2.0, 0,200,255,60, false,false,2,false,nil,nil,false)
        end
    end

    if #ZoneCreator.points >= 3 then
        local first = ZoneCreator.points[1]
        local last = ZoneCreator.points[#ZoneCreator.points]
        DrawLine(first.x, first.y, first.z, last.x, last.y, last.z, 0, 255, 150, 100)
    end
end

local function AddPoint()
    local pos = GetGroundPointFromCamera()
    if not pos then
        shared.Notify(_L("no_ground"), 'error')
        return
    end
    
    if ZoneCreator.zoneType == 'circle' and #ZoneCreator.points >= 1 then
        shared.Notify(_L("circle_zone_one_point"), 'error')
        return
    end

    table.insert(ZoneCreator.points, pos)
    BroadcastUpdate()
    RefreshDebugZone()
end

local function RemoveLastPoint()
    if #ZoneCreator.points == 0 then return end
    table.remove(ZoneCreator.points)
    BroadcastUpdate()
    RefreshDebugZone()
end

local function ReopenMenu()
    Wait(50)
    uiOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'openMenu', menuType = 'zoneCreator' })
end

local function FinishZone()
    if ZoneCreator.zoneType == 'circle' then
        if #ZoneCreator.points < 1 then
            shared.Notify(_L("circle_zone_req_point"), 'error')
            return
        end
    else
        if #ZoneCreator.points < 3 then
            shared.Notify(_L("min_three_points"), 'error')
            return
        end
    end
    local pts      = SerializePoints()
    local fromMenu = ZoneCreator.fromMenu

    local coordsStr = ""
    for i, p in ipairs(ZoneCreator.points) do
        local comma = (i < #ZoneCreator.points) and "," or ""
        coordsStr = coordsStr .. ('    { "x": %.4f, "y": %.4f, "z": %.4f }%s\n'):format(p.x,p.y,p.z,comma)
    end

    ZoneCreator.active   = false
    ZoneCreator.fromMenu = false
    ZoneCreator.points   = {}
    if ZoneCreator.debugZone then
        ZoneCreator.debugZone:destroy()
        ZoneCreator.debugZone = nil
    end
    SendNUIMessage({ action = 'closeMenu', menuName = 'zoneCreatorHUD' })
    SendNUIMessage({ action = 'setZoneCreatorHidden', value = false })

    if fromMenu then
        SendNUIMessage({ action = 'zoneCreatorDone', points = pts })
        ReopenMenu()
    else
        shared.Notify(('[Zone Creator] %d points completed! View with F8.'):format(#pts), 'info')
    end
end

function StopCreator()
    if not ZoneCreator.active then return end
    local fromMenu = ZoneCreator.fromMenu

    ZoneCreator.active   = false
    ZoneCreator.fromMenu = false
    ZoneCreator.points   = {}

    if ZoneCreator.debugZone then
        ZoneCreator.debugZone:destroy()
        ZoneCreator.debugZone = nil
    end
    SendNUIMessage({ action = 'closeMenu', menuName = 'zoneCreatorHUD' })
    SendNUIMessage({ action = 'setZoneCreatorHidden', value = false })

    if fromMenu then
        ReopenMenu()
    else
        shared.Notify(_L("zone_creator_cancelled"), 'error')
    end
end

local function StartCreator(fromMenu, data)
    if ZoneCreator.active then return end

    ZoneCreator.active   = false
    ZoneCreator.fromMenu = fromMenu or false
    ZoneCreator.zoneType = data and data.zoneType or 'poly'
    ZoneCreator.radius   = data and tonumber(data.radius) or 50.0
    ZoneCreator.points   = {}

    Wait(100)
    ZoneCreator.active = true

    if not fromMenu then
        shared.Notify(_L("zone_creator_started"), 'info')
    end

    SendNUIMessage({ action = 'openMenu',      menuType = 'zoneCreatorHUD' })
    SendNUIMessage({ action = 'zoneHUDUpdate', count    = 0 })
    SendNUIMessage({ action = 'setZoneCreatorHidden', value = true })

    CreateThread(function()
        while ZoneCreator.active do
            DrawWorldMarkers()
            Wait(0)
        end
    end)

    CreateThread(function()
        local lmbCooldown   = false
        local backCooldown  = false
        local enterCooldown = false

        -- ESC (200) and P (199) open the pause menu, and the game opens it when the key is
        -- RELEASED, not when it is pressed. Blocking a fixed number of frames after the press was
        -- not enough: hold ESC a little longer and the release landed after the block ended. So
        -- keep both disabled until the key is let go (plus a few frames), and close the pause
        -- menu if it still got through.
        local function swallowPause()
            CreateThread(function()
                local releasedFor, waited = 0, 0
                while (waited < 400 or releasedFor < 10) and waited < 3000 do
                    DisableControlAction(0, 200, true)
                    DisableControlAction(0, 199, true)
                    if IsDisabledControlPressed(0, 200) or IsDisabledControlPressed(0, 199) then
                        releasedFor = 0
                    else
                        releasedFor = releasedFor + 1
                    end
                    if IsPauseMenuActive() then
                        SetFrontendActive(false)
                    end
                    waited = waited + GetFrameTime() * 1000
                    Wait(0)
                end
            end)
        end

        while ZoneCreator.active do
            DisableControlAction(0, 200, true)
            DisableControlAction(0, 199, true)

            if IsDisabledControlJustPressed(0, 24) and not lmbCooldown then
                lmbCooldown = true
                AddPoint()
                SetTimeout(300, function() lmbCooldown = false end)
            end
            if IsControlJustPressed(0, 194) and not backCooldown then
                backCooldown = true
                RemoveLastPoint()
                SetTimeout(300, function() backCooldown = false end)
            end
            if IsControlJustPressed(0, 201) and not enterCooldown then
                enterCooldown = true
                swallowPause()
                FinishZone()
                break
            end
            if IsDisabledControlJustPressed(0, 200) then
                swallowPause()
                StopCreator()
                break
            end
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 25, true)
            Wait(0)
        end
    end)
end

-- CreateThread(function()
--     local cfg = Config.ZoneCreatorMenu
--     if not cfg or not cfg.active then return end

--     RegisterCommand(cfg.command, function()
--         if ZoneCreator.active then
--             StopCreator()
--             return
--         end
--         uiOpen = true
--         SetNuiFocus(true, true)
--         SendNUIMessage({ action = 'openMenu', menuType = 'zoneCreator' })
--     end, true)

--     if cfg.keybind and cfg.keybind ~= '' then
--         RegisterKeyMapping(cfg.command, 'Zone Creator Menu', 'keyboard', cfg.keybind)
--     end
-- end)

-- Config.ZoneCreatorMenu.keybind. The command itself is registered on the server, which also
-- checks the permission, so a key bound here only ever opens the creator for admins.
do
    local cfg = Config.ZoneCreatorMenu
    if cfg and cfg.active and type(cfg.keybind) == 'string' and cfg.keybind ~= '' then
        RegisterKeyMapping(cfg.command, 'Zone Creator Menu', 'keyboard', cfg.keybind)
    end
end

RegisterNetEvent('aty_fishing:client:OpenZoneCreatorMenu', function()
    if ZoneCreator.active then
        StopCreator()
        return
    end
    
    uiOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'openMenu', menuType = 'zoneCreator' })
end)

RegisterNUICallback('startZoneCreator', function(data, cb)
    cb('ok')
    SetNuiFocus(false, false)
    uiOpen = false
    StartCreator(true, data)
end)

-- The zone creator's "use my position": the centre of a round zone is where you are standing
RegisterNUICallback('getMyPosition', function(_, cb)
    local c = GetEntityCoords(PlayerPedId())
    cb({
        x = math.floor(c.x * 10) / 10,
        y = math.floor(c.y * 10) / 10,
        z = math.floor(c.z * 10) / 10,
    })
end)

RegisterNUICallback('saveZone', function(data, cb)
    -- No answer is a failure, not a success
    local resp = modules.TriggerCallback('aty_fishing:saveZone', data) or { success = false, errorKey = 'server_no_response' }
    cb(resp)

    if resp.success then
        shared.Notify(_L("zone_saved"), 'success')
        
        local found = false
        for i, z in ipairs(Zones) do
            if z.id == data.id then
                Zones[i] = data
                found = true
                break
            end
        end
        if not found then table.insert(Zones, data) end
        
        -- Update the world object and blip
        exports[GetCurrentResourceName()]:CreateZoneObject(data)

        SendNUIMessage({
            action = "setMenuData",
            items = Items,
            tasks = Tasks,
            zones = Zones,
            multiplayerMissions = Missions
        })
    else
        -- Say what is wrong with the zone, not just that saving failed
        shared.Notify(_L(resp.errorKey or "zone_save_failed"), 'error')
    end
end)

RegisterNUICallback('deleteZone', function(data, cb)
    local resp = modules.TriggerCallback('aty_fishing:deleteZone', data) or { success = false }
    cb(resp)

    if resp.success then
        shared.Notify(_L("zone_deleted"), 'success')
        
        for i, z in ipairs(Zones) do
            if z.id == data.id then
                table.remove(Zones, i)
                break
            end
        end
        
        -- Remove the world object and blip
        exports[GetCurrentResourceName()]:DeleteZoneObject(data.id)

        SendNUIMessage({
            action = "setMenuData",
            items = Items,
            tasks = Tasks,
            zones = Zones,
            multiplayerMissions = Missions
        })
    else
        shared.Notify(_L("zone_delete_failed"), 'error')
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == GetCurrentResourceName() and ZoneCreator.active then
        StopCreator()
    end
end)
