Config = {}

Config.Debug = false
Config.ManagementAccess = "target" -- "laptop" (only from gfx-computer app), "target" (only from physical prop in restaurant), "both"

-- General Settings
-- How close the player must be for station props to physically spawn. Lower = smaller
-- entity pool + less startup hitch (props are only needed within interaction/view range).
Config.StationPropDistance = 45.0
Config.ExpirationCycle = 60000 -- How often to check for food spoilage in ms (e.g. 1 min)
Config.PollutionTickRate = 5 -- How much pollution is added per cooking action
Config.MaxPollutionBeforePenalty = 100 -- Station pollution cap

-- Dirt & stains that appear on the floor over time.
--   Enabled          : false turns the whole system off (nothing new spawns).
--   MaxPerRestaurant : hard cap on active dirt/stains in one restaurant. Without this the
--                      spawner kept adding forever and an unattended restaurant ended up
--                      carpeted in trash.
--   SpawnChanceBase / PerMissingHygiene : chance per check (%), base + how much each
--                      missing hygiene point adds. 3 + 100*0.12 = 15% at zero hygiene.
Config.Pollution = {
    Enabled = true,
    MaxPerRestaurant = 10,
    SpawnChanceBase = 3.0,
    PerMissingHygiene = 0.12,
}
Config.InspectorCheckInterval = 300000 -- Virtual inspector check interval (5 mins)
Config.SealFineAmount = 50000 -- Fine an owner pays to lift a health-inspector seal
Config.PrepBoardSpoilTime = 300 -- Seconds before an item left on the prep board spoils
Config.CookTime = 20000 -- How long it takes to cook items in stations (10 seconds)

-- How much a food or drink restores when consumed, for items that do not set their
-- own `hunger` / `thirst`. Every item used to give a flat 30 with no way to change it.
Config.DefaultHunger = 30
Config.DefaultThirst = 30
-- esx_status stores needs in a 0..1,000,000 range while QB uses 0..100. This scales
-- the same per-item value for ESX so both frameworks behave identically.
Config.ESXStatusScale = 10000
-- Pizza oven bake time. A pizza takes longer than a patty, so it does not share
-- Config.CookTime. Falls back to Config.CookTime when nil.
Config.PizzaOvenCookTime = 25000
Config.BurnTime = 40000 -- How long until cooked items burn if not collected (20 seconds)
Config.SalaryInterval = 1800000 -- How often to pay salaries to on-duty employees in ms (e.g. 30 mins)

-- Where employee salaries come from:
--   "restaurant" = taken from the restaurant's own cash (default; unpaid if funds run out)
--   "society"    = paid out of thin air, restaurant cash is untouched
Config.SalarySource = "restaurant"

-- Set to false to stop restaurant OWNERS from creating/editing menu recipes
-- (managers/admins configure the menu instead).
Config.AllowOwnerRecipeCreation = true

-- Framework & Features
Config.DisableBuiltInConsumables = false -- Set to true if you are using qb-smallresources or other external scripts for food/drink consumption (fixes double progress bars)
Config.EnableNPC = true -- Toggle AI Customers feature
Config.MaxNPCQueue = 3 -- Maximum number of NPCs in a queue
Config.NPCTimeout = 300000 -- How long an NPC waits for their order before leaving (5 minutes)
Config.NPCSpawnMinWait = 35 -- Minimum seconds between new NPC arrivals
Config.NPCSpawnMaxWait = 60 -- Maximum seconds between new NPC arrivals
Config.NPCMaxItemPrice = 250 -- Flat maximum price an NPC will pay for any single item (Tavan Fiyat)
Config.NPCPriceMultiplierCap = 3.0 -- Price cap multiplier based on ingredients base cost (to prevent inflation on cheap items)
-- Self-service at the till: an open restaurant still sells its ready menu food when nobody
-- is clocked in. Customers get a "Buy food" option on the POS itself; no clerk ped spawns.
Config.SellerNPC = {
    Enabled = true,
    OnlyWhenNoStaff = true,  -- false = self-service is always available while the restaurant is open
    PriceMultiplier = 1.25,  -- self-service markup applied to the menu price
    MaxPerPurchase = 5,
}

