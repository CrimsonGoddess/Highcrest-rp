-- Coaching: certificates turn hobbies into a profession.
Config.Coaching = {
    certs = {
        fitness = { label = 'cert_fitness', fee = 2500, requires = { strength = 60, stamina = 60 }, exam = 'bench', pass = 0.8, classes = { 'bench', 'pushups', 'situps' } },
        yoga = { label = 'cert_yoga', fee = 2000, requires = { mind = 60, lung = 40 }, exam = 'yoga', pass = 0.8, classes = { 'yoga' } },
        boxing = { label = 'cert_boxing', fee = 3000, requires = { boxing = 60, strength = 50 }, exam = 'bag', pass = 0.8, classes = { 'bag' } },
    },
    class = {
        maxMembers = 8,
        priceMin = 0, priceMax = 2500,
        radius = 15.0,           -- members must stay this close to the trainer
        joinSeconds = 45,        -- the class can start after anyone joined; joining closes at start
        gainMult = 1.5,          -- members' gains in a class
        energyMult = 0.75,
        venueCut = 0.15,         -- share of fees to the venue society when held in an owned venue
        trainerGains = { mind = 0.25 },
        cooldownMinutes = 5,     -- between two classes of the same trainer
    },
}

-- Tournaments: brackets, prizes, trophies.
Config.Tournaments = {
    games = {
        armwrestle = { modes = { 'duel' } },
        boxing = { modes = { 'bout' } },
        streetball = { modes = { 'horse' } },
    },
    sizes = { 4, 8, 16 },
    maxFee = 10000,
    maxSponsor = 250000,
    split = { 0.7, 0.3 },        -- prize share of 1st and 2nd
    callSeconds = 180,           -- a called player has this long to reach the venue
    venueRadius = 60.0,
    -- who can create tournaments besides admins (job name -> lowest grade); empty = admins only
    organizers = {},
    adminSponsorFree = true,     -- admins create sponsored events without paying
    trophyItem = 'trophy',
    medalItem = 'medal',
}

-- Weekly leaderboard rewards (Monday 00:00 server time).
Config.Weekly = {
    enabled = true,
    rewardTop = 3,
    items = { 'trophy', 'medal', 'medal' },   -- 1st, 2nd, 3rd
    money = { 2500, 1000, 500 },              -- paid to Config.PayoutAccount (0 to disable)
}
