--[[
    Achievements. A condition is one of:
      { counter = 'name', gte = n }   lifetime counter
      { stat = 'name', gte = n }      body stat / skill value
      { allStats = n }                every body stat >= n
      { record = 'metric', gte = n }  personal best of a leaderboard metric
    `title = true` lets the player wear the achievement name as a title.
]]
Config.Achievements = {
    { id = 'first_rep', icon = 'dumbbell', cond = { counter = 'sets', gte = 1 } },
    { id = 'iron_body', icon = 'strength', cond = { stat = 'strength', gte = 50 }, title = true },
    { id = 'titan', icon = 'strength', cond = { stat = 'strength', gte = 90 }, title = true },
    { id = 'endless', icon = 'stamina', cond = { stat = 'stamina', gte = 90 }, title = true },
    { id = 'deep_diver', icon = 'lung', cond = { stat = 'lung', gte = 90 }, title = true },
    { id = 'zen_master', icon = 'mind', cond = { stat = 'mind', gte = 90 }, title = true },
    { id = 'all_rounder', icon = 'star', cond = { allStats = 60 }, title = true },
    { id = 'heavy_lifter', icon = 'bench', cond = { counter = 'heavy_sets', gte = 1 } },
    { id = 'wingman', icon = 'users', cond = { counter = 'spots', gte = 25 }, title = true },
    { id = 'marathoner', icon = 'run', cond = { counter = 'jog_m', gte = 42000 }, title = true },
    { id = 'fish', icon = 'swim', cond = { counter = 'swim_m', gte = 10000 } },
    { id = 'regular', icon = 'calendar', cond = { counter = 'train_days', gte = 30 } },
    { id = 'iron_arm', icon = 'armwrestle', cond = { counter = 'aw_wins', gte = 50 }, title = true },
    { id = 'giant_slayer', icon = 'armwrestle', cond = { counter = 'aw_upsets', gte = 1 } },
    { id = 'money_ball', icon = 'ball', cond = { record = 'tpc_best', gte = 25 }, title = true },
    { id = 'nothing_but_net', icon = 'ball', cond = { counter = 'swishes', gte = 100 } },
    { id = 'horse_whisperer', icon = 'ball', cond = { counter = 'horse_wins', gte = 25 } },
    { id = 'knockout_artist', icon = 'flame', cond = { counter = 'box_kos', gte = 10 }, title = true },
    { id = 'undefeated', icon = 'crown', cond = { counter = 'box_best_streak', gte = 10 }, title = true },
    { id = 'champion', icon = 'trophy', cond = { counter = 'tournaments_won', gte = 1 }, title = true },
    { id = 'street_star', icon = 'guitar', cond = { counter = 'busk_tips', gte = 10000 }, title = true },
    { id = 'virtuoso', icon = 'music', cond = { stat = 'music', gte = 80 } },
    { id = 'first_stroke', icon = 'brush', cond = { counter = 'paintings', gte = 1 } },
    { id = 'picasso', icon = 'gallery', cond = { counter = 'art_sales', gte = 25 }, title = true },
    { id = 'certified', icon = 'card', cond = { counter = 'certs', gte = 1 } },
    { id = 'coach', icon = 'whistle', cond = { counter = 'classes', gte = 25 }, title = true },
    { id = 'high_roller', icon = 'coin', cond = { counter = 'winnings', gte = 25000 }, title = true },
    { id = 'weekly_champion', icon = 'medal', cond = { counter = 'weekly_wins', gte = 1 }, title = true },
    { id = 'socialite', icon = 'users', cond = { counter = 'matches', gte = 100 } },
}
