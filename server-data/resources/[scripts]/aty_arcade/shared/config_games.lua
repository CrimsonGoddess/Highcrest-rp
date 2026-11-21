-- Game configuration for Phase 2-4 machines (spec section 4.4).
-- Markers: [ESTIMATE] = design assumption, measured later; [UNVERIFIED] = not confirmed.
-- Odds (Gacha Rarities/Pity) are server-only: server/config_odds.lua.
Config = Config or {}

Config.Strength = {                -- Phase 2
    Models = { cabinet = 'sum_prop_arcade_strength_01a', hammer = 'sum_prop_arcade_strength_ham_01a',
               bar = 'sum_prop_arcade_str_bar_01a', lightOn = 'sum_prop_arcade_str_lighton', lightOff = 'sum_prop_arcade_str_lightoff' },
               -- "ham" = hammer: name is inferred [UNVERIFIED]; the Phase 2 probe verifies it
    Anim = { male = 'anim_heist@arcade@strength@male@', female = 'anim_heist@arcade@strength@female@' }, -- clips: enter, windup_loop, hit_bad/average/good/perfect, result_*, exit
    Meter = { PeriodMs = 1400, WindowMs = 6000, Curve = 'sine' },  -- power meter oscillation (server seeded, Arcade.Util.StrengthPower)
    Tiers = { bad = 0.0, average = 0.45, good = 0.75, perfect = 0.93 }, -- normalized power thresholds
    -- [MEASURED, aty_arcade_probe str_models 2026-11-01] cabinet x +-0.848, y +-0.523, z 0..2.926, front -Y; bone 3 (the pad) at
    -- 0, -0.191, 0.535. The bar, the lights and the cabinet share one origin: the bar strip spans z 0.534..2.043 at offset 0, so it
    -- rests BarTravel lower (hidden under the pad) and rises by power * BarTravel. Lights z 2.42..2.52.
    BarTravel = 1.509,
    BarRiseMs = 900, BarHoldMs = 3000,   -- the bar climbs this fast after the hit, stays up this long, then sinks back
    -- [MEASURED, str_scene] the clips play in a synchronised scene at the cabinet origin: enter / result_* / exit stand at 0, -1.05
    -- facing the cabinet (+Y), idle / windup_loop / hit_* at the side stance 0.86, -0.90. enter = 4.00 s, hit_* 5.3-5.5 s, the
    -- hammer lands at the lowest right hand: bad 0.166, average 0.143, good 0.176, perfect 0.213 of the clip.
    -- Scene placement [MEASURED, str_land 2026-11-02, the owner-tuned hammer]: played AT the cabinet origin the ped stood beside the pad
    -- turned 90 deg left and the head landed at 0.33, -0.70 (play test: "turned 90 degrees to the left"). Turned by -79.4 deg and moved by
    -- 0.627, 0.262 the ped stands 0.75 m in front of the pad facing the tower and the head comes down on the pad (bone 3, 0, -0.191).
    Scene = { offset = vector3(0.627, 0.262, 0.0), heading = -79.4 },
    Stand = { offset = vector3(-0.10, -0.75, 0.0), heading = 0.0 },
    -- 2026-11-01 play test ("the swing animation plays twice ... it should only be get ready, swing, cheer"): enter and windup_loop both
    -- swing, so the round is ready (idle, loop) -> hit_<tier> -> result_<tier>, then the ped is handed back (no exit clip)
    Clips = { ready = 'idle' },
    -- the reaction after hit_<tier> (play test: result_<tier> swings once more, so it is not used): the MP celebration emotes
    -- anim@mp_player_intcelebration<male|female>@<name>, clip <name> [refs/animations, both genders present]
    Cheer = { perfect = 'jazz_hands', good = 'thumbs_up', average = 'thumbs_up', bad = 'face_palm' },
    CheerStepBack = 0.5,           -- m: the ped steps back from the cabinet before the cheer (it went into the machine, play test)
    ImpactMs = { bad = 900, average = 760, good = 935, perfect = 1170 },
    MeterDelayMs = 2500,           -- the meter starts this long after the session start (the walk to the stand, both sides count)
    PressSlackMs = 250,            -- a press may be this far (+ the player's ping) from the server's own clock
    ResultDelayMs = 3200,          -- press -> result + tickets (swing + bar climb)
    -- the hammer leaves the hand when hit_<tier> is over, before result_<tier> (the cheer / the shrug) starts [MEASURED hit_* lengths]
    HitMs = { bad = 5430, average = 5300, good = 5300, perfect = 5500 },
    HandAfterLeaveMs = 2500,       -- left before the swing: through exit
}

-- Props held in a hand during a round, drawn on every client from the holder's state bag `aty_arcade:hand` (client/hands.lua).
-- The hammer [MEASURED, aty_arcade_probe str_geo / str_grip / str_check 2026-11-01]: model head at +z (0.28..0.43), handle -0.30..0.25,
-- end knob -0.40..-0.35. No prop clip exists and the two hands slide on the handle through the clips, so no rigid pose keeps both on it
-- all the time: the handle runs from the right hand (model z -0.30) through the left hand in windup_loop (the pose the player sees
-- while aiming: left hand off the handle 0.5 cm male / 8 cm female), head beyond the left hand (over the shoulder), head face in the
-- swing plane (scratchpad hammer3.py). Zero offsets on PH_R_Hand / PH_L_Hand were measured too: the other hand 25-36 cm off.
Config.Hands = {
    strength_hammer = {
        model = 'sum_prop_arcade_strength_ham_01a', bone = 57005,
        -- male: fitted in game by the owner with arcade_hand (2026-11-02); female: the same correction applied to the measured
        -- female pose (not tuned on a female ped yet)
        offset = { male = vector3(0.133, 0.119, 0.015), female = vector3(0.117, 0.132, 0.028) },
        rot    = { male = vector3(-127.4, -111.7, -137.6), female = vector3(-128.5, -108.2, -131.1) },
    },
    -- the basketball in the right hand during a round (hidden from the release until the arms come down). A sphere: only the offset
    -- matters. male [MEASURED]: where aty_lifestyle draws it in `hold` (hands' midpoint + 0.07 forward) in the right hand bone's
    -- frame (probe bb_ls); female = the same, not measured. Tune with `arcade_hand basketball`.
    basketball = {
        model = 'prop_bskball_01', bone = 57005,
        offset = { male = vector3(0.184, -0.036, -0.081), female = vector3(0.184, -0.036, -0.081) },
        rot    = { male = vector3(0.0, 0.0, 0.0), female = vector3(0.0, 0.0, 0.0) },
    },
    -- the light gun cabinet's gun (Config.Cabinet.Profiles.ch_prop_arcade_gun_01a): the arcade's own toy light gun, a plain prop (no
    -- weapon model: anticheats watch those) on the right hand's prop bone [MEASURED 2026-11-05, arcade_cl_handprop on a clone ped]:
    -- 0.32 m long, its barrel along +Y; in aimidle PH_R_Hand's axes are the cabinet's own (x right, y to the screen, z up), so the
    -- gun points at the screen with no offset (the clips are authored around it).
    -- the water race's water pistol (our own: tools/props/build_splash.py, origin at the grip's top, the barrel along +Y), held in
    -- the light gun clips like the light gun [ESTIMATE: tune with arcade_hand water_gun]
    water_gun = {
        model = 'aty_arcade_splash_gun_01', standIn = 'ch_prop_arcade_wpngun_01a', bone = 28422,
        offset = { male = vector3(0.0, 0.0, 0.0), female = vector3(0.0, 0.0, 0.0) },
        rot    = { male = vector3(0.0, 0.0, 0.0), female = vector3(0.0, 0.0, 0.0) },
    },
    light_gun = {
        model = 'ch_prop_arcade_wpngun_01a', bone = 28422,
        offset = { male = vector3(0.0, 0.0, 0.0), female = vector3(0.0, 0.0, 0.0) },
        rot    = { male = vector3(0.0, 0.0, 0.0), female = vector3(0.0, 0.0, 0.0) },
    },
    -- the capsule taken from a capsule machine, one per rarity (Config.Gacha.Capsule; `standIn` while aty_arcade_assets does not stream
    -- it). A sphere of r 0.04 held in the fingers [ESTIMATE, not seen in game]: tune with `arcade_hand capsule_epic`.
    capsule_common = {
        model = 'aty_arcade_capsule_01', standIn = 'prop_poolball_2', bone = 57005,
        offset = { male = vector3(0.10, 0.02, -0.03), female = vector3(0.09, 0.02, -0.03) },
        rot    = { male = vector3(0.0, 0.0, 0.0), female = vector3(0.0, 0.0, 0.0) },
    },
    capsule_rare = {
        model = 'aty_arcade_capsule_02', standIn = 'prop_poolball_4', bone = 57005,
        offset = { male = vector3(0.10, 0.02, -0.03), female = vector3(0.09, 0.02, -0.03) },
        rot    = { male = vector3(0.0, 0.0, 0.0), female = vector3(0.0, 0.0, 0.0) },
    },
    capsule_epic = {
        model = 'aty_arcade_capsule_03', standIn = 'prop_poolball_1', bone = 57005,
        offset = { male = vector3(0.10, 0.02, -0.03), female = vector3(0.09, 0.02, -0.03) },
        rot    = { male = vector3(0.0, 0.0, 0.0), female = vector3(0.0, 0.0, 0.0) },
    },
}

-- Basketball (Phase 2). Every offset is in the MACHINE frame: x right, y toward the hoop (the player stands on -Y), z up from the floor.
-- prop_bball_arcade_01 has its origin in its middle (z -1.09..1.09, the stream lifts it onto the floor). [MEASURED 2026-11-02, rays]:
-- the hoop's collision is a SOLID disc at z 1.64 (x -0.25..0.30, y 0.55..1.05), the backboard plane y 1.10 from z 1.10 to the top
-- 2.18, a sloped panel in front of the hoop (z 1.5 at y -0.35 down to 1.2 at y 0.08), the return ramp under the hoop (z 0.73..0.96).
-- A real ball cannot pass the disc: the ball flies the server's path kinematically (Util.BallShot, the same function on both sides),
-- goes to physics only after it is through the hoop, or at the moment it misses.
Config.Basketball = {
    Cabinet = 'prop_bball_arcade_01', Ball = 'prop_bskball_01', -- the ball: 0.24 m
    RoundSec = 30,
    StartDelayMs = 2500,                 -- the walk to the line; the clock starts after it
    Stand = { offset = vector3(0.0, -1.55, 0.0), heading = 0.0 },  -- where the player throws from, facing the hoop
    Release = { offset = vector3(0.04, -1.11, 1.78) },             -- [MEASURED] the ball at the top of `shot` (probe bb_ls)
    -- the clips of aty_lifestyle's streetball (stream/aty_arcade_basketball.ycd = aty_ls_basketball.ycd, FiveM Animation Studio):
    -- UPPER BODY only (flags 49 / 48: played full body the clip lifts the root ~1 m). `hold` = the ball at the chest (z 1.31), `shot` =
    -- jump shot, the ball leaves at its top (frame 19 of 30). [MEASURED 2026-11-02 on a clone ped]
    Anim = { dict = 'aty_arcade_basketball', hold = 'hold', shot = 'shot', releaseMs = 620, shotMs = 1050, handHiddenMs = 450 },
    BallRadius = 0.12,
    Hoop = { center = vector3(0.02, 0.80, 1.64), radius = 0.25 },
    Board = { y = 1.10, zMin = 1.10, zMax = 2.18, halfWidth = 0.54, restitution = 0.75, keep = 0.9 },
    -- The game is AIMING (play test 2026-11-05: "no bar, I want to see where I throw"): the mouse moves the aim, dots in the air show
    -- the throw's path, SPACE throws. The path is a real arc (Util.BallShot(yaw, power)): pitch fixed, the speed from the power (0.5 =
    -- down on the hoop's centre, `speedSpread` either way), the yaw off the line to the hoop. Through the ring's opening = a basket:
    -- inside the ring by the ball's radius = clean, within `rimIn` of its radius more = it rolls in off the rim, touching the outer
    -- part = rims out. With the aim's drift (Aim.Sway) the dots wander a little: the throw is the aim at the moment of the press.
    Throw = { pitch = 52.0, speedSpread = 0.30, rimIn = 0.6 },   -- [SIMULATED] a basket for power ~0.42..0.78 (banks included), yaw ±5.3°
    Aim = {
        MaxYaw = 8.0,                    -- degrees either side of the line to the hoop
        MouseYaw = 8.0,                  -- degrees per unit of mouse movement (a frame's GetDisabledControlNormal)
        MousePower = 0.8,                -- power per unit of mouse movement (up = stronger)
        Preview = 1.0,                   -- the part of the flight (to the hoop's height) drawn as dots: 1.0 = the whole path, with a ring
                                         -- where it comes down (play test 2026-11-05: the first 55% from behind "could not be read at all")
        Dots = 14, DotSize = 0.022,      -- dots and their radius (m); they fade along the arc
        Ring = 0.24,                     -- the landing ring at the hoop's height (m across: the ball's size); 0 = none
        -- the aim's drift (seeded, the server adds the same): amplitude at the start .. at the end of the round. With the whole path in
        -- view the drift is the difficulty: the dots sway over the hoop and the throw is the moment of the press.
        Sway = { yaw = { 0.8, 3.0 }, power = { 0.015, 0.050 }, periodsMs = { 1700, 2900 } },
    },
    Fever = { LastSec = 10, Points = 2 }, -- the last LastSec seconds of the round a basket is worth Points
    -- a made ball stays on its path (no collision) until it is `drop` under the hoop's disc, then physics takes it with its speed cut
    -- to `keep` (the net): it falls onto the return ramp (z 0.73..0.96) and rolls out. Released any lower it starts inside the
    -- cabinet's collision and falls through the floor (play test 2026-11-02).
    Net = { drop = 0.24, keep = 0.35 },
    MaxFlightSec = 1.6,                  -- no event by then: physics takes it
    MinShotIntervalMs = 850, MaxScore = 80, PressSlackMs = 250, ResultDelayMs = 1200, -- 850: the shot clip (1.0 s) mostly plays out first; MaxScore in points
    -- behind and to the left, high: the arc is seen from its side (straight behind it was a column of dots, play test 2026-11-05),
    -- the hoop, the player and the landing ring in view
    Camera = { offset = vector3(-1.9, -2.7, 2.3), lookAt = vector3(0.15, -0.05, 1.65), fov = 50.0, blendMs = 800 },
    Gravity = 9.81,
}

-- Air hockey (Phase 2): against the server's bot, or 1v1 (the opener waits WaitSec for a second player, who joins at the other end).
-- Table frame: x right, y toward side b (side a, the opener, stands on -Y), z up from
-- the floor. [MEASURED 2026-11-02, rays + model sizes]: prop_airhockey_01 1.29 x 2.26, origin on the floor; the playing surface z 0.81,
-- the rails' inner faces x ±0.53 / y ±0.99, top 0.84; the goal mouths in the end rails x ±0.19. Puck proair_hoc_puck d 0.102,
-- paddles prop_air_hoc_paddle_01 / 02 d 0.151 h 0.107 (origin in the middle).
-- The server runs the match (Util.PuckStep: the same function the clients step the puck with between messages): the puck, the bot,
-- goals, the score. The player's mallet is the client's (mouse, NUI cursor never: research, the cursor escaping to a second monitor);
-- a hit is predicted by the client at once and REPORTED { tick, mallet x/y, velocity }; the server checks it against its own puck at
-- that tick (HistoryTicks back, contact within HitTolerance, mallet in its own half, speed) and re-runs the puck from there.
Config.AirHockey = {
    Table = 'prop_airhockey_01', Puck = 'proair_hoc_puck', Mallet = 'prop_air_hoc_paddle_01', MalletBot = 'prop_air_hoc_paddle_02',
    Field = { halfX = 0.53, halfY = 0.99, goalHalfW = 0.19, surfaceZ = 0.81 },
    PuckRadius = 0.051, PuckHalfH = 0.008, MalletRadius = 0.075, MalletHalfH = 0.053,
    TickHz = 30, SubSteps = 4,
    Friction = 0.68,            -- the share of the puck's speed left after one second (the air table; 0.75 felt fast)
    Restitution = 0.9,          -- rails
    MalletRestitution = 0.9,
    MaxPuckSpeed = 3.6, MaxMalletSpeed = 3.5, -- 4.5 was "a little too fast" (play test 2026-11-02)
    FirstTo = 7, MatchMaxSec = 180, FaceoffDelayMs = 1500, WaitSec = 90,
    StuckSec = 3,               -- the puck all but still this long: it goes to the other side
    Stand = { offset = vector3(0.0, -1.35, 0.0), heading = 0.0 },
    -- over the player's end, looking down the table (the player's own ped is hidden from this camera)
    Camera = { offset = vector3(0.0, -1.55, 2.2), lookAt = vector3(0.0, 0.0, 0.81), fov = 60.0, blendMs = 800 },
    Input = { MouseScale = 0.3, KeySpeed = 1.2, SendHz = 20 }, -- metres per unit of mouse movement (0.9 was far too fast, play test); WASD m/s
    Bot = { Speed = 1.8, DecideTicks = 3, Error = 0.04, AttackSpeed = 2.3 }, -- decides every DecideTicks ticks (deterministic, Util.AhBotThink)
    MinHitTicks = 2,            -- a paddle touches the puck at most once per this many ticks (the same rule on the client and the server)
    HitTolerance = 0.06, HistoryTicks = 45, ResyncMs = 1000,
    -- a puck over the goal line counts this much later: a save the client saw just before the line reaches the server a ping late
    -- and can still undo it (play test: "I blocked it and it still went in")
    GoalGraceMs = 300,
}

-- Whack-a-mole (Phase 2). Machine frame: the player stands on -Y. The cabinet, the mole and the soft mallet are CUSTOM models
-- (aty_arcade_assets, generated by tools/props/build_whackamole.py: 0.92 x 0.88 x 2.17 m, playfield top 0.86, six round holes);
-- without that resource the type draws its STAND-IN (Config.MachineTypes standIn = 'prop_table_06', claw plushes as moles,
-- prop_tool_mallet) with its own layout. The moles come up on a SEEDED schedule (Util.MoleSchedule: the server and every client make
-- the same one from the seed), a hit is `hit { hole, tMs }`, checked by the server against that schedule.
Config.WhackAMole = {
    Cabinet = 'aty_arcade_mole_cab_01', Mole = 'aty_arcade_mole_01', Mallet = 'aty_arcade_mole_mallet_01',
    HoleCount = 6,
    -- per cabinet: the holes (back row then front row as the player sees them; the keys in the same order, Q W E / A S D), the
    -- playfield top, the mole's centre hidden / up, the mole's top above its centre (where the mallet lands)
    Layouts = {
        custom = { -- build_whackamole.py: HOLE_X / HOLE_Y, FIELD_Z1; each hole sits in a 14 mm dirt mound with a rubber lip (top
            -- ~0.885): the mole (0.29 tall) puts its paws on it when up
            top = 0.86, moleDownZ = 0.64, moleUpZ = 0.915, moleTop = 0.14,
            holes = {
                { x = -0.27, y = 0.10 }, { x = 0.0, y = 0.10 }, { x = 0.27, y = 0.10 },
                { x = -0.27, y = -0.17 }, { x = 0.0, y = -0.17 }, { x = 0.27, y = -0.17 },
            },
        },
        standIn = { -- [MEASURED] prop_table_06 1.44 x 0.85, top 0.817 (rays); the plushes 0.21 x 0.33, origin in their middle
            top = 0.817, moleDownZ = 0.62, moleUpZ = 0.92, moleTop = 0.17,
            holes = {
                { x = -0.42, y = 0.17 }, { x = 0.0, y = 0.17 }, { x = 0.42, y = 0.17 },
                { x = -0.42, y = -0.17 }, { x = 0.0, y = -0.17 }, { x = 0.42, y = -0.17 },
            },
            moles = { 'ch_prop_arcade_claw_plush_02a', 'ch_prop_arcade_claw_plush_03a', 'ch_prop_arcade_claw_plush_04a',
                'ch_prop_arcade_claw_plush_05a', 'ch_prop_arcade_claw_plush_06a', 'ch_prop_arcade_claw_plush_01a' },
            mallet = 'prop_tool_mallet',
        },
    },
    -- per mallet model: headUp = its head on the model's +Z end; grip -> head centre; grip -> the model's origin; the head's reach
    Mallets = {
        aty_arcade_mole_mallet_01 = { headUp = true, gripToHead = 0.34, gripToCentre = 0.0, headR = 0.08 },
        prop_tool_mallet = { headUp = true, gripToHead = 0.31, gripToCentre = 0.14, headR = 0.045 },
    },
    Keys = { { label = 'Q', control = 44 }, { label = 'W', control = 32 }, { label = 'E', control = 38 },
        { label = 'A', control = 34 }, { label = 'S', control = 33 }, { label = 'D', control = 35 } },
    RoundSec = 30, StartDelayMs = 2000,
    UpMs = { 950, 480 },        -- how long a mole stays up at the start / the end of the round (it speeds up)
    GapMs = { 700, 330 },       -- the time between two moles at the start / the end
    RiseMs = 110,               -- coming up / going down
    MinReactionMs = 120, MaxHitsPerSec = 8, PressSlackMs = 250, ResultDelayMs = 1200, -- MaxHitsPerSec: above the client's own gap (160 ms = 6.25 / s) with room for jitter
    Stand = { offset = vector3(0.0, -0.80, 0.0), heading = 0.0 },
    Camera = { offset = vector3(0.0, -1.20, 1.85), lookAt = vector3(0.0, 0.02, 0.82), fov = 55.0, blendMs = 700 },
    -- the mallet SWINGS round its grip (play test: "upside down, bolt upright, it just comes down on the head"): the shaft points from
    -- the grip (player side) into the table at `angle` degrees below the horizon (negative = raised); a hit swings it from restAngle to
    -- strikeAngle accelerating (swingMs), holds (holdMs), comes back (backMs). The model's own measures: Mallets. Shown only while a
    -- round is on.
    MalletSwing = { restAngle = -30.0, strikeAngle = 30.0, swingMs = 85, holdMs = 45, backMs = 170, shake = 0.07 },
}

-- Screen cabinet (Phase 3). The game runs on the cabinet's own screen: a DUI page (ui/dui.html) drawn as a textured quad over the
-- model's screen (Screens), so every cabinet shows its own game and any model with a measured screen works (Rockstar or MLO).
-- The games are our own deterministic cores (shared/games/*.js; NO ROM / emulator, research 6): the server replays every run.
Config.Cabinet = {
    Games = {                      -- the games the player picks from at the pay panel, in this order (a key: letters, 8 at most)
        { key = 'serpent' },       -- steer a growing line, eat the dots
        { key = 'leap' },          -- our own side-scrolling platformer: run, jump, stomp, grab the gems
        { key = 'bricks' },        -- brick breaker: paddle, ball, neon bricks, a new wall every level
        { key = 'stack' },         -- stacker: drop the sliding slab on the tower, the overhang is cut off
        { key = 'memory' },        -- watch the pads light up, repeat the sequence, one more each round
        { key = 'highway' },       -- top-down lane racer: weave through night traffic, coins, boost
        { key = 'cavern' },        -- one-button cave flyer: hold to climb, the tunnel narrows
        { key = 'nova' },          -- vertical shooter: waves of drones, divers, twin-shot capsules
        { key = 'guard' },         -- four-way defence: fire up / right / down / left before they reach the core
        { key = 'blaster', profileOnly = true }, -- light gun gallery: aim, shoot the cans and birds, never the bombs (the gun cabinet only)
        { key = 'steprush', profileOnly = true }, -- dance: step on the arrows on the beat (the dance machine only)
    },
    ScreenTypes = { cabinet = true, dance = true }, -- machine types that play a cabinet run on a screen (server/cabinet.lua, client/screens.lua)
    MusicRadius = 14.0,            -- m: a game with music (the dance machine) is heard by the people near, fading out to here
    MaxRunSec = 240,               -- integer s: a run ends on the server's clock (also capped by Config.Security.SessionMaxSec - 15)
    MaxInputs = 20000,             -- integer: button presses per run
    StartDelayMs = 2500,           -- integer ms: sitting down + the countdown before the first tick
    ResultDelayMs = 1500,          -- integer ms: the game-over screen before the result
    LagMs = 1500,                  -- integer ms: a press may reach the server this late (+ ping), behind its own clock
    LeadMs = 400,                  -- integer ms: and this far ahead (clock drift)
    SpectateRadius = 15.0,
    -- Screens [MEASURED, aty_arcade_probe cab_dims 2026-11-03]: the screen quad in the model's frame (front = -Y). The `_scrn_uv` props
    -- share the cabinet origin: x -0.273..0.272, y -0.160 (bottom edge) .. 0.051 (top edge), z 1.018..1.388, tilted back ~30 deg.
    -- The glass is a CRT: it bulges out in the middle (play test 2026-11-03: a flat quad was hidden behind a grey dome). The page
    -- is drawn on a grid that follows it: every point is pushed out of the flat screen along its normal by
    -- push + bulge * (1 - u^4) * (1 - v^4) (u, v = -1..1 across the screen), grid = cells across / down.
    Screens = {
        default = { bl = vector3(-0.273, -0.160, 1.018), br = vector3(0.272, -0.160, 1.018), tl = vector3(-0.273, 0.051, 1.388),
                    tr = vector3(0.272, 0.051, 1.388), push = 0.006, bulge = 0.042, grid = { 4, 4 } },
        -- per model, when it differs: ['model_name'] = { bl, br, tl, tr, push }
        -- the race booth's LEFT screen [MEASURED 2026-11-05, ch_prop_arcade_race_01a_screen_p1 box: x -1.132..-0.201, y 0.651..0.671,
        -- z 0.944..1.643]: a flat panel facing the seats (no CRT bulge), drawn 1.2 cm in front of it
        ch_prop_arcade_race_01a = { bl = vector3(-1.132, 0.651, 0.944), br = vector3(-0.201, 0.651, 0.944), tl = vector3(-1.132, 0.651, 1.643),
                                    tr = vector3(-0.201, 0.651, 1.643), push = 0.012, bulge = 0.0, grid = { 1, 1 } },
        -- the light gun cabinet's LEFT screen [MEASURED 2026-11-05, ch_prop_arcade_gun_01a_screen_p1 box: x -0.895..-0.053,
        -- y 0.717..0.737, z 1.032..1.695]: a flat panel facing the player
        ch_prop_arcade_gun_01a = { bl = vector3(-0.895, 0.717, 1.032), br = vector3(-0.053, 0.717, 1.032), tl = vector3(-0.895, 0.717, 1.695),
                                   tr = vector3(-0.053, 0.717, 1.695), push = 0.012, bulge = 0.0, grid = { 1, 1 } },
        -- the dance machine's screen [FROM THE BUILD, tools/props/build_dance.py]: 1.00 x 0.78 m, leaning back 12 deg, the glass's front
        aty_arcade_dance_01 = { bl = vector3(-0.50, 0.0227, 1.2310), br = vector3(0.50, 0.0227, 1.2310), tl = vector3(-0.50, 0.1849, 1.9940),
                                tr = vector3(0.50, 0.1849, 1.9940), push = 0.010, bulge = 0.0, grid = { 1, 1 } },
    },
    ScreenPx = { 512, 400 },       -- DUI size (the quad is 0.545 x 0.426 m, ~4:3); above 512 risks a crash (reference B.7)
    PedAnim = { dict = 'anim_casino_a@amb@casino@games@arcadecabinet@maleleft' }, -- enter / playidle / win / lose / exit (anim refs)
    -- Cabinets that are not the stand-up default: their own seats, clips, games, start delay and camera.
    -- The race booth (ch_prop_arcade_race_01a, GTA's sit-down racer) [MEASURED 2026-11-05]: 2.63 W x 1.86 D x 2.21 H, a roofed booth with
    -- two flat screens on its back wall (y 0.66), ONE box of collision over all of it (the ped's collision with it is off while it
    -- plays). The arcade's driving clips (anim_heist@arcade@driving@car@<gender>@) are authored on the BOOTH's origin: seated at the
    -- left screen the root is at (-0.638, -0.230), the head (-0.66, -0.44, 1.13) = 1.10 m before the screen, the hands on the wheel at
    -- (-0.80 / -0.49, 0.035, 0.96); enter_left_a starts outside the left side at (-1.628, -0.562). The car seat
    -- (ch_prop_arcade_race_car_01a, 1.23 x 1.95 x 0.91, its wheel on bone 4 at 0.007, 0.274, 0.639) is a separate prop: its open
    -- cockpit is y -0.35..0.20 of its own frame, so it sits at (-0.645, -0.05) for the pelvis to rest at the back of the cockpit
    -- [ESTIMATE from the cockpit scan; check in game]. One seat plays (the left screen); the right seat is there for the look.
    Profiles = {
        ch_prop_arcade_race_01a = {
            games = { 'highway' },           -- the race booth runs the lane racer only
            startDelayMs = 7000,             -- the walk, climbing into the seat and idle_to_race before the first tick
            seats = { model = 'ch_prop_arcade_race_car_01a', at = { vector3(-0.645, -0.05, 0.0), vector3(0.645, -0.05, 0.0) } },
            walk = vector3(-1.628, -0.562, 0.0), -- where enter_left_a starts
            dict = 'anim_heist@arcade@driving@car@%s@', -- gender
            clips = { enter = 'enter_left_a', idle = 'idle', go = 'idle_to_race', race = 'racing_a', stop = 'race_to_idle', win = 'win',
                      lose = 'lose', exit = 'exit_left' },
            seatClips = { idle = 'prop_car_idle', race = 'prop_car_racing_a' }, -- the seat's own clips (its steering wheel)
            camera = { pos = vector3(-0.64, -1.05, 1.60), lookAt = vector3(-0.667, 0.66, 1.29), fov = 50.0 },
            noCollision = true,
        },
        -- The light gun cabinet (ch_prop_arcade_gun_01a, GTA's two-player gun game) [MEASURED 2026-11-05, arcade_cl_scene on a clone
        -- ped]: 1.96 W x 0.91 D x 2.28 H, two flat screens on its front (y 0.717). The arcade's light gun clips
        -- (anim_heist@arcade@light_gun@<gender>@left@) are authored on the cabinet's origin: the player stands at (-0.542, -0.688)
        -- before the left screen (enter starts there); idle = the hands down, idle_to_aim raises both hands to (-0.40, -0.33, 1.50)
        -- and aimidle holds them there; win / lose go from the aim back to the idle pose (then exit_from_idle), leaving mid-aim
        -- takes exit_from_aimed. One player (the left screen). The cabinet has no gun of its own: a held prop (`hand`).
        -- The mouse moves the crosshair (`aim.speed` field pixels per unit of the mouse's look input, `aim.padSpeed` per second of
        -- a full stick), the left button shoots, R / SPACE reloads. The camera stands just past the gun's muzzle (y 0.011 while
        -- aiming) square to the screen, so neither the ped nor the gun covers the field; the cabinet's base reaches y 0.05 only up
        -- to z 0.8 (collision probe), the screen's front edge is at y 0.607.
        ch_prop_arcade_gun_01a = {
            games = { 'blaster' },           -- the gun cabinet runs the shooting gallery only (a profileOnly game)
            startDelayMs = 6000,             -- the walk, enter and idle_to_aim before the first tick
            walk = vector3(-0.542, -0.688, 0.0),
            dict = 'anim_heist@arcade@light_gun@%s@left@',
            clips = { enter = 'enter', idle = 'idle', go = 'idle_to_aim', race = 'aimidle', win = 'win', lose = 'lose',
                      exit = 'exit_from_idle', exitAimed = 'exit_from_aimed' },
            hand = 'light_gun',              -- the gun in the hand while the run lasts (Config.Hands, drawn on every client)
            aim = { speed = 70.0, padSpeed = 520.0 },
            camera = { pos = vector3(-0.474, 0.06, 1.40), lookAt = vector3(-0.474, 0.717, 1.36), fov = 58.0 },
            noCollision = true,
        },
        -- The dance machine "Step Rush" (aty_arcade_dance_01, our own: tools/props/build_dance.py) [FROM THE BUILD]: 1.56 W x 1.93 D x
        -- 2.48 H, the screen over the console, the 3 x 3 step pad in front of it (y -1.29 .. -0.05, its panels' top at z 0.062); the
        -- player dances on the pad's centre (0, -0.67), facing the screen. No clips are authored on it: the nightclub's solo dance clips
        -- (in place) play where the ped stands, a step turns it to that way's clip, <intensity>_<way> (the intensity by how many steps
        -- came in the last 2 s). The arrow keys or W A S D step; a lit arrow (the glow prop, `pad`) lies on the stepped panel while the
        -- key is held, on every client near (a spectator's from the run's feed). The music is the screen page's own
        -- (web/src/dui/music.js): `volume` on the player's own run, fading out over MusicRadius for the people near.
        -- The camera is high behind the player, so the head stays under the screen's bottom edge [ESTIMATE: check in game].
        aty_arcade_dance_01 = {
            games = { 'steprush' },
            startDelayMs = 4000,             -- the walk onto the pad and the intro clip before the first tick (then a 2-bar count-in)
            walk = vector3(0.0, -0.67, 0.0),
            dance = {
                dict = 'anim@amb@nightclub@mini@dance@dance_solo@%s@var_a@', -- gender: intro, outro, <low|med|high>_<way>
                ways = { [1] = 'center_up', [2] = 'right', [3] = 'center_down', [4] = 'left' }, -- by key: up, right, down, left
                idle = 'center',                 -- no step for idleMs
                intensity = { { 0, 'low' }, { 4, 'med' }, { 7, 'high' } }, -- steps in the last 2 s -> the clip's intensity
                minGapMs = 280,                  -- a clip plays at least this long before the next
                idleMs = 1200,
            },
            pad = {
                glow = 'aty_arcade_dance_glow_01', z = 0.063, -- x, y on the pad, w = the arrow's heading (it points +y)
                arrows = { [1] = vector4(0.0, -0.29, 0.0, 0.0), [2] = vector4(0.38, -0.67, 0.0, -90.0),
                           [3] = vector4(0.0, -1.05, 0.0, 180.0), [4] = vector4(-0.38, -0.67, 0.0, 90.0) },
            },
            volume = 0.6,
            camera = { pos = vector3(0.0, -1.40, 2.62), lookAt = vector3(0.0, 0.11, 1.58), fov = 44.0 },
        },
    },
}

-- Love tester (server/love.lua decides, client/machines/love.lua shows it): GTA's own arcade machine, its 10 lamp props and the
-- arcade's two-player clips. One squeeze of the handle, alone or as a couple (the second player takes the right handle).
-- [MEASURED 2026-11-05, arcade_cl_profile / arcade_cl_scene on a clone ped]: ch_prop_arcade_love_01a 1.89 W x 0.59 D x 2.68 H, origin
-- on the floor, the players on -Y. The lamps share the cabinet's origin: one column x -0.56..-0.17 (the left seat's), bottom to top
-- ice 1.07, cold 1.19, thaw 1.30, clam 1.41, warm 1.52, flush 1.63, gett 1.74, burn 1.86, hot 1.97, sizz 2.08 (z); the right seat's
-- column = the same props RightColumnX further right [ESTIMATE: the mirror of the left one]. The clips run in a scene on the cabinet's
-- origin: the left seat's root at (-0.38, -0.53), the right's at (0.38, -0.53); each grips a handle with the outer hand
-- (±0.44, -0.26, 1.09), the inner hands meet at (±0.14, -0.38, 0.93) (the couple holds hands).
Config.Love = {
    Lamps = { 'ch_prop_arc_love_btn_ice', 'ch_prop_arc_love_btn_cold', 'ch_prop_arc_love_btn_thaw', 'ch_prop_arc_love_btn_clam',
              'ch_prop_arc_love_btn_warm', 'ch_prop_arc_love_btn_flush', 'ch_prop_arc_love_btn_gett', 'ch_prop_arc_love_btn_burn',
              'ch_prop_arc_love_btn_hot', 'ch_prop_arc_love_btn_sizz' }, -- level 1 (bottom) .. 10 (top)
    RightColumnX = 0.727,
    Tiers = { 'worst', 'bad', 'average', 'good', 'perfect' }, -- levels 1-2 .. 9-10 (the clips' names); Config.TicketTables.love
    Weights = { 8, 12, 16, 18, 16, 12, 8, 5, 3, 2 },          -- how often each level 1..10 comes up (server)
    WaitSec = 12,               -- couple: the opener waits this long for a partner, then plays alone
    StartInMs = 2600,           -- the walk to the handle and the enter clip before the lamps run
    ScanMs = 3500,              -- the lamps run up and down, then stop on the level
    ResultMs = 4200,            -- the reaction clip before the result and the tickets
    LingerMs = 6000,            -- the lamps stay lit this long after the result
    Seats = {                   -- where each seat walks before the scene (the clip's root), facing the machine
        left = vector3(-0.38, -0.53, 0.0), right = vector3(0.38, -0.53, 0.0),
    },
    Dict = 'anim_heist@arcade@love@%s@%s@', -- gender (male / female), side (left / right): enter, idle, anticipation, <result>, exit
}

-- Fortune teller (Phase 4; server/fortune.lua picks, client/machines/fortune.lua shows). One coin: the teller in the glass case wakes
-- up and talks, then a fortune card comes out with one fortune of Pool, a lucky number and a lucky colour. The card is an item with
-- the text on it (metadata), so it can be shown around.
-- [MEASURED 2026-11-05, arcade_cl_entanim / arcade_cl_scene on a clone ped]: ch_prop_arcade_fortune_01a 0.91 W x 0.85 D x 2.06 H,
-- origin on the floor, the player on -Y, 9 bones. The teller is the cabinet itself: prop_body_loop_intro (1.33 s), prop_body_loop
-- (20.9 s), prop_body_loop_outro (2.0 s) play on it with PlayEntityAnim, one clip at a time (prop_mouth_loop replaces the body loop,
-- so it is not used). The player's clips run in a scene on the cabinet's origin, the root at (0, -0.91) facing it: enter 4.67 s,
-- start_game 4.0 s (the coin), idle 16.7 s (loop), reaction_* 5.0-6.7 s, exit 4.0 s.
Config.Fortune = {
    -- category -> the tone of each of its fortunes 1..n; the text is locale `fortune_<category>_<nn>` (01, 02, ...). The tone picks
    -- the player's reaction (Reactions). Add a fortune: one tone here + its text in every locale.
    Pool = {
        love      = { 'good', 'good', 'bad', 'good', 'mystic', 'bad', 'good', 'mystic', 'good', 'bad', 'mystic', 'good' },
        money     = { 'good', 'bad', 'good', 'bad', 'good', 'mystic', 'bad', 'good', 'mystic', 'bad', 'good', 'mystic' },
        health    = { 'good', 'bad', 'good', 'mystic', 'bad', 'good', 'bad', 'mystic' },
        adventure = { 'good', 'mystic', 'good', 'bad', 'good', 'mystic', 'good', 'bad', 'good', 'mystic' },
        warning   = { 'bad', 'bad', 'bad', 'mystic', 'bad', 'bad', 'mystic', 'bad', 'good', 'mystic' },
        mystic    = { 'mystic', 'mystic', 'good', 'mystic', 'mystic', 'good', 'bad', 'mystic' },
    },
    Colors = { 'red', 'teal', 'gold', 'violet', 'green', 'blue', 'white', 'silver', 'orange', 'pink' }, -- locale color_<key>
    Numbers = { 1, 99 },        -- the lucky number's range
    Reactions = {               -- the player's clip after the reading (reaction_<name>), one of the tone's at random
        good = { 'amused', 'surprised' }, bad = { 'disgusted', 'insulted', 'angry' }, mystic = { 'pondering', 'confused' },
    },
    StartInMs = 9000,           -- the walk, the enter clip and the coin (start_game) before the teller wakes
    TalkMs = 6500,              -- the teller talks
    RevealMs = 2500,            -- the reaction begins, then the card and the tickets
    AttractSec = { 120, 180 },  -- an idle teller does a short show every so often while somebody is near (client only)
    Seat = vector3(0.0, -0.91, 0.0), -- where the player walks before the scene (the clip's root), facing the machine
    Dict = 'anim_heist@arcade@fortune@%s@', -- the player's clips by gender (male / female); the teller's prop_* clips are in both
}

-- Punch machine (Phase 4; server/punch.lua decides, client/machines/punch.lua shows). Our own props (tools/props/build_punch.py):
-- aty_arcade_punch_01 the cabinet (0.74 W x 1.25 D x 2.34 H, origin on the floor in the middle of the tower, the player on -Y),
-- aty_arcade_punch_pad_01 the bag (pivot on its axle, Hinge), aty_arcade_punch_digit_0..9 lit LED digits (0.10 x 0.15 plates).
-- Three punches: in each window a ring closes in on the fixed target ring on the HUD (Arcade.Util.PunchRing, seeded per punch); the
-- closer they are at SPACE, the harder the punch. Score 0..999 per punch, the best one counts (tickets, leaderboard `punch`).
-- [MEASURED 2026-11-05, arcade_cl_upper: TaskPlayAnim flag 48 = upper body, the ped frozen: no lunge] the fist lands 0.74-0.79 m in
-- front of the ped, 0.31-0.48 m over its root (~1.3-1.45 m over the floor): heavy_punch_a right fist @711 ms, heavy_punch_b right
-- @838 ms, heavy_punch_c left @561 ms. The bag's centre hangs 0.35 m under the axle (z 1.43), its front 0.16 m before the axle: the
-- player stands 0.87 m before the axle, a little right of it (the fists land left of the ped's middle).
Config.Punch = {
    Models = { pad = 'aty_arcade_punch_pad_01', digit = 'aty_arcade_punch_digit_%d' },
    Hinge = vector3(0.0, -0.91, 1.78),   -- the bag's axle = the pad prop's origin
    Digits = { vector3(-0.115, -0.3555, 2.00), vector3(0.0, -0.3555, 2.00), vector3(0.115, -0.3555, 2.00) }, -- hundreds, tens, ones
    Pad = {                              -- degrees about the bag's x axis, + = swung back toward the tower
        Idle = 70.0,                     -- raised when nobody plays
        MaxSwing = 62.0,                 -- a 999 punch swings it this far (clear of the arm's gusset)
        SwingHz = 0.9, Damping = 2.6,    -- the swing after a punch: a damped spring
        DropMs = 1400, RaiseMs = 1200,   -- dropping for a round / going back up after it
    },
    Stand = vector3(0.10, -1.78, 0.0),   -- where the player stands, facing the bag
    Punches = 3,
    Ring = {
        PeriodMs = { 1500, 1250, 1050 }, -- the closing ring shrinks 1 -> 0 this fast, per punch (faster each time)
        WindowMs = 6000,                 -- no SPACE in this long: the server punches for the player (a weak one)
        Target = 0.32,                   -- the target ring's size (the closing ring starts at 1)
        Width = 0.26,                    -- this far from the target (in ring size) or more = no power at all
    },
    StartInMs = 2600,                    -- the walk and the bag dropping before the first window
    GapMs = 2400,                        -- a punch -> the next window (the punch clip, the bag swinging back)
    PressSlackMs = 250,                  -- a press may be this far (+ the player's ping) from the server's own clock
    ResultDelayMs = 2200,                -- the last punch -> the result and the tickets
    LingerMs = 8000,                     -- the digits keep the best score this long after the round
    Clips = {                            -- one per punch, upper body only (the legs stand still)
        Dict = 'melee@unarmed@streamed_core', List = { 'heavy_punch_a', 'heavy_punch_b', 'heavy_punch_c' }, ImpactMs = { 711, 838, 561 },
    },
    Ready = { Dict = 'anim@mp_player_intuppershadow_boxing', Clip = 'idle_a' }, -- the guard between punches (upper body, loop)
}

-- Light chaser "Lucky Loop" (Phase 4; server/chaser.lua decides, client/machines/chaser.lua shows). Our own props
-- (tools/props/build_chaser.py): aty_arcade_chaser_01 (1.04 W x 0.82 D x 2.44 H, origin on the floor in the middle, the player on -Y),
-- the running light aty_arcade_chaser_lamp_01 / _jp; the jackpot is lit on the punch machine's LED digit props.
-- One light runs round the ring of lamps (Arcade.Util.ChaserLamp: a seeded start, StepMs a lamp). SPACE: the server picks the
-- outcome (server/config_odds.lua ServerConfig.Odds.Chaser, weights per prize: nothing / 2 / 5 / 10 / 25 / the jackpot) and one of
-- its lamps; the light runs on at full speed and slows down onto that lamp (at least GlideMinLamps more, a smooth ease-out on every
-- screen), then pays it: the lamp's tickets, or on the JACKPOT lamp the jackpot: Base + PerPlay x the plays since the last jackpot
-- (aty_arcade_counters.plays_since_win of the machine), at most Max. 2026-11-05 play test: "it stops at once; it should slide and
-- stop where it was decided, and not always win" (the first version paid every lamp by the press time).
-- [MEASURED 2026-11-05, arcade_cl_scene against ch_prop_arcade_degenatron_01a] the arcade's own cabinet clips
-- (anim_heist@arcade@shared@<gender>@left@: enter, playidle, win, win_big, lose, lose_big, exit) run in a scene on the cabinet's
-- origin: the root at (0.007, -0.696) facing it, the hands rest at z ~0.98, y -0.40..-0.44 (the right one on our STOP button).
Config.Chaser = {
    Models = { lamp = 'aty_arcade_chaser_lamp_01', jackpot = 'aty_arcade_chaser_lamp_jp', digit = 'aty_arcade_punch_digit_%d' },
    -- a lamp's tickets clockwise from 12 o'clock, -1 = the JACKPOT lamp, 0 = nothing. The cabinet prints these
    -- (tools/props/build_chaser.py VALUES): change both together; every prize needs a weight in ServerConfig.Odds.Chaser.
    Values = { -1, 0, 2, 0, 5, 0, 2, 0, 10, 0, 2, 0, 25, 0, 2, 0, 10, 0, 2, 0, 5, 0, 2, 0 },
    Jackpot = { Base = 100, PerPlay = 2, Max = 500 },
    StepMs = 45,                   -- the light moves one lamp this often (a lap of 24 lamps = 1.08 s)
    StartInMs = 2400,              -- the walk and the enter clip before the light runs
    WindowMs = 15000,              -- no press in this long: the server stops the light
    GlideMinLamps = 12,            -- after SPACE the light runs at least this many more lamps while it slows down (3 x StepMs a lamp
                                   -- of the glide: 1.6 .. 4.7 s, the speed carries on smoothly from the run)
    ResultDelayMs = 5200,          -- SPACE -> the result and the tickets (the longest glide + the blink)
    LingerMs = 5000,               -- the stopped lamp blinks this long
    Ring = { centre = vector3(0.0, -0.2105, 1.60), radius = 0.38 }, -- where a lit lamp sits (its base, the face of the board)
    Digits = { x = { -0.165, -0.055, 0.055, 0.165 }, y = -0.2165, z = 1.575 }, -- the jackpot's four digits
    Seat = vector3(0.007, -0.70, 0.0), -- the clips' root
    Dict = 'anim_heist@arcade@shared@%s@left@', -- gender
}

-- Ticket Wheel (Phase 4; server/wheel.lua picks, client/machines/wheel.lua shows). Our own props (tools/props/build_wheel.py):
-- aty_arcade_wheel_01 the stand (1.94 W x 0.62 D x 2.62 H, origin on the floor under the hub, the player on -Y, to the LEFT of the
-- wheel), aty_arcade_wheel_disc_01 the wheel (pivot on its hub, 20 printed segments). The player pulls the wheel down on its left
-- side (SPACE); the server picks the prize by weight (server/config_odds.lua ServerConfig.Odds.Wheel) and the wheel turns Laps full
-- turns and on to it, slowing down over SpinMs, the same end on every screen.
-- [MEASURED 2026-11-05, arcade_cl_scene against vw_prop_vw_luckywheel_01a] the casino wheel clips
-- (anim_casino_a@amb@casino@games@lucky7wheel@<gender>: enter_right_to_baseidle 2.40 s, enter_to_armraisedidle 2.27 s,
-- armraisedidle (loop), armraisedidle_to_spinningidle_high 4.47 s = the pull and the step back, spinningidle_high (loop),
-- exit_to_standing 2.93 s; female shorter) run in a scene on the casino stand's origin: the raised left hand at (-1.106, -0.248,
-- 1.955), the enter starts at (-1.253, -1.137). Our wheel's peg circle passes through that hand at 10:30: the scene goes Scene right
-- of our hub. The hand pulls about 0.6 s into the pull clip (PullMs). The female hand rests 9 cm inside the pegs.
Config.Wheel = {
    Models = { disc = 'aty_arcade_wheel_disc_01' },
    -- a segment's tickets clockwise from 12 o'clock (seen from the front), as printed (tools/props/build_wheel.py SEGMENTS): change both
    -- together; every prize needs a weight in ServerConfig.Odds.Wheel
    Segments = { 100, 1, 5, 1, 2, 10, 1, 3, 2, 25, 1, 2, 5, 1, 3, 50, 1, 2, 10, 2 },
    Hub = vector3(0.0, -0.195, 1.404), -- the disc prop's pivot
    Scene = vector3(0.555, 0.0, 0.0),  -- the casino clips' scene origin, right of the hub
    Walk = vector3(-0.698, -1.137, 0.0), -- where the enter clip starts (the walk's end)
    Dict = 'anim_casino_a@amb@casino@games@lucky7wheel@%s', -- gender
    Cheer = { big = 'jazz_hands', mid = 'thumbs_up', low = 'face_palm' }, -- after the exit: anim@mp_player_intcelebration<male|female>@<name>
    CheerAt = { big = 25, mid = 5 },   -- tickets from which the cheer is big / mid (under: low)
    Laps = { 3, 5 },                   -- full turns before the prize (server RNG)
    SpinMs = { 5500, 7500 },           -- how long the wheel turns (server RNG): an ease-out
    Jitter = 0.38,                     -- the pointer ends this far off the segment's middle at most (a fraction of a segment)
    SpinSign = -1,                     -- the disc's roll sign that turns it counter-clockwise seen from the front [MEASURED
                                       -- 2026-11-05, arcade_cl_wheel: with +1 segment i landed as 20 - i, the turn was clockwise]
    ReadyInMs = 6000,                  -- the walk, the enter and the arm raise before the pull counts
    WindowMs = 15000,                  -- no pull in this long: the server spins the wheel
    PullMs = 600,                      -- the pull clip -> the wheel starts to turn
    RevealMs = 900,                    -- the wheel has stopped -> the result and the tickets
}

-- Capsule machine (Phase 4; server/gacha.lua decides, client/machines/gacha.lua shows it). One pull per play: the player turns the
-- knob, a capsule in its rarity's colour rolls out of the chute, the player takes it and it opens. The rarity weights and the pity
-- are server-only (server/config_odds.lua).
Config.Gacha = {
    Rarities = { 'common', 'rare', 'epic' }, -- rarest last (the pity guarantees the last one); every key needs a Pool, a Capsule,
                                             -- a Config.Hands.capsule_<key> and the locale result_capsule_<key>
    -- what a capsule holds, per rarity: the server draws one entry. `tickets = { min, max }`, or an `item` (+ `count`, default 1;
    -- `label`: its name on the result screen when it is not a claw plush of Config.Claw.Prizes)
    Pool = {
        common = { { tickets = { 3, 6 } } },
        rare   = { { tickets = { 12, 20 } } },
        epic   = {
            { item = 'arcade_plush_02' }, { item = 'arcade_plush_03' }, { item = 'arcade_plush_04' },
            { item = 'arcade_plush_05' }, { item = 'arcade_plush_06' },
        },
    },
    -- the capsule of each rarity (aty_arcade_assets: blue / purple / gold over white, r 0.04) and its stand-in (pool balls) while the
    -- custom model does not stream
    Capsule        = { common = 'aty_arcade_capsule_01', rare = 'aty_arcade_capsule_02', epic = 'aty_arcade_capsule_03' },
    CapsuleStandIn = { common = 'prop_poolball_2', rare = 'prop_poolball_4', epic = 'prop_poolball_1' },
    DispenseMs = 3600,  -- integer ms: from the start (walk + knob) to the capsule's drop; the server waits as long
    TakeMs     = 900,   -- integer ms: after the drop the capsule leaves the chute for the player's hand
    RevealMs   = 2400,  -- integer ms: from the drop to the result (the capsule opens)
    -- per model, in the machine frame: `stand` where the player stands, `chute` inside the chute, `lip` its mouth where the capsule stops.
    -- aty_arcade_gacha_01 [BUILT, tools/props/build_gacha.py]: the front y -0.29, the handle at z 1.00 (its grip out to y -0.37), the
    -- prize door's opening at y -0.362, its floor z 0.58 there rising to 0.595 at the bottom (y -0.293). The Rockstar models [MEASURED shape, arcade_cl_profile 2026-11-03; the customer
    -- side -Y and the knob / chute spots UNVERIFIED in game].
    -- prop_gumball_03: pedestal r 0.127 up to z 0.77, the mechanism z 0.78..0.96 (front y -0.11), the globe z 1.0..1.45 (r 0.23).
    -- prop_gumball_02: a pole with two heads at x -0.2 / 0.2 (z 0.82..1.22), a plate z 0.86..0.94 out of the front (y -0.10).
    -- prop_gumball_01: a box z 0.38..0.78 with its front at y -0.20, the upper part set back [ESTIMATE].
    Machines = {
        aty_arcade_gacha_01 = { stand = vector3(0.0, -0.72, 0.0), chute = vector3(0.0, -0.25, 0.66), lip = vector3(0.0, -0.32, 0.63) },
        prop_gumball_03 = { stand = vector3(0.0, -0.58, 0.0), chute = vector3(0.0, -0.08, 0.83), lip = vector3(0.0, -0.15, 0.80) },
        prop_gumball_02 = { stand = vector3(0.2, -0.56, 0.0), chute = vector3(0.2, -0.06, 0.86), lip = vector3(0.2, -0.13, 0.84) },
        prop_gumball_01 = { stand = vector3(0.0, -0.70, 0.0), chute = vector3(0.0, -0.15, 0.46), lip = vector3(0.0, -0.24, 0.43) },
        default         = { stand = vector3(0.0, -0.58, 0.0), chute = vector3(0.0, -0.08, 0.83), lip = vector3(0.0, -0.15, 0.80) },
    },
    -- the player's clips (anim refs): `turn` loops at the knob until the drop, `take` reaches for the capsule [look UNVERIFIED]
    Clips = {
        turn = { male = { dict = 'amb@prop_human_atm@male@idle_a', clip = 'idle_b' }, female = { dict = 'amb@prop_human_atm@female@idle_a', clip = 'idle_b' } },
        take = { dict = 'mp_common', clip = 'givetake1_b' },
    },
}
-- Reaction wall "Light Rush" (Phase 4; server/react.lua judges, client/machines/react.lua shows). Our own props
-- (tools/props/build_react.py): aty_arcade_react_01 (1.52 W x 0.56 D x 2.44 H, origin on the floor in the middle, the player on -Y)
-- with a 4 x 3 grid of light buttons; a lit button is aty_arcade_react_lamp_01 (cyan) / _02 (red, a trap) / _03 (the green flash of
-- a hit) over its dome; the score is lit on the punch machine's LED digit props.
-- One light at a time (Arcade.Util.ReactLight: a pure function of the seed, the light's number, the button before it and when it
-- comes up). The player hits it with its key: the keys stand like the buttons (Q W E R / A S D F / Z X C V). A hit lights the next
-- one after a short pause (GapMs); a light nobody hits goes out after LitMs (shorter as the round goes on) and counts as missed. A
-- red light is a trap: hitting it costs TrapCost, letting it go costs nothing. A key with no light on it (or pressed sooner than
-- MinReactionMs after the light: a guess) costs WrongCost, so mashing does not pay. A hit within FastMs scores 2, else 1. The server
-- runs the same round (Arcade.Util.ReactPress) on the presses it accepts and sends every screen the state after each one; the
-- client lights the next one at once and takes the server's state when it comes.
Config.React = {
    Models = { lit = 'aty_arcade_react_lamp_01', trap = 'aty_arcade_react_lamp_02', hit = 'aty_arcade_react_lamp_03', digit = 'aty_arcade_punch_digit_%d' },
    Keys = {                       -- button i (top left first, row by row) -> its key
        { label = 'Q', control = 44 }, { label = 'W', control = 32 }, { label = 'E', control = 38 }, { label = 'R', control = 45 },
        { label = 'A', control = 34 }, { label = 'S', control = 33 }, { label = 'D', control = 35 }, { label = 'F', control = 23 },
        { label = 'Z', control = 20 }, { label = 'X', control = 73 }, { label = 'C', control = 26 }, { label = 'V', control = 0 },
    },
    Columns = { -0.54, -0.18, 0.18, 0.54 }, Rows = { 1.62, 1.29, 0.96 }, -- the buttons' centres (x, z), top row first (the model's)
    FaceY = -0.2105,               -- a lit button's base, on the board's face
    Digits = { x = { -0.11, 0.0, 0.11 }, y = -0.2165, z = 1.93 }, -- the score's three digits
    RoundSec = 30, StartDelayMs = 2500, -- the walk to the wall before the clock starts
    FirstAtMs = 400,               -- the first light comes up this long into the round
    LitMs = { 1300, 650 },         -- how long a light stays lit at the start / the end of the round
    GapMs = { 150, 380 },          -- the pause before the next light (seeded in this range)
    TrapAfter = 4,                 -- the first lights are never traps
    TrapChance = { 0.10, 0.22 },   -- a light is a trap this often at the start / the end of the round
    TrapMs = 900,                  -- a trap stays lit this long (let it go)
    FastMs = 380,                  -- a hit this soon after its light scores 2
    MinReactionMs = 100,           -- no human hits sooner: a press before it is a guess (wrong)
    TrapCost = 3, WrongCost = 1,
    MaxPressesPerSec = 8, PressSlackMs = 250, ResultDelayMs = 1500,
    Stand = { offset = vector3(0.0, -0.72, 0.0), heading = 0.0 },
    -- behind the player (their own ped is hidden from it), the whole grid and the score in view
    Camera = { offset = vector3(0.0, -1.30, 1.55), lookAt = vector3(0.0, -0.20, 1.48), fov = 62.0, blendMs = 700 },
    Punch = { dict = 'melee@unarmed@streamed_core', clip = 'short_0_punch', flag = 48 }, -- the ped's jab on a press (upper body, seen by the others)
    LingerMs = 6000,               -- the digits keep the final score this long
}

-- Kicker "Power Kick" (Phase 4; server/kicker.lua decides every kick, client/machines/kicker.lua shows). Our own props
-- (tools/props/build_kicker.py): aty_arcade_kicker_01 (1.50 W x 2.55 D x 2.60 H, origin on the floor at the tower's front middle,
-- the player on -Y on its turf mat), the cord aty_arcade_kicker_cord_01 on the boom's axle with the game's own football
-- (p_ld_soc_ball_01, r 0.125) attached under it; the speed is lit on the punch machine's LED digit props.
-- Three kicks. Each: SPACE stops the aim marker sweeping the goal (Arcade.Util.KickAim: -1 the left post .. 1 the right post), a
-- second SPACE stops the power bar (Arcade.Util.KickPower 0 .. 1 .. 0); the speed in km/h = (Speed.Min + Speed.Range x power ^
-- Speed.Curve) x the aim's factor (1 in the middle of the goal, 1 - Aim.Edge at a post) + a little server luck. Both presses are
-- checked against the server's clock; the best kick pays. The ball swings back toward the goal by the power, turned by the aim.
-- [MEASURED 2026-11-05, arcade_cl_kick: TaskPlayAnim flag 0 on a frozen clone ped] melee@unarmed@streamed_core kick_close_b: the
-- right toe reaches (-0.20, 0.89) in front of the ped, 0.70 m over the floor, 565 ms into the clip (2.53 s); the left foot steps
-- 0.49 m. The ball hangs there (its back where the toe meets it): its centre at (0, -0.75, 0.70), the player 1.00 m behind it and
-- 0.20 m right. (kick_far_a: 1.10 m ahead, 0.61 m high @1320 ms after a step; kick_close_a: 0.77 / 0.80 m; the arcade's own `kick`
-- stays low and goes to the left.)
Config.Kicker = {
    Models = { cord = 'aty_arcade_kicker_cord_01', ball = 'p_ld_soc_ball_01', digit = 'aty_arcade_punch_digit_%d' },
    Axle = vector3(0.0, -0.75, 1.35),    -- the cord prop's origin (its pivot)
    BallDrop = 0.65,                     -- the ball's centre hangs this far under the axle
    Digits = { vector3(-0.165, -0.0965, 2.19), vector3(-0.055, -0.0965, 2.19), vector3(0.055, -0.0965, 2.19) }, -- hundreds, tens, ones
    Swing = { Max = 64.0, AimYaw = 20.0, Hz = 0.95, Damping = 2.2 }, -- degrees toward the goal at the top speed, turned by the aim
    Stand = vector3(0.20, -1.75, 0.0),   -- where the player stands, facing the goal
    Kicks = 3,
    Aim = { PeriodMs = { 1700, 1450, 1250 }, WindowMs = 6000, Edge = 0.55 }, -- the marker sweeps post to post and back (faster each kick)
    Power = { PeriodMs = { 1100, 950, 820 }, WindowMs = 3000 },              -- the bar fills and empties (from the aim press)
    Speed = { Min = 35, Range = 125, Curve = 1.3, Luck = 6 },                -- km/h
    Auto = { Aim = 0.9, Power = 0.2 },   -- a window that runs out: the server kicks for the player (a weak, crooked one)
    StartInMs = 2600,                    -- the walk to the mat before the first window
    GapMs = 2700,                        -- a kick -> the next window (the kick clip, the ball swinging)
    PressSlackMs = 250,                  -- a press may be this far (+ the player's ping) from the server's own clock
    ResultDelayMs = 2400,                -- the last kick -> the result and the tickets
    LingerMs = 8000,                     -- the digits keep the best speed this long after the round
    Clip = { Dict = 'melee@unarmed@streamed_core', Name = 'kick_close_b', ImpactMs = 565 },
}

-- Arm wrestling "Iron Arm" (Phase 4; server/arm.lua decides every bout, client/machines/arm.lua shows). Our own props
-- (tools/props/build_arm.py): aty_arcade_arm_01 (1.10 W x 1.30 D x 2.45 H, origin on the floor under the middle of the table, the
-- player on -Y; the padded top at z 1.058, the height of the game's own arm wrestling table prop_arm_wrestle_01), the robot's
-- forearm aty_arcade_arm_robot_01 on its elbow pivot (Pivot), turned about its y axis by the struggle.
-- The player beats five opponents in turn (Bouts); a bout is a push: A and D in turn (a press counts RateWindowMs; RateCap a
-- second is the player's top push, weighed by the stamina left) against the opponent's steady push and its attacks: a warned key
-- (Q / E / W / S) blocks one (and tires the opponent), a full power meter is spent with SPACE on a burst. The struggle theta runs
-- -1 (pinned) .. 1 (won) in StepMs steps (Arcade.Util.ArmAdvance: the same machine on the server, which judges, and on
-- the player's screen, which runs ahead with its own presses); the clock (BoutMs) gives it to the side theta leans to. A lost bout
-- ends the round; the tickets go by the opponents beaten.
-- [MEASURED 2026-11-05, arcade_cl_scene against prop_arm_wrestle_01 (its origin 0.482 over the floor), clone ped] the game's arm
-- wrestling clips (mini@arm_wrestling, ped a) are authored on the grip root (Root; the intro alone on the table): stand_idle_a stands
-- 0.71 m back from it, idle_to_nuetral_a (4.77 s) steps in and grips, sweep_a (its phase = the struggle: 0 pinned, 0.5 even, 1 won)
-- moves the clasp on an arc round (0.028, 1.016) in the x-z plane, r 0.287, win_a_ped_a (6.47 s) / win_b_ped_a (11.30 s) end standing
-- back. The clasp's angle by the phase (every 1/8): Angles.
Config.Arm = {
    Models = { robot = 'aty_arcade_arm_robot_01' },
    Pivot = vector3(0.028, 0.12, 1.016),  -- the robot forearm prop's origin (its pivot)
    Angles = { 70.0, 55.4, 36.9, 13.7, -6.4, -25.7, -42.6, -52.7, -65.1 }, -- the clasp's angle (degrees about y, + = to +x) at phase 0, 1/8 .. 1
    Root = vector3(-0.214, -0.660, 1.0),  -- the clips' root (the grip)
    Approach = vector3(-0.064, -1.37, 0.0), -- where the player walks first: stand_idle_a's pelvis (Root + (0.15, -0.71))
    Dict = 'mini@arm_wrestling',
    Clips = { stand = 'stand_idle_a', grip = 'idle_to_nuetral_a', sweep = 'sweep_a', win = 'win_a_ped_a', lose = 'win_b_ped_a' },
    GripFrom = 0.35,                      -- idle_to_nuetral_a starts this far in (the first steps are a walk we already did)
    Keys = { { label = 'A', control = 34 }, { label = 'D', control = 35 } }, -- pressed in turn: the push
    BlockKeys = { { label = 'Q', control = 44 }, { label = 'E', control = 38 }, { label = 'W', control = 32 }, { label = 'S', control = 33 } },
    Bouts = {                             -- the opponents in order: their steady push (in the player's top push), their attacks
        { key = 'rookie',  base = 0.30, force = 0.32, gap = { 3500, 5500 }, warn = 950 },
        { key = 'brawler', base = 0.40, force = 0.42, gap = { 3000, 4800 }, warn = 850 },
        { key = 'iron',    base = 0.47, force = 0.52, gap = { 2600, 4200 }, warn = 750 },
        { key = 'titan',   base = 0.54, force = 0.62, gap = { 2200, 3700 }, warn = 650 },
        { key = 'champ',   base = 0.60, force = 0.70, gap = { 1900, 3200 }, warn = 560 },
    },
    BoutMs = 15000, StepMs = 50,
    Gain = 0.55,                          -- theta a second for a push one top push stronger than the opponent's
    RateWindowMs = 500, RateCap = 11,     -- presses a second for the top push (a human taps ~6-9 a second in turn)
    -- an attack: `warn` ms before it the key to block it shows (one of BlockKeys, seeded); that key from then until LateMs after it
    -- blocks it (the attack does nothing, the opponent tires for LullMs: its push x Lull, the power meter + Power.PerBlock); a wrong
    -- key or none lets it through: its push + force (a smooth bump over Ms)
    Attack = { FirstMs = 1200, Ms = 900, LateMs = 150, LullMs = 1400, Lull = 0.40 },
    -- every press costs stamina; it comes back slowly while pushing, fast after IdleMs without a press; the push x (Floor + the rest x
    -- stamina): a non-stop masher (or a macro) runs dry
    Stamina = { Cost = 0.030, RegenBusy = 0.10, RegenIdle = 0.50, IdleMs = 300, Floor = 0.40 },
    -- presses and blocks fill the power meter; full, SPACE pushes + BurstPush for BurstMs (best while the opponent is tired)
    Power = { PerPress = 0.012, PerBlock = 0.34, BurstMs = 1200, BurstPush = 0.70 },
    StartInMs = 6000,                     -- the walk, the stand and the grip before bout 1
    BoutGapMs = 3500,                     -- a won bout -> the next one (the arms go back up, a countdown)
    LagMs = 700,                          -- the server judges presses this far behind its own clock (+ the player's ping)
    MaxInputsPerSec = 22, BatchMs = 150, ResultDelayMs = 2500,
    Camera = { offset = vector3(1.35, -1.05, 1.62), lookAt = vector3(-0.02, -0.15, 1.20), fov = 50.0, blendMs = 800 },
}

-- Ring roller "Ring Roller" (Phase 4; server/roller.lua decides every ball, client/machines/roller.lua shows). Our own props
-- (tools/props/build_roller.py): aty_arcade_roller_01 (0.96 W x 3.47 D x 2.42 H, origin on the floor at the middle of the lane's
-- near end, the player on -Y), the ball aty_arcade_roller_ball_01 (r 0.038); the score is lit on the punch machine's LED digit props.
-- Nine balls. Each: the mouse aims (yaw, MaxYaw either side), SPACE held fills and empties the power bar (Arcade.Util.RollerPower:
-- 0 -> 1 -> 0 over a seeded period), released it rolls the ball: it climbs the lane, jumps off the hump onto the target board and
-- drops into the hole of the band it lands in (Arcade.Util.RollerShot: up the board by the power, across by the yaw, a seeded
-- wobble): 50 in the middle cup, 40 / 30 / 20 round it, 10 below them (and off the board's top or sides), 100 in the top corner
-- cups; too weak never clears the hump (0). Hold and release are both checked against the server's clock; the total pays.
-- The board is a 40 degree slope from Board.Foot (y, z), Board.Length up it; (u, v) on it: u across, v up from the foot.
-- [MEASURED 2026-11-05, arcade_cl_upper: TaskPlayAnim flag 0 on a frozen clone ped] weapons@projectile@ throw_l_fb_stand (the low
-- bowling roll, 1.17 s): the right hand reaches 1.19 m ahead of the ped, 0.28 under its root (0.72 m over the floor) 245 ms in: the
-- player stands 1.19 m before the release point, over the lane's near end.
Config.Roller = {
    Models = { ball = 'aty_arcade_roller_ball_01', digit = 'aty_arcade_punch_digit_%d' },
    Balls = 9,
    BallR = 0.038,
    Lane = { Y1 = 2.40, Z0 = 0.70, Z1 = 0.88 },       -- the lane's surface: z0 at y 0 rising to z1 at its far end
    Hump = { Y1 = 2.52, Top = 0.94 },                 -- the hump to y1, its top
    Board = { Foot = vector2(2.62, 0.84), Slope = 40.0, Length = 0.80, HalfWidth = 0.34 },
    RingV = 0.50,
    Rings = { { 50, 0.060 }, { 40, 0.120 }, { 30, 0.180 }, { 20, 0.250 } }, -- (points, outer radius) round (0, RingV)
    Cups = { { u = -0.27, v = 0.72 }, { u = 0.27, v = 0.72 } }, CupR = 0.050, -- the 100 cups
    PocketV = 0.10,                                    -- the 10 pocket's hole
    Digits = { x = { -0.11, 0.0, 0.11 }, y = 2.2335, z = 1.985 }, -- the score's three digits
    Stand = vector3(0.0, -0.95, 0.0),                  -- where the player stands, facing the lane
    Release = vector3(0.03, 0.24, 0.76),               -- the ball's centre when it leaves the hand
    MaxYaw = 6.5,                                      -- degrees either side
    AimSpeed = 6.0,                                    -- degrees per unit of the mouse's look input
    Power = { PeriodMs = 1600, Spread = 0.15 },        -- the bar's period (0 -> 1 -> 0), +- Spread per ball (seeded)
    -- the landing: v = VMin + (VMax - VMin) x the power past MinPower (+- NoiseV0 + NoiseV1 x power), u = tan(yaw) x Reach (+- NoiseU)
    Shot = { MinPower = 0.18, VMin = 0.05, VMax = 0.95, Reach = 2.75, NoiseU = 0.03, NoiseV0 = 0.03, NoiseV1 = 0.03 },
    Auto = { Power = 0.30 },                           -- a window that runs out: the server rolls for the player
    StartInMs = 2600, BallWindowMs = 9000, HoldMaxMs = 4000,
    GapMs = 1900,                                      -- a ball -> the next one (its roll, the jump, the drop)
    PressSlackMs = 250, ResultDelayMs = 2400, LingerMs = 8000,
    Clip = { Dict = 'weapons@projectile@', Name = 'throw_l_fb_stand', ReleaseMs = 245 },
    Camera = { offset = vector3(0.70, -2.10, 1.75), lookAt = vector3(0.0, 2.30, 0.95), fov = 50.0, blendMs = 800 },
}

-- Coin pusher "Coin Cascade" (Phase 4; server/pusher.lua keeps every machine's coin bed and settles it, client/machines/pusher.lua
-- shows it). Our own props (tools/props/build_pusher.py): aty_arcade_pusher_01 (1.10 W x 1.04 D x 2.08 H, origin on the floor in the
-- middle, the player on -Y), the shelf, the dropper, a coin, coin stacks of 1 .. 6, the gold chip.
-- No physics: the bed is a grid of Lanes x Rows cells (row 1 at the front edge), each a count of coins (and gold chips), kept by the
-- server per machine (server KVP: it survives a restart; the next player finds it primed). A play is CoinsPerPlay coins: A / D picks
-- the lane, SPACE drops a coin there (row Rows). The bed settles in Strokes shelf strokes, each from the back row to the front (the
-- push carries through a full column at once): a cell over its Cap passes one coin forward, Spill of the time to the lane beside
-- (off the side: the gutter); one over the front edge is won (EdgeLoss of the ones off the outer lanes fall into the gutter).
-- A fresh machine starts with every cell at its Cap. A dropped coin is a gold chip GoldChance of the time. Simulated
-- (2026-11-05, 6000 drops): dropping in the middle returns ~86 %, anywhere ~64 %, at the edges ~43 %; a full lane pays at once.
Config.CoinPusher = {
    Models = { shelf = 'aty_arcade_pusher_shelf_01', dropper = 'aty_arcade_pusher_dropper_01', coin = 'aty_arcade_coin_01',
               stack = 'aty_arcade_coin_stack_%d', gold = 'aty_arcade_coin_gold_01' },
    Lanes = 5, Rows = 4,
    Field = { x0 = -0.32, laneW = 0.16, y0 = -0.3475, rowD = 0.105, z = 1.00, edgeY = -0.40 }, -- cell centres: x0 + (l - 1) laneW, y0 + (r - 1) rowD
    Tray = vector3(0.0, -0.52, 0.425),    -- where a won coin lands (on the win tray's floor)
    TrayMouth = vector3(0.0, -0.47, 0.50), -- where it comes out of the body (the tray tunnel's dark mouth)
    Pit = { y = -0.44, z = 0.72 },        -- a coin over the front edge falls into the pit to here (then comes out at TrayMouth)
    TrayKeepMs = 8000,                    -- a won coin stays in the tray this long
    Cap = { 6, 7, 7, 8 },                 -- coins a cell holds before the shelf pushes one on, front row first
    Strokes = 2, Spill = 0.20, EdgeLoss = 0.5,
    GoldChance = 0.03,
    CoinsPerPlay = 6,
    DropGapMs = 700,
    IdleSec = 20,                         -- no drop this long: the server drops the rest in the middle lane
    Shelf = { y0 = 0.02, y1 = 0.16, periodMs = 2400 }, -- the shelf's front face swings between y0 and y1
    Dropper = { y = -0.04, z = 1.445 },   -- the dropper's outlet on the rail, over the back row
    Stand = vector3(0.0, -0.85, 0.0),
    ResultDelayMs = 2000,
    BedAskMs = 30000,                     -- a nearby client asks for a machine's bed at most this often (the phases keep it current)
    -- the camera is in front of the player's face (the head stays behind it, play test 2026-11-05: "the character is in front of me"),
    -- under the header's lip (y -0.52 from z 1.62): the dropper, the whole bed and the drop pit in view
    Camera = { offset = vector3(0.0, -0.64, 1.64), lookAt = vector3(0.0, -0.01, 1.0), fov = 58.0, blendMs = 700 },
}

-- Water race "Splash Race" (Phase 4; server/splash.lua runs every race, client/machines/splash.lua shows it). Our own props
-- (tools/props/build_splash.py): aty_arcade_splash_01, the booth (3.44 W x 2.15 D x 2.80 H, four lanes; origin on the floor at the
-- middle of the counter's front, the players on -Y), the water gun aty_arcade_splash_gun_01 (in the hand) and the rocket
-- aty_arcade_splash_rocket_01 (climbs its lane's track). Up to four players: the first pays and opens the race (LobbyMs for others to
-- join on the free seats, each paying their own fee; it starts at once when every seat is taken), CountdownMs, then the race: every
-- gun sprays at its lane's target; the stream wanders (Arcade.Util.SplashWander: seeded, the same for every seat), the mouse holds it
-- on the target's hole: on it (HitR) the lane's rocket climbs at full speed, near it (SplashR) slower; the first rocket at the top wins
-- (none by MaxRaceMs: the fullest lane). The aim samples are checked against the server's clock and the same run
-- (Arcade.Util.SplashAdvance) is judged on the server, LagMs (+ the slowest seat's ping) behind its clock.
--   The board: x across (+ right), z up, metres from the target's centre. The aim is where the gun points; the water lands at
--   aim + wander.
Config.Splash = {
    Models = { gun = 'aty_arcade_splash_gun_01', rocket = 'aty_arcade_splash_rocket_01', lamp = 'aty_arcade_splash_lamp_01',
               drop = 'aty_arcade_splash_drop_01',     -- drop: one water drop of the stream, 8 cm along +Y (seen from the side)
               blob = 'aty_arcade_splash_blob_01' },   -- blob: a round drop, 2.6 cm across, for the player's own stream (seen from behind)
    -- the stream: `drops` drops flying from the muzzle to where the water lands in `travelMs`, over an arc `arc` m high at its middle,
    -- spreading up to `spread` m sideways toward the end (a solid tube read as a pipe: play test 2026-11-06)
    Stream = { drops = 14, travelMs = 280, arc = 0.05, spread = 0.02 },
    -- "Play" asks: against NPCs (Bots.LobbyMs for players near to join, then NPCs take the free lanes) or players only (LobbyMs, the
    -- free lanes stay empty)
    Modes = { 'npc', 'players' },
    -- NPC racers (server/splash.lua judges them like a player: Arcade.Util.SplashBotAim follows the wander LagMs late with a wobble of
    -- its hand; every client computes the same aim from the race's seed for its jet). Lag / Noise spread them from fair to slow:
    -- simulated finish 14 .. 27 s (a good player ~11 s, an average one 14 .. 20 s).
    Bots = {
        LobbyMs = 5000,
        Lag = { 450, 800 }, Noise = { 0.03, 0.07 },
        Names = { 'Rico', 'Jade', 'Mason', 'Tess', 'Bo', 'Kim', 'Leo', 'Nina' },
        Peds = { 'a_m_y_beach_01', 'a_f_y_beach_01', 'a_m_y_hipster_01', 'a_f_y_hipster_02', 'a_m_y_skater_01', 'a_f_y_tourist_01',
                 'a_m_y_genstreet_01', 'a_f_y_genhot_01' },
    },
    Lanes = { -1.20, -0.40, 0.40, 1.20 }, -- a lane's centre x, seat 1 .. 4 [FROM THE BUILD]
    StandY = -0.62,                       -- where a player stands (the lane's x)
    Target = { y = 1.985, z = 1.42 },     -- the target hole's centre (the lane's x) [FROM THE BUILD]
    Track = { y = 1.905, z0 = 1.70, z1 = 2.16 }, -- the rocket's origin on its track above the target: z0 empty .. z1 full [FROM THE BUILD]
    Lamp = { y = 1.942, z = 2.38 },       -- the lane's finish star, lit for the winner [FROM THE BUILD]
    -- the light gun clips are authored on a cabinet's origin with the player at (-0.542, -0.688) and the hands at (-0.40, -0.33, 1.50):
    -- here that origin is the lane's stand + (0.542, 0.688), so the gun is 0.142 right of the player's middle
    SceneOffset = vector3(0.542, 0.688, 0.0),
    Muzzle = { x = 0.142, y = -0.03, z = 1.52 }, -- where the water leaves the gun (machine frame, x off the lane): the hands + the barrel [ESTIMATE]
    -- the water flows while the left button (the trigger) is held; it lands off the aim: a drift (Bias m, its direction turning BiasTurn rad a second, like a wind) + waves (Amp m); left
    -- alone the water misses the hole, the mouse has to lead it back
    Wander = { Bias = 0.20, BiasTurn = 0.45, Amp = 0.11 },
    HitR = 0.07, SplashR = 0.12, SplashRate = 0.2, -- on the hole: full speed; near it: SplashRate of it
    FillMs = 9000,                        -- a lane fills in this long held on the hole
    MaxAim = 0.60, MaxAimSpeed = 8.0,     -- metres off the target / metres a second the aim may move (the mouse)
    StepMs = 50, SampleMs = 50, BatchMs = 200, MaxBatch = 8, LeadMs = 150, LagMs = 500, MaxPingMs = 600,
    LobbyMs = 12000, FullLobbyMs = 2000, CountdownMs = 3000, MaxRaceMs = 35000, StateMs = 250, ResultDelayMs = 2500,
    Aim = { speed = 0.25, padSpeed = 0.9 }, -- metres a unit of mouse look input / a second of a full stick (the left button sprays)
    Dict = 'anim_heist@arcade@light_gun@%s@left@', -- the arcade's light gun clips: the hands up and forward, the gun pointing ahead
    Clips = { enter = 'enter', idle = 'idle', go = 'idle_to_aim', aim = 'aimidle', win = 'win', lose = 'lose', exit = 'exit_from_idle', exitAimed = 'exit_from_aimed' },
    Splash = { dict = 'core', name = 'water_splash_obj_in', scale = 0.25, everyMs = 300 },
    Camera = { offset = vector3(0.42, -0.62, 1.78), lookAt = vector3(0.0, 1.95, 1.62), fov = 50.0, blendMs = 800 }, -- offset: off the lane's stand; lookAt: machine frame, x off the lane [ESTIMATE]
}

-- Jukebox (server/jukebox.lua, client/machines/jukebox.lua, web/src/audio/jukebox.js): a paid song queue, heard around the machine.
-- Every song is a sound file of this resource in songs/ (fxmanifest `files` serves songs/*.ogg|mp3|wav to the clients; each listening
-- client plays it in its NUI page). `sec` is the file's length: the server moves to the next song after it. The songs that ship are
-- CC0 1.0 (public domain: free for any use, also commercial, no credit needed), see songs/CREDITS.md. The list is only edited here: to
-- add a song, drop the file in songs/ and add a line (key: letters, digits, _); keep the files small (the clients download them with
-- the resource). Players pick from this list only.
Config.Jukebox = {
    Songs = {
        { key = 'roller_fever',          title = 'Roller Fever',                    artist = 'Loyalty Freak Music', genre = 'Disco',   file = 'songs/roller_fever.ogg',          sec = 146 },
        { key = 'cant_stop_my_feet',     title = "Can't Stop My Feet!",             artist = 'Loyalty Freak Music', genre = 'Disco',   file = 'songs/cant_stop_my_feet.ogg',     sec = 186 },
        { key = 'beat_explosion',        title = 'High Technologic Beat Explosion', artist = 'Loyalty Freak Music', genre = 'Electro', file = 'songs/beat_explosion.ogg',        sec = 222 },
        { key = 'so_alive',              title = 'Everyone Is So Alive',            artist = 'Loyalty Freak Music', genre = 'Electro', file = 'songs/so_alive.ogg',              sec = 255 },
        { key = 'go_to_the_picnic',      title = 'Go to the Picnic',                artist = 'Loyalty Freak Music', genre = 'Pop',     file = 'songs/go_to_the_picnic.ogg',      sec = 187 },
        { key = 'street_of_love',        title = 'Street of Love',                  artist = 'Loyalty Freak Music', genre = 'Pop',     file = 'songs/street_of_love.ogg',        sec = 166 },
        { key = 'everything_is_groovy',  title = 'Everything Is Groovy',            artist = 'Komiku',              genre = 'Funk',    file = 'songs/everything_is_groovy.ogg',  sec = 116 },
        { key = 'punk_rock_circuit',     title = 'Punk Rock Circuit',               artist = 'Komiku',              genre = 'Rock',    file = 'songs/punk_rock_circuit.ogg',     sec = 154 },
        { key = 'sunglasses',            title = 'Sunglasses',                      artist = 'Loyalty Freak Music', genre = 'R&B',     file = 'songs/sunglasses.ogg',            sec = 170 },
        { key = 'dancing_in_the_street', title = 'Dancing in the Street',           artist = 'Lack of Color',       genre = 'Lo-fi',   file = 'songs/dancing_in_the_street.ogg', sec = 159 },
        -- { key = 'my_song', title = 'My Song', artist = 'Me', genre = 'Pop', file = 'songs/my_song.ogg', sec = 214 },
    },
    MaxQueue = 10,           -- songs waiting on one jukebox
    PerPlayer = 2,           -- songs one player may have waiting on one jukebox
    GapMs = 1500,            -- quiet between two songs
    Radius = 24.0,           -- m: heard up to here (at most Config.Net.WatchRadius: the jukebox's changes reach that far)
    Near = 3.0,              -- m: full volume this close, falling off to nothing at Radius
    Volume = 0.8,            -- 0..1 at full volume
    Muffle = 0.4,            -- volume through a wall (the listener in another interior than the jukebox), with a low-pass
    AskMs = 15000,           -- a client coming near asks a jukebox's state at most this often (its changes come by themselves)
    Speaker = vector3(0.0, -0.3, 1.0), -- where the sound comes from, model-local (Models can say better)
    Models = {               -- [MEASURED box, arcade_cl_profile]
        prop_jukebox_02 = { speaker = vector3(0.0, -0.45, 0.95) },            -- the floor-standing one: 1.02 W x 0.95 D x 1.77 H, front -Y
        ch_prop_arcade_jukebox_01a = { speaker = vector3(0.0, -0.30, 1.55) }, -- the wall one: hangs from z 0.86 to 2.27, front -Y
    },
    Clips = { dict = 'anim@amb@clubhouse@jukebox@', pick = 'select_track', pay = 'insert_coins' }, -- upper body while the list is open
}

-- Carnival stall "Carnival Toss" (aty_arcade_stall_01, tools/props/build_stall.py): one booth, three bays side by side, a game each
-- (the pay modal's mode): 'rings' ring toss onto a tiered table of 16 bottles (left), 'balloons' darts at a board of 20 balloons
-- (middle), 'bottles' balls at a 3-2-1 pyramid of milk bottles (right). The player stands at the counter in front of the bay. Every
-- throw: the mouse moves the aim point over the bay's target (rings: across x depth on the table; balloons / bottles: across x height),
-- SPACE held runs the power bar (0 -> 1 -> 0, the period seeded per throw), let go the throw flies. The server judges it
-- (Arcade.Util.StallShot): the landing = the aim + (power - Sweet) x Gain along depth / height (weak: short / low, strong: long / high)
-- + a seeded scatter inside Noise. Machine frame: x right, y away from the player, z up from the floor, pivot on the floor at the middle
-- of the counter's front. [FROM THE BUILD] = measures of build_stall.py.
Config.Stall = {
    Models = { ring = 'aty_arcade_stall_ring_01', dart = 'aty_arcade_stall_dart_01', ball = 'aty_arcade_stall_ball_01',
               milk = 'aty_arcade_stall_milk_01', balloon = 'aty_arcade_stall_balloon_%02d' }, -- balloon colours 01 .. 04
    Modes = { 'rings', 'balloons', 'bottles' },
    Bays = { rings = -1.20, balloons = 0.0, bottles = 1.20 }, -- each bay's middle x
    Stand = { y = -0.45 },                                     -- the player stands at bay x, here, facing +Y
    Release = vector3(0.16, -0.20, 1.58),                      -- where a throw leaves the hand, from the bay's middle (x) [estimate]
    Throws = { rings = 5, balloons = 5, bottles = 3 },
    -- rings: the ring (inner r 0.028, outer 0.040) lands flat with its middle at (u, v); round a neck (r 0.011) when the middle is
    -- within RingerR of the neck's axis. The bottles stand in Rows (y, the tier's top z) x Cols, every bottle 0.24 tall, the neck's
    -- top at +0.24. [FROM THE BUILD]
    Rings = {
        Rows = { { y = 0.80, z = 0.86 }, { y = 1.02, z = 0.94 }, { y = 1.24, z = 1.02 }, { y = 1.46, z = 1.10 } },
        Cols = { -0.33, -0.11, 0.11, 0.33 },
        BottleH = 0.24, ShoulderZ = 0.147, BodyR = 0.032, RingerR = 0.017, RingOuter = 0.040,
        TierHalf = 0.11, TableY = { 0.55, 1.57 }, LipZ = 0.80,  -- each tier +- TierHalf round its row; the table's ends; its front lip
        Aim = { u = { -0.45, 0.45 }, v = { 0.66, 1.60 } },   -- the aim point's reach: across, depth (y)
        Gold = { [6] = true, [7] = true, [10] = true, [11] = true }, -- the middle four (row-major from the front left): worth 2
    },
    -- balloons: on the board (front y BoardY) in Rows (z) x Cols (x); a dart (tip) pops the one within PopR of its middle
    Balloons = {
        BoardY = 1.90, R = 0.085, PopR = 0.060,             -- PopR: a dart near a balloon's edge glances off
        Board = { u = 0.56, z0 = 1.10, z1 = 2.18 },          -- the cork board's half width and height (a dart off it drops)
        Rows = { 1.30, 1.52, 1.74, 1.96 }, Cols = { -0.40, -0.20, 0.0, 0.20, 0.40 },
        Aim = { u = { -0.55, 0.55 }, v = { 1.15, 2.12 } },   -- across, height (z)
    },
    -- bottles: a pyramid on the stand (top z StandZ, front y StandY): bottle b at Bottles[b] = { x, z (its base) }, resting on `on`;
    -- a ball (r BallR) hits the bottle whose silhouette (r R, H tall) it touches nearest its middle; that bottle falls and every
    -- bottle resting on a fallen one with it.
    Bottles = {
        StandY = 1.45, StandZ = 1.00, LineY = 1.57, R = 0.042, H = 0.20, BallR = 0.045, -- LineY: the bottles' axes
        CurtainY = 1.95,                                     -- a ball that misses stops here and drops
        Pyramid = { { x = -0.088, z = 1.00 }, { x = 0.0, z = 1.00 }, { x = 0.088, z = 1.00 },
                    { x = -0.044, z = 1.20, on = { 1, 2 } }, { x = 0.044, z = 1.20, on = { 2, 3 } },
                    { x = 0.0, z = 1.40, on = { 4, 5 } } },
        Aim = { u = { -0.40, 0.40 }, v = { 0.95, 1.75 } },   -- across, height (z)
    },
    -- the throw: the bar's period PeriodMs +- Spread (seeded per throw); the error along depth / height (power - Sweet) x Gain, the
    -- scatter a seeded point inside a disc of Noise (m); under MinPower it falls short (rings: on the counter's back)
    Power = { PeriodMs = 1500, Spread = 0.15, Sweet = 0.80, MinPower = 0.15 },
    -- tuned by simulation (2026-11-06, 5000 rounds a case, the tickets below): a decent thrower (aim within 1.5 cm, power within
    -- sweet +- 0.10) makes ~5.7 tickets at rings, ~6.4 at balloons, ~8 at bottles a token; a sloppy one (4 cm, +- 0.20) 2 / 3.6 / 5;
    -- a good one (0.8 cm, +- 0.05) 11.5 / 9.3 / 10
    Gain = { rings = 0.70, balloons = 0.75, bottles = 0.95 },
    Noise = { rings = 0.030, balloons = 0.065, bottles = 0.075 },
    AimSpeed = 0.55,                                           -- metres per unit of the mouse's look input
    Auto = { Power = 0.45 },                                   -- a window that runs out: the server throws at the aim's start
    StartInMs = 2400, ThrowWindowMs = 9000, HoldMaxMs = 4000,
    GapMs = { rings = 1500, balloons = 1100, bottles = 1700 }, -- a throw -> the next one's window (its flight + what follows)
    PressSlackMs = 250, ResultDelayMs = 2000, LingerMs = 9000,
    Flight = { rings = { ms = 620, apex = 0.32 }, balloons = { ms = 300, apex = 0.04 }, bottles = { ms = 360, apex = 0.07 } },
    Clip = { Dict = 'weapons@projectile@', Aim = 'aim_m', Throw = 'throw_m_fb_stand', ReleaseMs = 260 },
    Pop = { dict = 'core', name = 'ent_dst_inflate_ball', scale = 0.7 },
    -- the camera high behind the player, from the bay's middle (x): over the head looking down on the targets (at head height
    -- behind the player the head hid the bay: play test 2026-11-06); its ray passes ~0.2 m over the head, under the awning's edge
    Camera = { offset = vector3(0.18, -1.00, 2.25), lookAt = vector3(0.0, 1.25, 1.12), fov = 50.0, blendMs = 800 },
}

-- Pool table "8-Ball" (the game's own prop_pooltable_3b + prop_poolball_* + prop_pool_cue): eight-ball against the server's bot ('bot')
-- or another player ('pvp', the second seat joins like air hockey). Every shot is the server's: the player's angle and the hold
-- length of SPACE (the seeded power bar, Arcade.Util.PoolPower) go in, Arcade.Util.PoolSim rolls the balls and the rules
-- (Arcade.Util.PoolJudge) decide the turn. The clients play the shot back from the server's frames. Table frame: x across, y along
-- the table (seat 'a' stands at -Y and breaks), z up; ball centres on the cloth plane.
Config.Pool = {
    -- the playfield per table model, in the model's frame [MEASURED arcade_cl_topz / arcade_cl_profile 2026-11-06]: the cloth's
    -- height, its middle, the cushion noses (half sizes), the capture points of the pockets (at the cloth's edge, with their radius)
    -- and where the holes really are (a potted ball rolls there and drops)
    Tables = {
        prop_pooltable_3b = {
            surfaceZ = 0.903, cx = 0.0, cy = 0.0, hx = 0.75, hy = 1.345, ox = 0.99, oy = 1.545, -- ox / oy: the frame's outside [MEASURED box]
            pockets = {
                { x = -0.75, y = -1.345, r = 0.095, hx = -0.79, hy = -1.375 }, { x = 0.75, y = -1.345, r = 0.095, hx = 0.79, hy = -1.375 },
                { x = -0.75, y = 0.0, r = 0.085, hx = -0.81, hy = 0.0 },       { x = 0.75, y = 0.0, r = 0.085, hx = 0.81, hy = 0.0 },
                { x = -0.75, y = 1.345, r = 0.095, hx = -0.79, hy = 1.375 },   { x = 0.75, y = 1.345, r = 0.095, hx = 0.79, hy = 1.375 },
            },
        },
    },
    BallR = 0.039,                       -- the game's pool balls are 7.8 cm [MEASURED]
    Ball = 'prop_poolball_%d',           -- 1 .. 15
    CueBall = 'prop_poolball_cue',
    Cue = 'prop_pool_cue',               -- 1.50 m along its own Z, origin in its middle [MEASURED]
    Physics = {
        Dt = 0.005,                      -- s a step (at the top speed a ball moves 2.1 cm: never through another one)
        RollDecel = 0.55,                -- m/s2 the cloth takes off a rolling ball
        BallRestitution = 0.94, RailRestitution = 0.74,
        StopSpeed = 0.012, MaxSimSec = 14.0, FrameMs = 50,
        MinSpeed = 0.40, MaxSpeed = 7.00, PowerCurve = 1.6, -- the cue ball's speed = MinSpeed + power ^ PowerCurve x (MaxSpeed - MinSpeed)
    },
    Power = { PeriodMs = 1800, Spread = 0.10 },  -- the bar: 0 -> 1 -> 0 over PeriodMs +- Spread (seeded per shot)
    RackGap = 0.0006,                    -- between the racked balls
    ShotWindowMs = 40000, AfkTurns = 2,                -- to aim and shoot; past it the turn goes over (a foul)
    HoldMaxMs = 6000, PressSlackMs = 300,
    SettleMs = 700,                      -- after the balls stop, before the next turn
    StartDelayMs = 2500, WaitSec = 60, MatchMaxSec = 900,
    Bot = {
        ThinkMs = { 1600, 3200 },        -- before it shoots
        AngleNoise = 1.4,                -- degrees, either way
        PowerNoise = 0.07,
        Safety = 0.45,                   -- power of a shot with no pottable ball in view (just hit one of its own)
    },
    -- the players walk free during the match: on their turn, within Reach (m, from the table's middle; under the server's
    -- Interaction.ServerMaxDistance) E steps up to the shot; LeaveDist away (checked by the server once a second) the match ends for
    -- that player (a pvp opponent wins by forfeit); WarnBefore metres earlier the HUD warns
    Reach = 2.6, LeaveDist = 20.0, WarnBefore = 6.0,
    StandOut = 0.35,                     -- stepped up: the player stands this far outside the table's frame (ox / oy), behind the cue ball
    AimSpeed = 70.0,                     -- degrees per unit of the mouse's look input (x0.2 while SHIFT is held)
    AimRate = 5,                         -- aim updates a second to the others (the cue they see)
    Camera = {
        aim = { back = 0.95, up = 0.55, ahead = 0.55, fov = 52.0 },  -- default 'low': first person right behind the cue ball, along the aim
        -- C: behind the player, over his right shoulder (back from his spot on the cue line, side right of the cue line, up over
        -- the cloth); picked from in-game shots of three placements (2026-11-06)
        shoulder = { back = 1.10, side = 0.35, up = 0.95, ahead = 0.70, fov = 52.0 },
        blendMs = 600,
    },
    -- stepped up: the custom clips of stream/aty_arcade_billiards.ycd (anims/gen_pool.mjs; GTA has no pool shot clip): pool_aim (the stance,
    -- looped), pool_stroke (frames 0..StrokeBack draw the cue back 0.20 m, held paused at the power's draw while SPACE is down)
    Clip = { Dict = 'aty_arcade_billiards', Aim = 'pool_aim', Stroke = 'pool_stroke', StrokeBack = 18, StrokeN = 31 },
    -- the clips' cue line (anims/gen_pool.mjs TIP / CUE_X): its tip Tip m ahead of the ped, Side m to his right
    Stance = { Tip = 1.05, Side = 0.20 },
    LingerMs = 20000,                    -- the balls stay on the table this long after a match
}

Config.Pinball    = { Table = 'aty_arcade_pinball_01', Balls = 3 }                                               -- Phase 4
-- Photo booth (machine `photobooth`, tools/props/build_photobooth.py; machine frame: x right, y into the booth, z up, pivot on the floor at
-- the middle of the front). The player walks in, stands facing the camera console; Shots photos, each after CountdownSec with a pose of
-- his pick (keys 1..#Poses, upper body clips), lit by the booth's light and a flash. Every photo is the player's own screenshot through
-- aty_lib (Modules.TakeScreenshot: aty_lib's ServerConfig.ScreenshotMethod discord / fivemanage must be set up, or the booth refuses to
-- start before the fee); the server checks each URL (https, Hosts, UrlMax) and gives the strip `Item` with { urls, date, names } in its
-- metadata (everybody standing inside, at most MaxPeople names). No usable photo came back: the fee goes back.
Config.PhotoBooth = {
    Shots = 4, CountdownSec = 3, MaxPeople = 3, Item = 'arcade_photostrip',
    Spots = { { x = 0.0, y = 0.62 }, { x = -0.42, y = 0.66 }, { x = 0.42, y = 0.66 } },  -- where people stand (the player: the first)
    Inside = { x = 0.85, y0 = 0.10, y1 = 1.30 },                                         -- the booth's floor, for the names on the strip
    Camera = { pos = vector3(0.0, 1.30, 1.49), look = vector3(0.0, 0.55, 1.36), fov = 66.0 },
    Light = { pos = vector3(0.0, 1.20, 1.85), rgb = { 255, 244, 230 }, range = 3.2, intensity = 2.5, flash = 14.0, flashMs = 160 },
    Curtain = { y = 0.10, z = 1.92, closed = { -0.20, 0.20 }, open = { -0.62, 0.62 }, moveMs = 600 },
    Poses = {   -- [key] = the clip (anim@mp_player_intupper*, idle_a: an upper body loop) [VERIFIED .claude/refs/animations]
        { label = 'pose_peace', dict = 'anim@mp_player_intupperpeace' },
        { label = 'pose_thumbs', dict = 'anim@mp_player_intupperthumbs_up' },
        { label = 'pose_rock', dict = 'anim@mp_player_intupperrock' },
        { label = 'pose_kiss', dict = 'anim@mp_player_intupperblow_kiss' },
        { label = 'pose_wave', dict = 'anim@mp_player_intupperwave' },
        { label = 'pose_silly', dict = 'anim@mp_player_intupperthumb_on_ears' },
    },
    PoseClip = 'idle_a',
    Hosts = { 'discordapp.com', 'discordapp.net', 'discord.com', 'fivemanage.com' },    -- where a photo URL may point (and their subdomains)
    UrlMax = 512,
    ShotGapMinMs = 1500,                 -- shots closer than this are refused (a client firing them all at once)
    ResultDelayMs = 1200,
}
