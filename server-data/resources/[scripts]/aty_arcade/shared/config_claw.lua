-- Claw machine configuration (spec section 4.3).
-- Markers: [MEASURED] = measured on the live server (.claude/plans/aty_arcade.props.md), keep as is.
--          [ESTIMATE]  = design assumption, to be measured with /arcade_calib and written back here.
--          [UNVERIFIED] = no confirmation in the source or the measurements.
-- The win odds (Power, Payout.Every/Jitter/BaseStrongChance, Alignment, Slip) are NOT here: this file
-- is sent to every client. They live in server/config_odds.lua (ServerConfig.Odds.Claw).
Config = Config or {}

Config.Claw = {
    -- Per-cabinet calibration. Local axes: cabinet origin at the base, front face is -Y (bone 2/3 y≈-0.30 front panel) [MEASURED].
    -- Cabinet bounds [MEASURED]: x ±0.65, y -0.40..+0.74, z 0..2.37.
    Cabinets = {
        ['ch_prop_arcade_claw_01a'] = {
            rail     = 'ch_prop_arcade_claw_01a_r1',   -- 0.75 x 0.10 x 0.10, origin centered, no collision [MEASURED]; runs along the X axis (inferred)
            carriage = 'ch_prop_arcade_claw_01a_r2',   -- 0.10 x 0.10 x 0.05, no clip [MEASURED]
            wire     = 'ch_prop_arcade_claw_wire_01a', -- 3 bones; which clip extends it is not verified -> UseWire
            claw     = 'ch_prop_arcade_claw_01a_c_d',  -- `_c` is NOT used: its clip breaks the bone 3 pose [MEASURED]
            UseWire  = true,                           -- boolean: set false if the Phase 1 visual test fails (the c_d body already contains the wire, bounds z -0.653)
            RailAxis = 'x',                            -- 'x' | 'y' [ESTIMATE]: the rail (_r1, 0.75 long) runs along this cabinet axis; turn it with /arcade_calib axis y if the visual test shows it crosswise
            clawAnim = { dict = 'anim_heist@arcade@claw@male@', clip = 'prop_claw_grab', totalMs = 4500 }, -- [MEASURED]
            -- [MEASURED numbers, look UNVERIFIED] /arcade_calib selftest: the wire origin is its LOWER end and its top bone rises by |dz(f)| on this
            -- clip, so with the wire origin placed at mountZ + dz(f) its top stays on the claw top bone at every f (dev <= 5 mm). Alternative clip: dict
            -- 'ch_prop_ch_arcade_claw' clip 'ch_prop_arcade_claw_01a_c_d' (4000 ms, wire 0.228 m), not compared.
            wireAnim = { dict = 'anim_heist@arcade@claw@male@', clip = 'prop_claw_grab' },
            -- Cabinet interior [MEASURED, props.md "cabinet interior"]: x ±0.44, y -0.18..+0.68, z 0.867..1.874; front face -Y.
            interior = { minX = -0.44, maxX = 0.44, minY = -0.18, maxY = 0.68, floorZ = 0.867, roofZ = 1.874 },
            -- Play area (XY limit of the claw axis, cabinet local): the open finger outer radius must not touch the wall.
            -- Re-measured on the frozen clip (NEXT_STEPS, Phase 1 stage 1): finger peak 46.2 deg at f 0.35, outer radius ~0.182 (the
            -- first estimate 0.175 left only 0.175 to the wall, 7 mm short). Wall distance now = interior - play:
            -- x 0.44 - 0.258 = 0.182, y -0.18 -> 0.002 = 0.182, y 0.498 -> 0.68 = 0.182, i.e. the open fingers just touch the wall (0 mm gap).
            -- [MEASURED + calculated] pulled in by 7 mm per side from the first values (x +-0.265, y -0.005..0.505).
            play     = { minX = -0.258, maxX = 0.258, minY = 0.002, maxY = 0.498 },
            -- floorZ (the floor the plushes rest on, plush collision center ~floorZ+0.10) is not set here: it is
            -- derived from interior.floorZ below the table, so the measured value has a single source.
            -- Mount height: claw origin (bone 6 top). At f=0.4 the fingertip = mountZ - TipOffset - 0.432 [MEASURED];
            -- so the fingers close GripDepth below the plush top when: mountZ = floorZ + plushH - GripDepth + TipOffset + 0.432
            -- (= ... + 0.651, evaluated by Arcade.Util.ClawMountZ).
            mountZ   = nil,           -- nil = compute from the formula (plushH = average Prizes height ~0.31)
            GripDepth= 0.08,          -- number m: how far below the plush top the fingers close [ESTIMATE]
            railZ    = nil,           -- nil = mountZ + RailAbove
            RailAbove= 0.06,          -- [ESTIMATE]
            home     = { x = -0.258, y = 0.002 },     -- session start and return point: play-limit corner closest to the chute (inside chuteBox, so a prize released here lands in the chute)
            -- Prize chute [MEASURED]: walled in the front-left corner (rim z=1.111), floor level with the play floor, NO physical hole.
            -- A plush dropped here stays on the floor; a plush resting inside chuteBox is deleted/converted to the prize with server confirmation.
            chute    = { x = -0.295, y = -0.04, dropX = -0.27, dropY = -0.04, rimZ = 1.111,
                         chuteBox = { minX = -0.44, maxX = -0.15, minY = -0.18, maxY = 0.10 } },
            -- Front glass [MEASURED, arcade_cl_hatchscan 2026-10-30]: a solid pane, outer face y -0.22 / inner face y -0.18 (-0.19), no opening anywhere on the
            -- front (x -0.60..0.60, z 0.05..1.60; 1610 rays), control panel protrudes to y -0.39. The hatch is not a physical hole: prizeDoor stays a script point.
            prizeDoor= { offset = vector3(-0.30, -0.30, 1.0), radius = 0.6 },    -- [ESTIMATE] prize hatch (player pickup point), on the glass side of the chute
            -- Player standing point (cabinet local; heading relative to the cabinet). [MEASURED, aty_arcade_probe claw_ped_scene 2026-10-30] the
            -- anim_heist@arcade@claw clips played as a synchronised scene at the cabinet origin + heading put the ped root here, facing +Y,
            -- left hand on the control panel (x -0.09, y -0.40, z 1.00).
            playerPos= { offset = vector3(0.01, -0.78, 0.0), heading = 0.0 },
            camera   = { offset = vector3(0.0, -1.25, 1.65), lookAt = vector3(0.0, 0.15, 1.25), fov = 50.0, blendMs = 600 }, -- [ESTIMATE]
            -- manage screen: the whole cabinet from the front right, a bit off centre to the left (the panel docks on the right of the
            -- screen); the owner standing in front of it stays out of the line of sight. [ESTIMATE]
            manageCamera = { offset = vector3(1.55, -2.05, 1.55), lookAt = vector3(0.45, 0.10, 1.10), fov = 50.0, blendMs = 700 },
            -- Inner collision: invisible helper boxes (local AABB) for a cabinet whose own collision does not hold the plushes.
            -- Measured [MEASURED]: this cabinet's wall, ceiling and floor collision holds the plush, so no helpers.
            helpers  = { mode = 'off', boxes = {} },   -- 'off' (default) | 'on' | 'auto' (decided by a test)
        },
    },
    TipOffset = 0.219,            -- [MEASURED] fingertip distance below the claw origin at rest (f=0). Model bounds reach z -0.653 (props.md); -0.219 - 0.432 = -0.651, the 2 mm gap is measurement noise. Input of the mountZ formula.

    -- f -> (descent dz m, finger angle deg) table for `_c_d` on `prop_claw_grab` [MEASURED]. Intermediate values: linear interpolation.
    -- Source: /arcade_calib curve on the FROZEN clip (FreezeSpeed re-applied after every seek), step 0.05, 2026-10-30, copied from NEXT_STEPS
    -- "clip curve measured again" unchanged. The first table (step 0.1, measured while the clip still crept a frame per sample) had
    -- dz(0.3) = -0.291 (now -0.286) and missed the finger peak: 46.2 deg at f = 0.35 (it showed 41.1 at 0.3 and 27.5 at 0.4).
    Curve = {
        f     = { 0.00, 0.05, 0.10, 0.15,   0.20,   0.25,   0.30,   0.35,   0.40,   0.45,   0.50,   0.55,   0.60,   0.65,   0.70,   0.75,   0.80,   0.85,   0.90,   0.95,   1.00 },
        dz    = { 0.000, 0.000, 0.000, -0.027, -0.105, -0.187, -0.286, -0.379, -0.431, -0.440, -0.442, -0.443, -0.430, -0.391, -0.333, -0.263, -0.188, -0.117, -0.057, -0.016, 0.000 },
        angle = { 0.0, 0.0, 0.0, 1.8, 12.4, 27.2, 40.5, 46.2, 29.1, 3.0, 0.4, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0 },
    },
    Bones = { lift = 2, fingers = { 3, 4, 5 }, top = 6 },  -- `_c_d` bone indices [MEASURED]
    -- Release above the chute (spec 6.5). 'compensate': while f opens the fingers the claw entity is lifted by -dz(f), the
    -- fingertips stay put. 'detach': fingers stay closed, the prize is just let go. [UNVERIFIED] appearance, decided by the visual test.
    ReleaseMode = 'compensate',
    FreezeSpeed = 0.001,      -- SetEntityAnimSpeed value: 0.0 does not freeze, 0.001 freezes [MEASURED]

    Timing = {                 -- ms; f drive is time based (the server knows the same durations -> reward timing)
        DescendOpen = 1400,    -- f 0.0 -> 0.3 (descend + open)
        Close       = 700,     -- f 0.3 -> 0.5 (close at the bottom)
        Rise        = 1600,    -- f 0.5 -> 1.0 (rise closed)
        ReturnSpeed = 0.20,    -- m/s: gantry speed on the way back (to home)
        Release     = 500,     -- opening above the chute (compensated opening, spec 6.5)
        ChuteFall   = 800,     -- from the chute to the hatch
    },
    GantrySpeed  = 0.18,       -- m/s: XY speed under player control [ESTIMATE]
    MoveTimeSec  = 20,         -- integer: positioning time; drops automatically when it ends (real machine timer; no source for the seconds) [ESTIMATE]
    Controls = { up = 32, down = 33, left = 34, right = 35 },  -- INPUT_MOVE_UP_ONLY/DOWN/LEFT/RIGHT (disabled control is read)
    DropKeyMapping = { command = 'aty_arcade_drop', key = 'SPACE', label = 'Arcade: action key (drop / hit)' }, -- every machine type's action key (Arcade.Session.Press)

    -- Payout mode. Every/Jitter/BaseStrongChance are server-only (server/config_odds.lua).
    Payout = {
        Mode        = 'fixed',  -- 'fixed' | 'automatic' | 'playtillwin'
        TargetPct   = 30,       -- integer %: 'automatic' -> N = ceil(prizeValue / (playValue * TargetPct/100)); Elaut recommends 25-40% [Z]
    },
    OwnerBounds = { price = { 1, 10 }, payoutEvery = { 8, 40 } },  -- owner setting bounds (admin can change)
    -- Power, Alignment and Slip: server/config_odds.lua (ServerConfig.Odds.Claw)
    Nudge = { Enabled = true, Radius = 0.16, Impulse = 0.6 },  -- on a miss, a small push to a nearby plush (visual only, owner client)
    -- m (cabinet-local XY) around a drop / push: only the plushes this close get physics, the rest of the pile stays frozen. The
    -- server layout is upright and a pile woken as a whole topples over at once (2026-10-30 play test: 8 of 8 moved). [ESTIMATE]
    WakeRadius = 0.30,
    -- Camera while a round is on (client/claw/session.lua): mouse sideways / arrow keys swing it around the cabinet, left and right
    -- only. Yaw 0 is the front view of `camera`; positive = towards the cabinet's +X (the viewer's right). The input is turned the
    -- way a game camera turns (mouse / arrow right = look to the right, i.e. the camera moves to the cabinet's left): 60 deg first
    -- felt too short and the direction reversed in the 2026-10-30 play test. [ESTIMATE]
    Orbit = { MaxYawDeg = 110.0, MouseDegPerUnit = 6.0, KeyDegPerSec = 75.0, Smooth = 10.0, Keys = { left = 174, right = 175 } },

    Prizes = {                   -- key -> model/item. difficulty multiplier (big/heavy = hard). value = for 'automatic' payout
        { key = 'plush_01', model = 'ch_prop_arcade_claw_plush_01a', item = 'arcade_plush_01', label = 'Gentleman Cat', difficulty = 0.75, value = 60, height = 0.32, radius = 0.15 },
        { key = 'plush_02', model = 'ch_prop_arcade_claw_plush_02a', item = 'arcade_plush_02', label = 'Beanie Cat', difficulty = 1.0, value = 40, height = 0.31, radius = 0.11 },
        { key = 'plush_03', model = 'ch_prop_arcade_claw_plush_03a', item = 'arcade_plush_03', label = 'Bowtie Cat', difficulty = 1.0, value = 40, height = 0.31, radius = 0.11 },
        { key = 'plush_04', model = 'ch_prop_arcade_claw_plush_04a', item = 'arcade_plush_04', label = 'Cocoa Cat', difficulty = 1.0, value = 40, height = 0.31, radius = 0.11 },
        { key = 'plush_05', model = 'ch_prop_arcade_claw_plush_05a', item = 'arcade_plush_05', label = 'Reggae Cat', difficulty = 1.0, value = 40, height = 0.31, radius = 0.11 },
        { key = 'plush_06', model = 'ch_prop_arcade_claw_plush_06a', item = 'arcade_plush_06', label = 'Cool Cat', difficulty = 1.0, value = 40, height = 0.31, radius = 0.11 },
    },                           -- sizes [MEASURED]: 01a 0.295x0.295x0.32; 02-06a 0.21-0.23 x 0.20-0.25 x 0.30-0.33
    Stock = {
        MaxVisible   = 8,        -- integer: max physical plushes in the cabinet (entity budget)
        DefaultStock = 20,       -- integer: initial stock of a system machine (invisible stock is added by dropping onto the pile)
        MaxReserve   = 100,      -- integer: most plushes an owner can keep in a machine's reserve (manage screen restock)
        SystemRefill = true,     -- boolean: system/config machines refill automatically when the stock runs out
        -- The refill for a won plush appears resting (frozen, faded in) on the free grid slot farthest from the other plushes;
        -- dropping it from above toppled the pile in the 2026-10-30 play test.
    },
    CollectTimeoutSec = 60,     -- integer: a prize not taken from the hatch is given automatically after this (to the pending queue if the inventory is full)
    Settle = { WaitMs = 2500, Epsilon = 0.05, MaxReport = 8 },  -- pile report
    -- player animations, clip names present in both dictionaries [refs/animations, the female dictionary has the same names];
    -- durations: idle_to_game 3.3 s, game 17.5 s (loop), press_grab 2.1 s, win 8.8 s, miss 5.7 s male / 4.0 s female, exit_game 3.3 s [MEASURED]
    -- `prize` is the plush clip that goes with `win` in the same scene: the plush drops from the chute to the bottom hatch, the
    -- LEFT hand takes it at phase 0.50 and holds it to the end [MEASURED, aty_arcade_probe claw_win_prop].
    PedAnims = {
        male   = { dict = 'anim_heist@arcade@claw@male@',   enter = 'idle_to_game', loop = 'game', grab = 'press_grab', win = 'win', miss = 'miss', exit = 'exit_game', prize = 'prop_prize_win' },
        female = { dict = 'anim_heist@arcade@claw@female@', enter = 'idle_to_game', loop = 'game', grab = 'press_grab', win = 'win', miss = 'miss', exit = 'exit_game', prize = 'prop_prize_win' },
    },
    -- The won plush: `win` + `prize` start at WinStart (where the clip's plush lies about where ours rests in the chute: local
    -- -0.27, -0.05, 0.98 vs -0.295, -0.04); at WinGrab the hand closes on it, it is attached to the hand and collected. [MEASURED]
    WinStart = 0.04,
    WinGrab  = 0.50,
}

