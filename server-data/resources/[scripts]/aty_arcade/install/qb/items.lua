-- aty_arcade items for qb-core based inventories (qb-inventory, ps-inventory, ...).
-- Paste these lines inside `QBCore.Shared.Items = { ... }` in qb-core/shared/items.lua, then restart
-- qb-core and the inventory. Names match Config.Items (shared/config_prizes.lua) and
-- Config.Claw.Prizes[].item (shared/config_claw.lua). Weights are grams, change them freely.
-- Icons: put <name>.png for every item into the inventory's images folder (not shipped yet).
-- Usability of the kits is registered by the script itself (Modules.RegisterItem), nothing to add here.
--
-- This file is valid Lua on its own (it returns the table below), so it can be checked or merged;
-- when pasting into an existing items file, copy only the entries between the braces.

return {

    -- machine kits (usable: place the machine)
    arcade_kit_claw       = { name = 'arcade_kit_claw', label = 'Claw Machine Kit', weight = 5000, type = 'item', image = 'arcade_kit_claw.png', unique = true, useable = true, shouldClose = true, description = 'Use it to place a claw machine.' },
    arcade_kit_strength   = { name = 'arcade_kit_strength', label = 'Strength Test Kit', weight = 5000, type = 'item', image = 'arcade_kit_strength.png', unique = true, useable = true, shouldClose = true, description = 'Use it to place a strength test machine.' },
    arcade_kit_basketball = { name = 'arcade_kit_basketball', label = 'Basketball Machine Kit', weight = 5000, type = 'item', image = 'arcade_kit_basketball.png', unique = true, useable = true, shouldClose = true, description = 'Use it to place a basketball machine.' },
    arcade_kit_airhockey  = { name = 'arcade_kit_airhockey', label = 'Air Hockey Kit', weight = 5000, type = 'item', image = 'arcade_kit_airhockey.png', unique = true, useable = true, shouldClose = true, description = 'Use it to place an air hockey table.' },
    arcade_kit_whackamole = { name = 'arcade_kit_whackamole', label = 'Whack-a-Mole Kit', weight = 5000, type = 'item', image = 'arcade_kit_whackamole.png', unique = true, useable = true, shouldClose = true, description = 'Use it to place a whack-a-mole machine.' },
    arcade_kit_cabinet    = { name = 'arcade_kit_cabinet', label = 'Arcade Cabinet Kit', weight = 5000, type = 'item', image = 'arcade_kit_cabinet.png', unique = true, useable = true, shouldClose = true, description = 'Use it to place an arcade cabinet.' },
    arcade_kit_gacha      = { name = 'arcade_kit_gacha', label = 'Capsule Machine Kit', weight = 5000, type = 'item', image = 'arcade_kit_gacha.png', unique = true, useable = true, shouldClose = true, description = 'Use it to place a capsule machine.' },
    arcade_kit_love       = { name = 'arcade_kit_love', label = 'Love Tester Kit', weight = 5000, type = 'item', image = 'arcade_kit_love.png', unique = true, useable = true, shouldClose = true, description = 'Use it to place a love tester.' },
    arcade_kit_fortune    = { name = 'arcade_kit_fortune', label = 'Fortune Teller Kit', weight = 5000, type = 'item', image = 'arcade_kit_fortune.png', unique = true, useable = true, shouldClose = true, description = 'Use it to place a fortune teller.' },
    arcade_kit_punch      = { name = 'arcade_kit_punch', label = 'Punch Machine Kit', weight = 5000, type = 'item', image = 'arcade_kit_punch.png', unique = true, useable = true, shouldClose = true, description = 'Use it to place a punch machine.' },
    arcade_kit_chaser     = { name = 'arcade_kit_chaser', label = 'Lucky Loop Kit', weight = 5000, type = 'item', image = 'arcade_kit_chaser.png', unique = true, useable = true, shouldClose = true, description = 'Use it to place a Lucky Loop light chaser.' },
    arcade_kit_wheel      = { name = 'arcade_kit_wheel', label = 'Ticket Wheel Kit', weight = 5000, type = 'item', image = 'arcade_kit_wheel.png', unique = true, useable = true, shouldClose = true, description = 'Use it to place a ticket wheel.' },
    arcade_kit_react      = { name = 'arcade_kit_react', label = 'Light Rush Kit', weight = 5000, type = 'item', image = 'arcade_kit_react.png', unique = true, useable = true, shouldClose = true, description = 'Use it to place a Light Rush reaction wall.' },
    arcade_kit_kicker     = { name = 'arcade_kit_kicker', label = 'Power Kick Kit', weight = 5000, type = 'item', image = 'arcade_kit_kicker.png', unique = true, useable = true, shouldClose = true, description = 'Use it to place a Power Kick machine.' },
    arcade_kit_arm        = { name = 'arcade_kit_arm', label = 'Iron Arm Kit', weight = 5000, type = 'item', image = 'arcade_kit_arm.png', unique = true, useable = true, shouldClose = true, description = 'Use it to place an Iron Arm wrestling machine.' },
    arcade_kit_roller     = { name = 'arcade_kit_roller', label = 'Ring Roller Kit', weight = 5000, type = 'item', image = 'arcade_kit_roller.png', unique = true, useable = true, shouldClose = true, description = 'Use it to place a Ring Roller lane.' },
    arcade_kit_pusher     = { name = 'arcade_kit_pusher', label = 'Coin Cascade Kit', weight = 5000, type = 'item', image = 'arcade_kit_pusher.png', unique = true, useable = true, shouldClose = true, description = 'Use it to place a Coin Cascade coin pusher.' },
    arcade_kit_dance      = { name = 'arcade_kit_dance', label = 'Step Rush Kit', weight = 5000, type = 'item', image = 'arcade_kit_dance.png', unique = true, useable = true, shouldClose = true, description = 'Use it to place a Step Rush dance machine.' },
    arcade_kit_jukebox    = { name = 'arcade_kit_jukebox', label = 'Jukebox Kit', weight = 5000, type = 'item', image = 'arcade_kit_jukebox.png', unique = true, useable = true, shouldClose = true, description = 'Use it to place a jukebox.' },
    arcade_kit_splash     = { name = 'arcade_kit_splash', label = 'Splash Race Kit', weight = 5000, type = 'item', image = 'arcade_kit_splash.png', unique = true, useable = true, shouldClose = true, description = 'Use it to place a Splash Race water gun booth.' },
    arcade_kit_photobooth = { name = 'arcade_kit_photobooth', label = 'Photo Booth Kit', weight = 5000, type = 'item', image = 'arcade_kit_photobooth.png', unique = true, useable = true, shouldClose = true, description = 'Use it to place a photo booth (four poses, a strip of photos to keep).' },
    arcade_kit_pool       = { name = 'arcade_kit_pool', label = 'Pool Table Kit', weight = 5000, type = 'item', image = 'arcade_kit_pool.png', unique = true, useable = true, shouldClose = true, description = 'Use it to place a pool table (eight-ball against the bot or a friend).' },
    arcade_kit_stall      = { name = 'arcade_kit_stall', label = 'Carnival Toss Kit', weight = 5000, type = 'item', image = 'arcade_kit_stall.png', unique = true, useable = true, shouldClose = true, description = 'Use it to place a Carnival Toss stall (ring toss, balloon pop, bottle knock).' },
    arcade_fortune_card   = { name = 'arcade_fortune_card', label = 'Fortune Card', weight = 5, type = 'item', image = 'arcade_fortune_card.png', unique = true, useable = false, shouldClose = true, description = 'A fortune teller\'s card. The reading is printed on it.' },

    -- currency (only used when Config.Currency.Tokens/Tickets.Mode = 'item')
    arcade_token          = { name = 'arcade_token', label = 'Arcade Token', weight = 10, type = 'item', image = 'arcade_token.png', unique = false, useable = false, shouldClose = false, description = 'Plays one round on an arcade machine.' },
    arcade_ticket         = { name = 'arcade_ticket', label = 'Arcade Ticket', weight = 5, type = 'item', image = 'arcade_ticket.png', unique = false, useable = false, shouldClose = false, description = 'Redeem tickets for prizes at the prize counter.' },

    -- photo booth strip (carries the photo URLs as metadata)
    arcade_photostrip     = { name = 'arcade_photostrip', label = 'Photo Strip', weight = 20, type = 'item', image = 'arcade_photostrip.png', unique = true, useable = true, shouldClose = true, description = 'A strip of photos from the arcade photo booth. Use it to look at the photos.' },

    -- claw machine prizes (Config.Claw.Prizes)
    arcade_plush_01       = { name = 'arcade_plush_01', label = 'Big Gentleman Cat', weight = 800, type = 'item', image = 'arcade_plush_01.png', unique = false, useable = true, shouldClose = true, description = 'A big top-hatted cat plush won at the arcade.' },
    arcade_plush_02       = { name = 'arcade_plush_02', label = 'Beanie Cat Plush', weight = 500, type = 'item', image = 'arcade_plush_02.png', unique = false, useable = true, shouldClose = true, description = 'A green cat plush in a knit beanie, won at the arcade.' },
    arcade_plush_03       = { name = 'arcade_plush_03', label = 'Bowtie Cat Plush', weight = 500, type = 'item', image = 'arcade_plush_03.png', unique = false, useable = true, shouldClose = true, description = 'A blue cat plush with a bow tie, won at the arcade.' },
    arcade_plush_04       = { name = 'arcade_plush_04', label = 'Cocoa Cat Plush', weight = 500, type = 'item', image = 'arcade_plush_04.png', unique = false, useable = true, shouldClose = true, description = 'A brown cat plush with a swirl on top, won at the arcade.' },
    arcade_plush_05       = { name = 'arcade_plush_05', label = 'Reggae Cat Plush', weight = 500, type = 'item', image = 'arcade_plush_05.png', unique = false, useable = true, shouldClose = true, description = 'A yellow cat plush in a striped beanie, won at the arcade.' },
    arcade_plush_06       = { name = 'arcade_plush_06', label = 'Cool Cat Plush', weight = 500, type = 'item', image = 'arcade_plush_06.png', unique = false, useable = true, shouldClose = true, description = 'A red cat plush in shades and a hoodie, won at the arcade.' },
}
