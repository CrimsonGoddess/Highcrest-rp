# aty_lifestyle - Installation

Step-by-step setup for a server owner: dependencies and start order, database, inventory items, admin permissions, streamed animations, the optional Iron Gym venue and a first-run checklist. For what every option does see [CONFIG.md](CONFIG.md); for the feature overview see [aty_lifestyle.md](aty_lifestyle.md).

## 1. Requirements and start order

The pack is **two resources**: `aty_lifestyle` (the script) and `aty_lifestyle_assets` (its streamed models and animations). Copy both into your resources folder, side by side. `fxmanifest.lua` declares two hard dependencies, `aty_lib` and `aty_lifestyle_assets`; everything else is reached through aty_lib, which detects what is running (`aty_lib/server/bridge.lua`, `aty_lib/client/bridge.lua`).

The assets are separate so that updating or restarting `aty_lifestyle` never reloads streamed models in front of players: reloading a model definition (`.ytyp`) while players are in game leaves their game pointing at the old models and can crash them later. Restart `aty_lifestyle_assets` only when you replace its files, and have players reconnect after that.

| Needed | What aty_lib accepts | Notes |
|---|---|---|
| `aty_lib` | - | Hard dependency. Must start first. Restarting it restarts every dependent resource, including this one |
| `aty_lifestyle_assets` | - | Hard dependency (ships with the pack). Started automatically before `aty_lifestyle` |
| Framework | `qb-core`, `es_extended`, or none (standalone) | ESX paths go through aty_lib but have not been tested on the dev server (QBCore) |
| SQL driver | `oxmysql`, `ghmattimysql`, `mysql-async` | The newest one that is started wins. The database user needs `CREATE TABLE` rights for the automatic setup |
| Inventory | `aty_inventory`, `ox_inventory`, `qb-inventory`, `esx_inventoryhud`, `qs-inventory`, `codem-inventory`, `gfx-inventory`, `ps-inventory`, `tgiann-inventory`, `origen_inventory`, `ak47_inventory`, `ak47_qb_inventory` | Needed for the items in section 3 |
| Target script | `ox_target`, `qb-target`, `aty_interactions` | Station interactions are target zones created through aty_lib. If ox_target runs next to qb-target, ox_target is used. Without any target script no station option appears |
| Society banking | `qb-banking`, `qb-management`, `esx_addonaccount` (tried in this order) | Only for owned venues (Iron Gym): pass and shop income is paid to the society account |

Start order in `server.cfg`: database, framework, inventory and target script first, then `aty_lib`, then `aty_lifestyle`:

```cfg
ensure oxmysql
ensure qb-core            # or es_extended
ensure ox_lib
ensure ox_target          # or qb-target / aty_interactions
ensure qb-inventory       # or ox_inventory / aty_inventory / ...
ensure aty_lib
ensure aty_lifestyle_assets
ensure aty_lifestyle
```

aty_lib keeps retrying for a while when a target script or inventory is not up yet, but starting them first avoids a race. If aty_lib is still missing after about a minute, aty_lifestyle prints `aty_lib did not answer - the resource cannot start` and stays off.

The NUI is already built into `ui/`. You only need Node when you change the sources in `web/` (`npm run build` writes to `ui/`).

## 2. Database

Nothing to do on a normal start. When the resource starts it runs `CREATE TABLE IF NOT EXISTS` for every table below (`server/db.lua`, `DB.Migrate`) and writes `schema = 1` into the meta table. If the database does not answer you get `the database did not answer - tables could not be created` and the resource stays off.

Manual path: import `sql/install.sql` into the same database (it holds the same statements, all `IF NOT EXISTS`, so importing twice is safe). Start the resource afterwards anyway: it writes the `schema` row and seeds the stations.

