Config = {}

Config.Debug = false -- true: relays client diagnostics to the server console and enables /xmassleigh
Config.Locale = 'en' -- 'tr' | 'en'

-- Who may use the admin panel (/santaadmin). Framework permission levels first
-- (qb-core: 'god'/'admin', ESX: group names), then the ACE below as a fallback.
Config.Admin = {
    Levels = { 'god', 'admin' },
    Ace = 'aty_christmas.admin', -- add_ace group.admin aty_christmas.admin allow
}

Config.Commands = {
    SantaMenu  = 'santa',      -- Santa panel (only for players who were granted the right)
    AdminMenu  = 'santaadmin', -- admin panel
}

-- Default keys (players can rebind them in Settings > Key Bindings > FiveM).
Config.Keys = {
    SantaMenu  = 'F7',
    HoHoHo     = 'H',
    DropGift   = 'G',
    Sleigh     = 'J',       -- summon / dismiss the sleigh
    FlyUp      = 'SPACE',
    FlyDown    = 'LCONTROL',
    FlyBoost   = 'LSHIFT',
    Invisible  = 'K',       -- toggle Santa's invisibility
    Bells      = 'O',       -- toggle the sleigh bells
}

---------------------------------------------------------------------------
-- Santa
---------------------------------------------------------------------------
Config.Santa = {
    -- Vanilla GTA V has no Santa ped. Stream an add-on Santa ped and put its model
    -- name here (e.g. 'santaclaus'). When the model is not in the game files the
    -- freemode ped below is used with the Outfit table.
    Model = 'santaclaus',
    FallbackModel = 'mp_m_freemode_01',
    -- Optional outfit for the fallback freemode ped. Component ids: 1 mask, 3 arms,
    -- 4 legs, 6 shoes, 8 undershirt, 11 torso. Prop ids: 0 hat.
    Outfit = {
        components = {
            -- { id = 11, drawable = 0, texture = 0 },
        },
        props = {
            -- { id = 0, drawable = 0, texture = 0 },
        },
    },
    -- Restore the character after stopping: native snapshot first, then the
    -- clothing script's own reload when one of these is running.
    ReloadSkin = true,
    Invincible = false, -- god mode while Santa
    TransformFx = true, -- particle burst + magic sound when becoming / leaving Santa
    -- Santa can turn invisible: other players stop seeing him (and his sleigh with HideSleigh);
    -- a sparkle + small harmless burst plays where he vanishes / appears.
    Invisibility = {
        Enabled = true,
        HideSleigh = true,  -- the sleigh, reindeer, reins, trail and bells vanish too (for everyone, Santa included)
        Cooldown = 3,       -- seconds between toggles
        SelfAlpha = 130,    -- how Santa sees himself while invisible (0-255)
    },
}

