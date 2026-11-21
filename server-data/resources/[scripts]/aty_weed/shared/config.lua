Config = {
    OldESX = false,
    DebugZones = true,
    LicenseType = "steam", -- steam, license, license2, discord, xbox
    MaxWeeds = 10, -- I do not recommend going over 10, as it can cause performance issues.
    SeedRetrievalChance = 30, -- Chance to get a seed back when harvesting weed.
    NpcChance = 100, -- Chance to spawn a npc when selling weed on the corner.
    DispachChance = 10, -- Chance to get a dispatch when selling weed on the corner.
    LowPriceForceChance = 20, -- Chance to get a low price when selling weed on the corner.
    EffectTime = 30, -- Time in seconds for the effect to last.
    LowPricePercentage = 50, -- Percentage of the price that will be given when selling at a low price.
    WeedPackToBrick = 5, -- Amount of weed packs to make a brick.
    PoliceJobs = { "police", "sheriff" }, -- Jobs allowed to check fingerprints

    -- Distances
    DrawDistance = 50.0, -- Distance at which local weed props are spawned
    InteractDistance = 5.0, -- Distance required to get the 'E' prompt for weed interactions
    BuildingEnterDistance = 1.5,
    BuildingExitDistance = 2.5,
    BuildingMarkerDistance = 10.0,

    -- Cooldowns & Penalties
    ActionCooldown = 60, -- Seconds to wait before watering/fertilizing again
    SpamHealthPenalty = 10, -- HP lost if spamming
    SpamQualityPenalty = 10, -- Quality lost if spamming

    -- Growth & DNA Multipliers
    TickRate = 60, -- How often weeds process growth/water ticks (in seconds)
    WaterLossPerTick = 4,
    FertilizerLossPerTick = 2,

    InteriorGrowthPenalty = 0.1, -- Growth speed multiplier when indoors without lamp/heater (10% speed)

    HealthLossOnLowStats = 3, -- HP lost if water or fertilizer under 20
    HealthRegenMedium = 1,    -- HP/Quality regen if stats > 50
    HealthRegenHigh = 1.5,    -- HP/Quality regen if stats > 80

    DnaChances = {
        sativa = 40, -- 0-40
        indica = 20, -- 41-60
        hybrid = 15, -- 61-75
        skunk = 20,  -- 76-95
        haze = 5     -- 96-100
    },

    DnaQualityMultipliers = {
        ["sativa"] = 0.8,
        ["indica"] = 1.3,
        ["hybrid"] = 1.5,
        ["skunk"] = 1.8,
        ["haze"] = 2.2
    },

    DnaSpeedMultipliers = {
        ["sativa"] = 1.2,
        ["indica"] = 0.8,
        ["hybrid"] = 1.0,
        ["skunk"] = 1.5,
        ["haze"] = 1.8
    },

    DnaSeeds = {
        ["sativa"] = "weed_seed_sativa",
        ["indica"] = "weed_seed_indica",
        ["hybrid"] = "weed_seed_hybrid",
        ["skunk"] = "weed_seed_skunk",
        ["haze"] = "weed_seed_haze",
    },

    Breeding = {
        Range = 3.0,
        ChancePerTick = 10, -- 10% chance to pollinate every tick
        MinStage = 3, -- Must be at least stage 3 (Vegetative) to cross
    },

    -- Client Models & Text
    WeedStages = {
        [1] = "bkr_prop_weed_bud_pruned_01a",
        [2] = "bkr_prop_weed_bud_01b",
        [3] = "bkr_prop_weed_bud_02b",
        [4] = "prop_weed_02",
        [5] = "prop_weed_01"
    },
    WeedInteriorStages = {
        [1] = "bkr_prop_weed_01_small_01c",
        [2] = "bkr_prop_weed_01_small_01b",
        [3] = "bkr_prop_weed_01_small_01a",
        [4] = "bkr_prop_weed_med_01a",
        [5] = "bkr_prop_weed_lrg_01b"
    },
    WeedNames = {
        [1] = "Baby Seed",
        [2] = "Seedling",
        [3] = "Vegetative",
        [4] = "Flowering",
        [5] = "Harvestable"
    },

    -- 3D Text Notifications
    TextLeaveBuilding = "Press ~g~[E]~w~ to leave the building",
    TextEnterBuilding = "Press ~g~[E]~w~ to enter the building",
    TextBuyBuilding = "Press ~g~[E]~w~ to purchase the building",
    TextKnockDoor = "Press ~g~[E]~w~ to knock on the door",
    TextPlaceRack = "Press ~g~[E]~w~ to place drying rack",
    TextRackAddWeed = "Press ~g~[E]~w~ to add weed to rack",
    TextRackCollect = "Press ~g~[E]~w~ to collect dried weed",
    TextRackDrying = "Drying... %s remaining",
    TextRackEmpty = "Rack is empty. Add wet weed.",
}

