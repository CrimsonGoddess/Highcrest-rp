Config = {}

Config.Debug    = false   -- verbose console trace; errors are always printed
Config.Language = 'en'    -- locales/<lang>.json; missing keys fall back to 'en'. Ship default: 'en'

Config.Currency = {
    symbol = '$',
    locale = 'en-US',      -- Intl.NumberFormat locale used by the menu
}

Config.UI = {
    accent           = 'aty',  -- 'aty' (#69ffec) | 'vi'
    menuTheme        = 'street', -- the left menu: 'street' (sharp, flat sports graphics, yellow) | 'jg' (rounded, outlined cards)
    holdMinPrice     = 5000,   -- self-service: purchases at or above this need a held confirm (UX only)
    holdMs           = 900,
    npcLines         = true,   -- NPC subtitle lines
    soundOnByDefault = true,
    reducedMotion    = false,
    openAckMs        = 3000,   -- the session closes (and reverts) if the menu does not confirm it opened
    curtainMs        = 260,    -- open / close curtain: time for the bands to land (the camera switches behind it)
    curtainHoldMs    = 140,    -- extra wait on the Lua side before asking the curtain to open
    curtainLabelMs   = 700,    -- the shop name stays on the shut curtain at least this long (the menu waits for it)
    nuiTimeoutMs     = 16000,  -- must stay above aty_lib's CallbackTimeout (15000)
}

-- Menu keys (KeyboardEvent.key, lower case). M / Z / X may clash with other resources' key mappings.
Config.Keys = {
    tabPrev = 'q', tabNext = 'e',
    famPrev = 'z', famNext = 'x',
    card    = 'c',
    repair  = 'r',
    mute    = 'm',
    rev     = ' ',
    sendQuote = 'g',
    customer  = 'f',               -- mechanic: next customer for the quote
    dyno      = 'v',               -- Performance page: dyno pull
    search    = 't',               -- search every category of the menu
    confirm = 'enter',
    back    = { 'escape', 'backspace' },
}

-- Opening is done through the target script aty_lib detects; there is no game key.
Config.Interact = {
    checkEveryMs   = 1000,
    targetDistance = 2.5,
    bayIcon        = 'fas fa-wrench',
    npcIcon        = 'fas fa-comments',
    showBayMarker  = true,
    -- 'auto': use the target script aty_lib finds; without one, points show a text and take E.
    -- true / false forces it.
    useTarget      = 'auto',
}

-- The game's own frontend sounds. The menu sends an event key; the sound name never comes from the menu.
Config.Sounds = {
    nav    = { 'NAV_UP_DOWN',    'HUD_FRONTEND_DEFAULT_SOUNDSET' },
    tab    = { 'NAV_LEFT_RIGHT', 'HUD_FRONTEND_DEFAULT_SOUNDSET' },
    page   = { 'NAV_LEFT_RIGHT', 'HUD_FRONTEND_DEFAULT_SOUNDSET' },
    tick   = { 'NAV_LEFT_RIGHT', 'HUD_FRONTEND_DEFAULT_SOUNDSET' },
    select = { 'SELECT',         'HUD_FRONTEND_DEFAULT_SOUNDSET' },
    equip  = { 'SELECT',         'HUD_FRONTEND_DEFAULT_SOUNDSET' },
    open   = { 'SELECT',         'HUD_FRONTEND_DEFAULT_SOUNDSET' },
    back   = { 'BACK',           'HUD_FRONTEND_DEFAULT_SOUNDSET' },
    close  = { 'BACK',           'HUD_FRONTEND_DEFAULT_SOUNDSET' },
    error  = { 'ERROR',          'HUD_FRONTEND_DEFAULT_SOUNDSET' },
    buy    = { 'REMOTE_PLYR_CASH_COUNTER_COMPLETE', 'DLC_HEISTS_GENERAL_FRONTEND_SOUNDS' },
    repair = { 'PICK_UP',        'HUD_FRONTEND_DEFAULT_SOUNDSET' },
    anpr   = { 'Beep_Red',       'DLC_HEIST_HACKING_SNAKE_SOUNDS' },   -- a plate reader's hit (plays even with the menu sounds off)
    cart_add   = { 'PICK_UP',              'HUD_FRONTEND_DEFAULT_SOUNDSET' },  -- a part goes into the cart
    quote_sent = { 'Event_Message_Purple', 'GTAO_FM_Events_Soundset' },        -- the quote reaches the customer
    -- dyno: the pull starts, each peak, the end, the gain (or the loss) over the car as it is
    dyno_start = { 'Event_Start_Text',     'GTAO_FM_Events_Soundset' },
    dyno_peak  = { 'CHECKPOINT_PERFECT',   'HUD_MINI_GAME_SOUNDSET' },
    dyno_done  = { 'TIMER_STOP',           'HUD_MINI_GAME_SOUNDSET' },
    dyno_tick  = { 'NAV_UP_DOWN',          'HUD_FRONTEND_DEFAULT_SOUNDSET' },
    dyno_gain  = { 'ROBBERY_MONEY_TOTAL',  'HUD_FRONTEND_DEFAULT_SOUNDSET' },
    dyno_loss  = { 'Lose_1st',             'GTAO_FM_Events_Soundset' },
}
Config.SoundMinGapMs = 35

Config.Camera = {
    fov          = 40.0,
    transitionMs = 600,         -- easing in from the gameplay camera when the menu opens
    -- Moves between shots run on a spring: speed = how quick (higher = snappier), damping = how
    -- far it swings past the shot round the car before settling (1.0 = not at all, 0.5 = lively).
    -- A mouse orbit follows on orbitSpeed.
    spring = { speed = 11.0, damping = 0.82, orbitSpeed = 22.0 },
    -- Framing: each preset names a region of the car and the direction it is seen from; the
    -- distance is worked out so that region fits the free middle of the screen (between the menu
    -- and the card), for any car size. Camera never ends up inside the car.
    --   focus = { x, y, z }   point as a fraction of the half size from the box centre (x right, y front, z up)
    --   bone / boneOff        or a vehicle bone (+ metres) as the point, when the model has it
    --   size  = { axis, k }   region size: k x half extent along 'x' | 'y' | 'z'; or radius = metres
    --   dir   = { x, y, z }   camera -> point direction, in the car's axes
    -- rig = interior shots between two bones (camera inside the car); offsets in metres.
    freeWidth = 0.46,           -- share of the screen width the menu leaves free in the middle
    margin    = 1.18,           -- breathing room around the region
    presets = {
        -- wide shots: a wider lens instead of backing into the garage walls
        full     = { focus = { 0, 0, 0 },          size = { 'y', 0.78 }, dir = { -0.55, -0.75, -0.30 }, fov = 50.0, margin = 1.0 },
        side     = { focus = { 0, 0, 0.05 },       size = { 'y', 0.82 },  dir = { -1.0, 0.0, -0.15 }, fov = 50.0, margin = 1.05 },
        skirt    = { focus = { 0.9, 0, -0.45 },    size = { 'y', 0.95 }, dir = { -1.0, 0.0, -0.05 }, fov = 50.0, margin = 1.05 },
        front    = { focus = { 0, 0.85, -0.1 },    size = { 'x', 1.05 }, dir = { 0.0, -1.0, -0.15 } },
        rear     = { focus = { 0, -0.85, -0.1 },   size = { 'x', 1.05 }, dir = { 0.0, 1.0, -0.15 } },
        hood     = { focus = { 0, 0.6, 0.15 },     size = { 'x', 0.95 }, dir = { -0.30, -0.65, -0.70 } },
        engine   = { focus = { 0, 0.62, 0.10 },    size = { 'x', 0.85 }, dir = { 0.0, -0.55, -0.83 }, doors = { 4 } },
        roof     = { focus = { 0, -0.05, 0.85 },   size = { 'x', 1.0 },  dir = { -0.78, -0.20, -0.58 } },
        glass    = { focus = { 0, 0.05, 0.55 },    size = { 'y', 0.55 }, dir = { -0.90, -0.25, -0.35 } },
        spoiler  = { focus = { 0, -0.85, 0.45 },   size = { 'x', 0.95 }, dir = { 0.30, 0.80, -0.50 } },
        exhaust  = { focus = { 0, -0.95, -0.5 },   size = { 'x', 0.80 }, dir = { 0.35, 0.93, -0.12 } },
        fenderL  = { focus = { -0.85, 0.55, -0.1 }, size = { 'y', 0.45 }, dir = { 0.85, -0.35, -0.25 } },
        fenderR  = { focus = { 0.85, 0.55, -0.1 },  size = { 'y', 0.45 }, dir = { -0.85, -0.35, -0.25 } },
        wheel    = { bone = 'wheel_rf', boneOff = { 0, 0, 0 }, radius = 0.85, focus = { 0.9, 0.6, -0.5 }, dir = { -1.0, -0.30, -0.12 } },
        -- front-left corner, low: camber, track and ride height all read at once
        stance   = { focus = { -0.45, 0.45, -0.35 }, size = { 'y', 0.6 }, dir = { 0.55, -0.82, -0.12 }, fov = 46.0, margin = 1.08 },
        -- rear left wheel from the front-left, so the burnout smoke trails into the frame
        rearwheel = { bone = 'wheel_lr', boneOff = { 0, 0, 0 }, radius = 1.15, focus = { -0.9, -0.6, -0.5 }, dir = { 0.75, -0.62, -0.18 } },

        -- interior: from the passenger seat at head height to the wheel / gauges
        interior = { rig = { from = 'seat_pside_f', fromOff = { -0.05, -0.30, 0.68 }, to = 'steeringwheel', toOff = { 0.10, 0.18, 0.02 } },
                     fov = 55.0, focus = { -0.2, 0.3, 0.3 }, size = { 'x', 0.7 }, dir = { -0.9, -0.3, -0.3 } },
        gauges   = { rig = { from = 'steeringwheel', fromOff = { 0.18, -0.62, 0.30 }, to = 'steeringwheel', toOff = { 0.0, 0.22, 0.10 } },
                     fov = 42.0, focus = { -0.2, 0.3, 0.3 }, size = { 'x', 0.7 }, dir = { -0.9, -0.3, -0.3 } },
        steering = { rig = { from = 'steeringwheel', fromOff = { 0.48, -0.62, 0.22 }, to = 'steeringwheel', toOff = { 0.0, 0.0, 0.0 } },
                     fov = 44.0, focus = { -0.2, 0.3, 0.3 }, size = { 'x', 0.7 }, dir = { -0.9, -0.3, -0.3 } },
        shifter  = { rig = { from = 'steeringwheel', fromOff = { 0.62, -0.95, 0.30 }, to = 'steeringwheel', toOff = { 0.38, -0.20, -0.32 } },
                     fov = 44.0, focus = { 0, 0.2, 0.2 }, size = { 'x', 0.7 }, dir = { -0.9, -0.3, -0.3 } },
        -- driver door open: its inner panel / the front seats, from outside
        doorpanel = { rig = { from = 'door_dside_f', fromOff = { -1.10, -1.45, 0.22 }, to = 'door_dside_f', toOff = { -0.45, -0.30, -0.08 } },
                      fov = 48.0, doors = { 0 }, focus = { -0.9, 0.3, 0 }, size = { 'y', 0.5 }, dir = { 0.9, -0.3, -0.2 } },
        seats    = { rig = { from = 'door_dside_f', fromOff = { -1.35, -0.75, 0.42 }, to = 'seat_dside_f', toOff = { 0.25, 0.0, 0.28 } },
                      fov = 50.0, doors = { 0 }, focus = { -0.3, 0.1, 0.2 }, size = { 'y', 0.5 }, dir = { 0.9, -0.3, -0.2 } },
    },
    -- per model: { [`modelname`] = { [categoryId] = 'preset' } } when a slot sits somewhere else on that car
    modelOverrides = {
        sultanrs = { aerials = 'front', trimb = 'roof' },
    },
    orbit = { yawPerPx = 0.30, pitchPerPx = 0.22, minPitch = -6.0, maxPitch = 78.0 },
    byCategory = {
        kits = 'full', stages = 'engine', paint1 = 'side', paint2 = 'side', pearl = 'side', wheels = 'wheel',
        spoiler = 'spoiler', exhaust = 'exhaust', tint = 'glass', engine = 'engine', induction = 'engine',
        trans = 'engine', brakes = 'wheel', susp = 'wheel', armor = 'full',
        fbumper = 'front', rbumper = 'rear', skirts = 'skirt', grille = 'front', hood = 'hood', fender = 'fenderL',
        rfender = 'fenderR', roof = 'roof', frame = 'glass', plateholder = 'rear', trunk = 'rear',
        engineblock = 'engine', airfilter = 'engine', struts = 'engine', archcover = 'full', aerials = 'full',
        tank = 'full', windows = 'glass', vanity = 'front', trima = 'full', ornaments = 'interior',
        dashboard = 'interior', dial = 'gauges', doorspeaker = 'doorpanel', seats = 'seats',
        steering = 'steering', shifter = 'shifter', aplate = 'full', speakers = 'full',
        hydraulics = 'wheel', trimb = 'full',
        xenon = 'front', neon = 'full', neoncolor = 'full', smoke = 'rearwheel',
        livery = 'side', roofliv = 'roof', plate = 'rear', horn = 'front', extras = 'full',
        intake = 'engine', nitro = 'rear', tyres = 'wheel', wheelfit = 'wheel', stance = 'stance',
        enginesound = 'engine', antilag = 'exhaust', handling = 'full', launch = 'engine', airsusp = 'stance', gearbox = 'shifter', platetext = 'rear',
        chameleon = 'side', wheelcol = 'wheel', intcol = 'interior', dashcol = 'gauges',
    },
}

Config.Preview = {
    mode         = 'live', -- 'live': on the real vehicle, the server keeps a snapshot and reverts unpaid changes
    lockDoors    = true,   -- doors locked while a session is open
    freeze       = true,   -- vehicle frozen while a session is open
    requireEmpty = true,   -- nobody may sit in the vehicle when a session starts
    maxBayDrift  = 3.0,    -- the session closes (and reverts) if the vehicle leaves the bay by this much
}

Config.Vehicles = {
    allowedTypes    = { automobile = true, bike = true }, -- GetVehicleType values (server)
    blacklistModels = { 'rhino', 'khanjali' },
    allowUnowned    = true, -- vehicles nobody owns can be modified; the change is not saved
    allowNotOwner   = true, -- someone else's vehicle can be modified; the owner's build never changes
    rejectDuplicatePlates = true,
    modelOverrides  = {     -- wrong GetNumVehicleMods on add-on vehicles
        -- ['elegy'] = { [11] = 3, [0] = 4 },
    },
}

Config.Payment = {
    methods = { 'bank', 'cash' },
    default = 'bank',
}

Config.Pricing = {
    mode = 'hybrid',               -- 'fixed' | 'percent' | 'hybrid' = max(fixed x tier, percent)
    fallbackVehicleValue = 50000,
    vehicleValues = {              -- model name -> value
        -- adder = 1000000,
    },
    valueTiers = {
        { max = 50000,     mult = 1.00 },
        { max = 150000,    mult = 1.25 },
        { max = 500000,    mult = 1.60 },
        { max = math.huge, mult = 2.00 },
    },
    round    = 10,
    minPrice = 0,
    maxPrice = 10000000,
    customColorPrice = 750,
    finishMultiplier = { gloss = 1.0, metallic = 1.0, matte = 1.1, satin = 1.15, pearl = 1.5, chrome = 3.0 },
}

Config.Repair = {
    base          = 150,
    enginePerPct  = 6,
    bodyPerPct    = 4,
    tyrePerWheel  = 120,
    glassPerWindow = 90,
    tierScaled    = true,
    freeBelowPct  = 2,
    verifyAfterMs = 1500,
    -- Single-part repairs: engine / body / tyres each carry this share of `base`, so the full
    -- repair (all of base once) stays cheaper than buying the parts one by one.
    partBase      = 0.5,
    -- in a work order every repaired part is its own install, with this part at this point
    items  = { engine = 'mech_repairkit', body = 'mech_bodykit', tyre = 'mech_tyrekit', glass = 'mech_glass' },
    points = { engine = 'hood', body = 'side', tyre = 'wheel', glass = 'window' },
}

-- Repairs on the road: a mechanic uses a kit next to any car (no shop, no quote). The engine kit
-- only brings the engine up to `engineTo` % (enough to drive to a shop); the tyre kit fixes every
-- burst tyre. The kit is used up only when the job succeeds.
Config.FieldRepair = {
    enabled     = true,
    kits        = { mech_repairkit = 'engine', mech_tyrekit = 'tyre' },
    engineTo    = 60,
    maxDistance = 4.0,
    minMs       = 6000,        -- shortest a field repair may take (animation + minigame)
    games       = { engine = 'bolt', tyre = 'hold' },
    difficulty  = 2,
    xp          = 5,
}

-- OBD scanner: used next to a car (or sitting in it) it reads a diagnostic report: condition, wear
-- and the next service, fault codes, performance parts, nitro and the car's service book.
Config.Obd = {
    enabled      = true,
    item         = 'mech_obd',
    mechanicOnly = false,     -- true: only mechanics (of any workshop) can read a car
    maxDistance  = 4.0,
    scanMs       = 3500,      -- the scan with the device in hand; the report opens after it
    history      = 8,         -- invoices in the service book
    misfireAt    = 45,        -- engine health % at or below which the misfire code shows
    overheatAt   = 25,        -- ... the overheating code
    bodyAt       = 40,        -- body health % for the body damage finding
}

-- Underground workshop (a location with `illegal = true`: /mechanic_admin newillegal <id> [label]).
-- Self-service through its NPC, no blip, paid only with `payItem` (an inventory item counted as
-- money), never with bank or cash; and no money of that kind is taken at a legal shop. Nothing is
-- written down: no invoice, so no service book entry. Only there: the race nitro and the unlocked
-- ECU (catalog entries with `illegal = true`); a mechanic's OBD scan and an inspection report show
-- them as illegal. Police jobs (Config.Plates.police.jobs) are turned away; `passItem` (when set)
-- is needed to be served.
Config.Illegal = {
    enabled  = true,
    payItem  = 'black_money',
    markup   = 1.35,          -- on top of the list price (instead of the self-service markup)
    passItem = nil,           -- e.g. 'underground_card'
    society  = nil,           -- account the takings go to; nil = kept by nobody (only logged)
}

Config.SelfService = {
    enabled = true,
    markup  = 1.15,
    -- NPC mechanic vs real mechanics: while at least this many players with `job` are on duty
    -- anywhere on the server, the NPC does not serve. 0 = the NPC always works.
    disableWhenOnDuty = 1,
    -- true: the NPC leaves the shop while mechanics are on duty (comes back when they clock off)
    -- false: the NPC stays and tells the player to talk to a mechanic
    hideNpcWhenDisabled = true,
    job = 'lsc_mech', -- Highcrest's mechanic job
    countCacheMs = 15000,   -- how often the on-duty count is refreshed
    installMs = 4500,       -- the NPC works on the car this long per purchase (0 = instant)
}

-- Customer -> mechanic quotes (the customer pays)
Config.Quotes = {
    enabled          = true,
    ttlSeconds       = 120,
    customerRadius   = 15.0,
    commissionPct    = 0.15,   -- 0..0.5 of the total goes to the mechanic, the rest to the shop account
    commissionMethod = 'bank',
    maxLines         = 40,
    holdToAccept     = true,
    selfQuoteForbidden = true,   -- quoting yourself is only possible through selfQuote below
    -- A mechanic's own car: pick yourself as the customer, pay with the staff discount, no
    -- commission; the money goes to the shop and the parts are installed like any work order.
    -- ownCarOnly: only on your own car or one nobody owns (never on another player's car)
    selfQuote = { enabled = true, discount = 0.30, minGrade = 0, ownCarOnly = true },
    customerPick     = 'owner_or_nearest',
}

-- Customer orders: at a bay, a customer who is not a mechanic picks parts with the live preview
-- and sends the cart to the mechanics on duty (nothing is paid until the mechanic's quote).
-- With nobody on duty the bay points them to the NPC mechanic instead.
Config.Requests = {
    enabled    = true,
    ttlMinutes = 30,    -- an order nobody has quoted is dropped after this long
    -- the tablet: a mechanic sends the quote of an order without opening the car (the suggested
    -- price, or their own between minPct and maxPct of it); the customer approves it wherever they
    -- are (anywhere = false: only near the car). Accepted, it is a work order on the car in its bay.
    offer = { enabled = true, minPct = 0.5, maxPct = 2.0, anywhere = true },
}

Config.JobMode = {
    maxVehicleDistance = 6.0,
    notifyCustomer     = true,
}

Config.Levels = {
    enabled      = true,
    thresholds   = { 0, 500, 1500, 3500, 7000 },
    xpPerInstall = 10,
    xpPerHundred = 1,
    xpDailyCap   = 1500,
}

Config.Sessions = {
    heartbeatMs   = 15000,
    lockTtlMs     = 45000,
    maxDurationMs = 30 * 60000,
}

Config.Security = {
    rate = {
        startSession = { 2, 5000 },
        purchase     = { 6, 3000 },
        repair       = { 2, 3000 },
        service      = { 3, 3000 },
        quoteCreate  = { 3, 10000 },
        quoteRespond = { 3, 3000 },
        requestSend  = { 2, 10000 },
        odometer     = { 3, 30000 },
        stockMove    = { 8, 5000 },
        supplyOrder  = { 2, 10000 },
        craft        = { 3, 5000 },
        woTask       = { 6, 5000 },
        tablet       = { 4, 5000 },
        history      = { 6, 5000 },
        fieldRepair  = { 6, 5000 },
        obd          = { 3, 10000 },
        nitroRefill  = { 4, 5000 },
        manage       = { 6, 10000 },
        nitro        = { 20, 5000 },
        airsusp      = { 6, 3000 },
        gearbox      = { 4, 60000 },
        plateCheck   = { 12, 10000 },
        plateTool    = { 6, 30000 },
        plateQuery   = { 10, 60000 },
        anprRead     = { 12, 6000 },
        odoRoll      = { 4, 30000 },
        inspect      = { 6, 20000 },
        lift         = { 4, 5000 },
        towGarage    = { 3, 5000 },
        tow          = { 12, 5000 },
        towCall      = { 1, 60000 },
        towJob       = { 4, 10000 },
    },
    shopRadiusSlack = 4.0,
    logSuspicious   = true,
    kick            = false,
}

Config.Persistence = {
    writeFrameworkProps     = true,
    reconcileFrameworkProps = true,
    reapplyOnSpawn          = true,
    persistOnlyForOwner     = true,
    plateWaitMs             = { 500, 1500, 3500, 7000 },
    transferOnOwnerChange   = true,
    cacheSize               = 512,
}

Config.Mileage = {
    provider      = 'internal', -- 'internal' | 'none' | 'hook'
    reportEveryMs = 60000,
    maxSpeedMs    = 95.0,
    unit          = 'km',
}

-- Odometer tampering (server/mileage.lua): the tool used in the driver's seat winds the dash back
-- (`ms` of work). The ECU keeps the real distance: a mechanic's OBD scan and an inspection report
-- show both once they differ by more than `tolerance` metres. GetMileage (exports) is the dash.
Config.Odometer = { enabled = true, tool = 'odometer_tool', ms = 12000, tolerance = 1000 }

-- Inspection report (server/inspection.lua): printed by a mechanic from the OBD scan of an owned
-- car (button on the report); the item carries the report, its holder reads it or shows it to
-- the player next to them (`showDistance`).
Config.Inspection = { enabled = true, item = 'inspection_report', fee = 0, feeMethod = 'cash', showDistance = 3.0 }

-- Wear: every part wears with the distance driven since its last service (owned cars, internal
-- odometer). From `warnAt` (share of its life) the driver feels it, worst at `worstAt`; a service
-- (menu → Condition, or a work order line with the part) resets it. Each part has an `effect`:
--   power    : less engine power (penalty = share lost at worst); `damage` = engine health lost
--              per km driven once the part is overdue (neglect hurts the engine)
--   brakes / shift / grip : weaker brakes / slower gear changes / less grip (penalty = share lost)
--   misfire  : short power cuts with a pop while on the throttle (penalty = how often at worst)
--   overheat : the engine heats up under load; hot = less power and engine damage, too hot = it
--              stalls until it cools (penalty = how fast it heats at worst)
--   battery  : the engine may not start at once when you get in (penalty = chance at worst)
-- New parts: add an entry here and to `order` (wear rows are stored per part), a `svc_<id>` text
-- in the locales and the item to the inventory.
Config.Wear = {
    enabled = true,
    warnAt  = 0.80,
    worstAt = 1.30,
    order   = { 'oil', 'plugs', 'coolant', 'battery', 'brakes', 'clutch', 'tyres' },
    parts = {
        oil     = { lifeKm = 600,  price = 350, item = 'mech_oil',     point = 'hood',  effect = 'power',    penalty = 0.12, damage = 25 },
        plugs   = { lifeKm = 1000, price = 300, item = 'mech_plugs',   point = 'hood',  effect = 'misfire',  penalty = 1.0 },
        coolant = { lifeKm = 1200, price = 280, item = 'mech_coolant', point = 'hood',  effect = 'overheat', penalty = 1.0 },
        battery = { lifeKm = 2500, price = 420, item = 'mech_battery', point = 'hood',  effect = 'battery',  penalty = 0.7 },
        brakes  = { lifeKm = 900,  price = 450, item = 'mech_pads',    point = 'wheel', effect = 'brakes',   penalty = 0.35 },
        clutch  = { lifeKm = 1500, price = 900, item = 'mech_clutch',  point = 'hood',  effect = 'shift',    penalty = 0.50 },
        tyres   = { lifeKm = 800,  price = 600, item = 'mech_tyreset', point = 'wheel', effect = 'grip',     penalty = 0.15 },
    },
    -- symptoms (client/drivemods.lua)
    misfire  = { everyMs = { 9000, 2500 }, cutMs = { 180, 420 }, power = 0.25 },  -- interval / length at warnAt .. worstAt
    overheat = { heatPerSec = 0.035, coolPerSec = 0.05, hotAt = 0.85, stallAt = 1.0, hotPower = 0.6, damagePerSec = 6.0, stallMs = 9000 },
    battery  = { crankMs = { 1200, 3500 } },
}

Config.Stats = {
    normalize = {
        spd = { min = 30.0, max = 70.0 },
        acc = { min = 0.10, max = 0.45 },
        hdl = { min = 1.5,  max = 3.5 },
        brk = { min = 0.5,  max = 1.6 },
    },
    offroadByType  = { automobile = 0.55, bike = 0.7 },
    durabilityBase = 1.0,
    ratingMult     = 15.13,
    classes        = { { 'S', 500 }, { 'A', 400 }, { 'B', 300 }, { 'C', 0 } },
}

Config.Blips = { enabled = true, sprite = 72, color = 5, scale = 0.8, category = 'Vehicles' }

Config.Npc = {
    enabled         = true,
    model           = 's_m_y_xmech_02',
    spawnDistance   = 40.0,
    despawnDistance = 55.0,
    scenario        = nil,  -- idle scenario name; leave nil until verified in game
    talkAnim        = nil,  -- { dict, clip } body animation while talking; leave nil until verified in game
    -- Lip movement while a subtitle line is being spoken (verified: refs anim list + art_microphone).
    talkFacial      = { dict = 'mp_facial', clip = 'mic_chatter' },
    typeMsPerChar   = 28,   -- subtitle typing speed
    idleChatterMs   = 18000, -- the mechanic says something if the player does nothing this long (0 = off)
}

-- Mechanic tablet: everything the shop is doing, in one screen. Opened by the item (any
-- inventory aty_lib knows), the command, or the key (empty = no key).
-- Nitro: a kit fitted in the menu (Performance → Nitro). How full it is lives on the server per
-- plate; holding the key burns it, a Nitro Bottle used next to the car fills it up again.
Config.Nitro = {
    enabled  = true,
    command  = 'atymech_nos',      -- key mapping (players can rebind it in the GTA settings); a new name
    key      = 'LMENU',            -- makes a new default key reach players who had saved the old one
    -- per kit size: seconds of boost from full, extra torque while boosting (1.0 = stock)
    sizes    = { [1] = { seconds = 6, power = 0.6 }, [2] = { seconds = 10, power = 0.8 }, [3] = { seconds = 14, power = 1.15 } },   -- 3: race nitro (illegal)
    minSpeed = 2.0,                -- m/s; no boost from a standstill
    bottle   = 'mech_nitro_bottle',
    refillMs = 4000,
    refillDistance = 3.5,
    screenFx = 'RaceTurbo',        -- screen effect while boosting ('' = none)
    flames   = true,               -- the game's nitrous exhaust flames
}

-- Stance / rim fit (ranges and steps: the 'stance' / 'wheelfit' categories in config/catalog.lua).
-- Camber in degrees (negative = top of the wheel in), track in mm per side, lowering in mm, rim
-- width / size in % of the rim's own (aftermarket rims only). Visual only: every client applies
-- them to the cars around it (the game resets wheel offsets every frame).
Config.Stance = {
    distance = 60.0,
    camberSign = 1,                -- flip to -1 if negative camber leans the wheels out in game
}

-- Engine sound swap (Performance → Engine sound): the car sounds like another model. Every client
-- applies it to the cars around it. Entries are vehicle model names (their engine audio).
Config.EngineSounds = {
    'adder', 'zentorno', 't20', 'nero', 'osiris', 'tempesta', 'turismor', 'italigtb', 'infernus', 'entityxf',
    'sultanrs', 'jester4', 'zr350', 'calico', 'euros', 'vectre', 'comet2', 'futo', 'elegy', 'banshee2',
    'dominator3', 'gauntlet4',
}

-- Anti-lag: letting go of the throttle at high revs pops the exhaust with a flame (seen by everyone).
Config.AntiLag = { rpm = 0.72, cooldownMs = 160, chance = 0.75, scale = 1.0 }

-- Handling profiles (Performance → Driving profile), applied by the driver on top of the car's own
-- handling: { field = { 'mul' | 'add', value } } on CHandlingData. Restored when the driver leaves.
Config.HandlingProfiles = {
    [1] = { -- grip
        fTractionCurveMax = { 'mul', 1.12 }, fTractionCurveMin = { 'mul', 1.10 }, fTractionLossMult = { 'mul', 0.85 },
        fLowSpeedTractionLossMult = { 'mul', 0.8 }, fBrakeForce = { 'mul', 1.08 },
    },
    [2] = { -- drift
        fTractionCurveMax = { 'mul', 0.90 }, fTractionCurveMin = { 'mul', 0.72 }, fTractionCurveLateral = { 'mul', 1.25 },
        fLowSpeedTractionLossMult = { 'mul', 1.35 }, fSteeringLock = { 'mul', 1.30 }, fTractionBiasFront = { 'mul', 0.92 },
        fInitialDriveForce = { 'mul', 1.06 },
    },
}

-- Dyno (menu, Performance page): the peak comes from the game's drive force of the car with its
-- mods, its top speed and mass; `scale` tunes the numbers to taste (1.0 = the raw figure).
Config.Dyno = {
    enabled = true,
    scale   = 1.5,
    redline = 7500,     -- rpm at the top of the graph
    fromRpm = 1500,     -- where the pull starts
    peakAt  = 0.85,     -- share of the rev range where power peaks
    points  = 24,
    pullMs  = 6000,     -- one pull (the revs climb with the graph)
    leadMs  = 900,      -- two throttle blips before the pull (0 = straight into it)
}

-- Car lift and jack for work orders (client/lift.lua). A bay with `lift = true` (config/locations.lua)
-- gets the two-post lift; lines of the `required` categories need the car up there. The jack goes
-- under the side for wheel lines while the car is down. headingOffset turns the lift prop. Going up
-- the car is lined up with the bay (its centre and heading) and rises onto the arm pads.
Config.Lift = {
    enabled  = true,
    model    = 'imp_prop_impexp_postlift',
    modelUp  = 'imp_prop_impexp_postlift_up',
    headingOffset = 0.0,
    height   = 1.3,       -- metres the car goes up when the arm height cannot be read from the model
    clearance = 0.15,     -- underbody above the bottom of the wheels: where the arm pads touch
    armHeight = nil,      -- pads' height above the floor (m) in the raised model; nil = measured in game
    ms       = 4000,
    anim     = { 'mini@repair', 'fixing_a_ped' },   -- working under the raised car
    required = { trans = true, exhaust = true, susp = true },
}
Config.Jack = { enabled = true, model = 'prop_carjack', lift = 0.08, roll = 2.5 }

-- Launch control (Performance → Launch Control): standing still, hold the brake and the throttle;
-- the revs hold at `rpm` (no burnout). Let go of the brake: `power` more torque for `ms`.
Config.LaunchControl = { rpm = 0.72, power = 0.35, ms = 1800, pops = true }

-- ECU map (Performance → ECU Map, shared/ecu.lua): boost, ignition timing and fuel mixture give
-- power and stress (0..1, from the `fx` of the category's settings in config/catalog.lua).
-- Stress wears the engine parts faster; past `knockAt` the engine knocks at full load (a short
-- power cut and engine damage), past `blowAt` a knock with a hot engine can blow it (a repair).
-- The OBD reads P0325 from `knockAt`.
Config.Ecu = {
    wearMul   = 2.0,                     -- distance on wearParts x (1 + stress * wearMul)
    wearParts = { oil = true, plugs = true, coolant = true, clutch = true },
    knockAt   = 0.5,
    knock     = { everyMs = { 12000, 3000 }, cutMs = 220, damage = 15.0, floor = 120.0 },  -- every: at knockAt .. at full stress
    blowAt    = 0.85,
    blowChance = 0.12,                   -- per knock, with the engine hot (worn coolant)
}

-- Air suspension (Performance → Air Suspension): the driver steps the ride height with the keys
-- (players can rebind them in the game's key settings). levels = mm on top of the car's stance.
Config.AirSuspension = {
    levels  = { -70, -35, 0, 35 },
    default = 3,
    keyUp   = 'PAGEUP',
    keyDown = 'PAGEDOWN',
    speed   = 60,      -- mm per second while it moves
}

-- Manual gearbox (Performance → Manual Gearbox): sequential shifting on the car you drive; its
-- owner can switch back to automatic. Keys can be rebound in Settings → Key Bindings → FiveM.
-- The game stops shifting by itself through the handling flag CF_GEARBOX_MANUAL (game build 3095+,
-- the car's handling.meta must have strAdvancedFlags); other cars are held in gear every frame.
Config.Gearbox = {
    keyUp = 'LSHIFT', keyDown = 'LCONTROL', keyMode = 'F9',
    shiftMs  = 160,                       -- the drive is cut while a gear goes in
    limiter  = { rpm = 0.985, cutMs = 90, -- rev limiter: a short throttle cut at the redline
                 abuseMs = 5000, engine = 20.0, wear = { part = 'plugs', meters = 250 } },
    stall    = { rpm = 0.22, ms = 1200, minGear = 2,          -- lugging in 2nd and up
                 launchGear = 3, launchMs = 700, crankMs = 900 }, -- pulling away in 3rd and up
    overRev  = { rpm = 1.06, engine = 80.0, wear = { part = 'clutch', meters = 600 } }, -- a downshift past the redline
    revMatch = { gap = 0.15, jolt = 0.06 }, -- a downshift without a throttle blip: speed lost, a jolt
}

-- Plates (server/plates.lua, shared/plates.lua).
--   Custom plate text: Cosmetics → Plates → Plate text, bought like any part; the plate really
--   changes (ownership, garage, keys, service book, every table below) when the car leaves the
--   menu / work order, so a preview never touches a record.
Config.Plates = {
    minLen = 2, maxLen = 8,         -- the game's plate holds 8 characters
    price  = 6500,                  -- custom plate text (the self-service markup applies on top)
    -- upper case; matched anywhere in the plate, digits read as letters (5 = S, 0 = O, 1 = I …)
    blocked = { 'FUCK', 'SHIT', 'CUNT', 'NIGG', 'FAGG', 'PUSSY', 'BITCH', 'WHORE', 'RAPE', 'NAZI', 'HITLER',
        'SIKTIR', 'SIKIS', 'SIKER', 'YARRAK', 'YARAK', 'ORUSPU', 'ORSPU', 'AMCIK', 'AMINA', 'AMINI', 'PEZEVENK',
        'KAHPE', 'IBNE', 'GAVAT', 'GERIZEKALI', 'SEREFSIZ' },
    blockedExact = { 'SIK', 'AMK', 'AQ', 'GOT', 'PIC', 'OC', 'MAL', 'DICK', 'COCK', 'ASS', 'SEX' },
    reserved = { 'TOW', 'LSPD', 'BCSO', 'SAHP', 'POLICE', 'POLIS', 'EMS', 'ADMIN', 'STAFF' },
    -- tables whose plate column follows a renamed car (missing ones are skipped). The garage
    -- (aty_garage_v2 RenamePlate) and aty_weaponrealism (UpdatePlate) move their own rows.
    follow = {
        { 'aty_mechanic_builds', 'plate' }, { 'aty_mechanic_invoices', 'plate' }, { 'aty_mechanic_ledger', 'plate' },
        { 'aty_mechanic_nitro', 'plate' }, { 'aty_mechanic_quotes', 'plate' }, { 'aty_mechanic_wear', 'plate' },
        { 'aty_mechanic_wear_parts', 'plate' }, { 'aty_mechanic_workorders', 'plate' },
        { 'dv3_mileage', 'plate' }, { 'dv3_finance_contracts', 'plate' }, { 'dv3_vehicle_history', 'plate' }, { 'dv3_listings', 'plate' },
        { 'vehicle_installments', 'plate' }, { 'aty_housing_furniture_boxes', 'plate' },
        { 'mdt_vehicle_bolos', 'plate' }, { 'mdt_vehicle_notes', 'plate' }, { 'mdt_vehicle_photos', 'plate' },
        { 'aty_mechanic_anpr', 'plate' }, { 'aty_mechanic_vins', 'plate' }, { 'aty_mechanic_odometer', 'plate' }, { 'aty_mechanic_inspections', 'plate' },
    },
    reserveMinutes = 120,           -- a bought plate text is held for its car until it is settled
    -- Plates come off and go on with a screwdriver. A plate that came off is an item carrying its
    -- text; any plate fits a car whose plate is off, so a plate can be swapped or stolen. A fake
    -- plate kit makes an unregistered text. The car's real plate is kept on the car
    -- ('aty_mechanic:realPlate'): garages refuse a car not wearing it, the police query sees it.
    tool      = 'screwdriver',
    plateItem = 'license_plate',
    fakeItem  = 'fake_plate',
    removeMs  = 6000, fitMs = 4500,
    reach     = 4.0,                -- metres from the car's middle
    fakeFormat = 'DDLLLDDD',        -- D digit, L letter: the game's own plate style
    -- the police query: a target on any car and a command with a typed plate
    police = { jobs = { 'police', 'bcso', 'sasp' }, command = 'platecheck' },
    -- the chassis number (server/vin.lua): the police read it at the car ("Check the VIN"), it gives
    -- the car's real plate and owner whatever plate it wears; an angle grinder scratches it off
    vin = { grinder = 'angle_grinder', checkMs = 4000, scratchMs = 9000 },
}

-- ANPR plate readers (server/anpr.lua, client/anpr.lua). The patrol car's reader: a police unit in
-- a car turns it on with /anpr (or the key) and its front / rear cameras read the cars they see.
-- Fixed cameras: an admin places them in game (/mechanic_anpr add <label> | list | remove <id>);
-- a flagged car driving past alerts the police on duty. Flags: noplate, fake (a fake plate kit's plate),
-- wrongcar (a plate from another kind of car), impound, bolo (aty_mdt), fines.
Config.Anpr = {
    enabled  = true,
    mdt      = 'aty_mdt',          -- BOLOs on the plate (exports GetVehicleBolo); nil: none
    dispatch = 'aty_dispatchv2',   -- fixed-camera alerts go there when it runs; else a notice + blip
    code     = '10-28',
    alert    = { bolo = true, fake = true, wrongcar = true, noplate = true, impound = true },
    radius   = 18.0,               -- a fixed camera reads cars this close to it
    scanMs   = 1500,
    repeatSeconds = 90,            -- one read per car and camera in this time
    cacheSeconds  = 30,            -- register reads per plate
    keepDays = 14,
    logBlank = true,               -- log cars with no plate passing a fixed camera
    blip     = { sprite = 604, colour = 1, scale = 0.8, seconds = 60 },
    camBlips = true,               -- police see the fixed cameras on the map
    unit = {
        enabled = true, command = 'anpr', key = '',
        range = 40.0, rearRange = 25.0, cone = 0.93,   -- cone: cos of the half angle in front / behind
        everyMs = 700, repeatSeconds = 30,             -- a car is read again by the same unit after this
    },
}

-- Air intake (Performance → Air Intake): extra engine torque per stage, applied by the driver.
Config.Intake = { power = { 0.03, 0.06, 0.09 } }

-- Shop management from the tablet (server/management.lua): campaigns, discount codes, shop level.
Config.Management = {
    enabled   = true,
    minGrade  = 3,          -- job grade that manages the shop
    maxPct    = 50,         -- campaign / code % cap
    maxAmount = 25000,      -- fixed-amount code cap
    maxDays   = 30,
    maxActive = 10,         -- live campaigns + codes per shop
    levels = {
        max  = 5,
        cost = { [2] = 25000, [3] = 60000, [4] = 120000, [5] = 250000 },   -- paid from the society account
        -- shown on the tablet; level-locked parts (catalog `locks`) unlock for self-service
        perks = { [2] = 'lvl_perk_2', [3] = 'lvl_perk_3', [4] = 'lvl_perk_4', [5] = 'lvl_perk_5' },
    },
}

-- Grade permissions (server/perms.lua): the defaults come from the settings above (Stock /
-- Supply / Management / Quotes.selfQuote); a grade >= bossGrade can change them per workshop on the
-- tablet (Management → Permissions).
Config.Permissions = { bossGrade = 4, maxGrade = 10 }

Config.Tablet = {
    -- 'vi'  : GTA VI tablet device (bezel, status bar, sunset wallpaper, list nav)
    -- 'aty' : ATY UI kit panel (nav rail, tables, mouse first)
    theme   = 'vi',
    item    = 'mech_tablet',
    command = 'mechtablet',
    key     = '',
    historyLimit = 25,
    remoteOrder  = true,           -- supply orders from the tablet (same grade rule as the terminal)
    prop    = 'prop_cs_tablet',
    anim    = { dict = 'amb@code_human_in_bus_passenger_idles@female@tablet@base', clip = 'base' },
}

-- ── Towing ──────────────────────────────────────────────────────────────────
-- Job vehicles from a workshop's garage point (config/locations.lua: garage + garageSpawn), the
-- flatbed with a ramp, a winch and straps, the hook trucks, player tow calls (/calltow), NPC
-- missions and the impound lot (aty_garage_v2). Files: server/tow.lua, server/towjobs.lua,
-- client/tow.lua, client/towjobs.lua.
Config.Tow = {
    enabled = true,
    vehicles = {   -- what the garage hands out (model names checked against the game's list)
        { model = 'flatbed',   kind = 'flatbed', labelKey = 'tow_v_flatbed',   minGrade = 0 },
        { model = 'towtruck',  kind = 'hook',    labelKey = 'tow_v_towtruck',  minGrade = 0 },
        { model = 'towtruck2', kind = 'hook',    labelKey = 'tow_v_towtruck2', minGrade = 0 },
    },
    deposit       = 500,      -- taken when a job vehicle goes out, given back when it comes back
    depositMethod = 'bank',
    platePrefix   = 'TOW',
    returnRadius  = 25.0,     -- how close to the garage point a job vehicle must be to be returned
    flatbed = {
        bed        = vector3(0.0, -2.35, 0.55),  -- a carried car's centre: y along the truck, z = bed surface
        rearInset  = 0.35,     -- the bed's end, in from the truck's rear edge
        ramp       = 'imp_prop_flatbed_ramp',
        rampLength = 4.2,      -- metres the ramp reaches back (when the model's own length cannot be read)
        rampNative = true,     -- the ramp model is built sloped (its own height = the bed's): turned, not tilted
        rampYaw    = nil,      -- nil = from the model's shape; 0 / 90 / 180 turn the ramp by hand
        rampPitchSign = 1,     -- -1 if the ramp tilts the wrong way
        rampOffset = vector3(0.0, 0.0, 0.0),   -- nudge the ramp (x side, y along, z up)
        winch      = vector3(0.0, 0.2, 1.35),    -- the winch drum (rope start), relative to the truck
        winchSpeed = 0.75,     -- metres per second
        maxReach   = 9.0,      -- how far behind the ramp a car can be hooked
        controlAt  = 1.6,      -- the control panel spot: left of the truck, this far in from its rear edge
    },
    hook = { reach = 6.0, gap = 0.8 },  -- the game's own hook; reach: how far a car may be when it is reported hooked
    cones = { models = { 'prop_roadcone02a', 'prop_barrier_work05' }, max = 6, reach = 4.0 },  -- carried in the hands, put down where you look
    -- players call a tow truck; the mechanic who takes it bills the caller when it is done
    calls = {
        enabled = true, command = 'calltow', ttlMinutes = 15, maxOpen = 20,
        base = 350, perKm = 60,             -- fee: base + distance from the workshop
        commissionPct = 0.30, method = 'bank',
    },
    -- NPC jobs: a broken-down car somewhere on the road; fix it there or bring it in
    missions = {
        enabled = true, minDistance = 600.0, maxDistance = 2200.0, ttlMinutes = 25, cooldownSeconds = 20,
        models = { 'blista', 'asea', 'premier', 'ingot', 'primo', 'stanier', 'emperor', 'washington', 'tailgater', 'futo', 'panto', 'glendale', 'regina', 'asterope', 'fugitive' },
        peds   = { 'a_m_y_business_01', 'a_f_y_business_01', 'a_m_m_business_01', 'a_m_y_hipster_01', 'a_f_y_hipster_01', 'a_m_m_farmer_01' },
        types = {   -- fix: jump (jump start at the hood) | tyre (tyre kit) | tow (to the workshop) | scrap (to the scrapyard)
            battery = { weight = 3, fix = 'jump',  pay = { 350, 600 } },
            tyre    = { weight = 3, fix = 'tyre',  pay = { 300, 500 } },
            engine  = { weight = 2, fix = 'tow',   pay = { 600, 950 } },
            crash   = { weight = 2, fix = 'tow',   pay = { 700, 1100 } },
            scrap   = { weight = 1, fix = 'scrap', pay = { 500, 800 }, salvage = { scrap = 3, steel = 2 } },
        },
        perKm      = 40,      -- added for the distance driven out
        shopShare  = 0.25,    -- share of the pay that goes to the workshop account
        xp         = 15,
        fixMs      = 7000,    -- shortest an on-site fix may take
        dropRadius = 20.0,    -- how close to the workshop / scrapyard a towed car must be unloaded
        scrapyard  = vector3(2397.4, 3089.4, 48.2),   -- placeholder: check it in game
    },
    -- impound: an owned car brought to an impound garage of aty_garage_v2 (its spawn point)
    impound = {
        enabled = true,
        jobs = { police = 0, bcso = 0, sasp = 0 },   -- these jobs (lowest grade) may impound too
        mechanicGrade = 2,                    -- mechanics from this grade
        radius = 25.0, minutes = 1440, earlyFee = 1500, lateFee = 750,
        pay = 300, reason = 'Towed by a tow truck',
    },
}

Config.Admin = {
    frameworkLevels = { 'admin', 'god' },
    ace             = 'aty_mechanic.admin',
}

Config.Ledger = { retentionDays = 120 }
