-- aty_arcade configuration (spec section 4.1). Framework-agnostic: aty_lib detects the
-- framework, inventory, target and SQL driver, so there is NO Config.Framework switch.
-- Other config files: config_machines / config_claw / config_games / config_prizes / config_world.
Config = Config or {}

Config.General = {
    Language        = 'en',     -- string: 'en' | 'tr'. locales/loader.lua selects it, 'en' is the fallback.
    DevMode         = true,     -- boolean: true registers the client/dev + server/dev commands. false in releases.
    VersionCheck    = true,     -- boolean
}

Config.Admin = {
    Levels  = { 'admin', 'god' }, -- string[]: Modules.HasPermission levels (qb permission / esx group)
    Ace     = 'aty_arcade.admin', -- string: IsPlayerAceAllowed fallback when HasPermission returns nil
}

Config.Economy = {
    OwnerShare      = 0.70,     -- number 0..1: share of the play fee that goes to the owner of a player-owned machine (rest = sink)
    VenueShare      = 0.70,     -- number 0..1: society/venue share on a venue machine
    MaxEarnings     = 250000,   -- integer: cap on what a machine till can hold (play stays open past it, the excess is a sink)
    RefundOnServerVoid = true,  -- boolean: refund the fee of an unresolved session voided by a server restart/crash
    RefundOnDisconnect = false, -- boolean: refund the fee of an unresolved session voided by the player disconnecting
}

Config.Currency = {
    Tokens = {
        Enabled = true,         -- boolean: play with tokens
        Mode    = 'item',       -- 'wallet' (DB wallet) | 'item' (inventory item: bought at the kiosk, spent on the games; a player's
                                -- old wallet tokens move into the inventory the first time the wallet is read)
        Item    = 'arcade_token', -- string: item name when Mode = 'item'
        Label   = 'Token',
        MaxBalance = 1000000,   -- integer: wallet cap for tokens (overflow protection, same role as Tickets.MaxBalance)
    },
    Tickets = {
        Mode    = 'item',       -- 'wallet' | 'item' (an inventory item: won from the games, sold at the prize counter; a player's old
                                -- wallet tickets move into the inventory the first time the wallet is read)
        Item    = 'arcade_ticket',
        Label   = 'Ticket',
        MaxBalance = 1000000,   -- integer: wallet cap (overflow protection)
    },
    AllowCash = false,          -- boolean: allow paying the machine fee directly in cash (off: the games are played with tokens)
    AllowBank = false,          -- boolean
    DefaultMethod = 'token',    -- 'token' | 'cash' | 'bank'
}

Config.Stream = {
    SpawnDistance   = 60.0,     -- number m: cabinet (main body) spawn
    DespawnDistance = 70.0,     -- number m: hysteresis
    DetailDistance  = 25.0,     -- number m: moving parts + plush pile + spectating
    GridCell        = 50.0,     -- number m: client spatial grid cell
    TickMs          = 1000,     -- integer: distance loop period
}

Config.Interaction = {
    UseDistance     = 1.6,      -- number m: target/E range (client)
    ServerMaxDistance = 3.0,    -- number m: server-side distance validation (player <-> machine coords)
    Key             = 'E',      -- string: DrawText3D + key when there is no target script
    Icon            = 'fas fa-gamepad',
}

Config.Security = {
    EventRateLimitMs = 150,     -- integer: general event rate limit
    InputRateHz      = 20,      -- integer: max frequency of session input events
    PlayCooldownMs   = 1500,    -- integer: wait before the same player may open a new session
    SessionIdleSec   = 45,      -- integer: session timeout when no input arrives
    SessionMaxSec    = 300,     -- integer: absolute session length cap
    ViolationKick    = 0,       -- integer: 0 = off; DropPlayer after N violations
    ViolationWindowSec = 300,
    LogViolations    = true,
}

Config.Net = {
    Mode        = 'replica',    -- 'replica' (default, 0 netobj) | 'networked' (experimental, spec 17)
    SnapshotHz  = 10,           -- integer: gantry/puck snapshot frequency sent to spectators
    WatchRadius = 25.0,         -- number m: spectator registration radius (server validates)
}