---------------------------------------------------------------------------
-- Sleigh (an invisible silent electric car carries the sleigh prop + reindeer)
---------------------------------------------------------------------------
Config.Sleigh = {
    CarrierModel = 'surge',               -- silent electric car, hidden
    -- Custom sleigh (stream/aty_xmas_sleigh.ydr). Its origin is the driver's pelvis on the bench,
    -- so PropOffset is the carrier's driver-seat position. Tune live with /xmassleigh (Config.Debug).
    -- Vanilla fallback: 'm23_2_prop_m32_sleigh_01a' with PropRotation z = -90.
    PropModel = 'aty_xmas_sleigh',
    PropOffset = vector3(-0.41, 0.48, -0.20),   -- driver pelvis (measured) sits over the bench
    PropRotation = vector3(0.0, 0.0, 0.0),
    Reindeer = {
        Enabled = true,
        Model = 'a_c_deer',
        AnimDict = 'creatures@deer@move',
        AnimClip = 'gallop',
        -- offsets relative to the carrier (pairs in front of the sleigh)
        Offsets = {
            vector3(-1.11, 3.6, 0.15), vector3(0.29, 3.6, 0.15),   -- centred on the sleigh (x -0.41)
            vector3(-1.11, 6.2, 0.15), vector3(0.29, 6.2, 0.15),
        },
    },
    MaxSpeed = 32.0,          -- m/s cruise
    BoostMultiplier = 1.7,
    Acceleration = 14.0,      -- m/s^2
    VerticalSpeed = 11.0,     -- m/s
    TurnRate = 70.0,          -- deg/s
    SpawnHeightOffset = 1.0,  -- spawned this far above the ground next to Santa
    ExitMaxHeight = 3.5,      -- Santa can only leave the sleigh when this close to the ground
    BellsRange = 120.0,       -- other players hear the bells within this range

    -- Festive trail behind the sleigh. Every layer fades in and grows with speed:
    -- intensity = 0 at MinSpeed, 1 at FullSpeed (boosting). Offsets are in sleigh space
    -- (origin = Santa on the bench, +Y forward), so they follow PropOffset automatically.
    Trail = {
        Enabled = true,
        MinSpeed = 4.0,         -- m/s where the trail starts
        FullSpeed = 50.0,       -- m/s for full intensity (about MaxSpeed * BoostMultiplier)
        RenderDistance = 300.0, -- clients farther away do not draw it
        -- Glitter left hanging in the air behind both runners: Christmas-coloured firework
        -- sparkles that come faster and bigger with speed.
        Glitter = {
            asset = 'scr_indep_fireworks', name = 'scr_indep_firework_sparkle_spawn',
            offsets = { vector3(-0.47, -1.25, -0.42), vector3(0.47, -1.25, -0.42) },
            colors = { { 1.0, 0.08, 0.12 }, { 0.1, 1.0, 0.3 }, { 1.0, 0.78, 0.2 }, { 1.0, 1.0, 1.0 } },
            interval = { 260, 90 }, -- ms between sparkles: slow -> full speed
            scale = { 0.6, 1.4 },
        },
        Layers = {
            -- firework-rocket streaks behind the runners: red left, green right
            { asset = 'proj_indep_firework', name = 'proj_indep_flare_trail', offset = vector3(-0.47, -1.25, -0.42), color = { 1.0, 0.1, 0.12 }, scale = { 0.7, 1.8 } },
            { asset = 'proj_indep_firework', name = 'proj_indep_flare_trail', offset = vector3(0.47, -1.25, -0.42), color = { 0.12, 1.0, 0.3 }, scale = { 0.7, 1.8 } },
            -- golden sparkler from the back of the sleigh (rot tilts its upward spray backwards)
            { asset = 'scr_ih_club', name = 'scr_ih_club_sparkler', offset = vector3(0.0, -1.35, 0.45), rot = vector3(90.0, 0.0, 0.0), scale = { 0.6, 2.4 } },
            -- snow dust once it is going fast (minT = intensity where the layer appears)
            { asset = 'proj_xmas_snowball', name = 'proj_snowball_trail', offset = vector3(0.0, -1.2, -0.3), scale = { 0.8, 3.0 }, minT = 0.35 },
        },
        -- bursts of Christmas firework glitter while boosting
        Burst = { asset = 'proj_xmas_firework', name = 'scr_xmas_firework_sparkle_spawn', offset = vector3(0.0, -1.6, 0.3), minT = 0.7, interval = 450, scale = { 0.4, 0.9 } },
    },
}

---------------------------------------------------------------------------
-- Gifts dropped / placed by Santa
---------------------------------------------------------------------------
Config.Gifts = {
    MaxCharges = 6,            -- gifts Santa can have ready
    RechargeSeconds = 180,     -- one gift comes back every N seconds
    MinInterval = 12,          -- seconds between two drops
    Lifetime = 15 * 60,        -- seconds a gift waits on the ground before it vanishes
    MaxActive = 40,            -- safety cap on gifts in the world
    FallSpeed = 4.5,           -- m/s with the parachute
    PickupDistance = 2.2,
    SantaCanPickup = false,   -- true lets Santa open the gifts he dropped himself
    MaxDropHeight = 400.0,     -- drops from higher than this above ground are refused
    -- single presents (the m23_2 'giftbox' models are whole stacks of boxes)
    Props = {
        'xm3_prop_xm3_present_01a',
        'm25_2_prop_m52_present_01a',
    },
    ParachuteModel = 'p_cargo_chute_s',
    Blip = { Enabled = true, Sprite = 501, Color = 1, Scale = 0.65, ShowRange = 300.0 },
    -- Santa does not choose: one entry is rolled by weight on the server when a gift is opened.
    -- type = 'item' | 'money'. amount = number or { min, max }.
    -- label = a string, or { en = '...', tr = '...' } (picked by Config.Locale).
    Pool = {
        { type = 'money', account = 'cash', amount = { 250, 750 }, weight = 30, label = { en = 'Cash', tr = 'Nakit' } },
        { type = 'item', name = 'snikkel_candy', amount = { 2, 4 }, weight = 20, label = { en = 'Snikkel', tr = 'Snikkel' } },
        { type = 'item', name = 'twerks_candy', amount = { 2, 4 }, weight = 20, label = { en = 'Twerks', tr = 'Twerks' } },
        { type = 'item', name = 'coffee', amount = { 1, 2 }, weight = 12, label = { en = 'Coffee', tr = 'Kahve' } },
        { type = 'item', name = 'sandwich', amount = { 1, 3 }, weight = 12, label = { en = 'Sandwich', tr = 'Sandviç' } },
        { type = 'item', name = 'rolex', amount = 1, weight = 4, label = { en = 'Rolex', tr = 'Rolex' } },
        { type = 'item', name = 'goldchain', amount = 1, weight = 2, label = { en = 'Gold Chain', tr = 'Altın Zincir' } },
    },
}

