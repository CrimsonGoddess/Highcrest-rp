Config = {}

-- UI language: 'tr' | 'en'. Must match the dictionaries in web/src/i18n/locales.
Config.Language = 'en'

-- Opening the menu ----------------------------------------------------------------
Config.Command = 'billing' -- chat command that opens the menu
Config.AdminCommand = 'billingadmin' -- separate admin panel (game admins only); false/nil = no command
Config.Keybind = 'F7' -- key that opens the menu; false = do not register a key mapping

-- Quick invoice: a single compact screen instead of the whole menu.
-- `/quickbill` opens it with nearby players; `/quickbill 12` preselects ID 12.
-- Players can rebind the key in Settings > Key Bindings > FiveM.
Config.QuickBill = {
    enabled = true, -- false = no /quickbill command (the target option then opens the full menu)
    command = 'quickbill', -- chat command and key mapping name
    keybind = 'F6', -- false = no key mapping
    fromTarget = true, -- the target "bill player" option opens the quick panel instead of the full menu
    -- Only used when requireSignature is on. true = the quick panel signs with
    -- the player's name (no drawing); false = show a small signature pad in the panel.
    autoSign = true,
}

-- Invoice forgery ---------------------------------------------------------------
-- Optional crime loop. Forge a fake invoice (minigame -> quality) at the workshop,
-- or anywhere with a forgery kit at a lower quality ceiling. Cash it at the broker
-- (dirty money, instant, may tip off the police) or file it as a tax refund (clean
-- bank money after an audit window in which police / government can flag it).
-- Set the coordinates before enabling: stand on the spot and type /billingcoords.
Config.Forgery = {
    enabled = true,
    -- Test mode for trying it alone: skips the police requirement, the forge cooldown and
    -- the daily limit, and shortens the tax audit window to 2 minutes. Turn OFF for live.
    testMode = false,
    minPolice = 2, -- on-duty police needed to cash a forged invoice
    policeJobs = { police = true }, -- jobs that count as police and receive alerts
    alertSeconds = 120, -- built-in alert only (alert = nil): how long the blip stays on police maps
    -- Police alert hook, called on the server. Send it to your dispatch script here.
    -- Left empty, no alert is sent; set `alert = nil` for the built-in notification + blip.
    -- data = {
    --     kind       = 'broker' | 'tax',  -- broker sale / caught tax refund claim
    --     title      = string,            -- short alert title
    --     message    = string,            -- detail (company name / claimant name)
    --     source     = number | nil,      -- suspect's server id (nil when offline)
    --     ped        = number | nil,      -- suspect's ped (server entity handle)
    --     netId      = number | nil,      -- network id of that ped
    --     coords     = vector3,           -- suspect's position (event location when offline)
    --     heading    = number | nil,      -- suspect's heading
    --     name       = string,            -- character name
    --     identifier = string | nil,      -- character identifier (citizenid)
    --     location   = vector3,           -- where it happened (broker / tax office)
    --     jobs       = string[],          -- police job names (policeJobs)
    --     ref, company, amount            -- the forged document
    -- }
    alert = function(data)
    end,

    items = {
        paper = 'paper', -- consumed per forgery
        kit = 'forgery_kit', -- required; may break after a use
        forged = 'forged_invoice', -- the forged document
        template = 'receipt', -- a real invoice copy of the same company clones it (quality bonus)
        payout = 'black_money', -- what the broker pays with
    },

    forge = {
        -- Full quality here. `ped` stands a forger at the desk (false = no ped).
        workshop = {
            coords = vector3(229.47, -22.37, 74.99),
            heading = 160.3,
            radius = 1.5,
            label = 'Forgery desk',
            ped = 'g_m_m_armboss_01',
        },
        kitAnywhere = true, -- using the kit item opens the desk anywhere
        workshopMaxQuality = 100,
        kitMaxQuality = 70, -- quality ceiling away from the workshop
        kitBreakChance = 0.15, -- chance the kit breaks after a use
        minValue = 500, maxValue = 5000, -- face value range of a forged invoice
        minSeconds = 10, -- a desk session shorter than this is rejected
        serialSeconds = 6, -- how long the serial number stays visible before it must be typed
        cooldownMinutes = 10,
        dailyLimit = 5, -- forged invoices per character per day
        templateBonus = 15, -- quality added when cloning a real invoice copy
    },

    broker = {
        -- vector4(x, y, z, heading) list; one is active at a time.
        -- Default: the aty_inventory Black Market spot. Add more to make the broker move.
        locations = {
            vector4(309.09, -913.75, 56.46, 0.0),
        },
        rotateMinutes = 60, -- move to the next location this often (0 = never)
        ped = 's_m_y_dealer_01',
        minQuality = 35, -- below this the broker refuses (and may call it in)
        rate = { min = 0.25, max = 0.45 }, -- share of face value, scaled by quality
        alertBelow = 55, -- sales under this quality can tip off the police
        alertChance = 0.35,
        -- Per character, rolling windows. `sales` = documents, `amount` = money received.
        -- Remove a line (or a field) to drop that limit.
        limits = {
            hour = { sales = 3, amount = 8000 }, -- last 60 minutes
            day = { sales = 8, amount = 25000 }, -- last 24 hours
        },
    },

    tax = {
        coords = vector3(-544.83, -204.11, 38.22), -- City Hall desk
        radius = 1.5,
        label = 'Tax refunds',
        rate = { min = 0.60, max = 0.80 }, -- share of face value, scaled by quality
        auditMinutes = 30, -- claims wait this long in the audit queue before paying out
        auditPermission = 'city', -- Config.Permissions key whose holders see the audit queue
        -- Automatic check when nobody audits in time:
        -- catch chance = base - quality * perQuality (+ cloned), clamped 5%-95%
        detection = { base = 0.85, perQuality = 0.008, cloned = 0.25 },
        -- Same rolling limits for refund claims (amount = refunds claimed).
        limits = {
            hour = { sales = 2, amount = 8000 },
            day = { sales = 5, amount = 20000 },
        },
    },

    -- Forensic lab: police analyse a document they carry. The verdict is stored
    -- once per document (no re-rolling). A forged verdict marks it caught.
    lab = {
        coords = vector3(442.17, -996.07, 30.69), -- MRPD evidence room (qb-policejob)
        radius = 1.5,
        label = 'Evidence lab',
        seconds = 30, -- analysis time
        -- catch chance = base - quality * perQuality (+ cloned), clamped to min..max.
        -- Defaults: a flawless forgery slips through ~10% of the time, a fair one ~6%, a poor one ~4%.
        detection = { base = 1.0, perQuality = 0.001, cloned = 0.03, min = 0.9, max = 0.98 },
    },
}

