-- The park props the hall and its parking lot stand on, hidden once when the resource starts (a model hide keeps them hidden while
-- they stream in and out) and given back when it stops. No thread. Positions are the entities' own, read from the game's ymaps
-- (aty_arcade_map/tools/maptool ents). The props on the parking lot are not hidden here: they are sunk out of the park's own ymaps
-- (stream/*hw1_26_strm_0 / *_long_0, tools/park_replace.py), which takes their collision too. The ficus inside the hall keeps its
-- static collision; the hall's NEON TREE is built round it.

local HIDE = {
    -- the hall
    { model = 'prop_tree_lficus_06', x = -99.09, y = -439.36, z = 34.78 },
    { model = 'prop_plant_group_05e', x = -112.37, y = -449.36, z = 33.62 },
}

local RADIUS = 1.0

for _, h in ipairs(HIDE) do
    CreateModelHide(h.x, h.y, h.z, RADIUS, GetHashKey(h.model), true)
end

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end

    for _, h in ipairs(HIDE) do
        RemoveModelHide(h.x, h.y, h.z, RADIUS, GetHashKey(h.model), false)
    end
end)
