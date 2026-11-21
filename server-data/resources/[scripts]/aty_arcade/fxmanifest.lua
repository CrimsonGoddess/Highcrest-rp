fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'atiysu'
description 'ATY Arcade - physical claw machines, arcade cabinets and a ticket economy'
version '1.0.1'

-- aty_lib is the bridge (framework / inventory / db / target / notify abstraction).
-- It is the ONLY required dependency. SQL goes through Modules.ExecuteSql, so
-- '@oxmysql/lib/MySQL.lua' is intentionally not listed.
dependencies {
    'aty_lib'
}

-- Spec: .claude/plans/aty_arcade.spec.md (section 3). Only files that exist are listed;
-- modules that are not written yet are tracked in NEXT_STEPS.md. Server files load in dependency order
-- (security -> player -> wallet -> machines -> rewards -> sessions -> items/placement/kiosk -> api -> dev);
-- they only call each other at run time, never at load time, except through Arcade.OnReady.
shared_scripts {
    'shared/enums.lua',           -- creates the `Arcade` namespace, so it loads first
    'shared/config.lua',          -- Config.General/Admin/Economy/Currency/Stream/...
    'shared/config_machines.lua', -- Config.MachineTypes, Config.TicketTables
    'shared/config_claw.lua',     -- Config.Claw (measured cabinet calibration)
    'shared/config_games.lua',    -- Config.Strength/Basketball/AirHockey/...
    'shared/config_prizes.lua',   -- Config.PrizeCounter, Config.Kiosk, Config.Items
    'shared/config_world.lua',    -- Config.StaticMachines, Config.WorldModels
    'shared/config_props.lua',    -- GENERATED (tools/props): stable custom model name -> build-tagged name (Config.PropModel)
    'shared/util.lua',            -- pure math: clamp/lerp, f-curve, local<->world
    'shared/registry.lua',        -- machine type registry (Config.MachineTypes + RegisterMachineType, requiresAssets)
    'locales/en.lua',
    'locales/tr.lua',
    'locales/loader.lua',         -- picks Locale from Config.General.Language (en fallback)
}

