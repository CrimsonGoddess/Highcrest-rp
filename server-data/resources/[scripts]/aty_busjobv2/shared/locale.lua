Locale = 'en'

Locales = {
    ["en"] = {
        ["target_label"] = "Bus Driver Menu",
        ["failed_opening_menu"] = "Failed to open the menu",
        ["failed_getting_player_data"] = "Failed to get player data",
        ["next_stop_blip_text"] = "Next Stop",
        ["open_the_bus_doors_text"] = "Press ~INPUT_CONTEXT~ to open the doors",
        ["garage"] = "Garage",
        ["mission_finished_title"] = "Mission Finished",
        ["mission_finished_text"] = "You have finished the route, return the vehicle to the garage",
        ["earned_title"] = "Earned",
        ["earned_text"] = "You earned $%s and have %s passengers",
        ["turn_back_title"] = "Turn Back!",
        ["turn_back_text"] = "You left the vehicle, turn back to the vehicle in %s seconds to continue the route",
        ["left_the_vehicle"] = "You left the vehicle, the mission has been failed",
        ["return_vehicle"] = "Press ~INPUT_CONTEXT~ to return the vehicle",
        ["vehicle_returned_title"] = "Vehicle Returned",
        ["vehicle_returned_text"] = "You have returned the vehicle, the mission is over. You've got your salary of $%s",
        ["wait_passengers_title"] = "Passengers",
        ["wait_passengers_text"] = "Please wait for the passengers to enter the vehicle",
        ["crashed_title"] = "Crashed",
        ["crashed_text"] = "You crashed the vehicle, you've been fined $%s. You will be fired if you crash %s times!",
        ["enter_vehicle_title"] = "Enter the vehicle",
        ["enter_vehicle_text"] = "Enter the vehicle and start the route",
        ["failed_title"] = "You are fired!",
        ["failed_text"] = "You have failed the route, you are fired! Return the vehicle to the garage",
        ["speeding_title"] = "Speeding",
        ["speeding_text"] = "You are speeding! Go slower then %s km/h",
        ["speeding_fine_title"] = "Speeding Fine",
        ["speeding_fine_text"] = "You've been fined $%s for speeding",
    },
}

function _L(key)
    if Locales[Locale] == nil then
        return "Locale not found"
    end

    if Locales[Locale][key] == nil then
        return "Key not found " .. key 
    end

    return Locales[Locale][key]
end