-- Billing licences ---------------------------------------------------------------
-- When enabled, players must apply at the licence office before they can bill:
-- a personal licence for their own invoices, a business licence (boss / `manage`
-- grade applies) for invoices in the society's name. Applications are reviewed
-- in the admin panel (/billingadmin). Server staff are never blocked.
Config.License = {
    enabled = false, -- false = no licence requirement; billing works as before
    personal = true, -- personal invoices need a licence
    society = true, -- society invoices need a business licence
    reapplyCooldownHours = 24, -- wait after a rejection before applying again (0 = none)
    office = {
        label = 'City Hall · Billing licences', -- office name; used as the blip label when blip.label is not set
        coords = vector3(-544.83, -204.11, 38.22), -- City Hall licence desk location (vector3)
        heading = 180.0, -- ped heading in degrees (used only when ped is set)
        radius = 1.5, -- target zone radius
        targetLabel = 'Billing licence', -- target option label
        targetIcon = 'fas fa-file-signature', -- target option icon class
        blip = { sprite = 407, color = 0, label = 'Billing licences' }, -- false = no blip
        ped = false, -- e.g. 'a_m_y_business_01' to stand a clerk at the desk
    },
}

-- Appearance --------------------------------------------------------------------
Config.UI = {
    accent = nil, -- accent colour as '#rrggbb'; nil = the UI's own colour
    currency = '$', -- symbol shown next to amounts
}

