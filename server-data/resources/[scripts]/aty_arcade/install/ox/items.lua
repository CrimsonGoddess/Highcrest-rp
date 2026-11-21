-- aty_arcade items for ox_inventory.
-- Paste these entries inside the returned table of ox_inventory/data/items.lua, then restart
-- ox_inventory. Names match Config.Items (shared/config_prizes.lua) and Config.Claw.Prizes[].item
-- (shared/config_claw.lua). Weights are grams, change them freely.
-- Icons: put <name>.png for every item into ox_inventory/web/images (not shipped yet).
-- Usability of the kits is registered by the script itself (Modules.RegisterItem), nothing to add here.
--
-- This file is valid Lua on its own (it returns the table below), so it can be checked or merged;
-- when pasting into an existing items file, copy only the entries between the braces.

return {

	-- machine kits (usable: place the machine)
	['arcade_kit_claw'] = { label = 'Claw Machine Kit', weight = 5000, stack = false, close = true, description = 'Use it to place a claw machine.' },
	['arcade_kit_strength'] = { label = 'Strength Test Kit', weight = 5000, stack = false, close = true, description = 'Use it to place a strength test machine.' },
	['arcade_kit_basketball'] = { label = 'Basketball Machine Kit', weight = 5000, stack = false, close = true, description = 'Use it to place a basketball machine.' },
	['arcade_kit_airhockey'] = { label = 'Air Hockey Kit', weight = 5000, stack = false, close = true, description = 'Use it to place an air hockey table.' },
	['arcade_kit_whackamole'] = { label = 'Whack-a-Mole Kit', weight = 5000, stack = false, close = true, description = 'Use it to place a whack-a-mole machine.' },
	['arcade_kit_cabinet'] = { label = 'Arcade Cabinet Kit', weight = 5000, stack = false, close = true, description = 'Use it to place an arcade cabinet.' },
	['arcade_kit_gacha'] = { label = 'Capsule Machine Kit', weight = 5000, stack = false, close = true, description = 'Use it to place a capsule machine.' },
	['arcade_kit_love'] = { label = 'Love Tester Kit', weight = 5000, stack = false, close = true, description = 'Use it to place a love tester.' },
	['arcade_kit_fortune'] = { label = 'Fortune Teller Kit', weight = 5000, stack = false, close = true, description = 'Use it to place a fortune teller.' },
	['arcade_kit_punch'] = { label = 'Punch Machine Kit', weight = 5000, stack = false, close = true, description = 'Use it to place a punch machine.' },
	['arcade_kit_chaser'] = { label = 'Lucky Loop Kit', weight = 5000, stack = false, close = true, description = 'Use it to place a Lucky Loop light chaser.' },
	['arcade_kit_wheel'] = { label = 'Ticket Wheel Kit', weight = 5000, stack = false, close = true, description = 'Use it to place a ticket wheel.' },
	['arcade_kit_react'] = { label = 'Light Rush Kit', weight = 5000, stack = false, close = true, description = 'Use it to place a Light Rush reaction wall.' },
	['arcade_kit_kicker'] = { label = 'Power Kick Kit', weight = 5000, stack = false, close = true, description = 'Use it to place a Power Kick machine.' },
	['arcade_kit_arm'] = { label = 'Iron Arm Kit', weight = 5000, stack = false, close = true, description = 'Use it to place an Iron Arm wrestling machine.' },
	['arcade_kit_roller'] = { label = 'Ring Roller Kit', weight = 5000, stack = false, close = true, description = 'Use it to place a Ring Roller lane.' },
	['arcade_kit_pusher'] = { label = 'Coin Cascade Kit', weight = 5000, stack = false, close = true, description = 'Use it to place a Coin Cascade coin pusher.' },
	['arcade_kit_dance'] = { label = 'Step Rush Kit', weight = 5000, stack = false, close = true, description = 'Use it to place a Step Rush dance machine.' },
	['arcade_kit_jukebox'] = { label = 'Jukebox Kit', weight = 5000, stack = false, close = true, description = 'Use it to place a jukebox.' },
	['arcade_kit_splash'] = { label = 'Splash Race Kit', weight = 5000, stack = false, close = true, description = 'Use it to place a Splash Race water gun booth.' },
	['arcade_kit_photobooth'] = { label = 'Photo Booth Kit', weight = 5000, stack = false, close = true, description = 'Use it to place a photo booth (four poses, a strip of photos to keep).' },
	['arcade_kit_pool'] = { label = 'Pool Table Kit', weight = 5000, stack = false, close = true, description = 'Use it to place a pool table (eight-ball against the bot or a friend).' },
	['arcade_kit_stall'] = { label = 'Carnival Toss Kit', weight = 5000, stack = false, close = true, description = 'Use it to place a Carnival Toss stall (ring toss, balloon pop, bottle knock).' },
	['arcade_fortune_card'] = { label = 'Fortune Card', weight = 5, stack = false, close = true, description = 'A fortune teller\'s card. The reading is printed on it.' },

	-- currency (only used when Config.Currency.Tokens/Tickets.Mode = 'item')
	['arcade_token'] = { label = 'Arcade Token', weight = 10, description = 'Plays one round on an arcade machine.' },
	['arcade_ticket'] = { label = 'Arcade Ticket', weight = 5, description = 'Redeem tickets for prizes at the prize counter.' },

	-- photo booth strip (carries the photo URLs as metadata)
	['arcade_photostrip'] = { label = 'Photo Strip', weight = 20, stack = false, description = 'A strip of photos from the arcade photo booth.' },

	-- claw machine prizes (Config.Claw.Prizes)
	['arcade_plush_01'] = { label = 'Big Gentleman Cat', weight = 800, consume = 0, description = 'A big top-hatted cat plush won at the arcade.' },
	['arcade_plush_02'] = { label = 'Beanie Cat Plush', weight = 500, consume = 0, description = 'A green cat plush in a knit beanie, won at the arcade.' },
	['arcade_plush_03'] = { label = 'Bowtie Cat Plush', weight = 500, consume = 0, description = 'A blue cat plush with a bow tie, won at the arcade.' },
	['arcade_plush_04'] = { label = 'Cocoa Cat Plush', weight = 500, consume = 0, description = 'A brown cat plush with a swirl on top, won at the arcade.' },
	['arcade_plush_05'] = { label = 'Reggae Cat Plush', weight = 500, consume = 0, description = 'A yellow cat plush in a striped beanie, won at the arcade.' },
	['arcade_plush_06'] = { label = 'Cool Cat Plush', weight = 500, consume = 0, description = 'A red cat plush in shades and a hoodie, won at the arcade.' },
}