Config.NPCPeds = {
    "a_m_y_business_01",
    "a_m_y_business_02",
    "a_m_y_business_03",
    "a_f_y_business_01",
    "a_f_y_business_02",
    "a_f_y_business_03",
    "a_m_m_business_01",
    "a_f_m_business_02",
    "a_m_y_smartcaspat_01",
    "a_f_y_smartcaspat_01",
    "a_m_y_genstreet_01",
    "a_m_y_genstreet_02",
    "a_f_y_genhot_01"
}

-- We don't define static restaurants because they are created dynamically via DB,
-- but we can set up some default configuration templates for when a player creates a restaurant.
Config.RestaurantTemplates = {
    CreationCost = 50000,
    DefaultHygiene = 100,
    DefaultReputation = 50,
}

Config.SalaryCycle = 30 * 60000 -- How often employees are paid (in ms, default 30 mins)

Config.CourierJob = {
    PedModel = "a_m_y_stbla_02",
    NPCCoords = vector4(-596.8576, -1145.3982, 22.3242, 0.4402), -- Legion Square
    VehicleSpawnCoords = vector4(-595.0677, -1133.9756, 22.1782, 268.3776),
    VehicleModel = "faggio",
    Blip = {
        PickupSprite = 501,
        PickupColor = 3,
        DeliverySprite = 501,
        DeliveryColor = 5
    },
    VehicleDeposit = 500, -- Amount to deposit for the scooter

    -- What a courier earns per delivery: this share of the order total, never less
    -- than the minimum. The courier sees this figure in the app, not the order total.
    PayoutPercent = 15,
    PayoutMin = 10,

    -- How close the courier must actually be, in metres. Checked on the server against
    -- the courier's real position — collecting and handing over used to be a button
    -- that worked from anywhere on the map.
    PickupRadius = 20.0,   -- to the restaurant's delivery tray / till
    DeliveryRadius = 10.0, -- to the customer

    OfferSeconds = 30,         -- time to accept an offer before it goes to the next courier
    OrderTimeoutMinutes = 15,  -- a paid order nobody collects in this time is refunded
    WorkingClothes = {
        male = {
            ['tshirt_1'] = 15,  ['tshirt_2'] = 0,
            ['torso_1'] = 1,   ['torso_2'] = 0,
            ['arms'] = 0,                        
            ['pants_1'] = 9,   ['pants_2'] = 0,
            ['shoes_1'] = 1,   ['shoes_2'] = 0,
            ['decals_1'] = 0,   ['decals_2'] = 0,
        },
        female = {
            ['tshirt_1'] = 15,  ['tshirt_2'] = 0,
            ['torso_1'] = 46,   ['torso_2'] = 0,
            ['arms'] = 15,
            ['pants_1'] = 27,   ['pants_2'] = 2,
            ['shoes_1'] = 13,   ['shoes_2'] = 0,
            ['decals_1'] = 0,   ['decals_2'] = 0,
        }
    },
    WearClothes = function(ped)
        local playerPed = PlayerPedId()
        local model = GetEntityModel(playerPed)
        local isMale = (model == GetHashKey("mp_m_freemode_01"))
        local uniform = isMale and Config.CourierJob.WorkingClothes.male or Config.CourierJob.WorkingClothes.female
        
        if uniform then
            if uniform.tshirt_1 then SetPedComponentVariation(playerPed, 8, uniform.tshirt_1, uniform.tshirt_2 or 0, 2) end
            if uniform.torso_1 then SetPedComponentVariation(playerPed, 11, uniform.torso_1, uniform.torso_2 or 0, 2) end
            if uniform.arms then SetPedComponentVariation(playerPed, 3, uniform.arms, 0, 2) end
            if uniform.pants_1 then SetPedComponentVariation(playerPed, 4, uniform.pants_1, uniform.pants_2 or 0, 2) end
            if uniform.shoes_1 then SetPedComponentVariation(playerPed, 6, uniform.shoes_1, uniform.shoes_2 or 0, 2) end
        end
    end,
    UnwearClothes = function(ped)
        ExecuteCommand("refreshskin")
    end
}

-- Framework event to hook into for item consumption
-- For QBCore: "QBCore:Server:ConsumeItem" or "consumables:server:UseFood"
-- For ESX: "esx_basicneeds:onEat" (might need adjustments depending on exact version)
Config.ConsumeEventName = "QBCore:Server:ConsumeItem"

