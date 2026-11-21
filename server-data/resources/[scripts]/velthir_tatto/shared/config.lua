Config = {}

-- 'auto' | 'qbx' | 'qb' | 'esx' | 'standalone'
Config.Framework = 'auto'
-- In-game messages (shared/locale.lua) and UI (html/lang.js). New language: add Locales.<code> and a LANG.<code> dictionary.
Config.Locale = 'en'
Config.Debug = false

---------------------------------------------------------------------------
-- JOB
---------------------------------------------------------------------------
Config.Job = {
    Names = { police = 0 },    -- jobs that can tattoo and their minimum grade
    RequireDuty = false,       -- qb / qbx on-duty check (ignored on esx without duty)
    RequireStudio = true,      -- artists work only inside Config.Studios
    CustomMinGrade = 0,        -- minimum grade for custom (canvas) designs
    ArtistCommission = 30,     -- % of the payment the artist gets; the rest goes to the society
    MaxDiscount = 50,          -- artist may discount / mark up the price (%)
    MaxMarkup = 100,
    -- Per grade permissions and commission. A missing grade uses the nearest lower one.
    -- commission: % to the artist | custom: custom designs | removal: laser removal | boss: studio panel boss tab
    Grades = {
        [0] = { label = 'Apprentice',    commission = 20, custom = false, removal = false },
        [1] = { label = 'Artist',        commission = 30, custom = true,  removal = true },
        [2] = { label = 'Senior Artist', commission = 35, custom = true,  removal = true },
        [3] = { label = 'Studio Owner',  commission = 40, custom = true,  removal = true, boss = true },
    },
}

-- Business (boss): studio price margin and society cash
Config.Business = {
    DefaultMargin = 0,         -- margin of a new studio (%)
    MinMargin = -20,           -- the boss can lower prices by at most this much
    MaxMargin = 60,            -- ... and raise them by at most this much
    Cash = true,               -- boss sees the society balance in the panel and can deposit / withdraw
    MaxCashMove = 1000000,     -- deposit / withdraw limit per action

    -- Who runs the studios (one setting for all):
    --   'job'        job holders work; the boss grade manages; revenue goes to the job's society
    --   'job_owner'  a job holder buys the studio; owner + staff they hire (job required) work; revenue goes to the studio safe
    --   'owner'      anyone buys the studio; owner + staff they hire (no job needed) work; revenue goes to the studio safe
    Access = 'job',
    Ownership = {
        Price = 250000,        -- purchase price; a studio row can set its own `price = ...`
        SellBack = 0.5,        -- selling pays back price * SellBack, plus the safe balance
        MaxPerPlayer = 1,      -- studios one character can own
        MaxStaff = 8,
        StaffCommission = 30,  -- % for a new employee (owner can change it)
        MaxCommission = 80,
        HireDistance = 5.0,    -- the new employee must stand this close to the owner
        OwnerLabel = 'Studio Owner',
        StaffLabel = 'Artist',  -- 'owner' mode; 'job_owner' uses the job grade labels
    },
}

-- Society account. 'auto' tries in order: Renewed-Banking, qb-banking, qb-management, esx_addonaccount
-- Own system: Config.Society.Custom = function(job, amount) ... return true end
-- Boss panel: Balance = function(job) return balance end, Remove = function(job, amount) return true end
Config.Society = {
    Enabled = true,
    Handler = 'auto',
    Custom = nil,
    Balance = nil,
    Remove = nil,
    EsxPrefix = 'society_',
}

Config.PayAccounts = { 'cash', 'bank' }   -- customer accounts tried in order
Config.CommissionAccount = 'bank'         -- account the artist commission goes to

