--[[
    Physical parts. A paid quote is no longer installed at once: it becomes a work order, and the
    mechanic installs every line by hand at the right point of the car, with the part from the
    shop's stock in their inventory, an animation and a minigame.

    Items are class + tier: one item per performance tier, one generic item per cosmetic class.
    `aty_inventory/data/items.lua` ships them; other inventories need the same names (README).
]]

-- name -> { label, cost = supplier unit price, weight (g), image (inventory image name) }
Config.PartItems = {
    mech_engine_1 = { label = 'Engine Part T1', cost = 650,  weight = 4500, image = 'veh_engine' },
    mech_engine_2 = { label = 'Engine Part T2', cost = 1250, weight = 4500, image = 'veh_engine' },
    mech_engine_3 = { label = 'Engine Part T3', cost = 1900, weight = 4500, image = 'veh_engine' },
    mech_engine_4 = { label = 'Engine Part T4', cost = 2700, weight = 4500, image = 'veh_engine' },
    mech_trans_1  = { label = 'Transmission T1', cost = 450,  weight = 5000, image = 'veh_transmission' },
    mech_trans_2  = { label = 'Transmission T2', cost = 900,  weight = 5000, image = 'veh_transmission' },
    mech_trans_3  = { label = 'Transmission T3', cost = 1400, weight = 5000, image = 'veh_transmission' },
    mech_brakes_1 = { label = 'Brake Kit T1', cost = 320,  weight = 2500, image = 'veh_brakes' },
    mech_brakes_2 = { label = 'Brake Kit T2', cost = 650,  weight = 2500, image = 'veh_brakes' },
    mech_brakes_3 = { label = 'Brake Kit T3', cost = 1050, weight = 2500, image = 'veh_brakes' },
    mech_susp_1   = { label = 'Suspension T1', cost = 360,  weight = 3500, image = 'veh_suspension' },
    mech_susp_2   = { label = 'Suspension T2', cost = 700,  weight = 3500, image = 'veh_suspension' },
    mech_susp_3   = { label = 'Suspension T3', cost = 1150, weight = 3500, image = 'veh_suspension' },
    mech_susp_4   = { label = 'Suspension T4', cost = 1550, weight = 3500, image = 'veh_suspension' },
    mech_armor_1  = { label = 'Armour Plate T1', cost = 900,  weight = 6000, image = 'veh_armor' },
    mech_armor_2  = { label = 'Armour Plate T2', cost = 1500, weight = 6000, image = 'veh_armor' },
    mech_armor_3  = { label = 'Armour Plate T3', cost = 2200, weight = 6000, image = 'veh_armor' },
    mech_armor_4  = { label = 'Armour Plate T4', cost = 2900, weight = 6000, image = 'veh_armor' },
    mech_armor_5  = { label = 'Armour Plate T5', cost = 3500, weight = 6000, image = 'veh_armor' },
    mech_turbo    = { label = 'Turbo Kit', cost = 1650, weight = 3000, image = 'veh_turbo' },
    mech_wheels   = { label = 'Wheel Set', cost = 500, weight = 8000, image = 'veh_wheels' },
    mech_exhaust  = { label = 'Exhaust', cost = 280, weight = 3000, image = 'veh_exterior' },
    mech_bodykit  = { label = 'Body Part', cost = 180, weight = 2500, image = 'veh_exterior' },
    mech_interior = { label = 'Interior Part', cost = 120, weight = 1200, image = 'veh_interior' },
    mech_paint    = { label = 'Paint Can', cost = 140, weight = 1500, image = 'veh_exterior' },
    mech_tint     = { label = 'Window Film', cost = 90, weight = 400, image = 'veh_tint' },
    mech_xenon    = { label = 'Xenon Kit', cost = 420, weight = 900, image = 'veh_xenons' },
    mech_neon     = { label = 'Neon Kit', cost = 520, weight = 1400, image = 'veh_neons' },
    mech_repairkit = { label = 'Repair Kit', cost = 220, weight = 2500, image = 'veh_toolbox' },
    mech_tyrekit  = { label = 'Tyre Repair Kit', cost = 120, weight = 1500, image = 'veh_wheels' },
    mech_intake   = { label = 'Air Intake', cost = 900, weight = 2000, image = 'veh_turbo' },
    mech_nitro_kit = { label = 'Nitro Kit', cost = 1800, weight = 6000, image = 'veh_engine' },
    mech_nitro_bottle = { label = 'Nitro Bottle', cost = 300, weight = 3000, image = 'veh_engine' },
    mech_oil      = { label = 'Engine Oil', cost = 90, weight = 1500, image = 'veh_engine' },
    mech_pads     = { label = 'Brake Pads', cost = 120, weight = 1200, image = 'veh_brakes' },
    mech_clutch   = { label = 'Clutch Kit', cost = 260, weight = 3500, image = 'veh_transmission' },
    mech_tyreset  = { label = 'Tyre Set', cost = 180, weight = 9000, image = 'veh_wheels' },
    mech_plate    = { label = 'Plate Kit', cost = 90, weight = 600, image = 'veh_plates' },
    mech_horn     = { label = 'Horn Kit', cost = 160, weight = 900, image = 'veh_exterior' },
    mech_smoke    = { label = 'Tyre Smoke Kit', cost = 240, weight = 1200, image = 'veh_wheels' },
    mech_obd      = { label = 'OBD Scanner', cost = 350, weight = 600, image = 'radioscanner' },
    mech_plugs    = { label = 'Spark Plugs', cost = 80, weight = 400, image = 'veh_engine' },
    mech_glass    = { label = 'Window Glass', cost = 60, weight = 3000, image = 'veh_tint' },
    mech_launch   = { label = 'Launch Control Module', cost = 1300, weight = 800, image = 'electronickit' },
    mech_airsusp  = { label = 'Air Suspension Kit', cost = 2600, weight = 12000, image = 'veh_suspension' },
    mech_gearbox  = { label = 'Manual Gearbox Kit', cost = 1700, weight = 6000, image = 'veh_transmission' },
    mech_coolant  = { label = 'Coolant', cost = 70, weight = 2000, image = 'veh_engine' },
    mech_battery  = { label = 'Car Battery', cost = 210, weight = 9000, image = 'electronickit' },
}