-- Eating / drinking animation + hand prop presets.
--   • `default` = base EAT preset (any food WITHOUT an `items` override uses this).
--   • `drink`   = base DRINK preset. EVERY item listed in `drinks` uses this one prop,
--                 so all drinks share a single offset (position it once).
--   • `items[<itemName>]` = per-item EAT override (distinct prop/offset). Fields left out
--                 inherit from the matching base.
-- Dial in pos/rot live with the /consumeprop debug tool, then paste the printed values.
Config.ConsumeAnims = {
    default = { dict = "mp_player_inteat@burger", anim = "mp_player_int_eat_burger", prop = "prop_cs_burger_01",       bone = 18905, pos = vector3(0.134, 0.034, 0.051), rot = vector3(10.0, 138.0, 0.0) },
    drink   = { dict = "mp_player_intdrink",      anim = "loop_bottle",              prop = "ba_prop_club_water_bottle", bone = 18905, pos = vector3(0.096, -0.086, 0.017), rot = vector3(-108.0, 276.0, 0.0) },

    -- Items drunk (use the single `drink` prop above). Menu-category "Drinks"/"Coffees"
    -- are also auto-detected, so custom recipe drinks work without being listed here.
    drinks = {
        'cola', 'fanta', 'sprite', 'drpepper', 'water', 'water_bottle',
        'sprunk', 'ecola', 'sprunklight', 'ecolalight',
        'orange_juice', 'watermelon_juice', 'tomato_juice', 'pineapple_juice', 'lemonade_juice', 'cranberry_juice', 'carrot_juice',
        'bubbletea_strawberry', 'bubbletea_cola', 'bubbletea_green', 'bubbletea_caramel', 'bubbletea_milk',
        'coffee', 'coffee_1x', 'coffee_2x', 'coffee_3x', 'mocha', 'latte', 'latte_macchiato', 'cappuccino', 'nekolatte', 'espresso',
    },

    -- Per-item EAT overrides (foods that need their own prop). Anything not listed here
    -- (and not a drink) falls back to `default`.
    items = {
        -- 🍕 Pizzas & slices → aty_pizza_slice
        ['pizza']             = { prop = "aty_pizza_slice", pos = vector3(0.200, 0.136, 0.001), rot = vector3(-215.0, 304.0, 0.0) },
        ['pizza_margarita']   = { prop = "aty_pizza_slice", pos = vector3(0.200, 0.136, 0.001), rot = vector3(-215.0, 304.0, 0.0) },
        ['pizza_mushroom']    = { prop = "aty_pizza_slice", pos = vector3(0.200, 0.136, 0.001), rot = vector3(-215.0, 304.0, 0.0) },
        ['pizza_sausage']     = { prop = "aty_pizza_slice", pos = vector3(0.200, 0.136, 0.001), rot = vector3(-215.0, 304.0, 0.0) },
        ['margaritapizza']    = { prop = "aty_pizza_slice", pos = vector3(0.200, 0.136, 0.001), rot = vector3(-215.0, 304.0, 0.0) },
        ['mushroompizza']     = { prop = "aty_pizza_slice", pos = vector3(0.200, 0.136, 0.001), rot = vector3(-215.0, 304.0, 0.0) },
        ['chickenpizza']      = { prop = "aty_pizza_slice", pos = vector3(0.200, 0.136, 0.001), rot = vector3(-215.0, 304.0, 0.0) },
        ['tunapizza']         = { prop = "aty_pizza_slice", pos = vector3(0.200, 0.136, 0.001), rot = vector3(-215.0, 304.0, 0.0) },
        ['sausagepizza']      = { prop = "aty_pizza_slice", pos = vector3(0.200, 0.136, 0.001), rot = vector3(-215.0, 304.0, 0.0) },
        ['uwupizza']          = { prop = "aty_pizza_slice", pos = vector3(0.200, 0.136, 0.001), rot = vector3(-215.0, 304.0, 0.0) },
        ['slice_margarita']   = { prop = "aty_pizza_slice", pos = vector3(0.200, 0.136, 0.001), rot = vector3(-215.0, 304.0, 0.0) },
        ['slice_mushroom']    = { prop = "aty_pizza_slice", pos = vector3(0.200, 0.136, 0.001), rot = vector3(-215.0, 304.0, 0.0) },
        ['slice_sausage']     = { prop = "aty_pizza_slice", pos = vector3(0.200, 0.136, 0.001), rot = vector3(-215.0, 304.0, 0.0) },
        ['cooked_frozen_pizza'] = { prop = "aty_pizza_slice", pos = vector3(0.200, 0.136, 0.001), rot = vector3(-215.0, 304.0, 0.0) },

        -- 🌮 Tacos & wraps → prop_taco_01
        ['beeftaco']          = { prop = "prop_taco_01", pos = vector3(0.146, 0.068, 0.019), rot = vector3(4.0, 52.0, -33.0) },
        ['chickentaco']       = { prop = "prop_taco_01", pos = vector3(0.146, 0.068, 0.019), rot = vector3(4.0, 52.0, -33.0) },
        ['quesadilla']        = { prop = "prop_taco_01", pos = vector3(0.146, 0.068, 0.019), rot = vector3(4.0, 52.0, -33.0) },

        -- 🍜 Soups & ramen → prop_ff_noodle_01
        ['ramen']             = { prop = "prop_ff_noodle_01", pos = vector3(0.116, 0.062, 0.001), rot = vector3(-56.0, 161.0, -1.0) },
        ['vegetable_ramen']   = { prop = "prop_ff_noodle_01", pos = vector3(0.116, 0.062, 0.001), rot = vector3(-56.0, 161.0, -1.0) },
        ['miso']              = { prop = "prop_ff_noodle_01", pos = vector3(0.116, 0.062, 0.001), rot = vector3(-56.0, 161.0, -1.0) },
        ['tomato_soup']       = { prop = "prop_ff_noodle_01", pos = vector3(0.116, 0.062, 0.001), rot = vector3(-56.0, 161.0, -1.0) },
        ['pumpkin_soup']      = { prop = "prop_ff_noodle_01", pos = vector3(0.116, 0.062, 0.001), rot = vector3(-56.0, 161.0, -1.0) },

        -- 🍩 Donuts → prop_amb_donut
        ['chocolate_donut']   = { prop = "prop_amb_donut", pos = vector3(0.136, 0.030, 0.057), rot = vector3(19.0, 112.0, 0.0) },
        ['strawberry_donut']  = { prop = "prop_amb_donut", pos = vector3(0.136, 0.030, 0.057), rot = vector3(19.0, 112.0, 0.0) },
        ['lemon_donut']       = { prop = "prop_amb_donut", pos = vector3(0.136, 0.030, 0.057), rot = vector3(19.0, 112.0, 0.0) },
        ['mint_donut']        = { prop = "prop_amb_donut", pos = vector3(0.136, 0.030, 0.057), rot = vector3(19.0, 112.0, 0.0) },
        ['cherry_donut']      = { prop = "prop_amb_donut", pos = vector3(0.136, 0.030, 0.057), rot = vector3(19.0, 112.0, 0.0) },
        ['creme_donut']       = { prop = "prop_amb_donut", pos = vector3(0.136, 0.030, 0.057), rot = vector3(19.0, 112.0, 0.0) },
        ['blueberry_donut']   = { prop = "prop_amb_donut", pos = vector3(0.136, 0.030, 0.057), rot = vector3(19.0, 112.0, 0.0) },

        -- ⏳ TODO (still fall back to the burger default until dialed in):
        --   Burgers/sandwiches (burger, burger_2x/3x/4x, chickenburger, sandwich) — already look OK on default.
        --   Fries (frenchfries, serratedfrenchfries) → aty_fries_done
        --   Steak (steak) → aty_steak_done
        --   Sushi (avosushi, tonsushi)
        --   Muffins / macaroons / cakes / mochi
        --   Ice creams (*_icecream)
    },
}

