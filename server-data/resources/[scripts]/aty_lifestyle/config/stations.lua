--[[
    Station types. Stations themselves live in the database (placed with /lsadmin) and are seeded once
    from config/venues.lua. A station spawns `model` locally on every client inside the stream radius
    unless the station's data says spawnProp = false (use that when you place it on an existing map / MLO prop).
    `module` ties the type to Config.Modules.
]]
Config.StationTypes = {
    bench = { label = 'st_bench', icon = 'bench', category = 'fitness', module = 'fitness', model = 'prop_weight_bench_02', radius = 1.4, exercises = { 'bench' } },
    curls = { label = 'st_curls', icon = 'dumbbell', category = 'fitness', module = 'fitness', model = 'prop_barbell_02', radius = 1.4, exercises = { 'curls' } },
    squat = { label = 'st_squat', icon = 'dumbbell', category = 'fitness', module = 'fitness', model = 'prop_weight_squat', radius = 1.6, exercises = { 'squats' } },
    tower = { label = 'st_tower', icon = 'pullup', category = 'fitness', module = 'fitness', model = 'prop_muscle_bench_05', radius = 1.6, exercises = { 'dips' } },   -- power tower: dips (chin-ups live on the chin-up bar type)
    chinup = { label = 'st_chinup', icon = 'pullup', category = 'fitness', module = 'fitness', model = 'm25_2_prop_m52_gympullup_01a', radius = 1.2, exercises = { 'chinups' } },
    treadmill = { label = 'st_treadmill', icon = 'run', category = 'fitness', module = 'fitness', model = 'apa_p_apdlc_treadmill_s', radius = 1.3, exercises = { 'treadmill' } },
    exbike = { label = 'st_exbike', icon = 'bike', category = 'fitness', module = 'fitness', model = 'prop_exer_bike_01', radius = 1.2, exercises = { 'bike' } },
    recumbent = { label = 'st_recumbent', icon = 'bike', category = 'fitness', module = 'fitness', model = 'prop_muscle_bench_06', radius = 1.4, exercises = { 'bike_recumbent' } },
    bag = { label = 'st_bag', icon = 'bag', category = 'fitness', module = 'fitness', model = 'prop_beach_punchbag', propZ = -0.5, radius = 1.5, exercises = { 'bag' } },
    yoga = { label = 'st_yoga', icon = 'yoga', category = 'fitness', module = 'fitness', model = 'prop_yoga_mat_01', radius = 1.3, exercises = { 'yoga', 'yoga_flow', 'meditate', 'warmup', 'pushups', 'situps' } },
    shower = { label = 'st_shower', icon = 'shower', category = 'fitness', module = 'fitness', model = nil, radius = 1.2, action = 'shower' },

    armwrestle = { label = 'st_armwrestle', icon = 'armwrestle', category = 'games', module = 'armwrestle', model = 'prop_arm_wrestle_01', radius = 1.8, game = 'armwrestle' },
    -- propYaw: the hoop prop's rim faces its -Y, so it is turned 180 deg from the station heading, which points into the court.
    -- geometryModel: placed with "no prop" it still saves the ghost's model, so the rim is measured from it (rimOffsets)
    hoop = { label = 'st_hoop', icon = 'ball', category = 'games', module = 'streetball', model = nil, radius = 9.0, game = 'streetball', propYaw = 180.0, geometryModel = true },
    tennis = { label = 'st_tennis', icon = 'ball', category = 'games', module = 'tennis', model = nil, radius = 2.0, game = 'tennis' },   -- place on the net centre, heading along the court
    volleyball = { label = 'st_volleyball', icon = 'ball', category = 'games', module = 'volleyball', model = nil, radius = 2.0, game = 'volleyball' },   -- place on the net centre, heading along the court
    pingpong = { label = 'st_pingpong', icon = 'ball', category = 'games', module = 'pingpong', model = 'prop_table_tennis', radius = 1.6, game = 'pingpong' },
    cardtable = { label = 'st_cardtable', icon = 'cards', category = 'games', module = 'lastcard', model = 'prop_chateau_table_01', radius = 1.6, propYaw = 45.0, game = 'lastcard', tableSeats = true },   -- chairs from Config.TableSeating
    chesstable = { label = 'st_chesstable', icon = 'chess', category = 'games', module = 'chess', model = 'prop_chateau_table_01', radius = 1.6, propYaw = 45.0, game = 'chess', tableSeats = true },
    checkerstable = { label = 'st_checkerstable', icon = 'chess', category = 'games', module = 'checkers', model = 'prop_chateau_table_01', radius = 1.6, propYaw = 45.0, game = 'checkers', tableSeats = true },
    bataktable = { label = 'st_bataktable', icon = 'cards', category = 'games', module = 'batak', model = 'prop_chateau_table_01', radius = 1.6, propYaw = 45.0, game = 'batak', tableSeats = true },
    pistitable = { label = 'st_pistitable', icon = 'cards', category = 'games', module = 'pisti', model = 'prop_chateau_table_01', radius = 1.6, propYaw = 45.0, game = 'pisti', tableSeats = true },
    blackjacktable = { label = 'st_blackjacktable', icon = 'cards', category = 'games', module = 'blackjack', model = 'prop_chateau_table_01', radius = 1.6, propYaw = 45.0, game = 'blackjack', tableSeats = true },
    boardtable = { label = 'st_boardtable', icon = 'dice', category = 'games', module = 'tycoon', model = 'prop_chateau_table_01', radius = 1.6, propYaw = 45.0, game = 'tycoon', tableSeats = true },
    ring = { label = 'st_ring', icon = 'glove', category = 'games', module = 'boxing', model = nil, radius = 3.6, game = 'boxing' },

    busk = { label = 'st_busk', icon = 'guitar', category = 'hobbies', module = 'busking', model = nil, radius = 1.5, action = 'busk' },
    easel = { label = 'st_easel', icon = 'brush', category = 'hobbies', module = 'painting', model = 'ch_prop_whiteboard', radius = 1.5, action = 'paint' },   -- GTA has no easel: the mobile heist whiteboard stands in
    gallery = { label = 'st_gallery', icon = 'gallery', category = 'hobbies', module = 'painting', model = nil, radius = 1.6, action = 'gallery' },

    reception = { label = 'st_reception', icon = 'ticket', category = 'venue', module = 'venues', model = nil, radius = 1.4, action = 'venue' },
    route = { label = 'st_route', icon = 'run', category = 'venue', module = 'routes', model = 'prop_mp_cone_02', radius = 2.0, action = 'route' },
    hof = { label = 'st_hof', icon = 'trophy', category = 'venue', module = nil, model = nil, radius = 1.6, action = 'hof' },
}

