Config = {
	  OldESX = false,
    PhotoType = "steam", -- discord or steam (Highcrest: steam, no bot token needed)

    Notify = function(message, type, src)
      if src then
        TriggerClientEvent("QBCore:Notify", src, message, type)
        TriggerClientEvent("esx:showNotification", src, message, type)
      else
        TriggerEvent("QBCore:Notify", message, type)
        TriggerEvent("esx:showNotification", message, type)
      end
    end,

    VehicleKeys = function(vehicleNetworkId)
      local vehicleId = NetworkGetEntityFromNetworkId(vehicleNetworkId)
      local vehiclePlate = GetVehicleNumberPlateText(vehicleId)

      -- Highcrest: keys go through p_vehiclekeys (its qb-vehiclekeys shim).
      TriggerEvent("qb-vehiclekeys:client:AddKeys", vehiclePlate)
    end,

    Businesses = {
      ["Business 1"] = {
        name = 'Business 1',
        coords = vector4(-698.0704, 271.5351, 83.1088, 291.8769),
        dashboard = vector4(1088.7007, -3101.3040, -38.9999, 86.9985),
        spawnCoords = vector4(1087.8973, -3099.3242, -38.9999, 270.6744),
        vehicleSpawnLocation = vector4(-694.1568, 259.1518, 80.9549, 292.9077),
        boxSpawnLocation = vector4(-698.9736, 257.0496, 79.8273, 114.2411), -- This is where the box will spawn when the player is delivering items
        image = 'business-1.png',
        owner = nil, -- Don't touch this
        price = 100000,
        orderCapacity = 3,
        orderTime = 300, -- Seconds

        blip = {
          sprite = 614,
          color = 2,
          scale = 0.8,
          label = 'Business 1',
          active = true
        },

        workers = { -- You can add as many workers as you want
          {
            name = 'John Doe',
            price = 10000,
            description = 'John Doe is a newbie worker, he will craft your items at a slow pace with 0.02 multiplier',
            coords = vector4(1090.9415, -3098.1040, -39.0000, 357.1320),
            anim = {dict = 'anim@mp_corona_idles@male_d@idle_a', anim = 'idle_a'},
            multiplier = 0.02
          },
          {
            name = 'Jane Doe',
            price = 20000,
            description = 'Jane Doe is a regular worker, she will craft your items at a medium pace with 0.05 multiplier',
            coords = vector4(1101.0222, -3102.1855, -38.9999, 180.5309),
            anim = {dict = 'anim@mp_corona_idles@male_c@idle_a', anim = 'idle_a'},
            multiplier = 0.05
          },
          {
            name = 'Jack Doe',
            price = 50000,
            description = 'Jack Doe is a professional worker, he will craft your items at a fast pace with 0.07 multiplier',
            coords = vector4(1104.2065, -3102.2263, -38.9999, 178.0506),
            anim = {dict = 'anim@mp_corona_idles@male_c@idle_a', anim = 'idle_a'},
            multiplier = 0.07
          },
          {
            name = 'Linda Doe',
            price = 100000,
            description = 'Linda Doe is a master worker, she will craft your items at a very fast pace with 0.10 multiplier',
            coords = vector4(1088.3693, -3102.8650, -38.9662, 90.4805),
            anim = {dict = 'anim@mp_corona_idles@male_d@idle_a', anim = 'idle_a'},
            multiplier = 0.10
          },
          {
            name = 'Alex Doe',
            price = 150000,
            description = 'Alex Doe is a legendary worker, he will craft your items at an extremely fast pace with 0.15 multiplier',
            coords = vector4(1088.7351, -3097.9414, -38.9999, 0.4803),
            anim = {dict = 'anim@heists@humane_labs@finale@strip_club', anim = 'ped_b_celebrate_loop'},
            multiplier = 0.15
          }
        },

        categories = { -- You can add as many categories as you want
          {   
            name = 'Foods',
            category = 'food',
            image = 'food.png'
          },
          {
            name = 'Drinks',
            category = 'drink',
            image = 'drinks.png'
          },
          {
            name = 'Other',
            category = 'other',
            image = 'others.png'
          }
        },

        shopItems = { -- If you set a sellPrice, you can only sell the item and if you set a price, you can only buy the item
          {
            name = 'Meat',
            item = "meat",
            image = 'meat.png',
            price = 100,
            category = 'food'
          },
          {
            name = 'Letttuce',
            item = "lettuce",
            image = 'lettuce.png',
            price = 50,
            category = 'food'
          },
          {
            name = 'Tomato',
            item = "tomato",
            image = 'tomato.png',
            price = 50,
            category = 'food'
          },
          {
            name = 'Bread',
            item = "bread",
            image = 'bread.png',
            price = 50,
            category = 'food'
          },
          {
            name = 'Coffee',
            item = "coffee",
            image = 'coffee.png',
            price = 50,
            sellPrice = 50,
            category = 'drink'
          },
          {
            name = 'Water',
            item = "water_bottlee",
            image = 'water.png',
            price = 50,
            sellPrice = 25,
            category = 'drink'
          },
          {
            name = 'Milk',
            item = "milk",
            image = 'milk.png',
            price = 50,
            sellPrice = 50,
            category = 'drink'
          },
          {
            name = "Hamburger",
            item = "sandwich",
            image = 'hamburger.png',
            sellPrice = 500,
            category = 'food'
          }
        },

        craftItems = {
          {
            name = 'Hamburger',
            item = 'sandwich',
            image = 'hamburger.png',
            category = 'food',
            time = 60, -- Seconds
            ingredients = {
              {name = 'Bread', amount = 2, image = 'bread.png', item = 'bread'},
              {name = 'Meat', amount = 1, image = 'meat.png', item = 'meat'},
              {name = 'Tomato', amount = 1, image = 'tomato.png', item = 'tomato'},
              {name = 'Lettuce', amount = 1, image = 'lettuce.png', item = 'lettuce'}
            }
          },
          {
            name = 'Coffee',
            item = 'coffee',
            image = 'coffee.png',
            category = 'drink',
            time = 30,
            ingredients = {
              {name = 'Water', amount = 1, image = 'water.png', item = 'water'},
              {name = 'Coffee', amount = 1, image = 'coffee.png', item = 'coffee'}
            }
          },
          {
            name = 'Milkshake',
            item = 'milkshake',
            image = 'milkshake.png',
            category = 'drink',
            time = 45,
            ingredients = {
              {name = 'Milk', amount = 1, image = 'milk.png', item = 'milk'},
              {name = 'Water', amount = 1, image = 'water.png', item = 'water'}
            }
          }
        }
      },
      
    },

    Upgrades = {
      {
        name = 'Workers',
        id = 'workers_upgrade', -- Don't touch this
        description = 'This will increase the crafting speed of your workers and reduce the crafting time',
        levels = 3, -- Max levels
        level = 0, -- Current level
        price = 10000,
        reducers = { -- Crafting time reducers
          [0] = 0.0,
          [1] = 0.05,
          [2] = 0.09,
          [3] = 0.12
        }
      },
      {
        name = 'Crafting Times',
        id = 'crafting_times_upgrade',
        description = 'This will reduce the crafting time of your workers',
        levels = 3, -- Max levels
        level = 0, -- Current level
        price = 10000,
        reducers = { -- Crafting time reducers
          [0] = 0.0,
          [1] = 0.05,
          [2] = 0.09,
          [3] = 0.12
        }
      },
      {
        name = 'Extra Item Chance',
        id = 'extra_item_chance_upgrade',
        description = 'This will increase the chance of getting an extra item when crafting',
        levels = 3,
        level = 0,
        price = 100000,
        chance = { -- Extra item chance
          [0] = 0,
          [1] = 5,
          [2] = 10,
          [3] = 15
        },
      },
      {
        name = 'Order Time Reduce',
        id = 'order_time_reduce',
        description = 'This will reduce the time it takes to get an order',
        levels = 3,
        level = 0,
        price = 100000,
        reducers = { -- Crafting time reducers
          [0] = 0.0,
          [1] = 0.1,
          [2] = 0.13,
          [3] = 0.18
        }
      },
    },
}