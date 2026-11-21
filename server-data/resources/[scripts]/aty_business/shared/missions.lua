-- In this file we define the missions that will be choose randomly by the server
Missions = {
    [1] = {
        id = "mission_easy",
        minItemAmount = 1, -- This mission will be choose if player is delivering 1 item or more
        maxItemAmount = 5, -- This mission will be choose if player is delivering 5 items or less
        vehicle = "boxville4",
        deliveryCoordinates = { -- A random coordinate will be choose from this list
            vector4(1250.2052, -3252.8604, 5.8501, 357.6679),
            vector4(837.7427, -1935.7000, 28.9721, 172.4281),
            vector4(785.5616, -1875.7065, 29.1973, 349.9354),
        }
    },
    [2] = {
        id = "mission_medium",
        minItemAmount = 6, -- This mission will be choose if player is delivering 6 items or more
        maxItemAmount = 10, -- This mission will be choose if player is delivering 10 items or less
        vehicle = "mule3",
        deliveryCoordinates = {
            vector4(1250.2052, -3252.8604, 5.8501, 357.6679),
            vector4(837.7427, -1935.7000, 28.9721, 172.4281),
            vector4(785.5616, -1875.7065, 29.1973, 349.9354),
        }
    },
    [3] = {
        id = "mission_hard",
        minItemAmount = 11, -- This mission will be choose if player is delivering 11 items or more
        maxItemAmount = 15, -- This mission will be choose if player is delivering 15 items or less
        vehicle = "benson",
        deliveryCoordinates = {
            vector4(1250.2052, -3252.8604, 5.8501, 357.6679),
            vector4(837.7427, -1935.7000, 28.9721, 172.4281),
            vector4(785.5616, -1875.7065, 29.1973, 349.9354),
        }
    }
}