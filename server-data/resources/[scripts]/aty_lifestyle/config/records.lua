--[[
    Leaderboard metrics. mode: 'set' (current value), 'max' (best), 'min' (best time), 'add' (running total).
    fmt: how the app shows the value (int / dec / money / time). weekly = also kept per ISO week.
    Route best times are added automatically per route ('route:<id>').
]]
Config.Records = {
    { id = 'stat_strength', label = 'rec_stat_strength', mode = 'set', fmt = 'int', weekly = false, icon = 'strength' },
    { id = 'stat_stamina', label = 'rec_stat_stamina', mode = 'set', fmt = 'int', weekly = false, icon = 'stamina' },
    { id = 'stat_lung', label = 'rec_stat_lung', mode = 'set', fmt = 'int', weekly = false, icon = 'lung' },
    { id = 'stat_mind', label = 'rec_stat_mind', mode = 'set', fmt = 'int', weekly = false, icon = 'mind' },
    { id = 'aw_wins', label = 'rec_aw_wins', mode = 'add', fmt = 'int', weekly = true, icon = 'armwrestle' },
    { id = 'tpc_best', label = 'rec_tpc_best', mode = 'max', fmt = 'int', weekly = true, icon = 'ball' },
    { id = 'horse_wins', label = 'rec_horse_wins', mode = 'add', fmt = 'int', weekly = true, icon = 'ball' },
    { id = 'box_wins', label = 'rec_box_wins', mode = 'add', fmt = 'int', weekly = true, icon = 'glove' },
    { id = 'box_kos', label = 'rec_box_kos', mode = 'add', fmt = 'int', weekly = true, icon = 'flame' },
    { id = 'busk_tips', label = 'rec_busk_tips', mode = 'add', fmt = 'money', weekly = true, icon = 'guitar' },
    { id = 'art_sales', label = 'rec_art_sales', mode = 'add', fmt = 'int', weekly = true, icon = 'brush' },
    { id = 'classes', label = 'rec_classes', mode = 'add', fmt = 'int', weekly = true, icon = 'whistle' },
}

-- Metrics whose weekly #1 gets Config.Weekly rewards.
Config.WeeklyRewardMetrics = { 'aw_wins', 'tpc_best', 'horse_wins', 'box_wins', 'busk_tips' }

-- Leaderboard caps per source and day: wins against the same opponent (or the same HORSE group), and dollars
-- of tips from the same tipper, count toward the board only up to these amounts a day (two friends can't
-- farm the weekly rewards). The profile counters and achievements still count everything.
Config.BoardCaps = { aw_wins = 2, box_wins = 2, box_kos = 2, horse_wins = 2, busk_tips = 500 }