---------------------------------------------------------------------------
-- PRICES ($)
---------------------------------------------------------------------------
Config.Prices = {
    Catalog = { head = 720, torso = 960, leftarm = 560, rightarm = 560, leftleg = 560, rightleg = 560 },
    Fade = 200,                -- hair fade (head zone, 'fade' group)
    Custom = { head = 2800, torso = 4000, leftarm = 2400, rightarm = 2400, leftleg = 2400, rightleg = 2400 },
    RemoveCatalog = 1200,
    RemoveCustom = 2400,
    OpacityStep = 0.2,         -- each extra layer (darkness) adds +20%
    HennaMultiplier = 0.4,     -- temporary tattoo price = normal * 0.4
}

Config.Catalog = {
    -- The game has no tattoo opacity: darkness is the same decoration stacked. The UI percent (5-100)
    -- is rounded to this many layers: layers = ceil(percent / (100 / MaxOpacity)).
    MaxOpacity = 5,
    MaxPerPlayer = 40,         -- max catalog tattoos per character
    Blacklist = {},            -- { ['FM_Tat_Award_M_000'] = true }
    -- Job / person restricted tattoos. Key: male or female hash name.
    -- { ['MP_Bea_M_Back_000'] = { jobs = { police = 0 }, identifiers = { 'char1:abc' } } }
    Restricted = {},
}

Config.Henna = {
    Enabled = true,
    Days = 7,
}

---------------------------------------------------------------------------
-- SESSION
---------------------------------------------------------------------------
Config.Session = {
    RequestTimeout = 30,       -- customer invite answer time (s)
    StartDistance = 3.0,       -- distance to start a session
    MaxDistance = 6.0,         -- session ends beyond this distance
    OfferTimeout = 120,        -- offer answer time (s)
    Undress = true,            -- customer undresses during the session
    SeatTimeout = 15,          -- seating handshake (s); the job is cancelled if it fails
    RefreshSkin = true,        -- run /refreshskin (aty_clothing) for the customer when done, so the new tattoo shows at once
    RefreshSkinDelay = 300,    -- wait after the session closes before refreshskin (ms)
}

-- Kiosk orders (customer picks from the catalog, an artist accepts and does it)
Config.Orders = {
    KioskDistance = 3.5,       -- kiosk opens / orders only this close to the kiosk point
    PendingTimeout = 20 * 60,  -- unaccepted order is removed after (s)
    AcceptedTimeout = 30 * 60, -- accepted but not started order is removed after (s)
    MaxLines = 12,             -- max lines per order
    HistoryRows = 12,          -- recent jobs shown in the management screen
    BossGrade = 3,             -- minimum grade for the studio summary (when Grades[].boss is not set)
    Editable = true,           -- a pending (not yet taken) order can be edited at the kiosk
    ReopenSeconds = 120,       -- after a job the customer can reopen the catalog from anywhere in the studio for this long
    ArtistPrompt = true,       -- "[E] Take order / Start tattooing" prompt for artists in the world
    PromptDistance = 2.0,      -- artist prompt shows this close to the kiosk or the customer
    KioskPromptDistance = 1.5, -- kiosk prompt ([E] Catalog) shows this close to the kiosk point (horizontal, m)
    ReopenPromptDistance = 2.5, -- "[E] Back to catalog" prompt distance from the kiosk after a job
}

-- No artist in the studio: customers can buy straight from the kiosk. No chair / minigame.
Config.SelfService = {
    Enabled = true,
    Multiplier = 1.25,         -- price multiplier without an artist
    AllowRemoval = false,      -- no laser removal without an artist
}

