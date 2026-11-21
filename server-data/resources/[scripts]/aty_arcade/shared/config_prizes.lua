-- Prize counter, token kiosk and item names (spec section 4.5).
Config = Config or {}

Config.PrizeCounter = {
    Locations = {                -- config-fixed counters; counters can also be added with the creator
        -- { id = 'vespucci', coords = vector4(x, y, z, h), ped = 's_f_y_shop_mid', blip = true },
    },
    -- what the counter hands out for tickets (server/prizecounter.lua checks every redeem against this list): an `item` (count 1 per
    -- quantity) or a wallet `currency` ('token', `amount` per quantity). The claw plushes use the labels of Config.Claw.Prizes.
    Catalog = {
        { key = 'plush_01', item = 'arcade_plush_01', label = 'Gentleman Cat', tickets = 400, model = 'ch_prop_arcade_claw_plush_01a' },
        { key = 'plush_02', item = 'arcade_plush_02', label = 'Beanie Cat', tickets = 250, model = 'ch_prop_arcade_claw_plush_02a' },
        { key = 'plush_03', item = 'arcade_plush_03', label = 'Bowtie Cat', tickets = 250, model = 'ch_prop_arcade_claw_plush_03a' },
        { key = 'plush_04', item = 'arcade_plush_04', label = 'Cocoa Cat', tickets = 250, model = 'ch_prop_arcade_claw_plush_04a' },
        { key = 'plush_05', item = 'arcade_plush_05', label = 'Reggae Cat', tickets = 250, model = 'ch_prop_arcade_claw_plush_05a' },
        { key = 'plush_06', item = 'arcade_plush_06', label = 'Cool Cat', tickets = 250, model = 'ch_prop_arcade_claw_plush_06a' },
        { key = 'token_10', currency = 'token', amount = 10, label = '10 Tokens', tickets = 120, model = 'vw_prop_vw_coin_01a' },
        { key = 'token_50', currency = 'token', amount = 50, label = '50 Tokens', tickets = 550, model = 'vw_prop_chip_100dollar_st' },
        -- tickets sold for cash (`amount` dollars per quantity). A bought venue's counter pays it from the venue's till. Keep the
        -- rate under what the tickets cost to win (a token is ~$18-20 at the kiosk; the rounds pay roughly 4 tickets a token), else
        -- the arcade prints money.
    },
    MaxQtyPerRedeem = 10,

    -- the scene (client only; cabinet-local, the counter model is prop_ff_counter_01: 1.72 x 0.80, origin on the floor, the flat top
    -- at z 0.912 (rays), only the back rim (y > 0.32) reaches 0.99; the customer stands on -Y). `model` above is what stands on the counter while that prize is picked on the screen.
    Attendant = { offset = vector3(0.0, 0.75, 0.0), heading = 180.0 }, -- behind the counter, facing the customer
    Showcase = { offset = vector3(0.0, -0.08, 0.912), spinDegPerSec = 35.0 }, -- the counter top; the prize turns slowly
    -- plushes that always sit on the counter (local props, only while the counter is spawned). The middle stays FREE: the biggest
    -- showcase prize (plush_01, 0.30 x 0.29) sweeps a 0.21 m radius while it turns, the inner toys keep their edge 0.32 m+ from the
    -- middle, the outer ones stay inside the top (x ±0.86). `heading` is added to the machine heading, which turns the toy's face to the customer.
    Decor = {
        { model = 'ch_prop_arcade_claw_plush_01a', offset = vector3(-0.70, 0.08, 0.912), heading = 12.0 },
        { model = 'ch_prop_arcade_claw_plush_03a', offset = vector3(-0.43, 0.16, 0.912), heading = -8.0 },
        { model = 'ch_prop_arcade_claw_plush_05a', offset = vector3(0.43, 0.14, 0.912), heading = 8.0 },
        { model = 'ch_prop_arcade_claw_plush_02a', offset = vector3(0.70, 0.06, 0.912), heading = -12.0 },
    },
    -- in front of the counter, a little high; looks ~8° right of the prize so it sits left of the docked panel
    Camera = { offset = vector3(0.0, -1.25, 1.38), lookAt = vector3(0.2, 0.2, 1.05), fov = 40.0, blendMs = 700 },
}

Config.Kiosk = {
    Packs = {                    -- token packs
        { key = 'p10', tokens = 10, price = 200 },
        { key = 'p55', tokens = 55, price = 1000 },
    },
    Methods = { 'cash', 'bank' },
    MaxTokensPerBuy = 500,
    TicketPrice = 1,             -- integer: cash paid for one ticket sold at the kiosk (0 turns selling off)
    MaxTicketsPerSell = 100000,  -- integer: the most tickets one sale takes
}

Config.Items = {                 -- every item name in one place (the install/ snippets are derived from these + Config.Claw.Prizes[].item)
    Kits = { 'arcade_kit_claw', 'arcade_kit_strength', 'arcade_kit_basketball', 'arcade_kit_airhockey', 'arcade_kit_whackamole', 'arcade_kit_cabinet', 'arcade_kit_gacha', 'arcade_kit_love', 'arcade_kit_fortune', 'arcade_kit_punch', 'arcade_kit_chaser', 'arcade_kit_wheel', 'arcade_kit_react', 'arcade_kit_kicker', 'arcade_kit_arm', 'arcade_kit_roller', 'arcade_kit_pusher', 'arcade_kit_dance', 'arcade_kit_jukebox', 'arcade_kit_splash', 'arcade_kit_stall', 'arcade_kit_pool', 'arcade_kit_photobooth' },
    Token = 'arcade_token', Ticket = 'arcade_ticket', PhotoStrip = 'arcade_photostrip',
    FortuneCard = 'arcade_fortune_card', -- the fortune teller's card (metadata: the fortune, the lucky number and colour, the date)
}