-- Tablet in hand while the full menu is open (not the compact citizen menu), like an MDT.
Config.Tablet = {
    enabled = true,
    prop = {
        model = 'prop_cs_tablet',
        bone = 28422, -- SKEL_R_Hand
        offset = vec3(0.03, 0.02, -0.02),
        rotation = vec3(10.0, 0.0, 0.0),
    },
    animation = {
        dict = 'amb@code_human_in_bus_passenger_idles@female@tablet@idle_a',
        anim = 'idle_a',
        flag = 49, -- loop, upper body only, player can still move
    },
}

-- Economy -------------------------------------------------------
Config.Economy = {
    minAmount = 1, -- smallest invoice amount
    maxAmount = 250000, -- largest invoice amount

    vatRate = 18, -- percent; company invoices only
    vatToSociety = true, -- whether VAT goes to the society account

    commissionRate = 5, -- percent of a company invoice paid to the issuer as commission

    defaultDueDays = 3, -- default days until due
    maxDueDays = 14, -- maximum days until due

    interestRate = 2, -- percent per overdue day (0 = no interest)

    -- Partial payments (instalments) ----------------------------------------------------
    -- When enabled, part of a debt can be paid and the rest left open. Money
    -- goes to the creditor immediately with each instalment; the invoice does
    -- not have to be fully closed first.
    --
    -- Interest accrues on the remaining principal: paying half means paying half
    -- the interest. Accrued interest is never refunded, otherwise a debtor could
    -- pay the full principal and skip the interest.
    partial = {
        enabled = true, -- false = only full payments are accepted
        -- Smallest single instalment. Very small instalments bloat the payment
        -- records and let debtors stall interest at almost no cost.
        minAmount = 50,
        -- If an instalment would leave less than this outstanding, it is rejected
        -- and the full amount is required. (Otherwise $1 leftovers would stay open forever.)
        minRemaining = 25,
    },

    autopayEnabled = false, -- collect overdue invoices from the bank automatically
    autopayAfterDays = 7, -- days past due before auto-collection
}

-- Form -----------------------------------------------------------------------
Config.Form = {
    requireSignature = true, -- invoices must be signed before they are sent
    maxItems = 12, -- max line items per invoice
    maxDescription = 120, -- max length (characters) of a line description
    maxNotes = 240, -- max length (characters) of notes
    acceptTimeout = 30, -- seconds to answer an incoming invoice prompt (0 = no timeout)
    -- The prompt offers Pay now / Pay later. With allowDecline = false the receiver
    -- cannot refuse an invoice (the server enforces it) and a timeout counts as Pay later;
    -- with true a Decline link is shown and a timeout declines.
    allowDecline = false,
    designs = { 'modern', 'classic', 'compact' }, -- invoice layouts offered
}

-- Permissions -------------------------------------------------------------------
-- Each table maps job name -> minimum grade required. A job that is not listed
-- does not have that permission. The grade is checked on the server for EVERY action.
Config.Permissions = {
    -- Whether everyone may issue personal invoices (in their own name)
    personalForEveryone = true,

    -- Issue invoices in the society's name
    society = {
        police = 0,
        ambulance = 0,
        mechanic = 0,
    },
    -- Cancel invoices they issued
    cancel = {
        police = 2,
        ambulance = 2,
        mechanic = 2,
    },
    -- View city-wide invoices
    city = {
        police = 4,
    },
    -- Inspect players
    inspect = {
        police = 3,
    },
    -- Suspend / restore a player's or a society's right to issue invoices
    suspend = {
        police = 2,
    },
    -- Admin panel (all invoices, player balances). Game admins (Config.AdminGroups)
    -- always see it; any job -> grade added here can see it too.
    admin = {},
    -- Edit company info (name/address/logo) and invoice templates
    manage = {
        police = 4,
        ambulance = 4,
        mechanic = 4,
    },
}

