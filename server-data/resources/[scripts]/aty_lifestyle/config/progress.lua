-- Body stats (0-100). `start` is a new character's value. `gta` is the GTA stat written on the client.
Config.Stats = {
    strength = { start = 15, icon = 'strength', gta = 'MP0_STRENGTH' },
    stamina = { start = 15, icon = 'stamina', gta = 'MP0_STAMINA' },
    lung = { start = 15, icon = 'lung', gta = 'MP0_LUNG_CAPACITY' },
    mind = { start = 20, icon = 'mind' },
}
Config.StatOrder = { 'strength', 'stamina', 'lung', 'mind' }

-- Hobby skills (0-100).
Config.Skills = {
    basketball = { start = 0, icon = 'ball' },
    boxing = { start = 0, icon = 'glove' },
    music = { start = 0, icon = 'guitar' },
    art = { start = 0, icon = 'brush' },
}
Config.SkillOrder = { 'basketball', 'boxing', 'music', 'art' }

-- Tier thresholds for skills and stats (Rookie, Amateur, Semi-pro, Pro, Legend).
Config.Tiers = { 0, 20, 40, 60, 80 }

Config.Progress = {
    max = 100,
    -- gain x (1 - value / curve): the higher you are, the slower you grow
    curve = 112,
    -- most a stat / skill can grow in one real day (server date)
    dailyCap = { strength = 4.0, stamina = 4.0, lung = 4.0, mind = 4.0 },
    skillDailyCap = 6.0,
    decay = {
        enabled = true,
        graceHours = 48,     -- no loss while you trained within this window
        perDay = 1.0,        -- points lost per day after the grace window
        floorShare = 0.5,    -- never below this share of your peak ("muscle memory")
    },
    energy = {
        max = 100,
        regenPerMinute = 0.35,   -- ~4.8 h from empty to full
        exhaustedBelow = 15,     -- below this: half gains, higher strain risk
        exhaustedMult = 0.5,
    },
    soreness = {
        decayPerMinute = 0.8,
        walkAbove = 65,          -- sore walk style after a session above this
        walkMinutes = 6,
    },
    strain = {
        enabled = true,
        chance = 0.10,           -- per heavy set while exhausted or very sore
        sorenessAbove = 80,
        minutes = 20,            -- heals by itself after this; muscle balm or a medic cures it at once
        blocksTraining = true,
    },
    sweat = { minutes = 12 },
}

Config.Effects = {
    gtaStats = true,                                   -- write MP0_* stats (sprint / melee / lung game logic)
    melee = { enabled = true, maxBonus = 0.20 },       -- Strength 100 -> x1.20 melee damage
    underwater = { enabled = true, min = 10.0, max = 45.0 },   -- seconds under water by Lung capacity
    maxStamina = { enabled = false, min = 100.0, max = 125.0 }, -- SetPlayerMaxStamina by Stamina (off by default)
    sprint = { enabled = false, max = 1.08 },          -- sprint multiplier by Stamina; anticheats may flag it
    stressRelief = { enabled = true, everyMinutes = 10, maxPoints = 4 },  -- Mind 100 -> -4 stress every 10 min
    steadiness = { maxBonus = 0.35 },                  -- Mind + skill widen zones / reduce sway up to 35 %
}

-- Needs change per finished set / match (framework 0-100 scale, through aty_lib AddPlayerNeeds).
Config.Needs = {
    train = { hunger = -2, thirst = -4, stress = -2 },
    yoga = { thirst = -1, stress = -8 },
    route = { hunger = -3, thirst = -6, stress = -3 },
    match = { thirst = -2, stress = -3 },
    shower = { stress = -4 },
    warmup = { thirst = -1, stress = -2 },
    meditate = { stress = -12 },
}

-- Temporary buffs.
Config.Buffs = {
    protein = { minutes = 20, mult = 1.3, stats = { 'strength' } },   -- +30 % strength gains
    fresh = { minutes = 10, mult = 1.1, stats = { 'mind' } },         -- after a shower
    warm = { minutes = 15, mult = 1.05, stats = { 'strength', 'stamina' }, strainMult = 0.35 },   -- after a warm-up: heavy sets strain far less
    focus = { minutes = 15, mult = 1.15, stats = { 'mind', 'lung' } },   -- after meditating
}