Config.SabotageItems = {
    ["rat_box"] = {
        hygienePenalty = 20 -- How much hygiene is lost when rats are released
    },
    ["rat_trap"] = {
        -- Hygiene is restored automatically based on rat_box penalty
    }
}

-- ==========================================
-- Custom Microwave Prop (DUI screen + door animation)
-- ==========================================
-- The microwave station spawns a custom prop whose screen renders the control DUI
-- (instead of a fullscreen menu). A manual door (open/close) and a bone-driven
-- spin animation (loop) show the food rotating inside while cooking.
Config.Microwave = {
    prop = "aty_microwave",             -- custom prop model
    -- 2 = the prop at the game's own microwave size (v2.0.0). The offsets below are for it;
    -- a config without this line is read as written for the old, twice-as-large prop.
    modelVersion = 2,
    screenTxd = "aty_microwave",        -- texture dictionary that holds the screen texture
    screenTxn = "script_aty_microwave", -- the screen texture name (replaced by the DUI)
    duiResW = 800,
    duiResH = 2050,

    -- Entity animations baked into the prop (same convention as the pizza box).
    animDict = "aty_microwave@dict",
    animOpen = "open",
    animClose = "close",
    animLoop = "loop",

    -- The bone the loop animation spins. The food prop is spawned separately and
    -- attached to this bone so it rotates with the plate.
    -- The bone's axes are the prop's turned 90 degrees about X: its +Y points up, so a prop
    -- lying flat needs rot = vector3(-90.0, 0.0, 0.0) and an offset of (0, height, 0).
    spinBone = "SKELL_PLATE",
    -- Default food prop shown on the plate while an item is loaded (fallback when the
    -- loaded item has no entry in foodProps). Offset/rotation are relative to the bone.
    spinProp = "prop_cs_bowl_01",
    spinPropOffset = vector3(0.0, 0.051, 0.0),
    spinPropRot = vector3(-90.0, 0.0, 0.0),

    -- Per-item plate prop. Key = the loaded item (frozen AND its cooked result, since the
    -- loaded item name changes after cooking). Each entry: { prop, offset, rot } relative
    -- to the SKEL_PLATE bone. Dial in live with /mwfood, then paste the printed snippet.
    -- Items not listed fall back to spinProp above.
    foodProps = {
        -- ['frozen_lasagna']   = { prop = "aty_lasagna",   offset = vector3(0.0, 0.0, 0.0), rot = vector3(0.0, 0.0, 0.0) },
        -- ['cooked_lasagna']   = { prop = "aty_lasagna",   offset = vector3(0.0, 0.0, 0.0), rot = vector3(0.0, 0.0, 0.0) },
        -- aty_pizza_mw is one whole 22 cm pizza made for this plate (one prop, not 8 slices).
        ['raw_frozen_pizza_margarita'] = { prop = "aty_pizza_mw", offset = vector3(0.0, 0.005, 0.0), rot = vector3(-90.0, 0.0, 0.0) },
        ['pizza_margarita'] = { prop = "aty_pizza_mw", offset = vector3(0.0, 0.005, 0.0), rot = vector3(-90.0, 0.0, 0.0) },
        ['raw_frozen_pizza_mushroom'] = { prop = "aty_pizza_mw", offset = vector3(0.0, 0.005, 0.0), rot = vector3(-90.0, 0.0, 0.0) },
        ['pizza_mushroom'] = { prop = "aty_pizza_mw", offset = vector3(0.0, 0.005, 0.0), rot = vector3(-90.0, 0.0, 0.0) },
        ['raw_frozen_pizza_sausage'] = { prop = "aty_pizza_mw", offset = vector3(0.0, 0.005, 0.0), rot = vector3(-90.0, 0.0, 0.0) },
        ['pizza_sausage'] = { prop = "aty_pizza_mw", offset = vector3(0.0, 0.005, 0.0), rot = vector3(-90.0, 0.0, 0.0) },
    },

    -- Camera framing when interacting with the on-screen DUI (relative to the prop).
    camHeight = -0.135,  -- how far up the camera's aim sits from the prop origin
    camDistance = 0.198, -- how far in front of the prop origin the camera sits
    camRight = 0.0,      -- lateral offset for the camera
}

