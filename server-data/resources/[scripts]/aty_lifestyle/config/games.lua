-- Versus games. Every result is decided on the server.

Config.Wagers = {
    min = 0,                -- 0 = friendly match allowed
    max = 25000,
    houseCut = 0.05,        -- share of the pot kept by the venue society (or burned)
    inviteSeconds = 25,
    challengeRadius = 30.0, -- a free station of the game must be this close to both players
}

Config.Betting = {
    window = 20,            -- seconds the book stays open after a match starts
    min = 50,
    max = 10000,
    houseCut = 0.05,
    radius = 25.0,          -- spectators inside this radius can bet
    games = { armwrestle = true, boxing = true, streetball = false, tennis = true, pingpong = true, volleyball = true },
}

Config.Spectate = { radius = 25.0 }

Config.Games = {
    armwrestle = {
        modes = { { id = 'duel', label = 'mode_duel', min = 2, max = 2 } },
        tickMs = 100,
        maxTapsPerSecond = 13,     -- faster taps are clamped (macros gain nothing)
        base = 0.55,               -- force per tap
        strengthWeight = 0.9,      -- + strength/100 x this
        gripCost = 0.022,          -- grip drained per tap (Stamina reduces it up to 50 %)
        gripRegen = 0.05,          -- grip back per tick while not tapping
        k = 0.012,                 -- bar movement per force unit
        timeout = 45,
        countdown = 3,
        -- seats and clips follow the open-source evy_armwrestling (prop_arm_wrestle_01): side a at x -0.20 / y -0.65
        -- facing the table heading, side b at y +0.50 facing the other way; both arms are scrubbed on ONE shared
        -- phase (sweep_a on a, sweep_b on b): phase 1.0 = a's win pose, 0.0 = b's win pose
        seat = {
            a = { offset = { -0.20, -0.65, 0.0 }, heading = 0.0 },
            b = { offset = { 0.0, 0.50, 0.0 }, heading = 180.0 },
        },
        anim = {
            dict = 'mini@arm_wrestling',
            intro = { a = 'aw_ig_intro_alt1_a', b = 'aw_ig_intro_alt1_b' },
            idle = { a = 'nuetral_idle_a', b = 'nuetral_idle_b' },
            sweep = { a = 'sweep_a', b = 'sweep_b' },
            win = { a = { a = 'win_a_ped_a', b = 'win_a_ped_b' }, b = { a = 'win_b_ped_a', b = 'win_b_ped_b' } },
        },
        skillGain = 0.0,
        gains = { winner = { strength = 0.25 }, loser = { strength = 0.15 } },
        -- NPC opponent (no stake, no bets, no leaderboard): a server AI taps at `rate` per second with
        -- +-15 % noise, rests when its grip drops under `rest` until it is back above `resume` (unless it is
        -- about to lose) and pushes 15 % harder when it is behind. Strength / stamina work like a player's.
        npc = {
            enabled = true,
            gainScale = 0.5,   -- stat gains vs an NPC = player gains x this
            levels = {
                { id = 'rookie', label = 'aw_npc_rookie', model = 'a_m_y_beach_01', strength = 20, stamina = 20, rate = 5.5, rest = 0.25, resume = 0.6 },
                { id = 'regular', label = 'aw_npc_regular', model = 's_m_y_construct_01', strength = 45, stamina = 45, rate = 7.5, rest = 0.3, resume = 0.65 },
                { id = 'bouncer', label = 'aw_npc_bouncer', model = 's_m_m_bouncer_01', strength = 70, stamina = 65, rate = 9.0, rest = 0.35, resume = 0.7 },
                { id = 'champion', label = 'aw_npc_champion', model = 'a_m_y_musclbeac_01', strength = 92, stamina = 88, rate = 10.5, rest = 0.4, resume = 0.75 },
            },
        },
    },
    streetball = {
        modes = {
            { id = 'practice', label = 'mode_practice', min = 1, max = 1 },
            { id = 'contest', label = 'mode_contest', min = 1, max = 1 },
            { id = 'horse', label = 'mode_horse', min = 2, max = 4 },
            { id = 'oneonone', label = 'mode_oneonone', min = 2, max = 2 },
        },
        -- 1v1: first to `target`, 2 points beyond `arc` (metres from the rim), take it back past the arc after
        -- every change of possession (an offensive rebound keeps it); E reaches for a steal, SPACE jumps to block
        oneonone = {
            target = 11, arc = 6.75, shotClockMs = 12000,
            stealRange = 1.7, stealBase = 0.3, stealFront = 0.1, stealSkill = 0.15, stealMax = 0.55, stealCooldownMs = 1800,
            blockRange = 2.0, blockBase = 0.2, blockClose = 0.45, blockSkill = 0.15, blockMax = 0.75,
            blockAirMs = 1000, blockEarlyMs = 450, blockCooldownMs = 1200,
            contestRange = 1.5, contestFactor = 0.75,   -- a defender close in front lowers the make chance
        },
        rimHeight = 3.05,
        -- rim centre per hoop model, in the model's space (measured in game with /lsmodel); /lsrim overrides
        rimOffsets = {
            prop_basketball_net = { 0.0, -1.08, 3.05 },   -- rim faces -Y (bbox -1.31 front edge, rim radius 0.23)
        },
        maxShotDistance = 11.0,
        -- make probability by distance (metres) for a good release at skill 0
        curve = { { 1.5, 0.82 }, { 4.6, 0.6 }, { 6.75, 0.4 }, { 9.0, 0.22 }, { 11.0, 0.1 } },
        quality = { perfect = 1.3, good = 1.0, miss = 0.25 },
        perfectMake = 0.97,            -- make chance of a perfect release at the rim...
        perfectDropPerMeter = 0.025,   -- ...minus this per metre (6.75 m: ~80 %)
        skillBonus = 0.45,         -- skill 100 -> x1.45
        hold = { fillMs = 1100, zone = 0.2, perfect = 0.38, windowMs = 4500 },
        contest = { seconds = 60, racks = 5, perRack = 5, spotRadius = 1.6, arcDistance = 6.75 },
        horseWord = 'HORSE',
        horseSpotRadius = 1.4,
        practiceShots = 15,
        skillGain = { make = 0.06, contest = 0.8, win = 0.9 },
        -- custom clips (stream/aty_ls_basketball.ycd, made with FiveM Animation Studio; sources in anims/)
        anim = {
            dribble = { 'aty_ls_basketball', 'dribble' },   -- loop, two bounces
            hold = { 'aty_ls_basketball', 'hold' },         -- ball at the chest before the shot
            shoot = { 'aty_ls_basketball', 'shot' },        -- jump shot, release at frame 19 of 30
            shotReleaseMs = 620,
            reach = { 'aty_ls_basketball', 'steal' },       -- steal attempt: low lunge, right hand swipe (full body)
            block = { 'aty_ls_basketball', 'block' },       -- block: load, small hop, both arms up (replaces GTA's jump)
            layup = { 'aty_ls_basketball', 'layup' },       -- layup under the rim, release at frame 13 of 25
            layupReleaseMs = 430,
        },
        -- layup: a shot from this close to the rim (metres, 2D) is a jumping layup with its own make odds per
        -- release quality (x up to +15 % from Basketball skill); a contest / block still applies.
        -- `npcDrive` = chance an NPC drives to the rim for a layup on a 1v1 possession
        layup = { range = 2.4, make = { perfect = 0.96, good = 0.8, miss = 0.3 }, npcDrive = 0.3 },
        dribbleSync = { bounces = 2, release = 0.3, floorAt = 0.58, belowHand = 0.13, side = 0.36, forward = 0.30 },
        ballProp = 'prop_bskball_01',
        -- NPC opponent for HORSE and 1v1 (no stake, no bets, no leaderboard). A server AI walks the court:
        -- `skill` = its Basketball skill, `perfect` / `good` = odds of that release quality (the rest is a
        -- miss; the make chance then comes from the distance curve like a player's), `speed` m/s on the court,
        -- `range` = the shot distances it picks, `steal` = chance to reach in per steal cooldown once
        -- you are past the arc, `block` = chance to jump at a shot (the existing steal / block formulas decide), `reactMs` = delay before it reacts to a shot.
        npc = {
            enabled = true,
            gainScale = 0.5,
            levels = {
                { id = 'rookie', label = 'sb_npc_rookie', model = 'a_m_y_hipster_01', skill = 10, perfect = 0.08, good = 0.5, speed = 2.6, range = { 2.0, 5.0 }, steal = 0.12, block = 0.25, reactMs = 450 },
                { id = 'hooper', label = 'sb_npc_hooper', model = 'a_m_y_stbla_02', skill = 35, perfect = 0.16, good = 0.55, speed = 3.2, range = { 2.0, 6.5 }, steal = 0.18, block = 0.4, reactMs = 330 },
                { id = 'hustler', label = 'sb_npc_hustler', model = 'g_m_y_ballaorig_01', skill = 60, perfect = 0.26, good = 0.52, speed = 3.7, range = { 2.5, 7.5 }, steal = 0.24, block = 0.55, reactMs = 240 },
                { id = 'legend', label = 'sb_npc_legend', model = 'a_m_y_soucent_02', skill = 88, perfect = 0.38, good = 0.48, speed = 4.2, range = { 3.0, 8.0 }, steal = 0.3, block = 0.7, reactMs = 160 },
            },
        },
    },
    boxing = {
        modes = { { id = 'bout', label = 'mode_bout', min = 2, max = 2 } },
        rounds = 3,
        roundSeconds = 60,
        restSeconds = 15,
        -- during a fight the ped gets a bigger health pool so nobody dies before the KO threshold
        -- (pattern of qb-streetfight); health goes back to the pre-fight value afterwards
        fightHealth = 500,
        koHealth = 300,            -- health that ends the fight (200 damage taken)
        restHeal = 40,             -- health back between rounds
        ringOutSeconds = 8,
        tickMs = 250,
        defenseMax = 0.15,         -- Boxing skill 100 -> 15 % less melee damage taken during a fight
        skillGain = { win = 1.2, lose = 0.6, ko = 0.4 },
        gains = { winner = { stamina = 0.3, strength = 0.2 }, loser = { stamina = 0.25, strength = 0.1 } },
        -- player vs player: every punch is counted on the server from the attacker's damage event (OneSync) and
        -- deals `punch` x (1 + Strength x strengthWeight) x (1 + Boxing x skillWeight), less the defender's Boxing
        -- defence; the KO and the decision come from that count, not from either client's health. One counted
        -- punch per `hitCooldownMs` per fighter.
        pvp = { punch = 13, strengthWeight = 0.5, skillWeight = 0.3, hitCooldownMs = 380 },
        -- NPC opponent (no stake, no bets, no leaderboard). The server owns its health (same fightHealth /
        -- koHealth / rounds rules), moves it in the ring and rolls its punches: `rate` punches per second in
        -- reach, `accuracy` = hit chance, `damage` per hit (your Boxing defence still applies), `guard` = chance
        -- to block one of your punches (x `guardFactor` damage), `speed` m/s. Your hits on it are checked on the
        -- server (reach, cooldown, fists) and deal `punch` x (1 + Strength x `strengthWeight`) x (1 + Boxing x `skillWeight`).
        npc = {
            enabled = true,
            gainScale = 0.5,
            punch = 13, strengthWeight = 0.5, skillWeight = 0.3, hitCooldownMs = 420, reach = 1.7, guardFactor = 0.3,
            windupMs = 320,
            levels = {
                { id = 'rookie', label = 'bx_npc_rookie', model = 'a_m_y_runner_01', rating = 15, rate = 0.5, accuracy = 0.35, damage = 7, guard = 0.1, speed = 1.6 },
                { id = 'brawler', label = 'bx_npc_brawler', model = 'a_m_m_soucent_01', rating = 40, rate = 0.65, accuracy = 0.45, damage = 9, guard = 0.2, speed = 2.0 },
                { id = 'heavy', label = 'bx_npc_heavy', model = 's_m_m_highsec_01', rating = 65, rate = 0.7, accuracy = 0.5, damage = 11, guard = 0.3, speed = 2.2 },
                { id = 'champ', label = 'bx_npc_champ', model = 'a_m_y_musclbeac_02', rating = 90, rate = 0.85, accuracy = 0.58, damage = 12, guard = 0.42, speed = 2.6 },
            },
        },
        anim = {
            stance = { 'melee@unarmed@streamed_background', 'idle' },
            punches = { { 'melee@unarmed@streamed_core', 'short_0_punch' }, { 'melee@unarmed@streamed_core', 'long_0_punch' }, { 'melee@unarmed@streamed_core', 'heavy_punch_a' } },
            hit = { 'melee@unarmed@streamed_core', 'hit_heavy_punch_a' },
            guard = { { 'melee@unarmed@streamed_core', 'dodge_generic_l' }, { 'melee@unarmed@streamed_core', 'dodge_generic_r' } },
        },
    },
}

-- Rally games (server/rally.lua, client/rally.lua): tennis, table tennis and beach volleyball share one engine.
-- Every shot is planned by the server; the receiver's press is judged against the ball's arrival (the client's
-- offset checked against lag - ping). A power hit that is not perfect goes out.
--   Table tennis (fixed ends): A backhand / D forehand as the ball arrives, W held = power. Flight time from
--   flightMs and the good / perfect / power factors.
--   Tennis / volleyball (free = true): move in your receive box, aim with the camera, E hit / Q power at the
--   landing ring. Flight time = distance / ballSpeed (+ the serve's contactMs); flightMs, serveMs and the
--   factors are not used in free mode.
local RALLY_NPC = function(prefix)
    return {
        enabled = true,
        gainScale = 0.5,
        -- perfect / good = chance of that return quality, the rest is a miss; power = chance of a power shot
        levels = {
            { id = 'rookie', label = prefix .. '_npc_rookie', model = 'a_m_y_beach_01', perfect = 0.10, good = 0.62, power = 0.05 },
            { id = 'club', label = prefix .. '_npc_club', model = 'a_f_y_tennis_01', perfect = 0.22, good = 0.62, power = 0.12 },
            { id = 'coach', label = prefix .. '_npc_coach', model = 'ig_tenniscoach', perfect = 0.35, good = 0.55, power = 0.2 },
            { id = 'pro', label = prefix .. '_npc_pro', model = 'a_m_m_tennis_01', perfect = 0.5, good = 0.44, power = 0.3 },
        },
    }
end

Config.Games.tennis = {
    modes = { { id = 'duel', label = 'mode_duel', min = 2, max = 2 } },
    -- free movement: run on your half, aim with the camera, E hit / Q power hit at the landing ring
    free = true, court = { halfWidth = 4.2, halfLength = 11.9 }, reach = 1.9, runSpeed = 6.5,
    ballSpeed = { serve = 11.0, good = 9.5, perfect = 11.0, power = 14.0 },   -- metres per second
    -- contact frame of each swing: the ball stays in the hand until then. Swings: hit sound tag (0.23 s).
    -- Serve: measured in the real clip (studio import) - toss 0.57-0.68, racket overhead 0.72, hit ~0.735,
    -- follow-through 0.76; started at servePhase 0.55 that is (0.735 - 0.55) x 5 s = 925 ms
    contactMs = { serve = 925, default = 230 },
    -- serve: the ball sits in the left hand, leaves it releaseMs into the clip and rises `lift` metres over the
    -- straight line to the racket hand's contact (GTA clip: toss at phase 0.57, hit 0.735, played from 0.55)
    serveToss = { releaseMs = 100, lift = 0.8 },
    -- receive box around each baseline spot: A / D side steps, W / S in / out, always facing the net
    -- (mini@tennis ready stance and strafe loops; the server's bot reach uses `speed`)
    box = {
        lateral = 4.6, depth = 3.5, speed = 3.0, animRate = 1.1,
        anim = {
            ready = { 'mini@tennis', 'ready_position_idle_01' },
            fwd = { 'mini@tennis', 'strafe_fwd_loop' }, bwd = { 'mini@tennis', 'strafe_bwd_loop' },
            left = { 'mini@tennis', 'strafe_lft_loop' }, right = { 'mini@tennis', 'strafe_rt_loop' },
        },
    },
    -- our static net (anims/tablegames_props.py), unless the court already has GTA's own (cloth) net
    net = { model = 'aty_ls_tennis_net', z = 0.0, frozen = true, mapModel = 'prop_tennis_net_01' },
    scoring = 'tennis', gamesToWin = 2,          -- 0-15-30-40-deuce / advantage, first to 2 games (serve swaps per game)
    -- court around the station (placed on the net centre, heading along the court): each player on their baseline
    ends = { a = { offset = { 0.0, -11.0, 0.0 }, heading = 0.0 }, b = { offset = { 0.0, 11.0, 0.0 }, heading = 180.0 } },
    bounceAt = 0.72, ballHeight = { lo = 0.55, md = 0.95, hi = 1.45 }, arc = 2.2, groundZ = 0.0,
    flightMs = { 1500, 1900 },                   -- base flight time of a rally shot (random in range)
    serveMs = 1700,
    goodFactor = 0.94, perfectFactor = 0.86, powerFactor = 0.72, minFlightMs = 820,
    perfectMs = 75, goodMs = 175,                -- timing windows around the arrival
    serveWaitMs = 7000,                          -- the server serves automatically after this
    pointPauseMs = 2200,
    leaveDistance = 6.0,                         -- a player this far from their end forfeits
    racket = { model = 'prop_tennis_rack_01', bone = 28422 },
    ballProp = 'prop_tennis_ball',
    anim = {
        dict = 'mini@tennis', femaleDict = 'mini@tennis@female',
        ready = 'ready_position_idle_01', serve = 'serve', servePhase = 0.55,   -- skip the ball bouncing (0-0.5); the toss starts at 0.57
        fh = { lo = 'forehand_ts_lo', md = 'forehand_ts_md', hi = 'forehand_ts_hi' },
        bh = { lo = 'backhand_ts_lo', md = 'backhand_ts_md', hi = 'backhand_ts_hi' },
        smash = 'forehand_smash',
        win = { 'react_win_01', 'react_win_02', 'react_win_03' },
        lose = { 'react_lose_01', 'react_lose_02', 'react_lose_03' },
    },
    gains = { winner = { stamina = 0.3, lung = 0.2 }, loser = { stamina = 0.22, lung = 0.15 } },
    npc = RALLY_NPC('tn'),
}

Config.Games.pingpong = {
    modes = { { id = 'duel', label = 'mode_duel', min = 2, max = 2 } },
    scoring = 'points', points = 11, winBy = 2, serveEvery = 2,   -- to 11, win by 2, serve swaps every 2 points (every point from 10-10)
    -- around the table (prop_table_tennis, 2.74 m long, top at 0.76 m): each player behind an end
    ends = { a = { offset = { 0.0, -1.95, 0.0 }, heading = 0.0 }, b = { offset = { 0.0, 1.95, 0.0 }, heading = 180.0 } },
    reach = 0.42,
    bounceAt = 0.62, ballHeight = { lo = 0.82, md = 0.98, hi = 1.15 }, arc = 0.35, groundZ = 0.76,
    flightMs = { 820, 1050 },
    serveMs = 950,
    goodFactor = 0.93, perfectFactor = 0.84, powerFactor = 0.7, minFlightMs = 480,
    perfectMs = 65, goodMs = 150,
    serveWaitMs = 6000,
    pointPauseMs = 1700,
    leaveDistance = 3.5,
    -- GTA has no paddle: the tennis racket at paddle size, placed in the hand every frame (client/props.lua scale)
    racket = { model = 'prop_tennis_rack_01', bone = 28422, scale = 0.45 },
    ballProp = 'prop_ping_pong',
    anim = {
        dict = 'mini@tennis', femaleDict = 'mini@tennis@female',
        ready = 'ready_position_idle_01', serve = 'close_fh_md',
        fh = { lo = 'close_fh_lo', md = 'close_fh_md', hi = 'close_fh_hi' },
        bh = { lo = 'close_bh_lo', md = 'close_bh_md', hi = 'close_bh_hi' },
        smash = 'close_fh_hi',
        win = { 'react_win_01', 'react_win_02' },
        lose = { 'react_lose_01', 'react_lose_02' },
    },
    gains = { winner = { mind = 0.25, stamina = 0.1 }, loser = { mind = 0.18, stamina = 0.08 } },
    npc = RALLY_NPC('pp'),
}

-- Beach volleyball: custom clips (stream/aty_ls_volley.ycd, anims/gen_volley.mjs; GTA has none). Rally scoring to
-- 15, win by 2, the team that wins the point serves (and rotates its server). 1v1 or 2v2; with an NPC level the
-- empty slots (teammate included) are bots. The ball is played in the air: A = left, D = right of the body,
-- low = bump, mid = set, high = spike. Place the station with no prop on the centre of the net, heading
-- along the court (16 m x 8 m).
Config.Games.volleyball = {
    modes = { { id = 'duel', label = 'mode_duel', min = 2, max = 2 }, { id = 'doubles', label = 'mode_doubles', min = 4, max = 4 } },
    scoring = 'points', points = 15, winBy = 2, serveRule = 'winner',
    free = true, court = { halfWidth = 4.0, halfLength = 8.0 }, reach = 1.6, runSpeed = 5.8,
    ballSpeed = { serve = 6.0, good = 5.6, perfect = 6.5, power = 8.5 },          -- metres per second (~1.7 s a rally shot)
    smashFrom = { md = true, hi = true },                                          -- Q on a mid / high ball = spike (anim.smash)
    ballRadius = 0.11,
    contactMs = { vb_bump = 330, vb_set = 330, vb_spike = 470, vb_serve = 600 },   -- contact frames (anims/gen_volley.mjs)
    twoHands = true,                                                               -- the ball meets both hands...
    oneHand = { vb_spike = true, vb_serve = true },                                -- ...except on the overhead hits
    -- serve: in the left hand until the toss (frame 9 of vb_serve, 30 fps), then up to the right hand's contact;
    -- `hit` = where that hand meets it (ped-relative), used until the first serve measures it
    serveToss = { releaseMs = 300, lift = 0.35, hit = vector3(0.22, 0.42, 1.0) },
    -- receive box: each player (and bot) shuffles inside lateral x depth metres (both ways) around their slot,
    -- facing the net: crouched ready stance (hands clasped) standing, vb_step_* shuffle loops moving (WASD = net-relative)
    box = {
        lateral = 2.6, depth = 2.8, moveSpeed = 1.0,   -- walking strafe (1 = walk, 2 = run)
        speed = 1.8,                                   -- metres per second of that strafe: the server's bot reach check
        animRate = 1.15,                               -- vb_step_* cover 1.56 m/s at rate 1 (anims/gen_volley.mjs STEP_A)
        anim = {
            ready = { 'aty_ls_volley', 'vb_ready' },   -- crouched, hands clasped in front
            -- custom volleyball steps: crouched shuffle, arms forward (anims/gen_volley.mjs stepKeys)
            fwd = { 'aty_ls_volley', 'vb_step_f' }, bwd = { 'aty_ls_volley', 'vb_step_b' },
            left = { 'aty_ls_volley', 'vb_step_l' }, right = { 'aty_ls_volley', 'vb_step_r' },
        },
    },
    -- GTA has no volleyball net: our own static net (posts 8.4 m apart, band 1.43-2.43 m)
    net = { model = 'aty_ls_vb_net', z = 0.0, frozen = true },   -- our own (anims/tablegames_props.py)
    layout = {
        duel = { a = { { offset = { 0.0, -4.2, 0.0 }, heading = 0.0 } }, b = { { offset = { 0.0, 4.2, 0.0 }, heading = 180.0 } } },
        doubles = {
            a = { { offset = { -1.8, -3.4, 0.0 }, heading = 0.0 }, { offset = { 1.8, -5.2, 0.0 }, heading = 0.0 } },
            b = { { offset = { 1.8, 3.4, 0.0 }, heading = 180.0 }, { offset = { -1.8, 5.2, 0.0 }, heading = 180.0 } },
        },
    },
    ends = { a = { offset = { 0.0, -4.2, 0.0 }, heading = 0.0 }, b = { offset = { 0.0, 4.2, 0.0 }, heading = 180.0 } },
    sideLabels = { bh = 'g_rl_left', fh = 'g_rl_right' },
    -- (no second `reach` here: free mode uses the 1.6 m ring above; a later key would override it)
    bounceAt = 1.0, ballHeight = { lo = 0.95, md = 1.95, hi = 2.15 }, arc = 3.6, groundZ = 0.0,
    flightMs = { 1900, 2300 },
    serveMs = 2200,
    goodFactor = 0.94, perfectFactor = 0.88, powerFactor = 0.8, minFlightMs = 1200,
    perfectMs = 120, goodMs = 280,
    serveWaitMs = 7000,
    pointPauseMs = 2300,
    leaveDistance = 4.5,                         -- from the slot; the receive box corner is ~3.8 m
    -- custom clips (anims/gen_volley.mjs) are authored in GTA's root space, so they play on a normally placed ped;
    -- swings play full body (the bump's leg drive, the spike's hop)
    fullBodySwings = true,
    ballProp = 'prop_beach_volball01',
    anim = {
        dict = 'aty_ls_volley',
        ready = 'vb_ready', serve = 'vb_serve',
        fh = { lo = 'vb_bump', md = 'vb_set', hi = 'vb_spike' },
        bh = { lo = 'vb_bump', md = 'vb_set', hi = 'vb_spike' },
        smash = 'vb_spike',
        win = { { 'mini@tennis', 'react_win_01' }, { 'mini@tennis', 'react_win_02' } },
        lose = { { 'mini@tennis', 'react_lose_01' }, { 'mini@tennis', 'react_lose_02' } },
    },
    gains = { winner = { stamina = 0.32, strength = 0.12 }, loser = { stamina = 0.24, strength = 0.08 } },
    npc = {
        enabled = true,
        gainScale = 0.5,
        levels = {
            { id = 'rookie', label = 'vb_npc_rookie', models = { 'a_m_y_beach_01', 'a_f_y_beach_01' }, model = 'a_m_y_beach_01', perfect = 0.10, good = 0.62, power = 0.05 },
            { id = 'club', label = 'vb_npc_club', models = { 'a_m_y_beach_02', 'a_f_m_beach_01' }, model = 'a_m_y_beach_02', perfect = 0.22, good = 0.62, power = 0.12 },
            { id = 'coach', label = 'vb_npc_coach', models = { 'a_m_y_surfer_01', 'a_f_y_fitness_01' }, model = 'a_m_y_surfer_01', perfect = 0.35, good = 0.55, power = 0.2 },
            { id = 'pro', label = 'vb_npc_pro', models = { 'a_m_y_musclbeac_02', 'a_f_y_fitness_02' }, model = 'a_m_y_musclbeac_02', perfect = 0.5, good = 0.44, power = 0.3 },
        },
    },
}
