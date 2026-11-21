-- aty_lib bridge (client).
Xmas = Xmas or {}

local LIB = 'aty_lib'
local modules

function Xmas.InitBridge()
    while GetResourceState(LIB) ~= 'started' do Wait(250) end
    modules = exports[LIB]:getModules()
    return modules ~= nil
end

RegisterNetEvent('aty_lib:ready', function()
    modules = exports[LIB]:getModules()
end)

function Xmas.Modules()
    return modules
end

--- Synchronous server callback through aty_lib. Returns the server's single value.
function Xmas.Callback(name, ...)
    if not modules then return nil end
    return modules.TriggerCallback(name, ...)
end

function Xmas.LoadModel(model)
    local hash = type(model) == 'number' and model or joaat(model)
    if not IsModelInCdimage(hash) then return nil end
    RequestModel(hash)
    local deadline = GetGameTimer() + 8000
    while not HasModelLoaded(hash) do
        if GetGameTimer() > deadline then return nil end
        Wait(0)
    end
    return hash
end

function Xmas.LoadDict(dict)
    if not DoesAnimDictExist(dict) then return false end
    RequestAnimDict(dict)
    local deadline = GetGameTimer() + 5000
    while not HasAnimDictLoaded(dict) do
        if GetGameTimer() > deadline then return false end
        Wait(0)
    end
    return true
end

function Xmas.LoadPtfx(asset)
    RequestNamedPtfxAsset(asset)
    local deadline = GetGameTimer() + 5000
    while not HasNamedPtfxAssetLoaded(asset) do
        if GetGameTimer() > deadline then return false end
        Wait(0)
    end
    return true
end

function Xmas.Burst(asset, name, coords, scale)
    CreateThread(function()
        if not Xmas.LoadPtfx(asset) then return end
        UseParticleFxAssetNextCall(asset)
        StartParticleFxNonLoopedAtCoord(name, coords.x, coords.y, coords.z, 0.0, 0.0, 0.0, scale or 1.0, false, false, false)
        RemoveNamedPtfxAsset(asset)
    end)
end

function Xmas.GroundZ(x, y, z)
    for _, h in ipairs({ z + 3.0, z + 25.0, z + 100.0, 900.0 }) do
        local found, gz = GetGroundZFor_3dCoord(x, y, h, false)
        if found then
            local water, wz = GetWaterHeight(x, y, h)
            if water and wz > gz then return wz end
            return gz
        end
    end
    local water, wz = GetWaterHeight(x, y, z)
    if water then return wz end
    return nil
end

function Xmas.HelpText(text)
    BeginTextCommandDisplayHelp('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayHelp(0, false, false, -1)
end

function Xmas.Draw3DText(coords, text)
    local onScreen, sx, sy = GetScreenCoordFromWorldCoord(coords.x, coords.y, coords.z)
    if not onScreen then return end
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextCentre(true)
    SetTextColour(255, 255, 255, 230)
    SetTextOutline()
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(sx, sy)
end
