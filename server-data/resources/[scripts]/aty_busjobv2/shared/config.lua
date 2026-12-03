Config = {
	OldESX = false,
    
    Target = "ox_target", -- Highcrest: ox_target comes from sleepless_interact. -- qb-target | ox_target | 3dtext

    CrashFine = 500, -- Fine for crashing the vehicle
    MaxCrashes = 3, -- 0 = unlimited

    EnableSpeedFine = true, -- Enable speeding fine
    SpeedFine = 100, -- Fine for speeding
    SpeedLimit = 90, -- Speed limit for the vehicle

    TeleportToBus = true,

    Menus = {
        [1] = {
            Label = "Bus Driver Menu",
            Coords = vector4(469.0217, -576.9192, 28.4997, 172.6729),
            Routes = {"route_one", "route_two", "route_three"},
            Vehicle = "bus",
            VehicleReturnCoords = vector4(436.1966, -585.2682, 28.4998, 80.8562),
            VehicleSpawnCoords = {
                vector4(465.0293, -608.4550, 28.4610, 214.8015),
                vector4(464.1776, -615.9411, 28.4998, 214.4726),
                vector4(463.8222, -623.1036, 28.4410, 214.9267),
                vector4(463.2333, -629.4625, 28.4470, 214.9982),
                vector4(462.7103, -637.1387, 28.4601, 214.5378),
            },
            Ped = {
                Active = true,
                Hash = "a_m_m_business_01",
                Coords = vector4(469.0217, -576.9192, 28.4997, 172.6729),
                Text = "Press [E] to open the menu",
                OpenKey = 38, -- E
            },
            Blip = {
                Active = true,
                Sprite = 513,
                Color = 0,
                Scale = 0.8,
                Text = "Bus Driver Menu",
            }
        }
    },

    VehicleKey = function(vehicle, plate)
        -- Highcrest: keys go through p_vehiclekeys (its qb-vehiclekeys shim).
        TriggerEvent("qb-vehiclekeys:client:AddKeys", plate)
    end,

    FuelExport = function(vehicle, plate)
        if GetResourceState("LegacyFuel") == "started" then
            exports["LegacyFuel"]:SetFuel(vehicle, 100)
        elseif GetResourceState("ox_fuel") == "started" then
            Entity(vehicleId).state.fuel = 100
        end
    end,

    Notify = function(title, message, type)
        TriggerEvent("QBCore:Notify", message, type)
    end
}