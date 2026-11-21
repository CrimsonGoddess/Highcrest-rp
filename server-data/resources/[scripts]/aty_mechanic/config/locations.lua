-- Workshops. Coordinates are placeholders around the Burton customs shop: check them in game.
--   mode 'self'   : only self-service through the NPC
--   mode 'job'    : only mechanics, who send quotes the customer pays
--   mode 'hybrid' : mechanic quotes always; self-service follows Config.SelfService
Config.Locations = {
    {
        id     = 'burton',
        label  = 'Customs · Burton',
        coords = vector3(-337.4, -136.9, 39.0),
        radius = 25.0,
        blip   = true,
        mode   = 'hybrid',
        job    = 'lsc_mech', -- Highcrest's mechanic job
        minGrade = 0,
        requireDuty = true,
        society = 'lsc_mech',      -- shop account the income goes to; nil = income is only logged
        level  = 2,                -- shop level used by self-service level locks
        priceMultiplier = 1.0,
        categories = nil,          -- nil = all categories | list of category ids
        excludeCategories = {},
        bays = {
            { id = 'b1', coords = vector3(-338.5, -136.5, 38.9), heading = 70.0, radius = 3.0, lift = true },   -- lift: Config.Lift
        },
        npc = { coords = vector4(-339.9, -138.6, 39.0, 326.0) },   -- between the bench and the bay, facing the car
        npcIgnoresDuty = false,    -- true: this shop's NPC keeps working even while mechanics are on duty
        -- parts workflow (placeholders: check in game)
        shelf    = vector3(-345.3, -131.2, 39.0),          -- parts shelf: take / put parts, drop delivery boxes
        terminal = vector3(-342.9, -133.6, 39.0),          -- supply orders (paid from the society account)
        bench    = vector3(-341.8909, -140.3882, 39.0096), -- crafting bench
        delivery = vector4(-359.7388, -125.4310, 38.6959, 340.1519), -- where the supplier's van parks
        -- towing (Config.Tow): where the job vehicles are taken out / returned, and where they appear
        garage      = vector3(-361.5, -118.6, 38.7),       -- placeholder: check it in game
        garageSpawn = vector4(-366.2, -112.4, 38.7, 70.0), -- placeholder: check it in game
    },
}
