Levels = {
    [1] = { min = 0, max = 100, reward = 500 },
    [2] = { min = 100, max = 215, reward = 750 },
    [3] = { min = 215, max = 347, reward = 1000 },
    [4] = { min = 347, max = 499, reward = 1250 },
    [5] = { min = 499, max = 674, reward = 1500 },
    [6] = { min = 674, max = 875, reward = 2000 },
    [7] = { min = 875, max = 1106, reward = 2500 },
    [8] = { min = 1106, max = 1372, reward = 3000 },
    [9] = { min = 1372, max = 1678, reward = 3500 },
    [10] = { min = 1678, max = 2030, reward = 4000 },
    [11] = { min = 2030, max = 2434, reward = 5000 },
    [12] = { min = 2434, max = 2899, reward = 6000 },
    [13] = { min = 2899, max = 3434, reward = 7000 },
    [14] = { min = 3434, max = 4049, reward = 8000 },
    [15] = { min = 4049, max = 4756, reward = 10000 },
    [16] = { min = 4756, max = 5570, reward = 12000 },
    [17] = { min = 5570, max = 6505, reward = 14000 },
    [18] = { min = 6505, max = 7581, reward = 16000 },
    [19] = { min = 7581, max = 8818, reward = 18000 },
    [20] = { min = 8818, max = 10241, reward = 20000 },
    [21] = { min = 10241, max = 11877, reward = 25000 },
    [22] = { min = 11877, max = 13759, reward = 30000 },
    [23] = { min = 13759, max = 15923, reward = 35000 },
    [24] = { min = 15923, max = 18411, reward = 40000 },
    [25] = { min = 18411, max = 21273, reward = 50000 },
    [26] = { min = 21273, max = 24564, reward = 60000 },
    [27] = { min = 24564, max = 28349, reward = 70000 },
    [28] = { min = 28349, max = 32701, reward = 80000 },
    [29] = { min = 32701, max = 37706, reward = 90000 },
    [30] = { min = 37706, max = 43462, reward = 100000 },
    [31] = { min = 43462, max = 50081, reward = 120000 },
    [32] = { min = 50081, max = 57693, reward = 140000 },
    [33] = { min = 57693, max = 66447, reward = 160000 },
    [34] = { min = 66447, max = 76514, reward = 180000 },
    [35] = { min = 76514, max = 88091, reward = 200000 },
    [36] = { min = 88091, max = 101405, reward = 225000 },
    [37] = { min = 101405, max = 116716, reward = 250000 },
    [38] = { min = 116716, max = 134323, reward = 275000 },
    [39] = { min = 134323, max = 154571, reward = 300000 },
    [40] = { min = 154571, max = 177857, reward = 350000 },
    [41] = { min = 177857, max = 204536, reward = 400000 },
    [42] = { min = 204536, max = 235216, reward = 450000 },
    [43] = { min = 235216, max = 270499, reward = 500000 },
    [44] = { min = 270499, max = 311074, reward = 550000 },
    [45] = { min = 311074, max = 357735, reward = 600000 },
    [46] = { min = 357735, max = 411395, reward = 700000 },
    [47] = { min = 411395, max = 473104, reward = 800000 },
    [48] = { min = 473104, max = 544070, reward = 900000 },
    [49] = { min = 544070, max = 625681, reward = 1000000 },
    [50] = { min = 625681, max = 719533, reward = 1500000 },
}

--- Resolve a player's level and the XP required for the next level from an XP total.
--- Clamps to the maximum defined level instead of falling back to level 1 when the
--- XP is above the last bracket.
---@param xp number experience points
---@return integer level, integer requiredXP
function GetLevelInfo(xp)
    xp = xp or 0
    local count = #Levels
    for i = 1, count do
        if xp >= Levels[i].min and xp < Levels[i].max then
            return i, Levels[i].max
        end
    end
    -- Above the highest defined bracket: clamp to the max level.
    return count, Levels[count].max
end