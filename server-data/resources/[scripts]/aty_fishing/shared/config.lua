--[[
    aty_fishing configuration

    Settings are grouped by feature. Each place players use (shop, rod upgrades, multiplayer,
    tournaments, boats) keeps its command, key, NPC and map blip together in one section.

      GENERAL ............................ language, target, colours
      FISHING ............................ stop key, fish anywhere, daily limits
      FISHING LICENCE & ILLEGAL FISHING .. licence rules, police alerts
      FISHING SHOP ....................... /fishing, key, NPC, blip
      ROD UPGRADES ....................... /levelup, key, NPC, blip, costs, success chance
      MULTIPLAYER MISSIONS ............... /multiplayer, key, NPC, blip
      TOURNAMENTS ........................ /tournament, key, NPC, blip, limits
      BOATS .............................. rental NPCs and blips, anchor key
      DIVING & TREASURE .................. diving, treasure rewards
      ADMIN .............................. /zonecreator

    Turning things on and off works the same way everywhere:
      ...Command = { active = false }    the command does not exist
      ...Command = { keyActive = false } no key; the command still works from chat
      Ped  = { active = false }          that NPC is not spawned
      Blip = { active = false }          that blip is not shown on the map

    Keys are defaults. A player who has changed a key in FiveM settings > Key Bindings keeps
    their own; a new default only reaches players who never changed it.
]]

