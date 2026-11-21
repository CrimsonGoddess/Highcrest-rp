Citizen.CreateThread(function()
    while modules == nil do 
        modules = exports["aty_lib"]:getModules()
        if modules then
            shared = exports["aty_lib"]:getShared()
        end
        Wait(100) 
    end

    -- Buy Truck Callback
    modules.RegisterCallback("buyTruck", function(source, truckModel)
        local identifier = modules.GetIdentifier(source)
        if not identifier then return false, "Identifier not found" end
        
        local result = GetPlayerJobData(source)
        if not result then return false, "Player data not found" end
        
        -- Validate truck model
        local truckData = nil
        for _, truck in ipairs(Config.Trucks) do
            if truck.model == truckModel then
                truckData = truck
                break
            end
        end
        
        if not truckData then
            return false, "Invalid truck model"
        end
        
        -- Check if already owned
        for _, owned in ipairs(result.owned_trucks) do
            if owned == truckModel then
                return false, "You already own this truck"
            end
        end
        
        if modules.HasMoney(source, truckData.price) then
            modules.RemoveMoney(source, truckData.price)
            table.insert(result.owned_trucks, truckModel)
            
            -- Update Database
            modules.ExecuteSql("UPDATE aty_jobpack SET owned_trucks = ? WHERE identifier = ?", {
                json.encode(result.owned_trucks),
                identifier
            })

            -- Update Cache
            if PlayersData[identifier] then
                PlayersData[identifier].owned_trucks = result.owned_trucks
            end
            
            shared.Notify(_L("truck_purchased", truckData.label, truckData.price), "success", source)
            return true, "Truck purchased successfully"
        else
            shared.Notify(_L("not_enough_money", truckData.price), "error", source)
            return false, "Insufficient funds"
        end
    end)

    -- Get Owned Trucks Callback
    modules.RegisterCallback("getOwnedTrucks", function(source)
        local result = GetPlayerJobData(source)
        if not result then return {} end
        
        return result.owned_trucks or {}
    end)
end)



