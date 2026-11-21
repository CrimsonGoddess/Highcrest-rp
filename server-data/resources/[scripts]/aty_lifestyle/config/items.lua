--[[
    Usable items (register them in your inventory; examples in docs/INSTALL.md).
    Consumables play a short drink / apply animation, then apply their effect on the server.
]]
Config.Consumables = {
    protein_shake = { buff = 'protein', needs = { hunger = 10, thirst = 15 }, anim = 'drink', prop = 'prop_ld_flow_bottle' },
    energy_drink = { energy = 25, perDay = 3, needs = { thirst = 15 }, anim = 'drink', prop = 'prop_energy_drink' },
    sports_drink = { energy = 10, needs = { thirst = 35 }, clearsExhausted = true, anim = 'drink', prop = 'prop_ld_flow_bottle' },
    muscle_balm = { soreness = -60, curesStrain = true, anim = 'balm' },
}

Config.ItemAnims = {
    drink = { dict = 'mp_player_intdrink', clip = 'loop_bottle', ms = 3500, bone = 28422, pos = { 0.0, 0.0, 0.05 }, rot = { 0.0, 0.0, 0.0 } },
    balm = { dict = 'anim@mp_player_intupperface_palm', clip = 'idle_a', ms = 3000 },
}

-- Items used by other systems (names only).
Config.Items = {
    yogaMat = 'yoga_mat',        -- do yoga anywhere (also gives the mat bonus to push-ups / sit-ups)
    trophy = 'trophy',
    medal = 'medal',
}