Config = {
    -- ========================================================================================
    -- GENERAL
    -- Language, interaction style and colours.
    -- ========================================================================================

    Locale = "en",

    UseTarget = true, -- Enable/Disable Target Option (ox_target / qb-target via aty_lib)

    RodItem = "fishing_rod",

    -- Interface colours. Plain hex, the same values any colour picker gives you.
    -- Applied to the UI at runtime, so changing these needs no rebuild and works
    -- on the escrowed version too.
    Theme = {
        Primary   = "#69FFEC", -- accent: buttons, highlights, progress bars
        Secondary = "#7BFF69", -- second accent
        Surface   = "#151519", -- panel background (and text on accent buttons)
        Text      = "#FFFFFF", -- main text
        Muted     = "#6C6C6C", -- secondary / dimmed text
        Success   = "#50DC78",
        Danger    = "#FF5050",
        Warning   = "#FFC850",
    },

    -- ========================================================================================
    -- FISHING
    -- Casting, where you may fish and daily limits.
    -- ========================================================================================


    StopFishingCommand = {
        command = 'stopfishing', -- the chat command, without the /
        active = true, -- false = the command does not exist
        keybind = "X", -- default key (players can rebind it in FiveM settings > Key Bindings)
        keyActive = true -- false = no key, the command only
    },

    -- The reeling minigame. Besides keeping the bar on the fish, the player has to press a key
    -- shown on screen in time - more often for rarer fish. A missed key lets the fish pull away.
    Minigame = {
        KeyPrompts = true, -- false = no key prompts, only the bar
        PromptKeys = { "E", "Q", "R", "F" }, -- single letters; W, S and the stop key are never used
        PromptWindow = 1.4, -- seconds to press the key on a common fish (a little less for rarer ones)
    },

    -- Fish in any water, not only inside the zones made with /zonecreator. A player who is
    -- outside every zone and has water in front of them catches from the list below. Inside a
    -- zone the zone's own fish, licence rule, tournaments and illegal-fishing alerts still apply.
    FishAnywhere = {
        Enabled = false,
        RequireLicense = true, -- open water counts as public water for the fishing licence
        MaxDistance = 15.0,    -- metres a player may move away from where they cast before the catch is refused
        MaxHeight = 20.0,      -- metres above the water a player may stand (a pier is fine, a cliff top is not)
        Items = {              -- what can be caught in open water (chance is a weight, like in a zone)
            { id = "fish_bass",     chance = 45 },
            { id = "fish_mackerel", chance = 40 },
            { id = "fish_salmon",   chance = 30 },
            { id = "fish_trout",    chance = 30 },
            { id = "fish_cod",      chance = 20 },
            { id = "fish_catfish",  chance = 15 },
            { id = "old_boot",      chance = 25 },
            { id = "seaweed",       chance = 20 },
        },
    },

    DailyLimits = {
        Enabled = true, -- Enable/Disable the daily catch & sell limit system
        CatchLimit = 10, -- Max catches per player per day (0 = unlimited)
        SellLimit = 50, -- Max items sold at the fish shop per player per day (0 = unlimited)
        FishOnly = true, -- true = only "fish_*" items count towards the limits, false = every catchable/sellable item counts
    },

    ZoneDistanceTolerance = 75.0, -- Metres of slack allowed around a zone before a catch is rejected as cheating

    -- ========================================================================================
    -- FISHING LICENCE & ILLEGAL FISHING
    -- Licence rules and police alerts for illegal zones.
    -- ========================================================================================

    FishingLicense = {
        Enabled = true,             -- Require a licence to fish in public zones
        Item = "fishing_license",   -- The physical card
        RequireCard = true,         -- Must carry the card, not just hold the permit
        MetadataKey = "fishing",    -- qb-core PlayerData.metadata.licences key

        Mdt = {
            Enabled = true,
            Resource = "aty_mdt",
            Table = "mdt_user_licenses",  -- aty_mdt Config.Tables.License
            Type = "fishing_license",
            Title = "Fishing License",
            BlockSellWhenSuspended = true, -- A suspended licence bans selling, not fishing
            ReportOnIllegal = true,        -- File an MDT report when caught fishing illegally
            ReportRisk = "Low",
            ReportRiskColor = "#FFC107",
            ReportAuthor = "Harbour Patrol",
        },
    },

    IllegalFishing = { -- Applies to zones flagged "Illegal Zone" in the zone creator
        DispatchAlert = true,       -- Ping the police through aty_dispatchv2
        AlertChance = 35,           -- % chance per catch that an alert fires
        AlertCooldown = 180,        -- Seconds before the same player can trigger another alert
        Anonymous = true,           -- Hide the player's name in the dispatch
        Jobs = { "police", "sheriff" },
        BlipSprite = 68,
        Code = "10-66",
        Colors = { "3B82F6", "1D4ED8" },
    },

    -- ========================================================================================
    -- FISHING SHOP
    -- Buy gear, sell the catch. Menu command, key, NPC and map blip.
    -- ========================================================================================

    FishMenuCommand = {
        command = 'fishing', -- the chat command, without the /
        active = true, -- false = the command does not exist
        keybind = "L", -- default key (players can rebind it in FiveM settings > Key Bindings)
        keyActive = true -- false = no key, the command only
    },

    FishingMenu = {
        Ped = {
            active = true,  -- false = no NPC
            model = 's_m_m_linecook',
            coords = vec(-1820.2764, -1220.0972, 13.0174, 27.4220)
        },

        Blip = {
            active = true,  -- false = no map blip
            sprite = 59,
            color = 2,
            scale = 0.8,
            label = 'Fishing Shop',
            coords = vec(-1820.2764, -1220.0972, 13.0174)
        }
    },

    MaxPurchaseCount = 100, -- Max quantity of a single item allowed in one shop transaction

    -- ========================================================================================
    -- ROD UPGRADES
    -- Upgrade menu command, key, NPC, blip, costs and success chance.
    -- ========================================================================================

    LevelUpMenuCommand = {
        command = 'levelup', -- the chat command, without the /
        active = true, -- false = the command does not exist
        keybind = "K", -- default key (players can rebind it in FiveM settings > Key Bindings)
        keyActive = true -- false = no key, the command only
    },

    LevelUpMenu = {
        Ped = {
            active = true,  -- false = no NPC
            model = 's_m_m_linecook',
            coords = vec(-1814.3369, -1212.9592, 13.0175, 40.1592)
        },

        Blip = {
            active = true,  -- false = no map blip
            sprite = 515,
            color = 3,
            scale = 0.8,
            label = 'Rod Upgrade',
            coords = vec(-1814.3369, -1212.9592, 13.0175)
        }
    },

    -- chance = % chance the upgrade succeeds (leave it out for 100). What a failed upgrade
    -- costs is set by RodUpgradeFailure below.
    RodLevelRequirements = {
        [1] = { money = 0, items = {} }, -- Initial level
        [2] = { money = 2500, chance = 90, items = { { id = "rod_body", count = 1, label = "Rod Body" } } },
        [3] = { money = 5000, chance = 75, items = { { id = "rod_body", count = 2, label = "Rod Body" } } },
        [4] = { money = 10000, chance = 60, items = { { id = "rod_body", count = 3, label = "Rod Body" }, { id = "fishing_hook", count = 1, label = "Fishing Hook" } } },
        [5] = { money = 20000, chance = 45, items = { { id = "rod_body", count = 5, label = "Rod Body" }, { id = "fishing_hook", count = 2, label = "Fishing Hook" }, { id = "fishing_line", count = 2, label = "Fishing Line" } } },
    },

    RodUpgradeFailure = {
        LoseMoney = true, -- a failed upgrade still takes the money
        LoseItems = true, -- a failed upgrade still takes the required items
    },

    -- ========================================================================================
    -- MULTIPLAYER MISSIONS
    -- Co-op mission menu command, key, NPC and blip.
    -- ========================================================================================

    MultiplayerMenuCommand = {
        command = 'multiplayer', -- the chat command, without the /
        active = true, -- false = the command does not exist
        keybind = "J", -- default key (players can rebind it in FiveM settings > Key Bindings)
        keyActive = true -- false = no key, the command only
    },

    MultiplayerMenu = {
        Ped = {
            active = true,  -- false = no NPC
            model = 's_m_m_linecook',
            coords = vec(-1845.0312, -1195.4940, 19.1843, 150.3120)
        },

        Blip = {
            active = true,  -- false = no map blip
            sprite = 516,
            color = 5,
            scale = 0.8,
            label = 'Multiplayer Fishing',
            coords = vec(-1845.0312, -1195.4940, 19.1843)
        }
    },

    -- ========================================================================================
    -- TOURNAMENTS
    -- Tournament system, its menu command, key, NPC, blip and limits.
    -- ========================================================================================

    TournamentSystem = true, -- Enable/Disable Tournament System

    GlobalTournamentNotification = true, -- Notify everyone when a tournament starts

    TournamentMenuCommand = {
        command = 'tournament', -- the chat command, without the /
        active = true, -- false = the command does not exist
        keybind = "H", -- default key (players can rebind it in FiveM settings > Key Bindings)
        keyActive = true -- false = no key, the command only
    },

    TournamentMenu = {
        Ped = {
            active = true,  -- false = no NPC
            model = 's_m_m_linecook',
            coords = vec(-1842.1426, -1199.2581, 14.3045, 240.0701)
        },

        Blip = {
            active = true,  -- false = no map blip
            sprite = 491,
            color = 1,
            scale = 0.8,
            label = 'Fishing Tournament',
            coords = vec(-1842.1426, -1199.2581, 14.3045)
        }
    },

    TournamentLimits = { -- Server-side bounds for player-created tournaments
        maxReward = 10000000,
        minDuration = 1,   -- minutes
        maxDuration = 180, -- minutes
        maxMinCatch = 500,
    },

    -- LeaderboardCommand was removed: the interface has no leaderboard screen, so
    -- enabling it only took over the screen and displayed nothing.

    -- ========================================================================================
    -- BOATS
    -- Boat rental NPCs, their blips, refunds and the anchor key.
    -- ========================================================================================

    AnchorCommand = {
        command = 'anchor', -- the chat command, without the /
        active = true, -- false = the command does not exist
        keybind = "G", -- default key (players can rebind it in FiveM settings > Key Bindings)
        keyActive = true -- false = no key, the command only
    },

    BoatPeds = {
        active = true,  -- false = no boat rental anywhere
        peds = {
            { 
                active = true,  -- false = this rental NPC is not spawned
                blip = {active = true, sprite = 427, color = 2, scale = 0.8, label = "Rental Dock"},  -- active = false: no map blip for this NPC
                model = 's_m_m_cntrybar_01', 
                coords = vec(1301.8629, 4216.6333, 33.9086, 78.6883), 
                boatCoords = vec(1307.6154, 4215.3540, 30.7635, 175.7250),
                boats = {
                    {
                        model = 'dinghy',
                        label = 'Dinghy',
                        rentPrice = 500,
                    },
                    {
                        model = 'toro',
                        label = 'Toro',
                        rentPrice = 1000,
                    },
                    {
                        model = 'marquis',
                        label = 'Marquis',
                        rentPrice = 1500,
                    },
                    {
                        model = 'speeder',
                        label = 'Speeder',
                        rentPrice = 1200,
                    },
                    {
                        model = 'suntrap',
                        label = 'Suntrap',
                        rentPrice = 800,
                    }
                }
            },
        }
    },

    BoatRefundRate = 0.5, -- How much of the rent price is refunded on return (0.5 = 50%)

    -- ========================================================================================
    -- DIVING & TREASURE
    -- Diving and what treasure chests give.
    -- ========================================================================================

    Diving = {
        Enabled = true,
        OxygenTime = 300, -- 5 minutes of oxygen
        OutOfAirGrace = 15, -- seconds of breath left to swim up once the tank is empty
        SuitModel = "p_diving_suit_01", -- Placeholder or cloth ID
        Components = {
            Male = { component = 8, drawable = 123, texture = 0 },
            Female = { component = 8, drawable = 123, texture = 0 }
        },
        Items = {
            { id = "antique_coin", label = "Antique Coin", chance = 40 },
            { id = "gold_bar", label = "Gold Bar", chance = 10 },
            { id = "rusty_anchor", label = "Rusty Anchor", chance = 30 },
            { id = "pearl", label = "Pearl", chance = 20 },
        },
        PropModels = {
            "prop_skid_box_03",
        }
    },

    TreasureRewards = {
        { id = "gold_bar", count = 1, chance = 10 },
        { id = "antique_coin", count = 5, chance = 30 },
        { id = "pearl", count = 2, chance = 20 },
        { id = "money", count = 5000, chance = 40, type = "money" },
    },

    -- ========================================================================================
    -- ADMIN
    -- Zone creator command and who may use it.
    -- ========================================================================================

    ZoneCreatorMenu = {
        command     = 'zonecreator', -- the chat command, without the /
        active      = true, -- false = the command does not exist
        keybind     = '', -- optional key, '' = none
        suggestion  = 'Open Zone Creator Menu',
        permissions = {'god', 'admin'} -- who may use it (see README: Zone Creator)
    },
}