Config.Placement = {
    Enabled         = true,     -- boolean: player placement through a kit item
    MaxPerPlayer    = 5,        -- integer: placed machines per identifier
    MinSpacing      = 1.2,      -- number m: minimum distance between two machines
    MaxFromPlayer   = 6.0,      -- number m: placement point may be at most this far from the player (anti-teleport)
    AllowedBuckets  = { 0 },    -- integer[]: routing bucket allow-list (house instances are a separate decision, spec 17)
    NoPlaceZones    = {},       -- { { coords = vector3, radius = number } }
    RotateStep      = 5.0,      -- number degrees
    ReturnKitOnPickup = true,   -- boolean
}

Config.Creator = {
    Command         = 'arcadecreator', -- string: admin creator command
    AdoptCommand    = 'arcadeadopt',   -- string: admin: the aimed map prop (MLO / Gabz cabinet) becomes a machine, `/arcadeadopt [type]`
    MaxDistance     = 15.0,            -- number m: an admin's ghost (machine / venue point) goes where they look, up to this far
}

-- Venues: arcade halls an admin draws with /arcadecreator (a centre + a radius). A machine without a player owner belongs to the venue
-- it stands in: Config.Economy.VenueShare of its play fees goes to the venue's society account, and the on-duty staff of the venue's
-- job (grade >= its minimum) can manage it (price, plush restock).
Config.Venues = {
    DefaultRadius   = 30.0,     -- number m: a new venue's radius
    MaxRadius       = 150.0,    -- number m
    Blip            = { Sprite = 739, Colour = 27, Scale = 0.8 }, -- the map blip of a venue (739 radar_arcade, 27 bright purple); a venue can turn it off
}