| Table | Content |
|---|---|
| `aty_lifestyle_meta` | Key / value: schema version, `seeded` flag, current week |
| `aty_lifestyle_profiles` | One row per character (`identifier` = framework character id): stats, skills, energy, daily counters, condition, achievements, counters, certificates, settings, flags, pending deliveries |
| `aty_lifestyle_records` | Leaderboards, per metric and period (`all` or ISO week) |
| `aty_lifestyle_stations` | Placed stations: type, venue, position, heading, data, enabled |
| `aty_lifestyle_routes` | Routes recorded in game with `/lsroute record` |
| `aty_lifestyle_ledger` | Audit log of every money movement and admin action. Rows older than `Config.LedgerRetentionDays` (60) are pruned |
| `aty_lifestyle_art` | Paintings (image and thumbnail as text), status, report count |
| `aty_lifestyle_memberships` | Venue day / week passes (`identifier`, `venue`, `expires_at`) |
| `aty_lifestyle_venues` | Per-venue settings: prices set by the boss and revenue |
| `aty_lifestyle_tournaments` | Tournaments: entries, bracket, fee, sponsor, winner |

The station seed (`Config.Venues[...].stations`) is copied into `aty_lifestyle_stations` once, on the first start (meta key `seeded`). After that the database is the source of truth.

## 3. Inventory items