-- How a plush sits in the LEFT hand (SKEL_L_Hand 18905): the pose `prop_prize_win` holds it in after the grab, measured in hand space
-- and checked through AttachEntityToEntity with rotation order 2 (axis error 0.004, 1 mm) [MEASURED, claw_win_prop + claw_attach_test].
-- The rotation is the same for both genders; the female hand sits a little closer. Used while the win clip plays
-- (client/claw/ped.lua); a carried plush uses `Carry` below.
Config.PlushHold = {
    bone   = 18905,
    offset = { male = vector3(0.120, 0.097, 0.079), female = vector3(0.084, 0.097, 0.038) },
    rot    = vector3(14.1, -99.6, -73.4),

    -- A plush carried after a win or used from the inventory (server/plush.lua, client/plush.lua): the player's ped plays the teddy
    -- hold (upper body loop, walking allowed) and the plush is attached to SKEL_Spine3 between both arms, upright, its face (-Y,
    -- as it lies in the cabinet hatch) looking where the ped looks. Pose worked out from the hand bones of the clip and checked
    -- through AttachEntityToEntity [MEASURED, aty_arcade_probe plush_hug]. The hand bones sit at the wrists, so centring on them put
    -- the plush behind the palms ("it trails behind", 2026-10-30): the centre is now the midpoint of the two palm centres (half way
    -- wrist -> middle-finger knuckle, SKEL_x_Finger20), 5.0 cm (male) / 3.9 cm (female) ahead of the wrists; attached, it sits on
    -- that point within 1 mm.
    Carry = {
        dict = 'impexp_int-0', clip = 'mp_m_waremech_01_dual-0', bone = 24817,
        offset = { male = vector3(-0.099, 0.368, -0.015), female = vector3(-0.157, 0.354, -0.004) },
        rot    = { male = vector3(-2.1, -96.0, -175.3), female = vector3(-17.6, -96.6, -177.5) },
    },
    DropKey        = 'G',      -- default key of `+arcade_plush_drop` (players can rebind it in the FiveM key settings)
    StowKey        = 'H',      -- default key of `+arcade_plush_stow`: the carried plush goes back into the inventory
    PickupDistance = 1.5,      -- m: the pickup target / [E] prompt of a plush on the ground
    StreamDistance = 60.0,     -- m: plushes on the ground are spawned (local props) inside this
    GroundMinutes  = 60,       -- integer: a plush left on the ground disappears after this
    MaxGround      = 50,       -- integer: plushes on the ground at once, server-wide
    RestZ          = 0.10,     -- m: plush origin above the ground when it rests [MEASURED, the cabinet floor rest]
}

-- One source for the floor height: the plushes rest on the cabinet interior floor.
for _, cab in pairs(Config.Claw.Cabinets) do
    cab.floorZ = cab.interior.floorZ
end