-- ==========================================
-- Custom Espresso Machine Prop
-- ==========================================
Config.Espresso = {
    prop = "aty_coffee_machine",              -- custom prop model
    screenTxd = "aty_coffee_machine",         -- texture dictionary that holds the screen texture
    screenTxn = "script_aty_coffee_machine_screen",  -- the screen texture name (replaced by the DUI)
    duiResW = 1280,                     -- wide screen
    duiResH = 600,                      -- matches the panel aspect

    -- Camera framing when interacting with the on-screen DUI (relative to the prop).
    -- Tune live in-game: enter the DUI, use Arrow keys + PgUp/PgDn, press E to print
    -- the values, then paste them here.
    camHeight = 0.170,
    camDistance = 0.420,
    camRight = 0.0,
    -- Cursor sensitivity (screen is wide, so X is lower than Y to feel balanced).
    sensX = 0.08,
    sensY = 0.16,

    -- Coffee menu. Each drink lists its ingredients (server-consumed) and brew time.
    -- Display order = list order. `output` defaults to `id`.
    Recipes = {
        { id = "espresso",        label = "Espresso",        desc = "Strong & pure",     brewTime = 6,  ingredients = { { id = "coffee_beans", amount = 1 } } },
        { id = "coffee",          label = "Coffee",          desc = "The classic",       brewTime = 8,  ingredients = { { id = "coffee_beans", amount = 1 }, { id = "water", amount = 1 } } },
        { id = "latte",           label = "Latte",           desc = "Smooth & milky",    brewTime = 10, ingredients = { { id = "coffee_beans", amount = 1 }, { id = "milk", amount = 1 } } },
        { id = "latte_macchiato", label = "Latte Macchiato", desc = "Layered & creamy",  brewTime = 11, ingredients = { { id = "coffee_beans", amount = 1 }, { id = "milk", amount = 2 } } },
        { id = "cappuccino",      label = "Cappuccino",      desc = "Frothy & classic",  brewTime = 10, ingredients = { { id = "coffee_beans", amount = 1 }, { id = "milk", amount = 1 } } },
        { id = "mocha",           label = "Mocha",           desc = "Chocolate kick",    brewTime = 12, ingredients = { { id = "coffee_beans", amount = 1 }, { id = "milk", amount = 1 }, { id = "chocolate", amount = 1 } } },
        { id = "nekolatte",       label = "Neko Latte",      desc = "Caramel special",   brewTime = 12, ingredients = { { id = "coffee_beans", amount = 1 }, { id = "milk", amount = 1 }, { id = "caramel", amount = 1 } } },
    },
}

