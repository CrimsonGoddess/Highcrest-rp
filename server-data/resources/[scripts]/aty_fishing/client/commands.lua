while not modules do
    Wait(100)
end

CreateThread(function()
    local fishingData = Config.FishMenuCommand
    local levelupData = Config.LevelUpMenuCommand
    local tournamentData = Config.TournamentMenuCommand
    local multiplayerData = Config.MultiplayerMenuCommand

    -- Every handler goes through OpenMenu so player data, the loading state and
    -- the uiOpen guard are applied. Raw SendNUIMessage calls skipped all of that.
    --
    -- There is deliberately no leaderboard entry: the interface has never had a
    -- leaderboard screen, so that command only ever took NUI focus and showed
    -- nothing.
    local menus = {
        { cfg = fishingData,     menu = 'main',        description = 'Open Fishing Menu' },
        { cfg = levelupData,     menu = 'levelup',     description = 'Open Levelup Menu' },
        { cfg = tournamentData,  menu = 'tournament',  description = 'Open Tournament Menu', requires = Config.TournamentSystem },
        { cfg = multiplayerData, menu = 'multiplayer', description = 'Open Multiplayer Menu' },
    }

    local usedKeys = {}

    for _, entry in ipairs(menus) do
        local cfg = entry.cfg
        if cfg and cfg.active and entry.requires ~= false then
            RegisterCommand(cfg.command, function()
                OpenMenu(entry.menu)
            end, false)

            if cfg.keyActive and cfg.keybind and cfg.keybind ~= '' then
                local key = cfg.keybind:upper()
                if usedKeys[key] then
                    print(("^3[aty_fishing] Keybind '%s' is already used by '%s'; skipping '%s'.^7"):format(key, usedKeys[key], cfg.command))
                else
                    usedKeys[key] = cfg.command
                    RegisterKeyMapping(cfg.command, entry.description, 'keyboard', cfg.keybind)
                end
            end
        end
    end
end)

-- Escape hatch. If anything ever leaves NUI focus taken with nothing on screen,
-- this hands control back without a relog.
RegisterCommand('fishingunstuck', function()
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'closeMenu', menuName = 'all' })
    uiOpen = false
    isLoading = false
    shared.Notify(_L("ui_released"), 'success')
end, false)

local anchorActive = false
local anchorCmd = Config.AnchorCommand

if anchorCmd and anchorCmd.active then
    RegisterCommand(anchorCmd.command, function()
        local ped = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(ped, false)
        if vehicle ~= 0 and GetPedInVehicleSeat(vehicle, -1) == ped and GetVehicleClass(vehicle) == 14 then
            local speed = GetEntitySpeed(vehicle)
            if speed > 3.0 and not anchorActive then
                shared.Notify(_L("anchor_too_fast"), "error")
                return
            end
            anchorActive = not anchorActive

            if anchorActive then
                shared.Notify(_L("anchor_dropped"), "success")
                SetBoatAnchor(vehicle, true)
                CreateThread(function()
                    while anchorActive do
                        if DoesEntityExist(vehicle) then
                            local vel = GetEntityVelocity(vehicle)
                            SetEntityVelocity(vehicle, 0.0, 0.0, vel.z)
                        else
                            anchorActive = false
                        end
                        Wait(0)
                    end
                    if DoesEntityExist(vehicle) then
                        SetBoatAnchor(vehicle, false)
                    end
                end)
            else
                shared.Notify(_L("anchor_raised"), "info")
            end
        end
    end, false)

    if anchorCmd.keyActive and anchorCmd.keybind and anchorCmd.keybind ~= '' then
        RegisterKeyMapping(anchorCmd.command, 'Toggle Boat Anchor', 'keyboard', anchorCmd.keybind)
    end
end