Levels = {
    [1] = { exp = 0, rewards = {} },
    [2] = { exp = 250, rewards = { { type = "money", amount = 1000 } } },
    [3] = { exp = 500, rewards = { { type = "money", amount = 1500 } } },
    [4] = { exp = 1000, rewards = { { type = "money", amount = 2000 } } },
    [5] = { exp = 2000, rewards = { { type = "money", amount = 5000 }, { type = "item", id = "shrimp", count = 5 } } },
    [6] = { exp = 3500, rewards = { { type = "money", amount = 3000 } } },
    [7] = { exp = 5000, rewards = { { type = "money", amount = 3500 } } },
    [8] = { exp = 7000, rewards = { { type = "money", amount = 4000 } } },
    [9] = { exp = 9500, rewards = { { type = "money", amount = 4500 } } },
    [10] = { exp = 12500, rewards = { { type = "money", amount = 10000 }, { type = "item", id = "lure", count = 5 } } },
    [11] = { exp = 16000, rewards = { { type = "money", amount = 6000 } } },
    [12] = { exp = 20000, rewards = { { type = "money", amount = 7000 } } },
    [13] = { exp = 25000, rewards = { { type = "money", amount = 8000 } } },
    [14] = { exp = 31000, rewards = { { type = "money", amount = 9000 } } },
    [15] = { exp = 38000, rewards = { { type = "money", amount = 15000 }, { type = "item", id = "rod_body", count = 1 } } },
    [16] = { exp = 46000, rewards = { { type = "money", amount = 11000 } } },
    [17] = { exp = 55000, rewards = { { type = "money", amount = 12000 } } },
    [18] = { exp = 65000, rewards = { { type = "money", amount = 13000 } } },
    [19] = { exp = 76000, rewards = { { type = "money", amount = 14000 } } },
    [20] = { exp = 88000, rewards = { { type = "money", amount = 25000 }, { type = "item", id = "fishing_line", count = 1 } } },
    [21] = { exp = 101000, rewards = { { type = "money", amount = 16000 } } },
    [22] = { exp = 115000, rewards = { { type = "money", amount = 17000 } } },
    [23] = { exp = 130000, rewards = { { type = "money", amount = 18000 } } },
    [24] = { exp = 146000, rewards = { { type = "money", amount = 19000 } } },
    [25] = { exp = 163000, rewards = { { type = "money", amount = 50000 }, { type = "item", id = "fishing_hook", count = 1 } } },
    [26] = { exp = 181000, rewards = { { type = "money", amount = 22000 } } },
    [27] = { exp = 200000, rewards = { { type = "money", amount = 24000 } } },
    [28] = { exp = 220000, rewards = { { type = "money", amount = 26000 } } },
    [29] = { exp = 241000, rewards = { { type = "money", amount = 28000 } } },
    [30] = { exp = 263000, rewards = { { type = "money", amount = 75000 }, { type = "item", id = "gold_bar", count = 1 } } },
    [31] = { exp = 286000, rewards = { { type = "money", amount = 35000 } } },
    [32] = { exp = 310000, rewards = { { type = "money", amount = 38000 } } },
    [33] = { exp = 335000, rewards = { { type = "money", amount = 41000 } } },
    [34] = { exp = 361000, rewards = { { type = "money", amount = 44000 } } },
    [35] = { exp = 388000, rewards = { { type = "money", amount = 100000 }, { type = "item", id = "treasure_chest", count = 1 } } },
    [36] = { exp = 416000, rewards = { { type = "money", amount = 50000 } } },
    [37] = { exp = 445000, rewards = { { type = "money", amount = 55000 } } },
    [38] = { exp = 475000, rewards = { { type = "money", amount = 60000 } } },
    [39] = { exp = 506000, rewards = { { type = "money", amount = 65000 } } },
    [40] = { exp = 538000, rewards = { { type = "money", amount = 150000 }, { type = "item", id = "fish_shark", count = 1 } } },
    [41] = { exp = 571000, rewards = { { type = "money", amount = 80000 } } },
    [42] = { exp = 605000, rewards = { { type = "money", amount = 85000 } } },
    [43] = { exp = 640000, rewards = { { type = "money", amount = 90000 } } },
    [44] = { exp = 676000, rewards = { { type = "money", amount = 95000 } } },
    [45] = { exp = 713000, rewards = { { type = "money", amount = 200000 } } },
    [46] = { exp = 751000, rewards = { { type = "money", amount = 110000 } } },
    [47] = { exp = 790000, rewards = { { type = "money", amount = 120000 } } },
    [48] = { exp = 830000, rewards = { { type = "money", amount = 130000 } } },
    [49] = { exp = 871000, rewards = { { type = "money", amount = 140000 } } },
    [50] = { exp = 913000, rewards = { { type = "money", amount = 500000 } } },
}