function Config.GetEspressoRecipe(id)
    for _, r in ipairs(Config.Espresso.Recipes or {}) do
        if r.id == id then return r end
    end
    return nil
end

-- ==========================================
-- Custom Drink Dispenser 
-- ==========================================
Config.DrinkDispenser = {
    -- The Dispenser AUTOMATICALLY generates recipes for these items (display order).
    Drinks = {
        'cola', 'fanta', 'sprite', 'drpepper', 'water', 'water_bottle',
        'sprunk', 'ecola', 'sprunklight', 'ecolalight',
        'orange_juice', 'watermelon_juice', 'tomato_juice', 'pineapple_juice', 'lemonade_juice', 'cranberry_juice', 'carrot_juice',
        'bubbletea_strawberry', 'bubbletea_cola', 'bubbletea_green', 'bubbletea_caramel', 'bubbletea_milk'
    },

    -- Per-drink ingredients. A drink not listed here falls back to DefaultIngredients.
    -- Format: [drinkId] = { { item = { id = "<item>" }, amount = N }, ... }
    Recipes = {
        -- Sodas → syrup + water
        cola         = { { item = { id = "cola_syrup" },     amount = 1 }, { item = { id = "water" }, amount = 1 } },
        ecola        = { { item = { id = "cola_syrup" },     amount = 1 }, { item = { id = "water" }, amount = 1 } },
        ecolalight   = { { item = { id = "cola_syrup" },     amount = 1 }, { item = { id = "water" }, amount = 1 } },
        fanta        = { { item = { id = "orange_syrup" },   amount = 1 }, { item = { id = "water" }, amount = 1 } },
        sprite       = { { item = { id = "sprite_syrup" },   amount = 1 }, { item = { id = "water" }, amount = 1 } },
        sprunk       = { { item = { id = "sprite_syrup" },   amount = 1 }, { item = { id = "water" }, amount = 1 } },
        sprunklight  = { { item = { id = "sprite_syrup" },   amount = 1 }, { item = { id = "water" }, amount = 1 } },
        drpepper     = { { item = { id = "drpepper_syrup" }, amount = 1 }, { item = { id = "water" }, amount = 1 } },
        water        = { { item = { id = "water" }, amount = 1 } },
        water_bottle = { { item = { id = "water" }, amount = 1 } },

        -- Juices → fruit (+ water)
        orange_juice     = { { item = { id = "orange" },     amount = 2 }, { item = { id = "water" }, amount = 1 } },
        watermelon_juice = { { item = { id = "watermelon" }, amount = 1 }, { item = { id = "water" }, amount = 1 } },
        tomato_juice     = { { item = { id = "tomato" },     amount = 2 } },
        pineapple_juice  = { { item = { id = "pineapple" },  amount = 1 }, { item = { id = "water" }, amount = 1 } },
        lemonade_juice   = { { item = { id = "lemon" }, amount = 2 }, { item = { id = "sugar" }, amount = 1 }, { item = { id = "water" }, amount = 1 } },
        cranberry_juice  = { { item = { id = "cranberry" },  amount = 2 }, { item = { id = "water" }, amount = 1 } },
        carrot_juice     = { { item = { id = "carrot" },     amount = 2 } },

        -- Bubble teas → boba + milk + flavor
        bubbletea_strawberry = { { item = { id = "boba" }, amount = 1 }, { item = { id = "milk" }, amount = 1 }, { item = { id = "strawberry" }, amount = 1 } },
        bubbletea_cola       = { { item = { id = "boba" }, amount = 1 }, { item = { id = "cola_syrup" }, amount = 1 } },
        bubbletea_green      = { { item = { id = "boba" }, amount = 1 }, { item = { id = "milk" }, amount = 1 }, { item = { id = "mint" }, amount = 1 } },
        bubbletea_caramel    = { { item = { id = "boba" }, amount = 1 }, { item = { id = "milk" }, amount = 1 }, { item = { id = "caramel" }, amount = 1 } },
        bubbletea_milk       = { { item = { id = "boba" }, amount = 1 }, { item = { id = "milk" }, amount = 2 } },
    },

    -- Fallback for any drink not present in Recipes.
    DefaultIngredients = {
        { item = { id = "water" }, amount = 1 }
    }
}