Config.PoliceJobs = {
    "police",
    "sheriff",
    "statepolice",
    "fbi",
    "bcso",
    "lspd",
    "sasp",
}

Config.EnterableBuildings = {
    {
        name = "Weed Farm", -- Make sure this is unique, as it is used to identify the building.
        owner = nil, -- Do not change this, it is used to check if the player is the owner of the building.
        enterCoord = vector4(-326.8258, -1295.9342, 31.3789, 92.9090),
        leaveCoord = vector4(997.4407, -3200.6523, -36.3937, 268.5527),
        price = 100000,
        craftingTable = vector4(1004.8221, -3194.9023, -38.9931, 4.4087), -- The coords of the crafting table
        plantZones = {
            vector2(999.9979, -3201.6541),
            vector2(1017.3055, -3201.3062),
            vector2(1016.6512, -3195.3325),
            vector2(1003.6230, -3195.2009),
        }
    }
}

Config.PlantZones = {
    {
        vec(1259.2487, -2616.02376),
        vec(1290.3931, -2609.53254),
        vec(1383.6925, -2591.24242),
        vec(1420.0825, -2609.54543),
        vec(1432.3209, -2620.10062),
        vec(1462.4344, -2626.69043),
        vec(1490.8813, -2598.16146),
        vec(1511.6111, -2596.19143),
        vec(1557.0786, -2573.50129),
        vec(1597.2596, -2551.21398),
        vec(1645.3563, -2550.47567),
        vec(1746.1980, -2536.66940),
        vec(1812.6438, -2666.50618),
        vec(1750.8699, -2656.58910),
        vec(1620.7582, -2677.17872),
        vec(1568.6208, -2694.02694),
        vec(1505.1414, -2687.01640),
        vec(1422.5499, -2702.98109),
        vec(1370.0873, -2662.45601),
        vec(1350.9131, -2665.91944),
        vec(1332.5208, -2684.14438),
        vec(1217.6516, -2632.25207),
        vec(1196.8070, -2617.37702),
    }
}

Config.CraftTables = { -- these tables will be used to make a brick
    vector4(1188.7516, 2640.8770, 38.4018, 266.4452), -- The coords of the craft table
}

Config.DrugRun = {
    MissionPed = {
        model = "s_m_y_ammucity_01", -- The ped model
        coords = vector4(416.7292, -1815.6962, 28.2976, 217.1541), -- The coords of the ped
        anim = { -- The animation of the ped
            dict = "anim@heists@heist_corona@team_idles@male_a",
            name = "idle",
            flag = 1,
        },
    },
    MissionBlip = {
        active = false, -- Highcrest: no public blips for crime -- Whether the blip should be shown on the map
        sprite = 514, -- The blip sprite
        color = 0, -- The blip color
        scale = 0.7, -- The blip scale
        name = "Weed Run", -- The blip name
    },
    DeliveryVehicle = {
        model = "burrito3", -- The vehicle model
        spawnCoords = vector4(448.6258, -1838.6556, 27.7601, 313.0157), -- The coords of the vehicle spawn point
    },
    DeliveryCoords = {
        vector4(1183.1208, -3304.0542, 6.9169, 271.0302), -- The coords of the delivery point
        vector4(1093.4611, -2251.9736, 31.2339, 92.7520), -- The coords of the delivery point
    }
}