-- Customers can order their own image (by link) at the kiosk. Price: Config.Prices.Custom. Not in self service.
Config.CustomInk = {
    Enabled = true,
    MaxDownload = 3 * 1024 * 1024,   -- max downloaded image size (bytes)
    TimeoutMs = 10000,
    -- Allowed download hosts (subdomains included). Empty = any address: not recommended (private addresses reachable).
    AllowedHosts = { 'imgur.com', 'discordapp.com', 'discordapp.net', 'ibb.co', 'postimg.cc', 'gyazo.com', 'imgbb.com' },
    -- Zone map (measured in game on the male ped with a grid + ring texture from every angle).
    -- A tattoo texture is a 512x512 canvas wrapped onto the zone like this:
    --   torso : TWO PANELS: left half = BACK (spine x=0.25), right half = FRONT (mid chest x=0.75);
    --           vertically shoulder ~0.22, waist ~0.86 (above / below is not visible).
    --   head  : wraps AROUND the head (face centre x=0.5, nape x=0 / 1, right ear ~0.19, left ear ~0.80).
    --   arm / leg: wraps around the limb (x = around, y = length: shoulder / hip at the top, wrist / ankle at the bottom);
    --           left limb FRONT x~0.31, OUTER x~0.56; right arm FRONT x~0.69, OUTER x~0.44.
    -- aspect = width / height of one canvas unit on the body (1.0 = square). Images are pre-distorted so they look right.
    -- faces: direction buttons in the editor (cx = canvas x centre, w = width, y0 / y1 = vertical range, fraction).
    -- marks: guide lines (y fraction, name). Values are approximate; the live preview / grid is what counts.
    Zones = {
        torso = {
            aspect = 1.27, wrap = false, y0 = 0.215, y1 = 0.87,
            faces = {
                { id = 'front', label = 'Front', cx = 0.75, w = 0.46 },
                { id = 'back',  label = 'Back',  cx = 0.25, w = 0.46 },
            },
            marks = { { 0.26, 'Shoulder' }, { 0.44, 'Chest' }, { 0.79, 'Belly' }, { 0.86, 'Waist' } },
        },
        head = {
            aspect = 0.9, wrap = true, y0 = 0.16, y1 = 0.93,
            faces = {
                { id = 'face',  label = 'Face',       cx = 0.50, w = 0.34, y0 = 0.25, y1 = 0.77 },
                { id = 'left',  label = 'Left side',  cx = 0.80, w = 0.24, y0 = 0.22, y1 = 0.72 },
                { id = 'right', label = 'Right side', cx = 0.19, w = 0.24, y0 = 0.22, y1 = 0.72 },
                { id = 'back',  label = 'Back',       cx = 0.00, w = 0.26, y0 = 0.20, y1 = 0.72 },
                { id = 'all',   label = 'All around', cx = 0.50, w = 1.00, y0 = 0.20, y1 = 0.77 },
            },
            marks = { { 0.20, 'Hairline' }, { 0.36, 'Eye' }, { 0.46, 'Nose' }, { 0.61, 'Mouth' }, { 0.73, 'Chin' } },
        },
        leftarm = {
            aspect = 0.55, wrap = true, y0 = 0.04, y1 = 0.95,
            faces = {
                { id = 'front', label = 'Front',     cx = 0.31, w = 0.25 },
                { id = 'outer', label = 'Outer',     cx = 0.56, w = 0.25 },
                { id = 'back',  label = 'Back',      cx = 0.81, w = 0.25 },
                { id = 'inner', label = 'Inner',     cx = 0.06, w = 0.25 },
                { id = 'all',   label = 'Whole arm', cx = 0.50, w = 1.00 },
            },
            marks = { { 0.12, 'Shoulder' }, { 0.47, 'Elbow' }, { 0.93, 'Wrist' } },
        },
        rightarm = {
            aspect = 0.55, wrap = true, y0 = 0.04, y1 = 0.95,
            faces = {
                { id = 'front', label = 'Front',     cx = 0.69, w = 0.25 },
                { id = 'outer', label = 'Outer',     cx = 0.44, w = 0.25 },
                { id = 'back',  label = 'Back',      cx = 0.19, w = 0.25 },
                { id = 'inner', label = 'Inner',     cx = 0.94, w = 0.25 },
                { id = 'all',   label = 'Whole arm', cx = 0.50, w = 1.00 },
            },
            marks = { { 0.12, 'Shoulder' }, { 0.47, 'Elbow' }, { 0.93, 'Wrist' } },
        },
        leftleg = {
            aspect = 0.65, wrap = true, y0 = 0.17, y1 = 0.92,
            faces = {
                { id = 'front', label = 'Front',     cx = 0.31, w = 0.25 },
                { id = 'outer', label = 'Outer',     cx = 0.56, w = 0.25 },
                { id = 'back',  label = 'Back',      cx = 0.81, w = 0.25 },
                { id = 'inner', label = 'Inner',     cx = 0.06, w = 0.25 },
                { id = 'all',   label = 'Whole leg', cx = 0.50, w = 1.00 },
            },
            marks = { { 0.20, 'Upper leg' }, { 0.50, 'Knee' }, { 0.85, 'Ankle' } },
        },
        rightleg = {
            aspect = 0.65, wrap = true, y0 = 0.17, y1 = 0.92,
            faces = {
                { id = 'front', label = 'Front',     cx = 0.75, w = 0.25 },
                { id = 'outer', label = 'Outer',     cx = 0.50, w = 0.25 },
                { id = 'back',  label = 'Back',      cx = 0.25, w = 0.25 },
                { id = 'inner', label = 'Inner',     cx = 0.00, w = 0.25 },
                { id = 'all',   label = 'Whole leg', cx = 0.50, w = 1.00 },
            },
            marks = { { 0.20, 'Upper leg' }, { 0.50, 'Knee' }, { 0.85, 'Ankle' } },
        },
    },
}