-- Salvage: a part that comes off in a work order (replaced, or taken back to stock) gives the
-- mechanic materials for the crafting bench. byCat = category -> { item = count } (false: none);
-- body panels not listed (categories fitted with a Body Part) give `bodyParts`. Paint, liveries,
-- lights, tint and the like give nothing.
Config.Salvage = {
    enabled   = true,
    bodyParts = { plastic = 1, scrap = 1 },
    byCat = {
        engine = { steel = 2, aluminum = 1 }, trans = { steel = 2 }, brakes = { steel = 1, rubber = 1 },
        susp = { steel = 2, rubber = 1 }, armor = { steel = 3, scrap = 1 }, induction = { aluminum = 2 },
        intake = { aluminum = 1 }, wheels = { aluminum = 1, rubber = 2 }, exhaust = { steel = 1, scrap = 1 },
        nitro = { steel = 1, aluminum = 1 }, horn = { electronickit = 1 },
    },
}

-- Which item a category needs. `tiers = n`: the option's mod index picks <item>_<index + 1>
-- (capped at n). Removing a part (stock / off / no tint) needs no item, only the work.
-- A category missing here uses `default`. `item = false`: labour only.
Config.PartMap = {
    default = { item = 'mech_bodykit' },
    engine  = { item = 'mech_engine', tiers = 4 },
    trans   = { item = 'mech_trans', tiers = 3 },
    brakes  = { item = 'mech_brakes', tiers = 3 },
    susp    = { item = 'mech_susp', tiers = 4 },
    armor   = { item = 'mech_armor', tiers = 5 },
    induction = { item = 'mech_turbo' },
    wheels  = { item = 'mech_wheels' },
    exhaust = { item = 'mech_exhaust' },
    paint1  = { item = 'mech_paint' },
    paint2  = { item = 'mech_paint' },
    pearl   = { item = 'mech_paint' },
    tint    = { item = 'mech_tint' },
    windows = { item = 'mech_tint' },
    repair  = { item = false },
    xenon   = { item = 'mech_xenon' },
    neon    = { item = 'mech_neon' },
    neoncolor = { item = false },
    smoke   = { item = 'mech_smoke' },
    livery  = { item = 'mech_paint' },
    roofliv = { item = 'mech_paint' },
    plate   = { item = 'mech_plate' },
    platetext = { item = 'mech_plate' },
    horn    = { item = 'mech_horn' },
    intake  = { item = 'mech_intake' },
    tyres   = { item = 'mech_wheels' },
    wheelfit = { item = 'mech_wheels' },
    stance  = { item = 'mech_susp_1' },
    enginesound = { item = 'mech_exhaust' },
    antilag = { item = 'mech_turbo' },
    launch  = { item = 'mech_launch' },
    airsusp = { item = 'mech_airsusp' },
    gearbox = { item = 'mech_gearbox' },
    ecu     = { item = false },          -- a remap: labour at the laptop
    ecuchip = { item = false },
    handling = { item = false },
    chameleon = { item = 'mech_paint' },
    wheelcol  = { item = 'mech_paint' },
    intcol    = { item = 'mech_interior' },
    dashcol   = { item = 'mech_interior' },
    nitro   = { item = 'mech_nitro_kit' },
}
for id = 0, 12 do Config.PartMap['extra' .. id] = { item = 'mech_bodykit' } end
for _, id in ipairs({ 'vanity', 'trima', 'ornaments', 'dashboard', 'dial', 'doorspeaker', 'seats', 'steering', 'shifter', 'speakers', 'trimb' }) do
    Config.PartMap[id] = { item = 'mech_interior' }
