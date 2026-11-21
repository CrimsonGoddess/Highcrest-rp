Config = {}

Config.Debug = false

-- 'en' or 'tr' (locales/<lang>.json + locales/ui/*.<lang>.json). Add a language by copying the files.
Config.Language = 'en'

Config.Currency = { symbol = '$', locale = 'en-US', position = 'before' }

-- Money account used for wagers, bets, tips, passes, shop and class fees ('cash' or 'bank').
Config.MoneyAccount = 'cash'
-- Account that receives tournament prizes and gallery sales.
Config.PayoutAccount = 'bank'

-- Turn whole modules off. Stations of a disabled module are not spawned.
Config.Modules = {
    fitness = true,      -- gym stations, push-ups / sit-ups anywhere, showers
    routes = true,       -- jogging / swimming / cycling routes and Run Club
    armwrestle = true,
    streetball = true,
    boxing = true,
    tennis = true,
    pingpong = true,     -- table tennis
    volleyball = true,
    lastcard = true,     -- Last Card (shedding card game at a card table)
    tycoon = true,       -- LS Tycoon (property board game at a game table)
    chess = true,
    checkers = true,
    batak = true,        -- Batak (4-player trick taking with bidding)
    pisti = true,        -- Pişti
    blackjack = true,    -- Blackjack against the house (chips from the stake)
    betting = true,      -- spectator betting on arm wrestling and boxing
    wagers = true,       -- stakes between players
    busking = true,
    painting = true,
    coaching = true,     -- certificates, classes, spotting
    tournaments = true,
    venues = true,       -- owned gyms: passes, shop, society income
}

Config.UI = {
    accent = '#69ffec',
    reducedMotion = false,
    sounds = false,          -- UI / game sound effects (busking music is separate)
}

Config.Commands = {
    app = 'lifestyle',       -- opens the app
    admin = 'lsadmin',       -- admin panel
    pushups = 'pushups',
    situps = 'situps',
    warmup = 'warmup',
    meditate = 'meditate',
    flex = 'flex',
    cancel = 'lscancel',     -- leave the current activity (same as X)
}

-- Default keys (players can rebind them in FiveM key settings).
Config.Keys = {
    app = '',                -- e.g. 'F7'; empty = no default key
    accept = 'Y',            -- accept an invite
    decline = 'N',           -- decline an invite
}

-- Item that opens the app when used (nil = command / key only).
Config.AppItem = 'fitness_watch'

-- Who can use the admin panel: framework permission levels (qb: 'god'/'admin'/'mod', esx groups),
-- then the ACE fallback.
Config.Admin = {
    levels = { 'god', 'admin' },
    ace = 'aty_lifestyle.admin',
}

Config.Interaction = {
    distance = 2.0,          -- target distance for stations
    streamDistance = 70.0,   -- station props spawn inside this radius
    playerMenuDistance = 3.0,
    targetHeight = 0.25,     -- ox_target circle above the station floor (a type can set targetZ)
    blips = true,            -- venue blips
}

Config.Security = {
    -- { max requests, per window ms }
    rate = {
        session = { 12, 10000 },
        report = { 80, 10000 },
        match = { 12, 10000 },
        bet = { 8, 10000 },
        tip = { 6, 10000 },
        app = { 40, 10000 },
        admin = { 80, 10000 },
        tablegame = { 40, 10000 },
        art = { 6, 60000 },
        social = { 10, 10000 },
        debug = { 60, 10000 },
        rally = { 40, 10000 },     -- tennis / table tennis hits and serves
    },
    logSuspicious = true,
    serverSlack = 2.5,       -- extra metres allowed between the player and a station
}

-- Ledger rows older than this are pruned.
Config.LedgerRetentionDays = 60