client_scripts {
    'client/main.lua',            -- aty_lib bridge init, WaitForSpawn, shared state
    'client/nui.lua',             -- SendNUIMessage / RegisterNUICallback bridge, toast
    'client/wallet.lua',          -- balance mirror, notify event, /arcadewallet
    'client/stream.lua',          -- machine list + grid + local cabinet spawn/despawn (loads before every stream listener)
    'client/claw/rig.lua',        -- claw rig: rail / carriage / wire / claw head around a spawned cabinet (Rig.Build/SetXY/SetF/Destroy)
    'client/claw/pile.lua',       -- plush pile: local props, wake / rest, settle report
    'client/claw/timeline.lua',   -- plays one `drop` phase on the rig (descend, grip, rise, slip, release)
    'client/claw/ped.lua',        -- the player's ped at the cabinet: synchronised-scene clips (enter, game, press, win / miss, exit)
    'client/watch.lua',          -- spectator registrations (`server:watch`) for every module that shows somebody else's round
    'client/hands.lua',          -- props held in a hand during a round (state bag `aty_arcade:hand` -> local prop on every client)
    'client/screens.lua',        -- screen cabinets: a DUI page per nearby cabinet (pool), drawn over the model's screen, spectator feed
    'client/session.lua',        -- the open session: token, HUD, result, leave key; machine type modules register here
    'client/claw/session.lua',    -- claw: presence (rig + pile in range), camera, WASD input, drop, settle, prize hatch
    'client/claw/spectate.lua',   -- claw spectators: somebody else's round replayed on this client's replica (snapshots, drop, pile)
    'client/interact.lua',        -- target script (bridge) / E prompt, Play flow, pay modal
    'client/leaderboard.lua',     -- leaderboard screen: a machine's "Leaderboard" option / the command, board + period switches
    'client/plush.lua',           -- plush in the hand (state bag -> local prop), drop key, plushes on the ground + pickup
    'client/placement.lua',       -- ghost placement, pickup call
    'client/manage.lua',          -- basic manage screen (pickup)
    'client/creator.lua',         -- /arcadecreator: admin screen (server data), kitless place / move / delete, venues
    'client/venues.lua',          -- venue map blips (getMachines + client:venues)
    'client/world.lua',           -- /arcadeadopt: the aimed map prop -> world:adopt (admin)
    'client/machines/kiosk.lua',  -- token kiosk screen
    'client/machines/strength.lua', -- strength tester: bar / light props, the round's clips, meter, swing
    'client/machines/prizecounter.lua', -- prize counter: attendant interaction, tickets -> prizes screen
    'client/machines/basketball.lua', -- basketball: the line, camera, the server's ball paths (own + spectated)
    'client/machines/airhockey.lua', -- air hockey: camera, paddle input, the puck stepped locally between server messages
    'client/machines/whackamole.lua', -- whack-a-mole: moles + mallet (stand-ins until the custom models exist), keys, seeded schedule
    'client/machines/cabinet.lua', -- screen cabinet: walk up, screen camera, keys -> the page, the page's presses -> the server
    'client/machines/gacha.lua',  -- capsule machine: knob clip, the capsule rolling out (own + spectated), take clip
    'client/machines/love.lua',   -- love tester: walk to the handle, the arcade's two-seat clips, the lamps (own + spectated), join
    'client/machines/fortune.lua', -- fortune teller: the player's clips, the teller talking (own + spectated + idle attract show)
    'client/machines/punch.lua',  -- punch machine: the bag on its axle (drop / swing / raise), the LED digits, the stand + punch clips
    'client/machines/chaser.lua', -- light chaser: the running light (own + spectated), the jackpot digits, the cabinet clips
    'client/machines/wheel.lua',  -- ticket wheel: the disc turning to the server's segment (own + spectated), the casino wheel clips
    'client/machines/pusher.lua', -- coin pusher: the shelf swinging, the bed's coin stacks, coins dropped / falling (own + spectated), A / D lane
    'client/machines/roller.lua', -- ring roller: aim, hold / release, the ball rolling and jumping into its hole (own + spectated), the digits
    'client/machines/arm.lua',    -- arm wrestling: the robot's forearm by the struggle (own + spectated), the clips, A / D, the camera
    'client/machines/kicker.lua', -- kicker: the ball on its cord (own + spectated), the speed digits, the kick clip
    'client/machines/react.lua',  -- reaction wall: the lights from the seed (own + spectated), the score digits, the keys, the jab
    'client/machines/jukebox.lua', -- jukebox: the song list, the pick clips, the nearest playing jukebox's song mixed from the camera
    'client/business.lua',        -- businesses: the venues' offices (a marker, E), the business panel's calls, a hand-over offer
    'client/points.lua',          -- venue points: their props / peds (local), E at a point, the plush stand, the creator's point ghost
    'client/cargo.lua',           -- the plush supply run on the client: the van, the route, carrying the boxes
    'client/build.lua',           -- freemode: the build menu (arrow keys, buy / take out of storage, place), my venues for Store
    'client/machines/photobooth.lua', -- photo booth: the curtains, the walk in, the camera / light / poses, each photo through aty_lib
    'client/machines/pool.lua',   -- pool table: the balls (own + spectated shots from the server's frames), the cue, the aim, hold / shoot
    'client/machines/stall.lua',  -- carnival stall: the balloons / milk bottles, the throws flying (own + spectated), the aim, hold / throw
    'client/machines/splash.lua', -- water race: the seats, the guns' jets, the rockets (own + spectated), the mouse aim batches
    'client/dev.lua',             -- DevMode only: testbox type, probe receiver, arcade_cl_* test seams
    'client/claw/calib.lua',      -- DevMode only: /arcade_calib (rig calibration, selftest) + arcade_cl_hatchscan
}

server_scripts {
    'server/config.lua',          -- SERVER-ONLY settings (webhooks never reach the client)
    'server/config_odds.lua',     -- SERVER-ONLY odds: claw power/payout/alignment/slip, gacha rarities
    'server/main.lua',            -- aty_lib bridge init, Arcade.OnReady, boot thread (starts next tick)
    'server/db.lua',              -- schema bootstrap from sql/install.sql
    'server/security.lua',        -- RateOk / NearCoords / Valid / locks / violation log
    'server/player.lua',          -- the one place that reads identifier / position / money / items (bridge + FAKE PLAYER hook)
    'server/perms.lua',           -- admin check (Modules.HasPermission -> ACE)
    'server/wallet.lua',          -- token / ticket wallet (atomic conditional UPDATE) + ledger
    'server/venues.lua',          -- venues: centre + radius, the unowned machines in them, society share, staff (before machines.lua)
    'server/machines.lua',        -- machine registry: DB cache, config sync, broadcast
    'server/rewards.lua',         -- idempotent reward + pending queue, login delivery
    'server/sessions.lua',        -- session lock / token / fee / timeout / disconnect / boot recovery, net events
    'server/claw.lua',            -- claw handler: gantry sim, outcome + payout counter, stock / pile, settle validation, `pile` callback
    'server/strength.lua',        -- strength tester: seeded meter, press time check, tier + tickets, hammer state bag
    'server/items.lua',           -- usable kit items (Modules.RegisterItem)
    'server/plush.lua',           -- usable plush items: held state, plushes on the ground (KVP), pickup
    'server/placement.lua',       -- kit placement rules, pick-up
    'server/manage.lua',          -- owner / admin screen: stats, owner price + payout, plush restock, till withdraw
    'server/kiosk.lua',           -- token kiosk (kiosk:buy)
    'server/prizecounter.lua',    -- prize counter (counter:redeem): tickets -> item / tokens, locked + refunded on failure
    'server/basketball.lua',      -- basketball handler: seeded meter, shot validation, shared ball path, score -> tickets
    'server/airhockey.lua',       -- air hockey: 30 Hz match vs the bot, checked player hits, goals, score -> tickets
    'server/whackamole.lua',      -- whack-a-mole: seeded mole schedule, hit window / reaction / rate checks, score -> tickets
    'server/games/core.lua',      -- cabinet games, the server's replay: Lua ports of shared/games/*.js (tools/games/compare.js proves them equal)
    'server/games/serpent.lua',
    'server/games/leap.lua',
    'server/games/bricks.lua',
    'server/games/stack.lua',
    'server/games/memory.lua',
    'server/games/highway.lua',
    'server/games/cavern.lua',
    'server/games/nova.lua',
    'server/games/guard.lua',
    'server/games/blaster.lua',
    'server/games/steprush.lua',
    'server/cabinet.lua',         -- screen cabinet: seed, input log with clock checks, the run stepped along on the server (Lua), its own score -> tickets
    'server/gacha.lua',           -- capsule machine: rarity + pity (server-only odds), prize from the pool, capsule in the hand
    'server/love.lua',            -- love tester: solo / couple (second seat), weighted or daily-hashed levels, tier -> tickets
    'server/fortune.lua',         -- fortune teller: the reading (fortune, lucky number / colour), the card item with it, tickets
    'server/punch.lua',           -- punch machine: seeded rings, three checked presses (window + clock), scores, best -> tickets
    'server/chaser.lua',          -- light chaser: seeded light, the stop on the server's clock, lamp tickets / jackpot (machine counter)
    'server/wheel.lua',           -- ticket wheel: the pull, a weighted segment, laps / spin time / end angle for every screen
    'server/pusher.lua',          -- coin pusher: every machine's coin bed (KVP), a drop settles it, coins over the front edge -> tickets
    'server/roller.lua',          -- ring roller: seeded power bars, hold / roll checked on the server's clock, the landing -> points -> tickets
    'server/arm.lua',             -- arm wrestling: five bouts, pressed A / D batches checked on the server's clock, the same struggle -> wins -> tickets
    'server/kicker.lua',          -- kicker: seeded aim / power, two checked presses a kick, speed -> best -> tickets
    'server/react.lua',           -- reaction wall: seeded lights, presses checked against the server's clock, the same round -> score -> tickets
    'server/jukebox.lua',         -- jukebox: the song queue of every jukebox (the fee through the session core), what plays since when
    'server/business.lua',
    'server/bills.lua',           -- venue bills: electricity / water / upkeep / services every period from the till, the power switch        -- businesses: a venue bought, its till / staff / prize stock / machines, sold back or handed over
    'server/points.lua',          -- venue points an admin placed: office / stash / plush stand / shop, and their use
    'server/cargo.lua',           -- the plush supply run: an order, the van, boxes from the supplier to the venue's stash
    'server/photobooth.lua',      -- photo booth: the photo URLs checked, the strip item with them, usable to show them
    'server/pool.lua',            -- pool table: eight-ball vs the bot or a second seat, every shot simulated and judged on the server
    'server/stall.lua',           -- carnival stall: three modes, seeded power bars, hold / throw on the server's clock, what each throw hits
    'server/splash.lua',          -- water race: up to four seats, lobby -> countdown -> race, aim batches judged on the server's clock
    'server/world.lua',           -- existing-prop mode: /arcadeadopt registers a map's own cabinet (source 'world')
    'server/creator.lua',         -- /arcadecreator server side: admin place / move / delete without a kit, venue edits
    'server/leaderboard.lua',     -- leaderboards: per-player best / total rows (round-end transaction), cached top rows, `leaderboard` callback
    'server/api.lua',             -- exports + hook documentation
    'server/dev.lua',             -- DevMode: testbox, arcade_selftest, arcade_state, arcade_modelprobe
}

-- NUI: Vue 3 + Vite + Pinia. web/ builds into ui/ (vite outDir '../ui').
ui_page 'ui/index.html'

files {
    'ui/**/*',
    'songs/*.ogg',                -- Config.Jukebox songs
    'songs/*.mp3',
    'songs/*.wav',
}

-- The escrow ignore list is generated at package time from upload-config.json (versions.escrow.escrowIgnore): no list here, a second
-- one would be merged with it


escrow_ignore {
  'fxmanifest.lua',
  'shared/config*.lua',
  'server/config.lua',
  'server/config_odds.lua',
  'server/api.lua',
  'locales/*.lua',
  'install/**/*',
  'sql/*.sql',
  'README.md',
  'docs/*.md',
  'ui/**'
}

dependency '/assetpacks'