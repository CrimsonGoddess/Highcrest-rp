Config = {
    Debug = false,
    ManualRegister = true,
    UseQbox = true, -- Highcrest runs Qbox
    Item = "fingerprint_scanner",
    Permissions = {
        "police",
        "bcso",
        "sasp",
    },

    -- Battery & Charging
    BatteryDuration = 5, -- in hours
    ChargeTime = 10, -- in minutes
    ChargingStations = {
        vector3(454.2310, -980.0702, 30.6896), -- MRPD default
    },

    -- Markers & Interaction
    StationMarker = {
        type = 2,
        color = { r = 105, g = 255, b = 236, a = 150 },
        size = { x = 0.2, y = 0.2, z = 0.2 },
        bob = false,
        rotate = true
    },

    Distances = {
        Draw = 5.0,
        Interact = 1.5,
        Scan = 3.0
    },

    -- Animations & Props
    Anims = {
        Phone = {
            dict = "cellphone@",
            name = "cellphone_text_read_base"
        },
        Scan = {
            dict = "random@hitch_lift",
            name = "idle_f"
        }
    },

    -- Props (Bone info for attachment)
    Props = {
        Scanner = {
            model = "prop_npc_phone_02",
            bone = 28422,
            pos = vector3(0.0, 0.0, 0.0),
            rot = vector3(0.0, 0.0, 0.0),
            scan_bone = 66,
            scan_pos = vector3(0.0548, 0.0390, -0.0179),
            scan_rot = vector3(67.96, 7.23, 122.95)
        }
    },

    -- Locales
    Locales = {
        ["interact_station"] = "[E] - Charging Station",
        ["no_player_nearby"] = "No player nearby.",
        ["fingerprint_taken"] = "Citizen fingerprint has been taken.",
        ["manual_required"] = "Citizen fingerprint taken but not in database. Manual registry required.",
        ["not_in_db"] = "Citizen fingerprint taken but not in database.",
        ["refused"] = "They refused to give their fingerprint.",
        ["out_of_battery"] = "The device is out of battery. Please charge it.",
        ["error_generic"] = "Error or action failed."
    }
}