-- Admins: the game's OWN admin permissions are used; no extra ace is needed.
-- qb-core: QBCore.Config.Server.Permissions seviyeleri (god / admin / mod)
-- es_extended: oyuncunun grubu (superadmin / admin ...)
-- A player with one of these levels passes every check and sees the admin panel.
Config.AdminGroups = { 'god', 'admin', 'superadmin' }

-- Optional: also grant admin through an ace (e.g. 'aty_billing.admin').
-- nil = only the game permissions above apply.
Config.AdminAce = nil

-- Companies ------------------------------------------------------------------
-- `account`: the account name in qb-management / qb-banking / esx_addonaccount.
-- displayName / address / logo are starting values. Once edited from the Business
-- screen they are written to the database and replace the values here.
-- Keys are job names. Jobs your server does not have are simply never used;
-- rename a key to match your own job (e.g. 'uwu' instead of 'catcafe').
Config.Societies = {
    -- Emergency services
    police = {
        label = 'LSPD',
        account = 'police',
        displayName = 'Los Santos Police Department',
        address = 'Vespucci Blvd. 1, Los Santos',
        logo = '',
    },
    bcso = {
        label = 'BCSO',
        account = 'bcso',
        displayName = "Blaine County Sheriff's Office",
        address = 'Paleto Bay',
        logo = '',
    },
    sasp = {
        label = 'SASP',
        account = 'sasp',
        displayName = 'San Andreas State Police',
        address = 'Los Santos',
        logo = '',
    },
    ambulance = {
        label = 'Pillbox Medical',
        account = 'ambulance',
        displayName = 'Pillbox Hill Medical Center',
        address = 'Strawberry Ave. 4, Los Santos',
        logo = '',
    },

    -- Mechanics
    lsc_mech = { -- Highcrest's mechanic job
        label = 'LS Customs',
        account = 'lsc_mech',
        displayName = 'Los Santos Customs',
        address = 'Carcer Way, Burton',
        logo = '',
    },
    bennys = {
        label = "Benny's",
        account = 'bennys',
        displayName = "Benny's Original Motor Works",
        address = 'Alta St. 12, Los Santos',
        logo = '',
    },
    beeker = {
        label = "Beeker's Garage",
        account = 'beeker',
        displayName = "Beeker's Garage",
        address = 'Paleto Blvd, Paleto Bay',
        logo = '',
    },
    tow = {
        label = 'Tow Service',
        account = 'tow',
        displayName = 'Los Santos Towing',
        address = 'Davis Ave, Davis',
        logo = '',
    },

    -- Food & drink
    burgershot = {
        label = 'Burger Shot',
        account = 'burgershot',
        displayName = 'Burger Shot',
        address = 'Del Perro Blvd, Del Perro',
        logo = '',
    },
    pizzathis = {
        label = 'Pizza This',
        account = 'pizzathis',
        displayName = 'Pizza This',
        address = 'Mirror Park Blvd, Mirror Park',
        logo = '',
    },
    beanmachine = {
        label = 'Bean Machine',
        account = 'beanmachine',
        displayName = 'Bean Machine Coffee',
        address = 'Vespucci Blvd, Legion Square',
        logo = '',
    },
    catcafe = {
        label = 'UwU Café',
        account = 'catcafe',
        displayName = 'UwU Cat Café',
        address = 'Little Seoul, Los Santos',
        logo = '',
    },
    tequilala = {
        label = 'Tequi-la-la',
        account = 'tequilala',
        displayName = 'Tequi-la-la',
        address = 'Eclipse Blvd, West Vinewood',
        logo = '',
    },
    vanilla = {
        label = 'Vanilla Unicorn',
        account = 'vanilla',
        displayName = 'Vanilla Unicorn',
        address = 'Elgin Ave, Strawberry',
        logo = '',
    },

    -- Services
    taxi = {
        label = 'Downtown Cab Co.',
        account = 'taxi',
        displayName = 'Downtown Cab Co.',
        address = 'Hawick Ave, Hawick',
        logo = '',
    },
    cardealer = {
        label = 'PDM',
        account = 'cardealer',
        displayName = 'Premium Deluxe Motorsport',
        address = "Adam's Apple Blvd, Pillbox Hill",
        logo = '',
    },
    realestate = {
        label = 'Dynasty 8',
        account = 'realestate',
        displayName = 'Dynasty 8 Real Estate',
        address = 'Vinewood Blvd, Vinewood',
        logo = '',
    },
    lawyer = {
        label = 'Law Office',
        account = 'lawyer',
        displayName = 'Los Santos Law Office',
        address = 'Portola Dr, Rockford Hills',
        logo = '',
    },
}

