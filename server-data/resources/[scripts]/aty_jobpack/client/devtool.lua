if not Config.DevTool then return end

local isDevGunActive = false
local selectedProps = {}

RegisterCommand("dgun", function()
    isDevGunActive = not isDevGunActive
    
    if isDevGunActive then
        print("^2[DevTool] Prop selector ENABLED^0")
        StartDevGunThread()
    else
        print("^1[DevTool] Prop selector DISABLED^0")
        
        if #selectedProps > 0 then
            for i, data in ipairs(selectedProps) do
                print(string.format("vector3(%.2f, %.2f, %.2f), -- %s", data.x, data.y, data.z, data.model))
            end
        end
    end
end, false)

function StartDevGunThread()
    Citizen.CreateThread(function()
        while isDevGunActive do
            local ped = PlayerPedId()
            local weapon = GetSelectedPedWeapon(ped)
            
            if weapon ~= `WEAPON_UNARMED` then
                local hit, endCoords, surfaceNormal, entityHit = GetCameraRaycast()
                
                if hit and entityHit and entityHit ~= 0 and IsEntityAnObject(entityHit) then
                    local propCoords = GetEntityCoords(entityHit)
                    local model = GetEntityModel(entityHit)
                    
                    DrawMarker(28, propCoords.x, propCoords.y, propCoords.z + 1.0, 0, 0, 0, 0, 0, 0, 0.5, 0.5, 0.5, 0, 255, 0, 150, false, true, 2, false, nil, nil, false)
                    
                    local text = string.format("~g~PROP~s~: %.2f, %.2f, %.2f\n~y~Model~s~: %s\n~w~Left Click to capture", propCoords.x, propCoords.y, propCoords.z, model)
                    DrawText3DWorld(propCoords.x, propCoords.y, propCoords.z + 1.5, text)
                    
                    if IsControlJustPressed(0, 24) then -- Left mouse / RT
                        local heading = GetEntityHeading(entityHit)
                        table.insert(selectedProps, {
                            x = propCoords.x,
                            y = propCoords.y,
                            z = propCoords.z,
                            h = heading,
                            model = model
                        })
                        
                        local coordStr = string.format("vector3(%.2f, %.2f, %.2f)", propCoords.x, propCoords.y, propCoords.z)
                        print("^2[DevTool] Captured:^0 " .. coordStr)
                        
                        if lib and lib.setClipboard then
                            lib.setClipboard(coordStr)
                            print("^2[DevTool] Copied to clipboard!^0")
                        end
                        
                        PlaySoundFrontend(-1, "SELECT", "HUD_FRONTEND_DEFAULT_SOUNDSET", false)
                        
                        Wait(300) -- Debounce
                    end
                end
            end
            
            Wait(0)
        end
    end)
end

function GetCameraRaycast()
    local camCoords = GetGameplayCamCoord()
    local camRot = GetGameplayCamRot(2)
    local forward = RotationToDirection(camRot)
    local destination = vector3(
        camCoords.x + forward.x * 100.0,
        camCoords.y + forward.y * 100.0,
        camCoords.z + forward.z * 100.0
    )
    
    local rayHandle = StartShapeTestRay(camCoords.x, camCoords.y, camCoords.z, destination.x, destination.y, destination.z, -1, PlayerPedId(), 0)
    local _, hit, endCoords, surfaceNormal, entityHit = GetShapeTestResult(rayHandle)
    
    return hit == 1, endCoords, surfaceNormal, entityHit
end

function RotationToDirection(rotation)
    local adjustedRotation = vector3(
        (math.pi / 180) * rotation.x,
        (math.pi / 180) * rotation.y,
        (math.pi / 180) * rotation.z
    )
    local direction = vector3(
        -math.sin(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)),
        math.cos(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)),
        math.sin(adjustedRotation.x)
    )
    return direction
end

local isDumpCreatorActive = false
local dumpProp = nil
local dumpHeading = 0.0
local DUMP_MODEL = `prop_dumpster_02a`