Config.WeedBags = { -- The amount of weed bags that can be made from each type of weed.
    ["small"] = 2,
    ["medium"] = 4,
    ["large"] = 6,
}

Config.JointPrices = {
    ["low"] = {min = 5, max = 10},
    ["medium"] = {min = 10, max = 20},
    ["high"] = {min = 20, max = 30},
    ["premium"] = {min = 30, max = 50},
}

Config.WeedBagPrices = {
    ["small"] = {min = 5, max = 10},
    ["medium"] = {min = 10, max = 20},
    ["large"] = {min = 20, max = 30},
}

Config.BrickPrice = {
    min = 1000,
    max = 2000,
}

Config.WaterItems = {
    {
        item = "water_bottle",
        water = 20,
    },
    {
        item = "water_can",
        water = 50,
    }
}

Config.Fertilizers = {
    {
        item = "normal_fertilizer",
        fertilizer = 20,
        quality = 0,
    },
    {
        item = "advanced_fertilizer",
        fertilizer = 50,
        quality = 10,
    },
    {
        item = "super_fertilizer",
        fertilizer = 75,
        quality = 20,
    },
}

Config.Shop = {
    coords = vector4(967.5445, -1810.6409, 30.2143, 174.2987), -- The coords of the shop
    blip = {
        active = false, -- Highcrest: no public blips for crime
        sprite = 52, -- The blip sprite
        color = 2, -- The blip color
        scale = 0.7, -- The blip scale
        name = "Weed Shop", -- The blip name
    },
    ped = {
        model = "s_m_y_ammucity_01", -- The ped model
        coords = vector4(967.5445, -1810.6409, 30.2143, 174.2987), -- The coords of the ped
        anim = { -- The animation of the ped
            dict = "anim@heists@heist_corona@team_idles@male_a",
            name = "idle",
            flag = 1,
        },
    },
    items = { -- The items that can be bought from the shop
        {
            name = "water_bottle",
            icon = 'water.svg',
            label = "Water Bottle",
            description = "A bottle of water that can be used to water plants.",
            price = 5,
        },
        {
            name = "water_can",
            icon = 'water.svg',
            label = "Water Can",
            description = "A can that can be used to water plants.",
            price = 10,
        },
        {
            name = "normal_fertilizer",
            icon = 'fertilizer.svg',
            label = "Normal Fertilizer",
            description = "A normal fertilizer that can be used to fertilize plants.",
            price = 20,
        },
        {
            name = "advanced_fertilizer",
            icon = 'fertilizer.svg',
            label = "Advanced Fertilizer",
            description = "An advanced fertilizer that can be used to fertilize plants.",
            price = 50,
        },
        {
            name = "super_fertilizer",
            icon = 'fertilizer.svg',
            label = "Super Fertilizer",
            description = "A super fertilizer that can be used to fertilize plants.",
            price = 75,
        },
        {
            name = "weed_bag",
            icon = 'bag.svg',
            label = "Weed Bag",
            description = "A bag of weed that can be sold.",
            price = 10,
        },
        {
            name = "paper",
            icon = 'paper.svg',
            label = "Rolling Paper",
            description = "Rolling paper that can be used to roll weed.",
            price = 5,
        },
        {
            name = "ducttape",
            icon = 'ducttape.svg',
            label = "Duck Tape",
            description = "Duck tape that can be used to make a brick.",
            price = 10,
        },
        {
            name = "drying_rack",
            icon = 'ducttape.svg',
            label = "Drying Rack",
            description = "A rack for drying wet weed.",
            price = 500,
        },
        {
            name = "uv_lamp",
            icon = 'lamp.svg',
            label = "UV Lamp",
            description = "A lamp that can be used to grow weed indoors.",
            price = 1500,
        },
        {
            name = "heater",
            icon = 'heater.svg',
            label = "Electric Heater",
            description = "A heater that can be used to grow weed indoors.",
            price = 1200,
        },
        {
            name = "weed_seed_sativa",
            icon = 'seed.svg',
            label = "Sativa Seed",
            description = "Pure Sativa seed. Faster growth, lower quality.",
            price = 250,
        },
        {
            name = "weed_seed_indica",
            icon = 'seed.svg',
            label = "Indica Seed",
            description = "Pure Indica seed. Slower growth, higher quality.",
            price = 250,
        },
        {
            name = "weed_seed_skunk",
            icon = 'seed.svg',
            label = "Skunk Seed",
            description = "High-potency Skunk seed.",
            price = 450,
        },
        {
            name = "weed_seed_haze",
            icon = 'seed.svg',
            label = "Haze Seed",
            description = "Extremely rare Haze seed.",
            price = 800,
        },
        {
            name = "weed_seed_hybrid",
            icon = 'seed.svg',
            label = "Hybrid Seed",
            description = "A genetically superior cross-pollinated seed.",
            price = 1200,
        }
    }
}