-- UI
Config.UI = {
    Theme = 'studio',          -- 'studio' (modern dark studio) | 'parlor' (old-school parlor: lacquer sign, flash wall) | 'ox' (server theme) | 'ember' | 'jade' | 'violet' | 'mono'
    KioskSide = 'right',       -- list panel: 'right' | 'left'
}

-- Tattooing. A job is split into rounds by the size of its lines; each round is a minigame.
-- Rounds = ZoneRounds[zone] + layer bonus (layer 3-4: +1, layer 5: +2); custom design: +CustomExtra; removal: RemoveRounds.
-- Each successful round makes the tattoo one layer more visible.
Config.Work = {
    ZoneRounds = { head = 1, leftarm = 2, rightarm = 2, leftleg = 2, rightleg = 2, torso = 3 },
    CustomExtra = 1,
    RemoveRounds = 2,
    MinRoundSeconds = 2.5,     -- the server rejects a round shorter than this (from round start)
    Minigame = true,
    Trace = true,              -- tattoo rounds: trace the tattoo's line with the needle; false: old needle rhythm / steady hand
    MinigameHits = 3,          -- successful hits needed to win a round
    MinigameMisses = 3,        -- misses allowed per round
}

---------------------------------------------------------------------------
-- CUSTOM TATTOOS (canvas -> runtime texture)
---------------------------------------------------------------------------
Config.Ink = {
    Slots = 64,                -- must match tools/build_assets.py --slots
    Collection = 'velthir_ink',
    RenderDistance = 40.0,
    MaxNearby = 10,            -- nearby players' textures loaded at once
    MaxAtlasBytes = 700 * 1024,-- one zone PNG size (data URL)
    AtlasSize = 512,
    TransferBps = 400 * 1024,  -- latent event bandwidth
    ClientCache = 48,          -- atlases kept on the client
}

-- "Add-on" tab of the artist tablet: the artist's own designs (image link -> fitted to a zone)
Config.Addons = {
    Enabled = true,            -- false: tab hidden, add-on designs hidden at the kiosk, server rejects add-on requests
    MaxPerArtist = 40,
    KioskLimit = 80,           -- newest designs shown to customers at the kiosk
}

Config.Designs = {
    Enabled = true,
    MaxPerArtist = 40,
    MaxBytes = 2 * 1024 * 1024,
}