-- Templates written to the database on first start. Managed from the UI afterwards.
Config.DefaultTemplates = {
    -- LSPD
    { society = 'police', label = 'Speeding ticket', amount = 800, description = 'Exceeding the speed limit' },
    { society = 'police', label = 'Parking fine', amount = 350, description = 'Illegal or obstructive parking' },
    { society = 'police', label = 'Running a red light', amount = 600, description = 'Failing to stop at a red light' },
    { society = 'police', label = 'Reckless driving', amount = 1500, description = 'Driving that put others in danger' },
    { society = 'police', label = 'Driving without a licence', amount = 1200, description = 'Driving without a valid licence' },

    -- EMS
    { society = 'ambulance', label = 'Medical treatment', amount = 500, description = 'On-site treatment by EMS' },
    { society = 'ambulance', label = 'Ambulance transport', amount = 400, description = 'Patient transport to hospital' },
    { society = 'ambulance', label = 'Hospital stay', amount = 1200, description = 'Overnight care at Pillbox Medical' },
    { society = 'ambulance', label = 'Surgery', amount = 2500, description = 'Surgical procedure' },

    -- Mechanics
    { society = 'lsc_mech', label = 'Engine repair', amount = 1200, description = 'Engine diagnostics and repair' },
    { society = 'lsc_mech', label = 'Body repair', amount = 800, description = 'Bodywork and panel repair' },
    { society = 'lsc_mech', label = 'Oil change', amount = 250, description = 'Oil and filter change' },
    { society = 'lsc_mech', label = 'Tyre replacement', amount = 300, description = 'One tyre replaced' },
    { society = 'bennys', label = 'Performance upgrade', amount = 3500, description = 'Engine, brake or transmission upgrade' },
    { society = 'bennys', label = 'Custom paint job', amount = 1500, description = 'Full respray in custom colours' },
    { society = 'bennys', label = 'Full repair', amount = 1000, description = 'Complete engine and body repair' },
    { society = 'beeker', label = 'Vehicle repair', amount = 900, description = 'Repair at the garage' },
    { society = 'beeker', label = 'Roadside assistance', amount = 600, description = 'Mechanic call-out outside the city' },
    { society = 'tow', label = 'City tow', amount = 750, description = 'Tow within the city' },
    { society = 'tow', label = 'Long-distance tow', amount = 1500, description = 'Tow outside the city limits' },
    { society = 'tow', label = 'Impound release', amount = 500, description = 'Release of an impounded vehicle' },

    -- Food & drink
    { society = 'burgershot', label = 'Burger meal', amount = 45, description = 'Burger, fries and a drink' },
    { society = 'burgershot', label = 'Family meal', amount = 120, description = 'Four meals with drinks' },
    { society = 'burgershot', label = 'Catering order', amount = 600, description = 'Food for an event' },
    { society = 'pizzathis', label = 'Large pizza', amount = 35, description = 'One large pizza' },
    { society = 'pizzathis', label = 'Party order', amount = 250, description = 'Pizzas and drinks for a group' },
    { society = 'beanmachine', label = 'Coffee and pastry', amount = 20, description = 'Coffee with a pastry' },
    { society = 'beanmachine', label = 'Office order', amount = 150, description = 'Coffee delivery for a team' },
    { society = 'catcafe', label = 'Café menu', amount = 40, description = 'Drink and dessert' },
    { society = 'catcafe', label = 'Private booking', amount = 400, description = 'Private room for a group' },
    { society = 'tequilala', label = 'Bar tab', amount = 150, description = 'Drinks at the bar' },
    { society = 'tequilala', label = 'VIP table', amount = 800, description = 'VIP table reservation' },
    { society = 'vanilla', label = 'Bar tab', amount = 200, description = 'Drinks at the bar' },
    { society = 'vanilla', label = 'VIP lounge', amount = 1000, description = 'VIP lounge reservation' },

    -- Services
    { society = 'taxi', label = 'City fare', amount = 80, description = 'Ride within the city' },
    { society = 'taxi', label = 'Airport transfer', amount = 200, description = 'Ride to or from LSIA' },
    { society = 'taxi', label = 'Long-distance fare', amount = 350, description = 'Ride outside the city' },
    { society = 'cardealer', label = 'Vehicle deposit', amount = 5000, description = 'Deposit for a vehicle order' },
    { society = 'cardealer', label = 'Registration fee', amount = 500, description = 'Vehicle registration and plates' },
    { society = 'realestate', label = 'Agency fee', amount = 2500, description = 'Commission on a property sale' },
    { society = 'realestate', label = 'Monthly rent', amount = 1500, description = 'Rent for one month' },
    { society = 'lawyer', label = 'Legal consultation', amount = 500, description = 'One-hour consultation' },
    { society = 'lawyer', label = 'Court representation', amount = 2500, description = 'Representation in court' },
}

