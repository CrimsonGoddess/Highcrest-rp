Config = {
    Framework = 'qb', -- 'esx' or 'qb'
    LicenseType = "discord",
    
    CreationMenuCommand = "createMachine", -- The command to open the creation menu.
    RobbingItem = "crowbar", -- The item required to rob a machine.
    RobbingTimeOut = 300, -- The cooldown for robbing a machine in seconds.

    Admins = {
        'discord:397032581326962689'
    },

    MaxDistancesForPreview = { -- The maximum distances for the preview machine.
		[0] = 5.0,          -- CAMERA VIEW - THIRD PERSON NEAR
		[1] = 7.5,          -- CAMERA VIEW - THIRD PERSON MEDIUM
		[2] = 10.0,         -- CAMERA VIEW - THIRD PERSON FAR
		[3] = 0.0,          -- CAMERA VIEW - CINEMATIC
		[4] = 4.0           -- CAMERA VIEW - FIRST PERSON
	},

    CoreExport = function()
        if Config.Framework == "qb" then
            return exports["qb-core"]:GetCoreObject()
        elseif Config.Framework == "esx" then
            return exports["es_extended"]:getSharedObject()
        end
    end,

    Notify = function(type, message)
        if Config.Framework == "qb" then
            TriggerEvent('QBCore:Notify', message, type, 5000)
        else
            Framework.ShowNotification(message)
        end
    end,

    Dispatch = function()
        -- Your dispatch function here
    end,

    VehicleKeys = function(plate, vehicle)
        -- Highcrest: keys go through p_vehiclekeys (its qb-vehiclekeys shim).
        TriggerEvent('qb-vehiclekeys:client:AddKeys', plate)
    end,

    DeliveryItemDiscount = 0.5, -- 50% discount on delivery items.
    DeliverySalaryMultiplier = 2.5, -- 150% increase on delivery salary.

    DeliveryMission = {
        Blip = {
            Sprite = 1,
            Color = 5,
            Scale = 0.7,
            Name = "Delivery",
            Active = true
        },
        Ped = {
            Model = "s_m_m_ups_02",
            Position = vector4(1183.2960, -3303.9631, 5.9169, 181.8130),
        },
        Vehicle = {
            Hash = "speedo",
            SpawnCoords = {
                vector4(1177.9147, -3297.8337, 5.7605, 90.5402),
                vector4(1177.4041, -3289.5073, 5.7963, 87.4558)
            },
        }
    },

    Machines = {
        ["food"] = {
            hash = -1034034125,
            offset = 0.95,
            items = {
                ["water"] = {name = "water", price = 1, label = "Water"},
                ["sandwich"] = {name = "sandwich", price = 5, label = "Sandwich"},
                ["burger"] = {name = "burger", price = 10, label = "Burger"},
                ["pizza"] = {name = "pizza", price = 15, label = "Pizza"},
                ["hotdog"] = {name = "hotdog", price = 20, label = "Hotdog"},
                ["taco"] = {name = "taco", price = 25, label = "Taco"},
                ["fries"] = {name = "fries", price = 30, label = "Fries"},
                ["donut"] = {name = "donut", price = 35, label = "Donut"},
                ["icecream"] = {name = "icecream", price = 40, label = "Ice Cream"},
                ["cake"] = {name = "cake", price = 45, label = "Cake"}
            }
        },
        ["drink"] = {
            hash = 1114264700,
            offset = 0.95,
            items = {
                ["water"] = {name = "water", price = 1, label = "Water"},
                ["soda"] = {name = "soda", price = 5, label = "Soda"},
                ["juice"] = {name = "juice", price = 10, label = "Juice"},
                ["milk"] = {name = "milk", price = 15, label = "Milk"},
                ["coffee"] = {name = "coffee", price = 20, label = "Coffee"},
                ["tea"] = {name = "tea", price = 25, label = "Tea"},
                ["beer"] = {name = "beer", price = 30, label = "Beer"},
                ["wine"] = {name = "wine", price = 35, label = "Wine"},
                ["whiskey"] = {name = "whiskey", price = 40, label = "Whiskey"},
                ["vodka"] = {name = "vodka", price = 45, label = "Vodka"}
            }
        },
        ["coffee"] = {
            hash = 690372739,
            offset = 0.0,
            items = {
                ["espresso"] = {name = "espresso", price = 1, label = "Espresso"},
                ["americano"] = {name = "americano", price = 5, label = "Americano"},
                ["cappuccino"] = {name = "cappuccino", price = 10, label = "Cappuccino"},
                ["latte"] = {name = "latte", price = 15, label = "Latte"},
                ["mocha"] = {name = "mocha", price = 20, label = "Mocha"},
                ["macchiato"] = {name = "macchiato", price = 25, label = "Macchiato"},
                ["flatwhite"] = {name = "flatwhite", price = 30, label = "Flat White"},
                ["irishcoffee"] = {name = "irishcoffee", price = 35, label = "Irish Coffee"},
                ["frappuccino"] = {name = "frappuccino", price = 40, label = "Frappuccino"},
                ["icedcoffee"] = {name = "icedcoffee", price = 45, label = "Iced Coffee"}
            }
        }
    },
}