-- Businesses: a venue an admin puts up for sale (creator: a price) is bought by a player at its office (the venue's centre), who then
-- runs it from the business panel there: its till (the venue machines' share of every play fee and its kiosks' token sales), machines
-- bought from the catalog with the till and placed inside it, staff, the prize counter's stock (a bought venue's counter gives only
-- what was stocked), selling back to the system or handing it to another player. A venue without a price stays a society venue.
Config.Business = {
    Enabled         = true,
    MaxPerPlayer    = 1,        -- integer: venues one player may own
    FeeShare        = 0.70,     -- number 0..1: of a play fee on an owned venue's machine, into its till (the rest is a sink)
    KioskShare      = 1.00,     -- number 0..1: of a token sale at an owned venue's kiosk, into its till
    ShopShare       = 0.30,     -- number 0..1: of a food / drink shop sale at an owned venue, into its till (the goods are free and
                                -- unlimited, so the owner earns the margin; at 1.00 an owner would eat and drink for free)
    SellBack        = 0.60,     -- number 0..1: selling the venue back: this much of what it cost (the venue + the machines bought)
    MachineSellBack = 0.50,     -- number 0..1: a machine taken out of the venue: this much of its price back into the till
    MaxMachines     = 40,       -- integer: machines a venue may hold (bought ones)
    MaxStaff        = 10,       -- integer
    MaxStockPerItem = 500,      -- integer: prize stock of one item
    OfficeRadius    = 1.6,      -- number m: the office point's reach (the venue's centre)
    OfferTimeoutSec = 60,       -- integer: a hand-over offer waits this long for the other player's answer
    -- machine catalog (bank money, paid from the till): a type's price, or Default; types left out of Types cannot be bought
    MachinePrice    = { Default = 15000, claw = 25000, cabinet = 12000, pool = 18000, photobooth = 20000, airhockey = 22000, kiosk = 6000 },
    Types           = { 'claw', 'cabinet', 'basketball', 'airhockey', 'whackamole', 'strength', 'punch', 'kicker', 'arm', 'roller', 'chaser',
                        'wheel', 'react', 'love', 'fortune', 'gacha', 'pusher', 'splash', 'stall', 'pool', 'photobooth', 'jukebox',
                        'kiosk' }, -- (the prize counter is gone: tickets are redeemed at the plush stand points)
    -- what each role may do (the owner may do everything)
    Roles           = {
        manager = { machines = true, settings = true, stock = true, deposit = true, staff = true, withdraw = false },
        staff   = { machines = false, settings = true, stock = true, deposit = true, staff = false, withdraw = false },
    },
    -- the points an admin places in a venue (creator, with a preview): each with a prop from its list or none, an attendant ped
    -- from its list or none. office = the business panel (none placed: the venue's centre), stash = the venue's storage (staff
    -- with `stock`), plush = sells the venue's prize stock for money at the owner's prices (into the till), shop = the
    -- inventory's own shop with one of Shops below (aty_lib's shop bridge)
    Points          = {
        MaxPerVenue  = 24,          -- integer
        Reach        = 1.8,         -- number m: a player this close to a point uses it (E)
        DrawDistance = 60.0,        -- number m: props / peds of the points are spawned (locally) inside this
        PedBehind    = vector3(0.0, 0.75, 0.0), -- the ped's offset from its prop (prop space), turned 180 to face the customer
        Kinds        = {
            office = { max = 2, props = { 'prop_laptop_01a', 'prop_monitor_01a' }, peds = {} },
            stash  = { max = 4, props = { 'p_cs_locker_01', 'prop_ld_int_safe_01', 'prop_box_wood02a', 'prop_mb_crate_01a' }, peds = {},
                       slots = 50, weight = 200000 },
            plush  = { max = 4, props = { 'prop_ff_counter_01', 'v_ret_ml_tablea' }, peds = { 's_f_y_shop_mid', 'mp_m_shopkeep_01', 'a_f_y_hipster_02' } },
            shop   = { max = 8, props = { 'prop_vend_soda_01', 'prop_vend_snak_01', 'prop_vend_coffe_01', 'prop_hotdogstand_01', 'prop_burgerstand_01',
                                          'prop_juicestand', 'prop_ff_counter_01' },
                       peds = { 'mp_m_shopkeep_01', 's_f_y_shop_low', 's_m_m_linecook', 's_f_y_clubbar_01', 's_m_y_clubbar_01' } },
            -- the plush supply run (Cargo below): where the van stands (near the venue: within its radius + `range`) and the supplier's
            -- yard the boxes are picked up from (anywhere in the city)
            garage   = { max = 1, props = {}, peds = {}, range = 80.0 },
            supplier = { max = 1, props = { 'prop_boxpile_07d', 'prop_boxpile_06a', 'prop_boxpile_02b' },
                         peds = { 's_m_y_dockwork_01', 's_m_m_dockwork_01', 's_m_y_construct_01' }, anywhere = true },
        },
    },
    -- the plush supply run: stock is ordered from the panel (the till pays the goods), a van comes out at the venue's garage point (a
    -- deposit from the player, back when the van is returned there), the boxes are carried from the supplier point into the van and
    -- from the van to the venue's stash point (none: its office / centre); the last box puts the plushes on the shelf
    -- running costs of a bought venue, taken from the till every period (server/bills.lua). Off: no bills, the power is always on.
    Bills           = {
        Enabled     = true,         -- boolean
        PeriodMin   = 60,           -- integer: real minutes a bill covers (the panel counts down to the next one)
        -- electricity: Base always; PerMachine x machines and Lights only for the share of the period the power was on (the office
        -- switch); PerPlay x every play in the venue
        Electricity = { Base = 150, PerMachine = 45, Lights = 120, PerPlay = 2 },
        Water       = { Base = 60, PerShop = 40, PerPlay = 1 },   -- PerShop: every food / drink shop and plush stand point
        Maintenance = { PerMachine = 20 },                        -- upkeep of every machine on the floor
        Services    = { Base = 120 },                             -- internet, cleaning, waste: flat
        CutOffAfter = 3,            -- integer: this many unpaid bills cut the power (no machine plays) until they are paid; 0 = never
        History     = 12,           -- integer: bills kept for the panel
        -- power off, for whoever stands inside the venue's interior: its rooms take this timecycle (a dim hall) and the machines'
        -- separate lamp / LED props go dark. The machines' own sign glow (baked into their models) stays, dimmed by the room.
        DarkAlpha     = 160,        -- integer 0..255: how dark the see-through black layer over the view is
        DarkTimecycle = '',         -- string: an extra timecycle modifier name (refs/timecycle) on top, '' = none
    },
    Cargo           = {
        Enabled     = true,
        Vehicle     = 'speedo',      -- string: the van (a vanilla model)
        Deposit     = 2500,          -- integer: the van's deposit (bank, else cash), back when it is returned to the garage point
        Capacity    = 50,            -- integer: plushes per order, any mix of the prize counter's plushes (the van's room)
        BoxSize     = 10,            -- integer: plushes per box carried (an order of 23 is 3 boxes)
        UnitCost    = { Default = 40 },  -- integer per plush (an item name -> its own): the goods, paid from the till
        TimeoutMin  = 30,            -- integer: an order not finished by then is called off (the van goes, the deposit is kept)
        Reach       = 2.5,           -- number m: at the supplier / the drop point
        VanReach    = 4.0,           -- number m: at the van (its back)
        BoxModel    = 'hei_prop_heist_box',
        CarryDict   = 'anim@heists@box_carry@',
        CarryClip   = 'idle',
    },
    MaxPlushPrice   = 100000,       -- integer: the highest price an owner may put on a plush at the stand
    -- the food / drink shops a `shop` point can sell (unlimited stock, the inventory's own prices and checkout). The items must exist in
    -- the server's inventory.
    Shops           = {
        snacks = { label = 'Snacks', items = { { name = 'sandwich', price = 8 }, { name = 'tosti', price = 6 }, { name = 'donut', price = 4 },
                                              { name = 'twerks_candy', price = 3 }, { name = 'snikkel_candy', price = 3 } } },
        drinks = { label = 'Drinks', items = { { name = 'water_bottle', price = 3 }, { name = 'kurkakola', price = 4 }, { name = 'sprunk', price = 4 },
                                              { name = 'coffee', price = 5 } } },
        grill  = { label = 'Grill', items = { { name = 'burger', price = 10 }, { name = 'hotdog', price = 7 }, { name = 'cola', price = 4 } } },
    },
}

