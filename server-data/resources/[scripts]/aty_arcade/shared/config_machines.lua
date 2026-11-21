-- Machine types and ticket tables (spec section 4.2).
-- Per-type general definition. Every model name is in .claude/refs/objects/gtav-object-list.txt
-- (the custom ones need aty_arcade_assets). requiresAssets = true types stay off while that resource is not started.
Config = Config or {}

Config.MachineTypes = {
    claw = {
        label = 'Claw Machine', phase = 1, enabled = true,
        models = { 'ch_prop_arcade_claw_01a' },      -- cabinet; inner parts come from Config.Claw.Cabinets
        price = { token = 2, cash = 50 },            -- integer: fee per payment method
        kitItem = 'arcade_kit_claw',
        ownerTunable = { 'price', 'payoutEvery' },   -- fields the owner may change (bounds in Config.Claw.OwnerBounds)
    },
    strength   = { label = 'Strength Tester', phase = 2, enabled = true, models = { 'sum_prop_arcade_strength_01a' }, price = { token = 1, cash = 25 }, kitItem = 'arcade_kit_strength' },
    basketball = { label = 'Basketball', phase = 2, enabled = true, models = { 'prop_bball_arcade_01' }, price = { token = 2, cash = 50 }, kitItem = 'arcade_kit_basketball' },
    airhockey  = { label = 'Air Hockey', phase = 2, enabled = true, models = { 'prop_airhockey_01' }, price = { token = 2, cash = 50 }, players = 2, kitItem = 'arcade_kit_airhockey' },
    whackamole = { label = 'Whack-a-Mole', phase = 2, enabled = true, models = { 'aty_arcade_mole_cab_01' }, standIn = 'prop_table_06', requiresAssets = true, price = { token = 1, cash = 25 }, kitItem = 'arcade_kit_whackamole' },
    -- the prize counter is retired (2026-11-07): its catalog (Config.PrizeCounter.Catalog) is redeemed at the venues' plush stands
    prizecounter = { label = 'Prize Counter', phase = 2, enabled = false, models = { 'prop_ff_counter_01' }, ped = 's_f_y_shop_mid', kitItem = nil }, -- ped: the attendant behind the counter,
    kiosk      = { label = 'Token Kiosk', phase = 0, enabled = true, models = { 'aty_arcade_kiosk_01' }, standIn = 'prop_arcade_02', requiresAssets = true, kitItem = nil },
    cabinet    = { label = 'Screen Cabinet', phase = 3, enabled = true,
                   models = { 'vw_prop_vw_arcade_01a', 'vw_prop_vw_arcade_02a', 'ch_prop_arcade_street_01a', 'ch_prop_arcade_space_01a',
                              'ch_prop_arcade_wizard_01a', 'ch_prop_arcade_invade_01a', 'ch_prop_arcade_degenatron_01a', 'prop_arcade_01',
                              'ch_prop_arcade_race_01a',   -- the race booth: Config.Cabinet.Profiles (seated, one seat)
                              'ch_prop_arcade_gun_01a' },  -- the light gun cabinet: Config.Cabinet.Profiles (standing, one gun)
                   price = { token = 1, cash = 25 }, kitItem = 'arcade_kit_cabinet' },
    coinpusher = { label = 'Coin Cascade', phase = 4, enabled = true, models = { 'aty_arcade_pusher_01' }, requiresAssets = true, price = { token = 1, cash = 25 }, kitItem = 'arcade_kit_pusher' }, -- Config.CoinPusher (no stand-in: off while aty_arcade_assets is not started)
    roller     = { label = 'Ring Roller', phase = 4, enabled = true, models = { 'aty_arcade_roller_01' }, standIn = 'prop_arcade_02', requiresAssets = true, price = { token = 1, cash = 25 }, kitItem = 'arcade_kit_roller' }, -- Config.Roller (a ball-rolling lane: the ball is its own prop)
    dance      = { label = 'Step Rush', phase = 4, enabled = true, models = { 'aty_arcade_dance_01' }, requiresAssets = true, price = { token = 1, cash = 25 }, kitItem = 'arcade_kit_dance' }, -- a dance machine: Config.Cabinet.Profiles.aty_arcade_dance_01 (server/cabinet.lua plays it; no stand-in: off while aty_arcade_assets is not started)
    jukebox    = { label = 'Jukebox', phase = 4, enabled = true, models = { 'prop_jukebox_02', 'ch_prop_arcade_jukebox_01a' }, price = { token = 1, cash = 25 }, kitItem = 'arcade_kit_jukebox' }, -- Config.Jukebox (the fee buys a song in the queue: no tickets)
    splash     = { label = 'Splash Race', phase = 4, enabled = true, models = { 'aty_arcade_splash_01' }, requiresAssets = true, price = { token = 1, cash = 25 }, players = 4, kitItem = 'arcade_kit_splash' }, -- Config.Splash (a water gun race: up to four seats)
    pool       = { label = 'Pool Table', phase = 4, enabled = true, models = { 'prop_pooltable_3b' }, price = { token = 2, cash = 50 }, players = 2, kitItem = 'arcade_kit_pool' }, -- Config.Pool (eight-ball against the bot or a second player; the game's own table)
    stall      = { label = 'Carnival Toss', phase = 4, enabled = true, models = { 'aty_arcade_stall_01' }, requiresAssets = true, price = { token = 1, cash = 25 }, kitItem = 'arcade_kit_stall' }, -- Config.Stall (three bays: ring toss, balloon pop, bottle knock; the pay modal picks one)
    love       = { label = 'Love Tester', phase = 4, enabled = true, models = { 'ch_prop_arcade_love_01a' }, price = { token = 1, cash = 25 }, players = 2, kitItem = 'arcade_kit_love' }, -- Config.Love
    fortune    = { label = 'Fortune Teller', phase = 4, enabled = true, models = { 'ch_prop_arcade_fortune_01a' }, price = { token = 1, cash = 25 }, kitItem = 'arcade_kit_fortune' }, -- Config.Fortune
    punch      = { label = 'Punch Machine', phase = 4, enabled = true, models = { 'aty_arcade_punch_01' }, standIn = 'prop_beach_punchbag', requiresAssets = true, price = { token = 1, cash = 25 }, kitItem = 'arcade_kit_punch' }, -- Config.Punch (the bag and the digits are its own props)
    chaser     = { label = 'Lucky Loop', phase = 4, enabled = true, models = { 'aty_arcade_chaser_01' }, standIn = 'prop_arcade_02', requiresAssets = true, price = { token = 1, cash = 25 }, kitItem = 'arcade_kit_chaser' }, -- Config.Chaser (a light chaser: the tickets are the lamp's, Config.Chaser.Values)
    wheel      = { label = 'Ticket Wheel', phase = 4, enabled = true, models = { 'aty_arcade_wheel_01' }, standIn = 'prop_arcade_02', requiresAssets = true, price = { token = 1, cash = 25 }, kitItem = 'arcade_kit_wheel' }, -- Config.Wheel (the wheel is its own prop)
    react      = { label = 'Light Rush', phase = 4, enabled = true, models = { 'aty_arcade_react_01' }, standIn = 'prop_arcade_02', requiresAssets = true, price = { token = 1, cash = 25 }, kitItem = 'arcade_kit_react' }, -- Config.React (a reaction wall: the lit buttons are its own props)
    kicker     = { label = 'Power Kick', phase = 4, enabled = true, models = { 'aty_arcade_kicker_01' }, standIn = 'prop_arcade_02', requiresAssets = true, price = { token = 1, cash = 25 }, kitItem = 'arcade_kit_kicker' }, -- Config.Kicker (the ball hangs from its own cord prop)
    arm        = { label = 'Iron Arm', phase = 4, enabled = true, models = { 'aty_arcade_arm_01' }, standIn = 'prop_arm_wrestle_01', requiresAssets = true, price = { token = 1, cash = 25 }, kitItem = 'arcade_kit_arm' }, -- Config.Arm (the robot's forearm is its own prop)
    gacha      = { label = 'Capsule Machine', phase = 4, enabled = true, models = { 'aty_arcade_gacha_01', 'prop_gumball_03', 'prop_gumball_02', 'prop_gumball_01' }, standIn = 'prop_gumball_03', requiresAssets = true, price = { token = 3 }, kitItem = 'arcade_kit_gacha' }, -- Config.Gacha.Machines: where the knob / chute is per model
    pinball    = { label = 'Pinball', phase = 4, enabled = false, models = { 'aty_arcade_pinball_01' }, requiresAssets = true, price = { token = 1 } },
    photobooth = { label = 'Photo Booth', phase = 4, enabled = true, models = { 'aty_arcade_photobooth_01' }, requiresAssets = true, price = { token = 2, cash = 50 }, kitItem = 'arcade_kit_photobooth' }, -- Config.PhotoBooth (four poses, a strip item with the photos)
}

-- Ticket table: score/result -> tickets. The server reads it; the client only displays it.
Config.TicketTables = {
    claw       = { miss = 1, win = 0 },                -- consolation ticket; on a win the prize is the plush
    strength   = { bad = 2, average = 5, good = 10, perfect = 25 },
    love       = { worst = 1, bad = 2, average = 3, good = 5, perfect = 8 }, -- per seat, by the level's tier (Config.Love.Tiers)
    fortune    = { read = 1 },                         -- every reading (the prize is the fortune card)
    punch      = { per = 100, bonusAt = { [800] = 3, [950] = 8 } }, -- the best punch 0..999: one ticket per `per` points + the bonuses reached
    basketball = { perPoint = 0.5, bonusAt = { [30] = 10, [45] = 20 } }, -- points (a basket 1, Fever 2); aiming makes more baskets than the old bar
    airhockey  = { win = 15, lose = 3 },
    whackamole = { perHit = 1, perfectBonus = 20 },
    arm        = { wins = { 2, 5, 9, 15, 25 } }, -- tickets by the opponents beaten (1..5); none beaten: nothing
    kicker     = { per = 15, bonusAt = { [130] = 3, [150] = 8 } }, -- the best kick in km/h: one ticket per `per` + the bonuses reached
    react      = { perPoint = 0.25, bonusAt = { [45] = 5, [60] = 10 }, max = 40 }, -- the final score (a hit 1, a fast hit 2): floor(perPoint x score) + the bonuses reached, at most max
    cabinet    = { max = 50, divisor = { serpent = 20, leap = 200, bricks = 450, stack = 75, memory = 100,
        highway = 500, cavern = 100, nova = 1000, guard = 400, blaster = 300, steprush = 3000 } }, -- tickets = min(max, floor(score / divisor[game]))
    coinpusher = { perCoin = 1, gold = 20 },          -- every coin pushed over the front edge, every gold chip
    roller     = { per = 30, bonusAt = { [450] = 5, [600] = 10 }, max = 40 }, -- the total of nine balls: one ticket per `per` points + the bonuses reached, at most max
    pool       = { win = 15, lose = 3 },                -- eight-ball: the winner / the loser (a pvp forfeit: the loser's for the one who stayed)
    -- carnival stall, by the mode: `per` tickets a point (rings: a ringer 1, a gold bottle 2; balloons: a pop; bottles: a bottle down)
    -- + every bonus reached by the points, at most max
    stall      = { rings = { per = 4, bonusAt = { [3] = 4, [5] = 8 } }, balloons = { per = 2, bonusAt = { [4] = 2, [5] = 4 } },
                   bottles = { per = 1, bonusAt = { [6] = 4 } }, max = 30 },
    splash     = { win = 5, perRival = 3, perBot = 2, perFill = 4 }, -- the winner: win + perRival a player + perBot an NPC who raced; the others floor(fill x perFill) (0 .. 3)
}