Config.Biometrics = {
    FatDebuffThreshold = 100, -- If player's total fat exceeds this, they get stumble debuffs when sprinting
    FatDebuffDuration = 10000, -- How long the stumble/exhaustion lasts
    ProteinWeightMultiplier = 50, -- grams of extra inventory weight per 1 unit of protein
    MaxExtraWeight = 5000, -- Maximum extra weight (5kg) they can gain from protein
}

Config.PlayerLogistics = {
    SupplierLocation = vector4(252.5594, 357.3763, 105.5380, 201.6822),
    SupplierRadius = 2.5,
    SupplierBlipSprite = 473,
    SupplierBlipColor = 2,
    SupplierBlipLabel = "Supplier",

    LoadingDuration = 5000,

    VehicleOptions = {
        { model = 'speedo', label = 'Speedo Van', price = 45000 },
        { model = 'burrito', label = 'Burrito Van', price = 35000 },
        { model = 'mule', label = 'Mule Truck',   price = 75000 },
    }
}

Config.DirtSpawnInterval = 60000
Config.CleaningHygieneBonus = 5
Config.TrashModels = {
    "prop_rub_litter_03c",
    "prop_rub_litter_04b",
    "prop_rub_litter_05a",
    "prop_cs_street_binbag_01",
    "prop_poly_bag_01"
}
-- Trash bin / dumpster models the player can throw trash & empty pizza boxes into.
-- Covers the common GTA V bins so disposal works at (almost) any bin in the world.
Config.TrashBins = {
    "prop_bin_01a", "prop_bin_02a", "prop_bin_03a", "prop_bin_04a", "prop_bin_05a", "prop_bin_06a",
    "prop_bin_07a", "prop_bin_07b", "prop_bin_07c", "prop_bin_07d",
    "prop_bin_08a", "prop_bin_08open", "prop_bin_09a",
    "prop_bin_10a", "prop_bin_10b", "prop_bin_11a", "prop_bin_11b",
    "prop_bin_12a", "prop_bin_13a", "prop_bin_14a", "prop_bin_14b",
    "prop_bin_beach_01a", "prop_bin_beach_01d", "prop_bin_delpiero",
    "prop_cs_bin_01", "prop_cs_bin_02", "prop_cs_bin_03",
    "prop_dumpster_01a", "prop_dumpster_02a", "prop_dumpster_02b",
    "prop_dumpster_3a", "prop_dumpster_4a", "prop_dumpster_4b",
    "prop_recyclebin_01a", "prop_recyclebin_02a", "prop_recyclebin_02b",
    "prop_recyclebin_02_c", "prop_recyclebin_02_d", "prop_recyclebin_03_a",
    "prop_recyclebin_04_a", "prop_recyclebin_04_b", "prop_recyclebin_05_a"
}

-- What happens to a restaurant's till when /removeowner detaches its owner.
--   "keep"  — leave the money for the next owner (default)
--   "clear" — wipe the balance
Config.OwnerRemovalCashPolicy = "keep"

