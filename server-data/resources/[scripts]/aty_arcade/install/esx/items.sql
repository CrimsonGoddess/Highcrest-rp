-- aty_arcade items for ESX servers that keep items in the `items` table.
-- (ESX + ox_inventory: use install/ox/items.lua instead, ox_inventory does not read this table.)
-- Run once against your database, then restart es_extended and the inventory. Safe to run again:
-- an existing row only gets its label and weight refreshed.
-- Names match Config.Items (shared/config_prizes.lua) and Config.Claw.Prizes[].item (shared/config_claw.lua).
-- Weights are ESX units: kits 5, plushes 1, tokens/tickets/strips 0. Change them to fit your MaxWeight.

INSERT INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`) VALUES
  ('arcade_kit_claw', 'Claw Machine Kit', 5, 0, 1),
  ('arcade_kit_strength', 'Strength Test Kit', 5, 0, 1),
  ('arcade_kit_basketball', 'Basketball Machine Kit', 5, 0, 1),
  ('arcade_kit_airhockey', 'Air Hockey Kit', 5, 0, 1),
  ('arcade_kit_whackamole', 'Whack-a-Mole Kit', 5, 0, 1),
  ('arcade_kit_cabinet', 'Arcade Cabinet Kit', 5, 0, 1),
  ('arcade_kit_gacha', 'Capsule Machine Kit', 5, 0, 1),
  ('arcade_kit_love', 'Love Tester Kit', 5, 0, 1),
  ('arcade_kit_fortune', 'Fortune Teller Kit', 5, 0, 1),
  ('arcade_kit_punch', 'Punch Machine Kit', 5, 0, 1),
  ('arcade_kit_chaser', 'Lucky Loop Kit', 5, 0, 1),
  ('arcade_kit_wheel', 'Ticket Wheel Kit', 5, 0, 1),
  ('arcade_kit_react', 'Light Rush Kit', 5, 0, 1),
  ('arcade_kit_kicker', 'Power Kick Kit', 5, 0, 1),
  ('arcade_kit_arm', 'Iron Arm Kit', 5, 0, 1),
  ('arcade_kit_roller', 'Ring Roller Kit', 5, 0, 1),
  ('arcade_kit_pusher', 'Coin Cascade Kit', 5, 0, 1),
  ('arcade_kit_dance', 'Step Rush Kit', 5, 0, 1),
  ('arcade_kit_jukebox', 'Jukebox Kit', 5, 0, 1),
  ('arcade_kit_splash', 'Splash Race Kit', 5, 0, 1),
  ('arcade_kit_stall', 'Carnival Toss Kit', 5, 0, 1),
  ('arcade_kit_pool', 'Pool Table Kit', 5, 0, 1),
  ('arcade_kit_photobooth', 'Photo Booth Kit', 5, 0, 1),
  ('arcade_fortune_card', 'Fortune Card', 0, 0, 1),
  ('arcade_token', 'Arcade Token', 0, 0, 1),
  ('arcade_ticket', 'Arcade Ticket', 0, 0, 1),
  ('arcade_photostrip', 'Photo Strip', 0, 0, 1),
  ('arcade_plush_01', 'Big Gentleman Cat', 1, 0, 1),
  ('arcade_plush_02', 'Beanie Cat Plush', 1, 0, 1),
  ('arcade_plush_03', 'Bowtie Cat Plush', 1, 0, 1),
  ('arcade_plush_04', 'Cocoa Cat Plush', 1, 0, 1),
  ('arcade_plush_05', 'Reggae Cat Plush', 1, 0, 1),
  ('arcade_plush_06', 'Cool Cat Plush', 1, 0, 1)
ON DUPLICATE KEY UPDATE `label` = VALUES(`label`), `weight` = VALUES(`weight`);