end

-- Where on the car each category is worked on. Points are offsets from the model's bounding box
-- (see client/workorder.lua), so they fit any car without per-model data.
Config.PartPoints = {
    hood   = { door = 4, anim = { 'mini@repair', 'fixing_a_player' }, labelKey = 'pt_hood' },
    front  = { anim = { 'mini@repair', 'fixing_a_player' }, labelKey = 'pt_front' },
    rear   = { anim = { 'mini@repair', 'fixing_a_player' }, labelKey = 'pt_rear' },
    trunk  = { door = 5, anim = { 'mini@repair', 'fixing_a_player' }, labelKey = 'pt_rear' },
    wheel  = { anim = { 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', 'machinic_loop_mechandplayer' }, labelKey = 'pt_wheel' },
    side   = { anim = { 'mini@repair', 'fixing_a_player' }, labelKey = 'pt_side' },
    paint  = { anim = { 'switch@franklin@lamar_tagging_wall', 'lamar_tagging_wall_loop_lamar' }, prop = 'prop_cs_spray_can', labelKey = 'pt_side' },
    window = { anim = { 'amb@world_human_maid_clean@base', 'base' }, labelKey = 'pt_window' },
    cabin  = { door = 0, anim = { 'mini@repair', 'fixing_a_ped' }, labelKey = 'pt_cabin' },
}
Config.PartPointByCategory = {
    default = 'side',
    engine = 'hood', trans = 'hood', induction = 'hood', engineblock = 'hood', airfilter = 'hood', struts = 'hood', repair = 'hood',
    brakes = 'wheel', susp = 'wheel', wheels = 'wheel', hydraulics = 'wheel', archcover = 'wheel',
    exhaust = 'rear', rbumper = 'rear', spoiler = 'rear', tank = 'rear', plateholder = 'rear', trunk = 'trunk',
    fbumper = 'front', grille = 'front', hood = 'front', aplate = 'front',
    fender = 'wheel', rfender = 'side', skirts = 'side', roof = 'side', aerials = 'side', frame = 'cabin', armor = 'side',
    paint1 = 'paint', paint2 = 'paint', pearl = 'paint',
    tint = 'window', windows = 'window',
    xenon = 'front', neon = 'side', neoncolor = 'cabin', smoke = 'wheel',
    livery = 'paint', roofliv = 'paint', plate = 'rear', platetext = 'rear', horn = 'hood', intake = 'hood', nitro = 'trunk',
    chameleon = 'paint', wheelcol = 'wheel', intcol = 'cabin', dashcol = 'cabin', tyres = 'wheel', wheelfit = 'wheel', stance = 'wheel',
    enginesound = 'hood', antilag = 'hood', handling = 'cabin', ecu = 'cabin', ecuchip = 'cabin', launch = 'cabin', airsusp = 'wheel', gearbox = 'cabin',
    vanity = 'cabin', trima = 'cabin', ornaments = 'cabin', dashboard = 'cabin', dial = 'cabin', doorspeaker = 'cabin',
    seats = 'cabin', steering = 'cabin', shifter = 'cabin', speakers = 'cabin', trimb = 'cabin',
}

-- Minigame per category (default by point): bolt = timing ring, wire = key sequence,
-- hold = hold and release in the green zone.
Config.PartGames = {
    default = 'bolt',
    byPoint = { paint = 'hold', window = 'hold', cabin = 'wire' },
    byCategory = { induction = 'wire', airfilter = 'wire', xenon = 'wire', neon = 'wire', neoncolor = 'wire', horn = 'wire' },
}

-- Painting a car (work order lines at the 'paint' point): after the minigame the mechanic walks
-- around the car with the spray can; the car's outline is `sectors` parts, each needs `sectorMs`
-- of spraying from within `reach` metres of the body while facing it. A custom / listed colour
-- fades in on the car as it goes (only this client sees the fade; the paint is set when done).
Config.PaintSpray = {
    enabled  = true,
    sectors  = 8,
    sectorMs = 1400,
    reach    = 1.8,
    ptfx     = { dict = 'scr_playerlamgraff', name = 'scr_lamgraff_paint_spray', scale = 0.55 },
}

Config.WorkOrders = {
    enabled        = true,     -- false: an accepted quote installs at once (old behaviour)
    ttlMinutes     = 20,       -- lines not installed by then are refunded to the customer
    minTaskMs      = 3500,     -- shortest a single install may take (animation + minigame)
    taskDistance   = 5.0,      -- metres from the car's centre the mechanic must stand in (long cars need ~5)
    freezeVehicle  = true,     -- the car stays on the lift until the order is closed
    xpPerTask      = 10,
    -- crew: other mechanics of the shop join an open order at the car ("Join the work order") and
    -- install its lines at the same time; each line's commission and XP go to who installed it
    team           = { enabled = true, max = 3 },
    -- difficulty 1..5 = tier (+1 for performance) minus a step for every two mechanic levels
    levelEase      = 2,
}

-- Shop stock (shelf), supply orders and crafting. Coordinates live on each location.
Config.Stock = {
    shelfIcon   = 'fas fa-boxes-stacked',
    maxTake     = 10,          -- items per take / put action
    minGradeTake = 0,
}

Config.Supply = {
    enabled     = true,
    minGrade    = 0,           -- job grade needed to order with the shop's money
    terminalIcon = 'fas fa-truck-ramp-box',
    leadSeconds = 45,          -- time until the van arrives
    perBox      = 5,           -- items per box carried from the van
    fee         = 250,         -- delivery fee per order
    maxLines    = 12,
    maxPerItem  = 40,
    vanModel    = 'speedo',
    boxProp     = 'hei_prop_heist_box',
    carryAnim   = { 'anim@heists@box_carry@', 'idle' },
    vanLeaveMs  = 15000,       -- the van leaves this long after the last box
}

Config.Crafting = {
    enabled   = true,
    benchIcon = 'fas fa-screwdriver-wrench',
    anim      = { 'mini@repair', 'fixing_a_ped' },
    -- crafted parts go into the shop's stock. materials = inventory item -> count
    recipes = {
        mech_bodykit  = { ms = 6000,  level = 1, materials = { scrap = 4, plastic = 3 } },
        mech_interior = { ms = 5000,  level = 1, materials = { plastic = 3, rubber = 1 } },
        mech_exhaust  = { ms = 7000,  level = 1, materials = { steel = 3, scrap = 2 } },
        mech_tint     = { ms = 4000,  level = 1, materials = { plastic = 2, glass = 1 } },
        mech_paint    = { ms = 4000,  level = 1, materials = { plastic = 1, aluminum = 1 } },
        mech_xenon    = { ms = 6000,  level = 2, materials = { glass = 1, electronickit = 1 } },
        mech_neon     = { ms = 7000,  level = 2, materials = { plastic = 2, electronickit = 1 } },
        mech_smoke    = { ms = 5000,  level = 1, materials = { rubber = 2, plastic = 1 } },
        mech_plate    = { ms = 4000,  level = 1, materials = { aluminum = 1, plastic = 1 } },
        mech_pads     = { ms = 4000,  level = 1, materials = { steel = 1, rubber = 1 } },
        mech_tyreset  = { ms = 6000,  level = 1, materials = { rubber = 4 } },
        mech_plugs    = { ms = 4000,  level = 1, materials = { steel = 1, electronickit = 1 } },
        mech_glass    = { ms = 4000,  level = 1, materials = { glass = 2 } },
        mech_battery  = { ms = 6000,  level = 2, materials = { aluminum = 2, electronickit = 1 } },
        mech_repairkit = { ms = 6000, level = 1, materials = { steel = 2, rubber = 1 } },
        mech_tyrekit  = { ms = 4000,  level = 1, materials = { rubber = 2 } },
        mech_nitro_bottle = { ms = 5000, level = 2, materials = { steel = 1, aluminum = 1 } },
        mech_horn     = { ms = 5000,  level = 1, materials = { steel = 1, electronickit = 1 } },
        mech_brakes_1 = { ms = 8000,  level = 2, materials = { steel = 3, rubber = 2 } },
        mech_susp_1   = { ms = 8000,  level = 2, materials = { steel = 4, rubber = 2 } },
        mech_engine_1 = { ms = 10000, level = 3, materials = { steel = 6, aluminum = 3, electronickit = 1 } },
        mech_turbo    = { ms = 12000, level = 4, materials = { steel = 5, aluminum = 4, electronickit = 2 } },
    },
}