---------------------------------------------------------------------------
-- STUDIOS
---------------------------------------------------------------------------
-- kiosk: where the customer browses the catalog and orders (E).
-- chair: where the customer lies / sits. mode 'lay': flat bed, on the back (pos.w = bed direction);
--   'recline': lies back in the vanilla tattoo chair (pos = ped position on the chair, w = facing);
--   'tattoo': reclined tattoo chair animation (ped z - 0.75); 'scenario': plain chair. No chair = sits where they stand.
-- stool: where the artist sits; without it the stool goes StoolOffset away from the chair (check in game,
--   admin command /tattooseat prints where you stand as a ready row).
-- No blips are drawn (use a blip resource). No duty point (RequireDuty is off by default).
Config.StoolOffset = vec2(0.95, 0.1)      -- stool offset from the chair: local x (right) / y (forward)
-- Artist stool models, tried in order: a map stool of these models near the chair is used (the artist sits ON it),
-- otherwise the first model that exists is placed. seat = sitting point relative to the stool origin. {} = no stool.
Config.Stools = {
    { model = 'tattoo_prop_stool', seat = vec3(0.0, 0.0, 0.40) },    -- MXC map
    { model = 'v_ret_ta_stool',    seat = vec3(0.0, 0.10, 0.55) },   -- vanilla shops
}

-- Tattoo machine: prop in the artist's hand and needle sound (everyone sees / hears it)
Config.Machine = {
    Model = 'v_ilev_ta_tatgun',             -- the game's tattoo machine
    Bone = 28422,                           -- right hand (PH_R_Hand)
    Offset = vector3(0.05, 0.02, -0.02),
    Rotation = vector3(-90.0, 0.0, 0.0),
    Command = 'tattoomachine',              -- artist takes / puts away the machine (false: off)
    Sound = true,                           -- needle buzz while working
    Volume = 0.41,                          -- 0.0 - 1.0
    SoundDistance = 12.0,                   -- metres; fades with distance
    -- Removal (laser) rounds: a laser tool instead of the machine, no sound. The prop keeps its default pose.
    Laser = {
        Model = 'prop_weld_torch',
        Bone = 57005,                       -- PH_R_Hand
        Offset = vector3(0.1, 0.0, 0.0),
        Light = { r = 255, g = 40, b = 30, range = 0.9, intensity = 5.0, drop = 0.14 },   -- red light at the tip (drop: metres down)
    },
}

-- MAP / LOCATIONS
-- Presets: studio sets to load (Config.StudioPresets keys), merged in order.
--   'vanilla' : the game's 6 tattoo shops. No chair points: the customer sits where they stand. Add chair / stool
--               points measured with /tattoopos for the bed / chair experience.
--   'mxc'     : 6 ready studios with beds for the MXC tattoo map (bloom_maps mxc_tattoo_*). Use INSTEAD of 'vanilla'
--               (same shops) and set LyingEvent = 'bloom_maps:tattooLying'.
--   'custom'  : your own map / shops (empty list below).
-- Disable a studio with enabled = false. ids must be unique.
-- LyingEvent: the map script's bed event for mode 'lay' chairs (client event, args: pos, on, hard). false: off.
Config.Map = {
    Presets = { 'vanilla', 'custom' },
    LyingEvent = false,
}