Config.Ui = {
    Scale           = 1.0,      -- number: NUI scale (1080p base)
    ItemImageUrl    = '',       -- string: '%s' = item name; empty = install/images icons (ui/assets/items)
    ShowControlsHint= true,
}

Config.Dui = {                  -- Phase 3
    Enabled         = true,
    Distance        = 10.0,     -- number m: live DUI only within this distance
    Pool            = 3,        -- integer: max concurrent live DUIs (the nearest cabinets; each page is a browser tab: memory / CPU)
    Width           = 512,      -- integer: a large texture risks a crash (reference B.7) -> above 512 is not recommended
    Height          = 512,
}

Config.Leaderboard = {
    Enabled         = true,
    Periods         = { 'daily', 'weekly', 'all' }, -- the tabs, in this order; the first one opens
    TopN            = 10,       -- integer: rows per board
    CacheSec        = 60,       -- integer s: the server answers the top rows from memory this long (a new top score refreshes it)
    Command         = 'arcadetop', -- string: opens the boards anywhere; '' = only from a machine's "Leaderboard" option
    -- One board per machine type (a screen cabinet: per game), in the order of the tabs. unit: board_unit_<unit> in the locale. sum = a total of the rounds
    -- (wins, prizes) instead of the best round. The score of a round is the type's server `boardScore(outcome)`.
    Boards          = {
        { type = 'whackamole', unit = 'hits' },
        { type = 'basketball', unit = 'points' },
        { type = 'strength',   unit = 'power' },
        { type = 'punch',      unit = 'points' },
        { type = 'react',      unit = 'points' },
        { type = 'kicker',     unit = 'kmh' },
        { type = 'arm',        unit = 'wins' },
        { type = 'roller',     unit = 'points' },
        { type = 'stall', game = 'rings',    unit = 'points' }, -- the carnival stall: one board per bay
        { type = 'stall', game = 'balloons', unit = 'points' },
        { type = 'stall', game = 'bottles',  unit = 'points' },
        { type = 'coinpusher', unit = 'coins' },
        { type = 'airhockey',  unit = 'wins',   sum = true },
        { type = 'pool',       unit = 'wins',   sum = true },
        { type = 'claw',       unit = 'prizes', sum = true },
        { type = 'cabinet', game = 'serpent', unit = 'points' }, -- a screen cabinet: one board per game
        { type = 'cabinet', game = 'leap',    unit = 'points' },
        { type = 'cabinet', game = 'bricks',  unit = 'points' },
        { type = 'cabinet', game = 'stack',   unit = 'points' },
        { type = 'cabinet', game = 'memory',  unit = 'points' },
        { type = 'cabinet', game = 'highway', unit = 'points' },
        { type = 'cabinet', game = 'cavern',  unit = 'points' },
        { type = 'cabinet', game = 'nova',    unit = 'points' },
        { type = 'cabinet', game = 'guard',   unit = 'points' },
        { type = 'cabinet', game = 'blaster', unit = 'points' },
        { type = 'dance',   game = 'steprush', unit = 'points' }, -- the dance machine (its run is a cabinet run: one board per game)
    },
}

Config.Betting = {
    Enabled         = false,    -- boolean: Tebex policy unclear (research 6) -> off by default
    Currency        = 'token',  -- 'token' only (no cash betting)
    MinStake        = 5, MaxStake = 100,
    HouseCut        = 0.10,
    Games           = { 'airhockey', 'cabinet' },
}