-- Behaviour -------------------------------------------------------------------
Config.Behaviour = {
    -- Invoice reference prefix. Shown on every invoice in game, so it should look
    -- like an internal code, not a script or brand name.
    refPrefix = 'ATY-',

    nearbyDistance = 12.0, -- radius (metres) for "nearby players"
    promptOnReceive = true, -- show an accept/decline prompt when an invoice arrives
    legacyEsxBilling = true, -- also catch the legacy esx_billing:sendBill event
    listLimit = 200, -- max invoices fetched per player
    cityLimit = 300, -- max invoices returned for the city view
}

-- Payment enforcement ------------------------------------------------------------
-- Graduated consequences for unpaid debt. This script only applies the sanction it
-- owns (deducting from money). Jail, licence suspension, criminal records and
-- similar belong to other resources; each stage fires an event they can listen to.
Config.Enforcement = {
    enabled = true, -- false = no enforcement stages

    -- Debt below this amount triggers no stage. Enforcing against a forgotten $50
    -- invoice makes no sense.
    minDebt = 250,

    -- Stages in ascending order of days overdue. `id` is sent with the event.
    -- `garnish`: percent deducted from the bank toward the debt (omit = no deduction).
    stages = {
        { id = 'warning',    afterDays = 2 },
        { id = 'restricted', afterDays = 5 },
        { id = 'garnish',    afterDays = 10, garnish = 25 },
        { id = 'legal',      afterDays = 20, garnish = 50 },
    },

    -- Deductions only apply to the bank balance ABOVE this amount, so the player never
    -- drops to zero; otherwise an indebted player would be locked out of the game.
    garnishMinBalance = 100,

    -- Minimum minutes between two deductions. The scan runs every 5 minutes, so without
    -- this a 25% deduction would drain the account in about half an hour.
    garnishIntervalMinutes = 60,
}

