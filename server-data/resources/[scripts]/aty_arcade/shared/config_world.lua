-- World machines and "adopt an existing prop" mode (spec section 4.6).
Config = Config or {}

Config.StaticMachines = {        -- config machines (written to the DB once with source 'config', updated from the config)
    -- { key = 'vesp_claw_1', type = 'claw', model = 'ch_prop_arcade_claw_01a', coords = vector4(x, y, z, h), venue = nil },
}

Config.WorldModels = {           -- "existing prop mode" (Phase 3): make a cabinet already standing in the world (MLO/Gabz) playable
    ['ch_prop_arcade_claw_01a']      = { type = 'claw', spawnCabinet = false },     -- do not spawn the cabinet, place the inner parts
    ['sum_prop_arcade_strength_01a'] = { type = 'strength', spawnCabinet = false },
    ['prop_bball_arcade_01']         = { type = 'basketball', spawnCabinet = false },
    ['prop_airhockey_01']            = { type = 'airhockey', spawnCabinet = false },
    ['vw_prop_vw_arcade_01a']        = { type = 'cabinet', spawnCabinet = false },
    ['vw_prop_vw_arcade_02a']        = { type = 'cabinet', spawnCabinet = false },
    ['ch_prop_arcade_street_01a']    = { type = 'cabinet', spawnCabinet = false },
    ['ch_prop_arcade_street_01b']    = { type = 'cabinet', spawnCabinet = false },
    ['ch_prop_arcade_street_01c']    = { type = 'cabinet', spawnCabinet = false },
    ['ch_prop_arcade_street_01d']    = { type = 'cabinet', spawnCabinet = false },
    ['ch_prop_arcade_space_01a']     = { type = 'cabinet', spawnCabinet = false },
    ['ch_prop_arcade_invade_01a']    = { type = 'cabinet', spawnCabinet = false },
    ['ch_prop_arcade_wizard_01a']    = { type = 'cabinet', spawnCabinet = false },
    ['ch_prop_arcade_degenatron_01a']= { type = 'cabinet', spawnCabinet = false },
    ['ch_prop_arcade_penetrator_01a']= { type = 'cabinet', spawnCabinet = false },
    ['ch_prop_arcade_monkey_01a']    = { type = 'cabinet', spawnCabinet = false },
    ['prop_arcade_01']               = { type = 'cabinet', spawnCabinet = false },
    -- Gabz/MLO custom hashes are added by an admin with /arcadeadopt (DB); this is the default mapping
}
Config.WorldAuto = { Enabled = false, Zones = {} }  -- true: auto-adopt inside specific venue zones (admin-approved zones only)