Config.Notify = function(msg, type)
    if GetResourceState("okokNotify") == "started" then
        exports['okokNotify']:Alert('Notification', msg, 6000, type or 'info')
    elseif GetResourceState("infinity-notify") == "started" then
        TriggerEvent('infinity-notify:sendNotify', msg, type)
    elseif GetResourceState("ox_lib") == "started" then
        exports.ox_lib:notify({description = msg, type = type or "success"})
    elseif GetResourceState("t-notify") == "started" then
        exports['t-notify']:Custom({title = 'Notification', style = type, message = msg, sound = true})
    elseif GetResourceState("aty_uikitv2") == "started" then
        exports['aty_uikitv2']:AddNotify({type = type, message = msg})
    elseif GetResourceState("qb-core") == "started" then
        TriggerEvent("QBCore:Notify", msg, type)
    elseif GetResourceState("es_extended") == "started" then
        TriggerEvent("esx:showNotification", msg) 
    else
        print(msg)
    end
end

Config.HarvestLoot = {
    LowQuality = { minAmount = 3, maxAmount = 7, item = "wet_weed_low" },
    MedQuality = { minAmount = 2, maxAmount = 6, item = "wet_weed_medium" },
    HighQuality = { minAmount = 1, maxAmount = 5, item = "wet_weed_high" },
    PremiumQuality = { minAmount = 1, maxAmount = 4, item = "wet_weed_premium" }
}

Config.Equipment = {
    ["uv_lamp"] = {
        model = "sf_prop_grow_lamp_02a", -- example lamp model
        range = 5.0,
        label = "UV Lamp",
        price = 1500,
        light = {
            active = true,
            color = { r = 150, g = 0, b = 255 }, -- Purple light
            intensity = 5.0,
            radius = 10.0
        },
        ceilingCheck = true,
        ceilingMaxDistance = 1.0
    },
    ["heater"] = {
        model = "prop_elec_heater_01",
        range = 5.0,
        label = "Electric Heater",
        price = 1200,
        wallCheck = true,
        wallMaxDistance = 0.3
    }
}

Config.DryingRack = {
    DryingTime = 10800, -- 3 hours in seconds (10800). Lower for testing.
    MaxCapacity = 20, -- Max wet weed per rack
    DrawDistance = 30.0,
    InteractDistance = 2.5,
    Model = "prop_clothes_rail_01",
    TextRackForensics = "Check Forensics",
    TextRackClean = "Clean Fingerprints",
    TextRackDestroy = "Destroy Rack",
    WetToDry = {
        ["wet_weed_low"] = "weed_low",
        ["wet_weed_medium"] = "weed_medium",
        ["wet_weed_high"] = "weed_high",
        ["wet_weed_premium"] = "weed_premium",
    },
}

Config.Dispatch = function()
    -- Dispatch function to be called when the player sells weed on the corner
end