-- Order of the "place new" grid in the admin panel.
Config.StationCategories = { 'fitness', 'games', 'hobbies', 'venue' }

-- Map props a station can snap onto in placement mode (F). A snapped station uses the map prop
-- (no extra prop is spawned) and copies its exact position and heading.
Config.SnapModels = {
    bench = { 'prop_muscle_bench_03', 'prop_weight_bench_02', 'm25_2_prop_m52_gymbench_01a' },
    curls = { 'prop_barbell_01', 'prop_barbell_02', 'prop_curl_bar_01', 'prop_weight_rack_01', 'prop_weight_rack_02' },
    chinup = { 'm25_2_prop_m52_gympullup_01a' },
    treadmill = { 'apa_p_apdlc_treadmill_s' },
    exbike = { 'prop_exer_bike_01', 'prop_exer_bike_mg', 'prop_exercisebike' },
    recumbent = { 'prop_muscle_bench_06' },
    tower = { 'prop_muscle_bench_05' },
    squat = { 'prop_weight_squat' },
    bag = { 'prop_beach_punchbag', 'prop_punch_bag_l' },
    yoga = { 'prop_yoga_mat_01', 'prop_yoga_mat_02', 'prop_yoga_mat_03', 'p_yoga_mat_01_s', 'p_yoga_mat_02_s', 'p_yoga_mat_03_s' },
    armwrestle = { 'prop_arm_wrestle_01' },
    hoop = { 'prop_basketball_net' },
    pingpong = { 'prop_table_tennis' },
    cardtable = { 'prop_chateau_table_01' },
    boardtable = { 'prop_chateau_table_01' },
    chesstable = { 'prop_chateau_table_01' },
    checkerstable = { 'prop_chateau_table_01' },
    bataktable = { 'prop_chateau_table_01' },
    pistitable = { 'prop_chateau_table_01' },
    blackjacktable = { 'prop_chateau_table_01' },
}

-- Placement mode
Config.Placement = {
    maxDistance = 30.0,      -- ghost follows your aim up to this far
    snapRadius = 2.5,        -- map props this close to the ghost can be snapped onto
    rotateStep = 15.0, fineRotateStep = 1.0,
    nudgeStep = 0.05, fineNudgeStep = 0.01,
    heightStep = 0.05,
}