-- Recurring invoices -----------------------------------------------------------
-- Rent, dues, subscriptions, insurance... A plan is set up and the server issues
-- the invoice on schedule itself, even if the recipient is offline.
Config.Recurring = {
    enabled = true, -- false = no recurring invoices

    -- Minimum period in minutes. A floor so a misconfigured plan cannot flood a
    -- player with invoices.
    minIntervalMinutes = 30,

    -- If this many UNPAID invoices from the plan have piled up, no new one is issued.
    -- The plan is not cancelled, only paused: it resumes once the player clears the debt.
    -- Otherwise a player away for a month would face 30 rent invoices at once.
    maxUnpaid = 3,

    -- What to do with periods missed while the server was down:
    --   false -> skip them all, resume from the next period
    --   true  -> issue a separate invoice for every missed period
    -- Default false: a server that was down for 3 days should not greet players
    -- with a pile of invoices on startup.
    catchUpMissed = false,
}

-- Target integration --------------------------------------------------------
-- Bill the player you are looking at directly. ox_target and qb-target are supported;
-- aty_lib reports which one is installed. With no target script, this section is
-- silently skipped and the command and key binding keep working.
Config.Target = {
    enabled = true, -- false = no target option
    label = 'Bill Player', -- option label
    icon = 'fas fa-file-invoice-dollar', -- icon class (qb-target / ox_target)
    distance = 2.5, -- max distance (metres) at which the option shows
}

-- Receipt item ------------------------------------------------------------------
-- When an invoice is issued, a receipt can be added to the recipient's inventory.
-- Using the item opens the invoice details.
--
-- IMPORTANT: `item` must be defined in your inventory (qb-core/shared/items.lua,
-- ox_inventory/data/items.lua, etc.). If it is not, the item cannot be added;
-- the invoice is still sent normally.
Config.Receipt = {
    enabled = true, -- show the "give receipt" option on the invoice form
    item = 'receipt', -- inventory item name
    defaultOn = true, -- whether the option is pre-ticked when the form opens
    printCooldown = 5, -- seconds between "Print" copies
}

-- External API --------------------------------------------------------------------
-- Server exports so other scripts (tax, rent, court, shops...) can issue invoices.
-- Details: API.md
Config.Api = {
    enabled = true, -- false = disable the exports

    -- Issuer identity for system invoices. Not a real player identity; money is NOT
    -- deposited to it (tax/fines go to the state and leave the economy). For a system
    -- invoice issued in a society's name, the money goes to that society's account.
    systemIdentifier = 'system',

    -- Default display name for system invoices. Each call may pass its own `authorName`.
    systemName = 'Los Santos City Hall',

    -- Whether system invoices are posted as debt directly, without an accept/decline prompt.
    -- Automatic invoices such as tax or rent should not give the player a right to refuse.
    -- Can be overridden per call with `autoAccept`.
    autoAccept = true,

    -- Maximum due date (days) for system invoices. Larger requests from callers are
    -- capped to this.
    maxDueDays = 30,
}

-- Signature upload ---------------------------------------------------------------
-- Signatures are uploaded to Fivemanage and ONLY the URL is stored in the database.
-- The API key is not set here. Add it to server.cfg with a plain `set`
-- (setr / sets would send it to every client / the server list):
--     set FIVEMANAGE_MEDIA_API_KEY "your-media-api-key"
-- Without a key signatures are not stored; invoices still go through.

-- Discord logging ----------------------------------------------------------------
Config.Logs = {
    enabled = false, -- false = no Discord logs
    webhook = '', -- Discord webhook URL
    botName = 'aty_billing', -- display name on log messages
    colors = { -- embed colour (decimal) per event
        created = 3447003,
        paid = 3066993,
        cancelled = 15158332,
        declined = 15105570,
        transferred = 10181046,
    },
}