RegisterCommand("createdump", function()
    isDumpCreatorActive = not isDumpCreatorActive
    
    if isDumpCreatorActive then
        print("^2[DevTool] Dumpster Creator ENABLED^0")
        StartDumpCreatorThread()
    else
        print("^1[DevTool] Dumpster Creator DISABLED^0")
        
        if dumpProp and DoesEntityExist(dumpProp) then
            DeleteObject(dumpProp)
            dumpProp = nil
        end
    end
end, false)

function StartDumpCreatorThread()
    Citizen.CreateThread(function()
        RequestModel(DUMP_MODEL)
        while not HasModelLoaded(DUMP_MODEL) do Wait(0) end
        
        while isDumpCreatorActive do
            local ped = PlayerPedId()
            local hit, _, _, _, endCoords = RayCastCamera(25.0) -- Create simple raycast
            
            if not dumpProp then
                dumpProp = CreateObject(DUMP_MODEL, 0, 0, 0, false, false, false)
                SetEntityAlpha(dumpProp, 200, false)
                SetEntityCollision(dumpProp, false, false)
            end
            
            SetEntityCoords(dumpProp, endCoords.x, endCoords.y, endCoords.z)
            SetEntityHeading(dumpProp, dumpHeading)
            PlaceObjectOnGroundProperly(dumpProp)
            
            local propCoords = GetEntityCoords(dumpProp)
            local heading = GetEntityHeading(dumpProp)
            DrawText3DWorld(propCoords.x, propCoords.y, propCoords.z + 1.5, string.format("~g~DUMPSTER~s~\nH: %.1f\n~w~Scroll: Rotate | Click: Copy", heading))

            DisableControlAction(0, 14, true) -- Scroll Down (Next Weapon)
            DisableControlAction(0, 15, true) -- Scroll Up (Prev Weapon)
            DisableControlAction(0, 24, true) -- Attack (Left Click)

            if IsDisabledControlPressed(0, 14) then -- Scroll Down
                dumpHeading = dumpHeading + 5.0
                if dumpHeading >= 360.0 then dumpHeading = 0.0 end
            end
            
            if IsDisabledControlPressed(0, 15) then -- Scroll Up
                dumpHeading = dumpHeading - 5.0
                if dumpHeading < 0.0 then dumpHeading = 355.0 end
            end
            
            if IsDisabledControlJustPressed(0, 24) then -- Left Click
                local finalCoords = GetEntityCoords(dumpProp)
                local finalHeading = GetEntityHeading(dumpProp)
                
                local vector4Str = string.format("vector4(%.2f, %.2f, %.2f, %.2f)", finalCoords.x, finalCoords.y, finalCoords.z, finalHeading)
                
                print("^2[DevTool] Captured Dumpster:^0 " .. vector4Str)
                
                if lib and lib.setClipboard then
                    lib.setClipboard(vector4Str)
                end
                
                TriggerServerEvent("aty_jobpack:devtool:saveDumpster", vector4(finalCoords.x, finalCoords.y, finalCoords.z, finalHeading))
                
                PlaySoundFrontend(-1, "SELECT", "HUD_FRONTEND_DEFAULT_SOUNDSET", false)
                Wait(300)
            end
            
            Wait(0)
        end
        
        if dumpProp and DoesEntityExist(dumpProp) then
            DeleteObject(dumpProp)
            dumpProp = nil
        end
    end)
end

function RayCastCamera(dist)
    local cameraRotation = GetGameplayCamRot()
    local cameraCoord = GetGameplayCamCoord()
    local direction = RotationToDirection(cameraRotation)
    local destination = {
        x = cameraCoord.x + direction.x * dist,
        y = cameraCoord.y + direction.y * dist,
        z = cameraCoord.z + direction.z * dist
    }
    local shapeTest = StartShapeTestRay(cameraCoord.x, cameraCoord.y, cameraCoord.z, destination.x, destination.y, destination.z, -1, PlayerPedId(), 0)
    local _, hit, endCoords, surfaceNormal, entityHit = GetShapeTestResult(shapeTest)
    return hit, endCoords, surfaceNormal, entityHit, endCoords -- Return endCoords as last arg too for consistency
end

function DrawText3DWorld(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    if onScreen then
        SetTextScale(0.35, 0.35)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end
