--[[
    Venues group stations. A venue with `owner` is a business: non-members need a pass (unless they work
    there), passes and shop sales go to the society account, and the boss sets prices in the app.

    `stations` are seeded into the database ONCE (first start, or after `/lsadmin` -> reseed). After that,
    the database is the source of truth: move, add or remove stations in game with /lsadmin.
    The default positions are a starter layout on the vanilla map; props are placed on the ground by
    the client. Walk the venues once after installing and adjust anything that sits wrong.
]]
Config.SeedStations = true

-- Venue shop: the boss's item price can't go below minPriceShare x the config price (no free items to resell);
-- buyers must be inside the venue (its radius + buyMargin metres).
Config.VenueShop = { minPriceShare = 0.5, buyMargin = 15.0 }

Config.Venues = {
    muscle_beach = {
        label = 'Muscle Beach',
        coords = vector3(-1201.0, -1567.0, 4.6),
        radius = 45.0,
        blip = { sprite = 311, colour = 2, scale = 0.8 },
        public = true,
        stations = {
            -- on the map's own equipment (spawnProp = false): bench racks and floor barbells
            { type = 'bench', coords = vector4(-1198.06, -1568.32, 4.36, 125.0), data = { spawnProp = false } },
            { type = 'bench', coords = vector4(-1201.32, -1574.97, 4.35, 35.0), data = { spawnProp = false } },
            { type = 'bench', coords = vector4(-1200.58, -1562.08, 4.36, 305.0), data = { spawnProp = false } },
            { type = 'bench', coords = vector4(-1207.16, -1560.77, 4.37, 35.0), data = { spawnProp = false } },
            { type = 'curls', coords = vector4(-1202.78, -1567.69, 4.36, 190.0), data = { spawnProp = false } },
            { type = 'curls', coords = vector4(-1202.94, -1574.83, 4.36, 307.5), data = { spawnProp = false } },
            { type = 'curls', coords = vector4(-1197.48, -1566.02, 4.36, 307.5), data = { spawnProp = false } },
            { type = 'curls', coords = vector4(-1207.27, -1558.85, 4.36, 320.0), data = { spawnProp = false } },
            { type = 'bag', coords = vector4(-1207.0, -1570.2, 4.6, 35.0) },
            { type = 'bag', coords = vector4(-1208.8, -1572.8, 4.6, 35.0) },
            { type = 'yoga', coords = vector4(-1215.2, -1573.4, 4.4, 125.0) },
            { type = 'yoga', coords = vector4(-1217.2, -1575.6, 4.4, 125.0) },
            { type = 'yoga', coords = vector4(-1219.2, -1577.8, 4.4, 125.0) },
            { type = 'armwrestle', coords = vector4(-1193.2, -1575.2, 4.6, 35.0) },
            { type = 'ring', coords = vector4(-1226.0, -1586.0, 4.2, 35.0), data = { radius = 3.6 } },
            { type = 'route', coords = vector4(-1210.0, -1580.0, 4.5, 305.0), data = { route = 'vespucci_jog' } },
            { type = 'hof', coords = vector4(-1199.6, -1574.4, 4.6, 35.0) },
        },
    },
    boardwalk = {
        label = 'Vespucci Boardwalk',
        coords = vector3(-1265.0, -1525.0, 4.3),
        radius = 35.0,
        blip = { sprite = 72, colour = 27, scale = 0.7 },
        public = true,
        stations = {
            { type = 'easel', coords = vector4(-1262.4, -1531.0, 4.3, 125.0) },
            { type = 'easel', coords = vector4(-1264.9, -1527.6, 4.3, 125.0) },
            { type = 'gallery', coords = vector4(-1269.0, -1522.0, 4.3, 125.0) },
            { type = 'busk', coords = vector4(-1258.2, -1536.2, 4.3, 125.0) },
        },
    },
    legion = {
        label = 'Legion Square',
        coords = vector3(188.5, -945.5, 30.1),
        radius = 40.0,
        public = true,
        stations = {
            { type = 'busk', coords = vector4(188.5, -945.5, 30.1, 160.0) },
        },
    },
    pier = {
        label = 'Del Perro Pier',
        coords = vector3(-1637.0, -1064.0, 13.2),
        radius = 40.0,
        public = true,
        stations = {
            { type = 'busk', coords = vector4(-1637.0, -1064.0, 13.2, 50.0) },
            { type = 'easel', coords = vector4(-1632.5, -1069.5, 13.2, 140.0) },
        },
    },

    -- Owned gym: non-members need a pass (staff of the `gym` job are free), passes and shop sales go to the
    -- `gym` society, the boss (grade 3) sets prices in the app. Its stations carry venue = 'iron_gym'.
    iron_gym = {
        label = 'Iron Gym',
        -- interior: the free Moreo "Los Santos Gym" MLO (resources/[standalone]/moreo_gym, gta5-mods.com)
        coords = vector3(-453.7, -10.87, 48.93),
        radius = 22.0,
        blip = { sprite = 311, colour = 1, scale = 0.8 },
        public = false,
        owner = { job = 'gym', bossGrade = 3, society = 'gym' },
        passes = { day = 150, week = 750 },
        shop = { protein_shake = 60, energy_drink = 40, sports_drink = 30, muscle_balm = 120 },
        classes = true,
        exams = true,
        stations = {},
    },
}

-- Venue where certificate exams are taken when no owned venue offers them.
Config.ExamVenue = 'muscle_beach'