---------------------------------------------------------------------------
-- Ho Ho Ho
---------------------------------------------------------------------------
Config.HoHoHo = {
    Cooldown = 6,         -- seconds
    Range = 250.0,        -- 3D range; volume falls off with distance
    Global = false,       -- true: everyone on the server hears it (at a minimum volume)
    GlobalMinVolume = 0.15,
    -- 'hohoho' = Fish Audio voice "Santa Claus (Anthony Field)" (2e56aeff1a7a4cc9b904971cd5bd9794).
    -- More files can be listed; one is picked at random. Also shipped (Frosty Santa voice):
    -- 'hohoho_merry', 'hohoho_tr', 'hohoho_laugh', 'hohoho_deep'
    Sounds = { 'hohoho' },
    Animation = { dict = 'anim@mp_player_intcelebrationmale@wave', clip = 'wave' },
    VehicleAnimation = { dict = 'anim@mp_player_intincarwavestd@ds@', clip = 'idle_a' },
}

---------------------------------------------------------------------------
-- Gift hunt: one gift hidden at a random location, first to open it wins
---------------------------------------------------------------------------
Config.Hunt = {
    Enabled = true,
    AutoIntervalMinutes = 60,  -- 0 = only admins start it
    MinPlayers = 2,            -- automatic hunts wait for this many players online
    Duration = 15 * 60,        -- seconds
    AreaRadius = 140.0,        -- the search circle shown on the map
    RevealDistance = 45.0,     -- the gift becomes visible within this distance
    ClaimDistance = 2.5,
    -- the hidden gift is a heap of single presents built on the ground (with collision)
    PileModels = { 'xm3_prop_xm3_present_01a', 'm25_2_prop_m52_present_01a' },
    AnnounceVoice = true, -- Santa announces the hunt (hunt_voice_<locale>.ogg)
    BlipSprite = 306,   -- radar_cratedrop
    -- The gift is snapped to the ground on the client, so z only needs to be close.
    Locations = {
        vector3(195.2, -933.9, 30.7),     -- Legion Square
        vector3(-1640.3, -1100.2, 13.0),  -- Del Perro Pier
        vector3(298.1, -584.3, 43.3),     -- Pillbox
        vector3(-425.3, 1123.6, 325.9),   -- Galileo Observatory
        vector3(711.4, 1198.3, 348.5),    -- Vinewood Sign
        vector3(1853.4, 3686.6, 34.3),    -- Sandy Shores
        vector3(-130.2, 6430.1, 31.5),    -- Paleto Bay
        vector3(501.2, 5604.1, 797.9),    -- Mount Chiliad
        vector3(104.4, -1940.1, 20.8),    -- Grove Street
        vector3(-1037.6, -2737.2, 20.2),  -- LSIA
        vector3(1100.6, -640.1, 56.8),    -- Mirror Park
        vector3(-1340.4, -1259.2, 4.9),   -- Vespucci Beach
    },
    Rewards = {
        { type = 'money', account = 'bank', amount = { 5000, 10000 }, weight = 50, label = { en = 'Bank', tr = 'Banka' } },
        { type = 'item', name = 'goldbar', amount = 1, weight = 25, label = { en = 'Gold Bar', tr = 'Altın Külçe' } },
        { type = 'item', name = 'diamond_ring', amount = 1, weight = 25, label = { en = 'Diamond Ring', tr = 'Pırlanta Yüzük' } },
    },
}

---------------------------------------------------------------------------
-- Interface / sound
---------------------------------------------------------------------------
Config.Ui = {
    MasterVolume = 0.8,
    SnowOverlay = true, -- light snowfall over the Santa / admin panels
}
