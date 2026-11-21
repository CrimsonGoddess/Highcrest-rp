--[[
    Routes. Checkpoints are matched on x/y (within `radius`) with a loose height check, and markers are
    put on the ground by the client, so a few metres of error in a starter route do not break it.
    Record your own routes in game: /lsroute record (walk, press E per checkpoint), /lsroute list / delete.
    Routes recorded in game are stored in the database; the ones below are loaded from this file at every start.
]]
Config.RouteKinds = {
    jog = { label = 'route_jog', icon = 'run', maxSpeed = 9.5, onFoot = true, gains = { stamina = 1.0, lung = 0.2 }, perKm = 1.0, needs = 'route', energyPerKm = 12 },
    swim = { label = 'route_swim', icon = 'swim', maxSpeed = 4.0, swim = true, gains = { lung = 1.0, stamina = 0.4 }, perKm = 2.5, needs = 'route', energyPerKm = 22 },
    bike = { label = 'route_bike', icon = 'bike', maxSpeed = 22.0, bicycle = true, gains = { stamina = 0.8, strength = 0.2 }, perKm = 0.45, needs = 'route', energyPerKm = 8 },
}

Config.RouteRules = {
    radius = 8.0,            -- checkpoint reach (x/y)
    heightTolerance = 8.0,
    timeoutSeconds = 900,    -- a run is abandoned after this
    runClub = { maxMembers = 8, joinRadius = 20.0, gatherSeconds = 30, countdown = 5 },   -- gather: others can join
    minGainKm = 0.25,        -- shorter routes give no stat gain (they still count for times)
}

Config.Routes = {
    vespucci_jog = {
        label = 'Vespucci Beach Run',
        kind = 'jog',
        checkpoints = {
            vector3(-1210.0, -1580.0, 4.5),
            vector3(-1245.0, -1530.0, 4.3),
            vector3(-1285.0, -1475.0, 4.3),
            vector3(-1320.0, -1420.0, 4.3),
            vector3(-1285.0, -1475.0, 4.3),
            vector3(-1245.0, -1530.0, 4.3),
            vector3(-1212.0, -1583.0, 4.5),
        },
    },
}