The resource uses 12 items. It registers the usable ones itself through aty_lib (`RegisterItem`, which calls the framework's usable-item registry: `CreateUseableItem` on qb-core, `RegisterUsableItem` on ESX). Item names must match the config (`Config.Consumables`, `Config.Items`, `Config.AppItem`, `Config.Busking.item`, `Config.Painting.*Item`, `Config.Tournaments.trophyItem` / `medalItem`, `Config.Weekly.items`, the `shop` of a venue). Rename an item in all of those places or not at all.

| Item | Used by | On use | Metadata |
|---|---|---|---|
| `protein_shake` | `Config.Consumables`, Iron Gym shop | Removed by the resource, `protein` buff (+30 % strength gains, 20 min), hunger and thirst | - |
| `energy_drink` | `Config.Consumables`, Iron Gym shop | Removed by the resource, +25 energy, at most 3 per day (`perDay`) | - |
| `sports_drink` | `Config.Consumables`, Iron Gym shop | Removed by the resource, +10 energy, thirst, ends exhaustion | - |
| `muscle_balm` | `Config.Consumables`, Iron Gym shop | Removed by the resource, soreness -60, cures a strain | - |
| `yoga_mat` | `Config.Items.yogaMat` | Starts yoga anywhere. Not removed. Having it also satisfies `needsMat` and gives the push-up / sit-up mat bonus | - |
| `fitness_watch` | `Config.AppItem` | Opens the app. Not removed | - |
| `guitar` | `Config.Busking.item` | Opens the song picker and busks where you stand. Not removed. Busking at a `busk` station needs no item | - |
| `canvas` | `Config.Painting.canvasItem` | Starts painting. One canvas is removed when the painting is saved (refunded if saving fails) | - |
| `sketchbook` | `Config.Painting.sketchbookItem` | Lets you paint anywhere. Not removed; a canvas is still needed while `Config.Painting.canvasItem` is set | - |
| `painting` | `Config.Painting.paintingItem` | Opens the viewer (look / show / report). One item per artwork, given when the painting is saved | `artId`, `title`, `artist`, `description` - must be a non-stacking item with metadata support |
| `trophy` | `Config.Items.trophy`, `Config.Tournaments.trophyItem`, `Config.Weekly.items` | Tournament winner and weekly first place. Not registered as usable | `label`, `description`, `event`, `tournament`, `game`, `gameLabel`, `mode`, `venue`, `date`, `placement`, `owner` - non-stacking |
| `medal` | `Config.Items.medal`, `Config.Tournaments.medalItem`, `Config.Weekly.items` | Tournament runner-up and weekly second / third place. Not registered as usable | same as `trophy` - non-stacking |

Important: the resource removes consumed items itself (`RemoveItem` before the animation). The inventory must therefore not remove an item when it is used: `consume = 0` in ox_inventory, `consume = false` in aty_inventory. qb-core items are not removed by the inventory on use, the registered handler decides.

Weights are in grams. They are suggestions; change them to fit your inventory limits.

### qb-core (`qb-core/shared/items.lua`)

Paste into `QBCore.Shared.Items`. `unique = true` keeps each painting / trophy / medal in its own slot with its own `info`.

```lua
    -- aty_lifestyle
    protein_shake                = { name = 'protein_shake', label = 'Protein Shake', weight = 500, type = 'item', image = 'protein_shake.png', unique = false, useable = true, shouldClose = true, description = 'Strength gains +30 % for 20 minutes.' },
    energy_drink                 = { name = 'energy_drink', label = 'Energy Drink', weight = 350, type = 'item', image = 'energy_drink.png', unique = false, useable = true, shouldClose = true, description = 'Restores training energy. Three a day at most.' },
    sports_drink                 = { name = 'sports_drink', label = 'Sports Drink', weight = 500, type = 'item', image = 'sports_drink.png', unique = false, useable = true, shouldClose = true, description = 'Quenches thirst and gets you out of exhaustion.' },
    muscle_balm                  = { name = 'muscle_balm', label = 'Muscle Balm', weight = 150, type = 'item', image = 'muscle_balm.png', unique = false, useable = true, shouldClose = true, description = 'Soothes sore muscles and treats a strain.' },
    yoga_mat                     = { name = 'yoga_mat', label = 'Yoga Mat', weight = 1500, type = 'item', image = 'yoga_mat.png', unique = true, useable = true, shouldClose = true, description = 'Yoga anywhere; push-ups and sit-ups on it count a little more.' },
    fitness_watch                = { name = 'fitness_watch', label = 'Fitness Watch', weight = 80, type = 'item', image = 'fitness_watch.png', unique = true, useable = true, shouldClose = true, description = 'Your stats, records, events and the gallery.' },
    guitar                       = { name = 'guitar', label = 'Acoustic Guitar', weight = 2500, type = 'item', image = 'guitar.png', unique = true, useable = true, shouldClose = true, description = 'Play on the street - nearby players hear you and can tip.' },
    canvas                       = { name = 'canvas', label = 'Blank Canvas', weight = 600, type = 'item', image = 'canvas.png', unique = false, useable = true, shouldClose = true, description = 'Use it to paint (at an easel or where you stand). Used up when the painting is saved.' },
    sketchbook                   = { name = 'sketchbook', label = 'Sketchbook', weight = 400, type = 'item', image = 'sketchbook.png', unique = true, useable = true, shouldClose = true, description = 'Paint anywhere.' },
    painting                     = { name = 'painting', label = 'Painting', weight = 800, type = 'item', image = 'painting.png', unique = true, useable = true, shouldClose = true, description = 'An original artwork. Use it to look at it or show it.' },
    trophy                       = { name = 'trophy', label = 'Trophy', weight = 1200, type = 'item', image = 'trophy.png', unique = true, useable = false, shouldClose = false, description = 'A trophy for the champion.' },
    medal                        = { name = 'medal', label = 'Medal', weight = 150, type = 'item', image = 'medal.png', unique = true, useable = false, shouldClose = false, description = 'A podium medal.' },
```

`yoga_mat`, `fitness_watch`, `guitar` and `sketchbook` are single, non-stacking items on the dev server (`stack = false` in aty_inventory). The resource does not depend on that, set `unique = false` if you want them to stack.

### ox_inventory (`ox_inventory/data/items.lua`)

Paste into the returned table. `stack = false` is required for `painting`, `trophy` and `medal` (each carries its own metadata). `consume = 0` stops ox_inventory from removing the item on use, the resource does that itself. The metadata `label` and `description` that the resource writes into paintings, trophies and medals replace the item's label and description in the ox_inventory UI.

```lua
	-- aty_lifestyle
	['protein_shake'] = { label = 'Protein Shake', weight = 500, stack = true, close = true, consume = 0, description = 'Strength gains +30 % for 20 minutes.' },
	['energy_drink'] = { label = 'Energy Drink', weight = 350, stack = true, close = true, consume = 0, description = 'Restores training energy. Three a day at most.' },
	['sports_drink'] = { label = 'Sports Drink', weight = 500, stack = true, close = true, consume = 0, description = 'Quenches thirst and gets you out of exhaustion.' },
	['muscle_balm'] = { label = 'Muscle Balm', weight = 150, stack = true, close = true, consume = 0, description = 'Soothes sore muscles and treats a strain.' },
	['yoga_mat'] = { label = 'Yoga Mat', weight = 1500, stack = false, close = true, consume = 0, description = 'Yoga anywhere; push-ups and sit-ups on it count a little more.' },
	['fitness_watch'] = { label = 'Fitness Watch', weight = 80, stack = false, close = true, consume = 0, description = 'Your stats, records, events and the gallery.' },
	['guitar'] = { label = 'Acoustic Guitar', weight = 2500, stack = false, close = true, consume = 0, description = 'Play on the street - nearby players hear you and can tip.' },
	['canvas'] = { label = 'Blank Canvas', weight = 600, stack = true, close = true, consume = 0, description = 'Use it to paint (at an easel or where you stand). Used up when the painting is saved.' },
	['sketchbook'] = { label = 'Sketchbook', weight = 400, stack = false, close = true, consume = 0, description = 'Paint anywhere.' },
	['painting'] = { label = 'Painting', weight = 800, stack = false, close = true, consume = 0, description = 'An original artwork. Use it to look at it or show it.' },
	['trophy'] = { label = 'Trophy', weight = 1200, stack = false, close = false, consume = 0, description = 'A trophy for the champion.' },
	['medal'] = { label = 'Medal', weight = 150, stack = false, close = false, consume = 0, description = 'A podium medal.' },
```

Item use is routed through the framework's usable-item registry. ox_inventory forwards item use to that registry through its framework bridge, so no `server = { export = ... }` entry is needed. This block follows the ox_inventory item format and was not run on the dev server (it runs `aty_inventory`); if an item does nothing when used, first test a stock usable item of your inventory, then check that the item name matches the config exactly.

### aty_inventory

The lines are already in `aty_inventory/data/items.lua` under the comment `-- aty_lifestyle` (`consume = false`, `usable = true`, `stack = false` for the unique items). On another server copy that block.

### Item images

This resource does not ship item images. `images/` only holds the table-game textures, all listed in the manifest `files` block and loaded at runtime:

| Folder | Files | Used for |
|---|---|---|
| `images/cards/` | 55 PNG: `<r\|y\|g\|b>_<0-9>`, `_d2`, `_rev`, `_skip`, plus `w_wild`, `w_w4`, `back` (256 x 384) | Last Card faces |
| `images/cards52/` | 53 PNG: `<S\|H\|D\|C>_<2-14>` and `back` | Batak, Pisti, Blackjack |
| `images/board/` | `board.png`, `chess.png`, `checkers.png`, `bj_felt.png`, `die_1.png` to `die_6.png` | LS Tycoon, chess, checkers, Blackjack felt, dice |

Item icons come from your inventory. Add a PNG named after each item (`protein_shake.png`, `energy_drink.png`, ...) to the inventory's image folder, usually `qb-inventory/html/images/` for qb-inventory and `ox_inventory/web/images/` for ox_inventory. Without an image the item still works, the icon is blank.

## 4. Admin permissions

Admin rights are checked on the server by `LS.Bridge.IsAdmin` (`server/bridge.lua`) in this order:

1. The server console is always allowed.
2. Framework permission: aty_lib `HasPermission(src, Config.Admin.levels)`. Default `Config.Admin.levels = { 'god', 'admin' }`. On qb-core these are the qb permission levels (the principals `qbcore.god` / `qbcore.admin`, given with `add_principal identifier.<id> qbcore.admin`; qb-core adds `add_ace qbcore.<level> <level> allow` itself). On ESX it is the player's group (`xPlayer.getGroup()`), for example `admin`.
3. ACE fallback: `IsPlayerAceAllowed(src, Config.Admin.ace)`, default `aty_lifestyle.admin`.

If your qb-core / ESX admins are already in the default levels you do not have to add anything. To give someone access without a framework level, or to use plain ACE, add to `server.cfg`:

```cfg
# aty_lifestyle admin: /lsadmin panel, placement and calibration commands, gallery moderation, routes
add_ace group.admin aty_lifestyle.admin allow
add_principal identifier.license:YOUR_LICENSE group.admin
```

To change the ACE name or the levels edit `Config.Admin` in `config.lua`. An empty `levels` list skips step 2 and only the ACE counts.

What the permission unlocks: the `/lsadmin` panel (Stations, Players, Gallery, Ledger tabs), `/lsplace`, `/lsmove`, `/lssnap`, `/lspose`, `/lsrim`, `/lsclip`, `/lsscan`, `/lsroute`, curing strains with `/curestrain`, creating tournaments (also allowed for jobs listed in `Config.Tournaments.organizers`) and sponsoring them for free (`adminSponsorFree`).

Notes:
- The admin flag reaches the client when the character loads and again about 8 seconds later, so permissions that the framework grants late still work. An admin command used while the flag is still false is retried once the flag arrives.
- The `lifestyle_*` console commands are restricted to the server console (`src ~= 0` is refused), they are not usable by in-game admins.
- Check a player with `lifestyle_isadmin <server id>` in the console. It prints `perm=<true|false|nil> ace=<true|false>`; either one being true is enough.

Optional: Discord webhooks (wager / bet / tournament / art / admin / flag) and the thresholds are in `server/config.lua` (`ServerConfig`), never sent to clients.

## 5. Streamed animations and props

Everything in `aty_lifestyle_assets/stream/` streams automatically. Its manifest only registers the table-game prop definitions (`data_file 'DLC_ITYP_REQUEST' 'stream/aty_tablegames.ytyp'`). Do not add the files to any other resource, and do not restart `aty_lifestyle_assets` while players are in game unless you replaced a file (then they reconnect).

| File | Content |
|---|---|
| `aty_ls_gym.ycd` | Dictionary `aty_ls_gym`: `bike_upright`, `bike_recumbent`, `dips`, `squats`, `warmup2` |
| `aty_ls_volley.ycd` | Dictionary `aty_ls_volley`: `vb_ready`, `vb_bump`, `vb_set`, `vb_spike`, `vb_serve`, `vb_step_l`, `vb_step_r`, `vb_step_f`, `vb_step_b` |
| `aty_ls_basketball.ycd` | Dictionary `aty_ls_basketball`: `dribble`, `shot`, `hold`, `block`, `steal`, `layup` |
| `aty_ls_tennis_net.ydr`, `aty_ls_vb_net.ydr` | Static nets for tennis and beach volleyball |
| `aty_tablegames.ytyp` | Prop definitions for the table-game models |
| `aty_ty_die.ydr`, `aty_ty_token_1.ydr` to `aty_ty_token_6.ydr`, `aty_ty_house.ydr`, `aty_ty_hotel.ydr` | LS Tycoon dice, pawns, houses, hotels |
| `aty_ch_<w\|b><k\|q\|r\|b\|n\|p>.ydr` (12 files) | Chess pieces |
| `aty_ck_r.ydr`, `aty_ck_b.ydr`, `aty_ck_crown.ydr` | Checkers men and the king crown |
| `aty_bj_shoe.ydr` | Blackjack card shoe |

The `.ycd` files are made with FiveM Animation Studio by the scripts in `anims/` (the XML sources sit next to them). After you replace a `.ycd`, restart the resource and have players reconnect: clients keep the old dictionary cached for the session, and `/lsballdbg` / `/lsrallydbg` report duration 0 for a clip that the cached old file does not contain. Missing models fall back to stock props or images where the config has a fallback (`Config.TableModels`).

## 6. Optional: Iron Gym venue

`Config.Venues.iron_gym` (`config/venues.lua`) is an owned business: non-members need a day or week pass, staff of the job use it for free, the boss sets prices in the app, and pass and shop income goes to the society account. It ships with `stations = {}` because the equipment depends on your map.

| Part | What to set up |
|---|---|
| Job | A job named `gym` (`owner.job`) whose grade 3 is the boss (`owner.bossGrade`). On qb-core add to `qb-core/shared/jobs.lua` (the dev server already has it): see below. On ESX create the job and grades up to 3 in your job tables (not tested on the dev server) |
| Society | An account named `gym` (`owner.society`) in your banking script (`qb-banking`, `qb-management` or `esx_addonaccount`). If no account of that name exists the income is still recorded as venue revenue but is not credited to a bank account |
| Prices | `passes = { day = 150, week = 750 }`, `shop = { protein_shake = 60, energy_drink = 40, sports_drink = 30, muscle_balm = 120 }`. These are defaults; once the boss sets a price in the app, the saved price wins. Shop items must exist in your inventory |
| Map | The free Moreo "Los Santos Gym" MLO (`resources/[standalone]/moreo_gym`, started by `ensure [standalone]` on the dev server). Venue position `vector3(-453.7, -10.87, 48.93)`, radius 22. Any interior with the same props works: change `coords` |
| Stations | Place them in game on the MLO equipment: see the steps below. Place a `reception` station with venue `iron_gym` so players can buy passes |

qb-core job entry (as on the dev server):

```lua
    gym = {
        label = 'Iron Gym',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            ['0'] = { name = 'Trainer', payment = 50 },
            ['1'] = { name = 'Senior Trainer', payment = 75 },
            ['2'] = { name = 'Manager', payment = 100 },
            ['3'] = { name = 'Owner', isboss = true, payment = 150 },
        },
    },
```

qb-core only reads `shared/jobs.lua` when it starts. To register the job without restarting qb-core, run `lifestyle_venue_jobs` in the server console (it adds every venue's owner job with grades 0 to `bossGrade`, boss named `Owner`); the registration is lost when qb-core restarts, so add the job to `jobs.lua` for good.

Place the gym stations:

1. Stand in the gym and look at a machine. `/lsplace <type> iron_gym noprop` places an interaction point only, because the MLO already has the prop, for example `/lsplace bench iron_gym noprop`. In the placement ghost press F to snap onto the map prop. Without `noprop` the station spawns its own prop on top of the MLO's.
2. Or run `/lssnap [radius]` after placing: it moves every station within the radius that sits within 2 m of a map prop of its type exactly onto the prop and clears manual poses so the measured default fit applies.
3. Fine tune seat or pose with `/lspose [exercise]` if a machine looks off (SHIFT+ENTER saves for every station of that model).
4. Alternative: `/lsscan all [radius]` prints every object nearby to the server console, then `lifestyle_station_add <type> iron_gym <x> <y> <z> <heading> [model]` adds a station on a prop by coordinates.
5. Test the business rules without a player: `lifestyle_venue_sim iron_gym` should end with `PASS`.

## 7. First-run checklist

1. Add the lines from section 1 to `server.cfg` and start the server, or run `restart aty_lifestyle` in the console.
2. Watch the console. On the first start you should see `[aty_lifestyle] seeded 24 stations` (the count of `{ type = ...}` entries in `config/venues.lua`) and then `[aty_lifestyle] ready - 24 stations` in green. Red lines mean: aty_lib missing, database not answering, or stations / venues not loadable.
3. Run `lifestyle_status`. Expect `ready=true`, the station count, and a line `targets: ox_target=started ...` that shows your target script as `started`.
4. Add the items (section 3) and restart the inventory resource if your inventory needs it. Give yourself a `fitness_watch` with your inventory's give command.
5. Add the admin permission (section 4). Join with your character and run `lifestyle_isadmin <your id>`.
6. In game: `/lifestyle` (or use the watch) opens the app. `/lsadmin` opens the admin panel. Walk to Muscle Beach (`vector3(-1201.0, -1567.0, 4.6)`), look at the target options on a bench, and do one set.
7. The seeded layout is a starter layout on the vanilla map. Walk each venue once and fix anything that sits wrong with `/lsadmin` or `/lsmove`. The database now owns the stations; `lifestyle_reseed` replaces only seeded ones.
8. Run the self-tests below on a quiet server.

### Console commands (server console only)

| Command | Use |
|---|---|
| `lifestyle_status` | One-line state (ready, stations, profiles, busy, week) and which target scripts run |
| `lifestyle_stations [type]` | List stations with coordinates and data |
| `lifestyle_poses` | List stations with calibrated poses |
| `lifestyle_isadmin <id>` | Admin check of a player (`perm` and `ace`) |
| `lifestyle_profile <id>` | One-line profile state of a loaded player |
| `lifestyle_leave <id>` | Take a player out of a stuck match or lobby |
| `lifestyle_reseed` | Replace the seeded stations with the current `config/venues.lua` seed. Admin-placed stations stay. Refused while matches or sessions run |
| `lifestyle_station_add <type> <venue\|-> <x> <y> <z> <heading> [model]` | Add a station on a map / MLO prop (coordinates from `/lsscan`) |
| `lifestyle_station_type <id> <type>` | Change a station's type. `lifestyle_station_type type:<old> <new>` converts every row of a type that no longer exists (restart the resource afterwards) |
| `lifestyle_station_z <id> <z>` | Set a station's height |
| `lifestyle_station_remove <id>` | Delete a station |
| `lifestyle_station_noprop <id\|type>` | Stop spawning our own prop for one station or every station of a type (the map has the equipment) |
| `lifestyle_pose_reset <type>` | Forget calibrated poses of every station of a type and its model defaults |
| `lifestyle_venue_jobs` | Register venue owner jobs on qb-core at runtime |
| `lifestyle_tourn_cancel <id>` | Cancel a tournament and refund fees and a paid sponsor |

### Self-tests (server console)

They print `PASS` or the failing line. None of them touches player money unless noted.

| Command | Checks |
|---|---|
| `lifestyle_mg_sim` | Minigame scoring of the pre-open window |
| `lifestyle_venue_sim [venue]` | Owned-venue gate with a fake player (default `iron_gym`): guest refused, boss price applies, pass makes a member. Leaves no data behind |
| `lifestyle_tourn_sim [entrants=4] [server id ...]` | A full tournament bracket (2 to 16 entrants) with a payout idempotency check. Fake entrants receive nothing. Server ids you pass are real players and get the real prize, trophy / medal and counters, so pass none on a live server |
| `lifestyle_weekly_sim [YYYY-Www\|current] [pay]` | Weekly reward dry run. With `pay` it really delivers them, and paying the running week makes the Monday rollover skip it |
| `lifestyle_rally_sim <tennis\|pingpong\|volleyball> [level] [duel\|doubles]` | A whole rally match between bots at 10x speed. Default level `pro` |
| `lifestyle_streetball_sim <oneonone\|horse> [level]` | A whole 1v1 or HORSE game between NPCs. Default level `hustler` |
| `lifestyle_boxing_sim [level]` | A whole bout between two NPCs. Default level `heavy` |
| `lifestyle_lastcard_sim [players=4] [games=1] [bots=0] [easy\|smart]` | Last Card games with fake players and bots |
| `lifestyle_tycoon_sim [players=4] [quick\|classic] [games=1] [bots=0] [easy\|smart]` | LS Tycoon games |
| `lifestyle_chess_sim [games=1] [bot1=hard] [bot2=easy]` | Chess bot games and rule tests (levels `easy`, `normal`, `hard`) |
| `lifestyle_checkers_sim [games=1] [bot1=hard] [bot2=easy]` | Checkers bot games and rule tests |
| `lifestyle_batak_sim [games=1] [humans=1] [easy\|smart]` | Batak hands with bots |
| `lifestyle_pisti_sim [games=1] [players=2\|4] [humans=1] [easy\|smart]` | Pisti decks with bots |
| `lifestyle_blackjack_sim [games=1] [humans=1] [bots=2] [easy\|smart]` | Blackjack matches and a stacked-shoe settle test |

### In-game admin commands

Need the admin permission (section 4). They are registered for everybody but do nothing for non-admins. Names with a config key can be renamed there.

| Command | Arguments and use |
|---|---|
| `/lsadmin` (`Config.Commands.admin`) | Admin panel: Stations, Players, Gallery, Ledger |
| `/lsplace <type> [venue\|-] [noprop]` | Place a station without the panel. `-` = no venue. `noprop` = interaction point only. A missing or unknown type shows the type list. Keys: LMB save, RMB cancel, scroll rotate (SHIFT fine), SPACE lock, PgUp / PgDn height, ALT at my feet, G ground, F snap to a map prop, R model, H no-prop toggle |
| `/lsmove [id]` | Move a station. Without an id: the nearest within 8 m |
| `/lssnap [radius]` | Snap stations within `radius` (default 15 m) onto map props of their type and clear their manual poses |
| `/lspose [exercise]` | Pose calibration at the nearest gym station within 4 m. Gizmo: LMB drag, W / R move / turn, hold RMB for a free camera. Arrow keys move, PgUp / PgDn height, scroll turns, SHIFT = fine. ENTER saves for this station, SHIFT+ENTER for every station of that model, BACKSPACE cancels |
| `/lsrim` | Calibrate the rim of the nearest `hoop` station within 15 m (PgUp / PgDn, arrows, SPACE lock, ENTER save, BACKSPACE cancel) |
| `/lsclip <exercise> [rep]` | Scrub an exercise clip with the arrow keys to find its rep range (default exercise `bench`), BACKSPACE ends |
| `/lsscan [radius]`, `/lsscan all [radius]` | Print known gym props (default 60 m) or every object nearby (default 15 m, with hash, position, heading, size) to the server console |
| `/lsroute record <jog\|swim\|bike> <name>` | Record a route: E adds a checkpoint at your position, BACKSPACE removes the last, ENTER saves (at least 2), X cancels. Saving also places the start-line station |
| `/lsroute delete <id>` | Delete a recorded route and its start-line stations (routes from `Config.Routes` cannot be deleted) |
| `/lsroute` | List routes (printed to the client console and counted in a notification) |

Demo mode for recording alone (admins): `/lsdemo spot` (NPC spotter on your bench sets), `/lsdemo class` (open a class without a certificate; NPC students join, train and rate it; nothing is paid), `/lsdemo all` (both), `/lsdemo spot off` / `/lsdemo class off`, `/lsdemo off`. The commands set a state (typing one twice changes nothing).

Support commands without an admin check (they only send a report to the server console, rate limited): `/lsdebug` (client state), `/lsnear` (stations within 6 m), `/lsmodel <model>` (bounding box), `/lsrallydbg [on|off]` (rally assets and clips), `/lsballdbg` (basketball clips), `/lstabledbg` (table measurements). `/lsbotsit <rootZ> [back]` tunes the bots' seat on your own client until you restart the resource.

Player commands: `/lifestyle` (app), `/pushups`, `/situps`, `/warmup`, `/meditate`, `/flex`, `/lscancel`, `/lsleave`, `/curestrain [id]` (on-duty `ambulance` / `doctor` jobs per `Open.IsMedic`, admins or the console).

## 8. After the first run

- Tune `config.lua` and `config/*.lua` ([CONFIG.md](CONFIG.md)). Config is read when the resource starts: `restart aty_lifestyle` after an edit.
- `config.lua`, `config/*.lua`, `locales/*.json`, `locales/ui/*.json`, `server/config.lua`, `server/open.lua` and `sql/*.sql` are the files that stay editable on an escrowed copy (`upload-config.json`). Hooks for medical, alcohol and similar scripts are in `server/open.lua`.
- Language: `Config.Language = 'en'` or `'tr'`. Add a language by copying `locales/en.json` and `locales/ui/*.en.json`.

## Troubleshooting

| Problem | Solution |
|---|---|
| `aty_lib did not answer - the resource cannot start` | Start `aty_lib` first. The bridge waits about a minute |
| `the database did not answer - tables could not be created` | Check the SQL driver and that the database user may create tables, or import `sql/install.sql` and restart |
| Stations exist (`lifestyle_status`) but no option appears | No target script was running when the zones were created. The `targets:` line of `lifestyle_status` shows what aty_lib can use. Start `ox_target`, `qb-target` or `aty_interactions`, then `restart aty_lifestyle` |
| Using an item does nothing | The item name does not match the config, the item is missing from the inventory, or the inventory removes it on use (`consume`). Check the item table in section 3 |
| A painting, trophy or medal stacks or loses its text | The item must be non-stacking with metadata (`stack = false` / `unique = true`) |
| `/lsadmin` and friends do nothing | Run `lifestyle_isadmin <id>`. Add the ACE from section 4 or a level from `Config.Admin.levels` |
| Dips, squats, bikes, warm-up, volleyball or basketball clips do not play | The `.ycd` must be present in `aty_lifestyle_assets/stream/` and `aty_lifestyle_assets` started; reconnect the player |
| Players are refused at the Iron Gym | They need a day or week pass at a `reception` station, or the `gym` job. Check the job exists (`lifestyle_venue_jobs`) |