Config.StudioPresets = {
    vanilla = {
        { id = 'vinewood', label = 'Velthir Ink - Vinewood',      radius = 9.0, coords = vec3(322.62, 180.34, 103.59),    kiosk = vec3(322.62, 180.34, 103.59),
          chair = { mode = 'recline', pos = vec4(325.83, 180.63, 103.21, 142.55) } },
        { id = 'sandy',    label = 'Velthir Ink - Sandy Shores',  radius = 9.0, coords = vec3(1864.10, 3747.91, 33.03),   kiosk = vec3(1864.10, 3747.91, 33.03) },
        { id = 'rancho',   label = 'Velthir Ink - Rancho',        radius = 9.0, coords = vec3(1322.60, -1651.90, 52.27),  kiosk = vec3(1322.60, -1651.90, 52.27),
          chair = { mode = 'recline', pos = vec4(1321.13, -1655.12, 51.90, 22.31) } },
        { id = 'vespucci', label = 'Velthir Ink - Vespucci',      radius = 9.0, coords = vec3(-1154.01, -1425.31, 4.95),  kiosk = vec3(-1154.01, -1425.31, 4.95),
          chair = { mode = 'recline', pos = vec4(-1155.87, -1428.75, 4.58, 16.03) } },
        { id = 'paleto',   label = 'Velthir Ink - Paleto Bay',    radius = 9.0, coords = vec3(-294.24, 6200.12, 31.49),   kiosk = vec3(-294.24, 6200.12, 31.49) },
        { id = 'chumash',  label = 'Velthir Ink - Chumash',       radius = 9.0, coords = vec3(-3170.07, 1075.06, 20.83),  kiosk = vec3(-3170.07, 1075.06, 20.83),
          chair = { mode = 'recline', pos = vec4(-3169.75, 1078.94, 20.46, 227.38) } },
    },
    mxc = {
        -- MXC tattoo map (bloom_maps mxc_tattoo_*): computed from the interior transform and the ytyp local positions.
        -- chair.pos.z = bed surface (ray-tested).
        {
            id = 'vinewood', label = 'Velthir Ink - Vinewood', radius = 9.0,
            coords = vec3(322.03, 182.28, 103.78),
            kiosk = vec3(322.80, 179.72, 103.78),
            chair = { mode = 'lay', pos = vec4(325.09, 183.35, 103.40, 70.0) },
            stool = vec4(325.11, 184.14, 102.86, 178.5),
        },
        {
            id = 'sandy', label = 'Velthir Ink - Sandy Shores', radius = 9.0,
            coords = vec3(1863.31, 3751.57, 33.23),
            kiosk = vec3(1862.25, 3749.11, 33.23),
            chair = { mode = 'lay', pos = vec4(1866.34, 3750.41, 32.85, 30.0) },
            stool = vec4(1866.86, 3751.00, 32.31, 138.5),
        },
        {
            id = 'rancho', label = 'Velthir Ink - Rancho', radius = 9.0,
            coords = vec3(1324.54, -1652.80, 52.47),
            kiosk = vec3(1321.94, -1652.14, 52.47),
            chair = { mode = 'lay', pos = vec4(1323.88, -1655.98, 52.09, 309.1) },
            stool = vec4(1324.55, -1656.40, 51.55, 57.6),
        },
        {
            id = 'vespucci', label = 'Velthir Ink - Vespucci', radius = 9.0,
            coords = vec3(-1152.29, -1426.54, 5.15),
            kiosk = vec3(-1154.83, -1425.69, 5.15),
            chair = { mode = 'lay', pos = vec4(-1153.18, -1429.66, 4.77, 305.0) },
            stool = vec4(-1152.54, -1430.13, 4.23, 53.5),
        },
        {
            id = 'paleto', label = 'Velthir Ink - Paleto Bay', radius = 9.0,
            coords = vec3(-292.02, 6196.49, 31.68),
            kiosk = vec3(-291.63, 6199.15, 31.68),
            chair = { mode = 'lay', pos = vec4(-295.25, 6196.83, 31.30, 225.0) },
            stool = vec4(-295.60, 6196.12, 30.76, 333.5),
        },
        {
            id = 'chumash', label = 'Velthir Ink - Chumash', radius = 9.0,
            coords = vec3(-3171.69, 1075.33, 21.03),
            kiosk = vec3(-3169.08, 1075.94, 21.03),
            chair = { mode = 'lay', pos = vec4(-3172.56, 1078.45, 20.65, 156.5) },
            stool = vec4(-3173.35, 1078.52, 20.10, 265.0),
        },
    },

    -- Example row (get the points with /tattoopos):
    -- {
    --     id = 'my_studio', label = 'Velthir Ink - My Studio', radius = 9.0,
    --     coords = vec3(0.0, 0.0, 0.0),                                    -- studio centre (artists can work inside)
    --     kiosk = vec3(0.0, 0.0, 0.0),                                     -- catalog point
    --     chair = { mode = 'tattoo', pos = vec4(0.0, 0.0, 0.0, 0.0) },     -- mode: 'lay' | 'recline' | 'tattoo' | 'scenario'
    --     stool = vec4(0.0, 0.0, 0.0, 0.0),                                -- where the artist sits (optional)
    --     job = 'tattoo',                                                  -- optional: only this job works here, revenue to its society
    --     panel = vec3(0.0, 0.0, 0.0),                                     -- optional: staff panel point (default: the kiosk, key G)
    -- },
    custom = {
    },
}

