--[[
    Fitness exercises. Each set is a planned minigame (server rolls every parameter, the client only shows it).
      checks   list of check types in order (timing / sequence / hold / rhythm), or { type, count }
      gains    stat points per set at 100 % quality before diminishing returns and caps
      skills   skill points per set
      energy   energy cost of a full set
      soreness soreness added by a full set (heavy sets can strain a muscle)
      repSync  the loop clip is driven by the player: one full cycle per E press, held between presses
      anim     { dict, clip } entries; `female` overrides for female peds when present
      props    attached while the set runs (mirrored to nearby players)
      pose     where the ped stands relative to the station (x/y/z offset in station space, heading offset)
]]
local BENCH = 'amb@prop_human_seat_muscle_bench_press@'
local CHIN = 'amb@prop_human_muscle_chin_ups@male@'
local CURL = 'amb@world_human_muscle_free_weights@male@barbell@'
local PUSH = 'amb@world_human_push_ups@male@'
local SIT = 'amb@world_human_sit_ups@male@'

Config.Exercises = {
    bench = {
        label = 'ex_bench', icon = 'bench',
        checks = { { 'timing', 10 } },
        params = { timing = { zone = 0.26, perfect = 0.38, period = 1500, windowMs = 2300 } },
        gains = { strength = 0.95, stamina = 0.15 },
        energy = 9, soreness = 14, heavy = true, needs = 'train',
        repSync = true,   -- the loop clip plays one rep per E press and holds between presses
        repMs = 1400,     -- how long one rep takes on screen
        repSpan = 0.25,   -- the bench idle_a clip holds four reps: one press plays the first
        repPingPong = false, -- true: play the span forward then back
        repClip = true,   -- drive anim.rep (idle_a) instead of anim.loop (base is a static hold)
        -- the rep clip (anim.rep) is driven when present; repStart / repEnd pick the rep inside it (find them with /lsclip bench rep)
        -- plates: heavier = more gain and a smaller zone; `min` is the Strength needed
        weights = {
            { kg = 40, mult = 0.75, zone = 1.15, min = 0 },
            { kg = 60, mult = 1.0, zone = 1.0, min = 0 },
            { kg = 80, mult = 1.25, zone = 0.9, min = 25 },
            { kg = 100, mult = 1.5, zone = 0.8, min = 45 },
            { kg = 120, mult = 1.75, zone = 0.7, min = 65 },
            { kg = 140, mult = 2.0, zone = 0.6, min = 85 },
        },
        spotter = { saves = 2, gainMult = 1.1, spotterGains = { strength = 0.15, mind = 0.1 } },
        -- no enter / exit clips: they start standing beside the bench and sink the ped into the
        -- calibrated lying pose; the set goes straight into the loop and returns you to where you stood
        anim = {
            loop = { BENCH .. 'base', 'base' },
            rep = { BENCH .. 'idle_a', 'idle_a' },
        },
        props = { { model = 'prop_barbell_60kg', bone = 28422, pos = { 0.0, 0.0, 0.0 }, rot = { 0.0, 0.0, 0.0 } } },
        -- calibrated in game on the map's prop_muscle_bench_03 racks (/lspose)
        pose = { offset = { 0.0, -0.14, -1.24 }, heading = 180.0 },
        -- prop_weight_bench_02 has its origin on the floor (pad top +0.53 m) where prop_muscle_bench_03's sits at
        -- mid height (pad top -0.36 m): same pad-relative spot, matches the in-game calibration of station #51
        poseByModel = { prop_weight_bench_02 = { offset = { 0.0, -0.14, -0.40 }, heading = 180.0 } },
        spotterPose = { offset = { 0.0, 1.05, 0.0 }, heading = 180.0 },
    },
    curls = {
        label = 'ex_curls', icon = 'dumbbell',
        checks = { { 'timing', 10 } },
        params = { timing = { zone = 0.3, perfect = 0.4, period = 1300, windowMs = 2100 } },
        gains = { strength = 0.65, stamina = 0.1 },
        energy = 6, soreness = 8, needs = 'train',
        repSync = true, repMs = 1200, repSpan = 0.5,   -- the curl clip holds two reps
        anim = { loop = { CURL .. 'base', 'base' }, rep = { CURL .. 'idle_a', 'idle_a' } },
        props = { { model = 'prop_curl_bar_01', bone = 28422, pos = { 0.0, 0.0, 0.0 }, rot = { 0.0, 0.0, 0.0 } } },
        pose = { offset = { 0.0, -0.9, 0.0 }, heading = 0.0 },
        ground = true,   -- feet on the floor under the pose point (the station may sit at the map prop's origin)
    },
    chinups = {
        label = 'ex_chinups', icon = 'pullup',
        checks = { { 'rhythm', 1 } },
        params = { rhythm = { lanes = 2, beats = 14, periodMs = 820, hitMs = 230, perfectMs = 90, pattern = 'alternate' } },
        gains = { strength = 0.7, stamina = 0.35 },
        energy = 8, soreness = 12, heavy = true, needs = 'train',
        anim = {
            enter = { CHIN .. 'enter', 'enter', 2000 },
            loop = { CHIN .. 'base', 'base' },
            exit = { CHIN .. 'exit', 'exit', 2000 },
        },
        pose = { offset = { 0.0, 0.0, 0.0 }, heading = 0.0 },
    },
    -- dips on the power tower (prop_muscle_bench_05): custom clip from the measured bars (anims/gen_gym.mjs).
    -- The pelvis moves in this clip, so the seat fit uses the clip's root offset instead of measuring it.
    dips = {
        label = 'ex_dips', icon = 'pushup',
        checks = { { 'rhythm', 1 } },
        params = { rhythm = { lanes = 2, beats = 14, periodMs = 800, hitMs = 230, perfectMs = 90, pattern = 'alternate' } },
        gains = { strength = 0.75, stamina = 0.25 },
        energy = 7, soreness = 11, heavy = true, needs = 'train',
        anim = { loop = { 'aty_ls_gym', 'dips' } },
        seat = true, seatOffset = { 0.0, 0.0, 0.0 },   -- clip in GTA root space: pelvis = ped origin
        pose = { offset = { 0.0, -0.37, 0.12 }, heading = 180.0 },
        camera = { offset = { 2.0, 0.6, 0.1 }, fov = 55.0 },
    },
    -- back squat at the squat rack (prop_weight_squat): custom clip (anims/gen_gym.mjs) with a barbell held in both
    -- hands (`between`: placed on the line through the grips every frame, see client/props.lua)
    squats = {
        label = 'ex_squats', icon = 'dumbbell',
        checks = { { 'timing', 8 } },
        params = { timing = { zone = 0.28, perfect = 0.4, period = 1500, windowMs = 2300 } },
        gains = { strength = 0.75, stamina = 0.2 },
        energy = 8, soreness = 12, heavy = true, needs = 'train',
        anim = { loop = { 'aty_ls_gym', 'squats' } },
        props = { { model = 'prop_barbell_60kg', between = true } },
        -- standing pelvis point in front of the rack (prop origin 0.91 m above the floor; known clip root offset)
        seat = true, seatOffset = { 0.0, 0.0, 0.0 }, standing = true,   -- height from the floor (snapped or not)
        pose = { offset = { 0.0, 0.6, 0.071 }, heading = 0.0 },
        camera = { offset = { 2.3, 0.8, 0.0 }, fov = 55.0 },
    },
    pushups = {
        label = 'ex_pushups', icon = 'pushup', anywhere = true, matBonus = 1.15,
        checks = { { 'rhythm', 1 } },
        params = { rhythm = { lanes = 2, beats = 16, periodMs = 700, hitMs = 220, perfectMs = 85, pattern = 'alternate' } },
        gains = { stamina = 0.5, strength = 0.4 },
        energy = 6, soreness = 7, needs = 'train',
        anim = {
            enter = { PUSH .. 'enter', 'enter', 2500 },
            loop = { PUSH .. 'base', 'base' },
            exit = { PUSH .. 'exit', 'exit', 2000 },
        },
    },
    -- machines (the Iron Gym MLO has them; any map with these props works): keep the cadence on A / D.
    -- The custom bike clips (stream/aty_ls_gym.ycd, anims/gen_gym.mjs) keep the pelvis at standing height;
    -- the seat height comes from the station pose (calibrate once per model with /lspose + SHIFT+ENTER).
    treadmill = {
        label = 'ex_treadmill', icon = 'run',
        checks = { { 'rhythm', 1 } },
        params = { rhythm = { lanes = 2, beats = 24, periodMs = 520, hitMs = 200, perfectMs = 80, pattern = 'alternate' } },
        gains = { stamina = 0.8, lung = 0.45 },
        energy = 7, soreness = 4, needs = 'train',
        anim = {
            loop = { 'move_m@jog@', 'run' },
            female = { loop = { 'move_f@jogger', 'jogging' } },
        },
        -- a ped's position is its hip height: belt (~0.2 m) + standing hips (~1.0 m) above the treadmill origin
        pose = { offset = { 0.0, 0.0, 1.2 }, heading = 0.0 },
        camera = { offset = { 2.2, 0.6, 0.2 }, fov = 50.0 },   -- side camera on the body during the set
    },
    -- upright exercise bike (prop_exer_bike_01, the black one)
    bike = {
        label = 'ex_bike', icon = 'bike',
        checks = { { 'rhythm', 1 } },
        params = { rhythm = { lanes = 2, beats = 24, periodMs = 560, hitMs = 210, perfectMs = 80, pattern = 'alternate' } },
        gains = { stamina = 0.75, lung = 0.35 },
        energy = 7, soreness = 4, needs = 'train',
        anim = { loop = { 'aty_ls_gym', 'bike_upright' } },
        -- seat = true: the pose offset is the pelvis point (prop_exer_bike_01 measured: saddle top 0.865);
        -- the client moves the ped so its pelvis bone lands there, the clip's feet/hands then meet pedals/grips
        seat = true,
        pose = { offset = { 0.0, -0.32, 0.95 }, heading = 0.0 },
        camera = { offset = { 1.9, 0.9, 0.25 }, fov = 50.0 },
    },
    -- recumbent bike (seat with a backrest, pedals in front: e.g. the white MLO machine)
    bike_recumbent = {
        label = 'ex_bike_recumbent', icon = 'bike',
        checks = { { 'rhythm', 1 } },
        params = { rhythm = { lanes = 2, beats = 24, periodMs = 600, hitMs = 220, perfectMs = 85, pattern = 'alternate' } },
        gains = { stamina = 0.7, lung = 0.3, strength = 0.1 },
        energy = 6, soreness = 4, needs = 'train',
        anim = { loop = { 'aty_ls_gym', 'bike_recumbent' } },
        -- prop_muscle_bench_06 measured (anims/gen_gym.mjs): pelvis point on the seat; the rider faces the
        -- prop's -Y, hence heading 180. Station snapped onto the prop (placement F, or /lssnap).
        seat = true,
        pose = { offset = { 0.0, 0.30, 0.11 }, heading = 180.0 },
        camera = { offset = { 1.9, 0.9, 0.35 }, fov = 50.0 },
    },
    situps = {
        label = 'ex_situps', icon = 'pushup', anywhere = true, matBonus = 1.15,
        checks = { { 'rhythm', 1 } },
        params = { rhythm = { lanes = 2, beats = 16, periodMs = 760, hitMs = 230, perfectMs = 90, pattern = 'alternate' } },
        gains = { stamina = 0.55, strength = 0.3 },
        energy = 6, soreness = 6, needs = 'train',
        anim = {
            enter = { SIT .. 'enter', 'enter', 2500 },
            loop = { SIT .. 'base', 'base' },
            exit = { SIT .. 'exit', 'exit', 2200 },
        },
    },
    bag = {
        label = 'ex_bag', icon = 'bag',
        checks = { { 'sequence', 6 } },
        params = { sequence = { keys = 4, windowMs = 2800, perfectShare = 0.55 } },
        gains = { strength = 0.5, stamina = 0.5 }, skills = { boxing = 0.8 },
        energy = 8, soreness = 9, needs = 'train',
        anim = { loop = { 'anim@mp_player_intuppershadow_boxing', 'idle_a' } },
        -- one punch clip per arrow key (played as an upper-body overlay)
        punches = {
            up = { 'melee@unarmed@streamed_core', 'heavy_punch_a' },
            left = { 'melee@unarmed@streamed_core', 'short_-90_punch' },
            right = { 'melee@unarmed@streamed_core', 'short_90_punch' },
            down = { 'melee@unarmed@streamed_core', 'long_0_punch' },
        },
        pose = { offset = { 0.0, -0.85, 0.0 }, heading = 0.0 },
    },
    -- warm-up before lifting: side bends / reaches (custom clip). Leaves the `warm` buff: heavy sets strain far
    -- less and strength / stamina gains a little more for a while.
    warmup = {
        label = 'ex_warmup', icon = 'run', anywhere = true,
        checks = { { 'rhythm', 1 } },
        params = { rhythm = { lanes = 2, beats = 12, periodMs = 1000, hitMs = 260, perfectMs = 100, pattern = 'alternate' } },
        gains = { stamina = 0.15 },
        energy = 2, soreness = -6, needs = 'warmup', buff = 'warm',
        anim = { loop = { 'aty_ls_gym', 'warmup2' } },
    },
    -- meditation: cross-legged, slow breathing (holds). Calms (stress) and leaves the `focus` buff.
    meditate = {
        label = 'ex_meditate', icon = 'yoga', anywhere = true,
        checks = { 'hold', 'hold', 'hold', 'hold' },
        params = { hold = { fillMs = 3400, zone = 0.26, perfect = 0.42, windowMs = 4600 } },
        gains = { mind = 0.6 },
        energy = 0, soreness = -4, needs = 'meditate', buff = 'focus',
        anim = { loop = { 'rcmcollect_paperleadinout@', 'meditiate_idle' } },
    },
    -- flexing / posing practice (in front of a mirror, on stage): hit the pose on time
    flex = {
        label = 'ex_flex', icon = 'dumbbell', anywhere = true,
        checks = { { 'timing', 5 } },
        params = { timing = { zone = 0.26, perfect = 0.4, period = 1400, windowMs = 2200 } },
        gains = { mind = 0.15, strength = 0.05 },
        energy = 2, soreness = 0, needs = 'warmup',
        anim = { loop = { 'amb@world_human_muscle_flex@arms_in_front@base', 'base' } },
    },
    -- yoga flow on a mat: ten DLC poses one after another (male clip set; female peds keep the base yoga loop)
    yoga_flow = {
        label = 'ex_yoga_flow', icon = 'yoga', anywhere = true, needsMat = true,
        checks = { 'hold', 'sequence', 'hold', 'sequence', 'hold', 'sequence', 'hold' },
        params = {
            hold = { fillMs = 2800, zone = 0.24, perfect = 0.4, windowMs = 3800 },
            sequence = { keys = 5, windowMs = 4800, perfectShare = 0.6 },
        },
        gains = { mind = 1.0, lung = 0.5, stamina = 0.1 },
        energy = 5, soreness = -14, needs = 'yoga',
        flow = { dict = 'anim@scripted@freemode@ig9_yoga@male@', poses = 10, holdMs = 4200 },
        anim = {
            loop = { 'anim@scripted@freemode@ig9_yoga@male@', 'idle_01_player' },
            female = { loop = { 'amb@world_human_yoga@female@base', 'base_a' } },
        },
    },
    yoga = {
        label = 'ex_yoga', icon = 'yoga', anywhere = true, needsMat = true,
        -- breathe (hold) and flow between poses (sequence)
        checks = { 'hold', 'sequence', 'hold', 'sequence', 'hold' },
        params = {
            hold = { fillMs = 2600, zone = 0.24, perfect = 0.4, windowMs = 3600 },
            sequence = { keys = 4, windowMs = 4600, perfectShare = 0.6 },
        },
        gains = { mind = 0.85, lung = 0.45 },
        energy = 4, soreness = -10, needs = 'yoga',
        anim = {
            loop = { 'amb@world_human_yoga@male@base', 'base_a' },
            female = { loop = { 'amb@world_human_yoga@female@base', 'base_b' } },
        },
        pose = { offset = { 0.0, 0.0, 0.0 }, heading = 0.0 },
    },
}

-- Played after a heavy / long set ends.
Config.TiredAnim = { 'rcmfanatic1out_of_breath', 'p_zero_tired_01', 3200 }

Config.Shower = {
    seconds = 9,
    anim = { 'mp_safehouseshower@male@', 'male_shower_idle_a' },
    female = { 'mp_safehouseshower@female@', 'shower_idle_a' },
}