-- Owner-approved orders.
--
-- With this off (the default) a customer pays and the order goes straight into the
-- queue. With it on, the order is held and NOT charged until someone clocked in at
-- that restaurant accepts it, rejects it, or offers a different price.
--
-- Approval is skipped automatically when nobody is on duty — otherwise orders would
-- hang with no one able to answer them, and the self-service clerk could never sell.
-- A pan under what cooks on the grill (the burger patty by default). It shows in the
-- restaurant and in the slot placement preview. Each restaurant can also switch it off
-- under Settings in its management panel; this is the server-wide switch.
Config.GrillPan = {
    Enabled = true,
    -- A frying pan. Other models that work: "prop_griddle_01" (flat griddle plate),
    -- "prop_wok". prop_copper_pan is a deep pot.
    Model   = "prop_kitch_pot_fry",
    -- Raw item names that cook in a pan. Add raw_meat or raw_sausage to give them one too.
    Items   = { raw_patty = true },
    -- The pan is placed by its own size: its middle under the item, its underside on the
    -- grill. Offset only nudges that, in the item's frame, metres (x right, y forward, z up).
    Offset  = vector3(0.0, 0.0, 0.0),
    -- true centres the pan by its bounding box instead of its origin. Try it if the item
    -- sits off-centre with a model whose origin is not the middle of the bowl.
    CenterOnBox = false,
    -- How thick the pan's floor is, metres: the item rests on it, so the pan sinks into the
    -- grill by this much. Raise it if the pan floats, lower it if it clips the grill.
    Floor   = 0.02,
    -- Extra turn of the pan against the item, degrees (which way the handle points).
    Heading = 0.0,
}

Config.OrderApproval = {
    Enabled = false,

    -- How long an order waits for a decision before OnTimeout applies.
    TimeoutSeconds = 120,

    -- "reject" (default) drops the order, "accept" charges and queues it.
    OnTimeout = "reject",

    -- Which order sources are held. Set one to false to let it through automatically.
    AppliesTo = {
        counter  = true,
        kiosk    = true,
        delivery = true,
    },
}

-- true takes every restaurant off the market: nobody can buy one, the buy prompt never
-- appears, and the builder's "Players can buy this restaurant" switch is locked off. Give each
-- restaurant a required job; whoever holds it works there directly (job-owned restaurants).
-- An admin can still hand a restaurant to someone with /setowner.
Config.DisablePurchases = false

-- Job grades handed out by the optional per-restaurant job requirement. The in-script
-- rank system (Cashier / Chef / Manager / Owner, edited in the management panel) is
-- separate and unaffected — this is only the framework job grade.
Config.JobGrades = {
    Owner    = 1,
    Employee = 0,
}

-- What a player is set to when fired, or when an owner is detached with /removeowner.
Config.UnemployedJob = "unemployed"

-- What an owner gets back when they sell their restaurant from the management panel,
-- as a percentage of its purchase price. The till balance is always paid out on top —
-- it is the owner's money and would otherwise be stranded when ownership clears.
Config.SellRefundPercent = 60

--- Hand delivery-vehicle management to a garage script instead of this one.
---
--- With this on, the restaurant no longer buys, spawns, stores or recalls a van of its
--- own: the panel's garage controls disappear and a supply run simply uses whatever
--- vehicle the driver already brought. That is the setup you want when your server
--- already has a garage script (JG Advanced Garages, for example) holding the
--- restaurant's vehicles as job vehicles, and you would rather manage them there than
--- in two places.
---
--- The vehicle spawn point also stops being needed — only the supplier drop-off
--- location still matters for a delivery run.
---
--- Leave this off to keep the built-in garage. Either way, the hooks in
--- server/open.lua tell your garage script when this script puts a vehicle on the road,
--- so the two never hand out the same van twice.
Config.ExternalGarage = false

--- The virtual health inspector: hygiene decay, the low-hygiene warnings, and sealing a
--- restaurant that hits zero.
---
--- This used to be reachable only through Config.Pollution, so a server that wanted to
--- stop restaurants being sealed had to turn the dirt and stains off with it. The two
--- are separate now.
Config.HealthInspector = {
    -- false stops the whole thing: no hygiene decay, no warnings, no sealing.
    Enabled = true,

    -- false keeps the inspector running — hygiene still falls, staff are still warned —
    -- but a restaurant at zero hygiene is never shut down for it. Use this when the
    -- cleaning loop should matter without a restaurant ever going out of business.
    SealRestaurants = true,
}