Config.Studios = {}
for _, name in ipairs(Config.Map.Presets) do
    for _, studio in ipairs(Config.StudioPresets[name] or {}) do
        if studio.enabled ~= false then Config.Studios[#Config.Studios + 1] = studio end
    end
end

---------------------------------------------------------------------------
-- CATALOG PREVIEW SHOTS (/tattoophoto, admin)
---------------------------------------------------------------------------
-- Each catalog tattoo is put on a stand-in ped, shot from the zone's angles, diffed against a bare frame and
-- cropped to the tattoo; the result is saved as html/thumbs/<id>.webp and shown in the catalog.
Config.Photo = {
    coords = vec3(15.288, 704.0064, 345.8101),   -- photo spot (open sky; a green-screen interior works best)
    heading = -150.5,
    flip = false,              -- true if images come out mirrored
    settle = 450,              -- wait after applying the decoration (ms)
    viewWait = 160,            -- wait after moving the camera (ms)
    -- zone -> angles. bone: bone, angle: degrees from the ped's front, dist: distance, dz: look-at height offset
    views = {
        head = {
            { bone = 31086, angle = 0.0, dist = 0.75, fov = 34.0 }, { bone = 31086, angle = 90.0, dist = 0.75, fov = 34.0 },
            { bone = 31086, angle = -90.0, dist = 0.75, fov = 34.0 }, { bone = 31086, angle = 180.0, dist = 0.75, fov = 34.0 },
        },
        torso = {
            { bone = 24818, angle = 0.0, dist = 1.25, fov = 38.0 }, { bone = 24818, angle = 180.0, dist = 1.25, fov = 38.0 },
        },
        leftarm = {
            { bone = 45509, angle = 90.0, dist = 1.15, fov = 38.0, dz = -0.12 }, { bone = 45509, angle = 0.0, dist = 1.15, fov = 38.0, dz = -0.12 },
            { bone = 45509, angle = 180.0, dist = 1.15, fov = 38.0, dz = -0.12 }, { bone = 45509, angle = -90.0, dist = 1.15, fov = 38.0, dz = -0.12 },
        },
        rightarm = {
            { bone = 40269, angle = -90.0, dist = 1.15, fov = 38.0, dz = -0.12 }, { bone = 40269, angle = 0.0, dist = 1.15, fov = 38.0, dz = -0.12 },
            { bone = 40269, angle = 180.0, dist = 1.15, fov = 38.0, dz = -0.12 }, { bone = 40269, angle = 90.0, dist = 1.15, fov = 38.0, dz = -0.12 },
        },
        leftleg = {
            { bone = 58271, angle = 0.0, dist = 1.7, fov = 40.0, dz = -0.25 }, { bone = 58271, angle = 180.0, dist = 1.7, fov = 40.0, dz = -0.25 },
            { bone = 58271, angle = 90.0, dist = 1.7, fov = 40.0, dz = -0.25 }, { bone = 58271, angle = -90.0, dist = 1.7, fov = 40.0, dz = -0.25 },
        },
        rightleg = {
            { bone = 51826, angle = 0.0, dist = 1.7, fov = 40.0, dz = -0.25 }, { bone = 51826, angle = 180.0, dist = 1.7, fov = 40.0, dz = -0.25 },
            { bone = 51826, angle = -90.0, dist = 1.7, fov = 40.0, dz = -0.25 }, { bone = 51826, angle = 90.0, dist = 1.7, fov = 40.0, dz = -0.25 },
        },
    },
    pose = { m = { 'clothingshirt', 'try_shirt_base' }, f = { 'mp_clothing@female@shirt', 'try_shirt_base' } },
}

---------------------------------------------------------------------------
-- CONTROLS / COMMANDS
---------------------------------------------------------------------------
Config.Commands = {
    Tablet = 'tattoo',              -- artist tablet / studio panel
    Admin = 'tattooadmin',          -- /tattooadmin inspect|wipe <id> [zone|catalog|all]
    StudioPick = 'tattoopos',       -- admin: mark studio points, prints a ready Config row (/tattoopos help)
    SeatInfo = 'tattooseat',        -- admin: prints where you stand as a chair / stool row
    Photo = 'tattoophoto',          -- admin: shoots catalog preview images in game (/tattoophoto [test|missing|all|sides] [zone])
    PhotoStop = 'tattoophotostop',
}
Config.AdminAce = 'velthir_tatto.admin'

-- How the artist tablet / studio panel opens:
--   'command' : only Config.Commands.Tablet
--   'item'    : only by using the Item (no command registered)
--   'both'    : either
-- Inventory item definitions: install/ folder (ox_inventory / qb-core / esx / aty_inventory).
Config.Tablet = {
    Mode = 'both',
    Item = 'tattoo_tablet',
    -- Tablet prop in hand while the panel is open; outside a session an animation plays too (seated: prop only).
    Prop = {
        Enabled = true,
        Model = 'prop_cs_tablet',
        Bone = 60309,                               -- SKEL_L_Hand
        Offset = vector3(0.03, 0.002, 0.0),
        Rotation = vector3(10.0, 160.0, 0.0),
        Anim = { 'amb@code_human_in_bus_passenger_idles@female@tablet@base', 'base' },   -- false: no animation
    },
}
Config.InteractKey = 38       -- E

-- How players open the catalog and how artists see "Take order / Start tattooing".
--   'textui'     ox_lib TextUI (falls back to 'helptext' without ox_lib)
--   'helptext'   the game's top-left help text
--   'drawtext3d' floating text over the kiosk / customer
--   'target'     ox_target / qb-target / aty_interactions through aty_lib; artist prompts next to a customer use 3D text
Config.Interaction = {
    Mode = 'textui',
    TargetIcon = 'fas fa-pen-nib',
    TargetRadius = 0.7,       -- target sphere size at the kiosk point
    TargetDistance = 2.0,     -- how close you must be to use it
    -- Staff open the studio panel at the studio row's `panel = vec3(...)` point with E, or at the kiosk with this key.
    -- Default key of a key mapping: players can rebind it in Settings > Key Bindings > FiveM.
    PanelKeyName = 'G',
}

-- Undressing during the session. components = { [component] = { drawable, texture } }, props = prop slots to clear
-- (0 hat, 1 glasses, 2 ears, 6 watch, 7 bracelet). Vanilla freemode values: bare chest / arms, underwear, barefoot.
Config.Undress = {
    male = {
        components = { [1] = {0,0}, [3] = {15,0}, [4] = {21,0}, [5] = {0,0}, [6] = {34,0}, [7] = {0,0}, [8] = {15,0}, [9] = {0,0}, [10] = {0,0}, [11] = {15,0} },
        props = { 0, 1, 2, 6, 7 },
    },
    female = {
        components = { [1] = {0,0}, [3] = {15,0}, [4] = {15,0}, [5] = {0,0}, [6] = {35,0}, [7] = {0,0}, [8] = {14,0}, [9] = {0,0}, [10] = {0,0}, [11] = {15,0} },
        props = { 0, 1, 2, 6, 7 },
    },
}

---------------------------------------------------------------------------
-- LOG
---------------------------------------------------------------------------
-- Webhook lives in server/sv_config.lua (never sent to clients)
